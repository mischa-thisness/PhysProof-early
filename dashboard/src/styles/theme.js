// Theme CSS custom properties - the single source of truth for all dashboard colors
export const THEME_CSS = `
:root {
  /* Background tones */
  --bg: #0d0d0d; --bg1: #111; --bg2: #1a1a1a; --bg3: #0c0c0c;

  /* Borders */
  --border: #222; --border2: #2a2a2a; --border3: #333;

  /* Text hierarchy */
  --text: #ccc; --text2: #888; --text3: #666; --text4: #999;
  --heading-color: #eee; --text-bright: #ddd; --text-dim: #bbb;
  --text-muted: #555; --text-code: #daa;

  /* Brand accent colors */
  --green: #1D9E75; --amber: #BA7517; --red: #E24B4A;
  --blue: #185FA5; --purple: #534AB7; --coral: #D85A30;
  --pink: #993556; --gray: #5F5E5A; --cyan: #06b6d4;

  /* Status colors */
  --status-done: #1D9E75;
  --status-ready: #BA7517;
  --status-open: #888780;
  --status-blocked: #5F5E5A;
  --status-stuck: #E24B4A;
  --status-in-progress: #185FA5;
  --status-planned: #4A4A6A;

  /* Phase colors */
  --phase-0: #C0C0C0;
  --phase-1: #FF4444;
  --phase-2: #FF8822;
  --phase-3: #FFCC00;
  --phase-4: #22DD77;
  --phase-5: #AA55FF;
  --phase-6: #FFFFFF;

  /* Graph node fills */
  --node-fill: #191919;
  --node-fill-selected: #222;
  --node-fill-proven: #0f1f18;
  --node-fill-axiom: #1f1a0f;
  --node-fill-audit: #15120d;
  --node-fill-planned: #131318;
  --node-fill-simulation: #000000;

  /* Graph node strokes */
  --node-stroke-default: #4a4a4a;
  --node-stroke-proven: #1D9E75;
  --node-stroke-axiom: #D4A017;
  --node-stroke-audit: #D97706;
  --node-stroke-planned: #3a3a50;
  --node-stroke-critical: #3B82F6;
  --node-stroke-simulation: #000000;

  /* Edges and decorations */
  --edge-default: #333;
  --edge-critical: #3B82F6;
  --link-hover: var(--amber);
  --modal-bg: var(--bg1);
  --code-bg: var(--bg2);

  /* Difficulty badge colors */
  --diff-easy: #22DD77;
  --diff-medium: #BA7517;
  --diff-hard: #E24B4A;
  --diff-research: #AA55FF;

  /* Active session glow colors */
  --glow-proved: #1D9E75;
  --glow-error: #E24B4A;
  --glow-working: #BA7517;

  /* Severity / error colors */
  --error-text: #ff4466;
  --warning-text: #f59e0b;
  --success-text: #22DD77;
}
`;
