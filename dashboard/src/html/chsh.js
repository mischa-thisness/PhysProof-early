// /chsh standalone page — playable Bell-test widget.
//
// The first hands-on physics surface on the dashboard. Renders the object that
// `PhysProof/Physics/Quantum/BellTheorem.lean` proves about: four measurement
// angles, the CHSH statistic S, classical bound |S| ≤ 2, Tsirelson bound
// |S| ≤ 2√2, and the quantum violation at optimal angles.
//
// Math anchors (never invent a formula beyond these):
//   - Quantum correlation E(a,b) = -cos(a - b)  (BellTheorem.lean:291)
//   - Saturating LHV E_LHV(a,b) = -1 + (2/π) * |(a - b) wrapped to (-π, π]|
//   - Optimal angles a0=0, a1=π/2, b0=π/4, b1=-π/4  (BellTheorem.lean:299)
//
// The page is pure client-side; no new deps; KaTeX from the same jsDelivr pins
// used by /glossary. No gamification, no simulation of photons/loopholes, no
// arbitrary pure states. Only the singlet.
export const CHSH_HTML = `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>CHSH — a Bell inequality you can break — PhysProof</title>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/katex.min.css" integrity="sha384-zh0CIslj+VczCZtlzBcjt5ppRcsAmDnRem7ESsYwWwg3m/OaJ2l4x7YBZl9Kxxib" crossorigin="anonymous">
<style>
  /* Palette derives from the site THEME_CSS tokens injected by the satellite
     chrome (satellite-chrome.js); the hex fallbacks reproduce the page's
     original dark palette when the chrome is absent (tests, iframes). The
     sat- prefix avoids colliding with the injected token names (--bg2 here
     would otherwise shadow the theme's own --bg2 for the whole document). */
  :root {
    --sat-bg2: var(--bg1, #15161d); --sat-bg3: var(--bg2, #1b1d27);
    --fg: var(--text, #e6e6e6); --fg-dim: var(--text-dim, #aaa); --fg-mute: var(--text-muted, #777);
    --accent: var(--purple, #a28de8); --accent2: var(--cyan, #7ad7f0);
    --rule: var(--border, #2a2b35);
    --ok: var(--green, #6dd58c); --warn: var(--amber, #e2b06c); --bad: var(--red, #e26c7a);
  }
  html { background: var(--bg, #0c0d12); color: var(--fg); }
  body {
    font-family: 'JetBrains Mono', 'SF Mono', 'Fira Code', ui-monospace, monospace;
    max-width: 760px; margin: 0 auto; padding: 2.4rem 1.2rem 6rem;
    line-height: 1.68; font-size: 14px;
  }
  a { color: var(--accent); text-decoration: none; border-bottom: 1px dotted var(--accent); }
  a:hover { color: var(--accent2); border-bottom-color: var(--accent2); }
  .back { display: inline-block; margin-bottom: 1.4rem; font-size: 12px; color: var(--fg-dim); border-bottom: 1px dotted var(--fg-dim); }
  .back:hover { color: var(--accent); border-bottom-color: var(--accent); }
  h1 { font-size: 1.55rem; font-weight: 700; letter-spacing: -0.01em; margin: 0 0 0.3rem; color: var(--text-bright, #fff); }
  .hook { color: var(--fg-dim); font-size: 13px; max-width: 680px; margin: 0 0 2rem; line-height: 1.65; }
  .hook strong { color: var(--fg); font-weight: 600; }
  h2 {
    font-size: 11px; font-weight: 600; color: var(--accent); letter-spacing: 0.08em;
    text-transform: uppercase; margin: 2rem 0 0.6rem; padding-bottom: 0.3rem;
    border-bottom: 1px solid var(--rule);
  }
  code { font-family: inherit; background: var(--sat-bg3); padding: 0.08em 0.4em; border-radius: 2px; font-size: 0.92em; color: var(--accent2); }
  .katex { font-size: 1em !important; }

  /* model toggle */
  .model-row { display: flex; gap: 1.4rem; flex-wrap: wrap; padding: 0.4rem 0; font-size: 13px; }
  .model-row label { cursor: pointer; display: inline-flex; align-items: center; gap: 0.45rem; color: var(--fg-dim); }
  .model-row label:hover { color: var(--fg); }
  .model-row input[type="radio"] {
    appearance: none; -webkit-appearance: none; width: 14px; height: 14px; border-radius: 50%;
    border: 1.5px solid var(--fg-mute); background: transparent; margin: 0; cursor: pointer;
    flex-shrink: 0; position: relative; transition: border-color 0.15s;
  }
  .model-row input[type="radio"]:checked { border-color: var(--accent); }
  .model-row input[type="radio"]:checked::after {
    content: ''; position: absolute; inset: 3px; border-radius: 50%; background: var(--accent);
  }
  .model-row input[type="radio"]:focus-visible { outline: 2px solid var(--warn); outline-offset: 2px; }
  .model-row label:has(input:checked) { color: var(--fg); }

  /* angle sliders */
  .slider-row {
    display: grid;
    grid-template-columns: 32px 1fr 90px 64px 68px;
    align-items: center;
    gap: 0.75rem;
    padding: 0.5rem 0;
    font-size: 12px;
  }
  .slider-row .lbl { font-weight: 700; color: var(--accent2); font-size: 13px; }
  .slider-row .rad { color: var(--fg-dim); font-variant-numeric: tabular-nums; }
  .slider-row .deg { color: var(--fg-mute); font-variant-numeric: tabular-nums; text-align: right; }
  .slider-row .chip {
    font-size: 10px; padding: 2px 6px; border-radius: 3px;
    background: color-mix(in srgb, var(--ok) 14%, transparent); color: var(--ok); text-align: center;
    letter-spacing: 0.04em; text-transform: lowercase;
    opacity: 0; transition: opacity 0.12s;
  }
  .slider-row .chip.on { opacity: 1; }
  input[type="range"] {
    appearance: none; -webkit-appearance: none;
    width: 100%; height: 4px; background: var(--sat-bg3); border-radius: 2px;
    outline: none; cursor: ew-resize;
  }
  input[type="range"]::-webkit-slider-thumb {
    appearance: none; -webkit-appearance: none;
    width: 14px; height: 14px; border-radius: 50%;
    background: var(--accent); border: 2px solid var(--bg);
    cursor: ew-resize; box-shadow: 0 0 0 1px var(--accent);
    transition: transform 0.1s;
  }
  input[type="range"]::-moz-range-thumb {
    width: 14px; height: 14px; border-radius: 50%;
    background: var(--accent); border: 2px solid var(--bg);
    cursor: ew-resize; box-shadow: 0 0 0 1px var(--accent);
  }
  input[type="range"]:focus-visible::-webkit-slider-thumb { box-shadow: 0 0 0 2px var(--warn); }
  input[type="range"]:focus-visible::-moz-range-thumb { box-shadow: 0 0 0 2px var(--warn); }
  input[type="range"]:active::-webkit-slider-thumb { transform: scale(1.15); }

  .btn-row { margin-top: 1rem; display: flex; gap: 0.6rem; flex-wrap: wrap; }
  button.action {
    font-family: inherit; font-size: 11px; letter-spacing: 0.04em;
    background: var(--sat-bg2); color: var(--fg-dim);
    border: 1px solid var(--rule); border-radius: 3px;
    padding: 6px 12px; cursor: pointer; transition: all 0.12s;
  }
  button.action:hover { color: var(--fg); border-color: var(--accent); }
  button.action:focus-visible { outline: 2px solid var(--warn); outline-offset: 2px; }
  button.action.primary { border-color: var(--accent); color: var(--accent); }
  button.action.primary:hover { background: color-mix(in srgb, var(--accent) 8%, transparent); color: var(--fg); }

  /* S readout */
  .s-card {
    background: var(--sat-bg2); border-radius: 4px;
    padding: 1.1rem 1.2rem; margin-top: 0.4rem;
  }
  .s-big {
    font-size: 34px; font-weight: 700; letter-spacing: -0.02em;
    font-variant-numeric: tabular-nums; color: var(--ok);
    transition: color 0.15s;
    line-height: 1.1;
  }
  .s-label { font-size: 12px; color: var(--fg-dim); margin-top: 2px; min-height: 1.2em; }
  .gauge-wrap { margin: 1rem 0 0.3rem; position: relative; }
  .gauge-track { position: relative; height: 10px; background: var(--sat-bg3); border-radius: 2px; overflow: hidden; }
  .gauge-fill {
    position: absolute; top: 0; left: 0; height: 100%;
    background: var(--ok); border-radius: 2px;
    transition: width 0.18s, background 0.15s;
  }
  .gauge-ticks { position: relative; height: 16px; margin-top: 4px; font-size: 10px; color: var(--fg-mute); }
  .gauge-tick { position: absolute; transform: translateX(-50%); text-align: center; }
  .gauge-tick .tick-mark {
    display: block; width: 1px; height: 6px; background: var(--fg-mute);
    margin: -13px auto 2px; opacity: 0.7;
  }
  .gauge-tick.classical .tick-mark { background: var(--ok); opacity: 0.9; }
  .gauge-tick.tsirelson .tick-mark { background: var(--warn); opacity: 0.9; }
  .bounds { margin-top: 0.9rem; display: flex; justify-content: space-between; font-size: 11px; color: var(--fg-mute); gap: 1rem; flex-wrap: wrap; }
  .bounds span { white-space: nowrap; }
  .bounds .bound-cl { color: var(--ok); }
  .bounds .bound-ts { color: var(--warn); }

  /* correlation table */
  table.corr {
    border-collapse: collapse; margin: 0.4rem 0 0.8rem;
    font-size: 13px; font-variant-numeric: tabular-nums;
  }
  table.corr th, table.corr td {
    padding: 0.45rem 0.9rem; border: 1px solid var(--rule); text-align: center; min-width: 78px;
  }
  table.corr th { color: var(--accent2); font-weight: 700; background: var(--sat-bg2); }
  table.corr td { background: var(--sat-bg3); color: var(--fg); }
  .s-formula {
    font-size: 13px; color: var(--fg-dim); margin-top: 0.6rem;
    padding: 0.5rem 0.8rem; background: var(--sat-bg3); border-radius: 3px;
    overflow-x: auto; white-space: nowrap;
  }
  .s-formula strong { color: var(--fg); font-weight: 600; }
  .s-calc {
    font-size: 12px; color: var(--fg-mute); margin-top: 0.4rem;
    font-variant-numeric: tabular-nums;
  }

  /* what-is-this card */
  .what-card {
    background: var(--sat-bg2); border-left: 3px solid var(--accent);
    padding: 1rem 1.2rem; margin-top: 1rem; border-radius: 0 4px 4px 0;
  }
  .what-card p { margin: 0.4rem 0 0.7rem; color: var(--fg); font-size: 12.5px; line-height: 1.65; }
  .what-card ul { padding-left: 1.1rem; margin: 0.5rem 0 0; font-size: 12px; }
  .what-card li { margin: 0.28rem 0; color: var(--fg-dim); }
  .what-card li a { color: var(--accent2); border-bottom-color: var(--accent2); }
  .what-card code { font-size: 0.88em; }

  /* analyzer dial */
  .dial-flex { display: flex; gap: 1.4rem; align-items: center; flex-wrap: wrap; margin-top: 1.2rem; }
  .dial-flex svg { flex: 0 0 auto; }
  .dial-note { flex: 1 1 260px; font-size: 12px; color: var(--fg-dim); margin: 0; line-height: 1.6; }

  /* S-vs-theta curve */
  .curve-card { background: var(--sat-bg2); border-radius: 4px; padding: 1rem 1.2rem; margin-top: 0.4rem; }
  .curve-card svg { width: 100%; height: auto; display: block; }
  .curve-note { font-size: 12px; color: var(--fg-dim); margin: 0.7rem 0 0; line-height: 1.6; }

  /* provenance chips */
  .trust-row { display: flex; flex-direction: column; gap: 0.35rem; margin: 0 0 1.8rem; font-size: 11.5px; color: var(--fg-dim); }
  .trust-row > div { display: flex; gap: 0.6rem; align-items: baseline; flex-wrap: wrap; }
  .tchip { font-size: 9px; letter-spacing: 0.07em; padding: 1px 7px; border-radius: 8px; border: 1px solid; white-space: nowrap; flex-shrink: 0; }
  .tchip.kernel { color: var(--ok); border-color: var(--ok); }
  .tchip.closed { color: var(--accent2); border-color: var(--accent2); }
  .tchip.measured { color: var(--accent); border-color: var(--accent); }

  /* plain-language gloss */
  .plg { background: color-mix(in srgb, var(--accent2) 6%, var(--sat-bg2)); border: 1px solid color-mix(in srgb, var(--accent2) 25%, transparent); border-radius: 4px; padding: 0.8rem 1.1rem; margin-top: 2rem; font-size: 12px; color: var(--fg-dim); line-height: 1.65; }
  .plg strong { color: var(--accent2); font-size: 10px; text-transform: uppercase; letter-spacing: 0.06em; }
  .plg .conf { color: var(--fg-mute); }

  .footer-note { margin-top: 2.4rem; padding-top: 1rem; border-top: 1px solid var(--rule); color: var(--fg-mute); font-size: 11px; font-style: italic; }

  /* reduced motion */
  @media (prefers-reduced-motion: reduce) {
    .gauge-fill, .s-big, input[type="range"]::-webkit-slider-thumb { transition: none; }
  }

  /* compact-type floor: no HTML text below 11px on phone/tablet widths
     (mobile-audit hard gate; same rule as the /sorrys dossier, P5.2b) */
  @media (max-width: 1023px) {
    .tchip { font-size: 11px; }
    .slider-row .chip { font-size: 11px; }
    .gauge-ticks { font-size: 11px; }
    .plg strong { font-size: 11px; }
    code { font-size: 11px; }
    .what-card code { font-size: 11px; }
  }

  /* mobile tightening */
  @media (max-width: 520px) {
    body { padding: 1.6rem 0.9rem 4rem; }
    /* Correlation table: 5 columns x 78px min-width overflowed 320-360px phones.
       Scroll it horizontally and tighten cells. (mobile-audit P1) */
    table.corr { display: block; overflow-x: auto; -webkit-overflow-scrolling: touch; white-space: nowrap; max-width: 100%; }
    table.corr th, table.corr td { min-width: 54px; padding: 0.4rem 0.5rem; }
    .slider-row {
      grid-template-columns: 28px 1fr 70px;
      grid-template-areas:
        "lbl slider rad"
        "lbl slider deg"
        "chip chip chip";
      row-gap: 2px;
    }
    .slider-row .lbl { grid-area: lbl; }
    .slider-row input { grid-area: slider; }
    .slider-row .rad { grid-area: rad; }
    .slider-row .deg { grid-area: deg; }
    .slider-row .chip { grid-area: chip; margin-top: 4px; width: fit-content; }
    .s-big { font-size: 28px; }
  }
  [data-lean-decl] { transition: box-shadow 0.14s, outline-color 0.14s, background 0.14s; border-radius: 3px; cursor: pointer; }
  [data-lean-decl].is-lean-pinned { outline: 2px solid var(--accent2); outline-offset: 2px; background: color-mix(in srgb, var(--accent2) 15%, transparent); box-shadow: 0 0 0 3px rgba(122, 215, 240, 0.16); }
</style>
</head>
<body>
<a class="back" href="/">← Back to dashboard</a>
<h1>CHSH: the inequality a quantum state can break</h1>
<p class="hook">
  Alice and Bob each pick one of two measurement angles on a shared entangled pair.
  Every pair of choices gives a correlation. Add three, subtract the fourth —
  that number is <strong>S</strong>. No <a href="/glossary#chsh" target="_blank">local hidden-variable</a>
  theory can push <strong>|S| past 2</strong>. Quantum mechanics, measured on
  the <a href="https://en.wikipedia.org/wiki/Singlet_state" target="_blank" rel="noopener">singlet state</a>,
  reaches <strong>2√2 ≈ 2.828</strong> — <a href="https://en.wikipedia.org/wiki/Tsirelson%27s_bound" target="_blank" rel="noopener">Tsirelson’s ceiling</a>.
  Drag the sliders below to feel it.
</p>

<div class="trust-row" aria-label="Provenance of everything on this page">
  <div><span class="tchip kernel">KERNEL-CHECKED</span><span>the three bounds — <code data-lean-decl="chsh_inequality" tabindex="0">chsh_inequality</code>, <code data-lean-decl="tsirelson_bound" tabindex="0">tsirelson_bound</code>, <code data-lean-decl="quantum_violates_chsh" tabindex="0">quantum_violates_chsh</code> — sorry-free in <code>PhysProof/Physics/Quantum/BellTheorem.lean</code></span></div>
  <div><span class="tchip closed">CLOSED FORM</span><span>everything the sliders show — two textbook correlation formulas evaluated live, no simulation, no fit</span></div>
  <div><span class="tchip measured">MEASURED</span><span>Storz 2023, <span data-lean-decl="CHSHLoopholeFreeTest" tabindex="0">S = 2.0747 ± 0.0033</span> (Nature 617, 265) — encoded in <code data-lean-decl="CHSHLoopholeFreeTest" tabindex="0">PhysProof/Validation/ParticlePhysics/CHSHLoopholeFreeTest.lean</code></span></div>
</div>

<h2>Model</h2>
<div class="model-row" role="radiogroup" aria-label="Correlation model">
  <label><input type="radio" name="model" value="quantum" checked> quantum (singlet state)</label>
  <label><input type="radio" name="model" value="classical"> classical (local hidden variable)</label>
</div>

<h2>Angles</h2>
<div class="slider-row">
  <span class="lbl" aria-hidden="true">a₀</span>
  <input type="range" id="a0" min="-3.14159265" max="3.14159265" step="0.01" value="0"
         aria-label="Alice angle 0" aria-valuemin="-3.14" aria-valuemax="3.14">
  <span class="rad" id="a0-rad"></span>
  <span class="deg" id="a0-deg"></span>
  <span class="chip" id="a0-chip">optimal</span>
</div>
<div class="slider-row">
  <span class="lbl" aria-hidden="true">a₁</span>
  <input type="range" id="a1" min="-3.14159265" max="3.14159265" step="0.01" value="1.57079633"
         aria-label="Alice angle 1" aria-valuemin="-3.14" aria-valuemax="3.14">
  <span class="rad" id="a1-rad"></span>
  <span class="deg" id="a1-deg"></span>
  <span class="chip" id="a1-chip">optimal</span>
</div>
<div class="slider-row">
  <span class="lbl" aria-hidden="true">b₀</span>
  <input type="range" id="b0" min="-3.14159265" max="3.14159265" step="0.01" value="0.78539816"
         aria-label="Bob angle 0" aria-valuemin="-3.14" aria-valuemax="3.14">
  <span class="rad" id="b0-rad"></span>
  <span class="deg" id="b0-deg"></span>
  <span class="chip" id="b0-chip">optimal</span>
</div>
<div class="slider-row">
  <span class="lbl" aria-hidden="true">b₁</span>
  <input type="range" id="b1" min="-3.14159265" max="3.14159265" step="0.01" value="-0.78539816"
         aria-label="Bob angle 1" aria-valuemin="-3.14" aria-valuemax="3.14">
  <span class="rad" id="b1-rad"></span>
  <span class="deg" id="b1-deg"></span>
  <span class="chip" id="b1-chip">optimal</span>
</div>
<div class="btn-row">
  <button class="action primary" id="btn-optimal" type="button">snap to CHSH optimum</button>
  <button class="action" id="btn-align" type="button">align all (all angles = 0)</button>
  <button class="action" id="btn-randomize" type="button">randomize</button>
</div>

<div class="dial-flex">
  <svg id="dial" width="220" height="190" viewBox="0 0 220 190" role="img" aria-label="All four analyzer angles drawn as needles on one dial">
    <circle cx="100" cy="95" r="70" fill="none" stroke="var(--rule)" stroke-width="1"/>
    <line x1="30" y1="95" x2="170" y2="95" stroke="var(--rule)" stroke-width="0.6" stroke-dasharray="2 3"/>
    <line x1="100" y1="25" x2="100" y2="165" stroke="var(--rule)" stroke-width="0.6" stroke-dasharray="2 3"/>
    <text x="174" y="98" font-size="9" fill="var(--fg-mute)">0</text>
    <text x="93" y="20" font-size="9" fill="var(--fg-mute)">π/2</text>
    <line id="ndl-a0" x1="100" y1="95" x2="170" y2="95" stroke="var(--accent2)" stroke-width="2"/>
    <line id="ndl-a1" x1="100" y1="95" x2="170" y2="95" stroke="var(--accent2)" stroke-width="2" stroke-dasharray="5 3"/>
    <line id="ndl-b0" x1="100" y1="95" x2="170" y2="95" stroke="var(--warn)" stroke-width="2"/>
    <line id="ndl-b1" x1="100" y1="95" x2="170" y2="95" stroke="var(--warn)" stroke-width="2" stroke-dasharray="5 3"/>
    <text id="lblndl-a0" font-size="10" fill="var(--accent2)">a₀</text>
    <text id="lblndl-a1" font-size="10" fill="var(--accent2)">a₁</text>
    <text id="lblndl-b0" font-size="10" fill="var(--warn)">b₀</text>
    <text id="lblndl-b1" font-size="10" fill="var(--warn)">b₁</text>
  </svg>
  <p class="dial-note">All four analyzer directions on one dial — Alice cyan, Bob amber, solid vs dashed telling the 0-setting from the 1-setting. The correlations depend only on the <em>gaps</em> between needles: at the optimum the four directions fan out in equal π/4 steps, and no relabeling of a hidden ledger can match all four gaps at once.</p>
</div>

<h2>S</h2>
<div class="s-card">
  <div class="s-big" id="chsh-S" data-lean-decl="quantum_violates_chsh" tabindex="0" title="Lean: quantum_violates_chsh">2.828</div>
  <div class="s-label" id="s-label">quantum, at Tsirelson bound</div>
  <div class="gauge-wrap" aria-hidden="true">
    <div class="gauge-track">
      <div class="gauge-fill" id="gauge-fill" data-lean-decl="quantum_violates_chsh"></div>
    </div>
    <div class="gauge-ticks">
      <span class="gauge-tick classical" style="left: 66.67%" data-lean-decl="chsh_inequality"><span class="tick-mark"></span>S = 2</span>
      <span class="gauge-tick tsirelson" style="left: 94.28%" data-lean-decl="tsirelson_bound"><span class="tick-mark"></span>2√2</span>
      <span class="gauge-tick" style="left: 100%"><span class="tick-mark"></span>3</span>
    </div>
  </div>
  <div class="bounds">
    <span class="bound-cl" data-lean-decl="chsh_inequality" tabindex="0">classical: |S| ≤ 2</span>
    <span class="bound-ts" data-lean-decl="tsirelson_bound" tabindex="0">Tsirelson: |S| ≤ 2√2</span>
  </div>
</div>

<h2>Correlation table</h2>
<table class="corr" aria-label="Pairwise correlations E(ai, bj)">
  <thead>
    <tr><th></th><th>b₀</th><th>b₁</th></tr>
  </thead>
  <tbody>
    <tr><th>a₀</th><td id="E00"></td><td id="E01"></td></tr>
    <tr><th>a₁</th><td id="E10"></td><td id="E11"></td></tr>
  </tbody>
</table>
<div class="s-formula">
  <strong data-lean-decl="chsh_inequality" tabindex="0" title="Lean: chsh_inequality">S</strong> = |<span data-lean-decl="quantumCorrelation_singlet" tabindex="0" title="Lean: quantumCorrelation_singlet">⟨a₀ b₀⟩ + ⟨a₀ b₁⟩ + ⟨a₁ b₀⟩ − ⟨a₁ b₁⟩</span>|
</div>
<div class="s-calc" id="s-calc"></div>

<h2>The curve behind the game</h2>
<div class="curve-card">
  <svg id="scurve" viewBox="0 0 640 300" role="img" aria-label="S versus sweep angle theta for the quantum and best classical models, with the Storz 2023 measured point"></svg>
  <p class="curve-note">Sweep one knob instead of four: the family <em>a₀ = 0, a₁ = 2θ, b₀ = θ, b₁ = −θ</em>. The quantum curve arcs through the shaded window and touches 2√2 exactly at θ = π/4; the best local-hidden-variable strategy pegs flat at S = 2 and never enters. The measured point is <strong>Storz 2023</strong> (loophole-free, superconducting circuits, ~1.07 million trials): S = 2.0747 ± 0.0033 — the error bar is smaller than the marker, 22σ above the classical ceiling. Both curves are computed with the same two formulas the sliders use. Set <em>a₀ = 0, a₁ = 2·b₀, b₁ = −b₀</em> and drag b₀ to ride the curve; anywhere else your S shows as the dotted line.</p>
</div>

<h2>What is this?</h2>
<div class="what-card">
  <p>
    In PhysProof, all three bounds live in
    <code>PhysProof/Physics/Quantum/BellTheorem.lean</code> — <strong>sorry-free</strong>,
    typechecked by the Lean kernel. The classical ceiling is
    <code data-lean-decl="chsh_inequality" tabindex="0">chsh_inequality</code>; the quantum violation at the angles above is
    <code data-lean-decl="quantum_violates_chsh" tabindex="0">quantum_violates_chsh</code>; Tsirelson’s ceiling is
    <code data-lean-decl="tsirelson_bound" tabindex="0">tsirelson_bound</code>. Every <a href="https://en.wikipedia.org/wiki/Bell_test_experiments" target="_blank" rel="noopener">loophole-free
    experiment</a> since Hensen 2015 measures <strong>S &gt; 2</strong>. That rules out
    any local hidden-variable account of <a href="/glossary#chsh" target="_blank">quantum correlations</a>
    — including, crucially, any reading of Wheeler’s “It from Bit”
    in which the “bit” is a pre-existing classical label. The bit is a
    measurement outcome, not a hidden tag.
  </p>
  <ul>
    <li>Lean source ·
      <a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/main/item/PhysProof/Physics/Quantum/BellTheorem.lean" target="_blank" rel="noopener"><code>BellTheorem.lean</code></a>
      — <code data-lean-decl="chsh_inequality" tabindex="0">chsh_inequality</code>, <code data-lean-decl="quantumCorrelation_singlet" tabindex="0">quantumCorrelation_singlet</code>,
      <code data-lean-decl="quantum_violates_chsh" tabindex="0">quantum_violates_chsh</code>, <code data-lean-decl="tsirelson_bound" tabindex="0">tsirelson_bound</code>
      (each name resolves live in the source viewer — line numbers drift, the resolver does not)
    </li>
    <li>Experiments in Lean ·
      <code data-lean-decl="CHSHLoopholeFreeTest" tabindex="0">PhysProof/Validation/ParticlePhysics/CHSHLoopholeFreeTest.lean</code>
      — Hensen, Shalm, Giustina 2015 + Storz 2023 as TestablePredictions, with all four 1σ upper edges proved below 2√2
    </li>
    <li>Glossary ·
      <a href="/glossary#chsh" target="_blank">CHSH</a> ·
      <a href="/glossary#density-matrix" target="_blank">density matrix</a> ·
      <a href="/glossary#quantum-darwinism" target="_blank">quantum Darwinism</a>
    </li>
    <li>Original papers ·
      <a href="https://doi.org/10.1103/PhysicsPhysiqueFizika.1.195" target="_blank" rel="noopener">Bell 1964</a> ·
      <a href="https://doi.org/10.1103/PhysRevLett.23.880" target="_blank" rel="noopener">CHSH 1969</a> ·
      <a href="https://doi.org/10.1007/BF00417500" target="_blank" rel="noopener">Tsirelson 1980</a> ·
      <a href="https://doi.org/10.1038/nature15759" target="_blank" rel="noopener">Hensen 2015 (loophole-free)</a>
    </li>
  </ul>
</div>

<div class="plg"><strong>In plain words</strong> — Alice and Bob play a cooperative game against a bookkeeper: if the world kept a hidden ledger fixing every answer in advance, no strategy on Earth scores above 2. The entangled pair scores 2.828 — not by signaling, but because the ledger never existed. The sliders are an open invitation to find a better classical strategy; the kernel-checked theorem is that you will not. <span class="conf">(Analogy confidence 84/100 — it leaks where “score” hides that S is a sum of four correlations, each estimated over many trials, and where “ledger” compresses the whole space of local hidden-variable models into a single book.)</span></div>

<p class="footer-note">Pure client-side computation from closed-form expressions — no simulation, no RNG except when you press <em>randomize</em>. The quantum correlation $-\\cos(\\theta_a - \\theta_b)$ and the triangle-wave LHV $-1 + (2/\\pi)\\,|\\theta_a - \\theta_b|$ are the only formulas used.</p>

<script src="https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/katex.min.js" integrity="sha384-Rma6DA2IPUwhNxmrB/7S3Tno0YY7sFu9WSYMCuulLhIqYSGZ2gKCJWIqhBWqMQfh" crossorigin="anonymous"><\/script>
<script src="https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/contrib/auto-render.min.js" integrity="sha384-hCXGrW6PitJEwbkoStFjeJxv+fSOOQKOPbJxSfM6G5sWZjAyWhXiTIIAmQqnlLlh" crossorigin="anonymous"><\/script>
<script>
(function() {
  "use strict";

  var PI = Math.PI;
  var TWO_PI = 2 * PI;
  var SQRT2 = Math.sqrt(2);
  var TSIRELSON = 2 * SQRT2;

  // Quantum correlation for singlet state.
  // Matches PhysProof/Physics/Quantum/BellTheorem.lean:291
  //   quantumCorrelation_singlet (theta_a theta_b : R) : R := -(cos (theta_a - theta_b))
  function qmCorr(a, b) {
    return -Math.cos(a - b);
  }

  // Saturating local-hidden-variable model.
  // A(theta, lambda) = sign(cos(theta - lambda))
  // B(theta, lambda) = -A(theta, lambda)    // shared lambda uniform on [0, 2pi]
  // Closed form: E_LHV(a, b) = -1 + (2/pi) * |wrap(a - b)|, wrap to (-pi, pi]
  // This triangle-wave saturates the classical bound |S| = 2 at the
  // CHSH-optimal angles (matching chsh_inequality at BellTheorem.lean:224).
  function lhvCorr(a, b) {
    var d = a - b;
    d = d - TWO_PI * Math.floor((d + PI) / TWO_PI);
    return -1 + (2 / PI) * Math.abs(d);
  }

  function computeS(angles, corrFn) {
    var E00 = corrFn(angles.a0, angles.b0);
    var E01 = corrFn(angles.a0, angles.b1);
    var E10 = corrFn(angles.a1, angles.b0);
    var E11 = corrFn(angles.a1, angles.b1);
    return {
      E00: E00, E01: E01, E10: E10, E11: E11,
      S: Math.abs(E00 + E01 + E10 - E11),
      signed: E00 + E01 + E10 - E11
    };
  }

  // ---- S(θ) curve: the one-parameter family a0=0, a1=2θ, b0=θ, b1=-θ ------
  // Both curves are computed with the SAME correlation functions the sliders
  // use — the plot is the widget, marginalized to one knob. The Storz 2023
  // point is placed at θ = π/4 because the experiment ran the optimal family.
  var CURVE = { W: 640, H: 300, padL: 46, padR: 14, padT: 16, padB: 34 };
  function curveX(theta) { return CURVE.padL + (theta / (PI / 2)) * (CURVE.W - CURVE.padL - CURVE.padR); }
  function curveY(S) { return CURVE.padT + (1 - S / 3) * (CURVE.H - CURVE.padT - CURVE.padB); }
  function familyAngles(theta) { return { a0: 0, a1: 2 * theta, b0: theta, b1: -theta }; }
  var liveLine = null, liveDot = null, liveLbl = null;
  function buildCurve() {
    var svg = document.getElementById("scurve");
    if (!svg) return;
    var NS = "http://www.w3.org/2000/svg";
    function el(tag, attrs, txt) {
      var e = document.createElementNS(NS, tag);
      for (var k in attrs) e.setAttribute(k, attrs[k]);
      if (txt) e.textContent = txt;
      svg.appendChild(e);
      return e;
    }
    var right = CURVE.W - CURVE.padR;
    // the quantum window: the band classical strategies cannot enter
    el("rect", { x: CURVE.padL, y: curveY(TSIRELSON), width: right - CURVE.padL, height: curveY(2) - curveY(TSIRELSON), fill: "var(--accent)", opacity: "0.07" });
    // axes
    el("line", { x1: CURVE.padL, y1: curveY(0), x2: right, y2: curveY(0), stroke: "var(--rule)" });
    el("line", { x1: CURVE.padL, y1: CURVE.padT, x2: CURVE.padL, y2: curveY(0), stroke: "var(--rule)" });
    [0, 1, 2, 3].forEach(function(s) {
      el("line", { x1: CURVE.padL - 4, y1: curveY(s), x2: CURVE.padL, y2: curveY(s), stroke: "var(--fg-mute)" });
      el("text", { x: CURVE.padL - 8, y: curveY(s) + 3, "font-size": "10", fill: "var(--fg-mute)", "text-anchor": "end" }, String(s));
    });
    [[0, "0"], [PI / 4, "π/4"], [PI / 2, "π/2"]].forEach(function(t) {
      el("line", { x1: curveX(t[0]), y1: curveY(0), x2: curveX(t[0]), y2: curveY(0) + 4, stroke: "var(--fg-mute)" });
      el("text", { x: curveX(t[0]), y: curveY(0) + 16, "font-size": "10", fill: "var(--fg-mute)", "text-anchor": "middle" }, t[1]);
    });
    el("text", { x: (CURVE.padL + right) / 2, y: CURVE.H - 4, "font-size": "10", fill: "var(--fg-mute)", "text-anchor": "middle" }, "θ  (family a₀=0, a₁=2θ, b₀=θ, b₁=−θ)");
    el("text", { x: 12, y: CURVE.padT + 8, "font-size": "10", fill: "var(--fg-mute)" }, "S");
    // the two bounds
    el("line", { x1: CURVE.padL, y1: curveY(2), x2: right, y2: curveY(2), stroke: "var(--ok)", "stroke-dasharray": "5 4", "stroke-width": "1" });
    el("text", { x: right, y: curveY(2) + 12, "font-size": "10", fill: "var(--ok)", "text-anchor": "end" }, "classical |S| ≤ 2");
    el("line", { x1: CURVE.padL, y1: curveY(TSIRELSON), x2: right, y2: curveY(TSIRELSON), stroke: "var(--warn)", "stroke-dasharray": "5 4", "stroke-width": "1" });
    el("text", { x: right, y: curveY(TSIRELSON) - 5, "font-size": "10", fill: "var(--warn)", "text-anchor": "end" }, "Tsirelson 2√2");
    // the curves themselves
    function pathFor(corrFn) {
      var pts = [];
      for (var i = 0; i <= 120; i++) {
        var th = (i / 120) * (PI / 2);
        var r = computeS(familyAngles(th), corrFn);
        pts.push(curveX(th).toFixed(1) + "," + curveY(r.S).toFixed(1));
      }
      return pts.join(" ");
    }
    el("polyline", { points: pathFor(lhvCorr), fill: "none", stroke: "var(--ok)", "stroke-width": "1.6" });
    el("polyline", { points: pathFor(qmCorr), fill: "none", stroke: "var(--accent)", "stroke-width": "2" });
    el("text", { x: curveX(0.34), y: curveY(2.58), "font-size": "10", fill: "var(--accent)" }, "quantum");
    el("text", { x: curveX(0.16), y: curveY(1.78), "font-size": "10", fill: "var(--ok)" }, "best LHV");
    // Storz 2023 (Nature 617, 265) — loophole-free, superconducting circuits
    var sx = curveX(PI / 4), sy = curveY(2.0747);
    el("line", { x1: sx, y1: curveY(2.0747 - 0.0033), x2: sx, y2: curveY(2.0747 + 0.0033), stroke: "var(--accent2)", "stroke-width": "2" });
    el("circle", { cx: sx, cy: sy, r: "4", fill: "var(--accent2)" });
    el("text", { x: sx + 8, y: sy + 4, "font-size": "10", fill: "var(--accent2)" }, "Storz 2023: S = 2.0747 ± 0.0033");
    // live marker: your-S dotted line, plus an on-curve dot when the sliders
    // sit inside the one-parameter family
    liveLine = el("line", { x1: CURVE.padL, y1: curveY(TSIRELSON), x2: right, y2: curveY(TSIRELSON), stroke: "var(--fg-dim)", "stroke-dasharray": "2 4", "stroke-width": "1" });
    liveDot = el("circle", { cx: sx, cy: curveY(TSIRELSON), r: "4.5", fill: "none", stroke: "var(--fg)", "stroke-width": "1.5" });
    liveLbl = el("text", { x: CURVE.padL + 4, y: curveY(TSIRELSON) - 5, "font-size": "10", fill: "var(--fg-dim)" }, "your S");
  }

  function getAngles() {
    return {
      a0: parseFloat(document.getElementById("a0").value),
      a1: parseFloat(document.getElementById("a1").value),
      b0: parseFloat(document.getElementById("b0").value),
      b1: parseFloat(document.getElementById("b1").value)
    };
  }

  function getModel() {
    var r = document.getElementsByName("model");
    for (var i = 0; i < r.length; i++) {
      if (r[i].checked) return r[i].value;
    }
    return "quantum";
  }

  // CHSH-optimal angles. BellTheorem.lean:299 picks these for the singlet.
  var OPTIMAL = { a0: 0, a1: PI / 2, b0: PI / 4, b1: -PI / 4 };

  function isNearOptimal(key, val) {
    // within 0.05 rad (~2.9 degrees)
    return Math.abs(val - OPTIMAL[key]) < 0.05;
  }

  function radToDeg(r) { return r * 180 / PI; }

  // sign-prefix with a minus symbol (not hyphen) for consistent width
  function sgn(x, digits) {
    var v = (+x).toFixed(digits);
    if (v.charAt(0) === "-") return "−" + v.slice(1);
    return "+" + v;
  }

  function render() {
    var ang = getAngles();
    var model = getModel();
    var corr = (model === "quantum") ? qmCorr : lhvCorr;
    var r = computeS(ang, corr);

    ["a0", "a1", "b0", "b1"].forEach(function(k) {
      var v = ang[k];
      var radEl = document.getElementById(k + "-rad");
      var degEl = document.getElementById(k + "-deg");
      var chipEl = document.getElementById(k + "-chip");
      var input = document.getElementById(k);
      var radStr = v.toFixed(3) + " rad";
      var degStr = radToDeg(v).toFixed(1) + "°";
      radEl.textContent = radStr;
      degEl.textContent = degStr;
      input.setAttribute("aria-valuetext", radStr + " (" + degStr + ")");
      if (isNearOptimal(k, v)) chipEl.classList.add("on");
      else chipEl.classList.remove("on");

      // dial needle (math convention: 0 at 3 o'clock, positive counterclockwise)
      var ndl = document.getElementById("ndl-" + k);
      if (ndl) {
        var dcx = 100, dcy = 95, dr = 70;
        ndl.setAttribute("x2", (dcx + dr * Math.cos(v)).toFixed(1));
        ndl.setAttribute("y2", (dcy - dr * Math.sin(v)).toFixed(1));
        var nlbl = document.getElementById("lblndl-" + k);
        if (nlbl) {
          nlbl.setAttribute("x", (dcx + (dr + 13) * Math.cos(v) - 5).toFixed(1));
          nlbl.setAttribute("y", (dcy - (dr + 13) * Math.sin(v) + 4).toFixed(1));
        }
      }
    });

    // S readout colour/label
    var sEl = document.getElementById("chsh-S");
    var lbEl = document.getElementById("s-label");
    sEl.textContent = r.S.toFixed(3);

    var color, label;
    if (r.S > TSIRELSON + 1e-6) {
      color = "var(--bad)";
      label = "anomaly: above Tsirelson bound (check your math)";
    } else if (r.S > 2 + 1e-6) {
      color = "var(--warn)";
      if (Math.abs(r.S - TSIRELSON) < 5e-3) {
        label = (model === "quantum") ? "quantum, at the Tsirelson bound" : "at the Tsirelson bound";
      } else {
        label = "in the quantum window (above classical, below Tsirelson)";
      }
    } else if (r.S > 2 - 1e-6) {
      color = "var(--ok)";
      label = (model === "classical") ? "saturating the classical bound |S| = 2" : "exactly at the classical bound";
    } else {
      color = "var(--ok)";
      label = "within the classical bound |S| ≤ 2";
    }
    sEl.style.color = color;
    lbEl.textContent = label;

    // gauge: 0..3 range, pct = S/3 * 100 (clamped)
    var pct = Math.max(0, Math.min(100, (r.S / 3) * 100));
    var fill = document.getElementById("gauge-fill");
    fill.style.width = pct.toFixed(2) + "%";
    fill.style.background = color;

    // correlation table
    document.getElementById("E00").textContent = sgn(r.E00, 3);
    document.getElementById("E01").textContent = sgn(r.E01, 3);
    document.getElementById("E10").textContent = sgn(r.E10, 3);
    document.getElementById("E11").textContent = sgn(r.E11, 3);

    // calc line: show the signed sum
    var calc =
      "= | " + sgn(r.E00, 3) +
      " " + sgn(r.E01, 3) +
      " " + sgn(r.E10, 3) +
      " − (" + sgn(r.E11, 3) + ") | " +
      "= " + r.S.toFixed(3);
    document.getElementById("s-calc").textContent = calc;

    // live marker on the curve card
    if (liveLine) {
      var yS = curveY(Math.max(0, Math.min(3, r.S)));
      liveLine.setAttribute("y1", yS);
      liveLine.setAttribute("y2", yS);
      liveLbl.setAttribute("y", yS - 5);
      var inFamily = Math.abs(ang.a0) < 0.03 && Math.abs(ang.a1 - 2 * ang.b0) < 0.06 &&
        Math.abs(ang.b1 + ang.b0) < 0.06 && ang.b0 >= -0.01 && ang.b0 <= PI / 2 + 0.01;
      if (inFamily) {
        liveDot.setAttribute("cx", curveX(Math.max(0, Math.min(PI / 2, ang.b0))).toFixed(1));
        liveDot.setAttribute("cy", yS);
        liveDot.setAttribute("visibility", "visible");
      } else {
        liveDot.setAttribute("visibility", "hidden");
      }
    }
  }

  function setAngle(k, v) {
    document.getElementById(k).value = v;
  }

  function setAngles(obj) {
    setAngle("a0", obj.a0);
    setAngle("a1", obj.a1);
    setAngle("b0", obj.b0);
    setAngle("b1", obj.b1);
  }

  // listeners
  ["a0", "a1", "b0", "b1"].forEach(function(k) {
    document.getElementById(k).addEventListener("input", render);
  });
  Array.prototype.forEach.call(document.getElementsByName("model"), function(el) {
    el.addEventListener("change", render);
  });

  document.getElementById("btn-optimal").addEventListener("click", function() {
    setAngles(OPTIMAL);
    render();
  });
  document.getElementById("btn-align").addEventListener("click", function() {
    setAngles({ a0: 0, a1: 0, b0: 0, b1: 0 });
    render();
  });
  document.getElementById("btn-randomize").addEventListener("click", function() {
    setAngles({
      a0: (Math.random() * 2 - 1) * PI,
      a1: (Math.random() * 2 - 1) * PI,
      b0: (Math.random() * 2 - 1) * PI,
      b1: (Math.random() * 2 - 1) * PI
    });
    render();
  });

  // initial render (sliders already carry the optimal defaults from markup)
  buildCurve();
  render();

  // Bidirectional equation-to-kernel term pinning
  function setPinnedDecl(decl) {
    var nodes = document.querySelectorAll("[data-lean-decl]");
    for (var i = 0; i < nodes.length; i++) {
      nodes[i].classList.toggle("is-lean-pinned", Boolean(decl) && nodes[i].getAttribute("data-lean-decl") === decl);
    }
  }
  document.addEventListener("mouseover", function(e) {
    var t = e.target && e.target.closest ? e.target.closest("[data-lean-decl]") : null;
    if (t) setPinnedDecl(t.getAttribute("data-lean-decl"));
  });
  document.addEventListener("mouseout", function(e) {
    var t = e.target && e.target.closest ? e.target.closest("[data-lean-decl]") : null;
    if (t && (!e.relatedTarget || !t.contains(e.relatedTarget))) setPinnedDecl("");
  });
  document.addEventListener("focusin", function(e) {
    var t = e.target && e.target.closest ? e.target.closest("[data-lean-decl]") : null;
    if (t) setPinnedDecl(t.getAttribute("data-lean-decl"));
  });
  document.addEventListener("focusout", function() { setPinnedDecl(""); });

  // KaTeX render for inline math in the footer/hook
  document.addEventListener("DOMContentLoaded", function() {
    if (typeof renderMathInElement === "function") {
      renderMathInElement(document.body, {
        delimiters: [
          { left: "$$", right: "$$", display: true },
          { left: "$",  right: "$",  display: false }
        ],
        throwOnError: false
      });
    }
  });
})();
<\/script>
</body>
</html>`;
