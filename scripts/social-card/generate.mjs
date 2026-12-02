#!/usr/bin/env node
import { spawnSync } from "node:child_process";
import { mkdirSync, rmSync, writeFileSync } from "node:fs";
import path from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";

const scriptDir = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(scriptDir, "../..");

const TARGETS = {
  github: {
    width: 1280,
    height: 640,
    defaultOut: "docs/images/github-social-preview.png",
  },
  og: {
    width: 1200,
    height: 630,
    defaultOut: "docs/images/install-social.png",
  },
};

function readArg(name) {
  const index = process.argv.indexOf(name);
  if (index === -1) return undefined;
  return process.argv[index + 1];
}

function usage() {
  console.log(`Usage: node scripts/social-card/generate.mjs [options]

Options:
  --targets github,og        Targets to render (github=1280x640, og=1200x630). Default: github,og
  --variant phones-diff      Layout variant: phones-diff | phones-chat | ipad-phone. Default: phones-diff
  --out-dir <dir>            Override output directory (writes <target>-<variant>.png)
`);
}

if (process.argv.includes("--help") || process.argv.includes("-h")) {
  usage();
  process.exit(0);
}

const requestedTargets = (readArg("--targets") ?? "github,og")
  .split(",")
  .map((t) => t.trim())
  .filter(Boolean);
const variant = readArg("--variant") ?? "phones-diff";
const outDirOverride = readArg("--out-dir");

if (!["phones-diff", "phones-chat", "ipad-phone"].includes(variant)) {
  throw new Error(`Unsupported variant "${variant}"`);
}

const iconUrl = pathToFileURL(path.resolve(root, "apps/mobile/assets/icon.png")).href;
const approvalsUrl = pathToFileURL(
  path.resolve(root, "apps/mobile/fastlane/screenshots/en-US/03_approval_list.png"),
).href;
const conversationUrl = pathToFileURL(
  path.resolve(root, "apps/mobile/fastlane/screenshots/en-US/01_conversation.png"),
).href;
const gitReviewUrl = pathToFileURL(
  path.resolve(root, "apps/mobile/fastlane/screenshots/en-US/04_git_review.png"),
).href;
const ipadDarkUrl = pathToFileURL(
  path.resolve(root, "apps/mobile/fastlane/screenshots/en-US/ipad_05_dark_workspace.png"),
).href;

const tempDir = path.resolve(scriptDir, ".tmp");
mkdirSync(tempDir, { recursive: true });

try {
  for (const targetName of requestedTargets) {
    const target = TARGETS[targetName];
    if (!target) {
      throw new Error(`Unsupported target "${targetName}"`);
    }

    const outputPath = outDirOverride
      ? path.resolve(outDirOverride, `${targetName}-${variant}.png`)
      : path.resolve(root, target.defaultOut);
    mkdirSync(path.dirname(outputPath), { recursive: true });

    const htmlPath = path.resolve(tempDir, `${targetName}-${variant}.html`);
    writeFileSync(
      htmlPath,
      renderHtml({
        width: target.width,
        height: target.height,
        variant,
        iconUrl,
        approvalsUrl,
        conversationUrl,
        gitReviewUrl,
        ipadDarkUrl,
      }),
      "utf8",
    );

    console.log(`Rendering ${targetName} (${target.width}x${target.height}, ${variant}) -> ${outputPath}`);
    const baseArgs = [
      "playwright",
      "screenshot",
      "--viewport-size",
      `${target.width},${target.height}`,
    ];
    let result = spawnSync(
      "npx",
      [...baseArgs, "--channel", "chrome", pathToFileURL(htmlPath).href, outputPath],
      { cwd: root, stdio: "inherit" },
    );
    if (result.status !== 0) {
      result = spawnSync(
        "npx",
        [...baseArgs, pathToFileURL(htmlPath).href, outputPath],
        { cwd: root, stdio: "inherit" },
      );
    }
    if (result.error) throw result.error;
    if (result.status !== 0) {
      throw new Error(`Playwright screenshot failed for ${targetName}`);
    }

    // Strip PNG timestamps and flatten alpha for deterministic, crisp output
    const strip = spawnSync(
      "magick",
      [
        outputPath,
        "-alpha",
        "off",
        "-depth",
        "8",
        "-strip",
        "-define",
        "png:exclude-chunks=date,time",
        outputPath,
      ],
      { cwd: root, stdio: "inherit" },
    );
    if (strip.error) throw strip.error;
    if (strip.status !== 0) {
      throw new Error(`ImageMagick post-process failed for ${targetName}`);
    }
  }
} finally {
  rmSync(tempDir, { recursive: true, force: true });
}

function renderVisual({ variant, isOg, approvalsUrl, conversationUrl, gitReviewUrl, ipadDarkUrl }) {
  if (variant === "ipad-phone") {
    return `
      <div class="visual visual-ipad-phone ${isOg ? "is-og" : ""}">
        <div class="device-ipad">
          <div class="ipad-bezel">
            <img src="${ipadDarkUrl}" alt="Sozoro 3-pane workspace" />
          </div>
        </div>
        <div class="device-phone phone-hero">
          <div class="phone-bezel">
            <img src="${approvalsUrl}" alt="Sozoro approval queue" />
          </div>
        </div>
      </div>
    `;
  }

  const frontSrc = variant === "phones-chat" ? conversationUrl : gitReviewUrl;
  const frontAlt = variant === "phones-chat" ? "Sozoro agent chat" : "Sozoro Git diff review";

  return `
    <div class="visual visual-phones ${isOg ? "is-og" : ""}">
      <div class="device-phone phone-back">
        <div class="phone-bezel">
          <img src="${approvalsUrl}" alt="Sozoro approval queue" />
        </div>
      </div>
      <div class="device-phone phone-front">
        <div class="phone-bezel">
          <img src="${frontSrc}" alt="${frontAlt}" />
        </div>
      </div>
    </div>
  `;
}

function renderHtml({
  width,
  height,
  variant,
  iconUrl,
  approvalsUrl,
  conversationUrl,
  gitReviewUrl,
  ipadDarkUrl,
}) {
  const isOg = width === 1200;
  return `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=${width}, initial-scale=1" />
<style>
  * {
    box-sizing: border-box;
    margin: 0;
    padding: 0;
  }

  html, body {
    width: ${width}px;
    height: ${height}px;
    overflow: hidden;
    background: #080a0d;
    color: #f4f7fa;
    font-family: -apple-system, BlinkMacSystemFont, "SF Pro Display", "Inter", "Helvetica Neue", Arial, sans-serif;
    -webkit-font-smoothing: antialiased;
    text-rendering: geometricPrecision;
  }

  .card {
    position: relative;
    width: ${width}px;
    height: ${height}px;
    background: #080a0d;
    overflow: hidden;
    display: flex;
    align-items: stretch;
  }

  /* Subtle ambient dual-glow matching the 3-ring stepping-stones icon */
  .bg-glow {
    position: absolute;
    inset: 0;
    background:
      radial-gradient(640px 520px at 14% 16%, rgba(43, 179, 138, 0.22) 0%, rgba(43, 179, 138, 0.06) 42%, transparent 72%),
      radial-gradient(620px 520px at 78% 82%, rgba(232, 120, 56, 0.22) 0%, rgba(232, 120, 56, 0.06) 44%, transparent 74%),
      radial-gradient(460px 380px at 88% 18%, rgba(95, 224, 207, 0.11) 0%, transparent 70%);
    pointer-events: none;
  }

  /* Subtle technical dot grid fading out toward the edges */
  .bg-grid {
    position: absolute;
    inset: 0;
    background-image: radial-gradient(rgba(255, 255, 255, 0.055) 1px, transparent 1px);
    background-size: 28px 28px;
    mask-image: radial-gradient(ellipse 85% 85% at 35% 50%, rgba(0, 0, 0, 0.85) 0%, transparent 78%);
    -webkit-mask-image: radial-gradient(ellipse 85% 85% at 35% 50%, rgba(0, 0, 0, 0.85) 0%, transparent 78%);
    pointer-events: none;
  }

  /* Concentric orbital rings echoing the stepping-stones mark */
  .bg-orbits {
    position: absolute;
    right: -120px;
    top: 50%;
    transform: translateY(-50%);
    width: 780px;
    height: 780px;
    pointer-events: none;
  }

  /* Left copy column */
  .copy {
    position: relative;
    z-index: 2;
    width: ${isOg ? "615px" : "660px"};
    padding: ${isOg ? "52px 24px 50px 60px" : "56px 24px 52px 68px"};
    display: flex;
    flex-direction: column;
    justify-content: space-between;
  }

  .brand {
    display: flex;
    align-items: center;
    gap: 16px;
  }

  .brand-icon {
    width: 58px;
    height: 58px;
    border-radius: 15px;
    overflow: hidden;
    background: #040506;
    border: 1px solid rgba(255, 255, 255, 0.15);
    box-shadow:
      0 12px 28px rgba(0, 0, 0, 0.65),
      0 0 28px rgba(95, 224, 207, 0.14),
      inset 0 1px 0 rgba(255, 255, 255, 0.14);
    flex-shrink: 0;
  }

  .brand-icon img {
    width: 100%;
    height: 100%;
    display: block;
    object-fit: cover;
  }

  .brand-name {
    font-size: 34px;
    font-weight: 800;
    letter-spacing: -0.03em;
    color: #f6f9fc;
    line-height: 1;
  }

  .brand-dot {
    color: #5fe0cf;
  }

  .hero-block {
    margin-top: -6px;
  }

  .headline {
    font-size: ${isOg ? "58px" : "62px"};
    font-weight: 800;
    line-height: 1.07;
    letter-spacing: -0.038em;
    color: #f5f8fb;
  }

  .headline .accent {
    display: block;
    background: linear-gradient(115deg, #a6f7e8 0%, #6ce8d6 55%, #8de5cf 100%);
    -webkit-background-clip: text;
    background-clip: text;
    color: transparent;
    -webkit-text-fill-color: transparent;
  }

  .subcopy {
    margin-top: 22px;
    font-size: ${isOg ? "20.5px" : "21.5px"};
    line-height: 1.45;
    font-weight: 500;
    color: #b2bfce;
    letter-spacing: -0.012em;
    max-width: 550px;
  }

  .bottom-block {
    display: flex;
    flex-direction: column;
    gap: 22px;
  }

  .pills {
    display: flex;
    align-items: center;
    gap: 12px;
  }

  .pill {
    display: inline-flex;
    align-items: center;
    gap: 9px;
    height: 40px;
    padding: 0 18px;
    border-radius: 999px;
    font-size: 16.5px;
    font-weight: 650;
    letter-spacing: -0.01em;
    border: 1px solid rgba(255, 255, 255, 0.14);
    background: rgba(255, 255, 255, 0.045);
  }

  .pill-dot {
    width: 8.5px;
    height: 8.5px;
    border-radius: 999px;
    flex-shrink: 0;
  }

  .pill.codex {
    color: #a7f3e2;
    border-color: rgba(56, 217, 169, 0.34);
    background: rgba(56, 217, 169, 0.08);
  }
  .pill.codex .pill-dot {
    background: #38d9a9;
    box-shadow: 0 0 10px rgba(56, 217, 169, 0.75);
  }

  .pill.claude {
    color: #fdce9e;
    border-color: rgba(245, 159, 92, 0.34);
    background: rgba(245, 159, 92, 0.08);
  }
  .pill.claude .pill-dot {
    background: #f59f5c;
    box-shadow: 0 0 10px rgba(245, 159, 92, 0.75);
  }

  .pill.antigravity {
    color: #b7d0ff;
    border-color: rgba(122, 162, 255, 0.36);
    background: rgba(122, 162, 255, 0.09);
  }
  .pill.antigravity .pill-dot {
    background: #7aa2ff;
    box-shadow: 0 0 10px rgba(122, 162, 255, 0.75);
  }

  .meta {
    display: flex;
    align-items: center;
    gap: 12px;
    font-size: 15.5px;
    font-weight: 500;
    color: #93a1b2;
    letter-spacing: 0.005em;
  }

  .meta-sep {
    color: rgba(255, 255, 255, 0.28);
  }

  /* Right visual stage */
  .visual {
    position: relative;
    z-index: 2;
    flex: 1;
    height: 100%;
  }

  /* Dual iPhone stage */
  .device-phone {
    position: absolute;
    border-radius: 44px;
    padding: 9px;
    background: linear-gradient(155deg, rgba(255, 255, 255, 0.26) 0%, rgba(120, 134, 138, 0.14) 24%, rgba(28, 32, 34, 0.92) 70%, rgba(14, 16, 18, 0.98) 100%);
    box-shadow:
      0 34px 72px rgba(0, 0, 0, 0.78),
      0 12px 26px rgba(0, 0, 0, 0.52),
      inset 0 1px 1px rgba(255, 255, 255, 0.28);
  }

  .phone-bezel {
    width: 100%;
    height: 100%;
    border-radius: 35px;
    overflow: hidden;
    background: #0a0c0d;
    border: 1.5px solid #050607;
  }

  .phone-bezel img {
    width: 100%;
    height: auto;
    display: block;
  }

  .visual-phones .phone-back {
    width: 274px;
    left: 22px;
    top: 94px;
    transform: rotate(-5.5deg);
    z-index: 1;
  }

  .visual-phones .phone-front {
    width: 298px;
    right: 30px;
    top: 52px;
    transform: rotate(4.5deg);
    z-index: 2;
  }

  .visual-phones.is-og .phone-back {
    width: 262px;
    left: 14px;
    top: 94px;
  }

  .visual-phones.is-og .phone-front {
    width: 284px;
    right: 24px;
    top: 52px;
  }

  /* iPad + iPhone stage */
  .device-ipad {
    position: absolute;
    width: 660px;
    left: 108px;
    top: 52px;
    border-radius: 26px;
    padding: 10px;
    background: linear-gradient(155deg, rgba(255, 255, 255, 0.24) 0%, rgba(120, 134, 138, 0.14) 24%, rgba(28, 32, 34, 0.92) 70%, rgba(14, 16, 18, 0.98) 100%);
    box-shadow:
      0 30px 66px rgba(0, 0, 0, 0.72),
      0 10px 24px rgba(0, 0, 0, 0.45),
      inset 0 1px 1px rgba(255, 255, 255, 0.25);
    transform: rotate(2deg);
    z-index: 1;
  }

  .ipad-bezel {
    border-radius: 17px;
    overflow: hidden;
    background: #0a0c0d;
    border: 1.5px solid #050607;
  }

  .ipad-bezel img {
    width: 100%;
    height: auto;
    display: block;
  }

  .visual-ipad-phone .phone-hero {
    width: 264px;
    left: 14px;
    top: 118px;
    border-radius: 42px;
    padding: 8.5px;
    transform: rotate(-4.5deg);
    z-index: 2;
  }

  .visual-ipad-phone .phone-hero .phone-bezel {
    border-radius: 33px;
  }

  .visual-ipad-phone.is-og .device-ipad {
    width: 620px;
    left: 98px;
    top: 52px;
  }

  .visual-ipad-phone.is-og .phone-hero {
    width: 250px;
    left: 10px;
    top: 118px;
  }
</style>
</head>
<body>
  <main class="card">
    <div class="bg-glow"></div>
    <div class="bg-grid"></div>
    <svg class="bg-orbits" viewBox="0 0 780 780" fill="none" aria-hidden="true">
      <circle cx="390" cy="390" r="245" stroke="rgba(255,255,255,0.08)" stroke-width="1.5" />
      <circle cx="390" cy="390" r="325" stroke="rgba(255,255,255,0.055)" stroke-width="1.5" />
    </svg>

    <section class="copy">
      <div class="brand">
        <div class="brand-icon">
          <img src="${iconUrl}" alt="Sozoro icon" />
        </div>
        <div class="brand-name">Sozoro<span class="brand-dot">.</span></div>
      </div>

      <div class="hero-block">
        <h1 class="headline">
          The self-hosted,
          <span class="accent">mobile-first ADE.</span>
        </h1>
        <p class="subcopy">Run agents on your machine. Steer from anywhere.</p>
      </div>

      <div class="bottom-block">
        <div class="pills">
          <span class="pill codex"><span class="pill-dot"></span>Codex</span>
          <span class="pill claude"><span class="pill-dot"></span>Claude</span>
          <span class="pill antigravity"><span class="pill-dot"></span>Antigravity</span>
        </div>
        <div class="meta">
          <span>iOS · Android · iPadOS · macOS</span>
          <span class="meta-sep">|</span>
          <span>Free &amp; MIT Open Source</span>
        </div>
      </div>
    </section>

    ${renderVisual({
      variant,
      isOg,
      approvalsUrl,
      conversationUrl,
      gitReviewUrl,
      ipadDarkUrl,
    })}
  </main>
</body>
</html>`;
}
