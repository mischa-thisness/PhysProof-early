// Interactive Physics & Information Laboratories (/labs)
// Four client-side analytical/numerical sandboxes anchored strictly to verified
// Lean 4 declarations in PhysProof:
//   1. #wilson-plaquette        — Wilson SU(N) Lattice Plaquette & Activated Gibbs Weight
//   2. #pauli-jordan-lightcone  — Pauli–Jordan Causal Lightcone & Microcausality
//   3. #quantum-darwinism       — Quantum Darwinism Redundancy Plateau & Objectivity Bound
//   4. #grid-isoperimetry       — 2D Grid Isoperimetry & Entanglement Cut (with OPEN linear area-law target)
//
// Browser curves and interactive controls evaluate closed-form analytical or
// finite-grid expressions in JavaScript for visual exploration; they are NOT
// executed inside the Lean 4 kernel. Every cited .lean file path and Lean
// declaration name is verified against PhysProof/**/*.lean by regression tests.

export const LABS_CSS = `
:root {
  --labs-paper: #f7f5f0;
  --labs-slate: #0c1017;
  --labs-forest: #1f3a2e;
  --labs-teal: #2a7f7b;
  --labs-bg: var(--labs-paper);
  --labs-surface: #ffffff;
  --labs-surface-2: #efeae0;
  --labs-ink: var(--labs-forest);
  --labs-ink-soft: #3d5247;
  --labs-ink-mute: #61746a;
  --labs-border: rgba(31, 58, 46, 0.16);
  --labs-border-strong: rgba(31, 58, 46, 0.30);
  --labs-accent: var(--labs-teal);
  --labs-accent-soft: rgba(42, 127, 123, 0.12);
  --labs-ok: #1b6b46;
  --labs-ok-bg: rgba(27, 107, 70, 0.11);
  --labs-warn: #9a5b13;
  --labs-warn-bg: rgba(154, 91, 19, 0.12);
  --labs-bad: #a62c2b;
  --labs-bad-bg: rgba(166, 44, 43, 0.11);
  --labs-shadow: 0 12px 32px rgba(12, 16, 23, 0.06);
  --labs-font-serif: 'Newsreader', 'Crimson Pro', Georgia, serif;
  --labs-font-sans: 'Source Sans 3', 'Inter', system-ui, -apple-system, sans-serif;
  --labs-font-mono: 'JetBrains Mono', ui-monospace, SFMono-Regular, Menlo, monospace;
}

@media (prefers-color-scheme: dark) {
  html:not([data-pp-theme="light"]) {
    --labs-bg: var(--labs-slate);
    --labs-surface: #131923;
    --labs-surface-2: #1a2230;
    --labs-ink: #e8efe9;
    --labs-ink-soft: #b2c2b8;
    --labs-ink-mute: #7f9288;
    --labs-border: rgba(232, 239, 233, 0.12);
    --labs-border-strong: rgba(42, 127, 123, 0.48);
    --labs-accent: #47b3ad;
    --labs-accent-soft: rgba(71, 179, 173, 0.15);
    --labs-ok: #4ade80;
    --labs-ok-bg: rgba(74, 222, 128, 0.13);
    --labs-warn: #fbbf24;
    --labs-warn-bg: rgba(251, 191, 36, 0.14);
    --labs-bad: #f87171;
    --labs-bad-bg: rgba(248, 113, 113, 0.14);
    --labs-shadow: 0 16px 40px rgba(0, 0, 0, 0.38);
  }
}

html[data-pp-theme="dark"] {
  --labs-bg: var(--labs-slate);
  --labs-surface: #131923;
  --labs-surface-2: #1a2230;
  --labs-ink: #e8efe9;
  --labs-ink-soft: #b2c2b8;
  --labs-ink-mute: #7f9288;
  --labs-border: rgba(232, 239, 233, 0.12);
  --labs-border-strong: rgba(42, 127, 123, 0.48);
  --labs-accent: #47b3ad;
  --labs-accent-soft: rgba(71, 179, 173, 0.15);
  --labs-ok: #4ade80;
  --labs-ok-bg: rgba(74, 222, 128, 0.13);
  --labs-warn: #fbbf24;
  --labs-warn-bg: rgba(251, 191, 36, 0.14);
  --labs-bad: #f87171;
  --labs-bad-bg: rgba(248, 113, 113, 0.14);
  --labs-shadow: 0 16px 40px rgba(0, 0, 0, 0.38);
}

*, *::before, *::after { box-sizing: border-box; }
html, body {
  margin: 0;
  padding: 0;
  background: var(--labs-bg);
  color: var(--labs-ink);
  font-family: var(--labs-font-sans);
  line-height: 1.55;
  -webkit-font-smoothing: antialiased;
}

.labs-wrap {
  max-width: 1240px;
  margin: 0 auto;
  padding: 28px 24px 88px;
}

.labs-hero {
  border-bottom: 1px solid var(--labs-border);
  padding-bottom: 22px;
  margin-bottom: 20px;
}

.labs-eyebrow {
  font: 600 11px/1.3 var(--labs-font-mono);
  letter-spacing: 0.12em;
  text-transform: uppercase;
  color: var(--labs-accent);
  margin: 0 0 8px;
}

.labs-hero h1 {
  font: 600 clamp(28px, 3.8vw, 42px)/1.14 var(--labs-font-serif);
  letter-spacing: -0.015em;
  margin: 0 0 10px;
  color: var(--labs-ink);
}

.labs-lede {
  max-width: 860px;
  font-size: 16.5px;
  color: var(--labs-ink-soft);
  margin: 0;
}

.labs-honesty-banner {
  margin-top: 14px;
  padding: 11px 14px;
  border-radius: 8px;
  border: 1px solid var(--labs-border-strong);
  background: var(--labs-accent-soft);
  font-size: 13px;
  color: var(--labs-ink);
}
.labs-honesty-banner strong {
  font-family: var(--labs-font-mono);
  font-size: 11.5px;
  text-transform: uppercase;
  letter-spacing: 0.06em;
  color: var(--labs-accent);
}

.labs-tablist {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin: 18px 0 0;
}

.labs-tab {
  appearance: none;
  border: 1px solid var(--labs-border);
  background: var(--labs-surface);
  color: var(--labs-ink-soft);
  font: 600 13.5px/1.25 var(--labs-font-sans);
  padding: 10px 15px;
  border-radius: 8px;
  cursor: pointer;
  display: inline-flex;
  align-items: center;
  gap: 8px;
  transition: border-color 0.15s ease, background 0.15s ease, color 0.15s ease;
}

.labs-tab:hover {
  border-color: var(--labs-border-strong);
  color: var(--labs-ink);
}

.labs-tab[aria-selected="true"] {
  background: var(--labs-accent-soft);
  border-color: var(--labs-accent);
  color: var(--labs-ink);
  box-shadow: inset 0 0 0 1px var(--labs-accent);
}

.labs-tab-num {
  font: 600 11px/1 var(--labs-font-mono);
  padding: 3px 6px;
  border-radius: 4px;
  background: var(--labs-surface-2);
  color: var(--labs-accent);
}

.labs-panel {
  margin-top: 22px;
}
.labs-panel[hidden] {
  display: none !important;
}

.labs-section-head {
  display: flex;
  flex-wrap: wrap;
  align-items: baseline;
  justify-content: space-between;
  gap: 12px;
  margin-bottom: 16px;
}

.labs-section-head h2 {
  font: 600 25px/1.2 var(--labs-font-serif);
  margin: 0;
}

.labs-kernel-badge {
  font: 500 11.5px/1.3 var(--labs-font-mono);
  padding: 4px 10px;
  border-radius: 999px;
  background: var(--labs-ok-bg);
  color: var(--labs-ok);
  border: 1px solid currentColor;
}
.labs-kernel-badge.has-open {
  background: var(--labs-warn-bg);
  color: var(--labs-warn);
}

.labs-grid-2 {
  display: grid;
  grid-template-columns: minmax(310px, 410px) minmax(0, 1fr);
  gap: 20px;
  align-items: start;
}

.labs-card {
  background: var(--labs-surface);
  border: 1px solid var(--labs-border);
  border-radius: 12px;
  padding: 18px 20px;
  box-shadow: var(--labs-shadow);
}

.labs-card h3 {
  font: 600 17px/1.3 var(--labs-font-serif);
  margin: 0 0 8px;
}

.labs-preset-row {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
  margin-bottom: 14px;
}

.labs-preset-btn {
  appearance: none;
  border: 1px solid var(--labs-border);
  background: var(--labs-surface-2);
  color: var(--labs-ink-soft);
  font: 600 12px/1.25 var(--labs-font-sans);
  padding: 6px 10px;
  border-radius: 6px;
  cursor: pointer;
}
.labs-preset-btn:hover, .labs-preset-btn.is-active {
  border-color: var(--labs-accent);
  background: var(--labs-accent-soft);
  color: var(--labs-ink);
}

.labs-slider-row {
  margin-bottom: 12px;
}
.labs-slider-row label {
  display: flex;
  justify-content: space-between;
  font-size: 12.5px;
  font-weight: 600;
  color: var(--labs-ink-soft);
  margin-bottom: 4px;
}
.labs-slider-row label output {
  font-family: var(--labs-font-mono);
  color: var(--labs-ink);
}
.labs-slider-row input[type="range"] {
  width: 100%;
  accent-color: var(--labs-accent);
}

.labs-metrics {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(140px, 1fr));
  gap: 10px;
  margin: 12px 0;
}
.labs-metric {
  padding: 10px 12px;
  border-radius: 8px;
  background: var(--labs-surface-2);
  border: 1px solid var(--labs-border);
}
.labs-metric .k {
  display: block;
  font: 600 11px/1.2 var(--labs-font-mono);
  text-transform: uppercase;
  letter-spacing: 0.05em;
  color: var(--labs-ink-mute);
}
.labs-metric .v {
  display: block;
  font: 700 17px/1.3 var(--labs-font-mono);
  margin-top: 3px;
  color: var(--labs-ink);
}

.labs-svg-stage {
  width: 100%;
  height: auto;
  display: block;
  background: var(--labs-surface-2);
  border: 1px solid var(--labs-border);
  border-radius: 10px;
}

.labs-sim-note {
  font-size: 12px;
  color: var(--labs-ink-mute);
  margin: 8px 0 0;
}

.labs-scope-box {
  margin-top: 14px;
  padding: 12px 14px;
  border-radius: 8px;
  border-left: 3px solid var(--labs-accent);
  background: var(--labs-surface-2);
  font-size: 13px;
  color: var(--labs-ink-soft);
}
.labs-scope-box.is-open-warning {
  border-left-color: var(--labs-warn);
  background: var(--labs-warn-bg);
  color: var(--labs-ink);
}

.labs-decl-list {
  list-style: none;
  padding: 0;
  margin: 12px 0 0;
  display: grid;
  gap: 8px;
}
.labs-decl-item {
  padding: 9px 11px;
  border-radius: 8px;
  border: 1px solid var(--labs-border);
  background: var(--labs-surface-2);
  font-size: 12.5px;
}
.labs-decl-item code.decl-fqn {
  font: 600 12px/1.35 var(--labs-font-mono);
  color: var(--labs-accent);
  word-break: break-all;
}
.labs-decl-meta {
  display: flex;
  flex-wrap: wrap;
  justify-content: space-between;
  gap: 6px;
  margin-top: 3px;
  font: 500 11px/1.3 var(--labs-font-mono);
  color: var(--labs-ink-mute);
}
.labs-status-pill {
  padding: 1px 7px;
  border-radius: 999px;
  font: 700 11px/1.3 var(--labs-font-mono);
}
.labs-status-pill.proved {
  background: var(--labs-ok-bg);
  color: var(--labs-ok);
}
.labs-status-pill.open {
  background: var(--labs-bad-bg);
  color: var(--labs-bad);
}

.iso-grid-board {
  display: grid;
  gap: 5px;
  justify-content: center;
  padding: 14px;
  background: var(--labs-surface-2);
  border: 1px solid var(--labs-border);
  border-radius: 10px;
}
.iso-cell {
  width: 40px;
  height: 40px;
  border-radius: 6px;
  border: 1.5px solid var(--labs-border-strong);
  background: var(--labs-surface);
  color: var(--labs-ink-mute);
  font: 700 11px/1 var(--labs-font-mono);
  cursor: pointer;
  transition: background 0.12s ease, border-color 0.12s ease, color 0.12s ease;
}
.iso-cell[aria-pressed="true"] {
  background: var(--labs-accent);
  border-color: var(--labs-accent);
  color: #ffffff;
}

@media (max-width: 920px) {
  .labs-grid-2 { grid-template-columns: 1fr; }
}
`;

export const LABS_JS = String.raw`
(function () {
  'use strict';

  var TAB_IDS = ['wilson-plaquette', 'pauli-jordan-lightcone', 'quantum-darwinism', 'grid-isoperimetry'];
  var LEGACY_HASH_MAP = {
    'counterfactuals': 'wilson-plaquette',
    'nerve-cohomology': 'pauli-jordan-lightcone',
    'proof-economy': 'quantum-darwinism'
  };

  function $(id) { return document.getElementById(id); }

  function activateTab(tabId, pushHash) {
    var resolved = LEGACY_HASH_MAP[tabId] || tabId;
    if (TAB_IDS.indexOf(resolved) < 0) resolved = TAB_IDS[0];
    TAB_IDS.forEach(function (id) {
      var btn = $('tab-' + id);
      var panel = $(id);
      var active = (id === resolved);
      if (btn) {
        btn.setAttribute('aria-selected', active ? 'true' : 'false');
        btn.tabIndex = active ? 0 : -1;
      }
      if (panel) panel.hidden = !active;
    });
    if (pushHash) {
      try { history.replaceState(null, '', '#' + resolved); } catch (_) {}
    }
  }

  function initTabs() {
    TAB_IDS.forEach(function (id, idx) {
      var btn = $('tab-' + id);
      if (!btn) return;
      btn.addEventListener('click', function () { activateTab(id, true); });
      btn.addEventListener('keydown', function (ev) {
        var nextIdx = -1;
        if (ev.key === 'ArrowRight') nextIdx = (idx + 1) % TAB_IDS.length;
        else if (ev.key === 'ArrowLeft') nextIdx = (idx - 1 + TAB_IDS.length) % TAB_IDS.length;
        else if (ev.key === 'Home') nextIdx = 0;
        else if (ev.key === 'End') nextIdx = TAB_IDS.length - 1;
        if (nextIdx >= 0) {
          ev.preventDefault();
          var targetId = TAB_IDS[nextIdx];
          activateTab(targetId, true);
          var nextBtn = $('tab-' + targetId);
          if (nextBtn) nextBtn.focus();
        }
      });
    });
    var rawHash = (location.hash || '').replace(/^#/, '');
    if (rawHash) activateTab(rawHash, false);
    window.addEventListener('hashchange', function () {
      var h = (location.hash || '').replace(/^#/, '');
      if (h) activateTab(h, false);
    });
  }

  // =========================================================================
  // LAB 1: Wilson SU(N) Lattice Plaquette & Activated Gibbs Weight
  // =========================================================================
  function updateWilsonLab() {
    var beta = parseFloat($('wp-beta').value);
    var thetaDeg = parseFloat($('wp-theta').value);
    var theta = thetaDeg * Math.PI / 180;
    $('wp-beta-out').textContent = beta.toFixed(2);
    $('wp-theta-out').textContent = thetaDeg.toFixed(0) + '° (' + (theta / Math.PI).toFixed(2) + 'π)';

    var obs = Math.cos(theta); // SU(2) normalized (1/2) Re tr U_p = cos(theta) in [-1, 1]
    var sp = 1 - obs;          // plaqAction in [0, 2]
    var act = Math.exp(beta * (2 - sp)) - 1; // activity beta s_p >= 0
    var pAct = 1 - Math.exp(-beta * (2 - sp)); // activationProbability in [0, 1 - exp(-2*beta)]
    var pCeil = 1 - Math.exp(-2 * beta);
    var linCeil = 2 * beta;

    $('wp-ro-sp').textContent = sp.toFixed(4);
    $('wp-ro-act').textContent = act.toFixed(4);
    $('wp-ro-prob').textContent = pAct.toFixed(4);
    $('wp-ro-ceil').textContent = pCeil.toFixed(4) + ' ≤ ' + linCeil.toFixed(2);

    var svg = $('wp-svg');
    if (!svg) return;
    var W = 560, H = 230, padL = 48, padR = 20, padT = 22, padB = 34;
    var pw = W - padL - padR, ph = H - padT - padB;
    var ptsSp = [], ptsProb = [];
    for (var k = 0; k <= 60; k++) {
      var th = (k / 60) * Math.PI;
      var sVal = 1 - Math.cos(th);
      var prVal = 1 - Math.exp(-beta * (2 - sVal));
      var x = padL + (k / 60) * pw;
      var ySp = padT + ph - (sVal / 2) * ph;
      var yPr = padT + ph - prVal * ph;
      ptsSp.push(x.toFixed(1) + ',' + ySp.toFixed(1));
      ptsProb.push(x.toFixed(1) + ',' + yPr.toFixed(1));
    }
    var curX = padL + (theta / Math.PI) * pw;
    var curYSp = padT + ph - (sp / 2) * ph;
    var curYPr = padT + ph - pAct * ph;
    var ceilY = padT + ph - pCeil * ph;

    svg.setAttribute('viewBox', '0 0 ' + W + ' ' + H);
    svg.innerHTML = ''
      + '<line x1="' + padL + '" y1="' + (padT + ph) + '" x2="' + (W - padR) + '" y2="' + (padT + ph) + '" stroke="currentColor" stroke-opacity="0.25"/>'
      + '<line x1="' + padL + '" y1="' + padT + '" x2="' + padL + '" y2="' + (padT + ph) + '" stroke="currentColor" stroke-opacity="0.25"/>'
      + '<line x1="' + padL + '" y1="' + ceilY.toFixed(1) + '" x2="' + (W - padR) + '" y2="' + ceilY.toFixed(1) + '" stroke="#9a5b13" stroke-width="1.3" stroke-dasharray="5 4"/>'
      + '<polyline points="' + ptsSp.join(' ') + '" fill="none" stroke="#2a7f7b" stroke-width="2.4"/>'
      + '<polyline points="' + ptsProb.join(' ') + '" fill="none" stroke="#1b6b46" stroke-width="2.2" stroke-dasharray="6 3"/>'
      + '<line x1="' + curX.toFixed(1) + '" y1="' + padT + '" x2="' + curX.toFixed(1) + '" y2="' + (padT + ph) + '" stroke="currentColor" stroke-opacity="0.22" stroke-dasharray="3 3"/>'
      + '<circle cx="' + curX.toFixed(1) + '" cy="' + curYSp.toFixed(1) + '" r="5" fill="#2a7f7b"/>'
      + '<circle cx="' + curX.toFixed(1) + '" cy="' + curYPr.toFixed(1) + '" r="5" fill="#1b6b46"/>'
      + '<text x="' + (padL + 6) + '" y="' + (padT + 13) + '" font-size="11" fill="#2a7f7b" font-family="monospace">plaqAction s_p(θ)/2 ∈ [0, 1] (scaled ×1/2)</text>'
      + '<text x="' + (padL + 6) + '" y="' + (padT + 27) + '" font-size="11" fill="#1b6b46" font-family="monospace">activationProbability(β, s_p) ≤ 1 − exp(−2β)</text>'
      + '<text x="' + padL + '" y="' + (H - 10) + '" font-size="11" fill="currentColor" opacity="0.72" font-family="monospace">θ = 0 (U = 1, s_p = 0)</text>'
      + '<text x="' + (W - padR) + '" y="' + (H - 10) + '" text-anchor="end" font-size="11" fill="currentColor" opacity="0.72" font-family="monospace">θ = π (centerFlip, s_p = 2)</text>';
  }

  function initWilsonLab() {
    ['wp-beta', 'wp-theta'].forEach(function (id) {
      var el = $(id);
      if (el) el.addEventListener('input', updateWilsonLab);
    });
    document.querySelectorAll('[data-wp-preset]').forEach(function (btn) {
      btn.addEventListener('click', function () {
        document.querySelectorAll('[data-wp-preset]').forEach(function (b) { b.classList.toggle('is-active', b === btn); });
        var mode = btn.getAttribute('data-wp-preset');
        if (mode === 'identity') { $('wp-theta').value = '0'; }
        else if (mode === 'orthogonal') { $('wp-theta').value = '90'; }
        else if (mode === 'centerflip') { $('wp-theta').value = '180'; }
        updateWilsonLab();
      });
    });
    updateWilsonLab();
  }

  // =========================================================================
  // LAB 2: Pauli–Jordan Causal Lightcone & Microcausality
  // =========================================================================
  function besselJ0Approx(u) {
    // Client-side numerical quadrature of J_0(u) = (1/pi) int_0^pi cos(u sin t) dt for visual illustration
    var n = 48, acc = 0;
    for (var i = 0; i < n; i++) {
      var t = ((i + 0.5) / n) * Math.PI;
      acc += Math.cos(u * Math.sin(t));
    }
    return acc / n;
  }

  function updatePauliJordanLab() {
    var dt = parseFloat($('pj-dt').value);
    var dx = parseFloat($('pj-dx').value);
    var mass = parseFloat($('pj-mass').value);
    var rad = parseFloat($('pj-rad').value);
    $('pj-dt-out').textContent = dt.toFixed(2);
    $('pj-dx-out').textContent = dx.toFixed(2);
    $('pj-mass-out').textContent = mass.toFixed(2);
    $('pj-rad-out').textContent = rad.toFixed(2);

    var lorentzSq = -(dt * dt) + (dx * dx);
    // Conservative support check: every z = x - y with ||x - x0|| <= rad, ||y - y0|| <= rad spacelike when |dx| - 2*rad > |dt| + 2*rad
    var minDx = Math.max(0, Math.abs(dx) - 2 * rad);
    var maxDt = Math.abs(dt) + 2 * rad;
    var supportSpacelike = (minDx > maxDt) && (lorentzSq > 0);
    var pointSpacelike = lorentzSq > 0;

    $('pj-ro-z2').textContent = lorentzSq.toFixed(3);
    $('pj-ro-regime').textContent = supportSpacelike ? 'Spacelike support (lorentzInner z z > 0)' : (pointSpacelike ? 'Ball grazes cone' : 'Causal / timelike (lorentzInner z z ≤ 0)');
    $('pj-ro-comm').textContent = supportSpacelike ? '[φ(f), φ(g)]ψ = 0' : 'Inside causal support';
    $('pj-ro-comm').style.color = supportSpacelike ? 'var(--labs-ok)' : 'var(--labs-warn)';

    var svg = $('pj-svg');
    if (!svg) return;
    var W = 560, H = 240, cx = 165, cy = 120, scale = 30;
    var coneSpan = 3.4 * scale;
    var px = cx + dx * scale;
    var py = cy - dt * scale;
    var rPx = Math.max(3, 2 * rad * scale);

    // Right-hand panel: 1+1D toy Bessel J_0(m*tau) slice along |dx| at fixed dt (separate from 3+1D Lean proof)
    var sliceL = 330, sliceR = 540, sliceY = 120, sliceW = sliceR - sliceL;
    var slicePts = [];
    for (var s = 0; s <= 80; s++) {
      var xVal = (s / 80) * 3.5;
      var z2 = -(dt * dt) + xVal * xVal;
      var amp = 0;
      if (z2 < 0) {
        var tau = Math.sqrt(-z2);
        var signT = dt >= 0 ? 1 : -1;
        amp = signT * besselJ0Approx(mass * tau);
      }
      var sx = sliceL + (xVal / 3.5) * sliceW;
      var sy = sliceY - amp * 68;
      slicePts.push(sx.toFixed(1) + ',' + sy.toFixed(1));
    }
    var coneEdgeX = sliceL + (Math.min(3.5, Math.abs(dt)) / 3.5) * sliceW;

    svg.setAttribute('viewBox', '0 0 ' + W + ' ' + H);
    svg.innerHTML = ''
      + '<polygon points="' + cx + ',' + cy + ' ' + (cx - coneSpan) + ',' + (cy - coneSpan) + ' ' + (cx + coneSpan) + ',' + (cy - coneSpan) + '" fill="rgba(154,91,19,0.13)"/>'
      + '<polygon points="' + cx + ',' + cy + ' ' + (cx - coneSpan) + ',' + (cy + coneSpan) + ' ' + (cx + coneSpan) + ',' + (cy + coneSpan) + '" fill="rgba(154,91,19,0.13)"/>'
      + '<line x1="' + (cx - coneSpan) + '" y1="' + (cy - coneSpan) + '" x2="' + (cx + coneSpan) + '" y2="' + (cy + coneSpan) + '" stroke="#9a5b13" stroke-width="1.5" stroke-dasharray="4 3"/>'
      + '<line x1="' + (cx - coneSpan) + '" y1="' + (cy + coneSpan) + '" x2="' + (cx + coneSpan) + '" y2="' + (cy - coneSpan) + '" stroke="#9a5b13" stroke-width="1.5" stroke-dasharray="4 3"/>'
      + '<line x1="' + (cx - coneSpan) + '" y1="' + cy + '" x2="' + (cx + coneSpan) + '" y2="' + cy + '" stroke="currentColor" stroke-opacity="0.22"/>'
      + '<line x1="' + cx + '" y1="' + (cy - coneSpan) + '" x2="' + cx + '" y2="' + (cy + coneSpan) + '" stroke="currentColor" stroke-opacity="0.22"/>'
      + '<circle cx="' + px.toFixed(1) + '" cy="' + py.toFixed(1) + '" r="' + rPx.toFixed(1) + '" fill="' + (supportSpacelike ? 'rgba(27,107,70,0.18)' : 'rgba(166,44,43,0.18)') + '" stroke="' + (supportSpacelike ? '#1b6b46' : '#a62c2b') + '" stroke-width="1.8"/>'
      + '<circle cx="' + px.toFixed(1) + '" cy="' + py.toFixed(1) + '" r="3.8" fill="' + (supportSpacelike ? '#1b6b46' : '#a62c2b') + '"/>'
      + '<text x="' + cx + '" y="16" text-anchor="middle" font-size="11" fill="currentColor" font-family="monospace">Minkowski ℝ⁴ (Δx, Δt) cone</text>'
      + '<text x="' + cx + '" y="' + (H - 8) + '" text-anchor="middle" font-size="11" fill="currentColor" opacity="0.72" font-family="monospace">Spacelike: lorentzInner z z &gt; 0</text>'
      + '<line x1="' + sliceL + '" y1="' + sliceY + '" x2="' + sliceR + '" y2="' + sliceY + '" stroke="currentColor" stroke-opacity="0.25"/>'
      + '<line x1="' + coneEdgeX.toFixed(1) + '" y1="28" x2="' + coneEdgeX.toFixed(1) + '" y2="' + (H - 28) + '" stroke="#9a5b13" stroke-width="1.2" stroke-dasharray="3 3"/>'
      + '<polyline points="' + slicePts.join(' ') + '" fill="none" stroke="#2a7f7b" stroke-width="2.2"/>'
      + '<text x="' + ((sliceL + sliceR) / 2) + '" y="16" text-anchor="middle" font-size="11" fill="currentColor" font-family="monospace">1+1D toy J₀(mτ) slice (0 for |Δx| &gt; |Δt|)</text>'
      + '<text x="' + sliceR + '" y="' + (H - 8) + '" text-anchor="end" font-size="11" fill="#1b6b46" font-family="monospace">3+1D kernel: ≡ 0 outside cone</text>';
  }

  function initPauliJordanLab() {
    ['pj-dt', 'pj-dx', 'pj-mass', 'pj-rad'].forEach(function (id) {
      var el = $(id);
      if (el) el.addEventListener('input', updatePauliJordanLab);
    });
    document.querySelectorAll('[data-pj-preset]').forEach(function (btn) {
      btn.addEventListener('click', function () {
        document.querySelectorAll('[data-pj-preset]').forEach(function (b) { b.classList.toggle('is-active', b === btn); });
        var p = btn.getAttribute('data-pj-preset');
        if (p === 'spacelike') { $('pj-dt').value = '0.40'; $('pj-dx').value = '2.40'; $('pj-rad').value = '0.30'; }
        else if (p === 'equaltime') { $('pj-dt').value = '0.00'; $('pj-dx').value = '1.80'; $('pj-rad').value = '0.40'; }
        else if (p === 'timelike') { $('pj-dt').value = '2.10'; $('pj-dx').value = '0.50'; $('pj-rad').value = '0.25'; }
        updatePauliJordanLab();
      });
    });
    updatePauliJordanLab();
  }

  // =========================================================================
  // LAB 3: Quantum Darwinism Redundancy Plateau & Sharp Capacity Factor 2
  // =========================================================================
  var qdMode = 'cas';
  var qdSavedGeneral = { n: '12', delta: '0.10', cap: '1.0' };

  function syncDarwinismModeControls() {
    var nEl = $('qd-n'), dEl = $('qd-delta'), cEl = $('qd-cap');
    if (!nEl || !dEl || !cEl) return;
    if (qdMode === 'ghz2') {
      // Fixed N = 2, delta = 1/2, L = 1.0 S(rho_S) witness from broadcastQubitSetup (ObjectivityBound.lean)
      nEl.disabled = true; dEl.disabled = true; cEl.disabled = true;
      dEl.min = '0.00'; cEl.min = '0.5';
      nEl.value = '2'; dEl.value = '0.50'; cEl.value = '1.0';
    } else if (qdMode === 'bell2') {
      // Fixed N = 2, delta = 0, L = 0.5 S(rho_S) two-Bell-pair witness from bellPairSetup (ObjectivitySharpness.lean)
      nEl.disabled = true; dEl.disabled = true; cEl.disabled = true;
      dEl.min = '0.00'; cEl.min = '0.5';
      nEl.value = '2'; dEl.value = '0.00'; cEl.value = '0.5';
    } else {
      // General-N proved families: casBroadcastSetup N & synergyBroadcastSetup N (1 <= N, 0 <= delta < 1, L >= S)
      nEl.disabled = false; dEl.disabled = false; cEl.disabled = false;
      dEl.min = '0.05'; cEl.min = '1.0';
      nEl.value = qdSavedGeneral.n;
      dEl.value = qdSavedGeneral.delta;
      cEl.value = parseFloat(qdSavedGeneral.cap) < 1.0 ? '1.0' : qdSavedGeneral.cap;
    }
  }

  function updateDarwinismLab() {
    var nEl = $('qd-n'), dEl = $('qd-delta'), cEl = $('qd-cap');
    if (qdMode === 'cas' || qdMode === 'synergy') {
      qdSavedGeneral.n = nEl.value;
      qdSavedGeneral.delta = dEl.value;
      qdSavedGeneral.cap = cEl.value;
    }
    var N = parseInt(nEl.value, 10);
    var delta = parseFloat(dEl.value);
    var capL = parseFloat(cEl.value);
    var fixedTag = (qdMode === 'ghz2' || qdMode === 'bell2') ? ' (fixed in Lean)' : '';
    $('qd-n-out').textContent = String(N) + fixedTag;
    $('qd-delta-out').textContent = delta.toFixed(2) + fixedTag;
    $('qd-cap-out').textContent = capL.toFixed(2) + ' S(ρ_S)';

    var sSys = 1.0; // Normalized in units of S(rho_S) > 0 (cancels identically in msf and capacity ratios)
    var thresh = (1 - delta) * sSys;
    var qCeil = (2 * N * capL) / thresh;
    var cCeil = (N * capL) / thresh;

    var curve = [];
    var kMin = N + 1;
    for (var k = 0; k <= N; k++) {
      var info = 0;
      if (k === 0) {
        info = 0;
      } else if (qdMode === 'cas') {
        // casBroadcastSetup N (ClassicalBroadcast.lean): I(S:empty)=0, I(S:F)=S for all nonempty F (including F=univ!)
        info = 1.0;
      } else if (qdMode === 'ghz2') {
        // broadcastQubitSetup (ObjectivityBound.lean, fixed N=2): k=0 -> 0, k=1 -> S, k=2 -> 2S
        info = (k < N) ? 1.0 : 2.0;
      } else if (qdMode === 'bell2') {
        // bellPair_mutualInfo (ObjectivitySharpness.lean, fixed N=2): linear I(S:F_k) = k * S(rho_S) -> 0, S, 2S
        info = 1.0 * k;
      } else {
        // synergyBroadcastSetup N (SynergyBroadcast.lean): I(S:F)=0 for proper F (k < N), I(S:univ)=S at k = N
        info = (k < N) ? 0.0 : 1.0;
      }
      curve.push(info);
      if (k >= 1 && info + 1e-12 >= thresh && k < kMin) kMin = k;
    }
    var rExact = kMin <= N ? (N / kMin) : 0;
    var rStr = kMin <= N ? (N % kMin === 0 ? String(N / kMin) : rExact.toFixed(2)) : '0';

    $('qd-ro-r').textContent = rStr + ' (k_δ = ' + (kMin <= N ? kMin : '—') + ', f_δ = ' + (kMin <= N ? kMin + '/' + N : '—') + ')';
    $('qd-ro-qceil').textContent = qCeil.toFixed(2);
    $('qd-ro-cceil').textContent = cCeil.toFixed(2);
    if (qdMode === 'cas') {
      $('qd-ro-gap').textContent = 'Classical broadcast plateau (ceiling S; Holevo holds)';
    } else if (qdMode === 'ghz2') {
      $('qd-ro-gap').textContent = 'Fixed N=2, δ=1/2: k=1 plateau S, k=2 pure rise 2S';
    } else if (qdMode === 'bell2') {
      $('qd-ro-gap').textContent = 'Fixed N=2, δ=0, L=S/2: linear k·S saturates 2NL/S = 2';
    } else {
      $('qd-ro-gap').textContent = 'XOR synergy: proper fragments I = 0, R_δ = 1';
    }

    var svg = $('qd-svg');
    if (!svg) return;
    var W = 560, H = 230, padL = 48, padR = 20, padT = 22, padB = 34;
    var pw = W - padL - padR, ph = H - padT - padB;
    var pts = curve.map(function (val, k) {
      var x = padL + (k / N) * pw;
      var y = padT + ph - (val / 2.0) * ph;
      return x.toFixed(1) + ',' + y.toFixed(1);
    });
    var yThresh = padT + ph - (thresh / 2.0) * ph;
    var yClassical = padT + ph - (1.0 / 2.0) * ph;

    svg.setAttribute('viewBox', '0 0 ' + W + ' ' + H);
    svg.innerHTML = ''
      + '<line x1="' + padL + '" y1="' + (padT + ph) + '" x2="' + (W - padR) + '" y2="' + (padT + ph) + '" stroke="currentColor" stroke-opacity="0.25"/>'
      + '<line x1="' + padL + '" y1="' + padT + '" x2="' + padL + '" y2="' + (padT + ph) + '" stroke="currentColor" stroke-opacity="0.25"/>'
      + '<line x1="' + padL + '" y1="' + yClassical.toFixed(1) + '" x2="' + (W - padR) + '" y2="' + yClassical.toFixed(1) + '" stroke="currentColor" stroke-opacity="0.22" stroke-dasharray="3 3"/>'
      + '<line x1="' + padL + '" y1="' + yThresh.toFixed(1) + '" x2="' + (W - padR) + '" y2="' + yThresh.toFixed(1) + '" stroke="#9a5b13" stroke-width="1.5" stroke-dasharray="5 4"/>'
      + '<polyline points="' + pts.join(' ') + '" fill="none" stroke="#2a7f7b" stroke-width="2.5"/>'
      + curve.map(function (val, k) {
        var x = padL + (k / N) * pw;
        var y = padT + ph - (val / 2.0) * ph;
        return '<circle cx="' + x.toFixed(1) + '" cy="' + y.toFixed(1) + '" r="3.6" fill="#2a7f7b"/>';
      }).join('')
      + '<text x="' + (padL + 6) + '" y="' + Math.max(padT + 25, yThresh - 5).toFixed(1) + '" font-size="11" fill="#9a5b13" font-family="monospace">(1 − δ) S(ρ_S) = ' + thresh.toFixed(2) + ' S(ρ_S)</text>'
      + '<text x="' + (padL + 6) + '" y="' + (padT + 13) + '" font-size="11" fill="currentColor" opacity="0.78" font-family="monospace">Pure global ceiling 2 S(ρ_S) (classical ceiling: 1 S(ρ_S))</text>'
      + '<text x="' + padL + '" y="' + (H - 10) + '" font-size="11" fill="currentColor" opacity="0.72" font-family="monospace">k = 0</text>'
      + '<text x="' + (W - padR) + '" y="' + (H - 10) + '" text-anchor="end" font-size="11" fill="currentColor" opacity="0.72" font-family="monospace">k = N = ' + N + ' fragments</text>';
  }

  function initDarwinismLab() {
    ['qd-n', 'qd-delta', 'qd-cap'].forEach(function (id) {
      var el = $(id);
      if (el) el.addEventListener('input', updateDarwinismLab);
    });
    document.querySelectorAll('[data-qd-mode]').forEach(function (btn) {
      btn.addEventListener('click', function () {
        document.querySelectorAll('[data-qd-mode]').forEach(function (b) { b.classList.toggle('is-active', b === btn); });
        qdMode = btn.getAttribute('data-qd-mode') || 'cas';
        syncDarwinismModeControls();
        updateDarwinismLab();
      });
    });
    syncDarwinismModeControls();
    updateDarwinismLab();
  }

  // =========================================================================
  // LAB 4: 2D Grid Isoperimetry & Entanglement Cut
  // =========================================================================
  var gridL = 4;
  var gridCells = {};

  function setGridPreset(preset) {
    gridCells = {};
    if (preset === 'sharp2x2') {
      gridL = 2;
      if ($('iso-l')) $('iso-l').value = '2';
      if ($('iso-l-out')) $('iso-l-out').textContent = '2 × 2';
      gridCells['0,0'] = true; gridCells['0,1'] = true;
    } else if (preset === 'corner') {
      gridCells['0,0'] = true;
    } else if (preset === 'block2x2') {
      gridCells['0,0'] = true; gridCells['0,1'] = true;
      gridCells['1,0'] = true; gridCells['1,1'] = true;
    } else if (preset === 'half') {
      var half = Math.max(1, Math.floor(gridL / 2));
      for (var r = 0; r < gridL; r++) {
        for (var c = 0; c < half; c++) gridCells[r + ',' + c] = true;
      }
    } else if (preset === 'checker') {
      for (var r2 = 0; r2 < gridL; r2++) {
        for (var c2 = 0; c2 < gridL; c2++) {
          if ((r2 + c2) % 2 === 0) gridCells[r2 + ',' + c2] = true;
        }
      }
    }
  }

  function renderGridBoard() {
    var board = $('iso-board');
    if (!board) return;
    board.style.gridTemplateColumns = 'repeat(' + gridL + ', 40px)';
    board.innerHTML = '';
    for (var r = 0; r < gridL; r++) {
      for (var c = 0; c < gridL; c++) {
        var key = r + ',' + c;
        var btn = document.createElement('button');
        btn.type = 'button';
        btn.className = 'iso-cell';
        var on = !!gridCells[key];
        btn.setAttribute('aria-pressed', on ? 'true' : 'false');
        btn.setAttribute('aria-label', 'Site (' + r + ',' + c + ')');
        btn.textContent = on ? 'A' : '·';
        (function (k) {
          btn.addEventListener('click', function () {
            if (gridCells[k]) delete gridCells[k];
            else gridCells[k] = true;
            renderGridBoard();
            updateGridStats();
          });
        })(key);
        board.appendChild(btn);
      }
    }
  }

  function updateGridStats() {
    var qDim = parseInt($('iso-q').value, 10) || 2;
    $('iso-q-out').textContent = 'q = ' + qDim;
    var total = gridL * gridL;
    var cardA = Object.keys(gridCells).length;
    var cardCompl = total - cardA;
    var minCard = Math.min(cardA, cardCompl);

    // Exact undirected ForwardAdjacent edge-cut count |∂A| matching PhysProof.GridAreaLaw.boundary
    var cutEdges = 0;
    for (var r = 0; r < gridL; r++) {
      for (var c = 0; c < gridL; c++) {
        var inA = !!gridCells[r + ',' + c];
        if (r + 1 < gridL && inA !== !!gridCells[(r + 1) + ',' + c]) cutEdges++;
        if (c + 1 < gridL && inA !== !!gridCells[r + ',' + (c + 1)]) cutEdges++;
      }
    }
    var logQ = Math.log(qDim);
    var volBound = minCard * logQ;
    var quadBound = 0.5 * logQ * cutEdges * cutEdges;
    var isoLhs = 2 * minCard;
    var isoRhs = cutEdges * cutEdges;

    $('iso-ro-cards').textContent = '|A|=' + cardA + ', |Aᶜ|=' + cardCompl + ' (min=' + minCard + ')';
    $('iso-ro-bdy').textContent = '|∂A| = ' + cutEdges + ' edges';
    $('iso-ro-iso').textContent = isoLhs + ' ≤ ' + isoRhs + (isoLhs === isoRhs && cardA > 0 ? ' (sharp!)' : ' ✓');
    $('iso-ro-bounds').textContent = 'vol: ' + volBound.toFixed(2) + ' · quad: ' + quadBound.toFixed(2) + ' nats';
  }

  function initGridLab() {
    var lSlider = $('iso-l');
    var qSlider = $('iso-q');
    if (lSlider) {
      lSlider.addEventListener('input', function () {
        gridL = parseInt(lSlider.value, 10) || 4;
        $('iso-l-out').textContent = gridL + ' × ' + gridL;
        setGridPreset('block2x2');
        renderGridBoard();
        updateGridStats();
      });
    }
    if (qSlider) qSlider.addEventListener('input', updateGridStats);
    document.querySelectorAll('[data-iso-preset]').forEach(function (btn) {
      btn.addEventListener('click', function () {
        document.querySelectorAll('[data-iso-preset]').forEach(function (b) { b.classList.toggle('is-active', b === btn); });
        setGridPreset(btn.getAttribute('data-iso-preset') || 'block2x2');
        renderGridBoard();
        updateGridStats();
      });
    });
    setGridPreset('block2x2');
    renderGridBoard();
    updateGridStats();
  }

  function boot() {
    initTabs();
    initWilsonLab();
    initPauliJordanLab();
    initDarwinismLab();
    initGridLab();
  }

  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', boot);
  else boot();
})();
`;

export function renderLabsPage() {
  const html = '<!doctype html>\n<html lang="en">\n<head>\n'
    + '  <meta charset="utf-8">\n'
    + '  <meta name="viewport" content="width=device-width, initial-scale=1">\n'
    + '  <title>Interactive Physics &amp; Information Labs — PhysProof</title>\n'
    + '  <meta name="description" content="Client-side analytical and numerical illustrations of verified Lean 4 theorems in PhysProof: Wilson lattice plaquette bounds, Pauli–Jordan causal support, Quantum Darwinism redundancy, and 2D grid isoperimetry.">\n'
    + '  <style>' + LABS_CSS + '</style>\n'
    + '</head>\n<body>\n'
    + '  <main class="labs-wrap" id="labs-main">\n'
    + '    <header class="labs-hero">\n'
    + '      <p class="labs-eyebrow">PhysProof Interactive Sandboxes · Verified Declaration Anchors</p>\n'
    + '      <h1>Explore the Formulas Behind Proved Bounds &amp; Open Frontiers</h1>\n'
    + '      <p class="labs-lede">Four interactive sandboxes paired directly with real Lean 4 declarations in this repository, separating what the Lean kernel has verified from what remains open.</p>\n'
    + '      <div class="labs-honesty-banner" role="note"><strong>Client-Side Illustration Notice:</strong> All sliders, curves, and lattice grids on this page are browser JavaScript analytical/numerical illustrations of the formulas below — they are not executed by the Lean 4 kernel. Every cited file path and declaration identifier is checked against <code>PhysProof/**/*.lean</code>, and open targets are labeled explicitly.</div>\n'
    + '      <div class="labs-tablist" role="tablist" aria-label="Interactive Physics Laboratories">\n'
    + '        <button class="labs-tab" role="tab" id="tab-wilson-plaquette" aria-selected="true" aria-controls="wilson-plaquette" tabindex="0" type="button"><span class="labs-tab-num">01</span>Wilson SU(N) Plaquette</button>\n'
    + '        <button class="labs-tab" role="tab" id="tab-pauli-jordan-lightcone" aria-selected="false" aria-controls="pauli-jordan-lightcone" tabindex="-1" type="button"><span class="labs-tab-num">02</span>Pauli–Jordan Lightcone</button>\n'
    + '        <button class="labs-tab" role="tab" id="tab-quantum-darwinism" aria-selected="false" aria-controls="quantum-darwinism" tabindex="-1" type="button"><span class="labs-tab-num">03</span>Quantum Darwinism Plateau</button>\n'
    + '        <button class="labs-tab" role="tab" id="tab-grid-isoperimetry" aria-selected="false" aria-controls="grid-isoperimetry" tabindex="-1" type="button"><span class="labs-tab-num">04</span>2D Grid Isoperimetry</button>\n'
    + '      </div>\n'
    + '    </header>\n'

    // ---------------- PANEL 1: WILSON PLAQUETTE ----------------
    + '    <section id="wilson-plaquette" class="labs-panel" role="tabpanel" aria-labelledby="tab-wilson-plaquette">\n'
    + '      <div class="labs-section-head">\n'
    + '        <div><p class="labs-eyebrow">Lab 01 · Constructive Lattice Gauge Theory</p>\n'
    + '        <h2>Wilson SU(N) Plaquette Action &amp; Activated Gibbs Weight</h2></div>\n'
    + '        <span class="labs-kernel-badge">WilsonPlaquetteBounds.lean · LatticeGaugeTheory.lean</span>\n'
    + '      </div>\n'
    + '      <div class="labs-grid-2">\n'
    + '        <div class="labs-card">\n'
    + '          <h3>Client-Side Analytical Controls</h3>\n'
    + '          <div class="labs-preset-row" role="group" aria-label="SU(2) holonomy presets">\n'
    + '            <button type="button" class="labs-preset-btn is-active" data-wp-preset="identity">U = 1 (θ = 0, s_p = 0)</button>\n'
    + '            <button type="button" class="labs-preset-btn" data-wp-preset="orthogonal">Orthogonal (θ = π/2)</button>\n'
    + '            <button type="button" class="labs-preset-btn" data-wp-preset="centerflip">centerFlip (θ = π, s_p = 2)</button>\n'
    + '          </div>\n'
    + '          <div class="labs-slider-row"><label for="wp-beta"><span>Inverse coupling β ≥ 0</span><output id="wp-beta-out">1.20</output></label><input type="range" id="wp-beta" min="0" max="4" step="0.05" value="1.20"></div>\n'
    + '          <div class="labs-slider-row"><label for="wp-theta"><span>SU(2) holonomy angle θ</span><output id="wp-theta-out">0° (0.00π)</output></label><input type="range" id="wp-theta" min="0" max="180" step="1" value="0"></div>\n'
    + '          <div class="labs-metrics">\n'
    + '            <div class="labs-metric"><span class="k">plaqAction s_p</span><span class="v" id="wp-ro-sp">0.0000</span></div>\n'
    + '            <div class="labs-metric"><span class="k">activity(β, s_p)</span><span class="v" id="wp-ro-act">0.0000</span></div>\n'
    + '            <div class="labs-metric"><span class="k">activationProb</span><span class="v" id="wp-ro-prob">0.0000</span></div>\n'
    + '            <div class="labs-metric"><span class="k">1 − e^(−2β) ≤ 2β</span><span class="v" id="wp-ro-ceil">0.0000</span></div>\n'
    + '          </div>\n'
    + '          <div class="labs-scope-box"><strong>Honest Scope:</strong> These theorems prove single-plaquette <code>[0, 2]</code> action bounds, exact positive Mayer/FK Gibbs weight factorisation over finite plaquette sets, gauge invariance, and concrete 8-edge <code>SU(2)</code> anchor extremes. They do <em>not</em> establish continuum correlation decay, cluster expansion convergence, or the 4D continuum Yang–Mills mass gap (in <code>PhysProof/Targets/YangMillsMassGap.lean</code>, <code>PhysProof.yang_mills_existence_and_mass_gap_unconditional</code> is axiom-discharged via <code>PhysProof.constructive_yang_mills_existence_axiom</code> and <code>PhysProof.compact_simple_classification</code> (in <code>PhysProof/Algebra/LieGroup/CompactSimple.lean</code>), not proved in pure kernel).</div>\n'
    + '        </div>\n'
    + '        <div class="labs-card">\n'
    + '          <svg id="wp-svg" class="labs-svg-stage" role="img" aria-label="Client-side analytical plot of plaquette action and activation probability"></svg>\n'
    + '          <p class="labs-sim-note">Browser analytical illustration of <code>s_p(θ) = 1 − cos θ ∈ [0, 2]</code> and <code>1 − exp(−β(2 − s_p)) ≤ 1 − exp(−2β) ≤ 2β</code> for an <code>SU(2)</code> holonomy class.</p>\n'
    + '          <ul class="labs-decl-list">\n'
    + '            <li class="labs-decl-item"><code class="decl-fqn">PhysProof.WilsonGibbs.plaqAction_nonneg</code> &amp; <code class="decl-fqn">PhysProof.WilsonGibbs.plaqAction_le_two</code><div class="labs-decl-meta"><span>PhysProof/Physics/QFT/Constructive/WilsonPlaquetteBounds.lean</span><span class="labs-status-pill proved">Proved · 0 ≤ plaqAction p U ≤ 2</span></div></li>\n'
    + '            <li class="labs-decl-item"><code class="decl-fqn">PhysProof.WilsonGibbs.exp_neg_wilsonGibbsAction_eq_prod</code> &amp; <code class="decl-fqn">PhysProof.WilsonGibbs.plaqAction_activation_bounds</code><div class="labs-decl-meta"><span>PhysProof/Physics/QFT/Constructive/WilsonPlaquetteBounds.lean</span><span class="labs-status-pill proved">Proved · Gibbs product &amp; 1 − e^(−2β) ≤ 2β</span></div></li>\n'
    + '            <li class="labs-decl-item"><code class="decl-fqn">PhysProof.WilsonGibbs.su2_anchor_plaqAction_one</code>, <code class="decl-fqn">PhysProof.WilsonGibbs.su2_anchor_plaqAction_centerFlip</code> &amp; <code class="decl-fqn">PhysProof.WilsonGibbs.su2_anchor_activation_extremes</code><div class="labs-decl-meta"><span>PhysProof/Physics/QFT/Constructive/WilsonPlaquetteBounds.lean</span><span class="labs-status-pill proved">Proved · SU(2) s_p = 0 &amp; s_p = 2 witnesses</span></div></li>\n'
    + '            <li class="labs-decl-item"><code class="decl-fqn">PhysProof.Constructive.wilsonAction_gauge_invariant</code> &amp; <code class="decl-fqn">PhysProof.Constructive.creutzRatio_areaLaw</code><div class="labs-decl-meta"><span>PhysProof/Physics/QFT/Constructive/LatticeGaugeTheory.lean</span><span class="labs-status-pill proved">Proved · Gauge invariance &amp; exact area-law Creutz identity χ = σ</span></div></li>\n'
    + '          </ul>\n'
    + '        </div>\n'
    + '      </div>\n'
    + '    </section>\n'

    // ---------------- PANEL 2: PAULI-JORDAN LIGHTCONE ----------------
    + '    <section id="pauli-jordan-lightcone" class="labs-panel" role="tabpanel" aria-labelledby="tab-pauli-jordan-lightcone" hidden>\n'
    + '      <div class="labs-section-head">\n'
    + '        <div><p class="labs-eyebrow">Lab 02 · Free Relativistic Quantum Field Theory (3+1D ℝ⁴)</p>\n'
    + '        <h2>Pauli–Jordan Causal Lightcone &amp; Smeared Scalar Locality</h2></div>\n'
    + '        <span class="labs-kernel-badge">PauliJordanCausalSupport.lean · FreeScalarLocality.lean</span>\n'
    + '      </div>\n'
    + '      <div class="labs-grid-2">\n'
    + '        <div class="labs-card">\n'
    + '          <h3>Spacetime Separation &amp; Test-Function Support</h3>\n'
    + '          <div class="labs-preset-row" role="group" aria-label="Causal separation presets">\n'
    + '            <button type="button" class="labs-preset-btn is-active" data-pj-preset="spacelike">Spacelike Separated</button>\n'
    + '            <button type="button" class="labs-preset-btn" data-pj-preset="equaltime">Equal-Time (Δt = 0)</button>\n'
    + '            <button type="button" class="labs-preset-btn" data-pj-preset="timelike">Timelike Interior</button>\n'
    + '          </div>\n'
    + '          <div class="labs-slider-row"><label for="pj-dt"><span>Time separation Δt = z₀</span><output id="pj-dt-out">0.40</output></label><input type="range" id="pj-dt" min="-2.8" max="2.8" step="0.05" value="0.40"></div>\n'
    + '          <div class="labs-slider-row"><label for="pj-dx"><span>Spatial separation |Δx|</span><output id="pj-dx-out">2.40</output></label><input type="range" id="pj-dx" min="0" max="3.2" step="0.05" value="2.40"></div>\n'
    + '          <div class="labs-slider-row"><label for="pj-mass"><span>Scalar mass m &gt; 0 (1+1D toy interior)</span><output id="pj-mass-out">1.50</output></label><input type="range" id="pj-mass" min="0.2" max="3.0" step="0.1" value="1.50"></div>\n'
    + '          <div class="labs-slider-row"><label for="pj-rad"><span>Smearing support radius r</span><output id="pj-rad-out">0.30</output></label><input type="range" id="pj-rad" min="0" max="0.7" step="0.05" value="0.30"></div>\n'
    + '          <div class="labs-metrics">\n'
    + '            <div class="labs-metric"><span class="k">lorentzInner z z</span><span class="v" id="pj-ro-z2">5.600</span></div>\n'
    + '            <div class="labs-metric"><span class="k">Support Regime</span><span class="v" id="pj-ro-regime">Spacelike</span></div>\n'
    + '            <div class="labs-metric"><span class="k">Commutator</span><span class="v" id="pj-ro-comm">[φ(f), φ(g)]ψ = 0</span></div>\n'
    + '          </div>\n'
    + '          <div class="labs-scope-box"><strong>Honest Scope:</strong> In 3+1D Minkowski space <code>ℝ⁴</code>, <code>PhysProof/Physics/QFT/FreeField/PauliJordanCausalSupport.lean</code> and <code>PhysProof/Physics/QFT/FreeField/FreeScalarLocality.lean</code> prove pure-kernel vanishing of the smeared Pauli–Jordan distribution and free-scalar commutator <code>[φ(f), φ(g)]ψ = 0</code> on <code>scalarFPDomain m hm</code> under spacelike support separation <code>lorentzInner (WithLp.ofLp (x - y)) (WithLp.ofLp (x - y)) = -(x 0 - y 0)^2 + (x 1 - y 1)^2 + (x 2 - y 2)^2 + (x 3 - y 3)^2 &gt; 0</code> (with <code>PhysProof/Physics/QFT/FreeField/ScalarField.lean</code> also pure-kernel via <code>PhysProof/Physics/QFT/FreeField/ScalarMassShell.lean</code>). Does <em>not</em> prove interacting 4D field locality.</div>\n'
    + '        </div>\n'
    + '        <div class="labs-card">\n'
    + '          <svg id="pj-svg" class="labs-svg-stage" role="img" aria-label="Client-side illustration of Minkowski lightcone and Pauli-Jordan vanishing outside the causal cone"></svg>\n'
    + '          <p class="labs-sim-note"><strong>1+1D Toy Interior vs 3+1D Lean Proof:</strong> The right-hand <code>J₀(m√(Δt² − |Δx|²))</code> oscillation is a browser <strong>1+1D toy illustration</strong> (with singular lightcone-boundary terms omitted), separate from the <strong>3+1D (<code>ℝ⁴</code>)</strong> Lean proof in <code>PauliJordanCausalSupport.lean</code>, which establishes exact spacelike vanishing (<code>|Δx| &gt; |Δt|</code>) via spatial energy balls without Bessel functions.</p>\n'
    + '          <ul class="labs-decl-list">\n'
    + '            <li class="labs-decl-item"><code class="decl-fqn">PhysProof.PauliJordan.lorentzSquare_coordinates</code> &amp; <code class="decl-fqn">PhysProof.PauliJordan.timeKernel_eq_zero_of_closedBall</code><div class="labs-decl-meta"><span>PhysProof/Physics/QFT/FreeField/PauliJordanCausalSupport.lean</span><span class="labs-status-pill proved">Proved · 3+1D lorentzInner coordinates &amp; ball vanishing</span></div></li>\n'
    + '            <li class="labs-decl-item"><code class="decl-fqn">PhysProof.PauliJordan.distribution_eq_zero_of_spacelike</code> &amp; <code class="decl-fqn">PhysProof.PauliJordan.im_massShell_inner_eq_zero_of_spacelike</code><div class="labs-decl-meta"><span>PhysProof/Physics/QFT/FreeField/PauliJordanCausalSupport.lean</span><span class="labs-status-pill proved">Proved · Pure-kernel 3+1D spacelike vanishing</span></div></li>\n'
    + '            <li class="labs-decl-item"><code class="decl-fqn">PhysProof.freeScalarField_locality_constructed</code> &amp; <code class="decl-fqn">PhysProof.freeScalarField_locality_compact_control</code><div class="labs-decl-meta"><span>PhysProof/Physics/QFT/FreeField/FreeScalarLocality.lean</span><span class="labs-status-pill proved">Proved · φ(f)φ(g)ψ = φ(g)φ(f)ψ on scalarFPDomain</span></div></li>\n'
    + '          </ul>\n'
    + '        </div>\n'
    + '      </div>\n'
    + '    </section>\n'

    // ---------------- PANEL 3: QUANTUM DARWINISM ----------------
    + '    <section id="quantum-darwinism" class="labs-panel" role="tabpanel" aria-labelledby="tab-quantum-darwinism" hidden>\n'
    + '      <div class="labs-section-head">\n'
    + '        <div><p class="labs-eyebrow">Lab 03 · Quantum Information &amp; Emergence of Objectivity</p>\n'
    + '        <h2>Classical Broadcast (General N) vs Fixed N = 2 Quantum GHZ &amp; Bell Witnesses</h2></div>\n'
    + '        <span class="labs-kernel-badge">ClassicalBroadcast.lean · ObjectivityBound.lean · ObjectivitySharpness.lean</span>\n'
    + '      </div>\n'
    + '      <div class="labs-grid-2">\n'
    + '        <div class="labs-card">\n'
    + '          <h3>Kernel-Proved Setup Profiles &amp; Parameters</h3>\n'
    + '          <div class="labs-preset-row" role="group" aria-label="Quantum Darwinism state regimes">\n'
    + '            <button type="button" class="labs-preset-btn is-active" data-qd-mode="cas">Classical Broadcast (General N)</button>\n'
    + '            <button type="button" class="labs-preset-btn" data-qd-mode="ghz2">GHZ Qubit (Fixed N=2, δ=1/2)</button>\n'
    + '            <button type="button" class="labs-preset-btn" data-qd-mode="bell2">Bell Witness (Fixed N=2, δ=0)</button>\n'
    + '            <button type="button" class="labs-preset-btn" data-qd-mode="synergy">Synergy XOR (General N)</button>\n'
    + '          </div>\n'
    + '          <div class="labs-slider-row"><label for="qd-n"><span>Environment units N</span><output id="qd-n-out">12</output></label><input type="range" id="qd-n" min="2" max="24" step="1" value="12"></div>\n'
    + '          <div class="labs-slider-row"><label for="qd-delta"><span>Information deficit δ</span><output id="qd-delta-out">0.10</output></label><input type="range" id="qd-delta" min="0.05" max="0.90" step="0.05" value="0.10"></div>\n'
    + '          <div class="labs-slider-row"><label for="qd-cap"><span>Per-unit entropy ceiling L / S(ρ_S)</span><output id="qd-cap-out">1.00 S(ρ_S)</output></label><input type="range" id="qd-cap" min="1.0" max="2.0" step="0.1" value="1.0"></div>\n'
    + '          <div class="labs-metrics">\n'
    + '            <div class="labs-metric"><span class="k">Redundancy R_δ</span><span class="v" id="qd-ro-r">12 (k_δ = 1, f_δ = 1/12)</span></div>\n'
    + '            <div class="labs-metric"><span class="k">Quantum 2NL/((1−δ)S)</span><span class="v" id="qd-ro-qceil">26.67</span></div>\n'
    + '            <div class="labs-metric"><span class="k">Classical NL/((1−δ)S)</span><span class="v" id="qd-ro-cceil">13.33</span></div>\n'
    + '            <div class="labs-metric"><span class="k">Profile Regime</span><span class="v" id="qd-ro-gap">Classical broadcast plateau (ceiling S; Holevo holds)</span></div>\n'
    + '          </div>\n'
    + '          <div class="labs-scope-box"><strong>Honest Scope:</strong> Bounds on <code>QDarwinismSetup N</code> take oracle entropy fields with explicit Araki–Lieb (<code>hAL</code>), per-unit capacity (<code>hcap</code>), and Bekenstein (<code>hBek</code>) hypotheses. General-<code>N</code> redundancy is kernel-proved for classical broadcast (<code>casBroadcast_redundancy</code>, ceiling <code>S</code>) and XOR synergy (<code>synergy_redundancy</code>, <code>R_δ = 1</code>). The pure-state quantum GHZ branching witness (<code>broadcastQubitSetup</code>) is formalized at <strong>fixed <code>N = 2</code></strong> (with <code>broadcastQubit_redundancy</code> at <code>δ = 1/2</code>), and the two-Bell-pair sharpness witness (<code>bellPairSetup</code>, 2 system qubits with <code>L = S/2</code>) is formalized at <strong>fixed <code>N = 2, δ = 0</code></strong> with linear curve <code>I(S:F_k) = k · S(ρ_S)</code> saturating <code>R_0 = 2NL/S = 2</code>. Fixed-pointer 3-fragment cq-state SBS equivalence is proved in <code>SpectrumBroadcastQuantumCriterion.lean</code>; general approximate SBS converse remains open.</div>\n'
    + '        </div>\n'
    + '        <div class="labs-card">\n'
    + '          <svg id="qd-svg" class="labs-svg-stage" role="img" aria-label="Client-side analytical mutual information curve across environment fragments"></svg>\n'
    + '          <p class="labs-sim-note">Exact normalized Lean profiles (in units of <code>S(ρ_S)</code>): general-<code>N</code> classical plateau <code>I = S</code> vs XOR synergy <code>I = 0</code> (<code>k &lt; N</code>), and locked <code>N = 2</code> quantum GHZ (<code>0, S, 2S</code> at <code>δ = 1/2, L = S</code>) vs two-Bell-pair linear saturation (<code>0, S, 2S</code> at <code>δ = 0, L = S/2</code>).</p>\n'
    + '          <ul class="labs-decl-list">\n'
    + '            <li class="labs-decl-item"><code class="decl-fqn">PhysProof.QuantumDarwinism.redundancy_le_of_capacity</code> &amp; <code class="decl-fqn">PhysProof.QuantumDarwinism.objectivity_finite_in_bounded_region</code><div class="labs-decl-meta"><span>PhysProof/Foundations/QuantumDarwinism/ObjectivityBound.lean</span><span class="labs-status-pill proved">Proved · QDarwinismSetup R_δ(1−δ)S ≤ 2NL &amp; 4πRE</span></div></li>\n'
    + '            <li class="labs-decl-item"><code class="decl-fqn">PhysProof.QuantumDarwinism.broadcastQubit_plateau</code>, <code class="decl-fqn">PhysProof.QuantumDarwinism.broadcastQubit_full_env_ceiling</code> &amp; <code class="decl-fqn">PhysProof.QuantumDarwinism.broadcastQubit_redundancy</code><div class="labs-decl-meta"><span>PhysProof/Foundations/QuantumDarwinism/ObjectivityBound.lean</span><span class="labs-status-pill proved">Proved · Fixed N = 2 GHZ witness (ceiling 2S; R_{1/2} = 2)</span></div></li>\n'
    + '            <li class="labs-decl-item"><code class="decl-fqn">PhysProof.QuantumDarwinism.redundancy_le_of_capacity_classical</code>, <code class="decl-fqn">PhysProof.QuantumDarwinism.bellPair_mutualInfo</code>, <code class="decl-fqn">PhysProof.QuantumDarwinism.bellPair_saturates_capacity</code> &amp; <code class="decl-fqn">PhysProof.QuantumDarwinism.capacity_constant_lt_two_fails</code><div class="labs-decl-meta"><span>PhysProof/Foundations/QuantumDarwinism/ObjectivitySharpness.lean</span><span class="labs-status-pill proved">Proved · Classical NL ceiling vs N = 2, δ = 0 Bell saturation</span></div></li>\n'
    + '            <li class="labs-decl-item"><code class="decl-fqn">PhysProof.QuantumDarwinism.casBroadcast_plateau</code>, <code class="decl-fqn">PhysProof.QuantumDarwinism.casBroadcast_ceiling_eq_S</code> &amp; <code class="decl-fqn">PhysProof.QuantumDarwinism.casBroadcast_redundancy</code><div class="labs-decl-meta"><span>PhysProof/Foundations/QuantumDarwinism/ClassicalBroadcast.lean</span><span class="labs-status-pill proved">Proved · General-N classical broadcast (ceiling S; R_δ = N)</span></div></li>\n'
    + '            <li class="labs-decl-item"><code class="decl-fqn">PhysProof.QuantumDarwinism.synergy_I_proper</code> &amp; <code class="decl-fqn">PhysProof.QuantumDarwinism.synergy_redundancy</code><div class="labs-decl-meta"><span>PhysProof/Foundations/QuantumDarwinism/SynergyBroadcast.lean</span><span class="labs-status-pill proved">Proved · General-N XOR synergy (proper I = 0; R_δ = 1)</span></div></li>\n'
    + '            <li class="labs-decl-item"><code class="decl-fqn">PhysProof.QuantumDarwinism.SpectrumBroadcastQuantumCriterion.mutualInfo_zero_iff_product</code> &amp; <code class="decl-fqn">PhysProof.QuantumDarwinism.SpectrumBroadcastQuantumCriterion.quantum_sbs_iff_perfect_readout</code><div class="labs-decl-meta"><span>PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastQuantumCriterion.lean</span><span class="labs-status-pill proved">Proved · I(A:B)=0 ↔ product &amp; 3-fragment cq-state SBS ↔ perfect readout with zero quantum conditional correlation</span></div></li>\n'
    + '          </ul>\n'
    + '        </div>\n'
    + '      </div>\n'
    + '    </section>\n'

    // ---------------- PANEL 4: 2D GRID ISOPERIMETRY ----------------
    + '    <section id="grid-isoperimetry" class="labs-panel" role="tabpanel" aria-labelledby="tab-grid-isoperimetry" hidden>\n'
    + '      <div class="labs-section-head">\n'
    + '        <div><p class="labs-eyebrow">Lab 04 · Discrete Geometry &amp; Many-Body Entanglement Frontier</p>\n'
    + '        <h2>2D Grid Isoperimetry vs Open Gapped Area-Law Target</h2></div>\n'
    + '        <span class="labs-kernel-badge has-open">Proved Quadratic Bound · Linear Target OPEN</span>\n'
    + '      </div>\n'
    + '      <div class="labs-grid-2">\n'
    + '        <div class="labs-card">\n'
    + '          <h3>Click Lattice Sites to Toggle Subsystem A ⊆ Fin L × Fin L</h3>\n'
    + '          <div class="labs-preset-row" role="group" aria-label="2D grid region presets">\n'
    + '            <button type="button" class="labs-preset-btn" data-iso-preset="sharp2x2">L=2 Row {(0,0),(0,1)} (Sharp Equality)</button>\n'
    + '            <button type="button" class="labs-preset-btn" data-iso-preset="corner">1×1 Corner</button>\n'
    + '            <button type="button" class="labs-preset-btn is-active" data-iso-preset="block2x2">2×2 Corner Block</button>\n'
    + '            <button type="button" class="labs-preset-btn" data-iso-preset="half">Half-Grid Strip</button>\n'
    + '            <button type="button" class="labs-preset-btn" data-iso-preset="checker">Checkerboard</button>\n'
    + '            <button type="button" class="labs-preset-btn" data-iso-preset="empty">Empty</button>\n'
    + '          </div>\n'
    + '          <div class="labs-slider-row"><label for="iso-l"><span>Grid side length L</span><output id="iso-l-out">4 × 4</output></label><input type="range" id="iso-l" min="2" max="6" step="1" value="4"></div>\n'
    + '          <div class="labs-slider-row"><label for="iso-q"><span>Local qudit dimension q ≥ 2</span><output id="iso-q-out">q = 2</output></label><input type="range" id="iso-q" min="2" max="5" step="1" value="2"></div>\n'
    + '          <div id="iso-board" class="iso-grid-board" role="group" aria-label="Interactive 2D spin lattice"></div>\n'
    + '          <div class="labs-metrics">\n'
    + '            <div class="labs-metric"><span class="k">Subsystem Sizes</span><span class="v" id="iso-ro-cards">|A|=4, |Aᶜ|=12</span></div>\n'
    + '            <div class="labs-metric"><span class="k">Edge Cut |∂A|</span><span class="v" id="iso-ro-bdy">|∂A| = 4 edges</span></div>\n'
    + '            <div class="labs-metric"><span class="k">2·min(|A|,|Aᶜ|) ≤ |∂A|²</span><span class="v" id="iso-ro-iso">8 ≤ 16 ✓</span></div>\n'
    + '            <div class="labs-metric"><span class="k">Proved S(A) Ceilings</span><span class="v" id="iso-ro-bounds">vol / quad</span></div>\n'
    + '          </div>\n'
    + '        </div>\n'
    + '        <div class="labs-card">\n'
    + '          <div class="labs-scope-box is-open-warning" style="margin-top:0"><strong>Open Frontier Disclosure:</strong> <code>PhysProof.GridAreaLaw.uniform_area_law_unconditional</code> (the linear area law <code>S(A) ≤ C · |∂A|</code> under <code>IsGridHamiltonian H</code>, <code>UniqueGround H ψ</code>, and <code>FullSystemGap H Δ</code> with <code>0 &lt; Δ</code>, uniformly in <code>L</code>) remains <strong>OPEN (<code>sorry</code>)</strong> in <code>PhysProof/Targets/GridAreaLaw.lean</code>! What is proved in pure kernel today is the state-independent volume bound <code>S(A) ≤ min(|A|, |Aᶜ|) log q</code> and, via discrete 2D grid isoperimetry <code>2 · min(|A|, |Aᶜ|) ≤ |∂A|²</code> in <code>PhysProof/Targets/GridIsoperimetry/Core.lean</code>, the quadratic boundary bound <code>S(A) ≤ (log q / 2) · |∂A|²</code> (which needs no spectral gap).</div>\n'
    + '          <p class="labs-sim-note">Client-side exact finite-grid edge-cut calculator illustrating how discrete Loomis–Whitney / slice-crossing isoperimetry bridges volume bounds to a quadratic boundary bound while leaving the linear gapped ground-state bound open.</p>\n'
    + '          <ul class="labs-decl-list">\n'
    + '            <li class="labs-decl-item"><code class="decl-fqn">PhysProof.GridQuantumState.vonNeumannEntropy_le_volume</code> &amp; <code class="decl-fqn">PhysProof.GridQuantumState.vonNeumannEntropy_le_compl_volume</code><div class="labs-decl-meta"><span>PhysProof/Physics/Quantum/GridEntropy.lean</span><span class="labs-status-pill proved">Proved · S(A) ≤ |A| log q &amp; |Aᶜ| log q</span></div></li>\n'
    + '            <li class="labs-decl-item"><code class="decl-fqn">PhysProof.GridAreaLaw.two_mul_min_card_le_boundary_sq</code> &amp; <code class="decl-fqn">PhysProof.GridAreaLaw.vonNeumannEntropy_le_half_log_boundary_sq</code><div class="labs-decl-meta"><span>PhysProof/Targets/GridIsoperimetry/Core.lean</span><span class="labs-status-pill proved">Proved · 2 min(|A|,|Aᶜ|) ≤ |∂A|² ⇒ S(A) ≤ (log q / 2)|∂A|²</span></div></li>\n'
    + '            <li class="labs-decl-item"><code class="decl-fqn">PhysProof.GridAreaLaw.eq_empty_or_eq_univ_of_boundary_eq_zero</code> &amp; <code class="decl-fqn">PhysProof.GridAreaLaw.isoperimetry_equality_two_by_two</code><div class="labs-decl-meta"><span>PhysProof/Targets/GridIsoperimetry/Core.lean</span><span class="labs-status-pill proved">Proved · Connectedness &amp; 2×2 sharpness</span></div></li>\n'
    + '            <li class="labs-decl-item"><code class="decl-fqn">PhysProof.GridAreaLaw.corner_boundary</code><div class="labs-decl-meta"><span>PhysProof/Targets/GridAreaLaw.lean</span><span class="labs-status-pill proved">Proved · corner region boundary count</span></div></li>\n'
    + '            <li class="labs-decl-item"><code class="decl-fqn">PhysProof.GridAreaLaw.UniformAreaLaw</code> (the statement, a <code>Prop</code>) &amp; <code class="decl-fqn">PhysProof.GridAreaLaw.uniform_area_law_unconditional</code><div class="labs-decl-meta"><span>PhysProof/Targets/GridAreaLaw.lean</span><span class="labs-status-pill open">OPEN (sorry) · Linear 2D gapped area law</span></div></li>\n'
    + '          </ul>\n'
    + '        </div>\n'
    + '      </div>\n'
    + '    </section>\n'
    + '  </main>\n'
    + '  <script>' + LABS_JS + '</script>\n'
    + '</body>\n</html>\n';
  return html;
}
