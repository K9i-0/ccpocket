import React from 'react';
import {renderToStaticMarkup} from 'react-dom/server';
import {clamp, interpolate} from 'kasaneru/anim';

export const css = `
* {
  box-sizing: border-box;
  margin: 0;
  padding: 0;
}
#root {
  width: 1920px;
  height: 1080px;
  font-family: -apple-system, BlinkMacSystemFont, "SF Pro Display", "Inter", "Helvetica Neue", Arial, sans-serif;
  font-synthesis: none;
  -webkit-font-smoothing: antialiased;
  text-rendering: geometricPrecision;
}
code, .mono {
  font-family: "SF Mono", "JetBrains Mono", Menlo, Monaco, Consolas, monospace;
}
`;

interface Timeline {
  fps: number;
  durationInFrames: number;
  heroEnd: number;       // 120  (0.0s - 4.0s)
  acpStart: number;      // 120  (4.0s - 15.0s)
  swarmStart: number;    // 450  (15.0s - 29.5s)
  desktopStart: number;  // 885  (29.5s - 46.0s)
  selfHostStart: number; // 1380 (46.0s - 54.2s)
  outroStart: number;    // 1626 (54.2s - 60.0s)
}

interface Props {
  timeline: Timeline;
  siteUrl?: string;
  githubRepo?: string;
}

interface SubtitleCue {
  from: number;
  to: number;
  text: string;
}

// Short, mobile-readable 1-line subtitle cues synced to measured WAV pauses @ 30fps
const SUBTITLES: SubtitleCue[] = [
  {from: 8, to: 111, text: 'Flutter dev using Antigravity? Meet CC Pocket.'},
  {from: 132, to: 210, text: 'Why not use an open-source client built in Flutter?'},
  {from: 212, to: 300, text: 'It connects over the official agy acp protocol,'},
  {from: 301, to: 378, text: 'with streaming diffs and tool approvals.'},
  {from: 468, to: 542, text: 'Run a multi-agent Swarm right from your phone.'},
  {from: 544, to: 597, text: 'Every worker gets its own color and live status bar,'},
  {from: 598, to: 706, text: 'with expandable board posts built for mobile.'},
  {from: 900, to: 972, text: 'Same Flutter codebase on desktop too.'},
  {from: 974, to: 1082, text: 'Follow Swarm agents, sessions, and live Git diffs'},
  {from: 1084, to: 1180, text: 'side by side on macOS, Linux, and Windows.'},
  {from: 1396, to: 1498, text: 'Self-hosted on your own machine via a local Bridge.'},
  {from: 1500, to: 1558, text: 'Your code never leaves your hardware.'},
  {from: 1644, to: 1716, text: 'Free and open source under MIT.'},
  {from: 1718, to: 1778, text: 'Try CC Pocket today.'},
];

function mixHex(a: string, b: string, t: number): string {
  const k = clamp(t, 0, 1);
  const pa = [parseInt(a.slice(1, 3), 16), parseInt(a.slice(3, 5), 16), parseInt(a.slice(5, 7), 16)];
  const pb = [parseInt(b.slice(1, 3), 16), parseInt(b.slice(3, 5), 16), parseInt(b.slice(5, 7), 16)];
  const r = Math.round(pa[0] + (pb[0] - pa[0]) * k);
  const g = Math.round(pa[1] + (pb[1] - pa[1]) * k);
  const bl = Math.round(pa[2] + (pb[2] - pa[2]) * k);
  return `rgb(${r}, ${g}, ${bl})`;
}

function darkAmount(f: number, tl: Timeline): number {
  if (f < tl.swarmStart - 8) return 0;
  return interpolate(f, [tl.swarmStart - 8, tl.swarmStart + 10], [0, 1], 'outCubic');
}

function sectionFade(f: number, start: number, end: number, fadeIn = 8, fadeOut = 8): number {
  const i = fadeIn > 0 ? interpolate(f, [start, start + fadeIn], [0, 1], 'outCubic') : 1;
  const o = fadeOut > 0 ? interpolate(f, [end - fadeOut, end], [1, 0], 'outCubic') : 1;
  return clamp(Math.min(i, o), 0, 1);
}

// Neutral studio palette harmonized with CC Pocket's real #F7F7F8 light and #0A0A0A dark surfaces
function themeColors(dark: number) {
  return {
    bgTop: mixHex('#f9fafc', '#06070a', dark),
    bgMid: mixHex('#f2f4f8', '#0a0c12', dark),
    bgBottom: mixHex('#e9edf5', '#0e1118', dark),
    text: mixHex('#0c0f14', '#f8fafc', dark),
    sub: mixHex('#4b5563', '#a1a1aa', dark),
    muted: mixHex('#6b7280', '#71717a', dark),
    accent: mixHex('#2563eb', '#60a5fa', dark),
  };
}

interface IPhoneSpec {
  screenX: number;
  screenY: number;
  screenW: number;
  screenH: number;
  statusH: number;
  homeH: number;
  bezel: number;
  screenRadius: number;
}

const HERO_IPHONE: IPhoneSpec = {
  screenX: 1536,
  screenY: 224,
  screenW: 294,
  screenH: 696, // 34 (status) + 640 (video) + 22 (home) -> bottom edge 931, positioned bottom-right over desktop
  statusH: 34,
  homeH: 22,
  bezel: 11,
  screenRadius: 34,
};

/**
 * Native macOS fullSizeContentView window shadow & frame (NO extra titlebar bar —
 * matches CC Pocket's real MainFlutterWindow.swift: titleVisibility = .hidden,
 * titlebarAppearsTransparent = true, fullSizeContentView).
 */
const MacFramelessWindowBackdrop: React.FC<{
  x: number;
  y: number;
  width: number;
  height: number;
  radius: number;
  dark: boolean;
  opacity?: number;
}> = ({x, y, width, height, radius, dark, opacity = 1}) => (
  <div
    style={{
      position: 'absolute',
      left: x - 1,
      top: y - 1,
      width: width + 2,
      height: height + 2,
      borderRadius: radius + 1,
      background: dark ? '#0a0a0a' : '#f7f7f8',
      border: dark ? '1px solid rgba(255, 255, 255, 0.14)' : '1px solid rgba(15, 23, 42, 0.12)',
      boxShadow: dark
        ? '0 40px 100px rgba(0, 0, 0, 0.78), 0 14px 36px rgba(0, 0, 0, 0.56), 0 0 0 1px rgba(255, 255, 255, 0.05)'
        : '0 32px 84px rgba(15, 23, 42, 0.16), 0 8px 24px rgba(15, 23, 42, 0.08)',
      opacity,
    }}
  />
);

/**
 * Native macOS traffic lights + subtle top inner highlight rendered directly in the
 * left-pane 88x52pt inset space of CC Pocket's frameless desktop window.
 */
const MacFramelessWindowOverlay: React.FC<{
  x: number;
  y: number;
  width: number;
  height: number;
  radius: number;
  dark: boolean;
  opacity?: number;
}> = ({x, y, width, height, radius, dark, opacity = 1}) => {
  const s = width / 1280;
  const dot = Number((12 * s).toFixed(1));
  const gap = Number((8 * s).toFixed(1));
  const padLeft = Math.round(18 * s);
  const padTop = Math.round((52 * s - dot) / 2);

  return (
    <div
      style={{
        position: 'absolute',
        left: x,
        top: y,
        width,
        height,
        borderRadius: radius,
        boxShadow: dark
          ? 'inset 0 1px 0 rgba(255, 255, 255, 0.12), inset 0 0 0 1px rgba(255, 255, 255, 0.08)'
          : 'inset 0 1px 0 rgba(255, 255, 255, 0.8), inset 0 0 0 1px rgba(15, 23, 42, 0.08)',
        opacity,
        pointerEvents: 'none',
      }}
    >
      <div
        style={{
          position: 'absolute',
          left: padLeft,
          top: padTop,
          display: 'flex',
          alignItems: 'center',
          gap,
        }}
      >
        <span
          style={{
            width: dot,
            height: dot,
            borderRadius: '50%',
            background: '#ff5f57',
            boxShadow: 'inset 0 0 0 0.5px rgba(0,0,0,0.18)',
            display: 'inline-block',
          }}
        />
        <span
          style={{
            width: dot,
            height: dot,
            borderRadius: '50%',
            background: '#febc2e',
            boxShadow: 'inset 0 0 0 0.5px rgba(0,0,0,0.18)',
            display: 'inline-block',
          }}
        />
        <span
          style={{
            width: dot,
            height: dot,
            borderRadius: '50%',
            background: '#28c840',
            boxShadow: 'inset 0 0 0 0.5px rgba(0,0,0,0.18)',
            display: 'inline-block',
          }}
        />
      </div>
    </div>
  );
};

/**
 * Sleek close-up titanium phone bezel for S1 / S2 / S4 (520x1130 UI closeup):
 * keeps realistic hardware depth & rounded corners where visible while letting
 * the opposite edge bleed cleanly off-screen without chunky full-phone waste.
 */
const SlimDeviceCloseupBackdrop: React.FC<{
  x: number;
  y: number;
  width: number;
  height: number;
  bezel?: number;
  radius?: number;
  dark: boolean;
  studioDark: number;
  opacity?: number;
}> = ({x, y, width, height, bezel = 11, radius = 38, dark, studioDark, opacity = 1}) => {
  const outerR = radius + bezel - 1;
  return (
    <div
      style={{
        position: 'absolute',
        left: x - bezel,
        top: y - bezel,
        width: width + bezel * 2,
        height: height + bezel * 2,
        borderRadius: outerR,
        background:
          studioDark > 0.5
            ? 'linear-gradient(155deg, #3a3f4a 0%, #1c1f26 26%, #111318 72%, #2c313b 100%)'
            : 'linear-gradient(155deg, #4b5260 0%, #232832 28%, #151820 74%, #353b47 100%)',
        padding: 2,
        boxShadow:
          studioDark > 0.5
            ? '0 44px 110px rgba(0, 0, 0, 0.80), 0 14px 36px rgba(0, 0, 0, 0.56)'
            : '0 38px 92px rgba(15, 23, 42, 0.26), 0 12px 30px rgba(15, 23, 42, 0.14)',
        opacity,
      }}
    >
      <div
        style={{
          width: '100%',
          height: '100%',
          borderRadius: outerR - 2,
          background: '#08090c',
          border: '1px solid rgba(255, 255, 255, 0.14)',
          position: 'relative',
          overflow: 'hidden',
        }}
      >
        <div
          style={{
            position: 'absolute',
            left: bezel - 3,
            top: bezel - 3,
            width,
            height,
            borderRadius: radius,
            background: dark ? '#0a0a0a' : '#f7f7f8',
          }}
        />
      </div>
    </div>
  );
};

const SlimDeviceCloseupRim: React.FC<{
  x: number;
  y: number;
  width: number;
  height: number;
  bezel?: number;
  radius?: number;
  dark: boolean;
  opacity?: number;
}> = ({x, y, width, height, bezel = 11, radius = 38, dark, opacity = 1}) => (
  <div
    style={{
      position: 'absolute',
      left: x - bezel,
      top: y - bezel,
      width: width + bezel * 2,
      height: height + bezel * 2,
      opacity,
      pointerEvents: 'none',
    }}
  >
    {/* Crisp black inner bezel mask covering video corners seamlessly */}
    <div
      style={{
        position: 'absolute',
        inset: 2.5,
        borderRadius: radius + bezel - 3.5,
        border: `${bezel - 2.5}px solid #08090c`,
      }}
    />
    {/* Subtle glass edge specular highlight */}
    <div
      style={{
        position: 'absolute',
        left: bezel,
        top: bezel,
        width,
        height,
        borderRadius: radius,
        boxShadow: dark
          ? 'inset 0 0 0 1px rgba(255, 255, 255, 0.10)'
          : 'inset 0 0 0 1px rgba(15, 23, 42, 0.08)',
      }}
    />
  </div>
);

const IPhoneChassis: React.FC<{
  spec: IPhoneSpec;
  appDark: boolean;
  studioDark: number;
  opacity?: number;
}> = ({spec, appDark, studioDark, opacity = 1}) => {
  const {screenX, screenY, screenW, screenH, statusH, homeH, bezel, screenRadius} = spec;
  const outerW = screenW + bezel * 2;
  const outerH = screenH + bezel * 2;
  const outerR = screenRadius + bezel - 1;
  const scale = screenW / 386;
  const chromeBg = appDark ? '#0a0a0a' : '#f7f7f8';
  const bodyBg = appDark ? '#0a0a0a' : '#f7f7f8';

  return (
    <div
      style={{
        position: 'absolute',
        left: screenX - bezel,
        top: screenY - bezel,
        width: outerW,
        height: outerH,
        borderRadius: outerR,
        background: 'linear-gradient(155deg, #3c424d 0%, #1d2129 22%, #13161c 68%, #2e3440 100%)',
        padding: 2.5,
        boxShadow:
          studioDark > 0.5
            ? '0 36px 88px rgba(0, 0, 0, 0.74), 0 12px 28px rgba(0, 0, 0, 0.52)'
            : '0 34px 80px rgba(15, 23, 42, 0.30), 0 10px 24px rgba(15, 23, 42, 0.14)',
        opacity,
      }}
    >
      <div
        style={{
          width: '100%',
          height: '100%',
          borderRadius: outerR - 2.5,
          background: '#0b0d11',
          border: '1px solid rgba(255, 255, 255, 0.14)',
          position: 'relative',
          overflow: 'hidden',
        }}
      >
        <div
          style={{
            position: 'absolute',
            left: bezel - 3.5,
            top: bezel - 3.5,
            width: screenW,
            height: screenH,
            borderRadius: screenRadius,
            background: bodyBg,
            overflow: 'hidden',
          }}
        >
          <div style={{width: '100%', height: statusH + 2, background: chromeBg}} />
          <div
            style={{
              position: 'absolute',
              left: 0,
              right: 0,
              bottom: 0,
              height: homeH + 2,
              background: bodyBg,
            }}
          />
        </div>
      </div>

      {/* Hardware side buttons */}
      <div
        style={{
          position: 'absolute',
          right: -3.5,
          top: Math.round(212 * scale),
          width: 3.5,
          height: Math.round(78 * scale),
          borderRadius: '0 2.5px 2.5px 0',
          background: 'linear-gradient(180deg, #4b5260 0%, #242933 50%, #3d4350 100%)',
        }}
      />
      <div
        style={{
          position: 'absolute',
          left: -3.5,
          top: Math.round(138 * scale),
          width: 3.5,
          height: Math.round(28 * scale),
          borderRadius: '2.5px 0 0 2.5px',
          background: 'linear-gradient(180deg, #4b5260 0%, #242933 50%, #3d4350 100%)',
        }}
      />
      <div
        style={{
          position: 'absolute',
          left: -3.5,
          top: Math.round(188 * scale),
          width: 3.5,
          height: Math.round(54 * scale),
          borderRadius: '2.5px 0 0 2.5px',
          background: 'linear-gradient(180deg, #4b5260 0%, #242933 50%, #3d4350 100%)',
        }}
      />
      <div
        style={{
          position: 'absolute',
          left: -3.5,
          top: Math.round(254 * scale),
          width: 3.5,
          height: Math.round(54 * scale),
          borderRadius: '2.5px 0 0 2.5px',
          background: 'linear-gradient(180deg, #4b5260 0%, #242933 50%, #3d4350 100%)',
        }}
      />
    </div>
  );
};

const IPhoneScreenOverlay: React.FC<{
  spec: IPhoneSpec;
  appDark: boolean;
  opacity?: number;
}> = ({spec, appDark, opacity = 1}) => {
  const {screenX, screenY, screenW, screenH, statusH, homeH, bezel, screenRadius} = spec;
  const s = screenW / 386;
  const fg = appDark ? '#f8fafc' : '#0f172a';
  const islandW = Math.round(108 * s);
  const islandH = Math.round(28 * s);
  const islandTop = Math.round((statusH - islandH) / 2);
  const lensD = Math.round(11 * s);
  const homeBarW = Math.round(134 * s);
  const homeBarH = Math.max(4, Math.round(5 * s));

  return (
    <div
      style={{
        position: 'absolute',
        left: screenX - bezel,
        top: screenY - bezel,
        width: screenW + bezel * 2,
        height: screenH + bezel * 2,
        opacity,
        pointerEvents: 'none',
      }}
    >
      <div
        style={{
          position: 'absolute',
          inset: 3,
          borderRadius: screenRadius + bezel - 4,
          border: `${bezel - 3}px solid #0b0d11`,
        }}
      />
      <div
        style={{
          position: 'absolute',
          left: bezel,
          top: bezel,
          width: screenW,
          height: screenH,
          borderRadius: screenRadius,
          boxShadow: 'inset 0 0 0 1px rgba(255, 255, 255, 0.08)',
        }}
      />

      {/* iOS Status Bar (9:41 + Dynamic Island + Cellular / Wi-Fi / Battery) */}
      <div
        style={{
          position: 'absolute',
          left: bezel,
          top: bezel,
          width: screenW,
          height: statusH,
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          padding: `0 ${Math.round(24 * s)}px`,
        }}
      >
        <div
          style={{
            width: Math.round(64 * s),
            fontSize: Number((14.5 * s).toFixed(1)),
            fontWeight: 700,
            color: fg,
            letterSpacing: '-0.02em',
            fontVariantNumeric: 'tabular-nums',
            textAlign: 'left',
          }}
        >
          9:41
        </div>

        <div
          style={{
            position: 'absolute',
            left: '50%',
            top: islandTop,
            transform: 'translateX(-50%)',
            width: islandW,
            height: islandH,
            borderRadius: 999,
            background: '#050608',
            boxShadow: 'inset 0 0 0 1px rgba(255, 255, 255, 0.07)',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'flex-end',
            paddingRight: Math.round(9 * s),
          }}
        >
          <div
            style={{
              width: lensD,
              height: lensD,
              borderRadius: '50%',
              background: 'radial-gradient(circle at 35% 35%, #2c4a7c 0%, #0d1526 55%, #04060a 100%)',
              border: '1px solid rgba(148, 163, 184, 0.16)',
            }}
          />
        </div>

        <div style={{display: 'flex', alignItems: 'center', gap: Math.round(6 * s)}}>
          <svg width={Math.round(17 * s)} height={Math.round(12 * s)} viewBox="0 0 17 12" fill="none">
            <rect x="0.5" y="8" width="2.8" height="3.5" rx="0.8" fill={fg} />
            <rect x="4.8" y="5.8" width="2.8" height="5.7" rx="0.8" fill={fg} />
            <rect x="9.1" y="3.3" width="2.8" height="8.2" rx="0.8" fill={fg} />
            <rect x="13.4" y="0.8" width="2.8" height="10.7" rx="0.8" fill={fg} />
          </svg>
          <svg width={Math.round(16 * s)} height={Math.round(12 * s)} viewBox="0 0 16 12" fill="none">
            <path d="M1.2 3.8C4.9 0.5 11.1 0.5 14.8 3.8" stroke={fg} strokeWidth="1.65" strokeLinecap="round" />
            <path d="M3.7 6.5C6.1 4.4 9.9 4.4 12.3 6.5" stroke={fg} strokeWidth="1.65" strokeLinecap="round" />
            <circle cx="8" cy="10" r="1.45" fill={fg} />
          </svg>
          <svg width={Math.round(25 * s)} height={Math.round(12 * s)} viewBox="0 0 25 12" fill="none">
            <rect
              x="0.75"
              y="0.75"
              width="20.5"
              height="10.5"
              rx="3"
              stroke={fg}
              strokeOpacity="0.45"
              strokeWidth="1.2"
            />
            <rect x="2.4" y="2.4" width="17.2" height="7.2" rx="1.6" fill={fg} />
            <path
              d="M22.8 4.2C23.5 4.4 24 5.1 24 6C24 6.9 23.5 7.6 22.8 7.8V4.2Z"
              fill={fg}
              fillOpacity="0.5"
            />
          </svg>
        </div>
      </div>

      {/* Bottom iOS Home Indicator */}
      <div
        style={{
          position: 'absolute',
          left: bezel,
          top: bezel + screenH - homeH,
          width: screenW,
          height: homeH,
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
        }}
      >
        <div
          style={{
            width: homeBarW,
            height: homeBarH,
            borderRadius: 999,
            background: fg,
            opacity: appDark ? 0.85 : 0.82,
          }}
        />
      </div>
    </div>
  );
};

/**
 * Refined cinematic subtitle — understated translucent caption without a clunky button look.
 */
const SubtleSubtitle: React.FC<{frame: number; dark: number; align?: 'center' | 'rightColumn'}> = ({
  frame,
  dark,
  align = 'center',
}) => {
  const cue = SUBTITLES.find((c) => frame >= c.from && frame <= c.to);
  if (!cue) return null;
  const op = Math.min(
    interpolate(frame, [cue.from, cue.from + 5], [0, 1], 'outCubic'),
    interpolate(frame, [cue.to - 5, cue.to], [1, 0], 'outCubic')
  );
  const isRightCol = align === 'rightColumn';
  const textColor = dark > 0.5 ? 'rgba(244, 244, 245, 0.90)' : 'rgba(15, 23, 42, 0.84)';
  const bg =
    dark > 0.5
      ? 'rgba(18, 20, 26, 0.62)'
      : 'rgba(255, 255, 255, 0.72)';
  const border =
    dark > 0.5
      ? '1px solid rgba(255, 255, 255, 0.09)'
      : '1px solid rgba(15, 23, 42, 0.08)';

  return (
    <div
      style={{
        position: 'absolute',
        left: isRightCol ? 744 : 64,
        right: 64,
        bottom: isRightCol ? 38 : 22,
        display: 'flex',
        justifyContent: isRightCol ? 'flex-start' : 'center',
        opacity: op,
        pointerEvents: 'none',
      }}
    >
      <div
        style={{
          padding: isRightCol ? '10px 22px' : '10px 26px',
          borderRadius: 12,
          background: bg,
          border,
          color: textColor,
          fontSize: isRightCol ? 32 : 34,
          fontWeight: 500,
          letterSpacing: '-0.008em',
          lineHeight: 1.25,
          whiteSpace: 'nowrap',
          boxShadow: dark > 0.5 ? '0 8px 24px rgba(0, 0, 0, 0.30)' : '0 6px 20px rgba(15, 23, 42, 0.06)',
        }}
      >
        {cue.text}
      </div>
    </div>
  );
};

export const scenes = {
  bg: {
    render(frame: number, props: Props) {
      const tl = props.timeline;
      const dark = darkAmount(frame, tl);
      const c = themeColors(dark);

      const heroOp = frame < tl.heroEnd + 4 ? sectionFade(frame, 0, tl.heroEnd + 4, 0, 8) : 0;
      const mobileCloseupOp =
        frame >= tl.acpStart - 4 && frame < tl.desktopStart + 4
          ? sectionFade(frame, tl.acpStart - 4, tl.desktopStart + 4, 8, 8)
          : 0;
      const desktopOp =
        frame >= tl.desktopStart - 3 && frame < tl.selfHostStart + 4
          ? sectionFade(frame, tl.desktopStart - 3, tl.selfHostStart + 4, 8, 8)
          : 0;
      const selfHostPhoneOp =
        frame >= tl.selfHostStart - 3 && frame < tl.outroStart + 2
          ? sectionFade(frame, tl.selfHostStart - 3, tl.outroStart + 2, 8, 10)
          : 0;

      const isSwarmDark = frame >= tl.swarmStart - 2;

      return renderToStaticMarkup(
        <div
          style={{
            position: 'absolute',
            inset: 0,
            background: `linear-gradient(150deg, ${c.bgTop} 0%, ${c.bgMid} 52%, ${c.bgBottom} 100%)`,
            overflow: 'hidden',
          }}
        >
          {/* Soft architectural studio lighting — clean, zero generic dotted wallpaper */}
          <div
            style={{
              position: 'absolute',
              left: -260,
              top: -280,
              width: 1180,
              height: 1180,
              borderRadius: '50%',
              background:
                dark > 0.5
                  ? 'radial-gradient(circle, rgba(37, 99, 235, 0.16) 0%, rgba(37, 99, 235, 0) 64%)'
                  : 'radial-gradient(circle, rgba(37, 99, 235, 0.08) 0%, rgba(37, 99, 235, 0) 66%)',
            }}
          />
          <div
            style={{
              position: 'absolute',
              right: -180,
              bottom: -260,
              width: 1020,
              height: 1020,
              borderRadius: '50%',
              background:
                dark > 0.5
                  ? 'radial-gradient(circle, rgba(96, 165, 250, 0.10) 0%, rgba(96, 165, 250, 0) 66%)'
                  : 'radial-gradient(circle, rgba(14, 165, 233, 0.07) 0%, rgba(14, 165, 233, 0) 66%)',
            }}
          />

          {/* S0 Hero: Native frameless macOS window backdrop behind hero_desktop video */}
          {heroOp > 0 && (
            <MacFramelessWindowBackdrop
              x={804}
              y={162}
              width={960}
              height={570}
              radius={14}
              dark={false}
              opacity={heroOp}
            />
          )}

          {/* S1 + S2: Single continuous 520px closeup titanium device (seamless light -> dark morph) */}
          {mobileCloseupOp > 0 && (
            <SlimDeviceCloseupBackdrop
              x={132}
              y={-88}
              width={520}
              height={1130}
              dark={isSwarmDark}
              studioDark={dark}
              opacity={mobileCloseupOp}
            />
          )}

          {/* S3: Centered large native frameless macOS 3-pane workspace */}
          {desktopOp > 0 && (
            <MacFramelessWindowBackdrop
              x={248}
              y={118}
              width={1424}
              height={846}
              radius={16}
              dark={true}
              opacity={desktopOp}
            />
          )}

          {/* S4: Self-Hosted 520px closeup titanium device (top visible, bottom bleeds smoothly) */}
          {selfHostPhoneOp > 0 && (
            <SlimDeviceCloseupBackdrop
              x={132}
              y={44}
              width={520}
              height={1130}
              dark={true}
              studioDark={1}
              opacity={selfHostPhoneOp}
            />
          )}
        </div>
      );
    },
  },

  // S0 Hero: Traffic lights on the frameless macOS desktop window + iPhone 16 Pro chassis ABOVE desktop
  heroPhone: {
    render(frame: number, props: Props) {
      const tl = props.timeline;
      if (frame >= tl.heroEnd + 4) return '';
      const heroOp = sectionFade(frame, 0, tl.heroEnd + 4, 0, 8);
      if (heroOp <= 0) return '';
      return renderToStaticMarkup(
        <div style={{position: 'absolute', inset: 0}}>
          <MacFramelessWindowOverlay
            x={804}
            y={162}
            width={960}
            height={570}
            radius={14}
            dark={false}
            opacity={heroOp}
          />
          <IPhoneChassis spec={HERO_IPHONE} appDark={false} studioDark={0} opacity={heroOp} />
        </div>
      );
    },
  },

  overlay: {
    render(frame: number, props: Props) {
      const tl = props.timeline;
      const dark = darkAmount(frame, tl);
      const c = themeColors(dark);

      // ================================================================
      // S0: HERO OPENER (0 - 120) — Bright studio, frameless desktop + front-right iPhone
      // ================================================================
      if (frame < tl.heroEnd) {
        const outOp = interpolate(frame, [tl.heroEnd - 8, tl.heroEnd], [1, 0], 'outCubic');
        return renderToStaticMarkup(
          <div style={{position: 'absolute', inset: 0}}>
            <div style={{position: 'absolute', inset: 0, opacity: outOp}}>
              <IPhoneScreenOverlay spec={HERO_IPHONE} appDark={false} opacity={1} />
              <div
                style={{
                  position: 'absolute',
                  left: 88,
                  top: 252,
                  width: 660,
                  display: 'flex',
                  flexDirection: 'column',
                  gap: 26,
                }}
              >
                <div style={{display: 'flex', alignItems: 'center', gap: 10}}>
                  <span
                    style={{
                      width: 9,
                      height: 9,
                      borderRadius: '50%',
                      background: '#2563eb',
                      display: 'inline-block',
                    }}
                  />
                  <span
                    className="mono"
                    style={{
                      fontSize: 22,
                      fontWeight: 700,
                      color: '#2563eb',
                      letterSpacing: '0.12em',
                    }}
                  >
                    BUILT WITH FLUTTER
                  </span>
                </div>

                <div
                  style={{
                    fontSize: 108,
                    fontWeight: 800,
                    color: '#0c0f14',
                    letterSpacing: '-0.038em',
                    lineHeight: 0.98,
                  }}
                >
                  CC Pocket
                </div>

                <div
                  style={{
                    fontSize: 44,
                    fontWeight: 500,
                    color: '#4b5563',
                    lineHeight: 1.28,
                    letterSpacing: '-0.018em',
                  }}
                >
                  Google Antigravity
                  <br />
                  in your pocket.
                </div>
              </div>
            </div>

            <SubtleSubtitle frame={frame} dark={0} />
          </div>
        );
      }

      // ================================================================
      // S1 (120 - 450): OFFICIAL AGY ACP & S2 (450 - 885): SWARM UI
      // ================================================================
      if (frame < tl.desktopStart) {
        const isAcp = frame < tl.swarmStart;
        const blockStart = isAcp ? tl.acpStart : tl.swarmStart;
        const blockEnd = isAcp ? tl.swarmStart : tl.desktopStart;

        const local = frame - blockStart;
        const outOp = interpolate(frame, [blockEnd - 8, blockEnd], [1, 0], 'outCubic');
        const tagOp = clamp(interpolate(local, [0, 9], [0, 1], 'outCubic'), 0, 1) * outOp;
        const headOp = clamp(interpolate(local, [3, 13], [0, 1], 'outCubic'), 0, 1) * outOp;
        const metaOp = clamp(interpolate(local, [7, 17], [0, 1], 'outCubic'), 0, 1) * outOp;
        const headSlide = interpolate(local, [3, 15], [20, 0], 'outCubic');
        const metaSlide = interpolate(local, [7, 19], [16, 0], 'outCubic');

        const tag = isAcp ? 'OFFICIAL AGY ACP' : 'SWARM UI';
        const headline = isAcp ? ['Safe by', 'design.'] : ['Built for', 'Swarm.'];
        const meta = isAcp
          ? 'Unmodified CLI · Real-time approvals'
          : 'Color-coded agents · Live worker bar';

        const phoneOp = Math.min(
          interpolate(frame, [tl.acpStart - 4, tl.acpStart + 4], [0, 1], 'outCubic'),
          interpolate(frame, [tl.desktopStart - 6, tl.desktopStart], [1, 0], 'outCubic')
        );

        return renderToStaticMarkup(
          <div style={{position: 'absolute', inset: 0}}>
            <SlimDeviceCloseupRim
              x={132}
              y={-88}
              width={520}
              height={1130}
              dark={!isAcp}
              opacity={phoneOp}
            />

            <div
              style={{
                position: 'absolute',
                left: 744,
                top: 266,
                width: 1100,
                display: 'flex',
                flexDirection: 'column',
                gap: 26,
              }}
            >
              <div
                style={{
                  display: 'flex',
                  alignItems: 'center',
                  gap: 12,
                  opacity: tagOp,
                }}
              >
                <span
                  style={{
                    width: 28,
                    height: 3,
                    borderRadius: 2,
                    background: c.accent,
                    display: 'inline-block',
                  }}
                />
                <span
                  className="mono"
                  style={{
                    fontSize: 24,
                    fontWeight: 700,
                    color: c.accent,
                    letterSpacing: '0.13em',
                  }}
                >
                  {tag}
                </span>
              </div>

              <div
                style={{
                  fontSize: 116,
                  fontWeight: 800,
                  color: c.text,
                  lineHeight: 1.02,
                  letterSpacing: '-0.036em',
                  opacity: headOp,
                  transform: `translateY(${headSlide.toFixed(1)}px)`,
                }}
              >
                {headline[0]}
                <br />
                {headline[1]}
              </div>

              <div
                style={{
                  fontSize: 36,
                  fontWeight: 500,
                  color: c.sub,
                  letterSpacing: '-0.012em',
                  marginTop: 4,
                  opacity: metaOp,
                  transform: `translateY(${metaSlide.toFixed(1)}px)`,
                }}
              >
                {meta}
              </div>
            </div>

            <SubtleSubtitle frame={frame} dark={dark} align="rightColumn" />
          </div>
        );
      }

      // ================================================================
      // S3: DESKTOP WORKSPACE (885 - 1380) — Native frameless macOS 3-pane window
      // ================================================================
      if (frame < tl.selfHostStart) {
        const op = sectionFade(frame, tl.desktopStart, tl.selfHostStart, 8, 8);
        const title = frame < 1140 ? 'Mobile to Desktop.' : 'Swarm + Live Git Diff.';

        return renderToStaticMarkup(
          <div style={{position: 'absolute', inset: 0}}>
            <MacFramelessWindowOverlay
              x={248}
              y={118}
              width={1424}
              height={846}
              radius={16}
              dark={true}
              opacity={op}
            />

            <div
              style={{
                position: 'absolute',
                left: 248,
                right: 248,
                top: 32,
                display: 'flex',
                alignItems: 'baseline',
                justifyContent: 'space-between',
                opacity: op,
              }}
            >
              <div style={{display: 'flex', alignItems: 'baseline', gap: 20}}>
                <span
                  className="mono"
                  style={{fontSize: 22, fontWeight: 700, color: '#60a5fa', letterSpacing: '0.12em'}}
                >
                  DESKTOP
                </span>
                <span style={{fontSize: 50, fontWeight: 700, color: '#f8fafc', letterSpacing: '-0.028em'}}>
                  {title}
                </span>
              </div>
              <span className="mono" style={{fontSize: 22, fontWeight: 500, color: '#71717a'}}>
                One Flutter codebase
              </span>
            </div>

            <SubtleSubtitle frame={frame} dark={1} />
          </div>
        );
      }

      // ================================================================
      // S4: SELF-HOSTED (1380 - 1626) — 520px closeup + refined glass architecture flow
      // ================================================================
      if (frame < tl.outroStart) {
        const local = frame - tl.selfHostStart;
        const outOp = interpolate(frame, [tl.outroStart - 10, tl.outroStart], [1, 0], 'outCubic');
        const op = sectionFade(frame, tl.selfHostStart, tl.outroStart, 8, 10);
        const headOp = clamp(interpolate(local, [2, 12], [0, 1], 'outCubic'), 0, 1) * outOp;
        const flowOp = clamp(interpolate(local, [8, 18], [0, 1], 'outCubic'), 0, 1) * outOp;
        const headSlide = interpolate(local, [2, 14], [18, 0], 'outCubic');
        const flowSlide = interpolate(local, [8, 20], [16, 0], 'outCubic');

        const nodeStyle: React.CSSProperties = {
          flex: 1,
          padding: '22px 20px',
          borderRadius: 16,
          background: 'linear-gradient(180deg, rgba(255, 255, 255, 0.055) 0%, rgba(255, 255, 255, 0.02) 100%)',
          border: '1px solid rgba(255, 255, 255, 0.10)',
          boxShadow: 'inset 0 1px 0 rgba(255, 255, 255, 0.08)',
          display: 'flex',
          flexDirection: 'column',
          gap: 6,
          alignItems: 'center',
          textAlign: 'center',
        };

        return renderToStaticMarkup(
          <div style={{position: 'absolute', inset: 0}}>
            <SlimDeviceCloseupRim
              x={132}
              y={44}
              width={520}
              height={1130}
              dark={true}
              opacity={op}
            />

            <div
              style={{
                position: 'absolute',
                left: 744,
                top: 176,
                width: 1100,
                display: 'flex',
                flexDirection: 'column',
                gap: 24,
              }}
            >
              <div style={{display: 'flex', alignItems: 'center', gap: 12, opacity: op}}>
                <span
                  style={{
                    width: 28,
                    height: 3,
                    borderRadius: 2,
                    background: '#60a5fa',
                    display: 'inline-block',
                  }}
                />
                <span
                  className="mono"
                  style={{
                    fontSize: 24,
                    fontWeight: 700,
                    color: '#60a5fa',
                    letterSpacing: '0.13em',
                  }}
                >
                  SELF-HOSTED
                </span>
              </div>

              <div
                style={{
                  fontSize: 108,
                  fontWeight: 800,
                  color: '#f8fafc',
                  lineHeight: 1.02,
                  letterSpacing: '-0.036em',
                  opacity: headOp,
                  transform: `translateY(${headSlide.toFixed(1)}px)`,
                }}
              >
                Your machine.
                <br />
                Your code.
              </div>

              <div
                style={{
                  fontSize: 35,
                  fontWeight: 500,
                  color: '#a1a1aa',
                  letterSpacing: '-0.012em',
                  opacity: headOp,
                }}
              >
                Local Bridge · Tailscale &amp; QR · MIT
              </div>

              {/* Refined glass 3-node self-hosted data path */}
              <div
                style={{
                  marginTop: 18,
                  display: 'flex',
                  alignItems: 'center',
                  gap: 14,
                  width: 1048,
                  opacity: flowOp,
                  transform: `translateY(${flowSlide.toFixed(1)}px)`,
                }}
              >
                <div style={nodeStyle}>
                  <div style={{fontSize: 25, fontWeight: 700, color: '#f4f4f5'}}>Phone / Desktop</div>
                  <div className="mono" style={{fontSize: 18, fontWeight: 500, color: '#71717a'}}>
                    Flutter App
                  </div>
                </div>

                <div style={{width: 28, height: 2, background: 'rgba(96, 165, 250, 0.55)', borderRadius: 2}} />

                <div
                  style={{
                    ...nodeStyle,
                    background: 'linear-gradient(180deg, rgba(37, 99, 235, 0.24) 0%, rgba(37, 99, 235, 0.10) 100%)',
                    border: '1px solid rgba(96, 165, 250, 0.45)',
                    boxShadow: 'inset 0 1px 0 rgba(147, 197, 253, 0.25), 0 12px 32px rgba(37, 99, 235, 0.16)',
                  }}
                >
                  <div style={{fontSize: 25, fontWeight: 700, color: '#ffffff'}}>Local Bridge</div>
                  <div className="mono" style={{fontSize: 18, fontWeight: 600, color: '#93c5fd'}}>
                    Your Hardware
                  </div>
                </div>

                <div style={{width: 28, height: 2, background: 'rgba(96, 165, 250, 0.55)', borderRadius: 2}} />

                <div style={nodeStyle}>
                  <div className="mono" style={{fontSize: 25, fontWeight: 700, color: '#f4f4f5'}}>
                    agy acp
                  </div>
                  <div className="mono" style={{fontSize: 18, fontWeight: 500, color: '#71717a'}}>
                    Official CLI
                  </div>
                </div>
              </div>
            </div>

            <SubtleSubtitle frame={frame} dark={1} align="rightColumn" />
          </div>
        );
      }

      // ================================================================
      // S5: OUTRO CTA (1626 - 1800) — Stacked high-legibility Website + GitHub cards
      // ================================================================
      const local = frame - tl.outroStart;
      const inOp = interpolate(local, [0, 14], [0, 1], 'outCubic');
      const endFade = interpolate(frame, [tl.durationInFrames - 18, tl.durationInFrames - 1], [1, 0.14], 'outCubic');
      const scale = interpolate(local, [0, 16], [0.96, 1], 'outCubic');

      return renderToStaticMarkup(
        <div style={{position: 'absolute', inset: 0}}>
          <div
            style={{
              position: 'absolute',
              inset: 0,
              display: 'flex',
              flexDirection: 'column',
              alignItems: 'center',
              justifyContent: 'center',
              textAlign: 'center',
              paddingBottom: 64,
              opacity: inOp * endFade,
              transform: `scale(${scale.toFixed(4)})`,
            }}
          >
            <div
              style={{
                fontSize: 124,
                fontWeight: 800,
                color: '#f8fafc',
                letterSpacing: '-0.038em',
                lineHeight: 1.0,
              }}
            >
              CC Pocket
            </div>

            <div style={{display: 'flex', flexDirection: 'column', gap: 18, marginTop: 44, width: 1060}}>
              <div
                style={{
                  padding: '24px 44px',
                  borderRadius: 18,
                  background: 'linear-gradient(180deg, rgba(37, 99, 235, 0.24) 0%, rgba(37, 99, 235, 0.12) 100%)',
                  border: '1.5px solid rgba(96, 165, 250, 0.52)',
                  boxShadow: 'inset 0 1px 0 rgba(147, 197, 253, 0.24), 0 18px 52px rgba(37, 99, 235, 0.20)',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'space-between',
                }}
              >
                <span className="mono" style={{fontSize: 22, fontWeight: 700, color: '#93c5fd', letterSpacing: '0.10em'}}>
                  WEBSITE
                </span>
                <span className="mono" style={{fontSize: 44, fontWeight: 700, color: '#ffffff'}}>
                  {props.siteUrl ?? 'ccpocket.k9i.app'}
                </span>
              </div>

              <div
                style={{
                  padding: '24px 44px',
                  borderRadius: 18,
                  background: 'linear-gradient(180deg, rgba(255, 255, 255, 0.055) 0%, rgba(255, 255, 255, 0.025) 100%)',
                  border: '1.5px solid rgba(255, 255, 255, 0.12)',
                  boxShadow: 'inset 0 1px 0 rgba(255, 255, 255, 0.08)',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'space-between',
                }}
              >
                <span className="mono" style={{fontSize: 22, fontWeight: 700, color: '#71717a', letterSpacing: '0.10em'}}>
                  GITHUB
                </span>
                <span className="mono" style={{fontSize: 44, fontWeight: 700, color: '#f4f4f5'}}>
                  {props.githubRepo ?? 'github.com/K9i-0/ccpocket'}
                </span>
              </div>
            </div>

            <div
              className="mono"
              style={{
                marginTop: 32,
                fontSize: 28,
                fontWeight: 500,
                color: '#71717a',
              }}
            >
              iOS · Android · macOS · Linux · Windows · <span style={{color: '#60a5fa', fontWeight: 700}}>MIT</span>
            </div>
          </div>

          <SubtleSubtitle frame={frame} dark={1} />
        </div>
      );
    },
  },
};
