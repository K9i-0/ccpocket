---
title: Troubleshooting & FAQ
description: Resolve connection issues, Claude OAuth expiry, Node.js version errors, and Bridge updates.
---

Solutions for the most common setup and connection issues.

## Phone cannot reach Bridge Server

1. **Confirm same Wi-Fi**: For LAN pairing, both devices must be on the same network (guest Wi-Fi often blocks device-to-device traffic).
2. **Check macOS firewall & Local Network permission**: Verify CC Pocket is allowed under **System Settings > Privacy & Security > Local Network**.
3. **Port 8765 already in use**: Stop any existing CLI Bridge process, or change the port from the menu in **Bridge on this Mac**.
4. **Connecting away from home**: Local IPs (`192.168.x.x`) are unreachable outside your Wi-Fi. Set up [Tailscale](/docs/remote-access/) and connect with your `100.x.x.x` Tailscale address.

## Node.js missing or version too old

Bridge Server requires **Node.js 22.19.0+**.

- **GUI installer (no Homebrew needed)**: Download the macOS `.pkg` installer from [nodejs.org](https://nodejs.org/). The Mac app also includes a direct button for this when Node.js is missing.
- **Homebrew**:

```bash
brew install node
```

After installing, the Mac app retries automatically (or click **Retry**).

## Claude authentication error (subscription mode)

When using `BRIDGE_ALLOW_CLAUDE_OAUTH=1`, errors usually mean your Claude Code login expired or was revoked.

### If you are at your host machine
Re-authenticate in a terminal and restart Bridge:

```bash
claude auth login
```

(Or launch `claude` and run `/login`.)

### If you are away from your host machine
Connect via SSH from your phone (e.g., Termius, Blink, or Moshi), run `claude` → `/login`, open the printed URL in your phone's browser to sign in, and CC Pocket will pick up the refreshed credentials on the next request.

## Updating Bridge Server

- **Mac app managed Bridge**: Open **Bridge on this Mac** and click **Restart**—it automatically fetches and launches the latest `@ccpocket/bridge@1`.
- **CLI managed Bridge**: Stop the running process (`Ctrl+C`) and run `npx @ccpocket/bridge@latest` again.

## Inspecting logs & diagnostics

- **Mac app**: Open **Settings > Connection > Bridge on this Mac > View Logs**.
- **Log file**: `~/.ccpocket/logs/bridge.log`.
- **Diagnostics**: Run `npx @ccpocket/bridge@latest doctor` to inspect Node.js, installed agent CLIs, sleep settings, and port availability in one pass.
