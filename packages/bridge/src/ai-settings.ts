import { lstat, readdir, realpath, stat } from "node:fs/promises";
import { join, posix, win32 } from "node:path";
import { isPathWithinAllowedDirectory } from "./path-utils.js";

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
  /** Editable files directly inside the folder. */
  files: readonly string[];
  /** Folders whose contents are editable. */
  folders: readonly string[];
}

export const AI_SETTINGS_ROOTS: readonly AiSettingsRootSpec[] = [
  {
    id: "claude",
    dirName: ".claude",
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
    files: ["config.toml", "AGENTS.md"],
    folders: ["skills", "agents", "rules", "hooks", "prompts"],
  },
  { id: "agents", dirName: ".agents", files: [], folders: ["skills"] },
];

export interface AiSettingsRoot extends AiSettingsRootSpec {
  /** `<home>/<dirName>` as the user knows it. */
  path: string;
  /** Symlink-free location; what a file's real path is compared against. */
  canonicalPath: string;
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

/** Names that hold secrets wherever they sit. */
export function isSensitiveSettingsName(name: string): boolean {
  return (
    /^\.?(auth|credentials|secrets?)(\.|$)/i.test(name) ||
    name.toLowerCase().startsWith(".env")
  );
}

/** The settings folders that exist under `homeDir`. */
export async function resolveAiSettingsRoots(
  homeDir: string,
): Promise<AiSettingsRoot[]> {
  const roots: AiSettingsRoot[] = [];
  for (const spec of AI_SETTINGS_ROOTS) {
    const path = join(homeDir, spec.dirName);
    try {
      const canonicalPath = await realpath(path);
      if ((await stat(canonicalPath)).isDirectory()) {
        roots.push({ ...spec, path, canonicalPath });
      }
    } catch {
      // Not installed on this machine.
    }
  }
  return roots;
}

/**
 * How the settings list rules on a symlink-free path.
 *
 * - `outside`: not under any settings folder; the list has no say.
 * - `allowed`: one of the listed files, or inside one of the listed folders.
 * - `denied`: under a settings folder but not on the list.
 */
export function aiSettingsRuleFor(
  canonicalPath: string,
  roots: readonly AiSettingsRoot[],
  platform: NodeJS.Platform,
): "outside" | "allowed" | "denied" {
  const pathApi = platform === "win32" ? win32 : posix;
  for (const root of roots) {
    if (
      !isPathWithinAllowedDirectory(canonicalPath, root.canonicalPath, platform)
    ) {
      continue;
    }
    const segments = pathApi
      .relative(root.canonicalPath, canonicalPath)
      .split(pathApi.sep)
      .filter((segment) => segment.length > 0);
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
  return "outside";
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

/** Lists the editable settings files that exist under `homeDir`. */
export async function listAiSettings(
  homeDir: string,
  platform: NodeJS.Platform,
): Promise<AiSettingsListing[]> {
  const roots = await resolveAiSettingsRoots(homeDir);
  const listings: AiSettingsListing[] = [];
  for (const root of roots) {
    const files: string[] = [];
    let truncated = false;

    // A link is listed only when the file it leads to is itself editable, so
    // the list never offers something `read_file_for_edit` would refuse.
    const editable = async (path: string): Promise<boolean> => {
      try {
        return (
          aiSettingsRuleFor(await realpath(path), roots, platform) === "allowed"
        );
      } catch {
        return false;
      }
    };

    // Files left for the group being walked.
    let budget = 0;

    const walk = async (relative: string, depth: number): Promise<void> => {
      if (depth > MAX_DEPTH) return;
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
        const absolute = join(root.path, child);
        let info;
        try {
          info = await stat(absolute);
        } catch {
          continue; // A dangling link.
        }
        if (info.isDirectory()) {
          folders.push(child);
        } else if (
          info.isFile() &&
          // Larger files cannot be opened in the editor anyway.
          info.size <= FILE_EDIT_MAX_BYTES &&
          (await editable(absolute))
        ) {
          if (budget <= 0 || files.length >= AI_SETTINGS_MAX_FILES) {
            truncated = true;
            return;
          }
          budget -= 1;
          files.push(child);
        }
      }
      for (const child of folders) {
        const absolute = join(root.path, child);
        const link = (await lstat(absolute)).isSymbolicLink();
        // Follow a linked folder only when it stays on the list, which
        // also keeps a link cycle from leaving the depth limit to stop it.
        if (link && !(await editable(absolute))) continue;
        await walk(child, depth + 1);
      }
    };

    const walkGroup = async (relative: string): Promise<void> => {
      budget = AI_SETTINGS_MAX_FILES_PER_GROUP;
      await walk(relative, 1);
    };

    for (const name of root.files) {
      const absolute = join(root.path, name);
      try {
        if ((await stat(absolute)).isFile() && (await editable(absolute))) {
          files.push(name);
        }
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
        const absolute = join(root.path, relative);
        let info;
        try {
          info = await stat(absolute);
        } catch {
          continue;
        }
        if (info.isDirectory()) {
          const link = (await lstat(absolute)).isSymbolicLink();
          if (link && !(await editable(absolute))) continue;
          await walkGroup(relative);
        } else if (info.isFile() && (await editable(absolute))) {
          files.push(relative);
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
