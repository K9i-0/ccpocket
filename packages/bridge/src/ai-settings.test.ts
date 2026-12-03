import { afterEach, beforeEach, describe, expect, it } from "vitest";
import {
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
import { sha256Hex } from "./file-edit.js";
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
    const roots = await listAiSettings(home, process.platform);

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
    const [root] = await listAiSettings(home, process.platform);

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

  it("skips tools that are not installed", async () => {
    rmSync(codex, { recursive: true });
    const roots = await listAiSettings(home, process.platform);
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
  it("rules on real paths", async () => {
    const roots = await resolveAiSettingsRoots(home);
    const rule = (path: string) =>
      aiSettingsRuleFor(path, roots, process.platform);

    expect(rule(join(claude, "CLAUDE.md"))).toBe("allowed");
    expect(rule(join(claude, "skills", "a", "b", "c.md"))).toBe("allowed");
    expect(rule(claude)).toBe("denied");
    expect(rule(join(claude, "skills"))).toBe("denied");
    expect(rule(join(claude, ".credentials.json"))).toBe("denied");
    expect(rule(join(claude, "projects", "p", "session.jsonl"))).toBe("denied");
    expect(rule(join(claude, "skills", "a", "credentials.json"))).toBe(
      "denied",
    );
    expect(rule(join(claude, "skills", "CLAUDE.md", "x"))).toBe("allowed");
    expect(rule(join(claude, "CLAUDE.md", "x"))).toBe("denied");
    expect(rule(join(codex, "auth.json"))).toBe("denied");
    expect(rule(join(home, "notes.md"))).toBe("outside");
    expect(rule(join(home, ".claude-other", "CLAUDE.md"))).toBe("outside");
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
