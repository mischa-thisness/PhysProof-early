// Animation keyframes (spark-in, node-pulse, proven-glow, rainbow-flow, etc.)
// Includes prefers-reduced-motion kill switch for WCAG 2.1 accessibility.
export const ANIMATION_CSS = `
@media (prefers-reduced-motion: reduce) {
  *, *::before, *::after {
    animation-duration: 0.01ms !important;
    animation-iteration-count: 1 !important;
    transition-duration: 0.01ms !important;
    scroll-behavior: auto !important;
  }
  svg animate, svg animateTransform, svg animateMotion {
    dur: 0.01ms;
  }
}

/* Theme toggle FAB */
.theme-toggle {
  position: fixed;
  bottom: 8px;
  right: 20px;
  z-index: 90;
  width: 40px;
  height: 40px;
  border-radius: 50%;
  border: 1px solid var(--border2);
  background: color-mix(in srgb, var(--bg1) 80%, transparent);
  backdrop-filter: blur(8px);
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 18px;
  color: var(--text);
  transition: transform 150ms ease, border-color 150ms ease;
  padding: 0;
  line-height: 1;
}
.theme-toggle:hover {
  transform: scale(1.1);
  border-color: var(--border3);
}

/* Theme transition (applied only during toggle, removed after 300ms) */
.theme-transitioning *,
.theme-transitioning *::before,
.theme-transitioning *::after {
  transition: color 200ms ease, background-color 200ms ease, border-color 200ms ease, fill 200ms ease, stroke 200ms ease, box-shadow 200ms ease !important;
}

/* Hide FAB theme toggle on phone — theme toggle lives in bottom tab bar */
@media (max-width: 599px) {
  .theme-toggle { display: none !important; }
}

/* Critical path glitter: gentle animated particles along edges */
@keyframes glitterDrift {
  0% { opacity: 0; transform: translate(0, 0) scale(0.5); }
  15% { opacity: 1; transform: translate(2px, -1px) scale(1); }
  85% { opacity: 0.7; transform: translate(-1px, 1px) scale(0.8); }
  100% { opacity: 0; transform: translate(0, 0) scale(0.3); }
}
@keyframes glitterShimmer {
  0%, 100% { opacity: 0.15; }
  50% { opacity: 0.55; }
}
@keyframes criticalGlow {
  0%, 100% { filter: drop-shadow(0 0 2px var(--edge-critical)); }
  50% { filter: drop-shadow(0 0 6px var(--edge-critical)) drop-shadow(0 0 12px color-mix(in srgb, var(--edge-critical) 40%, transparent)); }
}
.critical-pulse-edge { animation: criticalGlow 3s ease-in-out infinite; }

/* Cascade ripple: green glow expanding from proved node */
@keyframes cascadeRipple {
  0% { stroke-width: 3; opacity: 1; }
  40% { stroke-width: 6; opacity: 0.8; }
  100% { stroke-width: 10; opacity: 0; }
}
/* Cascade echo: amber pulse on downstream dependents */
@keyframes cascadeEcho {
  0% { stroke-width: 2; opacity: 0.7; }
  30% { stroke-width: 4; opacity: 0.5; }
  100% { stroke-width: 1; opacity: 0; }
}

/* Narrative banner subtle pulse when live */
@keyframes narrativePulse {
  0%, 100% { border-left-color: var(--amber); }
  50% { border-left-color: var(--green); }
}

/* "It from Bit" tooltip (same pattern as logo tooltip) */
.itfrombit-tooltip {
  display: none; position: fixed; z-index: 1000;
  width: 560px; max-height: calc(100vh - 80px); overflow-y: auto;
  background: var(--bg1); border: 3px solid var(--amber); border-radius: 12px;
  padding: 16px 20px; font-size: 11.5px; line-height: 1.65; color: var(--text);
  box-shadow: var(--modal-shadow);
  animation: rainbow-border-subtle 12s linear infinite;
}
.itfrombit-tooltip.visible { display: block; }
.itfrombit-tooltip h3 { color: var(--amber); font-size: 13px; margin: 0 0 8px; }
.itfrombit-tooltip .ifb-section { margin: 10px 0; padding: 8px 12px; border-left: 2px solid var(--border3); background: color-mix(in srgb, var(--bg2) 50%, transparent); border-radius: 0 6px 6px 0; }
.itfrombit-tooltip .ifb-section strong { color: var(--heading-color); }
.itfrombit-tooltip svg { display: block; margin: 8px auto; }
/* Honesty-tagged living-proof panel (session 589 rebuild) */
.itfrombit-tooltip .ifb-epigraph { font-style: italic; color: var(--text2); font-size: 11px; line-height: 1.6; border-left: 2px solid var(--amber); padding: 6px 10px; margin: 6px 0 10px; background: color-mix(in srgb, var(--bg2) 40%, transparent); border-radius: 0 6px 6px 0; }
.itfrombit-tooltip .ifb-epigraph .ifb-cite { display: block; font-style: normal; color: var(--text3); font-size: 10px; margin-top: 4px; }
.itfrombit-tooltip .ifb-headline { font-size: 11px; line-height: 1.6; margin: 8px 0; }
.itfrombit-tooltip .ifb-claim { margin: 11px 0; padding: 8px 12px; border-left: 2px solid var(--border3); background: color-mix(in srgb, var(--bg2) 50%, transparent); border-radius: 0 6px 6px 0; }
.itfrombit-tooltip .ifb-claim-h { font-weight: 700; color: var(--heading-color); font-size: 11.5px; margin-bottom: 6px; }
.itfrombit-tooltip .ifb-line { margin: 5px 0; font-size: 11px; line-height: 1.55; }
.itfrombit-tooltip .ifb-tag { display: inline-block; font-size: 8.5px; font-weight: 700; letter-spacing: 0.4px; padding: 1px 5px; border-radius: 3px; margin-right: 5px; vertical-align: 1px; white-space: nowrap; }
.itfrombit-tooltip .ifb-lit  { background: color-mix(in srgb, var(--green) 20%, transparent); color: var(--green); border: 1px solid var(--green); }
.itfrombit-tooltip .ifb-ana  { background: color-mix(in srgb, var(--amber) 18%, transparent); color: var(--amber); border: 1px solid var(--amber); }
.itfrombit-tooltip .ifb-open { background: color-mix(in srgb, var(--red) 16%, transparent); color: var(--red); border: 1px solid var(--red); }
.itfrombit-tooltip .ifb-live { background: color-mix(in srgb, var(--cyan) 16%, transparent); color: var(--cyan); border: 1px solid var(--cyan); }
.itfrombit-tooltip .ifb-legend { display: flex; flex-wrap: wrap; gap: 3px 14px; font-size: 9.5px; color: var(--text3); margin: 2px 0 10px; }
.itfrombit-tooltip .ifb-legend .ifb-dot { display: inline-block; width: 8px; height: 8px; border-radius: 2px; margin-right: 4px; }
.itfrombit-tooltip .ifb-d-lit { background: var(--green); }
.itfrombit-tooltip .ifb-d-ana { background: var(--amber); }
.itfrombit-tooltip .ifb-d-open { background: var(--red); }
.itfrombit-tooltip .ifb-cliff { border-left-color: var(--cyan); }
.itfrombit-tooltip .ifb-foot { margin-top: 12px; padding-top: 10px; border-top: 1px solid var(--border); font-size: 10.5px; color: var(--text2); }
.itfrombit-tooltip .ifb-foot > div { margin: 5px 0; }
.itfrombit-tooltip .ifb-updated { color: var(--text3); font-size: 9.5px; margin-top: 6px; }
.itfrombit-tooltip code { font-size: 10px; }
.itfrombit-tooltip a { color: var(--accent); }
@media (max-width: 599px) {
  .itfrombit-tooltip { width: calc(100vw - 24px) !important; left: 12px !important; top: 60px !important; max-height: calc(100vh - 130px); font-size: 11px; }
}

/* ─── OPERATION TRANQUIL STALLMAN — autopilot pulse indicator ─── */
/* The wrapping .ots-pulse-stat is the standalone header stat block, separated
   from the freshness chip by the standard .pp-stat-sep divider. It holds
   the pulse dot and a text label that swap label/color per state:
   .active — fresh pulse within 5 min: full breathing glow + 8 glitter motes + shimmering "Autopilot Engaged"
   .warn   — 5–15 min stale: dimmer slower breathe, "Autopilot Slowing"
   .stale  — over 15 min: dim static gray, "Autopilot Stale"
   .off    — no pulse ever seen: entire stat block hidden                       */
.ots-pulse-stat {
  display: inline-flex;
  align-items: center;
  gap: 9px;
  padding: 0 2px;
  cursor: help;
  transition: opacity 0.4s ease;
}
.ots-pulse-stat.off { display: none; }
.ots-pulse-label {
  font-family: 'Inter', sans-serif;
  font-size: 10px;
  letter-spacing: 0.08em;
  text-transform: uppercase;
  font-weight: 600;
  white-space: nowrap;
  /* Active shimmer — gradient text scrolls across the label */
  color: #fbbf24;
  background: linear-gradient(110deg, #fde68a 0%, #fff7c2 22%, #fbbf24 50%, #fff7c2 78%, #fde68a 100%);
  background-size: 220% 100%;
  -webkit-background-clip: text;
  background-clip: text;
  -webkit-text-fill-color: transparent;
  text-shadow: 0 0 6px rgba(251, 191, 36, 0.35);
  animation: ots-label-shimmer 4.6s linear infinite;
}
.ots-pulse-stat.warn .ots-pulse-label {
  background: none;
  -webkit-background-clip: initial;
  background-clip: initial;
  -webkit-text-fill-color: #d97706;
  color: #d97706;
  text-shadow: 0 0 3px rgba(217, 119, 6, 0.35);
  animation: none;
}
.ots-pulse-stat.stale .ots-pulse-label {
  background: none;
  -webkit-background-clip: initial;
  background-clip: initial;
  -webkit-text-fill-color: #78716c;
  color: #78716c;
  text-shadow: none;
  animation: none;
  opacity: 0.75;
}
@keyframes ots-label-shimmer {
  0%   { background-position: 220% 50%; }
  100% { background-position: -120% 50%; }
}

.ots-pulse {
  display: inline-block;
  position: relative;
  width: 9px;
  height: 9px;
  border-radius: 50%;
  vertical-align: middle;
  background: radial-gradient(circle at 35% 30%, #fff7c2 18%, #fbbf24 55%, #d97706 100%);
  box-shadow:
    0 0 3px #fbbf24,
    0 0 7px #fbbf24,
    0 0 12px rgba(251, 191, 36, 0.7),
    0 0 20px rgba(251, 191, 36, 0.35);
  animation: ots-pulse-breathe 2.6s ease-in-out infinite;
  cursor: help;
  transition: opacity 0.4s ease;
  overflow: visible;
}
.ots-pulse::before,
.ots-pulse::after {
  content: '';
  position: absolute;
  width: 2.5px;
  height: 2.5px;
  border-radius: 50%;
  background: #fff7c2;
  box-shadow: 0 0 3px #fff7c2, 0 0 6px #fde68a;
  opacity: 0;
  pointer-events: none;
}
.ots-pulse.active::before { top: -4px; left: 3px; animation: ots-sparkle-a 3.7s ease-in-out infinite; animation-delay: 0.4s; }
.ots-pulse.active::after  { bottom: -5px; right: 1px; animation: ots-sparkle-b 4.3s ease-in-out infinite; animation-delay: 1.9s; }
.ots-pulse.warn {
  animation: ots-pulse-breathe 4.5s ease-in-out infinite;
  background: radial-gradient(circle at 35% 30%, #ffe999 18%, #d97706 55%, #92400e 100%);
  box-shadow: 0 0 2px #d97706, 0 0 5px rgba(217, 119, 6, 0.55), 0 0 10px rgba(217, 119, 6, 0.25);
}
.ots-pulse.stale {
  animation: none;
  background: radial-gradient(circle at 35% 30%, #57534e 18%, #292524 55%, #1c1917 100%);
  box-shadow: 0 0 2px rgba(120, 113, 108, 0.4);
  opacity: 0.55;
}
.ots-pulse.off {
  animation: none;
  background: radial-gradient(circle at 35% 30%, #44403c 18%, #1c1917 55%, #0c0a09 100%);
  box-shadow: 0 0 1px rgba(120, 113, 108, 0.25), inset 0 0 1px rgba(0, 0, 0, 0.5);
  opacity: 0.35;
}
.ots-pulse.off::before, .ots-pulse.off::after { display: none; }

/* Glitter motes — six small sparkles orbiting the active dot. Hidden in
   non-active states; only render when .ots-pulse.active. */
.ots-glitter {
  position: absolute;
  width: 2px;
  height: 2px;
  border-radius: 50%;
  background: #fff7c2;
  box-shadow: 0 0 3px #fff7c2, 0 0 5px #fde68a;
  opacity: 0;
  pointer-events: none;
}
.ots-pulse.active .ots-glitter.g1 { top: -7px;  left: -1px;  animation: ots-glitter-1 5.1s ease-in-out infinite; animation-delay: 0.15s; }
.ots-pulse.active .ots-glitter.g2 { top: -2px;  right: -8px; animation: ots-glitter-2 4.6s ease-in-out infinite; animation-delay: 1.30s; }
.ots-pulse.active .ots-glitter.g3 { bottom: -7px; left: -2px; animation: ots-glitter-3 5.7s ease-in-out infinite; animation-delay: 2.50s; }
.ots-pulse.active .ots-glitter.g4 { bottom: -3px; right: -6px; animation: ots-glitter-4 4.2s ease-in-out infinite; animation-delay: 0.65s; }
.ots-pulse.active .ots-glitter.g5 { top:    3px; left: -8px;  animation: ots-glitter-5 4.9s ease-in-out infinite; animation-delay: 3.10s; }
.ots-pulse.active .ots-glitter.g6 { top:    1px; right: -3px; animation: ots-glitter-6 5.3s ease-in-out infinite; animation-delay: 1.90s; }
.ots-pulse:not(.active) .ots-glitter { display: none; }

@keyframes ots-pulse-breathe {
  0%, 100% {
    transform: scale(1);
    opacity: 0.88;
    box-shadow:
      0 0 3px #fbbf24,
      0 0 7px #fbbf24,
      0 0 12px rgba(251, 191, 36, 0.6),
      0 0 18px rgba(251, 191, 36, 0.28);
  }
  50% {
    transform: scale(1.22);
    opacity: 1;
    box-shadow:
      0 0 6px #fff7c2,
      0 0 13px #fbbf24,
      0 0 22px rgba(251, 191, 36, 0.85),
      0 0 36px rgba(251, 191, 36, 0.5);
  }
}
@keyframes ots-sparkle-a {
  0%, 100% { opacity: 0; transform: scale(0.5) translate(0, 0); }
  18%      { opacity: 1; transform: scale(1.4) translate(2px, -3px); }
  36%      { opacity: 0.4; transform: scale(0.8) translate(-1px, 2px); }
  58%      { opacity: 0.9; transform: scale(1.1) translate(3px, 1px); }
  82%      { opacity: 0.25; transform: scale(0.7) translate(-2px, -1px); }
}
@keyframes ots-sparkle-b {
  0%, 100% { opacity: 0; transform: scale(0.5) translate(0, 0); }
  22%      { opacity: 0.6; transform: scale(0.9) translate(-3px, 2px); }
  44%      { opacity: 1; transform: scale(1.35) translate(2px, -2px); }
  68%      { opacity: 0.5; transform: scale(0.8) translate(1px, 3px); }
  88%      { opacity: 0.85; transform: scale(1.15) translate(-2px, 1px); }
}
@keyframes ots-glitter-1 {
  0%, 100% { opacity: 0; transform: scale(0.3) translate(0, 0); }
  20%      { opacity: 1;    transform: scale(1.4) translate(-2px, -4px); }
  45%      { opacity: 0.2;  transform: scale(0.7) translate(1px, 1px); }
  72%      { opacity: 0.85; transform: scale(1.1) translate(-3px, -2px); }
}
@keyframes ots-glitter-2 {
  0%, 100% { opacity: 0; transform: scale(0.3) translate(0, 0); }
  28%      { opacity: 0.9;  transform: scale(1.3) translate(4px, -2px); }
  52%      { opacity: 0.25; transform: scale(0.7) translate(1px, 2px); }
  78%      { opacity: 0.95; transform: scale(1.05) translate(3px, -3px); }
}
@keyframes ots-glitter-3 {
  0%, 100% { opacity: 0; transform: scale(0.3) translate(0, 0); }
  15%      { opacity: 0.7;  transform: scale(0.95) translate(-2px, 3px); }
  42%      { opacity: 1;    transform: scale(1.4) translate(-3px, 4px); }
  68%      { opacity: 0.4;  transform: scale(0.8) translate(0, 2px); }
  90%      { opacity: 0.7;  transform: scale(1.0) translate(-4px, 3px); }
}
@keyframes ots-glitter-4 {
  0%, 100% { opacity: 0; transform: scale(0.3) translate(0, 0); }
  24%      { opacity: 0.85; transform: scale(1.2) translate(3px, 3px); }
  48%      { opacity: 0.35; transform: scale(0.75) translate(1px, 1px); }
  75%      { opacity: 0.95; transform: scale(1.45) translate(4px, 2px); }
}
@keyframes ots-glitter-5 {
  0%, 100% { opacity: 0; transform: scale(0.3) translate(0, 0); }
  18%      { opacity: 0.9;  transform: scale(1.25) translate(-4px, 1px); }
  44%      { opacity: 0.3;  transform: scale(0.7) translate(-1px, -1px); }
  72%      { opacity: 0.85; transform: scale(1.1) translate(-3px, 0); }
}
@keyframes ots-glitter-6 {
  0%, 100% { opacity: 0; transform: scale(0.3) translate(0, 0); }
  26%      { opacity: 0.95; transform: scale(1.35) translate(2px, -3px); }
  54%      { opacity: 0.4;  transform: scale(0.8) translate(0, -1px); }
  82%      { opacity: 0.9;  transform: scale(1.1) translate(3px, -2px); }
}
`;
