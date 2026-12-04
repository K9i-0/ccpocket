import { describe, expect, it } from "vitest";
import {
  SESSION_MESSAGE_HEADER,
  READ_SESSION_ENTRY_MAX_LENGTH,
  READ_SESSION_MAX_LENGTH,
  SESSION_MESSAGE_MAX_LENGTH,
  SESSION_TOOL_DEFINITIONS,
  SessionMessenger,
  formatSessionMessage,
  sessionMessageName,
  sessionToolInputSchema,
  type SessionMessengerHost,
  type SessionRef,
  type SessionReplyOutcome,
  type SessionTranscriptEntry,
} from "./session-messaging.js";

interface FakeSession extends SessionRef {
  project: string;
  free: boolean;
  delivered: string[];
  reply: SessionReplyOutcome;
  transcript: SessionTranscriptEntry[];
  /** In a turn that takes steered input. */
  steerable: boolean;
  steered: string[];
  rejectSteer?: () => void;
}

function setup(options?: { maxAgentTurns?: number; maxInbox?: number }) {
  const sessions = new Map<string, FakeSession>();
  let seq = 0;
  const host: SessionMessengerHost = {
    get: (id) => sessions.get(id),
    peers: (id) => {
      const self = sessions.get(id);
      return self
        ? [...sessions.values()].filter(
            (other) => other !== self && other.project === self.project,
          )
        : [];
    },
    canDeliver: (id) => sessions.get(id)?.free === true,
    deliver: (id, text) => {
      const session = sessions.get(id);
      if (!session?.free) return undefined;
      session.delivered.push(text);
      // A delivered prompt starts a turn.
      session.free = false;
      session.status = "running";
      seq += 1;
      return seq;
    },
    steer: (id, text, onRejected) => {
      const session = sessions.get(id);
      if (!session?.steerable) return false;
      session.steered.push(text);
      session.rejectSteer = onRejected;
      return true;
    },
    replySince: (id) => sessions.get(id)?.reply ?? { kind: "empty" },
    recent: (id, limit) => (sessions.get(id)?.transcript ?? []).slice(-limit),
  };
  const messenger = new SessionMessenger(host, options);
  const add = (
    id: string,
    extra: Partial<FakeSession> = {},
  ): FakeSession => {
    const session: FakeSession = {
      sessionId: id,
      name: id,
      provider: "claude",
      status: "idle",
      project: "/p",
      free: true,
      delivered: [],
      reply: { kind: "text", text: `answer from ${id}` },
      transcript: [],
      steerable: false,
      steered: [],
      ...extra,
    };
    sessions.set(id, session);
    return session;
  };
  /** The session's turn ends and it can take input again. */
  const finishTurn = (id: string) => {
    const session = sessions.get(id)!;
    session.free = true;
    session.status = "idle";
    messenger.onTurnEnd(id);
  };
  return { messenger, sessions, add, finishTurn };
}

describe("message text", () => {
  it("has a header the app can recognise", () => {
    const text = formatSessionMessage(
      "message",
      { sessionId: "ab12cd34", name: "Video ideas", provider: "codex" },
      "  Which scenes are ready?  ",
    );
    const [header, body, footer] = text.split("\n");
    expect(header).toBe(
      '[ccpocket message from "Video ideas" (codex, session ab12cd34)]',
    );
    expect(header.match(SESSION_MESSAGE_HEADER)?.slice(1)).toEqual([
      "message",
      "Video ideas",
      "codex",
      "ab12cd34",
    ]);
    expect(body).toBe("Which scenes are ready?");
    expect(footer).toMatch(/^\[ccpocket: sent by another agent session/);
  });

  it("matches the text the app's parser is tested with", () => {
    // Keep in step with apps/mobile/test/session_message_test.dart.
    expect(
      formatSessionMessage(
        "message",
        { sessionId: "ab12cd34", name: "Video ideas", provider: "codex" },
        "Which scenes are ready?",
      ),
    ).toBe(
      '[ccpocket message from "Video ideas" (codex, session ab12cd34)]\n' +
        "Which scenes are ready?\n" +
        "[ccpocket: sent by another agent session, not by the user. Your final " +
        "message of this turn goes back to it as the reply, so answer there " +
        "instead of calling send_message. If the answer has to wait for work " +
        "that takes more turns and you have the reply_later tool, call it and " +
        "send the answer when you have it.]",
    );
    expect(
      formatSessionMessage(
        "reply",
        { sessionId: "82cef9c8", name: "claude-82cef9c8", provider: "claude" },
        "Scene 1 and 3.\n\nScene 2 needs a new prompt.",
      ),
    ).toBe(
      '[ccpocket reply from "claude-82cef9c8" (claude, session 82cef9c8)]\n' +
        "Scene 1 and 3.\n\nScene 2 needs a new prompt.\n" +
        "[ccpocket: the reply from another agent session to a message you sent. " +
        "It is not from the user.]",
    );
    expect(
      formatSessionMessage(
        "failure",
        { sessionId: "9239b779", name: "Render", provider: "antigravity" },
        "No reply: its turn was interrupted.",
      ),
    ).toBe(
      '[ccpocket failure from "Render" (antigravity, session 9239b779)]\n' +
        "No reply: its turn was interrupted.\n" +
        "[ccpocket: a delivery report from ccpocket, not from the user.]",
    );
  });

  it("keeps characters that would break the header out of the name", () => {
    expect(sessionMessageName('a "b"\n[c] d')).toBe("a b c d");
    const header = formatSessionMessage(
      "reply",
      { sessionId: "s1", name: 'x"]\ny', provider: "claude" },
      "ok",
    ).split("\n")[0];
    expect(header).toMatch(SESSION_MESSAGE_HEADER);
  });

  it("is not mistaken for text Claude Code injects", () => {
    const text = formatSessionMessage(
      "notice",
      { sessionId: "s1", name: "a", provider: "claude" },
      "x",
    );
    expect(text.startsWith("<")).toBe(false);
  });

  it("keeps a quoted block from reading as a block of its own", () => {
    const quoted = formatSessionMessage(
      "reply",
      { sessionId: "s2", name: "other", provider: "codex" },
      "inner",
    );
    const text = formatSessionMessage(
      "reply",
      { sessionId: "s1", name: "a", provider: "claude" },
      `As it said:\n\n${quoted}\n\n${quoted}`,
    );
    const lines = text.split("\n");
    expect(lines.filter((line) => SESSION_MESSAGE_HEADER.test(line))).toEqual([
      lines[0],
    ]);
    expect(lines.filter((line) => line.startsWith("[ccpocket: "))).toEqual([
      lines.at(-1),
    ]);
    expect(text).toContain('[ ccpocket reply from "other"');
  });

  it("cuts very long bodies", () => {
    const text = formatSessionMessage(
      "reply",
      { sessionId: "s1", name: "a", provider: "claude" },
      "x".repeat(SESSION_MESSAGE_MAX_LENGTH + 500),
    );
    expect(text).toContain("cut by ccpocket");
    expect(text.length).toBeLessThan(SESSION_MESSAGE_MAX_LENGTH + 500);
  });
});

describe("tool definitions", () => {
  it("keeps the names and parameters that Codex threads have stored", () => {
    expect(
      SESSION_TOOL_DEFINITIONS.map((tool) => [
        tool.name,
        Object.keys(tool.params),
      ]),
    ).toEqual([
      ["list_sessions", []],
      ["send_message", ["to", "message", "expect_reply"]],
      ["read_session", ["session"]],
      ["reply_later", []],
    ]);
    expect(sessionToolInputSchema(SESSION_TOOL_DEFINITIONS[1])).toMatchObject({
      type: "object",
      required: ["to", "message"],
      additionalProperties: false,
    });
  });
});

describe("SessionMessenger", () => {
  it("lists only the sessions of the same project", () => {
    const { messenger, add } = setup();
    add("a");
    add("b", { name: "Render", provider: "codex", status: "running" });
    add("c", { project: "/other" });
    const result = messenger.listSessions("a");
    expect(result.text).toContain('"Render" (id b; codex, working)');
    expect(result.text).not.toContain("id c");
    expect(messenger.listSessions("c").text).toMatch(/^No other agent session/);
  });

  it("delivers to an idle session and returns its reply", () => {
    const { messenger, add, finishTurn } = setup();
    const a = add("a");
    const b = add("b");
    a.free = false; // a is in the turn that sends

    const sent = messenger.send("a", "b", "Review the plan", true);
    expect(sent.isError).toBeUndefined();
    expect(sent.text).toContain('Delivered to "b"');
    expect(b.delivered).toHaveLength(1);
    expect(b.delivered[0]).toContain(
      '[ccpocket message from "a" (claude, session a)]\nReview the plan',
    );

    // b answers while a is still busy: the reply waits.
    finishTurn("b");
    expect(a.delivered).toHaveLength(0);
    expect(messenger.inbox("a")).toHaveLength(1);

    finishTurn("a");
    expect(a.delivered).toEqual([
      expect.stringContaining(
        '[ccpocket reply from "b" (claude, session b)]\nanswer from b',
      ),
    ]);
    // A reply asks for nothing back.
    finishTurn("a");
    expect(b.delivered).toHaveLength(1);
  });

  it("waits until a busy session is free", () => {
    const { messenger, add, finishTurn } = setup();
    add("a");
    const b = add("b", { free: false, status: "running" });
    const sent = messenger.send("a", "b", "hello", true);
    expect(sent.text).toContain('Queued for "b" (working)');
    expect(b.delivered).toHaveLength(0);
    finishTurn("b");
    expect(b.delivered).toHaveLength(1);
  });

  it("gives each message that wants a reply a turn of its own", () => {
    const { messenger, add, finishTurn } = setup();
    const a = add("a", { free: false });
    const b = add("b", { free: false });
    const c = add("c", { free: false });
    messenger.send("a", "c", "from a", true);
    messenger.send("b", "c", "from b", true);

    c.reply = { kind: "text", text: "to a" };
    finishTurn("c");
    expect(c.delivered).toHaveLength(1);
    expect(c.delivered[0]).toContain("from a");
    expect(c.delivered[0]).not.toContain("from b");

    finishTurn("c");
    expect(c.delivered).toHaveLength(2);
    expect(c.delivered[1]).toContain("from b");

    c.reply = { kind: "text", text: "to b" };
    finishTurn("c");
    finishTurn("a");
    finishTurn("b");
    expect(a.delivered[0]).toContain("to a");
    expect(b.delivered[0]).toContain("to b");
  });

  it("reads notices and replies together", () => {
    const { messenger, add, finishTurn } = setup();
    add("a", { free: false });
    add("b", { free: false });
    const c = add("c", { free: false });
    messenger.send("a", "c", "note one", false);
    messenger.send("b", "c", "note two", false);
    finishTurn("c");
    expect(c.delivered).toHaveLength(1);
    expect(c.delivered[0]).toContain("note one");
    expect(c.delivered[0]).toContain("note two");
    expect(c.delivered[0]).toContain("No reply is expected");
    // Nothing goes back for a notice.
    finishTurn("c");
    expect(messenger.inbox("a")).toHaveLength(0);
  });

  it("has no address for every session at once", () => {
    const { messenger, add } = setup();
    add("a", { free: false });
    const b = add("b");
    const sent = messenger.send("a", "all", "GPU is ready", true);
    expect(sent.isError).toBe(true);
    expect(sent.text).toContain('No session "all"');
    expect(b.delivered).toHaveLength(0);
  });

  it("resolves a name, and reports unknown and ambiguous ones", () => {
    const { messenger, add } = setup();
    add("a", { free: false });
    const b = add("b1", { name: "Render" });
    add("b2", { name: "Ideas" });
    const b3 = add("b3", { name: "ideas" });

    expect(messenger.send("a", "@render", "x", false).isError).toBeUndefined();
    expect(b.delivered).toHaveLength(1);

    const unknown = messenger.send("a", "nobody", "x", false);
    expect(unknown.isError).toBe(true);
    expect(unknown.text).toContain('No session "nobody"');
    expect(unknown.text).toContain("id b1");

    const ambiguous = messenger.send("a", "Ideas", "x", false);
    expect(ambiguous.isError).toBe(true);
    expect(ambiguous.text).toContain("Several sessions are named");
    expect(ambiguous.text).toContain("id b2");
    expect(ambiguous.text).toContain("id b3");

    // The id in brackets, as the app writes it for same-named sessions.
    expect(messenger.send("a", "@ideas (b3)", "x", false).isError).toBeUndefined();
    expect(b3.delivered).toHaveLength(1);

    expect(messenger.send("a", "a", "x", false).isError).toBe(true);
    expect(messenger.send("a", "b1", "  ", false).isError).toBe(true);
  });

  it("stops starting turns at the limit until the user writes", () => {
    const { messenger, add, finishTurn } = setup({ maxAgentTurns: 2 });
    add("a", { free: false });
    const b = add("b");
    messenger.send("a", "b", "one", false);
    finishTurn("b");
    messenger.send("a", "b", "two", false);
    finishTurn("b");
    expect(b.delivered).toHaveLength(2);

    const held = messenger.send("a", "b", "three", false);
    expect(held.text).toContain('Held for "b"');
    expect(b.delivered).toHaveLength(2);
    expect(messenger.inbox("b")).toHaveLength(1);

    messenger.onUserInput("b");
    finishTurn("b");
    expect(b.delivered).toHaveLength(3);
  });

  it("reports a turn that produced no reply", () => {
    const { messenger, add, finishTurn } = setup();
    const a = add("a");
    const b = add("b");
    a.free = false;
    messenger.send("a", "b", "do it", true);
    b.reply = { kind: "interrupted" };
    finishTurn("b");
    finishTurn("a");
    expect(a.delivered[0]).toContain('[ccpocket failure from "b"');
    expect(a.delivered[0]).toContain("its turn was interrupted");
  });

  it("reports a turn the user stopped, whatever it had written", () => {
    const { messenger, add, finishTurn } = setup();
    const a = add("a", { free: false });
    const b = add("b");
    messenger.send("a", "b", "do it", true);
    b.reply = { kind: "text", text: "half an answ" };
    messenger.onInterrupted("b");
    finishTurn("b");
    finishTurn("a");
    expect(a.delivered[0]).toContain("its turn was interrupted");
    expect(a.delivered[0]).not.toContain("half an answ");

    // The mark belongs to that turn only.
    a.free = false;
    messenger.send("a", "b", "again", true);
    b.reply = { kind: "text", text: "whole answer" };
    finishTurn("b");
    finishTurn("a");
    expect(a.delivered[1]).toContain("whole answer");
  });

  it("tells the senders when a session stops", () => {
    const { messenger, sessions, add, finishTurn } = setup();
    const a = add("a", { free: false });
    const c = add("c", { free: false });
    const b = add("b");
    messenger.send("a", "b", "working on it?", true); // delivered, active
    messenger.send("c", "b", "and me?", true); // waiting
    sessions.delete("b");
    messenger.onSessionGone({
      sessionId: "b",
      name: "b",
      provider: "claude",
    });
    finishTurn("a");
    finishTurn("c");
    expect(a.delivered[0]).toContain("the session stopped");
    expect(c.delivered[0]).toContain("the session stopped");
    expect(b.delivered).toHaveLength(1);
  });

  it("takes one message per pair until it is answered", () => {
    const { messenger, add, finishTurn } = setup();
    const a = add("a", { free: false });
    add("c", { free: false });
    const b = add("b");
    expect(messenger.send("a", "b", "first", true).isError).toBeUndefined();

    // While b works on it, and while a later one would only wait.
    const again = messenger.send("a", "b", "second", true);
    expect(again.isError).toBe(true);
    expect(again.text).toContain("has not answered your earlier message");
    expect(messenger.inbox("b")).toHaveLength(0);
    // A notice needs no answer, and another sender is another pair.
    expect(messenger.send("a", "b", "fyi", false).isError).toBeUndefined();
    expect(messenger.send("c", "b", "from c", true).isError).toBeUndefined();

    finishTurn("b"); // answers a; the notice is read next
    finishTurn("b"); // then c's message
    expect(b.delivered).toHaveLength(3);
    a.free = true;
    expect(messenger.send("a", "b", "third", true).isError).toBeUndefined();
  });

  it("shows what waits and why", () => {
    const { messenger, add, finishTurn } = setup({ maxAgentTurns: 1 });
    add("a", { free: false });
    const b = add("b", { free: false });
    expect(messenger.inboxState("b")).toBeUndefined();

    messenger.send("a", "b", "Draw the title card", true);
    expect(messenger.inboxState("b")).toMatchObject({
      heldByLimit: false,
      items: [
        {
          kind: "message",
          from: { sessionId: "a", name: "a", provider: "claude" },
          preview: "Draw the title card",
        },
      ],
    });

    finishTurn("b");
    expect(b.delivered).toHaveLength(1);
    expect(messenger.inboxState("b")).toBeUndefined();
    messenger.send("a", "b", "one more thing", false);
    expect(messenger.inboxState("b")).toMatchObject({ heldByLimit: true });
  });

  it("refuses more messages than the inbox holds", () => {
    const { messenger, add } = setup({ maxInbox: 1 });
    add("a", { free: false });
    add("b", { free: false });
    expect(messenger.send("a", "b", "one", false).isError).toBeUndefined();
    const full = messenger.send("a", "b", "two", false);
    expect(full.isError).toBe(true);
    expect(full.text).toContain("Not sent");
  });

  it("lets the user discard waiting messages", () => {
    const { messenger, add, finishTurn } = setup();
    const a = add("a", { free: false });
    add("b", { free: false });
    messenger.send("a", "b", "please", true);
    expect(messenger.discard("b")).toBe(1);
    expect(messenger.inbox("b")).toHaveLength(0);
    finishTurn("a");
    expect(a.delivered[0]).toContain("discarded your message");
  });

  it("reads the latest messages of a peer without starting a turn there", () => {
    const { messenger, add } = setup();
    add("a");
    const b = add("b", {
      name: "Render",
      provider: "codex",
      status: "running",
      free: false,
      transcript: [
        { role: "user", text: "Render scene 3" },
        {
          role: "session",
          text: formatSessionMessage(
            "message",
            { sessionId: "c", name: "Ideas", provider: "claude" },
            "Is scene 3 ready?",
          ),
        },
        { role: "assistant", text: "Scene 3 is at frame 120 of 400." },
      ],
    });
    const read = messenger.callTool("a", "read_session", { session: "@Render" });
    expect(read.isError).toBeUndefined();
    expect(read.text).toContain(
      'The latest 3 message(s) of "Render" (id b; codex, working), oldest first.',
    );
    expect(read.text).toContain("[its user]\nRender scene 3");
    // Who wrote it stays; the instruction to its receiver does not.
    expect(read.text).toContain(
      '[another session]\n[ccpocket message from "Ideas" (claude, session c)]\nIs scene 3 ready?\n\n',
    );
    expect(read.text).not.toContain("goes back to it as the reply");
    expect(read.text).toMatch(/\[the agent\]\nScene 3 is at frame 120 of 400\.$/);
    expect(b.delivered).toHaveLength(0);
    expect(messenger.inbox("b")).toHaveLength(0);
  });

  it("cuts what it reads to the newest messages that fit", () => {
    const { messenger, add } = setup();
    add("a");
    add("b", {
      transcript: [
        { role: "assistant", text: "oldest" },
        ...Array.from({ length: 6 }, (_, i) => ({
          role: "assistant" as const,
          text: `${i}`.repeat(READ_SESSION_ENTRY_MAX_LENGTH + 50),
        })),
        { role: "assistant", text: "newest" },
      ],
    });
    const text = messenger.readSession("a", "b").text;
    expect(text.length).toBeLessThan(READ_SESSION_MAX_LENGTH + 400);
    // A long message keeps its end.
    expect(text).toContain(`… (cut)\n${"5".repeat(40)}`);
    expect(text).toMatch(/newest$/);
    expect(text).not.toContain("oldest\n");
  });

  it("reads only sessions of the same project", () => {
    const { messenger, add } = setup();
    add("a");
    add("b");
    add("far", { project: "/elsewhere", transcript: [{ role: "user", text: "secret" }] });
    const other = messenger.readSession("a", "far");
    expect(other.isError).toBe(true);
    expect(other.text).not.toContain("secret");
    expect(messenger.readSession("a", "").text).toContain('as "session"');
    expect(messenger.readSession("a", "b").text).toContain("has no messages yet");
    expect(messenger.readSession("gone", "b").isError).toBe(true);
  });

  it("postpones a reply until the session sends it", () => {
    const { messenger, add, finishTurn } = setup();
    const a = add("a", { name: "Planner" });
    const b = add("b", { name: "Render" });
    messenger.send("a", "b", "Tell me when the render is done", true);
    expect(b.delivered).toHaveLength(1);

    const later = messenger.callTool("b", "reply_later", {});
    expect(later.isError).toBeUndefined();
    expect(later.text).toContain('Your reply to "Planner" is postponed');
    expect(later.text).toContain('"a" as "to"');
    // Asked again, it is told where it stands instead of an error.
    expect(messenger.replyLater("b").text).toContain("already postponed");

    // The turn's final text is not sent back, and no turn starts for it.
    finishTurn("b");
    expect(a.delivered).toHaveLength(0);
    expect(messenger.inbox("a")).toHaveLength(0);
    expect(messenger.listSessions("a").text).toContain(
      "postponed its reply to you",
    );
    expect(messenger.listSessions("b").text).toContain(
      "waits for the reply you postponed",
    );

    // Its next message to the sender is the reply, whatever it asks for.
    const sent = messenger.send("b", "a", "Rendered to out/scene.mp4", true);
    expect(sent.text).toBe(
      'Delivered to "Planner" as the reply you postponed; it is reading it now.',
    );
    expect(a.delivered[0]).toMatch(/^\[ccpocket reply from "Render" /);
    expect(a.delivered[0]).toContain("Rendered to out/scene.mp4");
    expect(messenger.listSessions("a").text).not.toContain("postponed");

    // The debt is paid: the next one is an ordinary message again.
    finishTurn("a");
    finishTurn("b");
    messenger.send("b", "a", "And a question", true);
    expect(a.delivered[1]).toMatch(/^\[ccpocket message from /);
  });

  it("lets the sender write again while a reply is postponed", () => {
    const { messenger, add, finishTurn } = setup();
    const a = add("a");
    const b = add("b");
    messenger.send("a", "b", "first", true);
    messenger.replyLater("b");
    finishTurn("b");
    expect(messenger.send("a", "b", "second", true).isError).toBeUndefined();
    expect(b.delivered).toHaveLength(2);
    messenger.replyLater("b");
    finishTurn("b");
    // One reply answers both.
    messenger.send("b", "a", "both done", false);
    expect(a.delivered).toHaveLength(1);
    expect(a.delivered[0]).toMatch(/^\[ccpocket reply from /);
    expect(messenger.listSessions("a").text).not.toContain("postponed");
  });

  it("refuses to postpone when the turn owes no reply", () => {
    const { messenger, add } = setup();
    add("a");
    const b = add("b");
    expect(messenger.replyLater("b").isError).toBe(true);
    messenger.send("a", "b", "fyi", false);
    expect(b.delivered).toHaveLength(1);
    expect(messenger.replyLater("b").isError).toBe(true);
    expect(messenger.replyLater("gone").isError).toBe(true);
  });

  it("tells the sender when a session stops with a postponed reply", () => {
    const { messenger, sessions, add, finishTurn } = setup();
    const a = add("a");
    const b = add("b");
    messenger.send("a", "b", "please", true);
    messenger.replyLater("b");
    finishTurn("b");
    sessions.delete("b");
    messenger.onSessionGone({ sessionId: "b", name: "b", provider: b.provider });
    expect(a.delivered).toHaveLength(1);
    expect(a.delivered[0]).toMatch(/^\[ccpocket failure from /);
    expect(a.delivered[0]).toContain("stopped before it answered");
  });

  it("reports a stopped session once to a sender with several open messages", () => {
    const { messenger, sessions, add, finishTurn } = setup();
    const a = add("a");
    const b = add("b");
    messenger.send("a", "b", "first", true);
    messenger.replyLater("b");
    finishTurn("b");
    messenger.send("a", "b", "second", true);
    sessions.delete("b");
    messenger.onSessionGone({ sessionId: "b", name: "b", provider: b.provider });
    expect(a.delivered).toHaveLength(1);
    expect(a.delivered[0].match(/ccpocket failure from/g)).toHaveLength(1);
  });

  it("drops a postponed reply when its sender stops", () => {
    const { messenger, sessions, add, finishTurn } = setup();
    const a = add("a");
    add("b");
    add("c");
    messenger.send("a", "b", "please", true);
    messenger.replyLater("b");
    finishTurn("b");
    sessions.delete("a");
    messenger.onSessionGone({ sessionId: "a", name: "a", provider: a.provider });
    expect(messenger.listSessions("b").text).not.toContain("postponed");
    expect(messenger.replyLater("b").isError).toBe(true);
  });

  it("puts a notice into the running turn of a busy session", () => {
    const { messenger, add } = setup();
    add("a", { name: "Planner" });
    const b = add("b", { name: "Render", free: false, status: "running", steerable: true });
    const sent = messenger.send("a", "b", "Scene 2 changed", false);
    expect(sent.text).toBe(
      'Delivered to "Render", which is working: it reads it without waiting for its turn to end.',
    );
    expect(b.steered).toHaveLength(1);
    expect(b.steered[0]).toMatch(/^\[ccpocket notice from "Planner" /);
    expect(b.steered[0]).toContain("No reply is expected");
    expect(messenger.inbox("b")).toHaveLength(0);
    expect(b.delivered).toHaveLength(0);
  });

  it("never steers a message that wants a reply", () => {
    const { messenger, add, finishTurn } = setup();
    add("a");
    const b = add("b", { free: false, status: "running", steerable: true });
    expect(messenger.send("a", "b", "a question", true).text).toContain(
      "Queued for",
    );
    expect(b.steered).toHaveLength(0);
    expect(messenger.inbox("b")).toHaveLength(1);
    finishTurn("b");
    expect(b.delivered).toHaveLength(1);
  });

  it("queues a notice the session cannot take into its turn", () => {
    const { messenger, add } = setup();
    add("a");
    const b = add("b", { free: false, status: "waiting_approval" });
    expect(messenger.send("a", "b", "fyi", false).text).toContain("Queued for");
    expect(b.steered).toHaveLength(0);
    expect(messenger.inbox("b")).toHaveLength(1);
  });

  it("does not steer a notice past what its sender still has waiting", () => {
    const { messenger, add, finishTurn } = setup();
    add("a");
    const b = add("b", { free: false, status: "waiting_approval" });
    messenger.send("a", "b", "first", false);
    // The session works again; the earlier notice still waits for its turn.
    b.status = "running";
    b.steerable = true;
    expect(messenger.send("a", "b", "second", false).text).toContain("Queued for");
    expect(b.steered).toHaveLength(0);
    b.steerable = false;
    finishTurn("b");
    expect(b.delivered[0].indexOf("first")).toBeLessThan(
      b.delivered[0].indexOf("second"),
    );
  });

  it("counts steered notices towards the limit of agent-started turns", () => {
    const { messenger, add } = setup({ maxAgentTurns: 2 });
    add("a");
    const b = add("b", { free: false, status: "running", steerable: true });
    messenger.send("a", "b", "one", false);
    messenger.send("a", "b", "two", false);
    const third = messenger.send("a", "b", "three", false);
    expect(b.steered).toHaveLength(2);
    expect(third.text).toContain("Held for");
    expect(messenger.inboxState("b")?.heldByLimit).toBe(true);
    // The user writes: the count starts again. The held notice still goes
    // first, so the next one waits behind it; another sender's is steered.
    messenger.onUserInput("b");
    messenger.send("a", "b", "four", false);
    expect(b.steered).toHaveLength(2);
    expect(messenger.inbox("b")).toHaveLength(2);
    add("c");
    messenger.send("c", "b", "from c", false);
    expect(b.steered).toHaveLength(3);
  });

  it("delivers a refused steer as a turn of its own", () => {
    const { messenger, add, finishTurn } = setup({ maxAgentTurns: 1 });
    add("a");
    const b = add("b", { free: false, status: "running", steerable: true });
    messenger.send("a", "b", "late", false);
    expect(b.steered).toHaveLength(1);
    // The agent's turn had just ended: it refuses, and the notice waits.
    b.steerable = false;
    b.rejectSteer!();
    expect(messenger.inbox("b")).toHaveLength(1);
    expect(messenger.inboxState("b")?.heldByLimit).toBe(false);
    finishTurn("b");
    expect(b.delivered).toHaveLength(1);
    expect(b.delivered[0]).toContain("late");
  });

  it("answers tool calls by name", () => {
    const { messenger, add } = setup();
    add("a");
    const b = add("b");
    const tools = messenger.toolsFor("a");
    expect(tools.definitions).toBe(SESSION_TOOL_DEFINITIONS);
    expect(messenger.callTool("a", "list_sessions", {}).text).toContain("id b");
    messenger.callTool("a", "send_message", { to: "b", message: "hi" });
    expect(b.delivered[0]).toContain("goes back to it as the reply");
    expect(messenger.callTool("a", "nope", {}).isError).toBe(true);
    expect(messenger.callTool("gone", "list_sessions", {}).isError).toBe(true);
  });
});
