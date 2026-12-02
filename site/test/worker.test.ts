import { describe, expect, it } from 'vitest';
import worker, { CANONICAL_ORIGIN, LEGACY_HOST } from '../src/index.js';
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
        new Request(`https://sozoro.k9i.app${pathname}`),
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
      new Request('https://sozoro.k9i.app/download/macos', { method: 'HEAD' }),
      env,
    );
    expect(headRes.status).toBe(302);
    expect(headRes.headers.get('Location')).toBe(VALID_DMG_URL);

    const postRes = await worker.fetch(
      new Request('https://sozoro.k9i.app/download/macos', { method: 'POST' }),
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
      new Request('https://sozoro.k9i.app/download/macos'),
      env,
    );
    expect(response.status).toBe(503);
    expect(response.headers.get('Location')).toBeNull();
    expect(response.headers.get('Cache-Control')).toBe('no-store');
  });

  it('returns 503 when latest-release.json is missing', async () => {
    const env: Env = { ASSETS: createMockAssets({}) };
    const response = await worker.fetch(
      new Request('https://sozoro.k9i.app/download/macos'),
      env,
    );
    expect(response.status).toBe(503);
    expect(response.headers.get('Cache-Control')).toBe('no-store');
  });

  it('redirects /install and /install/ with 301 while preserving query string', async () => {
    const env = createEnv();

    const withLang = await worker.fetch(
      new Request('https://sozoro.k9i.app/install?lang=ja'),
      env,
    );
    expect(withLang.status).toBe(301);
    expect(withLang.headers.get('Location')).toBe('/?lang=ja');

    const trailingSlash = await worker.fetch(
      new Request('https://sozoro.k9i.app/install/?lang=ko&utm=test'),
      env,
    );
    expect(trailingSlash.status).toBe(301);
    expect(trailingSlash.headers.get('Location')).toBe('/?lang=ko&utm=test');

    const plain = await worker.fetch(
      new Request('https://sozoro.k9i.app/install'),
      env,
    );
    expect(plain.status).toBe(301);
    expect(plain.headers.get('Location')).toBe('/');
  });

  it('serves LP directly at / with 200 and security headers', async () => {
    const env = createEnv();
    const response = await worker.fetch(
      new Request('https://sozoro.k9i.app/?lang=ja'),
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
      'https://sozoro.k9i.app/mac',
      'https://sozoro.k9i.app/mac/',
      'https://sozoro.k9i.app/mac?lang=ja',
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
      new Request('https://sozoro.k9i.app/sparkle/appcast.xml'),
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
      new Request('https://sozoro.k9i.app/architecture/'),
      env,
    );
    expect(okRes.status).toBe(200);
    expect(await okRes.text()).toContain('Architecture');
    expect(okRes.headers.get('X-Content-Type-Options')).toBe('nosniff');

    const notFound = await worker.fetch(
      new Request('https://sozoro.k9i.app/does-not-exist'),
      env,
    );
    expect(notFound.status).toBe(404);
    expect(notFound.headers.get('X-Content-Type-Options')).toBe('nosniff');
  });
});

describe('legacy host ccpocket.k9i.app', () => {
  const legacy = `https://${LEGACY_HOST}`;

  it('redirects pages to the canonical origin with 301, keeping path and query', async () => {
    const env = createEnv();
    const cases: Array<[string, string]> = [
      ['/', '/'],
      ['/?lang=ja', '/?lang=ja'],
      ['/mac?lang=ko&utm=test', '/mac?lang=ko&utm=test'],
      ['/docs/getting-started/', '/docs/getting-started/'],
      ['/ja/docs/troubleshooting/?a=1', '/ja/docs/troubleshooting/?a=1'],
      ['/install?lang=ja', '/install?lang=ja'],
      ['/latest-release.json', '/latest-release.json'],
      ['/images/install-social.png', '/images/install-social.png'],
      ['/sparkle/', '/sparkle/'],
      ['/does-not-exist', '/does-not-exist'],
    ];
    for (const [from, to] of cases) {
      for (const method of ['GET', 'HEAD']) {
        const response = await worker.fetch(
          new Request(`${legacy}${from}`, { method }),
          env,
        );
        expect(response.status, `${method} ${from}`).toBe(301);
        expect(response.headers.get('Location'), `${method} ${from}`).toBe(
          `${CANONICAL_ORIGIN}${to}`,
        );
        expect(response.headers.get('X-Content-Type-Options')).toBe('nosniff');
        expect(await response.text()).toBe('');
      }
    }
    expect(CANONICAL_ORIGIN).toBe('https://sozoro.k9i.app');
  });

  it('keeps the method of non-read requests with 308', async () => {
    const response = await worker.fetch(
      new Request(`${legacy}/docs/`, { method: 'POST' }),
      createEnv(),
    );
    expect(response.status).toBe(308);
    expect(response.headers.get('Location')).toBe(`${CANONICAL_ORIGIN}/docs/`);
  });

  it('still serves /sparkle/appcast.xml directly for shipped macOS apps', async () => {
    const env = createEnv();
    for (const method of ['GET', 'HEAD']) {
      const response = await worker.fetch(
        new Request(`${legacy}/sparkle/appcast.xml`, { method }),
        env,
      );
      expect(response.status).toBe(200);
      expect(response.headers.get('Location')).toBeNull();
      expect(response.headers.get('Content-Type')).toBe(
        'application/xml; charset=utf-8',
      );
      expect(response.headers.get('Cache-Control')).toBe('public, max-age=60');
      if (method === 'GET') {
        expect(await response.text()).toContain('<rss version="2.0">');
      }
    }
  });

  it('still answers /download/macos directly with a 302 to the DMG', async () => {
    const env = createEnv();
    for (const pathname of ['/download/macos', '/download/macos/']) {
      for (const method of ['GET', 'HEAD']) {
        const response = await worker.fetch(
          new Request(`${legacy}${pathname}`, { method }),
          env,
        );
        expect(response.status).toBe(302);
        expect(response.headers.get('Location')).toBe(VALID_DMG_URL);
        expect(response.headers.get('Cache-Control')).toBe('no-store');
      }
    }
    const post = await worker.fetch(
      new Request(`${legacy}/download/macos`, { method: 'POST' }),
      env,
    );
    expect(post.status).toBe(405);
  });

  it('does not redirect workers.dev, localhost, or look-alike hosts', async () => {
    const env = createEnv();
    for (const origin of [
      'https://ccpocket-site.example.workers.dev',
      'http://localhost:8787',
      'http://127.0.0.1:8787',
      'https://sozoro.k9i.app',
      'https://ccpocket.k9i.app.example.com',
    ]) {
      const page = await worker.fetch(new Request(`${origin}/mac?lang=ja`), env);
      expect(page.status, origin).toBe(200);
      expect(page.headers.get('Location'), origin).toBeNull();
      expect(await page.text()).toContain('Mac Page');

      const feed = await worker.fetch(
        new Request(`${origin}/sparkle/appcast.xml`),
        env,
      );
      expect(feed.status, origin).toBe(200);
    }
  });
});
