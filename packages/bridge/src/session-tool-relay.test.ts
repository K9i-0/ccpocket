import { spawn, type ChildProcessWithoutNullStreams } from "node:child_process";
import { createInterface } from "node:readline";
import { afterEach, describe, expect, it, vi } from "vitest";
import { SESSION_TOOL_DEFINITIONS } from "./session-messaging.js";
import { SessionToolRelay } from "./session-tool-relay.js";

const children: ChildProcessWithoutNullStreams[] = [];
const relays: SessionToolRelay[] = [];

afterEach(() => {
  for (const child of children.splice(0)) child.kill();
  for (const relay of relays.splice(0)) relay.close();
});

/** Start the relay script the way an agent CLI does and talk MCP to it. */
function startRelayScript(server: {
  command: string;
  args: string[];
  env: Array<{ name: string; value: string }>;
}) {
  const child = spawn(server.command, server.args, {
    env: {
      PATH: process.env.PATH,
      ...Object.fromEntries(server.env.map((item) => [item.name, item.value])),
    },
  });
  children.push(child);
  const waiting = new Map<number, (message: any) => void>();
  createInterface({ input: child.stdout }).on("line", (line) => {
    const message = JSON.parse(line);
    waiting.get(message.id)?.(message);
    waiting.delete(message.id);
  });
  let nextId = 1;
  return (method: string, params?: unknown): Promise<any> =>
    new Promise((resolve) => {
      const id = nextId++;
      waiting.set(id, resolve);
      child.stdin.write(`${JSON.stringify({ jsonrpc: "2.0", id, method, params })}\n`);
    });
}

async function setup() {
  const relay = new SessionToolRelay();
  relays.push(relay);
  await relay.start();
  const call = vi.fn(async (name: string, args: Record<string, unknown>) => ({
    text: `${name}:${JSON.stringify(args)}`,
  }));
  const registered = relay.register({
    definitions: SESSION_TOOL_DEFINITIONS,
    call,
  })!;
  return { relay, call, registered };
}

describe("SessionToolRelay", () => {
  it("registers nothing before it listens", () => {
    const relay = new SessionToolRelay();
    expect(
      relay.register({ definitions: SESSION_TOOL_DEFINITIONS, call: vi.fn() }),
    ).toBeUndefined();
  });

  it("serves the tools to the relay script over MCP", async () => {
    const { call, registered } = await setup();
    expect(registered.server.name).toBe("ccpocket");
    expect(registered.server.toolNames).toEqual([
      "list_sessions",
      "send_message",
      "read_session",
      "reply_later",
    ]);
    const request = startRelayScript(registered.server);

    const init = await request("initialize", { protocolVersion: "2025-06-18" });
    expect(init.result).toMatchObject({
      protocolVersion: "2025-06-18",
      capabilities: { tools: {} },
    });

    const listed = await request("tools/list");
    expect(listed.result.tools.map((tool: any) => tool.name)).toEqual([
      "list_sessions",
      "send_message",
      "read_session",
      "reply_later",
    ]);
    expect(listed.result.tools[1].inputSchema.required).toEqual([
      "to",
      "message",
    ]);

    const called = await request("tools/call", {
      name: "send_message",
      arguments: { to: "b", message: "hi" },
    });
    expect(call).toHaveBeenCalledWith("send_message", { to: "b", message: "hi" });
    expect(called.result).toEqual({
      content: [
        { type: "text", text: 'send_message:{"to":"b","message":"hi"}' },
      ],
    });

    const unknown = await request("server/discover");
    expect(unknown.error.code).toBe(-32601);
  });

  it("stops answering once the session's token is revoked", async () => {
    const { relay, call, registered } = await setup();
    const request = startRelayScript(registered.server);
    relay.revoke(registered.token);

    const called = await request("tools/call", { name: "list_sessions" });
    expect(called.result.isError).toBe(true);
    expect(called.result.content[0].text).toContain("not available");
    expect((await request("tools/list")).result.tools).toEqual([]);
    expect(call).not.toHaveBeenCalled();
  });

  it("refuses requests without a known token", async () => {
    const { registered } = await setup();
    const url = registered.server.env[0].value;
    const post = (headers: Record<string, string>) =>
      fetch(url, { method: "POST", headers, body: '{"op":"list"}' });
    expect((await post({})).status).toBe(401);
    expect((await post({ authorization: "Bearer nope" })).status).toBe(401);
    expect((await fetch(url)).status).toBe(405);
    expect(
      (await post({ authorization: `Bearer ${registered.token}` })).status,
    ).toBe(200);
  });
});
