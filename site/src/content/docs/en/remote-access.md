---
title: Remote Access & Always-On
description: Connect securely away from home with Tailscale, SSH management, and Mac sleep settings.
---

On the same Wi-Fi network, scan the LAN QR code and you are connected. To use CC Pocket from cafés, trains, or anywhere else, **Tailscale** is the simplest and safest approach—no router port forwarding required.

## Connect remotely with Tailscale

1. Install [Tailscale](https://tailscale.com/) on both your host computer and your phone.
2. Sign into the same tailnet on both devices.
3. Open **Bridge on this Mac** (or start Bridge CLI). Alongside your LAN address, Bridge detects and displays a **Tailscale address (`ws://100.x.x.x:8765`) and QR code**.
4. Scan the Tailscale QR code from CC Pocket on your phone.

> Tailscale encrypts traffic end-to-end with WireGuard, so connecting directly to `ws://100.x.x.x:8765` over your tailnet is private and secure.

## Prevent Mac sleep while away

On macOS, **Bridge goes offline whenever your Mac sleeps**. To keep your Mac reachable:

### Prevent idle sleep on power
1. Open **System Settings > Battery > Options**
2. Enable **Prevent automatic sleeping on power adapter when the display is off**

For temporary sessions, you can also run:

```bash
caffeinate -s
```

### MacBook lid-closed operation
Closing a MacBook lid puts it to sleep unless it is in **clamshell mode** (connected to power, external display, and keyboard/mouse).

Check your sleep settings and host health anytime with:

```bash
npx @ccpocket/bridge@latest doctor
```

## Background auto-start

### Using the Mac app
Starting Bridge from **Bridge on this Mac** registers a macOS Login Item. Bridge stays alive after closing the app window and starts automatically when you log in.

### Using Bridge CLI (macOS / Linux)
Register Bridge as a `launchd` (macOS) or `systemd` (Linux) user service:

```bash
npx @ccpocket/bridge@1 setup
```

Your login shell `PATH` (Homebrew, nvm, mise, etc.) is preserved automatically.

## Remote SSH management

For CLI-hosted machines, you can configure SSH details on a saved machine card to start, stop, or update Bridge remotely from your phone.

> If your Bridge is managed by the CC Pocket Mac app (**Bridge on this Mac**), restart or update it from that screen instead of running `setup` over SSH to avoid port conflicts.
