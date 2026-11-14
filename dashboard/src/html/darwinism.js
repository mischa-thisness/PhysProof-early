// /darwinism standalone page — quantum Darwinism plateau explorer.
//
// The second hands-on physics surface on the dashboard (pattern: /chsh).
// Renders the objects the QuantumDarwinism subtree proves about: the
// mutual-information plateau I(S:F), the classical plateau ratio 1, the
// quantum full-environment ceiling ratio 2, minimum sufficient fraction,
// and redundancy R_delta — with a quantum <-> classical (CAS) toggle
// rendering the ClassicalBroadcast divide.
//
// Math anchors (never invent a formula beyond these):
//   - Branching state |psi> = (|0>|E0>^N + |1>|E1>^N)/sqrt(2), overlap
//     s = <E0|E1> in [0,1]. All marginals are rank <= 2, so with the
//     binary entropy h(x) = -x ln x - (1-x) ln(1-x)  (nats):
//       S(rho_S)  = h((1+s^N)/2)
//       S(rho_F)  = h((1+s^m)/2)        for |F| = m   (cross terms killed by <0|1> = 0)
//       S(rho_SF) = h((1+s^(N-m))/2)    (global purity: S_SF = S of the complement)
//       I(S:F)    = S_S + S_F - S_SF
//   - Classical/accessible curve = the Holevo term of the fragment ensemble
//     {1/2, |E0^m>; 1/2, |E1^m>}: chi(m) = S(rho_F) = h((1+s^m)/2)
//     (Zwolak-Zurek conservation I = chi + D; discord D is the quantum excess).
//   - At s = 0 these reproduce the kernel-checked oracles EXACTLY:
//     broadcastQubitSetup (ObjectivityBound.lean): I(empty)=0, I({k})=ln 2,
//     I(univ)=2 ln 2; casBroadcastSetup (ClassicalBroadcast.lean):
//     chi(empty)=0, chi(F != empty)=ln 2. The page self-checks this live.
//   - Redundancy R_delta = 1 / minSufficientFraction, msf = min{ m/N :
//     curve(m) >= (1-delta) * S_S }  (Redundancy.lean; the s=1 and delta>=1
//     corners are the sInf junk cases the Lean hypotheses exclude — the page
//     surfaces them as "degenerate" instead of showing junk).
//
// Series palette validated (dataviz six checks, dark surface): quantum
// #8b6fe0, classical #26a0b8 — CVD dE 9.6, normal 17.9, contrast >= 3:1.
// Pure client-side; no new deps; KaTeX from the same jsDelivr pins as /chsh.
import { THEME_CSS } from '../styles/theme.js';

export const DARWINISM_HTML = `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Quantum Darwinism — watch objectivity emerge — PhysProof</title>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/katex.min.css" integrity="sha384-zh0CIslj+VczCZtlzBcjt5ppRcsAmDnRem7ESsYwWwg3m/OaJ2l4x7YBZl9Kxxib" crossorigin="anonymous">
<style>
${THEME_CSS}
  :root {
    --bg2-card: var(--bg1, #15161d); --bg3-card: var(--bg2, #1b1d27);
    --fg: var(--text, #e6e6e6); --fg-dim: var(--text2, #aaa); --fg-mute: var(--text3, #777);
    --accent2: var(--blue, #7ad7f0);
    --rule: var(--border, #2a2b35);
    --ok: var(--green, #6dd58c); --warn: var(--amber, #e2b06c); --bad: var(--red, #e26c7a);
    --q: var(--purple, #8b6fe0); --c: var(--cyan, #26a0b8);
  }
  html { background: var(--bg, #0c0d12); color: var(--fg); }
  body {
    font-family: var(--font-ui, 'Source Sans 3', system-ui, sans-serif);
    max-width: 820px; margin: 0 auto; padding: 2.4rem 1.2rem 6rem;
    line-height: 1.68; font-size: 14px;
  }
  a { color: var(--accent); text-decoration: none; border-bottom: 1px dotted var(--accent); }
  a:hover { color: var(--accent2); border-bottom-color: var(--accent2); }
  .back { display: inline-block; margin-bottom: 1.4rem; font-size: 12px; color: var(--fg-dim); border-bottom: 1px dotted var(--fg-dim); }
  .back:hover { color: var(--accent); border-bottom-color: var(--accent); }
  h1 { font-size: 1.5rem; font-weight: 700; letter-spacing: -0.01em; margin: 0 0 0.3rem; color: var(--heading-color, var(--fg)); }
  .hook { color: var(--fg-dim); font-size: 13px; max-width: 740px; margin: 0 0 2rem; line-height: 1.65; }
  .hook strong { color: var(--fg); font-weight: 600; }
  h2 {
    font-size: 11px; font-weight: 600; color: var(--accent); letter-spacing: 0.08em;
    text-transform: uppercase; margin: 2rem 0 0.6rem; padding-bottom: 0.3rem;
    border-bottom: 1px solid var(--rule);
  }
  code { font-family: var(--font-mono, 'JetBrains Mono', monospace); background: var(--bg3-card); padding: 0.08em 0.4em; border-radius: 2px; font-size: 0.92em; color: var(--accent2); }
  .katex { font-size: 1em !important; }

  /* mode toggle */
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

  /* sliders */
  .slider-row {
    display: grid;
    grid-template-columns: 150px 1fr 96px;
    align-items: center;
    gap: 0.75rem;
    padding: 0.5rem 0;
    font-size: 12px;
  }
  .slider-row .lbl { font-weight: 700; color: var(--accent2); font-size: 12.5px; }
  .slider-row .val { color: var(--fg-dim); font-variant-numeric: tabular-nums; text-align: right; }
  input[type="range"] {
    appearance: none; -webkit-appearance: none;
    width: 100%; height: 4px; background: var(--bg3); border-radius: 2px;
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
    background: var(--bg2); color: var(--fg-dim);
    border: 1px solid var(--rule); border-radius: 3px;
    padding: 6px 12px; cursor: pointer; transition: all 0.12s;
  }
  button.action:hover { color: var(--fg); border-color: var(--accent); }
  button.action:focus-visible { outline: 2px solid var(--warn); outline-offset: 2px; }
  button.action.primary { border-color: var(--accent); color: var(--accent); }
  button.action.primary:hover { background: rgba(162, 141, 232, 0.08); color: var(--fg); }

  /* chart */
  .chart-card { background: var(--bg2); border-radius: 4px; padding: 0.9rem 0.9rem 0.5rem; margin-top: 0.4rem; position: relative; }
  .legend { display: flex; gap: 1.3rem; flex-wrap: wrap; font-size: 11.5px; color: var(--fg-dim); padding: 0 0.2rem 0.4rem; }
  .legend .chip { display: inline-flex; align-items: center; gap: 0.4rem; }
  .legend .swatch { width: 14px; height: 3px; border-radius: 2px; display: inline-block; }
  .legend .swatch.q { background: var(--q); }
  .legend .swatch.c { background: var(--c); }
  .legend .swatch.ref-cl { background: var(--ok); opacity: 0.7; }
  .legend .swatch.ref-qc { background: var(--warn); opacity: 0.7; }
  svg.plot { width: 100%; height: auto; display: block; }
  svg.plot text { font-family: inherit; }
  #dw-tip {
    position: absolute; pointer-events: none; display: none;
    background: var(--bg3); border: 1px solid var(--rule); border-radius: 3px;
    font-size: 11px; line-height: 1.5; padding: 6px 9px; color: var(--fg);
    white-space: nowrap; z-index: 5;
  }
  #dw-tip .t-q { color: var(--q); }
  #dw-tip .t-c { color: var(--c); }

  /* readouts */
  .read-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(170px, 1fr)); gap: 0.6rem; margin-top: 0.6rem; }
  .read-card { background: var(--bg2); border-radius: 4px; padding: 0.7rem 0.9rem; }
  .read-card .k { font-size: 10.5px; color: var(--fg-mute); letter-spacing: 0.05em; text-transform: uppercase; }
  .read-card .v { font-size: 20px; font-weight: 700; font-variant-numeric: tabular-nums; margin-top: 2px; line-height: 1.25; }
  .read-card .v.q { color: var(--q); }
  .read-card .v.c { color: var(--c); }
  .read-card .sub { font-size: 10.5px; color: var(--fg-mute); margin-top: 2px; }

  /* self-check */
  .check-card { background: var(--bg2); border-left: 3px solid var(--ok); padding: 0.9rem 1.1rem; margin-top: 1rem; border-radius: 0 4px 4px 0; font-size: 12px; }
  .check-card ul { list-style: none; padding: 0; margin: 0.4rem 0 0; }
  .check-card li { margin: 0.25rem 0; color: var(--fg-dim); }
  .check-card li .mark { font-weight: 700; }
  .check-card li .mark.pass { color: var(--ok); }
  .check-card li .mark.fail { color: var(--bad); }

  /* schematic */
  .schem-card { background: var(--bg2); border-radius: 4px; padding: 0.9rem; margin-top: 0.4rem; }
  .schem-caption { font-size: 11px; color: var(--fg-mute); margin-top: 0.4rem; }
  @keyframes dw-pulse {
    0%   { opacity: 0; }
    12%  { opacity: 0.9; }
    70%  { opacity: 0.9; }
    100% { opacity: 0; }
  }

  /* tables */
  .tbl-wrap { overflow-x: auto; -webkit-overflow-scrolling: touch; }
  table.data {
    border-collapse: collapse; margin: 0.4rem 0 0.8rem;
    font-size: 12px; font-variant-numeric: tabular-nums; width: 100%;
  }
  table.data th, table.data td {
    padding: 0.4rem 0.7rem; border: 1px solid var(--rule); text-align: left;
  }
  table.data th { color: var(--accent2); font-weight: 700; background: var(--bg2); white-space: nowrap; }
  table.data td { background: var(--bg3); color: var(--fg-dim); }
  table.data td.num { text-align: right; white-space: nowrap; color: var(--fg); }
  details.curve-table summary { cursor: pointer; font-size: 12px; color: var(--fg-dim); margin-top: 0.6rem; }
  details.curve-table summary:hover { color: var(--fg); }

  /* honesty tiers */
  .what-card {
    background: var(--bg2); border-left: 3px solid var(--accent);
    padding: 1rem 1.2rem; margin-top: 1rem; border-radius: 0 4px 4px 0;
  }
  .what-card p { margin: 0.4rem 0 0.7rem; color: var(--fg); font-size: 12.5px; line-height: 1.65; }
  .what-card ul { padding-left: 1.1rem; margin: 0.5rem 0 0; font-size: 12px; }
  .what-card li { margin: 0.28rem 0; color: var(--fg-dim); }
  .what-card li a { color: var(--accent2); border-bottom-color: var(--accent2); }
  .what-card code { font-size: 0.88em; }
  .tier { font-size: 10px; font-weight: 700; letter-spacing: 0.06em; padding: 1px 6px; border-radius: 3px; margin-right: 0.4rem; white-space: nowrap; }
  .tier.kernel { background: rgba(109, 213, 140, 0.14); color: var(--ok); }
  .tier.sim { background: rgba(226, 176, 108, 0.14); color: var(--warn); }
  .tier.meas { background: rgba(122, 215, 240, 0.14); color: var(--accent2); }
  .tier.calc { background: rgba(226, 108, 122, 0.14); color: var(--bad); }

  /* plain-language explainers */
  .plain-card {
    background: var(--bg2); border-left: 3px solid var(--ok);
    padding: 1rem 1.2rem; margin: 0 0 2rem; border-radius: 0 4px 4px 0;
    font-size: 13px; line-height: 1.7; color: var(--fg);
  }
  .plain-card .fidelity { display: block; margin-top: 0.6rem; font-size: 11px; color: var(--fg-mute); font-style: italic; }
  .plain-tag {
    font-size: 9.5px; font-weight: 700; letter-spacing: 0.07em;
    text-transform: uppercase; color: var(--ok);
    background: rgba(109, 213, 140, 0.12); padding: 1px 7px;
    border-radius: 3px; margin-right: 0.5rem; white-space: nowrap;
  }
  .plain-note {
    font-size: 12px; color: var(--fg-dim); line-height: 1.6;
    padding: 0.15rem 0 0.55rem 0.8rem; border-left: 2px solid rgba(109, 213, 140, 0.35);
    margin: 0 0 0.3rem;
  }

  .footer-note { margin-top: 2.4rem; padding-top: 1rem; border-top: 1px solid var(--rule); color: var(--fg-mute); font-size: 11px; font-style: italic; }

  @media (prefers-reduced-motion: reduce) {
    input[type="range"]::-webkit-slider-thumb { transition: none; }
    .schem-card svg circle { animation: none !important; opacity: 0.5 !important; }
  }
  @media (max-width: 520px) {
    body { padding: 1.6rem 0.9rem 4rem; }
    .slider-row { grid-template-columns: 1fr 96px; }
    .slider-row .lbl { grid-column: 1 / -1; }
    .read-card .v { font-size: 17px; }
  }
  [data-lean-decl] { transition: box-shadow 0.14s, outline-color 0.14s, background 0.14s; border-radius: 3px; cursor: pointer; }
  [data-lean-decl].is-lean-pinned { outline: 2px solid var(--c, #26a0b8); outline-offset: 2px; background: color-mix(in srgb, var(--c, #26a0b8) 15%, transparent); box-shadow: 0 0 0 3px rgba(38, 160, 184, 0.16); }
</style>
</head>
<body>
<a class="back" href="/">← Back to dashboard</a>
<h1>Quantum Darwinism: watch objectivity emerge</h1>
<p class="hook">
  One system qubit imprints its pointer state into <strong>N</strong> environment
  qubits — the branching state (|0⟩|E₀⟩<sup>⊗N</sup> + |1⟩|E₁⟩<sup>⊗N</sup>)/√2.
  How much does a fragment of <strong>m</strong> environment qubits know about the system?
  The answer is the famous <a href="/glossary#quantum-darwinism" target="_blank">quantum Darwinism</a>
  plateau: almost any small fragment already knows <em>everything classical</em>
  (ratio 1), and only the <em>full</em> environment sees the quantum excess (ratio 2).
  <a href="/glossary#redundancy" target="_blank">Redundancy R<sub>δ</sub></a> counts how many
  independent observers can read the record. Toggle to the <strong>classical broadcast</strong>
  (the complex-adaptive-systems reading) and the ceiling vanishes — that missing
  factor of 2 <em>is</em> the quantum discord, and the divide is a pair of
  kernel-checked theorems. This page is the live figure of the companion paper
  <a href="/einselection-coarse-grained">Einselection, Coarse-Grained</a>.
</p>

<div class="plain-card">
  <span class="plain-tag">In plain words</span>
  A tiny system whispers its one-bit secret to <strong>N</strong> messengers. This page asks:
  if you stop <strong>m</strong> of them on the road, how much of the secret do you learn?
  The famous answer — the reason the everyday world looks <em>objective</em> — is a shelf:
  almost any few messengers already tell you the whole classical story (height 1 on the
  chart), and everyone you ask agrees. The only thing beyond the shelf is a purely quantum
  echo (height 2) that no observer can hear without capturing <em>every</em> messenger at
  once. Flip the model to “classical broadcast” and the echo vanishes — that missing echo
  <em>is</em> quantum discord. Redundancy R just counts how many separate audiences could
  each learn the story from their own messengers, independently.
  <span class="fidelity">Analogy fidelity 85/100 — where it leaks: “whispering” is entangling unitary
  dynamics, not speech; and the “echo” is mutual information exceeding the secret’s size
  through discord — correlations, not a second copy of the message.</span>
</div>

<h2>Model</h2>
<div class="model-row" role="radiogroup" aria-label="Model">
  <label><input type="radio" name="mode" value="both" checked> overlay both</label>
  <label><input type="radio" name="mode" value="quantum"> quantum (branching state)</label>
  <label><input type="radio" name="mode" value="classical"> classical broadcast (CAS)</label>
</div>
<div class="plain-note"><strong>quantum</strong> = entangled whispers — the far-right echo up to 2 is real.
<strong>classical broadcast</strong> = a photocopied flyer handed to every agent — same shelf, no echo.
<strong>overlay</strong> shows both, so the gap between the curves at f = 1 is the discord, drawn.</div>

<h2>Controls</h2>
<div class="slider-row">
  <span class="lbl">N — environment qubits</span>
  <input type="range" id="dw-N" min="2" max="60" step="1" value="8" aria-label="Number of environment qubits">
  <span class="val" id="dw-N-val"></span>
</div>
<div class="plain-note">How many messengers hear the whisper. More messengers = a longer,
flatter shelf: the story spreads wider, and any small handful still carries all of it.</div>
<div class="slider-row">
  <span class="lbl">s — record overlap ⟨E₀|E₁⟩</span>
  <input type="range" id="dw-s" min="0" max="1" step="0.01" value="0.30" aria-label="Record overlap s">
  <span class="val" id="dw-s-val"></span>
</div>
<div class="plain-note">How smudged each messenger’s copy is. At s = 0 the two possible
messages leave crisp, perfectly distinguishable records; as s grows the records blur into
each other; at s = 1 every record is identical — nothing was actually written down, and
there is no secret left to learn.</div>
<div class="slider-row">
  <span class="lbl">δ — information deficit</span>
  <input type="range" id="dw-d" min="0" max="0.95" step="0.05" value="0.5" aria-label="Information deficit delta">
  <span class="val" id="dw-d-val"></span>
</div>
<div class="plain-note">How much of the story an observer may miss and still count as
“knowing it.” δ = 0.5 means knowing at least half. Stricter (smaller δ) demands bigger
fragments, so redundancy drops; the dashed gray threshold line on the chart moves with it.</div>
<div class="btn-row">
  <button class="action primary" id="btn-lean" type="button">snap to the Lean instance (N=2, s=0, δ=½)</button>
  <button class="action" id="btn-decohered" type="button">good records (s=0.05)</button>
  <button class="action" id="btn-fuzzy" type="button">fuzzy records (s=0.8)</button>
</div>

<h2>The plateau — <span data-lean-decl="broadcastQubit_plateau" tabindex="0">I(S:F) / S(ρ_S)</span> vs fragment fraction</h2>
<div class="plain-note">Reading the chart: moving <strong>right</strong> = interviewing more
messengers (the fraction f of all N you have captured). <strong>Height</strong> = how much of
the secret they jointly reveal, in units of the whole secret. The green dashed shelf at
<strong>1</strong> is objectivity: everyone tells you the same complete story. The amber line at
<strong>2</strong> is the quantum ceiling that only the full environment reaches — and where the
curve crosses the gray threshold line is what sets the redundancy readout below.</div>
<div class="chart-card" id="chart-card">
  <div class="legend" id="dw-legend" aria-hidden="true">
    <span class="chip" data-lean-decl="broadcastQubit_plateau" tabindex="0"><span class="swatch q"></span>quantum I(S:F)/S</span>
    <span class="chip" data-lean-decl="casBroadcast_ceiling_eq_S" tabindex="0"><span class="swatch c"></span>classical χ(F)/S (Holevo)</span>
    <span class="chip" data-lean-decl="broadcastQubit_plateau" tabindex="0"><span class="swatch ref-cl"></span>plateau = 1</span>
    <span class="chip" data-lean-decl="broadcastQubit_full_env_ceiling" tabindex="0"><span class="swatch ref-qc"></span>quantum ceiling = 2</span>
  </div>
  <svg class="plot" id="dw-plot" viewBox="0 0 720 380" role="img"
       aria-label="Mutual information over system entropy versus fragment fraction"></svg>
  <div id="dw-tip"></div>
</div>
<div class="read-grid">
  <div class="read-card" data-lean-decl="ghz_reduced_system" tabindex="0">
    <div class="k">system entropy S(ρ_S) — how much there is to know</div>
    <div class="v" id="ro-S">–</div>
    <div class="sub" id="ro-S-sub"></div>
  </div>
  <div class="read-card" data-lean-decl="broadcastQubit_strongQD" tabindex="0">
    <div class="k">min sufficient fraction (quantum)</div>
    <div class="v q" id="ro-msf-q">–</div>
    <div class="sub" id="ro-msf-q-sub"></div>
  </div>
  <div class="read-card" data-lean-decl="broadcastQubit_redundancy" tabindex="0">
    <div class="k">redundancy R<sub>δ</sub> (quantum)</div>
    <div class="v q" id="ro-R-q">–</div>
    <div class="sub">how many separate audiences could each learn the story independently</div>
  </div>
  <div class="read-card" data-lean-decl="casBroadcast_redundancy" tabindex="0">
    <div class="k">redundancy R<sub>δ</sub> (classical)</div>
    <div class="v c" id="ro-R-c">–</div>
    <div class="sub" id="ro-R-c-sub">extensive: R = N at s = 0</div>
  </div>
</div>
<details class="curve-table">
  <summary>curve values as a table (accessibility view)</summary>
  <div class="tbl-wrap"><table class="data" id="dw-table" aria-label="Curve values"></table></div>
</details>

<h2>Self-check against the kernel</h2>
<div class="check-card">
  <span class="plain-tag">In plain words</span> the page grades its own homework against
  the proof assistant. The curves above come from four little formulas in this page&#39;s
  JavaScript — which nobody has formally verified. But at <strong>N = 2, s = 0</strong> those formulas
  must land EXACTLY on values the Lean kernel has proved as theorems
  (<code>broadcastQubitSetup</code>, <code>casBroadcastSetup</code>). Each line below is computed
  live at page load and compared — if the JavaScript ever drifts from the kernel, you see a
  red ✗, not a quiet lie:
  <ul id="dw-checks"></ul>
</div>

<h2>Branching — the system imprints its records</h2>
<div class="schem-card">
  <svg id="dw-schem" width="100%" viewBox="0 0 720 170" role="img"
       aria-label="System qubit broadcasting records into environment qubits"></svg>
  <div class="schem-caption" id="dw-schem-cap"></div>
</div>

<h2>Experimental anchors</h2>
<div class="plain-note">Real experiments and datasets that measured pieces of this picture.
Each row says exactly <em>what</em> was measured — because a state fidelity is not a plateau
point, a retina is not a qubit, and honesty about the mapping is the whole game here.</div>
<div class="tbl-wrap">
<table class="data" aria-label="Experimental anchors">
  <thead><tr><th>source</th><th>quantity</th><th>value</th><th>reading</th></tr></thead>
  <tbody>
    <tr data-lean-decl="qdPhotonicObjectivityTestA_consistent" tabindex="0">
      <td><a href="https://doi.org/10.1016/j.scib.2019.03.032" target="_blank" rel="noopener">Chen et al. 2019 (photonic, 1+5 qubits)</a></td>
      <td>branching-state fidelity (θ→A / θ→B)</td>
      <td class="num">0.859 ± 0.002 · 0.703 ± 0.004</td>
      <td><span class="tier meas">MEASURED</span> encoded in <code data-lean-decl="qdPhotonicObjectivityTestA_consistent" tabindex="0">QuantumDarwinismTest.lean</code>; a state fidelity, NOT a point on this plot</td>
    </tr>
    <tr>
      <td><a href="https://doi.org/10.1126/sciadv.adx6857" target="_blank" rel="noopener">Touil et al. 2025 (superconducting)</a></td>
      <td>full-environment I(S:E) / S</td>
      <td class="num">≈ 1.83</td>
      <td><span class="tier meas">MEASURED</span> no stated uncertainty in the source — drawn as an unbarred marker at f = 1, cited in prose only in the Lean tree</td>
    </tr>
    <tr data-lean-decl="collectiveSparseCodeTest_consistent" tabindex="0">
      <td><a href="https://doi.org/10.1073/pnas.1203021109" target="_blank" rel="noopener">Daniels–Krakauer–Flack 2012 (macaque society)</a></td>
      <td>sparse-code predictive accuracy (1–3 of 47 agents vs shuffled null)</td>
      <td class="num">72 ± 8 % vs 30 ± 13 %</td>
      <td><span class="tier meas">MEASURED</span> classical-CAS reading — a proposed instantiation, encoded with a falsifier in <code data-lean-decl="collectiveSparseCodeTest_consistent" tabindex="0">CollectiveComputationTest.lean</code></td>
    </tr>
    <tr>
      <td><a href="https://doi.org/10.1016/j.neuron.2005.03.026" target="_blank" rel="noopener">Puchalla et al. 2005 (retina)</a></td>
      <td>population-code redundancy</td>
      <td class="num">≈ 10-fold</td>
      <td><span class="tier meas">MEASURED</span> point value, no stated uncertainty; the model realizes the scale as <code>cas_model_redundancy_puchalla_scale</code></td>
    </tr>
    <tr>
      <td><a href="https://doi.org/10.1103/PhysRevA.81.052110" target="_blank" rel="noopener">Riedel &amp; Zurek 2010 (dust grain in sunlight)</a></td>
      <td>photon redundancy after 1 μs</td>
      <td class="num">R ~ 10⁸</td>
      <td><span class="tier calc">CALCULATED</span> a theory estimate, not a measurement</td>
    </tr>
  </tbody>
</table>
</div>

<h2>What has the kernel actually checked?</h2>
<div class="what-card">
  <p>
    Three tiers of trust on this page — labeled, because they are <em>not</em> the same thing.
  </p>
  <ul>
    <li><span class="tier kernel">KERNEL-CHECKED</span> The N = 2, s = 0 instance and its
      laws are Lean theorems, typechecked sorry-free:
      the plateau <code data-lean-decl="broadcastQubit_plateau" tabindex="0">broadcastQubit_plateau</code>, the 2S ceiling
      <code data-lean-decl="broadcastQubit_full_env_ceiling" tabindex="0">broadcastQubit_full_env_ceiling</code>, the redundancy value
      <code data-lean-decl="broadcastQubit_redundancy" tabindex="0">broadcastQubit_redundancy</code> (R_½ = 2), the
      <code>StrongQuantumDarwinism</code> witness <code data-lean-decl="broadcastQubit_strongQD" tabindex="0">broadcastQubit_strongQD</code> in
      <a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/main/item/PhysProof/Foundations/QuantumDarwinism/ObjectivityBound.lean" target="_blank" rel="noopener"><code>ObjectivityBound.lean</code></a>;
      the circuit verification <code data-lean-decl="ghz_reduced_system" tabindex="0">ghz_reduced_system</code> — the actual
      (|000⟩+|111⟩)/√2 state built in-kernel and its partial trace proved equal to the
      declared ρ_S — in
      <a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/main/item/PhysProof/Foundations/QuantumDarwinism/BroadcastCircuit.lean" target="_blank" rel="noopener"><code>BroadcastCircuit.lean</code></a>;
      and the classical divide — plateau without ceiling
      <code data-lean-decl="casBroadcast_ceiling_eq_S" tabindex="0">casBroadcast_ceiling_eq_S</code>, no global purity
      <code data-lean-decl="casBroadcast_not_pure" tabindex="0">casBroadcast_not_pure</code>, extensive redundancy
      <code data-lean-decl="casBroadcast_redundancy" tabindex="0">casBroadcast_redundancy</code> (R = N) — in
      <a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/main/item/PhysProof/Foundations/QuantumDarwinism/ClassicalBroadcast.lean" target="_blank" rel="noopener"><code>ClassicalBroadcast.lean</code></a>.
      The entropy profiles there are declared at the <em>oracle level</em> (given data
      satisfying nonnegativity + subadditivity), with ρ_S tied to a real state.
    </li>
    <li><span class="tier sim">CLOSED-FORM SIMULATION</span> The curves at s &gt; 0 or N &gt; 2 on
      this page: exact rank-2 marginal entropies of the branching state, computed in
      JavaScript from the four formulas pinned in this page&#39;s source header. Illustrative —
      the kernel has NOT checked this code. Its s = 0 endpoints are forced to agree with the
      Lean oracle by the live self-check above.
    </li>
    <li><span class="tier meas">MEASURED</span> The experimental anchors in the table — each
      with DOI, encoded in <code>Validation/</code> exactly when the source states an
      uncertainty (<a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/main/item/PhysProof/Validation/QuantumInfo/QuantumDarwinismTest.lean" target="_blank" rel="noopener"><code data-lean-decl="qdPhotonicObjectivityTestA_consistent" tabindex="0">QuantumDarwinismTest.lean</code></a>,
      <a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/main/item/PhysProof/Validation/CollectiveComputationTest.lean" target="_blank" rel="noopener"><code data-lean-decl="collectiveSparseCodeTest_consistent" tabindex="0">CollectiveComputationTest.lean</code></a>).
      The classical-CAS rows are a <em>proposed instantiation</em>: no peer-reviewed work
      applies quantum-Darwinist redundancy quantitatively to classical complex adaptive
      systems, and interacting/strategic agents break the broadcast assumptions this page
      idealizes.
    </li>
  </ul>
</div>

<p class="footer-note">Pure client-side computation from the four closed-form marginal
entropies pinned in the source header — no simulation of trajectories, no RNG, no fitting.
The binary entropy $h(x) = -x\\ln x - (1-x)\\ln(1-x)$ and $I(S{:}F) = S_S + S_F - S_{SF}$
are the only formulas used; the classical curve is the Holevo term $\\chi = S_F$ of the
record ensemble (Zwolak–Zurek $I = \\chi + D$).</p>

<script defer src="https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/katex.min.js" integrity="sha384-Rma6DA2IPUwhNxmrB/7S3Tno0YY7sFu9WSYMCuulLhIqYSGZ2gKCJWIqhBWqMQfh" crossorigin="anonymous"><\/script>
<script defer src="https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/contrib/auto-render.min.js" integrity="sha384-hCXGrW6PitJEwbkoStFjeJxv+fSOOQKOPbJxSfM6G5sWZjAyWhXiTIIAmQqnlLlh" crossorigin="anonymous"><\/script>
<script>
(function() {
  "use strict";

  var LN2 = Math.LN2;
  var SVGNS = "http://www.w3.org/2000/svg";

  // Binary entropy in nats. h(0) = h(1) = 0 by continuity.
  function h(x) {
    if (x <= 0 || x >= 1) return 0;
    return -x * Math.log(x) - (1 - x) * Math.log(1 - x);
  }

  // The four pinned formulas (see file header — never invent beyond these).
  function S_system(N, s)      { return h((1 + Math.pow(s, N)) / 2); }
  function S_fragment(m, s)    { return h((1 + Math.pow(s, m)) / 2); }
  function S_sysfrag(N, m, s)  { return h((1 + Math.pow(s, N - m)) / 2); }
  function I_quantum(N, m, s)  { return S_system(N, s) + S_fragment(m, s) - S_sysfrag(N, m, s); }
  function chi_classical(m, s) { return S_fragment(m, s); }

  function getParams() {
    return {
      N: parseInt(document.getElementById("dw-N").value, 10),
      s: parseFloat(document.getElementById("dw-s").value),
      d: parseFloat(document.getElementById("dw-d").value)
    };
  }
  function getMode() {
    var r = document.getElementsByName("mode");
    for (var i = 0; i < r.length; i++) { if (r[i].checked) return r[i].value; }
    return "both";
  }

  // Curves as arrays over m = 0..N, in ratio units (curve / S_S).
  function computeCurves(N, s) {
    var SS = S_system(N, s);
    var q = [], c = [];
    for (var m = 0; m <= N; m++) {
      if (SS < 1e-12) { q.push(0); c.push(0); }
      else {
        q.push(I_quantum(N, m, s) / SS);
        c.push(chi_classical(m, s) / SS);
      }
    }
    return { SS: SS, q: q, c: c };
  }

  // minSufficientFraction / redundancy. Returns null on the degenerate
  // corners the Lean hypotheses exclude (S = 0, i.e. s = 1).
  function redundancy(curveRatio, N, SS, d) {
    if (SS < 1e-12) return null;
    for (var m = 1; m <= N; m++) {
      if (curveRatio[m] >= (1 - d) - 1e-12) {
        return { msf: m / N, mMin: m, R: N / m };
      }
    }
    return null;
  }

  // ---- plot ----------------------------------------------------------
  var M = { l: 50, r: 18, t: 16, b: 40 };
  var W = 720, H = 380;
  var YMAX = 2.15;
  function xPix(f) { return M.l + f * (W - M.l - M.r); }
  function yPix(v) { return H - M.b - (Math.max(0, Math.min(YMAX, v)) / YMAX) * (H - M.t - M.b); }

  function el(name, attrs, text) {
    var e = document.createElementNS(SVGNS, name);
    for (var k in attrs) { e.setAttribute(k, attrs[k]); }
    if (text !== undefined) e.textContent = text;
    return e;
  }

  function polyline(pointsArr, color, width, dash) {
    var pts = pointsArr.map(function(p) { return p[0].toFixed(1) + "," + p[1].toFixed(1); }).join(" ");
    var attrs = { points: pts, fill: "none", stroke: color, "stroke-width": width, "stroke-linejoin": "round", "stroke-linecap": "round" };
    if (dash) attrs["stroke-dasharray"] = dash;
    return el("polyline", attrs);
  }

  var lastCurves = null, lastParams = null;

  function drawPlot() {
    var p = getParams();
    var mode = getMode();
    var cur = computeCurves(p.N, p.s);
    lastCurves = cur; lastParams = p;
    var svg = document.getElementById("dw-plot");
    while (svg.firstChild) svg.removeChild(svg.firstChild);

    // grid + y axis
    var gv = [0, 0.5, 1, 1.5, 2];
    gv.forEach(function(v) {
      svg.appendChild(el("line", { x1: M.l, y1: yPix(v), x2: W - M.r, y2: yPix(v), stroke: "var(--border)", "stroke-width": 1 }));
      svg.appendChild(el("text", { x: M.l - 8, y: yPix(v) + 4, "text-anchor": "end", "font-size": 11, fill: "var(--text3)" }, v.toFixed(1)));
    });
    // x axis ticks
    [0, 0.25, 0.5, 0.75, 1].forEach(function(f) {
      svg.appendChild(el("line", { x1: xPix(f), y1: H - M.b, x2: xPix(f), y2: H - M.b + 5, stroke: "var(--border2, #555)", "stroke-width": 1 }));
      svg.appendChild(el("text", { x: xPix(f), y: H - M.b + 18, "text-anchor": "middle", "font-size": 11, fill: "var(--text3)" }, f.toFixed(2)));
    });
    svg.appendChild(el("text", { x: (M.l + W - M.r) / 2, y: H - 6, "text-anchor": "middle", "font-size": 11, fill: "var(--text2)" }, "fragment fraction f = m / N"));
    svg.appendChild(el("text", { x: 14, y: (M.t + H - M.b) / 2, "text-anchor": "middle", "font-size": 11, fill: "var(--text2)", transform: "rotate(-90 14 " + ((M.t + H - M.b) / 2) + ")" }, "I(S:F) / S(ρ_S)"));

    // reference lines: classical plateau (1), quantum ceiling (2), threshold (1-δ)
    svg.appendChild(polyline([[M.l, yPix(1)], [W - M.r, yPix(1)]], "var(--green, #6dd58c)", 1.4, "5 5"));
    svg.appendChild(polyline([[M.l, yPix(2)], [W - M.r, yPix(2)]], "var(--amber, #e2b06c)", 1.4, "5 5"));
    svg.appendChild(polyline([[M.l, yPix(1 - p.d)], [W - M.r, yPix(1 - p.d)]], "var(--text3, #555)", 1, "2 4"));
    svg.appendChild(el("text", { x: W - M.r - 3, y: yPix(1 - p.d) - 5, "text-anchor": "end", "font-size": 11, fill: "var(--text3)" }, "threshold (1−δ) = " + (1 - p.d).toFixed(2)));

    // series
    function seriesPts(arr) {
      var out = [];
      for (var m = 0; m <= p.N; m++) out.push([xPix(m / p.N), yPix(arr[m])]);
      return out;
    }
    var showQ = mode !== "classical";
    var showC = mode !== "quantum";
    if (showC) {
      svg.appendChild(polyline(seriesPts(cur.c), "var(--c, #26a0b8)", 2));
      if (p.N <= 24) for (var mc = 0; mc <= p.N; mc++) svg.appendChild(el("circle", { cx: xPix(mc / p.N), cy: yPix(cur.c[mc]), r: 2.6, fill: "var(--c, #26a0b8)", stroke: "var(--bg1, #0c0d12)", "stroke-width": 1 }));
      svg.appendChild(el("text", { x: W - M.r - 3, y: yPix(cur.c[p.N]) + 14, "text-anchor": "end", "font-size": 11, fill: "var(--c, #26a0b8)" }, "classical χ/S"));
    }
    if (showQ) {
      svg.appendChild(polyline(seriesPts(cur.q), "var(--q, #8b6fe0)", 2));
      if (p.N <= 24) for (var mq = 0; mq <= p.N; mq++) svg.appendChild(el("circle", { cx: xPix(mq / p.N), cy: yPix(cur.q[mq]), r: 2.6, fill: "var(--q, #8b6fe0)", stroke: "var(--bg1, #0c0d12)", "stroke-width": 1 }));
      svg.appendChild(el("text", { x: W - M.r - 3, y: yPix(cur.q[p.N]) - 7, "text-anchor": "end", "font-size": 11, fill: "var(--q, #8b6fe0)" }, "quantum I/S"));
      // 2025 superconducting full-environment marker (≈1.83·S; no stated uncertainty)
      var mx = xPix(1), my = yPix(1.83);
      svg.appendChild(el("path", { d: "M " + mx + " " + (my - 5) + " L " + (mx + 5) + " " + my + " L " + mx + " " + (my + 5) + " L " + (mx - 5) + " " + my + " Z", fill: "none", stroke: "var(--amber, #e2b06c)", "stroke-width": 1.5 }));
      svg.appendChild(el("text", { x: mx - 9, y: my + 4, "text-anchor": "end", "font-size": 11, fill: "var(--amber, #e2b06c)" }, "≈1.83 (2025 supercond., f=1)"));
    }

    // hover layer
    var hover = el("rect", { x: M.l, y: M.t, width: W - M.l - M.r, height: H - M.t - M.b, fill: "transparent" });
    hover.style.cursor = "crosshair";
    svg.appendChild(hover);
    var cross = el("line", { x1: 0, y1: M.t, x2: 0, y2: H - M.b, stroke: "#666", "stroke-width": 1, "stroke-dasharray": "3 3", visibility: "hidden" });
    svg.appendChild(cross);

    function onMove(evt) {
      var rect = svg.getBoundingClientRect();
      var cx = (evt.touches ? evt.touches[0].clientX : evt.clientX) - rect.left;
      var fx = (cx / rect.width * W - M.l) / (W - M.l - M.r);
      var m = Math.max(0, Math.min(p.N, Math.round(fx * p.N)));
      var px = xPix(m / p.N);
      cross.setAttribute("x1", px); cross.setAttribute("x2", px);
      cross.setAttribute("visibility", "visible");
      var tip = document.getElementById("dw-tip");
      var html = "m = " + m + " of " + p.N + " (f = " + (m / p.N).toFixed(2) + ")";
      if (showQ) html += "<br><span class=\\"t-q\\">quantum I/S = " + cur.q[m].toFixed(3) + "</span>";
      if (showC) html += "<br><span class=\\"t-c\\">classical χ/S = " + cur.c[m].toFixed(3) + "</span>";
      tip.innerHTML = html;
      tip.style.display = "block";
      var card = document.getElementById("chart-card");
      var crect = card.getBoundingClientRect();
      var lx = (evt.touches ? evt.touches[0].clientX : evt.clientX) - crect.left + 14;
      if (lx > crect.width - 190) lx = lx - 210;
      tip.style.left = lx + "px";
      tip.style.top = ((evt.touches ? evt.touches[0].clientY : evt.clientY) - crect.top - 10) + "px";
    }
    function onLeave() {
      cross.setAttribute("visibility", "hidden");
      document.getElementById("dw-tip").style.display = "none";
    }
    hover.addEventListener("mousemove", onMove);
    hover.addEventListener("mouseleave", onLeave);
    hover.addEventListener("touchstart", onMove, { passive: true });
    hover.addEventListener("touchmove", onMove, { passive: true });
    hover.addEventListener("touchend", onLeave);
  }

  // ---- readouts ------------------------------------------------------
  function fmtR(x) {
    if (Math.abs(x - Math.round(x)) < 1e-9) return String(Math.round(x));
    return x.toFixed(2);
  }
  function drawReadouts() {
    var p = lastParams, cur = lastCurves;
    document.getElementById("dw-N-val").textContent = "N = " + p.N;
    document.getElementById("dw-s-val").textContent = "s = " + p.s.toFixed(2);
    document.getElementById("dw-d-val").textContent = "δ = " + p.d.toFixed(2);

    var roS = document.getElementById("ro-S");
    var roSsub = document.getElementById("ro-S-sub");
    if (cur.SS < 1e-12) {
      roS.textContent = "0";
      roSsub.textContent = "degenerate: s = 1 leaves nothing to broadcast";
    } else {
      roS.textContent = (cur.SS / LN2).toFixed(3) + " bits";
      roSsub.textContent = cur.SS.toFixed(4) + " nats" + (p.s === 0 ? " = ln 2 exactly" : "");
    }

    var rq = redundancy(cur.q, p.N, cur.SS, p.d);
    var rc = redundancy(cur.c, p.N, cur.SS, p.d);
    var msfq = document.getElementById("ro-msf-q");
    var msfqSub = document.getElementById("ro-msf-q-sub");
    var Rq = document.getElementById("ro-R-q");
    var Rc = document.getElementById("ro-R-c");
    var RcSub = document.getElementById("ro-R-c-sub");
    if (!rq) {
      msfq.textContent = "–"; Rq.textContent = "–";
      msfqSub.textContent = "the sInf junk corner the Lean hypotheses exclude";
    } else {
      msfq.textContent = rq.mMin + "/" + p.N + " = " + rq.msf.toFixed(3);
      msfqSub.textContent = "the smallest gang of messengers that suffices (I ≥ (1−δ)·S)";
      Rq.textContent = fmtR(rq.R);
    }
    if (!rc) {
      Rc.textContent = "–";
      RcSub.textContent = "degenerate (s = 1): casBroadcast_minSufficientFraction requires S > 0";
    } else {
      Rc.textContent = fmtR(rc.R);
      RcSub.textContent = (p.s === 0) ? "one audience per agent: R = N exactly (casBroadcast_redundancy)" : "from the smallest fragment with χ ≥ (1−δ)·S";
    }
  }

  // ---- accessibility table -------------------------------------------
  function drawTable() {
    var p = lastParams, cur = lastCurves;
    var t = document.getElementById("dw-table");
    var html = "<thead><tr><th>m</th><th>f = m/N</th><th>quantum I/S</th><th>classical χ/S</th></tr></thead><tbody>";
    for (var m = 0; m <= p.N; m++) {
      html += "<tr><td class=\\"num\\">" + m + "</td><td class=\\"num\\">" + (m / p.N).toFixed(3) +
        "</td><td class=\\"num\\">" + cur.q[m].toFixed(4) + "</td><td class=\\"num\\">" + cur.c[m].toFixed(4) + "</td></tr>";
    }
    t.innerHTML = html + "</tbody>";
  }

  // ---- self-check vs the kernel oracle -------------------------------
  // At N=2, s=0 the formulas MUST reproduce the Lean instances exactly.
  function selfCheck() {
    var eps = 1e-12;
    var checks = [
      { name: "quantum I(∅) = 0  (broadcastQubit — fragmentMutualInfo at ∅)", got: I_quantum(2, 0, 0), want: 0 },
      { name: "quantum I({k}) = ln 2  (broadcastQubit_plateau)", got: I_quantum(2, 1, 0), want: Math.log(2) },
      { name: "quantum I(univ) = 2 ln 2  (broadcastQubit_full_env_ceiling)", got: I_quantum(2, 2, 0), want: 2 * Math.log(2) },
      { name: "quantum R_½ = 2 at N = 2  (broadcastQubit_redundancy)", got: (function() { var c = computeCurves(2, 0); var r = redundancy(c.q, 2, c.SS, 0.5); return r ? r.R : NaN; })(), want: 2 },
      { name: "classical χ(∅) = 0  (casBroadcast_I_empty)", got: chi_classical(0, 0), want: 0 },
      { name: "classical χ(F≠∅) = ln 2, incl. univ  (casBroadcast_plateau, casBroadcast_ceiling_eq_S)", got: Math.max(Math.abs(chi_classical(1, 0) - Math.log(2)), Math.abs(chi_classical(2, 0) - Math.log(2))), want: 0 },
      { name: "classical R_δ = N  (casBroadcast_redundancy, N = 2, δ = ½)", got: (function() { var c = computeCurves(2, 0); var r = redundancy(c.c, 2, c.SS, 0.5); return r ? r.R : NaN; })(), want: 2 }
    ];
    var ul = document.getElementById("dw-checks");
    var html = "";
    checks.forEach(function(ck) {
      var ok = Math.abs(ck.got - ck.want) < eps;
      html += "<li><span class=\\"mark " + (ok ? "pass" : "fail") + "\\">" + (ok ? "✓" : "✗ FAIL") + "</span> " + ck.name + "</li>";
    });
    ul.innerHTML = html;
  }

  // ---- branching schematic -------------------------------------------
  function drawSchematic() {
    var p = getParams();
    var mode = getMode();
    var svg = document.getElementById("dw-schem");
    while (svg.firstChild) svg.removeChild(svg.firstChild);
    var sx = 60, sy = 85;
    var n = p.N;
    var col = (mode === "classical") ? "#26a0b8" : "#8b6fe0";
    // system node
    svg.appendChild(el("circle", { cx: sx, cy: sy, r: 14, fill: "none", stroke: col, "stroke-width": 2 }));
    svg.appendChild(el("text", { x: sx, y: sy + 4, "text-anchor": "middle", "font-size": 12, fill: col, "font-weight": 700 }, "S"));
    // environment dots on an arc grid
    var perRow = Math.min(n, 20);
    var rows = Math.ceil(n / perRow);
    for (var i = 0; i < n; i++) {
      var row = Math.floor(i / perRow), colIx = i % perRow;
      var inRow = Math.min(perRow, n - row * perRow);
      var ex = 160 + colIx * ((720 - 190) / Math.max(inRow, perRow) );
      var ey = sy - (rows - 1) * 22 + row * 44;
      var r = n <= 20 ? 7 : 5;
      svg.appendChild(el("circle", { cx: ex, cy: ey, r: r, fill: "none", stroke: "#555", "stroke-width": 1.3 }));
      // record pulse traveling from S to this env qubit (CSS keyframe opacity;
      // reduced-motion turns it into a static half-lit dot)
      var pulse = el("circle", { cx: ex, cy: ey, r: Math.max(2, r - 3), fill: col });
      pulse.style.animation = "dw-pulse 2.6s linear infinite";
      pulse.style.animationDelay = (0.9 * i / n).toFixed(2) + "s";
      svg.appendChild(pulse);
      if (i < Math.min(n, 6) || n <= 20) {
        svg.appendChild(el("line", { x1: sx + 16, y1: sy, x2: ex - r - 3, y2: ey, stroke: "#333", "stroke-width": 1 }));
      }
    }
    var cap = document.getElementById("dw-schem-cap");
    if (mode === "classical") {
      cap.textContent = "Classical broadcast: one macro-bit copied into " + n + " agents. Every record is complete; none is exclusive; the global state is mixed (casBroadcast_not_pure).";
    } else {
      cap.textContent = "Branching: the system imprints one record per environment qubit (overlap s = " + p.s.toFixed(2) + "). At s = 0 and N = 2 this is exactly the (|000⟩+|111⟩)/√2 state verified in-kernel (ghz_reduced_system).";
    }
  }

  function renderAll() {
    drawPlot();
    drawReadouts();
    drawTable();
    drawSchematic();
  }

  ["dw-N", "dw-s", "dw-d"].forEach(function(id) {
    document.getElementById(id).addEventListener("input", renderAll);
  });
  Array.prototype.forEach.call(document.getElementsByName("mode"), function(elm) {
    elm.addEventListener("change", renderAll);
  });
  document.getElementById("btn-lean").addEventListener("click", function() {
    document.getElementById("dw-N").value = 2;
    document.getElementById("dw-s").value = 0;
    document.getElementById("dw-d").value = 0.5;
    renderAll();
  });
  document.getElementById("btn-decohered").addEventListener("click", function() {
    document.getElementById("dw-s").value = 0.05;
    renderAll();
  });
  document.getElementById("btn-fuzzy").addEventListener("click", function() {
    document.getElementById("dw-s").value = 0.8;
    renderAll();
  });

  selfCheck();
  renderAll();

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
