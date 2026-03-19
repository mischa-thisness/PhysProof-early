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
  svg animate, svg animateTransform {
    dur: 0.01ms;
  }
}
`;
