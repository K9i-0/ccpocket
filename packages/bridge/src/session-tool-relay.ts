import { randomBytes, timingSafeEqual } from "node:crypto";
import {
  createServer,
  type IncomingMessage,
  type Server,
  type ServerResponse,
} from "node:http";
import type { AddressInfo } from "node:net";
import { fileURLToPath } from "node:url";
import {
  SESSION_TOOL_SERVER_NAME,
  sessionToolInputSchema,
  type SessionToolHost,
} from "./session-messaging.js";

/**
 * Serves the session tools to agent CLIs that can only start an MCP server
 * as a child process (Antigravity). The child is `relay/session-tools-relay.mjs`;
 * it calls back here over loopback HTTP with the token of its session.
 *
 * The server is its own listener on 127.0.0.1 with a random port, apart from
 * the Bridge's public HTTP server. A token is issued per session and stops
 * working when the session ends.
 */
export interface SessionToolServerSpec {
  name: string;
  command: string;
  args: string[];
  env: Array<{ name: string; value: string }>;
  toolNames: string[];
}

const RELAY_SCRIPT = fileURLToPath(
  // The same relative path from `src/` (dev) and `dist/` (published).
  new URL("../relay/session-tools-relay.mjs", import.meta.url),
);
const MAX_BODY_BYTES = 256 * 1024;

export class SessionToolRelay {
  private server: Server | null = null;
  private port: number | null = null;
  private readonly hosts = new Map<string, SessionToolHost>();

  /** Start listening. Resolves once the port is known. */
  start(): Promise<void> {
    if (this.server) return Promise.resolve();
    const server = createServer((req, res) => {
      void this.handle(req, res);
    });
    this.server = server;
    return new Promise((resolve, reject) => {
      server.once("error", reject);
      server.listen(0, "127.0.0.1", () => {
        this.port = (server.address() as AddressInfo).port;
        server.off("error", reject);
        server.unref();
        resolve();
      });
    });
  }

  close(): void {
    this.server?.close();
    this.server = null;
    this.port = null;
    this.hosts.clear();
  }

  get isReady(): boolean {
    return this.port !== null;
  }

  /**
   * The MCP server entry for one session, or undefined while the listener is
   * not up. `token` identifies the session; pass it to `revoke` at the end.
   */
  register(
    host: SessionToolHost,
  ): { token: string; server: SessionToolServerSpec } | undefined {
    if (this.port === null) return undefined;
    const token = randomBytes(32).toString("hex");
    this.hosts.set(token, host);
    return {
      token,
      server: {
        name: SESSION_TOOL_SERVER_NAME,
        command: process.execPath,
        args: [RELAY_SCRIPT],
        env: [
          {
            name: "CCPOCKET_SESSION_TOOLS_URL",
            value: `http://127.0.0.1:${this.port}/`,
          },
          { name: "CCPOCKET_SESSION_TOOLS_TOKEN", value: token },
        ],
        toolNames: host.definitions.map((definition) => definition.name),
      },
    };
  }

  revoke(token: string | undefined): void {
    if (token) this.hosts.delete(token);
  }

  private hostFor(req: IncomingMessage): SessionToolHost | undefined {
    const header = req.headers.authorization ?? "";
    const presented = header.startsWith("Bearer ") ? header.slice(7) : "";
    if (!presented) return undefined;
    const given = Buffer.from(presented);
    for (const [token, host] of this.hosts) {
      const known = Buffer.from(token);
      if (known.length === given.length && timingSafeEqual(known, given)) {
        return host;
      }
    }
    return undefined;
  }

  private async handle(
    req: IncomingMessage,
    res: ServerResponse,
  ): Promise<void> {
    const reply = (status: number, body: unknown) => {
      res.writeHead(status, { "Content-Type": "application/json" });
      res.end(JSON.stringify(body));
    };
    // A browser page must not reach this even on loopback: it cannot set the
    // Authorization header cross-origin without a preflight, which is refused.
    if (req.method !== "POST") return reply(405, { error: "POST only" });
    const host = this.hostFor(req);
    if (!host) return reply(401, { error: "Unknown token" });

    let body: Record<string, unknown>;
    try {
      body = await readJson(req);
    } catch {
      return reply(400, { error: "Bad request" });
    }
    if (body.op === "list") {
      return reply(200, {
        tools: host.definitions.map((definition) => ({
          name: definition.name,
          description: definition.description,
          inputSchema: sessionToolInputSchema(definition),
          ...(definition.readOnly
            ? { annotations: { readOnlyHint: true } }
            : {}),
        })),
      });
    }
    if (body.op === "call" && typeof body.name === "string") {
      const args =
        body.arguments && typeof body.arguments === "object"
          ? (body.arguments as Record<string, unknown>)
          : {};
      try {
        return reply(200, await host.call(body.name, args));
      } catch (err) {
        return reply(200, {
          text: `The tool failed: ${err instanceof Error ? err.message : String(err)}`,
          isError: true,
        });
      }
    }
    return reply(400, { error: "Unknown operation" });
  }
}

async function readJson(req: IncomingMessage): Promise<Record<string, unknown>> {
  const chunks: Buffer[] = [];
  let size = 0;
  for await (const chunk of req) {
    size += (chunk as Buffer).length;
    if (size > MAX_BODY_BYTES) throw new Error("Body too large");
    chunks.push(chunk as Buffer);
  }
  const parsed: unknown = JSON.parse(Buffer.concat(chunks).toString("utf8"));
  if (!parsed || typeof parsed !== "object" || Array.isArray(parsed)) {
    throw new Error("Not an object");
  }
  return parsed as Record<string, unknown>;
}
