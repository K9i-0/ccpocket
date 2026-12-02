import { parseLatestRelease } from './release.js';

const SECURITY_HEADERS: ReadonlyArray<readonly [string, string]> = [
  ['X-Content-Type-Options', 'nosniff'],
  ['Referrer-Policy', 'strict-origin-when-cross-origin'],
  ['X-Frame-Options', 'SAMEORIGIN'],
  ['Permissions-Policy', 'camera=(), microphone=(), geolocation=()'],
];

function withSecurityHeaders(
  response: Response,
  extraHeaders?: Record<string, string>,
): Response {
  const headers = new Headers(response.headers);
  for (const [name, value] of SECURITY_HEADERS) {
    if (!headers.has(name)) {
      headers.set(name, value);
    }
  }
  if (extraHeaders) {
    for (const [name, value] of Object.entries(extraHeaders)) {
      headers.set(name, value);
    }
  }
  return new Response(response.body, {
    status: response.status,
    statusText: response.statusText,
    headers,
  });
}

function redirectResponse(
  location: string,
  status: 301 | 302 | 308,
  extraHeaders?: Record<string, string>,
): Response {
  const headers = new Headers({
    Location: location,
    ...extraHeaders,
  });
  for (const [name, value] of SECURITY_HEADERS) {
    headers.set(name, value);
  }
  return new Response(null, { status, headers });
}

export const CANONICAL_ORIGIN = 'https://sozoro.k9i.app';
export const LEGACY_HOST = 'ccpocket.k9i.app';

// Paths that shipped clients fetch without a browser. They keep being served
// on the legacy host exactly as before, so nothing depends on a client
// following a cross-host redirect:
// - /sparkle/appcast.xml: Sparkle feed URL built into macOS apps 1.192.0+.
// - /download/macos: stable DMG link used by the Homebrew cask, READMEs,
//   store listings and scripts (`curl -L`), already a 302 to GitHub.
const LEGACY_HOST_DIRECT_PATHS: ReadonlySet<string> = new Set([
  '/sparkle/appcast.xml',
  '/download/macos',
  '/download/macos/',
]);

function legacyHostRedirect(request: Request, url: URL): Response | null {
  if (url.hostname !== LEGACY_HOST) {
    return null;
  }
  if (LEGACY_HOST_DIRECT_PATHS.has(url.pathname)) {
    return null;
  }
  // 301 for GET/HEAD. Other methods get 308 so that the method is not
  // rewritten to GET by the client.
  return redirectResponse(
    `${CANONICAL_ORIGIN}${url.pathname}${url.search}`,
    isReadMethod(request.method) ? 301 : 308,
  );
}

function isReadMethod(method: string): boolean {
  return method === 'GET' || method === 'HEAD';
}

async function fetchStaticAsset(
  assets: Fetcher,
  request: Request,
  targetPath?: string,
): Promise<Response> {
  if (!targetPath) {
    return assets.fetch(request);
  }
  const assetUrl = new URL(request.url);
  assetUrl.pathname = targetPath;
  assetUrl.search = '';
  return assets.fetch(new Request(assetUrl.toString(), { method: request.method }));
}

async function handleMacosDownload(
  request: Request,
  env: Env,
): Promise<Response> {
  if (!isReadMethod(request.method)) {
    return withSecurityHeaders(
      new Response('Method Not Allowed', {
        status: 405,
        headers: { Allow: 'GET, HEAD' },
      }),
    );
  }

  const metadataUrl = new URL('/latest-release.json', request.url);
  const metadataResponse = await env.ASSETS.fetch(
    new Request(metadataUrl.toString(), { method: 'GET' }),
  );
  if (!metadataResponse.ok) {
    console.error(
      JSON.stringify({
        event: 'macos_download_metadata_missing',
        status: metadataResponse.status,
      }),
    );
    return withSecurityHeaders(
      new Response('Latest macOS release metadata is unavailable.', {
        status: 503,
        headers: {
          'Content-Type': 'text/plain; charset=utf-8',
          'Cache-Control': 'no-store',
        },
      }),
    );
  }

  try {
    const payload: unknown = await metadataResponse.json();
    const release = parseLatestRelease(payload);
    return redirectResponse(release.dmgUrl, 302, {
      'Cache-Control': 'no-store',
    });
  } catch (error) {
    console.error(
      JSON.stringify({
        event: 'macos_download_metadata_invalid',
        message: error instanceof Error ? error.message : String(error),
      }),
    );
    return withSecurityHeaders(
      new Response('Latest macOS release metadata is invalid.', {
        status: 503,
        headers: {
          'Content-Type': 'text/plain; charset=utf-8',
          'Cache-Control': 'no-store',
        },
      }),
    );
  }
}

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    const url = new URL(request.url);
    const { pathname } = url;

    const legacyRedirect = legacyHostRedirect(request, url);
    if (legacyRedirect) {
      return legacyRedirect;
    }

    if (pathname === '/download/macos' || pathname === '/download/macos/') {
      return handleMacosDownload(request, env);
    }

    if (pathname === '/install' || pathname === '/install/') {
      const target = `/${url.search}`;
      return redirectResponse(target, 301);
    }

    if (pathname === '/' && isReadMethod(request.method)) {
      const response = await fetchStaticAsset(env.ASSETS, request, '/');
      return withSecurityHeaders(response);
    }

    if ((pathname === '/mac' || pathname === '/mac/') && isReadMethod(request.method)) {
      const response = await fetchStaticAsset(env.ASSETS, request, '/mac/');
      return withSecurityHeaders(response);
    }

    if (pathname === '/sparkle/appcast.xml' && isReadMethod(request.method)) {
      const response = await fetchStaticAsset(
        env.ASSETS,
        request,
        '/sparkle/appcast.xml',
      );
      if (!response.ok) {
        return withSecurityHeaders(response);
      }
      return withSecurityHeaders(response, {
        'Content-Type': 'application/xml; charset=utf-8',
        'Cache-Control': 'public, max-age=60',
      });
    }

    const assetResponse = await env.ASSETS.fetch(request);
    return withSecurityHeaders(assetResponse);
  },
} satisfies ExportedHandler<Env>;
