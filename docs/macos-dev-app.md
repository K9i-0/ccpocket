# macOS development app ("Sozoro Dev")

Decided 2026-12-04. On macOS, Debug and Profile builds are a separate app from
the released one, for local development only. It is never distributed.

| | Release | Debug / Profile |
|---|---|---|
| Name, bundle file | `Sozoro`, `Sozoro.app` | `Sozoro Dev`, `Sozoro Dev.app` |
| Bundle id | `com.k9i.ccpocket` | `com.k9i.ccpocket.dev` |
| Icon set | `AppIcon` | `AppIcon-Dev` (yellow DEV band) |

The values live in `apps/mobile/macos/Runner/Configs/AppInfo.xcconfig` as
per-configuration overrides. iOS, Android, Windows and Linux are unchanged.

## Why

A debug build with the release bundle id shared the released app's sandbox
container: connection settings, the prompt history database and Keychain
items. Running both at once meant two apps writing the same data. With its own
id the development app has its own container
(`~/Library/Containers/com.k9i.ccpocket.dev`), preferences and Keychain items,
and runs beside the released app. It starts with no saved connections.

## Running it

```bash
cd apps/mobile && flutter run -d macos
```

## When signing fails

The build is signed with the Apple Development certificate of team
`X4XA2SC7M4` and needs a provisioning profile, because the app uses the
data-protection Keychain (`flutter_secure_storage`). An unsigned or ad-hoc
signed build starts but cannot save a connection (Keychain error -34018).

The Flutter tool does not let Xcode update provisioning for macOS, so the
profile Xcode cached goes stale when the certificate is renewed, and is missing
on a new machine. The build then fails with `Provisioning profile "…" doesn't
include signing certificate "…"` or `No profiles for 'com.k9i.ccpocket.dev'
were found`. Fix:

1. Sign in to Xcode with an Apple ID of the team (Settings > Accounts).
   `No Accounts` in the error means this step is missing.
2. Run `bash scripts/macos-dev-signing.sh`. It builds once with
   `-allowProvisioningUpdates`, which lets Xcode fetch or create the profile.

The first run registered the App ID `com.k9i.ccpocket.dev` and a managed
"Mac Team Provisioning Profile" for it in the developer account.

## What is still shared with the released app

- The local Bridge. The LaunchAgent label `com.k9i.ccpocket.bridge-agent` and
  the files under `~/.ccpocket` do not depend on the bundle id. Registering or
  removing the local Bridge from the development app (Settings > This Mac)
  acts on the same agent the released app uses, and would point it at the
  helper inside the build folder. Do that only when developing that feature.
- The Sparkle update feed. The development app can be offered the released
  version as an update; do not install it.

## Icon

`bash scripts/app-icon/render-macos-dev.sh` regenerates `AppIcon-Dev` from the
release icon. Run it after `scripts/app-icon/render.sh` when the icon changes.
