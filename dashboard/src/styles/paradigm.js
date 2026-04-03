// Paradigm view styles — confidence gradient, shimmer skeleton, two-column layout
export const PARADIGM_CSS = `
/* ==========================================================
   A. Shimmer keyframe animation (D-07, D-08)
   ========================================================== */
@keyframes paradigm-shimmer {
  0%   { background-position: 200% 0; }
  100% { background-position: -200% 0; }
}

/* ==========================================================
   B. Skeleton bar classes (D-07)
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

/* ==========================================================
   C. Skeleton-to-content fade transition (D-09)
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

/* ==========================================================
   D. Two-column grid layout (D-01)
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

/* ==========================================================
   E. Section containers (D-03)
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
.paradigm-section-title {
  font-size: 16px;
  font-weight: 700;
  color: var(--heading-color);
}
.paradigm-section-indicator {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  flex-shrink: 0;
}

/* ==========================================================
   F. Hero/narrative styling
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
.paradigm-freshness {
  font-size: 12px;
  color: var(--text3);
  margin-top: 16px;
}

/* ==========================================================
   G. Trust color utility classes (TRUST-04)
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

/* ==========================================================
   H. Mobile collapse (D-01, INFRA-05)
   ========================================================== */
@media (max-width: 768px) {
  .paradigm-view {
    grid-template-columns: 1fr;
    padding: 20px 16px 80px;
    gap: 20px;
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
}
`;
