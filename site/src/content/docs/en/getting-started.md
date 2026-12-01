---
title: Quick Start
description: Install the Mac app or Bridge CLI and connect your phone in two minutes.
---

CC Pocket is a **self-hosted, mobile-first ADE (Agentic Development Environment)** that runs as two parts: a lightweight **Bridge Server** on your computer (Mac, Linux, or Windows) and the **CC Pocket client app** on your phone, iPad, or desktop.

## Prerequisites

- **Node.js 22.19.0+** on the host machine
- At least one supported coding agent CLI:
  - [Codex CLI](https://github.com/openai/codex)
  - [Claude Code](https://docs.anthropic.com/en/docs/claude-code)
  - [Antigravity CLI (`agy`)](https://antigravity.google/product/antigravity-cli)

> You do not need all three agents. Enable only the ones you use in Settings at any time.

## Option A: Start with the Mac app (Recommended)

On Apple Silicon Macs (macOS 13+), the **CC Pocket macOS app** handles everything—starting the Bridge, running at login, checking installed tools, and showing the pairing QR code—with zero terminal commands.

1. Download the macOS app (`.dmg`) from the [Mac download page](/mac/), or install via Homebrew:

```bash
brew install --cask cc-pocket
```

2. Open the `.dmg`, drag **CC Pocket** into **Applications**, and launch it.
3. Open **Bridge on this Mac** and click **Start the Bridge**.
   - On first run, the app guides you through Login Item and Full Disk Access permissions (see [Security & macOS Permissions](/docs/security/)).
   - If Node.js is missing or outdated, you can install it via the official `.pkg` link or `brew install node` directly from the screen.
4. Once running, the **pairing QR code opens automatically**.
5. Install CC Pocket on iPhone or Android and scan the QR code.

### Pair with Universal Clipboard (iPhone + Mac)

Using the same Apple ID on Mac and iPhone? You can connect without even aiming the camera:

1. Click **Copy link** on the pairing card inside CC Pocket for Mac.
2. Open CC Pocket on your iPhone and tap **Connect from copied link**.

## Option B: Start with Bridge CLI (Linux, Windows, or Intel Mac)

On Linux, Windows, Intel Macs, or headless servers, start Bridge directly with one command:

```bash
npx @ccpocket/bridge@latest
```

Bridge prints a **pairing QR code** and connection URL in your terminal. Scan it from the mobile app to connect.

To keep Bridge running in the background across reboots (macOS `launchd` or Linux `systemd`):

```bash
npx @ccpocket/bridge@1 setup
```

## Next steps

- Tap **+** on the home screen to choose a project folder and coding agent, or resume any existing CLI/App session under Recent Sessions.
- Want to connect outside your home Wi-Fi? Read [Remote Access & Always-On](/docs/remote-access/).
