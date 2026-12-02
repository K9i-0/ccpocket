import { describe, it, expect } from "vitest";
import { activeBrandEnvName, deleteBrandEnv, readBrandEnv } from "./env.js";

describe("brand env helpers", () => {
  it("prefers SOZORO_* over legacy CCPOCKET_*", () => {
    const env: NodeJS.ProcessEnv = {
      SOZORO_ANTIGRAVITY_API_KEY: "new-key",
      CCPOCKET_ANTIGRAVITY_API_KEY: "old-key",
    };
    expect(readBrandEnv("ANTIGRAVITY_API_KEY", env)).toBe("new-key");
    expect(activeBrandEnvName("ANTIGRAVITY_API_KEY", env)).toBe(
      "SOZORO_ANTIGRAVITY_API_KEY",
    );
  });

  it("falls back to legacy CCPOCKET_* when SOZORO_* is unset or blank", () => {
    const env: NodeJS.ProcessEnv = {
      SOZORO_ANTIGRAVITY_API_KEY: "   ",
      CCPOCKET_ANTIGRAVITY_API_KEY: "old-key",
    };
    expect(readBrandEnv("ANTIGRAVITY_API_KEY", env)).toBe("old-key");
    expect(activeBrandEnvName("ANTIGRAVITY_API_KEY", env)).toBe(
      "CCPOCKET_ANTIGRAVITY_API_KEY",
    );
  });

  it("returns undefined when neither variable is set", () => {
    expect(readBrandEnv("PINS_FILE", {})).toBeUndefined();
    expect(activeBrandEnvName("PINS_FILE", {})).toBeUndefined();
  });

  it("deletes both new and legacy env vars", () => {
    const env: NodeJS.ProcessEnv = {
      SOZORO_ANTIGRAVITY_API_KEY: "new-key",
      CCPOCKET_ANTIGRAVITY_API_KEY: "old-key",
      OTHER: "keep",
    };
    deleteBrandEnv("ANTIGRAVITY_API_KEY", env);
    expect(env.SOZORO_ANTIGRAVITY_API_KEY).toBeUndefined();
    expect(env.CCPOCKET_ANTIGRAVITY_API_KEY).toBeUndefined();
    expect(env.OTHER).toBe("keep");
  });
});
