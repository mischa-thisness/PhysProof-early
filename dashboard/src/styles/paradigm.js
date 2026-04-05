// Paradigm view styles — confidence gradient, shimmer skeleton, two-column layout
export const PARADIGM_CSS = `
/* ===================================================   A. Shimmer keyframe animation (D-07, D-08)
   ========================================================== */
@keyframes paradigm-shimmer {
  0%   { background-position: 200% 0; }
  100% { background-position: -200% 0; }
}

/* ===================================================   B. Skeleton bar classes (D-07)
   ========================================================== */
.paradigm-skeleton-bar {
  background: linear-gradient(
    90deg,
    light-dark(#dfe2e6, #1c1c1c) 25%,
    light-dark(#eef0f2, #282828) 50%,
    light-dark(#dfe2e6, #1c1c1c) 75%
  );
  background-size: 200% 100%;
  animation: paradigm-shimmer 1.5s ease-in-out infinite;
  border-radius: 4px;
}
.paradigm-skeleton-title {
  height: 28px;
  width: 60%;
  margin-bottom: 12px;
}
.paradigm-skeleton-text {
  height: 14px;
  width: 100%;
  margin-bottom: 8px;
}
.paradigm-skeleton-text-short {
  height: 14px;
  width: 75%;
  margin-bottom: 8px;
}
.paradigm-skeleton-card {
  height: 120px;
  width: 100%;
  margin-bottom: 16px;
  border-radius: 10px;
}
.paradigm-skeleton-badge {
  height: 24px;
  width: 80px;
  display: inline-block;
  margin-right: 8px;
  border-radius: 12px;
}

/* ===================================================   C. Skeleton-to-content fade transition (D-09)
   ========================================================== */
.paradigm-section {
  position: relative;
}
.paradigm-section-skeleton {
  transition: opacity 0.3s ease;
}
.paradigm-section-skeleton.hidden {
  opacity: 0;
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  pointer-events: none;
}
.paradigm-section-content {
  opacity: 0;
  transition: opacity 0.4s ease 0.15s;
}
.paradigm-section-content.visible {
  opacity: 1;
}

/* ===================================================   D. Two-column grid layout (D-01)
   ========================================================== */
.paradigm-view {
  display: grid;
  grid-template-columns: 2fr 3fr;
  gap: 32px;
  padding: 32px 24px 80px;
  max-width: 1400px;
  margin: 0 auto;
  min-height: 100%;
}
.paradigm-narrative {
  position: sticky;
  top: 0;
  align-self: start;
  max-height: calc(100vh - 60px);
  overflow-y: auto;
  padding-right: 16px;
}
.paradigm-data-panels {
  display: flex;
  flex-direction: column;
  gap: 24px;
}

/* ===================================================   E. Section containers (D-03)
   ========================================================== */
.paradigm-section {
  background: var(--bg1);
  border: 1px solid var(--border);
  border-radius: 10px;
  padding: 20px;
  position: relative;
}
.paradigm-section-header {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 12px;
}
.paradigm-section-collapsible > .paradigm-section-header {
  cursor: pointer;
  user-select: none;
}
.paradigm-section-collapsible > .paradigm-section-header:hover {
  opacity: 0.85;
}
.paradigm-section-title {
  font-size: 16px;
  font-weight: 700;
  color: var(--heading-color);
  flex: 1;
}
.paradigm-section-summary {
  font-size: 12px;
  color: var(--text3);
  margin-left: auto;
}
.paradigm-section-chevron {
  font-size: 10px;
  color: var(--text3);
  transition: transform 200ms ease;
  flex-shrink: 0;
  width: 16px;
  text-align: center;
}
.paradigm-section-indicator {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  flex-shrink: 0;
}
/* Progressive disclosure (D-10): collapsed sections hide content */
.paradigm-section-collapsible > .paradigm-section-content {
  max-height: 5000px;
  overflow: hidden;
  transition: max-height 300ms ease, opacity 200ms ease;
}
.paradigm-section-collapsed > .paradigm-section-content {
  max-height: 0;
  opacity: 0;
  pointer-events: none;
}
.paradigm-section-collapsed > .paradigm-section-header {
  margin-bottom: 0;
}

/* ===================================================   F. Hero/narrative styling
   ========================================================== */
.paradigm-hero-title {
  font-size: 28px;
  font-weight: 800;
  color: var(--heading-color);
  line-height: 1.2;
  margin: 0 0 16px;
}
.paradigm-hero-subtitle {
  font-size: 15px;
  color: var(--text2);
  line-height: 1.6;
  margin: 0 0 24px;
}
.paradigm-narrative-section {
  margin-bottom: 24px;
}
.paradigm-freshness-badge {
  font-size: 11px;
  padding: 2px 8px;
  border-radius: 10px;
  white-space: nowrap;
  margin-left: auto;
  cursor: default;
}
.paradigm-freshness-badge.fresh {
  background: rgba(76, 175, 80, 0.15);
  color: #4caf50;
}
.paradigm-freshness-badge.stale {
  background: rgba(255, 152, 0, 0.15);
  color: #ff9800;
}
.paradigm-freshness-badge.old {
  background: rgba(244, 67, 54, 0.15);
  color: #f44336;
}
.paradigm-narrative-heading {
  font-size: 18px;
  font-weight: 700;
  color: var(--heading-color);
  margin: 0 0 10px;
  line-height: 1.3;
}
.paradigm-narrative-body {
  font-size: 14px;
  color: var(--text2);
  line-height: 1.65;
}
.paradigm-narrative-body p {
  margin: 0 0 12px;
}
.paradigm-narrative-body p:last-child {
  margin-bottom: 0;
}
.paradigm-narrative-lead {
  font-size: 20px;
  font-weight: 700;
  color: var(--heading-color);
  line-height: 1.3;
  margin: 0 0 14px;
}
.paradigm-narrative-stats {
  font-size: 14px;
  color: var(--text1);
  padding: 10px 14px;
  background: var(--bg2);
  border-radius: 6px;
  border-left: 3px solid var(--trust-proved);
  line-height: 1.6;
}
.paradigm-narrative-stats code {
  font-family: monospace;
  font-size: 12px;
  padding: 1px 5px;
  background: var(--bg3);
  border-radius: 3px;
  color: var(--trust-sorry);
}
.paradigm-narrative-body code {
  font-family: monospace;
  font-size: 12px;
  padding: 1px 5px;
  background: var(--bg3);
  border-radius: 3px;
  color: var(--trust-sorry);
}

/* ===================================================   G. Trust color utility classes (TRUST-04)
   ========================================================== */
/* Text */
.trust-kernel    { color: var(--trust-kernel); }
.trust-mathlib   { color: var(--trust-mathlib); }
.trust-proved    { color: var(--trust-proved); }
.trust-sorry     { color: var(--trust-sorry); }
.trust-unplanned { color: var(--trust-unplanned); }
.trust-poisoned  { color: var(--trust-poisoned); }

/* Background (subtle tint) */
.trust-kernel-bg    { background: color-mix(in srgb, var(--trust-kernel) 8%, transparent); }
.trust-mathlib-bg   { background: color-mix(in srgb, var(--trust-mathlib) 8%, transparent); }
.trust-proved-bg    { background: color-mix(in srgb, var(--trust-proved) 8%, transparent); }
.trust-sorry-bg     { background: color-mix(in srgb, var(--trust-sorry) 8%, transparent); }
.trust-unplanned-bg { background: color-mix(in srgb, var(--trust-unplanned) 8%, transparent); }
.trust-poisoned-bg  { background: color-mix(in srgb, var(--trust-poisoned) 8%, transparent); }

/* Border */
.trust-kernel-border    { border-color: var(--trust-kernel); }
.trust-mathlib-border   { border-color: var(--trust-mathlib); }
.trust-proved-border    { border-color: var(--trust-proved); }
.trust-sorry-border     { border-color: var(--trust-sorry); }
.trust-unplanned-border { border-color: var(--trust-unplanned); }
.trust-poisoned-border  { border-color: var(--trust-poisoned); }

/* Indicator dot (for 8px section indicators) */
.trust-kernel-indicator    { background: var(--trust-kernel); }
.trust-mathlib-indicator   { background: var(--trust-mathlib); }
.trust-proved-indicator    { background: var(--trust-proved); }
.trust-sorry-indicator     { background: var(--trust-sorry); }
.trust-unplanned-indicator { background: var(--trust-unplanned); }
.trust-poisoned-indicator  { background: var(--trust-poisoned); }

/* ===================================================   G2. Tradition cards (Phase 6, Plan 02, D-05)
   ========================================================== */
.tradition-cards {
  display: flex;
  flex-direction: column;
  gap: 10px;
  margin-bottom: 24px;
}
.tradition-card {
  background: var(--bg2);
  border: 1px solid var(--border);
  border-left: 3px solid var(--text3);
  border-radius: 8px;
  padding: 12px 14px;
  transition: background 0.15s ease;
}
.tradition-card:hover {
  background: var(--bg3);
}
.tradition-card-top {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 6px;
}
.tradition-card-icon {
  font-size: 20px;
  flex-shrink: 0;
  width: 28px;
  text-align: center;
}
.tradition-card-identity {
  display: flex;
  flex-direction: column;
}
.tradition-card-name {
  font-weight: 700;
  font-size: 15px;
  color: var(--heading-color);
  line-height: 1.2;
}
.tradition-card-year {
  font-size: 13px;
  color: var(--text3);
  line-height: 1.3;
}
.tradition-card-desc {
  font-size: 14px;
  color: var(--text2);
  line-height: 1.5;
  margin-bottom: 8px;
}
.tradition-card-footer {
  display: flex;
  justify-content: space-between;
  align-items: center;
}
.tradition-card-stat {
  font-size: 13px;
  font-weight: 600;
  color: var(--trust-proved);
}
.tradition-card-link {
  font-size: 12px;
  color: var(--accent);
  cursor: pointer;
  text-decoration: none;
}
.tradition-card-link:hover {
  text-decoration: underline;
}

/* ===================================================   H. Mobile collapse (D-01, INFRA-05)
   ========================================================== */
@media (max-width: 768px) {
  .paradigm-view {
    grid-template-columns: 1fr;
    padding: 20px 16px 80px;
    gap: 20px;
    overflow-x: hidden;
  }
  .paradigm-narrative {
    position: static;
    max-height: none;
    overflow-y: visible;
    padding-right: 0;
    border-bottom: 1px solid var(--border);
    padding-bottom: 20px;
    margin-bottom: 4px;
  }
  .paradigm-hero-title {
    font-size: 22px;
  }
  /* Mobile tap targets — 44px minimum (INFRA-07) */
  .paradigm-section-header {
    min-height: 44px;
  }
  .val-card-header {
    min-height: 44px;
  }
  .health-card-header {
    min-height: 44px;
  }
  .trust-pyramid-level {
    min-height: 44px;
  }
  .tradition-card-link {
    min-height: 44px;
    display: inline-flex;
    align-items: center;
  }
}

/* ===================================================   I. Validation hero (Phase 5, EMP-06)
   ========================================================== */
.val-hero {
  text-align: center;
  margin-bottom: 24px;
}
.val-hero-number {
  display: block;
  font-size: 40px;
  font-weight: 700;
  color: var(--trust-proved);
  line-height: 1.1;
}
.val-hero-label {
  display: block;
  font-size: 16px;
  color: var(--text2);
  margin-top: 4px;
}
.val-hero-breakdown {
  font-size: 13px;
  color: var(--text3);
  margin-top: 8px;
}

/* ===================================================   J. Validation card grid (Phase 5, D-01)
   ========================================================== */
.val-card-grid {
  display: flex;
  flex-direction: column;
  gap: 10px;
  margin-top: 16px;
}

/* ===================================================   K. Validation file card (Phase 5, D-01, D-03)
   ========================================================== */
.val-file-card {
  background: var(--bg2);
  border-radius: 10px;
  overflow: hidden;
  border: 1px solid var(--border);
}
.val-card-header {
  padding: 14px 18px;
  cursor: pointer;
  display: flex;
  align-items: center;
  gap: 10px;
  transition: background 0.15s;
  font-size: 14px;
  user-select: none;
}
.val-card-header:hover {
  background: var(--bg3);
}
.val-card-header:active {
  background: var(--bg);
}
.val-card-header .val-chevron {
  transition: transform 0.2s;
  color: var(--text3);
  font-size: 10px;
  flex-shrink: 0;
  margin-left: auto;
}
.val-card-header.expanded .val-chevron {
  transform: rotate(180deg);
}
.val-card-body {
  max-height: 0;
  overflow: hidden;
  transition: max-height 0.3s ease;
}
.val-card-body.expanded {
  max-height: 4000px;
  padding: 0 16px 16px;
}

/* ===================================================   L. Validation badges (Phase 5, D-03, D-06)
   ========================================================== */
.val-pass-icon {
  color: var(--trust-proved);
  flex-shrink: 0;
}
.val-fail-icon {
  color: var(--trust-sorry);
  flex-shrink: 0;
}
.val-sorry-free {
  background: var(--trust-proved);
  color: white;
  font-size: 11px;
  padding: 2px 6px;
  border-radius: 4px;
  font-weight: 600;
  flex-shrink: 0;
}
.val-count-badge {
  font-size: 13px;
  color: var(--text2);
  flex-shrink: 0;
}
.val-chevron {
  margin-left: auto;
  transition: transform 0.2s;
  font-size: 10px;
  color: var(--text3);
  flex-shrink: 0;
}

/* ===================================================   M. Experiment row (Phase 5, EMP-02)
   ========================================================== */
.val-experiment {
  padding: 12px 0;
  border-top: 1px solid var(--border);
}
.val-experiment-header {
  display: flex;
  align-items: center;
  gap: 8px;
}
.val-experiment-name {
  font-weight: 500;
  font-size: 14px;
  color: var(--text);
}
.val-experiment-meta {
  font-size: 13px;
  color: var(--text2);
  margin-top: 4px;
}
.val-experiment-links {
  display: flex;
  gap: 12px;
  margin-top: 6px;
  font-size: 12px;
}
.val-experiment-links a {
  color: var(--accent);
  text-decoration: none;
}
.val-experiment-links a:hover {
  text-decoration: underline;
}

/* ===================================================   N. Confidence interval bar (Phase 5, D-04)
   ========================================================== */
.val-ci-bar {
  position: relative;
  height: 20px;
  border-radius: 4px;
  overflow: hidden;
  margin: 8px 0;
  background: var(--bg3);
}
.val-ci-range {
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  border-radius: 4px;
}
.val-ci-uncertainty {
  position: absolute;
  top: 2px;
  bottom: 2px;
  border-radius: 3px;
}
.val-ci-marker {
  position: absolute;
  top: 0;
  bottom: 0;
  width: 2px;
  transform: translateX(-1px);
}
.val-ci-arrow {
  position: absolute;
  top: 50%;
  transform: translateY(-50%);
  font-size: 10px;
  color: var(--text3);
}
.val-ci-labels {
  display: flex;
  justify-content: space-between;
  font-size: 11px;
  color: var(--text3);
  margin-top: 2px;
}

/* ===================================================   O. Validation mobile overrides (Phase 5)
   ========================================================== */
@media (max-width: 700px) {
  .val-card-grid {
    gap: 8px;
  }
  .val-hero-number {
    font-size: 32px;
  }
}

/* ===================================================   P. Trust Pyramid (04-01 -- restored from ada8fc1c)
   ========================================================== */
.trust-pyramid {
  max-width: 600px;
  margin: 0 auto;
  padding: 8px 0;
}
.trust-pyramid-level {
  cursor: pointer;
  padding: 14px 0;
  position: relative;
  transition: background 200ms ease;
}
.trust-pyramid-level:hover {
  filter: brightness(1.08);
}
.trust-pyramid-level.active {
  filter: brightness(1.15);
  border-left: 3px solid currentColor;
}
.trust-pyramid-level-inner {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 0 24px;
}
.trust-pyramid-name {
  font-size: 13px;
  font-weight: 600;
  color: var(--heading-color);
}
.trust-pyramid-count {
  font-size: 13px;
  font-weight: 700;
  color: var(--text1);
  min-width: 40px;
  text-align: right;
}
.trust-pyramid-right {
  display: flex;
  align-items: center;
  gap: 8px;
}

/* Q. Mini health bar */
.trust-mini-bar {
  width: 80px;
  height: 6px;
  border-radius: 3px;
  flex-shrink: 0;
}

/* R. Slide panel */
.trust-slide-scrim {
  display: none;
  position: fixed;
  top: 0; left: 0; right: 0; bottom: 0;
  background: rgba(0,0,0,0.15);
  z-index: 200;
}
.trust-slide-scrim.visible { display: block; }
.trust-slide-panel {
  position: fixed;
  top: 0; right: 0; bottom: 0;
  width: 55%;
  background: var(--bg1);
  border-left: 1px solid var(--border);
  z-index: 210;
  transform: translateX(100%);
  transition: transform 300ms ease;
  overflow-y: auto;
  box-shadow: -4px 0 20px rgba(0,0,0,0.2);
}
.trust-slide-panel.open { transform: translateX(0); }
.trust-slide-panel-header {
  padding: 20px;
  border-bottom: 1px solid var(--border);
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  position: sticky; top: 0;
  background: var(--bg1);
  z-index: 1;
}
.trust-slide-panel-header-info { flex: 1; }
.trust-slide-panel-close {
  cursor: pointer; font-size: 20px; color: var(--text2);
  background: none; border: none;
  padding: 4px 8px; min-width: 44px; min-height: 44px; line-height: 1;
}
.trust-slide-panel-close:hover { color: var(--text1); }
.trust-slide-panel-body { padding: 16px 20px; }

/* S. Full-width bar */
.trust-full-bar {
  width: 100%; height: 10px; border-radius: 5px; margin: 12px 0 0;
}

/* T. Phase group accordion */
.trust-phase-group {
  margin-bottom: 8px;
  border: 1px solid var(--border);
  border-radius: 6px;
  overflow: hidden;
}
.trust-phase-group-header {
  padding: 10px 12px; cursor: pointer;
  display: flex; justify-content: space-between; align-items: center;
  background: color-mix(in srgb, var(--bg1) 95%, var(--text1) 5%);
  font-size: 13px; font-weight: 600; color: var(--heading-color);
  user-select: none;
}
.trust-phase-group-header:hover {
  background: color-mix(in srgb, var(--bg1) 90%, var(--text1) 10%);
}
.trust-phase-group-header .chevron {
  transition: transform 200ms ease; font-size: 12px; color: var(--text2);
}
.trust-phase-group-header.expanded .chevron { transform: rotate(90deg); }
.trust-phase-group-body {
  max-height: 0; overflow: hidden; transition: max-height 300ms ease;
}
.trust-phase-group-body.expanded { max-height: 5000px; }

/* U. Declaration entries */
.trust-decl-entry {
  padding: 8px 12px;
  border-bottom: 1px solid color-mix(in srgb, var(--border) 50%, transparent);
  cursor: pointer;
}
.trust-decl-entry:last-child { border-bottom: none; }
.trust-decl-summary { display: flex; align-items: center; gap: 8px; }
.trust-decl-name {
  font-family: monospace; font-size: 12px; color: var(--text1);
  flex: 1; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;
}
.trust-decl-badge {
  font-size: 10px; padding: 2px 6px; border-radius: 3px;
  font-weight: 600; text-transform: uppercase; flex-shrink: 0;
}
.trust-decl-badge.done {
  background: color-mix(in srgb, var(--trust-proved) 15%, transparent); color: var(--trust-proved);
}
.trust-decl-badge.open {
  background: color-mix(in srgb, var(--trust-sorry) 15%, transparent); color: var(--trust-sorry);
}
.trust-decl-badge.stuck {
  background: color-mix(in srgb, var(--trust-poisoned) 15%, transparent); color: var(--trust-poisoned);
}
.trust-decl-badge.kernel {
  background: color-mix(in srgb, var(--trust-kernel) 15%, transparent); color: var(--trust-kernel);
}
.trust-decl-desc { font-size: 11px; color: var(--text2); margin-top: 2px; }
.trust-decl-detail {
  display: none; margin-top: 8px; padding: 8px;
  background: color-mix(in srgb, var(--bg1) 90%, var(--text1) 10%);
  border-radius: 4px; font-size: 11px; color: var(--text2); line-height: 1.5;
}
.trust-decl-detail.expanded { display: block; }

/* V. Trust pyramid mobile overrides */
@media (max-width: 768px) {
  .trust-slide-panel { width: 100%; }
  .trust-pyramid-level-inner { padding: 0 16px; }
}
@media (max-width: 599px) {
  .trust-slide-panel { bottom: 52px; }
  .trust-slide-scrim.visible { bottom: 52px; }
   P. Lean syntax highlighting (Phase 6, Plan 03, D-08)
   ========================================================== */
.lean-code {
  font-family: 'JetBrains Mono', 'SF Mono', 'Fira Code', monospace;
  font-size: 12px;
  line-height: 1.6;
  background: var(--bg2);
  border: 1px solid var(--border);
  border-radius: 6px;
  padding: 12px 16px;
  overflow-x: auto;
  white-space: pre;
  margin: 8px 0;
  color: var(--text);
}
.lean-code code {
  font-family: inherit;
  font-size: inherit;
}
.lean-kw      { color: light-dark(#7b3294, #b48ead); }
.lean-type    { color: light-dark(#1a6e6e, #2aa198); }
.lean-name    { color: var(--heading-color); font-weight: 600; }
.lean-comment { color: var(--text3); font-style: italic; }
.lean-string  { color: light-dark(#4a8c3f, #73c055); }
.lean-num     { color: light-dark(#b8860b, #daa520); }
.lean-tactic  { color: light-dark(#7b3294, #b48ead); opacity: 0.85; }
.lean-op      { color: var(--text2); }

/* Annotation callouts */
.lean-annotation {
  font-family: inherit;
  font-size: 13px;
  color: var(--text2);
  border-left: 2px solid var(--trust-mathlib);
  padding: 4px 0 4px 12px;
  margin: 4px 0 16px;
  font-style: normal;
  line-height: 1.5;
}

/* Snippet header (trust badge + source file) */
.lean-snippet-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 4px;
}
.lean-snippet-trust {
  font-size: 11px;
  padding: 2px 8px;
  border-radius: 4px;
  font-weight: 600;
}
.lean-snippet-trust[data-level="0"] { background: color-mix(in srgb, var(--trust-kernel) 15%, transparent); color: var(--trust-kernel); }
.lean-snippet-trust[data-level="1"] { background: color-mix(in srgb, var(--trust-mathlib) 15%, transparent); color: var(--trust-mathlib); }
.lean-snippet-trust[data-level="2"] { background: color-mix(in srgb, var(--trust-sorry) 15%, transparent); color: var(--trust-sorry); }
.lean-snippet-trust[data-level="3"] { background: color-mix(in srgb, var(--trust-proved) 15%, transparent); color: var(--trust-proved); }
.lean-snippet-trust[data-level="5"] { background: color-mix(in srgb, var(--trust-kernel) 15%, transparent); color: var(--trust-kernel); }
.lean-snippet-source {
  font-size: 11px;
  color: var(--text3);
}

/* Snippet wrapper */
.lean-snippet {
  margin-bottom: 20px;
}

/* ===================================================   Q. Lean snippet mobile overrides (Phase 6, Plan 03)
   ========================================================== */
@media (max-width: 768px) {
  .lean-code {
    font-size: 11px;
    padding: 8px 12px;
  }
  .lean-snippet-header {
    flex-direction: column;
    align-items: flex-start;
    gap: 4px;
  }
}

/* ===================================================   R. Health Cards and Sparkline (Phase 7, Plan 01)
   ========================================================== */
.health-cards {
  display: flex;
  flex-direction: column;
  gap: 8px;
  margin-bottom: 20px;
}
.health-card {
  background: var(--bg2);
  border: 1px solid var(--border);
  border-radius: 8px;
  overflow: hidden;
}
.health-card-header {
  padding: 12px 16px;
  cursor: pointer;
  display: flex;
  align-items: center;
  gap: 12px;
  transition: background 0.15s;
}
.health-card-header:hover {
  background: var(--bg3);
}
.health-card-count {
  font-size: 24px;
  font-weight: 700;
  min-width: 48px;
  text-align: right;
  flex-shrink: 0;
}
.health-card-info {
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 2px;
  min-width: 0;
}
.health-card-label {
  font-size: 14px;
  font-weight: 600;
  color: var(--heading-color);
}
.health-card-desc {
  font-size: 12px;
  color: var(--text3);
  line-height: 1.4;
}
.health-card-chevron {
  font-size: 10px;
  color: var(--text3);
  transition: transform 200ms ease;
  flex-shrink: 0;
}
.health-card-header.expanded .health-card-chevron {
  transform: rotate(180deg);
}
.health-card-body {
  max-height: 0;
  overflow: hidden;
  transition: max-height 0.3s ease;
}
.health-card-body.expanded {
  max-height: 4000px;
  padding: 0 16px 16px;
}
.health-sparkline-wrap {
  position: relative;
  margin-top: 12px;
}
.health-tooltip {
  position: absolute;
  background: var(--bg2);
  border: 1px solid var(--border);
  border-radius: 4px;
  padding: 4px 8px;
  font-size: 12px;
  color: var(--text);
  pointer-events: none;
  white-space: nowrap;
  z-index: 10;
  transform: translateX(-50%);
}
.health-expand-row {
  padding: 6px 0;
  border-bottom: 1px solid var(--border);
  font-size: 13px;
  color: var(--text2);
}
.health-expand-row:last-child {
  border-bottom: none;
}
.health-severity-badge {
  display: inline-block;
  padding: 1px 6px;
  border-radius: 3px;
  font-size: 11px;
  font-weight: 600;
  text-transform: uppercase;
}

/* R2. Health card mobile overrides */
@media (max-width: 768px) {
  .health-card-count {
    font-size: 20px;
    min-width: 40px;
  }
  .health-card-label {
    font-size: 13px;
/* ===================================================   R. Empirical coverage map (Phase 8, Plan 01, EMP-03)
   ========================================================== */
.coverage-hero {
  text-align: center;
  margin-bottom: 16px;
}
.coverage-hero-number {
  display: block;
  font-size: 40px;
  font-weight: 700;
  color: var(--trust-proved);
  line-height: 1.1;
}
.coverage-hero-label {
  display: block;
  font-size: 16px;
  color: var(--text2);
  margin-top: 4px;
}
.coverage-hero-breakdown {
  font-size: 13px;
  color: var(--text3);
  margin-top: 8px;
}
.coverage-legend {
  display: flex;
  gap: 16px;
  justify-content: center;
  margin-bottom: 12px;
  font-size: 12px;
  color: var(--text3);
}
.coverage-legend-item {
  display: flex;
  align-items: center;
  gap: 4px;
}
.coverage-legend-dot {
  width: 10px;
  height: 10px;
  border-radius: 50%;
  flex-shrink: 0;
}
.coverage-graph-container {
  min-height: 350px;
  position: relative;
}
.coverage-graph {
  display: block;
}

/* R2. Coverage map mobile overrides (Phase 8, Plan 01) */
@media (max-width: 768px) {
  .coverage-hero-number {
    font-size: 32px;
  }
  .coverage-graph-container {
    min-height: 280px;
  }
}

/* ===================================================   S. Prediction Widget (Phase 9, Plan 01, EMP-05)
   ========================================================== */
.prediction-widget {
  background: var(--bg1);
  border: 2px solid var(--trust-proved);
  border-radius: 10px;
  padding: 24px;
  text-align: center;
  position: relative;
  overflow: hidden;
}
.prediction-widget::before {
  content: '';
  position: absolute;
  top: 0; left: 0; right: 0;
  height: 3px;
  background: linear-gradient(to right, var(--trust-proved), var(--trust-kernel), var(--trust-mathlib));
}
.prediction-heading {
  font-size: 20px;
  font-weight: 700;
  color: var(--heading-color);
  margin-bottom: 8px;
}
.prediction-subtext {
  font-size: 14px;
  color: var(--text2);
  margin-bottom: 20px;
  line-height: 1.5;
}
.prediction-slider-wrap {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
  margin-bottom: 20px;
}
.prediction-slider {
  -webkit-appearance: none;
  appearance: none;
  width: 80%;
  max-width: 400px;
  height: 8px;
  border-radius: 4px;
  background: linear-gradient(to right, var(--trust-sorry), var(--trust-proved));
  outline: none;
  cursor: pointer;
}
.prediction-slider::-webkit-slider-thumb {
  -webkit-appearance: none;
  appearance: none;
  width: 24px;
  height: 24px;
  border-radius: 50%;
  background: var(--trust-proved);
  border: 2px solid var(--bg1);
  box-shadow: 0 2px 6px rgba(0,0,0,0.3);
  cursor: pointer;
  transition: transform 100ms ease;
}
.prediction-slider::-webkit-slider-thumb:hover {
  transform: scale(1.15);
}
.prediction-slider::-moz-range-thumb {
  width: 24px;
  height: 24px;
  border-radius: 50%;
  background: var(--trust-proved);
  border: 2px solid var(--bg1);
  box-shadow: 0 2px 6px rgba(0,0,0,0.3);
  cursor: pointer;
}
.prediction-value {
  font-size: 36px;
  font-weight: 800;
  color: var(--heading-color);
  line-height: 1;
  font-variant-numeric: tabular-nums;
}
.prediction-submit {
  background: var(--trust-proved);
  color: white;
  border: none;
  border-radius: 6px;
  padding: 10px 28px;
  font-size: 15px;
  font-weight: 600;
  cursor: pointer;
  transition: background 150ms ease, transform 100ms ease;
}
.prediction-submit:hover {
  filter: brightness(1.1);
  transform: translateY(-1px);
}
.prediction-submit:active {
  transform: translateY(0);
}

/* Animated counter state */
.prediction-animating {
  border-color: var(--trust-kernel);
}
.prediction-counter {
  font-size: 64px;
  font-weight: 800;
  color: var(--trust-proved);
  line-height: 1;
  font-variant-numeric: tabular-nums;
  margin: 16px 0 8px;
}
.prediction-counter-label {
  font-size: 14px;
  color: var(--text2);
}

/* Revealed result state */
.prediction-revealed {
  border-color: var(--border);
}
.prediction-result {
  display: flex;
  justify-content: center;
  gap: 32px;
  margin: 16px 0;
}
.prediction-result-row {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 4px;
}
.prediction-result-label {
  font-size: 12px;
  color: var(--text3);
  text-transform: uppercase;
  font-weight: 600;
  letter-spacing: 0.5px;
}
.prediction-result-number {
  font-size: 32px;
  font-weight: 700;
  color: var(--heading-color);
  font-variant-numeric: tabular-nums;
}
.prediction-actual {
  color: var(--trust-proved);
}
.prediction-delta-exact {
  color: var(--trust-proved);
}
.prediction-delta-close {
  color: var(--amber);
}
.prediction-delta-off {
  color: var(--text2);
}
.prediction-message {
  font-size: 15px;
  color: var(--text2);
  margin-top: 4px;
  font-style: italic;
}

/* S2. Prediction widget mobile overrides */
@media (max-width: 768px) {
  .prediction-widget {
    padding: 20px 16px;
  }
  .prediction-heading {
    font-size: 18px;
  }
  .prediction-slider {
    width: 90%;
  }
  .prediction-value {
    font-size: 28px;
  }
  .prediction-counter {
    font-size: 48px;
  }
  .prediction-result {
    gap: 20px;
  }
  .prediction-result-number {
    font-size: 24px;
  }
}

/* S3. Reduced motion: skip counter animation */
@media (prefers-reduced-motion: reduce) {
  .prediction-counter {
/* ===================================================   S. Contagion Explorer (Phase 9, Plan 02, HEALTH-03)
   ========================================================== */
.contagion-explorer {
  margin-top: 24px;
  padding-top: 20px;
  border-top: 1px solid var(--border);
}
.contagion-title {
  font-size: 16px;
  font-weight: 700;
  color: var(--heading-color);
  margin: 0 0 4px;
}
.contagion-subtitle {
  font-size: 13px;
  color: var(--text3);
  margin: 0 0 12px;
}
.contagion-graph-container {
  width: 100%;
  min-height: 400px;
  border-radius: 8px;
  background: color-mix(in srgb, var(--bg1) 95%, var(--text1) 5%);
  position: relative;
}
.contagion-graph {
  display: block;
}
.contagion-info-panel {
  margin-top: 12px;
  padding: 12px 16px;
  background: color-mix(in srgb, var(--bg1) 90%, var(--text1) 10%);
  border-radius: 6px;
  min-height: 40px;
}
.contagion-info-hint {
  font-size: 13px;
  color: var(--text3);
  font-style: italic;
}
.contagion-info-active {
  display: flex;
  flex-direction: column;
  gap: 6px;
}
.contagion-info-name {
  font-size: 14px;
  font-family: monospace;
  color: var(--trust-poisoned);
}
.contagion-info-stats {
  display: flex;
  gap: 20px;
  font-size: 13px;
  color: var(--text2);
}
.contagion-stat {
  display: flex;
  align-items: center;
  gap: 4px;
}
.contagion-stat-num {
  font-weight: 700;
  font-size: 16px;
  color: var(--text1);
}
.contagion-stat-num.trust-poisoned {
  color: var(--trust-poisoned);
}

/* Pulse animation for sorry nodes */
@keyframes contagion-pulse {
  0%, 100% { r: 5; }
  50% { r: 7; }
}
.contagion-sorry-node {
  animation: contagion-pulse 2s ease-in-out infinite;
}
@media (prefers-reduced-motion: reduce) {
  .contagion-sorry-node {
    animation: none;
  }
}

/* S2. Contagion explorer mobile overrides */
@media (max-width: 768px) {
  .contagion-graph-container {
    min-height: 300px;
  }
  .contagion-info-stats {
    flex-direction: column;
    gap: 4px;
  }
}

/* ===================================================   T. Trust Pyramid Scrollytelling (Phase 9, Plan 02, TRUST-03)
   ========================================================== */
.trust-pyramid-hero {
  text-align: center;
  margin-bottom: 16px;
}
.trust-pyramid-total {
  display: block;
  font-size: 40px;
  font-weight: 700;
  color: var(--trust-kernel);
  line-height: 1.1;
}
.trust-pyramid-total-label {
  display: block;
  font-size: 16px;
  color: var(--text2);
  margin-top: 4px;
}
.trust-pyramid-left {
  display: flex;
  align-items: center;
  gap: 8px;
}
.trust-pyramid-badge {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 28px;
  height: 20px;
  border-radius: 4px;
  font-size: 10px;
  font-weight: 700;
  color: var(--bg1);
  flex-shrink: 0;
}
.trust-pyramid-narrative {
  padding: 4px 24px 4px 60px;
}
.trust-pyramid-narrative-text {
  font-size: 13px;
  color: var(--text3);
  margin: 0;
  line-height: 1.5;
}

/* Scrollytelling transitions */
.trust-pyramid-scrollstep {
  transition: opacity 0.4s ease, filter 0.4s ease;
}
.trust-pyramid-scrollstep.trust-level-active {
  opacity: 1 !important;
  filter: none !important;
}

/* Mobile: opacity-only transitions (no blur) */
@media (max-width: 767px) {
  .trust-pyramid-scrollstep {
    transition: opacity 0.4s ease;
    filter: none !important;
  }
  .trust-pyramid-level-inner { padding: 0 16px; }
  .trust-pyramid-narrative { padding: 4px 16px 4px 48px; }
}

/* Reduced motion: show all levels immediately */
@media (prefers-reduced-motion: reduce) {
  .trust-pyramid-scrollstep {
    opacity: 1 !important;
    filter: none !important;
    transition: none;
/* R3. Small phone breakpoint (375px target, INFRA-07, Phase 10) */
@media (max-width: 414px) {
  .paradigm-section-header {
    gap: 6px;
    min-height: 44px;
  }
  .paradigm-freshness-badge {
    font-size: 10px;
    padding: 2px 6px;
  }
  .paradigm-hero-title {
    font-size: 20px;
  }
  .paradigm-hero-subtitle {
    font-size: 13px;
  }
  .paradigm-section-title {
    font-size: 14px;
  }
  .paradigm-section {
    padding: 16px 12px;
  }
}

/* Ecosystem Panel */
.ecosystem-grid {
  display: grid;
  grid-template-columns: 1fr;
  gap: 10px;
}
.eco-card {
  border: 1px solid var(--border);
  border-radius: 6px;
  padding: 10px 12px;
  background: var(--surface);
  border-left: 3px solid var(--text3);
}
.eco-card.eco-complementary { border-left-color: var(--accent); }
.eco-card.eco-foundation { border-left-color: var(--trust-kernel, #6366f1); }
.eco-card.eco-upstream { border-left-color: var(--trust-mathlib, #06b6d4); }
.eco-card.eco-orthogonal { border-left-color: var(--text3); }
.eco-card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 4px;
}
.eco-card-header strong {
  font-size: 13px;
  color: var(--text1);
}
.eco-badge {
  font-size: 10px;
  padding: 1px 6px;
  border-radius: 3px;
  background: var(--surface2, var(--bg2));
  color: var(--text2);
  text-transform: uppercase;
  letter-spacing: 0.5px;
}
.eco-card-focus {
  font-size: 12px;
  color: var(--text2);
  margin-bottom: 4px;
}
.eco-card-detail {
  font-size: 11px;
  color: var(--text3);
  line-height: 1.5;
  margin-bottom: 4px;
}
.eco-card-meta {
  font-size: 10px;
  color: var(--text3);
  font-family: var(--mono);
}

/* References Panel */
.references-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
}
.ref-area-group {
  margin-bottom: 4px;
}
.ref-area-label {
  font-size: 12px;
  font-weight: 700;
  color: var(--accent);
  text-transform: uppercase;
  letter-spacing: 0.5px;
  margin: 0 0 6px;
  padding-bottom: 3px;
  border-bottom: 1px solid var(--border);
}
.ref-entry {
  padding: 4px 0;
  font-size: 11px;
  line-height: 1.5;
}
.ref-authors {
  color: var(--text1);
  font-weight: 600;
}
.ref-title {
  color: var(--text2);
  font-style: italic;
}
.ref-venue {
  color: var(--text3);
}
.ref-arxiv {
  color: var(--accent);
  font-family: var(--mono);
  font-size: 10px;
}
.ref-note {
  font-size: 10px;
  color: var(--text3);
  margin-top: 2px;
  line-height: 1.4;
}
`;
