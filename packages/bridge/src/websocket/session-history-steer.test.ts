import { describe, expect, it } from "vitest";
import type { ServerMessage } from "../parser.js";
import type { HistoryEntry, SessionInfo } from "../session.js";
import { BridgeWebSocketServer } from "../websocket.js";
import { applyCodexCanonicalHistoryBaseline } from "./session-history.js";

const user = (text: string, ordinal: number): ServerMessage =>
  ({
    type: "user_input",
    text,
    userMessageUuid: `codex:user-turn:${ordinal}`,
  }) as ServerMessage;
const tool = (id: string): ServerMessage =>
  ({
    type: "assistant",
    message: {
      id,
      role: "assistant",
      model: "x",
      content: [{ type: "tool_use", id, name: "Bash", input: {} }],
    },
  }) as ServerMessage;
const result = (id: string): ServerMessage =>
  ({ type: "tool_result", toolUseId: id, toolName: "Bash", content: "ok" }) as ServerMessage;

describe("applyCodexCanonicalHistoryBaseline", () => {
  it("keeps one copy of input steered in while a tool call was running", () => {
    const server = {
      codexHistoryMessageIdentityKeys:
        BridgeWebSocketServer.prototype.codexHistoryMessageIdentityKeys,
    } as unknown as BridgeWebSocketServer;
    // Live order: the tool call started, then the steered input arrived.
    const live = [user("run it", 1), tool("t1"), user("a notice", 2), result("t1")];
    const session = {
      provider: "codex",
      history: [...live],
      historyEntries: live.map((message, index) => ({ seq: index + 1, message })),
      historyRevision: live.length,
    } as unknown as SessionInfo;
    // Codex lists the steered input ahead of the tool call.
    const canonical: HistoryEntry[] = [
      user("run it", 1),
      user("a notice", 2),
      tool("t1"),
      result("t1"),
    ].map((message, index) => ({ seq: index + 1, message }));

    applyCodexCanonicalHistoryBaseline(server, session, [], canonical);

    const texts = canonical.map((entry) =>
      entry.message.type === "user_input" ? entry.message.text : entry.message.type,
    );
    expect(texts).toEqual(["run it", "a notice", "assistant", "tool_result"]);
    expect(session.history).toHaveLength(0);
  });
});
