#!/usr/bin/env node
/**
 * Generate install QR codes with the embedded Sozoro app icon.
 * Uses the workspace `qrcode` package and ImageMagick (`magick`).
 */
import { spawnSync } from "node:child_process";
import { mkdirSync, rmSync } from "node:fs";
import os from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";
import QRCode from "qrcode";

const scriptDir = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(scriptDir, "../..");
const iconPath = path.resolve(root, "apps/mobile/assets/icon.png");

const PRESETS = [
  {
    name: "install-qr",
    url: "https://sozoro.k9i.app/download/",
    output: path.resolve(root, "docs/images/install-qr.png"),
    dark: "#e0e0e0",
    light: "#1a1a1a",
    size: 492,
    borderColor: "#1a1a1a",
  },
  {
    name: "install-qr-app-store",
    url: "https://apps.apple.com/app/id6759188790",
    output: path.resolve(root, "docs/images/install-qr-app-store.png"),
    dark: "#0b1220",
    light: "#ffffff",
    size: 636,
    borderColor: "#ffffff",
  },
  {
    name: "install-qr-google-play",
    url: "https://play.google.com/store/apps/details?id=com.k9i.ccpocket",
    output: path.resolve(root, "docs/images/install-qr-google-play.png"),
    dark: "#0b1220",
    light: "#ffffff",
    size: 588,
    borderColor: "#ffffff",
  },
];

const workDir = path.join(os.tmpdir(), `sozoro-qr-${process.pid}`);
mkdirSync(workDir, { recursive: true });

try {
  for (const preset of PRESETS) {
    const rawQr = path.join(workDir, `${preset.name}-raw.png`);
    const iconRounded = path.join(workDir, `${preset.name}-icon.png`);
    const badgeBg = path.join(workDir, `${preset.name}-bg.png`);

    await QRCode.toFile(rawQr, preset.url, {
      errorCorrectionLevel: "H",
      margin: 2,
      width: preset.size,
      color: {
        dark: preset.dark,
        light: preset.light,
      },
    });

    const iconSize = Math.round(preset.size * 0.24);
    const radius = Math.round(iconSize * 0.22);
    const pad = Math.round(preset.size * 0.02);
    const bgSize = iconSize + pad * 2;
    const bgRadius = radius + Math.round(pad * 0.7);

    // Rounded Sozoro icon
    runMagick([
      iconPath,
      "-resize",
      `${iconSize}x${iconSize}!`,
      "(",
      "-size",
      `${iconSize}x${iconSize}`,
      "xc:black",
      "-fill",
      "white",
      "-draw",
      `roundrectangle 0,0 ${iconSize - 1},${iconSize - 1} ${radius},${radius}`,
      ")",
      "-alpha",
      "off",
      "-compose",
      "CopyOpacity",
      "-composite",
      iconRounded,
    ]);

    // Safe quiet-zone backing behind center icon
    runMagick([
      "-size",
      `${bgSize}x${bgSize}`,
      "xc:none",
      "-fill",
      preset.borderColor,
      "-draw",
      `roundrectangle 0,0 ${bgSize - 1},${bgSize - 1} ${bgRadius},${bgRadius}`,
      badgeBg,
    ]);

    mkdirSync(path.dirname(preset.output), { recursive: true });
    runMagick([
      rawQr,
      "-colorspace",
      "sRGB",
      badgeBg,
      "-gravity",
      "center",
      "-compose",
      "over",
      "-composite",
      iconRounded,
      "-gravity",
      "center",
      "-compose",
      "over",
      "-composite",
      "-alpha",
      "off",
      "-depth",
      "8",
      "-strip",
      "-define",
      "png:exclude-chunks=date,time",
      preset.output,
    ]);

    console.log(`Generated ${path.relative(root, preset.output)} -> ${preset.url}`);
  }
} finally {
  rmSync(workDir, { recursive: true, force: true });
}

function runMagick(args) {
  const result = spawnSync("magick", args, { stdio: "inherit" });
  if (result.error) throw result.error;
  if (result.status !== 0) {
    throw new Error(`magick failed with status ${result.status}`);
  }
}
