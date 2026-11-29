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

// Bright studio for Hero (S0) and official agy acp (S1), smoothly shifting to dark for Swarm, Desktop, Self-Hosted, Outro
function darkAmount(f: number, tl: Timeline): number {
  if (f < tl.swarmStart - 8) return 0;
  return interpolate(f, [tl.swarmStart - 8, tl.swarmStart + 10], [0, 1], 'outCubic');
}

function sectionFade(f: number, start: number, end: number, fadeIn = 8, fadeOut = 8): number {
  const i = fadeIn > 0 ? interpolate(f, [start, start + fadeIn], [0, 1], 'outCubic') : 1;
  const o = fadeOut > 0 ? interpolate(f, [end - fadeOut, end], [1, 0], 'outCubic') : 1;
  return clamp(Math.min(i, o), 0, 1);
}

function themeColors(dark: number) {
  return {
    bgTop: mixHex('#f5f8fc', '#090d16', dark),
    bgBottom: mixHex('#e9f0fa', '#0f172a', dark),
    text: mixHex('#0f172a', '#f8fafc', dark),
    sub: mixHex('#475569', '#cbd5e1', dark),
    muted: mixHex('#64748b', '#94a3b8', dark),
    accent: mixHex('#2563eb', '#60a5fa', dark),
    gridDot: dark > 0.5 ? 'rgba(148, 163, 184, 0.10)' : 'rgba(15, 23, 42, 0.06)',
    winBar: mixHex('#eff2f6', '#161b22', dark),
    winBorder: dark > 0.5 ? 'rgba(148, 163, 184, 0.22)' : 'rgba(15, 23, 42, 0.14)',
    winTitle: mixHex('#475569', '#94a3b8', dark),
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

// Large borderless-style closeup card shadow + subtle edge behind S1 / S2 / S4 mobile videos
const MobileCloseupBackdrop: React.FC<{
  x: number;
  y: number;
  width: number;
  height: number;
  radius?: number;
  dark: boolean;
  opacity?: number;
}> = ({x, y, width, height, radius = 28, dark, opacity = 1}) => (
  <div
    style={{
      position: 'absolute',
      left: x - 2,
      top: y - 2,
      width: width + 4,
      height: height + 4,
      borderRadius: radius + 2,
      background: dark ? '#0a0a0a' : '#f7f7f8',
      border: dark ? '2px solid rgba(148, 163, 184, 0.24)' : '2px solid rgba(15, 23, 42, 0.14)',
      boxShadow: dark
        ? '0 36px 96px rgba(0, 0, 0, 0.72), 0 12px 32px rgba(0, 0, 0, 0.48)'
        : '0 34px 86px rgba(15, 23, 42, 0.24), 0 10px 26px rgba(15, 23, 42, 0.12)',
      opacity,
    }}
  />
);

// Subtle top glass edge over S1 / S2 / S4 mobile videos so edges stay crisp without heavy hardware bezel
const MobileCloseupRim: React.FC<{
  x: number;
  y: number;
  width: number;
  height: number;
  radius?: number;
  dark: boolean;
  opacity?: number;
}> = ({x, y, width, height, radius = 28, dark, opacity = 1}) => (
  <div
    style={{
      position: 'absolute',
      left: x,
      top: y,
      width,
      height,
      borderRadius: radius,
      boxShadow: dark
        ? 'inset 0 0 0 1.5px rgba(255, 255, 255, 0.12)'
        : 'inset 0 0 0 1.5px rgba(15, 23, 42, 0.10)',
      opacity,
      pointerEvents: 'none',
    }}
  />
);

const MacWindowChrome: React.FC<{
  x: number;
  y: number;
  width: number;
  height: number;
  barHeight: number;
  title: string;
  dark: number;
  opacity?: number;
}> = ({x, y, width, height, barHeight, title, dark, opacity = 1}) => {
  const c = themeColors(dark);
  return (
    <div
      style={{
        position: 'absolute',
        left: x - 2,
        top: y - 2,
        width: width + 4,
        height: height + 4,
        borderRadius: 14,
        background: c.winBar,
        border: `1.5px solid ${c.winBorder}`,
        boxShadow:
          dark > 0.5
            ? '0 28px 70px rgba(0, 0, 0, 0.58), 0 4px 16px rgba(0, 0, 0, 0.36)'
            : '0 24px 64px rgba(15, 23, 42, 0.14), 0 4px 14px rgba(15, 23, 42, 0.06)',
        opacity,
        overflow: 'hidden',
      }}
    >
      <div
        style={{
          height: barHeight,
          padding: '0 16px',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          borderBottom: `1px solid ${c.winBorder}`,
        }}
      >
        <div style={{display: 'flex', gap: 8, alignItems: 'center'}}>
          <span style={{width: 11, height: 11, borderRadius: '50%', background: '#ff5f57', display: 'inline-block'}} />
          <span style={{width: 11, height: 11, borderRadius: '50%', background: '#febc2e', display: 'inline-block'}} />
          <span style={{width: 11, height: 11, borderRadius: '50%', background: '#28c840', display: 'inline-block'}} />
        </div>
        <div className="mono" style={{fontSize: 13.5, fontWeight: 500, color: c.winTitle}}>
          {title}
        </div>
        <div style={{width: 48}} />
      </div>
    </div>
  );
};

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
  // Match CC Pocket AppTheme surface colors (#F7F7F8 light / #0A0A0A dark)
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

const SubtleSubtitle: React.FC<{frame: number; dark: number; align?: 'center' | 'rightColumn'}> = ({
  frame,
  dark,
  align = 'center',
}) => {
  const cue = SUBTITLES.find((c) => frame >= c.from && frame <= c.to);
  if (!cue) return null;
  const op = Math.min(
    interpolate(frame, [cue.from, cue.from + 4], [0, 1], 'outCubic'),
    interpolate(frame, [cue.to - 4, cue.to], [1, 0], 'outCubic')
  );
  const isRightCol = align === 'rightColumn';
  return (
    <div
      style={{
        position: 'absolute',
        left: isRightCol ? 752 : 64,
        right: isRightCol ? 64 : 64,
        bottom: isRightCol ? 32 : 20,
        display: 'flex',
        justifyContent: isRightCol ? 'flex-start' : 'center',
        opacity: op,
        pointerEvents: 'none',
      }}
    >
      <div
        style={{
          padding: isRightCol ? '11px 26px' : '11px 30px',
          borderRadius: 999,
          background: dark > 0.5 ? 'rgba(15, 23, 42, 0.86)' : 'rgba(15, 23, 42, 0.82)',
          border: dark > 0.5 ? '1.5px solid rgba(148, 163, 184, 0.28)' : '1.5px solid rgba(255, 255, 255, 0.14)',
          color: 'rgba(248, 250, 252, 0.96)',
          fontSize: isRightCol ? 34 : 38,
          fontWeight: 600,
          letterSpacing: '-0.005em',
          lineHeight: 1.25,
          whiteSpace: 'nowrap',
          boxShadow: '0 8px 26px rgba(0, 0, 0, 0.22)',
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
      const acpPhoneOp =
        frame >= tl.acpStart - 4 && frame < tl.swarmStart + 4
          ? sectionFade(frame, tl.acpStart - 4, tl.swarmStart + 4, 8, 8)
          : 0;
      const swarmPhoneOp =
        frame >= tl.swarmStart - 4 && frame < tl.desktopStart + 4
          ? sectionFade(frame, tl.swarmStart - 4, tl.desktopStart + 4, 8, 8)
          : 0;
      const desktopOp =
        frame >= tl.desktopStart - 3 && frame < tl.selfHostStart + 4
          ? sectionFade(frame, tl.desktopStart - 3, tl.selfHostStart + 4, 8, 8)
          : 0;
      const selfHostPhoneOp =
        frame >= tl.selfHostStart - 3 && frame < tl.outroStart + 2
          ? sectionFade(frame, tl.selfHostStart - 3, tl.outroStart + 2, 8, 10)
          : 0;

      return renderToStaticMarkup(
        <div
          style={{
            position: 'absolute',
            inset: 0,
            background: `linear-gradient(145deg, ${c.bgTop} 0%, ${c.bgBottom} 100%)`,
            overflow: 'hidden',
          }}
        >
          {/* Subtle studio dot grid */}
          <div
            style={{
              position: 'absolute',
              inset: 0,
              backgroundImage: `radial-gradient(${c.gridDot} 1.5px, transparent 1.5px)`,
              backgroundSize: '32px 32px',
            }}
          />
          {/* Antigravity blue ambient glow */}
          <div
            style={{
              position: 'absolute',
              left: -180,
              top: -220,
              width: 980,
              height: 980,
              borderRadius: '50%',
              background:
                dark > 0.5
                  ? 'radial-gradient(circle, rgba(37,99,235,0.24) 0%, rgba(37,99,235,0) 68%)'
                  : 'radial-gradient(circle, rgba(37,99,235,0.13) 0%, rgba(37,99,235,0) 68%)',
            }}
          />
          {/* Secondary cool indigo/cyan glow */}
          <div
            style={{
              position: 'absolute',
              right: -120,
              bottom: -240,
              width: 860,
              height: 860,
              borderRadius: '50%',
              background:
                dark > 0.5
                  ? 'radial-gradient(circle, rgba(14,165,233,0.16) 0%, rgba(14,165,233,0) 68%)'
                  : 'radial-gradient(circle, rgba(14,165,233,0.10) 0%, rgba(14,165,233,0) 68%)',
            }}
          />

          {/* S0 Hero desktop window frame behind hero_desktop video (left Session List + Swarm unobstructed) */}
          {heroOp > 0 && (
            <MacWindowChrome
              x={816}
              y={136}
              width={940}
              height={592}
              barHeight={34}
              title="CC Pocket — Antigravity Workspace"
              dark={0}
              opacity={heroOp}
            />
          )}

          {/* S1 Large closeup mobile UI backdrop (Light agy acp) */}
          {acpPhoneOp > 0 && (
            <MobileCloseupBackdrop x={108} y={-176} width={580} height={1262} dark={false} opacity={acpPhoneOp} />
          )}

          {/* S2 Large closeup mobile UI backdrop (Dark Swarm UI) */}
          {swarmPhoneOp > 0 && (
            <MobileCloseupBackdrop x={108} y={-182} width={580} height={1262} dark={true} opacity={swarmPhoneOp} />
          )}

          {/* S3 Centered large Desktop 3-pane workspace window */}
          {desktopOp > 0 && (
            <MacWindowChrome
              x={272}
              y={104}
              width={1376}
              height={852}
              barHeight={34}
              title="CC Pocket — Antigravity Swarm · macOS / Linux / Windows"
              dark={1}
              opacity={desktopOp}
            />
          )}

          {/* S4 Self-Hosted large closeup mobile UI backdrop (Dark Home) */}
          {selfHostPhoneOp > 0 && (
            <MobileCloseupBackdrop x={108} y={24} width={580} height={1262} dark={true} opacity={selfHostPhoneOp} />
          )}
        </div>
      );
    },
  },

  // S0 Hero iPhone chassis layered ABOVE the hero_desktop video
  heroPhone: {
    render(frame: number, props: Props) {
      const tl = props.timeline;
      if (frame >= tl.heroEnd + 4) return '';
      const heroOp = sectionFade(frame, 0, tl.heroEnd + 4, 0, 8);
      if (heroOp <= 0) return '';
      return renderToStaticMarkup(
        <div style={{position: 'absolute', inset: 0}}>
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
      // S0: HERO OPENER (0 - 120) — Bright studio, mobile-legible headline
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
                  left: 84,
                  top: 248,
                  width: 690,
                  display: 'flex',
                  flexDirection: 'column',
                  gap: 28,
                }}
              >
                <div>
                  <span
                    className="mono"
                    style={{
                      padding: '10px 22px',
                      borderRadius: 999,
                      background: '#2563eb',
                      color: '#ffffff',
                      fontSize: 24,
                      fontWeight: 700,
                      letterSpacing: '0.07em',
                    }}
                  >
                    BUILT WITH FLUTTER
                  </span>
                </div>

                <div
                  style={{
                    fontSize: 108,
                    fontWeight: 800,
                    color: '#0f172a',
                    letterSpacing: '-0.035em',
                    lineHeight: 1.0,
                  }}
                >
                  CC Pocket
                </div>

                <div
                  style={{
                    fontSize: 48,
                    fontWeight: 600,
                    color: '#475569',
                    lineHeight: 1.24,
                    letterSpacing: '-0.015em',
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
        const textOp = sectionFade(frame, blockStart, blockEnd, 8, 8);
        const slide = interpolate(local, [0, 12], [18, 0], 'outCubic');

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
            <MobileCloseupRim
              x={108}
              y={isAcp ? -176 : -182}
              width={580}
              height={1262}
              dark={!isAcp}
              opacity={phoneOp}
            />

            <div
              style={{
                position: 'absolute',
                left: 752,
                top: 268,
                width: 1100,
                opacity: textOp,
                transform: `translateY(${slide.toFixed(1)}px)`,
                display: 'flex',
                flexDirection: 'column',
                gap: 26,
              }}
            >
              <div
                className="mono"
                style={{
                  fontSize: 28,
                  fontWeight: 700,
                  color: c.accent,
                  letterSpacing: '0.12em',
                }}
              >
                {tag}
              </div>

              <div
                style={{
                  fontSize: 114,
                  fontWeight: 800,
                  color: c.text,
                  lineHeight: 1.03,
                  letterSpacing: '-0.032em',
                }}
              >
                {headline[0]}
                <br />
                {headline[1]}
              </div>

              <div
                style={{
                  fontSize: 38,
                  fontWeight: 500,
                  color: c.sub,
                  letterSpacing: '-0.01em',
                  marginTop: 6,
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
      // S3: DESKTOP WORKSPACE (885 - 1380) — Centered 3-pane window + bold header
      // ================================================================
      if (frame < tl.selfHostStart) {
        const op = sectionFade(frame, tl.desktopStart, tl.selfHostStart, 8, 8);
        const title = frame < 1140 ? 'Mobile to Desktop.' : 'Swarm + Live Git Diff.';

        return renderToStaticMarkup(
          <div style={{position: 'absolute', inset: 0}}>
            <div
              style={{
                position: 'absolute',
                left: 272,
                right: 272,
                top: 26,
                display: 'flex',
                alignItems: 'baseline',
                justifyContent: 'space-between',
                opacity: op,
              }}
            >
              <div style={{display: 'flex', alignItems: 'baseline', gap: 22}}>
                <span
                  className="mono"
                  style={{fontSize: 24, fontWeight: 700, color: '#60a5fa', letterSpacing: '0.10em'}}
                >
                  DESKTOP
                </span>
                <span style={{fontSize: 52, fontWeight: 700, color: '#f8fafc', letterSpacing: '-0.025em'}}>
                  {title}
                </span>
              </div>
              <span className="mono" style={{fontSize: 24, fontWeight: 600, color: '#94a3b8'}}>
                One Flutter codebase
              </span>
            </div>

            <SubtleSubtitle frame={frame} dark={1} />
          </div>
        );
      }

      // ================================================================
      // S4: SELF-HOSTED (1380 - 1626) — iPhone + clean local architecture card
      // ================================================================
      if (frame < tl.outroStart) {
        const local = frame - tl.selfHostStart;
        const op = sectionFade(frame, tl.selfHostStart, tl.outroStart, 8, 10);
        const slide = interpolate(local, [0, 12], [18, 0], 'outCubic');

        const nodeStyle: React.CSSProperties = {
          flex: 1,
          padding: '22px 20px',
          borderRadius: 18,
          background: 'rgba(30, 41, 59, 0.82)',
          border: '1.5px solid rgba(148, 163, 184, 0.26)',
          display: 'flex',
          flexDirection: 'column',
          gap: 6,
          alignItems: 'center',
          textAlign: 'center',
        };

        return renderToStaticMarkup(
          <div style={{position: 'absolute', inset: 0}}>
            <MobileCloseupRim x={108} y={24} width={580} height={1262} dark={true} opacity={op} />

            <div
              style={{
                position: 'absolute',
                left: 752,
                top: 170,
                width: 1100,
                opacity: op,
                transform: `translateY(${slide.toFixed(1)}px)`,
                display: 'flex',
                flexDirection: 'column',
                gap: 24,
              }}
            >
              <div
                className="mono"
                style={{
                  fontSize: 28,
                  fontWeight: 700,
                  color: '#60a5fa',
                  letterSpacing: '0.12em',
                }}
              >
                SELF-HOSTED
              </div>

              <div
                style={{
                  fontSize: 106,
                  fontWeight: 800,
                  color: '#f8fafc',
                  lineHeight: 1.03,
                  letterSpacing: '-0.032em',
                }}
              >
                Your machine.
                <br />
                Your code.
              </div>

              <div
                style={{
                  fontSize: 36,
                  fontWeight: 500,
                  color: '#cbd5e1',
                  letterSpacing: '-0.01em',
                }}
              >
                Local Bridge · Tailscale &amp; QR · MIT
              </div>

              {/* Clean 3-node self-hosted data path */}
              <div
                style={{
                  marginTop: 18,
                  display: 'flex',
                  alignItems: 'center',
                  gap: 16,
                  width: 1060,
                }}
              >
                <div style={nodeStyle}>
                  <div style={{fontSize: 26, fontWeight: 700, color: '#f8fafc'}}>Phone / Desktop</div>
                  <div className="mono" style={{fontSize: 19, fontWeight: 600, color: '#94a3b8'}}>
                    Flutter App
                  </div>
                </div>

                <div className="mono" style={{fontSize: 30, fontWeight: 700, color: '#60a5fa'}}>
                  ⇄
                </div>

                <div
                  style={{
                    ...nodeStyle,
                    background: 'rgba(37, 99, 235, 0.20)',
                    border: '1.5px solid rgba(96, 165, 250, 0.58)',
                  }}
                >
                  <div style={{fontSize: 26, fontWeight: 700, color: '#f8fafc'}}>Local Bridge</div>
                  <div className="mono" style={{fontSize: 19, fontWeight: 600, color: '#93c5fd'}}>
                    Your Hardware
                  </div>
                </div>

                <div className="mono" style={{fontSize: 30, fontWeight: 700, color: '#60a5fa'}}>
                  ⇄
                </div>

                <div style={nodeStyle}>
                  <div className="mono" style={{fontSize: 26, fontWeight: 700, color: '#f8fafc'}}>
                    agy acp
                  </div>
                  <div className="mono" style={{fontSize: 19, fontWeight: 600, color: '#94a3b8'}}>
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
              paddingBottom: 68,
              opacity: inOp * endFade,
              transform: `scale(${scale.toFixed(4)})`,
            }}
          >
            <div
              style={{
                fontSize: 124,
                fontWeight: 800,
                color: '#f8fafc',
                letterSpacing: '-0.035em',
                lineHeight: 1.02,
              }}
            >
              CC Pocket
            </div>

            <div style={{display: 'flex', flexDirection: 'column', gap: 20, marginTop: 44, width: 1080}}>
              <div
                style={{
                  padding: '24px 44px',
                  borderRadius: 20,
                  background: 'rgba(37, 99, 235, 0.24)',
                  border: '2px solid rgba(96, 165, 250, 0.64)',
                  boxShadow: '0 18px 52px rgba(37, 99, 235, 0.26)',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'space-between',
                }}
              >
                <span className="mono" style={{fontSize: 24, fontWeight: 700, color: '#93c5fd', letterSpacing: '0.08em'}}>
                  WEBSITE
                </span>
                <span className="mono" style={{fontSize: 44, fontWeight: 700, color: '#f8fafc'}}>
                  {props.siteUrl ?? 'ccpocket.k9i.app'}
                </span>
              </div>

              <div
                style={{
                  padding: '24px 44px',
                  borderRadius: 20,
                  background: 'rgba(30, 41, 59, 0.84)',
                  border: '2px solid rgba(148, 163, 184, 0.30)',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'space-between',
                }}
              >
                <span className="mono" style={{fontSize: 24, fontWeight: 700, color: '#94a3b8', letterSpacing: '0.08em'}}>
                  GITHUB
                </span>
                <span className="mono" style={{fontSize: 44, fontWeight: 700, color: '#f8fafc'}}>
                  {props.githubRepo ?? 'github.com/K9i-0/ccpocket'}
                </span>
              </div>
            </div>

            <div
              className="mono"
              style={{
                marginTop: 32,
                fontSize: 30,
                fontWeight: 500,
                color: '#94a3b8',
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
