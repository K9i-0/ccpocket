import { homedir } from "node:os";
import { setAntigravityApiKey } from "./antigravity-process.js";
import type { LiveBridgeSettingChange } from "./bridge-config.js";
import {
  parseAllowedDirectories,
  parseReadOnlyDirectories,
} from "./path-utils.js";

/** The parts of the WebSocket server that saved settings change. */
export interface LiveSettingsServer {
  allowedDirs: string[];
  readOnlyDirs: string[];
  fileDownloadAllowAllPaths: boolean;
  broadcastSessionList(): void;
  applySessionMessaging(desired: {
    enabled: boolean;
    antigravity: boolean;
  }): boolean;
}

/**
 * Change the running Bridge for one setting saved through `/admin/config`
 * (see applyLiveBridgeSettings). Returns false when the value has to wait for
 * a restart. Settings that are only an environment variable read on use need
 * nothing here: the caller updates the variable.
 */
export function applyLiveSetting(
  server: LiveSettingsServer | null,
  change: LiveBridgeSettingChange,
  platform: NodeJS.Platform = process.platform,
  home = homedir(),
): boolean {
  if (!server) return false;
  switch (change.key) {
    case "allowedDirs":
      server.allowedDirs = parseAllowedDirectories(change.envValue, platform, [
        home,
      ]);
      // Clients show the list and offer folders from it.
      server.broadcastSessionList();
      return true;
    case "readOnlyDirs":
      server.readOnlyDirs = parseReadOnlyDirectories(change.envValue, platform);
      return true;
    case "fileDownloadAllowAllPaths":
      server.fileDownloadAllowAllPaths = change.value === true;
      return true;
    case "antigravityApiKey":
      setAntigravityApiKey(
        typeof change.value === "string" ? change.value : undefined,
      );
      return true;
    case "sessionMessaging":
    case "sessionMessagingExcludeAntigravity":
      return server.applySessionMessaging({
        enabled: change.effective("sessionMessaging") === true,
        antigravity:
          change.effective("sessionMessagingExcludeAntigravity") !== true,
      });
    default:
      return true;
  }
}
