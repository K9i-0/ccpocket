import { describe, expect, it } from 'vitest';
import worker from '../src/index.js';
import { parseLatestRelease, validateDmgUrl } from '../src/release.js';

const VALID_DMG_URL =
  'https://github.com/K9i-0/ccpocket/releases/download/macos/v1.191.1%2B353/CC-Pocket-macos-v1.191.1.dmg';

function createMockAssets(files: Record<string, { body: string; contentType?: string }>) {
  return {
    async fetch(input: RequestInfo | URL): Promise<Response> {
      const request = input instanceof Request ? input : new Request(input);
      const url = new URL(request.url);
      const entry = files[url.pathname];
      if (!entry) {
        return new Response('Not Found', { status: 404 });
      }
      return new Response(request.method === 'HEAD' ? null : entry.body, {
        status: 200,
        headers: {
          'Content-Type': entry.contentType ?? 'text/html; charset=utf-8',
        },
      });
    },
  } as unknown as Fetcher;
}

function createEnv(overrides?: Record<string, { body: string; contentType?: string }>): Env {
  const defaultFiles: Record<string, { body: string; contentType?: string }> = {
    '/': { body: '<html><body>LP</body></html>', contentType: 'text/html; charset=utf-8' },
    '/mac/': { body: '<html><body>Mac Page</body></html>', contentType: 'text/html; charset=utf-8' },
    '/sparkle/appcast.xml': {
      body: '<?xml version="1.0"?><rss version="2.0"></rss>',
      contentType: 'text/xml',
    },
    '/latest-release.json': {
      body: JSON.stringify({
        version: '1.191.1',
        build: '353',
        dmgUrl: VALID_DMG_URL,
        releaseNotesUrl:
          'https://github.com/K9i-0/ccpocket/releases/tag/macos/v1.191.1%2B353',
      }),
      contentType: 'application/json',
    },
    '/architecture/': {
      body: '<html><body>Architecture</body></html>',
      contentType: 'text/html; charset=utf-8',
    },
  };

  return {
    ASSETS: createMockAssets({ ...defaultFiles, ...overrides }),
  };
}

describe('release validation', () => {
  it('validates legitimate GitHub release DMG URLs for both sozoro and legacy ccpocket repos', () => {
    expect(validateDmgUrl(VALID_DMG_URL)).toBe(VALID_DMG_URL);
    const sozoroUrl =
      'https://github.com/K9i-0/sozoro/releases/download/macos/v1.196.0%2B360/Sozoro-macos-v1.196.0.dmg';
    expect(validateDmgUrl(sozoroUrl)).toBe(sozoroUrl);
  });

  it('rejects non-allowlisted DMG URLs in parseLatestRelease', () => {
    expect(() =>
      parseLatestRelease({
        version: '1.0.0',
        build: '1',
        dmgUrl: 'https://evil.example/CC-Pocket.dmg',
        releaseNotesUrl: '',
      }),
    ).toThrow(/DMG URL must start with/);
  });
});

describe('Worker routing', () => {
  it('redirects /download/macos and /download/macos/ with 302 and Cache-Control: no-store', async () => {
    const env = createEnv();

    for (const pathname of ['/download/macos', '/download/macos/']) {
      const response = await worker.fetch(
        new Request(`https://ccpocket.k9i.app${pathname}`),
        env,
      );
      expect(response.status).toBe(302);
      expect(response.headers.get('Location')).toBe(VALID_DMG_URL);
      expect(response.headers.get('Cache-Control')).toBe('no-store');
      expect(response.headers.get('X-Content-Type-Options')).toBe('nosniff');
    }
  });

  it('supports HEAD /download/macos and rejects POST /download/macos with 405', async () => {
    const env = createEnv();

    const headRes = await worker.fetch(
      new Request('https://ccpocket.k9i.app/download/macos', { method: 'HEAD' }),
      env,
    );
    expect(headRes.status).toBe(302);
    expect(headRes.headers.get('Location')).toBe(VALID_DMG_URL);

    const postRes = await worker.fetch(
      new Request('https://ccpocket.k9i.app/download/macos', { method: 'POST' }),
      env,
    );
    expect(postRes.status).toBe(405);
    expect(postRes.headers.get('Allow')).toBe('GET, HEAD');
  });

  it('rejects invalid DMG URLs in latest-release.json with 503 instead of redirecting', async () => {
    const env = createEnv({
      '/latest-release.json': {
        body: JSON.stringify({
          version: '1.191.1',
          build: '353',
          dmgUrl: 'https://evil.example/releases/download/fake.dmg',
          releaseNotesUrl: '',
        }),
        contentType: 'application/json',
      },
    });

    const response = await worker.fetch(
      new Request('https://ccpocket.k9i.app/download/macos'),
      env,
    );
    expect(response.status).toBe(503);
    expect(response.headers.get('Location')).toBeNull();
    expect(response.headers.get('Cache-Control')).toBe('no-store');
  });

  it('returns 503 when latest-release.json is missing', async () => {
    const env: Env = { ASSETS: createMockAssets({}) };
    const response = await worker.fetch(
      new Request('https://ccpocket.k9i.app/download/macos'),
      env,
    );
    expect(response.status).toBe(503);
    expect(response.headers.get('Cache-Control')).toBe('no-store');
  });

  it('redirects /install and /install/ with 301 while preserving query string', async () => {
    const env = createEnv();

    const withLang = await worker.fetch(
      new Request('https://ccpocket.k9i.app/install?lang=ja'),
      env,
    );
    expect(withLang.status).toBe(301);
    expect(withLang.headers.get('Location')).toBe('/?lang=ja');

    const trailingSlash = await worker.fetch(
      new Request('https://ccpocket.k9i.app/install/?lang=ko&utm=test'),
      env,
    );
    expect(trailingSlash.status).toBe(301);
    expect(trailingSlash.headers.get('Location')).toBe('/?lang=ko&utm=test');

    const plain = await worker.fetch(
      new Request('https://ccpocket.k9i.app/install'),
      env,
    );
    expect(plain.status).toBe(301);
    expect(plain.headers.get('Location')).toBe('/');
  });

  it('serves LP directly at / with 200 and security headers', async () => {
    const env = createEnv();
    const response = await worker.fetch(
      new Request('https://ccpocket.k9i.app/?lang=ja'),
      env,
    );
    expect(response.status).toBe(200);
    expect(await response.text()).toContain('LP');
    expect(response.headers.get('X-Content-Type-Options')).toBe('nosniff');
    expect(response.headers.get('Referrer-Policy')).toBe(
      'strict-origin-when-cross-origin',
    );
  });

  it('serves dedicated Mac page at both /mac and /mac/ with 200', async () => {
    const env = createEnv();

    for (const url of [
      'https://ccpocket.k9i.app/mac',
      'https://ccpocket.k9i.app/mac/',
      'https://ccpocket.k9i.app/mac?lang=ja',
    ]) {
      const response = await worker.fetch(new Request(url), env);
      expect(response.status).toBe(200);
      expect(await response.text()).toContain('Mac Page');
      expect(response.headers.get('X-Frame-Options')).toBe('SAMEORIGIN');
    }
  });

  it('serves /sparkle/appcast.xml with XML content type and 60s cache', async () => {
    const env = createEnv();
    const response = await worker.fetch(
      new Request('https://ccpocket.k9i.app/sparkle/appcast.xml'),
      env,
    );
    expect(response.status).toBe(200);
    expect(response.headers.get('Content-Type')).toBe(
      'application/xml; charset=utf-8',
    );
    expect(response.headers.get('Cache-Control')).toBe('public, max-age=60');
    expect(await response.text()).toContain('<rss version="2.0">');
  });

  it('passes through other static assets with security headers', async () => {
    const env = createEnv();
    const okRes = await worker.fetch(
      new Request('https://ccpocket.k9i.app/architecture/'),
      env,
    );
    expect(okRes.status).toBe(200);
    expect(await okRes.text()).toContain('Architecture');
    expect(okRes.headers.get('X-Content-Type-Options')).toBe('nosniff');

    const notFound = await worker.fetch(
      new Request('https://ccpocket.k9i.app/does-not-exist'),
      env,
    );
    expect(notFound.status).toBe(404);
    expect(notFound.headers.get('X-Content-Type-Options')).toBe('nosniff');
  });
});
