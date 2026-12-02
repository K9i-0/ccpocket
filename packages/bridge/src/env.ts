/**
 * Reads a brand-prefixed environment variable, preferring `SOZORO_<suffix>`
 * and falling back to the legacy `CCPOCKET_<suffix>` name.
 */
export function readBrandEnv(
  suffix: string,
  env: NodeJS.ProcessEnv = process.env,
): string | undefined {
  const primary = env[`SOZORO_${suffix}`];
  if (primary !== undefined && primary.trim() !== "") return primary;
  return env[`CCPOCKET_${suffix}`];
}

/**
 * Returns the active env var name for a brand-prefixed setting when set.
 */
export function activeBrandEnvName(
  suffix: string,
  env: NodeJS.ProcessEnv = process.env,
): string | undefined {
  const primaryName = `SOZORO_${suffix}`;
  const primary = env[primaryName];
  if (primary !== undefined && primary.trim() !== "") return primaryName;
  const legacyName = `CCPOCKET_${suffix}`;
  const legacy = env[legacyName];
  if (legacy !== undefined && legacy.trim() !== "") return legacyName;
  return undefined;
}

/** Deletes both `SOZORO_<suffix>` and legacy `CCPOCKET_<suffix>` from [env]. */
export function deleteBrandEnv(
  suffix: string,
  env: NodeJS.ProcessEnv = process.env,
): void {
  delete env[`SOZORO_${suffix}`];
  delete env[`CCPOCKET_${suffix}`];
}
