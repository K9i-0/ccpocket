import {
  cleanClaudeCompactSummary,
  normalizeClaudeCompactMetadata,
  type SessionHistoryCompaction,
} from "./context-compaction.js";
import {
  readdir,
  readFile,
  writeFile,
  appendFile,
  stat,
  open,
  type FileHandle,
} from "node:fs/promises";
import { createReadStream, type Dirent } from "node:fs";
import { createInterface } from "node:readline";
import { basename, extname, join } from "node:path";
import { homedir } from "node:os";
import { renameSession as renameClaudeSdkSession } from "@anthropic-ai/claude-agent-sdk";
import { isAutoRenamePromptText } from "./auto-rename.js";
import { normalizeCodexServiceTierForClient } from "./codex-service-tier.js";
import { createRepositoryRootResolver } from "./repository-root.js";
import { isNarrationSignature } from "./claude-narration.js";
import { sessionToolDisplayName } from "./session-messaging.js";
import {
  recentSessionMetadataSearchField,
  searchRecentSessionContent,
  type RecentSessionSearchMatch,
} from "./recent-session-search.js";

export interface SessionIndexEntry {
  sessionId: string;
  provider: "claude" | "codex";
  /** User-assigned session name (customTitle for Claude, thread_name for Codex). */
  name?: string;
  agentNickname?: string;
  agentRole?: string;
  summary?: string;
  firstPrompt: string;
  lastPrompt?: string;
  created: string;
  modified: string;
  gitBranch: string;
  projectPath: string;
  /** Raw cwd used to resume this session (worktree path for codex, if any). */
  resumeCwd?: string;
  /** Permission mode from the first user message (Claude sessions only). */
  permissionMode?: string;
  isSidechain: boolean;
  codexSettings?: {
    profile?: string;
    approvalPolicy?: string;
    approvalsReviewer?: string;
    sandboxMode?: string;
    model?: string;
    modelReasoningEffort?: string;
    serviceTier?: string;
    networkAccessEnabled?: boolean;
    webSearchMode?: string;
    additionalWritableRoots?: string[];
  };
  /**
   * Why the entry matched `searchQuery` (only set when a query was given).
   * See docs/recent-sessions-filters.md.
   */
  searchMatch?: RecentSessionSearchMatch;
}

interface RawSessionIndexFile {
  version: number;
  entries: RawSessionEntry[];
}

interface RawSessionEntry {
  sessionId: string;
  fullPath: string;
  fileMtime: number;
  firstPrompt: string;
  summary?: string;
  customTitle?: string;
  messageCount: number;
  created: string;
  modified: string;
  gitBranch: string;
  projectPath: string;
  isSidechain: boolean;
}

export interface GetRecentSessionsOptions {
  limit?: number;       // default 20
  offset?: number;      // default 0
  projectPath?: string; // filter by project
  /** Exact provider session ID lookup (used by deep-link resolution). */
  sessionId?: string;
  /** Session IDs to exclude (archived sessions). */
  archivedSessionIds?: ReadonlySet<string>;
  /** Filter by provider (claude or codex). */
  provider?: "claude" | "codex";
  /** Show only sessions with a non-empty name. */
  namedOnly?: boolean;
  /**
   * Free-text search across name, firstPrompt, lastPrompt, summary, project
   * folder name and git branch. Matching entries carry `searchMatch`.
   */
  searchQuery?: string;
  /**
   * Also search transcript text (user / assistant messages) of sessions whose
   * metadata does not match. Bounded walk, newest first.
   */
  searchContent?: boolean;
  /** Test hook for the content-search bounds. */
  contentSearchLimits?: { maxFiles?: number; budgetMs?: number };
  /**
   * Bridge-owned filter applied before pagination. This keeps workspace
   * filtering to a single filesystem scan even when matching sessions are
   * sparse in a large history.
   */
  sessionFilter?: (session: SessionIndexEntry) => boolean;
  /**
   * Pinned provider sessions (keys from [recentSessionIdentityKey]) to return
   * in [GetRecentSessionsResult.pinnedSessions] regardless of pagination.
   * They still have to pass every other filter above.
   */
  pinnedSessionKeys?: ReadonlySet<string>;
}

export interface GetRecentSessionsResult {
  sessions: SessionIndexEntry[];
  hasMore: boolean;
  /** Present only when [GetRecentSessionsOptions.pinnedSessionKeys] is set. */
  pinnedSessions?: SessionIndexEntry[];
  /**
   * Content search stopped at a file/time bound before enough matches were
   * found; more matches may exist beyond `sessions`.
   */
  contentSearchIncomplete?: boolean;
  /** Transcript files read by the content search walk (page only). */
  contentSearchFilesRead?: number;
}

/**
 * Copy of [entry] with `searchMatch` when it matches [searchQuery] on
 * metadata (name → firstPrompt → lastPrompt → summary → project → branch),
 * otherwise null.
 */
export function matchRecentSessionSearch(
  entry: SessionIndexEntry,
  searchQuery: string,
): SessionIndexEntry | null {
  const field = recentSessionMetadataSearchField(entry, searchQuery);
  return field ? { ...entry, searchMatch: { field } } : null;
}

/**
 * Transcript files backing an index entry (Claude JSONL, Codex rollout
 * segments). Tracked out of band so they never leak into responses.
 */
const sessionTranscriptPaths = new WeakMap<SessionIndexEntry, string[]>();

function addSessionTranscriptPaths(
  entry: SessionIndexEntry,
  paths: readonly string[],
): void {
  const existing = sessionTranscriptPaths.get(entry) ?? [];
  const merged = [...existing];
  for (const path of paths) {
    if (!merged.includes(path)) merged.push(path);
  }
  sessionTranscriptPaths.set(entry, merged);
}

function transcriptPathsForEntry(entry: SessionIndexEntry): string[] {
  const tracked = sessionTranscriptPaths.get(entry);
  if (tracked && tracked.length > 0) return tracked;
  if (entry.provider !== "claude") return [];
  const cwd = entry.resumeCwd ?? entry.projectPath;
  if (!cwd) return [];
  return [
    join(homedir(), ".claude", "projects", pathToSlug(cwd), `${entry.sessionId}.jsonl`),
  ];
}

/** Provider-qualified session identity used for pinned session lookups. */
export function recentSessionIdentityKey(
  provider: string,
  sessionId: string,
): string {
  return `${provider}:${sessionId}`;
}

/**
 * Select pinned entries from an already filtered (but not yet paginated)
 * session list, preserving its order.
 */
export function selectPinnedRecentSessions<
  T extends { provider: string; sessionId: string },
>(filtered: readonly T[], pinnedSessionKeys: ReadonlySet<string>): T[] {
  if (pinnedSessionKeys.size === 0) return [];
  return filtered.filter((entry) =>
    pinnedSessionKeys.has(recentSessionIdentityKey(entry.provider, entry.sessionId)),
  );
}

interface JsonlScanStats {
  filesTotal: number;
  filesExcluded: number;
  filesRead: number;
  entriesReturned: number;
}

interface RecentSessionsPerfStats {
  claudeProjectDirs: number;
  claudeIndexDirs: number;
  claudeJsonlOnlyDirs: number;
  claudeIndexEntries: number;
  claudeJsonlFilesTotal: number;
  claudeJsonlFilesExcluded: number;
  claudeJsonlFilesRead: number;
  claudeJsonlEntries: number;
  codexFilesTotal: number;
  codexFilesRead: number;
  codexEntries: number;
  claudeNamedOnlyFastPathUsed: boolean;
  counts: {
    beforeArchive: number;
    afterArchive: number;
    afterProvider: number;
    afterNamedOnly: number;
    afterSearch: number;
    returned: number;
  };
}

function createRecentSessionsPerfStats(): RecentSessionsPerfStats {
  return {
    claudeProjectDirs: 0,
    claudeIndexDirs: 0,
    claudeJsonlOnlyDirs: 0,
    claudeIndexEntries: 0,
    claudeJsonlFilesTotal: 0,
    claudeJsonlFilesExcluded: 0,
    claudeJsonlFilesRead: 0,
    claudeJsonlEntries: 0,
    codexFilesTotal: 0,
    codexFilesRead: 0,
    codexEntries: 0,
    claudeNamedOnlyFastPathUsed: false,
    counts: {
      beforeArchive: 0,
      afterArchive: 0,
      afterProvider: 0,
      afterNamedOnly: 0,
      afterSearch: 0,
      returned: 0,
    },
  };
}

function markDuration(
  durations: Record<string, number>,
  key: string,
  startedAt: bigint,
): void {
  const elapsedMs = Number(process.hrtime.bigint() - startedAt) / 1_000_000;
  durations[key] = elapsedMs;
}

function shouldLogRecentSessionsPerf(): boolean {
  const v = process.env.BRIDGE_RECENT_SESSIONS_PROFILE;
  return v === "1" || v === "true";
}

function logRecentSessionsPerf(
  options: GetRecentSessionsOptions,
  durations: Record<string, number>,
  stats: RecentSessionsPerfStats,
): void {
  if (!shouldLogRecentSessionsPerf()) return;

  const projectPath = options.projectPath;
  const projectPathLabel = projectPath
    ? projectPath.length > 72
      ? `${projectPath.slice(0, 69)}...`
      : projectPath
    : "";

  const payload = {
    options: {
      limit: options.limit ?? 20,
      offset: options.offset ?? 0,
      projectPath: projectPathLabel || undefined,
      provider: options.provider ?? "all",
      namedOnly: options.namedOnly ?? false,
      searchQuery: options.searchQuery ? "<set>" : "<none>",
      archivedSessionIds: options.archivedSessionIds?.size ?? 0,
    },
    durationsMs: Object.fromEntries(
      Object.entries(durations).map(([k, v]) => [k, Number(v.toFixed(1))]),
    ),
    stats,
  };

  console.info(`[recent-sessions][perf] ${JSON.stringify(payload)}`);
}

interface ScanJsonlDirOptions {
  excludeSessionIds?: ReadonlySet<string>;
  stats?: JsonlScanStats;
  /**
   * Only return sessions with a non-empty custom title. Titles are checked
   * with a head/tail read before the transcript is parsed.
   */
  namedOnly?: boolean;
}

/** Convert a filesystem path to Claude's project directory slug (e.g. /foo/bar → -foo-bar). */
export function pathToSlug(p: string): string {
  return p.replace(/[^a-zA-Z0-9]/g, "-");
}

/**
 * Normalize a worktree cwd back to the main project path.
 * e.g. /path/to/project-worktrees/branch → /path/to/project
 *      /path/to/project/.claude/worktrees/name → /path/to/project (Claude Code)
 */
export function normalizeWorktreePath(p: string): string {
  const match =
    p.match(/^(.+)-worktrees[\\/][^\\/]+$/) ??
    p.match(/^(.+)[\\/]\.claude[\\/]worktrees[\\/][^\\/]+$/);
  return match?.[1] ?? p;
}

/**
 * Check if a directory slug represents a worktree directory for a given project slug.
 * e.g. "-Users-x-proj-worktrees-branch" and "-Users-x-proj--claude-worktrees-name"
 * are worktree dirs for "-Users-x-proj".
 */
export function isWorktreeSlug(dirSlug: string, projectSlug: string): boolean {
  return (
    dirSlug.startsWith(projectSlug + "-worktrees-") ||
    dirSlug.startsWith(projectSlug + "--claude-worktrees-")
  );
}

// ---- Repository grouping ----
//
// Path patterns cannot tell a sibling worktree (`~/work/app-feature`) from an
// unrelated repository with a similar name (`~/work/app-stats`), so sessions
// whose cwd still exists are grouped by asking git for the main worktree.
// Codex sessions whose worktree was already deleted fall back to the
// `git.repository_url` Codex records, matched against local checkouts.

const repositoryRoots = createRepositoryRootResolver();

/** Codex `session_meta.git.repository_url`, kept off the wire-visible entry. */
const codexRepositoryUrls = new WeakMap<SessionIndexEntry, string>();

const REPOSITORY_RESOLVE_CONCURRENCY = 8;

function assignRepositoryRoot(
  entry: SessionIndexEntry,
  cwd: string,
  root: string,
): void {
  if (root === entry.projectPath) return;
  entry.projectPath = root;
  if (cwd !== root) entry.resumeCwd = cwd;
}

async function groupEntriesByRepository(
  entries: SessionIndexEntry[],
): Promise<void> {
  const unresolved: SessionIndexEntry[] = [];
  const knownRoots = new Set<string>();
  await parallelMap(entries, REPOSITORY_RESOLVE_CONCURRENCY, async (entry) => {
    const cwd = entry.resumeCwd ?? entry.projectPath;
    if (!cwd) return;
    const root = await repositoryRoots.resolvePath(cwd);
    if (root) {
      knownRoots.add(root);
      assignRepositoryRoot(entry, cwd, root);
    } else if (codexRepositoryUrls.has(entry)) {
      // A null root also means an existing monorepo subdirectory or a git
      // error. Only a missing cwd may use the deleted-worktree fallback.
      try {
        await stat(cwd);
      } catch (error) {
        const code = (error as NodeJS.ErrnoException).code;
        if (code === "ENOENT" || code === "ENOTDIR") unresolved.push(entry);
      }
    }
  });

  if (unresolved.length === 0 || knownRoots.size === 0) return;
  await parallelMap(unresolved, REPOSITORY_RESOLVE_CONCURRENCY, async (entry) => {
    const cwd = entry.resumeCwd ?? entry.projectPath;
    const root = await repositoryRoots.resolveRepositoryUrl(
      codexRepositoryUrls.get(entry)!,
      knownRoots,
    );
    if (root) assignRepositoryRoot(entry, cwd, root);
  });
}

/** Concurrency limit for parallel file reads to avoid fd exhaustion. */
const PARALLEL_FILE_READ_LIMIT = 32;

/** Head/Tail byte sizes for partial JSONL reads. */
const HEAD_BYTES = 16384; // 16KB — covers first user entry + metadata
const TAIL_BYTES = 8192;  // 8KB — covers last entries for modified/lastPrompt
const CODEX_HEAD_BYTES = 131072; // 128KB — Codex turn_context can be large
const CODEX_TAIL_BYTES = 16384;
const CODEX_MAX_TAIL_BYTES = 4 * 1024 * 1024;

/**
 * Run async tasks with a concurrency limit.
 * Returns results in the same order as the input tasks.
 */
async function parallelMap<T, R>(
  items: T[],
  concurrency: number,
  fn: (item: T) => Promise<R>,
): Promise<R[]> {
  const results: R[] = new Array(items.length);
  let nextIndex = 0;

  async function worker(): Promise<void> {
    while (nextIndex < items.length) {
      const i = nextIndex++;
      results[i] = await fn(items[i]);
    }
  }

  const workers = Array.from(
    { length: Math.min(concurrency, items.length) },
    () => worker(),
  );
  await Promise.all(workers);
  return results;
}

// Regexes for fast field extraction without JSON.parse
const RE_TYPE_USER = /"type"\s*:\s*"user"/;
const RE_TYPE_ASSISTANT = /"type"\s*:\s*"assistant"/;
const RE_TIMESTAMP = /"timestamp"\s*:\s*"([^"]+)"/;
const RE_GIT_BRANCH = /"gitBranch"\s*:\s*"([^"]+)"/;
const RE_CWD = /"cwd"\s*:\s*"((?:\\.|[^"\\])+)"/;
const RE_IS_SIDECHAIN = /"isSidechain"\s*:\s*true/;
const RE_PERMISSION_MODE = /"permissionMode"\s*:\s*"([^"]+)"/;
const RE_TYPE_CUSTOM_TITLE = /"type"\s*:\s*"custom-title"/;
const RE_CUSTOM_TITLE = /"customTitle"\s*:\s*"([^"]*)"/;
const RE_TYPE_AI_TITLE = /"type"\s*:\s*"ai-title"/;
const RE_AI_TITLE = /"aiTitle"\s*:\s*("(?:\\.|[^"\\])*")/;
const RE_CODEX_PARTIAL_TIMESTAMP = /"timestamp"\s*:\s*"([^"]+)"/;
const RE_CODEX_PARTIAL_USER_MESSAGE =
  /"type"\s*:\s*"event_msg"[\s\S]*"payload"\s*:\s*\{[\s\S]*"type"\s*:\s*"user_message"[\s\S]*"message"\s*:\s*"((?:\\.|[^"\\])*)/;
const RE_CODEX_PARTIAL_AGENT_MESSAGE =
  /"type"\s*:\s*"event_msg"[\s\S]*"payload"\s*:\s*\{[\s\S]*"type"\s*:\s*"agent_message"[\s\S]*"message"\s*:\s*"((?:\\.|[^"\\])*)/;
const RE_CODEX_PARTIAL_OUTPUT_TEXT =
  /"type"\s*:\s*"response_item"[\s\S]*"role"\s*:\s*"assistant"[\s\S]*"type"\s*:\s*"output_text"[\s\S]*"text"\s*:\s*"((?:\\.|[^"\\])*)/;

/**
 * Detect system-injected messages that should be skipped when determining
 * the user's first/last prompt text (e.g. local-command-caveat, stderr/stdout
 * captures, team notifications, skill loading).
 */
const RE_SYSTEM_INJECTED =
  /^<(?:local-command-caveat|local-command-std(?:err|out)|task-notification|teammate-message|bash-(?:input|stdout))>/;

/** Marker the CLI records as a user message after an interrupt. */
const RE_INTERRUPT_MARKER = /^\[Request interrupted by user(?: for tool use)?\]$/;

function isSystemInjectedText(text: string): boolean {
  const normalized = text.trim();
  return (
    RE_SYSTEM_INJECTED.test(normalized) ||
    RE_INTERRUPT_MARKER.test(normalized) ||
    normalized.startsWith("Base directory for this skill:")
  );
}

/**
 * User entries the CLI wrote itself (task notifications, interrupt markers,
 * command captures) are shown to the model but are not user prompts.
 */
function isClaudeNonPromptUserEntry(
  entry: Record<string, unknown>,
  content: unknown[] | string,
): boolean {
  if (entry.isMeta === true || entry.promptSource === "system") return true;
  const texts =
    typeof content === "string"
      ? [content]
      : content.flatMap((item) => {
          if (typeof item !== "object" || item === null) return [];
          const block = item as Record<string, unknown>;
          if (block.type === "text" && typeof block.text === "string") {
            return [block.text];
          }
          return block.type === "image" ? [""] : [];
        });
  return texts.length > 0 && texts.every((text) => isSystemInjectedText(text));
}

function isCodexAutoRenameSession(firstPrompt: string): boolean {
  return isAutoRenamePromptText(firstPrompt);
}

/**
 * Decode a cwd captured by RE_CWD. The regex returns the raw JSON string body,
 * so a Windows path like C:\repo would otherwise keep its escaped (doubled)
 * backslashes and no longer match the path the Bridge resolves for a session.
 */
function decodeCwd(raw: string): string {
  try {
    const decoded: unknown = JSON.parse(`"${raw}"`);
    return typeof decoded === "string" ? decoded : raw;
  } catch {
    return raw;
  }
}

function decodeJsonStringPrefix(fragment: string): string {
  let candidate = fragment;
  while (candidate.length > 0) {
    try {
      return JSON.parse(`"${candidate}"`) as string;
    } catch {
      candidate = candidate.slice(0, -1);
    }
  }
  return "";
}

function parsePartialCodexLine(line: string): {
  timestamp?: string;
  userMessage?: string;
  assistantText?: string;
} {
  const timestamp = line.match(RE_CODEX_PARTIAL_TIMESTAMP)?.[1];
  const userMessage = line.match(RE_CODEX_PARTIAL_USER_MESSAGE)?.[1];
  if (userMessage !== undefined) {
    return {
      timestamp,
      userMessage: decodeJsonStringPrefix(userMessage),
    };
  }
  const agentMessage = line.match(RE_CODEX_PARTIAL_AGENT_MESSAGE)?.[1];
  if (agentMessage !== undefined) {
    return {
      timestamp,
      assistantText: decodeJsonStringPrefix(agentMessage),
    };
  }
  const outputText = line.match(RE_CODEX_PARTIAL_OUTPUT_TEXT)?.[1];
  if (outputText !== undefined) {
    return {
      timestamp,
      assistantText: decodeJsonStringPrefix(outputText),
    };
  }
  return timestamp ? { timestamp } : {};
}

/** Extract user prompt text from a parsed JSONL entry. */
function extractUserPromptText(entry: Record<string, unknown>): string {
  const message = entry.message as { content?: unknown } | undefined;
  if (!message?.content) return "";
  if (typeof message.content === "string") return message.content;
  if (Array.isArray(message.content)) {
    const textBlock = (
      message.content as Array<{ type: string; text?: string }>
    ).find((c) => c.type === "text" && c.text);
    return textBlock?.text ?? "";
  }
  return "";
}

/**
 * Parse head and optional tail text chunks to build a SessionIndexEntry.
 * Uses regex for most fields, JSON.parse only for first/last user lines.
 */
interface ParsedClaudeChunks {
  entry: SessionIndexEntry | null;
  headFoundFirstPrompt: boolean;
  headFoundProjectPath: boolean;
  headFoundGitBranch: boolean;
  /**
   * Last custom-title value seen in the head or tail. undefined = the
   * transcript has no custom-title line; "" = the title was cleared.
   */
  customTitle: string | undefined;
  /** Claude's own title for the session, when the head or tail holds one. */
  aiTitle: string | undefined;
}

function parseFromChunks(
  sessionId: string,
  head: string,
  tail: string | null,
): ParsedClaudeChunks {
  let firstPrompt = "";
  let lastPrompt = "";
  let created = "";
  let modified = "";
  let gitBranch = "";
  let rawCwd = "";
  let projectPath = "";
  let customTitle: string | undefined;
  let permissionMode = "";
  let isSidechain = false;
  let hasAnyMessage = false;
  let headFoundFirstPrompt = false;
  let headFoundProjectPath = false;
  let headFoundGitBranch = false;
  let isInternalAutoRename = false;
  // Claude repeats its title through the transcript; the newest one wins.
  const aiTitle =
    (tail ? extractClaudeAiTitleFromText(tail) : undefined) ??
    extractClaudeAiTitleFromText(head);

  // --- Scan head lines ---
  const headLines = head.split("\n");
  for (const line of headLines) {
    if (!line.trim()) continue;

    // Extract custom-title entries. Claude treats these as last-wins metadata.
    if (RE_TYPE_CUSTOM_TITLE.test(line)) {
      const ctMatch = line.match(RE_CUSTOM_TITLE);
      if (ctMatch) customTitle = ctMatch[1];
      continue;
    }

    const isUser = RE_TYPE_USER.test(line);
    const isAssistant = !isUser && RE_TYPE_ASSISTANT.test(line);
    if (!isUser && !isAssistant) continue;
    hasAnyMessage = true;

    const tsMatch = line.match(RE_TIMESTAMP);
    if (tsMatch) {
      if (!created) created = tsMatch[1];
      modified = tsMatch[1];
    }

    if (!gitBranch) {
      const gbMatch = line.match(RE_GIT_BRANCH);
      if (gbMatch) {
        gitBranch = gbMatch[1];
        headFoundGitBranch = true;
      }
    }

    if (!projectPath) {
      const cwdMatch = line.match(RE_CWD);
      if (cwdMatch) {
        rawCwd = decodeCwd(cwdMatch[1]);
        projectPath = normalizeWorktreePath(rawCwd);
        headFoundProjectPath = true;
      }
    }

    if (!isSidechain && RE_IS_SIDECHAIN.test(line)) {
      isSidechain = true;
    }

    if (isUser && !permissionMode) {
      const pmMatch = line.match(RE_PERMISSION_MODE);
      if (pmMatch) permissionMode = pmMatch[1];
    }

    if (isUser && !firstPrompt) {
      // JSON.parse only user lines to extract prompt text, skipping
      // system-injected messages (e.g. <local-command-caveat>)
      try {
        const entry = JSON.parse(line) as Record<string, unknown>;
        const text = extractUserPromptText(entry);
        if (text && !isSystemInjectedText(text)) {
          if (isAutoRenamePromptText(text)) {
            isInternalAutoRename = true;
            break;
          }
          firstPrompt = text;
          headFoundFirstPrompt = true;
        }
      } catch { /* skip */ }
    }
  }

  if (isInternalAutoRename) {
    return {
      entry: null,
      headFoundFirstPrompt,
      headFoundProjectPath,
      headFoundGitBranch,
      customTitle,
      aiTitle,
    };
  }

  // --- Scan tail lines (if separate from head) ---
  if (tail) {
    const tailLines = tail.split("\n");

    // Find last timestamp and last user prompt from tail (scan in reverse)
    let lastUserLine: string | null = null;
    // undefined = no custom-title line seen yet; "" = the title was cleared.
    // Tracking the two separately keeps an older non-empty title from
    // resurrecting a title the user cleared at the end of the transcript.
    let tailCustomTitle: string | undefined;
    // The newest timestamp is found at the first timestamped message in
    // reverse. Keep scanning past it for a title line: a cleared title can sit
    // before the last message in the tail, and stopping early would let an
    // older head title survive a title the user cleared.
    let tailTimestampFound = false;
    for (let i = tailLines.length - 1; i >= 0; i--) {
      const line = tailLines[i];
      if (!line.trim()) continue;

      if (RE_TYPE_CUSTOM_TITLE.test(line)) {
        const ctMatch = line.match(RE_CUSTOM_TITLE);
        if (ctMatch && tailCustomTitle === undefined) {
          tailCustomTitle = ctMatch[1];
          customTitle = tailCustomTitle;
        }
      } else {
        const isUser = RE_TYPE_USER.test(line);
        const isAssistant = !isUser && RE_TYPE_ASSISTANT.test(line);
        if (!isUser && !isAssistant) continue;
        hasAnyMessage = true;

        // Record the newest timestamp and user line only once. Older tail
        // messages must not overwrite them.
        if (!tailTimestampFound) {
          const tsMatch = line.match(RE_TIMESTAMP);
          if (tsMatch) {
            modified = tsMatch[1];
            tailTimestampFound = true;
            if (isUser && !lastUserLine) lastUserLine = line;
          }
        }
      }

      // Stop only once both the newest timestamp and the tail title are known.
      if (tailTimestampFound && tailCustomTitle !== undefined) break;
    }

    // Also find last user line if not found in reverse timestamp scan
    if (!lastUserLine) {
      for (let i = tailLines.length - 1; i >= 0; i--) {
        const line = tailLines[i];
        if (!line.trim()) continue;
        if (RE_TYPE_USER.test(line)) {
          lastUserLine = line;
          break;
        }
      }
    }

    // JSON.parse only the last user line for lastPrompt
    if (lastUserLine) {
      try {
        const entry = JSON.parse(lastUserLine) as Record<string, unknown>;
        const text = extractUserPromptText(entry);
        if (text && !isSystemInjectedText(text)) lastPrompt = text;
      } catch { /* skip */ }
    }

    // Fill in metadata from tail if head didn't have it
    if (!gitBranch || !projectPath) {
      for (const line of tailLines) {
        if (!line.trim()) continue;
        if (!RE_TYPE_USER.test(line) && !RE_TYPE_ASSISTANT.test(line)) continue;
        if (!gitBranch) {
          const gbMatch = line.match(RE_GIT_BRANCH);
          if (gbMatch) gitBranch = gbMatch[1];
        }
        if (!projectPath) {
          const cwdMatch = line.match(RE_CWD);
          if (cwdMatch) {
            rawCwd = decodeCwd(cwdMatch[1]);
            projectPath = normalizeWorktreePath(rawCwd);
          }
        }
        if (gitBranch && projectPath) break;
      }
    }
  }

  if (!hasAnyMessage) {
    return {
      entry: null,
      headFoundFirstPrompt,
      headFoundProjectPath,
      headFoundGitBranch,
      customTitle,
      aiTitle,
    };
  }

  if (isAutoRenamePromptText(firstPrompt)) {
    return {
      entry: null,
      headFoundFirstPrompt,
      headFoundProjectPath,
      headFoundGitBranch,
      customTitle,
      aiTitle,
    };
  }

  return {
    entry: {
      sessionId,
      provider: "claude",
      firstPrompt,
      ...(lastPrompt && lastPrompt !== firstPrompt ? { lastPrompt } : {}),
      ...(customTitle || aiTitle ? { name: customTitle || aiTitle } : {}),
      created,
      modified,
      gitBranch,
      projectPath,
      ...(rawCwd && rawCwd !== projectPath ? { resumeCwd: rawCwd } : {}),
      ...(permissionMode ? { permissionMode } : {}),
      isSidechain,
    },
    headFoundFirstPrompt,
    headFoundProjectPath,
    headFoundGitBranch,
    customTitle,
    aiTitle,
  };
}

/**
 * Fast parse a Claude JSONL file using partial (head+tail) reads.
 * Only reads the first 16KB and last 8KB of the file, avoiding full I/O.
 * JSON.parse is called at most twice (first + last user lines).
 */
async function parseClaudeJsonlChunksFast(
  sessionId: string,
  filePath: string,
): Promise<ParsedClaudeChunks | null> {
  let fh;
  try {
    fh = await open(filePath, "r");
  } catch {
    return null;
  }

  let parsedChunks: ParsedClaudeChunks;
  let fileSize = 0;
  try {
    const fileStat = await fh.stat();
    fileSize = fileStat.size;
    if (fileSize === 0) return null;

    // Small files: read entirely (no benefit from partial reads)
    if (fileSize <= HEAD_BYTES + TAIL_BYTES) {
      const buf = Buffer.alloc(fileSize);
      await fh.read(buf, 0, fileSize, 0);
      return parseFromChunks(sessionId, buf.toString("utf-8"), null);
    }

    // Head read
    const headBuf = Buffer.alloc(HEAD_BYTES);
    await fh.read(headBuf, 0, HEAD_BYTES, 0);
    const headStr = headBuf.toString("utf-8");

    // Tail read — discard the first partial line
    const tailBuf = Buffer.alloc(TAIL_BYTES);
    await fh.read(tailBuf, 0, TAIL_BYTES, fileSize - TAIL_BYTES);
    const tailRaw = tailBuf.toString("utf-8");
    const firstNewline = tailRaw.indexOf("\n");
    const cleanTail = firstNewline >= 0 ? tailRaw.slice(firstNewline + 1) : "";

    parsedChunks = parseFromChunks(sessionId, headStr, cleanTail);
    // Claude's title is usually further from the end than TAIL_BYTES. Look
    // for it only when the session has no name yet.
    if (parsedChunks.entry && !parsedChunks.entry.name) {
      const aiTitle = await findClaudeAiTitleInTail(fh, fileSize, TAIL_BYTES * 2);
      if (aiTitle) {
        parsedChunks.aiTitle = aiTitle;
        parsedChunks.entry.name = aiTitle;
      }
    }
  } finally {
    await fh.close();
  }

  const result = parsedChunks.entry;

  // If the first large JSONL line pushed early metadata outside HEAD_BYTES,
  // the tail supplement may incorrectly pick a later cwd/gitBranch. Stream
  // from the start whenever head parsing missed these fields so resume uses
  // the original session cwd rather than a later in-session directory.
  if (
    result
    && (
      !result.firstPrompt
      || !parsedChunks.headFoundProjectPath
      || !parsedChunks.headFoundGitBranch
    )
  ) {
    const missing = await extractMissingFieldsStreaming(
      filePath,
      !result.firstPrompt,
      !parsedChunks.headFoundProjectPath,
      !parsedChunks.headFoundGitBranch,
    );
    if (!result.firstPrompt && missing.firstPrompt) {
      result.firstPrompt = missing.firstPrompt;
    }
    if (isAutoRenamePromptText(result.firstPrompt)) {
      return null;
    }
    if (missing.projectPath) {
      result.projectPath = missing.projectPath;
      if (missing.rawCwd && missing.rawCwd !== missing.projectPath) {
        result.resumeCwd = missing.rawCwd;
      } else {
        delete result.resumeCwd;
      }
    }
    if (missing.gitBranch) {
      result.gitBranch = missing.gitBranch;
    }
  }

  return parsedChunks;
}

async function parseClaudeJsonlFileFast(
  sessionId: string,
  filePath: string,
): Promise<SessionIndexEntry | null> {
  const chunks = await parseClaudeJsonlChunksFast(sessionId, filePath);
  return chunks?.entry ?? null;
}

async function hydrateClaudeIndexedEntry(
  dirPath: string,
  entry: RawSessionEntry,
): Promise<SessionIndexEntry | null> {
  if (isAutoRenamePromptText(entry.firstPrompt ?? "")) return null;

  const rawProjectPath = entry.projectPath ?? "";
  const normalizedPath = normalizeWorktreePath(rawProjectPath);
  const base: SessionIndexEntry = {
    sessionId: entry.sessionId,
    provider: "claude",
    ...(entry.customTitle ? { name: entry.customTitle } : {}),
    ...(entry.summary ? { summary: entry.summary } : {}),
    firstPrompt: entry.firstPrompt ?? "",
    created: entry.created ?? "",
    modified: entry.modified ?? "",
    gitBranch: entry.gitBranch ?? "",
    projectPath: normalizedPath,
    ...(rawProjectPath && rawProjectPath !== normalizedPath ? { resumeCwd: rawProjectPath } : {}),
    isSidechain: entry.isSidechain ?? false,
  };

  const needsJsonlRepair =
    !base.firstPrompt ||
    !base.projectPath ||
    !base.gitBranch ||
    !base.created ||
    !base.modified ||
    !base.permissionMode;

  if (!needsJsonlRepair) return base;

  const fallbackPath = entry.fullPath || join(dirPath, `${entry.sessionId}.jsonl`);
  const parsedChunks = await parseClaudeJsonlChunksFast(entry.sessionId, fallbackPath);
  if (!parsedChunks?.entry) return base;
  const parsed = parsedChunks.entry;
  if (isAutoRenamePromptText(parsed.firstPrompt)) return null;

  // Titles are three-state: a value names the session, "" means the title was
  // cleared, and undefined means the transcript has no custom-title line. Only
  // the absent case may fall back to the index customTitle, so a cleared title
  // does not resurrect a stale index name.
  const jsonlTitle = parsedChunks.customTitle;
  // A session the user has not named, or whose name they cleared, shows
  // Claude's own title.
  const resolvedName =
    (jsonlTitle === undefined ? base.name : jsonlTitle || undefined) ||
    parsedChunks.aiTitle;

  const hydrated: SessionIndexEntry = {
    ...base,
    firstPrompt: base.firstPrompt || parsed.firstPrompt,
    created: base.created || parsed.created,
    modified: base.modified || parsed.modified,
    gitBranch: base.gitBranch || parsed.gitBranch,
    projectPath: base.projectPath || parsed.projectPath,
    isSidechain: base.isSidechain || parsed.isSidechain,
    ...(base.lastPrompt || !parsed.lastPrompt ? {} : { lastPrompt: parsed.lastPrompt }),
    ...(base.permissionMode || !parsed.permissionMode ? {} : { permissionMode: parsed.permissionMode }),
  };
  if (resolvedName) {
    hydrated.name = resolvedName;
  } else {
    delete hydrated.name;
  }
  return hydrated;
}

/**
 * Fallback: stream a JSONL file line-by-line to find missing fields.
 * Called when the fast head-read could not extract firstPrompt/projectPath
 * (e.g. the first user message line is very large due to embedded images
 * and got truncated within HEAD_BYTES).
 * Reads only until all needed fields are found, then stops.
 */
async function extractMissingFieldsStreaming(
  filePath: string,
  needFirstPrompt: boolean,
  needProjectPath: boolean,
  needGitBranch: boolean,
): Promise<{ firstPrompt: string; projectPath: string; rawCwd: string; gitBranch: string }> {
  return new Promise((resolve) => {
    const stream = createReadStream(filePath, { encoding: "utf-8" });
    const rl = createInterface({ input: stream, crlfDelay: Infinity });
    let firstPrompt = "";
    let rawCwd = "";
    let projectPath = "";
    let gitBranch = "";
    let done = false;

    function checkDone(): void {
      const promptDone = !needFirstPrompt || firstPrompt !== "";
      const pathDone = !needProjectPath || projectPath !== "";
      const branchDone = !needGitBranch || gitBranch !== "";
      if (promptDone && pathDone && branchDone) {
        done = true;
        rl.close();
        stream.destroy();
        resolve({ firstPrompt, projectPath, rawCwd, gitBranch });
      }
    }

    rl.on("line", (line) => {
      if (done) return;
      const isUser = RE_TYPE_USER.test(line);
      const isAssistant = !isUser && RE_TYPE_ASSISTANT.test(line);
      if (!isUser && !isAssistant) return;

      // Extract projectPath/gitBranch from cwd field (available on any user/assistant line)
      if (needProjectPath && !projectPath) {
        const cwdMatch = line.match(RE_CWD);
        if (cwdMatch) {
          rawCwd = decodeCwd(cwdMatch[1]);
          projectPath = normalizeWorktreePath(rawCwd);
        }
      }
      if (needGitBranch && !gitBranch) {
        const gbMatch = line.match(RE_GIT_BRANCH);
        if (gbMatch) gitBranch = gbMatch[1];
      }

      // Extract firstPrompt from user lines
      if (needFirstPrompt && isUser && !firstPrompt) {
        try {
          const entry = JSON.parse(line) as Record<string, unknown>;
          const text = extractUserPromptText(entry);
          if (text && !isSystemInjectedText(text)) {
            firstPrompt = text;
          }
        } catch {
          // Line might be malformed — skip
        }
      }

      checkDone();
    });

    rl.on("close", () => {
      if (!done) resolve({ firstPrompt, projectPath, rawCwd, gitBranch });
    });

    stream.on("error", () => {
      if (!done) resolve({ firstPrompt, projectPath, rawCwd, gitBranch });
    });
  });
}

/**
 * Maximum bytes to read from file tail when searching for lastPrompt.
 * Claude sessions often have large tool-result lines (diffs, etc.) near the
 * end, so 8KB is rarely enough.  We grow the read window in steps up to this
 * cap to balance speed and coverage.
 */
const LAST_PROMPT_MAX_TAIL = 131072; // 128KB

/**
 * Fast tail-read to extract the last user prompt from a JSONL file.
 * Starts at TAIL_BYTES and doubles up to LAST_PROMPT_MAX_TAIL until a real
 * user text prompt is found.  No full-file scan is ever performed.
 * Used to supplement sessions-index.json entries that lack lastPrompt.
 */
async function extractLastPromptFromTail(
  filePath: string,
): Promise<string> {
  let fh;
  try {
    fh = await open(filePath, "r");
  } catch {
    return "";
  }
  try {
    const fileSize = (await fh.stat()).size;
    if (fileSize === 0) return "";

    // Grow tail window: 8KB → 16KB → 32KB → 64KB → 128KB
    for (
      let tailSize = TAIL_BYTES;
      tailSize <= LAST_PROMPT_MAX_TAIL;
      tailSize *= 2
    ) {
      const readSize = Math.min(fileSize, tailSize);
      const readOffset = fileSize - readSize;
      const buf = Buffer.alloc(readSize);
      await fh.read(buf, 0, readSize, readOffset);
      let raw = buf.toString("utf-8");

      // Discard the first partial line if reading from middle of file
      if (readOffset > 0) {
        const nl = raw.indexOf("\n");
        if (nl >= 0) raw = raw.slice(nl + 1);
      }

      // Scan in reverse to find the last user line with real text
      const lines = raw.split("\n");
      for (let i = lines.length - 1; i >= 0; i--) {
        const line = lines[i];
        if (!line.trim()) continue;
        if (!RE_TYPE_USER.test(line)) continue;
        try {
          const entry = JSON.parse(line) as Record<string, unknown>;
          const text = extractUserPromptText(entry);
          if (text && !isSystemInjectedText(text)) return text;
        } catch {
          // Truncated line — skip
        }
      }

      // If we already read the entire file, stop
      if (readSize >= fileSize) break;
    }
    return "";
  } finally {
    await fh.close();
  }
}

/**
 * Scan a directory for JSONL session files and create SessionIndexEntry objects.
 * Used as a fallback when sessions-index.json is missing (common for worktree sessions).
 * File reads are parallelized and use head+tail partial reads for performance.
 */
export async function scanJsonlDir(
  dirPath: string,
  options: ScanJsonlDirOptions = {},
): Promise<SessionIndexEntry[]> {
  const scanStats = options.stats;

  let files: string[];
  try {
    files = await readdir(dirPath);
  } catch {
    return [];
  }

  // Filter to JSONL files and apply exclusions
  const targets: Array<{ sessionId: string; filePath: string }> = [];
  for (const file of files) {
    if (!file.endsWith(".jsonl")) continue;
    scanStats && (scanStats.filesTotal += 1);

    const sessionId = basename(file, ".jsonl");
    if (options.excludeSessionIds?.has(sessionId)) {
      scanStats && (scanStats.filesExcluded += 1);
      continue;
    }
    targets.push({ sessionId, filePath: join(dirPath, file) });
  }

  // Read and parse files in parallel using fast head+tail reads
  const results = await parallelMap(
    targets,
    PARALLEL_FILE_READ_LIMIT,
    async ({ sessionId, filePath }) => {
      if (options.namedOnly && !(await getClaudeJsonlCustomTitle(filePath))) {
        scanStats && (scanStats.filesRead += 1);
        return null;
      }
      const entry = await parseClaudeJsonlFileFast(sessionId, filePath);
      if (entry) {
        addSessionTranscriptPaths(entry, [filePath]);
        scanStats && (scanStats.filesRead += 1);
        scanStats && (scanStats.entriesReturned += 1);
      } else {
        scanStats && (scanStats.filesRead += 1);
      }
      return entry;
    },
  );

  return results.filter((e): e is SessionIndexEntry => e !== null);
}

export async function getAllRecentSessions(
  options: GetRecentSessionsOptions = {},
): Promise<GetRecentSessionsResult> {
  const totalStartedAt = process.hrtime.bigint();
  const durations: Record<string, number> = {};
  const perfStats = createRecentSessionsPerfStats();

  const limit = options.limit ?? 20;
  const offset = options.offset ?? 0;
  const filterProjectPath = options.projectPath;
  const shouldLoadClaude = options.provider !== "codex";
  const shouldLoadCodex = options.provider !== "claude";
  const includeOnlyNamedClaude = options.namedOnly === true;

  const projectsDir = join(homedir(), ".claude", "projects");
  const entries: SessionIndexEntry[] = [];

  let projectDirs: string[];
  const loadProjectDirsStartedAt = process.hrtime.bigint();
  try {
    projectDirs = await readdir(projectsDir);
  } catch {
    // ~/.claude/projects doesn't exist
    projectDirs = [];
  }
  markDuration(durations, "loadClaudeProjectDirs", loadProjectDirsStartedAt);

  const normalizedFilterPath = filterProjectPath
    ? normalizeWorktreePath(filterProjectPath)
    : null;
  const filterRepositoryRoot = normalizedFilterPath
    ? (await repositoryRoots.resolvePath(normalizedFilterPath)) ??
      normalizedFilterPath
    : null;

  // --- Load Claude and Codex sessions in parallel ---

  const loadClaudeStartedAt = process.hrtime.bigint();
  const claudeEntriesPromise = (async (): Promise<SessionIndexEntry[]> => {
    if (!shouldLoadClaude) return [];

    // A sibling worktree can have any slug. Load before filtering so the
    // first project-filtered request works without an earlier global listing.
    const relevantDirs = projectDirs.filter((dirName) => !dirName.startsWith("."));
    perfStats.claudeProjectDirs = relevantDirs.length;

    // Process directories in parallel
    const dirResults = await parallelMap(
      relevantDirs,
      PARALLEL_FILE_READ_LIMIT,
      async (dirName) => {
        const dirPath = join(projectsDir, dirName);
        const indexPath = join(dirPath, "sessions-index.json");
        let raw: string | null = null;
        try {
          raw = await readFile(indexPath, "utf-8");
        } catch {
          // No sessions-index.json — will try JSONL scan for worktree dirs
        }

        const result: {
          entries: SessionIndexEntry[];
          indexDirs: number;
          indexEntries: number;
          jsonlOnlyDirs: number;
          jsonlStats: JsonlScanStats;
        } = {
          entries: [],
          indexDirs: 0,
          indexEntries: 0,
          jsonlOnlyDirs: 0,
          jsonlStats: { filesTotal: 0, filesExcluded: 0, filesRead: 0, entriesReturned: 0 },
        };

        if (raw !== null) {
          result.indexDirs = 1;

          let index: RawSessionIndexFile;
          try {
            index = JSON.parse(raw) as RawSessionIndexFile;
          } catch {
            console.error(`[sessions-index] Failed to parse ${indexPath}`);
            return result;
          }

          if (!Array.isArray(index.entries)) return result;

          const indexedIds = new Set<string>();
          for (const entry of index.entries) {
            // Mark as indexed even when filtered out so the JSONL scan below
            // does not read the same transcript again.
            indexedIds.add(entry.sessionId);

            let name: string | undefined;
            if (includeOnlyNamedClaude) {
              // Sozoro/SDK renames only append a JSONL custom-title line, so
              // the index customTitle alone misses renamed sessions.
              const jsonlTitle = await getClaudeJsonlCustomTitle(
                entry.fullPath || join(dirPath, `${entry.sessionId}.jsonl`),
              );
              // Only an absent JSONL title falls back to the index. A cleared
              // title ("") must not resurrect a stale index customTitle.
              name = jsonlTitle !== undefined ? jsonlTitle : entry.customTitle;
              if (!name) continue;
            }

            const hydrated = await hydrateClaudeIndexedEntry(dirPath, entry);
            if (hydrated) {
              // fullPath can be stale (moved projects); keep the directory
              // copy too. Missing files are a no-match for content search.
              addSessionTranscriptPaths(hydrated, [
                join(dirPath, `${entry.sessionId}.jsonl`),
                ...(entry.fullPath ? [entry.fullPath] : []),
              ]);
              if (name && !hydrated.name) hydrated.name = name;
              result.entries.push(hydrated);
              result.indexEntries += 1;
            }
          }

          if (includeOnlyNamedClaude) {
            perfStats.claudeNamedOnlyFastPathUsed = true;
          }
          const scanned = await scanJsonlDir(dirPath, {
            excludeSessionIds: indexedIds,
            stats: result.jsonlStats,
            namedOnly: includeOnlyNamedClaude,
          });
          result.entries.push(...scanned);
        } else {
          if (includeOnlyNamedClaude) {
            perfStats.claudeNamedOnlyFastPathUsed = true;
          }

          result.jsonlOnlyDirs = 1;
          const scanned = await scanJsonlDir(dirPath, {
            stats: result.jsonlStats,
            namedOnly: includeOnlyNamedClaude,
          });
          result.entries.push(...scanned);
        }

        return result;
      },
    );

    // Aggregate stats and entries
    const allEntries: SessionIndexEntry[] = [];
    for (const r of dirResults) {
      allEntries.push(...r.entries);
      perfStats.claudeIndexDirs += r.indexDirs;
      perfStats.claudeIndexEntries += r.indexEntries;
      perfStats.claudeJsonlOnlyDirs += r.jsonlOnlyDirs;
      perfStats.claudeJsonlFilesTotal += r.jsonlStats.filesTotal;
      perfStats.claudeJsonlFilesExcluded += r.jsonlStats.filesExcluded;
      perfStats.claudeJsonlFilesRead += r.jsonlStats.filesRead;
      perfStats.claudeJsonlEntries += r.jsonlStats.entriesReturned;
    }
    return allEntries;
  })();

  const loadCodexStartedAt = process.hrtime.bigint();
  const codexEntriesPromise = (async (): Promise<SessionIndexEntry[]> => {
    if (!shouldLoadCodex) return [];
    const codexPerf: CodexRecentPerfStats = {
      filesTotal: 0,
      filesRead: 0,
      entriesReturned: 0,
    };
    // Codex files are all parsed anyway; the project filter is applied after
    // repository grouping so sibling worktree sessions match their repository.
    const codexEntries = await getAllRecentCodexSessions({
      perfStats: codexPerf,
    });
    perfStats.codexFilesTotal = codexPerf.filesTotal;
    perfStats.codexFilesRead = codexPerf.filesRead;
    perfStats.codexEntries = codexPerf.entriesReturned;
    return codexEntries;
  })();

  // Wait for both Claude and Codex loading to complete in parallel
  const [claudeEntries, codexEntries] = await Promise.all([
    claudeEntriesPromise,
    codexEntriesPromise,
  ]);
  markDuration(durations, "loadClaudeSessions", loadClaudeStartedAt);
  markDuration(durations, "loadCodexSessions", loadCodexStartedAt);

  // Combine results and deduplicate by sessionId.
  // The same session can appear in both the main project dir and a worktree dir
  // (Claude CLI writes to both sessions-index.json files).  Keep the entry with
  // richer data (more non-empty fields) so the UI shows correct metadata.
  const combined = [...claudeEntries, ...codexEntries];
  const seen = new Map<string, SessionIndexEntry>();
  for (const entry of combined) {
    const existing = seen.get(entry.sessionId);
    if (!existing) {
      seen.set(entry.sessionId, entry);
    } else {
      // Keep every transcript (worktree copies, Codex rollout segments) so
      // content search sees the whole session whichever entry wins.
      const paths = [
        ...(sessionTranscriptPaths.get(existing) ?? []),
        ...(sessionTranscriptPaths.get(entry) ?? []),
      ];
      addSessionTranscriptPaths(existing, paths);
      addSessionTranscriptPaths(entry, paths);
      // Pick the entry with more populated fields
      const score = (e: SessionIndexEntry): number =>
        (e.firstPrompt ? 1 : 0) +
        (e.gitBranch ? 1 : 0) +
        (e.created ? 1 : 0) +
        (e.modified ? 1 : 0) +
        (e.name ? 1 : 0) +
        (e.summary ? 1 : 0) +
        (e.lastPrompt ? 1 : 0);
      const winner = score(entry) > score(existing) ? entry : existing;
      // Activity time and latest prompt come from the newest copy: a Codex
      // continuation segment keeps the same thread ID but holds the recent
      // turns, while the richer base segment stops at the split.
      const newer =
        recentModifiedTime(entry.modified) > recentModifiedTime(existing.modified)
          ? entry
          : existing;
      if (newer !== winner) {
        winner.modified = newer.modified;
        // A segment with a single prompt reports it as firstPrompt only.
        const latestPrompt = newer.lastPrompt || newer.firstPrompt;
        if (latestPrompt && latestPrompt !== winner.firstPrompt) {
          winner.lastPrompt = latestPrompt;
        }
      }
      seen.set(entry.sessionId, winner);
    }
  }
  entries.push(...seen.values());

  const groupStartedAt = process.hrtime.bigint();
  await groupEntriesByRepository(entries);
  markDuration(durations, "groupByRepository", groupStartedAt);

  // Filter out archived sessions
  const archivedIds = options.archivedSessionIds;
  let filtered = archivedIds
    ? entries.filter((e) => !archivedIds.has(e.sessionId))
    : [...entries];
  perfStats.counts.beforeArchive = entries.length;
  perfStats.counts.afterArchive = filtered.length;

  // Apply the same repository filter to both providers after grouping.
  if (normalizedFilterPath) {
    filtered = filtered.filter(
      (e) =>
        e.projectPath === normalizedFilterPath ||
        e.projectPath === filterRepositoryRoot,
    );
  }

  // Filter by provider
  if (options.provider) {
    filtered = filtered.filter((e) => e.provider === options.provider);
  }
  perfStats.counts.afterProvider = filtered.length;

  // Exact provider session lookup. Apply before pagination so old sessions
  // remain resolvable even when they are outside the first recent page.
  if (options.sessionId) {
    filtered = filtered.filter((e) => e.sessionId === options.sessionId);
  }

  // Filter named only
  if (options.namedOnly) {
    filtered = filtered.filter((e) => e.name != null && e.name !== "");
  }
  perfStats.counts.afterNamedOnly = filtered.length;

  const contentSearchQuery =
    options.searchContent && options.searchQuery?.trim()
      ? options.searchQuery
      : undefined;

  // Filter by search query (name, firstPrompt, lastPrompt, summary, project,
  // branch). Content search matches after sorting (bounded walk below).
  if (options.searchQuery && !contentSearchQuery) {
    const q = options.searchQuery;
    filtered = filtered
      .map((e) => matchRecentSessionSearch(e, q))
      .filter((e): e is SessionIndexEntry => e !== null);
  }
  perfStats.counts.afterSearch = filtered.length;

  if (options.sessionFilter) {
    filtered = filtered.filter(options.sessionFilter);
  }

  // Sort by modified descending
  const sortStartedAt = process.hrtime.bigint();
  filtered.sort((a, b) => {
    // Unparseable timestamps (e.g. an empty `modified`) sort last; a NaN
    // comparator result would scramble the whole order.
    const ta = recentModifiedTime(a.modified);
    const tb = recentModifiedTime(b.modified);
    return tb - ta;
  });
  markDuration(durations, "sortSessions", sortStartedAt);

  const paginateStartedAt = process.hrtime.bigint();
  let sliced: SessionIndexEntry[];
  let hasMore: boolean;
  let pinnedSessions: SessionIndexEntry[] | undefined;
  let contentSearchIncomplete = false;
  let contentSearchFilesRead: number | undefined;
  if (contentSearchQuery) {
    const contentSearch = (candidates: readonly SessionIndexEntry[], needed: number) =>
      searchRecentSessionContent(candidates, {
        query: contentSearchQuery,
        needed,
        transcriptPaths: transcriptPathsForEntry,
        maxFiles: options.contentSearchLimits?.maxFiles,
        budgetMs: options.contentSearchLimits?.budgetMs,
      });
    const [page, pinned] = await Promise.all([
      contentSearch(filtered, offset + limit + 1),
      options.pinnedSessionKeys
        ? contentSearch(
            selectPinnedRecentSessions(filtered, options.pinnedSessionKeys),
            Number.POSITIVE_INFINITY,
          )
        : undefined,
    ]);
    const matched = page.matches.map(({ session, searchMatch }) => ({
      ...session,
      searchMatch,
    }));
    sliced = matched.slice(offset, offset + limit);
    contentSearchIncomplete = page.incomplete;
    contentSearchFilesRead = page.filesRead;
    hasMore = matched.length > offset + limit || page.incomplete;
    pinnedSessions = pinned?.matches.map(({ session, searchMatch }) => ({
      ...session,
      searchMatch,
    }));
  } else {
    sliced = filtered.slice(offset, offset + limit);
    hasMore = offset + limit < filtered.length;
    pinnedSessions = options.pinnedSessionKeys
      ? selectPinnedRecentSessions(filtered, options.pinnedSessionKeys)
      : undefined;
  }
  perfStats.counts.returned = sliced.length;
  markDuration(durations, "paginate", paginateStartedAt);

  // Supplement missing lastPrompt for Claude sessions (sessions-index.json
  // doesn't include lastPrompt).  Only the paginated page (plus requested
  // pinned sessions) is processed so the number of tail reads stays bounded.
  const supplementStartedAt = process.hrtime.bigint();
  const needLastPrompt = [
    ...new Set([...sliced, ...(pinnedSessions ?? [])]),
  ].filter(
    (e) => e.provider === "claude" && !e.lastPrompt && e.projectPath,
  );
  if (needLastPrompt.length > 0) {
    const projectsDir = join(homedir(), ".claude", "projects");
    await parallelMap(needLastPrompt, PARALLEL_FILE_READ_LIMIT, async (entry) => {
      // After repository grouping, projectPath is the repository root but the
      // JSONL still lives under the worktree cwd (resumeCwd), so prefer it.
      const slug = pathToSlug(entry.resumeCwd ?? entry.projectPath);
      const jsonlPath = join(projectsDir, slug, `${entry.sessionId}.jsonl`);
      const lp = await extractLastPromptFromTail(jsonlPath);
      if (lp && lp !== entry.firstPrompt) {
        entry.lastPrompt = lp;
      }
    });
  }
  markDuration(durations, "supplementLastPrompt", supplementStartedAt);

  markDuration(durations, "total", totalStartedAt);
  logRecentSessionsPerf(options, durations, perfStats);

  return {
    sessions: sliced,
    hasMore,
    ...(pinnedSessions ? { pinnedSessions } : {}),
    ...(contentSearchIncomplete ? { contentSearchIncomplete } : {}),
    ...(contentSearchFilesRead !== undefined ? { contentSearchFilesRead } : {}),
  };
}

interface CodexRecentOptions {
  perfStats?: CodexRecentPerfStats;
}

interface CodexRecentPerfStats {
  filesTotal: number;
  filesRead: number;
  entriesReturned: number;
}

export interface CodexSessionIndexMetadata {
  codexSettings?: SessionIndexEntry["codexSettings"];
  resumeCwd?: string;
  /** First user prompt parsed from the rollout file. The thread/list API
   *  only exposes a preview blob, so these three text fields let recent-
   *  session entries carry the real first/last/summary texts. */
  firstPrompt?: string;
  /** Last user prompt; omitted when identical to firstPrompt. */
  lastPrompt?: string;
  /** Last assistant message text — the closest thing to a session summary. */
  summary?: string;
}

interface CodexSessionParseResult {
  entry: SessionIndexEntry;
  threadId: string;
}

async function listCodexSessionFiles(): Promise<string[]> {
  const root = join(homedir(), ".codex", "sessions");
  const files: string[] = [];
  const stack = [root];

  while (stack.length > 0) {
    const dir = stack.pop()!;
    let children: Dirent[];
    try {
      children = await readdir(dir, { withFileTypes: true });
    } catch {
      continue;
    }
    for (const child of children) {
      const p = join(dir, child.name);
      if (child.isDirectory()) {
        stack.push(p);
      } else if (child.isFile() && p.endsWith(".jsonl")) {
        files.push(p);
      }
    }
  }

  return files;
}

function parseCodexSessionJsonl(raw: string, fallbackSessionId: string): CodexSessionParseResult | null {
  const lines = raw.split("\n");
  let threadId = fallbackSessionId;
  let projectPath = "";
  let resumeCwd = "";
  let gitBranch = "";
  let repositoryUrl = "";
  let created = "";
  let modified = "";
  let firstPrompt = "";
  let lastPrompt = "";
  let summary = "";
  let hasMessages = false;
  let lastAssistantText = "";
  let agentNickname: string | undefined;
  let agentRole: string | undefined;
  // Settings extracted from turn_context and thread_settings_applied entries.
  let approvalPolicy: string | undefined;
  let approvalsReviewer: string | undefined;
  let sandboxMode: string | undefined;
  let model: string | undefined;
  let modelReasoningEffort: string | undefined;
  let serviceTier: string | undefined;
  let hasThreadSettingsServiceTier = false;
  let networkAccessEnabled: boolean | undefined;
  let webSearchMode: string | undefined;

  for (const line of lines) {
    if (!line.trim()) continue;
    let entry: Record<string, unknown>;
    try {
      entry = JSON.parse(line) as Record<string, unknown>;
    } catch {
      const partial = parsePartialCodexLine(line);
      if (partial.timestamp) {
        if (!created) created = partial.timestamp;
        modified = partial.timestamp;
      }
      if (partial.userMessage !== undefined) {
        hasMessages = true;
        if (!firstPrompt) firstPrompt = partial.userMessage;
        lastPrompt = partial.userMessage;
      }
      if (partial.assistantText) {
        hasMessages = true;
        lastAssistantText = partial.assistantText;
      }
      continue;
    }

    const timestamp = entry.timestamp as string | undefined;
    if (timestamp) {
      if (!created) created = timestamp;
      modified = timestamp;
    }

    if (entry.type === "session_meta") {
      const payload = entry.payload as Record<string, unknown> | undefined;
      if (payload) {
        if (isCodexInternalSessionSource(payload.source)) {
          return null;
        }
        if (typeof payload.id === "string" && payload.id.length > 0) {
          threadId = payload.id;
        }
        if (typeof payload.cwd === "string" && payload.cwd.length > 0) {
          resumeCwd = payload.cwd;
          projectPath = normalizeWorktreePath(payload.cwd);
        }
        const git = payload.git as Record<string, unknown> | undefined;
        if (git && typeof git.branch === "string") {
          gitBranch = git.branch;
        }
        if (git && typeof git.repository_url === "string") {
          repositoryUrl = git.repository_url;
        }
        if (typeof payload.agent_nickname === "string" && payload.agent_nickname.length > 0) {
          agentNickname = payload.agent_nickname;
        }
        if (typeof payload.agent_role === "string" && payload.agent_role.length > 0) {
          agentRole = payload.agent_role;
        }
      }
      continue;
    }

    // Extract codex settings from turn_context.
    // Always update (no guard) so the **last** turn_context wins — this is
    // important when sandbox mode or other settings change mid-session.
    if (entry.type === "turn_context") {
      const payload = entry.payload as Record<string, unknown> | undefined;
      if (payload) {
        if (typeof payload.approval_policy === "string") {
          approvalPolicy = payload.approval_policy;
        }
        if (typeof payload.approvals_reviewer === "string") {
          approvalsReviewer = payload.approvals_reviewer;
        }
        const sp = payload.sandbox_policy as Record<string, unknown> | undefined;
        if (sp && typeof sp.type === "string") {
          sandboxMode = sp.type;
        }
        if (typeof payload.model === "string") {
          model = payload.model;
        }
        const collaborationMode = payload.collaboration_mode as Record<string, unknown> | undefined;
        const collaborationSettings = collaborationMode?.settings as Record<string, unknown> | undefined;
        if (typeof collaborationSettings?.reasoning_effort === "string") {
          modelReasoningEffort = collaborationSettings.reasoning_effort;
        }
        // Legacy Codex omitted service_tier for Standard, so a missing value
        // clears Fast until the newer thread_settings_applied format appears.
        // In that format, service_tier is authoritative and turn_context omits
        // it for both speeds.
        if (
          typeof payload.service_tier === "string" ||
          !hasThreadSettingsServiceTier
        ) {
          serviceTier = normalizeCodexServiceTierForClient(
            payload.service_tier,
          );
        }
        if (typeof sp?.network_access === "boolean") {
          networkAccessEnabled = sp.network_access;
        }
        if (typeof payload.web_search === "string") {
          webSearchMode = payload.web_search;
        }
      }
      continue;
    }

    if (entry.type === "event_msg") {
      const payload = entry.payload as Record<string, unknown> | undefined;
      if (payload?.type === "thread_settings_applied") {
        const settings = payload.thread_settings as
          | Record<string, unknown>
          | undefined;
        if (settings && typeof settings.service_tier === "string") {
          serviceTier = normalizeCodexServiceTierForClient(
            settings.service_tier,
          );
          hasThreadSettingsServiceTier = true;
        }
      } else if (
        payload?.type === "user_message" &&
        typeof payload.message === "string"
      ) {
        hasMessages = true;
        if (!firstPrompt) firstPrompt = payload.message;
        lastPrompt = payload.message;
      } else if (
        payload?.type === "agent_message"
        && typeof payload.message === "string"
        && payload.message.trim().length > 0
      ) {
        hasMessages = true;
        lastAssistantText = payload.message;
      }
      continue;
    }

    if (entry.type === "response_item") {
      const payload = entry.payload as Record<string, unknown> | undefined;
      if (!payload || payload.type !== "message") {
        continue;
      }
      const content = payload.content;
      if (!Array.isArray(content)) continue;
      if (payload.role === "user") {
        const text = (content as Array<Record<string, unknown>>)
          .filter((item) => item.type === "input_text" && typeof item.text === "string")
          .map((item) => item.text as string)
          .join("\n")
          .trim();
        if (text && !isCodexInjectedUserContext(text)) {
          hasMessages = true;
          if (!firstPrompt) firstPrompt = text;
          lastPrompt = text;
        }
        continue;
      }
      if (payload.role !== "assistant") continue;
      const text = (content as Array<Record<string, unknown>>)
        .filter((item) => item.type === "output_text" && typeof item.text === "string")
        .map((item) => item.text as string)
        .join("\n")
        .trim();
      if (text.length > 0) {
        hasMessages = true;
        lastAssistantText = text;
      }
    }
  }

  if (model === "codex-auto-review") return null;
  if (isCodexAutoRenameSession(firstPrompt)) return null;
  if (!projectPath || !hasMessages) return null;
  summary = lastAssistantText || summary;

  const codexSettings = (
    approvalPolicy
    || approvalsReviewer
    || sandboxMode
    || model
    || modelReasoningEffort
    || serviceTier
    || networkAccessEnabled !== undefined
    || webSearchMode
  )
    ? {
        approvalPolicy,
        approvalsReviewer,
        sandboxMode,
        model,
        modelReasoningEffort,
        serviceTier,
        networkAccessEnabled,
        webSearchMode,
      }
    : undefined;

  const entry: SessionIndexEntry = {
    sessionId: threadId,
    provider: "codex",
    ...(agentNickname ? { agentNickname } : {}),
    ...(agentRole ? { agentRole } : {}),
    summary: summary || undefined,
    firstPrompt,
    ...(lastPrompt && lastPrompt !== firstPrompt ? { lastPrompt } : {}),
    created,
    modified,
    gitBranch,
    projectPath,
    ...(resumeCwd && resumeCwd !== projectPath ? { resumeCwd } : {}),
    isSidechain: false,
    codexSettings,
  };
  if (repositoryUrl) codexRepositoryUrls.set(entry, repositoryUrl);
  return { threadId, entry };
}

function hasCodexUserMessage(raw: string): boolean {
  for (const line of raw.split("\n")) {
    if (!line.trim()) continue;
    let entry: Record<string, unknown>;
    try {
      entry = JSON.parse(line) as Record<string, unknown>;
    } catch {
      continue;
    }
    const payload = entry.payload as Record<string, unknown> | undefined;
    if (
      entry.type === "event_msg"
      && payload?.type === "user_message"
      && typeof payload.message === "string"
      && !isCodexInjectedUserContext(payload.message)
    ) {
      return true;
    }
    if (
      entry.type === "response_item"
      && payload?.type === "message"
      && payload.role === "user"
      && Array.isArray(payload.content)
    ) {
      const text = (payload.content as Array<Record<string, unknown>>)
        .filter((item) => item.type === "input_text" && typeof item.text === "string")
        .map((item) => item.text as string)
        .join("\n")
        .trim();
      if (text && !isCodexInjectedUserContext(text)) return true;
    }
  }
  return false;
}

/**
 * Fast parse a Codex JSONL file for recent-session list metadata.
 * The first chunk contains session_meta / first prompt; the tail chunk contains
 * the latest prompt, latest assistant summary, and modified timestamp.
 */
/**
 * Parsed rollout metadata keyed by file path and invalidated by mtime / size.
 * Every recent-sessions listing walks all rollouts, and rereading the head and
 * tail of each (large) file dominated listing time. Callers mutate entries
 * (repository grouping, thread names), so cached results are cloned.
 */
const codexParseCache = new Map<
  string,
  {
    mtimeMs: number;
    size: number;
    fallbackSessionId: string;
    result: CodexSessionParseResult | null;
  }
>();
const CODEX_PARSE_CACHE_LIMIT = 20_000;

function cloneCodexParseResult(
  result: CodexSessionParseResult | null,
): CodexSessionParseResult | null {
  if (!result) return null;
  const entry = structuredClone(result.entry);
  // Side-channel metadata is keyed by the entry object; carry it over.
  const repositoryUrl = codexRepositoryUrls.get(result.entry);
  if (repositoryUrl) codexRepositoryUrls.set(entry, repositoryUrl);
  return { entry, threadId: result.threadId };
}

/** Test hook. */
export function clearCodexParseCache(): void {
  codexParseCache.clear();
}

async function parseCodexSessionJsonlFast(
  filePath: string,
  fallbackSessionId: string,
): Promise<CodexSessionParseResult | null> {
  let fileStat;
  try {
    fileStat = await stat(filePath);
  } catch {
    codexParseCache.delete(filePath);
    return null;
  }
  const cached = codexParseCache.get(filePath);
  if (
    cached &&
    cached.mtimeMs === fileStat.mtimeMs &&
    cached.size === fileStat.size &&
    cached.fallbackSessionId === fallbackSessionId
  ) {
    return cloneCodexParseResult(cached.result);
  }
  const result = await parseCodexSessionJsonlFastUncached(
    filePath,
    fallbackSessionId,
  );
  codexParseCache.delete(filePath);
  codexParseCache.set(filePath, {
    mtimeMs: fileStat.mtimeMs,
    size: fileStat.size,
    fallbackSessionId,
    result: cloneCodexParseResult(result),
  });
  while (codexParseCache.size > CODEX_PARSE_CACHE_LIMIT) {
    const oldest = codexParseCache.keys().next().value;
    if (oldest === undefined) break;
    codexParseCache.delete(oldest);
  }
  return result;
}

async function parseCodexSessionJsonlFastUncached(
  filePath: string,
  fallbackSessionId: string,
): Promise<CodexSessionParseResult | null> {
  let fh;
  try {
    fh = await open(filePath, "r");
  } catch {
    return null;
  }

  try {
    const fileStat = await fh.stat();
    const fileSize = fileStat.size;
    if (fileSize === 0) return null;

    if (fileSize <= CODEX_HEAD_BYTES + CODEX_TAIL_BYTES) {
      const buf = Buffer.alloc(fileSize);
      await fh.read(buf, 0, fileSize, 0);
      return parseCodexSessionJsonl(buf.toString("utf-8"), fallbackSessionId);
    }

    const headBuf = Buffer.alloc(CODEX_HEAD_BYTES);
    await fh.read(headBuf, 0, CODEX_HEAD_BYTES, 0);

    let tailBytes = CODEX_TAIL_BYTES;
    while (true) {
      const tailBuf = Buffer.alloc(tailBytes);
      await fh.read(tailBuf, 0, tailBytes, fileSize - tailBytes);
      const tailRaw = tailBuf.toString("utf-8");
      const firstNewline = tailRaw.indexOf("\n");
      const cleanTail = firstNewline >= 0 ? tailRaw.slice(firstNewline + 1) : "";
      const partialRaw = `${headBuf.toString("utf-8")}\n${cleanTail}`;
      const parsed = parseCodexSessionJsonl(partialRaw, fallbackSessionId);
      if (
        hasCodexUserMessage(cleanTail)
        || tailBytes >= Math.min(fileSize, CODEX_MAX_TAIL_BYTES)
      ) {
        return parsed;
      }
      tailBytes = Math.min(tailBytes * 2, fileSize, CODEX_MAX_TAIL_BYTES);
    }
  } finally {
    await fh.close();
  }
}

function isCodexInternalSessionSource(source: unknown): boolean {
  // Non-interactive `codex exec` runs (e.g. image generation helpers in temp
  // dirs) are excluded like app-server thread/list does with its source kinds
  // (cli / vscode / appServer), so index-backed listings match.
  if (source === "exec") return true;
  const sourceObj = asObject(source);
  return sourceObj?.subagent !== undefined;
}

/**
 * Return the last custom-title value in [text]. An empty string means the
 * title was explicitly cleared; undefined means no custom-title line exists.
 */
function extractClaudeCustomTitleFromText(text: string): string | undefined {
  let customTitle: string | undefined;
  for (const line of text.split("\n")) {
    if (!RE_TYPE_CUSTOM_TITLE.test(line)) continue;
    const match = line.match(RE_CUSTOM_TITLE);
    if (match) customTitle = match[1];
  }
  return customTitle;
}

/**
 * Return the last title Claude gave the session in [text], or undefined when
 * [text] has no `ai-title` line. Claude Code writes these lines itself, for
 * every session, a few seconds after the first prompt.
 */
function extractClaudeAiTitleFromText(text: string): string | undefined {
  if (!text.includes('"ai-title"')) return undefined;
  let aiTitle: string | undefined;
  for (const line of text.split("\n")) {
    if (!RE_TYPE_AI_TITLE.test(line)) continue;
    const match = line.match(RE_AI_TITLE);
    if (!match) continue;
    try {
      const title = (JSON.parse(match[1]) as string).trim();
      if (title) aiTitle = title;
    } catch { /* skip */ }
  }
  return aiTitle;
}

/** Largest tail read when looking for Claude's own title. */
const AI_TITLE_MAX_TAIL = 131072; // 128KB

/**
 * Find Claude's own title near the end of a transcript. Claude repeats the
 * title after each turn, so the tail holds it; the read grows from
 * [startBytes] up to AI_TITLE_MAX_TAIL because large tool results can push it
 * back.
 */
async function findClaudeAiTitleInTail(
  fh: FileHandle,
  fileSize: number,
  startBytes = TAIL_BYTES,
): Promise<string | undefined> {
  for (let bytes = startBytes; ; bytes *= 2) {
    const readSize = Math.min(bytes, fileSize, AI_TITLE_MAX_TAIL);
    const buf = Buffer.alloc(readSize);
    await fh.read(buf, 0, readSize, fileSize - readSize);
    const title = extractClaudeAiTitleFromText(buf.toString("utf-8"));
    if (title) return title;
    if (readSize >= fileSize || readSize >= AI_TITLE_MAX_TAIL) return undefined;
  }
}

async function getClaudeJsonlAiTitle(filePath: string): Promise<string | undefined> {
  let fh;
  try {
    fh = await open(filePath, "r");
  } catch {
    return undefined;
  }
  try {
    const { size } = await fh.stat();
    if (size === 0) return undefined;
    return await findClaudeAiTitleInTail(fh, size);
  } finally {
    await fh.close();
  }
}

async function getClaudeJsonlCustomTitle(filePath: string): Promise<string | undefined> {
  let fh;
  try {
    fh = await open(filePath, "r");
  } catch {
    return undefined;
  }

  try {
    const fileStat = await fh.stat();
    const fileSize = fileStat.size;
    if (fileSize === 0) return undefined;
    if (fileSize <= HEAD_BYTES + TAIL_BYTES) {
      const buf = Buffer.alloc(fileSize);
      await fh.read(buf, 0, fileSize, 0);
      // Keep "" (explicitly cleared) distinct from undefined (no title line).
      return extractClaudeCustomTitleFromText(buf.toString("utf-8"));
    }

    const headBuf = Buffer.alloc(HEAD_BYTES);
    await fh.read(headBuf, 0, HEAD_BYTES, 0);
    const headTitle = extractClaudeCustomTitleFromText(headBuf.toString("utf-8"));

    const tailBuf = Buffer.alloc(TAIL_BYTES);
    await fh.read(tailBuf, 0, TAIL_BYTES, fileSize - TAIL_BYTES);
    const tailRaw = tailBuf.toString("utf-8");
    const firstNewline = tailRaw.indexOf("\n");
    const cleanTail = firstNewline >= 0 ? tailRaw.slice(firstNewline + 1) : "";
    // Custom titles are last-wins: a cleared title in the tail overrides a
    // title written near the start of the transcript. Return the value as-is
    // so callers can tell a cleared title ("") from an absent one (undefined).
    return extractClaudeCustomTitleFromText(cleanTail) ?? headTitle;
  } finally {
    await fh.close();
  }
}

/**
 * Look up the saved name (customTitle) for a Claude Code session.
 * Returns the name if found, or undefined.
 */
export async function getClaudeSessionName(
  projectPath: string,
  claudeSessionId: string,
): Promise<string | undefined> {
  const slug = pathToSlug(projectPath);
  const dirPath = join(homedir(), ".claude", "projects", slug);
  const indexPath = join(dirPath, "sessions-index.json");

  // A missing or unreadable index is not fatal: the transcript is the source
  // of truth for custom titles, so fall through with no index entry.
  let index: RawSessionIndexFile | null = null;
  try {
    index = JSON.parse(await readFile(indexPath, "utf-8")) as RawSessionIndexFile;
  } catch {
    index = null;
  }

  const entry = Array.isArray(index?.entries)
    ? index.entries.find((e) => e.sessionId === claudeSessionId)
    : undefined;

  const jsonlTitle = await getClaudeJsonlCustomTitle(
    entry?.fullPath || join(dirPath, `${claudeSessionId}.jsonl`),
  );
  if (jsonlTitle !== undefined) {
    // A cleared title ("") means the session has no name. Do not fall back to
    // a stale sessions-index customTitle in that case.
    return jsonlTitle || undefined;
  }
  return entry?.customTitle || undefined;
}

/**
 * Look up the title Claude itself gave a session. Claude Code writes it to
 * the transcript a few seconds after the first prompt; a session the user has
 * not named is shown under it.
 */
export async function getClaudeSessionAiTitle(
  projectPath: string,
  claudeSessionId: string,
): Promise<string | undefined> {
  return getClaudeJsonlAiTitle(
    join(
      homedir(),
      ".claude",
      "projects",
      pathToSlug(projectPath),
      `${claudeSessionId}.jsonl`,
    ),
  );
}

/**
 * Rename a Claude Code session using the Claude Agent SDK's transcript mutation.
 * The SDK appends a custom-title entry to the session JSONL instead of creating
 * sessions-index.json entries, matching Claude CLI storage semantics.
 */
export async function renameClaudeSession(
  projectPath: string,
  claudeSessionId: string,
  name: string | null,
): Promise<boolean> {
  if (name) {
    try {
      await renameClaudeSdkSession(claudeSessionId, name, { dir: projectPath });
      return true;
    } catch {
      return false;
    }
  }

  // The SDK renameSession API intentionally rejects empty titles. For clear,
  // write the same transcript metadata shape with an empty last-wins title,
  // and never create a private sessions-index entry for a metadata-only
  // mutation.
  let changed = false;
  try {
    const jsonlPath = await findSessionJsonlPath(claudeSessionId);
    if (jsonlPath) {
      await appendFile(
        jsonlPath,
        JSON.stringify({
          type: "custom-title",
          customTitle: "",
          sessionId: claudeSessionId,
        }) + "\n",
      );
      changed = true;
    }
  } catch {
    // Fall through to best-effort index cleanup.
  }

  const slug = pathToSlug(projectPath);
  const indexPath = join(homedir(), ".claude", "projects", slug, "sessions-index.json");

  let index: RawSessionIndexFile | null = null;
  try {
    const raw = await readFile(indexPath, "utf-8");
    index = JSON.parse(raw) as RawSessionIndexFile;
  } catch {
    return changed;
  }

  if (index && Array.isArray(index.entries)) {
    const entry = index.entries.find((e) => e.sessionId === claudeSessionId);
    if (entry) {
      delete entry.customTitle;
      await writeFile(indexPath, JSON.stringify(index, null, 2), "utf-8");
      return true;
    }
  }

  return changed;
}

/**
 * Read the Codex session_index.jsonl and build a threadId → name map.
 */
export async function loadCodexSessionNames(): Promise<Map<string, string>> {
  const indexPath = join(homedir(), ".codex", "session_index.jsonl");
  const names = new Map<string, string>();

  let raw: string;
  try {
    raw = await readFile(indexPath, "utf-8");
  } catch {
    return names;
  }

  // Append-only: later entries override earlier ones for the same id
  for (const line of raw.split("\n")) {
    if (!line.trim()) continue;
    try {
      const entry = JSON.parse(line) as { id?: string; thread_name?: string };
      if (entry.id && typeof entry.thread_name === "string") {
        if (entry.thread_name) {
          names.set(entry.id, entry.thread_name);
        } else {
          names.delete(entry.id);
        }
      }
    } catch {
      // skip malformed
    }
  }

  return names;
}

export async function loadCodexSessionProfiles(): Promise<Map<string, string>> {
  const path = join(homedir(), ".codex", "ccpocket-session-profiles.json");
  let raw: string;
  try {
    raw = await readFile(path, "utf-8");
  } catch {
    return new Map();
  }

  let parsed: unknown;
  try {
    parsed = JSON.parse(raw) as unknown;
  } catch {
    return new Map();
  }
  if (!parsed || typeof parsed !== "object" || Array.isArray(parsed)) {
    return new Map();
  }

  const profiles = new Map<string, string>();
  for (const [threadId, profile] of Object.entries(
    parsed as Record<string, unknown>,
  )) {
    if (typeof profile === "string" && profile.trim().length > 0) {
      profiles.set(threadId, profile.trim());
    }
  }
  return profiles;
}

export async function saveCodexSessionProfile(
  threadId: string,
  profile: string | null,
): Promise<void> {
  const path = join(homedir(), ".codex", "ccpocket-session-profiles.json");
  const existing = await loadCodexSessionProfiles();
  if (profile && profile.trim().length > 0) {
    existing.set(threadId, profile.trim());
  } else {
    existing.delete(threadId);
  }
  const next = Object.fromEntries(existing.entries());
  await writeFile(path, JSON.stringify(next, null, 2), "utf-8");
}

export async function loadCodexSessionAdditionalWritableRoots(): Promise<
  Map<string, string[]>
> {
  const path = join(
    homedir(),
    ".codex",
    "ccpocket-session-additional-writable-roots.json",
  );
  let raw: string;
  try {
    raw = await readFile(path, "utf-8");
  } catch {
    return new Map();
  }

  let parsed: unknown;
  try {
    parsed = JSON.parse(raw) as unknown;
  } catch {
    return new Map();
  }
  if (!parsed || typeof parsed !== "object" || Array.isArray(parsed)) {
    return new Map();
  }

  const rootsByThread = new Map<string, string[]>();
  for (const [threadId, roots] of Object.entries(
    parsed as Record<string, unknown>,
  )) {
    const normalized = sanitizeAdditionalWritableRoots(roots);
    if (normalized.length > 0) {
      rootsByThread.set(threadId, normalized);
    }
  }
  return rootsByThread;
}

export async function saveCodexSessionAdditionalWritableRoots(
  threadId: string,
  roots: string[] | null,
): Promise<void> {
  const path = join(
    homedir(),
    ".codex",
    "ccpocket-session-additional-writable-roots.json",
  );
  const existing = await loadCodexSessionAdditionalWritableRoots();
  const normalized = sanitizeAdditionalWritableRoots(roots);
  if (normalized.length > 0) {
    existing.set(threadId, normalized);
  } else {
    existing.delete(threadId);
  }
  const next = Object.fromEntries(existing.entries());
  await writeFile(path, JSON.stringify(next, null, 2), "utf-8");
}

function sanitizeAdditionalWritableRoots(value: unknown): string[] {
  if (!Array.isArray(value)) return [];
  const roots = new Map<string, string>();
  for (const root of value) {
    if (typeof root !== "string") continue;
    const trimmed = root.trim();
    if (!trimmed) continue;
    if (!roots.has(trimmed)) {
      roots.set(trimmed, trimmed);
    }
  }
  return [...roots.values()];
}

/**
 * Rename a Codex session by appending to ~/.codex/session_index.jsonl.
 * Passing `null` or empty name writes an empty thread_name to effectively clear it.
 */
export async function renameCodexSession(
  threadId: string,
  name: string | null,
): Promise<boolean> {
  try {
    const indexPath = join(homedir(), ".codex", "session_index.jsonl");
    const entry = JSON.stringify({
      id: threadId,
      thread_name: name ?? "",
      updated_at: new Date().toISOString(),
    });
    await appendFile(indexPath, entry + "\n");
    return true;
  } catch {
    return false;
  }
}

async function getAllRecentCodexSessions(options: CodexRecentOptions = {}): Promise<SessionIndexEntry[]> {
  const files = await listCodexSessionFiles();
  const entries: SessionIndexEntry[] = [];
  options.perfStats && (options.perfStats.filesTotal = files.length);

  // Load thread names from session_index.jsonl
  const threadNames = await loadCodexSessionNames();
  const threadProfiles = await loadCodexSessionProfiles();
  const threadAdditionalWritableRoots =
    await loadCodexSessionAdditionalWritableRoots();

  const parsedResults = await parallelMap(
    files,
    PARALLEL_FILE_READ_LIMIT,
    async (filePath) => {
      const fallbackSessionId = basename(filePath, ".jsonl");
      return parseCodexSessionJsonlFast(filePath, fallbackSessionId);
    },
  );

  for (const [index, parsed] of parsedResults.entries()) {
    options.perfStats && (options.perfStats.filesRead += 1);
    if (!parsed) continue;
    addSessionTranscriptPaths(parsed.entry, [files[index]]);
    attachCodexThreadMetadata(parsed, {
      threadNames,
      threadProfiles,
      threadAdditionalWritableRoots,
    });
    entries.push(parsed.entry);
    options.perfStats && (options.perfStats.entriesReturned += 1);
  }

  return entries;
}

function attachCodexThreadMetadata(
  parsed: CodexSessionParseResult,
  metadata: {
    threadNames: ReadonlyMap<string, string>;
    threadProfiles: ReadonlyMap<string, string>;
    threadAdditionalWritableRoots: ReadonlyMap<string, string[]>;
  },
): void {
  // Attach thread name if available
  const threadName = metadata.threadNames.get(parsed.threadId);
  if (threadName) {
    parsed.entry.name = threadName;
  }
  const threadProfile = metadata.threadProfiles.get(parsed.threadId);
  if (threadProfile) {
    parsed.entry.codexSettings = {
      ...(parsed.entry.codexSettings ?? {}),
      profile: threadProfile,
    };
  }
  const additionalWritableRoots = metadata.threadAdditionalWritableRoots.get(
    parsed.threadId,
  );
  if (additionalWritableRoots) {
    parsed.entry.codexSettings = {
      ...(parsed.entry.codexSettings ?? {}),
      additionalWritableRoots,
    };
  }
}

/**
 * Convert a rollout-scan Codex entry to the shape produced from app-server
 * `thread/list` (projectPath is the raw thread cwd, not the repository root),
 * so pinned keys built from either source stay identical.
 */
export function codexEntryAsThreadListShape(
  entry: SessionIndexEntry,
): SessionIndexEntry {
  const cwd = entry.resumeCwd ?? entry.projectPath;
  const { resumeCwd: _resumeCwd, ...rest } = entry;
  // Mirrors codexThreadToRecentSession: resumeCwd is only reported for
  // worktree cwds (where the rollout parser normalizes the project path).
  return {
    ...rest,
    projectPath: cwd,
    ...(cwd !== normalizeWorktreePath(cwd) ? { resumeCwd: cwd } : {}),
  };
}

export interface GetPinnedCodexSessionsOptions {
  threadIds: readonly string[];
  /** Exact thread cwd filter, matching app-server `thread/list` `cwd`. */
  projectPath?: string;
  namedOnly?: boolean;
  searchQuery?: string;
  archivedSessionIds?: ReadonlySet<string>;
  sessionFilter?: (session: SessionIndexEntry) => boolean;
}

/**
 * Targeted lookup for pinned Codex threads when the page itself came from
 * app-server `thread/list`. Only rollout files whose names match the requested
 * thread IDs are parsed (one directory walk, no full history parse). Entries
 * use the `thread/list` shape (projectPath = cwd) and are filtered with the
 * local equivalents of the listing filters. Search uses the same local
 * name/firstPrompt/lastPrompt/summary match as the rollout listing.
 */
export async function getPinnedCodexSessions(
  options: GetPinnedCodexSessionsOptions,
): Promise<SessionIndexEntry[]> {
  const archived = options.archivedSessionIds;
  const wantedThreadIds = new Set(
    options.threadIds.filter((id) => id.length > 0 && !archived?.has(id)),
  );
  if (wantedThreadIds.size === 0) return [];

  const files = await listCodexSessionFiles();
  const targets = files.filter((filePath) =>
    matchingCodexThreadIdFromFilePath(filePath, wantedThreadIds) !== null,
  );
  if (targets.length === 0) return [];

  const [
    parsedResults,
    threadNames,
    threadProfiles,
    threadAdditionalWritableRoots,
  ] = await Promise.all([
    parallelMap(targets, PARALLEL_FILE_READ_LIMIT, async (filePath) => {
      const parsed = await parseCodexSessionJsonlFast(
        filePath,
        basename(filePath, ".jsonl"),
      );
      if (!parsed || !wantedThreadIds.has(parsed.threadId)) return null;
      try {
        return { parsed, modified: (await stat(filePath)).mtimeMs };
      } catch {
        return null;
      }
    }),
    loadCodexSessionNames(),
    loadCodexSessionProfiles(),
    loadCodexSessionAdditionalWritableRoots(),
  ]);

  const newestByThread = new Map<
    string,
    { parsed: CodexSessionParseResult; modified: number }
  >();
  for (const candidate of parsedResults) {
    if (!candidate) continue;
    const existing = newestByThread.get(candidate.parsed.threadId);
    if (!existing || candidate.modified > existing.modified) {
      newestByThread.set(candidate.parsed.threadId, candidate);
    }
  }

  const entries: SessionIndexEntry[] = [];
  for (const { parsed } of newestByThread.values()) {
    attachCodexThreadMetadata(parsed, {
      threadNames,
      threadProfiles,
      threadAdditionalWritableRoots,
    });
    const entry = codexEntryAsThreadListShape(parsed.entry);
    if (
      options.projectPath !== undefined &&
      entry.projectPath !== options.projectPath
    ) {
      continue;
    }
    if (options.namedOnly && !entry.name) continue;
    const searched = options.searchQuery
      ? matchRecentSessionSearch(entry, options.searchQuery)
      : entry;
    if (!searched) continue;
    if (options.sessionFilter && !options.sessionFilter(searched)) continue;
    entries.push(searched);
  }
  return entries.sort(
    (a, b) => recentModifiedTime(b.modified) - recentModifiedTime(a.modified),
  );
}

function matchingCodexThreadIdFromFilePath(
  filePath: string,
  wantedThreadIds: ReadonlySet<string>,
): string | null {
  const fallbackSessionId = basename(filePath, ".jsonl");
  if (wantedThreadIds.has(fallbackSessionId)) return fallbackSessionId;
  for (const threadId of wantedThreadIds) {
    if (
      fallbackSessionId.endsWith(`-${threadId}`)
      || fallbackSessionId.includes(`-${threadId}_`)
    ) {
      return threadId;
    }
  }
  return null;
}

/** Id a rollout file is addressed by in a later segment's `history_base`. */
function recentModifiedTime(modified: string | undefined): number {
  const time = modified ? Date.parse(modified) : Number.NaN;
  return Number.isFinite(time) ? time : 0;
}

const CODEX_ROLLOUT_THREAD_ID_RE =
  /[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/i;

/**
 * Thread IDs that have a plain `.jsonl` rollout, i.e. are covered by the
 * recent session index. Threads Codex only kept as compressed `.jsonl.zst`
 * rollouts are missing here and have to come from app-server `thread/list`.
 * Based on file names (`rollout-<time>-<threadId>[_<segment>].jsonl`), so it
 * costs one directory walk.
 */
export async function listIndexedCodexThreadIds(): Promise<Set<string>> {
  const ids = new Set<string>();
  for (const filePath of await listCodexSessionFiles()) {
    const match = basename(filePath, ".jsonl").match(CODEX_ROLLOUT_THREAD_ID_RE);
    if (match) ids.add(match[0].toLowerCase());
  }
  return ids;
}

function codexRolloutSegmentId(filePath: string): string {
  const name = basename(filePath, ".jsonl");
  const underscore = name.lastIndexOf("_");
  if (underscore >= 0) return name.slice(underscore + 1);
  const match = name.match(/([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})$/i);
  return match ? match[1] : name;
}

/**
 * Codex App edits and `thread/revert` on paginated threads start a new
 * rollout segment whose `session_meta.history_base` keeps the base segment
 * only up to `end_byte_offset`. Resolve that chain into the effective rollout
 * so summaries and history skip the reverted turns.
 */
export async function readCodexRolloutChain(
  filePath: string,
  files: readonly string[],
  endByteOffset?: number,
  depth = 0,
): Promise<string> {
  const buffer = await readFile(filePath);
  const own = endByteOffset === undefined
    ? buffer
    : buffer.subarray(0, Math.min(endByteOffset, buffer.length));
  const firstNewline = own.indexOf(0x0a);
  const headerText = own
    .subarray(0, firstNewline < 0 ? own.length : firstNewline)
    .toString("utf-8");
  let base: { thread_id?: unknown; end_byte_offset?: unknown } | undefined;
  try {
    const header = JSON.parse(headerText) as {
      type?: unknown;
      payload?: { history_base?: typeof base };
    };
    if (header.type === "session_meta") base = header.payload?.history_base;
  } catch {
    base = undefined;
  }
  if (
    !base ||
    typeof base.thread_id !== "string" ||
    typeof base.end_byte_offset !== "number" ||
    depth > 64
  ) {
    return own.toString("utf-8");
  }
  const baseId = base.thread_id;
  const basePath = files.find((file) => codexRolloutSegmentId(file) === baseId);
  if (!basePath) return own.toString("utf-8");
  const prefix = await readCodexRolloutChain(
    basePath,
    files,
    base.end_byte_offset,
    depth + 1,
  );
  const rest = firstNewline < 0 ? "" : own.subarray(firstNewline + 1).toString("utf-8");
  return `${prefix}${prefix.endsWith("\n") || !prefix ? "" : "\n"}${rest}`;
}

async function readCodexHead(filePath: string): Promise<string> {
  const handle = await open(filePath, "r");
  try {
    const buffer = Buffer.alloc(CODEX_HEAD_BYTES);
    const { bytesRead } = await handle.read(buffer, 0, buffer.length, 0);
    const text = buffer.subarray(0, bytesRead).toString("utf-8");
    const newline = text.indexOf("\n");
    return newline < 0 ? text : text.slice(0, newline);
  } finally {
    await handle.close();
  }
}

function codexRolloutBaseSegmentId(head: string): string | undefined {
  if (!codexRolloutHasHistoryBase(head)) return undefined;
  try {
    const header = JSON.parse(head) as {
      payload?: { history_base?: { thread_id?: unknown } };
    };
    const id = header.payload?.history_base?.thread_id;
    return typeof id === "string" ? id : undefined;
  } catch {
    return undefined;
  }
}

function codexRolloutHasHistoryBase(head: string): boolean {
  return head.includes('"history_base"');
}

export async function getCodexSessionIndexMetadata(
  threadIds: readonly string[],
): Promise<Map<string, CodexSessionIndexMetadata>> {
  const wantedThreadIds = new Set(threadIds.filter((id) => id.length > 0));
  const result = new Map<string, CodexSessionIndexMetadata>();
  if (wantedThreadIds.size === 0) return result;

  const files = await listCodexSessionFiles();
  const targets = files.filter((filePath) =>
    matchingCodexThreadIdFromFilePath(filePath, wantedThreadIds) !== null,
  );

  const parsedResults = await parallelMap(
    targets,
    PARALLEL_FILE_READ_LIMIT,
    async (filePath) => {
      const fallbackSessionId = basename(filePath, ".jsonl");
      try {
        const head = await readCodexHead(filePath);
        const baseSegmentId = codexRolloutBaseSegmentId(head);
        // A fresh revert segment may hold only metadata, so it is resolved
        // through its chain instead of parsed on its own.
        const parsed = baseSegmentId
          ? null
          : await parseCodexSessionJsonlFast(filePath, fallbackSessionId);
        if (!baseSegmentId && (!parsed || !wantedThreadIds.has(parsed.threadId))) {
          return null;
        }
        return {
          parsed,
          threadId:
            parsed?.threadId ??
            matchingCodexThreadIdFromFilePath(filePath, wantedThreadIds)!,
          filePath,
          baseSegmentId,
          modified: (await stat(filePath)).mtimeMs,
        };
      } catch {
        return null;
      }
    },
  );

  // A reverted segment is superseded by the segment based on it, even when
  // turn activity touched it last.
  const supersededSegments = new Set(
    parsedResults.flatMap((candidate) =>
      candidate?.baseSegmentId ? [candidate.baseSegmentId] : [],
    ),
  );
  const newestByThread = new Map<
    string,
    NonNullable<(typeof parsedResults)[number]>
  >();
  for (const candidate of parsedResults) {
    if (!candidate) continue;
    if (supersededSegments.has(codexRolloutSegmentId(candidate.filePath))) continue;
    const existing = newestByThread.get(candidate.threadId);
    if (!existing || candidate.modified > existing.modified) {
      newestByThread.set(candidate.threadId, candidate);
    }
  }

  for (const [threadId, candidate] of newestByThread) {
    let parsed = candidate.parsed;
    if (candidate.baseSegmentId) {
      try {
        const raw = await readCodexRolloutChain(candidate.filePath, files);
        parsed = parseCodexSessionJsonl(raw, threadId);
      } catch {
        parsed = null;
      }
    }
    if (!parsed) continue;
    result.set(threadId, {
      ...(parsed.entry.codexSettings
        ? { codexSettings: parsed.entry.codexSettings }
        : {}),
      ...(parsed.entry.resumeCwd ? { resumeCwd: parsed.entry.resumeCwd } : {}),
      ...(parsed.entry.firstPrompt ? { firstPrompt: parsed.entry.firstPrompt } : {}),
      ...(parsed.entry.lastPrompt ? { lastPrompt: parsed.entry.lastPrompt } : {}),
      ...(parsed.entry.summary ? { summary: parsed.entry.summary } : {}),
    });
  }

  return result;
}

// ---- Session history from JSONL files ----

export type SessionHistoryContentItem = {
  type: string;
  text?: string;
  thinking?: string;
  id?: string;
  name?: string;
  input?: Record<string, unknown>;
};

export interface SessionHistoryRecap {
  content: string;
  source?: "away_summary" | "recap_command";
}

export interface SessionHistoryMessage {
  /**
   * `compaction` marks a context compaction boundary and `recap` marks a
   * session recap (`away_summary`). Consumers that count or index user turns
   * must keep checking `role` explicitly.
   */
  role: "user" | "assistant" | "tool_result" | "compaction" | "recap";
  compaction?: SessionHistoryCompaction;
  recap?: SessionHistoryRecap;
  uuid?: string;
  /** Raw provider item id, when it differs from the display-safe UUID. */
  rawItemId?: string;
  timestamp?: string;
  /** Skill loading prompt or other meta message (rendered as a chip). */
  isMeta?: boolean;
  /** Number of images attached to this user message (for display indicator). */
  imageCount?: number;
  toolUseId?: string;
  toolName?: string;
  imagePaths?: string[];
  imageBase64?: Array<{ data: string; mimeType: string }>;
  content: string | SessionHistoryContentItem[];
}

export function codexUserTurnUuid(ordinal: number): string {
  return `codex:user-turn:${ordinal}`;
}

export function isCodexUserTurnUuid(uuid: string | undefined): uuid is string {
  return typeof uuid === "string" && /^codex:user-turn:\d+$/.test(uuid);
}

function numberToIsoTimestamp(value: unknown): string | undefined {
  return typeof value === "number" && Number.isFinite(value)
    ? new Date(value * 1000).toISOString()
    : undefined;
}

function stringValue(value: unknown): string | undefined {
  return typeof value === "string" ? value : undefined;
}

function arrayValue(value: unknown): unknown[] {
  return Array.isArray(value) ? value : [];
}

function codexToolResultContent(value: unknown): string {
  if (value == null) return "";
  if (typeof value === "string") return value;
  try {
    return JSON.stringify(value, null, 2);
  } catch {
    return String(value);
  }
}

function codexUserInputTextAndImages(content: unknown): {
  text: string;
  imageCount: number;
  imagePaths: string[];
  imageBase64: Array<{ data: string; mimeType: string }>;
} {
  const textParts: string[] = [];
  let imageCount = 0;
  const imagePaths: string[] = [];
  const imageBase64: Array<{ data: string; mimeType: string }> = [];

  for (const entry of arrayValue(content)) {
    const item = asObject(entry);
    if (!item) continue;
    if (item.type === "text" && typeof item.text === "string") {
      textParts.push(item.text);
    } else if (item.type === "image" || item.type === "localImage") {
      imageCount += 1;
      const path = codexContentImagePath(item);
      if (path) imagePaths.push(path);
      const base64 = codexContentImageBase64(item);
      if (base64) imageBase64.push(base64);
    }
  }

  return {
    text: textParts.join("\n"),
    imageCount,
    imagePaths,
    imageBase64,
  };
}

function codexContentImagePath(
  item: Record<string, unknown>,
): string | undefined {
  return (
    stringValue(item.path) ??
    stringValue(item.localPath) ??
    stringValue(item.local_path)
  );
}

function codexContentImageBase64(
  item: Record<string, unknown>,
): { data: string; mimeType: string } | undefined {
  const imageUrl =
    stringValue(item.imageUrl) ??
    stringValue(item.image_url) ??
    stringValue(item.url);
  const dataUri = extractDataUriImage(imageUrl);
  if (dataUri) return { data: dataUri.base64, mimeType: dataUri.mimeType };

  const source = asObject(item.source);
  const data =
    stringValue(item.base64) ??
    stringValue(item.data) ??
    stringValue(source?.data);
  const mimeType =
    stringValue(item.mimeType) ??
    stringValue(item.mime_type) ??
    stringValue(item.media_type) ??
    stringValue(source?.mimeType) ??
    stringValue(source?.mime_type) ??
    stringValue(source?.media_type);

  return data && mimeType ? { data, mimeType } : undefined;
}

function appendCodexThinkingMessage(
  messages: SessionHistoryMessage[],
  text: string,
  timestamp?: string,
): void {
  const normalized = text.trim();
  if (!normalized) return;
  messages.push({
    role: "assistant",
    content: [{ type: "thinking", thinking: normalized }],
    ...(timestamp ? { timestamp } : {}),
  });
}

function appendCodexOfficialToolResult(
  messages: SessionHistoryMessage[],
  id: string,
  name: string | undefined,
  content: string,
  timestamp?: string,
): void {
  appendToolResultMessage(messages, id, name, content, {
    ...(timestamp ? { timestamp } : {}),
  });
}

export function codexThreadToSessionHistory(
  thread: unknown,
): SessionHistoryMessage[] {
  const messages: SessionHistoryMessage[] = [];
  const turns = arrayValue(asObject(thread)?.turns);
  let userTurnOrdinal = 0;

  for (const rawTurn of turns) {
    const turn = asObject(rawTurn);
    if (!turn) continue;
    const turnStartedAt = numberToIsoTimestamp(turn.startedAt);
    const turnCompletedAt = numberToIsoTimestamp(turn.completedAt);

    for (const rawItem of arrayValue(turn.items)) {
      const item = asObject(rawItem);
      if (!item || typeof item.type !== "string") continue;
      const rawItemId = stringValue(item.id);
      const itemId = rawItemId ?? `codex-item-${messages.length}`;
      const itemTimestamp = turnCompletedAt ?? turnStartedAt;

      switch (item.type) {
        case "userMessage": {
          const { text, imageCount, imagePaths, imageBase64 } =
            codexUserInputTextAndImages(item.content);
          const displayText =
            text.trim().length > 0
              ? text
              : imageCount > 0
                ? `[Image attached${imageCount > 1 ? ` x${imageCount}` : ""}]`
                : "";
          if (displayText.trim().length === 0) break;
          userTurnOrdinal += 1;
          messages.push({
            role: "user",
            uuid: codexUserTurnUuid(userTurnOrdinal),
            ...(rawItemId ? { rawItemId } : {}),
            content: [{ type: "text", text: displayText }],
            ...(imageCount > 0 ? { imageCount } : {}),
            ...(imagePaths.length > 0 ? { imagePaths } : {}),
            ...(imageBase64.length > 0 ? { imageBase64 } : {}),
            ...(turnStartedAt ? { timestamp: turnStartedAt } : {}),
          });
          break;
        }

        case "agentMessage": {
          appendTextMessage(
            messages,
            "assistant",
            stringValue(item.text) ?? "",
            itemTimestamp,
            itemId,
          );
          break;
        }

        case "plan": {
          appendTextMessage(
            messages,
            "assistant",
            stringValue(item.text) ?? "",
            itemTimestamp,
          );
          break;
        }

        case "reasoning": {
          const summary = arrayValue(item.summary)
            .filter((value): value is string => typeof value === "string");
          const content = arrayValue(item.content)
            .filter((value): value is string => typeof value === "string");
          appendCodexThinkingMessage(
            messages,
            [...summary, ...content].join("\n"),
            itemTimestamp,
          );
          break;
        }

        case "commandExecution": {
          const command = stringValue(item.command) ?? "";
          const pluginId =
            stringValue(item.pluginId) ?? stringValue(item.plugin_id);
          const scriptPath =
            stringValue(item.scriptPath) ?? stringValue(item.script_path);
          appendToolUseMessage(messages, itemId, "Bash", {
            command,
            ...(typeof item.cwd === "string" ? { cwd: item.cwd } : {}),
            ...(pluginId ? { pluginId } : {}),
            ...(scriptPath ? { scriptPath } : {}),
          });
          const outputParts: string[] = [];
          if (typeof item.status === "string") {
            outputParts.push(`status: ${item.status}`);
          }
          if (typeof item.exitCode === "number") {
            outputParts.push(`exitCode: ${item.exitCode}`);
          }
          if (typeof item.aggregatedOutput === "string") {
            outputParts.push(item.aggregatedOutput);
          }
          appendCodexOfficialToolResult(
            messages,
            itemId,
            "Bash",
            outputParts.join("\n").trim(),
            itemTimestamp,
          );
          break;
        }

        case "fileChange": {
          appendToolUseMessage(messages, itemId, "FileChange", {
            changes: Array.isArray(item.changes) ? item.changes : [],
            ...(typeof item.status === "string" ? { status: item.status } : {}),
          });
          break;
        }

        case "mcpToolCall": {
          const server = stringValue(item.server) ?? "mcp";
          const tool = stringValue(item.tool) ?? "tool";
          appendToolUseMessage(messages, itemId, `mcp:${server}/${tool}`, {
            arguments: item.arguments ?? {},
            ...(typeof item.status === "string" ? { status: item.status } : {}),
          });
          if (item.result != null || item.error != null) {
            const normalized = normalizeCodexMcpResult(item.result ?? item.error);
            appendToolResultMessage(
              messages,
              itemId,
              `mcp:${server}/${tool}`,
              normalized.content,
              {
                imageBase64: normalized.imageBase64,
                ...(itemTimestamp ? { timestamp: itemTimestamp } : {}),
              },
            );
          }
          break;
        }

        case "dynamicToolCall": {
          const rawTool = stringValue(item.tool) ?? "tool";
          const sessionTool = sessionToolDisplayName(rawTool);
          const tool = sessionTool ?? rawTool;
          appendToolUseMessage(
            messages,
            itemId,
            tool,
            // The Bridge's own tools: the same name and input as when live.
            sessionTool
              ? (asObject(item.arguments) ?? {})
              : {
                  arguments: item.arguments ?? {},
                  ...(typeof item.status === "string"
                    ? { status: item.status }
                    : {}),
                },
          );
          const contentItems = arrayValue(item.contentItems);
          const resultText = contentItems
            .map((entry) => {
              const contentItem = asObject(entry);
              if (!contentItem) return "";
              if (
                contentItem.type === "inputText" &&
                typeof contentItem.text === "string"
              ) {
                return contentItem.text;
              }
              if (
                contentItem.type === "inputImage" &&
                typeof contentItem.imageUrl === "string"
              ) {
                return contentItem.imageUrl;
              }
              return codexToolResultContent(contentItem);
            })
            .filter(Boolean)
            .join("\n");
          appendCodexOfficialToolResult(
            messages,
            itemId,
            tool,
            resultText,
            itemTimestamp,
          );
          break;
        }

        case "webSearch": {
          appendToolUseMessage(messages, itemId, "WebSearch", {
            query: stringValue(item.query) ?? "",
            ...(item.action != null ? { action: item.action } : {}),
          });
          break;
        }

        case "imageGeneration": {
          appendToolUseMessage(messages, itemId, "ImageGeneration", {
            ...(typeof item.status === "string" ? { status: item.status } : {}),
            ...(typeof item.revisedPrompt === "string"
              ? { revisedPrompt: item.revisedPrompt }
              : {}),
          });
          appendImageGenerationResult(
            messages,
            {
              id: itemId,
              status: item.status,
              revisedPrompt: item.revisedPrompt,
              savedPath: item.savedPath,
              result: item.result,
            },
            itemId,
            itemTimestamp,
          );
          break;
        }

        case "enteredReviewMode":
        case "contextCompaction": {
          messages.push({
            role: "compaction",
            content: [],
            ...(rawItemId ? { uuid: rawItemId } : {}),
            ...(itemTimestamp ? { timestamp: itemTimestamp } : {}),
            compaction: {},
          });
          break;
        }

        case "exitedReviewMode": {
          appendTextMessage(
            messages,
            "assistant",
            stringValue(item.review) ?? "",
            itemTimestamp,
          );
          break;
        }

        default:
          break;
      }
    }
  }

  return messages;
}

function asObject(value: unknown): Record<string, unknown> | null {
  if (!value || typeof value !== "object" || Array.isArray(value)) {
    return null;
  }
  return value as Record<string, unknown>;
}

function parseObjectLike(value: unknown): Record<string, unknown> {
  if (typeof value === "string") {
    try {
      const parsed = JSON.parse(value) as unknown;
      return asObject(parsed) ?? { value: parsed };
    } catch {
      return { value };
    }
  }
  return asObject(value) ?? {};
}

function appendTextMessage(
  messages: SessionHistoryMessage[],
  role: "user" | "assistant",
  text: string,
  timestamp?: string,
  uuid?: string,
): boolean {
  const normalized = text.trim();
  if (!normalized) return false;

  const last = messages.at(-1);
  if (
    last
    && last.role === role
    && Array.isArray(last.content)
    && last.content.length === 1
    && last.content[0].type === "text"
    && typeof last.content[0].text === "string"
    && last.content[0].text.trim() === normalized
    && (!uuid || last.uuid === uuid)
  ) {
    return false;
  }

  messages.push({
    role,
    ...(uuid ? { uuid } : {}),
    content: [{ type: "text", text }],
    ...(timestamp ? { timestamp } : {}),
  });
  return true;
}

function countCodexUserTurns(messages: SessionHistoryMessage[]): number {
  return messages.filter((message) => message.role === "user" && !message.isMeta)
    .length;
}

function applyCodexThreadRollback(
  messages: SessionHistoryMessage[],
  numTurns: number,
): void {
  if (!Number.isFinite(numTurns) || numTurns <= 0) return;

  const userIndices = messages
    .map((message, index) =>
      message.role === "user" && !message.isMeta ? index : -1,
    )
    .filter((index) => index >= 0);
  if (userIndices.length === 0) return;
  if (numTurns >= userIndices.length) {
    messages.length = 0;
    return;
  }

  const keepUserTurns = userIndices.length - numTurns;
  const cutIndex = userIndices[keepUserTurns];
  messages.splice(cutIndex);
}

function appendImageGenerationResult(
  messages: SessionHistoryMessage[],
  payload: Record<string, unknown>,
  fallbackId: string,
  timestamp?: string,
): void {
  const id =
    typeof payload.call_id === "string"
      ? payload.call_id
      : typeof payload.id === "string"
        ? payload.id
        : fallbackId;
  if (messages.some((m) => m.role === "tool_result" && m.toolUseId === id)) {
    return;
  }

  const status = typeof payload.status === "string" ? payload.status : undefined;
  const revisedPrompt =
    typeof payload.revised_prompt === "string"
      ? payload.revised_prompt
      : typeof payload.revisedPrompt === "string"
        ? payload.revisedPrompt
        : undefined;
  const savedPath =
    typeof payload.saved_path === "string"
      ? payload.saved_path
      : typeof payload.savedPath === "string"
        ? payload.savedPath
        : undefined;
  const result = typeof payload.result === "string" ? payload.result : undefined;
  const base64Image =
    !savedPath && result
      ? { data: stripImageDataUrlPrefix(result), mimeType: "image/png" }
      : undefined;

  const contentLines: string[] = [];
  if (status) contentLines.push(`status: ${status}`);
  if (revisedPrompt) contentLines.push(`revisedPrompt: ${revisedPrompt}`);
  if (savedPath) contentLines.push(`savedPath: ${savedPath}`);

  messages.push({
    role: "tool_result",
    toolUseId: id,
    toolName: "ImageGeneration",
    content: contentLines.join("\n"),
    ...(savedPath ? { imagePaths: [savedPath] } : {}),
    ...(base64Image ? { imageBase64: [base64Image] } : {}),
    ...(timestamp ? { timestamp } : {}),
  });
}

function stripImageDataUrlPrefix(value: string): string {
  const match = value.match(/^data:image\/[a-z0-9.+-]+;base64,(.*)$/i);
  return match?.[1] ?? value;
}

function appendToolResultMessage(
  messages: SessionHistoryMessage[],
  id: string,
  name: string | undefined,
  content: string,
  options?: {
    imageBase64?: Array<{ data: string; mimeType: string }>;
    timestamp?: string;
  },
): void {
  if (messages.some((m) => m.role === "tool_result" && m.toolUseId === id)) {
    return;
  }

  const imageBase64 = options?.imageBase64 ?? [];
  if (!content.trim() && imageBase64.length === 0) return;

  messages.push({
    role: "tool_result",
    toolUseId: id,
    ...(name ? { toolName: name } : {}),
    content,
    ...(imageBase64.length > 0 ? { imageBase64 } : {}),
    ...(options?.timestamp ? { timestamp: options.timestamp } : {}),
  });
}

function appendToolUseMessage(
  messages: SessionHistoryMessage[],
  id: string,
  name: string,
  input: Record<string, unknown>,
): void {
  const normalizedName = name.trim();
  if (!normalizedName) return;

  const last = messages.at(-1);
  if (
    last
    && last.role === "assistant"
    && Array.isArray(last.content)
    && last.content.length === 1
    && last.content[0].type === "tool_use"
    && last.content[0].id === id
    && last.content[0].name === normalizedName
  ) {
    return;
  }

  messages.push({
    role: "assistant",
    uuid: id,
    content: [
      {
        type: "tool_use",
        id,
        name: normalizedName,
        input,
      },
    ],
  });
}

function normalizeCodexToolName(name: string): string {
  if (name === "exec_command" || name === "write_stdin") {
    return "Bash";
  }

  // Codex function names for MCP tools look like: mcp__server__tool_name
  if (name.startsWith("mcp__")) {
    const [server, ...toolParts] = name.slice("mcp__".length).split("__");
    if (server && toolParts.length > 0) {
      return `mcp:${server}/${toolParts.join("__")}`;
    }
  }

  return name;
}

function normalizeCodexMcpResult(result: unknown): {
  content: string;
  imageBase64: Array<{ data: string; mimeType: string }>;
} {
  const wrapper = asObject(result);
  let value = result;
  if (wrapper && Object.prototype.hasOwnProperty.call(wrapper, "Ok")) {
    value = wrapper.Ok;
  } else if (wrapper && Object.prototype.hasOwnProperty.call(wrapper, "Err")) {
    value = wrapper.Err;
  }

  if (typeof value === "string") {
    return { content: value, imageBase64: [] };
  }

  const record = asObject(value);
  const contentItems = Array.isArray(record?.content) ? record.content : null;
  if (!contentItems) {
    return {
      content: value == null ? "MCP call completed" : JSON.stringify(value),
      imageBase64: [],
    };
  }

  const textParts: string[] = [];
  const imageBase64: Array<{ data: string; mimeType: string }> = [];

  for (const entry of contentItems) {
    const item = asObject(entry);
    if (!item) continue;
    const type = typeof item.type === "string" ? item.type : "";

    if (type === "text" && typeof item.text === "string") {
      textParts.push(item.text);
      continue;
    }

    if (type === "image") {
      const source = asObject(item.source);
      const rawData =
        typeof item.data === "string"
          ? item.data
          : source?.type === "base64" && typeof source.data === "string"
            ? source.data
            : undefined;
      if (rawData) {
        const mimeType =
          typeof item.mimeType === "string"
            ? item.mimeType
            : typeof item.mediaType === "string"
              ? item.mediaType
              : typeof item.media_type === "string"
                ? item.media_type
                : typeof source?.media_type === "string"
                  ? source.media_type
                  : "image/png";
        imageBase64.push({
          data: stripImageDataUrlPrefix(rawData),
          mimeType,
        });
      }
      continue;
    }

    textParts.push(JSON.stringify(item));
  }

  const content = textParts.join("\n").trim();
  if (content) return { content, imageBase64 };

  if (imageBase64.length > 0) {
    return {
      content:
        imageBase64.length === 1
          ? "Generated 1 image"
          : `Generated ${imageBase64.length} images`,
      imageBase64,
    };
  }

  return {
    content: value == null ? "MCP call completed" : JSON.stringify(value),
    imageBase64,
  };
}

function isCodexInjectedUserContext(text: string): boolean {
  const normalized = text.trimStart();
  return (
    normalized.startsWith("# AGENTS.md instructions for ")
    || normalized.startsWith("<environment_context>")
    || normalized.startsWith("<permissions instructions>")
    || normalized.startsWith("<collaboration_mode>")
    || normalized.startsWith("<personality_spec>")
    || normalized.startsWith("<skills_instructions>")
    || normalized.startsWith("<plugins_instructions>")
    || normalized.startsWith("<skill>")
  );
}

function getCodexSearchInput(payload: Record<string, unknown>): Record<string, unknown> {
  const action = asObject(payload.action);
  const input: Record<string, unknown> = {};
  if (typeof action?.query === "string") {
    input.query = action.query;
  }
  if (Array.isArray(action?.queries)) {
    const queries = (action.queries as unknown[]).filter(
      (q): q is string => typeof q === "string" && q.length > 0,
    );
    if (queries.length > 0) {
      input.queries = queries;
    }
  }
  return input;
}

/**
 * Find the JSONL file path for a given sessionId by searching sessions-index.json files,
 * then falling back to scanning directories for the JSONL file directly.
 */
async function findSessionJsonlPath(sessionId: string): Promise<string | null> {
  const projectsDir = join(homedir(), ".claude", "projects");

  let projectDirs: string[];
  try {
    projectDirs = await readdir(projectsDir);
  } catch {
    return null;
  }

  // First pass: check sessions-index.json files
  for (const dirName of projectDirs) {
    if (dirName.startsWith(".")) continue;

    const indexPath = join(projectsDir, dirName, "sessions-index.json");
    let raw: string;
    try {
      raw = await readFile(indexPath, "utf-8");
    } catch {
      continue;
    }

    let index: RawSessionIndexFile;
    try {
      index = JSON.parse(raw) as RawSessionIndexFile;
    } catch {
      continue;
    }

    if (!Array.isArray(index.entries)) continue;

    const entry = index.entries.find((e) => e.sessionId === sessionId);
    if (entry?.fullPath) {
      try {
        await stat(entry.fullPath);
        return entry.fullPath;
      } catch {
        // A moved project or a renamed file leaves a stale path behind. Keep
        // scanning so the fallback below can find the JSONL where it lives now.
      }
    }
  }

  // Fallback: scan directories for the JSONL file directly
  // This handles worktree sessions without sessions-index.json
  const jsonlFileName = `${sessionId}.jsonl`;
  for (const dirName of projectDirs) {
    if (dirName.startsWith(".")) continue;

    const candidatePath = join(projectsDir, dirName, jsonlFileName);
    try {
      await stat(candidatePath);
      return candidatePath;
    } catch {
      continue;
    }
  }

  return null;
}

async function findCodexSessionJsonlPath(threadId: string): Promise<string | null> {
  const files = await listCodexSessionFiles();
  const candidates = files.filter((filePath) => {
    const fallbackSessionId = basename(filePath, ".jsonl");
    return fallbackSessionId === threadId ||
      fallbackSessionId.endsWith(`-${threadId}`) ||
      fallbackSessionId.includes(`-${threadId}_`);
  });
  const matches = await parallelMap(candidates, PARALLEL_FILE_READ_LIMIT, async (filePath) => {
    let file;
    try {
      file = await open(filePath, "r");
      const metadata = await file.stat();
      const buffer = Buffer.alloc(Math.min(metadata.size, CODEX_HEAD_BYTES));
      const { bytesRead } = await file.read(buffer, 0, buffer.length, 0);
      // History/image lookup must not depend on list metadata (cwd or text).
      // Older rollouts have no session_meta, so retain the filename fallback.
      for (const line of buffer.subarray(0, bytesRead).toString("utf-8").split("\n")) {
        try {
          const entry = JSON.parse(line);
          if (entry?.type === "session_meta" && typeof entry.payload?.id === "string") {
            if (entry.payload.id !== threadId) return null;
            break;
          }
        } catch {
          // Ignore partial or malformed header records.
        }
      }
      return { filePath, modified: metadata.mtimeMs };
    } catch {
      return null;
    } finally {
      await file?.close();
    }
  });
  const found = matches.filter(
    (match): match is { filePath: string; modified: number } => match !== null,
  );
  // Prefer the leaf segment: a reverted segment is superseded by the one
  // based on it, even when it was written to last.
  const superseded = new Set<string>();
  if (found.length > 1) {
    for (const match of found) {
      try {
        const baseId = codexRolloutBaseSegmentId(await readCodexHead(match.filePath));
        if (baseId) superseded.add(baseId);
      } catch {
        // Unreadable headers just do not supersede anything.
      }
    }
  }
  const newest = found
    .filter((match) => !superseded.has(codexRolloutSegmentId(match.filePath)))
    .sort((a, b) => b.modified - a.modified)[0] ??
    found.sort((a, b) => b.modified - a.modified)[0];
  if (newest) return newest.filePath;

  for (const filePath of files) {
    const fallbackSessionId = basename(filePath, ".jsonl");
    let raw: string;
    try {
      raw = await readFile(filePath, "utf-8");
    } catch {
      continue;
    }
    const parsed = parseCodexSessionJsonl(raw, fallbackSessionId);
    if (parsed?.threadId === threadId) {
      return filePath;
    }
  }
  return null;
}

/**
 * Read past conversation messages from a session's JSONL file.
 * Returns user and assistant messages suitable for display.
 */
/**
 * A rewind or edit (`resumeSessionAt`, Claude Code's /rewind) leaves the
 * abandoned turns in the transcript and starts a sibling branch at a user
 * prompt. Like `claude --resume`, the branch ending at the latest entry is
 * the conversation. Returns the uuids of abandoned turns: every prompt off
 * that branch together with its descendants. Parallel tool calls also branch
 * the transcript, but never at a prompt, so they are kept. Returns null when
 * nothing was abandoned or the chain cannot be followed.
 */
export function claudeAbandonedBranchUuids(lines: readonly string[]): Set<string> | null {
  const parents = new Map<string, string | undefined>();
  const children = new Map<string, string[]>();
  const prompts: string[] = [];
  let leaf: string | undefined;
  for (const line of lines) {
    if (!line.trim()) continue;
    let entry: Record<string, unknown>;
    try {
      entry = JSON.parse(line) as Record<string, unknown>;
    } catch {
      continue;
    }
    const uuid = entry.uuid;
    if (typeof uuid !== "string" || entry.isSidechain === true) continue;
    // Transcripts without parent links cannot be branched.
    if (
      (entry.type === "user" || entry.type === "assistant") &&
      !("parentUuid" in entry)
    ) {
      return null;
    }
    const parent =
      typeof entry.parentUuid === "string"
        ? entry.parentUuid
        : typeof entry.logicalParentUuid === "string"
          ? entry.logicalParentUuid
          : undefined;
    parents.set(uuid, parent);
    if (parent) children.set(parent, [...(children.get(parent) ?? []), uuid]);
    if (entry.type === "user" || entry.type === "assistant") leaf = uuid;
    if (entry.type === "user" && isClaudePromptEntry(entry)) prompts.push(uuid);
  }
  if (!leaf) return null;
  const active = new Set<string>();
  let current: string | undefined = leaf;
  while (current !== undefined && !active.has(current)) {
    // A parent missing from the file means the chain cannot be trusted.
    if (!parents.has(current)) return null;
    active.add(current);
    current = parents.get(current);
  }
  const abandoned = new Set<string>();
  const stack = prompts.filter((uuid) => !active.has(uuid));
  while (stack.length > 0) {
    const uuid = stack.pop()!;
    if (abandoned.has(uuid) || active.has(uuid)) continue;
    abandoned.add(uuid);
    stack.push(...(children.get(uuid) ?? []));
  }
  return abandoned.size > 0 ? abandoned : null;
}

function isClaudePromptEntry(entry: Record<string, unknown>): boolean {
  if (entry.isMeta === true || entry.isCompactSummary === true) return false;
  const message = entry.message as { content?: unknown } | undefined;
  const content = message?.content;
  if (typeof content === "string") {
    return content.trim().length > 0 && !isClaudeNonPromptUserEntry(entry, content);
  }
  if (!Array.isArray(content)) return false;
  const blocks = content as Array<{ type?: unknown }>;
  if (blocks.some((block) => block?.type === "tool_result")) return false;
  if (!blocks.some((block) => block?.type === "text")) return false;
  return !isClaudeNonPromptUserEntry(entry, content);
}

function claudeCompactionHistoryMessage(
  entry: Record<string, unknown>,
): SessionHistoryMessage {
  const uuid = typeof entry.uuid === "string" ? entry.uuid : undefined;
  const ts = typeof entry.timestamp === "string" ? entry.timestamp : undefined;
  return {
    role: "compaction",
    content: [],
    ...(uuid ? { uuid } : {}),
    ...(ts ? { timestamp: ts } : {}),
    compaction: normalizeClaudeCompactMetadata(
      entry.compactMetadata ?? entry.compact_metadata,
    ),
  };
}

function attachClaudeCompactionSummary(
  messages: SessionHistoryMessage[],
  entry: Record<string, unknown>,
): void {
  const last = messages[messages.length - 1];
  if (last?.role !== "compaction" || last.compaction?.summary) return;
  const message = asObject(entry.message);
  const content = message?.content;
  const raw =
    typeof content === "string"
      ? content
      : arrayValue(content)
          .map((block) => {
            const value = asObject(block);
            return value?.type === "text" ? stringValue(value.text) ?? "" : "";
          })
          .join("\n");
  const summary = cleanClaudeCompactSummary(raw);
  if (summary) last.compaction = { ...last.compaction, summary };
}

export async function getSessionHistory(
  sessionId: string,
): Promise<SessionHistoryMessage[]> {
  const jsonlPath = await findSessionJsonlPath(sessionId);
  if (!jsonlPath) return [];

  let raw: string;
  try {
    raw = await readFile(jsonlPath, "utf-8");
  } catch {
    return [];
  }

  const messages: SessionHistoryMessage[] = [];
  const lines = raw.split("\n");
  const abandonedBranch = claudeAbandonedBranchUuids(lines);
  let trailingAwaySummary: {
    content: string;
    uuid?: string;
    timestamp?: string;
  } | null = null;

  for (const line of lines) {
    if (!line.trim()) continue;

    let entry: Record<string, unknown>;
    try {
      entry = JSON.parse(line) as Record<string, unknown>;
    } catch {
      continue;
    }

    const type = entry.type as string;
    if (type === "system" && entry.subtype === "compact_boundary") {
      if (entry.isSidechain === true) continue;
      messages.push(claudeCompactionHistoryMessage(entry));
      continue;
    }
    if (type === "system" && entry.subtype === "away_summary") {
      if (entry.isSidechain === true) continue;
      const recapText =
        typeof entry.content === "string"
          ? entry.content.trim()
          : typeof entry.summary === "string"
            ? entry.summary.trim()
            : "";
      if (recapText) {
        trailingAwaySummary = {
          content: recapText,
          ...(typeof entry.uuid === "string" ? { uuid: entry.uuid } : {}),
          ...(typeof entry.timestamp === "string"
            ? { timestamp: entry.timestamp }
            : {}),
        };
      }
      continue;
    }
    if (type !== "user" && type !== "assistant") continue;
    if (typeof entry.uuid === "string" && abandonedBranch?.has(entry.uuid)) {
      continue;
    }

    // Skip context compaction and transcript-only messages (not real user input)
    if (type === "user") {
      if (entry.isCompactSummary === true) {
        attachClaudeCompactionSummary(messages, entry);
        continue;
      }
      if (entry.isVisibleInTranscriptOnly === true) {
        continue;
      }
    }

    const message = entry.message as
      | { role: string; content: unknown[] | string }
      | undefined;
    if (!message?.content) continue;

    const role = message.role as "user" | "assistant";
    const isMeta =
      role === "user" && isClaudeNonPromptUserEntry(entry, message.content)
        ? true
        : undefined;

    // Handle string content (e.g. user message after interrupt)
    if (typeof message.content === "string") {
      if (message.content) {
        const uuid = entry.uuid as string | undefined;
        const ts = entry.timestamp as string | undefined;
        if (!isMeta) trailingAwaySummary = null;
        messages.push({
          role,
          content: [{ type: "text" as const, text: message.content }],
          ...(uuid ? { uuid } : {}),
          ...(ts ? { timestamp: ts } : {}),
          ...(isMeta ? { isMeta } : {}),
        });
      }
      continue;
    }

    if (!Array.isArray(message.content)) continue;

    // Filter content to only text and tool_use (skip tool_result for cleaner display)
    const content: SessionHistoryContentItem[] = [];
    let imageCount = 0;
    for (const c of message.content) {
      if (typeof c !== "object" || c === null) continue;
      const item = c as Record<string, unknown>;
      const contentType = item.type as string;

      if (contentType === "text" && item.text) {
        content.push({ type: "text", text: item.text as string });
      } else if (
        contentType === "thinking" &&
        typeof item.thinking === "string" &&
        item.thinking.trim() &&
        isNarrationSignature(item.signature)
      ) {
        // Narration is shown as assistant text in Claude Code's terminal.
        content.push({ type: "text", text: item.thinking.trim() });
      } else if (contentType === "tool_use") {
        content.push({
          type: "tool_use",
          id: item.id as string,
          name: item.name as string,
          input: (item.input as Record<string, unknown>) ?? {},
        });
      } else if (contentType === "image") {
        imageCount++;
      }
    }

    if (content.length > 0 || imageCount > 0) {
      const uuid = entry.uuid as string | undefined;
      const ts = entry.timestamp as string | undefined;
      // If there are only images and no text, add a placeholder
      if (content.length === 0 && imageCount > 0) {
        content.push({
          type: "text",
          text: `[Image attached${imageCount > 1 ? ` x${imageCount}` : ""}]`,
        });
      }
      if (!isMeta) trailingAwaySummary = null;
      messages.push({
        role,
        content,
        ...(uuid ? { uuid } : {}),
        ...(ts ? { timestamp: ts } : {}),
        ...(isMeta ? { isMeta } : {}),
        ...(imageCount > 0 ? { imageCount } : {}),
      });
    }
  }

  if (trailingAwaySummary) {
    messages.push({
      role: "recap",
      recap: {
        content: trailingAwaySummary.content,
        source: "away_summary",
      },
      ...(trailingAwaySummary.uuid ? { uuid: trailingAwaySummary.uuid } : {}),
      ...(trailingAwaySummary.timestamp
        ? { timestamp: trailingAwaySummary.timestamp }
        : {}),
      content: [],
    });
  }

  return messages;
}

// ---- Extract full image data from JSONL for a specific message ----

export interface ExtractedImage {
  base64: string;
  mimeType: string;
}

interface CodexMessageImageIndex {
  jsonlPath: string;
  size: number;
  mtimeMs: number;
  imagesByUuid: Map<string, ExtractedImage[]>;
}

const CODEX_IMAGE_INDEX_CACHE_LIMIT = 8;
const codexMessageImageIndexCache = new Map<
  string,
  Promise<CodexMessageImageIndex | null>
>();

interface ClaudeMessageImageIndex {
  jsonlPath: string;
  size: number;
  mtimeMs: number;
  imagesByUuid: Map<string, ExtractedImage[]>;
  imageBytes: number;
}

const CLAUDE_IMAGE_INDEX_CACHE_LIMIT = 8;
const CLAUDE_IMAGE_INDEX_CACHE_MAX_BYTES = 32 * 1024 * 1024;
const claudeMessageImageIndexCache = new Map<
  string,
  Promise<ClaudeMessageImageIndex | null>
>();
const claudeMessageImageIndexCacheBytes = new Map<string, number>();

/**
 * Extract image base64 data from a Claude Code session JSONL for a specific message UUID.
 */
export async function extractMessageImages(
  sessionId: string,
  messageUuid: string,
): Promise<ExtractedImage[]> {
  if (isCodexMessageImageUuid(messageUuid)) {
    return extractCodexMessageImages(sessionId, messageUuid);
  }

  // A Claude session file is authoritative even when this message has no image.
  // Falling through would scan all Codex rollouts once per Claude user message.
  const claudeIndex = await getClaudeMessageImageIndex(sessionId);
  if (claudeIndex) {
    return claudeIndex.imagesByUuid.get(messageUuid) ?? [];
  }

  return extractCodexMessageImages(sessionId, messageUuid);
}

async function getClaudeMessageImageIndex(
  sessionId: string,
): Promise<ClaudeMessageImageIndex | null> {
  const cached = claudeMessageImageIndexCache.get(sessionId);
  if (cached) {
    const index = await cached;
    if (index && (await isFreshClaudeMessageImageIndex(index))) {
      claudeMessageImageIndexCache.delete(sessionId);
      claudeMessageImageIndexCache.set(sessionId, cached);
      return index;
    }
    deleteClaudeMessageImageIndexCacheEntry(sessionId);
  }

  const promise = buildClaudeMessageImageIndex(sessionId);
  claudeMessageImageIndexCache.set(sessionId, promise);
  trimClaudeMessageImageIndexCache();
  void promise.then(
    (index) => {
      if (claudeMessageImageIndexCache.get(sessionId) !== promise || !index) {
        return;
      }
      if (index.imageBytes > CLAUDE_IMAGE_INDEX_CACHE_MAX_BYTES) {
        deleteClaudeMessageImageIndexCacheEntry(sessionId);
        return;
      }
      claudeMessageImageIndexCacheBytes.set(sessionId, index.imageBytes);
      trimClaudeMessageImageIndexCache();
    },
    () => {
      if (claudeMessageImageIndexCache.get(sessionId) === promise) {
        deleteClaudeMessageImageIndexCacheEntry(sessionId);
      }
    },
  );
  return promise;
}

async function isFreshClaudeMessageImageIndex(
  index: ClaudeMessageImageIndex,
): Promise<boolean> {
  try {
    const current = await stat(index.jsonlPath);
    return current.size === index.size && current.mtimeMs === index.mtimeMs;
  } catch {
    return false;
  }
}

function deleteClaudeMessageImageIndexCacheEntry(sessionId: string): void {
  claudeMessageImageIndexCache.delete(sessionId);
  claudeMessageImageIndexCacheBytes.delete(sessionId);
}

function trimClaudeMessageImageIndexCache(): void {
  while (claudeMessageImageIndexCache.size > CLAUDE_IMAGE_INDEX_CACHE_LIMIT) {
    const oldest = claudeMessageImageIndexCache.keys().next().value;
    if (!oldest) return;
    deleteClaudeMessageImageIndexCacheEntry(oldest);
  }
  let totalBytes = 0;
  for (const bytes of claudeMessageImageIndexCacheBytes.values()) {
    totalBytes += bytes;
  }
  while (totalBytes > CLAUDE_IMAGE_INDEX_CACHE_MAX_BYTES) {
    const oldest = claudeMessageImageIndexCache.keys().next().value;
    if (!oldest) return;
    totalBytes -= claudeMessageImageIndexCacheBytes.get(oldest) ?? 0;
    deleteClaudeMessageImageIndexCacheEntry(oldest);
  }
}

async function buildClaudeMessageImageIndex(
  sessionId: string,
): Promise<ClaudeMessageImageIndex | null> {
  const jsonlPath = await findSessionJsonlPath(sessionId);
  if (!jsonlPath) return null;

  let fileStat;
  let raw: string;
  try {
    fileStat = await stat(jsonlPath);
    raw = await readFile(jsonlPath, "utf-8");
  } catch {
    return null;
  }

  const imagesByUuid = new Map<string, ExtractedImage[]>();
  let imageBytes = 0;
  const lines = raw.split("\n");
  for (const line of lines) {
    if (!line.trim()) continue;

    let entry: Record<string, unknown>;
    try {
      entry = JSON.parse(line) as Record<string, unknown>;
    } catch {
      continue;
    }

    if (entry.type !== "user") continue;
    if (typeof entry.uuid !== "string") continue;

    const message = entry.message as { content: unknown[] | string } | undefined;
    if (!message?.content || !Array.isArray(message.content)) continue;

    const images: ExtractedImage[] = [];
    for (const c of message.content) {
      if (typeof c !== "object" || c === null) continue;
      const item = c as Record<string, unknown>;
      if (item.type !== "image") continue;

      const source = item.source as Record<string, unknown> | undefined;
      if (!source || source.type !== "base64") continue;

      const data = source.data;
      const mediaType = source.media_type;
      if (
        typeof data === "string" &&
        data.length > 0 &&
        typeof mediaType === "string" &&
        mediaType.length > 0
      ) {
        images.push({ base64: data, mimeType: mediaType });
        imageBytes += Buffer.byteLength(data, "utf8");
      }
    }
    if (images.length > 0) {
      imagesByUuid.set(entry.uuid, images);
    }
  }

  return {
    jsonlPath,
    size: fileStat.size,
    mtimeMs: fileStat.mtimeMs,
    imagesByUuid,
    imageBytes,
  };
}

async function extractCodexMessageImages(
  sessionId: string,
  messageUuid: string,
): Promise<ExtractedImage[]> {
  const index = await getCodexMessageImageIndex(sessionId);
  return index?.imagesByUuid.get(messageUuid) ?? [];
}

function isCodexMessageImageUuid(messageUuid: string): boolean {
  return (
    messageUuid.startsWith("codex:user-turn:") ||
    messageUuid.startsWith("codex-line-")
  );
}

async function getCodexMessageImageIndex(
  threadId: string,
): Promise<CodexMessageImageIndex | null> {
  const cached = codexMessageImageIndexCache.get(threadId);
  if (cached) {
    const index = await cached;
    if (index && (await isFreshCodexMessageImageIndex(index))) {
      return index;
    }
    codexMessageImageIndexCache.delete(threadId);
  }

  const promise = buildCodexMessageImageIndex(threadId);
  codexMessageImageIndexCache.set(threadId, promise);
  trimCodexMessageImageIndexCache();
  return promise;
}

async function isFreshCodexMessageImageIndex(
  index: CodexMessageImageIndex,
): Promise<boolean> {
  try {
    const current = await stat(index.jsonlPath);
    return current.size === index.size && current.mtimeMs === index.mtimeMs;
  } catch {
    return false;
  }
}

function trimCodexMessageImageIndexCache() {
  while (codexMessageImageIndexCache.size > CODEX_IMAGE_INDEX_CACHE_LIMIT) {
    const oldest = codexMessageImageIndexCache.keys().next().value;
    if (!oldest) return;
    codexMessageImageIndexCache.delete(oldest);
  }
}

async function buildCodexMessageImageIndex(
  threadId: string,
): Promise<CodexMessageImageIndex | null> {
  const jsonlPath = await findCodexSessionJsonlPath(threadId);
  if (!jsonlPath) return null;

  let fileStat;
  let raw: string;
  try {
    fileStat = await stat(jsonlPath);
    raw = await readFile(jsonlPath, "utf-8");
  } catch {
    return null;
  }

  const imagesByUuid = await collectCodexMessageImages(raw.split("\n"));
  return {
    jsonlPath,
    size: fileStat.size,
    mtimeMs: fileStat.mtimeMs,
    imagesByUuid,
  };
}

async function collectCodexMessageImages(
  lines: string[],
): Promise<Map<string, ExtractedImage[]>> {
  const imagesByUuid = new Map<string, ExtractedImage[]>();
  const responseItemImagesByOrdinal =
    collectCodexUserResponseItemImagesByOrdinal(lines);
  let ordinal = 0;

  for (const [lineIndex, line] of lines.entries()) {
    if (!line.trim()) continue;

    let entry: Record<string, unknown>;
    try {
      entry = JSON.parse(line) as Record<string, unknown>;
    } catch {
      continue;
    }

    if (entry.type !== "event_msg") continue;
    const payload = asObject(entry.payload);
    if (!payload || payload.type !== "user_message") continue;

    const lineImages = await extractCodexUserMessagePayloadImages(payload);
    imagesByUuid.set(`codex-line-${lineIndex}`, lineImages);

    if (!codexUserMessagePayloadHasDisplayContent(payload)) continue;
    ordinal += 1;
    imagesByUuid.set(
      `codex:user-turn:${ordinal}`,
      lineImages.length > 0
        ? lineImages
        : (responseItemImagesByOrdinal.get(ordinal) ?? []),
    );
  }

  return imagesByUuid;
}

async function extractCodexUserMessagePayloadImages(
  payload: Record<string, unknown>,
): Promise<ExtractedImage[]> {
  const images: ExtractedImage[] = [];
  if (Array.isArray(payload.images)) {
    for (const img of payload.images) {
      if (typeof img === "string") {
        const match = img.match(/^data:(image\/[^;]+);base64,(.+)$/);
        if (match) {
          images.push({ base64: match[2], mimeType: match[1] });
        }
        continue;
      }
      const item = asObject(img);
      if (!item) continue;
      const base64 =
        typeof item.base64 === "string"
          ? item.base64
          : typeof item.data === "string"
            ? item.data
            : undefined;
      const mimeType =
        typeof item.mimeType === "string"
          ? item.mimeType
          : typeof item.mime_type === "string"
            ? item.mime_type
            : typeof item.media_type === "string"
              ? item.media_type
              : undefined;
      if (base64 && mimeType) {
        images.push({ base64, mimeType });
      }
    }
  }
  if (Array.isArray(payload.local_images)) {
    for (const imagePath of payload.local_images) {
      if (typeof imagePath !== "string" || imagePath.length === 0) continue;
      const image = await readLocalImageAsBase64(imagePath);
      if (image) images.push(image);
    }
  }
  return images;
}

function collectCodexUserResponseItemImagesByOrdinal(
  lines: string[],
): Map<number, ExtractedImage[]> {
  const imagesByOrdinal = new Map<number, ExtractedImage[]>();
  let ordinal = 0;

  for (const line of lines) {
    if (!line.trim()) continue;
    let entry: Record<string, unknown>;
    try {
      entry = JSON.parse(line) as Record<string, unknown>;
    } catch {
      continue;
    }
    if (entry.type !== "response_item") continue;
    const payload = asObject(entry.payload);
    if (
      !payload ||
      payload.type !== "message" ||
      payload.role !== "user" ||
      !codexUserResponseItemHasDisplayContent(payload)
    ) {
      continue;
    }
    ordinal += 1;
    const images = extractCodexUserResponseItemImages(payload);
    if (images.length > 0) {
      imagesByOrdinal.set(ordinal, images);
    }
  }

  return imagesByOrdinal;
}

function codexUserResponseItemHasDisplayContent(
  payload: Record<string, unknown>,
): boolean {
  const texts: string[] = [];
  let hasImage = false;
  for (const item of arrayValue(payload.content)) {
    const content = asObject(item);
    if (!content) continue;
    if (content.type === "input_image") {
      hasImage = true;
      continue;
    }
    if (content.type !== "input_text" || typeof content.text !== "string") {
      continue;
    }
    texts.push(content.text);
  }
  const userText = texts
    .filter((text) => !isCodexImageWrapperText(text.trim()))
    .join("\n")
    .trim();
  if (userText && isCodexInjectedUserContext(userText)) return false;
  return userText.length > 0 || hasImage;
}

function extractCodexUserResponseItemImages(
  payload: Record<string, unknown>,
): ExtractedImage[] {
  const images: ExtractedImage[] = [];
  for (const item of arrayValue(payload.content)) {
    const content = asObject(item);
    if (!content || content.type !== "input_image") continue;
    const imageUrl =
      typeof content.image_url === "string"
        ? content.image_url
        : typeof content.url === "string"
          ? content.url
          : undefined;
    const image = extractDataUriImage(imageUrl);
    if (image) images.push(image);
  }
  return images;
}

function extractDataUriImage(value: string | undefined): ExtractedImage | null {
  const match = value?.match(/^data:(image\/[^;]+);base64,(.+)$/);
  return match ? { base64: match[2], mimeType: match[1] } : null;
}

function isCodexImageWrapperText(text: string): boolean {
  return /^<image(?:\s[^>]*)?>$/.test(text) || text === "</image>";
}

async function readLocalImageAsBase64(
  imagePath: string,
): Promise<ExtractedImage | null> {
  const mimeType = mimeTypeForLocalImagePath(imagePath);
  if (!mimeType) return null;
  try {
    const buffer = await readFile(imagePath);
    return { base64: buffer.toString("base64"), mimeType };
  } catch {
    return null;
  }
}

function mimeTypeForLocalImagePath(imagePath: string): string | null {
  switch (extname(imagePath).toLowerCase()) {
    case ".png":
      return "image/png";
    case ".jpg":
    case ".jpeg":
      return "image/jpeg";
    case ".gif":
      return "image/gif";
    case ".webp":
      return "image/webp";
    default:
      return null;
  }
}

function codexUserMessagePayloadHasDisplayContent(
  payload: Record<string, unknown>,
): boolean {
  const message = typeof payload.message === "string" ? payload.message : "";
  const images = Array.isArray(payload.images) ? payload.images.length : 0;
  const localImages = Array.isArray(payload.local_images)
    ? payload.local_images.length
    : 0;
  return message.trim().length > 0 || images + localImages > 0;
}

export async function getCodexSessionHistory(
  threadId: string,
): Promise<SessionHistoryMessage[]> {
  const jsonlPath = await findCodexSessionJsonlPath(threadId);
  if (!jsonlPath) return [];

  let raw: string;
  try {
    raw = await readFile(jsonlPath, "utf-8");
    if (codexRolloutHasHistoryBase(raw.slice(0, raw.indexOf("\n") >>> 0))) {
      raw = await readCodexRolloutChain(jsonlPath, await listCodexSessionFiles());
    }
  } catch {
    return [];
  }

  const messages: SessionHistoryMessage[] = [];
  const lines = raw.split("\n");
  let userTurnOrdinal = 0;

  for (const [index, line] of lines.entries()) {
    if (!line.trim()) continue;
    let entry: Record<string, unknown>;
    try {
      entry = JSON.parse(line) as Record<string, unknown>;
    } catch {
      continue;
    }

    const entryTimestamp = entry.timestamp as string | undefined;

    if (entry.type === "event_msg") {
      const payload = asObject(entry.payload);
      if (!payload) continue;

      if (payload.type === "thread_rolled_back") {
        const rawNumTurns = payload.num_turns ?? payload.numTurns;
        const numTurns =
          typeof rawNumTurns === "number" ? rawNumTurns : Number(rawNumTurns);
        applyCodexThreadRollback(messages, numTurns);
        userTurnOrdinal = countCodexUserTurns(messages);
        continue;
      }

      if (payload.type === "user_message") {
        const rawMessage = typeof payload.message === "string" ? payload.message : "";
        const images = Array.isArray(payload.images) ? payload.images.length : 0;
        const localImages = Array.isArray(payload.local_images)
          ? payload.local_images.length
          : 0;
        const imageCount = images + localImages;

        const text = rawMessage.trim().length > 0
          ? rawMessage
          : imageCount > 0
            ? `[Image attached${imageCount > 1 ? ` x${imageCount}` : ""}]`
            : "";
        if (imageCount > 0) {
          // Push directly to include imageCount metadata
          const normalized = text.trim();
          if (normalized) {
            messages.push({
              role: "user",
              uuid: codexUserTurnUuid(++userTurnOrdinal),
              content: [{ type: "text", text }],
              imageCount,
              ...(entryTimestamp ? { timestamp: entryTimestamp } : {}),
            });
          }
        } else {
          if (appendTextMessage(
            messages,
            "user",
            text,
            entryTimestamp,
            codexUserTurnUuid(userTurnOrdinal + 1),
          )) {
            userTurnOrdinal += 1;
          }
        }
        continue;
      }

      if (payload.type === "agent_message" && typeof payload.message === "string") {
        appendTextMessage(messages, "assistant", payload.message, entryTimestamp);
      }

      if (payload.type === "context_compacted") {
        messages.push({
          role: "compaction",
          content: [],
          ...(entryTimestamp ? { timestamp: entryTimestamp } : {}),
          compaction: {},
        });
        continue;
      }

      if (payload.type === "image_generation_end") {
        appendImageGenerationResult(
          messages,
          payload,
          `image-generation-${index}`,
          entryTimestamp,
        );
      }

      if (payload.type === "mcp_tool_call_end") {
        const invocation = asObject(payload.invocation);
        const id =
          typeof payload.call_id === "string"
            ? payload.call_id
            : `mcp-result-${index}`;
        const server =
          typeof invocation?.server === "string" ? invocation.server : "mcp";
        const tool =
          typeof invocation?.tool === "string" ? invocation.tool : "tool";
        const normalized = normalizeCodexMcpResult(payload.result);
        appendToolResultMessage(
          messages,
          id,
          `mcp:${server}/${tool}`,
          normalized.content,
          {
            imageBase64: normalized.imageBase64,
            ...(entryTimestamp ? { timestamp: entryTimestamp } : {}),
          },
        );
      }
      continue;
    }

    if (entry.type === "response_item") {
      const payload = asObject(entry.payload);
      if (!payload) continue;

      if (payload.type === "message") {
        const content = Array.isArray(payload.content)
          ? (payload.content as Array<Record<string, unknown>>)
          : [];

        if (payload.role === "assistant") {
          const text = content
            .filter((item) => item.type === "output_text" && typeof item.text === "string")
            .map((item) => item.text as string)
            .join("\n");
          appendTextMessage(messages, "assistant", text, entryTimestamp);
          continue;
        }

        if (payload.role === "user") {
          if (content.some((item) => item.type === "input_image")) {
            continue;
          }
          const text = content
            .filter((item) => item.type === "input_text" && typeof item.text === "string")
            .map((item) => item.text as string)
            .join("\n");
          if (!isCodexInjectedUserContext(text)) {
            if (appendTextMessage(
              messages,
              "user",
              text,
              entryTimestamp,
              codexUserTurnUuid(userTurnOrdinal + 1),
            )) {
              userTurnOrdinal += 1;
            }
          }
          continue;
        }
      }

      if (payload.type === "function_call") {
        const id = typeof payload.call_id === "string" ? payload.call_id : `tool-${index}`;
        const rawName = typeof payload.name === "string" ? payload.name : "tool";
        appendToolUseMessage(
          messages,
          id,
          normalizeCodexToolName(rawName),
          parseObjectLike(payload.arguments),
        );
        continue;
      }

      if (payload.type === "custom_tool_call") {
        const id = typeof payload.call_id === "string" ? payload.call_id : `tool-${index}`;
        const rawName = typeof payload.name === "string" ? payload.name : "custom_tool";
        appendToolUseMessage(
          messages,
          id,
          normalizeCodexToolName(rawName),
          parseObjectLike(payload.input),
        );
        continue;
      }

      if (payload.type === "web_search_call") {
        appendToolUseMessage(
          messages,
          typeof payload.call_id === "string" ? payload.call_id : `web-search-${index}`,
          "WebSearch",
          getCodexSearchInput(payload),
        );
        continue;
      }

      if (payload.type === "image_generation_call") {
        appendImageGenerationResult(
          messages,
          payload,
          `image-generation-${index}`,
          entryTimestamp,
        );
        continue;
      }

      // Backward/forward compatibility with older/newer Codex JSONL schemas.
      if (payload.type === "command_execution") {
        const id = typeof payload.id === "string"
          ? payload.id
          : typeof payload.call_id === "string"
            ? payload.call_id
            : `cmd-${index}`;
        const input = typeof payload.command === "string"
          ? { command: payload.command }
          : parseObjectLike(payload);
        appendToolUseMessage(messages, id, "Bash", input);
        continue;
      }

      if (payload.type === "mcp_tool_call") {
        const id = typeof payload.id === "string"
          ? payload.id
          : typeof payload.call_id === "string"
            ? payload.call_id
            : `mcp-${index}`;
        const server = typeof payload.server === "string" ? payload.server : "unknown";
        const tool = typeof payload.tool === "string" ? payload.tool : "tool";
        appendToolUseMessage(
          messages,
          id,
          `mcp:${server}/${tool}`,
          parseObjectLike(payload.arguments),
        );
        continue;
      }

      if (payload.type === "file_change") {
        const id = typeof payload.id === "string"
          ? payload.id
          : typeof payload.call_id === "string"
            ? payload.call_id
            : `file-change-${index}`;
        const input = Array.isArray(payload.changes)
          ? { changes: payload.changes as unknown[] }
          : parseObjectLike(payload.changes);
        appendToolUseMessage(messages, id, "FileChange", input);
        continue;
      }

      if (payload.type === "web_search") {
        const id = typeof payload.id === "string"
          ? payload.id
          : typeof payload.call_id === "string"
            ? payload.call_id
            : `web-search-${index}`;
        const input = typeof payload.query === "string"
          ? { query: payload.query }
          : getCodexSearchInput(payload);
        appendToolUseMessage(messages, id, "WebSearch", input);
      }
    }
  }

  return messages;
}

/**
 * Look up session metadata for a set of Claude CLI sessionIds.
 * Returns a map from sessionId to a subset of session metadata.
 * More efficient than getAllRecentSessions when you only need a few entries.
 */
export async function findSessionsByClaudeIds(
  ids: Set<string>,
): Promise<Map<string, Pick<SessionIndexEntry, "summary" | "firstPrompt" | "lastPrompt" | "projectPath">>> {
  if (ids.size === 0) return new Map();

  const result = new Map<string, Pick<SessionIndexEntry, "summary" | "firstPrompt" | "lastPrompt" | "projectPath">>();
  const remaining = new Set(ids);

  const projectsDir = join(homedir(), ".claude", "projects");
  let projectDirs: string[];
  try {
    projectDirs = await readdir(projectsDir);
  } catch {
    return result;
  }

  for (const dirName of projectDirs) {
    if (remaining.size === 0) break;
    if (dirName.startsWith(".")) continue;

    const indexPath = join(projectsDir, dirName, "sessions-index.json");
    let raw: string;
    try {
      raw = await readFile(indexPath, "utf-8");
    } catch {
      continue;
    }

    let index: { entries?: Array<Record<string, unknown>> };
    try {
      index = JSON.parse(raw) as { entries?: Array<Record<string, unknown>> };
    } catch {
      continue;
    }

    if (!Array.isArray(index.entries)) continue;

    for (const entry of index.entries) {
      const sid = entry.sessionId as string | undefined;
      if (!sid || !remaining.has(sid)) continue;

      result.set(sid, {
        summary: entry.summary as string | undefined,
        firstPrompt: (entry.firstPrompt as string) ?? "",
        lastPrompt: entry.lastPrompt as string | undefined,
        projectPath: normalizeWorktreePath((entry.projectPath as string) ?? ""),
      });
      remaining.delete(sid);
    }
  }

  return result;
}
