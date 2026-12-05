# CC Pocket → Sozoro rename: scope and compatibility policy

Decided 2026-12-02. The product is renamed from **CC Pocket** to **Sozoro**.
Only what users see or type changes. Internal identifiers stay, because moving
them would need data migration on user machines for no visible gain.

## What changes

| Old | New | Notes |
|---|---|---|
| `CC Pocket` (display name, UI, store, site, docs) | `Sozoro` | Also `CC-Pocket`, `CCPocket`, and `ccpocket` used as a product name in prose |
| `@ccpocket/bridge` (npm) | `sozoro-bridge` | Every release is published under both names during the transition |
| `ccpocket-bridge` (CLI command) | `sozoro-bridge` | Each package ships only its own command (`sozoro-bridge` / `ccpocket-bridge`), so both can be installed globally side by side |
| `ccpocket.k9i.app` | `sozoro.k9i.app` | Same Worker. The old host redirects with 301, except `/sparkle/appcast.xml` and `/download/macos` |
| `ccpocket://` (deep link) | `sozoro://` | The app accepts both forever. See "QR codes" below |
| `CCPOCKET_*` env vars read by the Bridge | `SOZORO_*` | The Bridge reads `SOZORO_X` first and falls back to `CCPOCKET_X` (`packages/bridge/src/env.ts`) |
| macOS app bundle `CC Pocket.app`, DMG `CC-Pocket-macos-v*.dmg` | `Sozoro.app`, `Sozoro-macos-v*.dmg` | |
| Homebrew cask `cc-pocket` | `sozoro` | Renamed in homebrew-cask by its contributors. `cask_renames.json` maps the old name, so `brew install --cask cc-pocket` and existing installs keep working |
| GitHub repository `K9i-0/ccpocket` | `K9i-0/sozoro` | Done as a separate step; see "Repository rename" |

## What stays (do not rename)

- Bundle / application IDs: `com.k9i.ccpocket` (iOS, macOS, Android; the macOS
  Debug and Profile builds use `com.k9i.ccpocket.dev`, see
  [macos-dev-app.md](macos-dev-app.md)), Linux
  `APPLICATION_ID` and `BINARY_NAME "ccpocket"`, Windows `BINARY_NAME`,
  `ProductName`, `InternalName`.
- Android `<activity-alias>` component names (`.MainActivityDefault`, …). Only
  `android:label` changes.
- Android notification channel IDs `ccpocket_channel`, `ccpocket_media` (the
  visible channel name changes).
- RevenueCat / in-app purchase IDs, Firebase project `ccpocket-ca33b`.
- `~/.ccpocket/` and everything in it, the macOS sandbox entitlements that name
  it, `ccpocket.db`, `_ccpocketOriginBridgeInstanceId`.
- Service names: launchd `com.ccpocket.bridge`, systemd unit `ccpocket-bridge`,
  SMAppService `com.k9i.ccpocket.bridge-agent`.
- MCP server and tool names `mcp__ccpocket__*` (Codex stores tool names in
  saved threads), the transcript markers `[ccpocket …]`, the header
  `x-ccpocket-pairing-secret`.
- Dart package name `ccpocket` (`package:ccpocket/…`), MethodChannel names,
  Kotlin/Swift package paths.
- Cloudflare Worker name `ccpocket-site`, GitHub Environment
  `ccpocket-site-production`.
- The macOS Bridge helper bundle `CC Pocket Bridge.app` inside the app (its
  folder, executable and display name). The registered background item points
  into it, and whether a renamed helper keeps starting at login after an
  update has not been tested. The in-app hint that names the Login Items entry
  therefore still says "CC Pocket Bridge". Rename it only together with a
  tested migration.
- Release archive names that packagers rely on: `CC-Pocket-linux-x64-v*.tar.gz`
  (AUR `sozoro-bin`, formerly `cc-pocket-bin`) and `CC-Pocket-windows-x64-v*.zip`.
- Names stored in other tools' data or passed to them: the Codex / ACP client
  info (`ccpocket_bridge`, `ccpocket-bridge`), the `~/.gemini` profile
  `antigravity-cli-ccpocket-apikey`, `~/.codex/ccpocket-session-*.json`, the
  worktree branch prefix `ccpocket/`, VM service extensions `ccpocket.*`, the
  Sparkle defaults key and log tag.
- `CCPOCKET_*` variables that only tests and release scripts read
  (`CCPOCKET_SSH_*`, `CCPOCKET_RELEASE_COMMAND_TIMEOUT_MS`, …).
- History: `CHANGELOG.md` entries, store changelogs and release notes of past
  versions, past design notes. They describe what shipped under the old name.

## Compatibility rules

- **Env vars the Bridge writes for its own child processes** (the session
  tools relay) keep the `CCPOCKET_*` names; the relay reads both.
- **Env vars the macOS launcher sets** (`CCPOCKET_BRIDGE_SUPERVISED`,
  `CCPOCKET_BRIDGE_SAFE_MODE`) keep the old names, so a new app still works
  with an older Bridge.
- **QR codes** printed by the Bridge keep encoding `ccpocket://connect` until
  app versions that accept `sozoro://` (1.196.0 and later) are what most users
  run. Switch the Bridge output in a later release.
- **Setup files written by older versions** (`npx @ccpocket/bridge@1` in
  launchd / systemd units, the macOS app's launcher) keep working because the
  old npm name keeps receiving every release. `doctor` flags
  `@ccpocket/bridge@latest` and `sozoro-bridge@latest` alike.
- **macOS updates**: shipped apps read their Sparkle feed from
  `ccpocket.k9i.app/sparkle/appcast.xml` (1.192.0 and later) or
  `k9i-0.github.io/ccpocket/sparkle/appcast.xml` (before 1.192.0). Both must
  keep serving the feed. New builds read `sozoro.k9i.app/sparkle/appcast.xml`.
- **macOS app bundle name**: Sparkle updates an installed app in place, so
  `/Applications/CC Pocket.app` keeps its file name (with Sozoro inside) until
  the user reinstalls from a DMG. Finder shows the file name there.
- **macOS DMG asset**: each release uploads `Sozoro-macos-v<ver>.dmg` and an
  identical `CC-Pocket-macos-v<ver>.dmg`, because shipped apps look for the
  old asset name in the GitHub release.
- **DMG download URLs** under both `K9i-0/sozoro` and `K9i-0/ccpocket` are
  accepted by the site Worker.

## Repository rename

GitHub redirects `github.com/K9i-0/ccpocket` (web, git, API, release assets)
to the new name, as long as no new repository takes the old name. Two things
do **not** follow the rename:

- **GitHub Pages**: `k9i-0.github.io/ccpocket/…` moves to `/sozoro/…`. macOS
  builds before 1.192.0 read their Sparkle feed from the old path. The user
  site repository `K9i-0/k9i-0.github.io` takes over that path with a copy of
  the feed (and pages that forward to `sozoro.k9i.app`). One feed entry that
  points at a Sozoro release is enough: after that update the app reads the
  new feed.
- **npm Trusted Publishing**: the publisher entry is tied to the repository
  name, and `repository.url` in `package.json` must match the repository.

`K9i-0/ccpocket` URLs in the code are therefore switched in the same commit
that goes out with the rename, and the rename happens before the first
`sozoro-bridge` release: a Trusted Publisher entry cannot be edited, and a new
one has to publish within two days.

The feed copy in `K9i-0/k9i-0.github.io` is static. Replace it once after the
first Sozoro macOS release so that it offers a Sozoro build; it needs no
further updates.

## Order of the rollout

1. Receivers for the new names (deep link, env vars, site domain). Shipped.
2. Repository rename, with the URLs that depend on it, and the npm Trusted
   Publisher entries for both package names. Before the rename, the user site
   `K9i-0/k9i-0.github.io` must already serve `ccpocket/sparkle/appcast.xml`
   and the forwarding pages (done 2026-12-02).
3. Bridge released as `sozoro-bridge` and `@ccpocket/bridge`. The npm
   organization `sozoro` was taken, so the package is unscoped. Its first
   version is published by hand (trusted publishing needs an existing
   package); later versions come from `bridge-release.yml`. Only the tag is
   pushed first; `main` (and with it the site) follows once both names are on
   npm.
4. App released on every platform, store listing uploaded.
5. New app icon (three rings, "stepping stones") from 1.196.1, rendered by
   `scripts/app-icon/render.sh` from `apps/mobile/assets/icon_source/`. The
   former CC icons are gone: the Supporter icons are four flat versions of
   the rings (light and dark, in theme colors or one color), rendered by
   `scripts/app-icon/render-supporter.sh`. The two that replaced the CC
   icons keep the old iOS alternate icon and Android activity-alias names
   (`SupporterLightOutline`, `SupporterProCopperEmerald`), so an installed
   app that has one selected keeps a launcher icon. The Homebrew
   cask was added by a user and is not an official channel. It was renamed
   to `sozoro` in homebrew-cask without a PR from this project, and the
   install commands here follow that name.
