# Privacy Policy

[한국어](PRIVACY_POLICY.ko.md)

**Last updated: December 5, 2026**

## Overview

Sozoro ("the App") is a mobile remote client for Claude, Codex, and Antigravity. This privacy policy explains what data the App collects, how it is used, and your rights regarding that data.

This app is not affiliated with, endorsed by, or associated with Anthropic, OpenAI, or Google.

## Data Collection

### Data We Do NOT Collect

- No analytics or telemetry
- No crash reporting to external services
- No personal information (name, email, phone number)
- No usage tracking or behavioral data
- No advertising identifiers
- No location data

### Data Stored Locally on Your Device

The following data is stored only on your device and is never transmitted to us or any third party:

- **App preferences**: Theme, language, and notification settings
- **Connection settings**: Bridge Server URLs, machine configurations
- **Prompt history**: Your previous prompts, stored in a local database
- **Chat drafts**: Unsent message text per session
- **Credentials**: API keys and SSH credentials, stored in encrypted secure storage

### Data Transmitted to Your Bridge Server

When you connect to your self-hosted Bridge Server, the App communicates via WebSocket to send and receive:

- Chat messages and prompts
- Tool approval/rejection responses
- Session management commands

This communication occurs directly between your device and your own server. It does not pass through our servers. Push notifications, described below, are the one exception.

### Firebase Cloud Messaging (Push Notifications)

If you enable push notifications, the App uses:

- **Firebase Anonymous Authentication**: To generate an anonymous identifier for push notification delivery. No personal information is associated with this identifier.
- **Firebase Cloud Messaging (FCM)**: To receive push notifications when your coding agent requires approval or completes a task.

Push notifications are off by default and are enabled per Bridge Server in the App settings. When enabled:

- Your Bridge Server sends each notification over HTTPS to a relay we operate on Firebase Cloud Functions, which hands it to FCM (and APNs on Apple devices) for delivery.
- A notification contains a fixed phrase, the session name, the project folder name, and a short excerpt: the name of the tool awaiting approval, or up to the first 120 characters of the agent's question, result, or error. It also carries session and tool identifiers so the App can open the right session.
- With **Privacy mode** enabled in the App settings, the session name, project folder name, and excerpts are replaced by fixed phrases.
- The relay stores only the device push token, its platform, the notification language, and timestamps, keyed by the anonymous identifier. It does not store or log notification titles or bodies. Its logs contain the anonymous identifier, the notification type, and delivery counts.

You can disable push notifications at any time in the App settings; doing so deletes the device token from the relay. Details are in the [security guide](https://sozoro.k9i.app/docs/security/).

## Third-Party Services

| Service | Purpose | Data Shared |
|---------|---------|-------------|
| Firebase (Google) | Push notifications only | Anonymous identifier, device push token, and the notification content described above |

No other third-party services are used.

## Data Security

- Sensitive credentials (API keys, SSH keys) are stored using platform-native encrypted storage (iOS Keychain / Android Keystore)
- All Bridge Server communication can be secured via Tailscale VPN or local network
- Apart from the push notification data described above, no data is stored on external servers controlled by the developer

## Children's Privacy

The App is not directed at children under 13 and does not knowingly collect data from children.

## Your Rights

Since Sozoro stores data on your device, apart from the push notification data described above:

- **Delete your data**: Uninstall the App to remove all locally stored data
- **View your data**: All stored data is accessible through the App's settings
- **Disable notifications**: Toggle push notifications off in settings to stop all Firebase communication

## Changes to This Policy

We may update this privacy policy from time to time. Changes will be posted to this page with an updated date.

## Contact

If you have questions about this privacy policy, please open an issue at:
https://github.com/K9i-0/sozoro/issues

## Open Source

Sozoro is open source. You can review the complete source code at:
https://github.com/K9i-0/sozoro
