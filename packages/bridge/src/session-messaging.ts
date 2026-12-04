import { randomUUID } from "node:crypto";
import type { Provider } from "./parser.js";

/**
 * Messages between the agent sessions that run under one Bridge.
 * Design and rules: docs/session-messaging.md.
 */

// ---- Tools given to the agents ----

export interface SessionToolParam {
  type: "string" | "boolean";
  description: string;
  required?: boolean;
}

export interface SessionToolDefinition {
  name: string;
  description: string;
  params: Record<string, SessionToolParam>;
  readOnly?: boolean;
}

export interface SessionToolResult {
  text: string;
  isError?: boolean;
}

/** What a provider process needs to offer the tools to its agent. */
export interface SessionToolHost {
  readonly definitions: readonly SessionToolDefinition[];
  call(name: string, args: Record<string, unknown>): Promise<SessionToolResult>;
}

/** MCP server name; Claude sees the tools as `mcp__ccpocket__<name>`. */
export const SESSION_TOOL_SERVER_NAME = "ccpocket";

/**
 * Names, parameters and descriptions are frozen: Codex stores them in the
 * thread when it is created and keeps using that copy after a resume. Put
 * guidance that may change into the tool results instead. A tool added later
 * is missing from the threads created before it.
 */
export const SESSION_TOOL_DEFINITIONS: readonly SessionToolDefinition[] = [
  {
    name: "list_sessions",
    description:
      "List the other agent sessions running in this project under ccpocket, with their id, name, agent and status. Use it to find who you can message.",
    params: {},
    readOnly: true,
  },
  {
    name: "send_message",
    description:
      "Send a message to another agent session running in this project (a different agent or model working alongside you). The call returns at once. The other session reads the message when it is free, and its reply arrives later as a new message in this conversation. Use it to coordinate work, ask for a second opinion, or pass on a task. It does not reach the user.",
    params: {
      to: {
        type: "string",
        description:
          "Session id or name from list_sessions.",
        required: true,
      },
      message: {
        type: "string",
        description:
          "The message. The other session has not seen this conversation, so include the context it needs.",
        required: true,
      },
      expect_reply: {
        type: "boolean",
        description:
          "Set to false for a notice that needs no answer. Defaults to true.",
      },
    },
  },
  {
    name: "read_session",
    description:
      "Read the latest messages of another agent session running in this project, without sending it anything and without interrupting it. Use it to check what that session is doing or has found before you decide to message it.",
    params: {
      session: {
        type: "string",
        description: "Session id or name from list_sessions.",
        required: true,
      },
    },
    readOnly: true,
  },
  {
    name: "reply_later",
    description:
      "Postpone your reply to the message from another session that started this turn, when the answer has to wait for work that takes more turns. Nothing goes back to that session when this turn ends; your next send_message to it is delivered as the reply.",
    params: {},
  },
];

/**
 * The name a session tool call is shown under, the same for every agent:
 * `mcp__ccpocket__<tool>`, which is what Claude calls it. Clients show these
 * calls as their own cards and count them as agent conversation, like
 * subagent calls. Undefined for other tools.
 */
export function sessionToolDisplayName(tool: string): string | undefined {
  return SESSION_TOOL_DEFINITIONS.some((definition) => definition.name === tool)
    ? `mcp__${SESSION_TOOL_SERVER_NAME}__${tool}`
    : undefined;
}

const SESSION_TOOL_DISPLAY_NAMES: ReadonlySet<string> = new Set(
  SESSION_TOOL_DEFINITIONS.map(
    (definition) => `mcp__${SESSION_TOOL_SERVER_NAME}__${definition.name}`,
  ),
);

export function isSessionToolDisplayName(name: string): boolean {
  return SESSION_TOOL_DISPLAY_NAMES.has(name);
}

export function sessionToolInputSchema(
  definition: SessionToolDefinition,
): Record<string, unknown> {
  const properties: Record<string, unknown> = {};
  const required: string[] = [];
  for (const [name, param] of Object.entries(definition.params)) {
    properties[name] = { type: param.type, description: param.description };
    if (param.required) required.push(name);
  }
  return {
    type: "object",
    properties,
    ...(required.length > 0 ? { required } : {}),
    additionalProperties: false,
  };
}

// ---- Text format ----

export type SessionMessageKind = "message" | "notice" | "reply" | "failure";

export interface SessionPeer {
  sessionId: string;
  name: string;
  provider: Provider;
}

/**
 * The header is how the app (and a reloaded history, which keeps only the
 * text) recognises a message from another session. The app parses the same
 * format in `session_message.dart`; change both together.
 */
export const SESSION_MESSAGE_HEADER =
  /^\[ccpocket (message|notice|reply|failure) from "([^"\]\n]*)" \(([a-z]+), session ([A-Za-z0-9-]+)\)\]$/;

const FOOTERS: Record<SessionMessageKind, string> = {
  message:
    "[ccpocket: sent by another agent session, not by the user. Your final message of this turn goes back to it as the reply, so answer there instead of calling send_message. If the answer has to wait for work that takes more turns and you have the reply_later tool, call it and send the answer when you have it.]",
  notice:
    "[ccpocket: sent by another agent session, not by the user. No reply is expected.]",
  reply:
    "[ccpocket: the reply from another agent session to a message you sent. It is not from the user.]",
  failure: "[ccpocket: a delivery report from ccpocket, not from the user.]",
};

const NAME_MAX_LENGTH = 60;
/** Longer replies are cut; the sender can ask for the rest. */
export const SESSION_MESSAGE_MAX_LENGTH = 12_000;

/** A name that cannot break the header line. */
export function sessionMessageName(name: string): string {
  const cleaned = name.replace(/["[\]\r\n]+/g, " ").replace(/\s+/g, " ").trim();
  return cleaned.length > NAME_MAX_LENGTH
    ? `${cleaned.slice(0, NAME_MAX_LENGTH - 1)}…`
    : cleaned;
}

export function formatSessionMessage(
  kind: SessionMessageKind,
  from: SessionPeer,
  body: string,
): string {
  // A quoted block must not read as one of its own: the app splits on these.
  const trimmed = body.trim().replace(/^\[ccpocket/gm, "[ ccpocket");
  const text =
    trimmed.length > SESSION_MESSAGE_MAX_LENGTH
      ? `${trimmed.slice(0, SESSION_MESSAGE_MAX_LENGTH)}\n… (cut by ccpocket: the message was longer than ${SESSION_MESSAGE_MAX_LENGTH} characters)`
      : trimmed;
  const header = `[ccpocket ${kind} from "${sessionMessageName(from.name)}" (${from.provider}, session ${from.sessionId})]`;
  return `${header}\n${text}\n${FOOTERS[kind]}`;
}

// ---- Mailboxes ----

export type SessionRefStatus =
  | "starting"
  | "idle"
  | "running"
  | "waiting_approval"
  | "compacting";

export interface SessionRef extends SessionPeer {
  status: SessionRefStatus;
  model?: string;
  lastMessage?: string;
}

/** One message of a session's conversation, as another session reads it. */
export interface SessionTranscriptEntry {
  /** `session`: a message that came from another session. */
  role: "user" | "assistant" | "session";
  text: string;
}

/** What the agent's turn produced after a delivered message. */
export type SessionReplyOutcome =
  | { kind: "text"; text: string }
  | { kind: "interrupted" }
  | { kind: "error" }
  | { kind: "empty" };

/** The Bridge side the mailboxes act on. */
export interface SessionMessengerHost {
  get(sessionId: string): SessionRef | undefined;
  /** The other running sessions of the same project. */
  peers(sessionId: string): SessionRef[];
  /** Whether a prompt sent right now would start a turn of its own. */
  canDeliver(sessionId: string): boolean;
  /**
   * Start a turn with `text` as its prompt. Returns the history sequence of
   * the recorded prompt, or undefined when it could not be sent.
   */
  deliver(sessionId: string, text: string): number | undefined;
  /**
   * Put `text` into the session's running turn, without ending it. False
   * when the session is not in a turn that takes input. An agent may still
   * refuse it afterwards (its turn just ended): `onRejected` is called then.
   */
  steer(sessionId: string, text: string, onRejected: () => void): boolean;
  replySince(sessionId: string, seq: number): SessionReplyOutcome;
  /** The latest `limit` messages with text, oldest first. */
  recent(sessionId: string, limit: number): SessionTranscriptEntry[];
}

interface Envelope {
  id: string;
  kind: SessionMessageKind;
  from: SessionPeer;
  body: string;
  createdAt: string;
}

interface Mailbox {
  inbox: Envelope[];
  /** The message whose reply the running turn owes. */
  active?: { envelope: Envelope; deliveredSeq: number; interrupted?: boolean };
  /**
   * Messages whose reply this session postponed with `reply_later`. Its next
   * message to the sender is the reply.
   */
  owed: Envelope[];
  /**
   * Turns started by other sessions, and notices put into running turns,
   * since the user last wrote here.
   */
  agentTurns: number;
}

export interface SessionInboxItem {
  id: string;
  kind: SessionMessageKind;
  from: SessionPeer;
  preview: string;
  createdAt: string;
}

/** What waits for a session, for its user. */
export interface SessionInboxState {
  items: SessionInboxItem[];
  /**
   * True when delivery stopped at the limit of agent-started turns: the
   * messages go on once the user writes in the session.
   */
  heldByLimit: boolean;
}

export interface SessionMessengerOptions {
  /** Turns other sessions may start in a session before its user writes again. */
  maxAgentTurns?: number;
  /** Messages a session may have waiting. */
  maxInbox?: number;
  onInboxChanged?: (sessionId: string) => void;
}

export const DEFAULT_MAX_AGENT_TURNS = 8;
export const DEFAULT_MAX_INBOX = 20;
/** What `read_session` returns: the latest messages, each one cut. */
export const READ_SESSION_MAX_ENTRIES = 12;
export const READ_SESSION_ENTRY_MAX_LENGTH = 1_500;
export const READ_SESSION_MAX_LENGTH = 8_000;

export class SessionMessenger {
  private readonly mailboxes = new Map<string, Mailbox>();
  private readonly maxAgentTurns: number;
  private readonly maxInbox: number;
  private readonly onInboxChanged?: (sessionId: string) => void;

  constructor(
    private readonly host: SessionMessengerHost,
    options: SessionMessengerOptions = {},
  ) {
    this.maxAgentTurns = options.maxAgentTurns ?? DEFAULT_MAX_AGENT_TURNS;
    this.maxInbox = options.maxInbox ?? DEFAULT_MAX_INBOX;
    this.onInboxChanged = options.onInboxChanged;
  }

  /** The tools bound to one session, for its provider process. */
  toolsFor(sessionId: string): SessionToolHost {
    return {
      definitions: SESSION_TOOL_DEFINITIONS,
      call: async (name, args) => this.callTool(sessionId, name, args),
    };
  }

  callTool(
    sessionId: string,
    name: string,
    args: Record<string, unknown>,
  ): SessionToolResult {
    if (name === "list_sessions") return this.listSessions(sessionId);
    if (name === "send_message") {
      return this.send(
        sessionId,
        typeof args.to === "string" ? args.to : "",
        typeof args.message === "string" ? args.message : "",
        args.expect_reply !== false,
      );
    }
    if (name === "reply_later") return this.replyLater(sessionId);
    if (name === "read_session") {
      return this.readSession(
        sessionId,
        typeof args.session === "string" ? args.session : "",
      );
    }
    return { text: `Unknown tool: ${name}`, isError: true };
  }

  /**
   * The running turn no longer owes its final text to the sender: the
   * session answers with a later `send_message` instead.
   */
  replyLater(sessionId: string): SessionToolResult {
    if (!this.host.get(sessionId)) return notRunning();
    const box = this.mailboxes.get(sessionId);
    const active = box?.active;
    if (!box || !active) {
      const waiting = box?.owed[0];
      return waiting
        ? {
            text: `Your reply to "${sessionMessageName(waiting.from.name)}" is already postponed. Send it with send_message, with "${waiting.from.sessionId}" as "to".`,
          }
        : {
            text: "No message from another session is waiting for your reply in this turn.",
            isError: true,
          };
    }
    box.active = undefined;
    box.owed.push(active.envelope);
    const sender = active.envelope.from;
    return {
      text: `Your reply to "${sessionMessageName(sender.name)}" is postponed: nothing goes back to it when this turn ends. When you have the answer, call send_message with "${sender.sessionId}" as "to"; that message is delivered as your reply. It is told if this session stops first.`,
    };
  }

  /** The latest messages of a peer. Starts no turn there. */
  readSession(fromId: string, target: string): SessionToolResult {
    if (!this.host.get(fromId)) return notRunning();
    const resolved = this.resolveTargets(fromId, target, "session");
    if ("error" in resolved) return { text: resolved.error, isError: true };
    const peer = resolved.targets[0];
    const label = `"${sessionMessageName(peer.name)}" (id ${peer.sessionId}; ${peer.provider}, ${peerStatus(peer.status)})`;
    const entries = this.host.recent(peer.sessionId, READ_SESSION_MAX_ENTRIES);
    if (entries.length === 0) {
      return { text: `${label} has no messages yet.` };
    }
    // Newest first while there is room, so a long history loses its start.
    const blocks: string[] = [];
    let length = 0;
    for (let i = entries.length - 1; i >= 0; i--) {
      const entry = entries[i];
      // The footer of a message from another session is an instruction to
      // its receiver, not to the session that reads it here.
      const text = (
        entry.role === "session"
          ? entry.text.replace(/\n\[ccpocket: [^\n]*\]\s*$/, "")
          : entry.text
      ).trim();
      // The end is kept: that is where an agent says what came of its work.
      const cut =
        text.length > READ_SESSION_ENTRY_MAX_LENGTH
          ? `… (cut)\n${text.slice(-READ_SESSION_ENTRY_MAX_LENGTH)}`
          : text;
      const block = `[${TRANSCRIPT_ROLES[entry.role]}]\n${cut}`;
      if (blocks.length > 0 && length + block.length > READ_SESSION_MAX_LENGTH) {
        break;
      }
      blocks.unshift(block);
      length += block.length;
    }
    return {
      text: `The latest ${blocks.length} message(s) of ${label}, oldest first. Tool calls and their results are left out.\n\n${blocks.join("\n\n")}`,
    };
  }

  listSessions(sessionId: string): SessionToolResult {
    if (!this.host.get(sessionId)) return notRunning();
    const peers = this.host.peers(sessionId);
    if (peers.length === 0) {
      return {
        text: "No other agent session is running in this project.",
      };
    }
    const lines = peers.map((peer) => {
      const waiting = this.mailboxes.get(peer.sessionId)?.inbox.length ?? 0;
      const details = [
        peer.provider,
        ...(peer.model ? [peer.model] : []),
        peerStatus(peer.status),
        ...(waiting > 0 ? [`${waiting} message(s) waiting`] : []),
        ...(this.owes(peer.sessionId, sessionId)
          ? ["postponed its reply to you"]
          : []),
        ...(this.owes(sessionId, peer.sessionId)
          ? ["waits for the reply you postponed"]
          : []),
      ].join(", ");
      const last = peer.lastMessage?.trim();
      return `- "${sessionMessageName(peer.name)}" (id ${peer.sessionId}; ${details})${last ? `\n  last: ${last}` : ""}`;
    });
    return {
      text: `${peers.length} other session(s) in this project:\n${lines.join("\n")}\n\nSend with send_message, using the id or the name as "to".`,
    };
  }

  send(
    fromId: string,
    to: string,
    body: string,
    expectReply: boolean,
  ): SessionToolResult {
    const from = this.host.get(fromId);
    if (!from) return notRunning();
    if (!body.trim()) {
      return { text: "The message is empty.", isError: true };
    }
    const resolved = this.resolveTargets(fromId, to);
    if ("error" in resolved) return { text: resolved.error, isError: true };

    const lines: string[] = [];
    let accepted = 0;
    let awaited = 0;
    for (const target of resolved.targets) {
      const box = this.mailbox(target.sessionId);
      const label = `"${sessionMessageName(target.name)}"`;
      // A postponed reply is what the sender's next message to it is.
      const postponed = this.owes(fromId, target.sessionId);
      const kind: SessionMessageKind = postponed
        ? "reply"
        : expectReply
          ? "message"
          : "notice";
      // One open question per pair: a second one before the answer would
      // let a runaway sender start turn after turn over there.
      if (
        kind === "message" &&
        (box.active?.envelope.from.sessionId === fromId ||
          box.inbox.some(
            (item) => item.kind === "message" && item.from.sessionId === fromId,
          ))
      ) {
        lines.push(
          `Not sent to ${label}: it has not answered your earlier message yet. Its reply arrives here when it has; do not send again meanwhile.`,
        );
        continue;
      }
      // The reply was owed, so it has its place like any other reply.
      if (!postponed && box.inbox.length >= this.maxInbox) {
        lines.push(
          `Not sent to ${label}: it already has ${box.inbox.length} messages waiting.`,
        );
        continue;
      }
      accepted += 1;
      if (kind === "message") awaited += 1;
      if (postponed) {
        const own = this.mailbox(fromId);
        own.owed = own.owed.filter(
          (item) => item.from.sessionId !== target.sessionId,
        );
      }
      const as = postponed ? " as the reply you postponed" : "";
      const envelope = this.envelope(kind, peerOf(from), body);
      // A notice asks for nothing back, so it may join the turn the session
      // is in. Anything that is owed a reply needs a turn of its own.
      // Not past what the same sender still has waiting there: its messages
      // are read in the order it sent them.
      if (
        kind === "notice" &&
        box.agentTurns < this.maxAgentTurns &&
        !box.inbox.some((item) => item.from.sessionId === fromId) &&
        this.host.steer(
          target.sessionId,
          formatSessionMessage(kind, envelope.from, envelope.body),
          () => this.onSteerRejected(target.sessionId, envelope),
        )
      ) {
        box.agentTurns += 1;
        lines.push(
          `Delivered to ${label}, which is working: it reads it without waiting for its turn to end.`,
        );
        continue;
      }
      box.inbox.push(envelope);
      this.onInboxChanged?.(target.sessionId);
      this.tryDeliver(target.sessionId);
      if (!box.inbox.includes(envelope)) {
        lines.push(`Delivered to ${label}${as}; it is reading it now.`);
      } else if (box.agentTurns >= this.maxAgentTurns) {
        lines.push(
          `Held for ${label}${as}: other sessions have started ${box.agentTurns} turns there, which is the limit. It is delivered after its user writes in that session.`,
        );
      } else {
        const state = this.host.get(target.sessionId);
        lines.push(
          `Queued for ${label}${as} (${state ? peerStatus(state.status) : "busy"}); it is delivered when that session is free.`,
        );
      }
    }
    if (accepted === 0) return { text: lines.join("\n"), isError: true };
    if (awaited > 0) {
      lines.push(
        "Each reply arrives here as a new message when that session has finished. Do not wait or poll for it: carry on with other work or end your turn.",
      );
    }
    return { text: lines.join("\n") };
  }

  /** The session's turn ended (or it became ready for input). */
  onTurnEnd(sessionId: string): void {
    const box = this.mailboxes.get(sessionId);
    const active = box?.active;
    if (box && active) {
      box.active = undefined;
      const self = this.host.get(sessionId);
      if (self) {
        this.returnOutcome(
          peerOf(self),
          active.envelope,
          // Not every agent reports an interrupted turn as such.
          active.interrupted
            ? { kind: "interrupted" }
            : this.host.replySince(sessionId, active.deliveredSeq),
        );
      }
    }
    this.tryDeliver(sessionId);
  }

  /** The user stopped the session's turn: what it wrote so far is no reply. */
  onInterrupted(sessionId: string): void {
    const active = this.mailboxes.get(sessionId)?.active;
    if (active) active.interrupted = true;
  }

  /** The user wrote in the session: agent-started turns are counted afresh. */
  onUserInput(sessionId: string): void {
    const box = this.mailboxes.get(sessionId);
    if (box) box.agentTurns = 0;
  }

  /** The session can take input again for another reason (limit reset, …). */
  poke(sessionId: string): void {
    this.tryDeliver(sessionId);
  }

  /** The session stopped: tell the sessions that still wait for it. */
  onSessionGone(peer: SessionPeer): void {
    // Nobody is left to read the replies that were postponed for it.
    for (const other of this.mailboxes.values()) {
      other.owed = other.owed.filter(
        (item) => item.from.sessionId !== peer.sessionId,
      );
    }
    const box = this.mailboxes.get(peer.sessionId);
    if (!box) return;
    this.mailboxes.delete(peer.sessionId);
    const owed = [
      ...box.owed,
      ...(box.active ? [box.active.envelope] : []),
      ...box.inbox.filter((item) => item.kind === "message"),
    ];
    // One report per sender, however many of its messages were open.
    for (const senderId of new Set(owed.map((item) => item.from.sessionId))) {
      this.enqueueSystem(
        senderId,
        peer,
        "failure",
        "No reply: the session stopped before it answered your message.",
      );
    }
  }

  inbox(sessionId: string): SessionInboxItem[] {
    return (this.mailboxes.get(sessionId)?.inbox ?? []).map((item) => ({
      id: item.id,
      kind: item.kind,
      from: item.from,
      preview: item.body.trim().slice(0, 200),
      createdAt: item.createdAt,
    }));
  }

  /** The waiting messages of a session, or undefined when there are none. */
  inboxState(sessionId: string): SessionInboxState | undefined {
    const box = this.mailboxes.get(sessionId);
    if (!box || box.inbox.length === 0) return undefined;
    return {
      items: this.inbox(sessionId),
      heldByLimit: box.agentTurns >= this.maxAgentTurns,
    };
  }

  /** Drop waiting messages (all, or one). Senders owed a reply are told. */
  discard(sessionId: string, itemId?: string): number {
    const box = this.mailboxes.get(sessionId);
    const self = this.host.get(sessionId);
    if (!box) return 0;
    const dropped = box.inbox.filter((item) => !itemId || item.id === itemId);
    if (dropped.length === 0) return 0;
    box.inbox = box.inbox.filter((item) => !dropped.includes(item));
    this.onInboxChanged?.(sessionId);
    if (self) {
      for (const envelope of dropped) {
        if (envelope.kind !== "message") continue;
        this.enqueueSystem(
          envelope.from.sessionId,
          peerOf(self),
          "failure",
          "No reply: the user of that session discarded your message.",
        );
      }
    }
    return dropped.length;
  }

  /** The agent did not take a steered notice: it waits like any other. */
  private onSteerRejected(sessionId: string, envelope: Envelope): void {
    if (!this.host.get(sessionId)) return;
    const box = this.mailbox(sessionId);
    box.agentTurns = Math.max(0, box.agentTurns - 1);
    box.inbox.push(envelope);
    this.onInboxChanged?.(sessionId);
    this.tryDeliver(sessionId);
  }

  /** Whether `debtorId` postponed its reply to a message from `senderId`. */
  private owes(debtorId: string, senderId: string): boolean {
    return (
      this.mailboxes
        .get(debtorId)
        ?.owed.some((item) => item.from.sessionId === senderId) ?? false
    );
  }

  private returnOutcome(
    self: SessionPeer,
    request: Envelope,
    outcome: SessionReplyOutcome,
  ): void {
    const to = request.from.sessionId;
    if (outcome.kind === "text") {
      this.enqueueSystem(to, self, "reply", outcome.text);
      return;
    }
    const reason =
      outcome.kind === "interrupted"
        ? "its turn was interrupted"
        : outcome.kind === "error"
          ? "its turn ended with an error"
          : "its turn ended without a text reply";
    this.enqueueSystem(to, self, "failure", `No reply: ${reason}.`);
  }

  private enqueueSystem(
    toSessionId: string,
    from: SessionPeer,
    kind: SessionMessageKind,
    body: string,
  ): void {
    // Nobody to tell once the waiting session has stopped too.
    if (!this.host.get(toSessionId)) return;
    this.mailbox(toSessionId).inbox.push(this.envelope(kind, from, body));
    this.onInboxChanged?.(toSessionId);
    this.tryDeliver(toSessionId);
  }

  private tryDeliver(sessionId: string): void {
    const box = this.mailboxes.get(sessionId);
    if (!box || box.inbox.length === 0 || box.active) return;
    if (box.agentTurns >= this.maxAgentTurns) return;
    if (!this.host.canDeliver(sessionId)) return;

    // One message that wants a reply per turn: the turn's final text is its
    // reply, so two senders cannot share a turn. Others are read together.
    const first = box.inbox[0];
    let count = 1;
    if (first.kind !== "message") {
      while (
        count < box.inbox.length &&
        box.inbox[count].kind !== "message"
      ) {
        count += 1;
      }
    }
    const batch = box.inbox.slice(0, count);
    const text = batch
      .map((item) => formatSessionMessage(item.kind, item.from, item.body))
      .join("\n\n");
    const seq = this.host.deliver(sessionId, text);
    if (seq === undefined) return;
    box.inbox = box.inbox.slice(count);
    box.agentTurns += 1;
    if (first.kind === "message") {
      box.active = { envelope: first, deliveredSeq: seq };
    }
    this.onInboxChanged?.(sessionId);
  }

  private resolveTargets(
    fromId: string,
    to: string,
    param = "to",
  ): { targets: SessionRef[] } | { error: string } {
    const peers = this.host.peers(fromId);
    const wanted = to.trim().replace(/^@/, "");
    if (!wanted) {
      return { error: `Give the session id or name as "${param}".` };
    }
    if (peers.length === 0) {
      return { error: "No other agent session is running in this project." };
    }
    if (wanted === fromId) {
      return { error: "That is this session. Pick another one." };
    }
    // "Name (id)" is what the app inserts for sessions that share a name.
    const trailingId = wanted.match(/\(([A-Za-z0-9-]+)\)\s*$/)?.[1];
    const byId = peers.filter(
      (peer) => peer.sessionId === wanted || peer.sessionId === trailingId,
    );
    if (byId.length === 1) return { targets: byId };
    const lower = wanted.toLowerCase();
    const byName = peers.filter(
      (peer) =>
        peer.name.toLowerCase() === lower ||
        sessionMessageName(peer.name).toLowerCase() === lower,
    );
    if (byName.length === 1) return { targets: byName };
    const candidates = (byName.length > 1 ? byName : peers)
      .map(
        (peer) =>
          `"${sessionMessageName(peer.name)}" (id ${peer.sessionId}, ${peer.provider})`,
      )
      .join(", ");
    return {
      error:
        byName.length > 1
          ? `Several sessions are named "${wanted}". Use the id: ${candidates}`
          : `No session "${wanted}" in this project. Available: ${candidates}`,
    };
  }

  private mailbox(sessionId: string): Mailbox {
    let box = this.mailboxes.get(sessionId);
    if (!box) {
      box = { inbox: [], owed: [], agentTurns: 0 };
      this.mailboxes.set(sessionId, box);
    }
    return box;
  }

  private envelope(
    kind: SessionMessageKind,
    from: SessionPeer,
    body: string,
  ): Envelope {
    return {
      id: randomUUID(),
      kind,
      from,
      body,
      createdAt: new Date().toISOString(),
    };
  }
}

const TRANSCRIPT_ROLES: Record<SessionTranscriptEntry["role"], string> = {
  user: "its user",
  assistant: "the agent",
  session: "another session",
};

function peerOf(ref: SessionRef): SessionPeer {
  return { sessionId: ref.sessionId, name: ref.name, provider: ref.provider };
}

function peerStatus(status: SessionRefStatus): string {
  switch (status) {
    case "idle":
      return "idle";
    case "waiting_approval":
      return "waiting for its user";
    case "starting":
      return "starting";
    case "compacting":
      return "compacting";
    default:
      return "working";
  }
}

function notRunning(): SessionToolResult {
  return {
    text: "Session messaging is not available for this session.",
    isError: true,
  };
}
