// Theme CSS custom properties - the single source of truth for all dashboard colors
// Uses light-dark() for dual light/dark values, controlled by color-scheme property.
// Manual override via data-theme attribute on <html> element.
export const THEME_CSS = `
:root {
  color-scheme: light dark;

  /* Phone bottom-tab-bar true height = 52px + home-indicator safe-area inset.
     Single source of truth (audit s579 VPSA-01): body padding, drawer/scrim
     offsets, and bottom-anchored overlays all reference this so notched phones
     never hide content behind the bar. env() resolves to 0 on non-notched
     devices, so this is byte-identical to a flat 52px there. */
  --tabbar-h: calc(52px + env(safe-area-inset-bottom, 0px));

  /* Background tones */
  --bg: light-dark(#f3f2ed, #11191c);
  --bg1: light-dark(#fcfbf7, #172226);
  --bg2: light-dark(#e9ece6, #213035);
  --bg3: light-dark(#ffffff, #1b282d);

  /* Borders */
  --border: light-dark(#d9ded7, #304247);
  --border2: light-dark(#c7d0c8, #42585d);
  --border3: light-dark(#acbbb1, #577076);

  /* Text hierarchy — light-theme greys darkened + dark-theme muted lifted so the
     secondary/tertiary tiers clear WCAG AA (the old --text-muted was 1.97:1 light
     / 2.61:1 dark, --text3 3.15:1 light); hierarchy preserved text2<text3<muted.
     (mobile-audit a11y P2) */
  --text: light-dark(#273b3a, #d6e2dd);
  --text2: light-dark(#51635e, #adbfb9);
  --text3: light-dark(#5b6b65, #99afa8);
  --text4: var(--text2);
  --heading-color: light-dark(#163b37, #eef4e9);
  --text-bright: var(--heading-color);
  --text-dim: var(--text);
  --text-muted: var(--text3);
  --text-code: light-dark(#85572c, #e4bc87);

  /* Brand accent colors (darkened ~12% for WCAG AA on light bg) */
  --green: light-dark(#236344, #82cca1);
  --amber: light-dark(#895616, #e3b46c);
  --red: light-dark(#ac3b39, #f19b93);
  --blue: light-dark(#285f91, #8abedf);
  --purple: light-dark(#735697, #bba8db);
  --coral: light-dark(#a64c30, #e8a085);
  --pink: light-dark(#8a4265, #dba4bd);
  --gray: light-dark(#586963, #9baea7);
  --cyan: light-dark(#116c66, #84d7c4);

  /* Status colors */
  --status-done: var(--green);
  --status-ready: var(--amber);
  --status-open: var(--text3);
  --status-blocked: var(--gray);
  --status-stuck: var(--red);
  --status-in-progress: var(--purple);
  --status-planned: var(--text3);

  /* Phase taxonomy retains its hue identities without neon decoration. */
  --phase-0: var(--gray);                  /* grey — primordial */
  --phase-1: var(--red);                   /* red — foundations */
  --phase-2: var(--coral);                 /* orange — classical gauge */
  --phase-3: var(--amber);                 /* gold — axiomatic QFT */
  --phase-4: var(--green);                 /* green — lattice */
  --phase-5: var(--purple);                /* violet — the prize */
  --phase-6: var(--pink);                  /* rose — pregeometry */
  --phase-7: var(--cyan);                  /* teal — computable physics */
  --phase-8: light-dark(#80641d, #d9c181);  /* gold — grand unified proof */
  --phase-9: light-dark(#222222, #FFFFFF);   /* white/black — simulation (PHASE X) */

  /* Graph node fills */
  --node-fill: var(--bg1);
  --node-fill-selected: var(--bg2);
  --node-fill-proven: light-dark(#edf3eb, #20352e);
  --node-fill-axiom: light-dark(#fef3c7, #1f1a0f);
  --node-fill-audit: light-dark(#fef9ee, #15120d);
  --node-fill-planned: light-dark(#f0f0f8, #18182a);
  --node-fill-gut: light-dark(#fdf6e3, #1a1608);
  --node-fill-simulation: light-dark(#ffffff, #111111);
  --simulation-stripe-bg: light-dark(#000000, #ffffff);
  --simulation-stripe-text: light-dark(#cccccc, #333333);

  /* Per-phase proven fills (mostly phase color, dimmed) */
  --node-fill-proven-0: light-dark(#d8dadc, #3a3a3a);   /* grey */
  --node-fill-proven-1: light-dark(#e8cccc, #6b1818);   /* red */
  --node-fill-proven-2: light-dark(#ebdcc8, #6b350a);   /* orange */
  --node-fill-proven-3: light-dark(#ede5b8, #6b5500);   /* gold */
  --node-fill-proven-4: light-dark(#c4e8d2, #0a5528);   /* green */
  --node-fill-proven-5: light-dark(#dccce8, #44206b);   /* violet */
  --node-fill-proven-6: light-dark(#e8ccdb, #6b1844);   /* pink */
  --node-fill-proven-7: light-dark(#c0e0dc, #0a4e48);   /* teal */
  --node-fill-proven-8: light-dark(#f5ebc8, #b8930a);    /* gold — grand unified proof */
  --node-fill-proven-9: light-dark(#e8e8e8, #1a1a1a);    /* simulation */

  /* Graph node strokes (darken for light bg contrast) */
  --node-stroke-default: light-dark(#adb5bd, #4a4a4a);
  --node-stroke-proven: light-dark(#177a5b, #1D9E75);
  --node-stroke-axiom: light-dark(#b08a14, #D4A017);
  --node-stroke-audit: light-dark(#b86406, #D97706);
  --node-stroke-planned: light-dark(#adb5bd, #4a4a6a);
  --node-stroke-critical: light-dark(#a28de8, #a28de8);
  --node-stroke-simulation: light-dark(#333333, #cccccc);

  /* Phase X text colors (dark on light cards, light on dark cards) */
  --simulation-text: light-dark(#333333, #cccccc);
  --simulation-text-muted: light-dark(#555555, #999999);

  /* Edges and decorations */
  --edge-default: light-dark(#ccc, #333);
  --edge-critical: light-dark(#a28de8, #a28de8);
  --link-hover: var(--accent);
  --modal-bg: var(--bg1);
  --code-bg: var(--bg2);

  /* Difficulty badge colors */
  --diff-easy: light-dark(#1bb05f, #22DD77);
  --diff-medium: light-dark(#9a6213, #BA7517);
  --diff-hard: light-dark(#c43c3b, #E24B4A);
  --diff-research: light-dark(#8844cc, #AA55FF);

  /* Active session glow colors */
  --glow-proved: light-dark(#177a5b, #1D9E75);
  --glow-error: light-dark(#c43c3b, #E24B4A);
  --glow-working: light-dark(#9a6213, #BA7517);

  /* Severity / error colors */
  --error-text: light-dark(#cc3344, #ff4466);
  --warning-text: light-dark(#b8860b, #f59e0b);
  --success-text: light-dark(#1bb05f, #22DD77);

  /* Event type accent colors (unique per-event-type, not reused elsewhere) */
  --ev-pivot: light-dark(#c05510, #E86710);
  --ev-discovery: light-dark(#0879be, #0EA5E9);
  --ev-translation: light-dark(#6b3fcc, #a28de8);
  --ev-counterexample: light-dark(#b52020, #DC2626);
  --ev-dependency: light-dark(#64748b, #94A3B8);
  --ev-dependency-bg: light-dark(#506275, #64748B);
  --ev-axiom-alarm: light-dark(#cc3333, #EF4444);
  --ev-pattern: light-dark(#0f9488, #14B8A6);
  /* Session 614: a mind updating (surprise) + a search made visible (deadend) */
  --ev-surprise: light-dark(#a21caf, #D946EF);
  --ev-deadend: light-dark(#7c6f64, #A8998A);
  --error-msg: light-dark(#9b1a1a, #b91c1c);

  /* Detail link badge colors */
  --badge-paper-bg: light-dark(#d6e4f1, #1a2a3a);
  --badge-paper-text: light-dark(#3b5fcc, #a28de8);
  --badge-wiki-bg: light-dark(#d6efd6, #1a2a1a);
  --badge-wiki-text: light-dark(#3a8a3a, #6bbd6b);
  --badge-mathlib-bg: light-dark(#ead6f0, #2a1a2a);
  --badge-mathlib-text: light-dark(#6b3fcc, #a28de8);
  --badge-lean-bg: light-dark(#f0ead6, #2a2a1a);
  --badge-lean-text: light-dark(#9a8832, #dbbb5b);
  --badge-textbook-bg: light-dark(#ead6f0, #2a1a2a);
  --badge-textbook-text: light-dark(#6b3fcc, #a28de8);
  --badge-experiment-bg: light-dark(#d6efd6, #1a2a1a);
  --badge-experiment-text: light-dark(#3a8a3a, #6bbd6b);
  --badge-open-bg: light-dark(#f0ead6, #2a2a1a);
  --badge-open-text: light-dark(#9a8832, #dbbb5b);

  /* Misc accent colors */
  --ant-cargo: light-dark(#6b3fcc, #a28de8);
  --sysmetrics-module-text: light-dark(#5d49a8, #a08be4);
  --code-block-bg: light-dark(#f1f3f5, #0a0a0a);

  /* Graph animation colors */
  --particle-color: light-dark(#177a5b, #1D9E75);
  --heat-glow: light-dark(#cc8800, #ffaa00);

  /* Trust / confidence gradient (viridis-inspired) — per D-04 */
  --trust-kernel:    light-dark(#30305a, #5c5cb8);   /* deep indigo -- L0 verified kernel */
  --trust-mathlib:   light-dark(#1a6e6e, #2aa198);   /* teal -- L1 Mathlib-derived */
  --trust-proved:    light-dark(#4a8c3f, #73c055);   /* yellow-green -- L2-L5 proved */
  --trust-sorry:     light-dark(#b8860b, #daa520);   /* goldenrod/amber -- sorry with strategy */
  --trust-unplanned: light-dark(#b33a3a, #e05252);   /* crimson -- sorry no strategy */
  --trust-poisoned:  light-dark(#6b1a1a, #8b2252);   /* dark red/maroon -- contagion */

  /* Non-color theme-dependent values */
  --modal-shadow: 0 24px 80px rgba(0,0,0,0.32);
  --overlay-bg: light-dark(#142b3066, #071014b8);

  /* === Design tokens (session-of-audit) ===
     Reference these in all NEW code. Existing magic-number paddings/sizes
     are tracked but not mass-rewritten — too risky on a ~16K LOC template. */
  --space-0: 0;
  --space-1: 4px;
  --space-2: 8px;
  --space-3: 12px;
  --space-4: 16px;
  --space-5: 24px;
  --space-6: 32px;
  --space-7: 48px;

  --bp-phone: 599px;     /* below: phone layout */
  --bp-tablet: 1023px;   /* below: tablet layout (no SVG graph yet) */

  --font-ui: 'Source Sans 3', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
  --font-reading: 'Crimson Pro', Georgia, 'Times New Roman', serif;
  --font-mono: 'JetBrains Mono', 'SF Mono', Consolas, monospace;
  --mono: var(--font-mono);
  --fs-xs: 12px;
  --fs-sm: 13px;
  --fs-md: 15px;
  --fs-lg: 17px;
  --fs-xl: 20px;
  --fs-h2: 28px;
  --fs-h1: clamp(32px, 3.2vw, 46px);

  --radius-sm: 6px;
  --radius-md: 10px;
  --radius-lg: 16px;
  --radius-pill: 999px;
  --control-height: 36px;
  --control-touch: 44px;
  --reading-width: 70ch;
  --shadow-sm: 0 1px 3px light-dark(#142b3009, #00000020);
  --shadow-popover: 0 14px 48px light-dark(#142b3024, #00000055);
  --motion-fast: 140ms;
  --motion-ease: cubic-bezier(.2,.7,.3,1);

  /* Semantic role aliases — prefer these over the raw hue names */
  --accent: var(--cyan);
  --accent-soft: color-mix(in srgb, var(--accent) 9%, var(--bg1));
  --focus-ring: var(--accent);
  --success: var(--green);
  --warning: var(--amber);
  --danger: var(--red);
  --info: var(--blue);

  /* === Proof Atlas (/atlas) tokens ===
     The atlas stage is always dark (additive glow needs it); its chrome
     follows the theme. Region hues are muted and DISTINCT from the status
     colours: red/amber stay reserved for axioms, open sorrys and trust
     levels, so no continent may borrow them. Read at runtime by
     dashboard/src/atlas/palette.js via getComputedStyle — never hex in
     shaders. */
  --atlas-stage: #0d0d0d;
  --atlas-pure: light-dark(#e2c98a, #ffe9b0);      /* kernel-pure: warm white-gold */
  --atlas-region-0:  light-dark(#3a6ea5, #5b8fd6);  /* steel blue    — operators */
  --atlas-region-1:  light-dark(#2f7f86, #3fa9b1);  /* teal          — spectral road */
  --atlas-region-2:  light-dark(#6a4fb3, #8f78d8);  /* violet        — QFT */
  --atlas-region-3:  light-dark(#a24f8f, #cf74bd);  /* orchid        — summits */
  --atlas-region-4:  light-dark(#3f7d5a, #5fae7f);  /* moss green    — geometry */
  --atlas-region-5:  light-dark(#7a6a2f, #b3a04a);  /* olive gold    — symmetry */
  --atlas-region-6:  light-dark(#2f6f9e, #4c9bd1);  /* azure         — quantum */
  --atlas-region-7:  light-dark(#3d8a7a, #62b8a5);  /* sea green     — validation */
  --atlas-region-8:  light-dark(#5a5aa8, #8080d0);  /* indigo        — spacetime */
  --atlas-region-9:  light-dark(#2d8a8a, #45b5b5);  /* cyan-teal     — computation */
  --atlas-region-10: light-dark(#8a4c7a, #b56ea3);  /* mauve         — information */
  --atlas-region-11: light-dark(#5b6b9a, #8a9ad0);  /* periwinkle    — mind */
  --atlas-region-12: light-dark(#6d6d6d, #8c8c8c);  /* neutral grey  — scaffolding */
  /* Proof Atlas — the empirical layer (s888). One sea-green hue stepping toward the stage:
     bright = a tight test (DISCRIMINATING), dim = room to spare (NON_DISCRIMINATING); null =
     could not have failed by construction (opaque grey-green — hollow is a permanent sorry).
     No green: red/green collide under CVD and red is a STATUS colour. Verdict colours ride
     the existing --purple / --red / --text3 tokens, always beside a mark and a word. */
  --atlas-emp-1:     light-dark(#2f8f78, #7fe0c8);  /* discriminating — the test could have failed */
  --atlas-emp-2:     light-dark(#3d8a7a, #62b8a5);  /* weak — 1 to 6 decades of room (= the continent hue) */
  --atlas-emp-3:     light-dark(#4f7d72, #3a7a6c);  /* non-discriminating — more than 6 decades */
  --atlas-emp-null:  light-dark(#6b7a76, #4a5c58);  /* by construction: self-banded / zero width / definitional */
  --atlas-emp-datum: light-dark(#0e7490, #5ed3ea);  /* a cited datum record */
  --atlas-emp-flood: light-dark(#8fd9c6, #b8fff0);  /* the evidence flood wavefront */

  /* === Proof Atlas — BLUEPRINT stage (?stage=blueprint) ===
     A second stage style beside the dark galaxy: cyanotype ground, pale
     linework, drafting ink. FLAT values, not light-dark() pairs — the
     blueprint is one look in both page themes (a cyanotype has no light
     mode). Read by dashboard/src/atlas/palette.js the same way the galaxy
     tokens are; never hex in shaders. Historical basis: Prussian-blue
     ground with white lines (Herschel's cyanotype process). */
  --atlas-bp-ground:     #0B2B4A;   /* stage background */
  --atlas-bp-ground-2:   #09223C;   /* vignette / outside the neatline */
  --atlas-bp-grid-minor: rgba(232,241,248,0.06);  /* 24 px backdrop grid */
  --atlas-bp-grid-major: rgba(232,241,248,0.11);  /* 120 px backdrop grid */
  --atlas-bp-line:       #E8F1F8;   /* object lines, neatline, frame */
  --atlas-bp-line-2:     rgba(232,241,248,0.55);  /* dimension / extension / leader */
  --atlas-bp-line-3:     rgba(232,241,248,0.30);  /* hidden / ghost / hatching */
  --atlas-bp-ink:        #F2F7FB;   /* primary type */
  --atlas-bp-ink-2:      rgba(242,247,251,0.72);  /* secondary type, glosses */
  --atlas-bp-ink-3:      rgba(242,247,251,0.45);  /* tertiary, counts, zone letters */
  --atlas-bp-pure:       #FFE9A8;   /* kernel-pure — warm gold survives on blue */
  --atlas-bp-amber:      #F5A93C;   /* carries-axiom (nudged off leanblueprint's orange) */
  --atlas-bp-ember:      #FF7A4D;   /* sorry-open */
  --atlas-bp-red:        #FF5C5C;   /* axiom / permanent sorry */
  --atlas-bp-frontier:   #7FD8FF;   /* every prerequisite already proved */
  --atlas-bp-bedrock:    rgba(232,241,248,0.85);  /* Mathlib stars / plates */
  --atlas-bp-panel:      rgba(9,34,60,0.90);      /* margin chrome ground */
  --atlas-bp-panel-2:    rgba(11,43,74,0.72);     /* margin chrome inner rows */
  /* the empirical layer on the cyanotype (flat, like the rest of the blueprint family) */
  --atlas-bp-emp-1:      #9FF0DC;   /* discriminating */
  --atlas-bp-emp-2:      #62C9B0;   /* weak */
  --atlas-bp-emp-3:      #3E8F7E;   /* non-discriminating */
  --atlas-bp-emp-null:   #4A7A72;   /* by construction */
  --atlas-bp-emp-datum:  #8FE3FF;   /* a cited datum record */
  --atlas-bp-emp-flood:  #D6FFF4;   /* the evidence flood */
  --atlas-bp-emp-purple: #C9B8FF;   /* proved outside a band */
}

/* Manual override selectors */
html[data-theme="dark"]  { color-scheme: dark; }
html[data-theme="light"] { color-scheme: light; }

/* Light-mode non-color overrides (light-dark() only supports color values) */
html[data-theme="light"] {
  --modal-shadow: 0 4px 16px rgba(0,0,0,0.12);
  --overlay-bg: rgba(0,0,0,0.4);
}
@media (prefers-color-scheme: light) {
  :root:not([data-theme="dark"]) {
    --modal-shadow: 0 4px 16px rgba(0,0,0,0.12);
    --overlay-bg: rgba(0,0,0,0.4);
  }
}
`;
