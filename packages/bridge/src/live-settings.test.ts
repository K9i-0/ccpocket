import { describe, expect, it, vi } from "vitest";
import {
  getAntigravityConfig,
  setAntigravityApiKey,
} from "./antigravity-process.js";
import {
  applyBridgeConfig,
  applyLiveBridgeSettings,
  type BridgeSettings,
} from "./bridge-config.js";
import { applyLiveSetting, type LiveSettingsServer } from "./live-settings.js";
import { BridgeWebSocketServer } from "./websocket.js";
import { isPathAllowed, isPathReadable } from "./websocket/file-access.js";

function fakeServer() {
  const server = {
    allowedDirs: ["/home/u"],
    readOnlyDirs: [] as string[],
    fileDownloadAllowAllPaths: false,
    platform: "darwin" as NodeJS.Platform,
    broadcastSessionList: vi.fn(),
    applySessionMessaging: vi.fn(() => true),
  };
  return server;
}

function save(server: LiveSettingsServer, saved: BridgeSettings) {
  const env: NodeJS.ProcessEnv = {};
  const applied = applyBridgeConfig({}, env, "/home/u");
  return applyLiveBridgeSettings(
    applied,
    saved,
    (change) => applyLiveSetting(server, change, "darwin", "/home/u"),
    env,
    "/home/u",
  );
}

describe("applyLiveSetting", () => {
  it("changes what the path checks allow, and tells the clients", () => {
    const server = fakeServer();
    const ws = server as unknown as BridgeWebSocketServer;
    expect(isPathAllowed(ws, "/home/u/project")).toBe(true);
    expect(isPathReadable(ws, "/tmp/notes.md")).toBe(false);

    const keys = save(server, {
      allowedDirs: ["/work/a"],
      readOnlyDirs: ["/tmp"],
      fileDownloadAllowAllPaths: true,
    });

    expect(keys).toEqual([
      "allowedDirs",
      "readOnlyDirs",
      "fileDownloadAllowAllPaths",
    ]);
    // Narrowing takes effect: the old root is refused right away.
    expect(isPathAllowed(ws, "/home/u/project")).toBe(false);
    expect(isPathAllowed(ws, "/work/a/project")).toBe(true);
    expect(isPathReadable(ws, "/tmp/notes.md")).toBe(true);
    expect(server.fileDownloadAllowAllPaths).toBe(true);
    expect(server.broadcastSessionList).toHaveBeenCalledTimes(1);

    // "*" lifts the restriction.
    save(server, { allowedDirs: ["*"] });
    expect(server.allowedDirs).toEqual([]);
    expect(isPathAllowed(ws, "/anywhere")).toBe(true);
  });

  it("replaces the Antigravity key new sessions use", () => {
    const before = getAntigravityConfig().apiKey;
    try {
      save(fakeServer(), { antigravityApiKey: "fixture-key" });
      expect(getAntigravityConfig().apiKey).toBe("fixture-key");
      setAntigravityApiKey(undefined);
      expect(getAntigravityConfig().apiKey).toBeUndefined();
    } finally {
      setAntigravityApiKey(before);
    }
  });

  it("asks for both session messaging settings together and can refuse", () => {
    const server = fakeServer();
    save(server, {
      sessionMessaging: true,
      sessionMessagingExcludeAntigravity: true,
    });
    expect(server.applySessionMessaging).toHaveBeenCalledWith({
      enabled: true,
      antigravity: false,
    });

    server.applySessionMessaging.mockReturnValue(false);
    expect(save(server, { sessionMessaging: true })).toEqual([]);
    expect(applyLiveSetting(null, {
      key: "allowedDirs",
      value: null,
      envValue: undefined,
      effective: () => null,
    })).toBe(false);
  });
});

describe("BridgeWebSocketServer.applySessionMessaging", () => {
  function server(state: { on: boolean; relay: boolean }) {
    const manager = {
      get sessionMessenger() {
        return state.on ? {} : null;
      },
      get relaysSessionToolsToAntigravity() {
        return state.relay;
      },
      enableSessionMessaging: vi.fn((options: { antigravity: boolean }) => {
        state.on = true;
        if (options.antigravity) state.relay = true;
      }),
      setSessionProjectRoots: vi.fn(),
      setSessionDeliveryBlocked: vi.fn(),
    };
    const self = Object.create(BridgeWebSocketServer.prototype) as {
      sessionManager: typeof manager;
      applySessionMessaging: BridgeWebSocketServer["applySessionMessaging"];
    };
    self.sessionManager = manager;
    return { self, manager };
  }

  it("turns messaging on, and adds Antigravity later", () => {
    const state = { on: false, relay: false };
    const { self, manager } = server(state);
    expect(self.applySessionMessaging({ enabled: false, antigravity: true })).toBe(true);
    expect(manager.enableSessionMessaging).not.toHaveBeenCalled();

    expect(self.applySessionMessaging({ enabled: true, antigravity: false })).toBe(true);
    expect(state).toEqual({ on: true, relay: false });
    expect(manager.setSessionProjectRoots).toHaveBeenCalledTimes(1);

    expect(self.applySessionMessaging({ enabled: true, antigravity: true })).toBe(true);
    expect(state.relay).toBe(true);
    // Wired once, when messaging first came on.
    expect(manager.setSessionProjectRoots).toHaveBeenCalledTimes(1);
  });

  it("refuses to take messaging or the Antigravity relay away", () => {
    const { self, manager } = server({ on: true, relay: true });
    expect(self.applySessionMessaging({ enabled: false, antigravity: true })).toBe(false);
    expect(self.applySessionMessaging({ enabled: true, antigravity: false })).toBe(false);
    expect(manager.enableSessionMessaging).not.toHaveBeenCalled();
  });
});
