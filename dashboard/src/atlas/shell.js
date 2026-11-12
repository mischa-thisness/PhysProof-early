// Proof Atlas — standalone HTML shell for /atlas.
//
// buildAtlasHtml({scriptSrc}) returns the complete page. It is consumed by
// serve.js (Worker side, scriptSrc = the content-hashed bundle) and by
// tests/atlas-render.mjs (scriptSrc = a dev bundle served from disk).
//
// Deliberately NOT built on BASE_CSS: the SPA's layout sheet would fight a
// full-bleed canvas. THEME_CSS is shared so the chrome follows the same
// tokens (and the same data-theme bootstrap) as every other page; the stage
// itself is always dark (--atlas-stage) because additive glow needs it.
//
// All prose here is count-free (check-doc-freshness): live counts are
// filled from the manifest into elements carrying data-atlas-stat.
import { THEME_CSS } from '../styles/theme.js';
import { FONT_HEAD } from '../styles/typography.js';
import { FOUNDATION_CSS, ATLAS_DESIGN_CSS } from '../styles/design-system.js';
import { WORKSPACE_CSS } from './workspace-style.js';
import { VALIDATION_CSS } from './ui/validation.js';
import { ROUTES } from './data/format.js';

// The 5-line theme bootstrap, copied VERBATIM from html/shell.js so the two
// pages agree on the localStorage key and the pre-paint attribute.
const THEME_BOOTSTRAP = `<script>
(function(){
  try{var t=localStorage.getItem('theme');
  if(t==='dark'||t==='light')document.documentElement.setAttribute('data-theme',t);}catch(_){}
})();
</script>`;

const FAVICON = `<link rel="icon" type="image/svg+xml" href="data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 88'><path d='M 20 18 V 60 A 30 30 0 0 0 80 60 V 22' fill='none' stroke='white' stroke-width='5' stroke-linecap='round' stroke-linejoin='round'/><line x1='20' y1='40' x2='40' y2='40' stroke='white' stroke-width='5' stroke-linecap='round'/><line x1='60' y1='40' x2='80' y2='40' stroke='white' stroke-width='5' stroke-linecap='round'/><circle cx='20' cy='11' r='9' fill='white'/><circle cx='80' cy='11' r='9' fill='none' stroke='white' stroke-width='4'/></svg>">`;

// Atlas-only stylesheet. Everything themed via tokens from styles/theme.js.
// DOM text >= 12 px; clickable rows >= 44 px tall on phones; the canvases are
// 100% of an overflow:hidden stage (never 100vw); reduced motion honoured.
export const ATLAS_CSS = String.raw`
*, *::before, *::after { box-sizing: border-box; }
html, body { margin: 0; padding: 0; height: 100%; }
body {
  font-family: 'JetBrains Mono', ui-monospace, SFMono-Regular, Menlo, monospace;
  font-size: 13px; line-height: 1.45;
  color: var(--text); background: var(--bg);
  overflow: hidden;
  -webkit-text-size-adjust: 100%;
}
a { color: var(--blue); }
button, input { font: inherit; }
:focus-visible { outline: 2px solid var(--amber); outline-offset: 2px; }
.sr-only { position: absolute; width: 1px; height: 1px; padding: 0; margin: -1px; overflow: hidden; clip: rect(0,0,0,0); white-space: nowrap; border: 0; }
.a-skip { position: absolute; left: 8px; top: -60px; z-index: 50; padding: 12px 14px; min-height: 44px; background: var(--bg1); color: var(--heading-color); border: 1px solid var(--border2); border-radius: var(--radius-sm); }
.a-skip:focus { top: 8px; }
[hidden] { display: none !important; }

/* Stage-local tokens. The galaxy values are the five darks that used to be
   hardcoded here (status bar, HUD, tooltip, margin chrome); the blueprint
   stage overrides them from the --atlas-bp-* family. Set by main.js as
   data-stage on #atlas-app, so one attribute flips every chrome surface. */
#atlas-app {
  --a-ov-bg: rgba(13,13,13,0.82); --a-ov-line: #333; --a-ov-fg: #ddd;
  --a-hud-bg: rgba(0,0,0,0.7); --a-hud-fg: #9f9;
  --a-tip-bg: rgba(13,13,13,0.9); --a-tip-line: #333; --a-tip-fg: #eee;
  --a-mg-bg: rgba(13,13,13,0.90); --a-mg-line: rgba(255,255,255,0.18);
  --a-mg-fg: var(--text2); --a-mg-strong: var(--text-bright); --a-mg-dim: var(--text3);
  position: fixed; inset: 0; display: flex; flex-direction: column; overflow: hidden;
}
#atlas-app[data-stage="blueprint"] {
  --a-ov-bg: var(--atlas-bp-panel); --a-ov-line: var(--atlas-bp-line-3); --a-ov-fg: var(--atlas-bp-ink);
  --a-hud-bg: var(--atlas-bp-ground-2); --a-hud-fg: var(--atlas-bp-frontier);
  --a-tip-bg: var(--atlas-bp-panel); --a-tip-line: var(--atlas-bp-line-3); --a-tip-fg: var(--atlas-bp-ink);
  --a-mg-bg: var(--atlas-bp-panel); --a-mg-line: var(--atlas-bp-line-2);
  --a-mg-fg: var(--atlas-bp-ink-2); --a-mg-strong: var(--atlas-bp-ink); --a-mg-dim: var(--atlas-bp-ink-3);
}
#atlas-app[data-stage="blueprint"] #atlas-stage { background: var(--atlas-bp-ground); }
/* the floating panels are on the sheet too: a dark card on a cyanotype ground
   reads as a hole punched in the drawing */
#atlas-app[data-stage="blueprint"] .a-panel { background: var(--atlas-bp-panel); border-color: var(--atlas-bp-line-3); color: var(--atlas-bp-ink-2); }
#atlas-app[data-stage="blueprint"] .a-panel h3, #atlas-app[data-stage="blueprint"] .a-sec h4 { color: var(--atlas-bp-ink-3); }
#atlas-app[data-stage="blueprint"] .a-panel .a-panel-head { border-bottom-color: var(--atlas-bp-line-3); }
#atlas-app[data-stage="blueprint"] .a-ins-title, #atlas-app[data-stage="blueprint"] .a-panel strong { color: var(--atlas-bp-ink); }
#atlas-app[data-stage="blueprint"] .a-sec pre { background: var(--atlas-bp-ground-2); color: var(--atlas-bp-ink); }
#atlas-app[data-stage="blueprint"] .a-badge { background: var(--atlas-bp-ground-2); border-color: var(--atlas-bp-line-3); color: var(--atlas-bp-ink-2); }
#atlas-app[data-stage="blueprint"] #atlas-legend .a-leg-row { color: var(--atlas-bp-ink-2); }
#atlas-app[data-stage="blueprint"] #atlas-legend .a-leg-n, #atlas-app[data-stage="blueprint"] .a-leg-group, #atlas-app[data-stage="blueprint"] .a-leg-foot { color: var(--atlas-bp-ink-3); }

/* ---- top bar */
#atlas-bar {
  flex: 0 0 auto; display: flex; align-items: center; gap: 8px; flex-wrap: wrap;
  min-height: 44px; padding: 4px 10px;
  background: var(--bg1); border-bottom: 1px solid var(--border);
  z-index: 20;
}
#atlas-bar .a-back { color: var(--text2); text-decoration: none; padding: 6px 8px; border-radius: var(--radius-sm); white-space: nowrap; }
#atlas-bar .a-back:hover { color: var(--text-bright); background: var(--bg2); }
#atlas-bar .a-title { font-weight: 700; color: var(--heading-color); letter-spacing: 0.04em; white-space: nowrap; }
#atlas-crumb { display: flex; align-items: center; gap: 4px; flex: 1 1 200px; min-width: 0; overflow: hidden; white-space: nowrap; color: var(--text2); font-size: 12px; }
#atlas-crumb button { background: none; border: 0; color: var(--text2); padding: 4px 4px; cursor: pointer; border-radius: var(--radius-sm); max-width: 32ch; overflow: hidden; text-overflow: ellipsis; }
#atlas-crumb button:hover { color: var(--text-bright); background: var(--bg2); }
#atlas-crumb .a-sep { color: var(--text3); }
#atlas-search-wrap { position: relative; flex: 0 1 260px; min-width: 120px; }
#atlas-search { width: 100%; min-height: 32px; padding: 4px 8px; background: var(--bg2); border: 1px solid var(--border); border-radius: var(--radius-sm); color: var(--text); font-size: 12px; }
#atlas-search::placeholder { color: var(--text3); }
#atlas-search-results { position: absolute; top: 100%; left: 0; right: 0; margin-top: 4px; max-height: 50vh; overflow: auto; background: var(--bg1); border: 1px solid var(--border2); border-radius: var(--radius-md); box-shadow: var(--modal-shadow); z-index: 40; }
#atlas-search-results[hidden] { display: none; }
#atlas-search-results .a-hit { display: flex; gap: 8px; align-items: baseline; width: 100%; text-align: left; padding: 8px 10px; min-height: 36px; background: none; border: 0; color: var(--text); cursor: pointer; font-size: 12px; }
#atlas-search-results .a-hit:hover, #atlas-search-results .a-hit.is-active { background: var(--bg2); }
#atlas-search-results .a-hit .a-name { flex: 1 1 auto; min-width: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
#atlas-search-results .a-hit .a-meta { flex: 0 0 auto; color: var(--text3); font-size: 12px; }
.a-btns { display: flex; gap: 4px; flex-wrap: wrap; }
.a-btn {
  min-height: 32px; padding: 4px 10px; background: var(--bg2); color: var(--text);
  border: 1px solid var(--border); border-radius: var(--radius-sm); cursor: pointer; font-size: 12px; white-space: nowrap;
}
.a-btn:hover { background: var(--bg3); color: var(--text-bright); border-color: var(--border2); }
.a-btn[aria-pressed="true"] { background: var(--bg3); color: var(--heading-color); border-color: var(--amber); }
.a-btn.a-small { min-height: 28px; padding: 2px 8px; }
.a-menu { position: absolute; top: 100%; right: 0; margin-top: 4px; background: var(--bg1); border: 1px solid var(--border2); border-radius: var(--radius-md); box-shadow: var(--modal-shadow); padding: 4px; z-index: 40; min-width: 180px; }
.a-menu button { display: block; width: 100%; text-align: left; padding: 8px 10px; min-height: 36px; background: none; border: 0; color: var(--text); cursor: pointer; border-radius: var(--radius-sm); font-size: 12px; }
.a-menu button:hover { background: var(--bg2); }
.a-menu button[aria-checked="true"] { color: var(--heading-color); }
.a-menu button[aria-checked="true"]::before { content: '\2022 '; color: var(--amber); }
.a-menu-wrap { position: relative; }

/* ---- stage */
#atlas-stage { position: relative; flex: 1 1 auto; min-height: 0; overflow: hidden; background: var(--atlas-stage); }
#atlas-gl, #atlas-labels { position: absolute; inset: 0; width: 100%; height: 100%; display: block; }
#atlas-gl { touch-action: none; cursor: grab; }
#atlas-gl.is-dragging { cursor: grabbing; }
#atlas-gl.is-pointing { cursor: pointer; }
#atlas-labels { pointer-events: none; }
#atlas-status {
  position: absolute; left: 50%; top: 12px; transform: translateX(-50%);
  max-width: min(92%, 640px); padding: 6px 12px; border-radius: var(--radius-md);
  background: var(--a-ov-bg); color: var(--a-ov-fg); border: 1px solid var(--a-ov-line);
  font-size: 12px; z-index: 5; pointer-events: none; text-align: center;
}
#atlas-status:empty { display: none; }
#atlas-status.is-error { border-color: var(--red); color: #f2c4c4; }
#atlas-status.is-error a, #atlas-status.is-error button { pointer-events: auto; }
#atlas-fallback {
  position: absolute; inset: 0; overflow: auto; padding: 16px 18px 80px;
  background: var(--bg); color: var(--text); z-index: 6;
}
#atlas-fallback h2 { margin: 0 0 8px; font-size: 16px; color: var(--heading-color); }
#atlas-fallback p { max-width: 70ch; }
/* Fallback links are the only interactive elements in the no-WebGL state; on
   touch tiers they must meet the 44px standard like every other control. */
@media (max-width: 1023px), (max-height: 500px) {
  #atlas-fallback a { display: inline-block; padding: 12px 8px; min-height: 44px; box-sizing: border-box; }
}
#atlas-fallback details { margin: 6px 0; }
#atlas-fallback summary { cursor: pointer; padding: 6px 0; min-height: 28px; color: var(--text-bright); }
#atlas-fallback ul { margin: 4px 0 8px 18px; padding: 0; }
#atlas-fallback li { margin: 2px 0; }
#atlas-fallback .a-tally { color: var(--text3); font-size: 12px; }
#atlas-fallback code { color: var(--text-code); }
#atlas-hud { position: absolute; left: 8px; top: 8px; padding: 4px 8px; background: var(--a-hud-bg); color: var(--a-hud-fg); font-size: 12px; z-index: 7; pointer-events: none; white-space: pre; }
#atlas-tooltip { position: absolute; padding: 4px 8px; background: var(--a-tip-bg); color: var(--a-tip-fg); border: 1px solid var(--a-tip-line); border-radius: var(--radius-sm); font-size: 12px; pointer-events: none; z-index: 8; max-width: 44ch; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;  white-space: pre-line; }
#atlas-tooltip[hidden] { display: none; }

/* ---- floating panels */
.a-panel {
  position: absolute; background: var(--bg1); color: var(--text);
  border: 1px solid var(--border); border-radius: var(--radius-md);
  box-shadow: var(--modal-shadow); font-size: 12px; z-index: 12;
}
.a-panel h3 { margin: 0; font-size: 12px; letter-spacing: 0.08em; text-transform: uppercase; color: var(--text3); font-weight: 700; }
.a-panel .a-panel-head { display: flex; align-items: center; gap: 8px; padding: 8px 10px; border-bottom: 1px solid var(--border); }
.a-panel .a-panel-head .a-x { margin-left: auto; min-width: 32px; min-height: 32px; background: none; border: 0; color: var(--text2); cursor: pointer; font-size: 16px; line-height: 1; border-radius: var(--radius-sm); }
.a-panel .a-panel-head .a-x:hover { background: var(--bg2); color: var(--text-bright); }
/* min-height:0 is load-bearing, not decoration: a flex item defaults to
   min-height:auto, which refuses to shrink below its content, so an
   overflow:auto body inside a max-height card overflows instead of scrolling. */
.a-panel .a-panel-body { padding: 8px 10px; overflow: auto; min-height: 0; }

#atlas-guide { left: 12px; bottom: 64px; width: min(360px, calc(100% - 24px)); max-height: 40vh; display: flex; flex-direction: column; }
#atlas-guide .a-panel-body { line-height: 1.5; }
#atlas-guide .a-break { color: var(--text3); margin-top: 6px; }
#atlas-guide .a-guide-tools { display: flex; gap: 6px; flex-wrap: wrap; margin-top: 8px; }
#atlas-legend { right: 12px; bottom: 64px; width: min(300px, calc(100% - 24px)); max-height: 46vh; display: flex; flex-direction: column; }
#atlas-legend .a-leg-row { display: flex; align-items: center; gap: 8px; width: 100%; text-align: left; padding: 4px 4px; min-height: 28px; background: none; border: 0; color: var(--text); cursor: pointer; border-radius: var(--radius-sm); font-size: 12px; }
#atlas-legend .a-leg-row:hover { background: var(--bg2); }
#atlas-legend .a-leg-row[aria-pressed="true"] { background: var(--bg2); color: var(--heading-color); }
#atlas-legend .a-leg-row.is-zero { opacity: 0.55; }
#atlas-legend .a-leg-glyph { flex: 0 0 18px; width: 18px; height: 18px; }
#atlas-legend .a-leg-name { flex: 1 1 auto; min-width: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
#atlas-legend .a-leg-n { flex: 0 0 auto; color: var(--text3); font-variant-numeric: tabular-nums; }
#atlas-legend .a-leg-group { margin: 6px 0 2px; color: var(--text3); font-size: 12px; letter-spacing: 0.06em; text-transform: uppercase; }
#atlas-legend .a-leg-foot { margin-top: 8px; padding-top: 6px; border-top: 1px solid var(--border); color: var(--text3); font-size: 12px; }
#atlas-legend .a-leg-foot a { color: var(--text2); }

#atlas-timeline {
  position: absolute; left: 50%; bottom: 12px; transform: translateX(-50%);
  width: min(720px, calc(100% - 24px)); padding: 6px 10px;
  display: flex; align-items: center; gap: 8px; flex-wrap: wrap;
}
#atlas-timeline input[type=range] { flex: 1 1 200px; min-width: 120px; min-height: 32px; accent-color: var(--amber); }
#atlas-timeline .a-tl-cap { flex: 1 1 100%; color: var(--text3); font-size: 12px; }
#atlas-timeline .a-tl-num { color: var(--heading-color); font-variant-numeric: tabular-nums; min-width: 4ch; text-align: right; }

/* ---- inspect aside */
#atlas-inspect {
  position: absolute; top: 12px; right: 12px; bottom: 12px; width: min(400px, calc(100% - 24px));
  display: flex; flex-direction: column; z-index: 14;
}
#atlas-inspect .a-panel-body { flex: 1 1 auto; }
#atlas-inspect .a-ins-title { font-size: 14px; color: var(--heading-color); font-weight: 700; word-break: break-word; }
#atlas-inspect .a-badges { display: flex; gap: 6px; flex-wrap: wrap; margin: 6px 0; }
.a-badge { display: inline-flex; align-items: center; gap: 4px; padding: 2px 8px; border-radius: 999px; border: 1px solid var(--border2); font-size: 12px; color: var(--text); background: var(--bg2); }
.a-badge .a-dot { width: 8px; height: 8px; border-radius: 50%; display: inline-block; }
.a-sec { margin: 10px 0 0; }
.a-sec h4 { margin: 0 0 4px; font-size: 12px; letter-spacing: 0.06em; text-transform: uppercase; color: var(--text3); font-weight: 700; }
.a-sec pre { margin: 0; padding: 6px 8px; background: var(--code-bg); border-radius: var(--radius-sm); white-space: pre-wrap; word-break: break-word; font-size: 12px; line-height: 1.4; max-height: 14em; overflow: auto; color: var(--text-bright); }
.a-sec .a-muted { color: var(--text3); }
.a-sec .a-plain { color: var(--text); }
.a-list { list-style: none; margin: 0; padding: 0; }
.a-list li { margin: 0; }
.a-list button { display: flex; align-items: center; gap: 8px; width: 100%; text-align: left; padding: 6px 6px; min-height: 30px; background: none; border: 0; color: var(--text); cursor: pointer; border-radius: var(--radius-sm); font-size: 12px; }
.a-list button:hover { background: var(--bg2); color: var(--text-bright); }
.a-list button .a-nm { flex: 1 1 auto; min-width: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.a-list button .a-fi { flex: 0 0 auto; color: var(--text3); font-variant-numeric: tabular-nums; }
.a-actions { display: flex; gap: 6px; flex-wrap: wrap; margin-top: 10px; }
.a-kv { display: grid; grid-template-columns: max-content 1fr; gap: 2px 10px; }
.a-kv dt { color: var(--text3); }
.a-kv dd { margin: 0; color: var(--text); word-break: break-word; }
.a-more { background: none; border: 0; color: var(--text2); cursor: pointer; padding: 4px 6px; min-height: 28px; font-size: 12px; text-decoration: underline dotted; }
.a-more:hover { color: var(--text-bright); }
.a-conf { display: inline-block; padding: 0 6px; border-radius: 999px; font-size: 12px; border: 1px solid var(--border2); color: var(--text2); }
/* the band-dot picture (touches the world): the proved band as a wash, the datum as a bead */
#atlas-inspect .a-bd-wrap { margin: 4px 0 6px; }
#atlas-inspect .a-bd { display: block; width: 100%; max-width: 340px; height: auto; }
#atlas-inspect .a-bd text { font-family: inherit; }
.a-bk-ledger-fail li { margin: 4px 0; }
.a-bk-ledger-fail .a-bk-ledger-quote { margin: 2px 0 0; font-style: italic; }


/* ---- the persistent margin: title block, general notes, legend, revisions,
   locator, detail plates. Chrome that stays on the drawing instead of hiding
   behind a button — a drawing that annotates itself. The container is inert;
   only the cards take pointer events. */
#atlas-margin { position: absolute; inset: 0; pointer-events: none; z-index: 11; }
#atlas-margin > * { pointer-events: auto; }
.a-mg {
  position: absolute; background: var(--a-mg-bg); color: var(--a-mg-fg);
  border: 1px solid var(--a-mg-line); font-size: 12px; line-height: 1.45;
  backdrop-filter: blur(2px);
}
.a-mg h4 { margin: 0; font-size: 11px; font-weight: 700; letter-spacing: 0.10em; text-transform: uppercase; color: var(--a-mg-dim); }
.a-mg .a-mg-rule { border-top: 1px solid var(--a-mg-line); margin: 0; }

/* the right margin is one column: revisions at the top, then the legend and
   the title block pushed to the bottom. A column, not three absolute cards,
   so they can never overlap each other on a short viewport. */
#atlas-mg-right { position: absolute; right: 12px; top: 12px; bottom: 12px; width: 288px; display: flex; flex-direction: column; gap: 8px; pointer-events: none; }
#atlas-mg-right > * { pointer-events: auto; }
#atlas-mg-right > #atlas-revisions, #atlas-mg-right > #atlas-title-block { position: static; width: auto; flex: 0 0 auto; }
#atlas-mg-right > #atlas-legend { position: static; width: auto; flex: 0 1 auto; margin-top: auto; min-height: 0; }

/* title block — bottom of the right margin, drafting rules between the rows */
#atlas-title-block { width: 288px; }
#atlas-title-block .a-tb-head { padding: 5px 8px; border-bottom: 1.5px solid var(--a-mg-line); display: flex; align-items: baseline; gap: 6px; }
#atlas-title-block .a-tb-name { font-weight: 700; letter-spacing: 0.10em; color: var(--a-mg-strong); font-size: 11px; text-transform: uppercase; }
#atlas-title-block .a-tb-dwg { margin-left: auto; color: var(--a-mg-dim); font-size: 11px; font-variant-numeric: tabular-nums; }
#atlas-title-block .a-tb-rows { display: grid; grid-template-columns: max-content 1fr; }
#atlas-title-block .a-tb-rows dt { padding: 2px 6px 2px 8px; color: var(--a-mg-dim); font-size: 11px; letter-spacing: 0.05em; border-top: 1px solid var(--a-mg-line); }
#atlas-title-block .a-tb-rows dd { margin: 0; padding: 2px 8px 2px 6px; color: var(--a-mg-strong); font-size: 11px; border-top: 1px solid var(--a-mg-line); border-left: 1px solid var(--a-mg-line); font-variant-numeric: tabular-nums; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
#atlas-locator { display: block; width: 100%; height: 82px; border-top: 1.5px solid var(--a-mg-line); cursor: crosshair; }

/* general notes — the left rail */
#atlas-notes { left: 12px; top: 12px; width: 244px; max-height: 40vh; overflow: auto; }
#atlas-notes > summary { padding: 5px 8px; cursor: pointer; list-style: none; font-size: 11px; font-weight: 700; letter-spacing: 0.10em; text-transform: uppercase; color: var(--a-mg-dim); min-height: 28px; display: flex; align-items: center; gap: 6px; }
#atlas-notes > summary::-webkit-details-marker { display: none; }
#atlas-notes > summary::after { content: '+'; margin-left: auto; }
#atlas-notes[open] > summary::after { content: '\2212'; }
#atlas-notes ol { margin: 0; padding: 4px 10px 6px 26px; border-top: 1px solid var(--a-mg-line); }
#atlas-notes li { margin: 0 0 4px; }
#atlas-notes .a-stamp { display: block; padding: 6px 8px; border-top: 1px solid var(--a-mg-line); color: var(--a-mg-dim); font-size: 11px; font-weight: 700; letter-spacing: 0.06em; }

/* revision table — top of the right margin */
#atlas-revisions { width: 288px; max-height: 32vh; overflow: auto; }
#atlas-revisions > summary { padding: 5px 8px; cursor: pointer; list-style: none; font-size: 11px; font-weight: 700; letter-spacing: 0.10em; text-transform: uppercase; color: var(--a-mg-dim); min-height: 28px; display: flex; align-items: center; gap: 6px; }
#atlas-revisions > summary::-webkit-details-marker { display: none; }
#atlas-revisions > summary .a-rev-latest { margin-left: auto; color: var(--a-mg-strong); font-weight: 400; letter-spacing: 0; text-transform: none; max-width: 15ch; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
#atlas-revisions table { border-collapse: collapse; width: 100%; border-top: 1px solid var(--a-mg-line); }
#atlas-revisions td { padding: 3px 6px; vertical-align: top; border-top: 1px solid var(--a-mg-line); font-size: 11px; }
#atlas-revisions tr > td:first-child { color: var(--a-mg-dim); font-variant-numeric: tabular-nums; white-space: nowrap; }
#atlas-revisions button { display: contents; }
#atlas-revisions tr.a-rev-row { cursor: pointer; }
#atlas-revisions tr.a-rev-row:hover td { background: var(--a-mg-line); color: var(--a-mg-strong); }

/* detail plates — the bottom strip, one plate per callout */
#atlas-plates { position: absolute; left: 12px; right: 316px; bottom: 12px; height: 80px; display: flex; gap: 8px; overflow-x: auto; overflow-y: hidden; padding: 0 0 2px; }
/* the plate strip owns the bottom edge; the guide and the scrubber step up */
@media (min-width: 600px) {
  #atlas-app.has-plates #atlas-guide { bottom: 96px; }
  #atlas-app.has-plates #atlas-timeline { bottom: 96px; }
}
#atlas-plates .a-plate {
  flex: 0 0 auto; width: 236px; text-align: left; cursor: pointer;
  background: var(--a-mg-bg); color: var(--a-mg-fg); border: 1px solid var(--a-mg-line);
  padding: 6px 8px; font: inherit; font-size: 12px; height: 76px; overflow: hidden;
}
#atlas-plates .a-plate:hover { border-color: var(--a-mg-strong); color: var(--a-mg-strong); }
#atlas-plates .a-plate .a-plate-h { font-size: 11px; font-weight: 700; letter-spacing: 0.08em; color: var(--a-mg-strong); text-transform: uppercase; display: block; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
#atlas-plates .a-plate .a-plate-s { color: var(--a-mg-dim); font-size: 11px; display: block; margin-top: 1px; }
#atlas-plates .a-plate .a-plate-b { display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; margin-top: 3px; }

/* legend as an always-on margin card rather than a popover */
#atlas-legend.a-mg-legend { max-height: 46vh; background: var(--a-mg-bg); border-color: var(--a-mg-line); box-shadow: none; border-radius: 0; display: flex; flex-direction: column; }
#atlas-legend .a-leg-note { margin-top: 6px; padding-top: 6px; border-top: 1px solid var(--a-mg-line); color: var(--a-mg-dim); font-size: 11px; }
#atlas-legend .a-leg-ring { flex: 0 0 18px; width: 18px; height: 18px; }

/* ---- phone FAB column + shortcuts */
#atlas-fabs { position: absolute; right: 12px; bottom: 12px; display: none; flex-direction: column; gap: 8px; z-index: 13; }
#atlas-fabs .a-btn { min-width: 44px; min-height: 44px; border-radius: 50%; padding: 0; }
#atlas-keys { left: 50%; top: 50%; transform: translate(-50%, -50%); width: min(520px, calc(100% - 24px)); max-height: 80vh; display: flex; flex-direction: column; z-index: 30; }
#atlas-keys table { border-collapse: collapse; width: 100%; }
#atlas-keys td { padding: 3px 6px; vertical-align: top; }
#atlas-keys td:first-child { color: var(--heading-color); white-space: nowrap; }
kbd { font: inherit; padding: 0 5px; border: 1px solid var(--border2); border-radius: 3px; background: var(--bg2); }

@media (max-width: 1023px) {
  #atlas-inspect { width: min(360px, calc(100% - 24px)); }
  #atlas-legend { max-height: 36vh; }
  /* the margin collapses to its summaries: the cards stay reachable, the
     drawing keeps its room */
  #atlas-notes { width: 210px; max-height: 30vh; }
  #atlas-mg-right { width: 216px; }
  #atlas-revisions, #atlas-title-block { width: 216px; }
  #atlas-plates .a-plate { width: 200px; }
  #atlas-locator { height: 62px; }
  #atlas-plates { right: 244px; }
  #atlas-plates .a-plate { width: 200px; }
}

/* Tablet and landscape-phone tier only (600-1023). The phone tier below already
   meets the 44px standard -- measured 0 undersized controls at 390x844 and
   320x568 -- so extending this down there only cost 48px of bar for nothing.
   Between 600 and 1023 the bar rendered 59x32 buttons on touch devices: reach
   given up to save pixels the stage does not need. Same standard, same
   breakpoint, as components.js applies to .nav-link in the SPA. */
@media (min-width: 600px) and (max-width: 1023px) {
  #atlas-bar .a-btn, #atlas-bar button, #atlas-bar .a-back { min-height: 44px; display: inline-flex; align-items: center; justify-content: center; }
  #atlas-crumb button { min-height: 44px; }
  #atlas-btn-keys { min-width: 44px; }
}
@media (max-width: 599px) {
  #atlas-bar { gap: 6px; padding: 4px 6px; }
  #atlas-bar .a-title { display: none; }
  /* phones: guide / legend / time live in the FAB column; the bar keeps Lens, Layout, Names */
  #atlas-btn-guide, #atlas-btn-legend, #atlas-btn-time, #atlas-btn-keys { display: none; }
  #atlas-bar .a-back { min-height: 44px; min-width: 44px; display: inline-flex; align-items: center; }
  #atlas-crumb { flex-basis: 100%; order: 5; }
  #atlas-crumb button { min-height: 44px; min-width: 44px; }
  #atlas-search-wrap { flex: 1 1 120px; }
  #atlas-search { min-height: 44px; }
  .a-btn { min-height: 44px; min-width: 44px; }
  .a-btn.a-small { min-height: 44px; }
  .a-panel .a-panel-head .a-x { min-width: 44px; min-height: 44px; }
  .a-more { min-height: 44px; }
  .a-menu button, #atlas-legend .a-leg-row, .a-list button, #atlas-search-results .a-hit { min-height: 44px; }
  #atlas-fallback summary { min-height: 44px; display: flex; align-items: center; }
  #atlas-fallback code.lean-ref { display: inline-block; min-height: 44px; line-height: 44px; }
  #atlas-inspect { top: auto; left: 0; right: 0; bottom: 0; width: 100%; max-height: 62vh; border-radius: var(--radius-lg) var(--radius-lg) 0 0; }
  #atlas-guide, #atlas-legend { left: 0; right: 0; bottom: 0; width: 100%; max-height: 60vh; border-radius: var(--radius-lg) var(--radius-lg) 0 0; }
  #atlas-timeline { left: 0; right: 0; bottom: 0; transform: none; width: 100%; border-radius: var(--radius-lg) var(--radius-lg) 0 0; }
  #atlas-fabs { display: flex; }
  #atlas-status { top: 8px; font-size: 12px; }
  /* phone: the margin becomes one sheet reached from the FAB column; only the
     title block stays on the drawing, trimmed to the identifying rows */
  #atlas-margin.is-sheet { position: absolute; inset: auto 0 0 0; height: auto; max-height: 64vh; overflow: auto; background: var(--a-mg-bg); border-top: 1px solid var(--a-mg-line); pointer-events: auto; }
  #atlas-margin.is-sheet > * { position: static; width: auto; max-width: 100%; margin: 0; border-left: 0; border-right: 0; }
  #atlas-margin:not(.is-sheet) #atlas-notes, #atlas-margin:not(.is-sheet) #atlas-revisions, #atlas-margin:not(.is-sheet) #atlas-plates { display: none; }
  /* clear the FAB column: the title block owns the bottom edge, the buttons
     own the right gutter, and neither is allowed to sit on the other */
  #atlas-mg-right { position: absolute; right: 62px; left: 6px; bottom: 6px; top: auto; width: auto; }
  #atlas-margin.is-sheet #atlas-mg-right { position: static; width: auto; }
  #atlas-title-block { width: auto; }
  /* the legend is a bottom sheet on a phone even though it lives in the right
     margin column on wider screens */
  #atlas-mg-right > #atlas-legend { position: fixed; left: 0; right: 0; bottom: 0; width: 100%; max-height: 60vh; margin-top: 0; z-index: 16; border-radius: var(--radius-lg) var(--radius-lg) 0 0; }
  #atlas-title-block .a-tb-rows { grid-template-columns: max-content 1fr max-content 1fr; }
  #atlas-locator { display: none; }
  #atlas-margin.is-sheet #atlas-locator { display: block; height: 84px; }
  /* a phone title block keeps the identifying rows only: which sheet, which
     band and the build date are readable in the sheet, not on the drawing */
  #atlas-title-block .a-tb-rows dt:nth-of-type(2), #atlas-title-block .a-tb-rows dd:nth-of-type(2),
  #atlas-title-block .a-tb-rows dt:nth-of-type(3), #atlas-title-block .a-tb-rows dd:nth-of-type(3),
  #atlas-title-block .a-tb-rows dt:nth-of-type(7), #atlas-title-block .a-tb-rows dd:nth-of-type(7),
  #atlas-title-block .a-tb-rows dt:nth-of-type(9), #atlas-title-block .a-tb-rows dd:nth-of-type(9) { display: none; }
  #atlas-margin.is-sheet #atlas-title-block .a-tb-rows dt,
  #atlas-margin.is-sheet #atlas-title-block .a-tb-rows dd { display: block; }
  #atlas-notes > summary, #atlas-revisions > summary { min-height: 44px; }
  #atlas-revisions tr.a-rev-row td { padding: 10px 6px; }
  #atlas-plates .a-plate { min-height: 44px; }
}
/* Short viewports (landscape phones: 844x390, 740x360, 932x430). These are wide
   enough to miss every width-keyed rule above and short enough that a panel and
   the stage cannot both have room. Panels stay reachable — bounded, scrollable,
   and closed by default (see isCompactViewport in main.js) rather than open and
   clipped. Same 500px threshold the mobile-audit harness marks "short". */
@media (max-height: 500px) {
  #atlas-guide, #atlas-legend { max-height: calc(100dvh - 108px); bottom: 12px; }
  #atlas-guide { width: min(320px, calc(100% - 24px)); }
  #atlas-keys { max-height: calc(100dvh - 24px); }
  #atlas-inspect { max-height: calc(100dvh - 60px); }
  /* A landscape phone (844x390) is wide enough to miss every width rule above
     and short enough that the drawing and a full margin cannot both have room.
     Keep the two pieces that identify the sheet — the title block and the
     legend — and drop the rest; the notes and the detail plates are reading
     material, and there is nowhere to read them here. */
  #atlas-notes, #atlas-plates { display: none; }
  #atlas-mg-right { top: 8px; bottom: 8px; width: 232px; }
  #atlas-revisions, #atlas-title-block { width: 232px; }
  #atlas-revisions { max-height: 26vh; }
  /* the locator is the first thing to go: on a 390px-tall stage the title
     block's rows do not fit beside it, and the rows are the identity */
  #atlas-locator { display: none; }
  #atlas-app.has-plates #atlas-guide, #atlas-app.has-plates #atlas-timeline { bottom: 12px; }
}

/* ---- the book: the drawing's companion document (milestone B). Desktop is a
   true split view (grid, so the stage canvas genuinely shrinks and the camera
   reprojects); compact viewports get a bottom sheet like every other panel. */
#atlas-book { background: var(--a-mg-bg); border-left: 1px solid var(--a-mg-line); display: flex; flex-direction: column; min-height: 0; min-width: 0; color: var(--a-mg-fg); }
#atlas-book[hidden] { display: none; }
.a-bk-head { display: flex; align-items: center; gap: 8px; padding: 8px 10px; border-bottom: 1px solid var(--a-mg-line); flex: 0 0 auto; }
.a-bk-head h2 { margin: 0; font-size: 13px; letter-spacing: 0.08em; text-transform: uppercase; color: var(--a-mg-strong); }
.a-bk-hint { color: var(--a-mg-dim); font-size: 12px; margin-right: auto; }
.a-bk-scroll { flex: 1 1 auto; min-height: 0; overflow-y: auto; overflow-x: hidden; padding: 10px 12px 24px; font-size: 13px; line-height: 1.5; }
/* min-height: 0 is DEFENSIVE here, not load-bearing: a flex item with
   overflow other than visible already gets an automatic minimum of zero
   (css-flexbox-1 §4.5), unlike the guide-card case in docs/GOTCHAS.md
   863972ba7 where overflow sat on a child. Stated explicitly so a future
   refactor that moves the overflow cannot silently reintroduce the trap.
   The ::after spacer IS load-bearing: without it the last chapters can
   never reach the scroll-sync observer's top-45% reading band. */
.a-bk-scroll::after { content: ''; display: block; height: 50vh; }
.a-bk-scroll p { margin: 6px 0; }
.a-bk-dim { color: var(--a-mg-dim); }
.a-bk-intro h3, .a-bk-routes h3 { margin: 14px 0 4px; font-size: 12px; letter-spacing: 0.08em; text-transform: uppercase; color: var(--a-mg-strong); }
.a-bk-route { display: flex; align-items: flex-start; gap: 8px; padding: 6px 0; border-top: 1px solid var(--a-mg-line); }
.a-bk-swatch { flex: 0 0 auto; width: 10px; height: 10px; border-radius: 50%; margin-top: 5px; background: var(--text3); }
.a-bk-route-body { flex: 1 1 auto; min-width: 0; }
.a-bk-route-body p { margin: 2px 0 0; color: var(--a-mg-dim); font-size: 12px; }
.a-bk-route .a-btn { flex: 0 0 auto; }
.a-bk-ch { border-top: 1px solid var(--a-mg-line); margin-top: 8px; }
.a-bk-ch > summary { display: flex; align-items: baseline; gap: 8px; cursor: pointer; list-style: none; padding: 8px 2px; min-height: 32px; }
.a-bk-ch > summary::-webkit-details-marker { display: none; }
.a-bk-ch > summary::after { content: '+'; margin-left: auto; color: var(--a-mg-dim); }
.a-bk-ch[open] > summary::after { content: '\2212'; }
.a-bk-num { font-variant-numeric: tabular-nums; color: var(--a-mg-dim); font-size: 12px; }
.a-bk-name { font-weight: 700; color: var(--a-mg-strong); }
.a-bk-meta { color: var(--a-mg-dim); font-size: 11px; white-space: nowrap; }
.a-bk-chapter { color: var(--a-mg-fg); }
.a-bk-tablewrap { overflow-x: auto; margin: 8px 0; }
.a-bk-sched { border-collapse: collapse; width: 100%; font-size: 11px; font-variant-numeric: tabular-nums; }
.a-bk-sched th { text-align: left; color: var(--a-mg-dim); font-weight: 400; letter-spacing: 0.06em; padding: 2px 8px 2px 0; border-bottom: 1px solid var(--a-mg-line); }
.a-bk-sched td { padding: 3px 8px 3px 0; border-bottom: 1px solid var(--a-mg-line); color: var(--a-mg-fg); }
.a-bk-sched tbody tr { cursor: pointer; }
.a-bk-sched tbody tr:hover td, .a-bk-sched tbody tr:focus td { color: var(--a-mg-strong); background: rgba(128,128,128,0.08); }
.a-bk-mod { margin: 12px 0; }
.a-bk-mod h4 { margin: 0 0 2px; font-size: 13px; display: flex; align-items: baseline; gap: 8px; }
.a-bk-link { background: none; border: 0; padding: 0; color: var(--heading-color); font: inherit; font-weight: 700; cursor: pointer; text-align: left; }
.a-bk-link:hover { text-decoration: underline; }
.a-bk-file { display: block; color: var(--a-mg-dim); font-size: 11px; margin-bottom: 2px; word-break: break-all; }
.a-bk-ref { color: var(--a-mg-dim); font-size: 12px; font-style: italic; }
.a-bk-plain { color: var(--a-mg-fg); font-size: 12px; border-left: 2px solid var(--a-mg-line); padding-left: 8px; }
.a-bk-phase { color: var(--a-mg-dim); font-size: 11px; font-weight: 400; }
.a-bk-lmh { margin: 14px 0 2px; font-size: 12px; letter-spacing: 0.08em; text-transform: uppercase; color: var(--a-mg-strong); }
.a-bk-lm { margin: 8px 0; }
.a-bk-status { color: var(--a-mg-dim); font-size: 11px; margin-left: 8px; }
.a-bk-sig { margin: 4px 0 0; padding: 6px 8px; background: rgba(128,128,128,0.10); border-radius: var(--radius-sm); font-size: 11px; line-height: 1.45; white-space: pre-wrap; word-break: break-word; max-height: 130px; overflow-y: auto; }
/* blueprint stage: same ink family as the margin cards */
#atlas-app[data-stage="blueprint"] #atlas-book { background: var(--atlas-bp-panel); border-color: var(--atlas-bp-line-3); color: var(--atlas-bp-ink-2); }
#atlas-app[data-stage="blueprint"] .a-bk-head { border-bottom-color: var(--atlas-bp-line-3); }
#atlas-app[data-stage="blueprint"] .a-bk-head h2, #atlas-app[data-stage="blueprint"] .a-bk-name, #atlas-app[data-stage="blueprint"] .a-bk-intro h3, #atlas-app[data-stage="blueprint"] .a-bk-routes h3, #atlas-app[data-stage="blueprint"] .a-bk-lmh { color: var(--atlas-bp-ink-3); }
#atlas-app[data-stage="blueprint"] .a-bk-ch, #atlas-app[data-stage="blueprint"] .a-bk-route, #atlas-app[data-stage="blueprint"] .a-bk-sched th, #atlas-app[data-stage="blueprint"] .a-bk-sched td { border-color: var(--atlas-bp-line-3); }
#atlas-app[data-stage="blueprint"] .a-bk-link { color: var(--atlas-bp-ink); }
#atlas-app[data-stage="blueprint"] .a-bk-sig { background: var(--atlas-bp-ground-2); color: var(--atlas-bp-ink); }
/* ---- glossary rollovers: dotted terms; the shared glossary reader's popup
   gives the definition. The underline invites, the popup explains, its link
   commits. */
.a-glossable { text-decoration: underline dotted 1px; text-underline-offset: 2px; cursor: help; }

/* ---- guided tours: the narrated walkthrough card. Bottom-centre, above the
   plate strip; the drawing stays the protagonist and the card is a caption. */
#atlas-tour { position: absolute; left: 50%; transform: translateX(-50%); bottom: 104px; width: min(520px, calc(100% - 24px)); z-index: 13; background: var(--a-mg-bg); border: 1px solid var(--a-mg-line); border-radius: var(--radius-lg); padding: 10px 12px; color: var(--a-mg-fg); }
#atlas-tour[hidden] { display: none; }
#atlas-app:not(.has-plates) #atlas-tour { bottom: 16px; }
.a-tour-head { display: flex; align-items: center; gap: 8px; }
.a-tour-swatch { flex: 0 0 auto; width: 10px; height: 10px; border-radius: 50%; background: var(--text3); }
.a-tour-route { color: var(--a-mg-strong); font-size: 12px; letter-spacing: 0.06em; text-transform: uppercase; }
.a-tour-count { color: var(--a-mg-dim); font-size: 11px; margin-right: auto; font-variant-numeric: tabular-nums; }
.a-tour-stop { margin: 6px 0 2px; font-size: 14px; color: var(--heading-color); }
.a-tour-prose { margin: 2px 0 4px; font-size: 12px; line-height: 1.5; }
.a-tour-file { display: block; color: var(--a-mg-dim); font-size: 10.5px; word-break: break-all; margin-bottom: 6px; }
.a-tour-nav { display: flex; align-items: center; gap: 8px; }
.a-tour-dots { display: flex; align-items: center; gap: 5px; flex: 1 1 auto; justify-content: center; flex-wrap: wrap; }
.a-tour-dot { width: 8px; height: 8px; min-width: 8px; padding: 0; border-radius: 50%; border: 1px solid var(--a-mg-dim); background: transparent; cursor: pointer; }
.a-tour-dot.is-here { background: var(--heading-color); border-color: var(--heading-color); }
#atlas-app[data-stage="blueprint"] #atlas-tour { background: var(--atlas-bp-panel); border-color: var(--atlas-bp-line-3); color: var(--atlas-bp-ink-2); }
#atlas-app[data-stage="blueprint"] .a-tour-stop { color: var(--atlas-bp-ink); }
#atlas-app[data-stage="blueprint"] .a-tour-route { color: var(--atlas-bp-ink-3); }
#atlas-app[data-stage="blueprint"] .a-tour-dot.is-here { background: var(--atlas-bp-ink); border-color: var(--atlas-bp-ink); }
.a-bk-route-btns { display: flex; flex-direction: column; gap: 4px; flex: 0 0 auto; }
@media (max-width: 1023px), (max-height: 500px) {
  #atlas-tour { bottom: 12px; }
  #atlas-app.has-plates #atlas-tour { bottom: 12px; }
  .a-tour-dot { min-width: 14px; width: 14px; height: 14px; }
  #atlas-tour .a-x, #atlas-tour .a-btn { min-height: 44px; }
}
/* while a tour is running the plate strip yields the bottom edge */
#atlas-app.has-tour #atlas-plates { display: none; }

/* desktop split: the stage column genuinely shrinks; the canvas resize
   observer reprojects the camera, so nothing overlaps the drawing */
@media (min-width: 1024px) and (min-height: 501px) {
  #atlas-app.has-book { display: grid; grid-template-rows: auto minmax(0, 1fr); grid-template-columns: minmax(0, 1fr) clamp(320px, 32vw, 440px); }
  #atlas-app.has-book #atlas-bar { grid-column: 1 / -1; grid-row: 1; }
  #atlas-app.has-book #atlas-stage { grid-row: 2; grid-column: 1; }
  #atlas-app.has-book #atlas-book { grid-row: 2; grid-column: 2; }
}
/* compact: a bottom sheet, like the guide and the legend */
@media (max-width: 1023px), (max-height: 500px) {
  #atlas-book { position: absolute; left: 0; right: 0; bottom: 0; top: auto; height: 62%; z-index: 15; border-left: 0; border-top: 1px solid var(--a-mg-line); border-radius: var(--radius-lg) var(--radius-lg) 0 0; }
  .a-bk-head .a-x { min-width: 44px; min-height: 44px; }
  .a-bk-ch > summary { min-height: 44px; }
}
/* print: the book IS the printable artifact; the drawing does not scale */
@media print {
  #atlas-bar, #atlas-stage, #atlas-fabs { display: none !important; }
  #atlas-app, #atlas-app.has-book { position: static; display: block; overflow: visible; }
  #atlas-book { position: static; height: auto; border: 0; display: block; overflow: visible; background: #fff; color: #000; }
  .a-bk-scroll { overflow: visible; }
  .a-bk-head .a-x, .a-bk-head .a-btn { display: none; }
}

@media (prefers-reduced-motion: reduce) {
  * { transition: none !important; animation: none !important; }
}
@media (max-width: 1023px), (max-height: 500px) {
  .a-desktop-only { display: none !important; }
}

/* ---- 4-Axis Epistemic X-Ray HUD & Čech Nerve H¹ / Light-Cone panel */
#atlas-btn-xray[aria-pressed="true"] { border-color: var(--cyan, #38bdf8); color: var(--heading-color); box-shadow: 0 0 0 1px rgba(56,189,248,0.28); }
#atlas-btn-nerve[aria-pressed="true"] { border-color: var(--amber); color: var(--heading-color); }
#atlas-xray-hud {
  left: 12px; top: 56px; width: min(370px, calc(100% - 24px));
  display: flex; flex-direction: column; z-index: 15;
}
.a-xray-grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 6px; margin-top: 6px; }
.a-xray-stat {
  display: flex; flex-direction: column; gap: 2px; padding: 6px 8px;
  border: 1px solid var(--border); border-radius: var(--radius-sm); background: var(--bg2);
  cursor: pointer; text-align: left; color: var(--text); font-size: 11px;
}
.a-xray-stat:hover, .a-xray-stat.is-active { border-color: var(--amber); background: var(--bg3); }
.a-xray-stat strong { font-size: 13px; color: var(--heading-color); font-variant-numeric: tabular-nums; }
.a-xray-axes { margin-top: 8px; padding-top: 6px; border-top: 1px solid var(--border); font-size: 11px; color: var(--text2); display: grid; gap: 3px; }
.a-xray-prism {
  display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 6px;
  margin-top: 8px; padding: 8px; border-radius: var(--radius-sm);
  border: 1px solid var(--border); background: var(--bg2);
}
body.epistemic-xray .a-xray-prism { border-color: var(--amber); box-shadow: 0 0 0 1px rgba(245,158,11,0.24); }
.a-xray-cell { display: flex; flex-direction: column; gap: 2px; min-width: 0; }
.a-xray-k { font-size: 11px; text-transform: uppercase; letter-spacing: 0.06em; color: var(--text3); }
.a-xray-v { font-size: 12px; color: var(--heading-color); overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }

#atlas-nerve-panel {
  left: 12px; bottom: 64px; width: min(390px, calc(100% - 24px)); max-height: min(64vh, 500px);
  display: flex; flex-direction: column; z-index: 15;
}
.a-nerve-row { display: flex; align-items: center; gap: 10px; margin: 6px 0; }
.a-nerve-svg { flex: 0 0 88px; width: 88px; height: 80px; border: 1px solid var(--border); border-radius: var(--radius-sm); background: var(--bg2); }
.a-nerve-chips { display: flex; flex-wrap: wrap; gap: 4px; margin: 6px 0; }
.a-nerve-chip { padding: 2px 7px; border-radius: 999px; border: 1px solid var(--border2); background: var(--bg2); font-size: 11px; color: var(--text2); cursor: pointer; }
.a-nerve-chip:hover { color: var(--heading-color); border-color: var(--amber); }
.a-lc-box { margin-top: 8px; padding-top: 8px; border-top: 1px solid var(--border); }
.a-lc-grid { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 6px; margin-top: 6px; }
.a-lc-metric { padding: 6px; border: 1px solid var(--border); border-radius: var(--radius-sm); background: var(--bg2); font-size: 11px; }
.a-lc-metric strong { display: block; font-size: 13px; color: var(--heading-color); font-variant-numeric: tabular-nums; }
`;

const BODY = String.raw`
<div id="atlas-app">
  <a href="#atlas-search" class="a-skip">Skip to search</a>
  <header id="atlas-bar" role="banner">
    <a class="a-back" href="/" title="Back to the PhysProof dashboard">&larr; PhysProof</a>
    <div class="a-identity"><h1 class="a-title">Proof Atlas</h1><p class="a-subtitle">A map of what follows from what.</p></div>
    <nav class="pp-scale-switcher a-desktop-only" aria-label="Observatory scale"><a href="/">Architecture</a><a href="/atlas" class="is-active" aria-current="page">2D Atlas</a><a href="/argon">3D Cosmos</a><a href="/results">Results</a><a href="/labs">Labs</a></nav>
    <div id="atlas-search-wrap">
      <input id="atlas-search" type="search" role="combobox" aria-autocomplete="list" placeholder="Find a region, file or statement…  /" autocomplete="off" spellcheck="false" aria-label="Search regions, declarations and modules" aria-expanded="false" aria-controls="atlas-search-results">
      <div id="atlas-search-results" role="listbox" hidden></div>
    </div>
    <div class="a-workbar" aria-label="Atlas controls">
      <button class="a-btn a-primary" id="atlas-btn-explore" aria-pressed="false" aria-controls="atlas-explorer">Explore</button>
      <div class="a-menu-wrap"><button class="a-btn" id="atlas-btn-lens" aria-haspopup="menu" aria-expanded="false" title="Choose what the colours show">Honesty ⌄</button></div>
      <button class="a-btn" id="atlas-btn-xray" aria-pressed="false" aria-controls="atlas-xray-hud" title="Toggle 4-Axis Epistemic X-Ray overlay (X)">X-Ray</button>
      <button class="a-btn" id="atlas-btn-nerve" aria-pressed="false" aria-controls="atlas-nerve-panel" title="Loaded snapshot module count, dependency light-cone, and historical s879 import-nerve study">Light-Cone</button>
      <button class="a-btn" id="atlas-btn-book" aria-pressed="false" title="Read the companion chapters beside the map">Read</button>
      <button class="a-btn a-desktop-only" id="atlas-btn-tour-quick" aria-pressed="false" title="Start a guided pathway tour across the proof">Tours</button>
      <button class="a-btn a-desktop-only" id="atlas-btn-time-quick" aria-pressed="false" title="Scrub session history time-lapse (T)">Time-lapse</button>
      <button class="a-btn" id="atlas-btn-validation" aria-pressed="false" aria-controls="atlas-validation" title="Trace the experimental benchmark into one theorem">Validation</button>
      <details class="a-settings" id="atlas-settings">
        <summary class="a-btn">View</summary>
        <div class="a-settings-pop">
          <h3>Map appearance</h3>
          <button class="a-btn" id="atlas-btn-layout" aria-pressed="false">Layout: Radial map</button>
          <button class="a-btn" id="atlas-btn-stage" aria-pressed="false">Palette: Night</button>
          <button class="a-btn" id="atlas-btn-names" aria-pressed="false">Lean identifiers</button>
          <button class="a-btn" id="atlas-btn-motion" aria-pressed="false">Ambient animation</button>
          <h3>Tools &amp; context</h3>
          <button class="a-btn" id="atlas-btn-drawing" aria-pressed="false">Technical drawing</button>
          <button class="a-btn" id="atlas-btn-legend" aria-pressed="false">Colour &amp; symbol key</button>
          <button class="a-btn" id="atlas-btn-time" aria-pressed="false">Session history</button>
          <button class="a-btn" id="atlas-btn-guide" aria-pressed="false">How to read this map</button>
          <button class="a-btn" id="atlas-btn-keys">Keyboard shortcuts</button>
          <p>The map rests when still. Turn on ambient animation for pulsing open work.</p>
        </div>
      </details>
      <div class="a-toolbar-spacer"></div>
      <nav id="atlas-crumb" aria-label="Breadcrumb"></nav>
    </div>
  </header>
  <main id="atlas-stage" role="main" aria-label="Proof atlas stage">
    <canvas id="atlas-gl" aria-label="Interactive map of every declaration in the PhysProof Lean source" role="img" tabindex="0"></canvas>
    <canvas id="atlas-labels" aria-hidden="true"></canvas>
    <div id="atlas-context"><strong>Explore the proof</strong><span>Loading regions and declarations…</span></div>
    <aside id="atlas-explorer" aria-label="Explore regions" hidden></aside>
    <div id="atlas-map-key" aria-label="Map colour summary"><span class="a-key-label">Honesty</span><span><i></i>Kernel pure</span><span><i class="a-key-open"></i>Open work</span><span><i class="a-key-axiom"></i>Project axioms</span></div>
    <div id="atlas-map-tools" aria-label="Map navigation">
      <button id="atlas-zoom-out" aria-label="Zoom out" title="Zoom out (−)">−</button>
      <button id="atlas-fit" title="Fit the whole atlas (0)">Fit map</button>
      <button id="atlas-zoom-in" aria-label="Zoom in" title="Zoom in (+)">+</button>
    </div>
    <div id="atlas-tooltip" role="status" hidden></div>
    <div id="atlas-status" role="status" aria-live="polite"></div>
    <div id="atlas-fallback" hidden></div>
    <div id="atlas-fabs">
      <button class="a-btn" id="atlas-fab-guide" aria-label="Guide" title="Guide">?</button>
      <button class="a-btn" id="atlas-fab-legend" aria-label="Legend" title="Legend">&#9673;</button>
      <button class="a-btn" id="atlas-fab-time" aria-label="Time-lapse" title="Time-lapse">&#9654;</button>
      <button class="a-btn" id="atlas-fab-margin" aria-label="Drawing notes" title="Drawing notes">&#9636;</button>
    </div>
    <div id="atlas-tour" class="a-tour" hidden></div>
    <div id="atlas-margin">
      <details id="atlas-notes" class="a-mg" aria-label="General notes" open></details>
      <div id="atlas-plates" aria-label="Detail plates" hidden></div>
      <div id="atlas-mg-right">
        <details id="atlas-revisions" class="a-mg" aria-label="Revisions" hidden></details>
        <aside id="atlas-title-block" class="a-mg" aria-label="Title block"></aside>
      </div>
    </div>
    <aside id="atlas-inspect" class="a-panel" aria-label="Inspect" hidden></aside>
    <aside id="atlas-xray-hud" class="a-panel" aria-label="4-Axis Epistemic X-Ray HUD" hidden></aside>
    <section id="atlas-nerve-panel" class="a-panel" aria-label="Module Graph, Dependency Light-Cone, and Historical s879 Study" hidden></section>
    <aside id="atlas-validation" aria-label="Unified validation trails" hidden></aside>
    <section id="atlas-guide" class="a-panel" aria-label="Guide" hidden></section>
    <section id="atlas-legend" class="a-panel" aria-label="Legend" hidden></section>
    <section id="atlas-timeline" class="a-panel" aria-label="Time-lapse" hidden></section>
    <section id="atlas-keys" class="a-panel" aria-label="Keyboard shortcuts" hidden></section>
  </main>
  <aside id="atlas-book" aria-label="The companion book" hidden></aside>
  <div id="atlas-sr" class="sr-only" aria-live="polite"></div>
</div>
<noscript><p style="padding:16px">The Proof Atlas needs JavaScript: it draws every declaration of the Lean source on a GPU canvas. The rest of the dashboard is at <a href="/">/</a>.</p></noscript>
`;

export function buildAtlasHtml(opts) {
  opts = opts || {};
  const scriptSrc = opts.scriptSrc || '/atlas/atlas.js';
  // Boot-chain preloads. Without them the chain is fully serial (HTML →
  // bundle → manifest → bin, each gated on the previous): the bundle is a
  // classic iife script at the END of body, and the data URLs are only
  // discovered inside it. The script and manifest URLs are static; the
  // content-addressed bin URL is known only to a caller that has read the
  // KV manifest (index.js passes binHash from a memoised KV read; the
  // offline harness passes its fixture hash). The fetch preloads NEED a bare
  // crossorigin (anonymous): the loader's plain fetch() runs in cors mode
  // with credentials same-origin, a preload without the attribute runs
  // no-cors with credentials include, and Chrome refuses to reuse a preload
  // whose credentials mode differs, so it requests the URL a second time.
  // The script preload stays without it to match its <script defer src>.
  const preloads = '<link rel="preload" href="' + scriptSrc + '" as="script">\n'
    + '<link rel="preload" href="' + ROUTES.manifest + '" as="fetch" crossorigin>\n'
    + (opts.binHash ? '<link rel="preload" href="/api/atlas/bin/' + opts.binHash + '" as="fetch" crossorigin>\n' : '');
  return '<!DOCTYPE html>\n<html lang="en">\n<head>\n'
    + '<meta charset="utf-8">\n'
    + '<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">\n'
    + preloads
    + THEME_BOOTSTRAP + '\n'
    + FAVICON + '\n'
    + '<title>PhysProof — Proof Atlas</title>\n'
    + '<meta name="description" content="Every module and declaration of the PhysProof Lean source as one GPU-drawn map: distance from the centre is depth of reasoning above the mathematical bedrock, light is kernel purity.">\n'
    + '<meta name="theme-color" content="#0d0d0d">\n'
    + FONT_HEAD + '\n'
    + '<style>' + THEME_CSS + ATLAS_CSS + FOUNDATION_CSS + ATLAS_DESIGN_CSS + WORKSPACE_CSS + VALIDATION_CSS + '</style>\n'
    + '</head>\n<body>'
    + BODY
    + '<script defer src="' + scriptSrc + '"><\/script>\n'
    + '</body>\n</html>\n';
}
