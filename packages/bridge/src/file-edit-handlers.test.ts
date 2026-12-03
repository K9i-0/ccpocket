import { afterEach, beforeEach, describe, expect, it } from "vitest";
import {
  mkdirSync,
  mkdtempSync,
  readFileSync,
  realpathSync,
  rmSync,
  writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import type { WebSocket } from "ws";
import { sha256Hex } from "./file-edit.js";
import {
  handleReadFileForEdit,
  handleWriteFile,
} from "./websocket/handlers/files.js";
import type { BridgeWebSocketServer } from "./websocket.js";

let base: string;
let project: string;
let worktree: string;
let sent: Record<string, unknown>[];

interface Known {
  workspaces?: string[];
  history?: string[];
  sessions?: { projectPath: string; worktreePath?: string }[];
  allowedDirs?: string[];
  readOnlyDirs?: string[];
}

function server(known: Known): BridgeWebSocketServer {
  return {
    workspaceStore: {
      listProjects: () => (known.workspaces ?? []).map((root) => ({
        rootPaths: [root],
      })),
    },
    projectHistory: { getProjects: () => known.history ?? [] },
    sessionManager: { list: () => known.sessions ?? [] },
    platform: process.platform,
    allowedDirs: known.allowedDirs ?? [base],
    readOnlyDirs: known.readOnlyDirs ?? [],
    send: (_ws: WebSocket, message: Record<string, unknown>) => {
      sent.push(message);
    },
  } as unknown as BridgeWebSocketServer;
}

const ws = {} as WebSocket;

async function read(known: Known, projectPath: string, filePath: string) {
  await handleReadFileForEdit(
    server(known),
    { type: "read_file_for_edit", projectPath, filePath, requestId: "r1" },
    ws,
  );
  return sent.at(-1)!;
}

async function write(
  known: Known,
  projectPath: string,
  filePath: string,
  content: string,
  baseSha256: string,
) {
  await handleWriteFile(
    server(known),
    {
      type: "write_file",
      projectPath,
      filePath,
      content,
      baseSha256,
      requestId: "w1",
    },
    ws,
  );
  return sent.at(-1)!;
}

beforeEach(() => {
  sent = [];
  base = realpathSync(mkdtempSync(join(tmpdir(), "file-edit-handlers-")));
  project = join(base, "app");
  worktree = join(base, "app-worktrees", "feature");
  mkdirSync(project, { recursive: true });
  mkdirSync(worktree, { recursive: true });
  writeFileSync(join(project, "CLAUDE.md"), "# Rules\n");
  writeFileSync(join(worktree, "CLAUDE.md"), "# Worktree\n");
});

afterEach(() => {
  rmSync(base, { recursive: true, force: true });
});

describe("read_file_for_edit / write_file", () => {
  it("reads and saves a file of a workspace project", async () => {
    const known = { workspaces: [project] };

    const loaded = await read(known, project, "CLAUDE.md");
    expect(loaded).toEqual({
      type: "file_edit_content",
      projectPath: project,
      requestId: "r1",
      filePath: "CLAUDE.md",
      content: "# Rules\n",
      sha256: sha256Hex(Buffer.from("# Rules\n")),
      sizeBytes: 8,
    });

    const saved = await write(
      known,
      project,
      "CLAUDE.md",
      "# New\n",
      loaded.sha256 as string,
    );
    expect(saved).toEqual({
      type: "write_file_result",
      projectPath: project,
      requestId: "w1",
      filePath: "CLAUDE.md",
      sha256: sha256Hex(Buffer.from("# New\n")),
      sizeBytes: 6,
    });
    expect(readFileSync(join(project, "CLAUDE.md"), "utf-8")).toBe("# New\n");
  });

  it("knows projects from history and from sessions, including worktrees", async () => {
    expect((await read({ history: [project] }, project, "CLAUDE.md")).error)
      .toBeUndefined();
    const sessions = [{ projectPath: project, worktreePath: worktree }];
    expect((await read({ sessions }, project, "CLAUDE.md")).error)
      .toBeUndefined();
    expect((await read({ sessions }, worktree, "CLAUDE.md")).content).toBe(
      "# Worktree\n",
    );
  });

  it("refuses a folder that is not a project of this Bridge", async () => {
    const known = { workspaces: [project] };

    const loaded = await read(known, worktree, "CLAUDE.md");
    expect(loaded.errorCode).toBe("file_edit_not_allowed");
    expect(loaded.content).toBe("");
    expect(loaded.sha256).toBeUndefined();

    const saved = await write(
      known,
      worktree,
      "CLAUDE.md",
      "# Hacked\n",
      sha256Hex(Buffer.from("# Worktree\n")),
    );
    expect(saved.errorCode).toBe("file_edit_not_allowed");
    expect(saved.sha256).toBeUndefined();
    expect(readFileSync(join(worktree, "CLAUDE.md"), "utf-8")).toBe(
      "# Worktree\n",
    );
  });

  it("refuses a project outside the allowed directories, read-only ones too", async () => {
    const elsewhere = join(base, "elsewhere");
    const loaded = await read(
      {
        workspaces: [project],
        allowedDirs: [elsewhere],
        readOnlyDirs: [project],
      },
      project,
      "CLAUDE.md",
    );
    expect(loaded.errorCode).toBe("file_edit_not_allowed");
  });

  it("reports a conflict with the hash on disk and writes nothing", async () => {
    const known = { workspaces: [project] };
    const loaded = await read(known, project, "CLAUDE.md");
    writeFileSync(join(project, "CLAUDE.md"), "# Agent\n");

    const saved = await write(
      known,
      project,
      "CLAUDE.md",
      "# Mine\n",
      loaded.sha256 as string,
    );

    expect(saved.errorCode).toBe("file_write_conflict");
    expect(saved.currentSha256).toBe(sha256Hex(Buffer.from("# Agent\n")));
    expect(saved.sha256).toBeUndefined();
    expect(readFileSync(join(project, "CLAUDE.md"), "utf-8")).toBe("# Agent\n");
  });

  it("answers a missing file with the request's metadata", async () => {
    const loaded = await read({ workspaces: [project] }, project, "nope.md");
    expect(loaded).toMatchObject({
      type: "file_edit_content",
      projectPath: project,
      requestId: "r1",
      filePath: "nope.md",
      errorCode: "file_edit_not_found",
    });
  });
});
