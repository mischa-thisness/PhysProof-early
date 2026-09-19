// Satellite chrome — the shared masthead + theme layer for standalone pages.
// (s873, MORE-audit Stage 2 P0.)
//
// Before this module, the site had three unrelated chromes: the SPA header,
// the atlas bar, and a bare "← Back to dashboard" link on /chsh, /darwinism
// and /glossary — the last three also missing the self-hosted @font-face, so
// they silently rendered in a different typeface from the rest of the site.
//
// withChrome(html, href) is a serve-time injector on the withLeanRefs
// pattern (memoized per isolate; sources stay pristine; one implementation
// instead of edits to every page/bundler). It inserts:
//   <head>  — theme bootstrap (verbatim from html/shell.js so the pages agree
//             on the localStorage key), JetBrains Mono @font-face + preload,
//             THEME_CSS tokens, and the masthead stylesheet
//   <body>  — a slim 44px masthead: wordmark → /, section label, page label,
//             prev/next siblings, theme toggle (hidden on darkOnly pages —
//             their own body is hardcoded dark, and flipping the tokens would
//             relight only the chrome)
//   </body> — a small script: hide the masthead when iframed (the glossary
//             modal embeds /glossary), wire the theme toggle
//
// The pages' own "← Back to dashboard" links are hidden by the injected CSS —
// the masthead's wordmark carries that job now.

import { THEME_CSS } from '../styles/theme.js';
import { sitePage, siteSiblings, SITE_SECTIONS } from './site-registry.js';

// Copied VERBATIM from html/shell.js (same contract as atlas/shell.js): the
// pre-paint theme attribute must read the same localStorage key everywhere.
const THEME_BOOTSTRAP = `<script>
(function(){
  try{var t=localStorage.getItem('theme');
  if(t==='dark'||t==='light')document.documentElement.setAttribute('data-theme',t);}catch(_){}
})();
</script>`;

const FONT_FACES = `<style>
@font-face { font-family: 'JetBrains Mono'; font-style: normal; font-weight: 400; font-display: swap; src: url('/fonts/jetbrains-mono-v21-latin-regular.woff2') format('woff2'); }
@font-face { font-family: 'JetBrains Mono'; font-style: normal; font-weight: 600; font-display: swap; src: url('/fonts/jetbrains-mono-v21-latin-600.woff2') format('woff2'); }
@font-face { font-family: 'JetBrains Mono'; font-style: normal; font-weight: 700; font-display: swap; src: url('/fonts/jetbrains-mono-v21-latin-700.woff2') format('woff2'); }
</style>
<link rel="preload" href="/fonts/jetbrains-mono-v21-latin-regular.woff2" as="font" type="font/woff2" crossorigin>`;

// Masthead styles ride the THEME_CSS tokens, so the bar follows the page's
// resolved theme (pinned dark on darkOnly pages via data-theme).
const CHROME_CSS = `<style>
.pp-sat-mast { box-sizing: border-box; display: flex; align-items: center; gap: 12px;
  min-height: 44px; padding: 6px 14px; font-family: 'JetBrains Mono', ui-monospace, SFMono-Regular, Menlo, monospace;
  font-size: 12px; line-height: 1.3; color: var(--text2, #aaa);
  background: var(--bg1, #17181c); border-bottom: 1px solid var(--border, #2a2c33); }
.pp-sat-mast a { color: var(--text2, #aaa); text-decoration: none; }
.pp-sat-mast a:hover { color: var(--amber, #e0a94f); }
.pp-sat-word { font-weight: 700; color: var(--text-bright, #fff); letter-spacing: 0.01em; white-space: nowrap; }
.pp-sat-word:hover { color: var(--amber, #e0a94f); }
.pp-sat-sec { color: var(--text3, #777); text-transform: uppercase; font-size: 10px; letter-spacing: 0.08em; white-space: nowrap; }
/* compact-type floor: 11px minimum on phone/tablet (mobile-audit hard gate) */
@media (max-width: 1023px) { .pp-sat-sec { font-size: 11px; } }
.pp-sat-here { color: var(--text, #ddd); overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.pp-sat-sibs { margin-left: auto; display: flex; align-items: center; gap: 10px; min-width: 0; }
.pp-sat-sib { font-size: 11px; color: var(--text3, #777); max-width: 220px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.pp-sat-theme { background: none; border: 1px solid var(--border, #2a2c33); color: var(--text2, #aaa);
  border-radius: 5px; min-width: 34px; min-height: 30px; cursor: pointer; font: inherit; }
.pp-sat-theme:hover { border-color: var(--amber, #e0a94f); color: var(--amber, #e0a94f); }
@media (max-width: 640px) { .pp-sat-sib { display: none; } }
/* The masthead's wordmark replaces the pages' own back link. */
a.back { display: none !important; }
</style>`;

const CHROME_SCRIPT = `<script>
(function(){
  try {
    if (window.self !== window.top) {
      var m = document.getElementById('pp-sat-mast');
      if (m) m.style.display = 'none';
      return;
    }
  } catch (_) { /* cross-origin top: keep the masthead */ }
  var btn = document.getElementById('pp-sat-theme');
  if (!btn) return;
  btn.addEventListener('click', function(){
    var cur = document.documentElement.getAttribute('data-theme');
    if (!cur) { cur = window.matchMedia && window.matchMedia('(prefers-color-scheme: light)').matches ? 'light' : 'dark'; }
    var next = cur === 'dark' ? 'light' : 'dark';
    document.documentElement.setAttribute('data-theme', next);
    try { localStorage.setItem('theme', next); } catch (_) {}
  });
})();
</script>`;

// ---- papers profile (Stage 2 P1) ------------------------------------------
// The CSP bundlers strip Google-Fonts links from every paper, so the ten
// papers that ask for 'Crimson Pro' had silently rendered in Georgia since
// they shipped. These are the self-hosted latin-subset VARIABLE files (one
// upright file covers 400–900; the CSS2 API served byte-identical files for
// the two weights, which is how the variable font announced itself).
const PAPER_FONT_FACES = `<style>
@font-face { font-family: 'Crimson Pro'; font-style: normal; font-weight: 200 900; font-display: swap; src: url('/fonts/crimson-pro-v28-latin-var.woff2') format('woff2'); }
@font-face { font-family: 'Crimson Pro'; font-style: italic; font-weight: 200 900; font-display: swap; src: url('/fonts/crimson-pro-v28-latin-var-italic.woff2') format('woff2'); }
</style>`;

// One dark override for the shared paper var family (all 15+ Papers/ sources
// use the same --paper/--ink names; validation-as-proof adds four extras,
// covered below). Scoped @media screen so PRINT keeps cream-and-ink, and
// specificity html[data-theme]/(html:not(...)) beats the papers' own :root
// blocks regardless of injection order. Figures become "plates": the papers'
// hand-authored SVGs were inked for cream paper, so dark mode gives each one
// a soft paper backing instead of pretending they were drawn for night.
const PAPER_DARK_VARS = '--paper:#16130f;--paper-edge:#0d0b08;--ink:#e6dfd2;--ink-soft:#c6bfae;--ink-dim:#98917f;'
  + '--rule:#3a352c;--code-bg:#211d17;--quote-bg:#1d1913;'
  + '--muted:#9b937f;--faint:#221f19;--sel:#2c3322;'
  + 'color-scheme:dark;';
const PAPER_DARK_EXTRAS = 'body{background:var(--paper) !important;}'
  + 'figure, .figure, .fig { background:#f6f2e9; border-radius:6px; padding:10px 12px; }'
  + 'figure figcaption, .figure figcaption { background:transparent; color:#4a453b; }'
  + '.intuition { background:#1c2129 !important; }'
  + '.simcall { background:#17231b !important; }';
const PAPER_DARK_CSS = '<style>@media screen {'
  + 'html[data-theme="dark"] {' + PAPER_DARK_VARS + '}'
  + 'html[data-theme="dark"] ' + PAPER_DARK_EXTRAS.split('}').filter(Boolean).map(function (r) { return r + '}'; }).join('html[data-theme="dark"] ')
  + '@media (prefers-color-scheme: dark) {'
  + 'html:not([data-theme="light"]) {' + PAPER_DARK_VARS + '}'
  + 'html:not([data-theme="light"]) ' + PAPER_DARK_EXTRAS.split('}').filter(Boolean).map(function (r) { return r + '}'; }).join('html:not([data-theme="light"]) ')
  + '}'
  + '}</style>';

// Contents rail: built client-side from h2[id] where a real DOM exists (the
// two newest papers carry 12 sections each and shipped with no TOC at all).
// A <details> before the first h2, open on wide screens.
const PAPER_TOC_SCRIPT = `<script>
(function(){
  var hs = Array.prototype.slice.call(document.querySelectorAll('h2[id]'));
  if (hs.length < 4) return;
  var d = document.createElement('details');
  d.className = 'pp-sat-toc';
  if (window.innerWidth > 1100) d.open = true;
  var s = document.createElement('summary'); s.textContent = 'Contents'; d.appendChild(s);
  var ol = document.createElement('ol');
  hs.forEach(function(h){
    var li = document.createElement('li'); var a = document.createElement('a');
    a.href = '#' + h.id; a.textContent = h.textContent.replace(/\\s+/g, ' ').trim();
    li.appendChild(a); ol.appendChild(li);
  });
  d.appendChild(ol);
  var first = hs[0];
  first.parentNode.insertBefore(d, first);
})();
</script>`;
const PAPER_TOC_CSS = `<style>
.pp-sat-toc { margin: 1.4em 0; padding: 10px 16px; border: 1px solid var(--rule, #ddd); border-radius: 6px; background: var(--quote-bg, rgba(0,0,0,0.03)); }
.pp-sat-toc summary { cursor: pointer; font-weight: 600; color: var(--ink, inherit); }
.pp-sat-toc ol { margin: 8px 0 2px; padding-left: 22px; }
.pp-sat-toc li { margin: 3px 0; }
.pp-sat-toc a { color: var(--ink-soft, inherit); text-decoration: none; }
.pp-sat-toc a:hover { color: var(--accent, inherit); text-decoration: underline; }
@media print { .pp-sat-toc { display: none; } }
</style>`;

// Short-viewport title compaction (s905, prop-2026-08-19-001). On a landscape
// phone (844x390, 740x360, 932x430) a paper's own title matter (eyebrow, 34-44px
// title, subtitle, byline, affiliation, dateline, disclaimer) ran most of two
// screens before the first line of the paper. Mischa chose option (B) on
// 2026-09-19: compact the title block AND set the dateline and disclaimer at
// 12px/1.4. Nothing is hidden or collapsed. The AWARENESS disclaimer is an
// honesty statement and the datelines carry version corrections and errata, so
// both stay fully visible and are only set tighter. Even so the paper does not
// start on the first screen everywhere; tests/dashboard-mobile-audit.js reports
// where it does (the report-only paper fold).
//
// Every selector is boosted to 'html body ...' for the same reason as
// PAPER_DARK_CSS: withChrome injects this block right after <head>, BEFORE each
// paper's own <style>, so a same-specificity rule here loses to the paper's
// later sheet on every property the paper sets. Unboosted, only what a paper's
// own sheet leaves undecided gets through: measured on /awareness at 844x390,
// the first prose moved 789 -> 760px, against 541px with the boost.
// Scoped three ways: screen only (print untouched); short viewports only
// (max-width:1023px AND max-height:500px, so portrait phones, tablets and
// desktops are untouched); and the 'paper' and 'pillar' sections only, because
// the essays share class names (.eyebrow, h1.title, .byline, .disclaimer) but
// not this layout. The 44px satellite bar is deliberately left alone: it is the
// tap-target floor, and the s905 re-verification measured what shrinking it
// would buy at 7px.
// The byline/affiliation rule names div.byline/div.affil (the sixteen papers
// with a title block) rather than .byline: on the two article.paper pages the
// byline is a p.byline full of inline Lean paths, and at 13px their <code>
// measured 10.7px, below the 11px compact-type floor the mobile audit gates
// on, on two routes that had cleared it.
const PAPER_SHORT_CSS = `<style>
@media screen and (max-width: 1023px) and (max-height: 500px) {
  html body { padding-top: 10px; }
  html body .masthead { padding-bottom: 10px; margin-bottom: 14px; }
  html body h1.title { font-size: 28px; margin: 0 0 4px; }
  html body h1.subtitle { font-size: 17px; margin: 0 0 8px; }
  html body .eyebrow { margin-bottom: 6px; }
  html body div.byline, html body div.affil { font-size: 13px; }
  html body .dateline { font-size: 12px; line-height: 1.4; }
  html body .disclaimer { font-size: 12px; line-height: 1.4; margin: 8px 0 0; padding: 6px 10px; }
}
</style>`;
const PAPER_SHORT_SECTIONS = { paper: 1, pillar: 1 };

const PAPER_SECTIONS = { paper: 1, pillar: 1, essay: 1, story: 1 };

function esc(s) {
  return String(s || '').replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
}

function mastheadHtml(page) {
  const sibs = siteSiblings(page.href);
  const secLabel = SITE_SECTIONS[page.section] || '';
  return '<div class="pp-sat-mast" id="pp-sat-mast" role="navigation" aria-label="PhysProof">'
    + '<a class="pp-sat-word" href="/">PhysProof</a>'
    + (secLabel ? '<span class="pp-sat-sec">' + esc(secLabel) + '</span>' : '')
    + '<span class="pp-sat-here">' + esc(page.label) + '</span>'
    + '<span class="pp-sat-sibs">'
    + (sibs.prev ? '<a class="pp-sat-sib" href="' + esc(sibs.prev.href) + '" title="' + esc(sibs.prev.thesis || '') + '">&#8592; ' + esc(sibs.prev.label) + '</a>' : '')
    + (sibs.next ? '<a class="pp-sat-sib" href="' + esc(sibs.next.href) + '" title="' + esc(sibs.next.thesis || '') + '">' + esc(sibs.next.label) + ' &#8594;</a>' : '')
    + (page.darkOnly ? '' : '<button class="pp-sat-theme" id="pp-sat-theme" type="button" title="Toggle light/dark theme" aria-label="Toggle theme">&#9681;</button>')
    + '</span>'
    + '</div>';
}

function ogMetaHtml(page) {
  // Only add what the page does not already declare; the injector checks for
  // an existing og:title before inserting (validation-as-proof carries one).
  return '<meta property="og:title" content="' + esc(page.label) + ' — PhysProof">'
    + (page.thesis ? '<meta property="og:description" content="' + esc(page.thesis) + '">' : '')
    + '<meta property="og:type" content="article">'
    + '<meta property="og:image" content="https://physproof.thisness.us/og-image.png">'
    + '<link rel="canonical" href="https://physproof.thisness.us' + esc(page.href) + '">';
}

// darkOnly pages pin the resolved theme so THEME_CSS tokens match the page's
// hardcoded-dark body; the bootstrap above may have set 'light' from
// localStorage, so the pin must run after it.
const DARK_PIN = `<script>document.documentElement.setAttribute('data-theme','dark');</script>`;

const CHROME_CACHE = new Map();

export function withChrome(html, href) {
  const key = href + '|' + html.length + '|' + html.slice(0, 64);
  let out = CHROME_CACHE.get(key);
  if (out !== undefined) return out;
  const page = sitePage(href);
  if (!page || page.ownChrome) { CHROME_CACHE.set(key, html); return html; }
  const isPaper = !!PAPER_SECTIONS[page.section];
  const isShortPaper = !!PAPER_SHORT_SECTIONS[page.section];
  const headBlock = THEME_BOOTSTRAP
    + (page.darkOnly ? DARK_PIN : '')
    + FONT_FACES
    + (isPaper ? PAPER_FONT_FACES + PAPER_DARK_CSS + PAPER_TOC_CSS : '')
    + '<style>' + THEME_CSS + '</style>'
    + CHROME_CSS
    + (isShortPaper ? PAPER_SHORT_CSS : '')
    + (/property="og:title"/.test(html) ? '' : ogMetaHtml(page));
  out = html;
  // <head> anchor (fall back to prepending before <title> if a page ever
  // drops the plain tag; nothing matches → head block is skipped, the page
  // still serves).
  if (out.indexOf('<head>') !== -1) {
    out = out.replace('<head>', '<head>' + headBlock);
  } else {
    const hm = out.match(/<head[^>]*>/);
    if (hm) out = out.replace(hm[0], hm[0] + headBlock);
  }
  // <body> anchor for the masthead.
  const bm = out.match(/<body[^>]*>/);
  if (bm) out = out.replace(bm[0], bm[0] + mastheadHtml(page));
  // toggle/iframe script before </body> (append if the tag is missing).
  const tailBlock = CHROME_SCRIPT + (isPaper ? PAPER_TOC_SCRIPT : '');
  if (out.indexOf('</body>') !== -1) {
    out = out.replace('</body>', tailBlock + '</body>');
  } else {
    out += tailBlock;
  }
  CHROME_CACHE.set(key, out);
  return out;
}
