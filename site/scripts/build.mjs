import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

export const SITE_ORIGIN = 'https://ccpocket.k9i.app';
export const LEGACY_PAGES_ORIGIN = 'https://k9i-0.github.io/ccpocket';
export const ALLOWED_DMG_URL_PREFIX =
  'https://github.com/K9i-0/ccpocket/releases/download/';

const scriptDir = path.dirname(fileURLToPath(import.meta.url));
export const DEFAULT_SITE_DIR = path.resolve(scriptDir, '..');
export const DEFAULT_REPO_ROOT = path.resolve(DEFAULT_SITE_DIR, '..');

function decodeXmlEntities(value) {
  return value
    .replaceAll('&amp;', '&')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&apos;', "'");
}

function escapeHtml(value) {
  return value
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&#39;');
}

export function validateDmgUrl(rawUrl) {
  if (typeof rawUrl !== 'string' || rawUrl.trim() === '') {
    throw new Error('DMG URL must be a non-empty string');
  }
  const trimmed = rawUrl.trim();
  if (!trimmed.startsWith(ALLOWED_DMG_URL_PREFIX)) {
    throw new Error(
      `DMG URL must start with ${ALLOWED_DMG_URL_PREFIX}: ${trimmed}`,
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
    !parsed.pathname.startsWith('/K9i-0/ccpocket/releases/download/') ||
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

function rewriteCanonicalAndOriginUrls(html) {
  return html
    .replaceAll(`${LEGACY_PAGES_ORIGIN}/install/`, `${SITE_ORIGIN}/`)
    .replaceAll(`${LEGACY_PAGES_ORIGIN}/install`, `${SITE_ORIGIN}/`)
    .replaceAll(`${LEGACY_PAGES_ORIGIN}/mac/`, `${SITE_ORIGIN}/mac`)
    .replaceAll(`${LEGACY_PAGES_ORIGIN}/mac`, `${SITE_ORIGIN}/mac`)
    .replaceAll(`${LEGACY_PAGES_ORIGIN}/`, `${SITE_ORIGIN}/`);
}

function injectMacosDownloadMetadata(html, release) {
  const safeVersion = escapeHtml(`v${release.version}`);

  // Rewrite links carrying data-macos-download to /download/macos regardless of
  // attribute order inside the opening <a> tag.
  let output = html.replace(/<a\b[^>]*\bdata-macos-download\b[^>]*>/g, (tag) => {
    if (/\bhref="[^"]*"/.test(tag)) {
      return tag.replace(/\bhref="[^"]*"/, 'href="/download/macos"');
    }
    return tag.replace('<a', '<a href="/download/macos"');
  });

  // Update visible version badges marked with data-macos-version.
  output = output.replace(
    /(<span\b[^>]*\bdata-macos-version\b[^>]*>)[\s\S]*?<\/span\s*>/g,
    `$1${safeVersion}</span>`,
  );

  return output;
}

export function transformLandingHtml(html, release) {
  let output = rewriteCanonicalAndOriginUrls(html);
  output = output
    .replaceAll('href="../images/', 'href="/images/')
    .replaceAll('src="../images/', 'src="/images/')
    .replaceAll('href="./style.css"', 'href="/style.css"')
    .replaceAll('src="./app.js"', 'src="/app.js"')
    .replaceAll('src="./assets/', 'src="/assets/')
    .replaceAll(
      'href="../how-to-run-codex-from-iphone-android/"',
      'href="/how-to-run-codex-from-iphone-android/"',
    )
    .replaceAll('href="../mac/"', 'href="/mac"');

  return injectMacosDownloadMetadata(output, release);
}

export function transformMacHtml(html, release) {
  let output = rewriteCanonicalAndOriginUrls(html);
  output = output
    .replaceAll('href="../images/', 'href="/images/')
    .replaceAll('src="../images/', 'src="/images/')
    .replaceAll('href="./style.css"', 'href="/mac/style.css"')
    .replaceAll('src="./app.js"', 'src="/mac/app.js"')
    .replaceAll('href="../install/"', 'href="/"');

  return injectMacosDownloadMetadata(output, release);
}

export function transformSubpageHtml(html) {
  return rewriteCanonicalAndOriginUrls(html)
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

export function buildSite({
  docsDir = path.join(DEFAULT_REPO_ROOT, 'docs'),
  distDir = path.join(DEFAULT_SITE_DIR, 'dist'),
} = {}) {
  const appcastPath = path.join(docsDir, 'sparkle', 'appcast.xml');
  if (!fs.existsSync(appcastPath)) {
    throw new Error(`Sparkle appcast not found: ${appcastPath}`);
  }
  const appcastXml = fs.readFileSync(appcastPath, 'utf8');
  const release = parseAppcastXml(appcastXml);

  fs.rmSync(distDir, { recursive: true, force: true });
  fs.mkdirSync(distDir, { recursive: true });

  // 1. Landing page (docs/install -> dist/)
  const installDir = path.join(docsDir, 'install');
  const landingHtml = fs.readFileSync(path.join(installDir, 'index.html'), 'utf8');
  fs.writeFileSync(
    path.join(distDir, 'index.html'),
    transformLandingHtml(landingHtml, release),
  );
  fs.copyFileSync(
    path.join(installDir, 'style.css'),
    path.join(distDir, 'style.css'),
  );
  fs.copyFileSync(
    path.join(installDir, 'app.js'),
    path.join(distDir, 'app.js'),
  );
  copyDirectory(path.join(installDir, 'assets'), path.join(distDir, 'assets'));

  // 2. Mac landing page (docs/mac -> dist/mac/)
  const macSrcDir = path.join(docsDir, 'mac');
  const macDistDir = path.join(distDir, 'mac');
  fs.mkdirSync(macDistDir, { recursive: true });
  const macHtml = fs.readFileSync(path.join(macSrcDir, 'index.html'), 'utf8');
  fs.writeFileSync(
    path.join(macDistDir, 'index.html'),
    transformMacHtml(macHtml, release),
  );
  fs.copyFileSync(
    path.join(macSrcDir, 'style.css'),
    path.join(macDistDir, 'style.css'),
  );
  fs.copyFileSync(
    path.join(macSrcDir, 'app.js'),
    path.join(macDistDir, 'app.js'),
  );

  // 3. Shared images
  copyDirectory(path.join(docsDir, 'images'), path.join(distDir, 'images'));

  // 4. Additional public pages
  for (const pageDir of [
    'architecture',
    'codex-remote-control',
    'how-to-run-codex-from-iphone-android',
  ]) {
    const src = path.join(docsDir, pageDir);
    if (!fs.existsSync(src)) continue;
    const dest = path.join(distDir, pageDir);
    copyDirectory(src, dest);
    const indexPath = path.join(dest, 'index.html');
    if (fs.existsSync(indexPath)) {
      const html = fs.readFileSync(indexPath, 'utf8');
      fs.writeFileSync(indexPath, transformSubpageHtml(html));
    }
  }

  // 5. Sparkle appcast (copied verbatim to preserve exact feed bytes)
  const sparkleDistDir = path.join(distDir, 'sparkle');
  fs.mkdirSync(sparkleDistDir, { recursive: true });
  fs.writeFileSync(path.join(sparkleDistDir, 'appcast.xml'), appcastXml);

  // 6. Generated release metadata for Worker /download/macos
  fs.writeFileSync(
    path.join(distDir, 'latest-release.json'),
    `${JSON.stringify(release, null, 2)}\n`,
  );

  // 7. robots.txt & sitemap.xml for ccpocket.k9i.app
  fs.writeFileSync(
    path.join(distDir, 'robots.txt'),
    `User-agent: *\nAllow: /\n\nSitemap: ${SITE_ORIGIN}/sitemap.xml\n`,
  );

  const sitemapSrcPath = path.join(docsDir, 'sitemap.xml');
  const sitemapXml = fs.existsSync(sitemapSrcPath)
    ? rewriteCanonicalAndOriginUrls(fs.readFileSync(sitemapSrcPath, 'utf8'))
    : `<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n  <url><loc>${SITE_ORIGIN}/</loc></url>\n  <url><loc>${SITE_ORIGIN}/mac</loc></url>\n</urlset>\n`;
  fs.writeFileSync(path.join(distDir, 'sitemap.xml'), sitemapXml);

  return { release, distDir };
}

const isDirectExecution =
  process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url);

if (isDirectExecution) {
  const { release, distDir } = buildSite();
  console.log(
    `Built ccpocket-site into ${distDir} (macOS v${release.version}+${release.build})`,
  );
}
