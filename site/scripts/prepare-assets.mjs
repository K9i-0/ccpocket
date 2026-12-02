import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

export const SITE_ORIGIN = 'https://sozoro.k9i.app';
export const LEGACY_SITE_ORIGIN = 'https://ccpocket.k9i.app';
export const LEGACY_PAGES_ORIGIN = 'https://k9i-0.github.io/ccpocket';
export const ALLOWED_DMG_URL_PREFIX =
  'https://github.com/K9i-0/sozoro/releases/download/';
export const ALLOWED_DMG_URL_PREFIXES = [
  'https://github.com/K9i-0/sozoro/releases/download/',
  'https://github.com/K9i-0/ccpocket/releases/download/',
];
const ALLOWED_DMG_PATH_PREFIXES = [
  '/K9i-0/sozoro/releases/download/',
  '/K9i-0/ccpocket/releases/download/',
];

const scriptDir = path.dirname(fileURLToPath(import.meta.url));
export const DEFAULT_SITE_DIR = path.resolve(scriptDir, '..');
export const DEFAULT_REPO_ROOT = path.resolve(DEFAULT_SITE_DIR, '..');

const SITEMAP_PATHS = [
  '/',
  '/features/',
  '/download/',
  '/mac/',
  '/changelog/',
  '/docs/',
  '/docs/getting-started/',
  '/docs/agents/',
  '/docs/remote-access/',
  '/docs/features-guide/',
  '/docs/security/',
  '/docs/troubleshooting/',
  '/ja/docs/',
  '/ja/docs/getting-started/',
  '/ja/docs/agents/',
  '/ja/docs/remote-access/',
  '/ja/docs/features-guide/',
  '/ja/docs/security/',
  '/ja/docs/troubleshooting/',
  '/architecture/',
  '/architecture/stack.md',
  '/codex-remote-control/',
  '/how-to-run-codex-from-iphone-android/',
];

function decodeXmlEntities(value) {
  return value
    .replaceAll('&amp;', '&')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&apos;', "'");
}

export function validateDmgUrl(rawUrl) {
  if (typeof rawUrl !== 'string' || rawUrl.trim() === '') {
    throw new Error('DMG URL must be a non-empty string');
  }
  const trimmed = rawUrl.trim();
  if (!ALLOWED_DMG_URL_PREFIXES.some((prefix) => trimmed.startsWith(prefix))) {
    throw new Error(
      `DMG URL must start with ${ALLOWED_DMG_URL_PREFIXES.join(' or ')}: ${trimmed}`,
    );
  }
  let parsed;
  try {
    parsed = new URL(trimmed);
  } catch {
    throw new Error(`Invalid DMG URL syntax: ${trimmed}`);
  }
  if (parsed.protocol !== 'https:' || parsed.hostname !== 'github.com') {
    throw new Error(`Unexpected DMG URL origin: ${parsed.origin}`);
  }
  if (
    !ALLOWED_DMG_PATH_PREFIXES.some((prefix) =>
      parsed.pathname.startsWith(prefix),
    ) ||
    !parsed.pathname.toLowerCase().endsWith('.dmg')
  ) {
    throw new Error(
      `DMG URL path must point to a .dmg release asset: ${trimmed}`,
    );
  }
  if (
    trimmed.includes('..') ||
    trimmed.toLowerCase().includes('%2e%2e') ||
    trimmed.includes('\\') ||
    parsed.pathname.includes('..') ||
    parsed.username ||
    parsed.password
  ) {
    throw new Error(`Unsafe DMG URL: ${trimmed}`);
  }
  if (parsed.search || parsed.hash) {
    throw new Error(
      `DMG URL must not contain query or hash components: ${trimmed}`,
    );
  }
  return trimmed;
}

export function parseAppcastXml(xml) {
  if (typeof xml !== 'string' || !xml.includes('<rss')) {
    throw new Error('Invalid Sparkle appcast XML: missing <rss> root');
  }
  const itemMatch = xml.match(/<item\b[^>]*>([\s\S]*?)<\/item>/);
  if (!itemMatch) {
    throw new Error('Invalid Sparkle appcast XML: missing <item>');
  }
  const item = itemMatch[1];

  const versionMatch = item.match(
    /<sparkle:shortVersionString>\s*([^<]+?)\s*<\/sparkle:shortVersionString>/,
  );
  const buildMatch = item.match(
    /<sparkle:version>\s*([^<]+?)\s*<\/sparkle:version>/,
  );
  const notesMatch = item.match(
    /<sparkle:releaseNotesLink>\s*([^<]+?)\s*<\/sparkle:releaseNotesLink>/,
  );
  const pubDateMatch = item.match(/<pubDate>\s*([^<]+?)\s*<\/pubDate>/);
  const enclosureMatch = item.match(/<enclosure\b([\s\S]*?)\/?>/);

  if (!versionMatch) {
    throw new Error(
      'Invalid Sparkle appcast XML: missing <sparkle:shortVersionString>',
    );
  }
  if (!buildMatch) {
    throw new Error('Invalid Sparkle appcast XML: missing <sparkle:version>');
  }
  if (!enclosureMatch) {
    throw new Error('Invalid Sparkle appcast XML: missing <enclosure>');
  }

  const enclosureAttrs = enclosureMatch[1];
  const urlAttrMatch = enclosureAttrs.match(/\burl="([^"]+)"/);
  const sigAttrMatch = enclosureAttrs.match(/\bsparkle:edSignature="([^"]+)"/);

  if (!urlAttrMatch) {
    throw new Error('Invalid Sparkle appcast XML: missing enclosure/@url');
  }
  if (!sigAttrMatch || sigAttrMatch[1].trim() === '') {
    throw new Error(
      'Invalid Sparkle appcast XML: missing enclosure/@sparkle:edSignature',
    );
  }

  const version = decodeXmlEntities(versionMatch[1].trim());
  const build = decodeXmlEntities(buildMatch[1].trim());
  if (!/^\d+$/.test(build)) {
    throw new Error(`Invalid Sparkle build number: ${build}`);
  }

  const dmgUrl = validateDmgUrl(decodeXmlEntities(urlAttrMatch[1]));
  const releaseNotesUrl = notesMatch
    ? decodeXmlEntities(notesMatch[1].trim())
    : '';
  const pubDate = pubDateMatch ? decodeXmlEntities(pubDateMatch[1].trim()) : '';

  return {
    version,
    build,
    dmgUrl,
    releaseNotesUrl,
    ...(pubDate ? { pubDate } : {}),
  };
}

export function rewriteLegacyOriginUrls(text) {
  return text
    .replaceAll(`${LEGACY_PAGES_ORIGIN}/install/`, `${SITE_ORIGIN}/`)
    .replaceAll(`${LEGACY_PAGES_ORIGIN}/install`, `${SITE_ORIGIN}/`)
    .replaceAll(`${LEGACY_PAGES_ORIGIN}/mac/`, `${SITE_ORIGIN}/mac`)
    .replaceAll(`${LEGACY_PAGES_ORIGIN}/mac`, `${SITE_ORIGIN}/mac`)
    .replaceAll(`${LEGACY_PAGES_ORIGIN}/`, `${SITE_ORIGIN}/`)
    .replaceAll(`${LEGACY_SITE_ORIGIN}/`, `${SITE_ORIGIN}/`)
    .replaceAll('href="../install/"', 'href="/"')
    .replaceAll('href="../mac/"', 'href="/mac"');
}

function copyDirectory(srcDir, destDir) {
  fs.mkdirSync(destDir, { recursive: true });
  for (const entry of fs.readdirSync(srcDir, { withFileTypes: true })) {
    const srcPath = path.join(srcDir, entry.name);
    const destPath = path.join(destDir, entry.name);
    if (entry.isDirectory()) {
      copyDirectory(srcPath, destPath);
    } else if (entry.isFile()) {
      fs.copyFileSync(srcPath, destPath);
    }
  }
}

export function generateSitemapXml(origin = SITE_ORIGIN) {
  const entries = SITEMAP_PATHS.map(
    (pathname) => `  <url>\n    <loc>${origin}${pathname}</loc>\n  </url>`,
  ).join('\n');
  return `<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n${entries}\n</urlset>\n`;
}

export function prepareAssets({
  docsDir = path.join(DEFAULT_REPO_ROOT, 'docs'),
  publicDir = path.join(DEFAULT_SITE_DIR, 'public'),
  dataDir = path.join(DEFAULT_SITE_DIR, 'src', 'data'),
} = {}) {
  const appcastPath = path.join(docsDir, 'sparkle', 'appcast.xml');
  if (!fs.existsSync(appcastPath)) {
    throw new Error(`Sparkle appcast not found: ${appcastPath}`);
  }
  const appcastXml = fs.readFileSync(appcastPath, 'utf8');
  const release = parseAppcastXml(appcastXml);

  fs.rmSync(publicDir, { recursive: true, force: true });
  fs.mkdirSync(publicDir, { recursive: true });
  fs.mkdirSync(dataDir, { recursive: true });

  // 1. Copy shared images and app screenshot WebP assets
  copyDirectory(path.join(docsDir, 'images'), path.join(publicDir, 'images'));
  const installAssetsDir = path.join(docsDir, 'install', 'assets');
  if (fs.existsSync(installAssetsDir)) {
    copyDirectory(installAssetsDir, path.join(publicDir, 'assets'));
  }

  // 2. Preserve legacy SEO / architecture subpages under their existing URLs
  for (const pageDir of [
    'architecture',
    'codex-remote-control',
    'how-to-run-codex-from-iphone-android',
  ]) {
    const src = path.join(docsDir, pageDir);
    if (!fs.existsSync(src)) continue;
    const dest = path.join(publicDir, pageDir);
    copyDirectory(src, dest);
    const indexPath = path.join(dest, 'index.html');
    if (fs.existsSync(indexPath)) {
      const html = fs.readFileSync(indexPath, 'utf8');
      fs.writeFileSync(indexPath, rewriteLegacyOriginUrls(html));
    }
  }

  // 3. Copy Sparkle appcast verbatim to preserve exact signature bytes
  const sparkleDir = path.join(publicDir, 'sparkle');
  fs.mkdirSync(sparkleDir, { recursive: true });
  fs.writeFileSync(path.join(sparkleDir, 'appcast.xml'), appcastXml);

  // 4. Write latest-release.json for both Worker runtime and Astro build-time import
  const releaseJson = `${JSON.stringify(release, null, 2)}\n`;
  fs.writeFileSync(path.join(publicDir, 'latest-release.json'), releaseJson);
  fs.writeFileSync(path.join(dataDir, 'latest-release.json'), releaseJson);

  // 5. Generate robots.txt and sitemap.xml for the canonical origin
  fs.writeFileSync(
    path.join(publicDir, 'robots.txt'),
    `User-agent: *\nAllow: /\n\nSitemap: ${SITE_ORIGIN}/sitemap.xml\n`,
  );
  fs.writeFileSync(path.join(publicDir, 'sitemap.xml'), generateSitemapXml());

  return { release, publicDir, dataDir };
}

const isDirectExecution =
  process.argv[1] &&
  path.resolve(process.argv[1]) === fileURLToPath(import.meta.url);

if (isDirectExecution) {
  const { release, publicDir } = prepareAssets();
  console.log(
    `Prepared site assets in ${publicDir} (macOS v${release.version}+${release.build})`,
  );
}
