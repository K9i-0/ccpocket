#!/usr/bin/env node
/**
 * Records native 60fps Retina footage from:
 *   1. iOS Simulator (xcrun simctl io recordVideo) -> raw/mobile_{acp,swarm,home}.mp4
 *   2. macOS native release build (screencapture -v -l <windowID>) -> raw/desktop_{workspace,hero_light}.mp4
 *
 * Usage:
 *   node tools/antigravity_promo/record_native.mjs ios
 *   node tools/antigravity_promo/record_native.mjs macos
 *   node tools/antigravity_promo/record_native.mjs all
 */
import fs from 'node:fs';
import path from 'node:path';
import http from 'node:http';
import {spawn, spawnSync} from 'node:child_process';
import {fileURLToPath} from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT_DIR = path.resolve(__dirname, '../..');
const MOBILE_DIR = path.join(ROOT_DIR, 'apps/mobile');
const RAW_DIR = path.join(__dirname, 'raw');
const TMP_DIR = '/tmp/ag_native_capture';

const IOS_UDID = process.env.PROMO_IOS_UDID || '1C090099-1E38-402D-8248-1454A2970133';
const IOS_PORT = 18765;
const MAC_PORT = 18766;

fs.mkdirSync(RAW_DIR, {recursive: true});
fs.mkdirSync(TMP_DIR, {recursive: true});

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

function httpGet(port, urlPath, timeoutMs = 180000) {
  return new Promise((resolve, reject) => {
    const req = http.get({hostname: '127.0.0.1', port, path: urlPath, timeout: timeoutMs}, (res) => {
      let body = '';
      res.on('data', (c) => (body += c));
      res.on('end', () => resolve({status: res.statusCode, body}));
    });
    req.on('error', reject);
    req.on('timeout', () => {
      req.destroy(new Error('timeout'));
    });
  });
}

async function waitForControlServer(port, timeoutMs = 180000) {
  const start = Date.now();
  while (Date.now() - start < timeoutMs) {
    try {
      const res = await httpGet(port, '/ping');
      if (res.status === 200) return;
    } catch {
      // still starting
    }
    await sleep(500);
  }
  throw new Error(`Timed out waiting for promo control server on 127.0.0.1:${port}`);
}

function transcodeTo60fpsMp4(inFile, outMp4, extraVf = '') {
  const vf = extraVf
    ? `${extraVf},fps=60,scale=trunc(iw/2)*2:trunc(ih/2)*2:flags=accurate_rnd+full_chroma_int`
    : 'fps=60,scale=trunc(iw/2)*2:trunc(ih/2)*2:flags=accurate_rnd+full_chroma_int';
  const res = spawnSync(
    'ffmpeg',
    [
      '-y',
      '-i', inFile,
      '-vf', vf,
      '-c:v', 'libx264',
      '-pix_fmt', 'yuv420p',
      '-crf', '14',
      '-preset', 'medium',
      '-movflags', '+faststart',
      outMp4,
    ],
    {stdio: 'pipe', encoding: 'utf8'}
  );
  if (res.status !== 0) {
    throw new Error(`ffmpeg transcode failed for ${outMp4}:\n${res.stderr}`);
  }
  const probe = spawnSync(
    'ffprobe',
    ['-v', 'error', '-show_entries', 'stream=width,height,r_frame_rate:format=duration', '-of', 'default=noprint_wrappers=1', outMp4],
    {encoding: 'utf8'}
  );
  console.log(`[encoded] ${path.basename(outMp4)}:\n${probe.stdout.trim()}`);
}

async function recordIosClip({name, route, theme, durationSec}) {
  console.log(`\n=== Recording iOS native 60fps: ${name} (${route}, ${theme}, ${durationSec}s) ===`);
  await httpGet(IOS_PORT, `/scene?route=${route}&theme=${theme}&manual=1`);
  await sleep(1200);

  const rawMov = path.join(TMP_DIR, `${name}.mov`);
  fs.rmSync(rawMov, {force: true});

  const rec = spawn(
    'xcrun',
    ['simctl', 'io', IOS_UDID, 'recordVideo', '--codec=h264', '--force', rawMov],
    {stdio: ['ignore', 'pipe', 'pipe']}
  );

  // Give simctl video encoder ~500ms to initialize cleanly
  await sleep(550);
  await httpGet(IOS_PORT, '/play');
  await sleep(durationSec * 1000);

  // Stop simctl cleanly via SIGINT so moov atom is flushed
  rec.kill('SIGINT');
  await new Promise((resolve) => rec.once('close', resolve));
  await sleep(300);

  if (!fs.existsSync(rawMov) || fs.statSync(rawMov).size < 10000) {
    throw new Error(`iOS recording failed or empty: ${rawMov}`);
  }
  transcodeTo60fpsMp4(rawMov, path.join(RAW_DIR, `${name}.mp4`));
}

async function recordIosAll() {
  console.log(`\n=== Preparing iOS Simulator (${IOS_UDID}) ===`);
  spawnSync('xcrun', ['simctl', 'boot', IOS_UDID], {stdio: 'ignore'});
  spawnSync(
    'xcrun',
    [
      'simctl', 'status_bar', IOS_UDID, 'override',
      '--time', '9:41',
      '--dataNetwork', 'wifi',
      '--wifiMode', 'active',
      '--wifiBars', '3',
      '--cellularMode', 'active',
      '--cellularBars', '4',
      '--batteryState', 'charged',
      '--batteryLevel', '100',
    ],
    {stdio: 'inherit'}
  );

  console.log('Launching Flutter debug build on iOS Simulator...');
  const flutterProc = spawn(
    'flutter',
    [
      'run', '--debug',
      '-t', 'tool/antigravity_promo_app.dart',
      '-d', IOS_UDID,
      `--dart-define=PROMO_CONTROL_PORT=${IOS_PORT}`,
      '--dart-define=PROMO_ROUTE=acp',
      '--dart-define=PROMO_THEME=light',
    ],
    {cwd: MOBILE_DIR, stdio: ['pipe', 'pipe', 'pipe']}
  );
  flutterProc.stdout.on('data', (d) => {
    const s = d.toString();
    if (s.includes('Error') || s.includes('[promo]') || s.includes('Flutter run key')) {
      process.stdout.write(`[ios-flutter] ${s}`);
    }
  });
  flutterProc.stderr.on('data', (d) => process.stderr.write(`[ios-flutter-err] ${d}`));

  try {
    await waitForControlServer(IOS_PORT, 240000);
    console.log('iOS promo control server ready!');
    await sleep(1500);

    await recordIosClip({name: 'mobile_acp', route: 'acp', theme: 'light', durationSec: 14.5});
    await recordIosClip({name: 'mobile_swarm', route: 'swarm', theme: 'dark', durationSec: 16.8});
    await recordIosClip({name: 'mobile_home', route: 'home', theme: 'dark', durationSec: 10.2});
  } finally {
    try {
      flutterProc.stdin.write('q');
    } catch {
      // ignore
    }
    await sleep(800);
    flutterProc.kill('SIGTERM');
  }
}

function getMacWindowInfo(pid) {
  const swiftCode = `
import AppKit
import CoreGraphics
import Foundation
let targetPid = Int32(${pid})
if let app = NSRunningApplication(processIdentifier: targetPid) {
  app.activate(options: [.activateAllWindows, .activateIgnoringOtherApps])
}
let mainScreen = NSScreen.main ?? NSScreen.screens.first!
let screenW = Int(mainScreen.frame.width)
let screenH = Int(mainScreen.frame.height)
if let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] {
  for w in list {
    if let ownerPid = w[kCGWindowOwnerPID as String] as? Int32, ownerPid == targetPid {
      let layer = w[kCGWindowLayer as String] as? Int ?? 0
      if layer == 0, let wid = w[kCGWindowNumber as String] as? Int, let bounds = w[kCGWindowBounds as String] as? [String: Any] {
        let x = Int((bounds["X"] as? Double) ?? 0)
        let y = Int((bounds["Y"] as? Double) ?? 0)
        let bw = Int((bounds["Width"] as? Double) ?? 0)
        let bh = Int((bounds["Height"] as? Double) ?? 0)
        if bw > 400 && bh > 300 {
          print("\\(wid),\\(x),\\(y),\\(bw),\\(bh),\\(screenW),\\(screenH)")
          exit(0)
        }
      }
    }
  }
}
exit(1)
`;
  const res = spawnSync('swift', ['-e', swiftCode], {encoding: 'utf8'});
  if (res.status !== 0) return null;
  const parts = res.stdout.trim().split(',').map(Number);
  if (parts.length !== 7 || parts.some(Number.isNaN)) return null;
  return {wid: parts[0], x: parts[1], y: parts[2], w: parts[3], h: parts[4], screenW: parts[5], screenH: parts[6]};
}

async function recordMacClip({name, route, theme, durationSec}) {
  console.log(`\n=== Recording macOS native Metal 30fps: ${name} (${route}, ${theme}, ${durationSec}s) ===`);
  await httpGet(MAC_PORT, `/scene?route=${route}&theme=${theme}&manual=1`, 10000);
  await sleep(1400);

  const outMp4 = path.join(RAW_DIR, `${name}.mp4`);
  const qs = new URLSearchParams({
    out: outMp4,
    sec: String(durationSec),
    fps: '30',
    dpr: '1.5',
  });
  const res = await httpGet(MAC_PORT, `/record?${qs.toString()}`, 180000);
  if (res.status !== 200) {
    throw new Error(`macOS Metal capture failed (${res.status}): ${res.body}`);
  }
  console.log(`[macos] ${res.body}`);
}

async function recordMacAll() {
  const appPath = path.join(MOBILE_DIR, 'build/macos/Build/Products/Debug/CC Pocket.app');
  const appBin = path.join(appPath, 'Contents/MacOS/CC Pocket');
  if (!fs.existsSync(appBin)) {
    throw new Error(`Built macOS binary not found at ${appBin}`);
  }

  const entPath = '/tmp/promo_macos.entitlements';
  fs.writeFileSync(
    entPath,
    `<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>com.apple.security.app-sandbox</key><false/>
  <key>com.apple.security.cs.allow-jit</key><true/>
  <key>com.apple.security.network.server</key><true/>
  <key>com.apple.security.network.client</key><true/>
</dict></plist>\n`
  );
  console.log('Ad-hoc deep-signing built macOS promo bundle...');
  const signRes = spawnSync(
    'codesign',
    ['--force', '--deep', '--sign', '-', '--entitlements', entPath, appPath],
    {stdio: 'inherit'}
  );
  if (signRes.status !== 0) {
    throw new Error(`codesign failed with code ${signRes.status}`);
  }

  console.log(`Launching native macOS promo app (1280x760): ${appBin}`);
  const appProc = spawn(
    appBin,
    ['-NSWindow Frame MainFlutterWindow', '120 80 1280 760 0 0 1920 1080'],
    {stdio: ['ignore', 'pipe', 'pipe']}
  );
  appProc.stdout.on('data', (d) => {
    const s = d.toString();
    if (s.includes('[promo]')) process.stdout.write(`[mac-app] ${s}`);
  });
  appProc.stderr.on('data', (d) => {
    const s = d.toString();
    if (s.includes('[promo]')) process.stderr.write(`[mac-app-err] ${s}`);
  });

  try {
    await waitForControlServer(MAC_PORT, 60000);
    console.log('macOS promo control server ready!');
    await sleep(1400);

    await recordMacClip({
      name: 'desktop_workspace',
      route: 'desktop',
      theme: 'dark',
      durationSec: 18.5,
    });
    await recordMacClip({
      name: 'desktop_hero_light',
      route: 'desktop',
      theme: 'light',
      durationSec: 5.5,
    });
  } finally {
    appProc.kill('SIGTERM');
    await sleep(500);
  }
}

async function main() {
  const mode = process.argv[2] || 'all';
  if (mode === 'ios' || mode === 'all') {
    await recordIosAll();
  }
  if (mode === 'macos' || mode === 'all') {
    await recordMacAll();
  }
  console.log('\nNative 60fps capture complete.');
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
