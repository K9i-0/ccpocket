/**
 * Bridge Server doctor command.
 *
 * Checks the health of all dependencies and provides actionable guidance
 * when issues are found — similar to `flutter doctor`.
 */

import { execFile, execSync } from "node:child_process";
import {
  accessSync,
  constants as fsConstants,
  existsSync,
  readFileSync,
} from "node:fs";
import net from "node:net";
import { homedir } from "node:os";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import {
  isClaudeBedrockModeEnabled,
  isClaudeBedrockRegionConfigured,
  isClaudeVertexModeEnabled,
} from "./claude-provider.js";
import {
  BRIDGE_STABLE_SETUP_COMMAND,
  usesUnboundedBridgeLatest,
} from "./distribution.js";
import { activeBrandEnvName } from "./env.js";

// ---------------------------------------------------------------------------
// Types
// ---------------------------------------------------------------------------

export type CheckStatus = "pass" | "fail" | "warn" | "skip";

export interface CheckResult {
  name: string;
  status: CheckStatus;
  message: string;
  remediation?: string;
}

export type CheckCategory = "required" | "optional";

export interface CheckDefinition {
  name: string;
  category: CheckCategory;
  run: () => Promise<CheckResult>;
}

/** Sub-result for each CLI provider (Claude Code / Codex). */
export interface ProviderResult {
  name: string;
  installed: boolean;
  version?: string;
  authenticated: boolean;
  authMessage?: string;
  remediation?: string;
}

export interface DoctorReport {
  results: Array<CheckResult & { category: CheckCategory; providers?: ProviderResult[] }>;
  allRequiredPassed: boolean;
}

// ---------------------------------------------------------------------------
// Helper
// ---------------------------------------------------------------------------

function execQuiet(cmd: string): string {
  return execSync(cmd, { encoding: "utf-8", stdio: ["pipe", "pipe", "pipe"] }).trim();
}

// ---------------------------------------------------------------------------
// Individual checks
// ---------------------------------------------------------------------------

export async function checkNodeVersion(
  version: string = process.version, // e.g. "v22.19.0"
): Promise<CheckResult> {
  const [major, minor] = version
    .slice(1)
    .split(".")
    .map((part) => parseInt(part, 10));
  const supported = major > 22 || (major === 22 && minor >= 19);
  if (supported) {
    return { name: "Node.js", status: "pass", message: version };
  }
  return {
    name: "Node.js",
    status: "fail",
    message: `${version} (requires >=22.19.0)`,
    remediation: "Install Node.js >=22.19.0: https://nodejs.org/",
  };
}

export async function checkGit(): Promise<CheckResult> {
  try {
    const out = execQuiet("git --version"); // "git version 2.44.0"
    const version = out.replace("git version ", "");
    return { name: "Git", status: "pass", message: `v${version}` };
  } catch {
    return {
      name: "Git",
      status: "fail",
      message: "Not installed",
      remediation: "Install Git: https://git-scm.com/downloads",
    };
  }
}

/**
 * Check the Claude Code and Codex CLIs (at least one must be installed) and
 * report the optional Antigravity CLI when present.
 */
export async function checkCliProviders(): Promise<
  CheckResult & { providers: ProviderResult[] }
> {
  const providers: ProviderResult[] = [];

  // --- Claude Code CLI ---
  {
    let installed = false;
    let version: string | undefined;
    let authenticated = false;
    let authMessage: string | undefined;
    let remediation: string | undefined;

    try {
      const out = execQuiet("claude --version");
      installed = true;
      version = out.trim().split("\n")[0];
      if (isClaudeBedrockModeEnabled()) {
        // Validate the required local setting without calling AWS. Credential
        // validity remains Claude Code's responsibility at session startup.
        if (isClaudeBedrockRegionConfigured()) {
          authenticated = true;
          authMessage = "Amazon Bedrock configured; AWS credentials not verified";
        } else {
          authMessage = "Amazon Bedrock enabled; AWS_REGION is not configured";
          remediation = "Set AWS_REGION in the Bridge environment or Claude Code user settings";
        }
      } else if (isClaudeVertexModeEnabled()) {
        // Like Bedrock, report the configuration only: doctor does not call
        // Google Cloud, and Claude Code validates the project, region and
        // credentials at session startup.
        authenticated = true;
        authMessage = "Google Vertex AI configured; Google Cloud credentials not verified";
      } else if (process.env.ANTHROPIC_API_KEY || process.env.ANTHROPIC_AUTH_TOKEN) {
        authenticated = true;
        authMessage = "API credential configured";
      } else {
        try {
          const authOut = execQuiet("claude auth status");
          if (authOut.toLowerCase().includes("not logged in") || authOut.toLowerCase().includes("unauthenticated")) {
            authenticated = false;
            authMessage = "Not authenticated";
            remediation = "Run: claude auth login";
          } else if (process.env.BRIDGE_ALLOW_CLAUDE_OAUTH === "1") {
            authenticated = true;
            authMessage = "Subscription login explicitly enabled";
          } else {
            authenticated = false;
            authMessage = "Subscription login detected; explicit opt-in required";
            remediation = "Set BRIDGE_ALLOW_CLAUDE_OAUTH=1 and restart Bridge, or configure ANTHROPIC_API_KEY";
          }
        } catch {
          // auth command failed — treat as unauthenticated
          authenticated = false;
          authMessage = "Not authenticated";
          remediation = "Run: claude auth login";
        }
      }
    } catch {
      remediation = "Install Claude Code: https://docs.anthropic.com/en/docs/claude-code/getting-started";
    }

    providers.push({
      name: "Claude Code CLI",
      installed,
      version,
      authenticated,
      authMessage,
      remediation,
    });
  }

  // --- Codex CLI ---
  {
    let installed = false;
    let version: string | undefined;
    let authenticated = false;
    let authMessage: string | undefined;
    let remediation: string | undefined;

    try {
      const out = execQuiet("codex --version");
      installed = true;
      version = out.trim().split("\n")[0];
      // Codex authenticates via OPENAI_API_KEY env var or ~/.codex/auth.json
      if (process.env.OPENAI_API_KEY) {
        authenticated = true;
      } else {
        const authFile = join(homedir(), ".codex", "auth.json");
        if (existsSync(authFile)) {
          authenticated = true;
        } else {
          authenticated = false;
          authMessage = "Not authenticated";
          remediation = "Run: codex login";
        }
      }
    } catch {
      remediation =
        "Install Codex CLI: curl -fsSL https://chatgpt.com/codex/install.sh | sh";
    }

    providers.push({
      name: "Codex CLI",
      installed,
      version,
      authenticated,
      authMessage,
      remediation,
    });
  }

  // --- Antigravity CLI (optional: listed only when installed) ---
  try {
    const version = execQuiet("agy --version").split("\n")[0];
    const apiKeyEnv = activeBrandEnvName("ANTIGRAVITY_API_KEY");
    providers.push({
      name: "Antigravity CLI",
      installed: true,
      version,
      // Signing in is only checked when a session starts: asking the CLI
      // would mean starting it.
      authenticated: true,
      authMessage: apiKeyEnv
        ? `API key configured (${apiKeyEnv})`
        : "Uses the Google login from `agy`; checked when a session starts",
    });
  } catch {
    // Not installed: Antigravity sessions are simply not offered.
  }

  const installedCount = providers.filter((p) => p.installed).length;
  const total = providers.length;

  if (installedCount === 0) {
    return {
      name: "CLI providers",
      status: "fail",
      message: "No CLI providers installed",
      remediation: "Install at least one: https://docs.anthropic.com/en/docs/claude-code/getting-started  OR  https://github.com/openai/codex",
      providers,
    };
  }

  // At least one installed — check if any auth warnings
  const hasAuthWarn = providers.some((p) => p.installed && !p.authenticated);
  return {
    name: "CLI providers",
    status: hasAuthWarn ? "warn" : "pass",
    message: `${installedCount} of ${total} available`,
    providers,
  };
}

export async function checkDependencies(): Promise<CheckResult> {
  // In monorepo setups, node_modules may be hoisted to the workspace root.
  // Use import.meta.resolve() to check if packages are resolvable.
  const requiredPackages = [
    "ws",
    "@anthropic-ai/claude-agent-sdk",
  ];
  const missing: string[] = [];

  for (const pkg of requiredPackages) {
    try {
      import.meta.resolve(pkg);
    } catch {
      missing.push(pkg);
    }
  }

  if (missing.length > 0) {
    return {
      name: "npm dependencies",
      status: "fail",
      message: `Missing: ${missing.join(", ")}`,
      remediation: "Run: npm install",
    };
  }

  return { name: "npm dependencies", status: "pass", message: "All packages available" };
}

export async function checkPortAvailable(port: number): Promise<CheckResult> {
  if (port === 0) {
    return {
      name: "Port availability",
      status: "pass",
      message: "An available ephemeral port can be allocated",
    };
  }

  return new Promise((resolve) => {
    let resolved = false;
    const timeout = setTimeout(() => {
      try { server.close(); } catch { /* ignore */ }
      done({
        name: "Port availability",
        status: "warn",
        message: `Port ${port} check timed out`,
      });
    }, 3000);

    const done = (result: CheckResult) => {
      if (resolved) return;
      resolved = true;
      clearTimeout(timeout);
      resolve(result);
    };

    const server = net.createServer();
    server.once("error", (err: NodeJS.ErrnoException) => {
      if (err.code === "EADDRINUSE") {
        done({
          name: "Port availability",
          status: "warn",
          message: `Port ${port} is in use`,
          remediation: `Another Bridge may be running, or set BRIDGE_PORT to a different port`,
        });
      } else {
        done({
          name: "Port availability",
          status: "warn",
          message: `Port ${port} check failed: ${err.code}`,
        });
      }
    });
    server.listen(port, "127.0.0.1", () => {
      server.close(() => {
        done({
          name: "Port availability",
          status: "pass",
          message: `Port ${port} is available`,
        });
      });
    });
  });
}

/** Resolve the tailscale CLI binary path (may be inside macOS .app bundle). */
function tailscaleCmd(): string {
  // Try bare command first (Linux, Homebrew install, etc.)
  try {
    execQuiet("tailscale version");
    return "tailscale";
  } catch { /* not in PATH */ }

  // macOS: Tailscale.app bundles the CLI inside the app
  const macPath = "/Applications/Tailscale.app/Contents/MacOS/Tailscale";
  if (existsSync(macPath)) return macPath;

  throw new Error("tailscale not found");
}

export async function checkTailscale(): Promise<CheckResult> {
  let cmd: string;
  try {
    cmd = tailscaleCmd();
  } catch {
    return {
      name: "Tailscale",
      status: "skip",
      message: "Not installed (optional for remote access)",
      remediation: "Install: https://tailscale.com/download",
    };
  }

  try {
    const out = execQuiet(`${cmd} status`);
    // Extract the Tailscale IP (first IPv4 in output)
    const ipMatch = out.match(/(\d+\.\d+\.\d+\.\d+)/);
    const ip = ipMatch ? ipMatch[1] : "";
    return {
      name: "Tailscale",
      status: "pass",
      message: ip ? `Connected (${ip})` : "Connected",
    };
  } catch {
    return {
      name: "Tailscale",
      status: "warn",
      message: "Installed but not connected",
      remediation: "Run: tailscale up",
    };
  }
}

/**
 * GitHub CLI is only needed for the GitHub triage screen, so a missing or
 * unauthenticated `gh` never fails the doctor run.
 */
export async function checkGitHubCli(): Promise<CheckResult> {
  const name = "GitHub CLI";
  const env = {
    ...process.env,
    GH_PROMPT_DISABLED: "1",
    GH_NO_UPDATE_NOTIFIER: "1",
  };
  let version: string;
  try {
    const out = await execFileText("gh", ["--version"], env); // "gh version 2.60.0 (2024-10-23)"
    version = out.match(/gh version (\S+)/)?.[1] ?? "";
  } catch (err) {
    if ((err as NodeJS.ErrnoException).code === "ENOENT") {
      return {
        name,
        status: "skip",
        message: "Not installed (optional for GitHub triage)",
        remediation: "Install: https://cli.github.com/",
      };
    }
    const detail = (err instanceof Error ? err.message : String(err))
      .split("\n")[0]
      .trim();
    return {
      name,
      status: "warn",
      message: `Unable to run gh: ${detail}`,
      remediation: "Check the gh installation: https://cli.github.com/",
    };
  }

  try {
    await execFileText(
      "gh",
      ["auth", "status", "--hostname", "github.com"],
      env,
    );
    return {
      name,
      status: "pass",
      message: version ? `v${version} (authenticated)` : "Authenticated",
    };
  } catch {
    return {
      name,
      status: "warn",
      message: "Installed but not authenticated for github.com",
      remediation: "Run: gh auth login",
    };
  }
}

export async function checkFirebaseConnectivity(): Promise<CheckResult> {
  // Use a read-only endpoint to avoid creating anonymous accounts as a side effect
  const FIREBASE_API_KEY = "AIzaSyAptNnokWPqJIgv2Lr3I8ETN6bqZb5BGvc";
  const url = `https://identitytoolkit.googleapis.com/v1/accounts:lookup?key=${FIREBASE_API_KEY}`;

  try {
    const response = await fetch(url, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({}),
      signal: AbortSignal.timeout(5000),
    });
    // Any response (even 400) means the API is reachable
    if (response.status < 500) {
      return {
        name: "Firebase connectivity",
        status: "pass",
        message: "Firebase Auth API reachable",
      };
    }
    return {
      name: "Firebase connectivity",
      status: "warn",
      message: `Firebase Auth API returned ${response.status}`,
      remediation: "Push notifications may not work. Check network connectivity.",
    };
  } catch {
    return {
      name: "Firebase connectivity",
      status: "warn",
      message: "Unreachable",
      remediation:
        "Push notifications will be disabled. Check network connectivity.",
    };
  }
}

export async function checkDataDirectory(): Promise<CheckResult> {
  const dir = join(homedir(), ".ccpocket");
  if (!existsSync(dir)) {
    return {
      name: "Data directory",
      status: "pass",
      message: "~/.ccpocket/ will be created on first run",
    };
  }
  try {
    accessSync(dir, fsConstants.R_OK | fsConstants.W_OK);
    return {
      name: "Data directory",
      status: "pass",
      message: "~/.ccpocket/ exists",
    };
  } catch {
    return {
      name: "Data directory",
      status: "warn",
      message: "~/.ccpocket/ is not writable",
      remediation: "Fix permissions: chmod u+rw ~/.ccpocket",
    };
  }
}

export async function checkLaunchdService(): Promise<CheckResult> {
  if (process.platform !== "darwin") {
    return {
      name: "launchd service",
      status: "skip",
      message: "macOS only",
    };
  }
  const plistPath = join(
    homedir(),
    "Library",
    "LaunchAgents",
    "com.ccpocket.bridge.plist",
  );
  if (serviceFileUsesUnboundedLatest(plistPath)) {
    return {
      name: "launchd service",
      status: "warn",
      message: "Configured with unbounded @latest updates",
      remediation: `Pin to the current major: ${BRIDGE_STABLE_SETUP_COMMAND}`,
    };
  }
  try {
    const out = execSync("launchctl list", {
      encoding: "utf-8",
      stdio: ["pipe", "pipe", "pipe"],
    });
    if (out.includes("com.ccpocket.bridge")) {
      return {
        name: "launchd service",
        status: "pass",
        message: "Registered",
      };
    }
    return {
      name: "launchd service",
      status: "skip",
      message: "Not registered",
      remediation: `Register with: ${BRIDGE_STABLE_SETUP_COMMAND}`,
    };
  } catch {
    return {
      name: "launchd service",
      status: "skip",
      message: "Unable to check",
    };
  }
}

export async function checkSystemdService(): Promise<CheckResult> {
  if (process.platform !== "linux") {
    return {
      name: "systemd service",
      status: "skip",
      message: "Linux only",
    };
  }
  const servicePath = join(
    homedir(),
    ".config",
    "systemd",
    "user",
    "ccpocket-bridge.service",
  );
  if (serviceFileUsesUnboundedLatest(servicePath)) {
    return {
      name: "systemd service",
      status: "warn",
      message: "Configured with unbounded @latest updates",
      remediation: `Pin to the current major: ${BRIDGE_STABLE_SETUP_COMMAND}`,
    };
  }
  try {
    const out = execSync(
      "systemctl --user is-active ccpocket-bridge.service",
      {
        encoding: "utf-8",
        stdio: ["pipe", "pipe", "pipe"],
      },
    );
    if (out.trim() === "active") {
      return {
        name: "systemd service",
        status: "pass",
        message: "Active",
      };
    }
    return {
      name: "systemd service",
      status: "skip",
      message: `Status: ${out.trim()}`,
      remediation: `Register with: ${BRIDGE_STABLE_SETUP_COMMAND}`,
    };
  } catch {
    return {
      name: "systemd service",
      status: "skip",
      message: "Not registered",
      remediation: `Register with: ${BRIDGE_STABLE_SETUP_COMMAND}`,
    };
  }
}

function serviceFileUsesUnboundedLatest(path: string): boolean {
  try {
    return (
      existsSync(path) &&
      usesUnboundedBridgeLatest(readFileSync(path, "utf8"))
    );
  } catch {
    return false;
  }
}

// ---------------------------------------------------------------------------
// macOS permission checks
// ---------------------------------------------------------------------------

/**
 * Swift inline script to check Screen Recording permission.
 * CGWindowListCopyWindowInfo returns window names only when the process has
 * Screen Recording permission. Without it, kCGWindowName is always empty.
 * We check if *any* on-screen window has a non-empty name.
 */
const CHECK_SCREEN_RECORDING_SWIFT = `
import CoreGraphics

let windowList = CGWindowListCopyWindowInfo(
    [.optionOnScreenOnly, .excludeDesktopElements],
    kCGNullWindowID
) as? [[String: Any]] ?? []

var hasName = false
for w in windowList {
    guard let layer = w[kCGWindowLayer as String] as? Int, layer == 0 else { continue }
    if let name = w[kCGWindowName as String] as? String, !name.isEmpty {
        hasName = true
        break
    }
}
print(hasName ? "granted" : "denied")
`;

export async function checkScreenRecording(): Promise<CheckResult> {
  if (process.platform !== "darwin") {
    return { name: "Screen Recording", status: "skip", message: "macOS only" };
  }

  return new Promise<CheckResult>((resolve) => {
    execFile(
      "swift",
      ["-e", CHECK_SCREEN_RECORDING_SWIFT],
      { timeout: 15_000 },
      (err, stdout) => {
        if (err) {
          resolve({
            name: "Screen Recording",
            status: "warn",
            message: "Unable to check (swift not available)",
            remediation:
              "Install Xcode Command Line Tools: xcode-select --install",
          });
          return;
        }
        const result = stdout.trim();
        if (result === "granted") {
          resolve({
            name: "Screen Recording",
            status: "pass",
            message: "Permission granted",
          });
        } else {
          resolve({
            name: "Screen Recording",
            status: "warn",
            message: "Permission not granted (screenshots will fail)",
            remediation:
              "System Settings > Privacy & Security > Screen Recording > enable your terminal app",
          });
        }
      },
    );
  });
}

export interface PmsetSleepSettings {
  /** Idle sleep timer in minutes for the current power source (0 = never). */
  idleSleepMinutes: number | null;
  /** True when `pmset disablesleep 1` is active (prevents all sleep, including lid close). */
  sleepDisabled: boolean;
}

/**
 * Parse `pmset -g` output.
 *
 * The `sleep` line may carry a suffix such as
 * `sleep 0 (sleep prevented by coreaudiod)`; only the leading number matters.
 * `SleepDisabled` is only printed when it has been set.
 */
export function parsePmsetSleep(output: string): PmsetSleepSettings {
  let idleSleepMinutes: number | null = null;
  let sleepDisabled = false;
  for (const line of output.split("\n")) {
    const sleep = line.match(/^\s*sleep\s+(\d+)/);
    if (sleep) idleSleepMinutes = parseInt(sleep[1], 10);
    const disabled = line.match(/^\s*SleepDisabled\s+(\d+)/);
    if (disabled) sleepDisabled = disabled[1] !== "0";
  }
  return { idleSleepMinutes, sleepDisabled };
}

const LID_SLEEP_NOTE =
  "closing the lid still sleeps the Mac outside closed-display mode";

/** Pure evaluation of sleep settings, separated for testing. */
export function evaluateSleepSettings(
  settings: PmsetSleepSettings,
  hasLid: boolean,
): CheckResult {
  const name = "Sleep";
  if (settings.sleepDisabled) {
    return {
      name,
      status: "pass",
      message: "Sleep disabled system-wide (pmset disablesleep)",
    };
  }
  if (settings.idleSleepMinutes === null) {
    return { name, status: "skip", message: "Unable to read idle sleep setting" };
  }
  if (settings.idleSleepMinutes > 0) {
    const lidSuffix = hasLid ? `; ${LID_SLEEP_NOTE}` : "";
    return {
      name,
      status: "warn",
      message: `Mac sleeps after ${settings.idleSleepMinutes} idle min on the current power source and the Bridge goes offline${lidSuffix}`,
      remediation:
        "System Settings > Battery > Options > enable \"Prevent automatic sleeping on power adapter when the display is off\" (or run: caffeinate -s)",
    };
  }
  return {
    name,
    status: "pass",
    message: hasLid ? `Idle sleep off; ${LID_SLEEP_NOTE}` : "Idle sleep off",
  };
}

function execFileText(
  cmd: string,
  args: string[],
  env?: NodeJS.ProcessEnv,
): Promise<string> {
  return new Promise((resolve, reject) => {
    execFile(cmd, args, { timeout: 5_000, ...(env ? { env } : {}) }, (err, stdout) => {
      if (err) reject(err);
      else resolve(String(stdout));
    });
  });
}

/**
 * Warn when the Mac will sleep (idle timer or lid close) and take the
 * Bridge offline. Read-only; never requires sudo.
 */
export async function checkSleep(): Promise<CheckResult> {
  if (process.platform !== "darwin") {
    return { name: "Sleep", status: "skip", message: "macOS only" };
  }
  let pmset: string;
  try {
    pmset = await execFileText("pmset", ["-g"]);
  } catch {
    return { name: "Sleep", status: "skip", message: "Unable to run pmset" };
  }
  let hasLid = false;
  try {
    const ioreg = await execFileText("ioreg", [
      "-r",
      "-k",
      "AppleClamshellState",
      "-d",
      "1",
    ]);
    hasLid = ioreg.includes("AppleClamshellState");
  } catch {
    // Treat as no lid information.
  }
  return evaluateSleepSettings(parsePmsetSleep(pmset), hasLid);
}

/**
 * Check if Claude Code credentials are available.
 *
 * Checks ~/.claude/.credentials.json first, then falls back to
 * macOS Keychain ("Claude Code-credentials" service).
 */
export async function checkKeychainAccess(): Promise<CheckResult> {
  const credPath = join(homedir(), ".claude", ".credentials.json");
  if (existsSync(credPath)) {
    return {
      name: "Keychain access",
      status: "pass",
      message: "Claude Code credentials found (~/.claude/.credentials.json)",
    };
  }
  // Fallback: check macOS Keychain
  if (process.platform === "darwin") {
    try {
      const { execFileSync } = await import("node:child_process");
      execFileSync("security", ["find-generic-password", "-s", "Claude Code-credentials"], { stdio: "ignore" });
      return {
        name: "Keychain access",
        status: "pass",
        message: "Claude Code credentials found (macOS Keychain)",
      };
    } catch {
      // Not in Keychain either
    }
  }
  return {
    name: "Keychain access",
    status: "skip",
    message: "No Claude Code credentials stored",
    remediation: "Run: claude auth login (if using Claude Code)",
  };
}

// ---------------------------------------------------------------------------
// Runner
// ---------------------------------------------------------------------------

function getAllChecks(): CheckDefinition[] {
  const port = parseInt(process.env.BRIDGE_PORT ?? "8765", 10);

  return [
    // Required
    { name: "Node.js", category: "required", run: checkNodeVersion },
    { name: "Git", category: "required", run: checkGit },
    { name: "CLI providers", category: "required", run: checkCliProviders },
    { name: "npm dependencies", category: "required", run: checkDependencies },
    {
      name: "Port availability",
      category: "required",
      run: () => checkPortAvailable(port),
    },
    // Optional — macOS permissions
    {
      name: "Screen Recording",
      category: "optional",
      run: checkScreenRecording,
    },
    {
      name: "Keychain access",
      category: "optional",
      run: checkKeychainAccess,
    },
    // Optional — connectivity & services
    { name: "Tailscale", category: "optional", run: checkTailscale },
    { name: "GitHub CLI", category: "optional", run: checkGitHubCli },
    {
      name: "Firebase connectivity",
      category: "optional",
      run: checkFirebaseConnectivity,
    },
    { name: "Data directory", category: "optional", run: checkDataDirectory },
    // Platform-specific service checks
    ...(process.platform === "darwin"
      ? [
          { name: "launchd service", category: "optional" as CheckCategory, run: checkLaunchdService },
          { name: "Sleep", category: "optional" as CheckCategory, run: checkSleep },
        ]
      : []),
    ...(process.platform === "linux"
      ? [{ name: "systemd service", category: "optional" as CheckCategory, run: checkSystemdService }]
      : []),
  ];
}

export async function runDoctor(): Promise<DoctorReport> {
  const checks = getAllChecks();
  const results: DoctorReport["results"] = [];

  for (const check of checks) {
    const result = await check.run();
    results.push({ ...result, category: check.category });
  }

  const allRequiredPassed = results
    .filter((r) => r.category === "required")
    .every((r) => r.status === "pass" || r.status === "warn");

  return { results, allRequiredPassed };
}

// ---------------------------------------------------------------------------
// Output formatting
// ---------------------------------------------------------------------------

const SYMBOLS_TTY = {
  pass: "\x1b[32m✓\x1b[0m",
  fail: "\x1b[31m✗\x1b[0m",
  warn: "\x1b[33m!\x1b[0m",
  skip: "\x1b[90m-\x1b[0m",
} as const;

const SYMBOLS_PLAIN = {
  pass: "[OK]",
  fail: "[FAIL]",
  warn: "[WARN]",
  skip: "[SKIP]",
} as const;

function providerStatusIcon(
  p: ProviderResult,
  sym: typeof SYMBOLS_TTY | typeof SYMBOLS_PLAIN,
): string {
  if (!p.installed) return sym.skip;
  if (!p.authenticated) return sym.warn;
  return sym.pass;
}

function providerStatusMessage(p: ProviderResult): string {
  if (!p.installed) return "Not installed";
  const parts: string[] = [];
  if (p.version) parts.push(p.version);
  if (p.authenticated) {
    parts.push(p.authMessage ? `(${p.authMessage})` : "(authenticated)");
  } else if (p.authMessage) {
    parts.push(`(${p.authMessage})`);
  }
  return parts.join(" ") || "Installed";
}

export function printReport(report: DoctorReport): void {
  const isTTY = process.stdout.isTTY ?? false;
  const sym = isTTY ? SYMBOLS_TTY : SYMBOLS_PLAIN;
  const NAME_WIDTH = 22;

  console.log("");
  console.log("ccpocket-bridge doctor");
  console.log("======================");

  // Required checks
  const required = report.results.filter((r) => r.category === "required");
  if (required.length > 0) {
    console.log("");
    console.log("Required:");
    for (const r of required) {
      const icon = sym[r.status];
      const nameCol = r.name.padEnd(NAME_WIDTH);
      console.log(`  ${icon} ${nameCol} ${r.message}`);

      // Print provider sub-items for CLI providers check
      if (r.providers) {
        for (const p of r.providers) {
          const pIcon = providerStatusIcon(p, sym);
          const pName = p.name.padEnd(NAME_WIDTH);
          console.log(`      ${pIcon} ${pName} ${providerStatusMessage(p)}`);
          if (p.remediation) {
            console.log(`          → ${p.remediation}`);
          }
        }
      } else if (r.remediation && (r.status === "fail" || r.status === "warn")) {
        console.log(`      → ${r.remediation}`);
      }
    }
  }

  // Optional checks
  const optional = report.results.filter((r) => r.category === "optional");
  if (optional.length > 0) {
    console.log("");
    console.log("Optional:");
    for (const r of optional) {
      const icon = sym[r.status];
      const nameCol = r.name.padEnd(NAME_WIDTH);
      console.log(`  ${icon} ${nameCol} ${r.message}`);
      if (r.remediation && (r.status === "fail" || r.status === "warn" || r.status === "skip")) {
        console.log(`      → ${r.remediation}`);
      }
    }
  }

  // Summary
  console.log("");
  const failCount = report.results.filter((r) => r.status === "fail").length;
  const warnCount = report.results.filter((r) => r.status === "warn").length;

  if (report.allRequiredPassed) {
    const msg = "All required checks passed.";
    console.log(isTTY ? `\x1b[32m${msg}\x1b[0m` : msg);
  } else {
    const msg = `${failCount} required check(s) failed.`;
    console.log(isTTY ? `\x1b[31m${msg}\x1b[0m` : msg);
  }

  if (warnCount > 0) {
    console.log(`${warnCount} warning(s).`);
  }

  console.log("");
}
