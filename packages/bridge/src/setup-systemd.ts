import { execSync } from "node:child_process";
import { existsSync, mkdirSync, writeFileSync, unlinkSync } from "node:fs";
import { homedir } from "node:os";
import { dirname, join } from "node:path";
import {
  defaultCodexSharedAppServerUrl,
  readCodexSharedAppServerUrl,
} from "./codex-app-server-config.js";
import { parseBridgePort } from "./bridge-port.js";
import { BRIDGE_STABLE_PACKAGE_SPEC } from "./distribution.js";
import { activeBrandEnvName, readBrandEnv } from "./env.js";

const SERVICE_NAME = "ccpocket-bridge";

function getServiceDir(): string {
  const dir = join(homedir(), ".config", "systemd", "user");
  if (!existsSync(dir)) mkdirSync(dir, { recursive: true });
  return dir;
}

function getServicePath(): string {
  return join(getServiceDir(), `${SERVICE_NAME}.service`);
}

export function uninstallSystemd(): void {
  const servicePath = getServicePath();
  console.log("==> Uninstalling Bridge Server service...");

  try {
    execSync(`systemctl --user stop "${SERVICE_NAME}"`, { stdio: "ignore" });
  } catch {
    /* ok */
  }
  try {
    execSync(`systemctl --user disable "${SERVICE_NAME}"`, { stdio: "ignore" });
  } catch {
    /* ok */
  }

  if (existsSync(servicePath)) {
    unlinkSync(servicePath);
  }

  try {
    execSync("systemctl --user daemon-reload", { stdio: "ignore" });
  } catch {
    /* ok */
  }

  console.log("    Service removed.");
}

interface SetupOptions {
  port?: string;
  host?: string;
  apiKey?: string;
  publicWsUrl?: string;
  insecureNoAuth?: boolean;
  codexAppServerMode?: string;
  codexSharedAppServerUrl?: string;
  /** @deprecated Use codexSharedAppServerUrl. */
  codexAppServerPort?: string;
  /** @deprecated Use codexSharedAppServerUrl. */
  codexAppServerUrl?: string;
}

function uniquePathEntries(entries: string[]): string[] {
  const seen = new Set<string>();
  return entries.filter((entry) => {
    if (!entry || seen.has(entry)) return false;
    seen.add(entry);
    return true;
  });
}

function buildServicePath(nodeBinDir: string): string {
  const home = homedir();
  const systemBins = ["/usr/local/bin", "/usr/bin", "/bin"];
  const nodeFallback = systemBins.includes(nodeBinDir) ? [] : [nodeBinDir];
  return uniquePathEntries([
    join(home, ".local", "bin"),
    join(home, "bin"),
    join(home, ".nvm", "versions", "node", "current", "bin"),
    join(home, ".volta", "bin"),
    join(home, ".mise", "shims"),
    join(home, ".asdf", "shims"),
    join(home, ".bun", "bin"),
    join(home, ".npm-global", "bin"),
    ...nodeFallback,
    ...systemBins,
  ]).join(":");
}

const START_BRIDGE_COMMAND =
  `if [ -s "$HOME/.nvm/nvm.sh" ]; then . "$HOME/.nvm/nvm.sh"; nvm use --silent default >/dev/null 2>&1 || nvm use --silent node >/dev/null 2>&1 || true; fi; export PATH="$HOME/.local/bin:$HOME/bin:$PATH"; exec npx --yes ${BRIDGE_STABLE_PACKAGE_SPEC}`;

export function setupSystemd(opts: SetupOptions): void {
  const port = parseBridgePort(opts.port ?? process.env.BRIDGE_PORT);
  const host = opts.host ?? process.env.BRIDGE_HOST ?? "0.0.0.0";
  const apiKey = opts.apiKey ?? process.env.BRIDGE_API_KEY ?? "";
  const allowedDirs = process.env.BRIDGE_ALLOWED_DIRS ?? "";
  const publicWsUrl =
    opts.publicWsUrl ?? process.env.BRIDGE_PUBLIC_WS_URL ?? "";
  const insecureNoAuth =
    opts.insecureNoAuth || process.env.BRIDGE_INSECURE_NO_AUTH === "1";
  const allowClaudeOAuth = process.env.BRIDGE_ALLOW_CLAUDE_OAUTH === "1";
  const codexAssistModel = process.env.BRIDGE_CODEX_ASSIST_MODEL?.trim() ?? "";
  const codexAssistReasoningEffort =
    process.env.BRIDGE_CODEX_ASSIST_REASONING_EFFORT?.trim() ?? "";
  const codexAppServerMode =
    opts.codexAppServerMode ?? process.env.BRIDGE_CODEX_APP_SERVER_MODE ?? "";
  const legacyCodexAppServerPort =
    opts.codexAppServerPort ?? process.env.BRIDGE_CODEX_APP_SERVER_PORT;
  const explicitCodexAppServerUrl =
    opts.codexSharedAppServerUrl ??
    opts.codexAppServerUrl ??
    readCodexSharedAppServerUrl();
  const codexAppServerUrl =
    explicitCodexAppServerUrl ??
    (codexAppServerMode === "managed"
      ? legacyCodexAppServerPort
        ? `ws://127.0.0.1:${legacyCodexAppServerPort}`
        : defaultCodexSharedAppServerUrl(String(port))
      : "");
  if (codexAppServerMode === "external" && !codexAppServerUrl) {
    throw new Error(
      "BRIDGE_CODEX_SHARED_APP_SERVER_URL is required when Codex app-server mode is external",
    );
  }
  const servicePath = getServicePath();

  // Resolve the npx binary path
  let npxPath: string;
  try {
    npxPath = execSync("command -v npx", { encoding: "utf-8" }).trim();
  } catch {
    console.error("ERROR: npx not found in PATH. Install Node.js first.");
    process.exit(1);
    return; // unreachable, but helps TypeScript and tests
  }
  console.log(`==> npx: ${npxPath}`);

  // Resolve the directory containing npx (and node)
  // This is needed because systemd doesn't load .bashrc, so tools like
  // nvm/mise/volta won't add node to PATH automatically.
  const nodeBinDir = dirname(npxPath);

  // Build environment lines
  let envLines = `Environment=PATH=${buildServicePath(nodeBinDir)}
Environment=BRIDGE_PORT=${port}
Environment=BRIDGE_HOST=${host}`;

  if (apiKey) {
    envLines += `\nEnvironment=BRIDGE_API_KEY=${apiKey}`;
  }
  if (allowedDirs) {
    envLines += `\nEnvironment=BRIDGE_ALLOWED_DIRS=${allowedDirs}`;
  }
  const readOnlyDirs = process.env.BRIDGE_READONLY_DIRS?.trim() ?? "";
  if (readOnlyDirs) {
    envLines += `\nEnvironment=BRIDGE_READONLY_DIRS=${readOnlyDirs}`;
  }
  if (process.env.BRIDGE_FILE_DOWNLOAD_ALLOW_ALL_PATHS === "1") {
    envLines += "\nEnvironment=BRIDGE_FILE_DOWNLOAD_ALLOW_ALL_PATHS=1";
  }
  if (publicWsUrl) {
    envLines += `\nEnvironment=BRIDGE_PUBLIC_WS_URL=${publicWsUrl}`;
  }
  if (insecureNoAuth) {
    envLines += "\nEnvironment=BRIDGE_INSECURE_NO_AUTH=1";
  }
  if (allowClaudeOAuth) {
    envLines += "\nEnvironment=BRIDGE_ALLOW_CLAUDE_OAUTH=1";
  }
  // Optional Gemini API key for Antigravity sessions; without it they use
  // the Google login from `agy`.
  const antigravityApiKeyEnv = activeBrandEnvName("ANTIGRAVITY_API_KEY");
  const antigravityApiKey = readBrandEnv("ANTIGRAVITY_API_KEY")?.trim() ?? "";
  if (antigravityApiKeyEnv && antigravityApiKey) {
    envLines += `\nEnvironment=${antigravityApiKeyEnv}=${antigravityApiKey}`;
  }
  if (codexAssistModel) {
    envLines += `\nEnvironment=BRIDGE_CODEX_ASSIST_MODEL=${codexAssistModel}`;
  }
  if (codexAssistReasoningEffort) {
    envLines += `\nEnvironment=BRIDGE_CODEX_ASSIST_REASONING_EFFORT=${codexAssistReasoningEffort}`;
  }
  if (codexAppServerMode) {
    envLines += `\nEnvironment=BRIDGE_CODEX_APP_SERVER_MODE=${codexAppServerMode}`;
  }
  if (codexAppServerMode && codexAppServerUrl) {
    envLines += `\nEnvironment=BRIDGE_CODEX_SHARED_APP_SERVER_URL=${codexAppServerUrl}`;
  }

  // Generate systemd user service unit
  // Run through bash so npx is resolved when the service starts. That lets the
  // service follow stable shims/current symlinks instead of pinning one NVM
  // version forever, while still falling back to the npx path found at setup.
  const unit = `[Unit]
Description=CC Pocket Bridge Server
After=network.target

[Service]
Type=simple
ExecStart=/bin/bash -lc '${START_BRIDGE_COMMAND}'
${envLines}
Restart=on-failure
RestartSec=5

[Install]
WantedBy=default.target
`;

  console.log(`==> Writing ${servicePath}`);
  writeFileSync(servicePath, unit);

  // Reload and enable
  console.log("==> Registering service...");
  execSync("systemctl --user daemon-reload");
  execSync(`systemctl --user enable "${SERVICE_NAME}"`);

  // Start the service
  try {
    execSync(`systemctl --user restart "${SERVICE_NAME}"`);
    console.log(`==> Bridge Server started on port ${port}`);
    if (!insecureNoAuth) {
      console.log(
        `==> To pair a device, run: npx --yes @ccpocket/bridge@1 qr${port === 8765 ? "" : ` --port ${port}`}`,
      );
    }
    if (codexAppServerMode && codexAppServerUrl) {
      console.log(
        `    Codex remote: codex resume --all --remote ${codexAppServerUrl}`,
      );
    }
  } catch {
    console.log(
      "==> Service registered (start may have failed — check logs with: journalctl --user -u ccpocket-bridge)",
    );
  }

  // Enable lingering so the user service persists after logout.
  // Without this, systemd user services stop when the last session ends
  // (e.g. SSH disconnect), which defeats the purpose of a background service.
  try {
    const lingerStatus = execSync("loginctl show-user $USER --property=Linger", {
      encoding: "utf-8",
    }).trim();
    if (lingerStatus !== "Linger=yes") {
      console.log("==> Enabling linger to keep service running after logout...");
      execSync("loginctl enable-linger $USER");
      console.log("    Linger enabled.");
    }
  } catch {
    console.log(
      "    Note: Could not enable linger. Run `loginctl enable-linger $USER` manually to keep the service running after logout.",
    );
  }

  console.log("    Done.");
}
