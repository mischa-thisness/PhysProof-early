// Animation keyframes (spark-in, node-pulse, proven-glow, rainbow-flow, etc.)
// Includes prefers-reduced-motion kill switch for WCAG 2.1 accessibility.
export const ANIMATION_CSS = String.raw`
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
`;
