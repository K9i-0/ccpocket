import { constants } from "node:fs";
import { access, lstat, readdir, realpath, stat } from "node:fs/promises";
import { dirname, extname, join } from "node:path";

/**
 * The global AI settings the in-app editor may open
 * (docs/design/file-editor.md).
 *
 * A fixed list: files a person writes by hand. Credentials, history, session
 * records, caches and the tools' own state are not on it, and nothing else
 * under these folders is editable through any other route.
 */
export interface AiSettingsRootSpec {
  id: "claude" | "codex" | "agents";
  /** Folder name directly under the home directory. */
  dirName: string;
  /** Environment variable that moves the folder elsewhere, if the tool has one. */
  envVar?: string;
  /** Editable files directly inside the folder. */
  files: readonly string[];
  /** Folders whose contents are editable. */
  folders: readonly string[];
}

export const AI_SETTINGS_ROOTS: readonly AiSettingsRootSpec[] = [
  {
    id: "claude",
    dirName: ".claude",
    envVar: "CLAUDE_CONFIG_DIR",
    files: [
      "CLAUDE.md",
      "settings.json",
      "settings.local.json",
      "keybindings.json",
    ],
    folders: [
      "skills",
      "agents",
      "commands",
      "hooks",
      "rules",
      "output-styles",
    ],
  },
  {
    id: "codex",
    dirName: ".codex",
    envVar: "CODEX_HOME",
    files: ["config.toml", "AGENTS.md"],
    folders: ["skills", "agents", "rules", "hooks", "prompts"],
  },
  { id: "agents", dirName: ".agents", files: [], folders: ["skills"] },
];

export interface AiSettingsRoot extends AiSettingsRootSpec {
  /** The folder as the user knows it. */
  path: string;
  /** Symlink-free location. */
  canonicalPath: string;
  /** `dev:ino` of the folder: its identity under any spelling of its path. */
  identity: string;
}

/** Most files listed for one settings folder (`~/.claude`). */
export const AI_SETTINGS_MAX_FILES = 3000;
/**
 * Most files listed for one skill, or one of the other folders. A skill with
 * hundreds of reference files must not crowd the rest out of the list.
 */
export const AI_SETTINGS_MAX_FILES_PER_GROUP = 200;
const MAX_DEPTH = 6;
/** Same limit as the editor (`FILE_EDIT_MAX_BYTES`); kept here to avoid an import cycle. */
const FILE_EDIT_MAX_BYTES = 1024 * 1024;
const SKIPPED_NAMES = new Set([".git", "node_modules", ".DS_Store"]);

const SECRET_WORD =
  /(^|[._-])(auth|oauth|token|tokens|secret|secrets|credential|credentials|creds|password|passwords|passwd)([._-]|$)/i;
const SECRET_EXTENSIONS = new Set([
  ".pem",
  ".key",
  ".p12",
  ".pfx",
  ".keystore",
]);
const SECRET_NAMES = new Set([".netrc", ".npmrc", ".pypirc"]);
/** Prose about a topic is not the secret itself. */
const DOCUMENT_EXTENSIONS = new Set([".md", ".mdx"]);

/** Names that hold secrets wherever they sit. */
export function isSensitiveSettingsName(name: string): boolean {
  const lower = name.toLowerCase();
  if (lower.startsWith(".env") || lower.startsWith("id_")) return true;
  if (SECRET_NAMES.has(lower)) return true;
  const extension = extname(lower);
  if (SECRET_EXTENSIONS.has(extension)) return true;
  if (DOCUMENT_EXTENSIONS.has(extension)) return false;
  return SECRET_WORD.test(lower);
}

function identityOf(info: {
  dev: number | bigint;
  ino: number | bigint;
}): string {
  return `${info.dev}:${info.ino}`;
}

/** `dev:ino` of an existing path, or null. */
export async function pathIdentity(path: string): Promise<string | null> {
  try {
    return identityOf(await stat(path));
  } catch {
    return null;
  }
}

/** The settings folders that exist on this machine. */
export async function resolveAiSettingsRoots(
  homeDir: string,
  env: Record<string, string | undefined> = {},
): Promise<AiSettingsRoot[]> {
  const roots: AiSettingsRoot[] = [];
  for (const spec of AI_SETTINGS_ROOTS) {
    const moved = spec.envVar ? env[spec.envVar]?.trim() : undefined;
    const path = moved || join(homeDir, spec.dirName);
    try {
      const canonicalPath = await realpath(path);
      const info = await stat(canonicalPath);
      if (info.isDirectory()) {
        roots.push({
          ...spec,
          path,
          canonicalPath,
          identity: identityOf(info),
        });
      }
    } catch {
      // Not installed on this machine.
    }
  }
  return roots;
}

function ruleForSegments(
  root: AiSettingsRootSpec,
  segments: readonly string[],
): "allowed" | "denied" {
  if (segments.length === 0) return "denied";
  if (
    segments.some(
      (segment) =>
        segment.toLowerCase() === ".git" || isSensitiveSettingsName(segment),
    )
  ) {
    return "denied";
  }
  if (segments.length === 1) {
    return root.files.includes(segments[0]) ? "allowed" : "denied";
  }
  return root.folders.includes(segments[0]) ? "allowed" : "denied";
}

/**
 * How the settings list rules on an existing path.
 *
 * - `outside`: not under any settings folder; the list has no say.
 * - `allowed`: one of the listed files, or inside one of the listed folders.
 * - `denied`: under a settings folder but not on the list.
 *
 * Folders are recognized by `dev:ino` while walking up from the path, not by
 * comparing strings: the same folder can be reached under another spelling
 * (macOS `/System/Volumes/Data/...`, a case-folding or bind mount) that
 * `realpath` does not undo.
 */
export async function aiSettingsRuleFor(
  path: string,
  roots: readonly AiSettingsRoot[],
): Promise<"outside" | "allowed" | "denied"> {
  if (roots.length === 0) return "outside";
  const byIdentity = new Map(roots.map((root) => [root.identity, root]));
  const segments: string[] = [];
  let current = path;
  for (;;) {
    const identity = await pathIdentity(current);
    const root = identity ? byIdentity.get(identity) : undefined;
    if (root) return ruleForSegments(root, segments);
    const parent = dirname(current);
    if (parent === current) return "outside";
    segments.unshift(current.slice(parent.length).replace(/^[\\/]+/, ""));
    current = parent;
  }
}

/** Whether `inner` is `outer` or lies inside it, judged by folder identity. */
export async function isSameOrInsideByIdentity(
  inner: string,
  outer: string,
): Promise<boolean> {
  const target = await pathIdentity(outer);
  if (!target) return false;
  let current = inner;
  for (;;) {
    if ((await pathIdentity(current)) === target) return true;
    const parent = dirname(current);
    if (parent === current) return false;
    current = parent;
  }
}

export interface AiSettingsListing {
  id: AiSettingsRootSpec["id"];
  /** Absolute path of the settings folder on the Bridge's machine. */
  path: string;
  /** Editable files, relative to `path`, with `/` separators. */
  files: string[];
  /** More files exist than were listed. */
  truncated?: true;
}

/** Lists the editable settings files that exist on this machine. */
export async function listAiSettings(
  homeDir: string,
  env: Record<string, string | undefined> = {},
): Promise<AiSettingsListing[]> {
  const roots = await resolveAiSettingsRoots(homeDir, env);
  const listings: AiSettingsListing[] = [];
  for (const root of roots) {
    const files: string[] = [];
    let truncated = false;
    // Folders already walked, so a link back into the tree is not walked again.
    const visited = new Set<string>();
    // Files left for the group being walked.
    let budget = 0;

    const onList = async (path: string): Promise<boolean> => {
      try {
        return (
          (await aiSettingsRuleFor(await realpath(path), roots)) === "allowed"
        );
      } catch {
        return false;
      }
    };

    // Mirrors what `read_file_for_edit` accepts, so the list offers only
    // files that open.
    const add = async (
      relative: string,
      info: { size: number; nlink: number },
    ): Promise<void> => {
      const absolute = join(root.path, relative);
      if (info.size > FILE_EDIT_MAX_BYTES || info.nlink > 1) return;
      if (!(await onList(absolute))) return;
      const writable = await access(absolute, constants.W_OK).then(
        () => true,
        () => false,
      );
      if (!writable) return;
      if (budget <= 0 || files.length >= AI_SETTINGS_MAX_FILES) {
        truncated = true;
        return;
      }
      budget -= 1;
      files.push(relative);
    };

    /** A folder to descend into, or null when it must be skipped. */
    const enter = async (relative: string): Promise<boolean> => {
      const absolute = join(root.path, relative);
      try {
        const link = (await lstat(absolute)).isSymbolicLink();
        if (link && !(await onList(absolute))) return false;
        const real = await realpath(absolute);
        if (visited.has(real)) return false;
        visited.add(real);
        return true;
      } catch {
        return false;
      }
    };

    const walk = async (relative: string, depth: number): Promise<void> => {
      if (depth > MAX_DEPTH) {
        truncated = true;
        return;
      }
      let names: string[];
      try {
        names = await readdir(join(root.path, relative));
      } catch {
        return;
      }
      // A folder's own files come before its subfolders, so a skill's
      // SKILL.md is listed even when its references use up the budget.
      const folders: string[] = [];
      for (const name of names.sort((a, b) => a.localeCompare(b))) {
        if (SKIPPED_NAMES.has(name) || isSensitiveSettingsName(name)) continue;
        const child = `${relative}/${name}`;
        let info;
        try {
          info = await stat(join(root.path, child));
        } catch {
          continue; // A dangling link.
        }
        if (info.isDirectory()) folders.push(child);
        else if (info.isFile()) await add(child, info);
      }
      for (const child of folders) {
        if (truncated && budget <= 0) return;
        if (await enter(child)) await walk(child, depth + 1);
      }
    };

    const walkGroup = async (relative: string): Promise<void> => {
      budget = AI_SETTINGS_MAX_FILES_PER_GROUP;
      if (await enter(relative)) await walk(relative, 1);
    };

    budget = AI_SETTINGS_MAX_FILES_PER_GROUP;
    for (const name of root.files) {
      try {
        const info = await stat(join(root.path, name));
        if (info.isFile()) await add(name, info);
      } catch {
        // Not created yet.
      }
    }
    // Skills last and one by one, so each gets its own share of the list.
    for (const folder of root.folders) {
      if (folder !== "skills") await walkGroup(folder);
    }
    if (root.folders.includes("skills")) {
      let skills: string[] = [];
      try {
        skills = (await readdir(join(root.path, "skills"))).sort((a, b) =>
          a.localeCompare(b),
        );
      } catch {
        // No skills folder.
      }
      for (const skill of skills) {
        if (SKIPPED_NAMES.has(skill) || isSensitiveSettingsName(skill))
          continue;
        const relative = `skills/${skill}`;
        let info;
        try {
          info = await stat(join(root.path, relative));
        } catch {
          continue;
        }
        if (info.isDirectory()) {
          await walkGroup(relative);
        } else if (info.isFile()) {
          budget = AI_SETTINGS_MAX_FILES_PER_GROUP;
          await add(relative, info);
        }
      }
    }

    listings.push({
      id: root.id,
      path: root.path,
      files,
      ...(truncated ? { truncated: true as const } : {}),
    });
  }
  return listings;
}
