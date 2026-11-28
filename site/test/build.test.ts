import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { describe, expect, it } from 'vitest';
import {
  buildSite,
  DEFAULT_REPO_ROOT,
  parseAppcastXml,
  transformLandingHtml,
  transformMacHtml,
  validateDmgUrl,
} from '../scripts/build.mjs';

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
  it('accepts valid GitHub release DMG URLs for K9i-0/ccpocket', () => {
    const url =
      'https://github.com/K9i-0/ccpocket/releases/download/macos/v1.191.1%2B353/CC-Pocket-macos-v1.191.1.dmg';
    expect(validateDmgUrl(url)).toBe(url);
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

describe('HTML transforms and buildSite', () => {
  it('rewrites landing and Mac HTML links, versions, and canonical URLs', () => {
    const release = {
      version: '2.0.0',
      build: '400',
      dmgUrl:
        'https://github.com/K9i-0/ccpocket/releases/download/macos/v2.0.0%2B400/CC-Pocket-macos-v2.0.0.dmg',
      releaseNotesUrl: '',
    };

    const landing = transformLandingHtml(
      `<link rel="canonical" href="https://k9i-0.github.io/ccpocket/install/" />
       <meta property="og:url" content="https://k9i-0.github.io/ccpocket/install/" />
       <link rel="stylesheet" href="./style.css" />
       <img src="../images/icon.png" />
       <img src="./assets/chat.webp" />
       <a class="btn" href="https://example.invalid/old.dmg" data-macos-download><span data-macos-version
       >v1.0.0</span
       ><span class="arrow">↓</span></a>
       <a href="../mac/">Mac</a>`,
      release,
    );

    expect(landing).toContain('href="https://ccpocket.k9i.app/"');
    expect(landing).toContain('content="https://ccpocket.k9i.app/"');
    expect(landing).toContain('href="/style.css"');
    expect(landing).toContain('src="/images/icon.png"');
    expect(landing).toContain('src="/assets/chat.webp"');
    expect(landing).toContain('href="/download/macos"');
    expect(landing).toContain('>v2.0.0</span><span class="arrow">↓</span>');
    expect(landing).toContain('href="/mac"');

    const mac = transformMacHtml(
      `<link rel="stylesheet" href="./style.css" />
       <script src="./app.js" defer></script>
       <a href="../install/">Home</a>
       <a href="https://example.invalid/old.dmg" data-macos-download><span data-macos-version>v1.0.0</span></a>`,
      release,
    );

    expect(mac).toContain('href="/mac/style.css"');
    expect(mac).toContain('src="/mac/app.js"');
    expect(mac).toContain('href="/"');
    expect(mac).toContain('href="/download/macos"');
    expect(mac).toContain('<span data-macos-version>v2.0.0</span>');
  });

  it('builds site/dist cleanly from repository docs/', () => {
    const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), 'ccpocket-site-build-'));
    try {
      const { release } = buildSite({
        docsDir: path.join(DEFAULT_REPO_ROOT, 'docs'),
        distDir: tmpDir,
      });

      expect(release.dmgUrl).toMatch(
        /^https:\/\/github\.com\/K9i-0\/ccpocket\/releases\/download\/.*\.dmg$/,
      );

      const latestJson = JSON.parse(
        fs.readFileSync(path.join(tmpDir, 'latest-release.json'), 'utf8'),
      );
      expect(latestJson).toEqual(release);

      const indexHtml = fs.readFileSync(path.join(tmpDir, 'index.html'), 'utf8');
      expect(indexHtml).toContain('href="/download/macos"');
      expect(indexHtml).toContain('href="/style.css"');
      expect(indexHtml).toContain('href="https://ccpocket.k9i.app/"');
      expect(indexHtml).not.toContain('https://k9i-0.github.io/ccpocket');

      const macHtml = fs.readFileSync(
        path.join(tmpDir, 'mac', 'index.html'),
        'utf8',
      );
      expect(macHtml).toContain('href="/download/macos"');
      expect(macHtml).toContain('href="/mac/style.css"');
      expect(macHtml).toContain('href="https://ccpocket.k9i.app/mac"');

      const robots = fs.readFileSync(path.join(tmpDir, 'robots.txt'), 'utf8');
      expect(robots).toContain('Sitemap: https://ccpocket.k9i.app/sitemap.xml');

      const sitemap = fs.readFileSync(path.join(tmpDir, 'sitemap.xml'), 'utf8');
      expect(sitemap).toContain('<loc>https://ccpocket.k9i.app/</loc>');
      expect(sitemap).toContain('<loc>https://ccpocket.k9i.app/mac</loc>');

      const appcast = fs.readFileSync(
        path.join(tmpDir, 'sparkle', 'appcast.xml'),
        'utf8',
      );
      expect(appcast).toContain('<rss version="2.0"');
    } finally {
      fs.rmSync(tmpDir, { recursive: true, force: true });
    }
  });
});
