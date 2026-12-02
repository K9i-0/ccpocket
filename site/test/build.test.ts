import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { describe, expect, it } from 'vitest';
import {
  DEFAULT_REPO_ROOT,
  DEFAULT_SITE_DIR,
  generateSitemapXml,
  parseAppcastXml,
  prepareAssets,
  validateDmgUrl,
} from '../scripts/prepare-assets.mjs';
import {
  loadRepoChangelog,
  parseChangelog,
  renderInlineMarkdown,
} from '../src/data/changelog.js';

const VALID_APPCAST = `<?xml version="1.0" encoding="utf-8"?>
<rss version="2.0"
     xmlns:sparkle="http://www.andymatuschak.org/xml-namespaces/sparkle"
     xmlns:dc="http://purl.org/dc/elements/1.1/">
  <channel>
    <title>CC Pocket macOS Updates</title>
    <link>https://k9i-0.github.io/ccpocket/sparkle/appcast.xml</link>
    <item>
      <title>Version 1.191.1</title>
      <pubDate>Sun, 29 Nov 2026 00:00:00 +0000</pubDate>
      <sparkle:version>353</sparkle:version>
      <sparkle:shortVersionString>1.191.1</sparkle:shortVersionString>
      <sparkle:releaseNotesLink>https://github.com/K9i-0/ccpocket/releases/tag/macos/v1.191.1%2B353</sparkle:releaseNotesLink>
      <enclosure
        url="https://github.com/K9i-0/ccpocket/releases/download/macos/v1.191.1%2B353/CC-Pocket-macos-v1.191.1.dmg"
        sparkle:version="353"
        sparkle:shortVersionString="1.191.1"
        sparkle:edSignature="abc123==" length="74028538"
        type="application/octet-stream" />
    </item>
  </channel>
</rss>`;

describe('validateDmgUrl', () => {
  it('accepts valid GitHub release DMG URLs for K9i-0/sozoro and legacy K9i-0/ccpocket', () => {
    const legacyUrl =
      'https://github.com/K9i-0/ccpocket/releases/download/macos/v1.191.1%2B353/CC-Pocket-macos-v1.191.1.dmg';
    expect(validateDmgUrl(legacyUrl)).toBe(legacyUrl);
    const sozoroUrl =
      'https://github.com/K9i-0/sozoro/releases/download/macos/v1.196.0%2B360/Sozoro-macos-v1.196.0.dmg';
    expect(validateDmgUrl(sozoroUrl)).toBe(sozoroUrl);
  });

  it('rejects untrusted hosts, protocols, non-DMG files, and traversal', () => {
    const invalidUrls = [
      '',
      'http://github.com/K9i-0/ccpocket/releases/download/macos/v1.0.0/app.dmg',
      'https://evil.example/K9i-0/ccpocket/releases/download/macos/v1.0.0/app.dmg',
      'https://github.com/other/ccpocket/releases/download/macos/v1.0.0/app.dmg',
      'https://github.com/K9i-0/ccpocket/releases/download/macos/v1.0.0/app.zip',
      'https://github.com/K9i-0/ccpocket/releases/download/macos/v1.0.0/../../evil.dmg',
      'https://github.com/K9i-0/ccpocket/releases/download/macos/v1.0.0/app.dmg?redirect=evil',
      'https://github.com/K9i-0/ccpocket/releases/download/macos/v1.0.0/app.dmg#frag',
    ];
    for (const candidate of invalidUrls) {
      expect(() => validateDmgUrl(candidate), candidate).toThrow();
    }
  });
});

describe('parseAppcastXml', () => {
  it('extracts version, build, dmgUrl, releaseNotesUrl, and pubDate', () => {
    expect(parseAppcastXml(VALID_APPCAST)).toEqual({
      version: '1.191.1',
      build: '353',
      dmgUrl:
        'https://github.com/K9i-0/ccpocket/releases/download/macos/v1.191.1%2B353/CC-Pocket-macos-v1.191.1.dmg',
      releaseNotesUrl:
        'https://github.com/K9i-0/ccpocket/releases/tag/macos/v1.191.1%2B353',
      pubDate: 'Sun, 29 Nov 2026 00:00:00 +0000',
    });
  });

  it('rejects appcast XML with untrusted enclosure URL', () => {
    const tampered = VALID_APPCAST.replace(
      'https://github.com/K9i-0/ccpocket/releases/download/macos/v1.191.1%2B353/CC-Pocket-macos-v1.191.1.dmg',
      'https://attacker.example/malware.dmg',
    );
    expect(() => parseAppcastXml(tampered)).toThrow(/DMG URL must start with/);
  });

  it('rejects appcast XML missing sparkle:edSignature', () => {
    const unsigned = VALID_APPCAST.replace('sparkle:edSignature="abc123=="', '');
    expect(() => parseAppcastXml(unsigned)).toThrow(/sparkle:edSignature/);
  });
});

describe('changelog parser', () => {
  it('parses Keep a Changelog entries and skips Unreleased', () => {
    const sample = `# Changelog
## [Unreleased]
### Added
- Draft item

## [1.191.1] - 2026-11-28
### Fixed
- Fixed \`bridge\` startup issue ([PR](https://github.com/K9i-0/ccpocket))

## [1.191.0] - 2026-11-27
### Added
- **Toast**: Frosted pill notices
`;
    const parsed = parseChangelog(sample, 10);
    expect(parsed).toHaveLength(2);
    expect(parsed[0].version).toBe('1.191.1');
    expect(parsed[0].date).toBe('2026-11-28');
    expect(parsed[0].sections[0].kind).toBe('Fixed');
    expect(renderInlineMarkdown(parsed[0].sections[0].items[0])).toContain(
      '<code>bridge</code>',
    );
    expect(renderInlineMarkdown(parsed[0].sections[0].items[0])).toContain(
      'href="https://github.com/K9i-0/ccpocket"',
    );
    expect(renderInlineMarkdown(parsed[1].sections[0].items[0])).toContain(
      '<strong>Toast</strong>',
    );
  });

  it('escapes raw HTML tags in changelog bullets safely', () => {
    const rendered = renderInlineMarkdown('Safe <script>alert(1)</script> `<b>ok</b>`');
    expect(rendered).not.toContain('<script>');
    expect(rendered).toContain('&lt;script&gt;');
    expect(rendered).toContain('<code>&lt;b&gt;ok&lt;/b&gt;</code>');
  });

  it('loads real repository CHANGELOG.md', () => {
    const releases = loadRepoChangelog(5);
    expect(releases.length).toBeGreaterThan(0);
    expect(releases[0].version).toMatch(/^\d+\.\d+\.\d+/);
  });
});

describe('prepareAssets and Astro dist output', () => {
  it('prepares public assets, latest-release.json, sitemap, and sparkle appcast', () => {
    const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), 'ccpocket-site-prep-'));
    try {
      const publicDir = path.join(tmpDir, 'public');
      const dataDir = path.join(tmpDir, 'data');
      const { release } = prepareAssets({
        docsDir: path.join(DEFAULT_REPO_ROOT, 'docs'),
        publicDir,
        dataDir,
      });

      expect(release.dmgUrl).toMatch(
        /^https:\/\/github\.com\/K9i-0\/(ccpocket|sozoro)\/releases\/download\/.*\.dmg$/,
      );
      expect(
        JSON.parse(fs.readFileSync(path.join(publicDir, 'latest-release.json'), 'utf8')),
      ).toEqual(release);
      expect(
        JSON.parse(fs.readFileSync(path.join(dataDir, 'latest-release.json'), 'utf8')),
      ).toEqual(release);
      expect(fs.readFileSync(path.join(publicDir, 'sparkle', 'appcast.xml'), 'utf8')).toContain(
        '<rss version="2.0"',
      );
      expect(fs.readFileSync(path.join(publicDir, 'robots.txt'), 'utf8')).toContain(
        'Sitemap: https://sozoro.k9i.app/sitemap.xml',
      );
      const sitemap = generateSitemapXml();
      expect(sitemap).toContain('<loc>https://sozoro.k9i.app/features/</loc>');
      expect(sitemap).toContain('<loc>https://sozoro.k9i.app/ja/docs/getting-started/</loc>');
    } finally {
      fs.rmSync(tmpDir, { recursive: true, force: true });
    }
  });

  it('verifies Astro build output in site/dist contains all core routes', () => {
    const distDir = path.join(DEFAULT_SITE_DIR, 'dist');
    const expectedFiles = [
      'index.html',
      'features/index.html',
      'download/index.html',
      'mac/index.html',
      'changelog/index.html',
      'docs/index.html',
      'docs/getting-started/index.html',
      'docs/agents/index.html',
      'docs/remote-access/index.html',
      'docs/features-guide/index.html',
      'docs/security/index.html',
      'docs/troubleshooting/index.html',
      'ja/docs/index.html',
      'ja/docs/getting-started/index.html',
      'ja/docs/agents/index.html',
      'ja/docs/remote-access/index.html',
      'ja/docs/features-guide/index.html',
      'ja/docs/security/index.html',
      'ja/docs/troubleshooting/index.html',
      'sparkle/appcast.xml',
      'latest-release.json',
      'robots.txt',
      'sitemap.xml',
      'architecture/index.html',
    ];
    for (const relPath of expectedFiles) {
      expect(fs.existsSync(path.join(distDir, relPath)), `missing ${relPath}`).toBe(true);
    }

    const indexHtml = fs.readFileSync(path.join(distDir, 'index.html'), 'utf8');
    expect(indexHtml).toContain('data-smart-cta');
    expect(indexHtml).toContain('href="/features/"');
    expect(indexHtml).toContain('href="/download/"');
    expect(indexHtml).toContain('href="/changelog/"');

    expect(indexHtml).toContain('<link rel="canonical" href="https://sozoro.k9i.app/">');
    expect(indexHtml).toContain('"url":"https://sozoro.k9i.app/"');
    expect(indexHtml).not.toContain('ccpocket.k9i.app');
    // The old name appears once in the meta description and once in the hero.
    expect(indexHtml).toMatch(/<meta name="description" content="[^"]*Formerly CC Pocket\."/);
    expect(indexHtml).toContain('data-i18n="homeFormerly">Formerly CC Pocket<');

    // Markdown docs get the Homebrew cask name from src/data/install.json.
    const { homebrewCask } = JSON.parse(
      fs.readFileSync(path.join(DEFAULT_SITE_DIR, 'src', 'data', 'install.json'), 'utf8'),
    );
    for (const relPath of ['docs/getting-started/index.html', 'ja/docs/getting-started/index.html']) {
      const html = fs.readFileSync(path.join(distDir, relPath), 'utf8');
      expect(html, relPath).not.toContain('{{');
      expect(html.replace(/<[^>]+>/g, ''), relPath).toContain(
        `brew install --cask ${homebrewCask}`,
      );
      expect(html, relPath).toContain(`<link rel="canonical" href="https://sozoro.k9i.app/${relPath.replace('index.html', '')}">`);
    }

    const architectureHtml = fs.readFileSync(
      path.join(distDir, 'architecture', 'index.html'),
      'utf8',
    );
    expect(architectureHtml).not.toContain('ccpocket.k9i.app');

    const macHtml = fs.readFileSync(path.join(distDir, 'mac', 'index.html'), 'utf8');
    expect(macHtml).toContain('href="/download/macos"');
  });
});
