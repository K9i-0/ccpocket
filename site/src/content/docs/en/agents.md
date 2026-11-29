---
title: Agents Setup
description: Configure Codex, Claude (API key, Bedrock, Vertex, or opt-in OAuth), and Antigravity (agy).
---

CC Pocket unifies **Codex**, **Claude**, and **Antigravity (`agy`)** in a single workspace. Configure whichever agents you use.

## Codex

Shares session history with Codex CLI and Codex App on your host machine.

### Authentication
Configure either option on your host machine:

- Sign in once with `codex` (uses `~/.codex/auth.json` automatically)
- Or export `OPENAI_API_KEY`

### Supported capabilities
- Resume existing Codex CLI and Codex App sessions
- Model selector, reasoning effort, and Plan mode
- Approval policy and sandbox mode controls
- In-chat image generation with Codex Imagegen
- 5-hour and weekly usage bars

---

## Claude

CC Pocket runs the official Claude Agent SDK on your host machine, sharing your existing `.claude` configuration, `CLAUDE.md`, and session history.

### Authentication options

| Method | Configuration | Notes |
|---|---|---|
| **Anthropic API key (default, recommended)** | Set `ANTHROPIC_API_KEY` | Most predictable third-party setup |
| **Amazon Bedrock** | `CLAUDE_CODE_USE_BEDROCK=1`, `AWS_REGION` (and optional `AWS_PROFILE`) | No Anthropic key needed |
| **Google Cloud Vertex AI** | `CLAUDE_CODE_USE_VERTEX=1` | No Anthropic key needed |
| **Claude subscription auth (explicit opt-in)** | Set `BRIDGE_ALLOW_CLAUDE_OAUTH=1` and restart Bridge | Uses host Claude Code login |

### About subscription authentication (`BRIDGE_ALLOW_CLAUDE_OAUTH=1`)

CC Pocket uses `ANTHROPIC_API_KEY` by default. Because Anthropic's documentation contains caveats about third-party OAuth usage and may restrict it in the future, subscription auth is disabled unless explicitly enabled by the Bridge operator.

- **Mac app**: enable Claude subscription auth in **Bridge on this Mac** settings and restart the Bridge.
- **CLI**:

```bash
BRIDGE_ALLOW_CLAUDE_OAUTH=1 npx @ccpocket/bridge@latest
```

If OAuth expires, see [Troubleshooting](/docs/troubleshooting/) for local and remote SSH re-login steps.

---

## Antigravity (`agy`)

Integrates with the Google Antigravity CLI (`agy`).

### Authentication
- **Default**: run `agy` once on the host machine and sign in with your Google account.
- **Gemini API key**: set `CCPOCKET_ANTIGRAVITY_API_KEY` (or configure it in Mac Bridge settings).

### Notes
- Supports model and thinking-level selection, plan reviews, image generation, and per-session context/account display.
- Rewind, fork, message editing, and direct plan-quota fetching are not currently exposed by `agy`.

---

## Hide unused agents

Open **Settings > Agents** in the app to toggle each agent on or off at any time.
