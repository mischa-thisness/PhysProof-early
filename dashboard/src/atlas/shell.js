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

// The 5-line theme bootstrap, copied VERBATIM from html/shell.js so the two
// pages agree on the localStorage key and the pre-paint attribute.
const THEME_BOOTSTRAP = `<script>
(function(){
  try{var t=localStorage.getItem('theme');
  if(t==='dark'||t==='light')document.documentElement.setAttribute('data-theme',t);}catch(_){}
})();
</script>`;

const FAVICON = `<link rel="icon" type="image/svg+xml" href="data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 88'><path d='M 20 18 V 60 A 30 30 0 0 0 80 60 V 22' fill='none' stroke='white' stroke-width='5' stroke-linecap='round' stroke-linejoin='round'/><line x1='20' y1='40' x2='40' y2='40' stroke='white' stroke-width='5' stroke-linecap='round'/><line x1='60' y1='40' x2='80' y2='40' stroke='white' stroke-width='5' stroke-linecap='round'/><circle cx='20' cy='11' r='9' fill='white'/><circle cx='80' cy='11' r='9' fill='none' stroke='white' stroke-width='4'/></svg>">`;

// The three @font-face lines from html/shell.js + the preload.
const FONT_FACES = `<style>
@font-face { font-family: 'JetBrains Mono'; font-style: normal; font-weight: 400; font-display: swap; src: url('/fonts/jetbrains-mono-v21-latin-regular.woff2') format('woff2'); }
@font-face { font-family: 'JetBrains Mono'; font-style: normal; font-weight: 600; font-display: swap; src: url('/fonts/jetbrains-mono-v21-latin-600.woff2') format('woff2'); }
@font-face { font-family: 'JetBrains Mono'; font-style: normal; font-weight: 700; font-display: swap; src: url('/fonts/jetbrains-mono-v21-latin-700.woff2') format('woff2'); }
</style>
<link rel="preload" href="/fonts/jetbrains-mono-v21-latin-regular.woff2" as="font" type="font/woff2" crossorigin>`;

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

#atlas-app { position: fixed; inset: 0; display: flex; flex-direction: column; overflow: hidden; }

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
  background: rgba(13,13,13,0.82); color: #ddd; border: 1px solid #333;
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
#atlas-fallback details { margin: 6px 0; }
#atlas-fallback summary { cursor: pointer; padding: 6px 0; min-height: 28px; color: var(--text-bright); }
#atlas-fallback ul { margin: 4px 0 8px 18px; padding: 0; }
#atlas-fallback li { margin: 2px 0; }
#atlas-fallback .a-tally { color: var(--text3); font-size: 12px; }
#atlas-fallback code { color: var(--text-code); }
#atlas-hud { position: absolute; left: 8px; top: 8px; padding: 4px 8px; background: rgba(0,0,0,0.7); color: #9f9; font-size: 12px; z-index: 7; pointer-events: none; white-space: pre; }
#atlas-tooltip { position: absolute; padding: 4px 8px; background: rgba(13,13,13,0.9); color: #eee; border: 1px solid #333; border-radius: var(--radius-sm); font-size: 12px; pointer-events: none; z-index: 8; max-width: 44ch; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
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
}

@media (prefers-reduced-motion: reduce) {
  * { transition: none !important; animation: none !important; }
}
`;

const BODY = String.raw`
<div id="atlas-app">
  <a href="#atlas-search" class="a-skip">Skip to search</a>
  <header id="atlas-bar" role="banner">
    <a class="a-back" href="/" title="Back to the PhysProof dashboard">&larr; PhysProof</a>
    <span class="a-title">Proof Atlas</span>
    <nav id="atlas-crumb" aria-label="Breadcrumb"></nav>
    <div id="atlas-search-wrap">
      <input id="atlas-search" type="search" placeholder="Search a statement or file  ( / )" autocomplete="off" spellcheck="false" aria-label="Search declarations and modules" aria-expanded="false" aria-controls="atlas-search-results">
      <div id="atlas-search-results" role="listbox" hidden></div>
    </div>
    <div class="a-btns" role="toolbar" aria-label="Atlas controls">
      <div class="a-menu-wrap"><button class="a-btn" id="atlas-btn-lens" aria-haspopup="menu" aria-expanded="false" title="Colour the atlas by a different question">Lens</button></div>
      <button class="a-btn" id="atlas-btn-layout" aria-pressed="false" title="Toggle the polar sun and the flat cross-section">Layout</button>
      <button class="a-btn" id="atlas-btn-time" aria-pressed="false" title="Show the time-lapse scrubber">Time</button>
      <button class="a-btn" id="atlas-btn-guide" aria-pressed="true" title="What am I looking at?">Guide</button>
      <button class="a-btn" id="atlas-btn-legend" aria-pressed="false" title="What every colour and shape means">Legend</button>
      <button class="a-btn" id="atlas-btn-names" aria-pressed="false" title="Plain words or Lean names">Names</button>
      <button class="a-btn a-small" id="atlas-btn-keys" title="Keyboard shortcuts (?)" aria-label="Keyboard shortcuts">?</button>
    </div>
  </header>
  <main id="atlas-stage" role="main" aria-label="Proof atlas stage">
    <canvas id="atlas-gl" aria-label="Interactive map of every declaration in the PhysProof Lean source" role="img" tabindex="0"></canvas>
    <canvas id="atlas-labels" aria-hidden="true"></canvas>
    <div id="atlas-tooltip" role="status" hidden></div>
    <div id="atlas-status" role="status" aria-live="polite"></div>
    <div id="atlas-fallback" hidden></div>
    <div id="atlas-fabs">
      <button class="a-btn" id="atlas-fab-guide" aria-label="Guide" title="Guide">?</button>
      <button class="a-btn" id="atlas-fab-legend" aria-label="Legend" title="Legend">&#9673;</button>
      <button class="a-btn" id="atlas-fab-time" aria-label="Time-lapse" title="Time-lapse">&#9654;</button>
    </div>
    <aside id="atlas-inspect" class="a-panel" aria-label="Inspect" hidden></aside>
    <section id="atlas-guide" class="a-panel" aria-label="Guide"></section>
    <section id="atlas-legend" class="a-panel" aria-label="Legend" hidden></section>
    <section id="atlas-timeline" class="a-panel" aria-label="Time-lapse" hidden></section>
    <section id="atlas-keys" class="a-panel" aria-label="Keyboard shortcuts" hidden></section>
  </main>
  <div id="atlas-sr" class="sr-only" aria-live="polite"></div>
</div>
<noscript><p style="padding:16px">The Proof Atlas needs JavaScript: it draws every declaration of the Lean source on a GPU canvas. The rest of the dashboard is at <a href="/">/</a>.</p></noscript>
`;

export function buildAtlasHtml(opts) {
  opts = opts || {};
  const scriptSrc = opts.scriptSrc || '/atlas/atlas.js';
  return '<!DOCTYPE html>\n<html lang="en">\n<head>\n'
    + '<meta charset="utf-8">\n'
    + '<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">\n'
    + THEME_BOOTSTRAP + '\n'
    + FAVICON + '\n'
    + '<title>PhysProof — Proof Atlas</title>\n'
    + '<meta name="description" content="Every module and declaration of the PhysProof Lean source as one GPU-drawn map: distance from the centre is depth of reasoning above the mathematical bedrock, light is kernel purity.">\n'
    + '<meta name="theme-color" content="#0d0d0d">\n'
    + FONT_FACES + '\n'
    + '<style>' + THEME_CSS + ATLAS_CSS + '</style>\n'
    + '</head>\n<body>'
    + BODY
    + '<script defer src="' + scriptSrc + '"><\/script>\n'
    + '</body>\n</html>\n';
}
