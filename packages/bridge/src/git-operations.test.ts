import { describe, it, expect, beforeEach, afterEach } from "vitest";
import { join } from "node:path";
import {
  existsSync,
  mkdirSync,
  readFileSync,
  rmSync,
  symlinkSync,
  writeFileSync,
} from "node:fs";
import { randomUUID } from "node:crypto";
import { tmpdir } from "node:os";
import { execFileSync } from "node:child_process";
import {
  stageFiles,
  stageHunks,
  unstageFiles,
  unstageHunks,
  gitCommit,
  getStagedDiff,
  listGitFiles,
  listGitFilesForClient,
  listFileSystemFiles,
  listProjectFilesAndDirectories,
  listProjectFilesAndDirectoriesForClient,
  listProjectFiles,
  listBranches,
  createBranch,
  checkoutBranch,
  revertFiles,
  revertHunks,
  gitStatus,
  gitLog,
  gitCommitDiff,
} from "./git-operations.js";

// ---- Test Helpers ----

/** Create a temporary git repository with an initial commit. */
function createTempRepo(): string {
  const dir = join(tmpdir(), `git-ops-test-${randomUUID().slice(0, 8)}`);
  mkdirSync(dir, { recursive: true });
  execFileSync("git", ["init"], { cwd: dir });
  execFileSync("git", ["config", "user.email", "test@test.com"], { cwd: dir });
  execFileSync("git", ["config", "user.name", "Test"], { cwd: dir });
  execFileSync("git", ["config", "commit.gpgsign", "false"], { cwd: dir });
  writeFileSync(join(dir, "initial.txt"), "initial\n");
  execFileSync("git", ["add", "."], { cwd: dir });
  execFileSync("git", ["commit", "-m", "initial"], { cwd: dir });
  return dir;
}

/** Register a submodule-style gitlink (mode 160000) in the index. */
function addGitlink(repo: string, path: string): void {
  const head = execFileSync("git", ["rev-parse", "HEAD"], {
    cwd: repo,
    encoding: "utf-8",
  }).trim();
  execFileSync(
    "git",
    ["update-index", "--add", "--cacheinfo", `160000,${head},${path}`],
    { cwd: repo },
  );
}

function createTempProject(): string {
  const dir = join(tmpdir(), `git-ops-fs-test-${randomUUID().slice(0, 8)}`);
  mkdirSync(dir, { recursive: true });
  return dir;
}

function gitCmd(args: string[], cwd: string): string {
  return execFileSync(
    "git",
    ["-c", "core.quotePath=false", ...args],
    { cwd, encoding: "utf-8" },
  ).trim();
}

function createBareRemote(): string {
  const dir = join(tmpdir(), `git-ops-remote-${randomUUID().slice(0, 8)}`);
  mkdirSync(dir, { recursive: true });
  execFileSync("git", ["init", "--bare"], { cwd: dir });
  return dir;
}

// ---- Phase 1: Staging ----

describe("gitStatus", () => {
  let repo: string;

  beforeEach(() => {
    repo = createTempRepo();
  });
  afterEach(() => {
    rmSync(repo, { recursive: true, force: true });
  });

  it("reports clean repositories without uncommitted changes", () => {
    expect(gitStatus(repo)).toEqual({
      hasUncommittedChanges: false,
      stagedCount: 0,
      unstagedCount: 0,
      untrackedCount: 0,
      remoteStatusIncluded: false,
      hasRemoteChanges: false,
      commitsAhead: 0,
      commitsBehind: 0,
      hasUpstream: false,
    });
  });

  it("counts unstaged tracked changes", () => {
    writeFileSync(join(repo, "initial.txt"), "changed\n");

    expect(gitStatus(repo)).toEqual({
      hasUncommittedChanges: true,
      stagedCount: 0,
      unstagedCount: 1,
      untrackedCount: 0,
      remoteStatusIncluded: false,
      hasRemoteChanges: false,
      commitsAhead: 0,
      commitsBehind: 0,
      hasUpstream: false,
    });
  });

  it("counts staged changes", () => {
    writeFileSync(join(repo, "initial.txt"), "changed\n");
    execFileSync("git", ["add", "initial.txt"], { cwd: repo });

    expect(gitStatus(repo)).toEqual({
      hasUncommittedChanges: true,
      stagedCount: 1,
      unstagedCount: 0,
      untrackedCount: 0,
      remoteStatusIncluded: false,
      hasRemoteChanges: false,
      commitsAhead: 0,
      commitsBehind: 0,
      hasUpstream: false,
    });
  });

  it("counts untracked files separately", () => {
    writeFileSync(join(repo, "new.txt"), "new\n");

    expect(gitStatus(repo)).toEqual({
      hasUncommittedChanges: true,
      stagedCount: 0,
      unstagedCount: 0,
      untrackedCount: 1,
      remoteStatusIncluded: false,
      hasRemoteChanges: false,
      commitsAhead: 0,
      commitsBehind: 0,
      hasUpstream: false,
    });
  });

  it("includes pushable commits when remote status is requested", () => {
    const remote = createBareRemote();
    try {
      const current = gitCmd(["rev-parse", "--abbrev-ref", "HEAD"], repo);
      gitCmd(["remote", "add", "origin", remote], repo);
      gitCmd(["push", "-u", "origin", current], repo);
      writeFileSync(join(repo, "ahead.txt"), "ahead\n");
      gitCmd(["add", "ahead.txt"], repo);
      gitCmd(["commit", "-m", "ahead"], repo);

      expect(gitStatus(repo, { includeRemote: true })).toMatchObject({
        remoteStatusIncluded: true,
        hasRemoteChanges: true,
        commitsAhead: 1,
        commitsBehind: 0,
        hasUpstream: true,
        branch: current,
      });
    } finally {
      rmSync(remote, { recursive: true, force: true });
    }
  });

  it("includes pullable commits when remote status is requested", () => {
    const remote = createBareRemote();
    const clone = join(tmpdir(), `git-ops-clone-${randomUUID().slice(0, 8)}`);
    try {
      const current = gitCmd(["rev-parse", "--abbrev-ref", "HEAD"], repo);
      gitCmd(["remote", "add", "origin", remote], repo);
      gitCmd(["push", "-u", "origin", current], repo);
      execFileSync("git", ["clone", "--branch", current, remote, clone]);
      execFileSync("git", ["config", "user.email", "test@test.com"], {
        cwd: clone,
      });
      execFileSync("git", ["config", "user.name", "Test"], { cwd: clone });
      execFileSync("git", ["config", "commit.gpgsign", "false"], { cwd: clone });
      writeFileSync(join(clone, "behind.txt"), "behind\n");
      gitCmd(["add", "behind.txt"], clone);
      gitCmd(["commit", "-m", "behind"], clone);
      gitCmd(["push"], clone);

      expect(gitStatus(repo, { includeRemote: true })).toMatchObject({
        remoteStatusIncluded: true,
        hasRemoteChanges: true,
        commitsAhead: 0,
        commitsBehind: 1,
        hasUpstream: true,
        branch: current,
      });
    } finally {
      rmSync(remote, { recursive: true, force: true });
      rmSync(clone, { recursive: true, force: true });
    }
  });
});

describe("stageFiles", () => {
  let repo: string;

  beforeEach(() => {
    repo = createTempRepo();
  });
  afterEach(() => {
    rmSync(repo, { recursive: true, force: true });
  });

  it("stages specified files into the index", () => {
    writeFileSync(join(repo, "a.txt"), "aaa\n");
    writeFileSync(join(repo, "b.txt"), "bbb\n");

    stageFiles(repo, ["a.txt"]);

    const staged = gitCmd(["diff", "--cached", "--name-only"], repo);
    expect(staged).toBe("a.txt");
  });

  it("stages multiple files at once", () => {
    writeFileSync(join(repo, "a.txt"), "aaa\n");
    writeFileSync(join(repo, "b.txt"), "bbb\n");

    stageFiles(repo, ["a.txt", "b.txt"]);

    const staged = gitCmd(["diff", "--cached", "--name-only"], repo);
    expect(staged.split("\n").sort()).toEqual(["a.txt", "b.txt"]);
  });

  it("throws for non-existent file", () => {
    expect(() => stageFiles(repo, ["nonexistent.txt"])).toThrow();
  });

  it("stages a file with non-ASCII characters in the path", () => {
    mkdirSync(join(repo, "docs"), { recursive: true });
    writeFileSync(join(repo, "docs", "あいう.md"), "hello\n");

    stageFiles(repo, ["docs/あいう.md"]);

    const staged = gitCmd(["diff", "--cached", "--name-only"], repo);
    expect(staged).toBe("docs/あいう.md");
  });

  it("stages a file with spaces in the path", () => {
    mkdirSync(join(repo, "docs"), { recursive: true });
    writeFileSync(join(repo, "docs", "空 白.md"), "hello\n");

    stageFiles(repo, ["docs/空 白.md"]);

    const staged = gitCmd(["diff", "--cached", "--name-only"], repo);
    expect(staged).toBe("docs/空 白.md");
  });
});

describe("stageHunks", () => {
  let repo: string;

  beforeEach(() => {
    repo = createTempRepo();
  });
  afterEach(() => {
    rmSync(repo, { recursive: true, force: true });
  });

  it("stages only the specified hunk from a multi-hunk file", () => {
    // Create a file with multiple separated regions
    const lines: string[] = [];
    for (let i = 0; i < 20; i++) lines.push(`line ${i}`);
    writeFileSync(join(repo, "multi.txt"), lines.join("\n") + "\n");
    execFileSync("git", ["add", "multi.txt"], { cwd: repo });
    execFileSync("git", ["commit", "-m", "add multi"], { cwd: repo });

    // Modify two separated regions to create two hunks
    const modified = [...lines];
    modified[2] = "CHANGED line 2";
    modified[17] = "CHANGED line 17";
    writeFileSync(join(repo, "multi.txt"), modified.join("\n") + "\n");

    // Stage only hunk 0
    stageHunks(repo, [{ file: "multi.txt", hunkIndex: 0 }]);

    // Verify only the first change is staged
    const cachedDiff = gitCmd(["diff", "--cached"], repo);
    expect(cachedDiff).toContain("CHANGED line 2");
    expect(cachedDiff).not.toContain("CHANGED line 17");

    // Verify the second change is still in working tree
    const workDiff = gitCmd(["diff"], repo);
    expect(workDiff).toContain("CHANGED line 17");
  });

  it("stages all requested hunks when multiple specified", () => {
    const lines: string[] = [];
    for (let i = 0; i < 20; i++) lines.push(`line ${i}`);
    writeFileSync(join(repo, "multi.txt"), lines.join("\n") + "\n");
    execFileSync("git", ["add", "multi.txt"], { cwd: repo });
    execFileSync("git", ["commit", "-m", "add multi"], { cwd: repo });

    const modified = [...lines];
    modified[2] = "CHANGED line 2";
    modified[17] = "CHANGED line 17";
    writeFileSync(join(repo, "multi.txt"), modified.join("\n") + "\n");

    stageHunks(repo, [
      { file: "multi.txt", hunkIndex: 0 },
      { file: "multi.txt", hunkIndex: 1 },
    ]);

    const cachedDiff = gitCmd(["diff", "--cached"], repo);
    expect(cachedDiff).toContain("CHANGED line 2");
    expect(cachedDiff).toContain("CHANGED line 17");
  });

  it("throws for out-of-range hunk index", () => {
    writeFileSync(join(repo, "a.txt"), "changed\n");

    // a.txt is untracked, stage it first then modify
    execFileSync("git", ["add", "a.txt"], { cwd: repo });
    execFileSync("git", ["commit", "-m", "add a"], { cwd: repo });
    writeFileSync(join(repo, "a.txt"), "modified\n");

    expect(() => stageHunks(repo, [{ file: "a.txt", hunkIndex: 5 }])).toThrow(
      /out of range/,
    );
  });

  it("stages a hunk from an untracked file", () => {
    const content = Array.from({ length: 12 }, (_, i) => `line ${i}`).join("\n");
    writeFileSync(join(repo, "new.txt"), `${content}\n`);

    stageHunks(repo, [{ file: "new.txt", hunkIndex: 0 }]);

    const cachedDiff = gitCmd(["diff", "--cached", "--", "new.txt"], repo);
    expect(cachedDiff).toContain("new file mode 100644");
    expect(cachedDiff).toContain("+line 0");
  });

  it("stages a hunk from an untracked file with non-ASCII path", () => {
    mkdirSync(join(repo, "docs"), { recursive: true });
    const content = Array.from({ length: 12 }, (_, i) => `line ${i}`).join("\n");
    writeFileSync(join(repo, "docs", "あいう.md"), `${content}\n`);

    stageHunks(repo, [{ file: "docs/あいう.md", hunkIndex: 0 }]);

    const cachedDiff = gitCmd(["diff", "--cached", "--", "docs/あいう.md"], repo);
    expect(cachedDiff).toContain("new file mode 100644");
    expect(cachedDiff).toContain("+++ b/docs/あいう.md");
  });

  it("preserves trailing whitespace on the last changed line", () => {
    writeFileSync(join(repo, "ws.txt"), "first\nlast\n");
    execFileSync("git", ["add", "ws.txt"], { cwd: repo });
    execFileSync("git", ["commit", "-m", "add ws"], { cwd: repo });
    writeFileSync(join(repo, "ws.txt"), "first\nlast   \n");

    stageHunks(repo, [{ file: "ws.txt", hunkIndex: 0 }]);

    const staged = execFileSync("git", ["show", ":ws.txt"], {
      cwd: repo,
      encoding: "utf-8",
    });
    expect(staged).toBe("first\nlast   \n");
    expect(gitCmd(["diff", "--", "ws.txt"], repo)).toBe("");

    unstageHunks(repo, [{ file: "ws.txt", hunkIndex: 0 }]);
    expect(gitCmd(["diff", "--cached", "--", "ws.txt"], repo)).toBe("");

    revertHunks(repo, [{ file: "ws.txt", hunkIndex: 0 }]);
    expect(readFileSync(join(repo, "ws.txt"), "utf-8")).toBe("first\nlast\n");
  });
});

describe("unstageFiles", () => {
  let repo: string;

  beforeEach(() => {
    repo = createTempRepo();
  });
  afterEach(() => {
    rmSync(repo, { recursive: true, force: true });
  });

  it("removes staged files from the index", () => {
    writeFileSync(join(repo, "a.txt"), "aaa\n");
    execFileSync("git", ["add", "a.txt"], { cwd: repo });

    unstageFiles(repo, ["a.txt"]);

    const staged = gitCmd(["diff", "--cached", "--name-only"], repo);
    expect(staged).toBe("");
  });

  it("is safe when file is not staged", () => {
    // Should not throw for an already-unstaged tracked file
    expect(() => unstageFiles(repo, ["initial.txt"])).not.toThrow();
  });
});

describe("unstageHunks", () => {
  let repo: string;

  beforeEach(() => {
    repo = createTempRepo();
  });
  afterEach(() => {
    rmSync(repo, { recursive: true, force: true });
  });

  it("unstages only the specified hunk", () => {
    const lines: string[] = [];
    for (let i = 0; i < 20; i++) lines.push(`line ${i}`);
    writeFileSync(join(repo, "multi.txt"), lines.join("\n") + "\n");
    execFileSync("git", ["add", "multi.txt"], { cwd: repo });
    execFileSync("git", ["commit", "-m", "add multi"], { cwd: repo });

    const modified = [...lines];
    modified[2] = "CHANGED line 2";
    modified[17] = "CHANGED line 17";
    writeFileSync(join(repo, "multi.txt"), modified.join("\n") + "\n");
    execFileSync("git", ["add", "multi.txt"], { cwd: repo });

    unstageHunks(repo, [{ file: "multi.txt", hunkIndex: 0 }]);

    const cachedDiff = gitCmd(["diff", "--cached"], repo);
    expect(cachedDiff).not.toContain("CHANGED line 2");
    expect(cachedDiff).toContain("CHANGED line 17");

    const workDiff = gitCmd(["diff"], repo);
    expect(workDiff).toContain("CHANGED line 2");
    expect(workDiff).not.toContain("CHANGED line 17");
  });

  it("throws for out-of-range hunk index", () => {
    writeFileSync(join(repo, "a.txt"), "changed\n");
    execFileSync("git", ["add", "a.txt"], { cwd: repo });
    execFileSync("git", ["commit", "-m", "add a"], { cwd: repo });
    writeFileSync(join(repo, "a.txt"), "modified\n");
    execFileSync("git", ["add", "a.txt"], { cwd: repo });

    expect(() => unstageHunks(repo, [{ file: "a.txt", hunkIndex: 5 }])).toThrow(
      /out of range/,
    );
  });
});

describe("revertHunks", () => {
  let repo: string;

  beforeEach(() => {
    repo = createTempRepo();
  });
  afterEach(() => {
    rmSync(repo, { recursive: true, force: true });
  });

  it("reverts only the specified working-tree hunk", () => {
    const lines: string[] = [];
    for (let i = 0; i < 20; i++) lines.push(`line ${i}`);
    writeFileSync(join(repo, "multi.txt"), lines.join("\n") + "\n");
    execFileSync("git", ["add", "multi.txt"], { cwd: repo });
    execFileSync("git", ["commit", "-m", "add multi"], { cwd: repo });

    const modified = [...lines];
    modified[2] = "CHANGED line 2";
    modified[17] = "CHANGED line 17";
    writeFileSync(join(repo, "multi.txt"), modified.join("\n") + "\n");

    revertHunks(repo, [{ file: "multi.txt", hunkIndex: 1 }]);

    const workDiff = gitCmd(["diff"], repo);
    expect(workDiff).toContain("CHANGED line 2");
    expect(workDiff).not.toContain("CHANGED line 17");
  });

  it("throws for out-of-range hunk index", () => {
    writeFileSync(join(repo, "a.txt"), "changed\n");
    execFileSync("git", ["add", "a.txt"], { cwd: repo });
    execFileSync("git", ["commit", "-m", "add a"], { cwd: repo });
    writeFileSync(join(repo, "a.txt"), "modified\n");

    expect(() => revertHunks(repo, [{ file: "a.txt", hunkIndex: 5 }])).toThrow(
      /out of range/,
    );
  });

  it("reverts a hunk from an untracked file", () => {
    const lines: string[] = [];
    for (let i = 0; i < 20; i++) lines.push(`line ${i}`);
    writeFileSync(join(repo, "new.txt"), lines.join("\n") + "\n");

    revertHunks(repo, [{ file: "new.txt", hunkIndex: 0 }]);

    expect(existsSync(join(repo, "new.txt"))).toBe(false);
    expect(gitCmd(["status", "--short"], repo)).toBe("");
  });
});

describe("revertFiles", () => {
  let repo: string;

  beforeEach(() => {
    repo = createTempRepo();
  });
  afterEach(() => {
    rmSync(repo, { recursive: true, force: true });
  });

  it("reverts tracked file changes", () => {
    writeFileSync(join(repo, "initial.txt"), "changed\n");

    revertFiles(repo, ["initial.txt"]);

    expect(gitCmd(["diff", "--name-only"], repo)).toBe("");
    expect(gitCmd(["show", "HEAD:initial.txt"], repo)).toBe(
      readFileSync(join(repo, "initial.txt"), "utf-8").trim(),
    );
  });

  it("removes untracked files", () => {
    writeFileSync(join(repo, "new.txt"), "new\n");

    revertFiles(repo, ["new.txt"]);

    expect(existsSync(join(repo, "new.txt"))).toBe(false);
    expect(gitCmd(["status", "--short"], repo)).toBe("");
  });

  it("handles tracked and untracked files together", () => {
    writeFileSync(join(repo, "initial.txt"), "changed\n");
    writeFileSync(join(repo, "new.txt"), "new\n");

    revertFiles(repo, ["initial.txt", "new.txt"]);

    expect(gitCmd(["diff", "--name-only"], repo)).toBe("");
    expect(existsSync(join(repo, "new.txt"))).toBe(false);
    expect(gitCmd(["status", "--short"], repo)).toBe("");
  });
});

// ---- Phase 2: Commit / Status ----

describe("gitCommit", () => {
  let repo: string;

  beforeEach(() => {
    repo = createTempRepo();
  });
  afterEach(() => {
    rmSync(repo, { recursive: true, force: true });
  });

  it("creates a commit and returns hash + message", () => {
    writeFileSync(join(repo, "new.txt"), "hello\n");
    execFileSync("git", ["add", "new.txt"], { cwd: repo });

    const result = gitCommit(repo, "feat: add new file");

    expect(result.hash).toMatch(/^[0-9a-f]+$/);
    expect(result.message).toBe("feat: add new file");

    // Verify commit exists in log
    const log = gitCmd(["log", "--oneline", "-1"], repo);
    expect(log).toContain("feat: add new file");
  });

  it("throws when nothing is staged", () => {
    expect(() => gitCommit(repo, "empty commit")).toThrow(/Nothing to commit/);
  });
});

describe("getStagedDiff", () => {
  let repo: string;

  beforeEach(() => {
    repo = createTempRepo();
  });
  afterEach(() => {
    rmSync(repo, { recursive: true, force: true });
  });

  it("returns only staged changes", () => {
    writeFileSync(join(repo, "initial.txt"), "staged\n");
    execFileSync("git", ["add", "initial.txt"], { cwd: repo });
    writeFileSync(join(repo, "other.txt"), "unstaged\n");

    const diff = getStagedDiff(repo);

    expect(diff).toContain("+++ b/initial.txt");
    expect(diff).not.toContain("other.txt");
  });

  it("returns empty string for clean repo", () => {
    expect(getStagedDiff(repo)).toBe("");
  });

  it("returns an unescaped diff for non-ASCII paths", () => {
    mkdirSync(join(repo, "docs"), { recursive: true });
    writeFileSync(join(repo, "docs", "あいう.md"), "hello\n");
    execFileSync("git", ["add", "docs/あいう.md"], { cwd: repo });

    const diff = getStagedDiff(repo);

    expect(diff).toContain("diff --git a/docs/あいう.md b/docs/あいう.md");
    expect(diff).not.toContain("\\343\\201");
  });

  it("returns an unescaped diff for paths with spaces", () => {
    mkdirSync(join(repo, "docs"), { recursive: true });
    writeFileSync(join(repo, "docs", "空 白.md"), "hello\n");
    execFileSync("git", ["add", "docs/空 白.md"], { cwd: repo });

    const diff = getStagedDiff(repo);

    expect(diff).toContain("diff --git a/docs/空 白.md b/docs/空 白.md");
    expect(diff).not.toContain("\\347\\251\\272");
  });
});

describe("listGitFiles", () => {
  let repo: string;

  beforeEach(() => {
    repo = createTempRepo();
    execFileSync("git", ["config", "core.quotePath", "true"], { cwd: repo });
  });
  afterEach(() => {
    rmSync(repo, { recursive: true, force: true });
  });

  it("returns unescaped tracked and untracked non-ASCII paths", () => {
    mkdirSync(join(repo, "docs"), { recursive: true });
    writeFileSync(join(repo, "docs", "あいう.md"), "hello\n");
    writeFileSync(join(repo, "docs", "空 白.md"), "space\n");
    execFileSync("git", ["add", "docs/あいう.md"], { cwd: repo });

    const files = listGitFiles(repo);

    expect(files).toContain("docs/あいう.md");
    expect(files).toContain("docs/空 白.md");
    expect(files.join("\n")).not.toContain("\\343\\201");
    expect(files.join("\n")).not.toContain("\\347\\251");
  });

  it("returns submodules with a trailing slash", async () => {
    addGitlink(repo, "sub");
    writeFileSync(join(repo, "untracked.txt"), "u\n");

    expect(listGitFiles(repo).sort()).toEqual([
      "initial.txt",
      "sub/",
      "untracked.txt",
    ]);
    const result = await listGitFilesForClient(repo, {
      maxEntries: 10,
      maxBytes: 1024,
    });
    expect(result.files.sort()).toEqual(["initial.txt", "sub/", "untracked.txt"]);
  });

  it("lists unmerged paths once", () => {
    const blob = execFileSync("git", ["hash-object", "-w", "--stdin"], {
      cwd: repo,
      input: "x\n",
      encoding: "utf-8",
    }).trim();
    execFileSync("git", ["update-index", "--index-info"], {
      cwd: repo,
      input: [1, 2, 3].map((stage) => `100644 ${blob} ${stage}\tconflict.txt\n`).join(""),
    });

    expect(listGitFiles(repo).filter((f) => f === "conflict.txt")).toHaveLength(1);
  });

  it("keeps paths with embedded newlines intact", () => {
    mkdirSync(join(repo, "docs"), { recursive: true });
    writeFileSync(join(repo, "docs", "line\nbreak.md"), "hello\n");

    const files = listGitFiles(repo);

    expect(files).toContain("docs/line\nbreak.md");
  });

  it("does not mark an exact entry limit as truncated", async () => {
    writeFileSync(join(repo, "a.md"), "a\n");
    writeFileSync(join(repo, "b.md"), "b\n");

    await expect(
      listGitFilesForClient(repo, {
        maxEntries: 3,
        maxBytes: 1024,
      }),
    ).resolves.toMatchObject({
      truncated: false,
      totalFiles: 3,
    });
  });

  it("stops after observing an entry beyond the limit", async () => {
    writeFileSync(join(repo, "a.md"), "a\n");
    writeFileSync(join(repo, "b.md"), "b\n");
    writeFileSync(join(repo, "c.md"), "c\n");

    const result = await listGitFilesForClient(repo, {
      maxEntries: 2,
      maxBytes: 1024,
    });

    expect(result.files).toHaveLength(2);
    expect(result.truncated).toBe(true);
    expect(result.totalFiles).toBeUndefined();
  });

  it("limits serialized UTF-8 file entry bytes", async () => {
    writeFileSync(join(repo, "あ.md"), "a\n");

    const result = await listGitFilesForClient(repo, {
      maxEntries: 10,
      maxBytes: Buffer.byteLength(JSON.stringify("あ.md"), "utf8"),
    });

    expect(result.files).toEqual(["あ.md"]);
    expect(result.truncated).toBe(true);
  });
});

describe("listFileSystemFiles", () => {
  let project: string;

  beforeEach(() => {
    project = createTempProject();
  });

  afterEach(() => {
    rmSync(project, { recursive: true, force: true });
  });

  it("returns relative files for non-git project directories", async () => {
    mkdirSync(join(project, "notes"), { recursive: true });
    mkdirSync(join(project, ".obsidian"), { recursive: true });
    writeFileSync(join(project, "README.md"), "hello\n");
    writeFileSync(join(project, "notes", "today.md"), "note\n");
    writeFileSync(join(project, ".obsidian", "app.json"), "{}\n");

    await expect(listFileSystemFiles(project)).resolves.toEqual([
      ".obsidian/app.json",
      "notes/today.md",
      "README.md",
    ]);
  });

  it("skips generated and cache directories", async () => {
    mkdirSync(join(project, "notes"), { recursive: true });
    mkdirSync(join(project, "node_modules", "pkg"), { recursive: true });
    mkdirSync(join(project, "build"), { recursive: true });
    mkdirSync(join(project, "dist"), { recursive: true });
    mkdirSync(join(project, ".git", "objects"), { recursive: true });
    writeFileSync(join(project, "notes", "today.md"), "note\n");
    writeFileSync(join(project, "node_modules", "pkg", "index.js"), "pkg\n");
    writeFileSync(join(project, "build", "app.js"), "build\n");
    writeFileSync(join(project, "dist", "app.js"), "dist\n");
    writeFileSync(join(project, ".git", "config"), "git\n");

    await expect(listFileSystemFiles(project)).resolves.toEqual([
      "notes/today.md",
    ]);
  });

  it("does not follow symbolic links", async () => {
    mkdirSync(join(project, "target"), { recursive: true });
    writeFileSync(join(project, "target", "secret.md"), "secret\n");
    symlinkSync("target", join(project, "linked-target"), "dir");

    await expect(listFileSystemFiles(project)).resolves.toEqual([
      "target/secret.md",
    ]);
  });

  it("honors max depth and max files", async () => {
    mkdirSync(join(project, "a", "b", "c"), { recursive: true });
    writeFileSync(join(project, "a", "one.md"), "1\n");
    writeFileSync(join(project, "a", "two.md"), "2\n");
    writeFileSync(join(project, "a", "b", "deep.md"), "deep\n");
    writeFileSync(join(project, "a", "b", "c", "too-deep.md"), "deep\n");

    await expect(
      listFileSystemFiles(project, { maxDepth: 2, maxFiles: 2 }),
    ).resolves.toEqual(["a/one.md", "a/two.md"]);
  });
});

describe("listProjectFiles", () => {
  let project: string;

  afterEach(() => {
    if (project) rmSync(project, { recursive: true, force: true });
  });

  it("falls back to filesystem listing for non-git projects", async () => {
    project = createTempProject();
    mkdirSync(join(project, "notes"), { recursive: true });
    writeFileSync(join(project, "notes", "today.md"), "note\n");

    await expect(listProjectFiles(project)).resolves.toEqual([
      "notes/today.md",
    ]);
  });

  it("uses git listing when the project is a git repository", async () => {
    project = createTempRepo();
    writeFileSync(join(project, ".gitignore"), "ignored.log\n");
    writeFileSync(join(project, "tracked.md"), "tracked\n");
    writeFileSync(join(project, "ignored.log"), "ignored\n");
    execFileSync("git", ["add", ".gitignore", "tracked.md"], { cwd: project });

    const files = await listProjectFiles(project);

    expect(files).toContain("tracked.md");
    expect(files).not.toContain("ignored.log");
  });
});

describe("listProjectFilesAndDirectories", () => {
  let project: string;

  afterEach(() => {
    if (project) rmSync(project, { recursive: true, force: true });
  });

  it("adds directory mention candidates with trailing slashes", async () => {
    project = createTempRepo();
    mkdirSync(join(project, "apps", "mobile", "lib"), { recursive: true });
    writeFileSync(join(project, "apps", "mobile", "lib", "main.dart"), "\n");
    writeFileSync(join(project, "README.md"), "\n");
    execFileSync("git", ["add", "."], { cwd: project });

    await expect(listProjectFilesAndDirectories(project)).resolves.toEqual([
      "apps/",
      "apps/mobile/",
      "apps/mobile/lib/",
      "apps/mobile/lib/main.dart",
      "initial.txt",
      "README.md",
    ]);
  });

  it("lists submodules as directory entries", async () => {
    project = createTempRepo();
    addGitlink(project, "vendor/sub");
    writeFileSync(join(project, "README.md"), "\n");

    await expect(listProjectFilesAndDirectories(project)).resolves.toEqual([
      "initial.txt",
      "README.md",
      "vendor/",
      "vendor/sub/",
    ]);

    const result = await listProjectFilesAndDirectoriesForClient(project, {
      maxEntries: 20,
      maxBytes: 4096,
    });
    expect(result.files).toContain("vendor/sub/");
    expect(result.files).not.toContain("vendor/sub");
    expect(result.ignored?.[result.files.indexOf("vendor/sub/")]).toBe(false);
  });

  it("keeps nested untracked repositories as directory entries", async () => {
    project = createTempRepo();
    const nested = join(project, "nested");
    mkdirSync(nested);
    execFileSync("git", ["init", "-q"], { cwd: nested });
    writeFileSync(join(nested, "file.txt"), "x\n");

    const files = await listProjectFilesAndDirectories(project);

    expect(files).toContain("nested/");
    expect(files).not.toContain("nested");
  });

  it("limits client entries after adding directory candidates", async () => {
    project = createTempRepo();
    mkdirSync(join(project, "src", "features"), { recursive: true });
    writeFileSync(join(project, "src", "features", "a.ts"), "a\n");
    writeFileSync(join(project, "src", "features", "b.ts"), "b\n");

    const result = await listProjectFilesAndDirectoriesForClient(project, {
      maxEntries: 3,
      maxBytes: 1024,
    });

    expect(result.files).toHaveLength(3);
    expect(result.truncated).toBe(true);
  });

  it("includes ignored files with aligned ignored metadata", async () => {
    project = createTempRepo();
    writeFileSync(join(project, ".gitignore"), "renders/*.mp4\n");
    mkdirSync(join(project, "renders"), { recursive: true });
    writeFileSync(join(project, "renders", "preview.mp4"), "video\n");

    const result = await listProjectFilesAndDirectoriesForClient(project, {
      maxEntries: 20,
      maxBytes: 4096,
    });

    const fileIndex = result.files.indexOf("renders/preview.mp4");
    expect(fileIndex).toBeGreaterThanOrEqual(0);
    expect(result.ignored?.[fileIndex]).toBe(true);
  });

  it("excludes ignored dependency and generated directories", async () => {
    project = createTempRepo();
    writeFileSync(join(project, ".gitignore"), "Pods/\n.gradle/\n");
    mkdirSync(join(project, "Pods", "Dependency"), { recursive: true });
    mkdirSync(join(project, ".gradle", "cache"), { recursive: true });
    writeFileSync(join(project, "Pods", "Dependency", "source.m"), "pod\n");
    writeFileSync(join(project, ".gradle", "cache", "state.bin"), "cache\n");

    const result = await listProjectFilesAndDirectoriesForClient(project, {
      maxEntries: 20,
      maxBytes: 4096,
    });

    expect(result.files).not.toContain("Pods/Dependency/source.m");
    expect(result.files).not.toContain(".gradle/cache/state.bin");
  });

  it("prioritizes regular files before filling the limit with ignored files", async () => {
    project = createTempRepo();
    writeFileSync(join(project, ".gitignore"), "ignored/\n");
    writeFileSync(join(project, "tracked.txt"), "tracked\n");
    execFileSync("git", ["add", ".gitignore", "tracked.txt"], { cwd: project });
    mkdirSync(join(project, "ignored"), { recursive: true });
    for (let index = 0; index < 20; index++) {
      writeFileSync(
        join(project, "ignored", `${index.toString().padStart(2, "0")}.txt`),
        "ignored\n",
      );
    }

    const result = await listProjectFilesAndDirectoriesForClient(project, {
      maxEntries: 6,
      maxBytes: 4096,
    });

    expect(result.files).toContain("tracked.txt");
    expect(result.files).toContain("ignored/00.txt");
    expect(result.truncated).toBe(true);
  });

  it("keeps files and metadata within the byte limit", async () => {
    project = createTempRepo();
    writeFileSync(join(project, ".gitignore"), "ignored/\n");
    mkdirSync(join(project, "ignored"), { recursive: true });
    for (let index = 0; index < 20; index++) {
      writeFileSync(
        join(project, "ignored", `long-ignored-file-${index}.txt`),
        "ignored\n",
      );
    }

    const maxBytes = 180;
    const result = await listProjectFilesAndDirectoriesForClient(project, {
      maxEntries: 100,
      maxBytes,
    });
    const metadataBytes = Buffer.byteLength(
      JSON.stringify({
        files: result.files,
        ignored: result.ignored,
        modifiedAt: result.modifiedAt,
      }),
      "utf8",
    );

    expect(metadataBytes).toBeLessThanOrEqual(maxBytes);
    expect(result.truncated).toBe(true);
  });

  it("only reads modification times for duplicate basenames", async () => {
    project = createTempRepo();
    mkdirSync(join(project, "old"), { recursive: true });
    mkdirSync(join(project, "new"), { recursive: true });
    writeFileSync(join(project, "old", "script.md"), "old\n");
    writeFileSync(join(project, "new", "script.md"), "new\n");
    writeFileSync(join(project, "unique.md"), "unique\n");

    const result = await listProjectFilesAndDirectoriesForClient(project, {
      maxEntries: 20,
      maxBytes: 4096,
    });

    expect(result.modifiedAt?.["old/script.md"]).toEqual(expect.any(Number));
    expect(result.modifiedAt?.["new/script.md"]).toEqual(expect.any(Number));
    expect(result.modifiedAt?.["unique.md"]).toBeUndefined();
  });

  it("does not truncate an exact filesystem fallback limit", async () => {
    project = createTempProject();
    writeFileSync(join(project, "a.txt"), "a\n");
    writeFileSync(join(project, "b.txt"), "b\n");
    writeFileSync(join(project, "c.txt"), "c\n");

    await expect(
      listProjectFilesAndDirectoriesForClient(project, {
        maxEntries: 3,
        maxBytes: 1024,
      }),
    ).resolves.toEqual({
      files: ["a.txt", "b.txt", "c.txt"],
      truncated: false,
      totalFiles: 3,
      ignored: [false, false, false],
      modifiedAt: {},
    });
  });

  it("reports a truncated filesystem fallback at the depth limit", async () => {
    project = createTempProject();
    mkdirSync(join(project, "a", "b", "c"), { recursive: true });
    writeFileSync(join(project, "a", "b", "c", "deep.txt"), "deep\n");

    await expect(
      listProjectFilesAndDirectoriesForClient(project, {
        maxDepth: 2,
        maxEntries: 10,
        maxBytes: 1024,
      }),
    ).resolves.toEqual({
      files: [],
      truncated: true,
      totalFiles: undefined,
      ignored: [],
      modifiedAt: {},
    });
  });
});

// ---- Phase 3: Branch Operations ----

describe("listBranches", () => {
  let repo: string;

  beforeEach(() => {
    repo = createTempRepo();
    // Create some branches
    execFileSync("git", ["branch", "feat/login"], { cwd: repo });
    execFileSync("git", ["branch", "feat/signup"], { cwd: repo });
    execFileSync("git", ["branch", "fix/bug"], { cwd: repo });
  });
  afterEach(() => {
    rmSync(repo, { recursive: true, force: true });
  });

  it("returns current branch and all branches", () => {
    const result = listBranches(repo);

    expect(result.current).toMatch(/^(main|master)$/);
    expect(result.branches).toContain("feat/login");
    expect(result.branches).toContain("feat/signup");
    expect(result.branches).toContain("fix/bug");
    expect(result.branches.length).toBeGreaterThanOrEqual(4); // main + 3 created
  });

  it("includes ahead/behind status for branches with upstream", () => {
    const remote = createBareRemote();
    try {
      execFileSync("git", ["remote", "add", "origin", remote], { cwd: repo });
      const current = gitCmd(["rev-parse", "--abbrev-ref", "HEAD"], repo);
      execFileSync("git", ["push", "-u", "origin", current], { cwd: repo });

      execFileSync("git", ["checkout", "feat/login"], { cwd: repo });
      execFileSync("git", ["push", "-u", "origin", "feat/login"], { cwd: repo });

      writeFileSync(join(repo, "ahead.txt"), "ahead\n");
      execFileSync("git", ["add", "ahead.txt"], { cwd: repo });
      execFileSync("git", ["commit", "-m", "ahead commit"], { cwd: repo });

      const result = listBranches(repo);
      expect(result.remoteStatusByBranch["feat/login"]).toMatchObject({
        ahead: 1,
        behind: 0,
        hasUpstream: true,
      });
    } finally {
      rmSync(remote, { recursive: true, force: true });
    }
  });

  it("includes diverged ahead and behind status for branches with upstream", () => {
    const remote = createBareRemote();
    const clone = join(tmpdir(), `git-ops-clone-${randomUUID().slice(0, 8)}`);
    try {
      execFileSync("git", ["remote", "add", "origin", remote], { cwd: repo });
      execFileSync("git", ["checkout", "feat/login"], { cwd: repo });
      execFileSync("git", ["push", "-u", "origin", "feat/login"], { cwd: repo });

      writeFileSync(join(repo, "local.txt"), "local\n");
      execFileSync("git", ["add", "local.txt"], { cwd: repo });
      execFileSync("git", ["commit", "-m", "local commit"], { cwd: repo });

      execFileSync("git", ["clone", remote, clone]);
      execFileSync("git", ["config", "user.email", "test@test.com"], { cwd: clone });
      execFileSync("git", ["config", "user.name", "Test"], { cwd: clone });
      execFileSync("git", ["config", "commit.gpgsign", "false"], { cwd: clone });
      execFileSync("git", ["checkout", "feat/login"], { cwd: clone });
      writeFileSync(join(clone, "remote.txt"), "remote\n");
      execFileSync("git", ["add", "remote.txt"], { cwd: clone });
      execFileSync("git", ["commit", "-m", "remote commit"], { cwd: clone });
      execFileSync("git", ["push", "origin", "feat/login"], { cwd: clone });

      execFileSync("git", ["fetch", "origin"], { cwd: repo });

      const result = listBranches(repo);
      expect(result.remoteStatusByBranch["feat/login"]).toMatchObject({
        ahead: 1,
        behind: 1,
        hasUpstream: true,
      });
    } finally {
      rmSync(clone, { recursive: true, force: true });
      rmSync(remote, { recursive: true, force: true });
    }
  });

  it("reports no upstream for branches without tracking", () => {
    const result = listBranches(repo);
    expect(result.remoteStatusByBranch["feat/login"]).toMatchObject({
      ahead: 0,
      behind: 0,
      hasUpstream: false,
    });
  });

  it("does not run per-branch rev-list commands for stale upstream refs", () => {
    execFileSync("git", ["remote", "add", "origin", repo], { cwd: repo });
    execFileSync("git", ["config", "branch.feat/login.remote", "origin"], {
      cwd: repo,
    });
    execFileSync(
      "git",
      ["config", "branch.feat/login.merge", "refs/heads/deleted-upstream"],
      { cwd: repo },
    );

    const originalWrite = process.stderr.write;
    let stderr = "";
    process.stderr.write = function write(chunk, ...args) {
      stderr += String(chunk);
      return originalWrite.call(this, chunk, ...args);
    } as typeof process.stderr.write;

    try {
      const result = listBranches(repo);
      expect(result.remoteStatusByBranch["feat/login"]).toMatchObject({
        ahead: 0,
        behind: 0,
        hasUpstream: true,
      });
    } finally {
      process.stderr.write = originalWrite;
    }

    expect(stderr).not.toContain("fatal:");
    expect(stderr).not.toContain("deleted-upstream");
  });

  it("includes branches checked out in linked worktrees", () => {
    const worktree = join(
      tmpdir(),
      `git-ops-worktree-${randomUUID().slice(0, 8)}`,
    );
    try {
      execFileSync("git", ["worktree", "add", worktree, "feat/login"], {
        cwd: repo,
      });

      const result = listBranches(repo);
      expect(result.checkedOutBranches).toContain(result.current);
      expect(result.checkedOutBranches).toContain("feat/login");
    } finally {
      execFileSync("git", ["worktree", "remove", "--force", worktree], {
        cwd: repo,
      });
      rmSync(worktree, { recursive: true, force: true });
    }
  });

  it("lists only real branches when HEAD is detached", () => {
    const before = listBranches(repo);
    execFileSync("git", ["checkout", "--detach", "HEAD"], { cwd: repo });

    const result = listBranches(repo);

    // `git branch --list` prints `(HEAD detached at <sha>)` here. It is not a
    // branch, and `checkoutBranch` cannot check it out.
    expect(result.current).toBe("HEAD");
    expect(result.branches).toEqual(before.branches);
    expect(result.branches).toContain("feat/login");
    for (const branch of result.branches) {
      expect(branch.startsWith("(HEAD detached")).toBe(false);
    }
  });
});

describe("createBranch", () => {
  let repo: string;

  beforeEach(() => {
    repo = createTempRepo();
  });
  afterEach(() => {
    rmSync(repo, { recursive: true, force: true });
  });

  it("creates a branch without checkout", () => {
    createBranch(repo, "new-branch", false);

    const branches = gitCmd(["branch", "--list"], repo);
    expect(branches).toContain("new-branch");

    // Should still be on the original branch
    const current = gitCmd(["rev-parse", "--abbrev-ref", "HEAD"], repo);
    expect(current).toMatch(/^(main|master)$/);
  });

  it("creates and checks out a branch when checkout=true", () => {
    createBranch(repo, "new-branch", true);

    const current = gitCmd(["rev-parse", "--abbrev-ref", "HEAD"], repo);
    expect(current).toBe("new-branch");
  });

  it("throws for duplicate branch name", () => {
    createBranch(repo, "dup-branch", false);
    expect(() => createBranch(repo, "dup-branch", false)).toThrow();
  });
});

describe("checkoutBranch", () => {
  let repo: string;

  beforeEach(() => {
    repo = createTempRepo();
    execFileSync("git", ["branch", "other"], { cwd: repo });
  });
  afterEach(() => {
    rmSync(repo, { recursive: true, force: true });
  });

  it("switches to the specified branch", () => {
    checkoutBranch(repo, "other");

    const current = gitCmd(["rev-parse", "--abbrev-ref", "HEAD"], repo);
    expect(current).toBe("other");
  });

  it("throws for non-existent branch", () => {
    expect(() => checkoutBranch(repo, "nonexistent")).toThrow();
  });
});

// ---- Commit history ----

describe("gitLog", () => {
  let repo: string;

  beforeEach(() => {
    repo = createTempRepo();
  });

  afterEach(() => {
    rmSync(repo, { recursive: true, force: true });
  });

  function commitFile(name: string, message: string[]): string {
    writeFileSync(join(repo, name), `${name}\n`);
    gitCmd(["add", "."], repo);
    gitCmd(["commit", ...message.flatMap((m) => ["-m", m])], repo);
    return gitCmd(["rev-parse", "HEAD"], repo);
  }

  it("lists commits newest first with message, author, parents and refs", () => {
    const first = gitCmd(["rev-parse", "HEAD"], repo);
    const second = commitFile("a.txt", ["feat: 追加", "body line 1\n\nbody line 2"]);
    gitCmd(["tag", "v1"], repo);

    const result = gitLog(repo);

    expect(result.hasMore).toBe(false);
    expect(result.commits.map((c) => c.hash)).toEqual([second, first]);
    const [head, root] = result.commits;
    expect(head.subject).toBe("feat: 追加");
    expect(head.body).toBe("body line 1\n\nbody line 2");
    expect(head.authorName).toBe("Test");
    expect(Number.isNaN(Date.parse(head.authoredAt))).toBe(false);
    expect(head.parents).toEqual([first]);
    expect(second.startsWith(head.shortHash)).toBe(true);
    expect(head.refs).toContain("tag: v1");
    expect(head.refs.some((ref) => ref.startsWith("HEAD -> "))).toBe(true);
    expect(root.subject).toBe("initial");
    expect(root.body).toBe("");
    expect(root.parents).toEqual([]);
    expect(root.refs).toEqual([]);
  });

  it("pages with limit and skip", () => {
    commitFile("a.txt", ["second"]);
    commitFile("b.txt", ["third"]);

    const page1 = gitLog(repo, { limit: 2 });
    expect(page1.commits.map((c) => c.subject)).toEqual(["third", "second"]);
    expect(page1.hasMore).toBe(true);

    const page2 = gitLog(repo, { limit: 2, skip: 2 });
    expect(page2.commits.map((c) => c.subject)).toEqual(["initial"]);
    expect(page2.hasMore).toBe(false);
  });

  it("returns no commits for a repository without commits", () => {
    const empty = createTempProject();
    try {
      execFileSync("git", ["init"], { cwd: empty });
      expect(gitLog(empty)).toEqual({ commits: [], hasMore: false });
    } finally {
      rmSync(empty, { recursive: true, force: true });
    }
  });

  it("throws outside a git repository", () => {
    const plain = createTempProject();
    try {
      expect(() => gitLog(plain)).toThrow(/not a git repository/i);
    } finally {
      rmSync(plain, { recursive: true, force: true });
    }
  });
});

describe("gitCommitDiff", () => {
  let repo: string;

  beforeEach(() => {
    repo = createTempRepo();
  });

  afterEach(() => {
    rmSync(repo, { recursive: true, force: true });
  });

  it("returns the diff of a commit against its parent", async () => {
    writeFileSync(join(repo, "initial.txt"), "changed\n");
    writeFileSync(join(repo, "日本語.txt"), "new\n");
    gitCmd(["add", "."], repo);
    gitCmd(["commit", "-m", "second"], repo);
    const head = gitCmd(["rev-parse", "HEAD"], repo);
    // Later working-tree changes must not leak into a commit's diff.
    writeFileSync(join(repo, "initial.txt"), "dirty\n");

    const result = await gitCommitDiff(repo, head.slice(0, 8));

    expect(result.commit).toBe(head);
    expect(result.diff).toContain("-initial");
    expect(result.diff).toContain("+changed");
    expect(result.diff).toContain("b/日本語.txt");
    expect(result.diff).not.toContain("dirty");
  });

  it("compares a root commit with the empty tree", async () => {
    const root = gitCmd(["rev-parse", "HEAD"], repo);
    const result = await gitCommitDiff(repo, root);
    expect(result.diff).toContain("new file mode");
    expect(result.diff).toContain("+initial");
  });

  it("shows a merge commit against its first parent", async () => {
    const main = gitCmd(["branch", "--show-current"], repo);
    gitCmd(["checkout", "-b", "feature"], repo);
    writeFileSync(join(repo, "feature.txt"), "feature\n");
    gitCmd(["add", "."], repo);
    gitCmd(["commit", "-m", "feature"], repo);
    gitCmd(["checkout", main], repo);
    writeFileSync(join(repo, "main.txt"), "main\n");
    gitCmd(["add", "."], repo);
    gitCmd(["commit", "-m", "main"], repo);
    gitCmd(["merge", "--no-ff", "-m", "merge", "feature"], repo);

    const result = await gitCommitDiff(repo, gitCmd(["rev-parse", "HEAD"], repo));

    expect(result.diff).toContain("b/feature.txt");
    expect(result.diff).not.toContain("main.txt");
  });

  it("rejects anything that is not a commit hash", async () => {
    await expect(gitCommitDiff(repo, "--output=/tmp/x")).rejects.toThrow(
      /Invalid commit/,
    );
    await expect(gitCommitDiff(repo, "HEAD")).rejects.toThrow(/Invalid commit/);
    await expect(gitCommitDiff(repo, "deadbeef")).rejects.toThrow();
  });
});
