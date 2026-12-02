# Pages and Sparkle publishing

Only `pages.yml` deploys the site, using the `pages` concurrency group. The macOS
release dispatches that workflow on main and waits for its exact correlated run.
The shared action keeps the Pages lock until the public appcast matches the
uploaded bytes. The dispatching macOS job must not hold the Pages lock.

Each upload is named with the workflow run ID and attempt; the official deploy
action receives that exact name. Never deploy directly from the macOS tag job:
GitHub can report success while continuing to serve earlier content. Dispatching
the main-branch workflow is the upstream workaround
([issue and reproductions](https://github.com/actions/deploy-pages/issues/383)).
The API also rejects arbitrary `pages_build_version` strings with 404, so we use
the official deployment action instead of replacing the build version.

The macOS release stores its signed `appcast.xml` as a GitHub Release asset before
publishing Pages. Docs deployments preserve the feed from the highest-build
published macOS release, not from the Pages CDN. A missing release asset fails
the docs deployment rather than silently restoring an older feed. The repository
copy is retained only if its build is newer than the release asset. For equal
build numbers, the release asset wins so a rebuilt DMG keeps its current signature.

After the Pages API succeeds, the shared action compares the public appcast with
the uploaded file for up to ten minutes. Failure remains a workflow failure.
The existing macOS release check also confirms the expected app version/build.

Regression coverage runs via `npm run test:release-tools` in the repository CI
job: exact dispatch correlation, failed/cancelled/skipped publications, missing
runs, stale public content, and network failures.

For 1.145.4+276, the signed feed was recovered from the original macOS workflow
artifact and published unchanged. No app rebuild or re-signing was needed.

## Cloudflare Workers primary site (`sozoro.k9i.app`)

`sozoro.k9i.app` is served by the Cloudflare Worker in `site/` and deployed via
`.github/workflows/site-deploy.yml`. The former host `ccpocket.k9i.app` is the
same Worker and redirects with 301, except `/sparkle/appcast.xml` and
`/download/macos`, which shipped macOS builds (1.192.0 and later) still read
([sozoro-rename.md](sozoro-rename.md)):

- `pages.yml` keeps publishing GitHub Pages, now under
  `https://k9i-0.github.io/sozoro/`. The former path
  `https://k9i-0.github.io/ccpocket/sparkle/appcast.xml`, which macOS builds
  before 1.192.0 read, is served by the `K9i-0/k9i-0.github.io` repository so
  those builds can still update.
- `site-deploy.yml` applies the same strict highest-build GitHub Release asset
  selection to sync `docs/sparkle/appcast.xml` before building `site/dist` and
  running `wrangler deploy`.
- `macos-release.yml` continues to publish through `pages.yml` and additionally
  dispatches `site-deploy.yml` (via `scripts/release/dispatch-site.cjs`) when
  `CLOUDFLARE_ACCOUNT_ID` and `CLOUDFLARE_API_TOKEN` are configured in the
  `ccpocket-site-production` environment or repository secrets.
- The Worker serves `/` (landing page), `/mac` (dedicated Mac download & setup
  page), `/download/macos` (302 redirect to the validated latest `.dmg` URL with
  `Cache-Control: no-store`), `/install` -> `/` (301 preserving query string),
  and `/sparkle/appcast.xml` (`application/xml; charset=utf-8`, `max-age=60`).
