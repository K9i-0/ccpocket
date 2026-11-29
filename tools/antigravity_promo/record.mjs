#!/usr/bin/env node
/**
 * Records real Flutter Web footage of CC Pocket's Antigravity promo harness
 * (apps/mobile/tool/antigravity_promo_app.dart) using Playwright page.screenshot
 * loops + wall-clock ffmpeg concat -> crisp 30fps H.264 MP4 clips.
 *
 * Usage:
 *   node tools/antigravity_promo/record.mjs probe
 *   node tools/antigravity_promo/record.mjs all
 *   node tools/antigravity_promo/record.mjs acp|swarm|desktop|home
 */
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import {spawnSync} from 'node:child_process';
import {fileURLToPath} from 'node:url';
import {chromium} from '/Users/kotahayashi/Workspace/kasaneru/node_modules/playwright-core/index.mjs';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const WEB_DIR = path.join(__dirname, 'web_build');
const RAW_DIR = path.join(__dirname, 'raw');
const TMP_FRAMES_ROOT = '/tmp/ag_promo_frames';
const PROBE_DIR = '/tmp/ag_probe';

fs.mkdirSync(RAW_DIR, {recursive: true});

const MIME = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'application/javascript; charset=utf-8',
  '.mjs': 'application/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.wasm': 'application/wasm',
  '.png': 'image/png',
  '.svg': 'image/svg+xml',
  '.ttf': 'font/ttf',
  '.otf': 'font/otf',
  '.woff2': 'font/woff2',
};

function startStaticServer(rootDir) {
  const server = http.createServer((req, res) => {
    const urlPath = (req.url || '/').split('?')[0];
    const rel = urlPath === '/' ? 'index.html' : urlPath.replace(/^\/+/, '');
    const full = path.join(rootDir, rel);
    if (fs.existsSync(full) && fs.statSync(full).isFile()) {
      const ext = path.extname(full);
      res.writeHead(200, {'Content-Type': MIME[ext] || 'application/octet-stream'});
      fs.createReadStream(full).pipe(res);
    } else {
      res.writeHead(404);
      res.end('Not found');
    }
  });
  return new Promise((resolve) => {
    server.listen(0, '127.0.0.1', () => {
      const {port} = server.address();
      resolve({server, url: `http://127.0.0.1:${port}`});
    });
  });
}

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

class ScreencastRecorder {
  constructor(page, name, {fps = 30} = {}) {
    this.page = page;
    this.name = name;
    this.fps = fps;
    this.framesDir = path.join(TMP_FRAMES_ROOT, name);
    this.frames = [];
    this.running = false;
    this.loopPromise = null;
    this.stoppedAt = null;
  }

  async start() {
    fs.rmSync(this.framesDir, {recursive: true, force: true});
    fs.mkdirSync(this.framesDir, {recursive: true});
    this.frames = [];
    this.running = true;
    const intervalMs = 1000 / this.fps;

    this.loopPromise = (async () => {
      while (this.running) {
        const t0 = performance.now();
        try {
          const buf = await this.page.screenshot({type: 'png', animations: 'allow'});
          if (!this.running) break;
          const now = performance.now() / 1000;
          const idx = this.frames.length;
          const filePath = path.join(this.framesDir, `f_${String(idx).padStart(5, '0')}.png`);
          fs.writeFileSync(filePath, buf);
          if (idx === 0 && buf.length > 24) {
            const w = buf.readUInt32BE(16);
            const h = buf.readUInt32BE(20);
            console.log(`[${this.name}] exact viewport PNG size: ${w}x${h}`);
          }
          this.frames.push({filePath, wall: now});
        } catch {
          if (!this.running) break;
        }
        const elapsed = performance.now() - t0;
        const wait = Math.max(1, intervalMs - elapsed);
        await sleep(wait);
      }
    })();

    while (this.frames.length === 0) {
      await sleep(10);
    }
  }

  async stopAndEncode(outMp4, fps = 30) {
    this.running = false;
    this.stoppedAt = performance.now() / 1000;
    if (this.loopPromise) await this.loopPromise;

    if (this.frames.length < 2) {
      throw new Error(`Too few frames captured for ${this.name}: ${this.frames.length}`);
    }

    const listPath = path.join(this.framesDir, 'concat.txt');
    const lines = [];
    for (let i = 0; i < this.frames.length; i++) {
      const curr = this.frames[i];
      const nextWall = i + 1 < this.frames.length ? this.frames[i + 1].wall : this.stoppedAt;
      const dur = Math.max(0.008, nextWall - curr.wall);
      lines.push(`file '${curr.filePath.replace(/'/g, "'\\''")}'`);
      lines.push(`duration ${dur.toFixed(6)}`);
    }
    lines.push(`file '${this.frames[this.frames.length - 1].filePath.replace(/'/g, "'\\''")}'`);
    fs.writeFileSync(listPath, lines.join('\n') + '\n');

    const res = spawnSync(
      'ffmpeg',
      [
        '-y',
        '-f', 'concat',
        '-safe', '0',
        '-i', listPath,
        '-vf', `fps=${fps},scale=trunc(iw/2)*2:trunc(ih/2)*2:flags=accurate_rnd+full_chroma_int`,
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
      throw new Error(`ffmpeg failed for ${this.name}:\n${res.stderr}`);
    }
    const totalWall = (this.stoppedAt - this.frames[0].wall).toFixed(2);
    const effFps = (this.frames.length / Number(totalWall)).toFixed(1);
    console.log(`[${this.name}] encoded ${this.frames.length} frames (~${totalWall}s, capture ~${effFps}fps) -> ${outMp4}`);
  }
}

async function touchTap(cdp, x, y, holdMs = 45) {
  await cdp.send('Input.dispatchTouchEvent', {
    type: 'touchStart',
    touchPoints: [{x, y, id: 1}],
  });
  await sleep(holdMs);
  await cdp.send('Input.dispatchTouchEvent', {
    type: 'touchEnd',
    touchPoints: [],
  });
}

async function touchDrag(cdp, x1, y1, x2, y2, steps = 36, durationMs = 1200) {
  await cdp.send('Input.dispatchTouchEvent', {
    type: 'touchStart',
    touchPoints: [{x: x1, y: y1, id: 1}],
  });
  const stepMs = durationMs / steps;
  for (let i = 1; i <= steps; i++) {
    const t = i / steps;
    const e = t < 0.5 ? 2 * t * t : 1 - Math.pow(-2 * t + 2, 2) / 2;
    const x = x1 + (x2 - x1) * e;
    const y = y1 + (y2 - y1) * e;
    await cdp.send('Input.dispatchTouchEvent', {
      type: 'touchMove',
      touchPoints: [{x, y, id: 1}],
    });
    await sleep(stepMs);
  }
  await cdp.send('Input.dispatchTouchEvent', {
    type: 'touchEnd',
    touchPoints: [],
  });
}

async function smoothWheel(page, x, y, totalDeltaY, steps = 38, durationMs = 1500) {
  await page.mouse.move(x, y);
  const perStep = totalDeltaY / steps;
  const stepMs = durationMs / steps;
  for (let i = 0; i < steps; i++) {
    await page.mouse.wheel(0, perStep);
    await sleep(stepMs);
  }
}

async function newMobileContext(browser) {
  return browser.newContext({
    viewport: {width: 402, height: 874},
    deviceScaleFactor: 2,
    hasTouch: true,
    isMobile: true,
    userAgent:
      'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1',
  });
}

async function newDesktopContext(browser) {
  return browser.newContext({
    viewport: {width: 1280, height: 760},
    deviceScaleFactor: 1.5,
  });
}

async function waitForFlutterReady(page, extraMs = 1200) {
  await page.waitForSelector('flt-glass-pane, flutter-view', {timeout: 20000});
  await sleep(extraMs);
}

async function runProbe(browser, baseUrl) {
  fs.rmSync(PROBE_DIR, {recursive: true, force: true});
  fs.mkdirSync(PROBE_DIR, {recursive: true});

  // 1. Mobile ACP (light) — capture mid-approval and after completion
  {
    const ctx = await newMobileContext(browser);
    const page = await ctx.newPage();
    page.on('console', (m) => {
      if (m.type() === 'error') console.error('[acp console]', m.text());
    });
    await page.goto(`${baseUrl}/#/acp?theme=light`, {waitUntil: 'networkidle'});
    await waitForFlutterReady(page, 3400);
    await page.screenshot({path: path.join(PROBE_DIR, 'acp_approval.png')});
    await sleep(3400);
    await page.screenshot({path: path.join(PROBE_DIR, 'acp_done.png')});
    await ctx.close();
  }

  // 2. Mobile Swarm (dark)
  {
    const ctx = await newMobileContext(browser);
    const page = await ctx.newPage();
    page.on('console', (m) => {
      if (m.type() === 'error') console.error('[swarm console]', m.text());
    });
    await page.goto(`${baseUrl}/#/swarm?theme=dark`, {waitUntil: 'networkidle'});
    await waitForFlutterReady(page, 6200);
    await page.screenshot({path: path.join(PROBE_DIR, 'swarm_done.png')});
    await ctx.close();
  }

  // 3. Desktop 3-pane (dark + light hero check)
  {
    const ctx = await newDesktopContext(browser);
    const page = await ctx.newPage();
    page.on('console', (m) => {
      if (m.type() === 'error') console.error('[desktop console]', m.text());
    });
    await page.goto(`${baseUrl}/#/desktop?theme=dark`, {waitUntil: 'networkidle'});
    await waitForFlutterReady(page, 2200);
    await page.screenshot({path: path.join(PROBE_DIR, 'desktop_dark.png')});
    await ctx.close();

    const ctxLight = await newDesktopContext(browser);
    const pageLight = await ctxLight.newPage();
    await pageLight.goto(`${baseUrl}/#/desktop?theme=light`, {waitUntil: 'networkidle'});
    await waitForFlutterReady(pageLight, 2200);
    await pageLight.screenshot({path: path.join(PROBE_DIR, 'desktop_light.png')});
    await ctxLight.close();
  }

  // 4. Mobile Home (dark)
  {
    const ctx = await newMobileContext(browser);
    const page = await ctx.newPage();
    page.on('console', (m) => {
      if (m.type() === 'error') console.error('[home console]', m.text());
    });
    await page.goto(`${baseUrl}/#/home?theme=dark`, {waitUntil: 'networkidle'});
    await waitForFlutterReady(page, 2000);
    await page.screenshot({path: path.join(PROBE_DIR, 'home_dark.png')});
    await ctx.close();
  }

  console.log(`Saved probe screenshots to ${PROBE_DIR}`);
}

async function recordMobileAcp(browser, baseUrl) {
  console.log('\n=== Recording mobile_acp.mp4 ===');
  const ctx = await newMobileContext(browser);
  const page = await ctx.newPage();
  const cdp = await ctx.newCDPSession(page);

  await page.goto(`${baseUrl}/#/acp?theme=light&manual=1`, {waitUntil: 'networkidle'});
  await waitForFlutterReady(page, 1800);

  const rec = new ScreencastRecorder(page, 'mobile_acp', {fps: 30});
  await rec.start();

  // Hold clean ready header briefly then trigger deterministic scenario playback
  await sleep(450);
  await page.keyboard.press('Space');

  // Stream + Edit diff + Command Approval bar appears (~3.2s after trigger)
  // Hold ~1.6s so viewer clearly sees "Command Approval: flutter test test/ws_client_test.dart"
  await sleep(4850);

  // Tap orange "Allow Once" button on Command Approval card (x=326, y=842 verified via probe)
  await touchTap(cdp, 326, 842);
  await sleep(3100);

  // Smooth wheel scroll up to inspect syntax-highlighted Edit diff, then back down (no accidental text selection)
  await smoothWheel(page, 200, 420, -240, 26, 1100);
  await sleep(1000);
  await smoothWheel(page, 200, 420, 240, 26, 1100);
  await sleep(1600);

  await rec.stopAndEncode(path.join(RAW_DIR, 'mobile_acp.mp4'), 30);
  await ctx.close();
}

async function recordMobileSwarm(browser, baseUrl) {
  console.log('\n=== Recording mobile_swarm.mp4 ===');
  const ctx = await newMobileContext(browser);
  const page = await ctx.newPage();
  const cdp = await ctx.newCDPSession(page);

  await page.goto(`${baseUrl}/#/swarm?theme=dark&manual=1`, {waitUntil: 'networkidle'});
  await waitForFlutterReady(page, 1800);

  const rec = new ScreencastRecorder(page, 'mobile_swarm', {fps: 30});
  await rec.start();

  await sleep(450);
  await page.keyboard.press('Space');

  // Watch Swarm (3) bar appear and color-coded SwarmPostCards stream in chronologically
  await sleep(6450);

  // Tap a SwarmPostCard to expand its full message
  await touchTap(cdp, 200, 490);
  await sleep(1800);
  // Tap again to collapse
  await touchTap(cdp, 200, 490);
  await sleep(650);

  // Tap the bottom "Swarm (3)" BackgroundTasksBar (x=200, y=768 verified via probe)
  await touchTap(cdp, 200, 768);
  await sleep(2500);

  // Dismiss bottom sheet by tapping dimmed backdrop at top-left empty area (avoids copy button)
  await touchTap(cdp, 36, 140);
  await sleep(950);

  // Gentle wheel scroll to show coordinator + worker posts cleanly
  await smoothWheel(page, 200, 420, -180, 24, 1000);
  await sleep(1600);

  await rec.stopAndEncode(path.join(RAW_DIR, 'mobile_swarm.mp4'), 30);
  await ctx.close();
}

async function recordDesktopWorkspace(browser, baseUrl) {
  console.log('\n=== Recording desktop_workspace.mp4 ===');
  const ctx = await newDesktopContext(browser);
  const page = await ctx.newPage();

  await page.goto(`${baseUrl}/#/desktop?theme=dark`, {waitUntil: 'networkidle'});
  await waitForFlutterReady(page, 2400);

  const rec = new ScreencastRecorder(page, 'desktop_workspace', {fps: 30});
  await rec.start();

  // Let viewer take in the 3-pane layout (Sessions | Antigravity Swarm | Git Diff)
  await sleep(1800);

  // Scroll center Swarm pane slightly up then down
  await smoothWheel(page, 600, 420, -240, 30, 1200);
  await sleep(650);
  await smoothWheel(page, 600, 420, 260, 30, 1200);
  await sleep(650);

  // Click a SwarmPostCard in the center pane to expand it (x=580, y=528 verified via probe)
  await page.mouse.click(580, 528);
  await sleep(1700);

  // Scroll right Git Diff pane smoothly so real Dart/Flutter diffs glide by
  await smoothWheel(page, 1090, 450, 420, 42, 2000);
  await sleep(900);
  await smoothWheel(page, 1090, 450, 320, 36, 1600);
  await sleep(1100);

  // Scroll left Session List pane gently to show Antigravity / Codex / Claude sessions
  await smoothWheel(page, 150, 450, 240, 28, 1200);
  await sleep(850);
  await smoothWheel(page, 150, 450, -240, 28, 1200);
  await sleep(1500);

  await rec.stopAndEncode(path.join(RAW_DIR, 'desktop_workspace.mp4'), 30);
  await ctx.close();
}

async function recordDesktopHeroLight(browser, baseUrl) {
  console.log('\n=== Recording desktop_hero_light.mp4 ===');
  const ctx = await newDesktopContext(browser);
  const page = await ctx.newPage();

  await page.goto(`${baseUrl}/#/desktop?theme=light`, {waitUntil: 'networkidle'});
  await waitForFlutterReady(page, 2200);

  const rec = new ScreencastRecorder(page, 'desktop_hero_light', {fps: 30});
  await rec.start();

  await sleep(900);
  await smoothWheel(page, 1080, 420, 280, 34, 1800);
  await sleep(1800);

  await rec.stopAndEncode(path.join(RAW_DIR, 'desktop_hero_light.mp4'), 30);
  await ctx.close();
}

async function recordMobileHome(browser, baseUrl) {
  console.log('\n=== Recording mobile_home.mp4 ===');
  const ctx = await newMobileContext(browser);
  const page = await ctx.newPage();
  const cdp = await ctx.newCDPSession(page);

  await page.goto(`${baseUrl}/#/home?theme=dark`, {waitUntil: 'networkidle'});
  await waitForFlutterReady(page, 2200);

  const rec = new ScreencastRecorder(page, 'mobile_home', {fps: 30});
  await rec.start();

  // Hold top of connected session list (Active + Antigravity / Codex / Claude)
  await sleep(2200);

  // Smooth scroll down to inspect recent sessions across projects
  await touchDrag(cdp, 200, 620, 200, 280, 36, 1500);
  await sleep(1400);

  // Smooth scroll back up
  await touchDrag(cdp, 200, 300, 200, 640, 36, 1500);
  await sleep(2200);

  await rec.stopAndEncode(path.join(RAW_DIR, 'mobile_home.mp4'), 30);
  await ctx.close();
}

async function main() {
  const mode = process.argv[2] || 'all';
  if (!fs.existsSync(path.join(WEB_DIR, 'index.html'))) {
    throw new Error(`Flutter web build not found at ${WEB_DIR}. Run flutter build web first.`);
  }

  const {server, url} = await startStaticServer(WEB_DIR);
  console.log(`Serving ${WEB_DIR} at ${url}`);

  const browser = await chromium.launch({
    channel: 'chrome',
    headless: true,
  });

  try {
    if (mode === 'probe') {
      await runProbe(browser, url);
    } else if (mode === 'acp') {
      await recordMobileAcp(browser, url);
    } else if (mode === 'swarm') {
      await recordMobileSwarm(browser, url);
    } else if (mode === 'desktop') {
      await recordDesktopWorkspace(browser, url);
    } else if (mode === 'hero') {
      await recordDesktopHeroLight(browser, url);
    } else if (mode === 'home') {
      await recordMobileHome(browser, url);
    } else if (mode === 'all') {
      await recordMobileAcp(browser, url);
      await recordMobileSwarm(browser, url);
      await recordDesktopWorkspace(browser, url);
      await recordDesktopHeroLight(browser, url);
      await recordMobileHome(browser, url);
    } else {
      throw new Error(`Unknown mode: ${mode}`);
    }
  } finally {
    await browser.close();
    server.close();
  }
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
