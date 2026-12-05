---
title: Security & macOS Permissions
description: How self-hosted Bridge works, how push notifications are handled, API key auth, allowed directories, and why macOS asks for permissions.
---

Sozoro is a **self-hosted, mobile-first ADE (Agentic Development Environment)** for driving the Codex, Claude, and Antigravity that run on your own Mac or PC from your phone. Your phone connects straight to your computer; session traffic never passes through a Sozoro server.

## Local-first architecture

```text
Sozoro App  <-- LAN / Tailscale -->  Bridge Server on your Mac or PC  <-->  Codex / Claude / Antigravity
```

- Git repositories, config files, and agent credentials **stay on your own Mac or PC**. Nothing is handed to a Sozoro server for hosting.
- Everything you do from the phone (prompts, approvals, diffs, files) goes directly to Bridge Server over your LAN or Tailscale. Sozoro does not run a relay server for sessions.
- AI requests go directly from the official agent runtime on your Mac or PC (Codex / Claude Agent SDK / `agy`) to your configured provider.
- Push notifications are the exception: only when you turn them on, a short notification text goes through Firebase (next section).

## Push notifications are the one exception

Session traffic travels directly between your phone and your own Mac or PC and never passes through a Sozoro server. Push notifications are the exception: reaching a phone whose app is closed requires Apple's and Google's delivery networks, so notifications go through Firebase.

```text
Bridge Server on your Mac or PC  --HTTPS-->  Sozoro push relay (Cloud Functions)  -->  Firebase Cloud Messaging / APNs  -->  your phone
```

Notifications are off by default. Notifications are sent along this path only after you turn them on in the app's settings, per Mac or PC. Bridge Server does get an anonymous ID from Firebase when it starts, even with notifications off; that exchange contains no session content.

### What a notification contains

| | Standard | Privacy mode |
|---|---|---|
| Title | A fixed phrase such as "Approval needed", the session name, and the project folder name | Fixed phrase only |
| Body | The name of the tool waiting for approval; the first 120 characters of the agent's question; on completion or failure, the first 120 characters of the result or error plus duration and cost | Fixed phrase only (duration and cost on completion) |
| Hidden data | Session ID, agent type, tool name, tool call ID | Same |

File contents, diffs, full conversations, API keys, and credentials are never sent in either mode. In standard mode, the first 120 characters of a question or result may include a code fragment or file name. To avoid that, turn on **Privacy mode** ("Hide project names and content from notifications") in settings. If any device registered to a Bridge has it on, every notification from that Bridge is sent in privacy mode.

### How the relay handles data

- **No account**: Bridge gets an ID through Firebase Anonymous Authentication. It is not tied to a name or email address.
- **Notification text is not stored**: the relay stores the device's push token, its OS type, the notification language, registration timestamps, and the recent send times used for rate limiting (these expire shortly). Notification titles and bodies are not stored, and the relay's code logs only the Bridge's anonymous ID, the notification type, and delivery counts. Separately, Google Cloud keeps access records such as the source IP address.
- **No sending to another Bridge**: destinations are limited to the devices registered under the authenticated anonymous ID; an ID supplied in the request is ignored.
- **Turning it off removes the token**: disabling notifications while connected to that Mac or PC deletes the device's token from the relay. Tokens that have become invalid are deleted automatically on send, and Bridge only sends to devices whose registration it has confirmed since it started.
- **Rate limit**: one Bridge can send up to 30 notifications per minute.

The connection from Bridge to the relay is encrypted with HTTPS. From there Firebase Cloud Messaging and APNs deliver the notification, so its content passes through Google's and Apple's delivery infrastructure (it is not end-to-end encrypted). If you do not want any content to leave, use privacy mode or keep notifications off. The relay's code is public at [functions/src/index.ts](https://github.com/K9i-0/sozoro/blob/main/functions/src/index.ts).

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

Because the Bridge helper runs inside `Sozoro.app`, macOS attributes its permissions to **Sozoro** in System Settings:

| Permission | Importance | Why it is requested |
|---|---|---|
| **Login Item (Background execution)** | Required | Keeps Bridge running after you close the window and starts it automatically on login |
| **Full Disk Access** | Recommended | Allows reading and writing protected project folders and agent session histories |
| **Screen Recording** | Optional | Only needed if you capture Mac screenshots from the app |
| **Local Network** | Optional | Allows phones on the same Wi-Fi network to reach your Mac's Bridge |

> On first launch, the app only prompts for the essential/recommended items (Login Item and Full Disk Access). Optional permissions stay tucked away under **Bridge on this Mac** until you need them.
