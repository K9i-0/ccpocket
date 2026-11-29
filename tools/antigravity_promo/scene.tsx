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
  heroEnd: number;
  acpStart: number;
  swarmStart: number;
  desktopStart: number;
  selfHostStart: number;
  outroStart: number;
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

function sectionFade(f: number, start: number, end: number, fadeIn = 8, fadeOut = 8): number {
  const i = fadeIn > 0 ? interpolate(f, [start, start + fadeIn], [0, 1], 'outCubic') : 1;
  const o = fadeOut > 0 ? interpolate(f, [end - fadeOut, end], [1, 0], 'outCubic') : 1;
  return clamp(Math.min(i, o), 0, 1);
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
  screenH: 696,
  statusH: 34,
  homeH: 22,
  bezel: 11,
  screenRadius: 34,
};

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
      border: dark ? '1.5px solid rgba(255, 255, 255, 0.16)' : '1.5px solid rgba(15, 23, 42, 0.14)',
      boxShadow: dark
        ? '0 40px 110px rgba(0, 0, 0, 0.85)'
        : '0 30px 80px rgba(124, 45, 18, 0.16), 0 8px 22px rgba(15, 23, 42, 0.08)',
      opacity,
    }}
  />
);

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
          ? 'inset 0 1px 0 rgba(255, 255, 255, 0.14), inset 0 0 0 1px rgba(255, 255, 255, 0.08)'
          : 'inset 0 1px 0 rgba(255, 255, 255, 0.85), inset 0 0 0 1px rgba(15, 23, 42, 0.08)',
        opacity,
        pointerEvents: 'none',
      }}
    >
      <div style={{position: 'absolute', left: padLeft, top: padTop, display: 'flex', alignItems: 'center', gap}}>
        <span style={{width: dot, height: dot, borderRadius: '50%', background: '#ff5f57', display: 'inline-block'}} />
        <span style={{width: dot, height: dot, borderRadius: '50%', background: '#febc2e', display: 'inline-block'}} />
        <span style={{width: dot, height: dot, borderRadius: '50%', background: '#28c840', display: 'inline-block'}} />
      </div>
    </div>
  );
};

const SlimDeviceCloseupBackdrop: React.FC<{
  x: number;
  y: number;
  width: number;
  height: number;
  bezel?: number;
  radius?: number;
  dark: boolean;
  opacity?: number;
}> = ({x, y, width, height, bezel = 11, radius = 38, dark, opacity = 1}) => {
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
        background: 'linear-gradient(155deg, #3f4552 0%, #181a20 30%, #0d0e12 72%, #2c313b 100%)',
        padding: 2,
        boxShadow: dark
          ? '0 40px 100px rgba(0, 0, 0, 0.85), 0 0 0 1px rgba(255,255,255,0.08)'
          : '0 32px 84px rgba(15, 23, 42, 0.22)',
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
    <div
      style={{
        position: 'absolute',
        inset: 2.5,
        borderRadius: radius + bezel - 3.5,
        border: `${bezel - 2.5}px solid #08090c`,
      }}
    />
    <div
      style={{
        position: 'absolute',
        left: bezel,
        top: bezel,
        width,
        height,
        borderRadius: radius,
        boxShadow: dark ? 'inset 0 0 0 1px rgba(255, 255, 255, 0.12)' : 'inset 0 0 0 1px rgba(15, 23, 42, 0.08)',
      }}
    />
  </div>
);

const IPhoneChassis: React.FC<{spec: IPhoneSpec; appDark: boolean; opacity?: number}> = ({
  spec,
  appDark,
  opacity = 1,
}) => {
  const {screenX, screenY, screenW, screenH, statusH, homeH, bezel, screenRadius} = spec;
  const outerW = screenW + bezel * 2;
  const outerH = screenH + bezel * 2;
  const outerR = screenRadius + bezel - 1;
  const scale = screenW / 386;
  const bg = appDark ? '#0a0a0a' : '#f7f7f8';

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
        boxShadow: '0 36px 86px rgba(124, 45, 18, 0.24), 0 10px 24px rgba(15, 23, 42, 0.16)',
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
            background: bg,
            overflow: 'hidden',
          }}
        >
          <div style={{width: '100%', height: statusH + 2, background: bg}} />
          <div style={{position: 'absolute', left: 0, right: 0, bottom: 0, height: homeH + 2, background: bg}} />
        </div>
      </div>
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
    </div>
  );
};

const IPhoneScreenOverlay: React.FC<{spec: IPhoneSpec; appDark: boolean; opacity?: number}> = ({
  spec,
  appDark,
  opacity = 1,
}) => {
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
          height: statusH,
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          padding: `0 ${Math.round(24 * s)}px`,
        }}
      >
        <div style={{width: Math.round(64 * s), fontSize: Number((14.5 * s).toFixed(1)), fontWeight: 700, color: fg}}>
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
          <svg width={Math.round(25 * s)} height={Math.round(12 * s)} viewBox="0 0 25 12" fill="none">
            <rect x="0.75" y="0.75" width="20.5" height="10.5" rx="3" stroke={fg} strokeOpacity="0.45" strokeWidth="1.2" />
            <rect x="2.4" y="2.4" width="17.2" height="7.2" rx="1.6" fill={fg} />
          </svg>
        </div>
      </div>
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
        <div style={{width: homeBarW, height: homeBarH, borderRadius: 999, background: fg, opacity: 0.82}} />
      </div>
    </div>
  );
};

const SubtleSubtitle: React.FC<{frame: number; dark: boolean; align?: 'center' | 'rightColumn'}> = ({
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
  return (
    <div
      style={{
        position: 'absolute',
        left: isRightCol ? 684 : 64,
        right: 64,
        bottom: isRightCol ? 32 : 20,
        display: 'flex',
        justifyContent: isRightCol ? 'flex-start' : 'center',
        opacity: op,
        pointerEvents: 'none',
      }}
    >
      <div
        style={{
          padding: '10px 24px',
          borderRadius: 12,
          background: dark ? 'rgba(9, 9, 11, 0.82)' : 'rgba(15, 23, 42, 0.88)',
          border: '1px solid rgba(255, 255, 255, 0.12)',
          color: '#f8fafc',
          fontSize: isRightCol ? 31 : 34,
          fontWeight: 600,
          letterSpacing: '-0.008em',
          lineHeight: 1.25,
          whiteSpace: 'nowrap',
          boxShadow: '0 10px 28px rgba(0, 0, 0, 0.28)',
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

      const heroOp = frame < tl.heroEnd + 4 ? sectionFade(frame, 0, tl.heroEnd + 4, 0, 8) : 0;
      const acpOp =
        frame >= tl.acpStart - 4 && frame < tl.swarmStart + 4
          ? sectionFade(frame, tl.acpStart - 4, tl.swarmStart + 4, 8, 8)
          : 0;
      const swarmOp =
        frame >= tl.swarmStart - 4 && frame < tl.desktopStart + 4
          ? sectionFade(frame, tl.swarmStart - 4, tl.desktopStart + 4, 8, 8)
          : 0;
      const desktopOp =
        frame >= tl.desktopStart - 3 && frame < tl.selfHostStart + 4
          ? sectionFade(frame, tl.desktopStart - 3, tl.selfHostStart + 4, 8, 8)
          : 0;
      const selfHostOp =
        frame >= tl.selfHostStart - 3 && frame < tl.outroStart + 2
          ? sectionFade(frame, tl.selfHostStart - 3, tl.outroStart + 2, 8, 10)
          : 0;
      const outroOp = frame >= tl.outroStart - 6 ? interpolate(frame, [tl.outroStart - 6, tl.outroStart + 8], [0, 1], 'outCubic') : 0;

      const bgColor =
        frame < tl.heroEnd
          ? '#fff3e8'
          : frame < tl.swarmStart
            ? '#eef2f6'
            : '#09090b';

      return renderToStaticMarkup(
        <div style={{position: 'absolute', inset: 0, background: bgColor, overflow: 'hidden'}}>
          {/* S0 Hero: Bold CC Pocket Ember warm-cream editorial canvas + vibrant orange accent strip */}
          {heroOp > 0 && (
            <div style={{position: 'absolute', inset: 0, opacity: heroOp}}>
              <div
                style={{
                  position: 'absolute',
                  inset: 0,
                  background: 'linear-gradient(125deg, #fff5eb 0%, #ffe8d6 45%, #f8fafc 100%)',
                }}
              />
              {/* Bold architectural diagonal stripe */}
              <div
                style={{
                  position: 'absolute',
                  right: -220,
                  top: -260,
                  width: 960,
                  height: 1520,
                  transform: 'rotate(14deg)',
                  background: 'linear-gradient(180deg, rgba(249, 115, 22, 0.14) 0%, rgba(37, 99, 235, 0.12) 100%)',
                }}
              />
              <MacFramelessWindowBackdrop x={804} y={162} width={960} height={570} radius={14} dark={false} opacity={1} />
            </div>
          )}

          {/* S1 ACP: Clean architectural light Bento canvas */}
          {acpOp > 0 && (
            <div style={{position: 'absolute', inset: 0, opacity: acpOp}}>
              <div
                style={{
                  position: 'absolute',
                  inset: 0,
                  background: 'linear-gradient(155deg, #f8fafc 0%, #e2e8f0 100%)',
                }}
              />
              <SlimDeviceCloseupBackdrop x={96} y={-88} width={520} height={1130} dark={false} opacity={1} />
            </div>
          )}

          {/* S2 Swarm: High-contrast Dark Center-Stage with giant kinetic SWARM typography */}
          {swarmOp > 0 && (
            <div style={{position: 'absolute', inset: 0, opacity: swarmOp}}>
              <div
                style={{
                  position: 'absolute',
                  inset: 0,
                  background: 'radial-gradient(circle at 50% 45%, #161822 0%, #09090b 68%)',
                }}
              />
              <div
                style={{
                  position: 'absolute',
                  left: 0,
                  right: 0,
                  top: 320,
                  textAlign: 'center',
                  fontSize: 390,
                  fontWeight: 900,
                  letterSpacing: '-0.05em',
                  color: 'rgba(255, 255, 255, 0.032)',
                  lineHeight: 0.85,
                  whiteSpace: 'nowrap',
                }}
              >
                SWARM
              </div>
              <SlimDeviceCloseupBackdrop x={700} y={-88} width={520} height={1130} dark={true} opacity={1} />
            </div>
          )}

          {/* S3 Desktop: Oversized full-bleed feel dark desktop window + bold ember rim */}
          {desktopOp > 0 && (
            <div style={{position: 'absolute', inset: 0, opacity: desktopOp}}>
              <div
                style={{
                  position: 'absolute',
                  inset: 0,
                  background: 'linear-gradient(180deg, #111115 0%, #09090b 100%)',
                }}
              />
              <div
                style={{
                  position: 'absolute',
                  left: '50%',
                  top: 40,
                  transform: 'translateX(-50%)',
                  width: 1400,
                  height: 360,
                  borderRadius: '50%',
                  background: 'radial-gradient(circle, rgba(249, 115, 22, 0.22) 0%, rgba(249, 115, 22, 0) 70%)',
                }}
              />
              <MacFramelessWindowBackdrop x={190} y={108} width={1540} height={914} radius={16} dark={true} opacity={1} />
            </div>
          )}

          {/* S4 Self-Hosted: Bold dark slate Bento backdrop */}
          {selfHostOp > 0 && (
            <div style={{position: 'absolute', inset: 0, opacity: selfHostOp}}>
              <div
                style={{
                  position: 'absolute',
                  inset: 0,
                  background: 'linear-gradient(145deg, #0b0b0f 0%, #14141b 100%)',
                }}
              />
              <SlimDeviceCloseupBackdrop x={96} y={44} width={520} height={1130} dark={true} opacity={1} />
            </div>
          )}

          {/* S5 Outro: Bold Ember Orange spotlight on jet black */}
          {outroOp > 0 && (
            <div style={{position: 'absolute', inset: 0, opacity: outroOp}}>
              <div
                style={{
                  position: 'absolute',
                  inset: 0,
                  background: 'radial-gradient(circle at 50% 35%, rgba(234, 88, 12, 0.30) 0%, #09090b 64%)',
                }}
              />
            </div>
          )}
        </div>
      );
    },
  },

  heroPhone: {
    render(frame: number, props: Props) {
      const tl = props.timeline;
      if (frame >= tl.heroEnd + 4) return '';
      const heroOp = sectionFade(frame, 0, tl.heroEnd + 4, 0, 8);
      if (heroOp <= 0) return '';
      return renderToStaticMarkup(
        <div style={{position: 'absolute', inset: 0}}>
          <MacFramelessWindowOverlay x={804} y={162} width={960} height={570} radius={14} dark={false} opacity={heroOp} />
          <IPhoneChassis spec={HERO_IPHONE} appDark={false} opacity={heroOp} />
        </div>
      );
    },
  },

  overlay: {
    render(frame: number, props: Props) {
      const tl = props.timeline;

      // S0 HERO: Punchy Ember brand opener
      if (frame < tl.heroEnd) {
        const outOp = interpolate(frame, [tl.heroEnd - 8, tl.heroEnd], [1, 0], 'outCubic');
        return renderToStaticMarkup(
          <div style={{position: 'absolute', inset: 0}}>
            <div style={{position: 'absolute', inset: 0, opacity: outOp}}>
              <IPhoneScreenOverlay spec={HERO_IPHONE} appDark={false} opacity={1} />
              <div
                style={{
                  position: 'absolute',
                  left: 82,
                  top: 214,
                  width: 670,
                  display: 'flex',
                  flexDirection: 'column',
                  gap: 24,
                }}
              >
                <div style={{display: 'flex', alignItems: 'center', gap: 12}}>
                  <span
                    className="mono"
                    style={{
                      padding: '8px 18px',
                      borderRadius: 10,
                      background: '#ea580c',
                      color: '#ffffff',
                      fontSize: 21,
                      fontWeight: 800,
                      letterSpacing: '0.08em',
                    }}
                  >
                    FLUTTER APP
                  </span>
                  <span
                    className="mono"
                    style={{
                      padding: '8px 16px',
                      borderRadius: 10,
                      background: '#0f172a',
                      color: '#f8fafc',
                      fontSize: 21,
                      fontWeight: 700,
                    }}
                  >
                    MIT
                  </span>
                </div>

                <div
                  style={{
                    fontSize: 118,
                    fontWeight: 900,
                    color: '#0f172a',
                    letterSpacing: '-0.045em',
                    lineHeight: 0.94,
                  }}
                >
                  CC Pocket
                </div>

                <div
                  style={{
                    fontSize: 42,
                    fontWeight: 600,
                    color: '#3f3f46',
                    lineHeight: 1.24,
                    letterSpacing: '-0.02em',
                  }}
                >
                  Google Antigravity
                  <br />
                  in your pocket.
                </div>
              </div>
            </div>
            <SubtleSubtitle frame={frame} dark={false} />
          </div>
        );
      }

      // S1 AGY ACP: High-contrast Bento Grid (Left Phone + Right 3 Bold Bento Tiles)
      if (frame < tl.swarmStart) {
        const local = frame - tl.acpStart;
        const op = sectionFade(frame, tl.acpStart, tl.swarmStart, 8, 8);
        const slide = interpolate(local, [0, 12], [18, 0], 'outCubic');

        const isApproval = local >= 100 && local < 165;
        const isPassed = local >= 165;

        return renderToStaticMarkup(
          <div style={{position: 'absolute', inset: 0}}>
            <SlimDeviceCloseupRim x={96} y={-88} width={520} height={1130} dark={false} opacity={op} />

            <div
              style={{
                position: 'absolute',
                left: 684,
                top: 96,
                width: 1156,
                opacity: op,
                transform: `translateY(${slide.toFixed(1)}px)`,
                display: 'flex',
                flexDirection: 'column',
                gap: 24,
              }}
            >
              {/* Top hero Bento tile (Dark Slate high-contrast card) */}
              <div
                style={{
                  padding: '50px 54px',
                  borderRadius: 28,
                  background: '#0f172a',
                  boxShadow: '0 24px 60px rgba(15, 23, 42, 0.16)',
                  display: 'flex',
                  flexDirection: 'column',
                  gap: 18,
                }}
              >
                <div className="mono" style={{fontSize: 23, fontWeight: 700, color: '#60a5fa', letterSpacing: '0.12em'}}>
                  OFFICIAL PROTOCOL · AGY ACP
                </div>
                <div style={{fontSize: 108, fontWeight: 900, color: '#ffffff', letterSpacing: '-0.04em', lineHeight: 0.96}}>
                  Safe by design.
                </div>
                <div style={{fontSize: 32, fontWeight: 500, color: '#94a3b8'}}>
                  Unmodified official CLI — no sketchy hacks or OAuth workarounds.
                </div>
              </div>

              {/* Bottom 2-column Bento tiles */}
              <div style={{display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 24}}>
                {/* Solid Antigravity Blue card */}
                <div
                  style={{
                    padding: '38px 40px',
                    borderRadius: 28,
                    background: 'linear-gradient(145deg, #2563eb 0%, #1d4ed8 100%)',
                    boxShadow: '0 20px 50px rgba(37, 99, 235, 0.28)',
                    display: 'flex',
                    flexDirection: 'column',
                    justifyContent: 'space-between',
                    minHeight: 280,
                  }}
                >
                  <div className="mono" style={{fontSize: 22, fontWeight: 700, color: '#bfdbfe', letterSpacing: '0.10em'}}>
                    OPEN SOURCE FLUTTER
                  </div>
                  <div style={{fontSize: 44, fontWeight: 800, color: '#ffffff', lineHeight: 1.12, letterSpacing: '-0.025em'}}>
                    Built by Flutter devs, for Flutter devs.
                  </div>
                </div>

                {/* Live synced status Bento card */}
                <div
                  style={{
                    padding: '38px 40px',
                    borderRadius: 28,
                    background: isPassed ? '#059669' : isApproval ? '#ea580c' : '#ffffff',
                    border: isPassed || isApproval ? 'none' : '1.5px solid rgba(15, 23, 42, 0.10)',
                    boxShadow: isPassed
                      ? '0 20px 50px rgba(5, 150, 105, 0.30)'
                      : isApproval
                        ? '0 20px 50px rgba(234, 88, 12, 0.30)'
                        : '0 16px 40px rgba(15, 23, 42, 0.08)',
                    display: 'flex',
                    flexDirection: 'column',
                    justifyContent: 'space-between',
                    minHeight: 280,
                  }}
                >
                  <div
                    className="mono"
                    style={{
                      fontSize: 22,
                      fontWeight: 700,
                      color: isPassed ? '#d1fae5' : isApproval ? '#ffedd5' : '#2563eb',
                      letterSpacing: '0.10em',
                    }}
                  >
                    {isPassed ? 'VERIFIED' : isApproval ? 'LIVE APPROVAL' : 'LIVE STREAM'}
                  </div>
                  <div
                    style={{
                      fontSize: 44,
                      fontWeight: 800,
                      color: isPassed || isApproval ? '#ffffff' : '#0f172a',
                      lineHeight: 1.12,
                      letterSpacing: '-0.025em',
                    }}
                  >
                    {isPassed
                      ? '14 / 14 Flutter tests passed.'
                      : isApproval
                        ? 'Tap Allow Once right from your phone.'
                        : 'Streaming syntax-highlighted diffs.'}
                  </div>
                </div>
              </div>
            </div>

            <SubtleSubtitle frame={frame} dark={false} align="rightColumn" />
          </div>
        );
      }

      // S2 SWARM UI: Center-Stage 3-Column Layout (Headline LEFT | Phone CENTER | Color Worker Cards RIGHT)
      if (frame < tl.desktopStart) {
        const local = frame - tl.swarmStart;
        const op = sectionFade(frame, tl.swarmStart, tl.desktopStart, 8, 8);
        const slide = interpolate(local, [0, 14], [18, 0], 'outCubic');

        const cards = [
          {tag: '#3', name: 'ui-builder', msg: 'CheckoutSheet & dark tokens', color: '#3b82f6', at: 72},
          {tag: '#4', name: 'api-worker', msg: 'Idempotency keys & retries', color: '#10b981', at: 108},
          {tag: '#5', name: 'qa-verifier', msg: '42 / 42 tests passed', color: '#ec4899', at: 142},
        ];

        return renderToStaticMarkup(
          <div style={{position: 'absolute', inset: 0}}>
            <SlimDeviceCloseupRim x={700} y={-88} width={520} height={1130} dark={true} opacity={op} />

            {/* Left Column: Bold Headline */}
            <div
              style={{
                position: 'absolute',
                left: 72,
                top: 230,
                width: 560,
                opacity: op,
                transform: `translateY(${slide.toFixed(1)}px)`,
                display: 'flex',
                flexDirection: 'column',
                gap: 24,
              }}
            >
              <div>
                <span
                  className="mono"
                  style={{
                    padding: '8px 16px',
                    borderRadius: 10,
                    background: '#f97316',
                    color: '#09090b',
                    fontSize: 21,
                    fontWeight: 800,
                    letterSpacing: '0.08em',
                  }}
                >
                  SWARM UI
                </span>
              </div>

              <div
                style={{
                  fontSize: 104,
                  fontWeight: 900,
                  color: '#ffffff',
                  lineHeight: 0.96,
                  letterSpacing: '-0.04em',
                }}
              >
                Built for
                <br />
                <span style={{color: '#fb923c'}}>Swarm.</span>
              </div>

              <div style={{fontSize: 32, fontWeight: 500, color: '#a1a1aa', lineHeight: 1.32}}>
                Every parallel worker gets its own color, live status bar, and expandable post.
              </div>
            </div>

            {/* Right Column: Color-coded Worker Cards popping in with real Swarm posts */}
            <div
              style={{
                position: 'absolute',
                left: 1284,
                top: 224,
                width: 564,
                opacity: op,
                display: 'flex',
                flexDirection: 'column',
                gap: 20,
              }}
            >
              <div className="mono" style={{fontSize: 20, fontWeight: 700, color: '#71717a', letterSpacing: '0.12em'}}>
                ACTIVE WORKERS (3)
              </div>
              {cards.map((c) => {
                const on = local >= c.at;
                const popOp = on ? interpolate(local, [c.at, c.at + 10], [0.25, 1], 'outCubic') : 0.22;
                const popX = on ? interpolate(local, [c.at, c.at + 12], [24, 0], 'outCubic') : 24;
                return (
                  <div
                    key={c.name}
                    style={{
                      padding: '24px 28px',
                      borderRadius: 20,
                      background: on ? '#14151a' : '#111114',
                      borderLeft: `6px solid ${c.color}`,
                      borderTop: '1px solid rgba(255,255,255,0.08)',
                      borderRight: '1px solid rgba(255,255,255,0.08)',
                      borderBottom: '1px solid rgba(255,255,255,0.08)',
                      opacity: popOp,
                      transform: `translateX(${popX.toFixed(1)}px)`,
                      display: 'flex',
                      flexDirection: 'column',
                      gap: 8,
                    }}
                  >
                    <div style={{display: 'flex', alignItems: 'center', justifyContent: 'space-between'}}>
                      <span className="mono" style={{fontSize: 25, fontWeight: 800, color: c.color}}>
                        @{c.name}
                      </span>
                      <span className="mono" style={{fontSize: 18, fontWeight: 700, color: '#71717a'}}>
                        {c.tag}
                      </span>
                    </div>
                    <div style={{fontSize: 24, fontWeight: 600, color: '#f4f4f5'}}>{c.msg}</div>
                  </div>
                );
              })}
            </div>

            <SubtleSubtitle frame={frame} dark={true} align="center" />
          </div>
        );
      }

      // S3 DESKTOP WORKSPACE: Oversized 1540px window + crisp top Bento bar
      if (frame < tl.selfHostStart) {
        const op = sectionFade(frame, tl.desktopStart, tl.selfHostStart, 8, 8);
        const title = frame < 1140 ? 'One Flutter codebase.' : 'Swarm + Live Git Diff.';
        return renderToStaticMarkup(
          <div style={{position: 'absolute', inset: 0}}>
            <MacFramelessWindowOverlay x={190} y={108} width={1540} height={914} radius={16} dark={true} opacity={op} />
            <div
              style={{
                position: 'absolute',
                left: 190,
                right: 190,
                top: 24,
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'space-between',
                opacity: op,
              }}
            >
              <div style={{display: 'flex', alignItems: 'center', gap: 18}}>
                <span
                  className="mono"
                  style={{
                    padding: '7px 16px',
                    borderRadius: 10,
                    background: '#f97316',
                    color: '#09090b',
                    fontSize: 20,
                    fontWeight: 800,
                    letterSpacing: '0.08em',
                  }}
                >
                  DESKTOP
                </span>
                <span style={{fontSize: 48, fontWeight: 900, color: '#ffffff', letterSpacing: '-0.03em'}}>{title}</span>
              </div>
              <span className="mono" style={{fontSize: 22, fontWeight: 700, color: '#a1a1aa'}}>
                macOS · Linux · Windows
              </span>
            </div>
            <SubtleSubtitle frame={frame} dark={true} />
          </div>
        );
      }

      // S4 SELF-HOSTED: Bold Ember + Stat Bento Grid
      if (frame < tl.outroStart) {
        const local = frame - tl.selfHostStart;
        const op = sectionFade(frame, tl.selfHostStart, tl.outroStart, 8, 10);
        const slide = interpolate(local, [0, 12], [18, 0], 'outCubic');

        return renderToStaticMarkup(
          <div style={{position: 'absolute', inset: 0}}>
            <SlimDeviceCloseupRim x={96} y={44} width={520} height={1130} dark={true} opacity={op} />

            <div
              style={{
                position: 'absolute',
                left: 684,
                top: 96,
                width: 1156,
                opacity: op,
                transform: `translateY(${slide.toFixed(1)}px)`,
                display: 'flex',
                flexDirection: 'column',
                gap: 24,
              }}
            >
              {/* Bold Ember Orange Hero Bento Card */}
              <div
                style={{
                  padding: '48px 54px',
                  borderRadius: 28,
                  background: 'linear-gradient(135deg, #ea580c 0%, #c2410c 100%)',
                  boxShadow: '0 24px 64px rgba(234, 88, 12, 0.30)',
                  display: 'flex',
                  flexDirection: 'column',
                  gap: 16,
                }}
              >
                <div className="mono" style={{fontSize: 22, fontWeight: 800, color: '#ffedd5', letterSpacing: '0.12em'}}>
                  SELF-HOSTED ARCHITECTURE
                </div>
                <div style={{fontSize: 102, fontWeight: 900, color: '#ffffff', letterSpacing: '-0.04em', lineHeight: 0.96}}>
                  Your machine.
                  <br />
                  Your code.
                </div>
              </div>

              {/* Bottom 2-column Big Metric Bento Tiles */}
              <div style={{display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 24}}>
                <div
                  style={{
                    padding: '36px 40px',
                    borderRadius: 28,
                    background: '#16171d',
                    border: '1.5px solid rgba(255, 255, 255, 0.10)',
                    display: 'flex',
                    flexDirection: 'column',
                    gap: 12,
                  }}
                >
                  <div style={{fontSize: 82, fontWeight: 900, color: '#34d399', letterSpacing: '-0.04em', lineHeight: 1}}>
                    0%
                  </div>
                  <div style={{fontSize: 30, fontWeight: 700, color: '#ffffff'}}>Cloud Relay</div>
                  <div style={{fontSize: 22, fontWeight: 500, color: '#a1a1aa'}}>
                    Direct via Tailscale or LAN QR
                  </div>
                </div>

                <div
                  style={{
                    padding: '36px 40px',
                    borderRadius: 28,
                    background: '#16171d',
                    border: '1.5px solid rgba(255, 255, 255, 0.10)',
                    display: 'flex',
                    flexDirection: 'column',
                    gap: 12,
                  }}
                >
                  <div style={{fontSize: 82, fontWeight: 900, color: '#60a5fa', letterSpacing: '-0.04em', lineHeight: 1}}>
                    100%
                  </div>
                  <div style={{fontSize: 30, fontWeight: 700, color: '#ffffff'}}>Local Bridge</div>
                  <div className="mono" style={{fontSize: 22, fontWeight: 600, color: '#93c5fd'}}>
                    Flutter ⇄ Bridge ⇄ agy acp
                  </div>
                </div>
              </div>
            </div>

            <SubtleSubtitle frame={frame} dark={true} align="rightColumn" />
          </div>
        );
      }

      // S5 OUTRO: High-Contrast Solid Ember CTA + Monochrome GitHub Card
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
            <div style={{fontSize: 132, fontWeight: 900, color: '#ffffff', letterSpacing: '-0.045em', lineHeight: 1.0}}>
              CC Pocket
            </div>

            <div style={{display: 'flex', flexDirection: 'column', gap: 18, marginTop: 44, width: 1060}}>
              <div
                style={{
                  padding: '26px 46px',
                  borderRadius: 20,
                  background: '#ea580c',
                  boxShadow: '0 22px 60px rgba(234, 88, 12, 0.38)',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'space-between',
                }}
              >
                <span className="mono" style={{fontSize: 22, fontWeight: 800, color: '#ffedd5', letterSpacing: '0.10em'}}>
                  TRY IT NOW
                </span>
                <span className="mono" style={{fontSize: 46, fontWeight: 900, color: '#ffffff'}}>
                  {props.siteUrl ?? 'ccpocket.k9i.app'}
                </span>
              </div>

              <div
                style={{
                  padding: '24px 46px',
                  borderRadius: 20,
                  background: '#16171d',
                  border: '2px solid rgba(255, 255, 255, 0.18)',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'space-between',
                }}
              >
                <span className="mono" style={{fontSize: 22, fontWeight: 700, color: '#a1a1aa', letterSpacing: '0.10em'}}>
                  OPEN SOURCE
                </span>
                <span className="mono" style={{fontSize: 44, fontWeight: 700, color: '#ffffff'}}>
                  {props.githubRepo ?? 'github.com/K9i-0/ccpocket'}
                </span>
              </div>
            </div>

            <div className="mono" style={{marginTop: 32, fontSize: 28, fontWeight: 700, color: '#a1a1aa'}}>
              iOS · Android · macOS · Linux · Windows · <span style={{color: '#fb923c'}}>MIT</span>
            </div>
          </div>

          <SubtleSubtitle frame={frame} dark={true} />
        </div>
      );
    },
  },
};
