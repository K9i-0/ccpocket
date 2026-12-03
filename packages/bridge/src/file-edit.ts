import { createHash, randomBytes } from "node:crypto";
import { constants } from "node:fs";
import {
  access,
  chmod,
  open,
  readFile,
  realpath,
  rename,
  stat,
  unlink,
} from "node:fs/promises";
import { dirname, join, posix, win32 } from "node:path";
import {
  aiSettingsRuleFor,
  isSameOrInsideByIdentity,
  type AiSettingsRoot,
} from "./ai-settings.js";
import { isPathWithinAllowedDirectory } from "./path-utils.js";

/**
 * Reading and writing text files for the in-app editor
 * (docs/design/file-editor.md).
 *
 * Writes are deliberately narrower than reads: only inside a project the
 * Bridge already knows, never the home directory as a whole, never `.git`.
 */

/** Largest file the editor opens or saves, in bytes. */
export const FILE_EDIT_MAX_BYTES = 1024 * 1024;

export type FileEditErrorCode =
  | "file_edit_not_allowed"
  | "file_edit_read_only"
  | "file_edit_not_found"
  | "file_edit_not_file"
  | "file_edit_not_text"
  | "file_edit_too_large"
  | "file_write_conflict"
  | "file_write_failed";

export class FileEditError extends Error {
  constructor(
    readonly code: FileEditErrorCode,
    message: string,
    /** Hash of the file on disk, for `file_write_conflict`. */
    readonly currentSha256?: string,
  ) {
    super(message);
    this.name = "FileEditError";
  }
}

export interface FileEditScope {
  /** Project roots the Bridge knows: workspaces, project history, sessions. */
  knownRoots: readonly string[];
  homeDir: string;
  platform: NodeJS.Platform;
  /** Whether a canonical path is inside the Bridge's allowed directories. */
  isAllowed: (canonicalPath: string) => boolean | Promise<boolean>;
  /**
   * The global AI settings folders on this machine. Whatever is under them is
   * editable only when the settings list allows it, through either kind.
   */
  aiSettingsRoots: readonly AiSettingsRoot[];
}

/**
 * What a request addresses: a file of a project, or one of the global AI
 * settings. Sent by the client; never inferred from the path.
 */
export type FileEditKind = "project" | "ai_settings";

export interface EditableFile {
  /** Symlink-free path that is read and written. */
  canonicalPath: string;
}

function notAllowed(message: string): FileEditError {
  return new FileEditError("file_edit_not_allowed", message);
}

async function canonical(path: string): Promise<string | null> {
  try {
    return await realpath(path);
  } catch {
    return null;
  }
}

/**
 * Resolves `filePath` to the file the editor may read and write, or throws.
 *
 * The file's real location decides: a symlink is followed first, so a link
 * inside the project that points outside it is refused, and saving writes the
 * target instead of replacing the link.
 */
export async function resolveEditableFile(
  projectPath: string,
  filePath: string,
  scope: FileEditScope,
  kind: FileEditKind = "project",
): Promise<EditableFile> {
  const { platform } = scope;
  const pathApi = platform === "win32" ? win32 : posix;
  const sameOrInside = (target: string, dir: string) =>
    isPathWithinAllowedDirectory(target, dir, platform);
  const same = (a: string, b: string) =>
    sameOrInside(a, b) && sameOrInside(b, a);

  const root = await canonical(pathApi.resolve(projectPath));
  if (!root) throw notAllowed("The folder was not found.");

  if (kind === "ai_settings") {
    if (
      !scope.aiSettingsRoots.some((known) => same(known.canonicalPath, root))
    ) {
      throw notAllowed("This folder is not an AI settings folder.");
    }
  } else {
    let known = false;
    for (const candidate of scope.knownRoots) {
      const canonicalCandidate = await canonical(pathApi.resolve(candidate));
      if (canonicalCandidate && same(canonicalCandidate, root)) {
        known = true;
        break;
      }
    }
    if (!known) {
      throw notAllowed(
        "Files can be edited only inside a project of this Bridge.",
      );
    }
    // A session started in the home directory (or above it) must not turn
    // the whole home directory into an editable project.
    // Judged by folder identity as well: the home directory may be reachable
    // under a spelling `realpath` does not undo.
    const home = (await canonical(scope.homeDir)) ?? scope.homeDir;
    if (
      sameOrInside(home, root) ||
      (await isSameOrInsideByIdentity(home, root))
    ) {
      throw notAllowed("The home directory cannot be edited as a project.");
    }
  }

  const target = await canonical(pathApi.resolve(root, filePath));
  if (!target) {
    throw new FileEditError("file_edit_not_found", "File not found.");
  }
  // The whole path is checked, so a project that is itself a `.git` folder
  // (or sits inside one) exposes nothing either.
  if (
    target.split(/[\\/]/).some((segment) => segment.toLowerCase() === ".git")
  ) {
    throw notAllowed("Files inside .git cannot be edited.");
  }

  // One rule per real path: under an AI settings folder the settings list
  // decides, whichever kind of request arrived here. A project that happens
  // to be `~/.claude` therefore never exposes credentials or history.
  const rule = await aiSettingsRuleFor(target, scope.aiSettingsRoots);
  if (rule === "denied") {
    throw notAllowed("This file is not one of the editable AI settings.");
  }
  if (kind === "ai_settings") {
    // The list is the authorization here; it does not depend on the
    // directories projects are allowed in.
    if (rule !== "allowed") {
      throw notAllowed("This file is not one of the editable AI settings.");
    }
  } else {
    if (!sameOrInside(target, root) || target === root) {
      throw notAllowed("The file is outside the current project.");
    }
    if (!(await scope.isAllowed(target))) {
      throw notAllowed("The file is outside the allowed directories.");
    }
  }

  const info = await stat(target);
  if (!info.isFile()) {
    throw new FileEditError("file_edit_not_file", "This path is not a file.");
  }
  await assertReplaceable(target, info);
  return { canonicalPath: target };
}

/**
 * Saving replaces the file by rename, which would get around a read-only file
 * and detach the other names of a hard-linked one. Both are refused, already
 * when the file is opened.
 */
async function assertReplaceable(
  path: string,
  info: { nlink: number },
): Promise<void> {
  const writable = await access(path, constants.W_OK).then(
    () => true,
    () => false,
  );
  if (!writable) {
    throw new FileEditError("file_edit_read_only", "This file is read-only.");
  }
  if (info.nlink > 1) {
    throw new FileEditError(
      "file_edit_read_only",
      "This file has hard links and cannot be edited here.",
    );
  }
}

export function sha256Hex(bytes: Uint8Array): string {
  return createHash("sha256").update(bytes).digest("hex");
}

export interface EditableContent {
  content: string;
  /** Hash of the bytes on disk, not of the decoded string. */
  sha256: string;
  sizeBytes: number;
}

/**
 * Decodes bytes as text without changing them: invalid UTF-8 is refused
 * instead of replaced, and a byte order mark stays in the string, so encoding
 * the result again gives the same bytes.
 */
export function decodeEditableText(bytes: Uint8Array): string {
  if (bytes.byteLength > FILE_EDIT_MAX_BYTES) {
    throw new FileEditError(
      "file_edit_too_large",
      "This file is too large to edit. The limit is 1 MB.",
    );
  }
  let content: string;
  try {
    content = new TextDecoder("utf-8", { fatal: true, ignoreBOM: true }).decode(
      bytes,
    );
  } catch {
    throw new FileEditError(
      "file_edit_not_text",
      "This file is not UTF-8 text and cannot be edited here.",
    );
  }
  if (content.includes("\0")) {
    throw new FileEditError(
      "file_edit_not_text",
      "This file is binary and cannot be edited here.",
    );
  }
  return content;
}

/**
 * The path was symlink-free when it was checked. If a folder on the way has
 * since been swapped for a link, it now leads somewhere that was never
 * checked; stop instead of reading or replacing that file.
 */
async function assertStillCanonical(path: string): Promise<void> {
  if ((await canonical(path)) !== path) {
    throw notAllowed("The file moved while it was being edited.");
  }
}

export async function readEditableFile(
  file: EditableFile,
): Promise<EditableContent> {
  const info = await stat(file.canonicalPath);
  if (info.size > FILE_EDIT_MAX_BYTES) {
    throw new FileEditError(
      "file_edit_too_large",
      "This file is too large to edit. The limit is 1 MB.",
    );
  }
  const bytes = await readFile(file.canonicalPath);
  await assertStillCanonical(file.canonicalPath);
  return {
    content: decodeEditableText(bytes),
    sha256: sha256Hex(bytes),
    sizeBytes: bytes.byteLength,
  };
}

/**
 * Saves `content` when the file still has the bytes the editor loaded.
 *
 * - The file already holds exactly `content`: success without writing, so a
 *   save repeated after a lost answer is harmless.
 * - The file changed since `baseSha256`: `file_write_conflict`, nothing
 *   written.
 * - Otherwise: written to a temporary file beside it and renamed over it,
 *   keeping the file's permissions.
 */
export function writeEditableFile(
  file: EditableFile,
  content: string,
  baseSha256: string,
): Promise<{ sha256: string; sizeBytes: number }> {
  // One save per file at a time: two clients saving against the same base
  // must not both pass the conflict check.
  const path = file.canonicalPath;
  const previous = writeQueues.get(path) ?? Promise.resolve();
  const run = previous.then(() => writeUnlocked(path, content, baseSha256));
  const settled = run.then(
    () => {},
    () => {},
  );
  writeQueues.set(path, settled);
  void settled.then(() => {
    if (writeQueues.get(path) === settled) writeQueues.delete(path);
  });
  return run;
}

const writeQueues = new Map<string, Promise<void>>();

function conflict(currentSha256?: string): FileEditError {
  return new FileEditError(
    "file_write_conflict",
    "The file changed on disk since it was opened.",
    currentSha256,
  );
}

async function writeUnlocked(
  path: string,
  content: string,
  baseSha256: string,
): Promise<{ sha256: string; sizeBytes: number }> {
  const next = Buffer.from(content, "utf-8");
  if (next.byteLength > FILE_EDIT_MAX_BYTES) {
    throw new FileEditError(
      "file_edit_too_large",
      "This file is too large to save. The limit is 1 MB.",
    );
  }
  // A string with unpaired surrogates would be saved as replacement
  // characters; refuse instead of altering the text.
  if (next.toString("utf-8") !== content || content.includes("\0")) {
    throw new FileEditError(
      "file_edit_not_text",
      "The content is not valid text and was not saved.",
    );
  }
  const nextSha = sha256Hex(next);
  const info = await stat(path);
  // It grew past what the editor loads, so it cannot match the base; do not
  // read it into memory to prove that.
  if (info.size > FILE_EDIT_MAX_BYTES) throw conflict();
  const currentSha = sha256Hex(await readFile(path));
  if (currentSha === nextSha) {
    return { sha256: nextSha, sizeBytes: next.byteLength };
  }
  const base = baseSha256.toLowerCase();
  if (currentSha !== base) throw conflict(currentSha);

  await assertReplaceable(path, info);
  await assertStillCanonical(path);

  // A short name: appending to the file's own name could exceed the limit.
  const temporary = join(
    dirname(path),
    `.sozoro-edit-${randomBytes(6).toString("hex")}.tmp`,
  );
  try {
    const handle = await open(temporary, "wx", info.mode & 0o777);
    try {
      await handle.writeFile(next);
      await handle.sync();
    } finally {
      await handle.close();
    }
    // `open` applies the umask; restore the exact permission bits.
    await chmod(temporary, info.mode & 0o777);
    // Narrow the window in which another writer could slip in unnoticed.
    const latest = sha256Hex(await readFile(path));
    if (latest !== base) throw conflict(latest);
    await assertStillCanonical(path);
    await rename(temporary, path);
  } catch (error) {
    await unlink(temporary).catch(() => {});
    if (error instanceof FileEditError) throw error;
    throw new FileEditError(
      "file_write_failed",
      `The file could not be saved: ${error instanceof Error ? error.message : String(error)}`,
    );
  }
  return { sha256: nextSha, sizeBytes: next.byteLength };
}
