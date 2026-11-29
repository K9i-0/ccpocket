#!/usr/bin/env node
/**
 * Builds manifest.json for the CC Pocket Antigravity X promo video (1920x1080, 30fps, 60.0s).
 * Probes raw video and generated audio with kasaneru/media so every frame boundary is exact.
 */
import fs from 'node:fs';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
import {probeMedia} from '/Users/kotahayashi/Workspace/kasaneru/src/media.mjs';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const FPS = 30;
const WIDTH = 1920;
const HEIGHT = 1080;
const DURATION = 1800; // 60.0s @ 30fps

const rawFiles = {
  acp: path.join(__dirname, 'raw/mobile_acp.mp4'),
  swarm: path.join(__dirname, 'raw/mobile_swarm.mp4'),
  desktop: path.join(__dirname, 'raw/desktop_workspace.mp4'),
  heroDesktop: path.join(__dirname, 'raw/desktop_hero_light.mp4'),
  home: path.join(__dirname, 'raw/mobile_home.mp4'),
};

const info = {};
for (const [k, file] of Object.entries(rawFiles)) {
  if (!fs.existsSync(file)) {
    throw new Error(`Missing raw footage: ${file}. Run "node tools/antigravity_promo/record.mjs all" first.`);
  }
  info[k] = probeMedia(file, FPS);
  console.log(`[probe] ${k}: ${info[k].width}x${info[k].height}, ${info[k].durationInFrames} frames`);
}

function assertClip(name, mediaInfo, trimBefore, durationInFrames) {
  if (trimBefore + durationInFrames > mediaInfo.durationInFrames) {
    throw new Error(
      `Clip ${name} exceeds asset length: trimBefore(${trimBefore}) + duration(${durationInFrames}) > ${mediaInfo.durationInFrames}`
    );
  }
}

// Section boundaries (integer frames @ 30fps — single source of truth passed via props)
const timeline = {
  fps: FPS,
  durationInFrames: DURATION,
  heroEnd: 120,        // 0.0s - 4.0s
  acpStart: 120,       // 4.0s - 15.0s (Official agy acp streaming + edit + approval)
  swarmStart: 450,     // 15.0s - 29.5s (Dedicated Swarm UI in Dark mode)
  desktopStart: 885,   // 29.5s - 46.0s (Desktop 3-pane workspace)
  selfHostStart: 1380, // 46.0s - 54.2s (Self-hosted local Bridge + connected Home)
  outroStart: 1626,    // 54.2s - 60.0s (Outro CTA card)
};

// Pick clean trimBefore offsets based on probed durations & contact-sheet inspection
const heroDesktopDur = 124;
const heroMobileTrim = 90;  // 3.0s..7.1s of mobile_acp (Edit diff + Command Approval + tests pass)
const acpDur = 334;         // 118..452 (0.0s..11.1s of mobile_acp)
const swarmDur = 442;       // 448..890 (0.0s..14.7s of mobile_swarm)
const desktopTrim = 300;    // 10.0s..26.7s of desktop_workspace (Swarm expand + Git Diff glide)
const desktopDur = 502;     // 883..1385
const homeDur = 250;        // 1378..1628 (0.0s..8.3s of mobile_home)

assertClip('hero_desktop', info.heroDesktop, 0, heroDesktopDur);
assertClip('hero_mobile', info.acp, heroMobileTrim, 124);
assertClip('mobile_acp', info.acp, 0, acpDur);
assertClip('mobile_swarm', info.swarm, 0, swarmDur);
assertClip('desktop_workspace', info.desktop, desktopTrim, desktopDur);
assertClip('mobile_home', info.home, 0, homeDur);

const narrationPlan = [
  {id: '01_hero', from: 8},
  {id: '02_acp', from: 132},
  {id: '03_swarm', from: 468},
  {id: '04_desktop', from: 900},
  {id: '05_selfhost', from: 1396},
  {id: '06_outro', from: 1644},
];

const bgmFile = path.join(__dirname, 'audio/bgm_60s.wav');
const audioTracks = [];
let hasAudio = false;

if (fs.existsSync(bgmFile)) {
  const bgmInfo = probeMedia(bgmFile, FPS);
  console.log(`[probe] bgm: ${bgmInfo.durationSeconds}s (${bgmInfo.durationInFrames} frames, ${bgmInfo.channels}ch)`);
  audioTracks.push({
    src: 'audio/bgm_60s.wav',
    from: 0,
    durationInFrames: DURATION,
    volume: 0.24,
    fadeIn: 18,
    fadeOut: 45,
    duck: {
      by: 'narration',
      to: 0.36,
      attack: 6,
      release: 14,
      lead: 4,
      tail: 8,
      threshold: -35,
    },
  });
  hasAudio = true;
}

let prevEnd = 0;
for (const item of narrationPlan) {
  const rel = `audio/narration/${item.id}.wav`;
  const abs = path.join(__dirname, rel);
  if (!fs.existsSync(abs)) {
    throw new Error(`Missing narration audio: ${abs}`);
  }
  const aInfo = probeMedia(abs, FPS);
  const durFrames = aInfo.durationInFrames;
  const endFrame = item.from + durFrames;
  if (item.from < prevEnd) {
    throw new Error(`Narration overlap: ${item.id} starts at ${item.from} before previous ends at ${prevEnd}`);
  }
  if (endFrame > DURATION) {
    throw new Error(`Narration ${item.id} exceeds video duration: ends at ${endFrame} > ${DURATION}`);
  }
  prevEnd = endFrame;
  console.log(
    `[audio] ${item.id}: frame ${item.from}..${endFrame} (${(item.from / FPS).toFixed(2)}s..${(endFrame / FPS).toFixed(2)}s, ${aInfo.durationSeconds}s)`
  );
  audioTracks.push({
    src: rel,
    from: item.from,
    durationInFrames: durFrames,
    group: 'narration',
    volume: 1.0,
    fadeIn: 2,
    fadeOut: 3,
  });
  hasAudio = true;
}

const manifest = {
  composition: {
    width: WIDTH,
    height: HEIGHT,
    fps: FPS,
    durationInFrames: DURATION,
  },
  background: '#f5f8fc',
  scenes: {
    browser: 'scene.tsx',
  },
  layers: [
    // 1. Dynamic studio background + device frames behind video
    {
      type: 'scene',
      id: 'bg',
      scene: 'bg',
      opaque: true,
    },
    // 2. S0 Hero: Light Desktop 3-pane workspace (native fullSizeContentView, no extra titlebar)
    {
      type: 'video',
      x: 804,
      y: 162,
      width: 960,
      height: 570,
      fit: 'cover',
      radius: 14,
      clips: [
        {
          src: 'raw/desktop_hero_light.mp4',
          from: 0,
          trimBefore: 0,
          durationInFrames: heroDesktopDur,
          fadeOut: 8,
        },
      ],
    },
    // 3. S0 Hero: Desktop traffic lights overlay + iPhone 16 Pro chassis layered ABOVE desktop (bottom-right)
    {
      type: 'scene',
      id: 'heroPhone',
      scene: 'heroPhone',
    },
    // 4. S0 Hero: Mobile Antigravity ACP live preview inside front-right iPhone
    {
      type: 'video',
      x: 1536,
      y: 258,
      width: 294,
      height: 640,
      fit: 'cover',
      clips: [
        {
          src: 'raw/mobile_acp.mp4',
          from: 0,
          trimBefore: heroMobileTrim,
          durationInFrames: 124,
          fadeOut: 8,
        },
      ],
    },
    // 5. S1: Official agy acp mobile session (Light) — crisp 520px closeup inside slim bezel (top AppBar bleeds cleanly, bottom frame visible)
    {
      type: 'video',
      x: 132,
      y: -88,
      width: 520,
      height: 1130,
      fit: 'cover',
      radius: 38,
      clips: [
        {
          src: 'raw/mobile_acp.mp4',
          from: 118,
          trimBefore: 0,
          durationInFrames: acpDur,
          fadeIn: 8,
          fadeOut: 8,
        },
      ],
    },
    // 6. S2: Dedicated Swarm UI mobile session (Dark) — identical closeup geometry so light->dark transition is seamless
    {
      type: 'video',
      x: 132,
      y: -88,
      width: 520,
      height: 1130,
      fit: 'cover',
      radius: 38,
      clips: [
        {
          src: 'raw/mobile_swarm.mp4',
          from: 448,
          trimBefore: 0,
          durationInFrames: swarmDur,
          fadeIn: 8,
          fadeOut: 8,
        },
      ],
    },
    // 7. S3: Centered large Desktop 3-pane workspace (Dark, native fullSizeContentView macOS window)
    {
      type: 'video',
      x: 248,
      y: 118,
      width: 1424,
      height: 846,
      fit: 'cover',
      radius: 16,
      clips: [
        {
          src: 'raw/desktop_workspace.mp4',
          from: 883,
          trimBefore: desktopTrim,
          durationInFrames: desktopDur,
          fadeIn: 8,
          fadeOut: 8,
        },
      ],
    },
    // 8. S4: Self-hosted connected session list — crisp 520px closeup (top bezel + local bridge header sharp, bottom bleeds cleanly)
    {
      type: 'video',
      x: 132,
      y: 44,
      width: 520,
      height: 1130,
      fit: 'cover',
      radius: 38,
      clips: [
        {
          src: 'raw/mobile_home.mp4',
          from: 1378,
          trimBefore: 0,
          durationInFrames: homeDur,
          fadeIn: 8,
          fadeOut: 10,
        },
      ],
    },
    // 9. Top overlay: iPhone status bar/Dynamic Island/home bar, minimal typography, architecture diagram, outro, subtitles
    {
      type: 'scene',
      id: 'overlay',
      scene: 'overlay',
    },
  ],
  ...(hasAudio
    ? {
        audio: audioTracks,
        master: {
          loudnorm: {i: -16, tp: -1.5, lra: 11},
          limiter: 0.95,
        },
      }
    : {}),
  props: {
    timeline,
    siteUrl: 'ccpocket.k9i.app',
    githubRepo: 'github.com/K9i-0/ccpocket',
  },
};

const outPath = path.join(__dirname, 'manifest.json');
fs.writeFileSync(outPath, JSON.stringify(manifest, null, 2) + '\n');
console.log(`Wrote ${outPath} (${DURATION} frames @ ${FPS}fps = ${(DURATION / FPS).toFixed(1)}s)`);
