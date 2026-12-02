export const ALLOWED_DMG_URL_PREFIX =
  'https://github.com/K9i-0/sozoro/releases/download/';
export const ALLOWED_DMG_URL_PREFIXES: readonly string[] = [
  'https://github.com/K9i-0/sozoro/releases/download/',
  'https://github.com/K9i-0/ccpocket/releases/download/',
];
const ALLOWED_DMG_PATH_PREFIXES: readonly string[] = [
  '/K9i-0/sozoro/releases/download/',
  '/K9i-0/ccpocket/releases/download/',
];

export interface LatestRelease {
  version: string;
  build: string;
  dmgUrl: string;
  releaseNotesUrl: string;
  pubDate?: string;
}

export function validateDmgUrl(rawUrl: unknown): string {
  if (typeof rawUrl !== 'string' || rawUrl.trim() === '') {
    throw new Error('DMG URL must be a non-empty string');
  }
  const trimmed = rawUrl.trim();
  if (!ALLOWED_DMG_URL_PREFIXES.some((prefix) => trimmed.startsWith(prefix))) {
    throw new Error(
      `DMG URL must start with ${ALLOWED_DMG_URL_PREFIXES.join(' or ')}: ${trimmed}`,
    );
  }

  let parsed: URL;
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
    throw new Error(`DMG URL path must point to a .dmg release asset: ${trimmed}`);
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
    throw new Error(`DMG URL must not contain query or hash components: ${trimmed}`);
  }

  return trimmed;
}

export function parseLatestRelease(payload: unknown): LatestRelease {
  if (typeof payload !== 'object' || payload === null) {
    throw new Error('Release metadata must be a JSON object');
  }
  const record = payload as Record<string, unknown>;
  const version =
    typeof record.version === 'string' ? record.version.trim() : '';
  const build = typeof record.build === 'string' ? record.build.trim() : '';
  const releaseNotesUrl =
    typeof record.releaseNotesUrl === 'string'
      ? record.releaseNotesUrl.trim()
      : '';
  const pubDate =
    typeof record.pubDate === 'string' && record.pubDate.trim() !== ''
      ? record.pubDate.trim()
      : undefined;

  if (!version) {
    throw new Error('Release metadata is missing version');
  }
  if (!/^\d+$/.test(build)) {
    throw new Error(`Release metadata has invalid build number: ${build}`);
  }

  const dmgUrl = validateDmgUrl(record.dmgUrl);

  return {
    version,
    build,
    dmgUrl,
    releaseNotesUrl,
    ...(pubDate ? { pubDate } : {}),
  };
}
