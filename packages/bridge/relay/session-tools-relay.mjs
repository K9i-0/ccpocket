#!/usr/bin/env node
// A stdio MCP server that an agent CLI starts (Antigravity: `mcpServers` of
// `session/new`). It owns no logic: every tool call goes to the Bridge that
// started the session, identified by a per-session token.
// See docs/session-messaging.md.
import { createInterface } from "node:readline";

const url =
  process.env.SOZORO_SESSION_TOOLS_URL ||
  process.env.CCPOCKET_SESSION_TOOLS_URL;
const token =
  process.env.SOZORO_SESSION_TOOLS_TOKEN ||
  process.env.CCPOCKET_SESSION_TOOLS_TOKEN;
const UNAVAILABLE =
  "Session messaging is not available: the ccpocket Bridge that started this session cannot be reached.";

async function bridge(body) {
  if (!url || !token) throw new Error(UNAVAILABLE);
  let response;
  try {
    response = await fetch(url, {
      method: "POST",
      headers: {
        authorization: `Bearer ${token}`,
        "content-type": "application/json",
      },
      body: JSON.stringify(body),
    });
  } catch {
    throw new Error(UNAVAILABLE);
  }
  if (!response.ok) throw new Error(UNAVAILABLE);
  return response.json();
}

const send = (message) => process.stdout.write(`${JSON.stringify(message)}\n`);

async function handle(message) {
  switch (message.method) {
    case "initialize":
      return {
        protocolVersion: message.params?.protocolVersion ?? "2025-06-18",
        capabilities: { tools: {} },
        serverInfo: { name: "ccpocket", version: "1.0.0" },
      };
    case "ping":
      return {};
    case "tools/list": {
      try {
        return { tools: (await bridge({ op: "list" })).tools ?? [] };
      } catch {
        return { tools: [] };
      }
    }
    case "tools/call": {
      try {
        const result = await bridge({
          op: "call",
          name: message.params?.name,
          arguments: message.params?.arguments ?? {},
        });
        return {
          content: [{ type: "text", text: String(result.text ?? "") }],
          ...(result.isError ? { isError: true } : {}),
        };
      } catch (err) {
        return {
          content: [{ type: "text", text: err.message }],
          isError: true,
        };
      }
    }
    default:
      throw Object.assign(new Error(`Method not found: ${message.method}`), {
        code: -32601,
      });
  }
}

createInterface({ input: process.stdin }).on("line", (line) => {
  let message;
  try {
    message = JSON.parse(line);
  } catch {
    return;
  }
  // Notifications need no answer.
  if (message?.id === undefined || typeof message.method !== "string") return;
  handle(message).then(
    (result) => send({ jsonrpc: "2.0", id: message.id, result }),
    (err) =>
      send({
        jsonrpc: "2.0",
        id: message.id,
        error: { code: err.code ?? -32603, message: err.message },
      }),
  );
});
