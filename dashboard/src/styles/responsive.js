// Responsive tier model (session 851).
//
// The legacy sheets' tier rules. It follows base.js and components.js in the
// head style, so equal-specificity rules here win over them without needing
// !important; !important appears only where an INLINE style set by JS has to
// be beaten (each such rule says which one). It is not last: the later sheets
// and the design-system contract, which has its own header and touch-target
// tier rules, follow it (order in dashboard/DESIGN.md, Shared sources).
//
// The three tiers, matching the JS predicate _isCompact() in client-app.js:
//
//   phone    max-width: 599px    bottom tab bar, one Live panel at a time,
//                                header stats collapsed behind "more" (s584c)
//   tablet   600px - 1023px      header nav Graph/Live/More, Live segmented
//                                control, graph SVG with a List/Graph toggle
//   desktop  1024px and up       the classic 2-column model; 1024-1279 is a
//                                sub-tier that tightens header/toolbar/sidebar
//
// Shared invariant at <=1023: #content is the ONE scroll container. Everything
// inside it flows; nothing else may clip. The s584 phone bug and the s851
// tablet bug were both violations of exactly that invariant.
//
// Hazard note: never type a raw backtick in this file, not even inside a
// comment and not even in a matched pair -- an even pair silently evaluates
// the whole stylesheet to 0 and blanks it with a clean build (s584).
export const RESPONSIVE_CSS = String.raw`
/* ===================================================================== */
/* == HEADER LAYOUT (<=1279): compact tiers AND narrow desktop ========= */
/* ===================================================================== */
/* renderHeaderHtml nests the stats three levels deep inside a column flex
   (.pp-header-left > .pp-header-title) sitting beside a flex-shrink:0 nav, so
   the stats column is squeezed by whatever the nav needs and every pill stacks
   one per row. That produced a 566px header on a 768px tablet (55% of the
   screen) -- and the same squeeze, measured after the fix shipped, was still
   costing a 1024px desktop seven stacked rows. display:contents dissolves the
   two wrapper divs so logo / wordmark / subtitle / stats / nav become direct
   flex children of .pp-header, orderable and able to claim a full row.
   Both wrappers carry an INLINE display:flex, hence !important.

   This block is LAYOUT ONLY and runs to 1279. The compact-tier restyling
   (pill chips, type floors, collapse behaviour) stays at <=1023 below, so a
   narrow desktop gets the roomier header without being turned into a tablet. */
@media (max-width: 1279px) {
  .pp-header { flex-direction: row; flex-wrap: wrap; align-items: center; gap: 4px 10px; margin-bottom: 8px; }
  .pp-header-left, .pp-header-title { display: contents !important; }
  /* The logo column carries an INLINE flex-direction:column, which is what
     stacked a 200px badge tower beside the wordmark (phone header 339px, 40%
     of the screen). Everything here has to out-rank that inline style. */
  .pp-logo-col {
    order: 0; flex: 0 1 auto; min-width: 0;
    display: flex !important; flex-direction: row !important; flex-wrap: wrap;
    align-items: center !important; gap: 4px 6px;
    margin-top: 0 !important; position: static !important;
  }
  .logo-wrap { flex: 0 0 auto; }
  .logo-wrap svg { height: 44px; width: auto; }
  .pp-header h1 { order: 1; flex: 1 1 auto; min-width: 0; flex-wrap: wrap; align-items: center; margin: 0; }
  .pp-header-nav { order: 2; flex: 0 1 auto; margin-left: auto !important; justify-content: flex-end; row-gap: 4px; }
  .pp-subtitle { order: 3; flex: 1 1 100%; margin: 0; }
  #stats-inline { order: 4; flex: 1 1 100%; min-width: 0; }
  /* The meta links are absolutely positioned against the logo column on wide
     desktop (inline style); in the chip row they must flow. */
  .pp-meta-link { position: static !important; top: auto !important; left: auto !important; margin-top: 0 !important; display: inline-flex; align-items: center; min-height: 30px; font-size: 12px !important; white-space: nowrap; }
  .pp-meta-link span { font-size: 12px !important; }
  .pp-stats { margin-left: 0 !important; width: 100%; }
}

/* ===================================================================== */
/* == COMPACT TIER (<=1023): phone + tablet share the layout model ===== */
/* ===================================================================== */
@media (max-width: 1023px) {

  /* Stat chips: the phone pill language, widened to the tablet tier so a
     row packs 4-6 chips instead of stacking. The collapse-behind-"more"
     stays phone-only (components.js) per the s584c request. */
  .pp-stats { margin: 2px 0 0 !important; width: 100%; gap: 5px 6px; align-items: stretch; flex-wrap: wrap; }
  .pp-stat { align-items: center; min-width: 0; }
  .pp-stat-sep { display: none !important; }
  .pp-stat-clickable {
    display: inline-flex; align-items: center; box-sizing: border-box;
    padding: 3px 8px; margin: 0;
    background: var(--bg2); border: 1px solid var(--border);
    border-bottom: 1px solid var(--border) !important;
    border-radius: 7px;
  }
  .pp-stat-clickable:active { background: color-mix(in srgb, var(--amber) 12%, var(--bg2)); border-color: color-mix(in srgb, var(--amber) 55%, transparent); }
  .pp-stat-clickable:has(.pp-progress) { flex-wrap: wrap; white-space: normal; row-gap: 3px; flex-shrink: 1; min-width: 0; max-width: 100%; }
  .pp-stat-value { font-size: 13px; line-height: 1.15; }
  .pp-stat-label { font-size: 11px; line-height: 1.15; }
  .pp-progress-bar { width: 52px; }
  .pp-stat-grouplabel { flex-basis: 100%; width: 100%; border: none !important; background: none !important; padding: 5px 2px 0 !important; margin: 1px 0 0 !important; font-size: 11px; letter-spacing: 0.11em; opacity: 0.6; }
  /* The Proof Stories and Interesting Papers pills each cost a header row and
     both now duplicate a section of the More menu, which the compact tiers
     reach from the nav / the tab bar. */
  .proof-stories-wrap { display: none !important; }

  /* ---- The one scroll container ----------------------------------- */
  /* renderCurrentView() inline-sets overflow/padding on #content for every
     view; the compact branch there now skips those writes, and these rules
     carry !important as belt-and-braces for any path that still sets them. */
  #content {
    overflow: visible !important;
    overflow-y: auto !important;
    overscroll-behavior-y: contain;
    padding: 0 max(14px, env(safe-area-inset-right, 0px)) 0 max(14px, env(safe-area-inset-left, 0px)) !important;
  }
  /* Inner wrappers flow into that scroll instead of clipping. */
  .live-container { height: auto !important; overflow: visible !important; }
  .main-3col { grid-template-columns: 1fr; height: auto; overflow: visible; gap: 8px; }
  .graph-list-view { overflow: visible !important; }
  .hb-scroll { overflow-y: visible !important; flex: 0 0 auto; min-height: 0; }
  .journal-panel, .feed, .heartbeats-panel { max-height: none; overflow: visible !important; }

  /* ---- Live view: exactly one panel, on both compact tiers --------- */
  .main { display: block !important; grid-template-columns: 1fr !important; gap: 0 !important; height: auto !important; overflow: visible !important; }
  /* The Context frame (session continuity) is first in .main and stays above
     every sub-view, collapsed by default: the selection it describes filters
     all three panels. */
  body.mobile-view-live .journal-panel,
  body.mobile-view-live .heartbeats-panel { display: none !important; }
  body.mobile-view-live .feed { display: block !important; }
  body.mobile-view-journals .feed,
  body.mobile-view-journals .heartbeats-panel { display: none !important; }
  body.mobile-view-journals .journal-panel { display: block !important; }
  body.mobile-view-heartbeats .feed,
  body.mobile-view-heartbeats .journal-panel { display: none !important; }
  body.mobile-view-heartbeats .heartbeats-panel { display: flex !important; min-height: 70vh !important; }

  /* The segmented control that drives those classes is declared OUTSIDE this
     block: it is off by default at every width and switched on only by the
     TABLET section below. The phone drives the same state from the bottom
     tab bar, so the control itself is tablet-only. */

  /* ---- Overlay scroll containment & snap-drawer -------------------- */
  body.modal-open #content, body.drawer-open #content { overflow: hidden !important; }
  .modal-content, .detail-drawer, .more-popover, .lean-modal-content { overscroll-behavior: contain; }
  .detail-drawer { transition: transform 300ms ease, max-height 240ms ease; }
  .detail-drawer[data-snap="half"] { max-height: 40vh; }
  .detail-drawer[data-snap="full"] { max-height: 85vh; }
  .detail-drawer-bar { display: flex; align-items: center; justify-content: space-between; gap: 8px; padding: 0 12px 0 14px; border-bottom: 1px solid var(--border); position: sticky; top: 0; background: var(--bg1); z-index: 3; }
  .detail-drawer-bar .detail-drawer-handle-area { flex: 1 1 auto; padding: 10px 0 6px; min-height: 40px; }
  .detail-drawer-snap-btn { flex: 0 0 auto; min-height: 36px; padding: 4px 10px; border: 1px solid var(--border2); border-radius: 6px; background: var(--bg2); color: var(--text2); font-family: var(--font-mono); font-size: 11px; font-weight: 600; cursor: pointer; }
  .detail-drawer-snap-btn[aria-pressed="true"] { color: var(--amber); border-color: color-mix(in srgb, var(--amber) 55%, var(--border)); }

  /* ---- Touch targets ----------------------------------------------- */
  .modal-close, .tooltip-close, .alffa-video-close, .welcome-card-dismiss { min-width: 44px; min-height: 44px; }
  #cmdk-close { width: 44px !important; height: 44px !important; }
  .thread-bar, .journal-entry-header, .hb-load-earlier, .feed-lens-pill { min-height: 44px; }
  .intel-link { min-height: 36px; padding: 6px 10px; }
}

/* Text inputs at 16px on touch devices: anything smaller makes iOS Safari
   zoom the layout viewport on focus, which strands the rest of the page. */
@media (max-width: 1023px) and (pointer: coarse) {
  #graph-search, #cmdk-input, .lean-search, .lean-outline-filter, #hyp-search { font-size: 16px !important; }
}

/* ===================================================================== */
/* == PHONE (<=599): tightest header budget ============================ */
/* ===================================================================== */
@media (max-width: 599px) {
  /* Only the two identity chips stay in the header; the source and README
     links live in More > Docs, which every tier now shares. */
  .pp-meta-link[href*="sr.ht"], .pp-meta-link[onclick*="loadReadme"] { display: none !important; }
  .logo-wrap svg { height: 38px; }
  .pp-header { gap: 2px 8px; margin-bottom: 6px; }
  .pp-header h1 { font-size: 20px !important; }
  .pp-subtitle { font-size: 12px !important; line-height: 1.45; }
  /* The fixed hamburger is gone (s851), so the title no longer needs to
     reserve a 50px gutter for it. */
  .pp-header-title, .pp-subtitle { padding-right: 0 !important; }
  /* Collapsed, the phone stats row is [proved pill][more]. Letting the proved
     pill shrink puts them on ONE line instead of two, which is 30px of an
     844px screen. */
  .pp-stats { align-items: center; }
  .pp-stat-clickable:has(.pp-progress) { flex: 1 1 auto; }
  .pp-stats-toggle { flex: 0 0 auto; }
  /* Bottom-tab labels to the 11px floor. iOS/Android tab bars conventionally
     run 10px and s704 kept them there deliberately; 11px still fits the five
     labels at 320px (Heartbeats is the longest) and matches the floor the rest
     of the compact tier now holds, so the exception is no longer needed. */
  .bottom-tab-item { font-size: 11px; }
  .bottom-tab-item .bottom-tab-label { font-size: 11px; }
}

/* ===================================================================== */
/* == SHORT VIEWPORTS: a rotated phone is not a small tablet =========== */
/* ===================================================================== */
/* Landscape phones are wide enough to read as the tablet tier and short
   enough that the tier's header is most of the screen: measured on live
   production at 844x390, the header came to 207px, 53% of the viewport,
   leaving 183px for the page. Width-only breakpoints cannot see this, which
   is why it survived a sweep that covered eight widths -- every one of them
   in portrait. Height is the constraint here, so the query asks about height:
   drop the subtitle and the identity chips (both reachable from More > Docs),
   shrink the logo, and give the content back. */
@media (max-width: 1023px) and (max-height: 500px) {
  .pp-subtitle { display: none; }
  .pp-meta-link { display: none !important; }
  .logo-wrap svg { height: 30px; }
  .pp-header { gap: 2px 8px; margin-bottom: 4px; }
  .pp-header h1 { font-size: 19px !important; }
  #header { padding-top: max(6px, env(safe-area-inset-top, 0px)); padding-bottom: 4px; }
  .pp-stats { margin-top: 0 !important; }
  /* Collapse the stat chips behind the "more" toggle, the way a portrait phone
     already does (s584c). On a 360px-tall screen the full set wraps to three
     rows and the header still reaches 45%; the metrics are the least urgent
     thing on a screen this short, and one tap brings them back. */
  .pp-stats > .pp-stat-clickable ~ .pp-stat-clickable { display: none; }
  .pp-stats:has(.pp-stats-extra.expanded) > .pp-stat-clickable ~ .pp-stat-clickable { display: inline-flex; }
  /* The stat chip and its toggle keep the 44px tap target the rest of the
     compact tier carries. Shrinking them to 34px bought 10px of a 390px
     viewport -- 2.5% -- and cost the one thing a phone in a hand needs most,
     so the height came back. Everything else in this block gives up CONTENT
     (a subtitle, four chips) rather than REACH. */
  .pp-stats-toggle, .pp-stats > .pp-stat-clickable { min-height: 44px; }
  /* The drawer and the More sheet are viewport-height fractions; on a 390px
     tall screen 55vh is 214px, so give them more of it. */
  .detail-drawer { max-height: 78vh; }
  .detail-drawer[data-snap="half"] { max-height: 45vh; }
  .detail-drawer[data-snap="full"] { max-height: 88vh; }
  #tab-more-menu { max-height: calc(100dvh - var(--tabbar-h, 52px) - 8px); }
}

/* The Live segmented control is OFF BY DEFAULT at every width and turned on
   only by the tablet block below -- the same idiom .bottom-tab-bar uses in
   components.js for its phone-only life. It used to be hidden by a rule sitting
   INSIDE the <=1023 block, which left no rule at all above 1023: the div fell
   back to UA-default block with three native buttons and leaked an unstyled row
   into the top of the desktop /live view. The tabs cannot even work there --
   navigateTo only applies body.mobile-view-* when _isCompact() -- so a desktop
   click just scrolled to top. tests/mobile-audit/local/report.json had been
   recording liveSubnavTabs:3 at 1024 and 1280 since s851, and the gate passed
   it: this is the same defect class as the orphaned hamburger that s851 was
   written to fix, one tier up. */
.live-subnav { display: none; }

/* ===================================================================== */
/* == TABLET (600-1023): header nav + Live segmented control =========== */
/* ===================================================================== */
@media (min-width: 600px) and (max-width: 1023px) {
  .live-subnav {
    display: flex; gap: 6px; align-items: center;
    position: sticky; top: 0; z-index: 3;
    background: var(--bg); padding: 8px 0 8px; margin-bottom: 2px;
    border-bottom: 1px solid var(--border);
  }
  .live-subnav-tab {
    min-height: 44px; padding: 0 14px;
    display: inline-flex; align-items: center; justify-content: center;
    font-family: inherit; font-size: 12px; font-weight: 600;
    letter-spacing: 0.04em; text-transform: uppercase;
    color: var(--text3); background: var(--bg2);
    border: 1px solid var(--border); border-radius: 8px; cursor: pointer;
  }
  .live-subnav-tab[aria-selected="true"] { color: var(--amber); border-color: color-mix(in srgb, var(--amber) 55%, transparent); background: color-mix(in srgb, var(--amber) 10%, var(--bg2)); }
  .pp-logo-col { max-width: 300px; }
}

/* ===================================================================== */
/* == DESKTOP-NARROW (1024-1279): the same content, less room ========== */
/* ===================================================================== */
@media (min-width: 1024px) and (max-width: 1279px) {
  #stickbug-canvas, .stickbug-speech { display: none !important; }
  .main-3col { grid-template-columns: 1fr 300px; }
  .pp-stats { margin-left: 0; }
}

/* ===================================================================== */
/* == Navigation: More menu (all tiers) ================================ */
/* ===================================================================== */
.nav-more-wrap { position: relative; display: inline-flex; }
.nav-more-btn { font-family: inherit; gap: 4px; }
.nav-more-btn .ps-caret { font-size: 11px; transition: transform .15s ease; }
.nav-more-btn[aria-expanded="true"] .ps-caret { transform: rotate(180deg); }
.more-popover { min-width: 240px; max-width: min(360px, calc(100vw - 16px)); }
.more-section + .more-section { border-top: 1px solid var(--border); margin-top: 4px; padding-top: 4px; }
.more-label { display: block; padding: 6px 14px 3px; font-size: 11px; font-weight: 700; letter-spacing: 0.11em; text-transform: uppercase; color: var(--text3); opacity: 0.75; }
.more-item {
  display: block; width: 100%; box-sizing: border-box; text-align: left;
  padding: 7px 14px; font-size: 11px; font-weight: 600;
  color: var(--text); text-decoration: none;
  background: none; border: 0; font-family: inherit; cursor: pointer;
}
.more-item:hover, .more-item:focus-visible { background: var(--bg2); color: var(--amber); outline: none; }
/* s873 (MORE-audit P2): rich two-line items — name + live stat chip on the
   first line, one-line desc under it. The desc is the information scent the
   menu never had (paper theses lived in title= tooltips). */
.more-item-rich { padding-top: 6px; padding-bottom: 6px; }
.more-line { display: flex; align-items: baseline; gap: 8px; min-width: 0; }
.more-name { flex: 1 1 auto; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.more-stat { flex: 0 0 auto; font-size: 11px; font-weight: 400; color: var(--cyan); font-family: var(--font-mono); white-space: nowrap; }
.more-desc { display: block; margin-top: 1px; font-size: 11px; font-weight: 400; line-height: 1.35; color: var(--text3); white-space: normal; }
.more-item:hover .more-desc, .more-item:focus-visible .more-desc { color: var(--text2); }
.more-popover { min-width: 300px; }
@media (max-width: 1023px) {
  .more-item { font-size: 13px; min-height: 44px; display: flex; align-items: center; }
  .more-item-rich { display: block; }
  .more-desc { font-size: 11px; }
  .more-stat { font-size: 11px; }
  .more-label { font-size: 11px; padding: 8px 14px 4px; }
  /* The caret is a glyph rather than text, so it does not carry the type floor,
     but at 8px beside 11px labels it reads as a speck on a touch screen. */
  .nav-more-btn .ps-caret { font-size: 11px; }
}
/* The Actions section (Search / Toggle theme) duplicates affordances that
   exist as their own controls on desktop. */
@media (min-width: 1024px) { .more-section-actions { display: none; } }

/* ===================================================================== */
/* == Graph mode toggle (compact tiers only) =========================== */
/* ===================================================================== */
.graph-mode-toggle { display: none; }
@media (max-width: 1023px) {
  .graph-mode-toggle { display: flex; gap: 6px; align-items: center; padding: 8px 0; flex: 0 0 auto; }
  .graph-mode-btn {
    min-height: 40px; padding: 0 14px;
    display: inline-flex; align-items: center; justify-content: center;
    font-family: inherit; font-size: 12px; font-weight: 600; letter-spacing: 0.04em;
    color: var(--text3); background: var(--bg2);
    border: 1px solid var(--border); border-radius: 8px; cursor: pointer;
  }
  .graph-mode-btn[aria-pressed="true"] { color: var(--amber); border-color: color-mix(in srgb, var(--amber) 55%, transparent); background: color-mix(in srgb, var(--amber) 10%, var(--bg2)); }
  .graph-mode-hint { font-size: 11px; color: var(--text3); margin-left: 2px; }

  /* List mode (default on phone) vs SVG mode (default on tablet). */
  body:not(.graph-svg-mode) .graph-list-view { display: block; }
  body:not(.graph-svg-mode) .graph-wrap { display: none !important; }
  body:not(.graph-svg-mode) .main-3col { display: none; }
  body.graph-svg-mode .graph-list-view { display: none !important; }
  body.graph-svg-mode .graph-wrap { display: block !important; min-height: 0; overflow: auto; }
  /* In SVG mode the graph needs a real height to scroll inside, so the graph
     route becomes a flex column: toggle (auto) over graph (the rest). */
  body.graph-svg-mode[data-view="graph"] #content { display: flex; flex-direction: column; }
  body.graph-svg-mode .main-3col { display: grid; grid-template-columns: 1fr; grid-template-rows: minmax(0, 1fr); flex: 1 1 auto; min-height: 55vh; height: auto; overflow: hidden; }
  body.graph-svg-mode .graph-wrap { touch-action: pan-x pan-y pinch-zoom; }
  .graph-controls button, .graph-controls select { font-size: 12px !important; min-height: 40px; }
  .legend-item { font-size: 11px; }
}

/* Toolbar that fits: one horizontally scrollable row instead of five stacked
   ones. Shared by the compact tiers and the narrow-desktop sub-tier. */
@media (max-width: 1279px) {
  .graph-controls { padding: 4px 8px; gap: 6px; }
  .graph-controls-row { flex-wrap: nowrap; overflow-x: auto; overscroll-behavior-x: contain; scrollbar-width: none; gap: 6px; }
  .graph-controls-row::-webkit-scrollbar { display: none; }
  .graph-controls-row > * { flex: 0 0 auto !important; }
  #graph-search { flex: 0 0 160px !important; min-width: 0 !important; }
}

/* ===================================================================== */
/* == LEGIBILITY FLOORS ================================================ */
/* ===================================================================== */
/* The dashboard's dense surfaces are authored at 8-10.5px for a desktop
   sidebar read at arm's length. On a phone held at 30cm that is not small
   type, it is unreadable type, and the floors that did exist covered the
   header only -- the drawer, the journals, the heartbeats, the feed and every
   report / viewer / analytics modal had none. Two grouped blocks, one per
   tier, keep them in one place instead of scattered per-component rules.

   Deliberate exceptions, kept small on purpose: .bs-labels span, .spec-pct
   and .bs-pct are micro-labels printed INSIDE 14-16px bars, where a bigger
   glyph would not fit the bar it annotates. SVG text is out of scope here --
   artwork legibility is the portrait mobile twin (docs/SVG-PROTOCOL.md). */

@media (max-width: 1023px) {
  /* --- dense labels / meta / badges: 11px floor --- */
  .detail-badge, .detail-section-title, .detail-goal-state-label, .detail-ref-tag,
  .plg-breaks, .plg-conf,
  .journal-header, .journal-meta, .journal-badge, .journal-rss, .journal-chevron,
  .hb-title, .hb-lastgen, .hb-rss, .hb-card-date, .hb-card-session,
  .event-time, .event-branch, .event-type, .event-session-sep, .ev-meta-chip,
  .ev-dup-badge, .hypothesis-badge, .explain-level-tag, .feed-title-hint,
  .feed-ctx-title, .feed-ctx-pct, .thread-count, .thread-label, .thread-chevron,
  .gauge-age, .gauge-reset, .inv-age,
  .mreport-title, .mreport-updated, .mreport-section-title, .mreport-mission-label,
  .mreport-glance-label, .mreport-glance-sub, .mreport-drill-tag,
  .mreport-drill-secondary, .mreport-related-chip, .mreport-prose table th,
  .vz-fact-label, .vz-legend, .vz-foot, .vz-links,
  .hst-cap, .hst-chip, .hst-cm-head, .hst-cm-l, .hst-cm-side, .hst-cm-side span,
  .hst-step-n, .hst-step-c, .hst-step-d, .hst-layer-d, .hst-here, .hst-up,
  .hst-led-cnt, .hst-fix span,
  .rg-gap th, .rg-cut, .rg-term,
  .lean-meta-bar, .lean-outline-ns, .lean-outline-kind, .lean-outline-flag,
  .lean-outline-empty, .lean-anno-mark, .lean-anno-axiom, .lean-anno-tag,
  .lean-sorry-badge, .lean-search-count,
  .analytics-periods button, .analytics-stat-label,
  .intel-link, .legend-item, .search-result-file, .search-result-score,
  .hardnow-stars, .hardnow-att, .hardnow-more, .pp-progress-pct,
  .pp-stat-sub, .detail-empty, .wheeler-text, .fierce-text, .self-ref-footer,
  .graph-list-empty, .sorry-card-badge, .sorry-card-file, .sorry-filter-label,
  .feed-title, .feed-lens-pill, .feed-count, .hardnow-decl, .hardnow-sep,
  .event-session-sep, .analytics-link, .wheeler-fierce-row a,
  .journal-id, .journal-sync, .hb-empty, .ax-badge, .ax-meta { font-size: 11px; }
  /* Sub-labels that ride inside a stat pill: the pill is one line, so these
     take the pill floor rather than the label floor. */
  .pp-stat-label span, .pp-stat-value span { font-size: 11px; }

  /* --- body prose: 12px floor --- */
  .detail-content, .detail-meta, .detail-narrative, .detail-desc, .detail-dep,
  .detail-doc, .detail-ref, .detail-sorry-name, .detail-sorry-desc,
  .detail-goal-state-code, .millennium-box, .plg-analogy,
  .journal-content, .journal-content code, .journal-content pre,
  .journal-goal-short, .journal-empty,
  .hb-card-n, .hb-card-haiku, .hb-card-body, .hb-card-body pre,
  .hb-card-body h2, .hb-card-body h3, .hb-loading, .hb-load-earlier,
  .event-message, .event-target, .event-code, .explain-layer-body,
  .narrative-banner,
  .mreport-prose, .mreport-prose code, .mreport-prose table,
  .mreport-prose details summary, .mreport-hook, .mreport-mission,
  .mreport-refs, .mreport-drill-row, .mreport-drill-primary, .mreport-formula,
  .vz-domrow, .vz-exp-row,
  .hst-h, .hst-why, .hst-code, .hst-limits li, .hst-limits code, .hst-ask,
  .hst-det summary, .hst-layer-t, .hst-step-t,
  .rg-gap,
  .lean-outline-list, .lean-outline-filter, .lean-sorry-bar, .lean-sorry-tooltip,
  .analytics-table table, .analytics-table td,
  .search-result-snippet, .sorry-item, .sorry-meta, .workflow, .footer { font-size: 12px; }

  /* Titles keep a step above their body. */
  .detail-name, .hb-card-title, .journal-goal { font-size: 13px; }

  /* Some views inject their own <style> at render time (the sorrys wall, the
     More sheet), which lands AFTER this stylesheet in the document and wins on
     source order at equal specificity. Those classes need the override. */
  .sorry-card-file, .sorry-card-badge, .sorry-card-meta, .sorry-filter-label,
  .more-menu-item { font-size: 11px !important; }
  .sorry-card-name, .sorry-card-desc { font-size: 12px !important; }

  /* Portrait artwork twins. ppSanitizeSvg injects an inline width:100% on
     every rendered SVG, so a 460x820 portrait twin stretched to the panel
     width becomes ~1237px tall -- on the tablet /live that was the thing
     painting over the feed. Cap it to the viewport and centre it. */
  .journal-svg .pp-svg-mobile svg,
  .hb-card-svg .pp-svg-mobile svg {
    width: auto !important; max-width: 100%;
    height: auto !important; max-height: 70vh;
    display: block; margin: 0 auto;
  }

  /* Inline sizes. A good share of the dense type is written as
     style="font-size:8px" straight into the markup, which no class selector
     can reach and which beats every non-important rule above. The pre-existing
     catch-all was scoped to #content, so it never saw the report modals, the
     Lean viewer or anything else attached to body. */
  /* :not(svg *) keeps this out of artwork. SVG text is drawn in viewBox units
     and sized by a font-size ATTRIBUTE, so forcing 11 CSS px on it does not
     enlarge a label, it breaks the layout the viewBox was composed for -- the
     graph node cards overflowed their own boxes the first time this shipped
     without the exclusion. */
  [style*="font-size:7px"]:not(svg *), [style*="font-size: 7px"]:not(svg *),
  [style*="font-size:7.5px"]:not(svg *), [style*="font-size: 7.5px"]:not(svg *),
  [style*="font-size:8px"]:not(svg *), [style*="font-size: 8px"]:not(svg *),
  [style*="font-size:8.5px"]:not(svg *), [style*="font-size: 8.5px"]:not(svg *),
  [style*="font-size:9px"]:not(svg *), [style*="font-size: 9px"]:not(svg *),
  [style*="font-size:9.5px"]:not(svg *), [style*="font-size: 9.5px"]:not(svg *),
  [style*="font-size:10px"]:not(svg *), [style*="font-size: 10px"]:not(svg *),
  [style*="font-size:10.5px"]:not(svg *), [style*="font-size: 10.5px"]:not(svg *) { font-size: 11px !important; }
}

@media (max-width: 599px) {
  /* Phone repeats the same two groups one step larger and with !important,
     because several of these carry per-component phone rules from earlier
     audits that would otherwise win by source order. */
  .detail-badge, .detail-section-title, .detail-goal-state-label, .detail-ref-tag,
  .plg-breaks, .plg-conf,
  .journal-header, .journal-meta, .journal-badge, .journal-rss,
  .hb-title, .hb-lastgen, .hb-rss, .hb-card-date, .hb-card-session,
  .event-time, .event-branch, .event-type, .event-session-sep, .ev-meta-chip,
  .ev-dup-badge, .hypothesis-badge, .explain-level-tag, .feed-title-hint,
  .feed-ctx-title, .feed-ctx-pct, .thread-count, .thread-label,
  .gauge-age, .gauge-reset, .inv-age,
  .mreport-title, .mreport-updated, .mreport-section-title, .mreport-mission-label,
  .mreport-glance-label, .mreport-glance-sub, .mreport-drill-tag,
  .mreport-drill-secondary, .mreport-related-chip, .mreport-prose table th,
  .vz-fact-label, .vz-legend, .vz-foot, .vz-links,
  .hst-cap, .hst-chip, .hst-cm-head, .hst-cm-l, .hst-cm-side, .hst-cm-side span,
  .hst-step-n, .hst-step-c, .hst-step-d, .hst-layer-d, .hst-led-cnt,
  .rg-gap th, .rg-cut, .rg-term,
  .lean-meta-bar, .lean-outline-ns, .lean-outline-kind, .lean-outline-flag,
  .lean-anno-mark, .lean-anno-axiom, .lean-anno-tag, .lean-sorry-badge,
  .analytics-periods button, .analytics-stat-label,
  .intel-link, .legend-item, .detail-empty,
  .hardnow-stars, .hardnow-att, .hardnow-more, .pp-progress-pct, .pp-stat-sub { font-size: 12px !important; }

  .detail-content, .detail-meta, .detail-narrative, .detail-desc, .detail-dep,
  .detail-doc, .detail-ref, .detail-sorry-name, .detail-sorry-desc,
  .detail-goal-state-code, .millennium-box, .plg-analogy,
  .journal-content, .journal-content code, .journal-content pre,
  .journal-goal-short, .journal-empty,
  .hb-card-n, .hb-card-haiku, .hb-card-body, .hb-card-body pre,
  .hb-card-body h2, .hb-card-body h3, .hb-loading,
  .event-message, .event-target, .event-code, .explain-layer-body,
  .narrative-banner,
  .mreport-prose, .mreport-prose code, .mreport-prose table,
  .mreport-prose details summary, .mreport-hook, .mreport-mission,
  .mreport-refs, .mreport-drill-row, .mreport-drill-primary,
  .vz-domrow, .vz-exp-row,
  .hst-h, .hst-why, .hst-code, .hst-limits li, .hst-ask, .hst-layer-t, .hst-step-t,
  .rg-gap, .lean-outline-list, .lean-outline-filter, .lean-sorry-bar,
  .analytics-table table, .search-result-snippet, .sorry-item, .sorry-meta { font-size: 13px !important; }

  .detail-name, .hb-card-title, .journal-goal { font-size: 14px !important; }
  /* Inline styles carrying 9-11px sizes, wherever they are (report and viewer
     modals live outside #content, so the old catch-all could not see them). */
  [style*="font-size:9px"], [style*="font-size:10px"], [style*="font-size:11px"],
  [style*="font-size: 9px"], [style*="font-size: 10px"], [style*="font-size: 11px"] { font-size: 12px !important; }
}
`;
