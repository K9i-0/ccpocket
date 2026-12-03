import { afterEach, beforeEach, describe, expect, it } from "vitest";
import {
  chmodSync,
  mkdirSync,
  mkdtempSync,
  readFileSync,
  realpathSync,
  rmSync,
  symlinkSync,
  writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import type { WebSocket } from "ws";
import {
  AI_SETTINGS_MAX_FILES_PER_GROUP,
  aiSettingsRuleFor,
  listAiSettings,
  resolveAiSettingsRoots,
} from "./ai-settings.js";
import {
  readEditableFile,
  resolveEditableFile,
  sha256Hex,
  writeEditableFile,
} from "./file-edit.js";
import {
  handleListAiSettings,
  handleReadFileForEdit,
  handleWriteFile,
} from "./websocket/handlers/files.js";
import type { BridgeWebSocketServer } from "./websocket.js";

let base: string;
let home: string;
let claude: string;
let codex: string;
let agents: string;
let sent: Record<string, unknown>[];

function put(path: string, text = "x\n"): void {
  mkdirSync(join(path, ".."), { recursive: true });
  writeFileSync(path, text);
}

beforeEach(() => {
  sent = [];
  base = realpathSync(mkdtempSync(join(tmpdir(), "ai-settings-")));
  home = join(base, "home");
  claude = join(home, ".claude");
  codex = join(home, ".codex");
  agents = join(home, ".agents");
  put(join(claude, "CLAUDE.md"), "# Global\n");
  put(join(claude, "settings.json"), "{}\n");
  put(join(claude, ".credentials.json"), "secret\n");
  put(join(claude, "history.jsonl"), "{}\n");
  put(join(claude, "projects", "p", "session.jsonl"), "{}\n");
  put(join(claude, "skills", "review", "SKILL.md"), "# Review\n");
  put(join(claude, "skills", "review", ".env"), "TOKEN=1\n");
  put(join(claude, "skills", "review", ".git", "config"), "[core]\n");
  put(join(claude, "hooks", "notify.sh"), "#!/bin/sh\n");
  put(join(codex, "config.toml"), 'model = "x"\n');
  put(join(codex, "AGENTS.md"), "# Agents\n");
  put(join(codex, "auth.json"), "secret\n");
  put(join(codex, ".codex-global-state.json"), "{}\n");
  put(join(agents, "skills", "sfx", "SKILL.md"), "# SFX\n");
  put(join(agents, ".skill-lock.json"), "{}\n");
  // A skill shared between tools, and one kept in an unrelated checkout.
  symlinkSync(join(agents, "skills", "sfx"), join(claude, "skills", "sfx"));
  put(join(base, "elsewhere", "skill", "SKILL.md"), "# Elsewhere\n");
  symlinkSync(
    join(base, "elsewhere", "skill"),
    join(claude, "skills", "elsewhere"),
  );
});

afterEach(() => {
  rmSync(base, { recursive: true, force: true });
});

/** A Bridge whose projects are confined to `allowed`, away from the home. */
function server(options: { history?: string[]; allowed?: string[] } = {}) {
  return {
    workspaceStore: { listProjects: () => [] },
    projectHistory: { getProjects: () => options.history ?? [] },
    sessionManager: { list: () => [] },
    platform: process.platform,
    allowedDirs: options.allowed ?? [join(base, "workspace")],
    readOnlyDirs: [],
    editHomeDirForTest: home,
    send: (_ws: WebSocket, message: Record<string, unknown>) => {
      sent.push(message);
    },
  } as unknown as BridgeWebSocketServer;
}

const ws = {} as WebSocket;

async function read(
  root: string,
  filePath: string,
  kind: "project" | "ai_settings" | undefined = "ai_settings",
  bridge = server(),
) {
  await handleReadFileForEdit(
    bridge,
    {
      type: "read_file_for_edit",
      projectPath: root,
      filePath,
      requestId: "r",
      ...(kind ? { kind } : {}),
    },
    ws,
  );
  return sent.at(-1)!;
}

describe("listAiSettings", () => {
  it("lists hand-written settings and nothing else", async () => {
    const roots = await listAiSettings(home);

    expect(roots).toEqual([
      {
        id: "claude",
        path: claude,
        files: [
          "CLAUDE.md",
          "settings.json",
          "hooks/notify.sh",
          "skills/review/SKILL.md",
          "skills/sfx/SKILL.md",
        ],
      },
      { id: "codex", path: codex, files: ["config.toml", "AGENTS.md"] },
      { id: "agents", path: agents, files: ["skills/sfx/SKILL.md"] },
    ]);
  });

  it("caps one large skill without hiding the others", async () => {
    for (let i = 0; i < AI_SETTINGS_MAX_FILES_PER_GROUP + 5; i += 1) {
      put(join(claude, "skills", "big", "references", `r${i}.md`));
    }
    put(join(claude, "skills", "big", "SKILL.md"), "# Big\n");
    put(
      join(claude, "skills", "big", "zz-huge.md"),
      "a".repeat(1024 * 1024 + 1),
    );
    const [root] = await listAiSettings(home);

    expect(root.truncated).toBe(true);
    // The skill's own file is listed before its references run out the cap.
    expect(root.files).toContain("skills/big/SKILL.md");
    expect(root.files).not.toContain("skills/big/zz-huge.md");
    expect(
      root.files.filter((file) => file.startsWith("skills/big/")).length,
    ).toBe(AI_SETTINGS_MAX_FILES_PER_GROUP);
    expect(root.files).toContain("skills/review/SKILL.md");
    expect(root.files).toContain("hooks/notify.sh");
  });

  it("does not walk a link back into the tree twice", async () => {
    symlinkSync(
      join(claude, "skills", "review"),
      join(claude, "skills", "review", "self"),
    );
    const [root] = await listAiSettings(home);
    expect(
      root.files.filter((file) => file.endsWith("review/SKILL.md")),
    ).toEqual(["skills/review/SKILL.md"]);
    expect(root.files.some((file) => file.includes("/self/"))).toBe(false);
  });

  it("leaves out files the editor would refuse", async () => {
    put(join(claude, "skills", "review", "token.json"));
    put(join(claude, "skills", "review", "locked.md"));
    chmodSync(join(claude, "skills", "review", "locked.md"), 0o444);
    put(join(claude, "skills", "huge.md"), "a".repeat(1024 * 1024 + 1));
    const [root] = await listAiSettings(home);

    expect(root.files).not.toContain("skills/review/token.json");
    expect(root.files).not.toContain("skills/review/locked.md");
    expect(root.files).not.toContain("skills/huge.md");
  });

  it("skips tools that are not installed", async () => {
    rmSync(codex, { recursive: true });
    const roots = await listAiSettings(home);
    expect(roots.map((root) => root.id)).toEqual(["claude", "agents"]);
  });

  it("answers the list message", async () => {
    await handleListAiSettings(
      server(),
      { type: "list_ai_settings", requestId: "l1" },
      ws,
    );
    expect(sent.at(-1)).toMatchObject({
      type: "ai_settings_list",
      requestId: "l1",
    });
    expect((sent.at(-1)!.roots as unknown[]).length).toBe(3);
  });
});

describe("aiSettingsRuleFor", () => {
  it("rules on existing paths", async () => {
    put(join(claude, "skills", "a", "b", "c.md"));
    put(join(claude, "skills", "a", "credentials.json"));
    put(join(claude, "skills", "a", "token.json"));
    put(join(claude, "skills", "a", "client_secret.json"));
    put(join(claude, "skills", "a", "key.pem"));
    put(join(claude, "skills", "a", ".npmrc"));
    put(join(claude, "skills", "a", "auth.md"));
    put(join(claude, "skills", "a", "author.json"));
    put(join(home, "notes.md"));
    put(join(home, ".claude-other", "CLAUDE.md"));
    const roots = await resolveAiSettingsRoots(home);
    const rule = (path: string) => aiSettingsRuleFor(path, roots);

    expect(await rule(join(claude, "CLAUDE.md"))).toBe("allowed");
    expect(await rule(join(claude, "skills", "a", "b", "c.md"))).toBe(
      "allowed",
    );
    expect(await rule(claude)).toBe("denied");
    expect(await rule(join(claude, "skills"))).toBe("denied");
    expect(await rule(join(claude, ".credentials.json"))).toBe("denied");
    expect(await rule(join(claude, "projects", "p", "session.jsonl"))).toBe(
      "denied",
    );
    for (const name of [
      "credentials.json",
      "token.json",
      "client_secret.json",
      "key.pem",
      ".npmrc",
    ]) {
      expect(await rule(join(claude, "skills", "a", name))).toBe("denied");
    }
    // Prose about a topic, and a word that merely contains one.
    expect(await rule(join(claude, "skills", "a", "auth.md"))).toBe("allowed");
    expect(await rule(join(claude, "skills", "a", "author.json"))).toBe(
      "allowed",
    );
    expect(await rule(join(codex, "auth.json"))).toBe("denied");
    expect(await rule(join(home, "notes.md"))).toBe("outside");
    expect(await rule(join(home, ".claude-other", "CLAUDE.md"))).toBe(
      "outside",
    );
  });

  it("recognizes a settings folder under another spelling of its path", async () => {
    // Stands in for spellings `realpath` keeps, such as macOS
    // `/System/Volumes/Data/...`: the rule must not depend on the string.
    const roots = (await resolveAiSettingsRoots(home)).map((root) => ({
      ...root,
      path: "/elsewhere",
      canonicalPath: "/elsewhere",
    }));
    expect(
      await aiSettingsRuleFor(join(claude, ".credentials.json"), roots),
    ).toBe("denied");
    expect(await aiSettingsRuleFor(join(claude, "CLAUDE.md"), roots)).toBe(
      "allowed",
    );
  });

  it("follows the folder a tool was moved to", async () => {
    const moved = join(base, "moved-codex");
    put(join(moved, "config.toml"));
    put(join(moved, "auth.json"));
    const roots = await resolveAiSettingsRoots(home, { CODEX_HOME: moved });

    expect(roots.find((root) => root.id === "codex")?.path).toBe(moved);
    expect(await aiSettingsRuleFor(join(moved, "auth.json"), roots)).toBe(
      "denied",
    );
    expect(await aiSettingsRuleFor(join(moved, "config.toml"), roots)).toBe(
      "allowed",
    );
  });
});

describe("editing AI settings", () => {
  it("reads and saves a listed file outside the allowed directories", async () => {
    const loaded = await read(claude, "CLAUDE.md");
    expect(loaded.content).toBe("# Global\n");

    await handleWriteFile(
      server(),
      {
        type: "write_file",
        projectPath: claude,
        filePath: "CLAUDE.md",
        kind: "ai_settings",
        content: "# Edited\n",
        baseSha256: loaded.sha256 as string,
        requestId: "w",
      },
      ws,
    );
    expect(sent.at(-1)).toMatchObject({
      type: "write_file_result",
      sha256: sha256Hex(Buffer.from("# Edited\n")),
    });
    expect(readFileSync(join(claude, "CLAUDE.md"), "utf-8")).toBe("# Edited\n");
  });

  it("follows a link into another settings folder", async () => {
    expect((await read(claude, "skills/sfx/SKILL.md")).content).toBe("# SFX\n");
  });

  it.each([
    [".credentials.json"],
    ["history.jsonl"],
    ["projects/p/session.jsonl"],
    ["skills/review/.env"],
    ["skills/review/.git/config"],
    ["skills/elsewhere/SKILL.md"],
    ["skills/../.credentials.json"],
    ["../notes.md"],
    ["skills"],
  ])("refuses %s", async (filePath) => {
    put(join(home, "notes.md"));
    const answer = await read(claude, filePath);
    expect(answer.errorCode).toMatch(/^file_edit_not_(allowed|file)$/);
    expect(answer.content).toBe("");
  });

  it("refuses Codex credentials and state", async () => {
    expect((await read(codex, "auth.json")).errorCode).toBe(
      "file_edit_not_allowed",
    );
    expect((await read(codex, ".codex-global-state.json")).errorCode).toBe(
      "file_edit_not_allowed",
    );
    expect((await read(agents, ".skill-lock.json")).errorCode).toBe(
      "file_edit_not_allowed",
    );
  });

  it("refuses a folder that is not a settings folder", async () => {
    put(join(home, "work", "CLAUDE.md"));
    expect((await read(join(home, "work"), "CLAUDE.md")).errorCode).toBe(
      "file_edit_not_allowed",
    );
    expect((await read(home, ".claude/CLAUDE.md")).errorCode).toBe(
      "file_edit_not_allowed",
    );
  });

  it("applies the same list when the settings folder is also a project", async () => {
    const bridge = server({ history: [claude], allowed: [home] });

    expect(
      (await read(claude, ".credentials.json", "project", bridge)).errorCode,
    ).toBe("file_edit_not_allowed");
    expect(
      (await read(claude, "history.jsonl", undefined, bridge)).errorCode,
    ).toBe("file_edit_not_allowed");
    expect((await read(claude, "CLAUDE.md", "project", bridge)).content).toBe(
      "# Global\n",
    );
  });

  it("stops when a folder is swapped for a link after the check", async () => {
    put(join(claude, "skills", "s1", "history.jsonl"), "skill\n");
    const file = await resolveEditableFile(
      claude,
      "skills/s1/history.jsonl",
      {
        knownRoots: [],
        homeDir: home,
        platform: process.platform,
        isAllowed: () => true,
        aiSettingsRoots: await resolveAiSettingsRoots(home),
      },
      "ai_settings",
    );
    rmSync(join(claude, "skills", "s1"), { recursive: true });
    symlinkSync(claude, join(claude, "skills", "s1"));

    await expect(readEditableFile(file)).rejects.toMatchObject({
      code: "file_edit_not_allowed",
    });
    await expect(
      writeEditableFile(file, "x\n", sha256Hex(Buffer.from("{}\n"))),
    ).rejects.toMatchObject({ code: "file_edit_not_allowed" });
    expect(readFileSync(join(claude, "history.jsonl"), "utf-8")).toBe("{}\n");
  });

  it("keeps a project elsewhere from reaching settings through a link", async () => {
    const project = join(home, "work", "app");
    mkdirSync(project, { recursive: true });
    symlinkSync(join(codex, "auth.json"), join(project, "notes.json"));
    const bridge = server({ history: [project], allowed: [home] });

    expect(
      (await read(project, "notes.json", "project", bridge)).errorCode,
    ).toBe("file_edit_not_allowed");
  });
});
