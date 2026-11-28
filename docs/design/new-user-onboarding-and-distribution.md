# New User Onboarding & `ccpocket.k9i.app` Distribution Design

## Background & Goals

New users discovering CC Pocket on the App Store or Google Play often hit friction when setting up their Mac host:

- Links pointed to GitHub Pages (`k9i-0.github.io/ccpocket/install/`) and GitHub Releases search queries (`releases?q=macos`), forcing non-technical or first-time users to parse release tags (`macos/v*`) and pick `.dmg` assets manually.
- The landing page led with a CLI command (`npx @ccpocket/bridge@latest`) even though Apple Silicon Mac users can run the signed & notarized Mac app with a built-in Bridge Server and zero terminal commands.
- The mobile app's initial empty state surfaced raw manual connection controls alongside setup guidance, and the Mac app required multiple clicks across screens before showing a pairing QR code.

This design establishes a cohesive distribution platform (`ccpocket.k9i.app`) and an end-to-end onboarding flow from store discovery to first agent session.

## Architecture

### 1. Primary Distribution Site (`site/` -> `https://ccpocket.k9i.app`)

Deployed on **Cloudflare Workers + Static Assets** (`site/wrangler.jsonc`) with a custom domain route (`ccpocket.k9i.app`, `custom_domain: true`) and Workers Observability enabled.

#### Build Pipeline (`site/scripts/build.mjs`)

- Builds `site/dist/` from the public web assets in `docs/` (`install/`, `mac/`, `images/`, `architecture/`, `codex-remote-control/`, `how-to-run-codex-from-iphone-android/`, `sparkle/appcast.xml`).
- Parses `docs/sparkle/appcast.xml` to extract:
  - `version` (`sparkle:shortVersionString`)
  - `build` (`sparkle:version`)
  - `dmgUrl` (`enclosure/@url`)
  - `releaseNotesUrl` (`sparkle:releaseNotesLink`)
  - `edSignature` (`enclosure/@sparkle:edSignature`)
- Validates `dmgUrl` against the strict allowlist prefix `https://github.com/K9i-0/ccpocket/releases/download/` (HTTPS, `github.com` host, no path traversal, `.dmg` suffix). Build fails immediately if validation fails.
- Writes `site/dist/latest-release.json` and injects the latest version string and `/download/macos` links into the built HTML while keeping `docs/` source files self-contained and compatible with legacy GitHub Pages.
- Rewrites canonical / Open Graph / JSON-LD URLs, `robots.txt`, and `sitemap.xml` in `site/dist/` to `https://ccpocket.k9i.app/...`.

#### Worker Routing Contract (`site/src/index.ts`)

| Route | Behavior | Headers |
|---|---|---|
| `GET /download/macos`, `/download/macos/` | Reads `latest-release.json` from `env.ASSETS`, re-validates `dmgUrl` against the allowlist, returns `302 Found` to the `.dmg` URL. Returns `503` if metadata is missing or invalid. | `Cache-Control: no-store` + security headers |
| `GET /` | Serves the landing page (`site/dist/index.html`, built from `docs/install/`) directly with `200 OK` (no meta-refresh redirect). | Security headers |
| `GET /install`, `/install/` | Returns `301 Moved Permanently` to `/` while preserving query parameters (e.g. `?lang=ja`). | Security headers |
| `GET /mac`, `/mac/` | Serves the dedicated Mac landing page (`site/dist/mac/index.html`) directly with `200 OK` regardless of trailing slash. | Security headers |
| `GET /sparkle/appcast.xml` | Serves the signed Sparkle feed verbatim from `env.ASSETS`. | `Content-Type: application/xml; charset=utf-8`, `Cache-Control: public, max-age=60` + security headers |
| All other routes | Falls through to `env.ASSETS.fetch(request)` with security headers attached (`X-Content-Type-Options: nosniff`, `Referrer-Policy: strict-origin-when-cross-origin`, `X-Frame-Options: SAMEORIGIN`). | Security headers |

### 2. Landing Page & Dedicated `/mac` Page (EN / JA / ZH / KO)

- **Landing Page (`docs/install/` -> `/`)**:
  - Hero, Workspace, Setup, and Download sections offer direct 1-click `.dmg` download via `/download/macos` (with latest `.dmg` fallback in `docs/` for legacy GitHub Pages).
  - `#setup` features an accessible tab switcher (**"Mac (Recommended)"** vs **"Linux / Windows / CLI"**) so Mac users follow a 3-step GUI flow (Download Mac App -> Launch & Start Bridge -> Scan QR) without seeing terminal commands up front.
- **Dedicated Mac Page (`docs/mac/` -> `/mac`)**:
  - Focused single-screen destination for users arriving via iPhone "Send to Mac" (AirDrop / Handoff / share link).
  - Large primary CTA button with latest version and `Apple Silicon · macOS 13+` badge, secondary copyable `brew install --cask cc-pocket` box, 3-step visual guide, and a compact Intel Mac / CLI fallback section.

### 3. Legacy GitHub Pages & Sparkle Compatibility Policy

- Existing macOS builds check `https://k9i-0.github.io/ccpocket/sparkle/appcast.xml` for Sparkle updates.
- `.github/workflows/pages.yml` and `docs/sparkle/appcast.xml` publishing to GitHub Pages remain untouched and mandatory on macOS releases so existing users can seamlessly update to builds pointing to `https://ccpocket.k9i.app/sparkle/appcast.xml`.
- `.github/workflows/site-deploy.yml` runs verification (`build`, `typecheck`, `test`, `wrangler deploy --dry-run`) on PRs and pushes to `main`. On `main` push / `workflow_dispatch`, it syncs `docs/sparkle/appcast.xml` from the highest-build published `macos/v*` GitHub Release (matching `pages.yml`), rebuilds, tests, deploys via Wrangler, and verifies live endpoints.
- `.github/workflows/macos-release.yml` continues dispatching `pages.yml` and adds a `deploy-cloudflare-site` job that dispatches `site-deploy.yml` via `scripts/release/dispatch-site.cjs` whenever `CLOUDFLARE_ACCOUNT_ID` and `CLOUDFLARE_API_TOKEN` are configured.
- Legacy HTML pages under `docs/` point `<link rel="canonical">` to `https://ccpocket.k9i.app/...` to consolidate SEO authority on the custom domain.

### 4. App & Store Onboarding Alignment (Phases 1 & 2)

- **Phase 1 (Mobile / Store)**:
  - Unify in-app URLs to `https://ccpocket.k9i.app` and `https://ccpocket.k9i.app/mac`, switch macOS Sparkle `SPARKLE_FEED_URL` to `https://ccpocket.k9i.app/sparkle/appcast.xml`.
  - Refresh mobile first-run `ConnectForm` to prioritize Mac setup, QR scan, clipboard link connect, and demo mode while tucking manual IP/SSH behind an expandable section.
  - Update App Store / Google Play descriptions (4 languages) to highlight the Mac app first.
- **Phase 2 (Mac First-Run & Universal Clipboard)**:
  - Streamline Mac first-run via `LocalBridgeScreen(firstRunFlow: true)` to show the pairing QR immediately on Bridge start and offer one-click local connection.
  - Add an official Node.js `.pkg` installer link alongside Homebrew when Node.js is missing or outdated.
  - Narrow the initial macOS permissions dialog to essential items (Login Items & Full Disk Access) while keeping optional permissions in settings.
  - Support explicit one-tap Universal Clipboard pairing on mobile using existing `ConnectionUrlParser` validation.
