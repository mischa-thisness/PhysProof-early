// Flagship Creative-Intelligence Interactive Suite (/labs)
//
// Three live, kernel-grounded mathematical instruments:
//   1. #counterfactuals  — Counterfactual & Statement-Mutation Lab (5 kernel-proved refutations)
//   2. #nerve-cohomology — Live Cech H^1 Hollow-Triangle Nerve Observatory (11-module motif + S_3 cochains)
//   3. #proof-economy    — D_KL(d || a) Exposition-Friction & Tao Series-Parallel Proof-Economy Simulator
//
// Palette: Warm Paper (#f7f5f0) / Deep Observatory Slate (#0c1017) / Forest Ink (#1f3a2e) / Teal (#2a7f7b)
// Typography: Newsreader (display/reading), Source Sans 3 (UI), JetBrains Mono (Lean/metrics).

import { THEME_CSS } from '../styles/theme.js';

export const LABS_CSS = String.raw`
:root {
  --labs-paper: var(--bg, #f7f5f0);
  --labs-surface: var(--bg1, #ffffff);
  --labs-inset: var(--bg2, #efeae0);
  --labs-ink: var(--text, #16231d);
  --labs-ink-soft: var(--text2, #3e5047);
  --labs-ink-mute: var(--text3, #5c6e65);
  --labs-forest: #1f3a2e;
  --labs-teal: var(--accent, #2a7f7b);
  --labs-teal-soft: color-mix(in srgb, var(--labs-teal) 12%, var(--labs-surface));
  --labs-ok: var(--green, #1b7f4b);
  --labs-warn: var(--amber, #9a6208);
  --labs-bad: var(--red, #b9382c);
  --labs-purple: var(--purple, #6e4bc3);
  --labs-line: var(--border, #d6d0c4);
  --labs-line-strong: var(--border2, #b8b0a0);
}
html[data-theme="dark"] {
  --labs-paper: var(--bg, #0c1017);
  --labs-surface: var(--bg1, #131923);
  --labs-inset: var(--bg2, #1a2230);
  --labs-ink: var(--text, #e6edf3);
  --labs-ink-soft: var(--text2, #a2b1c2);
  --labs-ink-mute: var(--text3, #8b9bb0);
  --labs-forest: #8fd6b5;
  --labs-teal: var(--accent, #4ac2bc);
  --labs-teal-soft: color-mix(in srgb, var(--labs-teal) 14%, var(--labs-surface));
  --labs-line: var(--border, #263244);
  --labs-line-strong: var(--border2, #384963);
}
*, *::before, *::after { box-sizing: border-box; }
html { background: var(--labs-paper); color: var(--labs-ink); scroll-behavior: smooth; }
body.labs-body {
  margin: 0;
  background: radial-gradient(ellipse at 85% 0%, color-mix(in srgb, var(--labs-teal) 9%, transparent), transparent 45%), var(--labs-paper);
  color: var(--labs-ink);
  font-family: var(--font-ui, 'Source Sans 3', system-ui, -apple-system, sans-serif);
  font-size: 15px;
  line-height: 1.6;
}
.labs-skip {
  position: absolute; left: 12px; top: -80px; z-index: 100;
  padding: 10px 14px; background: var(--labs-surface); color: var(--labs-ink);
  border: 1px solid var(--labs-line-strong); border-radius: 6px;
}
.labs-skip:focus { top: 12px; }
.sr-only { position: absolute; width: 1px; height: 1px; padding: 0; margin: -1px; overflow: hidden; clip: rect(0,0,0,0); white-space: nowrap; border: 0; }
.labs-wrap { max-width: 1240px; margin: 0 auto; padding: 18px 24px 76px; }
.labs-standalone-nav {
  display: flex; align-items: center; justify-content: space-between; gap: 12px; flex-wrap: wrap;
  padding: 10px 14px; margin-bottom: 20px; border: 1px solid var(--labs-line);
  border-radius: 10px; background: var(--labs-surface);
}
.pp-sat-mast ~ .labs-wrap .labs-standalone-nav { display: none; }
.labs-brand {
  font-family: var(--font-reading, 'Newsreader', Georgia, serif);
  font-weight: 600; font-size: 21px; color: var(--heading-color, var(--labs-ink));
  text-decoration: none; letter-spacing: -0.02em;
}
.labs-hero {
  padding: 18px 0 24px; border-bottom: 1px solid var(--labs-line); margin-bottom: 22px;
}
.labs-eyebrow {
  font: 600 11px/1.4 var(--font-mono, 'JetBrains Mono', ui-monospace, monospace);
  text-transform: uppercase; letter-spacing: 0.12em; color: var(--labs-teal); margin: 0 0 8px;
}
.labs-hero h1 {
  font-family: var(--font-reading, 'Newsreader', Georgia, serif);
  font-weight: 500; font-size: clamp(32px, 4.4vw, 52px); line-height: 1.08;
  letter-spacing: -0.03em; color: var(--heading-color, var(--labs-ink)); margin: 0 0 12px;
}
.labs-deck {
  max-width: 820px; font-size: 17px; line-height: 1.58; color: var(--labs-ink-soft); margin: 0 0 18px;
}
.labs-bar {
  display: flex; align-items: center; justify-content: space-between; gap: 12px; flex-wrap: wrap;
}
.labs-tablist {
  display: flex; gap: 8px; flex-wrap: wrap;
}
.labs-tab {
  min-height: 42px; padding: 8px 16px; border: 1px solid var(--labs-line-strong);
  border-radius: 999px; background: var(--labs-surface); color: var(--labs-ink-soft);
  font: 600 13.5px/1.2 var(--font-ui, 'Source Sans 3', sans-serif);
  cursor: pointer; display: inline-flex; align-items: center; gap: 8px;
  transition: border-color 0.15s, background 0.15s, color 0.15s;
}
.labs-tab:hover { border-color: var(--labs-teal); color: var(--labs-ink); }
.labs-tab[aria-selected="true"] {
  background: var(--labs-teal-soft); border-color: var(--labs-teal);
  color: var(--labs-teal); font-weight: 700;
}
.labs-tab-num {
  font: 700 11px/1 var(--font-mono, 'JetBrains Mono', monospace);
  opacity: 0.8;
}
.labs-all-btn {
  min-height: 38px; padding: 6px 13px; border: 1px solid var(--labs-line);
  border-radius: 8px; background: var(--labs-inset); color: var(--labs-ink-soft);
  font: 600 12px/1.2 var(--font-mono, 'JetBrains Mono', monospace); cursor: pointer;
}
.labs-all-btn[aria-pressed="true"] {
  border-color: var(--labs-teal); color: var(--labs-teal); background: var(--labs-teal-soft);
}
.labs-panel {
  margin-top: 22px; padding: 24px; border: 1px solid var(--labs-line);
  border-radius: 14px; background: var(--labs-surface);
  box-shadow: 0 2px 10px rgba(0,0,0,0.03);
}
.labs-panel[hidden] { display: none !important; }
.labs-panel-head {
  display: flex; align-items: flex-start; justify-content: space-between; gap: 16px; flex-wrap: wrap;
  padding-bottom: 16px; margin-bottom: 20px; border-bottom: 1px solid var(--labs-line);
}
.labs-panel-head h2 {
  font-family: var(--font-reading, 'Newsreader', Georgia, serif);
  font-weight: 500; font-size: clamp(24px, 3vw, 32px); line-height: 1.18;
  margin: 4px 0 6px; color: var(--heading-color, var(--labs-ink));
}
.labs-panel-sub { margin: 0; color: var(--labs-ink-soft); max-width: 760px; font-size: 14.5px; }
.labs-kernel-badge {
  font: 600 11px/1.3 var(--font-mono, 'JetBrains Mono', monospace);
  padding: 5px 10px; border-radius: 999px; border: 1px solid color-mix(in srgb, var(--labs-ok) 45%, var(--labs-line));
  background: color-mix(in srgb, var(--labs-ok) 10%, var(--labs-surface)); color: var(--labs-ok);
  white-space: nowrap;
}

/* ---- Tab 1: Counterfactuals ---- */
.cf-case-strip {
  display: grid; grid-template-columns: repeat(5, minmax(0, 1fr)); gap: 8px; margin-bottom: 18px;
}
.cf-case-btn {
  text-align: left; padding: 10px 12px; min-height: 64px;
  border: 1px solid var(--labs-line); border-radius: 10px;
  background: var(--labs-inset); color: var(--labs-ink-soft); cursor: pointer;
  display: flex; flex-direction: column; gap: 4px; transition: border-color 0.15s, background 0.15s;
}
.cf-case-btn:hover { border-color: var(--labs-teal); color: var(--labs-ink); }
.cf-case-btn.is-active {
  background: var(--labs-teal-soft); border-color: var(--labs-teal); color: var(--labs-ink);
}
.cf-case-btn .cf-idx {
  font: 700 11px/1.1 var(--font-mono, 'JetBrains Mono', monospace); color: var(--labs-teal);
}
.cf-case-btn strong { font-size: 13px; line-height: 1.25; color: var(--heading-color, var(--labs-ink)); }
.cf-switch-bar {
  display: flex; align-items: center; justify-content: space-between; gap: 14px; flex-wrap: wrap;
  padding: 12px 16px; border-radius: 10px; border: 1px solid var(--labs-line-strong);
  background: var(--labs-inset); margin-bottom: 18px;
}
.cf-mode-pills { display: inline-flex; gap: 6px; flex-wrap: wrap; }
.cf-mode-btn {
  min-height: 38px; padding: 7px 14px; border-radius: 8px; border: 1px solid var(--labs-line-strong);
  background: var(--labs-surface); color: var(--labs-ink-soft); font: 600 13px/1.2 var(--font-ui); cursor: pointer;
}
.cf-mode-btn.is-broken[aria-pressed="true"] {
  background: color-mix(in srgb, var(--labs-bad) 13%, var(--labs-surface));
  border-color: var(--labs-bad); color: var(--labs-bad);
}
.cf-mode-btn.is-repaired[aria-pressed="true"] {
  background: color-mix(in srgb, var(--labs-ok) 13%, var(--labs-surface));
  border-color: var(--labs-ok); color: var(--labs-ok);
}
.cf-verdict-pill {
  font: 700 12px/1.3 var(--font-mono, 'JetBrains Mono', monospace);
  padding: 5px 11px; border-radius: 999px;
}
.cf-verdict-pill.bad {
  background: color-mix(in srgb, var(--labs-bad) 14%, var(--labs-surface)); color: var(--labs-bad);
  border: 1px solid color-mix(in srgb, var(--labs-bad) 45%, var(--labs-line));
}
.cf-verdict-pill.ok {
  background: color-mix(in srgb, var(--labs-ok) 14%, var(--labs-surface)); color: var(--labs-ok);
  border: 1px solid color-mix(in srgb, var(--labs-ok) 45%, var(--labs-line));
}
.cf-stage-grid {
  display: grid; grid-template-columns: 1.08fr 1fr; gap: 18px; align-items: start;
}
.cf-svg-card, .cf-code-card {
  border: 1px solid var(--labs-line); border-radius: 10px; padding: 14px; background: var(--labs-paper);
  min-width: 0;
}
.cf-svg-card svg { width: 100%; height: auto; display: block; }
.cf-explain { margin: 10px 0 0; font-size: 13.5px; color: var(--labs-ink-soft); line-height: 1.55; }
.cf-code-pair { display: grid; gap: 10px; }
.cf-code-box {
  border: 1px solid var(--labs-line); border-radius: 8px; padding: 10px 12px;
  background: var(--labs-surface); min-width: 0;
}
.cf-code-box.active-bad { border-color: var(--labs-bad); }
.cf-code-box.active-ok { border-color: var(--labs-ok); }
.cf-code-label {
  display: flex; justify-content: space-between; gap: 8px; flex-wrap: wrap;
  font: 700 11px/1.3 var(--font-mono, 'JetBrains Mono', monospace);
  text-transform: uppercase; letter-spacing: 0.06em; margin-bottom: 6px;
}
.cf-code-box pre {
  margin: 0; white-space: pre-wrap; overflow-wrap: anywhere;
  font: 12px/1.5 var(--font-mono, 'JetBrains Mono', monospace); color: var(--labs-ink);
}
.cf-blast {
  margin-top: 16px; padding: 12px 14px; border: 1px solid var(--labs-line);
  border-radius: 10px; background: var(--labs-inset);
}
.cf-blast-title {
  font: 700 11px/1.3 var(--font-mono, 'JetBrains Mono', monospace);
  text-transform: uppercase; letter-spacing: 0.08em; color: var(--labs-ink-mute); margin-bottom: 8px;
}
.cf-cone-chain { display: flex; align-items: center; gap: 6px; flex-wrap: wrap; }
.cf-cone-node {
  font: 600 12px/1.3 var(--font-mono, 'JetBrains Mono', monospace);
  padding: 4px 9px; border-radius: 6px; border: 1px solid var(--labs-line-strong);
  background: var(--labs-surface); color: var(--labs-ink); text-decoration: none;
}
.cf-cone-node.compromised {
  border-color: color-mix(in srgb, var(--labs-bad) 55%, var(--labs-line));
  color: var(--labs-bad);
}
.cf-cone-node.sound {
  border-color: color-mix(in srgb, var(--labs-ok) 55%, var(--labs-line));
  color: var(--labs-ok);
}

/* ---- Tab 2: Nerve Cohomology ---- */
.nerve-layout {
  display: grid; grid-template-columns: 1.25fr 1fr; gap: 20px; align-items: start;
}
.nerve-canvas-card {
  border: 1px solid var(--labs-line); border-radius: 12px; padding: 14px; background: var(--labs-paper);
}
.nerve-canvas-card svg { width: 100%; height: auto; display: block; }
.nerve-controls { display: flex; flex-direction: column; gap: 12px; min-width: 0; }
.nerve-root-card {
  border: 1px solid var(--labs-line); border-radius: 10px; padding: 11px 13px; background: var(--labs-inset);
}
.nerve-root-head {
  display: flex; align-items: center; justify-content: space-between; gap: 8px; flex-wrap: wrap; margin-bottom: 6px;
}
.nerve-root-head strong { font: 600 13.5px/1.3 var(--font-mono, 'JetBrains Mono', monospace); }
.nerve-perm-select {
  min-height: 36px; padding: 5px 9px; border-radius: 6px; border: 1px solid var(--labs-line-strong);
  background: var(--labs-surface); color: var(--labs-ink);
  font: 600 12px/1.2 var(--font-mono, 'JetBrains Mono', monospace); width: 100%;
}
.nerve-status-box {
  padding: 12px 14px; border-radius: 10px; border: 1px solid var(--labs-line-strong);
  background: var(--labs-paper); font-size: 13.5px;
}
.nerve-organ-list { list-style: none; padding: 0; margin: 8px 0 0; display: grid; gap: 6px; }
.nerve-organ-item {
  display: flex; align-items: center; justify-content: space-between; gap: 8px; flex-wrap: wrap;
  padding: 6px 10px; border-radius: 6px; background: var(--labs-surface);
  border: 1px solid var(--labs-line); font: 12px/1.35 var(--font-mono, 'JetBrains Mono', monospace);
}
.nerve-badge-ok { color: var(--labs-ok); font-weight: 700; }
.nerve-badge-twist { color: var(--labs-bad); font-weight: 700; }
.nerve-detour-toggle {
  display: flex; align-items: center; gap: 10px; padding: 11px 13px;
  border-radius: 10px; border: 1px solid color-mix(in srgb, var(--labs-teal) 50%, var(--labs-line));
  background: var(--labs-teal-soft); cursor: pointer; font-weight: 600; font-size: 13.5px;
}
.nerve-detour-toggle input { width: 18px; height: 18px; accent-color: var(--labs-teal); }

/* ---- Tab 3: Proof Economy ---- */
.econ-grid {
  display: grid; grid-template-columns: 1fr 1fr; gap: 20px; align-items: start;
}
.econ-card {
  border: 1px solid var(--labs-line); border-radius: 12px; padding: 16px; background: var(--labs-paper); min-width: 0;
}
.econ-card h3 {
  font-family: var(--font-reading, 'Newsreader', Georgia, serif);
  font-size: 21px; font-weight: 500; margin: 0 0 6px; color: var(--heading-color, var(--labs-ink));
}
.econ-presets { display: flex; gap: 6px; flex-wrap: wrap; margin: 10px 0 14px; }
.econ-preset-btn {
  min-height: 34px; padding: 5px 10px; border-radius: 7px; border: 1px solid var(--labs-line-strong);
  background: var(--labs-surface); color: var(--labs-ink-soft); font: 600 12px/1.2 var(--font-ui); cursor: pointer;
}
.econ-preset-btn:hover, .econ-preset-btn.is-active {
  border-color: var(--labs-teal); color: var(--labs-teal); background: var(--labs-teal-soft);
}
.econ-metrics-strip {
  display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 8px; margin-bottom: 12px;
}
.econ-metric {
  padding: 8px 10px; border-radius: 8px; background: var(--labs-surface); border: 1px solid var(--labs-line);
}
.econ-metric .k {
  font: 600 11px/1.2 var(--font-mono, 'JetBrains Mono', monospace); color: var(--labs-ink-mute); display: block;
}
.econ-metric .v {
  font: 700 17px/1.3 var(--font-mono, 'JetBrains Mono', monospace); color: var(--labs-ink);
  font-variant-numeric: tabular-nums;
}
.econ-sliders { display: grid; gap: 7px; margin-top: 10px; }
.econ-slider-row {
  display: grid; grid-template-columns: 128px 1fr 62px; align-items: center; gap: 8px;
  font: 12px/1.3 var(--font-mono, 'JetBrains Mono', monospace);
}
.econ-slider-row input[type="range"] { width: 100%; accent-color: var(--labs-teal); cursor: pointer; }
.econ-slider-row output { text-align: right; font-variant-numeric: tabular-nums; color: var(--labs-ink-soft); }
.econ-step-grid {
  display: grid; grid-template-columns: 110px 1fr 1fr; gap: 6px 10px; align-items: center;
  font: 11.5px/1.3 var(--font-mono, 'JetBrains Mono', monospace); margin-top: 10px;
}
.econ-step-grid input[type="range"] { width: 100%; accent-color: var(--labs-teal); }
.labs-foot {
  margin-top: 28px; padding-top: 18px; border-top: 1px solid var(--labs-line);
  display: flex; justify-content: space-between; gap: 14px; flex-wrap: wrap;
  font-size: 13px; color: var(--labs-ink-mute);
}
.labs-foot a { color: var(--labs-teal); text-decoration: none; font-weight: 600; }
.labs-foot a:hover { text-decoration: underline; }

@media (max-width: 980px) {
  .cf-case-strip { grid-template-columns: repeat(2, minmax(0, 1fr)); }
  .cf-stage-grid, .nerve-layout, .econ-grid { grid-template-columns: 1fr; }
}
@media (max-width: 600px) {
  .labs-wrap { padding: 12px 14px 56px; }
  .labs-panel { padding: 16px 14px; }
  .cf-case-strip, .econ-metrics-strip { grid-template-columns: 1fr; }
  .econ-slider-row { grid-template-columns: 1fr 62px; }
  .econ-slider-row label { grid-column: 1 / -1; }
  .econ-step-grid { grid-template-columns: 1fr; }
  .labs-tab, .cf-mode-btn, .econ-preset-btn { min-height: 44px; }
}
`;

export const LABS_JS = String.raw`
(function () {
  'use strict';
  var NS = 'http://www.w3.org/2000/svg';
  function $(id) { return document.getElementById(id); }
  function svgEl(tag, attrs, text) {
    var el = document.createElementNS(NS, tag);
    if (attrs) {
      Object.keys(attrs).forEach(function (k) { el.setAttribute(k, String(attrs[k])); });
    }
    if (text !== undefined) el.textContent = text;
    return el;
  }

  // ---- Standalone fallback theme button (when rendered outside withChrome) ----
  var standaloneThemeBtn = $('labs-theme-toggle');
  if (standaloneThemeBtn) {
    standaloneThemeBtn.addEventListener('click', function () {
      var cur = document.documentElement.getAttribute('data-theme') || 'light';
      var next = cur === 'dark' ? 'light' : 'dark';
      document.documentElement.setAttribute('data-theme', next);
      try { localStorage.setItem('theme', next); } catch (_) {}
    });
  }

  // ---- Tablist & Hash Navigation ----
  var TAB_IDS = ['counterfactuals', 'nerve-cohomology', 'proof-economy'];
  var showAll = false;
  var activeTab = 'counterfactuals';

  function syncTabs(targetId, pushHash) {
    if (TAB_IDS.indexOf(targetId) === -1) targetId = 'counterfactuals';
    activeTab = targetId;
    TAB_IDS.forEach(function (id) {
      var tabBtn = $('tab-' + id);
      var panel = $(id);
      var selected = !showAll && id === activeTab;
      if (tabBtn) {
        tabBtn.setAttribute('aria-selected', showAll ? 'false' : (selected ? 'true' : 'false'));
        tabBtn.setAttribute('tabindex', (selected || (showAll && id === activeTab)) ? '0' : '-1');
      }
      if (panel) {
        panel.hidden = !showAll && id !== activeTab;
      }
    });
    var allBtn = $('btn-show-all-labs');
    if (allBtn) allBtn.setAttribute('aria-pressed', showAll ? 'true' : 'false');
    if (pushHash && typeof history !== 'undefined' && history.replaceState) {
      history.replaceState(null, '', '#' + activeTab);
    }
  }

  TAB_IDS.forEach(function (id, idx) {
    var btn = $('tab-' + id);
    if (!btn) return;
    btn.addEventListener('click', function () {
      showAll = false;
      syncTabs(id, true);
    });
    btn.addEventListener('keydown', function (ev) {
      var nextIdx = -1;
      if (ev.key === 'ArrowRight') nextIdx = (idx + 1) % TAB_IDS.length;
      else if (ev.key === 'ArrowLeft') nextIdx = (idx - 1 + TAB_IDS.length) % TAB_IDS.length;
      else if (ev.key === 'Home') nextIdx = 0;
      else if (ev.key === 'End') nextIdx = TAB_IDS.length - 1;
      if (nextIdx >= 0) {
        ev.preventDefault();
        showAll = false;
        var nextId = TAB_IDS[nextIdx];
        syncTabs(nextId, true);
        var nextBtn = $('tab-' + nextId);
        if (nextBtn) nextBtn.focus();
      }
    });
  });

  var showAllBtn = $('btn-show-all-labs');
  if (showAllBtn) {
    showAllBtn.addEventListener('click', function () {
      showAll = !showAll;
      syncTabs(activeTab, false);
    });
  }

  // =========================================================================
  // INSTRUMENT 1: Counterfactual & Statement-Mutation Lab (#counterfactuals)
  // =========================================================================
  var CF_CASES = [
    {
      id: 'os-cluster',
      num: '01 · QFT AXIOMS',
      shortTitle: 'OS Cluster Shift',
      title: 'Osterwalder–Schrader Cluster Shift: Uniform (m+n)-Shift vs Relative Schwartz Shift',
      brokenLabel: 'Uniform (m+n)-Shift on Bare Functions',
      repairedLabel: 'Relative n-Shift on SchwartzSpace4',
      brokenVerdict: 'COLLAPSE · schwinger_eq_zero_of_pos (Subsingleton)',
      repairedVerdict: 'SOUND · Genuine exp(-m|x-y|) Euclidean Decay',
      brokenFile: 'PhysProof/Physics/QFT/OSTheoryCollapse.lean',
      repairedFile: 'PhysProof/Physics/QFT/SchwartzPositiveControls.lean',
      brokenCode: 'axiom cluster_uniform (m n : Nat) (x : Fin (m+n) -> R4) :\n  Tendsto (fun a => S (m+n) (fun i => x i + a)) atTop\n    (nhds (S m x_left * S n x_right))\n-- Refutation: translation invariance makes LHS constant in a,\n-- proving S_n = 0 for all n >= 1 & Subsingleton OSTheory!',
      repairedCode: 'def ClusterProperty (S : SchwartzOSData) : Prop :=\n  forall (f : PositiveTimeTest m) (g : PositiveTimeTest n),\n    Tendsto (fun a => S (m+n) (f.tensor (translateTest a g)))\n      atTop (nhds (S m f * S n g))\n-- Positive control: timeKernelForm_integral_eq_exp_neg',
      brokenExplain: 'Shifting ALL m + n coordinates simultaneously by a leaves relative separations unchanged. By Euclidean translation invariance the left-hand side is constant in a, forcing S_{m+n}(x) = S_m(x_L) * S_n(x_R) at zero separation and collapsing every n >= 1 correlation to 0.',
      repairedExplain: 'Shifting ONLY the second cluster g by spatial/positive-time separation a while pairing against tempered Schwartz test functions lets S_2(f, translate_a g) decay exponentially as exp(-m|a|) toward S_1(f)S_1(g).',
      blast: ['OSTheory', 'OSPreHilbert', 'osTimeTranslate', 'Wightman_massGap_implies_OS_massGap', 'OSReconstruction']
    },
    {
      id: 'horiz-lift',
      num: '02 · GAUGE BUNDLES',
      shortTitle: 'Horizontal Lift ODE',
      title: 'Principal Bundle Horizontal Lift: Group-Blind Classical.choose vs Manifold C^1 Pushforward',
      brokenLabel: 'Group-Blind Classical.choose Velocity',
      repairedLabel: 'Manifold C^1 Tangent Pushforward',
      brokenVerdict: 'UNSAT · live_pair_unsat : Exists ∧ Unique -> False',
      repairedVerdict: 'SOUND · horizontalLift_deriv_uniqueness (Picard ODE)',
      brokenFile: 'PhysProof/Geometry/Connection/HorizontalLiftChoice.lean',
      repairedFile: 'PhysProof/Geometry/Connection.lean',
      brokenCode: 'noncomputable def horizontalLiftVelocity (u : P) (v : TM) :=\n  if h : exists w, proj_push w = v then Classical.choose h else 0\n-- Refutation (s838/s840): on P = G = Multiplicative R with\n-- constant base path, Existence + Uniqueness derives False!',
      repairedCode: 'theorem horizontalLift_deriv_uniqueness\n  (h1 : HasHorizontalDerivAt conn gamma u1)\n  (h2 : HasHorizontalDerivAt conn gamma u2)\n  (h0 : u1 0 = u2 0) : EqOn u1 u2 (Icc 0 1)\n-- Genuine C^1 derivative in T_u P preserves right G-equivariance.',
      brokenExplain: 'Using Classical.choose on a bare projection preimage ignores fiber multiplication R_g and collapses zero base velocity to constant fiber coordinates, contradicting non-trivial parallel transport and deriving False in the kernel.',
      repairedExplain: 'Typing horizontal velocity through actual C^1 manifold derivatives (HasDerivAt / Picard-Lindelof ODE uniqueness) couples u\'(t) to -omega(u(t)) and makes parallel transport uniquely determined by initial fiber u(0).',
      blast: ['horizontalLift_exists', 'horizontalLift_unique', 'parallelTransport', 'holonomyGroup', 'wilsonLoop_gaugeInvariant']
    },
    {
      id: 'ym-coercivity',
      num: '03 · YANG-MILLS',
      shortTitle: 'Action Coercivity',
      title: 'Yang–Mills Classical Action: Sign-Indefinite Functional vs Lower-Bounded Killing Coercivity',
      brokenLabel: 'Unbounded Sign-Indefinite Action',
      repairedLabel: 'Admissible Lower-Bounded Action (S[A] >= 0)',
      brokenVerdict: 'RUNAWAY · S[c·A] -> -infinity (Path Integral Diverges)',
      repairedVerdict: 'COERCIVE · S_YM[A] = (1/4g^2)||F_A||^2 >= 0',
      brokenFile: 'PhysProof/Targets/YangMillsMassGap.lean',
      repairedFile: 'PhysProof/Physics/Gauge/YangMills.lean',
      brokenCode: '-- Without Killing-form non-negativity S[A] >= 0:\n-- Scaling A_c := c • A on a negative curvature mode drives\n-- S[A_c] = -c^4 ||F||^2 -> -infinity, so exp(-S[A_c]) -> +infinity\n-- and sInf (spectrum H) collapses to Real sInf junk (0)!',
      repairedCode: 'def yangMillsAction (g : Real) (F : CurvatureForm G M) : Real :=\n  (1 / (4 * g ^ 2)) * integral_M (killingNormSq F)\ntheorem yangMillsAction_nonneg (hg : 0 < g) : 0 <= yangMillsAction g F\n-- Compact gauge group SU(N) => positive-definite Killing norm.',
      brokenExplain: 'If the classical action functional admits even one negative-definite direction, field rescaling c * A sends S[A] to -infinity, blowing up the Euclidean weight exp(-S[A]) and invalidating vacuum stability.',
      repairedExplain: 'Compactness of SU(N) gives an Ad-invariant positive-definite inner product on su(N), ensuring S_YM[A] >= 0 everywhere and anchoring the vacuum at flat connections F_A = 0.',
      blast: ['yangMillsAction_nonneg', 'wilsonAction_pos', 'reflectionPositivity_wilson', 'continuumLimit', 'yang_mills_existence_and_mass_gap_unconditional']
    },
    {
      id: 'awareness-grade',
      num: '04 · AWARENESS',
      shortTitle: 'Thermostat vs Rich',
      title: 'AWARENESS Witness Grade: Minimal A1–A4 Spec vs Rich Counterfactual Horizon (|Sym| >= 3)',
      brokenLabel: 'Minimal A1–A4 Spec Alone (Bool Thermostat)',
      repairedLabel: 'Rich Counterfactuals (|Sym| >= 3 + Branching)',
      brokenVerdict: 'TRIVIAL WITNESS · thermostat_isAware (2-State Bool)',
      repairedVerdict: 'NON-TRIVIAL · IsRichlyAware & Alphabet Relativity',
      brokenFile: 'PhysProof/Foundations/Awareness/Core.lean',
      repairedFile: 'PhysProof/Foundations/Awareness/Rich.lean',
      brokenCode: 'theorem thermostat_isAware : IsAware ThermostatSystem\n-- Minimal A1-A4 axioms admit a 2-state Bool switch with\n-- deterministic flip and zero branching futures!',
      repairedCode: 'structure IsRichlyAware (sys : System) : Prop extends IsAware sys where\n  card_sym_ge_three : 3 <= Fintype.card sys.Sym\n  branching_futures : exists s, 3 <= (reachableNext sys s).card\ntheorem thermostat_not_richlyAware : ¬ IsRichlyAware ThermostatSystem',
      brokenExplain: 'In Session 390+, the kernel proved that bare axioms A1-A4 are satisfied by a 2-state Bool thermostat. Honest formalization surfaces that boundary explicitly rather than pretending 4 minimal axioms capture rich agency.',
      repairedExplain: 'IsRichlyAware (Rich.lean:251) plus AlphabetRelativity require >= 3 internal symbols, genuine multi-branch counterfactual futures, and non-trivial world-model compression — provably excluding thermostats.',
      blast: ['IsAware', 'thermostat_isAware', 'IsRichlyAware', 'thermostat_not_richlyAware', 'isAware_not_determined_by_expressive_data']
    },
    {
      id: 'segal-domain',
      num: '05 · SEGAL FIELDS',
      shortTitle: 'dite-Zero vs Schwartz',
      title: 'Segal Quantum Field Linearity: Totalized dite-Zero Off l^2 vs Typed Schwartz Subspace',
      brokenLabel: 'Totalized dite-Zero Off l^2',
      repairedLabel: 'Typed Schwartz / l^2 Subspace Domain',
      brokenVerdict: 'NON-LINEAR · Phi(f + g) != Phi(f) + Phi(g)',
      repairedVerdict: 'LINEAR · Closed Subspace Domain Preserves CCR',
      brokenFile: 'PhysProof/Physics/QFT/FreeField/ScalarField.lean',
      repairedFile: 'PhysProof/Physics/QFT/FreeField/ScalarField.lean',
      brokenCode: 'def phiBroken (f : Nat -> Real) : Operator :=\n  if hf : MemL2 f then buildField f hf else 0\n-- Counterexample (s904): f = (1,1,1,...), g = (0,-1,-1,...)\n-- Neither is in l^2 (phiBroken f = 0, phiBroken g = 0),\n-- yet f + g = e_0 IS in l^2, so phiBroken (f+g) != 0!',
      repairedCode: 'def segalField (f : lp Real 2) : UnboundedOp FockSpace\ntheorem segalField_add (f g : lp Real 2) :\n  segalField (f + g) = segalField f + segalField g\n-- Subspace addition is closed: no junk outside domain!',
      brokenExplain: 'Totalizing a partial mathematical construction by returning 0 outside l^2 is a classic formalization trap: two non-square-summable sequences can cancel their infinite tails to land inside l^2, breaking additivity!',
      repairedExplain: 'Typing test functions in lp Real 2 or SchwartzSpace4 makes vector addition closed inside the domain type itself, so linearity Phi(f + g) = Phi(f) + Phi(g) holds unconditionally in the kernel.',
      blast: ['segalField_add', 'weylRelation', 'freeBosonField_CCR', 'wightmanTwoPoint_posDef', 'freeScalarMassGap']
    }
  ];

  var cfIndex = 0;
  var cfRepaired = false;

  function drawCounterfactualSvg(c, repaired) {
    var svg = $('cf-svg');
    if (!svg) return;
    while (svg.firstChild) svg.removeChild(svg.firstChild);
    var W = 520, H = 230;
    svg.setAttribute('viewBox', '0 0 ' + W + ' ' + H);

    var accent = repaired ? 'var(--labs-ok)' : 'var(--labs-bad)';
    svg.appendChild(svgEl('rect', { x: 8, y: 8, width: W - 16, height: H - 16, rx: 10, fill: 'var(--labs-surface)', stroke: 'var(--labs-line)' }));

    if (c.id === 'os-cluster') {
      // Axes: separation |a| vs S_2(a)
      svg.appendChild(svgEl('line', { x1: 56, y1: 186, x2: 486, y2: 186, stroke: 'var(--labs-line-strong)', 'stroke-width': 1.4 }));
      svg.appendChild(svgEl('line', { x1: 56, y1: 32, x2: 56, y2: 186, stroke: 'var(--labs-line-strong)', 'stroke-width': 1.4 }));
      svg.appendChild(svgEl('text', { x: 484, y: 206, 'text-anchor': 'end', 'font-size': 11, fill: 'var(--labs-ink-mute)' }, 'Euclidean separation |a| -> infinity'));
      svg.appendChild(svgEl('text', { x: 64, y: 28, 'font-size': 11, fill: 'var(--labs-ink-mute)' }, 'Connected 2-point S_2(a)'));
      if (!repaired) {
        svg.appendChild(svgEl('line', { x1: 56, y1: 186, x2: 480, y2: 186, stroke: accent, 'stroke-width': 3.2 }));
        svg.appendChild(svgEl('text', { x: 268, y: 112, 'text-anchor': 'middle', 'font-size': 14, 'font-weight': 700, fill: accent }, 'S_n === 0 everywhere (Subsingleton collapse)'));
        svg.appendChild(svgEl('text', { x: 268, y: 134, 'text-anchor': 'middle', 'font-size': 11.5, fill: 'var(--labs-ink-soft)' }, 'Uniform shift x_i + a cancels in translation-invariant S_{m+n}'));
      } else {
        var pts = [];
        for (var k = 0; k <= 60; k++) {
          var a = k / 12;
          var x = 56 + (k / 60) * 424;
          var y = 186 - 138 * Math.exp(-0.85 * a);
          pts.push(x.toFixed(1) + ',' + y.toFixed(1));
        }
        svg.appendChild(svgEl('line', { x1: 56, y1: 186, x2: 480, y2: 186, stroke: 'var(--labs-teal)', 'stroke-dasharray': '4 4' }));
        svg.appendChild(svgEl('polyline', { points: pts.join(' '), fill: 'none', stroke: accent, 'stroke-width': 3 }));
        svg.appendChild(svgEl('text', { x: 290, y: 78, 'font-size': 13, 'font-weight': 700, fill: accent }, 'S_2(f, translate_a g) ~ exp(-m |a|)'));
        svg.appendChild(svgEl('text', { x: 290, y: 98, 'font-size': 11.5, fill: 'var(--labs-ink-soft)' }, 'Relative Schwartz shift preserves mass-gap clustering'));
      }
    } else if (c.id === 'horiz-lift') {
      // Fiber bundle diagram
      for (var fx = 90; fx <= 430; fx += 85) {
        svg.appendChild(svgEl('line', { x1: fx, y1: 34, x2: fx, y2: 158, stroke: 'var(--labs-line)', 'stroke-dasharray': '3 3' }));
      }
      svg.appendChild(svgEl('path', { d: 'M 70 184 Q 260 164 450 184', fill: 'none', stroke: 'var(--labs-ink-soft)', 'stroke-width': 2 }));
      svg.appendChild(svgEl('text', { x: 260, y: 206, 'text-anchor': 'middle', 'font-size': 11, fill: 'var(--labs-ink-mute)' }, 'Base curve gamma(t) in M'));
      if (!repaired) {
        svg.appendChild(svgEl('line', { x1: 90, y1: 68, x2: 430, y2: 68, stroke: accent, 'stroke-width': 2.6 }));
        svg.appendChild(svgEl('line', { x1: 90, y1: 124, x2: 430, y2: 68, stroke: accent, 'stroke-width': 2.6, 'stroke-dasharray': '5 4' }));
        svg.appendChild(svgEl('circle', { cx: 430, cy: 68, r: 7, fill: accent }));
        svg.appendChild(svgEl('text', { x: 260, y: 52, 'text-anchor': 'middle', 'font-size': 13, 'font-weight': 700, fill: accent }, 'Classical.choose ignores R_g -> 1 = 2 (False!)'));
      } else {
        svg.appendChild(svgEl('path', { d: 'M 90 66 C 190 50, 320 92, 430 76', fill: 'none', stroke: accent, 'stroke-width': 2.8 }));
        svg.appendChild(svgEl('path', { d: 'M 90 116 C 190 100, 320 142, 430 126', fill: 'none', stroke: 'var(--labs-teal)', 'stroke-width': 2.4 }));
        svg.appendChild(svgEl('text', { x: 260, y: 44, 'text-anchor': 'middle', 'font-size': 13, 'font-weight': 700, fill: accent }, 'R_g-equivariant Picard ODE lifts u_2(t) = u_1(t) · g'));
      }
    } else if (c.id === 'ym-coercivity') {
      svg.appendChild(svgEl('line', { x1: 56, y1: 118, x2: 476, y2: 118, stroke: 'var(--labs-line-strong)', 'stroke-width': 1.2 }));
      svg.appendChild(svgEl('line', { x1: 266, y1: 26, x2: 266, y2: 202, stroke: 'var(--labs-line-strong)', 'stroke-width': 1.2 }));
      var qPts = [];
      for (var qi = -30; qi <= 30; qi++) {
        var sc = qi / 15;
        var qx = 266 + sc * 95;
        var val = repaired ? (0.28 * Math.pow(sc, 4) + 0.22 * sc * sc) : (-0.26 * Math.pow(sc, 4) + 0.18 * sc * sc);
        var qy = repaired ? (168 - val * 36) : (88 - val * 28);
        qy = Math.max(24, Math.min(204, qy));
        qPts.push(qx.toFixed(1) + ',' + qy.toFixed(1));
      }
      svg.appendChild(svgEl('polyline', { points: qPts.join(' '), fill: 'none', stroke: accent, 'stroke-width': 3 }));
      svg.appendChild(svgEl('circle', { cx: 266, cy: repaired ? 168 : 88, r: 5.5, fill: accent }));
      svg.appendChild(svgEl('text', { x: 266, y: 214, 'text-anchor': 'middle', 'font-size': 11, fill: 'var(--labs-ink-mute)' }, 'Gauge field amplitude scale c · A'));
      svg.appendChild(svgEl('text', { x: 266, y: 40, 'text-anchor': 'middle', 'font-size': 13, 'font-weight': 700, fill: accent },
        repaired ? 'Coercive S_YM[A] >= 0 · Vacuum stable at F_A = 0' : 'Unbounded S[c·A] -> -inf · Weight exp(-S) explodes'));
    } else if (c.id === 'awareness-grade') {
      if (!repaired) {
        svg.appendChild(svgEl('circle', { cx: 185, cy: 116, r: 28, fill: 'var(--labs-inset)', stroke: accent, 'stroke-width': 2.5 }));
        svg.appendChild(svgEl('circle', { cx: 335, cy: 116, r: 28, fill: 'var(--labs-inset)', stroke: accent, 'stroke-width': 2.5 }));
        svg.appendChild(svgEl('text', { x: 185, y: 120, 'text-anchor': 'middle', 'font-size': 12, 'font-weight': 700, fill: 'var(--labs-ink)' }, 'false'));
        svg.appendChild(svgEl('text', { x: 335, y: 120, 'text-anchor': 'middle', 'font-size': 12, 'font-weight': 700, fill: 'var(--labs-ink)' }, 'true'));
        svg.appendChild(svgEl('path', { d: 'M 214 102 Q 260 72 306 102', fill: 'none', stroke: accent, 'stroke-width': 2 }));
        svg.appendChild(svgEl('path', { d: 'M 306 130 Q 260 160 214 130', fill: 'none', stroke: accent, 'stroke-width': 2 }));
        svg.appendChild(svgEl('text', { x: 260, y: 44, 'text-anchor': 'middle', 'font-size': 13, 'font-weight': 700, fill: accent }, '2-State Bool Thermostat satisfies bare A1-A4!'));
        svg.appendChild(svgEl('text', { x: 260, y: 196, 'text-anchor': 'middle', 'font-size': 11.5, fill: 'var(--labs-ink-soft)' }, '|Sym| = 2 · 0 counterfactual branches · trivial self-map'));
      } else {
        var nodes = [[105, 116, 's_0'], [235, 62, 'pi_1'], [235, 116, 'pi_2'], [235, 170, 'pi_3'], [385, 48, 'w_11'], [385, 116, 'w_21'], [385, 184, 'w_32']];
        var edges = [[0,1],[0,2],[0,3],[1,4],[2,5],[3,6],[2,4],[3,5]];
        edges.forEach(function (e) {
          svg.appendChild(svgEl('line', { x1: nodes[e[0]][0], y1: nodes[e[0]][1], x2: nodes[e[1]][0], y2: nodes[e[1]][1], stroke: 'var(--labs-teal)', 'stroke-width': 2 }));
        });
        nodes.forEach(function (n, idx) {
          svg.appendChild(svgEl('circle', { cx: n[0], cy: n[1], r: idx === 0 ? 20 : 16, fill: 'var(--labs-inset)', stroke: accent, 'stroke-width': 2.2 }));
          svg.appendChild(svgEl('text', { x: n[0], y: n[1] + 4, 'text-anchor': 'middle', 'font-size': 11, 'font-weight': 700, fill: 'var(--labs-ink)' }, n[2]));
        });
        svg.appendChild(svgEl('text', { x: 260, y: 30, 'text-anchor': 'middle', 'font-size': 13, 'font-weight': 700, fill: accent }, 'IsRichlyAware: |Sym| >= 3 + Counterfactual Horizon Tree'));
      }
    } else {
      // segal-domain
      svg.appendChild(svgEl('polygon', { points: '70,165 185,95 450,95 335,165', fill: 'var(--labs-teal-soft)', stroke: 'var(--labs-teal)', 'stroke-width': 1.8 }));
      svg.appendChild(svgEl('text', { x: 392, y: 154, 'text-anchor': 'end', 'font-size': 11.5, 'font-weight': 700, fill: 'var(--labs-teal)' }, 'Closed subspace l^2 / Schwartz'));
      if (!repaired) {
        svg.appendChild(svgEl('line', { x1: 170, y1: 140, x2: 245, y2: 46, stroke: accent, 'stroke-width': 2.4, 'stroke-dasharray': '4 3' }));
        svg.appendChild(svgEl('line', { x1: 245, y1: 46, x2: 305, y2: 132, stroke: accent, 'stroke-width': 2.4, 'stroke-dasharray': '4 3' }));
        svg.appendChild(svgEl('line', { x1: 170, y1: 140, x2: 305, y2: 132, stroke: 'var(--labs-ok)', 'stroke-width': 2.8 }));
        svg.appendChild(svgEl('text', { x: 245, y: 36, 'text-anchor': 'middle', 'font-size': 12.5, 'font-weight': 700, fill: accent }, 'f, g not in l^2 -> dite zeros both, yet f+g = e_0 in l^2!'));
        svg.appendChild(svgEl('text', { x: 260, y: 198, 'text-anchor': 'middle', 'font-size': 12, fill: accent }, 'Phi(f + g) = Phi(e_0) != 0 + 0 = Phi(f) + Phi(g)'));
      } else {
        svg.appendChild(svgEl('line', { x1: 155, y1: 144, x2: 245, y2: 118, stroke: accent, 'stroke-width': 2.6 }));
        svg.appendChild(svgEl('line', { x1: 245, y1: 118, x2: 332, y2: 134, stroke: accent, 'stroke-width': 2.6 }));
        svg.appendChild(svgEl('line', { x1: 155, y1: 144, x2: 332, y2: 134, stroke: 'var(--labs-teal)', 'stroke-width': 2.8 }));
        svg.appendChild(svgEl('text', { x: 260, y: 62, 'text-anchor': 'middle', 'font-size': 13, 'font-weight': 700, fill: accent }, 'Typed domain f, g : lp Real 2 -> f + g stays inside l^2'));
        svg.appendChild(svgEl('text', { x: 260, y: 198, 'text-anchor': 'middle', 'font-size': 12, fill: accent }, 'segalField (f + g) = segalField f + segalField g (pure kernel)'));
      }
    }
  }

  function renderCounterfactual() {
    var c = CF_CASES[cfIndex];
    var strip = $('cf-case-strip');
    if (strip) {
      Array.prototype.forEach.call(strip.querySelectorAll('.cf-case-btn'), function (b, i) {
        b.classList.toggle('is-active', i === cfIndex);
        b.setAttribute('aria-pressed', i === cfIndex ? 'true' : 'false');
      });
    }
    $('cf-title').textContent = c.title;
    var bBtn = $('cf-btn-broken');
    var rBtn = $('cf-btn-repaired');
    bBtn.textContent = '1 · ' + c.brokenLabel;
    rBtn.textContent = '2 · ' + c.repairedLabel;
    bBtn.setAttribute('aria-pressed', !cfRepaired ? 'true' : 'false');
    rBtn.setAttribute('aria-pressed', cfRepaired ? 'true' : 'false');

    var vPill = $('cf-verdict');
    vPill.textContent = cfRepaired ? c.repairedVerdict : c.brokenVerdict;
    vPill.className = 'cf-verdict-pill ' + (cfRepaired ? 'ok' : 'bad');

    $('cf-explain').textContent = cfRepaired ? c.repairedExplain : c.brokenExplain;
    $('cf-broken-file').textContent = c.brokenFile;
    $('cf-repaired-file').textContent = c.repairedFile;
    $('cf-broken-code').textContent = c.brokenCode;
    $('cf-repaired-code').textContent = c.repairedCode;
    $('cf-box-broken').className = 'cf-code-box' + (!cfRepaired ? ' active-bad' : '');
    $('cf-box-repaired').className = 'cf-code-box' + (cfRepaired ? ' active-ok' : '');

    var cone = $('cf-cone-chain');
    cone.innerHTML = '';
    c.blast.forEach(function (name, idx) {
      if (idx > 0) {
        var arr = document.createElement('span');
        arr.textContent = '→';
        arr.style.color = 'var(--labs-ink-mute)';
        cone.appendChild(arr);
      }
      var tag = document.createElement('a');
      tag.href = '/atlas?focus=' + encodeURIComponent('d:PhysProof.' + name);
      tag.className = 'cf-cone-node ' + (cfRepaired ? 'sound' : 'compromised');
      tag.textContent = name;
      cone.appendChild(tag);
    });
    drawCounterfactualSvg(c, cfRepaired);
  }

  Array.prototype.forEach.call(document.querySelectorAll('.cf-case-btn'), function (btn) {
    btn.addEventListener('click', function () {
      cfIndex = Number(btn.getAttribute('data-cf-idx')) || 0;
      renderCounterfactual();
    });
  });
  $('cf-btn-broken').addEventListener('click', function () { cfRepaired = false; renderCounterfactual(); });
  $('cf-btn-repaired').addEventListener('click', function () { cfRepaired = true; renderCounterfactual(); });

  // =========================================================================
  // INSTRUMENT 2: Live Cech H^1 Hollow-Triangle Nerve (#nerve-cohomology)
  // =========================================================================
  // S_3 = Sym({0: genuine, 1: specified, 2: axiomDischarged})
  var S3 = [
    { id: 0, name: 'id (genuine, specified, axiom)', map: [0, 1, 2] },
    { id: 1, name: 'swap (genuine <-> specified)', map: [1, 0, 2] },
    { id: 2, name: 'swap (specified <-> axiom)', map: [0, 2, 1] },
    { id: 3, name: 'swap (genuine <-> axiom)', map: [2, 1, 0] },
    { id: 4, name: '3-cycle (gen -> spec -> ax)', map: [1, 2, 0] },
    { id: 5, name: '3-cycle (gen -> ax -> spec)', map: [2, 0, 1] }
  ];
  function invPerm(m) {
    var r = [0, 0, 0];
    r[m[0]] = 0; r[m[1]] = 1; r[m[2]] = 2;
    return r;
  }
  function compPerm(a, b) {
    return [a[b[0]], a[b[1]], a[b[2]]];
  }
  function eqPerm(a, b) {
    return a[0] === b[0] && a[1] === b[1] && a[2] === b[2];
  }

  var cochain = { A: 0, B: 0, C: 0 };
  var globalDetour = false;
  // Cocycle: g_AB = id (0), g_BC = id (0), g_AC = swap(gen<->spec) (1)
  var G_AB = S3[0].map, G_BC = S3[0].map, G_AC = S3[1].map;

  var NERVE_NODES = [
    { id: 'cylindrical', label: 'Analysis.Measure.Cylindrical', short: 'Cylindrical (U_A)', x: 145, y: 66, root: 'A' },
    { id: 'infoMedium', label: 'ConstructorTheory.InformationMedium', short: 'InfoMedium (U_B)', x: 435, y: 66, root: 'B' },
    { id: 'discreteness', label: 'Wheeler.Discreteness', short: 'Discreteness (U_C)', x: 290, y: 292, root: 'C' },
    { id: 'linter', label: 'Util.Linter', short: 'Linter (U_A ∩ U_B)', x: 290, y: 54, organ: 'AB' },
    { id: 'assertPK', label: 'Util.AssertPureKernel', short: 'AssertPureKernel (U_A ∩ U_C)', x: 162, y: 194, organ: 'AC' },
    { id: 'brainfuck', label: 'Phase0.Brainfuck', short: 'Brainfuck (U_B ∩ U_C)', x: 418, y: 194, organ: 'BC' },
    { id: 'task', label: 'Foundations.Task', short: 'Task', x: 356, y: 108, sub: 'B' },
    { id: 'gapDetector', label: 'ItFromBit.GapDetector', short: 'GapDetector', x: 492, y: 132, sub: 'B' },
    { id: 'interpreter', label: 'Phase0.Interpreter', short: 'Interpreter', x: 504, y: 194, sub: 'B' },
    { id: 'cellular', label: 'Wheeler.CellularAutomaton', short: 'CellularAutomaton', x: 358, y: 248, sub: 'C' },
    { id: 'wheelerBasic', label: 'Wheeler.Basic', short: 'Wheeler.Basic', x: 214, y: 256, sub: 'C' }
  ];
  var NERVE_EDGES = [
    ['cylindrical', 'linter'], ['cylindrical', 'assertPK'],
    ['infoMedium', 'linter'], ['infoMedium', 'task'], ['task', 'linter'],
    ['infoMedium', 'gapDetector'], ['gapDetector', 'brainfuck'], ['gapDetector', 'interpreter'], ['interpreter', 'brainfuck'],
    ['discreteness', 'assertPK'], ['discreteness', 'brainfuck'], ['discreteness', 'cellular'], ['cellular', 'brainfuck'],
    ['discreteness', 'wheelerBasic']
  ];
  // Wait: keep exact 13 live import edges of LiveImportHollow (discreteness->brainfuck is via cellular->brainfuck)
  NERVE_EDGES = [
    ['cylindrical', 'linter'], ['cylindrical', 'assertPK'],
    ['infoMedium', 'linter'], ['infoMedium', 'task'], ['task', 'linter'],
    ['infoMedium', 'gapDetector'], ['gapDetector', 'brainfuck'], ['gapDetector', 'interpreter'], ['interpreter', 'brainfuck'],
    ['discreteness', 'assertPK'], ['discreteness', 'cellular'], ['cellular', 'brainfuck'],
    ['discreteness', 'wheelerBasic']
  ];

  function renderNerve() {
    var sA = S3[cochain.A].map, sB = S3[cochain.B].map, sC = S3[cochain.C].map;
    var okAB = eqPerm(compPerm(invPerm(sA), sB), G_AB);
    var okBC = eqPerm(compPerm(invPerm(sB), sC), G_BC);
    var okAC = eqPerm(compPerm(invPerm(sA), sC), G_AC);
    var twistedCount = (okAB ? 0 : 1) + (okBC ? 0 : 1) + (okAC ? 0 : 1);

    $('sel-sA').value = String(cochain.A);
    $('sel-sB').value = String(cochain.B);
    $('sel-sC').value = String(cochain.C);

    $('organ-ab-status').textContent = okAB ? 'UNTWISTED (s_A^-1 s_B = id)' : 'TWISTED (s_A^-1 s_B != id)';
    $('organ-ab-status').className = okAB ? 'nerve-badge-ok' : 'nerve-badge-twist';
    $('organ-bc-status').textContent = okBC ? 'UNTWISTED (s_B^-1 s_C = id)' : 'TWISTED (s_B^-1 s_C != id)';
    $('organ-bc-status').className = okBC ? 'nerve-badge-ok' : 'nerve-badge-twist';
    $('organ-ac-status').textContent = okAC ? 'UNTWISTED (s_A^-1 s_C = swap)' : 'TWISTED (s_A^-1 s_C != swap)';
    $('organ-ac-status').className = okAC ? 'nerve-badge-ok' : 'nerve-badge-twist';

    var summary = $('nerve-live-summary');
    if (globalDetour) {
      summary.innerHTML = '<strong>Global 387-Module Nerve Detour Active:</strong> External root cones (e.g. <code>PhysProof.lean</code>) supply filled 2-simplices across 36,463 overlap edges, saturating the 36,086-D cycle space so <strong>beta_1(F_2) = 0</strong> globally even though the restricted 3-cover keeps <strong>' + twistedCount + '</strong> twisted organ(s) locally!';
    } else {
      summary.innerHTML = '<strong>Local 3-Cover Obstruction Active:</strong> U_A ∩ U_B ∩ U_C = empty, and <strong>' + twistedCount + ' of 3</strong> self-honesty overlap organs remain twisted (<code>g_AB · g_BC = id != swap = g_AC</code>). No local S_3 relabeling can untwist all three simultaneously (<strong>Cech H^1 != 0</strong>).';
    }

    var svg = $('nerve-svg');
    while (svg.firstChild) svg.removeChild(svg.firstChild);
    svg.setAttribute('viewBox', '0 0 580 340');
    svg.appendChild(svgEl('rect', { x: 6, y: 6, width: 568, height: 328, rx: 10, fill: 'var(--labs-surface)', stroke: 'var(--labs-line)' }));

    // Hollow triangle center callout or Global Detour filled 2-simplices
    if (globalDetour) {
      svg.appendChild(svgEl('polygon', { points: '145,66 435,66 290,168', fill: 'rgba(42,127,123,0.14)', stroke: 'var(--labs-teal)', 'stroke-dasharray': '4 3' }));
      svg.appendChild(svgEl('polygon', { points: '435,66 290,292 290,168', fill: 'rgba(42,127,123,0.14)', stroke: 'var(--labs-teal)', 'stroke-dasharray': '4 3' }));
      svg.appendChild(svgEl('polygon', { points: '145,66 290,292 290,168', fill: 'rgba(42,127,123,0.14)', stroke: 'var(--labs-teal)', 'stroke-dasharray': '4 3' }));
    } else {
      svg.appendChild(svgEl('polygon', { points: '290,54 418,194 162,194', fill: 'rgba(185,56,44,0.06)', stroke: 'var(--labs-bad)', 'stroke-dasharray': '5 4', 'stroke-width': 1.4 }));
      svg.appendChild(svgEl('text', { x: 290, y: 150, 'text-anchor': 'middle', 'font-size': 11.5, 'font-weight': 700, fill: 'var(--labs-bad)' }, 'U_A ∩ U_B ∩ U_C = ∅'));
      svg.appendChild(svgEl('text', { x: 290, y: 166, 'text-anchor': 'middle', 'font-size': 11, fill: 'var(--labs-ink-mute)' }, 'Hollow 1-cycle (H^1 != 0)'));
    }

    var byId = {};
    NERVE_NODES.forEach(function (n) { byId[n.id] = n; });

    NERVE_EDGES.forEach(function (pair) {
      var u = byId[pair[0]], v = byId[pair[1]];
      svg.appendChild(svgEl('line', {
        x1: u.x, y1: u.y, x2: v.x, y2: v.y,
        stroke: 'var(--labs-line-strong)', 'stroke-width': 1.6
      }));
    });

    if (globalDetour) {
      var apex = { x: 290, y: 168 };
      svg.appendChild(svgEl('circle', { cx: apex.x, cy: apex.y, r: 15, fill: 'var(--labs-teal)', stroke: 'var(--labs-surface)', 'stroke-width': 2 }));
      svg.appendChild(svgEl('text', { x: apex.x, y: apex.y + 4, 'text-anchor': 'middle', 'font-size': 10.5, 'font-weight': 700, fill: '#fff' }, '387'));
      svg.appendChild(svgEl('text', { x: apex.x, y: apex.y + 29, 'text-anchor': 'middle', 'font-size': 11, 'font-weight': 700, fill: 'var(--labs-teal)' }, 'External Cone (beta_1 = 0)'));
    }

    NERVE_NODES.forEach(function (n) {
      var stroke = 'var(--labs-line-strong)';
      var fill = 'var(--labs-inset)';
      var r = 11;
      if (n.root) {
        stroke = 'var(--labs-teal)';
        fill = 'var(--labs-teal-soft)';
        r = 16;
      } else if (n.organ) {
        var ok = (n.organ === 'AB' && okAB) || (n.organ === 'BC' && okBC) || (n.organ === 'AC' && okAC);
        stroke = ok ? 'var(--labs-ok)' : 'var(--labs-bad)';
        fill = 'var(--labs-surface)';
        r = 14;
      }
      var g = svgEl('g', { style: n.root ? 'cursor:pointer' : '' });
      g.appendChild(svgEl('circle', { cx: n.x, cy: n.y, r: r, fill: fill, stroke: stroke, 'stroke-width': n.root || n.organ ? 2.6 : 1.5 }));
      var ty = n.y < 80 ? n.y - r - 6 : (n.y > 270 ? n.y + r + 13 : n.y + r + 12);
      g.appendChild(svgEl('text', { x: n.x, y: ty, 'text-anchor': 'middle', 'font-size': 11, 'font-weight': (n.root || n.organ) ? 700 : 500, fill: 'var(--labs-ink)' }, n.short));
      if (n.root) {
        g.appendChild(svgEl('text', { x: n.x, y: n.y + 4, 'text-anchor': 'middle', 'font-size': 11, 'font-weight': 700, fill: 'var(--labs-teal)' }, 's_' + n.root));
        g.addEventListener('click', function () {
          cochain[n.root] = (cochain[n.root] + 1) % 6;
          renderNerve();
        });
      }
      svg.appendChild(g);
    });
  }

  ['A', 'B', 'C'].forEach(function (k) {
    $('sel-s' + k).addEventListener('change', function (ev) {
      cochain[k] = Number(ev.target.value) || 0;
      renderNerve();
    });
  });
  $('nerve-detour-chk').addEventListener('change', function (ev) {
    globalDetour = Boolean(ev.target.checked);
    renderNerve();
  });
  $('btn-verify-216').addEventListener('click', function () {
    var trivial = 0;
    for (var a = 0; a < 6; a++) {
      for (var b = 0; b < 6; b++) {
        for (var c = 0; c < 6; c++) {
          var ok1 = eqPerm(compPerm(invPerm(S3[a].map), S3[b].map), G_AB);
          var ok2 = eqPerm(compPerm(invPerm(S3[b].map), S3[c].map), G_BC);
          var ok3 = eqPerm(compPerm(invPerm(S3[a].map), S3[c].map), G_AC);
          if (ok1 && ok2 && ok3) trivial++;
        }
      }
    }
    $('verify-216-out').textContent = 'Checked all 6^3 = 216 S_3 cochains: ' + trivial + ' / 216 trivialize the swap cocycle -> Non-trivial Cech H^1 verified!';
  });

  // =========================================================================
  // INSTRUMENT 3: Exposition Friction D_KL(d||a) & Tao Proof Economy
  // =========================================================================
  var STEP_NAMES = ['1. Domain', '2. Regularity', '3. Crux Lemma', '4. Tail Bound', '5. Gluing', '6. Corollary'];
  var rawD = [6, 10, 46, 22, 11, 5];
  var rawA = [6, 10, 46, 22, 11, 5];

  function normalize(arr) {
    var sum = arr.reduce(function (s, v) { return s + Math.max(0.5, v); }, 0);
    return arr.map(function (v) { return Math.max(0.5, v) / sum; });
  }

  function renderExposition() {
    var d = normalize(rawD);
    var a = normalize(rawA);
    var Hd = 0, Hda = 0;
    for (var i = 0; i < 6; i++) {
      Hd -= d[i] * Math.log(d[i]);
      Hda -= d[i] * Math.log(a[i]);
    }
    var dkl = Math.max(0, Hda - Hd);
    $('ro-hd').textContent = Hd.toFixed(4) + ' nats';
    $('ro-hda').textContent = Hda.toFixed(4) + ' nats';
    $('ro-dkl').textContent = dkl.toFixed(4) + ' nats';
    $('ro-dkl').style.color = dkl < 0.03 ? 'var(--labs-ok)' : (dkl < 0.40 ? 'var(--labs-warn)' : 'var(--labs-bad)');

    var svg = $('dkl-svg');
    while (svg.firstChild) svg.removeChild(svg.firstChild);
    svg.setAttribute('viewBox', '0 0 500 185');
    svg.appendChild(svgEl('rect', { x: 4, y: 4, width: 492, height: 177, rx: 8, fill: 'var(--labs-surface)', stroke: 'var(--labs-line)' }));
    var base = 150, maxP = Math.max(0.55, Math.max.apply(null, d.concat(a)));
    for (var s = 0; s < 6; s++) {
      var gx = 34 + s * 74;
      var hdBar = (d[s] / maxP) * 116;
      var haBar = (a[s] / maxP) * 116;
      svg.appendChild(svgEl('rect', { x: gx, y: base - hdBar, width: 22, height: hdBar, rx: 3, fill: 'var(--labs-teal)' }));
      svg.appendChild(svgEl('rect', { x: gx + 25, y: base - haBar, width: 22, height: haBar, rx: 3, fill: 'var(--labs-warn)' }));
      svg.appendChild(svgEl('text', { x: gx + 23, y: 168, 'text-anchor': 'middle', 'font-size': 11, fill: 'var(--labs-ink-soft)' }, 'S' + (s + 1)));
    }
    // Flat polish reference line 1/6
    var flatY = base - ((1 / 6) / maxP) * 116;
    svg.appendChild(svgEl('line', { x1: 24, y1: flatY, x2: 478, y2: flatY, stroke: 'var(--labs-ink-mute)', 'stroke-dasharray': '4 3' }));
    svg.appendChild(svgEl('text', { x: 476, y: flatY - 5, 'text-anchor': 'end', 'font-size': 11, fill: 'var(--labs-ink-mute)' }, 'flat 1/6 (ln 6 = 1.7918 nats)'));
  }

  function applyPreset(kind) {
    rawD = [6, 10, 46, 22, 11, 5];
    if (kind === 'faithful') rawA = [6, 10, 46, 22, 11, 5];
    else if (kind === 'slick') rawA = [17, 17, 17, 17, 17, 17];
    else if (kind === 'inverted') rawA = [38, 22, 2, 5, 8, 25];
    for (var i = 0; i < 6; i++) {
      $('d-step-' + i).value = String(rawD[i]);
      $('a-step-' + i).value = String(rawA[i]);
    }
    Array.prototype.forEach.call(document.querySelectorAll('.econ-preset-btn'), function (b) {
      b.classList.toggle('is-active', b.getAttribute('data-preset') === kind);
    });
    renderExposition();
  }

  Array.prototype.forEach.call(document.querySelectorAll('.econ-preset-btn'), function (btn) {
    btn.addEventListener('click', function () { applyPreset(btn.getAttribute('data-preset')); });
  });
  for (var si = 0; si < 6; si++) {
    (function (idx) {
      $('d-step-' + idx).addEventListener('input', function (e) { rawD[idx] = Number(e.target.value); renderExposition(); });
      $('a-step-' + idx).addEventListener('input', function (e) { rawA[idx] = Number(e.target.value); renderExposition(); });
    })(si);
  }

  // ---- Part B: Tao Flow Pipeline & Red/Blue Triage ----
  function renderPipeline() {
    var lam = Number($('sl-lam').value);
    var ver = Number($('sl-ver').value);
    var exp = Number($('sl-exp').value);
    var can = Number($('sl-can').value);
    var dig = Number($('sl-dig').value);
    var K = Number($('sl-K').value);
    var tCount = Number($('sl-t').value);
    var fCount = Number($('sl-f').value);

    $('out-lam').textContent = String(lam);
    $('out-ver').textContent = String(ver);
    $('out-exp').textContent = String(exp);
    $('out-can').textContent = String(can);
    $('out-dig').textContent = String(dig);
    $('out-K').textContent = String(K);
    $('out-t').textContent = String(tCount);
    $('out-f').textContent = String(fCount);

    var upstream = Math.min(lam, ver);
    var downSolid = Math.min(exp, can);
    var downTotal = downSolid + dig;
    var taoCap = Math.min(upstream, downTotal);
    var amdahl = Math.min(ver, downTotal);
    var drift = Math.max(0, upstream - downTotal);

    var totalCand = Math.max(1, tCount + fCount);
    var triageYield = Math.min(K, tCount + fCount) * (tCount / totalCand);
    var filteredYield = Math.min(K, tCount);

    $('ro-taocap').textContent = taoCap.toFixed(1) + '/s';
    $('ro-amdahl').textContent = amdahl.toFixed(1) + '/s';
    $('ro-triage').textContent = triageYield.toFixed(2) + ' vs ' + filteredYield.toFixed(1);

    var svg = $('pipe-svg');
    while (svg.firstChild) svg.removeChild(svg.firstChild);
    svg.setAttribute('viewBox', '0 0 500 185');
    svg.appendChild(svgEl('rect', { x: 4, y: 4, width: 492, height: 177, rx: 8, fill: 'var(--labs-surface)', stroke: 'var(--labs-line)' }));

    // Left half: Backlog q_k = k * max(0, upstream - downTotal) across k = 0..10
    svg.appendChild(svgEl('text', { x: 18, y: 24, 'font-size': 11, 'font-weight': 700, fill: 'var(--labs-ink)' }, 'Indigestion Queue q_k = k · ' + drift.toFixed(0)));
    svg.appendChild(svgEl('line', { x1: 24, y1: 148, x2: 238, y2: 148, stroke: 'var(--labs-line-strong)' }));
    var maxQ = Math.max(20, drift * 10);
    var qPts = [];
    for (var k = 0; k <= 10; k++) {
      var qx = 24 + (k / 10) * 210;
      var qy = 148 - ((k * drift) / maxQ) * 106;
      qPts.push(qx.toFixed(1) + ',' + qy.toFixed(1));
    }
    svg.appendChild(svgEl('polyline', { points: qPts.join(' '), fill: 'none', stroke: drift > 0 ? 'var(--labs-bad)' : 'var(--labs-ok)', 'stroke-width': 2.8 }));
    svg.appendChild(svgEl('text', { x: 130, y: 168, 'text-anchor': 'middle', 'font-size': 11, fill: 'var(--labs-ink-mute)' }, drift > 0 ? 'Unbounded linear backlog!' : 'Queue stable (q_k = 0)'));

    // Right half: Red/Blue Team Triage Yield comparison bars
    svg.appendChild(svgEl('text', { x: 268, y: 24, 'font-size': 11, 'font-weight': 700, fill: 'var(--labs-ink)' }, 'Goodhart Triage vs Kernel Filter'));
    svg.appendChild(svgEl('line', { x1: 268, y1: 148, x2: 480, y2: 148, stroke: 'var(--labs-line-strong)' }));
    var maxY = Math.max(10, K, tCount);
    var hUnf = (triageYield / maxY) * 104;
    var hFil = (filteredYield / maxY) * 104;
    svg.appendChild(svgEl('rect', { x: 300, y: 148 - hUnf, width: 52, height: hUnf, rx: 4, fill: 'var(--labs-warn)' }));
    svg.appendChild(svgEl('rect', { x: 392, y: 148 - hFil, width: 52, height: hFil, rx: 4, fill: 'var(--labs-ok)' }));
    svg.appendChild(svgEl('text', { x: 326, y: 168, 'text-anchor': 'middle', 'font-size': 11, fill: 'var(--labs-ink-soft)' }, 'Unfiltered (' + triageYield.toFixed(1) + ')'));
    svg.appendChild(svgEl('text', { x: 418, y: 168, 'text-anchor': 'middle', 'font-size': 11, fill: 'var(--labs-ink-soft)' }, 'Blue+Red (' + filteredYield.toFixed(1) + ')'));
  }

  ['sl-lam', 'sl-ver', 'sl-exp', 'sl-can', 'sl-dig', 'sl-K', 'sl-t', 'sl-f'].forEach(function (id) {
    $(id).addEventListener('input', renderPipeline);
  });

  // Initialize from URL hash if present
  var initHash = (typeof location !== 'undefined' && location.hash) ? location.hash.slice(1) : '';
  if (TAB_IDS.indexOf(initHash) !== -1) {
    syncTabs(initHash, false);
  } else {
    syncTabs('counterfactuals', false);
  }
  window.addEventListener('hashchange', function () {
    var h = location.hash ? location.hash.slice(1) : '';
    if (TAB_IDS.indexOf(h) !== -1) { showAll = false; syncTabs(h, false); }
  });

  renderCounterfactual();
  renderNerve();
  applyPreset('faithful');
  renderPipeline();
})();
`;

export function renderLabsPage() {
  const s3Options = [
    '0: id (genuine, specified, axiom)',
    '1: swap (genuine <-> specified)',
    '2: swap (specified <-> axiom)',
    '3: swap (genuine <-> axiom)',
    '4: 3-cycle (gen -> spec -> ax)',
    '5: 3-cycle (gen -> ax -> spec)'
  ].map((label, i) => '<option value="' + i + '">' + label + '</option>').join('');

  const stepSliders = [
    '1. Domain', '2. Regularity', '3. Crux Lemma', '4. Tail Bound', '5. Gluing', '6. Corollary'
  ].map((name, i) => (
    '<div>' + name + '</div>'
    + '<label class="sr-only" for="d-step-' + i + '">Difficulty ' + name + '</label>'
    + '<input id="d-step-' + i + '" type="range" min="1" max="60" value="' + [6, 10, 46, 22, 11, 5][i] + '" title="True proof difficulty d_' + (i + 1) + '">'
    + '<label class="sr-only" for="a-step-' + i + '">Emphasis ' + name + '</label>'
    + '<input id="a-step-' + i + '" type="range" min="1" max="60" value="' + [6, 10, 46, 22, 11, 5][i] + '" title="Prose emphasis a_' + (i + 1) + '">'
  )).join('');

  return '<!DOCTYPE html>\n<html lang="en">\n<head>\n'
    + '<meta charset="utf-8">\n'
    + '<meta name="viewport" content="width=device-width, initial-scale=1">\n'
    + '<title>Interactive Labs — Counterfactuals, Nerve Cohomology &amp; Proof Economy · PhysProof</title>\n'
    + '<style>' + THEME_CSS + '\n' + LABS_CSS + '</style>\n'
    + '</head>\n<body class="labs-body">\n'
    + '<a class="labs-skip" href="#labs-main">Skip to interactive laboratories</a>\n'
    + '<div class="labs-wrap">\n'
    + '  <div class="labs-standalone-nav" role="navigation" aria-label="Observatory scale">\n'
    + '    <a class="labs-brand" href="/">PhysProof</a>\n'
    + '    <nav class="pp-scale-switcher" aria-label="Observatory scale">'
    + '<a href="/">Architecture</a><a href="/atlas">2D Atlas</a><a href="/argon">3D Cosmos</a><a href="/results">Results</a><a href="/labs" class="is-active" aria-current="page">Labs</a></nav>\n'
    + '    <button id="labs-theme-toggle" class="labs-all-btn" type="button" aria-label="Toggle light or dark theme">Theme &#9681;</button>\n'
    + '  </div>\n'
    + '  <main id="labs-main" tabindex="-1">\n'
    + '    <header class="labs-hero">\n'
    + '      <p class="labs-eyebrow">PhysProof Interactive Observatory · Creative-Intelligence Suite</p>\n'
    + '      <h1>Where Assumptions Become Load-Bearing</h1>\n'
    + '      <p class="labs-deck">Flip the exact hypotheses whose omission collapsed candidate axioms in Lean 4, twist local self-honesty labels around the 11-module Čech H¹ hollow-triangle nerve, and simulate exposition friction D<sub>KL</sub>(d ‖ a) alongside Tao’s series-parallel proof pipeline.</p>\n'
    + '      <div class="labs-bar">\n'
    + '        <div class="labs-tablist" role="tablist" aria-label="Interactive mathematical instruments">\n'
    + '          <button class="labs-tab" role="tab" id="tab-counterfactuals" aria-selected="true" aria-controls="counterfactuals" tabindex="0" type="button"><span class="labs-tab-num">01</span>Counterfactuals &amp; Mutations</button>\n'
    + '          <button class="labs-tab" role="tab" id="tab-nerve-cohomology" aria-selected="false" aria-controls="nerve-cohomology" tabindex="-1" type="button"><span class="labs-tab-num">02</span>Čech H¹ Hollow-Triangle Nerve</button>\n'
    + '          <button class="labs-tab" role="tab" id="tab-proof-economy" aria-selected="false" aria-controls="proof-economy" tabindex="-1" type="button"><span class="labs-tab-num">03</span>Exposition Friction &amp; Proof Economy</button>\n'
    + '        </div>\n'
    + '        <button id="btn-show-all-labs" class="labs-all-btn" type="button" aria-pressed="false">Compare All 3 Stacked</button>\n'
    + '      </div>\n'
    + '    </header>\n'

    // ---- TAB 1: COUNTERFACTUALS ----
    + '    <section id="counterfactuals" class="labs-panel" role="tabpanel" aria-labelledby="tab-counterfactuals">\n'
    + '      <div class="labs-panel-head">\n'
    + '        <div><p class="labs-eyebrow">Instrument 01 · Statement-Mutation Laboratory</p>\n'
    + '        <h2 id="cf-title">Osterwalder–Schrader Cluster Shift: Uniform (m+n)-Shift vs Relative Schwartz Shift</h2>\n'
    + '        <p class="labs-panel-sub">Every hypothesis below was tested against adversarial countermodels in Lean 4. Toggle between the refuted formulation and the load-bearing repair to inspect the mathematical collapse and downstream theorem light-cone.</p></div>\n'
    + '        <span class="labs-kernel-badge">5 Kernel-Proved Refutations</span>\n'
    + '      </div>\n'
    + '      <div class="cf-case-strip" id="cf-case-strip" role="group" aria-label="Select kernel refutation case">\n'
    + '        <button type="button" class="cf-case-btn is-active" data-cf-idx="0" aria-pressed="true"><span class="cf-idx">01 · OS AXIOMS</span><strong>OS Cluster Shift</strong></button>\n'
    + '        <button type="button" class="cf-case-btn" data-cf-idx="1" aria-pressed="false"><span class="cf-idx">02 · GAUGE BUNDLE</span><strong>Horizontal Lift ODE</strong></button>\n'
    + '        <button type="button" class="cf-case-btn" data-cf-idx="2" aria-pressed="false"><span class="cf-idx">03 · YANG–MILLS</span><strong>Action Coercivity</strong></button>\n'
    + '        <button type="button" class="cf-case-btn" data-cf-idx="3" aria-pressed="false"><span class="cf-idx">04 · AWARENESS</span><strong>Thermostat vs Rich</strong></button>\n'
    + '        <button type="button" class="cf-case-btn" data-cf-idx="4" aria-pressed="false"><span class="cf-idx">05 · SEGAL FIELD</span><strong>dite-Zero vs Schwartz</strong></button>\n'
    + '      </div>\n'
    + '      <div class="cf-switch-bar">\n'
    + '        <div class="cf-mode-pills" role="group" aria-label="Hypothesis state">\n'
    + '          <button type="button" id="cf-btn-broken" class="cf-mode-btn is-broken" aria-pressed="true">1 · Uniform (m+n)-Shift on Bare Functions</button>\n'
    + '          <button type="button" id="cf-btn-repaired" class="cf-mode-btn is-repaired" aria-pressed="false">2 · Relative n-Shift on SchwartzSpace4</button>\n'
    + '        </div>\n'
    + '        <span id="cf-verdict" class="cf-verdict-pill bad" role="status">COLLAPSE · schwinger_eq_zero_of_pos</span>\n'
    + '      </div>\n'
    + '      <div class="cf-stage-grid">\n'
    + '        <div class="cf-svg-card">\n'
    + '          <svg id="cf-svg" role="img" aria-label="Interactive diagram of hypothesis collapse versus repaired mathematical behavior"></svg>\n'
    + '          <p id="cf-explain" class="cf-explain"></p>\n'
    + '        </div>\n'
    + '        <div class="cf-code-card">\n'
    + '          <div class="cf-code-pair">\n'
    + '            <div id="cf-box-broken" class="cf-code-box active-bad">\n'
    + '              <div class="cf-code-label"><span style="color:var(--labs-bad)">Refuted / Collapsing Premise</span><code id="cf-broken-file"></code></div>\n'
    + '              <pre><code id="cf-broken-code"></code></pre>\n'
    + '            </div>\n'
    + '            <div id="cf-box-repaired" class="cf-code-box">\n'
    + '              <div class="cf-code-label"><span style="color:var(--labs-ok)">Repaired Load-Bearing Signature</span><code id="cf-repaired-file"></code></div>\n'
    + '              <pre><code id="cf-repaired-code"></code></pre>\n'
    + '            </div>\n'
    + '          </div>\n'
    + '        </div>\n'
    + '      </div>\n'
    + '      <div class="cf-blast">\n'
    + '        <div class="cf-blast-title">Downstream Theorem Blast-Radius Light-Cone · Click any node to open in 2D Atlas</div>\n'
    + '        <div id="cf-cone-chain" class="cf-cone-chain"></div>\n'
    + '      </div>\n'
    + '    </section>\n'

    // ---- TAB 2: NERVE COHOMOLOGY ----
    + '    <section id="nerve-cohomology" class="labs-panel" role="tabpanel" aria-labelledby="tab-nerve-cohomology" hidden>\n'
    + '      <div class="labs-panel-head">\n'
    + '        <div><p class="labs-eyebrow">Instrument 02 · SheafOfSorries &amp; LiveImportHollow</p>\n'
    + '        <h2>Live Čech Ȟ¹ Hollow-Triangle Nerve Observatory</h2>\n'
    + '        <p class="labs-panel-sub">Three live PhysProof root down-sets overlap pairwise at the repository’s three self-honesty organs (<code>Linter</code>, <code>AssertPureKernel</code>, <code>Brainfuck</code>) with empty triple intersection. Cycle local S<sub>3</sub> relabelings to try untwisting the <code>genuine ↔ specified</code> swap 1-cocycle.</p></div>\n'
    + '        <span class="labs-kernel-badge">11 Modules · 13 Live Import Edges</span>\n'
    + '      </div>\n'
    + '      <div class="nerve-layout">\n'
    + '        <div class="nerve-canvas-card">\n'
    + '          <svg id="nerve-svg" role="img" aria-label="11-module live import hollow triangle nerve diagram"></svg>\n'
    + '        </div>\n'
    + '        <div class="nerve-controls">\n'
    + '          <div class="nerve-root-card"><div class="nerve-root-head"><strong>U_A · Analysis.Measure.Cylindrical</strong><span>Root A</span></div><label class="sr-only" for="sel-sA">Local relabeling s_A</label><select id="sel-sA" class="nerve-perm-select">' + s3Options + '</select></div>\n'
    + '          <div class="nerve-root-card"><div class="nerve-root-head"><strong>U_B · ConstructorTheory.InformationMedium</strong><span>Root B</span></div><label class="sr-only" for="sel-sB">Local relabeling s_B</label><select id="sel-sB" class="nerve-perm-select">' + s3Options + '</select></div>\n'
    + '          <div class="nerve-root-card"><div class="nerve-root-head"><strong>U_C · Wheeler.Discreteness</strong><span>Root C</span></div><label class="sr-only" for="sel-sC">Local relabeling s_C</label><select id="sel-sC" class="nerve-perm-select">' + s3Options + '</select></div>\n'
    + '          <div class="nerve-status-box">\n'
    + '            <div id="nerve-live-summary" role="status"></div>\n'
    + '            <ul class="nerve-organ-list">\n'
    + '              <li class="nerve-organ-item"><span>U_A ∩ U_B · <code>Util.Linter</code></span><span id="organ-ab-status"></span></li>\n'
    + '              <li class="nerve-organ-item"><span>U_B ∩ U_C · <code>Phase0.Brainfuck</code></span><span id="organ-bc-status"></span></li>\n'
    + '              <li class="nerve-organ-item"><span>U_A ∩ U_C · <code>Util.AssertPureKernel</code></span><span id="organ-ac-status"></span></li>\n'
    + '            </ul>\n'
    + '          </div>\n'
    + '          <label class="nerve-detour-toggle" for="nerve-detour-chk"><input id="nerve-detour-chk" type="checkbox"><span>Global 387-Module Nerve Detour (β₁(𝔽₂) = 0 across 3,018 hollow triangles)</span></label>\n'
    + '          <div><button id="btn-verify-216" class="labs-all-btn" type="button">Exhaustively Check All 6³ = 216 S₃ Cochains</button><p id="verify-216-out" style="margin:6px 0 0;font:12px var(--font-mono);color:var(--labs-teal)" role="status"></p></div>\n'
    + '        </div>\n'
    + '      </div>\n'
    + '    </section>\n'

    // ---- TAB 3: PROOF ECONOMY ----
    + '    <section id="proof-economy" class="labs-panel" role="tabpanel" aria-labelledby="tab-proof-economy" hidden>\n'
    + '      <div class="labs-panel-head">\n'
    + '        <div><p class="labs-eyebrow">Instrument 03 · ExpositionChannel · Pipeline · Goodhart · RedBlueTeam</p>\n'
    + '        <h2>D<sub>KL</sub>(d ‖ a) Exposition-Friction &amp; Tao Proof-Economy Simulator</h2>\n'
    + '        <p class="labs-panel-sub">Formalizes the companion paper <em>Proof Indigestion</em>: measure Kullback–Leibler friction when prose polish diverges from true proof difficulty, and simulate min-cut bottlenecks and Blue-Team kernel filtering when generation λ outpaces human digestion.</p></div>\n'
    + '        <span class="labs-kernel-badge">ExpositionChannel.lean · Pipeline.lean</span>\n'
    + '      </div>\n'
    + '      <div class="econ-grid">\n'
    + '        <div class="econ-card">\n'
    + '          <h3>Exposition Friction Meter · D<sub>KL</sub>(d ‖ a)</h3>\n'
    + '          <p style="margin:0;font-size:13.5px;color:var(--labs-ink-soft)">Compare 6-step proof difficulty <strong>d<sub>i</sub></strong> (teal) against prose emphasis <strong>a<sub>i</sub></strong> (amber).</p>\n'
    + '          <div class="econ-presets">\n'
    + '            <button type="button" class="econ-preset-btn is-active" data-preset="faithful">Human Faithful (a = d ⇒ D_KL = 0)</button>\n'
    + '            <button type="button" class="econ-preset-btn" data-preset="slick">AI Too-Slick Flat (a_i = 1/6 ⇒ ln 6)</button>\n'
    + '            <button type="button" class="econ-preset-btn" data-preset="inverted">Referee Inverted Gloss (H(d,a) ≫ ln 6)</button>\n'
    + '          </div>\n'
    + '          <div class="econ-metrics-strip">\n'
    + '            <div class="econ-metric"><span class="k">Intrinsic H(d)</span><span class="v" id="ro-hd">1.4480 nats</span></div>\n'
    + '            <div class="econ-metric"><span class="k">Cross-Entropy H(d,a)</span><span class="v" id="ro-hda">1.4480 nats</span></div>\n'
    + '            <div class="econ-metric"><span class="k">Friction D_KL(d‖a)</span><span class="v" id="ro-dkl">0.0000 nats</span></div>\n'
    + '          </div>\n'
    + '          <svg id="dkl-svg" role="img" aria-label="6-step difficulty d_i versus prose emphasis a_i bar chart"></svg>\n'
    + '          <div class="econ-step-grid">\n'
    + '            <strong>Step</strong><strong>Difficulty d_i</strong><strong>Prose Emphasis a_i</strong>\n'
    + stepSliders
    + '          </div>\n'
    + '        </div>\n'
    + '        <div class="econ-card">\n'
    + '          <h3>Series-Parallel Flow &amp; Red/Blue Triage</h3>\n'
    + '          <p style="margin:0 0 10px;font-size:13.5px;color:var(--labs-ink-soft)"><code>taoNet</code> capacity min(min(λ, μ<sub>ver</sub>), min(μ<sub>exp</sub>, μ<sub>can</sub>) + μ<sub>dig</sub>) &amp; kernel triage.</p>\n'
    + '          <div class="econ-metrics-strip">\n'
    + '            <div class="econ-metric"><span class="k">taoNet Min-Cut</span><span class="v" id="ro-taocap">18.0/s</span></div>\n'
    + '            <div class="econ-metric"><span class="k">Amdahl Ceiling</span><span class="v" id="ro-amdahl">18.0/s</span></div>\n'
    + '            <div class="econ-metric"><span class="k">Triage vs Filtered</span><span class="v" id="ro-triage">6.0 vs 12.0</span></div>\n'
    + '          </div>\n'
    + '          <svg id="pipe-svg" role="img" aria-label="Queue backlog q_k and Red/Blue triage yield comparison"></svg>\n'
    + '          <div class="econ-sliders">\n'
    + '            <div class="econ-slider-row"><label for="sl-lam">Gen rate λ</label><input id="sl-lam" type="range" min="1" max="50" value="28"><output id="out-lam">28</output></div>\n'
    + '            <div class="econ-slider-row"><label for="sl-ver">Verify μ_ver</label><input id="sl-ver" type="range" min="1" max="50" value="32"><output id="out-ver">32</output></div>\n'
    + '            <div class="econ-slider-row"><label for="sl-exp">Exposition μ_exp</label><input id="sl-exp" type="range" min="1" max="40" value="12"><output id="out-exp">12</output></div>\n'
    + '            <div class="econ-slider-row"><label for="sl-can">Canonical μ_can</label><input id="sl-can" type="range" min="1" max="40" value="14"><output id="out-can">14</output></div>\n'
    + '            <div class="econ-slider-row"><label for="sl-dig">Digestion μ_dig</label><input id="sl-dig" type="range" min="0" max="30" value="6"><output id="out-dig">6</output></div>\n'
    + '            <div class="econ-slider-row"><label for="sl-K">Red-Team cap K</label><input id="sl-K" type="range" min="2" max="40" value="14"><output id="out-K">14</output></div>\n'
    + '            <div class="econ-slider-row"><label for="sl-t">True proofs t</label><input id="sl-t" type="range" min="1" max="30" value="12"><output id="out-t">12</output></div>\n'
    + '            <div class="econ-slider-row"><label for="sl-f">Goodhart noise f</label><input id="sl-f" type="range" min="0" max="60" value="18"><output id="out-f">18</output></div>\n'
    + '          </div>\n'
    + '        </div>\n'
    + '      </div>\n'
    + '    </section>\n'
    + '  </main>\n'
    + '  <footer class="labs-foot">\n'
    + '    <span>Every equation on this page mirrors a kernel-checked Lean 4 module in <code>PhysProof/</code>; interactive sliders evaluate closed-form expressions client-side.</span>\n'
    + '    <span><a href="/axiom-simulator">Axiom Impact Simulator →</a> · <a href="/proof-indigestion">Read Proof Indigestion →</a> · <a href="/atlas">2D Proof Atlas →</a> · <a href="/argon">3D Cosmos →</a></span>\n'
    + '  </footer>\n'
    + '</div>\n'
    + '<script>' + LABS_JS + '</script>\n'
    + '</body>\n</html>\n';
}
