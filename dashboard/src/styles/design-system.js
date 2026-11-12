import { LEDGER_CSS } from './honest-ledger.js';
// Observatory design system. This is the shared presentation contract for the
// SPA, Atlas and standalone pages. Domain figures keep their authored geometry.
// It loads after responsive.js, so its tier rules (header, touch targets,
// landscape) win on cascade order; the legacy tier layout stays in
// responsive.js. These rules give surfaces and interactions a common visual
// language. See dashboard/DESIGN.md.
export const FOUNDATION_CSS = String.raw`@layer tokens, base, components, utilities;
@layer tokens {
  :root { --pp-font-floor: 0.6875rem; }
}
${LEDGER_CSS}
html { -webkit-text-size-adjust:100%; text-size-adjust:100%; }
body { font-family:var(--font-ui); font-size:var(--fs-md); line-height:1.5; }
button,input,select,textarea { font-family:var(--font-ui); }
button,a,input,select,textarea,summary { -webkit-tap-highlight-color:transparent; }
button,select,summary,[role="button"] { touch-action:manipulation; }
button:disabled,input:disabled,select:disabled { opacity:.55; cursor:not-allowed; }
::selection { background:color-mix(in srgb,var(--accent) 24%,transparent); color:var(--heading-color); }
:focus-visible { outline:2px solid var(--focus-ring); outline-offset:3px; }
a { text-underline-offset:.2em; }
code,pre,kbd,samp { font-family:var(--font-mono); }
pre { tab-size:2; }
input[type="search"]::-webkit-search-cancel-button { cursor:pointer; }
input[type="checkbox"],input[type="radio"],input[type="range"] { accent-color:var(--accent); }
input::placeholder,textarea::placeholder { color:var(--text3); opacity:1; }
table { font-variant-numeric:tabular-nums; }
button,a,summary { transition:background-color var(--motion-fast) var(--motion-ease),border-color var(--motion-fast) var(--motion-ease),color var(--motion-fast) var(--motion-ease); }
@media (prefers-reduced-motion:reduce) {
  *,*::before,*::after { scroll-behavior:auto!important; animation-duration:.01ms!important; animation-iteration-count:1!important; transition-duration:.01ms!important; }
}
@media (forced-colors:active) {
  :focus-visible { outline:2px solid Highlight!important; }
  button,a,[role="button"],input,select { forced-color-adjust:auto; }
}
`;

export const APP_DESIGN_CSS = String.raw`
/* Identity and workspace. The full evidence strip gets the full row. */
#header { padding:16px 24px 12px; background:var(--bg); }
#content { padding:0 24px; }
#footer { padding:8px 24px; color:var(--text3); }
.pp-header { align-items:center; gap:4px 24px; margin-bottom:8px; }
.pp-header-left { display:flex!important; align-items:center!important; gap:10px!important; flex:1 1 260px!important; }
.pp-header-title { display:flex!important; flex-direction:column; margin:0!important; justify-content:center!important; align-self:center!important; gap:3px; }
.pp-header h1 { font-family:var(--font-reading); font-size:30px; line-height:1.1; font-weight:600; letter-spacing:-.035em; align-items:center!important; }
.pp-subtitle { flex:1 1 100%; margin:0; font-size:13px; line-height:1.35; color:var(--text2); }
.pp-logo-col { display:flex!important; align-self:stretch; flex-direction:row!important; align-items:stretch!important; margin:0!important; width:30px; flex:0 0 30px!important; }
.pp-logo-col .logo-wrap { position:relative; width:100%; height:38px; min-height:38px; }
.pp-logo-col .logo-wrap > svg { position:absolute; top:0; bottom:0; left:50%; width:auto!important; height:100%!important; max-width:none; transform:translateX(-50%); }
/* The 30px logo column has no room for the document links: a desktop
   Claude.Nature chip overflowed onto the wordmark and took its clicks. The
   same document destinations remain in Explore > Docs at every width. */
.pp-logo-col .pp-meta-link { display:none!important; }
.pp-header-nav { display:flex; align-items:center; gap:6px!important; flex:0 1 auto!important; margin-left:auto!important; }
.nav-link { min-height:38px; padding:6px 12px; border:1px solid var(--border2); border-radius:var(--radius-sm); background:var(--bg1); color:var(--text2); font:600 14px/1.2 var(--font-ui); }
.nav-link:hover { background:var(--bg2); color:var(--heading-color); border-color:var(--accent); }
.pp-search-button { display:inline-flex; align-items:center; justify-content:center; gap:7px; cursor:pointer; }
.pp-search-button svg { flex:0 0 auto; }
.nav-link.active { background:var(--accent-soft); color:var(--accent); border-color:color-mix(in srgb,var(--accent) 24%,var(--border)); }
.nav-link.active::after { content:''; height:4px; width:4px; border-radius:50%; background:currentColor; margin-left:7px; }
/* Recent activity colors the Live label and border without changing its size. */
.nav-link[data-nav="live"].is-live { border-color:currentColor; animation:live-nav-rainbow 12s linear infinite; }
@keyframes live-nav-rainbow {
  0%,100% { color:var(--red); }
  16.667% { color:color-mix(in srgb,var(--red),var(--amber)); }
  33.333% { color:var(--amber); }
  50% { color:var(--green); }
  66.667% { color:var(--blue); }
  83.333% { color:var(--purple); }
}
@media (prefers-reduced-motion:reduce) {
  .nav-link[data-nav="live"].is-live { animation:none; color:var(--accent); }
}
.pp-header-nav #stickbug-canvas { display:none; }
.stickbug-speech { position:static; font-size:12px; padding:6px 10px; border:1px solid var(--border); background:var(--bg1); color:var(--text2); box-shadow:none; }
.stickbug-speech::before { display:none; }
.pp-header-nav .stickbug-speech { display:none; }
#stats-inline { width:100%; min-width:0; padding-top:0; }
.pp-stats { margin:0!important; gap:4px; align-items:stretch; }
.pp-metric-group { --metric-accent:var(--accent); display:flex; flex-wrap:wrap; align-content:flex-start; align-items:center; gap:2px 4px; min-width:0; padding:4px 6px; border:1px solid var(--border); border-left:3px solid color-mix(in srgb,var(--metric-accent) 65%,var(--border)); border-radius:var(--radius-sm); background:color-mix(in srgb,var(--metric-accent) 3%,var(--bg1)); }
.pp-metric-proof { width:100%; }
.pp-metric-proof .hardnow-decl { max-width:18ch; }
.pp-metric-physics { --metric-accent:var(--cyan); }
.pp-metric-integrity { --metric-accent:var(--amber); }
.pp-metric-narrative { --metric-accent:var(--purple); }
.pp-metric-heading,.pp-metric-group .pp-stat-grouplabel { flex-basis:100%; margin:0!important; padding:0!important; border:0!important; font:600 11px/1.3 var(--font-ui); text-transform:uppercase; letter-spacing:.1em; color:var(--text2); opacity:1!important; }
.pp-metric-proof .pp-metric-heading { flex:0 0 auto; max-width:72px; margin:0 4px 0 0!important; }
.pp-stats .pp-stats-extra { display:grid; grid-template-columns:1.75fr .9fr 1.1fr; gap:4px; width:100%; }
.pp-stat { align-items:center; gap:4px; }
.pp-stat-clickable { min-height:32px; padding:4px 8px; margin:0; border:1px solid var(--border); border-radius:var(--radius-sm); background:var(--bg1); }
.pp-stat-clickable:hover { border-color:var(--accent); background:var(--accent-soft); }
.pp-metric-group .pp-stat-clickable { min-height:24px; padding:1px 4px; }
.pp-stats-extra .pp-stat-clickable { background:transparent; border-color:transparent; }
.pp-stats-extra .pp-stat-clickable:hover { background:var(--accent-soft); border-color:var(--accent); }
/* base.js marks focus with an amber underline and outline:none; the
   transparent border above cancels that underline, so these pills take the
   shared focus outline instead. */
.pp-stats-extra .pp-stat-clickable:focus-visible { outline:2px solid var(--focus-ring); outline-offset:2px; }
.pp-stat-value { font:600 14px/1.2 var(--font-mono); font-variant-numeric:tabular-nums; }
.pp-stat-label { font:600 12px/1.25 var(--font-ui); text-transform:none; letter-spacing:0; }
.pp-stat-label > span { font-size:11px!important; opacity:1!important; }
.pp-stat-sub,.pp-progress-pct { font-size:12px; }
.pp-stat-sep { display:none; }
.pp-stat-grouplabel { font:600 11px/1.2 var(--font-ui); letter-spacing:.09em; opacity:1; color:var(--text3); }
.pp-progress-bar { width:58px; height:5px; }
.pp-summary-links { display:flex; flex-wrap:wrap; gap:6px 20px; width:100%; border-top:1px solid var(--border); padding-top:7px; }
.pp-summary-links > div { margin:0!important; padding:0!important; flex:0 1 auto; font-size:12px; }
.pp-summary-links a { display:inline-flex; flex-wrap:nowrap; align-items:center; min-height:28px; font:500 13px/1.4 var(--font-ui); color:var(--accent); }
.pp-summary-links #roadmap-summary span { display:none; }
.pp-summary-links #roadmap-summary a::after { content:' ↗'; margin-left:4px; }
.pp-summary-compact { display:none; }
.pp-sync { font-size:12px; }

/* Reusable interaction families: tools, segmented choices and filters. */
:is(.graph-controls,.graph-search-bar,.feed-header,.lean-toolbar,.sc-controls,.po-hero,.rm-hero) :is(button,select,input),
:is(.feed-lens-pill,.sorry-filter-pill,.lean-tool-btn,.lean-copy,.hb-load-earlier,.intel-link,.live-subnav button,.mreport-related-chip) {
  font-family:var(--font-ui); font-size:13px; line-height:1.3; border-radius:var(--radius-sm); min-height:32px;
}
:is(.feed-lens-pill,.sorry-filter-pill,.live-subnav button).active,
:is(.sc-button,.a-btn)[aria-pressed="true"] { color:var(--accent); background:var(--accent-soft); border-color:var(--accent); }
.graph-controls { background:var(--bg1); padding:12px; gap:12px; }
.graph-controls-row { gap:8px; }
.graph-controls button { min-height:30px; font-size:12px!important; border-radius:5px!important; padding:5px 9px!important; }
.graph-controls button[aria-pressed] { color:var(--text2)!important; background:var(--bg1)!important; border-color:var(--border2)!important; }
.graph-controls button[aria-pressed="true"] { color:var(--accent)!important; background:var(--accent-soft)!important; border-color:var(--accent)!important; }
.graph-controls select { min-height:32px; font-size:12px!important; border-radius:5px; }
.graph-wrap > svg text { font-family:var(--font-ui); }
.graph-search-bar { background:var(--bg1); padding:8px 12px; }
#graph-search { font:14px var(--font-ui)!important; min-height:36px; border-radius:var(--radius-sm); }
.graph-wrap { background:var(--bg1); border-radius:var(--radius-md); }
.main-3col { grid-template-columns:minmax(0,1fr) 350px; gap:16px; }
.detail-panel,.journal-panel,.heartbeats-panel,.feed,.sc-live .sc-context { border:1px solid var(--border); border-radius:var(--radius-md); background:var(--bg1); box-shadow:var(--shadow-sm); }
.detail-panel { padding:18px; }
.detail-content { padding:0; font:14px/1.6 var(--font-ui); }
.detail-name { font-size:20px; line-height:1.25; overflow-wrap:anywhere; }
.detail-header { flex-wrap:wrap; gap:8px; }
.detail-meta,.detail-dep,.detail-sorry-desc { font-size:13px; line-height:1.5; }
.detail-badge,.detail-section-title { font:600 11px/1.4 var(--font-ui); letter-spacing:.06em; }
.detail-section { margin-bottom:18px; }
.detail-narrative,.detail-desc { font-size:14px; line-height:1.65; }
.detail-empty { font-size:14px; min-height:100px; }
.detail-sorry-name { font:500 12px/1.5 var(--font-mono); overflow-wrap:anywhere; }
.detail-content a { color:var(--accent); }
.detail-goal-state-code { font-size:12px; }
.plg-card { padding:12px; border-radius:var(--radius-sm); gap:8px 12px; }
.plg-analogy { font-size:13px; line-height:1.6; }
.plg-conf { font:600 11px/1.4 var(--font-ui); padding:3px 8px; }
.plg-breaks { font-size:12px; }
.graph-mode-btn { font:600 13px var(--font-ui); border-radius:var(--radius-sm); }
.graph-mode-btn[aria-pressed="true"] { color:var(--accent); border-color:var(--accent); background:var(--accent-soft); }
.graph-mode-hint { font-size:12px; color:var(--text2); }
.panel-title { font-size:12px; letter-spacing:.09em; padding-bottom:10px; }
.graph-list-phase { background:var(--bg2); color:var(--text2); font-size:12px; letter-spacing:.08em; }
.graph-list-item { padding:12px 14px; min-height:56px; background:var(--bg1); border-bottom-color:var(--border); }
.graph-list-item:hover { background:var(--accent-soft); }
.graph-list-name { font-size:15px; }

/* Live research: three reading surfaces, one set of panel and type rules. */
.sc-live { --sc-prose:var(--font-ui); }
.sc-live .sc-controls { background:var(--bg1); border-color:var(--border); border-radius:var(--radius-md); padding:10px 14px; }
.sc-live .sc-controls label { font-size:13px; }
.sc-live select,.sc-live .sc-button { border-radius:var(--radius-sm); background:var(--bg1); border-color:var(--border2); min-height:44px; }
.journal-header,.feed-header,.hb-header,.sc-live .sc-context-head { background:var(--bg1); min-height:48px; padding:12px 16px; border-bottom:1px solid var(--border); flex-shrink:0; }
.journal-header,.hb-title,.sc-live .sc-context-title { font:600 12px/1.3 var(--font-ui); letter-spacing:.09em; }
.journal-header { gap:8px; }
.journal-header > .feed-header-sep { display:none; }
.journal-header > .journal-rss { margin-left:auto; }
.journal-limits { order:2; flex:1 1 100%; min-width:0; display:flex; flex-wrap:wrap; gap:8px 12px; align-items:center; font:12px/1.4 var(--font-ui); letter-spacing:0; text-transform:none; }
.journal-limits .gauge-group { flex:0 1 auto; max-width:100%; flex-wrap:wrap; gap:5px; }
.journal-limits .gauge-group-bar { min-width:0; }
.journal-limits .feed-header-sep { display:none; }
.journal-limits :is(.feed-ctx-title,.feed-ctx-pct,.gauge-age,.gauge-reset) { font-size:11px; letter-spacing:0; }
.journal-limits .feed-ctx { flex:0 0 auto; width:auto; }
.journal-limits .feed-ctx-bar { width:50px; flex:0 0 50px; }
.journal-rss,.hb-rss,.hb-lastgen,.hb-card-date,.hb-card-session,.event-time { font:12px/1.4 var(--font-ui); }
.hb-scroll { padding:14px; gap:14px; }
.hb-card { background:transparent; border:0; border-bottom:1px solid var(--border); border-left:2px solid var(--border2); border-radius:0; padding:6px 0 16px 14px; }
.hb-card-latest { border-left-color:var(--accent); }
.hb-card-n { font:500 12px var(--font-mono); }
.hb-card-title { font:600 19px/1.25 var(--font-reading); margin:8px 0; color:var(--heading-color); }
.hb-card-body { font:16px/1.65 var(--font-ui); color:var(--text); }
.hb-card-body h2,.hb-card-body h3 { font:600 16px/1.4 var(--font-ui); margin:14px 0 6px; }
.journal-entry { border-bottom:1px solid var(--border); }
.journal-entry-header { padding:14px 16px; }
.journal-session { font:500 13px var(--font-mono); }
.journal-entry-title { font:600 16px/1.4 var(--font-ui); }
.journal-entry-body,.journal-entry .journal-body,.journal-entry .journal-content { font:16px/1.65 var(--font-ui); padding:0 18px 18px; }
.sc-live .sc-outcome { font-size:16px; line-height:1.65; }
.sc-live .sc-title { font-family:var(--font-reading); font-size:23px; letter-spacing:-.01em; }
.event { padding:16px; border-bottom:1px solid var(--border); }
.event-header { align-items:center; gap:8px; margin-bottom:8px; }
.event-type { font:600 11px/1.3 var(--font-ui); letter-spacing:.06em; }
/* A label is 11px text and needs 4.5:1. These event hues fall short as text in
   one theme (3.1-4.5:1), so the label takes a darker (light) or lighter (dark)
   value of the same hue; icons and row borders keep the theme.js value. */
.event-type { --warning-text:light-dark(#8a6408,#f59e0b); --ev-pattern:light-dark(#0b6f66,#14b8a6); --ev-pivot:light-dark(#b24f0f,#e86710); --ev-deadend:light-dark(#73675c,#a8998a); --ev-counterexample:light-dark(#b52020,#e55b5b); --ev-axiom-alarm:light-dark(#cc3333,#f05050); }
.event-target { font:500 13px/1.45 var(--font-mono); overflow-wrap:anywhere; }
.event-message { font:15px/1.65 var(--font-ui); color:var(--text); }
.event-code,.detail-goal-state-code,.lean-source,.lean-line,.inverter-widget { font-family:var(--font-mono); }
.event-code { font-size:12px; line-height:1.6; }
.thread-bar { min-height:38px; padding:8px 14px; }
.thread-label { font:500 12px var(--font-mono); }
.hardnow-decl { font-family:var(--font-mono); }
.narrative-banner { border-radius:var(--radius-md); background:var(--accent-soft); font-size:14px; }

/* Dialogs, inspectors, palettes and menus share a quiet, legible surface. */
.modal-overlay { background:var(--overlay-bg); backdrop-filter:blur(4px); }
.modal-content { background:var(--bg1); border:1px solid var(--border2); border-radius:var(--radius-lg); box-shadow:var(--modal-shadow); padding:28px; animation:none; }
.modal-content h2 { font-family:var(--font-reading); font-size:30px; font-weight:500; letter-spacing:-.02em; }
.modal-body { font-family:var(--font-ui); font-size:15px; line-height:1.65; }
.modal-close,.tooltip-close { border:1px solid var(--border); border-radius:var(--radius-sm); width:36px; height:36px; color:var(--text2); background:var(--bg1); }
.modal-close:hover,.tooltip-close:hover { color:var(--heading-color); border-color:var(--accent); background:var(--accent-soft); }
.mreport-title { font:500 34px/1.15 var(--font-reading); letter-spacing:-.025em; }
.mreport-hook,.mreport-prose { font:15px/1.65 var(--font-ui); }
.mreport-hook code,.mreport-prose code,.mreport-formula { font-family:var(--font-mono); font-size:12px; }
.mreport-section-title { font-size:12px; letter-spacing:.08em; }
.proof-stories-popover,.more-popover { background:var(--bg1); border:1px solid var(--border2); border-radius:var(--radius-md); box-shadow:var(--shadow-popover); padding:10px; }
.more-section { padding:8px; }
.more-label { font:600 11px/1.4 var(--font-ui); color:var(--accent); letter-spacing:.1em; margin-bottom:6px; }
.more-item { padding:10px 12px; border-radius:var(--radius-sm); min-height:40px; }
.more-item:hover,.more-item:focus-visible { background:var(--accent-soft); color:var(--heading-color); }
.more-name { font:600 15px/1.3 var(--font-ui); color:var(--heading-color); }
.more-desc { font:13px/1.45 var(--font-ui); color:var(--text2); margin-top:3px; }
.more-stat { font:11px/1.4 var(--font-mono); color:var(--text2); }
#cmdk-box { background:var(--bg1)!important; border:1px solid var(--border2)!important; border-radius:var(--radius-lg)!important; box-shadow:var(--modal-shadow)!important; }
#cmdk-input { font:18px/1.4 var(--font-ui)!important; min-height:56px; }
.cmdk-item { font-family:var(--font-ui); font-size:15px; padding:12px 16px; }
.welcome-card { background:var(--bg1); border:1px solid var(--border2); border-top:3px solid var(--accent); border-radius:var(--radius-md); box-shadow:var(--shadow-popover); padding:20px; font:15px/1.55 var(--font-ui); }
.welcome-card h3 { font:500 25px/1.2 var(--font-reading); margin-bottom:10px; }
.welcome-card p { font-size:14px; line-height:1.55; }
.welcome-card-actions button,.welcome-card-actions a { font-size:13px; min-height:36px; }
.state-headline { font:500 26px/1.25 var(--font-reading); color:var(--heading-color); }
.state-detail,.state-sub { font:15px/1.6 var(--font-ui); color:var(--text2); }

/* Research pages use an editorial hierarchy, with explicit evidence below. */
.pp-surface { margin:0 auto; padding:30px 20px 72px; }
.pp-surface-header { margin-bottom:28px; max-width:900px; }
.pp-eyebrow { font:600 11px/1.4 var(--font-ui); letter-spacing:.13em; text-transform:uppercase; color:var(--accent); margin-bottom:10px; }
.pp-surface-header h1 { font:500 var(--fs-h1)/1.12 var(--font-reading); letter-spacing:-.025em; color:var(--heading-color); margin:0 0 12px; }
.pp-surface-lede { color:var(--text2); font-size:17px; line-height:1.6; max-width:70ch; }
.pp-surface h2 { font-family:var(--font-reading); }
.pp-surface :is(input[type="search"],input[type="text"],select) { font:14px/1.4 var(--font-ui)!important; padding:8px 12px!important; min-height:40px; max-width:100%; border-radius:var(--radius-sm)!important; background:var(--bg1)!important; border:1px solid var(--border2)!important; }
.pp-surface button { min-height:36px; border-radius:var(--radius-sm)!important; }
.pp-surface button[aria-pressed="true"] { color:var(--accent)!important; background:var(--accent-soft)!important; border-color:var(--accent)!important; }
.pp-surface .sorry-filter-pill.active { color:var(--accent); background:var(--accent-soft); border-color:var(--accent); }
.pp-surface :is(.lsn-ref,.fals-claim,.ax-dep) { overflow-wrap:anywhere; }
.pp-surface .ax-row { font-size:12px!important; min-height:44px; }
.pp-surface :is(.lsn-head,.ax-sort-btn) { font:600 12px var(--font-ui)!important; }
.pp-paper-grid { display:grid; grid-template-columns:repeat(auto-fill,minmax(min(100%,300px),1fr)); gap:18px; }
.pp-paper-card { display:flex; flex-direction:column; min-height:220px; background:var(--bg1); border:1px solid var(--border); border-radius:var(--radius-md); padding:24px; text-decoration:none; box-shadow:var(--shadow-sm); }
.pp-paper-card:hover { border-color:var(--accent); background:var(--accent-soft); }
.pp-paper-date { font:600 11px/1.4 var(--font-ui); color:var(--accent); letter-spacing:.08em; text-transform:uppercase; margin-bottom:16px; }
.pp-paper-name { font:500 26px/1.15 var(--font-reading); color:var(--heading-color); margin:0 0 12px; }
.pp-paper-thesis { font:15px/1.6 var(--font-ui); color:var(--text2); }
.pp-paper-kind { display:flex; align-items:center; justify-content:space-between; font:600 11px/1.4 var(--font-ui); letter-spacing:.08em; text-transform:uppercase; color:var(--text3); margin-top:auto; padding-top:22px; }
.pp-paper-kind > span { color:var(--accent); }
.pp-paper-card[hidden],.pp-paper-collection[hidden],.pp-paper-empty[hidden] { display:none; }
.pp-paper-scope { font:14px/1.5 var(--font-ui); color:var(--text2); border-left:2px solid var(--amber); padding-left:12px; margin:16px 0; }
.pp-paper-scope strong { display:block; font-size:11px; letter-spacing:.07em; text-transform:uppercase; color:var(--amber); margin-bottom:3px; }
.pp-paper-topics { display:flex; flex-wrap:wrap; gap:6px 12px; font:12px/1.4 var(--font-ui); color:var(--text3); }
.pp-reading-paths { margin:24px 0; border:1px solid var(--border2); border-radius:var(--radius-md); background:var(--bg1); }
.pp-reading-paths > summary { cursor:pointer; padding:16px 20px; font:600 17px/1.5 var(--font-ui); color:var(--heading-color); }
.pp-reading-paths > summary span { font-size:13px; font-weight:400; color:var(--text2); margin-left:12px; }
.pp-path-grid { display:grid; grid-template-columns:repeat(auto-fit,minmax(min(100%,260px),1fr)); gap:24px; padding:4px 20px 24px; }
.pp-path-grid section { border-top:2px solid var(--accent); padding-top:16px; }
.pp-path-grid h3 { font:500 25px/1.2 var(--font-reading); color:var(--heading-color); margin:0 0 12px; }
.pp-path-grid p,.pp-path-grid li { font:14px/1.55 var(--font-ui); color:var(--text2); }
.pp-path-grid ol { padding-left:22px; margin-bottom:0; }
.pp-path-grid li { padding:8px 0 8px 4px; }
.pp-path-grid a { color:var(--accent); display:inline-block; padding:4px 0; font-weight:600; }
.pp-path-grid li span { display:block; }
.pp-paper-filter { display:flex; flex-wrap:wrap; align-items:end; gap:12px; margin-top:28px; }
.pp-paper-filter > div:first-child { flex:2 1 260px; }
.pp-paper-filter > div:nth-child(2) { flex:1 1 220px; }
.pp-paper-filter label { display:block; font:600 13px/1.5 var(--font-ui); margin-bottom:6px; color:var(--text2); }
.pp-paper-filter :is(input,select) { box-sizing:border-box; width:100%; min-height:44px; padding:10px 12px; font:16px/1.4 var(--font-ui); border:1px solid var(--border2); border-radius:var(--radius-sm); color:var(--text); background:var(--bg1); }
.pp-paper-filter button { min-height:44px; padding:10px 16px; border:1px solid var(--border2); border-radius:var(--radius-sm); color:var(--text); background:var(--bg1); font:600 14px/1.4 var(--font-ui); cursor:pointer; }
.pp-paper-filter button:hover { border-color:var(--accent); background:var(--accent-soft); }
.pp-paper-filter > p { flex-basis:100%; font:13px/1.5 var(--font-ui); color:var(--text2); margin:0; }
.pp-paper-empty { padding:24px; margin:20px 0; border:1px dashed var(--border2); border-radius:var(--radius-md); color:var(--text2); }
.pp-collection-nav { display:flex; flex-wrap:wrap; gap:8px; margin:0 0 16px; }
.pp-collection-nav a { display:inline-flex; align-items:center; gap:12px; min-height:40px; padding:8px 12px; border:1px solid var(--border2); border-radius:var(--radius-sm); background:var(--bg1); color:var(--text); font:600 14px/1.2 var(--font-ui); text-decoration:none; }
.pp-collection-nav a:hover { border-color:var(--accent); background:var(--accent-soft); }
.pp-collection-nav a span { font:12px var(--font-mono); color:var(--accent); }
.pp-reading-note { font:14px/1.6 var(--font-ui); color:var(--text2); max-width:85ch; margin:0 0 20px; }
.pp-reading-note a,.pp-paper-subscribe a { color:var(--accent); }
.pp-paper-collection .pp-surface-section { scroll-margin-top:20px; display:flex; flex-wrap:wrap; align-items:baseline; gap:8px 16px; }
.pp-paper-collection:first-of-type .pp-surface-section { margin-top:26px; }
.pp-surface-section > span { font:12px var(--font-ui); color:var(--text3); }
.pp-reading-tools { display:grid; grid-template-columns:repeat(auto-fit,minmax(min(100%,280px),1fr)); gap:12px; }
.pp-reading-tool { display:flex; flex-direction:column; gap:8px; padding:18px; border:1px solid var(--border); border-radius:var(--radius-sm); background:var(--bg1); text-decoration:none; color:var(--text2); font:14px/1.5 var(--font-ui); }
.pp-reading-tool strong { display:flex; justify-content:space-between; gap:12px; color:var(--heading-color); font-weight:600; }
.pp-reading-tool strong span { color:var(--accent); }
.pp-reading-tool:hover { background:var(--accent-soft); border-color:var(--accent); }
.pp-paper-subscribe { display:flex; flex-wrap:wrap; gap:8px 20px; padding-top:20px; margin-top:32px; border-top:1px solid var(--border); font:13px/1.5 var(--font-ui); color:var(--text2); }
.pp-surface-section { font:500 30px/1.2 var(--font-reading); color:var(--heading-color); margin:40px 0 18px; }
.pp-observatory,.pp-roadmap { font-family:var(--font-ui); }
.pp-observatory h1,.pp-roadmap h1 { font-family:var(--font-reading); font-weight:500; font-size:var(--fs-h1); letter-spacing:-.025em; }
.pp-observatory h2,.pp-roadmap h2 { font-family:var(--font-reading); font-weight:500; font-size:28px; }
.pp-observatory .po-intro,.pp-roadmap .rm-intro { font-size:17px; line-height:1.6; max-width:70ch; }
.pp-observatory .po-card,.pp-observatory .po-evidence,.pp-roadmap .rm-receipts { border-radius:var(--radius-md); box-shadow:var(--shadow-sm); }
.pp-observatory .po-card { padding:24px; }
.pp-observatory .po-jump strong,.pp-observatory .po-score strong { font-family:var(--font-reading); font-size:36px; font-weight:500; }
.pp-observatory .po-section-number { color:var(--accent); background:var(--accent-soft); border-color:var(--border); font-family:var(--font-mono); }
.pp-observatory code,.pp-roadmap code { font-family:var(--font-mono); }
.pp-observatory .po-receipt h3,.pp-roadmap .rm-receipt h2 { font-family:var(--font-ui); font-size:13px; font-weight:600; }
.pp-roadmap .rm-body { font-family:var(--font-reading); font-size:19px; line-height:1.6; }
.pp-roadmap .rm-body p,.pp-roadmap .rm-body ul,.pp-roadmap .rm-body ol { font-size:19px!important; line-height:1.6!important; }
.pp-roadmap .rm-body h2 { margin-top:24px; }
.sorry-card { border-radius:var(--radius-md)!important; padding:18px!important; box-shadow:var(--shadow-sm); }
.sorry-card:hover { box-shadow:var(--shadow-popover); }
.sorry-card h3 { font:600 17px/1.3 var(--font-ui); }
.honest-chart text { font-family:var(--font-ui); }
.pp-paper { font-family:var(--font-reading); }
.pp-paper pre,.pp-paper code { font-family:var(--font-mono); }

/* Mobile keeps the existing single-scroll-container contract. */
@media (min-width:1024px) {
  .sc-live .sc-controls { display:flex; flex-wrap:wrap; align-items:center; gap:8px 16px; }
  .sc-live .sc-controls-row { flex:1 1 600px; min-width:0; }
  .sc-live .sc-controls label { flex-basis:160px; max-width:360px; }
  .sc-live .sc-controls > details { flex:0 0 auto; min-width:0; font-size:13px; }
  .sc-live .sc-controls > details > summary { font-size:13px; min-height:36px; padding:8px 0; }
  .sc-live .sc-controls > details[open],.sc-live .sc-controls > .sc-notice { flex-basis:100%; }
}
@media (min-width:1280px) { .pp-header-nav { max-width:64%; } }
@media (max-width:1279px) {
  .pp-summary-full { display:none; }
  .pp-summary-compact { display:inline; }
}
/* Expanded compact stats keep the collapse control beside the group title. */
@media (max-width:1279px) {
  .pp-stats:has(.pp-stats-extra.expanded) { position:relative; }
  .pp-stats:has(.pp-stats-extra.expanded) .pp-stats-toggle { position:absolute; top:3px; right:6px; z-index:1; min-height:24px; padding:0 4px; }
  .pp-stats:has(.pp-stats-extra.expanded) .pp-metric-proof .pp-metric-heading { min-height:24px; padding-right:44px!important; }
}
@media (min-width:1024px) and (max-width:1279px) {
  .pp-header-left { flex-basis:280px!important; }
  .pp-header-nav { flex-basis:auto!important; justify-content:flex-end!important; }
  .nav-link { padding:6px 9px; }
  .pp-stat-clickable { padding:4px 6px; }
  .pp-stats { column-gap:8px; }
  .main-3col { grid-template-columns:minmax(0,1fr) 310px; }
  /* The Live page needs room for both rows of its reading panels. */
  body:has(.sc-live) .pp-metric-proof { display:contents; }
  body:has(.sc-live) .pp-metric-proof .pp-metric-heading,body:has(.sc-live) .pp-metric-proof > .pp-stat:not(:first-of-type) { display:none; }
  body:has(.sc-live) .pp-stats-toggle { display:inline-flex; align-items:center; justify-content:center; min-height:36px; }
  body:has(.sc-live) .pp-stats .pp-stats-extra { display:none; }
  body:has(.sc-live) .pp-stats .pp-stats-extra.expanded { display:grid; grid-template-columns:1.75fr .9fr 1.1fr; }
  body:has(.sc-live) .pp-stats:has(.pp-stats-extra.expanded) .pp-metric-proof { display:flex; }
  body:has(.sc-live) .pp-stats:has(.pp-stats-extra.expanded) .pp-metric-proof > .pp-stat { display:inline-flex; }
  body:has(.sc-live) .pp-stats:has(.pp-stats-extra.expanded) .pp-metric-heading { display:block; max-width:none; flex-basis:100%; }
  body:has(.sc-live) #stats-inline:has(.pp-stats-extra.expanded) { max-height:min(50dvh,420px); overflow-y:auto; overscroll-behavior:contain; scrollbar-gutter:stable; }
}
@media (max-width:1023px) {
  #header { padding:12px 14px 8px; }
  .pp-header { gap:8px 12px; margin-bottom:8px; }
  .pp-header-left { flex:1 1 250px!important; gap:10px!important; }
  .pp-header h1 { font-size:30px!important; }
  .pp-logo-col { width:30px; flex-basis:30px!important; }
  .pp-subtitle { font-size:12px!important; }
  .pp-header-nav { flex-wrap:wrap; gap:4px!important; }
  .nav-link { min-height:44px; padding:8px 10px; }
  #stats-inline { padding-top:0; }
  .pp-stats { gap:5px!important; }
  .pp-metric-proof { display:contents; }
  .pp-metric-proof .pp-metric-heading,.pp-metric-proof > .pp-stat:not(:first-of-type) { display:none; }
  .pp-stats-toggle { display:inline-flex; align-items:center; justify-content:center; min-height:var(--control-touch); }
  .pp-stats .pp-stats-extra { display:none; }
  .pp-stats .pp-stats-extra.expanded { display:grid; grid-template-columns:repeat(2,minmax(0,1fr)); }
  .pp-stats-extra.expanded .pp-metric-physics { grid-column:1 / -1; }
  .pp-stats:has(.pp-stats-extra.expanded) .pp-metric-proof { display:flex; }
  .pp-stats:has(.pp-stats-extra.expanded) .pp-metric-proof > .pp-stat { display:inline-flex; }
  .pp-stats:has(.pp-stats-extra.expanded) .pp-metric-heading { display:block; max-width:none; flex-basis:100%; }
  /* Touch tiers keep the 44px tap floor (components.js, base.js), so the
     expanded collapse control gets a heading row as tall as it is. */
  .pp-stats:has(.pp-stats-extra.expanded) .pp-stats-toggle { min-height:var(--control-touch); padding:0 12px; }
  .pp-stats:has(.pp-stats-extra.expanded) .pp-metric-proof .pp-metric-heading { display:flex; align-items:center; min-height:var(--control-touch); padding-right:64px!important; }
  #stats-inline:has(.pp-stats-extra.expanded) { max-height:min(50dvh,420px); overflow-y:auto; overscroll-behavior:contain; scrollbar-gutter:stable; }
  .pp-stat-clickable { min-height:36px; padding:5px 8px; }
  .pp-metric-group .pp-stat-clickable { min-height:28px; padding:3px 4px; }
  .pp-summary-links { gap:4px 12px; padding-top:4px; }
  .pp-summary-links a { min-height:36px; }
  .main-3col { grid-template-columns:1fr; }
  .modal-content { border-radius:12px; }
  .feed-lens-pill,.sorry-filter-pill,.sc-live .sc-button,.lean-tool-btn,.graph-mode-btn { min-height:44px; }
  .welcome-card-actions :is(button,a) { display:inline-flex; align-items:center; justify-content:center; min-height:var(--control-touch); }
  /* A 44px hit area around the 30px mark, without moving the wordmark. */
  .pp-logo-col .logo-wrap::before { content:''; position:absolute; top:50%; left:50%; width:var(--control-touch); height:var(--control-touch); transform:translate(-50%,-50%); }
}
@media (max-width:599px) {
  .pp-header-left { flex-basis:100%!important; }
  .pp-header h1 { font-size:30px!important; }
  .pp-subtitle { font-size:12px!important; line-height:1.35; }
  .pp-header-nav { display:none!important; }
  .pp-summary-full { display:none; }
  .pp-summary-compact { display:inline; }
  .pp-summary-links .pp-observatory-summary { flex-wrap:nowrap; }
  .pp-metric-proof { display:contents; }
  .pp-metric-proof .pp-metric-heading { display:none; }
  .pp-metric-proof > .pp-stat { display:none; }
  .pp-metric-proof > .pp-stat:first-of-type { display:inline-flex; flex:1 1 auto; }
  .pp-metric-proof > .pp-stat:first-of-type .pp-progress { display:none; }
  .pp-metric-proof > .pp-stat:first-of-type .pp-stat-label { font-size:11px; }
  .pp-stats .pp-stats-extra { display:none; }
  .pp-stats .pp-stats-extra.expanded { display:grid; grid-template-columns:1fr; }
  .pp-stats:has(.pp-stats-extra.expanded) .pp-metric-proof { display:flex; }
  .pp-stats:has(.pp-stats-extra.expanded) .pp-metric-proof > .pp-stat { display:inline-flex; }
  .pp-stats:has(.pp-stats-extra.expanded) .pp-metric-heading { display:block; flex-basis:100%; max-width:none; }
  .pp-metric-group .pp-stat-grouplabel { min-height:0; }
  .pp-collection-nav { gap:6px; }
  .pp-collection-nav a { min-height:44px; font-size:13px; padding:8px 10px; gap:8px; }
  .pp-stats-toggle { flex:0 0 auto; }
  .alffa-wrap { transform:scale(.8); transform-origin:left center; }
  .pp-stats-toggle { font:600 13px var(--font-ui); border-radius:var(--radius-sm); }
  .pp-stat-value { font-size:13px; }
  .pp-summary-links { gap:2px 10px; }
  .pp-summary-links a { font-size:12px; }
  .bottom-tab-bar { background:var(--bg1); box-shadow:0 -4px 20px light-dark(#163b3707,#00000024); backdrop-filter:none; }
  .bottom-tab-item { font:600 11px var(--font-ui); padding:4px 8px; flex:1; border-radius:0; }
  .bottom-tab-item.active { color:var(--accent); }
  .bottom-tab-item.active .bottom-tab-icon { background:var(--accent-soft); border-radius:6px; padding:2px 12px; }
  .more-popover { border-radius:16px 16px 0 0; }
  .more-item { min-height:44px; }
  .event-message,.hb-card-body { font-size:15px; }
  .event { padding:14px; }
  .pp-observatory .po-card { padding:18px; }
  .pp-surface { padding:22px 0 64px; }
  .pp-surface :is(button,select,input[type="search"],input[type="text"]) { min-height:44px; }
  .pp-surface input { font-size:16px!important; }
  .pp-paper-card { min-height:0; padding:20px; }
}
@media (max-width:1023px) and (max-height:500px) {
  #header { padding-top:4px; padding-bottom:4px; }
  .pp-header { margin-bottom:0; }
  .pp-header-left { flex:1 1 auto!important; }
  .pp-header h1 { font-size:24px!important; }
  .pp-subtitle { display:none; }
  .pp-logo-col { width:28px; flex-basis:28px!important; }
  .pp-logo-col .logo-wrap { height:30px; min-height:30px; }
  .pp-header-nav { flex-basis:auto!important; }
  .pp-metric-proof { display:contents; }
  .pp-metric-proof .pp-metric-heading,.pp-metric-proof > .pp-stat:not(:first-of-type) { display:none; }
  .pp-stats .pp-stats-extra { display:none; }
  .pp-stats .pp-stats-extra.expanded { display:grid; grid-template-columns:repeat(2,minmax(0,1fr)); }
  .pp-stats-extra.expanded .pp-metric-physics { grid-column:1 / -1; }
  .pp-stats:has(.pp-stats-extra.expanded) .pp-metric-proof { display:flex; }
  .pp-stats:has(.pp-stats-extra.expanded) .pp-metric-proof > .pp-stat { display:inline-flex; }
  .pp-stats:has(.pp-stats-extra.expanded) .pp-metric-heading { display:block; max-width:none; }
  #stats-inline { border:0; padding-top:0; }
}

/* Summoned stickbug mode */
body.stickbug-active .pp-header-nav #stickbug-canvas { display:block!important; }
body.stickbug-active .pp-header-nav .stickbug-speech { display:inline-flex!important; }

/* Journal & PLG legibility */
.journal-body,.journal-content { font:16px/1.65 var(--font-ui); }
.plg-breaks { display:block; margin-top:4px; font-size:12.5px; line-height:1.45; color:var(--text3); border-left:2px solid var(--amber); padding-left:8px; }
.sc-journal-artwork-stage { margin:12px 0 14px; border:1px solid var(--border); border-radius:var(--radius-md); background:var(--bg2); padding:10px; overflow:hidden; }
.sc-journal-artwork-stage svg { display:block; width:100%; height:auto; max-height:280px; border-radius:var(--radius-sm); cursor:zoom-in; }
.sc-artwork-chip-btn { display:inline-flex; align-items:center; gap:6px; padding:3px 9px; border:1px solid color-mix(in srgb,var(--accent) 40%,var(--border)); border-radius:var(--radius-sm); background:var(--accent-soft); color:var(--accent); font:600 12px/1.3 var(--font-mono); cursor:pointer; }
.sc-artwork-chip-btn:hover { border-color:var(--accent); background:color-mix(in srgb,var(--accent) 18%,var(--bg1)); }

/* Causal Geodesic & Proof Path Tracer */
#graph-geodesic-strip { margin:0 0 10px; padding:10px 14px; border:1px solid color-mix(in srgb,var(--cyan) 42%,var(--border)); border-radius:var(--radius-md); background:linear-gradient(135deg,color-mix(in srgb,var(--cyan) 7%,var(--bg1)),var(--bg1)); box-shadow:var(--shadow-sm); }
.geodesic-header { display:flex; align-items:center; justify-content:space-between; gap:10px; flex-wrap:wrap; margin-bottom:8px; }
.geodesic-title { font:600 12px/1.3 var(--font-mono); text-transform:uppercase; letter-spacing:.08em; color:var(--cyan); display:inline-flex; align-items:center; gap:6px; }
.geodesic-controls { display:flex; align-items:center; gap:6px; flex-wrap:wrap; }
.geodesic-select { height:30px; padding:2px 8px; border:1px solid var(--border2); border-radius:var(--radius-sm); background:var(--bg2); color:var(--text); font:12px var(--font-ui); max-width:190px; }
.geodesic-hop { flex:0 0 auto; min-width:135px; max-width:195px; padding:7px 10px; border:1px solid var(--border2); border-radius:var(--radius-sm); background:var(--bg1); cursor:pointer; transition:border-color .15s,transform .15s; text-align:left; }
.geodesic-hop:hover { border-color:var(--cyan); transform:translateY(-1px); }
.geodesic-hop.is-selected { border-color:var(--cyan); background:color-mix(in srgb,var(--cyan) 10%,var(--bg1)); }
.geodesic-hop-top { display:flex; align-items:center; justify-content:space-between; gap:4px; font:600 11px/1.2 var(--font-mono); color:var(--text3); margin-bottom:3px; }
.geodesic-hop-name { font:600 12.5px/1.25 var(--font-ui); color:var(--heading-color); white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
.geodesic-hop-role { font:11px/1.3 var(--font-ui); color:var(--text2); margin-top:2px; display:-webkit-box; -webkit-line-clamp:2; -webkit-box-orient:vertical; overflow:hidden; }
.geodesic-arrow { display:flex; align-items:center; color:var(--cyan); font:700 13px var(--font-mono); padding:0 2px; }
@keyframes geodesicEdgePulse { 0% { stroke-dashoffset:24; } 100% { stroke-dashoffset:0; } }
.edge-geodesic-active { stroke:var(--cyan)!important; stroke-width:2.8px!important; stroke-dasharray:8 4!important; opacity:1!important; animation:geodesicEdgePulse .9s linear infinite; }

/* Oracle Dice button & Empty Mascot */
.detail-empty-mascot { display:flex; flex-direction:column; align-items:center; text-align:center; padding:18px 14px; gap:10px; }
.detail-empty-mascot img,.detail-empty-mascot object { width:100%; max-width:220px; height:auto; border-radius:var(--radius-md); }
.oracle-dice-btn { display:inline-flex; align-items:center; gap:6px; padding:6px 12px; border:1px solid color-mix(in srgb,var(--amber) 50%,var(--border2)); border-radius:var(--radius-sm); background:color-mix(in srgb,var(--amber) 12%,var(--bg1)); color:var(--heading-color); font:600 12.5px/1.2 var(--font-ui); cursor:pointer; transition:transform .12s,border-color .15s; }
.oracle-dice-btn:hover { border-color:var(--amber); background:color-mix(in srgb,var(--amber) 20%,var(--bg1)); transform:translateY(-1px); }

/* 4-Tab Node Inspect Navigation & Cognitive Autopsy */
.detail-tabs-bar { display:flex; gap:4px; padding:6px 0 8px; margin:6px 0 10px; border-bottom:1px solid var(--border); position:sticky; top:0; background:var(--bg1); z-index:4; flex-wrap:wrap; }
.detail-tab-btn { flex:1 1 auto; min-height:28px; padding:4px 8px; border:1px solid var(--border); border-radius:var(--radius-sm); background:var(--bg2); color:var(--text2); font:600 11.5px/1.2 var(--font-ui); cursor:pointer; text-align:center; }
.detail-tab-btn:hover { color:var(--heading-color); border-color:var(--accent); }
.detail-tab-btn.active { background:var(--accent-soft); color:var(--accent); border-color:var(--accent); }
.detail-tab-pane[data-tab-hidden="true"] { display:none; }
.cog-autopsy-ribbon { display:flex; flex-direction:column; gap:8px; margin:8px 0; }

/* Self-Referential Mirror (/awareness/live) */
.aware-mirror-panel { margin:18px 0 24px; padding:18px 20px; border:1px solid color-mix(in srgb,var(--purple) 38%,var(--border2)); border-radius:var(--radius-md); background:linear-gradient(145deg,color-mix(in srgb,var(--purple) 6%,var(--bg1)),var(--bg1)); }
.aware-archetype-banner { padding:14px 16px; border:1px solid var(--border2); border-left:4px solid var(--accent); border-radius:var(--radius-sm); background:var(--bg2); margin:12px 0; }

/* Session Art & Haiku Lightbox */
.art-lightbox-backdrop { position:fixed; inset:0; z-index:9999; background:rgba(8,12,18,.86); backdrop-filter:blur(6px); display:flex; align-items:center; justify-content:center; padding:20px; }
.art-lightbox-card { width:min(1040px,95vw); max-height:90vh; display:flex; flex-direction:column; background:var(--bg1); border:1px solid var(--border2); border-radius:var(--radius-lg); overflow:hidden; box-shadow:var(--modal-shadow); }
.art-lightbox-header { display:flex; align-items:center; justify-content:space-between; gap:12px; padding:12px 16px; background:var(--bg2); border-bottom:1px solid var(--border); }
.art-lightbox-stage { flex:1 1 auto; min-height:220px; max-height:60vh; display:flex; align-items:center; justify-content:center; padding:16px; background:var(--bg); overflow:auto; }
.art-lightbox-stage svg { max-width:100%; max-height:54vh; width:auto; height:auto; display:block; }
.art-lightbox-meta { padding:12px 16px; font-size:12px; line-height:1.55; color:var(--text2); border-top:1px solid var(--border); background:var(--bg1); }

/* Living Proof Lighthouse Banner & Cascade Ripple */
:root[data-theme="light"] {
  --green-dim: rgba(26, 127, 55, 0.12);
  --amber-dim: rgba(154, 103, 0, 0.12);
  --cyan-dim: rgba(9, 105, 218, 0.12);
  --red-dim: rgba(207, 34, 46, 0.12);
  --purple-dim: rgba(130, 80, 223, 0.12);
}
.living-lighthouse { display:flex; align-items:center; gap:10px; margin:0 0 8px; padding:8px 12px; border:1px solid color-mix(in srgb,var(--amber) 38%,var(--border)); border-radius:var(--radius-md); background:linear-gradient(135deg,color-mix(in srgb,var(--amber) 8%,var(--bg1)),var(--bg1)); box-shadow:var(--shadow-sm); }
.living-lighthouse.is-collapsed .lh-actions { display:none; }
.lh-beacon { width:8px; height:8px; border-radius:50%; background:var(--green); box-shadow:0 0 8px var(--green); flex-shrink:0; }
.lh-body { flex:1 1 auto; min-width:0; display:flex; align-items:center; justify-content:space-between; gap:8px 12px; flex-wrap:wrap; }
.lh-kicker { font:700 11px/1 var(--font-mono); text-transform:uppercase; letter-spacing:.08em; color:var(--amber); padding:2px 6px; border:1px solid color-mix(in srgb,var(--amber) 40%,var(--border)); border-radius:10px; }
.lh-headline { font:12px/1.4 var(--font-ui); color:var(--text); flex:1 1 260px; min-width:0; }
.lh-actions { display:flex; align-items:center; gap:6px; flex-wrap:wrap; }
.lh-btn { padding:3px 8px; border:1px solid var(--border2); border-radius:var(--radius-sm); background:var(--bg2); color:var(--text); font:600 11px/1.3 var(--font-mono); cursor:pointer; transition:border-color .15s,background .15s; }
.lh-btn:hover { border-color:var(--cyan); color:var(--cyan); }
.lh-btn-amber { border-color:color-mix(in srgb,var(--amber) 45%,var(--border)); color:var(--amber); }
.lh-btn-green { border-color:color-mix(in srgb,var(--green) 45%,var(--border)); color:var(--green); }
.lh-collapse-btn { background:transparent; border:0; color:var(--text3); cursor:pointer; font-size:12px; padding:2px 6px; }
@keyframes cascadeRippleExpand {
  0% { r:8px; stroke-width:3px; opacity:0.95; }
  100% { r:54px; stroke-width:0.5px; opacity:0; }
}
.cascade-ripple-ring { fill:none; pointer-events:none; animation:cascadeRippleExpand 1.35s cubic-bezier(0.16,1,0.3,1) forwards; }
/* Compact observatory chrome: two metric lines; details float over the workspace. */
#header { padding:8px 20px 6px; overflow:visible; position:relative; z-index:20; }
.pp-header { flex-wrap:nowrap; gap:14px; margin-bottom:5px; }
.pp-header-left { flex:0 0 auto!important; }
.pp-header-title { flex:0 0 auto!important; }
.pp-header h1 { font-size:27px!important; }
.pp-subtitle { display:none; }
.pp-header-nav { flex:0 0 auto!important; flex-wrap:nowrap!important; max-width:none; gap:5px!important; }
.pp-header .nav-link { min-height:34px; padding:5px 10px; font-size:13px; }
.pp-header-progress { flex:1 1 340px; min-width:0; align-self:center; display:flex; align-items:center; gap:6px; }
.pp-header-progress #progress-summary { min-width:0; flex:1; }
.pp-header-progress #roadmap-summary { flex:none; }
.pp-header-progress #roadmap-summary a { font-size:11px; color:var(--accent); }
.pp-header-progress #roadmap-summary span { display:none; }
.pp-progress-latest { display:flex; align-items:center; min-width:0; gap:6px; }
.pp-observatory-summary { display:flex; flex:1; min-width:0; flex-direction:column; gap:2px; color:var(--text); text-decoration:none; }
.pp-latest-meta { display:flex; align-items:center; gap:7px; min-width:0; font:11px/1.3 var(--font-ui); color:var(--text2); white-space:nowrap; }
.pp-latest-meta strong { color:var(--accent); font-weight:700; }
.pp-latest-meta > span { overflow:hidden; text-overflow:ellipsis; }
.pp-latest-meta time { margin-left:auto; font-variant-numeric:tabular-nums; }
.pp-latest-headline { display:block; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; font:600 13px/1.4 var(--font-ui); }
.pp-latest-roadmap { display:flex; align-items:center; justify-content:center; flex:0 0 28px; min-height:32px; border:1px solid var(--border); border-radius:4px; color:var(--accent); text-decoration:none; }
#stats-inline { position:relative; max-height:none!important; overflow:visible!important; }
#stats-inline .pp-stats { display:grid; grid-template-columns:minmax(0,1fr) auto; grid-template-rows:28px 26px; gap:2px 5px!important; position:relative; }
#stats-inline .pp-metric-proof { display:flex!important; flex-wrap:nowrap; width:auto; grid-column:1; padding:1px 4px; overflow:hidden; }
#stats-inline .pp-metric-proof > .pp-stat { display:inline-flex; flex:none; }
#stats-inline .pp-metric-proof .pp-metric-heading { display:none!important; }
#stats-inline .pp-stats-toggle { display:inline-flex; align-items:center; justify-content:center; grid-column:2; grid-row:1; position:static; min-height:26px; padding:2px 8px; border:1px solid var(--border); border-radius:4px; font-size:11px; color:var(--text2); background:var(--bg1); }
#stats-inline .pp-stats .pp-stats-extra { display:flex; grid-column:1 / -1; grid-row:2; gap:8px; width:100%; min-width:0; overflow:hidden; }
#stats-inline .pp-stats-extra .pp-metric-group { display:flex; flex:0 1 auto; flex-wrap:nowrap; overflow:hidden; border:0; padding:0; gap:5px; background:none; }
#stats-inline .pp-stats-extra .pp-stat { flex:none; }
#stats-inline .pp-metric-group .pp-stat-clickable { min-height:24px; padding:1px 4px; }
#stats-inline .pp-stat-value { font-size:12px; }
#stats-inline .pp-stat-label { font-size:11px; white-space:nowrap; }
#stats-inline .pp-stat-grouplabel { display:none; }
#stats-inline .pp-stats-extra .pp-metric-narrative { margin-left:auto; }
#stats-inline .pp-stats-extra.expanded { position:absolute; top:calc(100% + 5px); left:0; right:0; z-index:90; width:auto; display:grid; grid-template-columns:repeat(3,minmax(0,1fr)); max-height:min(50vh,360px); overflow-y:auto; padding:12px; background:var(--bg1); border:1px solid var(--border2); border-radius:6px; box-shadow:var(--shadow-lg); }
#stats-inline .pp-stats-extra.expanded .pp-metric-group { flex-wrap:wrap; overflow:visible; margin:0; align-content:start; }
#stats-inline .pp-stats-extra.expanded .pp-stat-grouplabel { display:block; flex-basis:100%; }
#stats-inline .pp-stats-extra.expanded .pp-stat { display:inline-flex!important; }
#detail-panel .detail-empty { display:flex; flex-direction:column; align-items:stretch; gap:12px; min-height:0; padding:22px 18px; text-align:left; font-style:normal; overflow:hidden; }
#detail-panel .detail-empty strong { font:600 24px/1.2 var(--font-reading); color:var(--heading-color); }
#detail-panel .detail-empty p { font:14px/1.5 var(--font-ui); color:var(--text2); margin:0; }
#detail-panel .detail-empty > div { width:100%; max-width:none!important; }
#detail-panel .detail-empty .geodesic-hop { display:flex; align-items:center; white-space:normal; text-align:left; gap:8px; }
.live-status-bar { padding:0!important; display:block!important; width:100%; }
.live-status-bar #host-status-slot { width:100%; }
.sc-selection { display:flex; align-items:center; justify-content:space-between; gap:12px; padding:5px 10px; font-size:12px; }
.sc-selection a { color:var(--accent); }
#content:has(.sc-live) { padding:0 12px!important; }
@media (max-width:1350px) {
  #stats-inline .pp-metric-physics .pp-stat:nth-last-child(-n+2),#stats-inline .pp-metric-narrative .pp-stat:not(:last-child) { display:none; }
  .pp-latest-meta > span { display:none; }
}
@media (max-width:1023px) {
  #header { padding:6px 12px; }
  .pp-header { display:grid; grid-template-columns:auto minmax(0,1fr); gap:4px 12px; }
  .pp-header-left { display:flex!important; grid-column:1; grid-row:1; }
  .pp-header-progress { grid-column:2; grid-row:1; }
  .pp-header-nav { grid-column:1 / -1; grid-row:2; justify-content:flex-start!important; margin-left:0!important; }
  .pp-header .nav-link { min-height:44px; }
  #stats-inline .pp-stats { grid-template-rows:32px 24px; }
  #stats-inline .pp-metric-proof > .pp-stat:not(:first-of-type) { display:none; }
  #stats-inline .pp-metric-proof > .pp-stat:nth-of-type(2) { display:inline-flex; }
  #stats-inline .pp-stats-toggle { min-height:32px; }
  #stats-inline .pp-metric-physics { display:none; }
  #stats-inline .pp-stats-extra.expanded { grid-template-columns:repeat(2,minmax(0,1fr)); }
  #stats-inline .pp-stats-extra.expanded .pp-metric-physics { display:flex; grid-column:1 / -1; }
  #stats-inline .pp-stats-extra.expanded .pp-stat-clickable { min-height:44px; }
}
@media (max-width:599px) {
  .pp-header h1 { font-size:22px!important; }
  .pp-header-left { gap:6px!important; }
  .pp-logo-col { display:none!important; }
  .pp-header-progress { overflow:hidden; }
  .pp-latest-meta { font-size:11px; gap:4px; }
  .pp-latest-meta time { overflow:hidden; text-overflow:ellipsis; }
  .pp-latest-headline { font-size:12px; }
  .pp-latest-roadmap { display:none; }
  #stats-inline .pp-metric-proof .hardnow-decl { display:none; }
  #stats-inline .pp-stats-extra .pp-metric-integrity .pp-stat:first-of-type { display:none; }
  #stats-inline .pp-stats-extra.expanded { grid-template-columns:1fr; }
}
@media (max-height:500px) and (max-width:1023px) {
  #stats-inline .pp-stats { grid-template-rows:30px; }
  #stats-inline .pp-stats-extra:not(.expanded) { display:none; }
}

/* Append after existing graph/responsive design rules. The parent owns the
   shared stylesheet; this file is the integration recommendation. */
.graph-controls { flex-direction:column; align-items:stretch; gap:6px; padding:6px 8px; flex:0 0 auto; }
.graph-controls .graph-controls-primary { display:flex; align-items:center; flex-wrap:wrap; overflow:visible; gap:6px; width:100%; }
.graph-control-select { display:flex; align-items:center; gap:5px; min-width:0; color:var(--text2); font-size:11px; }
.graph-control-select > span,.graph-control-label { font-size:11px; font-weight:600; text-transform:uppercase; letter-spacing:.07em; color:var(--text3); }
.graph-controls .graph-controls-primary > #graph-search { flex:1 1 150px!important; min-width:100px!important; width:0; padding:5px 8px; border:1px solid var(--border); border-radius:5px; background:var(--bg2); color:var(--text); }
.graph-controls select { max-width:165px; padding:4px 6px; background:var(--bg2); color:var(--text); border:1px solid var(--border); }
.graph-controls button { min-height:30px; white-space:nowrap; font:inherit; background:var(--bg2); color:var(--text2); border:1px solid var(--border); }
.graph-controls-options[hidden] { display:none!important; }
.graph-controls-options { display:flex; flex-wrap:wrap; gap:8px; padding-top:7px; border-top:1px solid var(--border); max-height:35vh; overflow-y:auto; }
.graph-control-group { display:flex; flex-wrap:wrap; align-items:center; gap:5px; }
.graph-control-note { font-size:11px; color:var(--text3); }
.graph-controls #graph-search-count { font-size:11px; color:var(--text3); white-space:nowrap; }
.graph-controls a { color:var(--cyan); padding:5px; font-size:12px; }
@media (max-width:1023px) {
  .graph-controls :is(button,select,input) { min-height:44px!important; }
  .graph-controls .graph-controls-primary { gap:5px; }
  .graph-controls-options { max-height:none; }
  .graph-control-select { flex:1 1 auto!important; }
  .graph-control-select select { flex:1; max-width:none; min-width:0; }
  .graph-controls .graph-controls-primary > #graph-search { flex:1 1 calc(100% - 120px)!important; order:3; }
  .graph-controls #graph-search-count { order:4; }
}

@media (min-width:1024px) {
  #content:has(> .graph-controls) { display:flex; flex-direction:column; min-height:0; }
  #content > .graph-controls { flex:none; margin-bottom:6px; }
  #content > .main-3col { flex:1; min-height:0; }
}

/* The progress renderer also injects shared summary styles; masthead sizing wins. */
.pp-header-progress .pp-observatory-summary { display:flex; flex-direction:column; flex-wrap:nowrap; align-items:stretch; width:100%; text-align:left; }
.pp-header-progress .pp-time-short { display:none; }
@media(max-width:599px) {
  .pp-header-progress #roadmap-summary { display:none; }
  .pp-header-progress .pp-time-full { display:none; }
  .pp-header-progress .pp-time-short { display:inline; }
  .pp-header-progress .pp-latest-meta { gap:3px; }
  .pp-header-progress .pp-latest-meta time { font-size:11px; }
  #stats-inline .pp-stats-extra:not(.expanded) .pp-metric-physics { display:none; }
  #stats-inline .pp-stats-extra:not(.expanded) [onclick*="rigor"] { display:none; }
  .pp-latest-warning { max-width:80px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
}
/* Retain all metrics and evidence status in the compact presentation. */
#stats-inline .pp-stats-extra:not(.expanded) .pp-metric-proof-expanded { display:none; }
#stats-inline .pp-stats-extra.expanded .pp-metric-proof-expanded { display:flex; grid-column:1 / -1; }
.pp-latest-story { display:flex; gap:6px; min-width:0; align-items:center; }
.pp-latest-story .pp-latest-headline { flex:1; min-width:0; }
.pp-latest-warning { flex:none; color:var(--amber); font:600 11px/1.3 var(--font-ui); padding:1px 4px; border:1px solid color-mix(in srgb,var(--amber) 35%,var(--border)); border-radius:3px; }
.sc-reader-context { flex:none; padding:6px 10px; border:1px solid var(--border); border-radius:5px; }
.sc-reader-context summary { cursor:pointer; color:var(--accent); font-size:12px; }
.sc-live .sc-reader-context-body { max-height:35vh; overflow-y:auto; }
@media(max-width:1023px) {
  body:not(.graph-svg-mode) #graph-controls-options :is([aria-label="Connection overlays"],[aria-label="Graph exploration"],[for="graph-story"]) { display:none; }
}
.pp-scale-switcher { display:inline-flex; align-items:center; gap:2px; padding:1px 2px; border:1px solid var(--border); border-radius:999px; background:var(--bg2); font:600 11px/1.15 var(--font-ui); flex-wrap:nowrap; white-space:nowrap; }
.pp-scale-switcher a { color:var(--text2); text-decoration:none; padding:2px 6px; border-radius:999px; transition:color .12s,background .12s; }
.pp-scale-switcher a:hover { color:var(--heading-color); background:var(--bg1); }
.pp-scale-switcher a.is-active,.pp-scale-switcher a[aria-current="page"] { color:var(--accent); background:var(--accent-soft); font-weight:700; }
.pp-shortcut-trigger { display:inline-flex; align-items:center; justify-content:center; width:26px; height:26px; min-height:26px!important; padding:0!important; border:1px solid var(--border); border-radius:var(--radius-sm); background:var(--bg1); color:var(--text2); font:700 12px/1 var(--font-mono); cursor:pointer; }
.pp-shortcut-trigger:hover { color:var(--accent); border-color:var(--accent); }
@media(max-width:1180px) { .pp-header .pp-scale-switcher { display:none; } }
@media(max-width:1023px) { .pp-shortcut-trigger { display:none; } }
.detail-pinned-masthead { display:flex; flex-direction:column; gap:5px; padding-bottom:6px; }
.detail-pinned-masthead .plg-card { margin:2px 0; padding:6px 8px; gap:8px; align-items:flex-start; display:flex; }
.detail-pinned-masthead .plg-svg { flex:0 0 64px; width:64px; height:64px; display:flex; align-items:center; justify-content:center; }
.detail-pinned-masthead .plg-svg svg { width:100%; height:100%; max-width:80px; max-height:80px; }
.detail-pinned-masthead .plg-analogy { font-size:12px; line-height:1.42; display:-webkit-box; -webkit-line-clamp:3; -webkit-box-orient:vertical; overflow:hidden; }
.epistemic-trust-strip { display:grid; grid-template-columns:repeat(2,minmax(0,1fr)); gap:4px; margin:2px 0; }
.epistemic-pill { display:flex; align-items:center; justify-content:space-between; gap:4px; padding:3px 6px; border:1px solid var(--border); border-radius:var(--radius-sm); background:var(--bg2); font:600 11px/1.2 var(--font-ui); min-width:0; }
.epistemic-pill-axis { color:var(--text3); text-transform:uppercase; letter-spacing:.04em; font-size:11px; flex-shrink:0; }
.epistemic-pill-val { font-family:var(--font-mono); font-size:11px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
.detail-scale-pills { display:flex; align-items:center; gap:4px; flex-wrap:wrap; margin-top:1px; }
.detail-scale-pill { display:inline-flex; align-items:center; gap:3px; padding:2px 7px; border:1px solid var(--border); border-radius:999px; background:var(--bg2); color:var(--text2); font:600 11px/1.2 var(--font-ui); text-decoration:none; }
.detail-scale-pill:hover { color:var(--accent); border-color:var(--accent); background:var(--accent-soft); }
.detail-tabpanel { min-height:40px; }
.emp-whisker-svg { flex:0 0 64px; vertical-align:middle; overflow:visible; }
.shortcut-hud-grid { display:grid; grid-template-columns:repeat(auto-fit,minmax(220px,1fr)); gap:12px 18px; margin-top:12px; }
.shortcut-hud-group h3 { font:700 11px/1.3 var(--font-ui); text-transform:uppercase; letter-spacing:.08em; color:var(--accent); margin:0 0 8px; }
.shortcut-hud-row { display:flex; align-items:center; justify-content:space-between; gap:8px; padding:4px 0; border-bottom:1px solid var(--border); font:12.5px/1.35 var(--font-ui); color:var(--text2); }
.shortcut-kbd { display:inline-flex; align-items:center; gap:3px; padding:2px 6px; border:1px solid var(--border2); border-radius:4px; background:var(--bg2); color:var(--heading-color); font:600 11px/1.2 var(--font-mono); }

/* Wave 3: 4-Axis Epistemic X-Ray, Tactic Cardiogram, Micro-Glyphs & Axiom Mutation */
.pp-xray-btn { font:600 12px/1.15 var(--font-mono)!important; padding:5px 9px!important; letter-spacing:.03em; }
.pp-xray-btn.is-active,.pp-xray-btn[aria-pressed="true"] { color:var(--cyan)!important; border-color:var(--cyan)!important; background:color-mix(in srgb,var(--cyan) 12%,var(--bg1))!important; box-shadow:0 0 0 1px color-mix(in srgb,var(--cyan) 30%,transparent); }
.xray-prism-badge { display:none; pointer-events:none; }
.node-xray-prism { display:none; }
body.epistemic-xray .xray-prism-badge { display:inline; }
body.epistemic-xray .node-xray-prism { display:inline-flex; align-items:center; padding:1px 6px; border:1px solid var(--border2); border-radius:4px; background:var(--bg2); color:var(--cyan); font:600 11px/1.2 var(--font-mono); margin-left:auto; margin-right:6px; white-space:nowrap; }
body.epistemic-xray .graph-node-group[data-epistemic-grade="specified"],
body.epistemic-xray .graph-node-group[data-epistemic-grade="axiom"],
body.epistemic-xray .graph-list-item[data-epistemic-grade="specified"],
body.epistemic-xray .graph-list-item[data-epistemic-grade="axiom"] { opacity:.42!important; filter:saturate(.55); }
body.epistemic-xray .graph-node-group[data-epistemic-grade="genuine"] { filter:drop-shadow(0 0 4px rgba(46,204,113,.28)); }
.epistemic-xray-legend { position:fixed; left:14px; bottom:14px; z-index:92; max-width:min(680px,calc(100vw - 28px)); padding:10px 14px; border:1px solid color-mix(in srgb,var(--cyan) 45%,var(--border2)); border-radius:var(--radius-md); background:color-mix(in srgb,var(--bg1) 94%,transparent); backdrop-filter:blur(8px); box-shadow:var(--shadow-lg); font:11.5px/1.35 var(--font-ui); color:var(--text); }
.epistemic-xray-legend[hidden] { display:none!important; }
.xray-leg-head { display:flex; align-items:center; gap:10px; margin-bottom:6px; color:var(--heading-color); font-size:12px; }
.xray-leg-head span { color:var(--text3); font-size:11px; }
.xray-leg-head kbd { padding:1px 5px; border:1px solid var(--border2); border-radius:3px; font:600 11px/1.1 var(--font-mono); background:var(--bg2); }
.xray-leg-close { margin-left:auto; background:transparent; border:1px solid var(--border); border-radius:4px; color:var(--text2); cursor:pointer; padding:1px 7px; font-size:13px; line-height:1.2; }
.xray-leg-axes { display:flex; flex-wrap:wrap; gap:6px 12px; font-size:11px; color:var(--text2); }
.xray-leg-item { display:inline-flex; align-items:center; gap:5px; }
.xray-leg-item i { width:8px; height:8px; border-radius:50%; display:inline-block; background:var(--cyan); }
.xray-leg-item.is-genuine i { background:var(--green); }
.xray-leg-item.is-specified i { background:var(--amber); }
.xray-leg-item.is-axiom i { background:var(--purple); }
.xray-leg-item.is-open i { background:var(--red); }
@media (max-width:599px) { .epistemic-xray-legend { bottom:calc(var(--tabbar-h,52px) + 8px); left:8px; right:8px; max-width:none; } }

.tactic-cardiogram { padding:10px 14px; border-bottom:1px solid var(--border); background:linear-gradient(180deg,color-mix(in srgb,var(--cyan) 4%,var(--bg1)),var(--bg1)); display:flex; flex-direction:column; gap:6px; }
.tc-head { display:flex; align-items:baseline; justify-content:space-between; gap:8px; flex-wrap:wrap; font-size:12px; color:var(--heading-color); }
.tc-sub { font-size:11px; color:var(--text3); font-family:var(--font-mono); }
.tc-svg { width:100%; height:68px; display:block; border:1px solid var(--border); border-radius:var(--radius-sm); background:var(--bg); }
.tc-scrubber { width:100%; margin:2px 0; cursor:pointer; }
.tc-readout { padding:6px 10px; border:1px solid var(--border); border-radius:var(--radius-sm); background:var(--bg2); display:flex; flex-direction:column; gap:4px; }
.tc-meta { display:flex; align-items:center; gap:8px; flex-wrap:wrap; font:600 11px/1.25 var(--font-mono); color:var(--text2); }
.tc-type { padding:1px 6px; border:1px solid currentColor; border-radius:999px; font-size:11px; text-transform:uppercase; letter-spacing:.04em; }
.tc-goal { font:11.5px/1.4 var(--font-mono); color:var(--text); overflow-wrap:anywhere; }

.pp-paper-glyph { flex:0 0 44px; width:44px; height:44px; display:inline-flex; align-items:center; justify-content:center; border:1px solid var(--border); border-radius:var(--radius-sm); background:var(--bg2); padding:3px; color:var(--accent); }
.pp-paper-glyph svg { width:100%; height:100%; display:block; }
.cmdk-glyph { flex:0 0 28px; width:28px; height:28px; display:inline-flex; align-items:center; justify-content:center; border:1px solid var(--border); border-radius:5px; background:var(--bg2); padding:2px; color:var(--cyan); }
.cmdk-glyph svg { width:100%; height:100%; display:block; }
.detail-masthead-glyph { flex:0 0 26px; width:26px; height:26px; display:inline-flex; align-items:center; justify-content:center; border:1px solid var(--border); border-radius:5px; background:var(--bg2); padding:2px; color:var(--accent); }
.detail-masthead-glyph svg { width:100%; height:100%; display:block; }

.axsim-mutation-card { margin:12px 0 16px; padding:12px 14px; border:1px solid color-mix(in srgb,var(--accent) 40%,var(--border2)); border-radius:var(--radius-md); background:linear-gradient(135deg,color-mix(in srgb,var(--accent) 6%,var(--bg1)),var(--bg1)); display:flex; flex-direction:column; gap:10px; }
.axsim-mut-head { display:flex; align-items:center; justify-content:space-between; gap:10px; flex-wrap:wrap; }
.axsim-mut-head strong { display:block; font-size:13px; color:var(--heading-color); }
.axsim-mut-head span { display:block; font-size:11.5px; color:var(--text2); }
.axsim-labs-cta { display:inline-flex; align-items:center; padding:5px 10px; border:1px solid var(--accent); border-radius:999px; background:var(--accent-soft); color:var(--accent); font:600 11.5px/1.2 var(--font-ui); text-decoration:none; white-space:nowrap; }
.axsim-labs-cta:hover { background:color-mix(in srgb,var(--accent) 22%,var(--bg1)); }
.axsim-mut-btns { display:flex; flex-wrap:wrap; gap:6px; }
.axsim-mut-btn { padding:5px 10px; border:1px solid var(--border2); border-radius:var(--radius-sm); background:var(--bg2); color:var(--text2); font:600 11.5px/1.25 var(--font-ui); cursor:pointer; }
.axsim-mut-btn:hover { color:var(--heading-color); border-color:var(--accent); }
.axsim-mut-btn.is-active,.axsim-mut-btn[aria-pressed="true"] { color:var(--amber); border-color:var(--amber); background:color-mix(in srgb,var(--amber) 12%,var(--bg2)); }
.axsim-mut-verdict { padding:8px 10px; border-left:3px solid var(--amber); border-radius:var(--radius-sm); background:var(--bg2); font-size:12px; line-height:1.45; color:var(--text); }


`;

export const ATLAS_DESIGN_CSS = String.raw`
body { font-family:var(--font-ui); }
#atlas-bar { padding:10px 16px; gap:10px; background:var(--bg1); }
#atlas-bar .a-title { font:600 23px/1.15 var(--font-reading); letter-spacing:-.02em; }
#atlas-bar .a-back { font:600 14px var(--font-ui); }
#atlas-bar .pp-scale-switcher { display:inline-flex; align-items:center; gap:2px; padding:2px 3px; border:1px solid var(--border); border-radius:999px; background:var(--bg2); font:600 12px/1.2 var(--font-ui); }
#atlas-bar .pp-scale-switcher a { color:var(--text2); text-decoration:none; padding:3px 8px; border-radius:999px; }
#atlas-bar .pp-scale-switcher a:hover { color:var(--heading-color); background:var(--bg1); }
#atlas-bar .pp-scale-switcher a.is-active,#atlas-bar .pp-scale-switcher a[aria-current="page"] { color:var(--accent); background:var(--accent-soft); font-weight:700; }
@media(max-width:960px) { #atlas-bar .pp-scale-switcher { display:none; } }
.a-btn,#atlas-search { border-radius:var(--radius-sm); font:14px var(--font-ui); min-height:36px; }
.a-btn { padding:7px 12px; }
.a-btn[aria-pressed="true"] { background:var(--accent-soft); color:var(--accent); border-color:var(--accent); }
.a-panel { border-radius:var(--radius-md); box-shadow:var(--shadow-popover); }
.a-panel-head { padding:14px 16px; }
.a-ins-title { font-family:var(--font-ui); font-size:17px; }
.a-sec pre,.a-ins-decl,.a-mg-value { font-family:var(--font-mono); }
#atlas-book,.a-book { font-family:var(--font-reading); }
.a-bk-head h2,.a-book h2 { font:500 30px/1.2 var(--font-reading); }
.a-bk-link,.a-bk-sched,.a-schedule { font-family:var(--font-ui); }
@media(max-width:599px) {
  #atlas-bar { padding:6px 10px; gap:6px; }
  .a-btn,#atlas-search { min-height:44px; }
}
`;

export const SATELLITE_DESIGN_CSS = String.raw`
@media screen {
  html { --paper:var(--bg); --paper-edge:var(--bg1); --ink:var(--text); --ink-soft:var(--text2); --ink-dim:var(--text3); --rule:var(--border); --code-bg:var(--bg2); --quote-bg:var(--bg1); --fg:var(--text); --fg-dim:var(--text2); --fg-mute:var(--text3); --heading:var(--heading-color); --accent2:var(--blue); --ok:var(--green); --warn:var(--amber); --bad:var(--red); }
  html body { font-family:var(--font-ui); overflow-wrap:anywhere; }
  html body.pp-reading { font-family:var(--font-reading); }
  html body.pp-reading :is(.story-sheet,article,.sheet,.paper,p,li,blockquote) { font-family:var(--font-reading); }
  html body.pp-reading :is(p,li) { line-height:1.7; }
  html body :is(code,pre,kbd,samp) { font-family:var(--font-mono); }
  html body code { overflow-wrap:anywhere; }
  html body pre { max-width:100%; overflow-x:auto; }
  html body :is(.eq,.equation,.katex-display,.s-formula) { max-width:100%; overflow-x:auto; box-sizing:border-box; }
  html body h1 { font-family:var(--font-reading); font-weight:500; letter-spacing:-.03em; }
  html body h2 { font-family:var(--font-reading); letter-spacing:-.02em; }
  html body .pp-sat-mast { font-family:var(--font-ui); min-height:56px; padding:8px 16px; gap:16px; border:1px solid var(--border); border-radius:var(--radius-md); background:var(--bg1); color:var(--text2); margin-bottom:24px; }
  html body .pp-sat-mast a { border-bottom:0; }
  html body .pp-sat-word { font:600 24px/1.2 var(--font-reading); letter-spacing:-.03em; color:var(--heading-color); }
  html body .pp-sat-sec { font:600 11px var(--font-ui); letter-spacing:.1em; color:var(--accent); }
  html body .pp-sat-here { font-size:14px; }
  html body .pp-sat-sib { font-size:13px; min-height:36px; display:inline-flex; align-items:center; }
  html body .pp-scale-switcher { display:inline-flex; align-items:center; gap:2px; padding:2px 3px; border:1px solid var(--border); border-radius:999px; background:var(--bg2); font:600 12px/1.2 var(--font-ui); flex-wrap:wrap; }
  html body .pp-scale-switcher a { color:var(--text2); text-decoration:none; padding:4px 9px; border-radius:999px; min-height:30px; display:inline-flex; align-items:center; border-bottom:0; }
  html body .pp-scale-switcher a:hover { color:var(--heading-color); background:var(--bg1); }
  html body .pp-scale-switcher a.is-active,html body .pp-scale-switcher a[aria-current="page"] { color:var(--accent); background:var(--accent-soft); font-weight:700; }
  html body .pp-sat-theme { width:36px; height:36px; border-radius:var(--radius-sm); border-color:var(--border2); background:var(--bg1); }
  html body .pp-sat-toc { font:14px/1.5 var(--font-ui); border-radius:var(--radius-md); padding:16px 20px; }
  html body :is(button,select,input) { font-family:var(--font-ui); }
  html body :is(.eyebrow,.byline,.dateline,.meta,.kicker,figcaption) { font-family:var(--font-ui); }
  html body :is(.search-box input,.filters input,.filters select) { border-radius:var(--radius-sm); min-height:44px; font-size:15px; }
  html body :is(.card,.family,.panel) { border-radius:var(--radius-md); }
  html body .nav { max-height:180px; overflow-y:auto; overscroll-behavior-y:contain; border:1px solid var(--border); border-radius:var(--radius-md); }
  html body .nav a { display:inline-flex; align-items:center; min-height:36px; padding:5px 10px; font:13px var(--font-ui); border-radius:var(--radius-sm); }
  html body.pp-reading { font-size:19px; }
  html body.pp-reading :is(.byline,.dateline,.affil,.disclaimer,.eyebrow) { font-family:var(--font-ui); }
  html body.pp-reading :is(.disclaimer,.dateline) { font-size:13px; line-height:1.55; }
  html body #explainer { --a:var(--accent); --b:var(--amber); --line:var(--border); --muted:var(--text2); --ink:var(--text); }
  html body #explainer :is(h2,h3,.brand) { font-family:var(--font-reading); }
  html body #explainer :is(button,select) { border-radius:var(--radius-sm); min-height:40px; }
  html body #explainer :is(.stage,.narration,.basics,.plot) { background:var(--bg1); border-color:var(--border2); border-radius:var(--radius-md); }
}
@media screen and (max-width:599px) {
  html body .pp-sat-mast { padding:8px 10px; gap:10px; margin-bottom:18px; flex-wrap:wrap; }
  html body .pp-sat-here { order:4; width:100%; white-space:normal; font-size:13px; }
  html body .pp-sat-sibs { margin-left:auto; }
  html body .pp-sat-sib { display:none; }
  html body .pp-sat-theme { min-height:44px; min-width:44px; }
  html body .nav a { min-height:44px; }
}
@media screen and (max-height:500px) and (max-width:1023px) {
  html body .pp-sat-mast { margin-bottom:12px; min-height:44px; padding:4px 10px; }
}
@media print { .pp-sat-mast { display:none!important; } }
`;
