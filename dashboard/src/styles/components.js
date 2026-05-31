// Component styles (mobile responsive overrides, tablet tweaks)
export const COMPONENT_CSS = `
/* === Bottom Tab Bar (phone only) === */
.bottom-tab-bar {
  display: none;
}
@media (max-width: 599px) {
  .bottom-tab-bar {
    display: flex;
    position: fixed;
    bottom: 0;
    left: 0;
    right: 0;
    height: 52px;
    background: color-mix(in srgb, var(--bg1) 90%, transparent);
    backdrop-filter: blur(12px);
    -webkit-backdrop-filter: blur(12px);
    border-top: 1px solid var(--border);
    z-index: 100;
    justify-content: space-around;
    align-items: center;
    padding-bottom: env(safe-area-inset-bottom, 0px);
  }
  .bottom-tab-item {
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    min-width: 44px;
    min-height: 44px;
    font-size: 9px;
    color: var(--text3);
    text-decoration: none;
    gap: 2px;
    padding: 4px 12px;
    border-radius: 6px;
    border: none;
    background: none;
    cursor: pointer;
    font-family: inherit;
  }
  .bottom-tab-item.active {
    color: var(--amber);
  }
  .bottom-tab-icon {
    font-size: 18px;
    line-height: 1;
    display: flex;
    align-items: center;
    justify-content: center;
  }
  .bottom-tab-icon svg {
    width: 20px;
    height: 20px;
    display: block;
  }
}

/* === Touch Target Enforcement (phone + tablet) === */
@media (max-width: 1023px) {
  .nav-link {
    min-height: 44px;
    min-width: 44px;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    padding: 12px;
  }
}

/* === Categorized List View (phone + tablet, replaces SVG graph) === */
/* audit s579 GRPH-01/BRK-01: widened 599→1023 to kill the 600–1023px "tablet
   dead-zone" where the full SVG graph rendered with ~5.5px node labels. The
   list-view + drawer are already in the DOM at every width (renderGraphView
   emits both); the detail-drawer + main-3col single-column already use the
   1023px breakpoint, so this aligns the graph swap with them. Desktop (>1023px)
   keeps the SVG graph. */
.graph-list-view {
  display: none;
}
@media (max-width: 1023px) {
  .graph-list-view { display: block; overflow-y: auto; }
  .graph-wrap { display: none !important; }

  .graph-list-phase {
    padding: 8px 12px;
    font-size: 9px;
    font-weight: 600;
    text-transform: uppercase;
    letter-spacing: 0.05em;
    color: var(--text3);
    background: var(--bg2);
    border-bottom: 1px solid var(--border);
    position: sticky;
    top: 0;
    z-index: 1;
  }
  .graph-list-item {
    display: flex;
    align-items: center;
    gap: 8px;
    padding: 8px 12px;
    min-height: 44px;
    border-bottom: 1px solid color-mix(in srgb, var(--heading-color) 3%, transparent);
    cursor: pointer;
  }
  .graph-list-item:active {
    background: var(--bg2);
  }
  .graph-list-dot {
    width: 8px;
    height: 8px;
    border-radius: 50%;
    flex-shrink: 0;
  }
  .graph-list-name {
    font-size: 12px;
    color: var(--text);
    flex: 1;
  }
  .graph-list-status {
    font-size: 9px;
    font-weight: 600;
    flex-shrink: 0;
  }
  .graph-list-empty {
    padding: 40px 16px;
    text-align: center;
    color: var(--text3);
    font-size: 11px;
  }
}

/* === Bottom Drawer (phone + tablet, for node details) === */
.detail-drawer-scrim {
  display: none;
}
.detail-drawer {
  display: none;
}
@media (max-width: 1023px) {
  .detail-drawer-scrim {
    display: none;
    position: fixed;
    top: 0; left: 0; right: 0; bottom: 0;
    background: rgba(0,0,0,0.15);
    z-index: 90;
  }
  .detail-drawer-scrim.visible {
    display: block;
  }
  .detail-drawer {
    display: block;
    position: fixed;
    bottom: 0;
    left: 0;
    right: 0;
    max-height: 55vh;
    background: var(--bg1);
    border-top: 1px solid var(--border3);
    border-radius: 12px 12px 0 0;
    z-index: 95;
    transform: translateY(100%);
    transition: transform 300ms ease;
    overflow-y: auto;
    box-shadow: 0 -4px 20px rgba(0,0,0,0.3);
  }
  .detail-drawer.open {
    transform: translateY(0);
  }
  .detail-drawer-handle {
    width: 36px;
    height: 4px;
    background: var(--border3);
    border-radius: 2px;
    margin: 8px auto;
    cursor: grab;
  }
  .detail-drawer-handle-area {
    padding: 12px 0 4px;
    display: flex;
    justify-content: center;
    min-height: 44px;
    align-items: center;
  }
  /* Hide the sidebar detail panel on tablet/phone -- drawer replaces it */
  .right-sidebar .detail-panel { display: none; }
}
@media (max-width: 599px) {
  .detail-drawer {
    max-height: 50vh;
    /* audit s579 DRWR-02: clear the tab bar's true height (52px + safe-area inset)
       so the drawer's bottom edge isn't swallowed behind the bar on notched phones */
    bottom: var(--tabbar-h);
  }
  .detail-drawer-scrim.visible {
    bottom: var(--tabbar-h);
  }
}

/* === Stats Collapse (phone only) === */
.pp-stats-extra { display: contents; }
.pp-stats-toggle { display: none; }
@media (max-width: 599px) {
  .pp-stats-extra { display: none; }
  .pp-stats-extra.expanded { display: flex; flex-wrap: wrap; gap: 8px; width: 100%; }
  .pp-stats-toggle {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    font-size: 9px;
    color: var(--amber);
    background: none;
    border: 1px solid var(--border);
    border-radius: 3px;
    padding: 4px 12px;
    cursor: pointer;
    font-family: inherit;
  }
}

/* === Search Collapse (phone only) === */
.search-bar-phone-toggle { display: none; }
@media (max-width: 599px) {
  .search-bar.collapsed input { display: none; }
  .search-bar.collapsed { width: auto; }
  .search-bar-phone-toggle {
    display: flex;
    align-items: center;
    justify-content: center;
    width: 44px;
    height: 44px;
    font-size: 16px;
    color: var(--text4);
    background: var(--bg2);
    border: 1px solid var(--border);
    border-radius: 4px;
    cursor: pointer;
    font-family: inherit;
  }
  .search-bar-phone-toggle:hover { color: var(--amber); border-color: var(--amber); }
  .search-bar.expanded .search-bar-phone-toggle { display: none; }
  .search-bar.collapsed button:not(.search-bar-phone-toggle) { display: none; }
}

/* === Focus Visible Outlines (keyboard users only) === */
:focus-visible {
  outline: 2px solid var(--amber);
  outline-offset: 2px;
}
.modal-close:focus-visible {
  outline: 2px solid var(--amber);
  outline-offset: 2px;
  border-radius: 50%;
}

/* === Narrative Banner === */
.narrative-banner {
  padding: 8px 16px;
  border-left: 3px solid var(--amber);
  background: color-mix(in srgb, var(--amber) 4%, var(--bg1));
  font-size: 11px;
  color: var(--text2);
  line-height: 1.5;
  font-style: italic;
  border-bottom: 1px solid var(--border);
}
.narrative-banner.live { animation: narrativePulse 6s ease-in-out infinite; }
.narrative-banner .narrative-text { flex: 1; }

/* SVG Gallery Strip — removed (renderSvgGallery returns empty) */
.journal-svg { position: relative; }
.journal-svg svg { width: 100%; height: auto; display: block; }

/* Teaching-graphics help affordance — appears in top-right of any .journal-svg.
   Subtle (hover-to-reveal), links to the /teaching explainer page. */
.teaching-help {
  position: absolute;
  top: 8px; right: 8px;
  width: 24px; height: 24px;
  border-radius: 50%;
  background: rgba(14, 18, 32, 0.82);
  border: 1px solid rgba(113, 225, 247, 0.35);
  color: rgba(113, 225, 247, 0.85);
  font-family: ui-monospace, "SF Mono", Menlo, monospace;
  font-size: 13px; font-weight: 600;
  display: flex; align-items: center; justify-content: center;
  cursor: pointer; text-decoration: none;
  opacity: 0;
  transition: opacity 0.2s, border-color 0.2s, color 0.2s, transform 0.2s, box-shadow 0.2s;
  z-index: 2;
  backdrop-filter: blur(4px);
  -webkit-backdrop-filter: blur(4px);
}
.journal-svg:hover .teaching-help { opacity: 0.85; }
.teaching-help:hover {
  opacity: 1 !important;
  border-color: rgba(113, 225, 247, 0.95);
  color: rgb(180, 240, 255);
  transform: scale(1.12);
  box-shadow: 0 0 14px rgba(113, 225, 247, 0.35);
}
.teaching-help::after {
  content: "";
  position: absolute;
  inset: -4px;
  border-radius: 50%;
  border: 1px dashed rgba(113, 225, 247, 0.25);
  animation: teachingHelpPulse 3s ease-in-out infinite;
  pointer-events: none;
}
@keyframes teachingHelpPulse {
  0%, 100% { transform: scale(1); opacity: 0.4; }
  50% { transform: scale(1.15); opacity: 0.7; }
}

/* === Intelligence Links (burndown, calibration, strategy) === */
.intel-links {
  display: flex;
  gap: 6px;
  align-items: center;
  padding: 0 2px;
}
.intel-link {
  font-size: 8px;
  padding: 2px 8px;
  border: 1px solid var(--border2);
  border-radius: 10px;
  color: var(--text2);
  cursor: pointer;
  background: none;
  font-family: inherit;
  transition: border-color 150ms ease, color 150ms ease;
  white-space: nowrap;
}
.intel-link:hover {
  border-color: var(--amber);
  color: var(--amber);
}

/* === Self-Referential Footer === */
.self-ref-footer {
  font-size: 8px;
  color: var(--text3);
  opacity: 0.5;
  text-align: center;
  padding: 4px 12px;
  letter-spacing: 0.03em;
  line-height: 1.6;
}
.self-ref-footer:hover { opacity: 0.8; }

@media (max-width: 599px) {
  .svg-gallery { padding: 6px 12px 4px; }
  .narrative-banner { font-size: 11px; padding: 6px 12px; }
  .intel-links { flex-wrap: wrap; }
  .modal-close { min-width: 44px; min-height: 44px; }
}

/* === Live feed on phone + tablet (audit s579 LIVE-01 / LIVE-02) === */
@media (max-width: 1023px) {
  /* Embedded event-card SVGs (celebration / briefing art) scale to ~0.33 at phone
     widths, so their internal <text> renders at ~2.6–3.6px — illegible. The art
     reads fine; the tiny text overlays do not, so hide them rather than show noise.
     Scoped to the unique .event-svg-render wrapper, so no other SVG is touched. */
  .event-svg-render svg text,
  .event-svg-render svg tspan { display: none !important; }

  /* Long Lean theorem targets are a non-wrapping flex row that clips the relative
     timestamp off the right edge. Let the row wrap and give the inner target a
     min-width:0 so it can shrink; pad the file-link anchor up to a real tap target. */
  .event-top { flex-wrap: wrap; }
  .event-target { min-width: 0; flex: 1 1 auto; }
  .event-target a { display: inline-block; padding: 6px 2px; }
}

/* === Unified state affordances (empty / error / loading / staleness) === */
.state-empty, .state-error, .state-loading {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  text-align: center;
  padding: 28px 18px;
  gap: 8px;
  color: var(--text2);
  font-size: 12px;
  border: 1px dashed var(--border2);
  border-radius: 8px;
  background: color-mix(in srgb, var(--bg2) 60%, transparent);
}
.state-empty .state-icon, .state-error .state-icon, .state-loading .state-icon {
  font-size: 20px;
  opacity: 0.6;
  line-height: 1;
}
.state-empty .state-headline, .state-error .state-headline, .state-loading .state-headline {
  font-weight: 600;
  color: var(--text);
  font-size: 13px;
}
.state-error { border-color: var(--red); color: var(--red); }
.state-error .state-headline { color: var(--red); }
.state-error .state-action {
  margin-top: 4px;
  display: inline-flex;
  gap: 6px;
}
.state-error button {
  background: var(--red);
  color: var(--bg);
  border: 0;
  border-radius: 4px;
  padding: 6px 12px;
  font-size: 11px;
  cursor: pointer;
  font-family: inherit;
}
.state-loading::before {
  content: '';
  width: 18px;
  height: 18px;
  border: 2px solid var(--border2);
  border-top-color: var(--amber);
  border-radius: 50%;
  animation: state-spin 800ms linear infinite;
}
@keyframes state-spin { to { transform: rotate(360deg); } }
@media (prefers-reduced-motion: reduce) {
  .state-loading::before { animation-duration: 0.01ms; }
}
/* === Welcome card (first-visit orientation) === */
.welcome-card {
  position: fixed;
  bottom: 16px;
  right: 16px;
  z-index: 90;
  background: var(--bg1);
  border: 1px solid var(--border2);
  border-left: 3px solid var(--amber);
  border-radius: 8px;
  box-shadow: var(--modal-shadow);
  max-width: 360px;
  padding: 14px 16px 12px;
  font-size: 12px;
  color: var(--text);
  animation: welcome-rise 600ms ease-out;
}
@keyframes welcome-rise {
  from { opacity: 0; transform: translateY(20px); }
  to   { opacity: 1; transform: translateY(0); }
}
@media (prefers-reduced-motion: reduce) {
  .welcome-card { animation-duration: 0.01ms; }
}
.welcome-card-headline {
  font-size: 13px;
  font-weight: 600;
  margin-bottom: 6px;
  color: var(--text-bright);
}
.welcome-card-prose { color: var(--text2); margin-bottom: 10px; line-height: 1.5; }
.welcome-card-actions { display: flex; flex-wrap: wrap; gap: 6px; margin-bottom: 6px; }
.welcome-card-action {
  font-size: 11px;
  padding: 5px 9px;
  border: 1px solid var(--border2);
  border-radius: 4px;
  background: var(--bg2);
  color: var(--text);
  cursor: pointer;
  font-family: inherit;
  text-decoration: none;
}
.welcome-card-action:hover { border-color: var(--amber); color: var(--amber); }
.welcome-card-dismiss {
  position: absolute;
  top: 6px;
  right: 8px;
  background: none;
  border: 0;
  font-size: 16px;
  color: var(--text3);
  cursor: pointer;
  line-height: 1;
}
.welcome-card-dismiss:hover { color: var(--text); }
@media (max-width: 599px) {
  .welcome-card {
    /* sit clear of the tab bar's true height on notched phones (audit s579) */
    bottom: calc(var(--tabbar-h) + 8px);
    right: 8px;
    left: 8px;
    max-width: none;
  }
  /* 44px tap target for the dismiss X, re-anchored to the corner (audit s579 TYPO-04) */
  .welcome-card-dismiss {
    top: 0;
    right: 0;
    width: 44px;
    height: 44px;
    display: flex;
    align-items: center;
    justify-content: center;
  }
  .project-art { display: none; }
}

/* === Feature pages on phone (audit s579 FEAT-01 / FEAT-02) === */
@media (max-width: 599px) {
  /* Axiom-discharge simulator: the two-pane minmax(280px,360px) 1fr grid leaves the
     detail pane ~0px wide inside a ~276px phone content box. Stack to one column.
     !important is required to beat the element's inline grid-template-columns. */
  .axsim-grid { grid-template-columns: 1fr !important; }

  /* Honest-history trajectory: the SVG scales to ~0.34 at phone width, so the
     font-size="9" axis labels render at ~3px. Bump to 30 user-units (~10px rendered).
     vector-effect:non-scaling-stroke (set on the path) keeps the trend line visible. */
  .honest-chart text { font-size: 30px; }
}
`;
