// Base layout CSS — restored from pre-modular-split monolith
// These rules were lost during the ES module refactor (commit fac1cd9)
export const BASE_CSS = `
* { margin: 0; padding: 0; box-sizing: border-box; }
/* Touch devices have no physical keyboard, so "Press /" and the arrow/Enter/Esc
   hint rows are noise — hide them on coarse pointers. The command palette grows a
   visible × close button (cmdk-close) for the same reason. (mobile-audit [25]) */
@media (pointer: coarse) { .kbd-hint-line { display: none !important; } }
html { height: 100%; overflow: hidden; overscroll-behavior: none; }
body {
  background: var(--bg); color: var(--text);
  font-family: 'JetBrains Mono', 'SF Mono', 'Fira Code', monospace;
  height: 100vh; height: 100dvh; overflow: hidden; overscroll-behavior: none;
  display: flex; flex-direction: column;
}
#app-shell { display: flex; flex-direction: column; height: 100vh; height: 100dvh; overflow: hidden; }
#header { flex-shrink: 0; padding: 12px 20px 8px; overflow: hidden; }
#content { flex: 1; min-height: 0; overflow: hidden; padding: 0 20px; }
#footer { flex-shrink: 0; padding: 3px 20px 7px; margin-top: -2px; }
.nav-link {
  font-size: 12px; color: var(--text4); text-decoration: none;
  padding: 4px 12px; border-radius: 4px;
  display: inline-flex; align-items: center; justify-content: center;
  background: var(--bg2); border: 1px solid var(--border);
  cursor: pointer;
}
.nav-link:hover { color: var(--amber); border-color: var(--amber); }
.nav-link.active { color: var(--amber); border-color: var(--amber); background: color-mix(in srgb, var(--amber) 7%, transparent); }
.search-bar { display: flex; gap: 4px; align-items: center; }
.search-bar input { background: var(--bg2); border: 1px solid var(--border); border-radius: 4px; color: var(--text); font-family: inherit; font-size: 10px; padding: 4px 10px; width: 220px; min-width: 100px; outline: none; transition: border-color 0.2s; }
.search-bar input:focus { border-color: var(--amber); }
.search-bar input::placeholder { color: var(--text3); font-style: italic; }
.search-bar button { font-size: 16px; color: var(--text4); background: var(--bg2); border: 1px solid var(--border); border-radius: 4px; padding: 2px 10px; cursor: pointer; font-family: inherit; line-height: 1; }
.search-bar button:hover { color: var(--amber); border-color: var(--amber); }
.search-result-item { padding: 10px 12px; border-bottom: 1px solid var(--border); cursor: pointer; transition: background 0.15s; }
.search-result-item:hover { background: var(--bg2); }
.search-result-name { font-size: 12px; font-weight: 700; color: var(--heading-color); }
.search-result-file { font-size: 9px; color: var(--text3); margin-top: 2px; }
.search-result-snippet { font-size: 10px; color: var(--text2); margin-top: 6px; line-height: 1.5; max-height: 60px; overflow: hidden; padding: 6px 8px; background: var(--bg2); border-radius: 4px; border-left: 2px solid var(--border); white-space: pre-wrap; word-break: break-word; }
.search-result-score { font-size: 8px; color: var(--text3); margin-top: 3px; }
.search-clear-link { font-size: 9px; color: var(--amber); cursor: pointer; margin-left: 6px; }
.search-clear-link:hover { text-decoration: underline; }
@keyframes spark-in {
  0% { transform: scale(0); opacity: 0; }
  40% { transform: scale(1.3); opacity: 1; }
  60% { transform: scale(1); opacity: 1; }
  80% { transform: scale(1.1); opacity: 1; fill: var(--bg3); }
  100% { transform: scale(0); opacity: 0; }
}
.logo-spark-active .logo-spark { animation: spark-in 0.6s ease-out forwards; }
.logo-spark-active .logo-spark:nth-child(1) { animation-delay: 0s; }
.logo-spark-active .logo-spark:nth-child(2) { animation-delay: 0.15s; }
.logo-spark-active .logo-spark:nth-child(3) { animation-delay: 0.3s; }
.logo-spark-active .logo-spark:nth-child(4) { animation-delay: 0.45s; }
.pp-header { display: flex; align-items: flex-end; margin-bottom: 16px; flex-wrap: wrap; gap: 8px 16px; }
.pp-header h1 { font-size: 28px; font-weight: 700; color: var(--heading-color); letter-spacing: -0.03em; }
/* Proof Stories pill + popover (session 575) — collapses the milestone essay links */
.proof-stories-wrap { position: relative; align-self: center; display: inline-flex; margin-left: 6px; }
.proof-stories-pill { font: inherit; font-size: 10px; font-weight: 600; color: var(--amber); background: transparent; border: 1px solid color-mix(in srgb, var(--amber) 35%, transparent); border-radius: 999px; padding: 2px 9px; cursor: pointer; display: inline-flex; align-items: center; gap: 4px; line-height: 1.5; letter-spacing: 0.02em; transition: background .12s ease, border-color .12s ease; }
.proof-stories-pill:hover, .proof-stories-pill[aria-expanded="true"] { background: color-mix(in srgb, var(--amber) 12%, transparent); border-color: color-mix(in srgb, var(--amber) 60%, transparent); }
.proof-stories-pill .ps-caret { font-size: 8px; transition: transform .15s ease; }
.proof-stories-pill[aria-expanded="true"] .ps-caret { transform: rotate(180deg); }
/* Fixed (not absolute) so the menu escapes the #header { overflow:hidden }
   clip that was lopping off its lower half (s584). top/left are set from the
   pill's bounding rect by positionProofStories(); max-height + scroll is a
   belt-and-braces guard so the menu can never run off-frame even as more
   milestones are added. No scrim — the header reads through, undimmed. */
.proof-stories-popover { display: none; position: fixed; top: 0; left: 0; z-index: 160; min-width: 190px; max-height: calc(100vh - 16px); overflow-y: auto; background: var(--bg2); border: 1px solid var(--border3); border-radius: 8px; box-shadow: 0 14px 44px rgba(0,0,0,0.8); padding: 5px 0; }
.proof-stories-popover.open { display: block; }
.proof-story-link { display: block; padding: 7px 14px; font-size: 11px; font-weight: 600; color: var(--amber); text-decoration: none; white-space: nowrap; }
.proof-story-link:hover, .proof-story-link:focus { background: var(--bg2); outline: none; }
.pp-subtitle { font-size: 11px; color: var(--text4); margin-top: 0px; }
.pp-sync { font-size: 9px; color: var(--text3); }
.srht-link { color: var(--text4); text-decoration: none; transition: color 0.2s; }
.srht-link:hover { color: var(--amber); }
.claude-spinner { display: inline-block; width: 13px; text-align: center; font-weight: bold; line-height: 13px; vertical-align: middle; }
.pp-stats { display: flex; gap: 4px 8px; margin-top: 8px; align-items: baseline; flex-wrap: wrap; margin-left: 18px; }
.pp-stat { display: flex; align-items: baseline; gap: 4px; white-space: nowrap; flex-shrink: 0; }
.pp-stat-clickable { cursor: pointer; border-bottom: 1px dotted color-mix(in srgb, var(--text3) 55%, transparent); padding-bottom: 1px; transition: border-color .12s ease, background .12s ease; border-radius: 2px; padding: 0 3px 1px; margin: 0 -3px; }
.pp-stat-clickable:hover, .pp-stat-clickable:focus-visible { border-bottom-color: var(--amber); background: color-mix(in srgb, var(--amber) 8%, transparent); outline: none; }
.pp-stat-clickable:hover .pp-stat-value, .pp-stat-clickable:focus-visible .pp-stat-value { color: var(--amber); filter: none; }
.pp-stat-value { font-size: 14px; font-weight: 700; }
.pp-stat-label { font-size: 10px; color: var(--text2); text-transform: uppercase; letter-spacing: 0.04em; }
.pp-stat-sub { font-size: 10px; color: var(--text2); margin-left: 2px; }
.pp-stat-sep { color: var(--border); font-size: 9px; user-select: none; opacity: 0.28; margin: 0 -2px; }
/* Drawer group labels (s581): physics / integrity / narrative. On desktop the
   .pp-stats-extra wrapper is display:contents, so these flow inline and double as
   subtle dividers (the left border replaces the old | separators). */
.pp-stat-grouplabel { font-size: 8px; color: var(--text3); text-transform: uppercase; letter-spacing: 0.11em; opacity: 0.55; align-self: center; padding: 0 1px 0 7px; margin-left: 3px; border-left: 1px solid var(--border); user-select: none; white-space: nowrap; cursor: default; }
/* The full physics/integrity/narrative extra-metric set shows on every desktop
   route. (The s660 desktop-audit P2 subpage-compaction rule that hid these on
   non-Graph routes was reverted by request — the header stats are part of the
   project's self-referential identity and belong on all surfaces.) Mobile still
   collapses them behind the "more" tap-toggle via the rules in components.js. */
.pp-progress { display: flex; align-items: center; gap: 8px; }
.pp-progress-bar { width: 80px; height: 4px; background: var(--border); border-radius: 2px; overflow: hidden; }
.pp-progress-fill { height: 100%; border-radius: 2px; transition: width .3s; }
.pp-progress-pct { font-size: 10px; color: var(--text2); font-weight: 600; }
@keyframes node-pulse { 0%,100% { opacity: 0.3; } 50% { opacity: 0.7; } }
@keyframes proven-glow { 0%,100% { opacity: 0.35; } 50% { opacity: 1; } }
@keyframes node-spin-color { 0% { fill: #FF4444; } 17% { fill: #FF8822; } 33% { fill: #FFCC00; } 50% { fill: #22DD77; } 67% { fill: #3399FF; } 83% { fill: #AA55FF; } 100% { fill: #FF4444; } }
@keyframes rainbow-flow { 0%,100% { opacity: 0.7; } 50% { opacity: 1.0; } }

/* === Logo Tooltip === */
.logo-wrap { position: relative; cursor: pointer; flex-shrink: 0; color: light-dark(#111, #eee); }
@keyframes rainbow-border {
  0% { border-color: var(--red); }
  16% { border-color: var(--coral); }
  33% { border-color: var(--amber); }
  50% { border-color: var(--green); }
  66% { border-color: var(--blue); }
  83% { border-color: var(--purple); }
  100% { border-color: var(--red); }
}
@keyframes rainbow-border-subtle {
  0% { border-color: color-mix(in srgb, var(--red) 33%, transparent); }
  16% { border-color: color-mix(in srgb, var(--coral) 33%, transparent); }
  33% { border-color: color-mix(in srgb, var(--amber) 33%, transparent); }
  50% { border-color: color-mix(in srgb, var(--green) 33%, transparent); }
  66% { border-color: color-mix(in srgb, var(--blue) 33%, transparent); }
  83% { border-color: color-mix(in srgb, var(--purple) 33%, transparent); }
  100% { border-color: color-mix(in srgb, var(--red) 33%, transparent); }
}
.logo-tooltip {
  display: none; position: fixed; z-index: 1000;
  width: 520px; max-height: calc(100vh - 120px); overflow-y: auto;
  background: var(--bg1); border: 3px solid var(--amber); border-radius: 10px;
  padding: 20px 24px; font-size: 11.5px; line-height: 1.65; color: var(--text);
  box-shadow: var(--modal-shadow);
  animation: rainbow-border 12s linear infinite;
}
.logo-tooltip.visible { display: block; }
.logo-tooltip strong { color: var(--heading-color); }
.logo-tooltip p { margin-bottom: 12px; }
.logo-tooltip p:last-child { margin-bottom: 0; }
.tooltip-close { position: sticky; top: 0; float: right; font-size: 14px; color: var(--text3); cursor: pointer; background: var(--bg1); border: 2px solid var(--border3); border-radius: 50%; width: 28px; height: 28px; display: flex; align-items: center; justify-content: center; font-family: inherit; z-index: 1; line-height: 1; }
.tooltip-close:hover { color: var(--text); border-color: var(--text2); }
.strachey-wrap { position: relative; display: inline; cursor: pointer; }
.strachey-dots { color: var(--text3); letter-spacing: 2px; }
.strachey-dots:hover { color: var(--text2); }
.strachey-tooltip {
  display: none; position: fixed; z-index: 1000;
  width: 520px;
  background: var(--bg1); border: 3px solid var(--amber); border-radius: 10px;
  padding: 20px 24px; font-size: 11.5px; line-height: 1.65; color: var(--text);
  box-shadow: var(--modal-shadow);
  animation: rainbow-border 12s linear infinite;
  font-style: italic;
}
.strachey-tooltip.visible { display: block; }
.strachey-tooltip .strachey-attr { font-style: normal; margin-top: 12px; color: var(--text2); }
.strachey-tooltip .strachey-attr a { color: var(--text2); text-decoration: none; border-bottom: 1px solid var(--border); }
/* === Stickbug Speech Bubble === */
.stickbug-speech {
  position: absolute; bottom: calc(100% + 25px); right: 240px; z-index: 11;
  background: var(--bg1); color: var(--amber); border: 1px solid var(--amber);
  border-radius: 12px; padding: 6px 12px; font-size: 10px; font-weight: 600;
  text-decoration: none; white-space: nowrap; pointer-events: auto;
  box-shadow: 0 2px 8px rgba(0,0,0,0.4);
}
.stickbug-speech:hover { background: color-mix(in srgb, var(--warning-text) 13%, transparent); color: var(--amber); }
.stickbug-speech:hover::before { display: none; }
.stickbug-speech::before {
  content: ''; position: absolute; top: -6px; right: 20px;
  width: 0; height: 0; border-left: 6px solid transparent;
  border-right: 6px solid transparent; border-bottom: 6px solid var(--amber);
}

/* === Alffa Video Popup === */
.alffa-wrap { cursor: pointer; display: inline-flex; }
.alffa-video-popup {
  display: none; position: fixed; z-index: 1000;
  width: 533px; aspect-ratio: 4/3;
  background: var(--bg); border: 3px solid var(--amber); border-radius: 10px;
  overflow: hidden; box-shadow: var(--modal-shadow);
  animation: rainbow-border 12s linear infinite;
}
.alffa-video-popup.visible { display: block; }
#alffa-video-content, #wheeler-video-content { width: 100%; height: 100%; }
#alffa-video-content iframe, #wheeler-video-content iframe { width: 100%; height: 100%; border: none; }
.alffa-video-close {
  position: absolute; top: 8px; right: 8px; z-index: 1001;
  width: 30px; height: 30px; border-radius: 50%;
  background: var(--overlay-bg); border: 2px solid var(--text3); color: var(--text);
  font-size: 14px; display: flex; align-items: center; justify-content: center;
  cursor: pointer; line-height: 1;
}
.alffa-video-close:hover { border-color: var(--text); color: var(--heading-color); }

/* === Graph View CSS === */
.header { display: flex; justify-content: space-between; align-items: baseline; margin-bottom: 16px; }
h1 { font-size: 28px; font-weight: 700; color: var(--heading-color); letter-spacing: -0.03em; }
.subtitle { font-size: 11px; color: var(--text4); margin-top: 4px; }
.last-sync { font-size: 9px; color: var(--text3); margin-top: 4px; }

.stats { display: grid; grid-template-columns: repeat(6, 1fr); gap: 8px; margin-bottom: 20px; }
.stat { background: var(--bg1); border-radius: 6px; padding: 10px 8px; text-align: center; border: 1px solid var(--border); }
.stat-value { font-size: 22px; font-weight: 700; }
.stat-label { font-size: 10px; color: var(--text4); text-transform: uppercase; letter-spacing: 0.05em; margin-top: 2px; }

.main-3col { display: grid; grid-template-columns: 1fr 386px; gap: 12px; height: 100%; overflow: hidden; }
.right-sidebar { display: flex; flex-direction: column; gap: 12px; overflow-y: auto; min-height: 0; }
.lessons-panel { background: var(--bg1); border-radius: 8px; border: 1px solid var(--bg2); padding: 12px; overflow-y: auto; flex: 1; min-height: 0; }
.panel-title { font-size: 10px; color: var(--text3); font-weight: 600; text-transform: uppercase; letter-spacing: 0.06em; margin-bottom: 10px; border-bottom: 1px solid var(--border); padding-bottom: 6px; }
.graph-wrap { background: var(--bg1); border-radius: 8px; border: 1px solid var(--border); overflow: auto; -webkit-overflow-scrolling: touch; min-height: 0; contain: layout style; }
.graph-wrap::-webkit-scrollbar { width: 4px; height: 4px; }
.graph-wrap::-webkit-scrollbar-track { background: transparent; }
.graph-wrap::-webkit-scrollbar-thumb { background: var(--border); border-radius: 2px; }
.graph-wrap svg { width: 100%; min-width: 320px; display: block; }
/* Single-row layout:  [lens-icon (52x52)]  [Lens | Color | Filter | Overlay | Story]
   The search bar sits on a second line below #graph-controls. Total 2 lines. */
.graph-controls { display: flex; flex-direction: row; gap: 10px; align-items: center; padding: 5px 10px; border-bottom: 1px solid var(--border); background: linear-gradient(180deg, color-mix(in srgb, var(--bg2) 80%, transparent), var(--bg1)); position: sticky; top: 0; z-index: 5; }
.graph-controls-row { display: flex; flex-wrap: wrap; gap: 8px; align-items: center; flex: 1 1 auto; min-width: 0; }
.graph-controls button:hover { border-color: color-mix(in srgb, var(--text2) 35%, transparent) !important; background: color-mix(in srgb, var(--bg3) 70%, var(--bg2)) !important; }
.graph-controls select:hover { border-color: color-mix(in srgb, var(--text2) 35%, transparent); }
@media (max-width: 720px) { .graph-controls { padding: 4px 8px; gap: 8px; } .graph-controls-row { gap: 5px; } }
/* Lens icon — base color matches the sysmetrics widget (#a68ee7 violet).
   Per-COLOR-mode classes still override when the user picks a non-default
   palette, but the default + status mode read as the sysmetrics tint. */
.graph-wrap svg.lens-icon, svg.lens-icon { width: 52px !important; min-width: 0 !important; height: 52px !important; flex-shrink: 0; margin-right: 8px; color: #a68ee7; display: block; overflow: visible; filter: drop-shadow(0 0 4px color-mix(in srgb, currentColor 38%, transparent)); cursor: pointer; }
.lens-icon.color-status   { color: #a68ee7; }
.lens-icon.color-kind     { color: var(--cyan); }
.lens-icon.color-trust    { color: var(--blue, #4588e8); }
.lens-icon.color-heat     { color: var(--red); }
.lens-icon.color-recency  { color: var(--green); }
/* Body-shift: whole lens parallaxes a small amount toward cursor.
   Pupil-track: sits on top of body-shift and travels further, so the
   center symbol shows additional parallax depth relative to the body. */
.lens-icon .lens-body-shift     { transition: transform 140ms cubic-bezier(.2,.7,.3,1); }
.lens-icon .lens-pupil-track    { transition: transform 90ms cubic-bezier(.2,.7,.3,1); }
.lens-icon .lens-pupil-breathe  { transform-origin: 16px 16px; transform-box: view-box; animation: lens-breathe 3.6s ease-in-out infinite; }
.lens-icon .lens-glint          { animation: lens-glint 4.2s ease-in-out infinite; }
.lens-icon .lens-iris-fill      { animation: lens-iris-fill 3.6s ease-in-out infinite; }
.lens-icon.has-filter .lens-aperture-blades { stroke-dasharray: 1.6 1.1; }
.lens-icon.has-filter .lens-filter-dot { fill: var(--green); opacity: 0.95; animation: lens-filter-pulse 1.6s ease-in-out infinite; }
.lens-icon .lens-filter-dot { fill: currentColor; opacity: 0; transition: opacity 200ms; }
@keyframes lens-breathe       { 0%, 100% { transform: scale(1); } 50% { transform: scale(0.82); } }
@keyframes lens-iris-fill     { 0%, 100% { opacity: 0.20; } 50% { opacity: 0.45; } }
@keyframes lens-glint         { 0%, 80%, 100% { opacity: 0.85; } 40% { opacity: 0.30; } }
@keyframes lens-filter-pulse  { 0%, 100% { opacity: 0.95; } 50% { opacity: 0.45; } }
@media (prefers-reduced-motion: reduce) {
  .lens-icon .lens-pupil-breathe, .lens-icon .lens-glint, .lens-icon .lens-iris-fill, .lens-icon .lens-filter-dot { animation: none; }
  .lens-icon .lens-pupil-track, .lens-icon .lens-body-shift { transition: none; }
}
.detail-panel { background: var(--bg1); border-radius: 8px; border: 1px solid var(--border); flex-shrink: 0; overflow-y: auto; max-height: 100%; }
.sidebar-mascot { position: fixed; bottom: 32px; right: 0; width: 386px; pointer-events: none; z-index: 0; display: flex; justify-content: center; }
.sidebar-mascot svg { width: 160%; max-width: none; display: block; height: auto; opacity: 0.85; }
.detail-panel::-webkit-scrollbar { width: 4px; }
.detail-panel::-webkit-scrollbar-track { background: transparent; }
.detail-panel::-webkit-scrollbar-thumb { background: var(--border3); border-radius: 2px; }
.detail-empty { padding: 16px; color: var(--text3); font-size: 10px; text-align: center; font-style: italic; height: 100%; display: flex; align-items: center; justify-content: center; }

/* Detail panel — unified type scale: 13px name, 10px body, 8px labels */
.detail-content { padding: 12px; font-size: 10px; color: var(--text); line-height: 1.5; }
.detail-content a { color: var(--amber); text-decoration: none; }
.detail-content a:hover { text-decoration: underline; }

/* Header: icon + name + phase badge on one line */
.detail-header { display: flex; align-items: baseline; gap: 6px; margin-bottom: 6px; }
.detail-header-icon { font-size: 13px; flex-shrink: 0; }
.detail-name { font-size: 13px; font-weight: 700; color: var(--heading-color); flex: 1; }
.detail-badge { font-size: 8px; padding: 2px 5px; border-radius: 3px; font-weight: 600; letter-spacing: 0.03em; flex-shrink: 0; }

/* Meta: status, difficulty, sorrys, file — all inline */
.detail-meta { display: flex; flex-wrap: wrap; gap: 8px; color: var(--text3); font-size: 10px; margin-bottom: 8px; }
.detail-meta .v { color: var(--text); }

/* Integrity bar: thin 4px strip, no labels */
.detail-integrity { height: 4px; background: var(--bg2); border-radius: 2px; overflow: hidden; margin-bottom: 8px; }
.detail-integrity-fill { height: 100%; border-radius: 2px; transition: width 0.3s; }

/* Sections: one consistent title style */
.detail-section { margin-bottom: 10px; }
.detail-section-title { font-size: 8px; font-weight: 600; text-transform: uppercase; letter-spacing: 0.06em; color: var(--text3); margin-bottom: 4px; }

/* Narrative: primary prose block with subtle left border */
.detail-narrative { font-size: 10px; line-height: 1.6; color: var(--text); padding: 8px 10px; border-left: 2px solid var(--border3); margin-bottom: 8px; }

/* Plain-Language Gloss (PLG) — shared by the live-feed event card (ppPlainCard)
   and the node-inspect card (sec_plain). An everyday-objects analogy + a
   confidence badge whose colour tracks the band (mirrors plg_lib CONFIDENCE_BANDS).
   Theme-aware: inline metaphor SVGs use stroke="currentColor" + CSS-var accents,
   so they recolour for light/dark with no JS. docs/PLAIN-LANGUAGE-PROTOCOL.md. */
.plg-card { display: flex; flex-wrap: wrap; align-items: center; gap: 5px 8px; margin: 6px 0 8px; padding: 7px 9px; background: var(--bg2); border: 1px solid var(--border); border-left: 3px solid var(--cyan); border-radius: 5px; }
.plg-svg { flex: 0 0 auto; width: 44px; height: 44px; color: var(--purple); }
.plg-svg svg { width: 44px; height: 44px; display: block; overflow: visible; }
.plg-analogy { flex: 1 1 180px; font-size: 10.5px; line-height: 1.55; color: var(--text2); }
.plg-analogy strong { color: var(--text); font-weight: 600; }
.plg-analogy code { font-size: 0.9em; }
.plg-conf { flex: 0 0 auto; font-size: 8.5px; font-weight: 600; padding: 1px 6px; border-radius: 999px; border: 1px solid currentColor; white-space: nowrap; }
.plg-conf-faithful { color: var(--green); }
.plg-conf-good { color: var(--cyan); }
.plg-conf-lossy { color: var(--amber); }
.plg-conf-mnemonic { color: var(--red); }
.plg-breaks { flex: 1 1 100%; font-size: 9px; font-style: italic; color: var(--text3); margin-top: 1px; }

/* Description: secondary muted prose */
.detail-desc { font-size: 10px; line-height: 1.6; color: var(--text2); margin-bottom: 8px; }

/* Dependencies: compact clickable lists */
.detail-dep { font-size: 10px; color: var(--text2); display: flex; align-items: center; gap: 4px; padding: 1px 0; }
.detail-dep a { color: var(--text2); text-decoration: none; }
.detail-dep a:hover { color: var(--amber); }

/* Sorry items: compact, name + desc only */
.detail-sorry { padding: 3px 0; border-bottom: 1px solid var(--border); }
.detail-sorry:last-child { border-bottom: none; }
.detail-sorry-name { font-size: 10px; color: var(--text); font-weight: 600; }
.detail-sorry-desc { font-size: 10px; color: var(--text3); margin-top: 1px; }
.detail-goal-state { margin-top: 4px; }
.detail-goal-state-label { font-size: 8px; font-weight: 600; text-transform: uppercase; letter-spacing: 0.06em; color: var(--cyan); margin-bottom: 2px; }
.detail-goal-state-code { font-family: 'Berkeley Mono', 'JetBrains Mono', monospace; font-size: 10px; line-height: 1.5; color: var(--text); background: var(--bg); border-left: 3px solid var(--cyan); padding: 6px 10px; margin: 0; white-space: pre-wrap; word-break: break-all; max-height: 160px; overflow-y: auto; border-radius: 0 4px 4px 0; }

/* References: small type tags */
.detail-ref { display: flex; align-items: baseline; gap: 5px; padding: 2px 0; font-size: 10px; }
.detail-ref-tag { font-size: 8px; padding: 1px 4px; border-radius: 2px; font-weight: 600; text-transform: uppercase; letter-spacing: 0.02em; flex-shrink: 0; color: var(--text3); background: var(--bg2); }

/* Documentation prose */
.detail-doc { font-size: 10px; line-height: 1.6; color: var(--text); }

/* Millennium special box */
.millennium-box { margin-top: 8px; padding: 8px 10px; border-radius: 4px; background: color-mix(in srgb, var(--pink) 7%, transparent); border: 1px solid color-mix(in srgb, var(--pink) 15%, transparent); font-size: 10px; color: light-dark(#802d48, #cf6a86); line-height: 1.5; }

.legend { display: flex; gap: 14px; flex-wrap: wrap; margin-top: 12px; margin-bottom: 4px; justify-content: center; padding: 0 16px; }
.legend-item { display: flex; align-items: center; gap: 4px; font-size: 10px; color: var(--text3); }
.legend-dot { width: 7px; height: 7px; border-radius: 50%; display: inline-block; }
.legend-ms { width: 12px; height: 7px; border-radius: 2px; border: 1px dashed color-mix(in srgb, var(--pink) 53%, transparent); display: inline-block; }

.critical-path { margin-top: 16px; }
.cp-title { font-size: 10px; color: var(--text3); font-weight: 600; text-transform: uppercase; letter-spacing: 0.08em; margin-bottom: 8px; }
.cp-items { display: flex; gap: 2px; align-items: center; flex-wrap: wrap; }
.cp-node { font-size: 9px; padding: 3px 6px; border-radius: 3px; font-weight: 600; white-space: nowrap; }
.cp-arrow { color: var(--border3); font-size: 10px; }

.modal-overlay { display:none; position:fixed; top:0; left:0; width:100%; height:100%; background:var(--overlay-bg); z-index:200; align-items:center; justify-content:center; }
.modal-content { background:var(--bg1); border:2px solid var(--border3); border-radius:10px; width:90%; max-width:800px; max-height:85vh; overflow-y:auto; padding:20px; position:relative; animation: rainbow-border-subtle 12s linear infinite; }
.modal-close { position:sticky; top:0; float:right; font-size:16px; color:var(--text3); cursor:pointer; background:var(--bg1); border:2px solid var(--border3); border-radius:50%; width:30px; height:30px; display:flex; align-items:center; justify-content:center; z-index:2; font-family:inherit; line-height:1; }
.modal-close:hover { color:var(--text); border-color:var(--text2); }

/* Wide metric-report modal — near-viewport technical report */
.modal-content.modal-content-report { max-width: min(95vw, 1400px); max-height: 92vh; width: 95%; padding: 0; }
.modal-content.modal-content-report .modal-close.mreport-close { position: absolute; top: 14px; right: 14px; float: none; }
.mreport { display: grid; grid-template-columns: minmax(0, 2.2fr) minmax(300px, 1fr); gap: 24px; padding: 26px 30px 28px; }
@media (max-width: 760px) { .mreport { grid-template-columns: 1fr; gap: 18px; padding: 20px 18px 22px; } .mreport-aside { border-left: none; border-top: 1px solid var(--border); padding-left: 0; padding-top: 18px; } }
.mreport-main { min-width: 0; }
.mreport-aside { min-width: 0; border-left: 1px solid var(--border); padding-left: 22px; }
.mreport-header { display: flex; flex-direction: column; gap: 4px; padding-bottom: 16px; border-bottom: 1px solid var(--border); margin-bottom: 18px; padding-right: 48px; }
.mreport-title { font-size: 10px; font-weight: 700; color: var(--text3); letter-spacing: 0.10em; text-transform: uppercase; }
.mreport-value { font-size: 52px; font-weight: 700; line-height: 1.0; font-variant-numeric: tabular-nums; color: var(--text); margin-top: 8px; letter-spacing: -0.01em; }
.mreport-value .mreport-unit { font-size: 18px; color: var(--text3); font-weight: 500; margin-left: 10px; letter-spacing: 0.04em; text-transform: uppercase; }
.mreport-subtitle { font-size: 12px; color: var(--text2); line-height: 1.6; max-width: 76ch; margin-top: 10px; }
.mreport-subtitle strong { color: var(--text); font-weight: 600; }
.mreport-updated { font-size: 9px; color: var(--text3); margin-top: 8px; letter-spacing: 0.06em; text-transform: uppercase; opacity: 0.85; }
.mreport-section { margin-bottom: 22px; }
.mreport-section:last-child { margin-bottom: 0; }
.mreport-section-title { font-size: 9px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.10em; color: var(--text3); margin-bottom: 10px; padding-bottom: 4px; position: relative; }
.mreport-section-title::after { content: ""; position: absolute; left: 0; bottom: 0; width: 24px; height: 1px; background: currentColor; opacity: 0.6; }
.mreport-hook { font-size: 12.5px; line-height: 1.65; color: var(--text); background: color-mix(in srgb, var(--amber) 5%, transparent); border-left: 3px solid var(--amber); padding: 12px 16px; margin: 0 0 22px; border-radius: 0 4px 4px 0; max-width: 76ch; }
.mreport-hook strong { color: var(--text); font-weight: 700; }
.mreport-hook code { color: var(--green); background: var(--bg2); padding: 1px 5px; border-radius: 3px; font-size: 11px; font-family: inherit; }
.mreport-hook em { color: var(--text); font-style: normal; border-bottom: 1px dotted color-mix(in srgb, var(--text) 35%, transparent); padding-bottom: 1px; }
.mreport-hook a { color: var(--amber); text-decoration: none; border-bottom: 1px dotted var(--amber); }
.mreport-hook a:hover { color: var(--text); border-bottom-color: var(--text); }
.mreport-mission { display: flex; align-items: center; flex-wrap: wrap; gap: 6px; margin: 10px 0 2px; font-size: 10px; }
.mreport-mission-label { color: var(--text3); text-transform: uppercase; letter-spacing: 0.08em; font-size: 9px; }
.mreport-mission-chip { border: 1px solid; border-radius: 10px; padding: 1px 8px; font-weight: 600; }
.mreport-mission-note { color: var(--text2); flex-basis: 100%; line-height: 1.5; }
.mreport-prose { font-size: 11.5px; line-height: 1.7; color: var(--text); }
.mreport-prose p { margin: 0; max-width: 78ch; }
.mreport-prose p + p { margin-top: 10px; }
.mreport-prose p + table, .mreport-prose table + p { margin-top: 10px; }
.mreport-prose code { color: var(--green); background: var(--bg2); padding: 1px 5px; border-radius: 3px; font-size: 10.5px; font-family: inherit; }
.mreport-prose strong { color: var(--text); font-weight: 700; }
.mreport-prose a { color: var(--amber); text-decoration: none; border-bottom: 1px dotted color-mix(in srgb, var(--amber) 50%, transparent); }
.mreport-prose a:hover { border-bottom-color: var(--amber); }
.mreport-formula { background: var(--bg); border: 1px solid var(--border); border-left: 3px solid var(--cyan); border-radius: 4px; padding: 12px 14px; font-family: inherit; font-size: 11px; line-height: 1.7; white-space: pre-wrap; color: var(--text); overflow-x: auto; }
.mreport-formula-display { font-size: 12.5px; color: var(--text); margin-bottom: 10px; padding-bottom: 8px; border-bottom: 1px dashed color-mix(in srgb, var(--border) 80%, transparent); letter-spacing: 0.01em; }
.mreport-formula-display sub, .mreport-formula-display sup { font-size: 9.5px; color: var(--text3); }
.mreport-formula-code { color: var(--text2); font-size: 10.5px; }
.mreport-glance { display: grid; grid-template-columns: repeat(auto-fit, minmax(120px, 1fr)); gap: 8px; margin-bottom: 18px; }
.mreport-glance-card { background: var(--bg2); border: 1px solid var(--border); border-left: 3px solid var(--purple); border-radius: 4px; padding: 10px 12px; transition: border-color 0.15s ease, transform 0.15s ease; }
.mreport-glance-card:hover { border-color: color-mix(in srgb, var(--text2) 30%, var(--border)); }
.mreport-glance-val { font-size: 20px; font-weight: 700; line-height: 1.1; font-variant-numeric: tabular-nums; color: var(--text); letter-spacing: -0.005em; }
.mreport-glance-label { font-size: 9px; color: var(--text3); text-transform: uppercase; letter-spacing: 0.06em; margin-top: 4px; font-weight: 600; }
.mreport-glance-sub { font-size: 9.5px; color: var(--text3); margin-top: 3px; opacity: 0.85; line-height: 1.4; }
.mreport-trend { margin-bottom: 18px; }
.mreport-trend svg { width: 100%; height: auto; display: block; }
.mreport-drill { max-height: 48vh; overflow-y: auto; padding-right: 4px; }
.mreport-drill::-webkit-scrollbar { width: 6px; }
.mreport-drill::-webkit-scrollbar-thumb { background: var(--border3); border-radius: 3px; }
.mreport-drill-row { display: grid; grid-template-columns: auto minmax(0, 1fr) auto; gap: 10px; padding: 7px 4px; border-bottom: 1px solid color-mix(in srgb, var(--border) 50%, transparent); font-size: 10.5px; align-items: baseline; cursor: pointer; transition: background 0.12s ease; }
.mreport-drill-row:last-child { border-bottom: none; }
.mreport-drill-row:hover { background: color-mix(in srgb, var(--bg2) 80%, transparent); }
.mreport-drill-tag { font-size: 8px; padding: 2px 7px; border-radius: 3px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.05em; color: var(--bg1); white-space: nowrap; line-height: 1.4; }
.mreport-drill-primary { color: var(--text); overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.mreport-drill-primary code { color: var(--text); background: none; padding: 0; font-size: 10.5px; font-family: inherit; }
.mreport-drill-secondary { color: var(--text3); font-size: 9.5px; text-align: right; white-space: nowrap; font-variant-numeric: tabular-nums; }
.mreport-drill-empty { font-size: 10.5px; color: var(--text3); font-style: italic; padding: 8px 4px; }
.mreport-refs { font-size: 10.5px; color: var(--text3); line-height: 1.8; }
.mreport-refs > div { display: flex; gap: 8px; align-items: baseline; padding: 2px 0; }
.mreport-refs > div::before { content: "\\203A"; color: var(--text3); opacity: 0.5; flex-shrink: 0; }
.mreport-refs code { color: var(--amber); background: none; padding: 0; font-family: inherit; font-size: 10.5px; }
.mreport-refs a { color: var(--amber); text-decoration: none; }
.mreport-refs a:hover { text-decoration: underline; }
.mreport-related { display: flex; flex-wrap: wrap; gap: 6px; }
.mreport-related-chip { font-size: 9.5px; padding: 5px 12px; border: 1px solid var(--border); border-radius: 14px; color: var(--text2); cursor: pointer; user-select: none; background: none; font-family: inherit; transition: all 0.15s ease; letter-spacing: 0.02em; }
.mreport-related-chip:hover { border-color: var(--amber); color: var(--amber); background: color-mix(in srgb, var(--amber) 8%, transparent); }
.mreport-prose table { font-size: 10.5px; border-collapse: collapse; width: 100%; }
.mreport-prose table th { font-weight: 700; color: var(--text3); text-transform: uppercase; letter-spacing: 0.04em; font-size: 9px; padding: 6px 0; border-bottom: 1px solid var(--border); }
.mreport-prose table td { padding: 5px 0; border-bottom: 1px solid color-mix(in srgb, var(--border) 50%, transparent); }
.mreport-prose details { margin-top: 10px; }
.mreport-prose details summary { font-size: 11px; color: var(--text2); cursor: pointer; padding: 4px 0; user-select: none; }
.mreport-prose details summary:hover { color: var(--text); }
.mreport-prose details[open] summary { color: var(--text); margin-bottom: 6px; }
.lean-copy { font-size:12px; color:var(--text3); cursor:pointer; background:none; border:1px solid var(--border); padding:2px 6px; border-radius:3px; font-family:inherit; }
.lean-copy:hover { color:var(--green); border-color:var(--green); }
.lean-modal-content { max-width:1100px !important; }
#lean-file-body pre { background:var(--bg2) !important; border-radius:6px; padding:0; overflow-x:auto; color:var(--text) !important; }
#lean-file-body code { background:none !important; }
#lean-file-body .shiki { background:var(--bg2) !important; }
.phase-title-link:hover text { opacity:0.8; }
.phase-title-link:hover rect { opacity:1 !important; }
.lean-source { white-space:pre-wrap !important; word-break:break-word; overflow-x:auto; }
.lean-source pre { white-space:pre-wrap !important; word-break:break-word; }
.lean-source .shiki .comment, .lean-source span[style*="color:#6A737D"], .lean-source span[style*="color: #6A737D"] { color:#8b949e !important; }
.lean-file-header { display:flex; justify-content:space-between; align-items:center; margin-bottom:10px; padding-right:30px; }
.lean-toolbar { position:sticky; top:0; z-index:3; background:var(--bg1); padding:6px 0 8px; display:flex; align-items:center; justify-content:space-between; gap:8px; border-bottom:1px solid var(--border); margin-bottom:8px; flex-wrap:wrap; }
.lean-title { font-size:12px; color:var(--amber); font-weight:600; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; min-width:0; }
.lean-toolbar-controls { display:flex; align-items:center; gap:6px; flex-shrink:0; }
.lean-search { font-size:11px; padding:3px 8px; border:1px solid var(--border); background:var(--bg2); color:var(--text); border-radius:3px; width:160px; font-family:inherit; outline:none; }
.lean-search:focus { border-color:var(--blue); }
.lean-search-count { font-size:10px; color:var(--text3); min-width:40px; }
.lean-tool-btn { font-size:11px; color:var(--text3); cursor:pointer; background:none; border:1px solid var(--border); padding:2px 6px; border-radius:3px; font-family:inherit; }
.lean-tool-btn:hover { color:var(--text); border-color:var(--text2); }
.lean-sorry-bar { display:none; padding:6px 10px; margin-bottom:8px; border-radius:4px; background:var(--bg2); border:1px solid var(--border); font-size:10px; color:var(--text3); }
.lean-sorry-bar.has-sorrys { display:flex; flex-wrap:wrap; gap:4px; align-items:center; }
.lean-sorry-badge { display:inline-flex; align-items:center; gap:3px; padding:2px 7px; border-radius:10px; font-size:9px; cursor:pointer; border:1px solid; transition:opacity 0.15s; }
.lean-sorry-badge:hover { opacity:0.8; }
.lean-sorry-badge.status-done { color:var(--green); border-color:var(--green); background:rgba(63,185,80,0.08); }
.lean-sorry-badge.status-open { color:var(--amber); border-color:var(--amber); background:rgba(227,179,65,0.08); }
.lean-sorry-badge.status-ready { color:var(--blue); border-color:var(--blue); background:rgba(69,136,232,0.08); }
.lean-sorry-badge.status-blocked { color:var(--red); border-color:var(--red); background:rgba(248,81,73,0.08); }
.lean-sorry-badge.status-stuck { color:var(--red); border-color:var(--red); background:rgba(248,81,73,0.08); }
.lean-line { display:flex; min-height:1.6em; }
.lean-line:hover { background:rgba(255,255,255,0.03); }
.lean-line-num { display:inline-block; min-width:3.5em; padding:0 8px 0 12px; text-align:right; color:var(--text3); opacity:0.4; user-select:none; flex-shrink:0; cursor:pointer; font-size:inherit; }
.lean-line-num:hover { opacity:0.8; color:var(--amber); }
.lean-line-content { flex:1; min-width:0; padding-right:12px; }
.lean-line.sorry-line { background:rgba(227,179,65,0.06); border-left:2px solid var(--amber); }
.lean-line.sorry-line-done { background:rgba(63,185,80,0.04); border-left:2px solid var(--green); }
.lean-line.search-match { background:rgba(227,179,65,0.15); }
.lean-line.search-current { background:rgba(69,136,232,0.2); }
.lean-line-annotation { display:inline-flex; align-items:center; gap:4px; float:right; margin-left:8px; }

/* Source viewer layout: the modal becomes a flex column so the toolbar, sorry
   bar and meta bar stay put while the outline rail and the source scroll
   independently. Scoped to .lean-modal-content so no other modal changes. */
.lean-modal-content { display:flex; flex-direction:column; overflow:hidden !important; height:85vh; padding-bottom:0 !important; }
.lean-split { display:flex; flex:1 1 auto; min-height:0; gap:10px; }
.lean-modal-content .lean-source { flex:1 1 auto; min-width:0; overflow:auto; padding-bottom:16px; }
.lean-modal-content .lean-toolbar { position:static; margin-bottom:6px; }
.lean-nav { display:flex; align-items:center; gap:4px; flex-shrink:0; }
.lean-tool-btn[disabled] { opacity:0.3; cursor:default; }
.lean-tool-btn[aria-pressed="true"] { color:var(--amber); border-color:var(--amber); }

/* Declaration outline rail. 8k declarations live in 342 files, several over a
   thousand lines; Ctrl+F was previously the only way to find one. */
.lean-outline { flex:0 0 210px; width:210px; min-width:0; overflow:hidden; display:flex; flex-direction:column; min-height:0; border-right:1px solid var(--border); padding-right:8px; }
.lean-outline[hidden] { display:none; }
.lean-outline-filter { font-size:10px; padding:3px 6px; margin-bottom:6px; border:1px solid var(--border); background:var(--bg2); color:var(--text); border-radius:3px; font-family:inherit; outline:none; }
.lean-outline-filter:focus { border-color:var(--blue); }
.lean-outline-list { overflow:auto; flex:1 1 auto; font-size:10px; line-height:1.5; }
.lean-outline-ns { color:var(--text3); font-size:9px; padding:6px 4px 2px; letter-spacing:0.03em; text-transform:uppercase; position:sticky; top:0; background:var(--bg1); }
.lean-outline-item { display:flex; align-items:baseline; gap:5px; padding:2px 4px; border-radius:3px; cursor:pointer; color:var(--text2); }
.lean-outline-item:hover { background:var(--bg2); color:var(--text); }
.lean-outline-item.is-current { background:rgba(69,136,232,0.16); color:var(--text); }
.lean-outline-kind { flex:0 0 auto; font-size:8px; opacity:0.75; width:2.4em; text-transform:uppercase; letter-spacing:0.02em; }
.lean-outline-name { flex:1 1 auto; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
.lean-outline-item .lean-outline-kind.k-axiom { color:var(--red); opacity:1; }
.lean-outline-item .lean-outline-kind.k-theorem, .lean-outline-item .lean-outline-kind.k-lemma { color:var(--green); }
.lean-outline-item .lean-outline-kind.k-def, .lean-outline-item .lean-outline-kind.k-abbrev { color:var(--blue); }
.lean-outline-flag { flex:0 0 auto; font-size:8px; padding:0 4px; border-radius:6px; }
.lean-outline-flag.f-sorry { color:var(--amber); background:rgba(227,179,65,0.14); }
.lean-outline-flag.f-mark { color:var(--red); background:rgba(248,81,73,0.13); }
.lean-outline-empty { color:var(--text3); padding:8px 4px; font-size:9px; }

/* Meta bar: what this module rests on and who rests on it. */
.lean-meta-bar { display:none; padding:5px 10px; margin-bottom:8px; border-radius:4px; background:var(--bg2); border:1px solid var(--border); font-size:9px; color:var(--text3); }
.lean-meta-bar.has-meta { display:flex; flex-wrap:wrap; gap:5px; align-items:center; }
.lean-meta-chip { display:inline-flex; align-items:center; gap:4px; padding:2px 7px; border-radius:10px; border:1px solid var(--border); background:var(--bg1); }
.lean-meta-chip.clickable { cursor:pointer; }
.lean-meta-chip.clickable:hover { border-color:var(--text2); color:var(--text2); }
.lean-meta-chip.ax-clean { color:var(--green); border-color:rgba(63,185,80,0.4); }
.lean-meta-chip.ax-warn { color:var(--red); border-color:rgba(248,81,73,0.4); }
.lean-meta-chip.detector { color:var(--red); border-color:rgba(248,81,73,0.4); }

/* Honest-count detector marks. The four reports already carry file+line; the
   viewer used to show only the sorry dimension of a five-dimension framework. */
.lean-line.mark-line { box-shadow:inset 2px 0 0 var(--red); }
.lean-anno-mark { font-size:8px; padding:1px 5px; border-radius:8px; font-weight:600; letter-spacing:0.03em; color:var(--red); background:rgba(248,81,73,0.13); cursor:help; }
.lean-anno-axiom { font-size:8px; padding:1px 5px; border-radius:8px; font-weight:600; letter-spacing:0.03em; cursor:help; }
.lean-anno-axiom.lvl-low { color:var(--green); background:rgba(63,185,80,0.12); }
.lean-anno-axiom.lvl-mid { color:var(--amber); background:rgba(227,179,65,0.12); }
.lean-anno-axiom.lvl-high { color:var(--red); background:rgba(248,81,73,0.13); }

/* Selected line range (shift-click extends; the URL carries #L10-L25). */
.lean-line.range-sel { background:rgba(88,166,255,0.13); }
.lean-source.nowrap .lean-line-content { white-space:pre; overflow:visible; }
.lean-source.nowrap { white-space:normal !important; }
.lean-source.nowrap .lean-lines { min-width:max-content; }
.lean-anno-tag { font-size:8px; padding:1px 5px; border-radius:8px; font-weight:600; text-transform:uppercase; letter-spacing:0.03em; }
.lean-anno-tag.difficulty-trivial { color:#3fb950; background:rgba(63,185,80,0.12); }
.lean-anno-tag.difficulty-easy { color:#58a6ff; background:rgba(88,166,255,0.12); }
.lean-anno-tag.difficulty-medium { color:var(--amber); background:rgba(227,179,65,0.12); }
.lean-anno-tag.difficulty-hard { color:#f85149; background:rgba(248,81,73,0.12); }
.lean-anno-tag.difficulty-very-hard { color:#f85149; background:rgba(248,81,73,0.18); }
.lean-anno-tag.difficulty-millennium { color:#bc8cff; background:rgba(188,140,255,0.15); }
.lean-import-link { color:var(--amber) !important; text-decoration:underline; cursor:pointer; }
.lean-import-link:hover { color:var(--green) !important; }
.lean-mathlib-link { color:var(--blue) !important; text-decoration:underline; cursor:pointer; }
.lean-mathlib-link:hover { color:var(--green) !important; }
.lean-decl-link { color:var(--green) !important; cursor:pointer; text-decoration:underline dotted; text-underline-offset:2px; }
.lean-decl-link:hover { text-decoration:underline solid; }
.lean-ref-link { color:var(--blue) !important; text-decoration:underline; cursor:pointer; }
.lean-sorry-tooltip { position:absolute; z-index:10; background:var(--bg1); border:1px solid var(--border3); border-radius:6px; padding:8px 12px; font-size:10px; max-width:320px; box-shadow:0 4px 12px rgba(0,0,0,0.3); pointer-events:auto; }
.lean-sorry-tooltip .tt-name { color:var(--amber); font-weight:600; margin-bottom:4px; }
.lean-sorry-tooltip .tt-row { color:var(--text3); margin:2px 0; }
.lean-sorry-tooltip .tt-row b { color:var(--text2); font-weight:600; }
.modal-body { font-size:11px; color:var(--text-dim); line-height:1.7; white-space:pre-wrap; }
.modal-body h1,.modal-body h2,.modal-body h3 { color:var(--heading-color); margin:12px 0 4px; }
#wheeler-essay-modal .modal-body { white-space:normal; }
#privacy-modal .modal-body { white-space:normal; }
#analytics-modal .modal-body { white-space:normal; }
#analytics-modal .modal-content { max-width:820px; }
.analytics-chart canvas { height:140px; }
.analytics-periods { display:flex; gap:4px; margin-bottom:14px; }
.analytics-periods button { font-size:9px; padding:3px 10px; border:1px solid var(--border); background:transparent; color:var(--text3); border-radius:3px; cursor:pointer; font-family:inherit; }
.analytics-periods button.active { border-color:var(--blue); color:var(--blue); background:rgba(69,136,232,0.1); }
.analytics-summary { display:flex; gap:16px; flex-wrap:wrap; margin-bottom:16px; }
.analytics-stat { background:var(--bg1); border:1px solid var(--border); border-radius:6px; padding:10px 14px; min-width:100px; }
.analytics-stat-val { font-size:18px; font-weight:700; color:var(--heading-color); }
.analytics-stat-label { font-size:9px; color:var(--text3); text-transform:uppercase; letter-spacing:0.05em; margin-top:2px; }
.analytics-chart { margin-bottom:16px; }
.analytics-chart canvas { width:100%; height:120px; display:block; }
.analytics-grid { display:grid; grid-template-columns:1fr 1fr; gap:12px; }
.analytics-table { width:100%; }
.analytics-table-title { font-size:10px; font-weight:600; color:var(--blue); text-transform:uppercase; letter-spacing:0.05em; margin-bottom:6px; }
.analytics-table table { width:100%; border-collapse:collapse; font-size:10px; }
.analytics-table td { padding:3px 0; border-bottom:1px solid var(--border); color:var(--text-dim); }
.analytics-table td:last-child { text-align:right; font-variant-numeric:tabular-nums; color:var(--text-bright); font-weight:600; }
.analytics-bar { display:inline-block; height:3px; background:var(--blue); border-radius:1px; margin-right:6px; vertical-align:middle; opacity:0.6; }
#wheeler-essay-modal h2 { margin:0 0 2px; }
#wheeler-essay-modal h3 { margin:0 0 4px; }
#wheeler-essay-modal p { margin:0 0 8px; }
#wheeler-essay-modal ol { margin-top:0; }
.modal-body code { color:var(--green); background:var(--bg2); padding:1px 4px; border-radius:2px; }

/* Claude.Nature.md modal: section + heartbeat cards */
#claude-nature-body { white-space: normal; }
#claude-nature-body .cn-section { background: var(--bg1); border: 1px solid var(--border); border-radius: 4px; padding: 12px 16px; margin: 0 0 14px; }
#claude-nature-body .cn-section > h2 { color: var(--cyan); font-size: 13px; font-weight: 700; margin: 0 0 8px; padding-bottom: 6px; border-bottom: 1px solid var(--border); letter-spacing: 0.02em; }
#claude-nature-body .cn-section > h3 { color: var(--text); font-size: 12px; font-weight: 700; margin: 12px 0 4px; }
#claude-nature-body .cn-section p { font-size: 11.5px; line-height: 1.65; color: var(--text); margin: 6px 0; }
#claude-nature-body .cn-section ul, #claude-nature-body .cn-section ol { font-size: 11.5px; line-height: 1.6; padding-left: 1.4em; }
#claude-nature-body .cn-section blockquote { border-left: 2px solid var(--accent); padding: 4px 12px; margin: 8px 0; color: var(--text-dim); font-size: 11px; background: var(--bg2); border-radius: 0 2px 2px 0; }
#claude-nature-body .cn-section pre { background: var(--bg2); border: 1px solid var(--border); border-radius: 3px; padding: 8px 10px; font-size: 10.5px; overflow-x: auto; }

#claude-nature-body .cn-heartbeats { background: linear-gradient(180deg, var(--bg1), var(--bg)); }
#claude-nature-body .cn-heartbeat-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(320px, 1fr)); gap: 10px; margin-top: 10px; }
#claude-nature-body .cn-heartbeat-card { background: var(--bg2); border: 1px solid var(--border); border-left: 3px solid var(--accent); border-radius: 3px; padding: 10px 12px; }
#claude-nature-body .cn-heartbeat-card > h3 { color: var(--accent); font-size: 11.5px; font-weight: 700; margin: 0 0 6px; letter-spacing: 0.02em; }
#claude-nature-body .cn-heartbeat-card p { font-size: 11px; line-height: 1.55; margin: 4px 0; }
#claude-nature-body .cn-heartbeat-card pre { font-size: 10px; }
#claude-nature-body .cn-heartbeat-card:first-child { border-left-color: var(--cyan); }
#claude-nature-body .cn-heartbeat-card:first-child > h3 { color: var(--cyan); }

#claude-nature-search::-webkit-search-cancel-button { -webkit-appearance: none; }

.workflow { margin-top: 20px; padding: 12px 0; font-size: 10px; color: var(--text3); line-height: 1.6; }
.workflow .wf-label { color: var(--text3); font-weight: 600; }

.loading { text-align: center; padding: 60px; color: var(--text3); }
.error { text-align: center; padding: 60px; color: var(--red); }

/* === Live View CSS === */
.live-container { width: 100%; height: 100%; display: flex; flex-direction: column; overflow: hidden; }

.main { display: grid; grid-template-columns: minmax(0, 1fr) minmax(0, 1fr); gap: 16px; height: 100%; overflow: hidden; position: relative; flex: 1; min-height: 0; }
.left-col { display: flex; flex-direction: column; gap: 12px; min-height: 0; overflow: hidden; }
.right-col { display: flex; flex-direction: column; gap: 12px; min-height: 0; overflow: hidden; }
/* Left column reflow (s575): Session journal (top) stacked over the Heartbeats
   frame (bottom ~quarter of the dashboard). Each scrolls internally; the page
   never grows. */
.left-col { display: flex; flex-direction: column; gap: 12px; min-height: 0; overflow: hidden; }
.left-col > .journal-panel { flex: 1.4 1 0; }
.heartbeats-panel { flex: 1 1 0; min-height: 0; display: flex; flex-direction: column; background: var(--bg1); border: 1px solid var(--border); border-radius: 8px; overflow: hidden; }
.hb-header { padding: 10px 14px; border-bottom: 1px solid var(--border); display: flex; align-items: baseline; gap: 10px; row-gap: 6px; flex-wrap: wrap; position: sticky; top: 0; background: var(--bg1); z-index: 1; flex-shrink: 0; }
.hb-title { font-size: 10px; font-weight: 600; color: var(--text2); text-transform: uppercase; letter-spacing: .06em; }
.hb-lastgen { font-size: 9px; color: var(--text3); margin-left: auto; white-space: nowrap; }
.hb-rss { display: flex; align-items: center; align-self: center; gap: 4px; color: var(--text3); text-decoration: none; font-size: 9px; font-weight: 600; letter-spacing: .04em; transition: color .15s; flex-shrink: 0; }
.hb-rss:hover { color: var(--warning-text); }
.hb-rss svg { opacity: .7; }
.hb-rss:hover svg { opacity: 1; }
.hb-scroll { flex: 1 1 0; min-height: 0; overflow-y: auto; padding: 10px 12px; display: flex; flex-direction: column; gap: 10px; }
.hb-scroll::-webkit-scrollbar { width: 4px; }
.hb-scroll::-webkit-scrollbar-track { background: transparent; }
.hb-scroll::-webkit-scrollbar-thumb { background: var(--border); border-radius: 2px; }
.hb-loading { color: var(--text3); font-size: 10px; padding: 8px; }
.hb-load-earlier { align-self: center; margin: 4px auto 8px; padding: 8px 16px; min-height: 36px; background: var(--bg2); border: 1px solid var(--border); border-radius: 8px; color: var(--text2); font-family: inherit; font-size: 11px; cursor: pointer; }
.hb-load-earlier:hover, .hb-load-earlier:focus-visible { border-color: var(--amber); color: var(--text); outline: none; }
.hb-card { background: var(--bg2); border: 1px solid var(--border); border-left: 3px solid var(--accent); border-radius: 3px; padding: 9px 11px; }
.hb-card-latest { border-left-color: var(--cyan); }
.hb-card-head { display: flex; align-items: baseline; gap: 8px; margin-bottom: 3px; }
.hb-card-n { font-size: 10.5px; font-weight: 700; color: var(--accent); }
.hb-card-latest .hb-card-n { color: var(--cyan); }
.hb-card-date { font-size: 9px; color: var(--text3); font-variant-numeric: tabular-nums; }
.hb-card-session { font-size: 9px; color: var(--text3); font-variant-numeric: tabular-nums; }
.hb-card-title { font-size: 11px; font-weight: 600; color: var(--text); line-height: 1.4; margin-bottom: 4px; }
.hb-card-haiku { font-size: 10px; font-style: italic; color: var(--cyan); margin-bottom: 6px; }
.hb-card-svg { background: var(--bg); border-radius: 4px; padding: 6px; margin: 6px 0; overflow-x: auto; max-width: 100%; }
.hb-card-body { font-size: 10.5px; line-height: 1.55; color: var(--text-dim); }
.hb-card-body p { margin: 4px 0; }
.hb-card-body pre { font-size: 9.5px; overflow-x: auto; }
.hb-card-body h2, .hb-card-body h3 { font-size: 10.5px; color: var(--text2); margin: 6px 0 2px; }
/* ── Viewport SVG switching ──
   An artwork renders as a .pp-svg-solo (no mobile twin) or a
   .pp-svg-has-mobile pair (desktop + portrait twin); the viewport is
   chosen automatically via @media. */
.pp-svg-mobile { display: none; }   /* portrait twin hidden on wide screens */

/* Heartbeat art was historically authored at 900-wide and is illegible when the
   panel narrows; below 1023px keep hiding *solo* wide heartbeat art (rely on the
   text body — no heartbeat is art-only), but show a portrait mobile twin wherever
   one exists. (Refines the s579 blanket-hide so legible twins survive on mobile.) */
@media (max-width: 1023px) {
  .hb-card-svg .pp-svg-solo { display: none; }
  /* Journal session-art is authored at 900-wide too; its solo (no portrait twin)
     form is ~3px text on a tablet. Hide it like heartbeat solo art — the session
     journal markdown beneath it carries the real content. (mobile-audit [22]) */
  .journal-svg .pp-svg-solo { display: none; }
  .pp-svg-has-mobile .pp-svg-desktop { display: none; }
  .pp-svg-has-mobile .pp-svg-mobile { display: block; }
}

/* Ant swarm animation removed */
.journal-panel { display: flex; flex-direction: column; gap: 0; background: var(--bg1); border: 1px solid var(--border); border-radius: 8px; overflow-y: auto; min-height: 0; }
.journal-panel::-webkit-scrollbar { width: 4px; }
.journal-panel::-webkit-scrollbar-track { background: transparent; }
.journal-panel::-webkit-scrollbar-thumb { background: var(--border); border-radius: 2px; }
.journal-header { padding: 12px 16px; border-bottom: 1px solid var(--border); font-size: 10px; font-weight: 600; color: var(--text2); text-transform: uppercase; letter-spacing: .06em; position: sticky; top: 0; background: var(--bg1); z-index: 1; display: flex; align-items: center; gap: 10px; flex-wrap: wrap; }
.journal-rss { margin-left: auto; display: flex; align-items: center; gap: 4px; color: var(--text3); text-decoration: none; font-size: 9px; font-weight: 600; letter-spacing: .04em; transition: color .15s; flex-shrink: 0; }
.journal-rss:hover { color: var(--warning-text); }
.journal-rss svg { opacity: .7; }
.journal-rss:hover svg { opacity: 1; }
.journal-entry { border-bottom: 1px solid color-mix(in srgb, var(--heading-color) 2%, transparent); transition: background .15s; }
.journal-entry:last-child { border-bottom: none; }
.journal-entry-header { padding: 10px 16px; cursor: pointer; display: flex; align-items: center; gap: 8px; }
.journal-entry-header:hover { background: color-mix(in srgb, var(--heading-color) 2%, transparent); }
.journal-chevron { font-size: 8px; color: var(--text3); transition: transform .2s; flex-shrink: 0; }
.journal-entry.open .journal-chevron { transform: rotate(90deg); }
.journal-id { font-size: 11px; font-weight: 600; color: var(--purple); }
.journal-goal-short { font-size: 10px; color: var(--text2); flex: 1; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.journal-meta { display: flex; gap: 8px; align-items: center; font-size: 9px; color: var(--text3); flex-shrink: 0; }
.journal-badge { background: var(--green); color: #000; font-size: 8px; font-weight: 700; padding: 1px 5px; border-radius: 3px; }
/* #000 on .journal-badge intentional: dark text on colored bg in both themes */
.journal-content { display: none; padding: 0 16px 12px; font-size: 11px; line-height: 1.6; color: var(--text); }
.journal-entry.open .journal-content { display: block; }
.journal-content h1,.journal-content h2,.journal-content h3 { color: var(--heading-color); margin: 10px 0 4px; }
.journal-content ul,.journal-content ol { margin: 4px 0 4px 16px; }
.journal-content li { margin: 2px 0; }
.journal-content code { background: var(--bg2); padding: 1px 4px; border-radius: 3px; font-size: 10px; }
.journal-content pre { background: var(--bg2); border: 1px solid var(--border3); border-radius: 4px; padding: 8px; overflow-x: auto; font-size: 10px; line-height: 1.4; margin: 6px 0; }
.journal-empty { padding: 20px 16px; font-size: 10px; color: var(--text3); text-align: center; line-height: 1.6; }

.inverter-widget { padding: 6px 16px; border-bottom: 1px solid var(--border); font-family: 'SF Mono', 'Cascadia Code', 'Fira Code', monospace; font-size: 10px; line-height: 1.6; background: light-dark(#eef1f4, #0a0a0a); }
.inverter-line1 { display: flex; align-items: center; gap: 6px; color: var(--text2); flex-wrap: wrap; }
.spec-bar-track { display: flex; height: 16px; flex: 0 0 auto; border-radius: 3px; overflow: hidden; border: 1px solid var(--border); background: var(--bg2); }
.spec-band { flex: 1; display: flex; align-items: center; justify-content: center; min-width: 22px; transition: opacity .5s ease; }
.spec-pct { font-size: 7px; font-weight: 600; color: #fff; text-shadow: 0 0 2px rgba(0,0,0,0.8); line-height: 1; }
.inv-group { white-space: nowrap; }
.inv-group b { color: var(--text); font-weight: 600; }
.inv-sep { color: var(--border); margin: 0 2px; }
.inv-age { margin-left: auto; color: var(--text-muted); font-size: 9px; }
.inv-bar { flex: 1 1 0; min-width: 40px; }
.inverter-bar-track { height: 6px; background: var(--bg2); border-radius: 3px; overflow: hidden; border: 1px solid var(--border); }
.inverter-bar-fill { height: 100%; border-radius: 2px; transition: width .5s ease; }
.inverter-stale { opacity: 0.5; }

.feed { background: var(--bg1); border: 1px solid var(--border); border-radius: 8px; overflow-y: auto; min-height: 0; flex: 2; }
.feed-header { padding: 12px 16px; border-bottom: 1px solid var(--border); display: flex; align-items: center; gap: 10px; position: sticky; top: 0; background: var(--bg1); z-index: 1; flex-wrap: wrap; }
.feed-header-sep { color: var(--border); font-size: 12px; opacity: 0.5; user-select: none; }
.feed-ctx-title { font-size: 9px; font-weight: 600; color: var(--text3); text-transform: uppercase; letter-spacing: .05em; white-space: nowrap; }
.feed-ctx { display: flex; align-items: center; gap: 6px; flex: 1; min-width: 0; }
.feed-ctx-bar { flex: 1; height: 4px; background: var(--bg); border-radius: 2px; overflow: hidden; border: 1px solid var(--border); min-width: 40px; display: flex; }
.feed-ctx-pct { font-size: 9px; font-weight: 700; white-space: nowrap; color: var(--text3); }
.feed-title { font-size: 10px; font-weight: 600; color: var(--text2); text-transform: uppercase; letter-spacing: .06em; transition: color .12s ease; }
.feed-title-block { display: inline-flex; align-items: baseline; gap: 8px; padding: 3px 10px; border: 1px dashed color-mix(in srgb, var(--amber) 42%, transparent); border-radius: 6px; background: color-mix(in srgb, var(--amber) 5%, transparent); cursor: pointer; user-select: none; transition: border-color .15s ease, background .15s ease, box-shadow .15s ease; }
.feed-title-block:hover, .feed-title-block:focus { border-style: solid; border-color: var(--amber); background: color-mix(in srgb, var(--amber) 12%, transparent); outline: none; box-shadow: 0 0 12px rgba(255,176,0,.18); }
.feed-title-block:hover .feed-title, .feed-title-block:focus .feed-title { color: var(--amber); }
.feed-title-block:hover .feed-title-hint, .feed-title-block:focus .feed-title-hint { opacity: 1; }
.feed-title-hint { font-size: 9px; color: var(--amber); text-transform: none; letter-spacing: 0; font-weight: 500; opacity: .85; white-space: nowrap; }
.feed-title-hint::after { content: " ▸"; opacity: .9; margin-left: 2px; }
.feed-title-link { cursor: pointer; user-select: none; transition: color .12s ease, text-shadow .12s ease; }
.feed-title-link:hover, .feed-title-link:focus { color: var(--amber); text-shadow: 0 0 8px rgba(255,176,0,.35); outline: none; }
.feed-title-link::after { content: " ▸"; font-size: 9px; opacity: .55; margin-left: 2px; }
.feed::-webkit-scrollbar { width: 4px; }
.feed::-webkit-scrollbar-track { background: transparent; }
.feed::-webkit-scrollbar-thumb { background: var(--border); border-radius: 2px; }

/* === System Metrics Widget === */
.sysmetrics-widget { padding: 6px 16px; border-bottom: 1px solid var(--border); background: var(--bg1); font-size: 9px; }
.sysmetrics-widget.gauge-stale { opacity: 0.5; }
.sysmetrics-row { display: flex; align-items: center; gap: 12px; margin-bottom: 3px; }
.sysmetrics-row:last-child { margin-bottom: 0; }
.sysmetrics-row > .sysmetrics-cell + .sysmetrics-cell,
.sysmetrics-row > .sysm-group + .sysmetrics-cell,
.sysmetrics-row > .sysmetrics-cell + .sysm-group,
.sysmetrics-row > .sysm-group + .sysm-group { border-left: 1px solid var(--border); padding-left: 12px; }
.sysmetrics-cell { display: flex; align-items: center; gap: 4px; min-width: 0; flex: 1 1 0; }
.sysmetrics-cell svg { flex: 1 1 0; min-width: 40px; }
.sysmetrics-label { font-size: 8px; font-weight: 600; text-transform: uppercase; letter-spacing: .06em; color: #a68ee7; min-width: 30px; flex-shrink: 0; }
.sysmetrics-val { font-size: 9px; font-weight: 600; white-space: nowrap; font-variant-numeric: tabular-nums; flex-shrink: 0; color: #a68ee7; }
.sysmetrics-bar { flex: 1 1 0; min-width: 40px; height: 4px; background: var(--bg); border-radius: 2px; overflow: hidden; border: 1px solid var(--border); display: flex; }
.sysmetrics-core { flex: 0 0 auto; width: 3px; height: 10px; border-radius: 1px; }
.sysmetrics-dot { width: 6px; height: 6px; border-radius: 50%; flex-shrink: 0; }
/* Opalite sphere — 3D floating orb with iridescent shimmer, only during LAKE BUILD */
.sysmetrics-dot-active {
  width: 14px; height: 14px; border-radius: 50%; overflow: visible; position: relative; z-index: 1;
  background: radial-gradient(circle at 36% 30%,
    rgba(255,255,255,0.95) 0%,
    rgba(210,195,255,0.75) 20%,
    rgba(175,155,240,0.55) 45%,
    rgba(140,115,210,0.4) 70%,
    rgba(100,80,180,0.3) 100%);
  box-shadow:
    0 3px 6px rgba(0,0,0,0.4),
    0 0 24px 8px rgba(160,139,228,0.7),
    0 0 50px 18px rgba(160,139,228,0.3),
    0 0 80px 30px rgba(160,139,228,0.1),
    inset 0 -3px 5px rgba(180,120,220,0.3),
    inset 0 2px 3px rgba(255,255,255,0.5);
  animation: opalite-glow 5s ease-in-out infinite;
  margin-top: -4px;
}
/* Rotating shimmer overlay — conic iridescence creates the spin illusion */
.sysmetrics-dot-active::before {
  content: ''; position: absolute; inset: -1px; border-radius: 50%; pointer-events: none;
  background: conic-gradient(from 0deg,
    transparent 0deg,
    rgba(255,255,255,0.5) 30deg,
    rgba(200,180,255,0.3) 70deg,
    transparent 110deg,
    rgba(180,240,255,0.4) 180deg,
    transparent 220deg,
    rgba(255,190,220,0.25) 300deg,
    transparent 360deg);
  animation: opalite-spin 2.5s linear infinite;
  mix-blend-mode: screen;
}
/* Orbiting file moons — 1 per lake build file, dynamically generated */
.opalite-orbit { position: absolute; top: 50%; left: 50%; width: 0; height: 0; pointer-events: none; }
.opalite-moon {
  position: absolute; border-radius: 50%; pointer-events: none;
  width: 3.5px; height: 3.5px; top: -1.75px; left: -1.75px;
  background: radial-gradient(circle at 40% 35%, #fff 0%, #c4b3f0 50%, #a68ee7 100%);
  box-shadow: 0 0 5px 2px rgba(160,139,228,0.5), 0 0 10px 3px rgba(160,139,228,0.2);
}
.sysmetrics-dot-agents { background: #a68ee7; box-shadow: 0 0 4px rgba(160,139,228,0.53); }
.sysmetrics-dot-lean { background: #a68ee7; box-shadow: 0 0 3px rgba(160,139,228,0.4); }
.sysmetrics-dot-idle { background: var(--text3); opacity: 0.3; }
@keyframes opalite-glow {
  0%,100% { transform: scale(0.7); opacity: 0.45; box-shadow: 0 2px 4px rgba(0,0,0,0.3), 0 0 10px 4px rgba(160,139,228,0.35), 0 0 20px 8px rgba(160,139,228,0.15), 0 0 30px 12px rgba(160,139,228,0.05), inset 0 -2px 3px rgba(160,139,228,0.2), inset 0 1px 2px rgba(255,255,255,0.3); }
  50% { transform: scale(1.2); opacity: 1; box-shadow: 0 3px 6px rgba(0,0,0,0.4), 0 0 28px 10px rgba(160,139,228,0.75), 0 0 55px 20px rgba(160,139,228,0.35), 0 0 80px 30px rgba(160,139,228,0.12), inset 0 -3px 5px rgba(160,139,228,0.4), inset 0 2px 3px rgba(255,255,255,0.6); }
}
@keyframes opalite-spin { from { transform: rotate(0deg); } to { transform: rotate(360deg); } }
@keyframes opalite-orbit { from { transform: var(--orb-tilt) rotate(0deg) translateX(var(--orb-r)) rotate(0deg); } to { transform: var(--orb-tilt) rotate(360deg) translateX(var(--orb-r)) rotate(-360deg); } }
.sysm-group { display: inline-flex; align-items: center; gap: 5px; flex-shrink: 0; margin-right: 4px; }
.sysm-right { display: flex; align-items: center; gap: 6px; flex-shrink: 0; margin-left: auto; color: var(--text3); font-size: 8px; border-left: 1px solid var(--border); padding-left: 12px; }
.sysmetrics-tags { gap: 4px; flex-wrap: wrap; }
.sysmetrics-module { font-size: 8px; padding: 1px 5px; background: rgba(160,139,228,0.08); border: 1px solid rgba(160,139,228,0.19); border-radius: 3px; color: #a68ee7; white-space: nowrap; }

/* === Computational Universe Panel === */
.universe-panel { flex: 1; min-height: 0; overflow-y: auto; background: var(--bg1); border: 1px solid var(--border); border-radius: 8px; padding: 0; display: flex; flex-direction: column; }
.universe-panel::-webkit-scrollbar { width: 4px; }
.universe-panel::-webkit-scrollbar-track { background: transparent; }
.universe-panel::-webkit-scrollbar-thumb { background: var(--border); border-radius: 2px; }
.univ-header { padding: 10px 16px; border-bottom: 1px solid var(--border); font-size: 10px; font-weight: 600; color: var(--purple); text-transform: uppercase; letter-spacing: .06em; position: sticky; top: 0; background: var(--bg1); z-index: 1; }
.univ-section { padding: 8px 16px; }
.univ-row { display: flex; gap: 12px; padding: 4px 16px; }
.univ-card { flex: 1; background: var(--bg); border: 1px solid var(--border); border-radius: 6px; padding: 8px 10px; min-width: 0; }
.univ-label { font-size: 8px; font-weight: 600; text-transform: uppercase; letter-spacing: .06em; color: var(--text3); margin-bottom: 4px; }
.univ-big { font-size: 18px; font-weight: 700; color: var(--text); font-variant-numeric: tabular-nums; line-height: 1.2; }
.univ-sub { font-size: 8px; color: var(--text3); margin-top: 2px; line-height: 1.4; }
.univ-dim { font-size: 8px; color: var(--text3); font-weight: 400; }
.univ-bar { height: 4px; background: var(--bg1); border-radius: 2px; overflow: hidden; border: 1px solid var(--border); margin-top: 4px; }
.univ-bar-fill { height: 100%; border-radius: 2px; transition: width .3s; }
.univ-bootstrap { width: 100%; height: auto; display: block; }
.univ-krow { display: flex; align-items: center; gap: 4px; margin-bottom: 2px; }
.univ-kname { font-size: 7px; color: var(--text3); width: 80px; flex-shrink: 0; text-align: right; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-family: var(--font-mono, monospace); }
.univ-kbar { flex: 1; height: 3px; background: var(--bg1); border-radius: 1px; overflow: hidden; }
.univ-kbar-fill { height: 100%; background: var(--purple); border-radius: 1px; opacity: 0.6; }
.univ-kval { font-size: 7px; color: var(--text3); width: 28px; flex-shrink: 0; text-align: right; font-variant-numeric: tabular-nums; }
.univ-chain { margin-top: 4px; font-size: 7px; line-height: 1.6; }
.univ-chain-node { color: var(--purple); background: color-mix(in srgb, var(--purple) 8%, transparent); padding: 1px 4px; border-radius: 2px; border: 1px solid color-mix(in srgb, var(--purple) 15%, transparent); }
/* === Bootstrap Chain Bar (journal header) === */
.bootstrap-bar { padding: 6px 16px 4px; border-bottom: 1px solid var(--border); }
.bootstrap-bar { display: flex; flex-direction: column; gap: 2px; }
.bootstrap-bar > div:first-child { display: none; }
.bootstrap-bar { display: block; }
.bootstrap-bar > .bs-labels { display: flex; }
.bs-segs { display: flex; gap: 2px; }
.bs-seg { flex: 1; height: 14px; background: var(--bg); border: 1px solid var(--border); border-radius: 2px; position: relative; cursor: pointer; overflow: hidden; vertical-align: top; margin: 0 1px; }
.bs-seg:hover { border-color: var(--text3); }
.bs-fill { position: absolute; bottom: 0; left: 0; height: 100%; border-radius: 1px; transition: width 0.3s; }
.bs-complete .bs-fill { width: 100% !important; background: var(--green); opacity: 0.7; }
.bs-partial .bs-fill { background: var(--purple); opacity: 0.7; }
.bs-empty .bs-fill { background: var(--border); opacity: 0.3; }
.bs-pct { position: absolute; inset: 0; display: flex; align-items: center; justify-content: center; font-size: 7px; font-weight: 600; color: var(--text); pointer-events: none; font-variant-numeric: tabular-nums; }
.bs-complete .bs-pct { color: var(--green); }
.bs-labels { display: flex; gap: 2px; padding: 0 1px; }
.bs-labels span { flex: 1; text-align: center; font-size: 6px; color: var(--text3); font-family: var(--font-mono, monospace); text-transform: uppercase; letter-spacing: 0.03em; }
/* Bootstrap segment tooltip popup — styled like alffa video popups */
.bs-tip-popup { display: none; position: fixed; z-index: 1000; width: 280px; background: var(--bg); border: 2px solid var(--purple); border-radius: 8px; padding: 12px 14px; box-shadow: var(--modal-shadow); animation: rainbow-border-subtle 12s linear infinite; }
.bs-tip-popup.visible { display: block; }
.bs-tip-title { font-size: 12px; font-weight: 700; color: var(--purple); margin-bottom: 4px; }
.bs-tip-stats { font-size: 10px; color: var(--text2); margin-bottom: 6px; font-variant-numeric: tabular-nums; }
.bs-tip-desc { font-size: 10px; color: var(--text3); line-height: 1.5; }

.event { padding: 10px 16px; border-bottom: 1px solid color-mix(in srgb, var(--heading-color) 2%, transparent); transition: background .15s; }
.event:hover { background: color-mix(in srgb, var(--heading-color) 1%, transparent); }
.event-focused { outline: 1px solid var(--amber); outline-offset: -1px; background: color-mix(in srgb, var(--amber) 4%, transparent) !important; }
.event-top { display: flex; align-items: center; gap: 8px; margin-bottom: 4px; }
.event-icon { width: 18px; height: 18px; border-radius: 4px; display: flex; align-items: center; justify-content: center; font-size: 10px; flex-shrink: 0; }
.event-type { font-size: 9px; font-weight: 600; text-transform: uppercase; letter-spacing: .05em; }
.event-target { font-size: 11px; color: var(--text); font-weight: 500; }
.event-time { font-size: 9px; color: var(--text3); margin-left: auto; white-space: nowrap; }
.event-message { font-size: 11px; color: var(--text2); line-height: 1.5; padding-left: 26px; }
.event-code { font-size: 10px; color: var(--cyan); background: var(--bg); border: 1px solid var(--border); border-radius: 4px; padding: 8px 10px; margin: 6px 0 0 26px; white-space: pre-wrap; word-break: break-all; max-height: 120px; overflow-y: auto; }
.event-branch { font-size: 8px; color: var(--text3); padding-left: 26px; margin-top: 2px; }

.ev-attempt .event-icon { background: color-mix(in srgb, var(--blue) 12%, transparent); color: var(--blue); }
.ev-error .event-icon { background: color-mix(in srgb, var(--red) 12%, transparent); color: var(--red); }
.ev-insight .event-icon { background: color-mix(in srgb, #a28de8 12%, transparent); color: #a28de8; }
.ev-proved .event-icon { background: color-mix(in srgb, var(--green) 12%, transparent); color: var(--green); }
.ev-stuck .event-icon { background: color-mix(in srgb, var(--amber) 12%, transparent); color: var(--amber); }
.ev-code .event-icon { background: color-mix(in srgb, var(--cyan) 12%, transparent); color: var(--cyan); }
.ev-strategy .event-icon { background: color-mix(in srgb, var(--pink) 12%, transparent); color: var(--pink); }
.ev-milestone .event-icon { background: color-mix(in srgb, var(--coral) 12%, transparent); color: var(--coral); }
.ev-build .event-icon { background: color-mix(in srgb, var(--gray) 12%, transparent); color: var(--text2); }
.ev-lakebuild .event-icon { background: color-mix(in srgb, var(--cyan) 12%, transparent); color: var(--cyan); }
.ev-lakebuild { border-left: 2px solid color-mix(in srgb, var(--cyan) 40%, transparent); }
.ev-lakebuild .event-code { max-height: 200px; font-size: 9px; border-color: color-mix(in srgb, var(--cyan) 20%, transparent); }
.ev-lakebuild-raw { opacity: 0.7; }
.ev-lakebuild-raw:hover { opacity: 1; }
.ev-session_start .event-icon { background: color-mix(in srgb, var(--purple) 12%, transparent); color: var(--purple); }
.ev-session_end .event-icon { background: color-mix(in srgb, var(--green) 12%, transparent); color: var(--green); }
.ev-note .event-icon { background: color-mix(in srgb, var(--gray) 12%, transparent); color: var(--text3); }
.ev-pivot .event-icon { background: color-mix(in srgb, var(--ev-pivot) 12%, transparent); color: var(--ev-pivot); }
.ev-discovery .event-icon { background: color-mix(in srgb, var(--ev-discovery) 12%, transparent); color: var(--ev-discovery); }
.ev-translation .event-icon { background: color-mix(in srgb, var(--ev-translation) 12%, transparent); color: var(--ev-translation); }
.ev-counterexample .event-icon { background: color-mix(in srgb, var(--ev-counterexample) 12%, transparent); color: var(--ev-counterexample); }
.ev-dependency .event-icon { background: color-mix(in srgb, var(--ev-dependency-bg) 12%, transparent); color: var(--ev-dependency); }
.ev-difficulty_revision .event-icon { background: color-mix(in srgb, var(--warning-text) 12%, transparent); color: var(--warning-text); }
.ev-axiom_alarm .event-icon { background: color-mix(in srgb, var(--ev-axiom-alarm) 12%, transparent); color: var(--ev-axiom-alarm); }
.ev-pattern .event-icon { background: color-mix(in srgb, var(--ev-pattern) 12%, transparent); color: var(--ev-pattern); }
.ev-pivot { border-left: 2px solid var(--ev-pivot); }
.ev-axiom_alarm { background: color-mix(in srgb, var(--ev-axiom-alarm) 3%, transparent); border-left: 2px solid var(--ev-axiom-alarm); }
.ev-discovery { border-left: 2px solid var(--ev-discovery); }
.ev-counterexample { border-left: 2px solid var(--ev-counterexample); }

.ev-proved { background: color-mix(in srgb, var(--green) 3%, transparent); border-left: 2px solid var(--green); }
.ev-milestone { background: color-mix(in srgb, var(--coral) 3%, transparent); border-left: 2px solid var(--coral); }

/* === Session 614: cognition gets first-class card identity ===
   High-signal reasoning types previously had only a tinted icon — visually
   quieter than a routine proved/milestone. Give them the same left-border
   ladder so the thinking stream is the most scannable thing in the feed. */
.ev-insight { border-left: 2px solid #a28de8; }
.ev-strategy { border-left: 2px solid var(--pink); }
.ev-pattern { border-left: 2px solid var(--ev-pattern); }
.ev-stuck { border-left: 2px solid var(--amber); }
.ev-connection { border-left: 2px solid var(--ev-translation); }
.ev-explain { border-left: 2px solid var(--cyan); }
.ev-hypothesis { border-left: 2px solid var(--warning-text); }
.ev-calibration { border-left: 2px solid var(--warning-text); }
.ev-surprise { border-left: 2px solid var(--ev-surprise); background: color-mix(in srgb, var(--ev-surprise) 4%, transparent); }
.ev-deadend { border-left: 2px solid var(--ev-deadend); background: color-mix(in srgb, var(--ev-deadend) 4%, transparent); }
.ev-surprise .event-icon { background: color-mix(in srgb, var(--ev-surprise) 14%, transparent); color: var(--ev-surprise); }
.ev-deadend .event-icon { background: color-mix(in srgb, var(--ev-deadend) 14%, transparent); color: var(--ev-deadend); }
.ev-explain .event-icon { background: color-mix(in srgb, var(--cyan) 12%, transparent); color: var(--cyan); }
.ev-connection .event-icon { background: color-mix(in srgb, var(--ev-translation) 12%, transparent); color: var(--ev-translation); }
.ev-calibration .event-icon { background: color-mix(in srgb, var(--warning-text) 12%, transparent); color: var(--warning-text); }
.ev-hypothesis .event-icon { background: color-mix(in srgb, var(--warning-text) 12%, transparent); color: var(--warning-text); }
/* figure = decoration: muted, no left accent, so it never competes with cognition */
.ev-figure .event-icon { background: color-mix(in srgb, var(--text3) 12%, transparent); color: var(--text3); }
.ev-figure .event-type { opacity: 0.6; }
/* lifecycle scaffolding reads as muted telemetry, not low-priority cognition */
.ev-pipeline_step .event-icon, .ev-briefing .event-icon { background: color-mix(in srgb, var(--text3) 10%, transparent); color: var(--text3); }

/* Feed lens toggle (Cognition / All / Build) — session 614 */
.feed-lens { display: inline-flex; gap: 4px; align-items: center; margin-left: 6px; }
.feed-lens-pill { font: inherit; font-size: 9px; font-weight: 600; text-transform: uppercase; letter-spacing: 0.04em; color: var(--text3); background: transparent; border: 1px solid color-mix(in srgb, var(--text3) 30%, transparent); border-radius: 999px; padding: 1px 8px; cursor: pointer; transition: color .12s, border-color .12s, background .12s; }
.feed-lens-pill:hover { color: var(--text2); border-color: color-mix(in srgb, var(--text2) 50%, transparent); }
.feed-lens-pill.active { color: var(--amber); border-color: var(--amber); background: color-mix(in srgb, var(--amber) 10%, transparent); }
.event-proved-meta { display: flex; gap: 6px; flex-wrap: wrap; padding-left: 26px; margin-top: 3px; }
.ev-meta-chip { font-size: 8px; font-weight: 600; text-transform: uppercase; letter-spacing: 0.04em; border: 1px solid; border-radius: 3px; padding: 0 5px; opacity: 0.85; }
.ev-error .event-message { color: var(--error-msg); }
.ev-context .event-icon { background: color-mix(in srgb, var(--cyan) 12%, transparent); color: var(--cyan); }
.ev-sysmetrics .event-icon { background: color-mix(in srgb, var(--text3) 12%, transparent); color: var(--text3); }
.ev-limits .event-icon { background: color-mix(in srgb, var(--cyan) 12%, transparent); color: var(--cyan); }
.ev-goal_state .event-icon { background: color-mix(in srgb, var(--cyan) 12%, transparent); color: var(--cyan); }
.ev-tactic_progress .event-icon { background: color-mix(in srgb, var(--text2) 12%, transparent); color: var(--text2); }
.ev-eureka .event-icon { background: color-mix(in srgb, #FFD700 18%, transparent); color: #FFD700; font-weight: 700; }
.ev-loogle_hit .event-icon { background: color-mix(in srgb, var(--ev-discovery) 12%, transparent); color: var(--ev-discovery); }
.ev-leansearch_hit .event-icon { background: color-mix(in srgb, var(--ev-discovery) 12%, transparent); color: var(--ev-discovery); }
.ev-eureka-card { border-left: 4px solid #FFD700; background: color-mix(in srgb, #FFD700 5%, transparent); }
.ev-eureka-card .event-message { font-style: italic; }
.ev-goal_state { border-left: 2px solid var(--cyan); }
.hypothesis-badge { display: inline-block; background: color-mix(in srgb, var(--warning-text) 13%, transparent); color: var(--warning-text); border: 1px solid color-mix(in srgb, var(--warning-text) 27%, transparent); border-radius: 3px; padding: 0 5px; font-size: 8px; font-weight: 600; text-transform: uppercase; letter-spacing: 0.5px; margin: 0 6px 2px 0; vertical-align: middle; }

/* === Tier-3 render polish (audit items 14/15/16) === */
/* Item 14: depth-aware teaching card for explain events */
.explain-card { display: flex; flex-direction: column; gap: 5px; }
.explain-layer { display: flex; align-items: baseline; gap: 8px; padding: 4px 8px 4px 9px; border-left: 2px solid var(--cyan); border-radius: 0 4px 4px 0; background: color-mix(in srgb, var(--bg2) 55%, transparent); }
.explain-level-tag { flex: 0 0 auto; font-size: 7.5px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.06em; border: 1px solid; border-radius: 3px; padding: 0 5px; opacity: 0.9; }
.explain-layer-body { font-size: 11px; color: var(--text2); line-height: 1.5; }
/* Item 16: collapsed-connection "×N" badge */
.ev-dup-badge { font-size: 8px; font-weight: 700; color: var(--ev-translation); border: 1px solid color-mix(in srgb, var(--ev-translation) 45%, transparent); background: color-mix(in srgb, var(--ev-translation) 10%, transparent); border-radius: 3px; padding: 0 5px; margin-left: 6px; white-space: nowrap; }
/* Item 15 (s739): the hardest open target, folded into the header "the work" pill.
   Was a ~110px pinned card at the top of the /live feed; it restated what that
   pill's modal already shows, so it now rides along as a chip inside the pill —
   ambient on every route, costing the event feed nothing. The decl name is the
   only elastic part: it ellipsizes at a character cap rather than a pixel width,
   so it truncates predictably regardless of the surrounding pill widths. */
.hardnow-chip { display: inline-flex; align-items: baseline; gap: 4px; min-width: 0; margin-left: 1px; }
.hardnow-chip:empty { display: none; }
.hardnow-sep { color: var(--text3); opacity: 0.4; font-size: 10px; user-select: none; }
.hardnow-decl { font-family: JetBrainsMono, monospace; font-size: 10px; max-width: 26ch; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.hardnow-stars { font-size: 8px; letter-spacing: -0.5px; opacity: 0.85; white-space: nowrap; }
/* The attempt count carries its own multiplication sign from the JS side — a CSS
   content: escape would need a backslash, which this template literal eats. */
.hardnow-att { font-size: 8px; color: var(--text3); white-space: nowrap; }
.hardnow-more { font-size: 8px; color: var(--text3); opacity: 0.75; white-space: nowrap; }
/* Item 15: per-target reasoning threads */
.thread { border-left: 2px solid color-mix(in srgb, var(--ev-pivot) 45%, transparent); border-radius: 0 4px 4px 0; background: color-mix(in srgb, var(--bg2) 35%, transparent); margin: 2px 0; }
.thread-bar { display: flex; align-items: center; gap: 7px; padding: 4px 8px; cursor: pointer; user-select: none; }
.thread-bar:hover { background: color-mix(in srgb, var(--ev-pivot) 7%, transparent); }
.thread-chevron { font-size: 8px; color: var(--ev-pivot); flex: 0 0 auto; }
.thread-label { font-size: 9.5px; font-family: JetBrainsMono, monospace; color: var(--text2); overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.thread-count { font-size: 8px; color: var(--text3); margin-left: auto; white-space: nowrap; }
.thread-head .event { border-left: none; }
.thread-rest { display: none; }
.thread.open .thread-rest { display: block; }

/* === Gauge Shared === */
.gauge-group { display: inline-flex; align-items: center; gap: 6px; white-space: nowrap; }
.gauge-group-bar { flex: 1 1 0; min-width: 80px; }
.gauge-reset { font-weight: 400; font-size: 8px; color: var(--text3); letter-spacing: 0; text-transform: none; white-space: nowrap; }
.gauge-age { font-weight: 400; font-size: 8px; color: var(--text3); letter-spacing: 0; white-space: nowrap; }
.gauge-stale { opacity: 0.5; }
.context-meter-fill { height: 100%; border-radius: 2px; transition: width .5s ease, background .5s ease; }

.sorry-item { padding: 8px 14px; border-bottom: 1px solid color-mix(in srgb, var(--heading-color) 2%, transparent); display: grid; grid-template-columns: 8px 1fr auto; gap: 8px; align-items: center; font-size: 10px; }
.sorry-meta { color: var(--text3); font-size: 10px; }

.footer { margin-top: 20px; padding: 20px 24px; background: var(--bg1); border: 1px solid var(--border); border-radius: 6px; font-size: 10px; color: var(--text3); line-height: 1.7; }
.footer code { color: var(--green); }

.empty { padding: 40px; text-align: center; color: var(--text3); font-size: 11px; }

.wheeler-fierce-row { display:flex; align-items:center; justify-content:flex-start; gap:16px; padding:6px 0; font-size:10px; color:var(--text-muted); }
.wheeler-fierce-row .wheeler-text { font-style:italic; cursor:pointer; }
.wheeler-fierce-row .fierce-text { font-style:italic; letter-spacing:0.03em; white-space:nowrap; margin-left:auto; padding-right:60px; }
.hyper-flag { display:none; }

/* === TABLET TIER (600-1023px) — also applies to phone === */
@media (max-width: 1023px) {
  /* Grid layouts: single column. height:auto (NOT 100%) because at <=1023 BOTH
     children — .graph-wrap and .right-sidebar — are display:none (the canonical
     surface is the list view + drawer). With height:100% the empty .main-3col
     still filled the viewport and shoved the sibling .graph-list-view ~965px
     down, leaving the first screenful blank at 768. (mobile-audit [11]) */
  .main-3col { grid-template-columns: 1fr; height: auto; overflow: visible; }
  /* Live view (Journals + Heartbeats + Feed) for the 600-1023 tablet tier.
     The old single-column grid stacked left-col/right-col into auto rows, and
     the panels are flex-basis:0 children — with no row height to grow into they
     collapsed to ~2px and the whole feed/journal/heartbeats content became
     unreachable. Flow them as a scrolling flex column with real min-heights so
     .main scrolls internally (graph uses .main-3col, untouched). (mobile-audit P0) */
  .main { display: flex; flex-direction: column; grid-template-columns: 1fr; height: 100%; overflow-y: auto; gap: 12px; }
  .left-col, .right-col { display: flex; flex-direction: column; overflow: visible; gap: 12px; min-height: 0; }
  .left-col > .journal-panel { flex: 0 0 auto; min-height: 56vh; max-height: none; }
  .heartbeats-panel { flex: 0 0 auto; min-height: 44vh; max-height: none; }
  .feed { flex: 0 0 auto; max-height: none; }
  .stats { grid-template-columns: repeat(3, 1fr); }

  /* Hide decorative elements */
  #stickbug-canvas, .stickbug-speech { display: none !important; }
  .sysmetrics-widget { display: none; }

  /* Sidebar: hidden through the whole tablet tier — the detail DRAWER is the
     inspect surface at <=1023 (same as phone), and the graph-wrap it accompanied
     is display:none here. Leaving it visible put the empty "Click a node" panel +
     mascot (~710px) ABOVE the list view, so the first ~950px at 768 was blank and
     the node list started off-screen. (was position:static; mobile-audit [11]) */
  .right-sidebar { display: none !important; }

  /* Constrain popups */
  .logo-tooltip, .strachey-tooltip { width: 380px !important; }
  .alffa-video-popup { width: 400px !important; }

  /* Tablet: narrower sidebar */
  .main-3col { gap: 8px; }

  /* Wide report modal: collapse to single column on tablet & below */
  .mreport { grid-template-columns: 1fr; gap: 14px; padding: 20px 22px 22px; }
  .mreport-aside { border-left: none; border-top: 1px solid var(--border); padding-left: 0; padding-top: 14px; margin-top: 4px; }

  /* ---- mobile-audit tablet-tier (600-1023) fixes ---- */
  /* Header: stats wrap to their own full-width row so pills pack several across
     instead of stacking one-per-row beside empty nav (header was ~477px at 768). */
  .pp-header { row-gap: 6px; }
  .pp-stats { flex-basis: 100%; margin-left: 0; }
  /* Typography floor: these UI micro-labels are authored at 6-8px for the dense
     desktop sidebar and are sub-legible on a tablet. Lift to an 8-9px floor. */
  .bs-labels span { font-size: 8px; }
  .spec-pct, .bs-pct, .univ-kname, .univ-kval, .univ-chain,
  .explain-level-tag, .hardnow-stars, .hardnow-att, .hardnow-more,
  .gauge-age, .gauge-reset, .thread-count, .feed-ctx-title, .feed-ctx-pct { font-size: 9px; }
  /* Touch targets: real hit area for the feed lens pills + thread expander. */
  .feed-lens-pill { min-height: 32px; display: inline-flex; align-items: center; justify-content: center; font-size: 10px; padding: 2px 10px; }
  .thread-bar { padding: 8px; }
  /* Hypothesis annotation edge-toggle is a 24px hover-only desktop control that
     opens a 320-360px panel over a 768px tablet — hide through the whole tablet
     tier, not just phone (was previously only hidden <=599). */
  /* Hypothesis annotation sidebar: its toggle is hidden on phone/tablet, so the
     panel can never be opened here — hide the panel itself too, otherwise its
     off-screen (right:-320px) header link + label still count against the
     mobile audit as an unreachable sub-44px tap / sub-12px font. (mobile-audit) */
  .hyp-panel-toggle, .hyp-panel { display: none !important; }
  /* Footer glossary link is absolutely centered and collides with the credit
     line at tablet widths; it stays reachable from the More menu. */
  .wheeler-fierce-row a[href="/glossary"] { display: none !important; }
}

/* === PHONE TIER (<600px) — stacks with tablet rules above === */
@media (max-width: 599px) {
  /* Header: compact on phone */
  .pp-header { flex-direction: column; align-items: flex-start !important; gap: 4px; margin-bottom: 4px !important; }
  .pp-header-left { gap: 6px !important; width: 100%; }
  .pp-header-title { margin-top: 2px !important; margin-left: 0 !important; }
  .pp-header h1 { font-size: 20px !important; flex-wrap: wrap; }
  /* Subtitle → 12px legibility floor on phone (mobile-audit FONT). The inline
     prose links inside it (computational / "it from bit") and .strachey-dots
     inherit this, so bumping the container lifts all four flagged tiny fonts. */
  .pp-subtitle { font-size: 12px !important; }

  /* Hide nav links, search, and nav bar on phone — bottom tab bar replaces them */
  .pp-header-nav { display: none !important; }

  /* Header stat chips → bounded, centered, comfortable pills (audit s584 HDR-STATS).
     The phone header used to drop the "|" separators yet keep a per-chip dotted
     underline, so the metrics read as a run-on row of numbers sitting above stray
     dotted rules, with large dead gaps from invisible 44px baseline-aligned boxes.
     Each chip is now a self-contained tappable pill (subtle border + fill + radius),
     content vertically centered so the 44px tap height reads as a real button, and
     the value stays dominant over its uppercase label. Desktop is untouched — every
     rule here is phone-only. (Dead rules .pp-header-grid / .pp-header-row /
     .honest-banner removed: never emitted by renderHeader()/renderStats(); the
     .pp-header-row hairline was the phantom behind the stray-line confusion.) */
  .pp-stats, .pp-stats-bar { gap: 5px !important; margin-left: 0 !important; margin-top: 5px !important; align-items: stretch !important; flex-wrap: wrap !important; overflow-x: visible !important; }
  .pp-stats-extra, .pp-stats-extra.expanded { gap: 5px !important; }
  .pp-stat { align-items: center !important; gap: 4px; white-space: nowrap; min-width: 0; }
  /* Mobile: collapse the header to JUST the proved count + the "more" toggle — the
     header was eating too much vertical room. Hide every OTHER primary chip (the work /
     pillars / empirical / axioms — i.e. any .pp-stat-clickable after the first) until
     "more" is tapped. The toggle flips .pp-stats-extra to .expanded, which (via :has)
     also reveals these primary chips alongside the physics/integrity/narrative groups.
     (s584c — user request) */
  .pp-stats > .pp-stat-clickable ~ .pp-stat-clickable { display: none; }
  .pp-stats:has(.pp-stats-extra.expanded) > .pp-stat-clickable ~ .pp-stat-clickable { display: inline-flex; }
  /* Compact pills (s584b): the user found the 44px-tall pills too bulky. Keep the
     bounded/readable pill look but drop the WCAG 44px floor + heavy padding so each
     chip is ~24px tall and several pack per row. These are secondary info chips that
     open detail modals, so a sub-44px target is an accepted tradeoff per direct request. */
  .pp-stat-clickable {
    display: inline-flex; align-items: center;
    box-sizing: border-box;
    padding: 3px 8px; margin: 0;
    background: var(--bg2);
    border: 1px solid var(--border);
    border-bottom: 1px solid var(--border) !important; /* override the desktop dotted underline */
    border-radius: 7px;
  }
  .pp-stat-clickable:active { background: color-mix(in srgb, var(--amber) 12%, var(--bg2)); border-color: color-mix(in srgb, var(--amber) 55%, transparent); }
  /* The flagship proved chip carries an inline progress bar and the longest text,
     so allow its contents to wrap to a second line inside the pill rather than
     forcing one nowrap row that could overflow narrow (320px) phones. */
  .pp-stat-clickable:has(.pp-progress) { flex-wrap: wrap; white-space: normal; row-gap: 3px; flex-shrink: 1; min-width: 0; max-width: 100%; }
  /* The base .pp-stat{flex-shrink:0} otherwise pinned the proved pill at its
     content width, so the label + ratio % clipped at the viewport edge and the
     s584 wrap rule above never engaged. Let the label ellipsis if still tight. */
  .pp-stat-clickable:has(.pp-progress) .pp-stat-label { overflow: hidden; text-overflow: ellipsis; min-width: 0; }
  /* Value dominant, label subordinate. Label lifted to the 12px phone legibility
     floor (mobile-audit FONT). It stays below the 13px value and sits inline with
     it, so it still doesn't add pill height; the label ellipsis (below) keeps it
     from clipping at 320px. */
  .pp-stat-value { font-size: 13px !important; line-height: 1.1; }
  .pp-stat-label { font-size: 12px !important; line-height: 1.1; }
  .pp-stat-label span { font-size: 12px !important; }
  /* The work pill's hardest-target chip is desktop/tablet only. At 320-390 the whole
     .pp-stats container is 106-176px wide, and the chip grew the work pill by
     ~150-190px — a single flex item wider than its line cannot wrap, so the pill ran
     past the viewport and #header{overflow-x:hidden} silently CLIPPED it (measured:
     clipped 0 -> 1 at all three phone widths; desktop and tablet stayed at 0).
     Shrinking the pill instead crushed the name to 0-10px. There is no width here
     worth spending on a 47-character Lean decl name, so hide it: the pill still
     shows the attackable/open ratio and still opens The Work modal, whose Queue tab
     is the full ranked list. Sizes/caps for the tiers where it DOES render live in
     the base block and the <=1023 tablet floor. */
  .hardnow-chip { display: none !important; }
  .pp-stat-clickable .pp-progress { align-items: center; gap: 5px; }
  .pp-progress-bar { width: 44px !important; }
  /* Separators stay gone — the pill borders ARE the separation now. */
  .pp-stat-sep { display: none !important; }
  /* Group band labels (physics / integrity / narrative) in the expanded "more" drawer:
     each starts its own full-width band above its pills — a quiet caption, not a pill. */
  .pp-stat-grouplabel { flex-basis: 100%; width: 100%; border: none !important; background: none !important; min-height: 0; padding: 5px 2px 0 !important; margin: 1px 0 0 !important; font-size: 9px !important; letter-spacing: 0.11em; opacity: 0.55; cursor: default; }

  /* Tooltips: constrain to screen */
  .logo-tooltip, .strachey-tooltip {
    width: calc(100vw - 40px) !important; max-width: 100vw !important;
    left: 0 !important; transform: none !important;
    font-size: 10.5px !important;
  }

  /* Content: the single phone scroll container. The tab-bar clearance must live
     HERE (not on body, which is overflow:hidden and never scrolls) and carry
     !important — renderCurrentView() inline-sets content.style.padding='0 20px'
     on every render (shell.js), so a non-important padding-bottom is wiped and the
     last ~52px of content would hide behind the fixed bottom tab bar. (audit s584 SCROLL-01) */
  #content { overflow: visible !important; overflow-y: auto !important; padding: 0 12px var(--tabbar-h) !important; }

  /* Phone scroll model (audit s584 SCROLL): #content is the ONE scroll container;
     every inner view wrapper flows naturally so its content stacks into #content's
     scroll instead of being clipped. The bug was that .live-container { height:100%;
     overflow:hidden } sat at #content's exact height and clipped the Live / Journals /
     Heartbeats sub-views, so #content had nothing to scroll (empirically: div.live-container
     clipped its overflow while #content.scrollHeight == clientHeight). .hb-scroll's inner
     flex scroller is collapsed to flow inline. */
  .live-container { height: auto !important; overflow: visible !important; }
  .graph-list-view { overflow: visible !important; }
  .hb-scroll { overflow-y: visible !important; flex: 0 0 auto; min-height: 0; }

  /* Graph layout: hide sidebar on phone, use drawer instead */
  .right-sidebar { display: none !important; }
  .main-3col { height: auto; overflow: visible; grid-template-columns: 1fr; }

  /* Live view: single column, one panel at a time. The three phone sub-views
     (Live / Journals / Heartbeats) are mutually exclusive — each shows exactly
     one full-width panel and hides the other two. (audit s580 NAV) */
  .main { display: block !important; grid-template-columns: 1fr !important; gap: 0 !important; height: auto !important; overflow: visible !important; }
  .left-col, .right-col { display: block !important; gap: 0 !important; overflow: visible !important; }
  /* Panels flow into the page scroll: drop their height caps + inner overflow so
     they grow to content height and #content scrolls the whole thing (audit s584). */
  .journal-panel, .feed, .heartbeats-panel { max-height: none; overflow: visible !important; }
  /* The heartbeats panel is flex:1 inside .left-col on desktop; when it is the sole
     visible panel on phone it must not collapse on short/loading data — keep the 70vh
     floor (with !important so the s584 overflow:visible override above can't defeat it). */
  body.mobile-view-heartbeats .heartbeats-panel { display: flex !important; min-height: 70vh !important; }

  /* mobile-view-live → only the feed */
  body.mobile-view-live .journal-panel { display: none !important; }
  body.mobile-view-live .heartbeats-panel { display: none !important; }
  body.mobile-view-live .feed { display: block !important; }
  /* mobile-view-journals → only the journal panel */
  body.mobile-view-journals .feed { display: none !important; }
  body.mobile-view-journals .heartbeats-panel { display: none !important; }
  body.mobile-view-journals .journal-panel { display: block !important; }
  /* mobile-view-heartbeats → only the heartbeats panel */
  body.mobile-view-heartbeats .feed { display: none !important; }
  body.mobile-view-heartbeats .journal-panel { display: none !important; }

  /* Video popups */
  .alffa-video-popup { width: calc(100vw - 20px) !important; }

  /* Modals */
  .modal-content { width: 95% !important; padding: 14px !important; max-height: 90vh !important; }
  .modal-content.modal-content-report { padding: 0 !important; max-height: 95vh !important; }
  /* The report-modal close X was absolute inside the scroll container, so it
     scrolled out of reach. Pin it to the viewport corner (the modal nearly
     fills a phone screen) so it is always tappable. (mobile-audit [24]) */
  .modal-content.modal-content-report .modal-close.mreport-close { position: fixed !important; top: calc(2.5vh + 8px); right: calc(2.5vw + 8px); z-index: 10; }
  .mreport { padding: 14px 14px 18px !important; gap: 12px !important; }
  .mreport-value { font-size: 36px !important; }
  .mreport-value .mreport-unit { font-size: 16px !important; }
  .mreport-header { padding-right: 36px !important; }
  .lean-toolbar { flex-direction:column; align-items:flex-start; }
  .lean-toolbar-controls { width:100%; flex-wrap:wrap; }
  .lean-search { width:100%; }
  /* Stacked into a column the title is no longer width-constrained by its
     siblings, so a long path (PhysProof/Foundations/Metatheory/…) pushed the
     modal 32px wider than the viewport instead of ellipsizing. */
  .lean-title { width:100%; max-width:100%; }
  .lean-meta-bar { max-width:100%; }
  .lean-line-num { min-width:2.5em; padding:0 4px 0 6px; }
  /* On a phone the outline rail would leave no room for the source, so it
     becomes a full-width drawer above it rather than a side column. */
  .lean-modal-content { height:90vh; }
  .lean-split { flex-direction:column; gap:6px; }
  .lean-outline { flex:0 0 auto; max-height:38vh; border-right:none; border-bottom:1px solid var(--border); padding-right:0; padding-bottom:6px; }

  /* Hide the Proof Stories pill on phone — the hamburger "Essays" menu already
     lists every milestone, so showing it twice is redundant. */
  .proof-stories-wrap { display: none; }
  /* Hide ALL journal session-art on phone (even portrait twins): at ~390px the
     900-wide art is ~3px text — noise above the readable journal markdown. The
     ≤1023 rule hides only solo art; this covers the byte-identical twins too.
     (mobile-audit [22]) */
  .journal-svg { display: none; }
  /* Keep the wordmark + alffa glyph on one centered line and give the alffa SVG real
     left separation, so its internal left whitespace can't slide back over the end of
     "PhysProof". (audit s584 VIS-01) */
  .alffa-wrap { margin-top: 0 !important; margin-left: 7px !important; flex: 0 0 auto; }
  .alffa-wrap svg { height: 11px !important; }
  .pp-header h1 { flex-wrap: nowrap !important; align-items: center !important; }

  /* Mobile essays menu (top-right hamburger) */
  .mobile-menu-btn {
    display: flex;
    position: fixed;
    top: 8px;
    right: 12px;
    z-index: 150;
    width: 44px;
    height: 44px;
    align-items: center;
    justify-content: center;
    background: color-mix(in srgb, var(--bg1) 92%, transparent);
    backdrop-filter: blur(8px);
    -webkit-backdrop-filter: blur(8px);
    border: 1px solid var(--border);
    border-radius: 8px;
    color: var(--text2);
    cursor: pointer;
    font-family: inherit;
    padding: 0;
  }
  .mobile-menu-btn svg { width: 18px; height: 18px; }
  .mobile-menu-panel {
    display: none;
    position: fixed;
    top: 56px;
    right: 12px;
    z-index: 150;
    background: var(--bg1);
    border: 1px solid var(--border3);
    border-radius: 10px;
    padding: 8px 0;
    min-width: 180px;
    box-shadow: 0 8px 24px rgba(0,0,0,0.25);
    /* Cap height + scroll so the full essays/docs list is reachable on short
       phones instead of overflowing below the fold. (mobile-audit [24]) */
    max-height: calc(100dvh - 72px);
    overflow-y: auto;
    -webkit-overflow-scrolling: touch;
  }
  .mobile-menu-panel.open { display: block; }
  .mobile-menu-panel a {
    display: block;
    padding: 10px 16px;
    font-size: 13px;
    font-weight: 600;
    color: var(--amber);
    text-decoration: none;
  }
  .mobile-menu-panel a:active { background: color-mix(in srgb, var(--amber) 10%, transparent); }
  .mobile-menu-divider { height: 1px; background: var(--border); margin: 4px 12px; }
  .mobile-menu-panel .menu-label {
    display: block;
    padding: 6px 16px 2px;
    font-size: 9px;
    font-weight: 700;
    letter-spacing: 0.08em;
    color: var(--text3);
    text-transform: uppercase;
  }

  /* Logo: smaller on mobile */
  .logo-wrap svg { width: 40px !important; height: 58px !important; }

  /* sr.ht + README links carry desktop-tuned absolute positions (left:87px / left:132px)
     that float into dead space beside the 40px phone logo — reset both to inline flow,
     lift to the 12px legibility floor, and give each a 44px tap height (transparent
     padding, so the hit area grows without visual bulk). (audit s584 VIS-02 + mobile-audit TAP) */
  a[href*="sr.ht"][style*="position:absolute"],
  a[onclick*="loadReadme"] {
    position: static !important;
    display: inline-flex !important; align-items: center; justify-content: center;
    min-height: 44px; min-width: 44px; box-sizing: border-box;
    font-size: 12px !important;
  }

  /* Hide footer on phone — saves vertical space */
  #footer { display: none !important; }
  .wheeler-fierce-row { display: none !important; }

  /* (.hyp-panel-toggle hide now lives in the @media(max-width:1023px) block so it
     also covers the 600-1023 tablet tier — mobile-audit P2.) */

  /* Header title/subtitle must clear the fixed 44px hamburger button (top:8px;
     right:12px) so trailing words aren't occluded. (mobile-audit P2) */
  .pp-header-title, .pp-subtitle { padding-right: 50px; }
  /* Respect the notch: push the fixed hamburger + header below the status bar on
     notched iPhones (viewport-fit=cover is set). max() no-ops on flat-top devices
     and desktop. (mobile-audit P3) */
  .mobile-menu-btn { top: max(8px, env(safe-area-inset-top, 0px)); }
  #header { padding-top: max(12px, env(safe-area-inset-top, 0px)); }
  /* Contain pull-to-refresh / scroll-chaining so a swipe at the top of the feed
     doesn't reload the page and discard feed position + filters. (mobile-audit P2) */
  #content { overscroll-behavior-y: contain; }
  /* Gauge / context meta rows: let the bar + percent + age wrap instead of the
     percent painting over adjacent text and "REMAINING" truncating at the edge.
     (mobile-audit P1) */
  .feed-ctx { flex-wrap: wrap; }
  .gauge-group { flex-wrap: wrap; white-space: normal; }
  .gauge-group-bar { flex-basis: 100%; min-width: 0; }

  /* Event feed: tighter on phone (audit s579 TYPO-01 — lift read-text off the floor) */
  .event { padding: 8px 10px; }
  .event-message { padding-left: 18px; font-size: 11px; }
  .event-code { margin-left: 18px; font-size: 10px; }
  .event-time, .event-branch { font-size: 10px; }

  /* Analytics grid */
  .analytics-grid { grid-template-columns: 1fr; }

  /* Bottom padding for fixed tab bar (audit s579 VPSA-01): reserve the bar's TRUE
     height — 52px + the home-indicator safe-area inset — so the last rows of
     scrollable content are never hidden behind the bar on notched phones.
     (#footer is display:none on phone, so it needs no reservation.) */
  body { padding-bottom: var(--tabbar-h); }

  /* ── mobile-audit: comfortable tap targets + 12px font floor ──
     Header meta-links and the welcome-card buttons rendered below the WCAG
     tap minimum and below the 12px phone legibility floor. Bumped here, phone-
     only. Where a control carries a visible border/fill (the CLAUDE.md /
     Claude.Nature gradient pills, the welcome buttons) the 44px comes from real
     padding; where it's plain text (title, sr.ht, README) the extra hit area is
     transparent, so the target grows without visual bulk. Inline prose links in
     the subtitle (computational / "it from bit") are WCAG-2.5.5-exempt as text
     runs, so they get the font bump only — their tap size is left to the line. */
  a[onclick*="claude-md-modal"],
  #claude-nature-link {
    display: inline-flex !important; align-items: center;
    min-height: 44px; box-sizing: border-box;
    font-size: 12px !important;
  }
  /* The gradient text lives in the inner span; it inherits the 12px above, but
     pin it so the -webkit-text-fill gradient span can't fall back to 9px. */
  a[onclick*="claude-md-modal"] span,
  #claude-nature-link #claude-nature-label { font-size: 12px !important; }
  /* Keep the "new since last visit" dot small — it is decoration, not text. */
  #claude-nature-new-dot { font-size: 0 !important; }

  /* Wordmark: a real tap target for the root-file link, hit area only (no visual
     change — the 20px wordmark just gets vertical padding to reach 44px). */
  .pp-header h1 > a:first-child {
    display: inline-flex; align-items: center;
    min-height: 44px; box-sizing: border-box;
  }

  /* Welcome-card buttons (Watch live / Search): 12px text, 44px tall. */
  .welcome-card-action {
    font-size: 12px !important;
    min-height: 44px; box-sizing: border-box;
    display: inline-flex; align-items: center; justify-content: center;
    padding: 6px 14px !important;
  }

  /* Remaining sub-12px chrome fonts flagged by the audit. */
  .pp-progress-pct { font-size: 12px !important; }
  .detail-empty { font-size: 12px !important; }

  /* ── mobile-audit: SPA-view small text + controls (other pages) ──
     The dense desktop chrome across the live feed / sorrys / axiom-simulator
     views renders down to 8-10px and its pill/sort controls to ~20px on phone.
     Lift readable text to the 12px floor and interactive controls to a 44px tap.
     !important because several of these are set in per-view inline <style> or
     style="…" blocks (shell.js) that would otherwise win the cascade. Phone-only. */
  /* Live feed */
  /* (.hardnow-* are absent here on purpose — the chip is display:none on phone.) */
  .feed-title, .feed-ctx-title, .feed-ctx-pct, .event-type, .event-session-sep,
  .thread-count, .thread-label, .plg-conf { font-size: 12px !important; }
  .feed-lens-pill {
    font-size: 12px !important;
    min-height: 44px; box-sizing: border-box; padding: 4px 14px;
    display: inline-flex; align-items: center;
  }
  .thread-bar { min-height: 44px; box-sizing: border-box; }
  /* Sorrys view */
  .sorry-card-file, .sorry-card-badge, .sorry-filter-label { font-size: 12px !important; }
  /* Axiom-discharge simulator */
  .ax-sort-btn {
    font-size: 12px !important;
    min-height: 44px; box-sizing: border-box;
    display: inline-flex; align-items: center;
  }
  .ax-row { min-height: 44px !important; box-sizing: border-box; }
  /* The feed "Live proof activity" header is a role=button (opens the session
     briefing) — give it a real tap height. */
  .feed-title-block { min-height: 44px; box-sizing: border-box; }
  .empty { font-size: 12px !important; }

  /* Surface views (falsifiers / lessons / awareness-live / honest-history) render
     their body text with inline font-size on bare <div>/<span>/<code>/<p>, so a
     class rule can't reach them. They mount into #content, which on phone holds
     one surface at a time — the feed and graph list use classes (handled above),
     so scoping a phone-only floor to inline 9-11px text under #content lifts these
     reading surfaces to 12px without a desktop-shared JS change. */
  #content [style*="font-size:9px"],
  #content [style*="font-size:10px"],
  #content [style*="font-size:11px"] { font-size: 12px !important; }
}

.hyp-panel-toggle {
    position: fixed; top: 50%; right: 0; z-index: 9999;
    transform: translateY(-50%);
    width: 24px; height: 72px;
    background: var(--bg2); border: 1px solid var(--border);
    border-right: none; border-radius: 6px 0 0 6px;
    color: var(--text2); font-size: 14px;
    cursor: pointer; display: flex; align-items: center; justify-content: center;
    transition: background 0.2s, color 0.2s;
  }
  .hyp-panel-toggle:hover { background: var(--amber); color: #000; }
  /* #000 on .hyp-panel-toggle:hover intentional: dark text on amber bg in both themes */
  .hyp-panel-toggle.open { right: 320px; }
  .hyp-panel {
    position: fixed; top: 0; right: -320px; z-index: 9998;
    width: 320px; height: 100vh;
    background: var(--bg1); border-left: 1px solid var(--border);
    transition: right 0.25s ease;
    overflow: hidden;
  }
  .hyp-panel.open { right: 0; }
  .hyp-panel-header {
    display: flex; align-items: center; justify-content: space-between;
    padding: 10px 14px; border-bottom: 1px solid var(--border);
    font-size: 11px; color: var(--text2); text-transform: uppercase;
    letter-spacing: 0.06em;
  }
  .hyp-panel-header a {
    color: var(--amber); text-decoration: none; font-size: 10px;
  }
  .hyp-panel-header a:hover { text-decoration: underline; }
  #hypothesis-container {
    height: calc(100vh - 38px); overflow: hidden;
  }
  #hypothesis-container > iframe,
  #hypothesis-container > div {
    width: 125% !important; height: 125% !important;
    border: none !important;
    filter: invert(0.92) hue-rotate(180deg);
    transform: scale(0.8);
    transform-origin: top left;
  }

/* === Skip Navigation Link === */
.skip-nav {
  position: absolute;
  top: -100%;
  left: 16px;
  z-index: 200;
  padding: 8px 16px;
  min-height: 44px;
  box-sizing: border-box;
  display: inline-flex;
  align-items: center;
  background: var(--bg1);
  color: var(--text);
  border: 2px solid var(--amber);
  border-radius: 4px;
  font-size: 12px;
  font-weight: 600;
  text-decoration: none;
}
.skip-nav:focus {
  top: 8px;
}

/* ===== vz-* — data-viz layer for the empirical/derived stat modals (s724 redesign).
   Single-column report shell; magnitude charts are single-hue, status colors are
   reserved for verdicts and always ride with an icon + word, never color alone. */
.vz-report { padding: 26px 30px 30px; }
.vz-hero-val { font-variant-numeric: normal; letter-spacing: -0.01em; }
.vz-facts { display: flex; flex-wrap: wrap; gap: 8px; margin: 14px 0 4px; }
.vz-fact { background: var(--bg2); border: 1px solid var(--border); border-radius: 4px; padding: 7px 11px 6px; min-width: 78px; }
.vz-fact-val { font-size: 17px; font-weight: 700; color: var(--text); font-variant-numeric: normal; line-height: 1.1; }
.vz-fact-label { font-size: 8.5px; color: var(--text3); text-transform: uppercase; letter-spacing: 0.07em; margin-top: 3px; }
.vz-sec { margin: 22px 0 0; }
.vz-cols { display: grid; grid-template-columns: minmax(0,1fr) minmax(0,1fr); gap: 24px; align-items: start; }
.vz-svg { width: 100%; height: auto; display: block; }
.vz-scroll { overflow-x: auto; overflow-y: hidden; padding-bottom: 4px; }
.vz-scroll::-webkit-scrollbar { height: 6px; }
.vz-scroll::-webkit-scrollbar-thumb { background: var(--border3); border-radius: 3px; }
.vz-panel { background: var(--bg2); border: 1px solid var(--border); border-radius: 6px; padding: 12px 14px; }
.vz-flagrow { display: grid; grid-template-columns: repeat(auto-fit, minmax(230px, 1fr)); gap: 10px; }
.vz-flag-card { background: var(--bg2); border: 1px solid var(--border); border-radius: 6px; padding: 11px 13px; min-width: 0; }
.vz-badge { display: inline-flex; align-items: center; gap: 4px; font-size: 8.5px; font-weight: 700; letter-spacing: 0.05em; text-transform: uppercase; border: 1px solid; border-radius: 9px; padding: 1px 8px; white-space: nowrap; }
.vz-band-row { display: grid; grid-template-columns: minmax(140px, 1.1fr) minmax(150px, 1.6fr); gap: 6px 14px; padding: 9px 4px 10px; border-bottom: 1px solid color-mix(in srgb, var(--border) 55%, transparent); align-items: center; }
.vz-band-row:last-child { border-bottom: none; }
.vz-domrow { display: grid; grid-template-columns: minmax(108px, auto) minmax(0, 1fr) auto; gap: 10px; align-items: center; padding: 4px 2px; font-size: 10.5px; cursor: pointer; border-radius: 4px; }
.vz-domrow:hover { background: color-mix(in srgb, var(--text3) 7%, transparent); }
.vz-track { display: block; height: 9px; background: color-mix(in srgb, var(--cyan) 12%, transparent); border-radius: 4px; overflow: hidden; position: relative; }
.vz-fill { display: block; height: 100%; border-radius: 4px; background: var(--cyan); }
.vz-track-green { background: color-mix(in srgb, var(--green) 13%, transparent); }
.vz-fill-green { background: var(--green); }
.vz-waffle { display: grid; grid-template-columns: repeat(auto-fill, minmax(16px, 1fr)); gap: 3px; max-width: 360px; }
.vz-cell { aspect-ratio: 1; border-radius: 3px; border: 1px solid color-mix(in srgb, var(--text3) 30%, transparent); background: transparent; cursor: pointer; transition: transform 0.1s ease; min-width: 0; }
.vz-cell:hover { transform: scale(1.25); }
.vz-cell-on { border-color: transparent; }
.vz-legend { display: flex; flex-wrap: wrap; gap: 12px; margin-top: 8px; font-size: 9px; color: var(--text3); align-items: center; }
.vz-key { display: inline-flex; align-items: center; gap: 5px; }
.vz-swatch { width: 10px; height: 10px; border-radius: 3px; display: inline-block; flex: none; }
.vz-foot { font-size: 9.5px; color: var(--text3); line-height: 1.55; margin-top: 8px; }
.vz-exp-row { border-bottom: 1px solid color-mix(in srgb, var(--border) 50%, transparent); padding: 6px 2px 7px; font-size: 10px; }
.vz-exp-row:last-child { border-bottom: none; }
.vz-links { font-size: 9px; color: var(--text3); display: flex; gap: 9px; flex-wrap: wrap; align-items: center; margin-top: 3px; }
.vz-updown { display: grid; grid-template-columns: 1fr auto 1fr; gap: 10px; align-items: stretch; }
.vz-upcard { border-radius: 6px; padding: 10px 12px; font-size: 10px; line-height: 1.5; min-width: 0; }
.vz-uparrow { align-self: center; font-size: 16px; color: var(--text3); }
.pp-stat-micro { display: inline-block; margin-left: 5px; vertical-align: 6.5%; }
@media (max-width: 760px) {
  .vz-report { padding: 20px 16px 24px; }
  .vz-cols { grid-template-columns: 1fr; gap: 18px; }
  .vz-band-row { grid-template-columns: 1fr; gap: 5px; }
  .vz-updown { grid-template-columns: 1fr; }
  .vz-uparrow { transform: rotate(90deg); justify-self: center; }
}
/* Honesty self-test + rigor-suite modals (session 740) — the two-sided ledger,
   the run pipeline, the trust stack, the gap table, the severity ladder and the
   per-detector ledgers. The .hst-* block is SHARED by both modals (led / bar /
   chip / code / why / det / cap / limits); .rg-* adds only what the rigor panel
   needs on top. Laid out in HTML/CSS rather than SVG on purpose: the report
   modal collapses to one column under 760px, and a scaled-down SVG would drop
   its type below the legibility floor exactly where it is hardest to read. */
.hst-h { font-size: 10px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.09em; color: var(--text2); margin: 20px 0 9px; }
.hst-cap { font-size: 9.5px; color: var(--text3); line-height: 1.6; margin-top: 8px; max-width: 78ch; }
.hst-cap strong { color: var(--text2); }
.hst-cm { display: grid; grid-template-columns: minmax(76px, auto) minmax(0, 1fr) minmax(0, 1fr); gap: 6px; margin-top: 2px; }
.hst-cm-head { font-size: 9px; text-transform: uppercase; letter-spacing: 0.06em; color: var(--text3); text-align: center; align-self: end; padding-bottom: 4px; line-height: 1.35; }
.hst-cm-side { font-size: 10px; color: var(--text2); display: flex; flex-direction: column; justify-content: center; line-height: 1.35; font-weight: 600; }
.hst-cm-side span { font-size: 8.5px; color: var(--text3); font-weight: 400; margin-top: 2px; }
.hst-cm-cell { border: 1px solid var(--border); border-radius: 5px; padding: 11px 8px 10px; text-align: center; }
.hst-cm-ok { background: color-mix(in srgb, var(--green) 10%, transparent); border-color: color-mix(in srgb, var(--green) 45%, transparent); }
.hst-cm-fail { border-style: dashed; border-color: color-mix(in srgb, var(--red) 42%, transparent); background: color-mix(in srgb, var(--red) 4%, transparent); }
.hst-cm-hot { background: color-mix(in srgb, var(--red) 20%, transparent); border-style: solid; }
.hst-cm-n { font-size: 22px; font-weight: 700; line-height: 1; font-variant-numeric: tabular-nums; color: var(--text3); }
.hst-cm-ok .hst-cm-n { color: var(--green); }
.hst-cm-hot .hst-cm-n { color: var(--red); }
.hst-cm-l { font-size: 8.5px; color: var(--text3); margin-top: 6px; text-transform: uppercase; letter-spacing: 0.05em; line-height: 1.4; }
.hst-flow { display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 8px; }
.hst-step { background: var(--bg2); border: 1px solid var(--border); border-top: 2px solid var(--cyan); border-radius: 5px; padding: 9px 11px 11px; min-width: 0; }
.hst-step-n { font-size: 8.5px; font-weight: 700; letter-spacing: 0.09em; color: var(--cyan); text-transform: uppercase; }
.hst-step-t { font-size: 10.5px; font-weight: 700; color: var(--text); margin-top: 4px; }
.hst-step-c { font-size: 9px; color: var(--green); margin-top: 5px; word-break: break-word; line-height: 1.4; }
.hst-step-d { font-size: 9.5px; color: var(--text3); line-height: 1.55; margin-top: 6px; }
.hst-step-d code { color: var(--green); }
.hst-stack { display: grid; }
.hst-layer { border: 1px solid var(--border); border-radius: 5px; padding: 9px 13px 10px; background: var(--bg2); }
.hst-layer-you { border-color: color-mix(in srgb, var(--green) 55%, transparent); background: color-mix(in srgb, var(--green) 8%, transparent); }
.hst-layer-t { font-size: 10.5px; font-weight: 700; color: var(--text); }
.hst-layer-d { font-size: 9.5px; color: var(--text3); margin-top: 4px; line-height: 1.55; }
.hst-layer-d code { color: var(--green); }
.hst-here { font-size: 8px; font-weight: 700; letter-spacing: 0.05em; text-transform: uppercase; color: var(--green); border: 1px solid color-mix(in srgb, var(--green) 50%, transparent); border-radius: 9px; padding: 1px 7px; margin-left: 5px; vertical-align: 1px; }
.hst-up { font-size: 9px; color: var(--text3); text-align: center; padding: 5px 0; letter-spacing: 0.06em; }
.hst-limits { border: 1px solid color-mix(in srgb, var(--amber) 38%, transparent); border-left: 3px solid var(--amber); border-radius: 0 5px 5px 0; background: color-mix(in srgb, var(--amber) 5%, transparent); padding: 12px 15px 13px; }
.hst-limits li { font-size: 10.5px; line-height: 1.65; color: var(--text2); margin: 0 0 7px 16px; }
.hst-limits li:last-child { margin-bottom: 0; }
.hst-limits strong { color: var(--text); }
.hst-limits code { color: var(--green); background: var(--bg2); padding: 1px 5px; border-radius: 3px; font-size: 10px; }
.hst-led { border: 1px solid var(--border); border-radius: 6px; padding: 11px 14px 12px; margin-bottom: 8px; background: var(--bg2); }
.hst-led-top { display: flex; flex-wrap: wrap; align-items: baseline; gap: 8px; }
.hst-led-name { font-size: 11.5px; font-weight: 700; color: var(--text); }
.hst-led-cnt { font-size: 9px; color: var(--text3); margin-left: auto; font-variant-numeric: tabular-nums; white-space: nowrap; }
.hst-chip { font-size: 8px; font-weight: 700; letter-spacing: 0.05em; text-transform: uppercase; border: 1px solid; border-radius: 9px; padding: 1px 7px; }
.hst-bar { display: flex; height: 7px; border-radius: 4px; overflow: hidden; margin: 8px 0 7px; background: color-mix(in srgb, var(--text3) 15%, transparent); }
.hst-bar span { display: block; height: 100%; }
.hst-ask { font-size: 10.5px; color: var(--text2); line-height: 1.55; }
.hst-code { font-size: 10px; color: var(--text); background: var(--bg); border: 1px solid var(--border); border-left: 2px solid var(--green); border-radius: 4px; padding: 8px 10px; margin: 8px 0; line-height: 1.65; overflow-x: auto; white-space: nowrap; }
.hst-why { font-size: 10px; color: var(--text3); line-height: 1.65; }
.hst-why code { color: var(--green); }
.hst-why strong { color: var(--text2); }
.hst-why em { color: var(--text2); font-style: normal; border-bottom: 1px dotted color-mix(in srgb, var(--text3) 55%, transparent); }
.hst-det { margin-top: 9px; }
.hst-det > summary { font-size: 9.5px; color: var(--text3); cursor: pointer; list-style: none; line-height: 1.5; }
.hst-det > summary::-webkit-details-marker { display: none; }
.hst-det > summary::before { content: "+"; display: inline-block; width: 12px; color: var(--text2); font-weight: 700; }
.hst-det[open] > summary::before { content: "-"; }
.hst-det > summary:hover { color: var(--text2); }
.hst-det > summary code { color: var(--text3); }
.hst-fix { display: flex; flex-wrap: wrap; gap: 4px; margin-top: 8px; }
.hst-fix span { font-size: 9px; border: 1px solid; border-radius: 3px; padding: 1px 6px; line-height: 1.6; }
.rg-gap { width: 100%; border-collapse: collapse; font-size: 10.5px; margin-top: 2px; }
.rg-gap th { text-align: left; font-size: 8.5px; text-transform: uppercase; letter-spacing: 0.07em; color: var(--text3); font-weight: 700; padding: 0 10px 6px 0; border-bottom: 1px solid var(--border); }
.rg-gap th em { font-style: normal; color: var(--text2); }
.rg-gap td { padding: 7px 10px 7px 0; border-bottom: 1px solid color-mix(in srgb, var(--border) 45%, transparent); line-height: 1.5; vertical-align: top; }
.rg-gap td:first-child { color: var(--text); width: 44%; }
.rg-gap td:last-child { color: var(--text3); padding-right: 0; }
.rg-gap tr:last-child td { border-bottom: none; }
.rg-gap code { color: var(--green); }
.rg-cut { display: flex; align-items: baseline; gap: 10px; margin-top: 4px; font-size: 8.5px; color: var(--text3); letter-spacing: 0.04em; }
.rg-cut-mark { color: var(--amber); white-space: nowrap; overflow: visible; text-align: right; flex: none; }
.rg-cut-rest { flex: 1; text-align: right; }
.rg-terms { display: grid; gap: 4px; margin-top: 8px; }
.rg-term { display: grid; grid-template-columns: minmax(120px, 30%) minmax(0, 1fr) auto; gap: 9px; align-items: center; font-size: 9.5px; color: var(--text3); }
.rg-term-l { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.rg-term-n { font-variant-numeric: tabular-nums; color: var(--text2); }
@media (max-width: 760px) {
  .hst-flow { grid-template-columns: 1fr; }
  .hst-cm { grid-template-columns: minmax(56px, auto) minmax(0, 1fr) minmax(0, 1fr); gap: 4px; }
  .hst-cm-n { font-size: 18px; }
  .hst-cm-cell { padding: 9px 5px 8px; }
  .hst-led-cnt { margin-left: 0; }
  .rg-gap td:first-child { width: 48%; padding-right: 14px; }
  .rg-gap th:first-child { padding-right: 14px; }
  .rg-cut-rest { display: none; }
  .rg-term { grid-template-columns: minmax(90px, 42%) minmax(0, 1fr) auto; gap: 6px; }
}
`;
