# Sozoro

**The self-hosted, mobile-first ADE.**

> Sozoro was formerly called **CC Pocket**. The old npm package `@ccpocket/bridge` and `ccpocket://` links keep working.

An **Agentic Development Environment (ADE)** for driving the Codex, Claude, and Antigravity that run
on your own Mac or PC from your phone. It is designed for the phone from the start, not as a companion
to a desktop app: start tasks, approve actions, and review Git diffs without sitting down at a computer.
Your phone connects straight to your Mac or PC, and session traffic never passes through a Sozoro server.

[Explore Sozoro](https://sozoro.k9i.app/) · [Download for Mac](https://sozoro.k9i.app/mac) · Self-hosted · Free & open source

[日本語版 README](README.ja.md) | [简体中文版 README](README.zh-CN.md) | [한국어 README](README.ko.md) | [Türkçe README](README.tr.md)

<p align="center">
  <img src="docs/images/screenshots.png" alt="Sozoro screenshots" width="800">
</p>

## Install

1. Install at least one agent CLI on the machine that will run your sessions:
   [Codex](https://github.com/openai/codex), [Claude](https://docs.anthropic.com/en/docs/claude-code) or
   [Antigravity](https://antigravity.google/product/antigravity-cli).
2. Install [Node.js](https://nodejs.org/) 22.19.0 or newer on that same machine.
3. Start the Sozoro Bridge Server:
   - **On Apple Silicon Mac (recommended):** Download [Sozoro for Mac](https://sozoro.k9i.app/mac) and click **Start Bridge**—no terminal commands needed.
   - **On Linux, Windows, or CLI:**

```bash
npx sozoro-bridge@latest
```

4. Install Sozoro on your phone and scan the QR code shown by the Bridge Server.
5. Pick a project, choose Codex, Claude or Antigravity, and start coding from the app.

| Platform | Install |
|----------|---------|
| **iOS / iPadOS** | <a href="https://apps.apple.com/app/id6759188790"><img height="40" alt="Download on the App Store" src="docs/images/app-store-badge.svg" /></a> |
| **Android** | <a href="https://play.google.com/store/apps/details?id=com.k9i.ccpocket"><img height="40" alt="Get it on Google Play" src="docs/images/google-play-badge-en.svg" /></a> |
| **macOS** | Download directly from [sozoro.k9i.app/mac](https://sozoro.k9i.app/mac) (or install via Homebrew Cask: `brew install --cask cc-pocket`). All releases are also on [GitHub Releases](https://github.com/K9i-0/sozoro/releases?q=macos). Apple silicon only (Intel Macs: 1.179.0 is the last supported version). |
| **Linux (experimental)** | Download the latest `.tar.gz` from [GitHub Releases](https://github.com/K9i-0/sozoro/releases?q=linux). Look for releases tagged `linux/v*`. Alternatively, if you use Arch Linux, install the community-maintained [AUR package](https://aur.archlinux.org/packages/sozoro-bin) with `yay -S sozoro-bin`. |
| **Windows (experimental)** | Download the latest `.zip` from [GitHub Releases](https://github.com/K9i-0/sozoro/releases?q=windows). Look for releases tagged `windows/v*`. |

## Free to Use

Sozoro is free to use. If it helps your workflow, please consider becoming a Supporter in the app. Supporter purchases help cover development and AI tooling costs.

New to mobile coding agents? See [How to run Codex from iPhone or Android](https://sozoro.k9i.app/how-to-run-codex-from-iphone-android/).

## What You Can Do

- **Mobile-first, chat-driven.** Each session is a room for prompts, replies, approvals, and questions. Markdown, voice input, and image attachments make it effortless to direct agents from your phone.
- **Continue across devices.** Resume sessions from the CLI or app on your phone, tablet, or Mac. Larger screens scale into a 3-pane ADE showing chat, files, and Git changes side by side.
- **Keep your place on weak networks.** Outgoing messages wait while you are offline and resend after reconnecting. Missed streaming updates are recovered. New agent requests need a connection.
- **Create and preview media.** Generate images with Codex Imagegen, open results in chat, and play video or audio files in the app.
- **Review and ship.** Browse files, inspect code and image diffs, stage changes, commit, push, or revert. Use git worktrees to separate parallel tasks.
- **Self-hosted on your own Mac or PC.** Agents run locally on your Mac, Linux, or Windows host through the Bridge Server, with no relay server in between. Connect by QR code, saved host, or Tailscale; manage the Bridge over SSH.

## Why Fork Sozoro?

Sozoro is MIT licensed so you can treat it as a starting point for your own
self-hosted ADE, not only as a finished app.

- Build an internal client that combines Codex, Claude or Antigravity with your team's Jira,
  Linear, GitHub, or private REST APIs.
- Remove surfaces you do not need and keep a focused app for your daily workflow.
- Reuse the Bridge sync layer, approval flow, prompt history, git operations,
  file browsing, and image/diff viewers instead of rebuilding them from scratch.
- Keep compatibility with the local agent tools and their session history while
  adding workflow-specific GUI features that are easier to use than prompts or MCP.
- Extend desktop support. macOS, Linux, and Windows builds are available today;
  Linux and Windows remain experimental because the project does not have the
  same continuous verification coverage for those environments.

For a deeper implementation overview, see the
[technical stack page](https://sozoro.k9i.app/architecture/) or the
[agent-readable Markdown](https://sozoro.k9i.app/architecture/stack.md).

## How It Works

Sozoro has two parts:

```text
Sozoro app  <->  Bridge Server on your Mac or PC  <->  Codex / Claude / Antigravity
```

The app is the interface you use. The Bridge Server runs locally on the machine that
has access to your projects, shell, git repository, and agent CLI. Your code and
credentials stay self-hosted on your own machine instead of moving into a hosted cloud IDE.

The app and the Bridge Server connect directly, so session traffic never passes through a Sozoro
server. Push notifications are the one exception: only when you turn them on, a short notification
text goes through Firebase. What is sent, and the privacy mode that strips it down, are described in
the [security guide](https://sozoro.k9i.app/docs/security/).

## Remote Access

On the same network, connect with the QR code or a manual
`ws://` / `wss://` URL.

For access away from home or the office, Tailscale is the recommended setup:

1. Install [Tailscale](https://tailscale.com/) on your host machine and phone.
2. Join the same tailnet.
3. Connect to `ws://<host-tailscale-ip>:8765` from Sozoro.

For an always-on host, the Bridge Server can also be registered as a background service:

```bash
npx sozoro-bridge@1 setup
```

Service setup supports macOS launchd and Linux systemd.
On macOS the Bridge goes offline while the Mac sleeps. To prevent idle sleep, enable
"Prevent automatic sleeping on power adapter when the display is off" in
System Settings > Battery > Options (or run `caffeinate -s`). Closing a MacBook lid
still sleeps it unless it runs in closed-display mode (power, external display,
keyboard and mouse). `doctor` reports the current sleep settings.
For Bridge flags and persisted service settings such as `BRIDGE_ALLOWED_DIRS`,
see the [Bridge package README](packages/bridge/README.md#configuration).

## Notes

- Claude sessions use `ANTHROPIC_API_KEY` by default. Subscription authentication
  requires explicit Bridge opt-in with `BRIDGE_ALLOW_CLAUDE_OAUTH=1` because
  Anthropic's current official guidance has an unclear scope for this architecture.
  See [Claude authentication troubleshooting](docs/auth-troubleshooting.md).
- Antigravity sessions use the Google login stored by the `agy` CLI by default, so sign
  in once by running `agy` on the Bridge machine. Sozoro runs the unmodified CLI and
  you write every prompt yourself; a Gemini API key can be used instead. Rewind, fork,
  message editing and cost display are not available because `agy` does not offer them.
  See [the Bridge notes](https://github.com/K9i-0/sozoro/blob/main/packages/bridge/README.md#antigravity).
- Sozoro is designed around self-hosting and minimal data collection. Supporter purchases
  restore within the same Apple ID or Google account, but do not sync across stores.
  See [Supporter / Purchases](docs/supporter.md).
- Screenshot capture on macOS requires Screen Recording permission for the terminal app
  running the Bridge Server.
- Sozoro is not affiliated with, endorsed by, or associated with Anthropic, OpenAI, or Google.

## Development

```bash
git clone https://github.com/K9i-0/sozoro.git
cd ccpocket
npm install
cd apps/mobile && flutter pub get && cd ../..
```

Common commands:

| Command | Description |
|---------|-------------|
| `npm run bridge` | Start Bridge Server in dev mode |
| `npm run bridge:build` | Build the Bridge Server |
| `npm run dev` | Restart Bridge and launch the Flutter app |
| `npm run test:bridge` | Run Bridge Server tests |
| `cd apps/mobile && flutter test` | Run Flutter tests |
| `cd apps/mobile && dart analyze` | Run Dart static analysis |

For setup and checks required before submitting a PR, see
[Pre-PR checks](docs/development-testing.md#before-opening-a-pr).
For end-to-end checks with a local Bridge and mobile app, see
[Development Testing](docs/development-testing.md).

See [CONTRIBUTING.md](CONTRIBUTING.md) for contribution guidelines.

## License

[MIT](LICENSE)
