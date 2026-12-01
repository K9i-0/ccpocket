---
title: Security & macOS Permissions
description: How self-hosted Bridge works, API key auth, allowed directories, and why macOS asks for permissions.
---

CC Pocket is a **self-hosted, mobile-first ADE (Agentic Development Environment)** built around a local-first architecture.

## Local-first architecture

```text
CC Pocket App  <-- LAN / Tailscale -->  Bridge Server on your computer  <-->  Codex / Claude / Antigravity
```

- Source code, Git repositories, and agent credentials **stay on your own machine**.
- Nothing is uploaded to a hosted CC Pocket cloud IDE.
- AI requests go directly from your host machine's official agent runtime (Codex / Claude Agent SDK / `agy`) to your configured provider.

## Authentication & access control

### API key protection
- On first startup, Bridge generates a random API key stored at `~/.ccpocket/bridge-api-key` (file mode `0600`).
- Every client must present this key. Pairing QR codes and deep links contain the key—keep them private.
- You can **rotate the API key** anytime from **Bridge on this Mac**.

### Directory restrictions (`BRIDGE_ALLOWED_DIRS`)
- By default, Bridge accesses directories under `$HOME`.
- Restrict access to specific project directories via `BRIDGE_ALLOWED_DIRS` or `~/.ccpocket/bridge-config.json` (editable in the Mac app):

```json
{
  "version": 1,
  "settings": {
    "port": 8765,
    "allowedDirs": ["/Users/yourname/Workspace"]
  }
}
```

> Local management endpoints (`/admin/*`) only accept loopback (`127.0.0.1`) requests with a host-only local secret. A paired mobile device cannot widen `allowedDirs` or disable authentication.

## macOS permissions explained

Because the Bridge helper runs inside `CC Pocket.app`, macOS attributes its permissions to **CC Pocket** in System Settings:

| Permission | Importance | Why it is requested |
|---|---|---|
| **Login Item (Background execution)** | Required | Keeps Bridge running after you close the window and starts it automatically on login |
| **Full Disk Access** | Recommended | Allows reading and writing protected project folders and agent session histories |
| **Screen Recording** | Optional | Only needed if you capture Mac screenshots from the app |
| **Local Network** | Optional | Allows phones on the same Wi-Fi network to reach your Mac's Bridge |

> On first launch, the app only prompts for the essential/recommended items (Login Item and Full Disk Access). Optional permissions stay tucked away under **Bridge on this Mac** until you need them.
