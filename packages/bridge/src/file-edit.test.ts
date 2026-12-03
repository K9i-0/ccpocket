import { afterEach, beforeEach, describe, expect, it } from "vitest";
import {
  chmodSync,
  linkSync,
  mkdirSync,
  mkdtempSync,
  readFileSync,
  readdirSync,
  realpathSync,
  rmSync,
  statSync,
  symlinkSync,
  writeFileSync,
  lstatSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import {
  FILE_EDIT_MAX_BYTES,
  FileEditError,
  readEditableFile,
  resolveEditableFile,
  sha256Hex,
  writeEditableFile,
  type FileEditScope,
} from "./file-edit.js";

let base: string;
let project: string;
let home: string;
let outside: string;

function scope(overrides: Partial<FileEditScope> = {}): FileEditScope {
  return {
    knownRoots: [project],
    homeDir: home,
    platform: process.platform,
    isAllowed: () => true,
    aiSettingsRoots: [],
    ...overrides,
  };
}

async function codeOf(promise: Promise<unknown>): Promise<string> {
  try {
    await promise;
  } catch (error) {
    if (error instanceof FileEditError) return error.code;
    throw error;
  }
  return "no error";
}

beforeEach(() => {
  base = realpathSync(mkdtempSync(join(tmpdir(), "file-edit-")));
  home = join(base, "home");
  project = join(home, "work", "app");
  outside = join(home, "other");
  mkdirSync(join(project, ".claude"), { recursive: true });
  mkdirSync(join(project, ".git", "hooks"), { recursive: true });
  mkdirSync(outside, { recursive: true });
  writeFileSync(join(project, "CLAUDE.md"), "# Rules\n");
  writeFileSync(join(project, ".claude", "settings.local.json"), "{}\n");
  writeFileSync(join(project, ".git", "config"), "[core]\n");
  writeFileSync(join(outside, "secret.txt"), "secret\n");
});

afterEach(() => {
  rmSync(base, { recursive: true, force: true });
});

describe("resolveEditableFile", () => {
  it("accepts files inside a known project, including dot folders", async () => {
    await expect(
      resolveEditableFile(project, "CLAUDE.md", scope()),
    ).resolves.toEqual({ canonicalPath: join(project, "CLAUDE.md") });
    await expect(
      resolveEditableFile(project, ".claude/settings.local.json", scope()),
    ).resolves.toEqual({
      canonicalPath: join(project, ".claude", "settings.local.json"),
    });
    // An absolute path inside the project is the same file.
    await expect(
      resolveEditableFile(project, join(project, "CLAUDE.md"), scope()),
    ).resolves.toEqual({ canonicalPath: join(project, "CLAUDE.md") });
  });

  it("refuses a project the Bridge does not know", async () => {
    expect(
      await codeOf(resolveEditableFile(outside, "secret.txt", scope())),
    ).toBe("file_edit_not_allowed");
    // A parent of a known project is not itself a known project.
    expect(
      await codeOf(
        resolveEditableFile(join(home, "work"), "app/CLAUDE.md", scope()),
      ),
    ).toBe("file_edit_not_allowed");
  });

  it("refuses the home directory and its ancestors even when known", async () => {
    writeFileSync(join(home, ".zshrc"), "export A=1\n");
    expect(
      await codeOf(
        resolveEditableFile(home, ".zshrc", scope({ knownRoots: [home] })),
      ),
    ).toBe("file_edit_not_allowed");
    expect(
      await codeOf(
        resolveEditableFile(base, "home/.zshrc", scope({ knownRoots: [base] })),
      ),
    ).toBe("file_edit_not_allowed");
  });

  it("refuses paths that leave the project", async () => {
    expect(
      await codeOf(
        resolveEditableFile(project, "../../other/secret.txt", scope()),
      ),
    ).toBe("file_edit_not_allowed");
    expect(
      await codeOf(
        resolveEditableFile(project, join(outside, "secret.txt"), scope()),
      ),
    ).toBe("file_edit_not_allowed");
  });

  it("follows symlinks: inside stays editable, outside is refused", async () => {
    symlinkSync(join(project, "CLAUDE.md"), join(project, "AGENTS.md"));
    symlinkSync(join(outside, "secret.txt"), join(project, "leak.txt"));
    symlinkSync(outside, join(project, "linked-dir"));

    await expect(
      resolveEditableFile(project, "AGENTS.md", scope()),
    ).resolves.toEqual({ canonicalPath: join(project, "CLAUDE.md") });
    expect(
      await codeOf(resolveEditableFile(project, "leak.txt", scope())),
    ).toBe("file_edit_not_allowed");
    expect(
      await codeOf(
        resolveEditableFile(project, "linked-dir/secret.txt", scope()),
      ),
    ).toBe("file_edit_not_allowed");
  });

  it("matches a known root given through a symlink", async () => {
    symlinkSync(project, join(base, "alias"));
    await expect(
      resolveEditableFile(join(base, "alias"), "CLAUDE.md", scope()),
    ).resolves.toEqual({ canonicalPath: join(project, "CLAUDE.md") });
  });

  it("refuses .git, directories, missing files and disallowed paths", async () => {
    expect(
      await codeOf(resolveEditableFile(project, ".git/config", scope())),
    ).toBe("file_edit_not_allowed");
    expect(await codeOf(resolveEditableFile(project, ".claude", scope()))).toBe(
      "file_edit_not_file",
    );
    expect(await codeOf(resolveEditableFile(project, ".", scope()))).toBe(
      "file_edit_not_allowed",
    );
    expect(
      await codeOf(resolveEditableFile(project, "missing.md", scope())),
    ).toBe("file_edit_not_found");
    expect(
      await codeOf(
        resolveEditableFile(
          project,
          "CLAUDE.md",
          scope({ isAllowed: () => false }),
        ),
      ),
    ).toBe("file_edit_not_allowed");
  });

  it("refuses a project that is a .git folder itself", async () => {
    const gitDir = join(project, ".git");
    expect(
      await codeOf(
        resolveEditableFile(gitDir, "config", scope({ knownRoots: [gitDir] })),
      ),
    ).toBe("file_edit_not_allowed");
  });
});

describe("readEditableFile / writeEditableFile", () => {
  const file = (name: string) => ({ canonicalPath: join(project, name) });

  it.each([
    ["LF", "a\nb\n"],
    ["CRLF", "a\r\nb\r\n"],
    ["mixed endings", "a\r\nb\nc\r"],
    ["no final newline", "a\nb"],
    ["BOM", "﻿{\n}\n"],
    ["Japanese and emoji", "設定 🙂\n"],
    ["empty", ""],
  ])("round-trips %s without changing a byte", async (_name, text) => {
    const bytes = Buffer.from(text, "utf-8");
    writeFileSync(join(project, "sample.txt"), bytes);

    const loaded = await readEditableFile(file("sample.txt"));
    expect(loaded.content).toBe(text);
    expect(loaded.sha256).toBe(sha256Hex(bytes));
    expect(loaded.sizeBytes).toBe(bytes.byteLength);

    // Saving what was loaded leaves the file as it was.
    await writeEditableFile(file("sample.txt"), loaded.content, loaded.sha256);
    expect(readFileSync(join(project, "sample.txt")).equals(bytes)).toBe(true);

    // And an edit keeps everything it did not touch.
    const saved = await writeEditableFile(
      file("sample.txt"),
      `${loaded.content}x`,
      loaded.sha256,
    );
    const after = readFileSync(join(project, "sample.txt"));
    expect(after.equals(Buffer.concat([bytes, Buffer.from("x")]))).toBe(true);
    expect(saved).toEqual({
      sha256: sha256Hex(after),
      sizeBytes: after.byteLength,
    });
  });

  it("refuses binary, non-UTF-8 and oversized files", async () => {
    writeFileSync(join(project, "bin"), Buffer.from([0x61, 0x00, 0x62]));
    writeFileSync(
      join(project, "latin1"),
      Buffer.from([0x63, 0x61, 0x66, 0xe9]),
    );
    writeFileSync(
      join(project, "big"),
      Buffer.alloc(FILE_EDIT_MAX_BYTES + 1, 97),
    );
    writeFileSync(
      join(project, "limit"),
      Buffer.alloc(FILE_EDIT_MAX_BYTES, 97),
    );

    expect(await codeOf(readEditableFile(file("bin")))).toBe(
      "file_edit_not_text",
    );
    expect(await codeOf(readEditableFile(file("latin1")))).toBe(
      "file_edit_not_text",
    );
    expect(await codeOf(readEditableFile(file("big")))).toBe(
      "file_edit_too_large",
    );
    expect((await readEditableFile(file("limit"))).sizeBytes).toBe(
      FILE_EDIT_MAX_BYTES,
    );
  });

  it("does not overwrite a file that changed since it was opened", async () => {
    const loaded = await readEditableFile(file("CLAUDE.md"));
    writeFileSync(join(project, "CLAUDE.md"), "# Changed by the agent\n");

    let conflict: FileEditError | undefined;
    try {
      await writeEditableFile(file("CLAUDE.md"), "# Mine\n", loaded.sha256);
    } catch (error) {
      conflict = error as FileEditError;
    }

    expect(conflict?.code).toBe("file_write_conflict");
    expect(conflict?.currentSha256).toBe(
      sha256Hex(Buffer.from("# Changed by the agent\n")),
    );
    expect(readFileSync(join(project, "CLAUDE.md"), "utf-8")).toBe(
      "# Changed by the agent\n",
    );

    // Overwriting on purpose: the hash from the conflict is the new base.
    await writeEditableFile(
      file("CLAUDE.md"),
      "# Mine\n",
      conflict!.currentSha256!,
    );
    expect(readFileSync(join(project, "CLAUDE.md"), "utf-8")).toBe("# Mine\n");
  });

  it("treats a repeated save of the same content as done", async () => {
    const loaded = await readEditableFile(file("CLAUDE.md"));
    await writeEditableFile(file("CLAUDE.md"), "# Mine\n", loaded.sha256);
    // The first answer was lost; the retry still carries the old base.
    await expect(
      writeEditableFile(file("CLAUDE.md"), "# Mine\n", loaded.sha256),
    ).resolves.toEqual({
      sha256: sha256Hex(Buffer.from("# Mine\n")),
      sizeBytes: 7,
    });
  });

  it("keeps permissions and leaves no temporary file behind", async () => {
    const script = join(project, "run.sh");
    writeFileSync(script, "#!/bin/sh\n");
    chmodSync(script, 0o750);
    const loaded = await readEditableFile(file("run.sh"));

    await writeEditableFile(
      file("run.sh"),
      "#!/bin/sh\necho hi\n",
      loaded.sha256,
    );

    if (process.platform !== "win32") {
      expect(statSync(script).mode & 0o777).toBe(0o750);
    }
    expect(
      readdirSync(project).filter((name) => name.includes(".tmp")),
    ).toEqual([]);
  });

  it("writes through a symlink without replacing the link", async () => {
    symlinkSync(join(project, "CLAUDE.md"), join(project, "AGENTS.md"));
    const target = await resolveEditableFile(project, "AGENTS.md", scope());
    const loaded = await readEditableFile(target);

    await writeEditableFile(target, "# Shared\n", loaded.sha256);

    expect(lstatSync(join(project, "AGENTS.md")).isSymbolicLink()).toBe(true);
    expect(readFileSync(join(project, "CLAUDE.md"), "utf-8")).toBe(
      "# Shared\n",
    );
    expect(readFileSync(join(project, "AGENTS.md"), "utf-8")).toBe(
      "# Shared\n",
    );
  });

  it("refuses content that is too large or not valid text", async () => {
    const loaded = await readEditableFile(file("CLAUDE.md"));
    expect(
      await codeOf(
        writeEditableFile(
          file("CLAUDE.md"),
          "a".repeat(FILE_EDIT_MAX_BYTES + 1),
          loaded.sha256,
        ),
      ),
    ).toBe("file_edit_too_large");
    expect(
      await codeOf(
        writeEditableFile(file("CLAUDE.md"), "bad \uD800 text", loaded.sha256),
      ),
    ).toBe("file_edit_not_text");
    expect(
      await codeOf(
        writeEditableFile(file("CLAUDE.md"), "nul \0", loaded.sha256),
      ),
    ).toBe("file_edit_not_text");
    expect(readFileSync(join(project, "CLAUDE.md"), "utf-8")).toBe("# Rules\n");
  });
  it("lets only one of two simultaneous saves through", async () => {
    const loaded = await readEditableFile(file("CLAUDE.md"));
    const results = await Promise.all([
      codeOf(writeEditableFile(file("CLAUDE.md"), "# Phone\n", loaded.sha256)),
      codeOf(writeEditableFile(file("CLAUDE.md"), "# Mac\n", loaded.sha256)),
    ]);

    expect(results).toEqual(["no error", "file_write_conflict"]);
    expect(readFileSync(join(project, "CLAUDE.md"), "utf-8")).toBe("# Phone\n");
  });

  it("refuses read-only and hard-linked files", async () => {
    const loaded = await readEditableFile(file("CLAUDE.md"));
    chmodSync(join(project, "CLAUDE.md"), 0o444);
    expect(
      await codeOf(
        writeEditableFile(file("CLAUDE.md"), "# New\n", loaded.sha256),
      ),
    ).toBe("file_edit_read_only");
    expect(
      await codeOf(resolveEditableFile(project, "CLAUDE.md", scope())),
    ).toBe("file_edit_read_only");
    chmodSync(join(project, "CLAUDE.md"), 0o644);

    linkSync(join(project, "CLAUDE.md"), join(outside, "linked.md"));
    expect(
      await codeOf(
        writeEditableFile(file("CLAUDE.md"), "# New\n", loaded.sha256),
      ),
    ).toBe("file_edit_read_only");
    expect(readFileSync(join(outside, "linked.md"), "utf-8")).toBe("# Rules\n");
  });

  it("reports a file that outgrew the limit as a conflict without reading it", async () => {
    const loaded = await readEditableFile(file("CLAUDE.md"));
    writeFileSync(
      join(project, "CLAUDE.md"),
      Buffer.alloc(FILE_EDIT_MAX_BYTES + 1, "a"),
    );
    expect(
      await codeOf(
        writeEditableFile(file("CLAUDE.md"), "# New\n", loaded.sha256),
      ),
    ).toBe("file_write_conflict");
  });
});
