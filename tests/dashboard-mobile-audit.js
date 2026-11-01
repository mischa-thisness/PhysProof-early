#!/usr/bin/env node
//
// PhysProof Dashboard — Mobile Audit Harness
//
// Renders every SPA route (and key paper routes) at several mobile
// viewport widths, then measures the things that actually break mobile UX:
//
//   - Horizontal overflow (document scrollWidth > viewport width), with the
//     specific offending elements named (selector + overflow px).
//   - Sub-44px tap targets (links / buttons / role=button that are visible
//     but too small to tap reliably — WCAG 2.5.5 / Apple HIG 44pt).
//   - Tiny rendered fonts (visible text computed font-size < 12px).
//   - Fixed-element / content overlap risk (bottom-tab bar overlapping the
//     end of scrollable content; fixed chrome covering the viewport).
//   - Presence of the mobile chrome (bottom tab bar, hamburger) per route.
//   - Vertical budget on SHORT viewports: --widths accepts WxH pairs, and the
//     default set includes three landscape phones. A width-only sweep cannot
//     see a header that is fine at 844x1112 and 65% of the screen at 844x390.
//   - Paper fold (REPORT-ONLY, never gated): on the companion-paper and pillar
//     routes, where the title block ends and the first prose block starts, as
//     px and as a fraction of the viewport height, plus whether that prose
//     starts on the first screen. See PAPER_FOLD below.
//
// It writes a JSON report + full-page PNG screenshots, one per (route,viewport).
//
// Usage:
//   node dashboard-mobile-audit.js                              # local wrangler dev
//   node dashboard-mobile-audit.js --url https://physproof.thisness.us
//   node dashboard-mobile-audit.js --skip-server --url http://localhost:8787
//   node dashboard-mobile-audit.js --widths 360,390 --routes /,/live
//   node dashboard-mobile-audit.js --widths 844x390,932x430    # landscape phones
//   node dashboard-mobile-audit.js --local-shell            # working-tree CSS/JS + live data
//   node dashboard-mobile-audit.js --local-shell --gate --out /tmp/run1
//
// Exit code is always 0 (this is an audit, not a gate) unless a fatal
// harness error occurs. Findings live in the JSON report.

const { spawn } = require('child_process');
const path = require('path');
const fs = require('fs');

let puppeteer;
try {
  puppeteer = require('puppeteer');
} catch {
  console.error('ERROR: puppeteer is not installed. Run: cd tests && npm install');
  process.exit(1);
}

// ---------------------------------------------------------------------------
// CLI flags
// ---------------------------------------------------------------------------
const args = process.argv.slice(2);
function flag(name, fallback) {
  const i = args.indexOf(name);
  return i !== -1 && args[i + 1] ? args[i + 1] : fallback;
}
const skipServer = args.includes('--skip-server');
const urlFlagIdx = args.indexOf('--url');
// --local-shell renders the WORKING TREE shell (buildSpaHtml) against real
// production /api data: the document request is intercepted and answered with
// locally built HTML, everything else passes through. That is the fast edit
// loop for CSS/JS work -- no wrangler, no deploy, real data.
const localShell = args.includes('--local-shell');
const gate = args.includes('--gate');
const defaultBase = localShell ? 'https://physproof.thisness.us' : 'http://localhost:8787';
const baseUrl = (urlFlagIdx !== -1 && args[urlFlagIdx + 1]) ? args[urlFlagIdx + 1] : defaultBase;
const outDir = path.resolve(flag('--out', path.join(__dirname, 'mobile-audit')));

// Mobile viewport widths to test. 320 = narrowest in use (iPhone SE 1st gen,
// fold outer). 360 = most common Android. 390 = most common iPhone. 768 = the
// "tablet dead zone" between the 599px phone breakpoint and the 1023px one.
// An entry is either a bare width (portrait, height from the table below) or an
// explicit WxH pair. The pairs exist because a width-only sweep is blind by
// construction to anything the viewport HEIGHT causes: a landscape phone is
// wide enough to match the tablet tier and short enough that the tier's header
// is most of the screen. s851 shipped eight widths, 40 combinations and a green
// gate while 844x390 carried a 255px header over a 390px viewport -- 65%, with
// the feed entirely off-screen. Every one of those widths was portrait. The
// three landscape pairs below are the tripwire for that class of defect.
const LANDSCAPE = '844x390,740x360,932x430';
const WIDTHS = flag('--widths', '320,390,600,768,834,1024,1280,1440,' + LANDSCAPE)
  .split(',')
  .map((tok) => {
    const m = String(tok).trim().match(/^(\d+)x(\d+)$/i);
    return m ? { w: Number(m[1]), h: Number(m[2]) } : { w: Number(tok), h: null };
  })
  .filter((v) => Number.isFinite(v.w) && v.w > 0);

// Real device heights per width (the old width*2.1 gave a 1613px-tall "768"
// tablet, which hides every vertical-budget problem -- header ratio, panel
// stacking, scroll traps -- behind an impossible viewport).
const HEIGHTS = {
  320: 568, 360: 740, 390: 844, 412: 915, 600: 960,
  768: 1024, 834: 1112, 1024: 768, 1280: 800, 1440: 900,
};
function heightFor(w) { return HEIGHTS[w] || Math.round(w * 1.6); }
// A viewport is short when the height-keyed compact rules in styles/responsive.js
// fire (max-height:500px). Reported so a reader can tell which regime a row is in.
function isShort(h) { return h <= 500; }
function labelFor(v) { return v.h ? (v.w + 'x' + v.h) : String(v.w); }

// Tiers, matching the CSS: phone <=599, tablet 600-1023, desktop >=1024.
function tierOf(w) { return w < 600 ? 'phone' : (w < 1024 ? 'tablet' : 'desktop'); }

// SPA routes (client-side router) + key standalone paper routes.
// Keep in sync with SPA_ROUTES in dashboard/src/index.js — routes retired
// from the Worker allowlist 404 and would only produce guaranteed-BLANK
// noise here (/paradigm, /learn, /text were retired in s579).
const DEFAULT_ROUTES = [
  '/',                 // Graph (the home view, heaviest chrome)
  '/live',             // Live feed
  '/sorrys',           // Wall of open sorrys (masonry grid)
  '/awareness',        // The Participatory Proof paper (standalone HTML)
  '/awareness/live',   // AWARENESS Live (4 panels)
  '/falsifiers',       // Falsifiers list
  '/lessons',          // Lessons learned
  '/honest-history',   // Honest-count trajectory (SVG chart)
  '/axiom-simulator',  // Axiom-discharge simulator
  '/atlas',            // Proof Atlas (standalone GPU page, dedicated Worker branch — s851)
  '/classic',          // Worker alias of the 2D home view, linked from the Argon shell
  // '/argon' is declared in CHROME below and audited on request (--routes
  // /argon); it is not a default route because its shell carries eight 9.5 px
  // text rules below the 11 px compact floor, so a --gate run would fail on it
  // until the Argon owner raises them (recorded 2026-10-25).
];
const ROUTES = flag('--routes', DEFAULT_ROUTES.join(',')).split(',');

// ---- ghost-page vitality probe (s873, MORE-audit tripwire) ----------------
// The data-wired More pages have twice decayed into ghosts while every layout
// gate stayed green: /lessons fell to one row when its length filter fought
// the emitter's cap, and two pages read "235 experiments across 0 domains"
// for a season because a payload key moved. Layout probes cannot see that —
// a page can be perfectly responsive and empty. This probe asserts each
// route's CONTENT is alive against the live data the audit already loads,
// and its findings join the --gate verdict (deduped to one per route).
const GHOST_FN = (route) => {
  const text = (document.body && document.body.innerText) || '';
  const bad = [];
  if (/across\s+0\s+domains/.test(text)) bad.push('says "0 domains" (benchmark stats wiring broken)');
  if (route === '/sorrys') {
    if (!document.querySelector('.sorry-card')) bad.push('no sorry cards rendered');
    if (!/Permanent admissions/i.test(text)) bad.push('permanent-admissions section missing');
  } else if (route === '/lessons') {
    // P6: the page reads the lessons-index KV store (5k+ journal insights);
    // the headline stat "<N> insights" is the durable-store vitality signal.
    // The old "Showing N of" footer no longer exists — matching it alone
    // would have let the probe pass vacuously against the new view.
    const m = text.match(/(\d+)\s+insights/i);
    const n = m ? parseInt(m[1], 10) : 0;
    if (n < 1000) bad.push('lessons archive shows ' + n + ' insights — lessons-index not loaded (durable-store decay)');
  } else if (route === '/honest-history') {
    if (!document.querySelector('.honest-chart path')) bad.push('no trajectory path rendered');
    // The session-indexed proof-kind series is the page's content; the
    // date-keyed /api/history fallback rendering alone means the intelligence
    // payload never reached the chart (the legend only exists on the real path).
    else if (!/trust-weighted honest count/i.test(text)) bad.push('fallback chart only — proof-kind history not rendered');
  } else if (route === '/falsifiers') {
    const n = (text.match(/would be wrong if/gi) || []).length;
    if (n < 5) bad.push('only ' + n + ' falsifier card(s)');
    try {
      // When the slack profile shipped, the risk board must render from it.
      if (window.intelData && window.intelData.empirical_slack && !/risk board/i.test(text)) {
        bad.push('empirical-slack data present but no risk board rendered');
      }
    } catch (_) {}
  } else if (route === '/axiom-simulator') {
    if (document.querySelectorAll('.ax-row').length < 20) bad.push('axiom list under 20 rows');
  }
  return { fail: bad.length > 0, detail: bad.join('; ') };
};

const TAP_MIN = 44;       // px — minimum comfortable tap target
const FONT_MIN = 12;      // px — below this body text is hard to read on phones

// Which element carries each route's persistent chrome, and therefore which
// element the vertical budget is measured against.
//
// This map exists because of a specific defect class (found s851 by the /atlas
// seat, auditing their own change): the budget probe measured `#header`, and a
// standalone page has none, so it reported 0px and PASSED. A probe whose
// subject does not exist on the page reads as a green cell exactly like a real
// pass -- the number was true and the question was wrong. Meanwhile /atlas was
// carrying an 81px bar with sixteen 32px controls at 844x390, entirely
// unmeasured.
//
// So a route must DECLARE its chrome. Absence from this map is itself a
// finding, deliberately: defaulting an unknown route to `#header` would hand
// the next standalone page exactly the free pass /atlas had, which fixes the
// instance and leaves the class. Adding a route costs one line, which is the
// right amount of friction for the thing that cost us a real defect.
//
// Value is a CSS selector, or the string 'none' for a route that genuinely has
// no persistent chrome (declared, not assumed).
const CHROME = {
  '/': '#header',
  '/live': '#header',
  '/sorrys': '#header',
  '/awareness/live': '#header',
  '/falsifiers': '#header',
  '/lessons': '#header',
  '/honest-history': '#header',
  '/axiom-simulator': '#header',
  '/papers': '#header',
  '/progress': '#header',
  '/roadmap': '#header',
  '/atlas': '#atlas-bar',
  '/argon': '#argon-top-bar',   // PhysProof-Argon 3D shell (dashboard/src/argon/shell.js)
  '/classic': '#header',        // Worker alias of the 2D home view
  // Satellite chrome (s873, lib/satellite-chrome.js): the shared 44px
  // masthead adopted by the standalone explorers + glossary.
  '/chsh': '#pp-sat-mast',
  '/darwinism': '#pp-sat-mast',
  '/glossary': '#pp-sat-mast',
  // Companion papers served through withChrome carry that same injected
  // masthead (the paper's own title block is content, per /awareness below).
  '/extractable-fraction': '#pp-sat-mast',
  '/p-vs-np': '#pp-sat-mast',
  '/learning-curve': '#pp-sat-mast',
  '/math-2-0': '#pp-sat-mast',
  '/theophyseval-claude': '#pp-sat-mast',
  // Standalone paper page. It HAS a <header class="masthead">, but MEASURED
  // (844x390, production): position static, top 30 -> -570 under scroll, i.e.
  // it scrolls away. That is a title block -- content -- not persistent
  // chrome. Declaring it as chrome applied the vertical-budget threshold to a
  // masthead and produced "711px (182%)", a red cell whose only meaning was
  // "this paper has a title page": a true number answering the wrong question,
  // which is the exact defect this map exists to kill. So: 'none', and the
  // 'none' declaration is itself falsified below rather than trusted.
  // (Separately real, and NOT this gate's business: 711px of masthead on a
  // 390px-tall screen means ~2 screens of scrolling before the paper starts.
  // That is a content-layout finding for the papers bundle, not a chrome one.)
  '/awareness': 'none',
  // The other paper and pillar routes (s905, prop-2026-08-19-001), 'none' for
  // the reason /awareness is: the only chrome is the same withChrome satellite
  // bar, which is position:static and scrolls away, above a title block that is
  // content. Declared so a --routes run over the papers measures them instead
  // of reporting "route not declared"; the pinnedOffenders falsifier still
  // applies to every one of them. (/extractable-fraction, /p-vs-np,
  // /learning-curve and /math-2-0 above were declared earlier against
  // '#pp-sat-mast' and keep that declaration.)
  '/in-verse': 'none',
  // /validation-as-proof: 'none' holds on phones only. At >=1024px its nav.toc is a
  // sticky side rail, which the height-only 'none' falsifier flags (as it did before
  // this route was declared) — do not read this entry as verified at desktop widths.
  '/validation-as-proof': 'none',
  '/chiang-reply': 'none',
  '/cyclic-universe': 'none',
  '/compression-intelligence': 'none',
  '/aware-sun': 'none',
  '/proof-indigestion': 'none',
  '/language-of-thought': 'none',
  '/common-model': 'none',
  '/objectivity-geometry': 'none',
  '/einselection-coarse-grained': 'none',
  '/yang-mills': 'none',
  '/bootstrap': 'none',
  '/gup': 'none',
  '/riemann': 'none',
  '/signed-riesz': 'none',
};
function chromeFor(route) {
  return Object.prototype.hasOwnProperty.call(CHROME, route) ? CHROME[route] : null;
}

// Paper fold -- REPORT-ONLY (s905, prop-2026-08-19-001). Nothing measured here
// feeds the gate verdict; a gate on it is a separate, later decision, made
// only after the report has been read.
//
// The question: on a short landscape phone, how far down does a companion
// paper actually start? Measured at 844x390 before the s905 compaction
// (lib/satellite-chrome.js PAPER_SHORT_CSS), the first prose began 497-789px
// down a 390px screen on 18 of these 19 routes -- up to two screens of title
// matter: eyebrow, title, subtitle, byline, affiliation, dateline, disclaimer.
// (The 19th, /objectivity-geometry, renders zoomed out: innerWidth 1055 on an
// 844px device, so its fraction is against its own 488px innerHeight.)
// The CHROME budget above cannot see that, correctly --
// the title block scrolls away, so it is content, not chrome -- which is why
// this is a separate measurement and not a chrome declaration.
//
// Value = the selector of the route's FIRST PROSE block, declared per route
// instead of guessed. The obvious guess ("the first <p> after the header") is
// wrong on /awareness, whose abstract is a div with no <p> in it, so the guess
// latches onto a paragraph deep in section 1. A declared selector that matches
// nothing visible is reported as a finding with a null top, never as a 0: a 0
// would read as "the paper starts at the top of the screen".
const PAPER_FOLD = {
  '/awareness': '.abstract',
  '/in-verse': '.abstract',
  '/validation-as-proof': 'h2',
  '/chiang-reply': '.abstract',
  '/cyclic-universe': '.abstract',
  '/compression-intelligence': '.abstract',
  '/aware-sun': '.abstract',
  '/proof-indigestion': '.abstract',
  '/language-of-thought': '.abstract',
  '/common-model': '.abstract',
  '/objectivity-geometry': 'h2#sec-abstract',
  '/einselection-coarse-grained': 'h2#sec-abstract',
  '/extractable-fraction': '.abstract',
  '/p-vs-np': '.abstract',
  '/learning-curve': '.abstract',
  '/math-2-0': '.abstract',
  '/theophyseval-claude': '.abstract',
  '/yang-mills': '.abstract',
  '/bootstrap': '.abstract',
  '/gup': '.abstract',
  '/riemann': '.abstract',
  '/signed-riesz': '.abstract',
};
function paperFoldFor(route) {
  return Object.prototype.hasOwnProperty.call(PAPER_FOLD, route) ? PAPER_FOLD[route] : null;
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------
// Build the SPA shell from the working tree (esbuild-emit buildSpaHtml) so the
// audit can render UNCOMMITTED CSS/JS. Mirrors tests/render-lean-viewer.mjs.
function buildLocalShell() {
  const { execFileSync } = require('child_process');
  const os = require('os');
  const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'pp-shell-'));
  const repo = path.resolve(__dirname, '..');
  const entry = path.join(tmp, '_entry.mjs');
  const outHtml = path.join(tmp, 'spa.html');
  fs.writeFileSync(entry,
    'import { buildSpaHtml } from ' + JSON.stringify(repo + '/dashboard/src/html/shell.js') + ';\n' +
    'import fs from "fs";\n' +
    'fs.writeFileSync(' + JSON.stringify(outHtml) + ', buildSpaHtml({}));\n');
  execFileSync('npx', ['esbuild', entry, '--bundle', '--platform=node',
    '--loader:.woff2=binary', '--outfile=' + path.join(tmp, '_emit.cjs'), '--log-level=warning'],
    { cwd: path.join(repo, 'dashboard'), stdio: 'inherit' });
  execFileSync('node', [path.join(tmp, '_emit.cjs')], { stdio: 'inherit' });
  const html = fs.readFileSync(outHtml, 'utf8');
  console.log('Local shell built: ' + html.length + ' bytes (working tree)');
  return html;
}

async function waitForServer(url, timeoutMs = 30000) {
  const start = Date.now();
  while (Date.now() - start < timeoutMs) {
    try { const r = await fetch(url); if (r.ok) return; } catch { /* not ready */ }
    await new Promise(r => setTimeout(r, 500));
  }
  throw new Error(`Server at ${url} not ready within ${timeoutMs / 1000}s`);
}

function slug(route) {
  return route === '/' ? 'root' : route.replace(/^\//, '').replace(/\//g, '_').replace(/[^a-z0-9_]/gi, '');
}

// In-page measurement. Returns a structured per-(route,width) finding object.
// Runs entirely in the browser context.
const MEASURE_FN = (viewportW, TAP_MIN, FONT_MIN, CHROME_SEL) => {
  const docW = document.documentElement.scrollWidth;
  const innerW = window.innerWidth;
  const overflowPx = Math.max(0, docW - innerW);

  // ---- horizontal overflow offenders ----
  const offenders = [];
  if (overflowPx > 1) {
    const all = document.querySelectorAll('body *');
    for (const el of all) {
      const r = el.getBoundingClientRect();
      if (r.width === 0 || r.height === 0) continue;
      const style = getComputedStyle(el);
      if (style.visibility === 'hidden' || style.display === 'none') continue;
      // Element whose right edge pushes past the viewport, or that is itself
      // wider than the viewport (the usual root cause of the page scroll).
      const right = r.left + r.width;
      if (right > innerW + 1 || r.width > innerW + 1) {
        // skip if an ancestor already clips it (overflow hidden/scroll)
        let clipped = false;
        let p = el.parentElement;
        while (p) {
          const ps = getComputedStyle(p);
          if (/(hidden|scroll|auto|clip)/.test(ps.overflowX)) { clipped = true; break; }
          p = p.parentElement;
        }
        if (clipped) continue;
        const id = el.id ? '#' + el.id : '';
        const cls = (el.className && typeof el.className === 'string')
          ? '.' + el.className.trim().split(/\s+/).slice(0, 3).join('.') : '';
        offenders.push({
          sel: (el.tagName.toLowerCase() + id + cls).slice(0, 80),
          w: Math.round(r.width),
          right: Math.round(right),
          overBy: Math.round(Math.max(right - innerW, r.width - innerW)),
        });
      }
    }
  }
  // Keep the worst offenders (widest / furthest past edge), dedup by selector.
  const seen = new Set();
  const topOffenders = offenders
    .sort((a, b) => b.overBy - a.overBy)
    .filter(o => { if (seen.has(o.sel)) return false; seen.add(o.sel); return true; })
    .slice(0, 12);

  // ---- tap targets ----
  const tapTooSmall = [];
  const tapSel = 'a, button, [role="button"], input[type="checkbox"], input[type="radio"], .clickable, [onclick], summary';
  const tapEls = document.querySelectorAll(tapSel);
  const tapSeen = new Set();
  for (const el of tapEls) {
    const r = el.getBoundingClientRect();
    if (r.width === 0 || r.height === 0) continue;
    const style = getComputedStyle(el);
    if (style.visibility === 'hidden' || style.display === 'none' || style.pointerEvents === 'none') continue;
    // Only count elements in the viewport top region (most likely above-fold
    // chrome) plus any in the scroll — but cap to avoid huge lists.
    if (r.width < TAP_MIN || r.height < TAP_MIN) {
      const id = el.id ? '#' + el.id : '';
      const cls = (el.className && typeof el.className === 'string')
        ? '.' + el.className.trim().split(/\s+/).slice(0, 2).join('.') : '';
      const sel = (el.tagName.toLowerCase() + id + cls).slice(0, 60);
      const label = (el.getAttribute('aria-label') || el.textContent || '').trim().slice(0, 24);
      const key = sel + '|' + Math.round(r.width) + 'x' + Math.round(r.height);
      if (tapSeen.has(key)) continue;
      tapSeen.add(key);
      tapTooSmall.push({ sel, label, w: Math.round(r.width), h: Math.round(r.height) });
    }
  }

  // ---- tiny fonts ----
  const tinyFonts = [];
  const fontSeen = new Set();
  const textEls = document.querySelectorAll('body *');
  for (const el of textEls) {
    // only leaf-ish elements with direct text
    const hasDirectText = Array.from(el.childNodes).some(n => n.nodeType === 3 && n.textContent.trim().length > 1);
    if (!hasDirectText) continue;
    // SVG <text> is artwork drawn in user units and scaled by the viewBox, so
    // its computed px is not the UI legibility signal this probe is about (the
    // SVG rule is the portrait mobile twin, docs/SVG-PROTOCOL.md).
    if (el.closest && el.closest('svg')) continue;
    // <sub>/<sup> render at ~0.75em BY DESIGN. Once the base is on the floor
    // (12px prose -> 9.5px subscript) that ratio is correct typography, and
    // forcing a subscript up to the floor would be the actual defect. Skipped
    // here rather than exempted in the gate, so the number stays meaningful.
    const tn = el.tagName;
    if (tn === 'SUB' || tn === 'SUP') continue;
    const r = el.getBoundingClientRect();
    if (r.width === 0 || r.height === 0) continue;
    const style = getComputedStyle(el);
    if (style.visibility === 'hidden' || style.display === 'none') continue;
    const fs = parseFloat(style.fontSize);
    if (fs && fs < FONT_MIN) {
      const cls = (el.className && typeof el.className === 'string')
        ? '.' + el.className.trim().split(/\s+/).slice(0, 2).join('.') : el.tagName.toLowerCase();
      const key = cls + '|' + fs;
      if (fontSeen.has(key)) continue;
      fontSeen.add(key);
      tinyFonts.push({ sel: cls.slice(0, 50), px: Math.round(fs * 10) / 10, sample: (el.textContent || '').trim().slice(0, 30) });
    }
  }
  tinyFonts.sort((a, b) => a.px - b.px);

  // ---- mobile chrome presence ----
  const isVisible = (el) => {
    if (!el) return false;
    const s = getComputedStyle(el);
    if (s.display === 'none' || s.visibility === 'hidden') return false;
    const r = el.getBoundingClientRect();
    return r.width > 0 && r.height > 0;
  };
  const bottomTab = document.querySelector('.mobile-tab-bar, .bottom-tab-bar, [class*="bottom-tab"], nav[class*="mobile"]');
  const hamburger = document.querySelector('.mobile-menu-btn, .hamburger, [class*="hamburger"], [aria-label*="menu" i]');
  let bottomTabH = 0;
  if (bottomTab) {
    const rb = bottomTab.getBoundingClientRect();
    const sb = getComputedStyle(bottomTab);
    if (sb.display !== 'none' && sb.visibility !== 'hidden') bottomTabH = Math.round(rb.height);
  }
  // A leaked/orphaned hamburger (created on a phone load, never removed on
  // resize) is a real defect, so record VISIBILITY, not mere presence.
  const hamburgerVisible = isVisible(hamburger);

  // ---- vertical budget: how much of the screen is chrome? ----
  // Measure the chrome the ROUTE DECLARES (see the CHROME map), not a
  // hardcoded #header. A missing subject is reported as such -- chromeFound
  // false -- so the gate can tell "this page has no chrome to measure" apart
  // from "this page's chrome measures fine", which a bare 0 could not.
  // A 'none' declaration must be falsifiable, or it is just the free pass
  // again with a signature on it. If a route claims no persistent chrome,
  // nothing pinned to the viewport may be eating it: any visible fixed/sticky
  // element taller than 25% of the screen contradicts the claim.
  //
  // KNOWN LIMIT, stated rather than left for someone to assume away: this
  // catches fixed/sticky chrome, NOT app-shell chrome. The SPA's own #header
  // is position:static and stays put only because the document does not
  // scroll (#content does), so a route that falsely declared 'none' while
  // rendering the app shell would still slip through. Closing that needs a
  // scroll-and-remeasure inside the page, which is why it is not here yet.
  // The check below is a real falsifier for standalone pages -- which is the
  // only kind of route 'none' is ever legitimate for -- and no more.
  const pinnedOffenders = [];
  if (CHROME_SEL === 'none') {
    for (const el of document.querySelectorAll('body *')) {
      const cs = getComputedStyle(el);
      if (cs.position !== 'fixed' && cs.position !== 'sticky') continue;
      const rr = el.getBoundingClientRect();
      if (rr.width <= 0 || rr.height <= 0) continue;
      if (cs.display === 'none' || cs.visibility === 'hidden') continue;
      if (rr.height > window.innerHeight * 0.25) {
        pinnedOffenders.push({
          sel: el.tagName.toLowerCase() + (el.className && typeof el.className === 'string' ? '.' + el.className.trim().split(/\s+/).slice(0, 2).join('.') : ''),
          h: Math.round(rr.height), pos: cs.position,
        });
      }
    }
  }
  const chromeSel = (CHROME_SEL && CHROME_SEL !== 'none') ? CHROME_SEL : null;
  const chromeEl = chromeSel ? document.querySelector(chromeSel) : null;
  const chromeFound = !!chromeEl && isVisible(chromeEl);
  const chromePx = chromeFound ? Math.round(chromeEl.getBoundingClientRect().height) : 0;
  const chromePct = chromeFound ? Math.round((chromePx / window.innerHeight) * 100) / 100 : 0;
  // headerPx/headerPct keep their names and meaning for every route whose
  // declared chrome IS #header, so existing report readers and thresholds
  // continue to work; they now simply follow the declaration.
  const headerEl = chromeEl;
  const headerPx = chromePx;
  const headerPct = chromePct;

  // ---- panel overlap (the tablet /live failure: shrunk flex columns whose
  // overflow:visible content paints on top of the next panel) ----
  const panelSels = ['.journal-panel', '.feed', '.heartbeats-panel', '.graph-list-view', '.graph-wrap'];
  const panels = [];
  for (const sel of panelSels) {
    const el = document.querySelector(sel);
    if (!isVisible(el)) continue;
    const r = el.getBoundingClientRect();
    panels.push({ sel, top: Math.round(r.top), bottom: Math.round(r.bottom), left: Math.round(r.left), right: Math.round(r.right) });
  }
  const overlaps = [];
  for (let i = 0; i < panels.length; i++) {
    for (let j = i + 1; j < panels.length; j++) {
      const a = panels[i], b = panels[j];
      const ox = Math.min(a.right, b.right) - Math.max(a.left, b.left);
      const oy = Math.min(a.bottom, b.bottom) - Math.max(a.top, b.top);
      if (ox > 8 && oy > 8) overlaps.push({ a: a.sel, b: b.sel, area: Math.round(ox * oy) });
    }
  }

  // ---- navigation reachability (the parity question) ----
  const navMoreBtn = document.getElementById('nav-more-btn');
  const tabMoreBtn = document.getElementById('tab-more-toggle');
  const navLinks = Array.from(document.querySelectorAll('.pp-header-nav a, .pp-header-nav button'))
    .filter(isVisible).length;
  const nav = {
    navMoreVisible: isVisible(navMoreBtn),
    tabMoreVisible: isVisible(tabMoreBtn),
    navLinksVisible: navLinks,
    bottomTabItems: Array.from(document.querySelectorAll('.bottom-tab-item')).filter(isVisible).length,
    liveSubnavTabs: Array.from(document.querySelectorAll('.live-subnav [role="tab"]')).filter(isVisible).length,
    graphModeToggle: isVisible(document.querySelector('.graph-mode-toggle')),
  };

  // ---- body / page sanity ----
  const bodyTextLen = document.body.innerText.trim().length;
  const scrollH = document.documentElement.scrollHeight;

  return {
    viewportW,
    innerW,
    docW,
    overflowPx,
    horizontalScroll: overflowPx > 1,
    topOffenders,
    tapTooSmall: tapTooSmall.slice(0, 25),
    tapTooSmallCount: tapTooSmall.length,
    tinyFonts: tinyFonts.slice(0, 15),
    tinyFontsCount: tinyFonts.length,
    minFontPx: tinyFonts.length ? tinyFonts[0].px : null,
    chromeSel: chromeSel,
    pinnedOffenders: pinnedOffenders.slice(0, 5),
    chromeDeclared: CHROME_SEL || null,
    chromeFound,
    chromePx,
    chromePct,
    bottomTabPresent: !!bottomTab,
    bottomTabH,
    hamburgerPresent: !!hamburger,
    hamburgerVisible,
    headerPx,
    headerPct,
    overlaps,
    nav,
    bodyTextLen,
    scrollH,
    blank: bodyTextLen < 80,
  };
};

// Vertical-scroll-health probe. Runs in the browser context.
//
// The dashboard uses a fixed-frame shell: html / body / #app-shell are
// overflow:hidden and #content is the *designated* scroll container on phone
// (#content { overflow-y:auto }). A tab view "can't scroll" when an
// intermediate wrapper (e.g. .live-container { height:100%; overflow:hidden })
// is exactly #content's height and clips the real content, so #content has
// nothing to scroll. This probe finds that directly:
//   - is #content actually scrollable (scrollHeight > clientHeight)?
//   - which clipping ancestors (overflowY hidden/clip) hide overflowing
//     content the user cannot reach? (the scroll trap)
const SCROLL_FN = () => {
  const content = document.getElementById('content');
  const se = document.scrollingElement || document.documentElement;
  const docScrollable = se.scrollHeight > se.clientHeight + 2;

  let contentScrollable = false, contentOverflow = 0, contentClientH = 0, contentScrollH = 0;
  if (content) {
    contentClientH = content.clientHeight;
    contentScrollH = content.scrollHeight;
    contentScrollable = contentScrollH > contentClientH + 2;
    contentOverflow = contentScrollH - contentClientH;
  }

  // Clip traps: visible elements whose computed overflowY hides/clips, while
  // their own content is meaningfully taller than their box. That content is
  // unreachable by scrolling — the signature of the "can't scroll" bug.
  const traps = [];
  const scope = content || document.body;
  for (const el of scope.querySelectorAll('*')) {
    const s = getComputedStyle(el);
    if (s.display === 'none' || s.visibility === 'hidden') continue;
    const oy = s.overflowY;
    if (oy !== 'hidden' && oy !== 'clip') continue;
    const clipped = el.scrollHeight - el.clientHeight;
    if (clipped > 8 && el.clientHeight > 0) {
      const id = el.id ? '#' + el.id : '';
      const cls = (el.className && typeof el.className === 'string')
        ? '.' + el.className.trim().split(/\s+/).slice(0, 2).join('.') : '';
      traps.push({
        sel: (el.tagName.toLowerCase() + id + cls).slice(0, 50),
        clippedPx: Math.round(clipped),
        boxH: Math.round(el.clientHeight),
      });
    }
  }
  traps.sort((a, b) => b.clippedPx - a.clippedPx);

  // #content itself can be the trap: renderCurrentView() inline-sets
  // overflow:hidden for the graph/live views, and before the >=1023 fix that
  // clipped the whole tablet list view with no scroller anywhere. The old probe
  // only looked at DESCENDANTS of #content, so it could not see this.
  let contentTrapped = false;
  if (content) {
    const cs = getComputedStyle(content);
    const clipsSelf = cs.overflowY === 'hidden' || cs.overflowY === 'clip';
    const clippedPx = contentScrollH - contentClientH;
    if (clipsSelf && clippedPx > 40) {
      // Not a trap if a big inner element is itself a scroller (desktop model:
      // .graph-wrap / .journal-panel scroll internally).
      let innerScroller = false;
      for (const el of content.querySelectorAll('*')) {
        const s2 = getComputedStyle(el);
        if (s2.display === 'none' || s2.visibility === 'hidden') continue;
        if (!/(auto|scroll)/.test(s2.overflowY)) continue;
        if (el.scrollHeight > el.clientHeight + 8 && el.clientHeight >= contentClientH * 0.5) { innerScroller = true; break; }
      }
      if (!innerScroller) {
        contentTrapped = true;
        traps.unshift({ sel: '#content', clippedPx: Math.round(clippedPx), boxH: Math.round(contentClientH) });
      }
    }
  }

  // "Trapped" = the visible content overflows the viewport but #content can't
  // scroll to reveal it. That's the user-facing failure.
  const trapped = contentTrapped || (!contentScrollable && traps.length > 0 && traps[0].clippedPx > 40);

  return {
    docScrollable,
    contentScrollable,
    contentOverflow: Math.round(contentOverflow),
    contentClientH: Math.round(contentClientH),
    contentScrollH: Math.round(contentScrollH),
    contentTrapped,
    trapped,
    traps: traps.slice(0, 8),
  };
};

// Panel-overlap re-probe, used after driving a sub-view. Same rule as the one
// inside MEASURE_FN: two visible panels whose rects intersect are painting over
// each other, which is what the tablet /live tier did before the fix.
const OVERLAP_FN = () => {
  const vis = (el) => {
    if (!el) return false;
    const s = getComputedStyle(el);
    if (s.display === 'none' || s.visibility === 'hidden') return false;
    const r = el.getBoundingClientRect();
    return r.width > 0 && r.height > 0;
  };
  const sels = ['.journal-panel', '.feed', '.heartbeats-panel', '.graph-list-view', '.graph-wrap'];
  const boxes = [];
  for (const sel of sels) {
    const el = document.querySelector(sel);
    if (!vis(el)) continue;
    const r = el.getBoundingClientRect();
    boxes.push({ sel, top: r.top, bottom: r.bottom, left: r.left, right: r.right });
  }
  const overlaps = [];
  for (let i = 0; i < boxes.length; i++) {
    for (let j = i + 1; j < boxes.length; j++) {
      const a = boxes[i], b = boxes[j];
      const ox = Math.min(a.right, b.right) - Math.max(a.left, b.left);
      const oy = Math.min(a.bottom, b.bottom) - Math.max(a.top, b.top);
      if (ox > 8 && oy > 8) overlaps.push({ a: a.sel, b: b.sel, area: Math.round(ox * oy) });
    }
  }
  return { overlaps };
};

// Paper-fold probe (report-only; see PAPER_FOLD). Runs in the browser context
// on a fresh load, and reports document coordinates (rect + scrollY) so a
// restored scroll position cannot shift the numbers.
//   title block = header.masthead | header.titleblock | else the LAST of
//                 h1.subtitle / .byline / .affil / .dateline / .disclaimer that
//                 precedes the first prose block (the eight papers without a
//                 <header> carry the same title matter, disclaimer included, as
//                 the eight with one -- so the disclaimer counts on both)
//   first prose = the route's declared selector; missing -> null + finding
const PAPER_FOLD_FN = (proseSel) => {
  const innerH = window.innerHeight;
  const sy = window.scrollY || 0;
  const vis = (el) => {
    if (!el) return false;
    const s = getComputedStyle(el);
    if (s.display === 'none' || s.visibility === 'hidden') return false;
    const r = el.getBoundingClientRect();
    return r.width > 0 && r.height > 0;
  };
  const frac = (px) => (px == null ? null : Math.round((px / innerH) * 100) / 100);
  const describe = (el) => {
    if (!el) return null;
    const cls = (typeof el.className === 'string' && el.className.trim())
      ? '.' + el.className.trim().split(/\s+/).slice(0, 2).join('.') : '';
    return el.tagName.toLowerCase() + cls;
  };
  const prose = document.querySelector(proseSel);
  const proseFound = vis(prose);
  const proseTopPx = proseFound ? Math.round(prose.getBoundingClientRect().top + sy) : null;
  let titleEl = document.querySelector('header.masthead, header.titleblock');
  if (!vis(titleEl)) {
    titleEl = null;
    if (proseFound) {
      const before = Array.from(document.querySelectorAll('h1.subtitle, .byline, .affil, .dateline, .disclaimer'))
        .filter((el) => vis(el) && (el.compareDocumentPosition(prose) & Node.DOCUMENT_POSITION_FOLLOWING));
      if (before.length) titleEl = before[before.length - 1];
    }
  }
  const titleBottomPx = titleEl ? Math.round(titleEl.getBoundingClientRect().bottom + sy) : null;
  return {
    proseSel,
    proseFound,
    proseTopPx,
    proseTopFrac: frac(proseTopPx),
    titleSel: describe(titleEl),
    titleFound: !!titleEl,
    titleBottomPx,
    titleBottomFrac: frac(titleBottomPx),
    // Does the first prose block start on the first screen? null (not false)
    // when it was not found: an unmeasured fold is not a failed one.
    aboveFold: proseFound ? proseTopPx < innerH : null,
    innerH,
  };
};

// ---------------------------------------------------------------------------
// Main
// ---------------------------------------------------------------------------
(async () => {
  let wranglerProc = null;
  let browser = null;
  let exitCode = 0;
  const report = { baseUrl, generatedAt: new Date().toISOString(), widths: WIDTHS, routes: ROUTES, results: [] };

  if (!fs.existsSync(outDir)) fs.mkdirSync(outDir, { recursive: true });

  try {
    const localHtml = localShell ? buildLocalShell() : null;
    const needLocalServer = !skipServer && !localShell && urlFlagIdx === -1;
    if (needLocalServer) {
      console.log('Starting wrangler dev in dashboard/ ...');
      // --config is mandatory: wrangler 4.x otherwise walks up and picks
      // wrangler.papers.jsonc at the repo root, serving an assets-only worker
      // whose SPA routes 404 (documented in scripts/deploy-dashboard.sh).
      wranglerProc = spawn('npx', ['wrangler', 'dev', '--config', './wrangler.toml', '--port', '8787'], {
        cwd: path.resolve(__dirname, '..', 'dashboard'),
        stdio: ['ignore', 'pipe', 'pipe'], detached: false,
      });
      wranglerProc.stderr.on('data', c => {
        const l = c.toString();
        if (/Error|error|Ready/.test(l)) process.stderr.write(`  [wrangler] ${l}`);
      });
      wranglerProc.on('error', e => { console.error(`wrangler failed: ${e.message}`); process.exit(1); });
      await waitForServer(baseUrl, 30000);
      console.log('Server ready.');
    } else if (!skipServer && !localShell) {
      console.log(`Testing external URL: ${baseUrl}`);
      await waitForServer(baseUrl, 15000);
    }
    if (localShell) console.log(`Local shell + live data from ${baseUrl}`);

    console.log('Launching headless browser ...');
    browser = await puppeteer.launch({
      headless: true,
      args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage', '--disable-gpu', '--use-gl=swiftshader'],
    });

    for (const route of ROUTES) {
      for (const viewport of WIDTHS) {
        const width = viewport.w;
        const height = viewport.h || heightFor(width);
        const vpLabel = labelFor(viewport);
        const chromeDecl = chromeFor(route);
        const page = await browser.newPage();
        const tier = tierOf(width);
        const isPhone = tier === 'phone';
        // A landscape phone reports the tablet tier by width, but it is a phone
        // in the hand: give it the phone UA so any UA-sniffing path agrees with
        // the finger holding it.
        const isTouch = tier !== 'desktop' || isShort(height);
        await page.setViewport({
          width, height,
          deviceScaleFactor: 2, isMobile: isTouch, hasTouch: isTouch,
        });
        // A real mobile UA so any UA-sniffing path takes the phone branch.
        // Tablets get a touch UA too -- measuring 768 as a small desktop was
        // how the tablet tier stayed broken through three audits.
        if (isTouch) {
          await page.setUserAgent(isPhone
            ? 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1'
            : 'Mozilla/5.0 (iPad; CPU OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1');
        }
        if (localShell) {
          // Only SPA-shell paths get the working-tree shell. Satellite and
          // standalone routes (/chsh, /darwinism, /glossary, /awareness,
          // /atlas, /story/*) are served by the Worker with their OWN chrome;
          // answering those with the SPA shell made every chrome assertion on
          // them measure nothing (the /chsh pp-sat-mast false-fail, s873, and
          // the older "/atlas hdr=0" class). Those documents now pass through
          // to the base URL, so in --local-shell the audit measures the
          // working-tree shell for SPA routes and the DEPLOYED page for
          // satellites — an honest split, but remember which one a finding is
          // about. Keep the set in sync with SPA_ROUTES in dashboard/src/index.js.
          const SPA_PATHS = new Set([
            '/', '/index.html', '/live', '/classic', '/sorrys', '/awareness/live',
            '/falsifiers', '/lessons', '/honest-history', '/axiom-simulator', '/papers',
            '/progress', '/roadmap',
          ]);
          await page.setRequestInterception(true);
          page.on('request', (req) => {
            try {
              if (req.resourceType() === 'document' && req.url().indexOf(baseUrl) === 0
                  && SPA_PATHS.has(new URL(req.url()).pathname)) {
                return req.respond({ status: 200, contentType: 'text/html; charset=utf-8', body: localHtml });
              }
            } catch (_) { /* fall through */ }
            return req.continue();
          });
        }
        // Start every measurement from a first-visit state. The browser is
        // reused across routes and widths, so localStorage persists between
        // them -- and once the harness itself began driving the graph
        // List/Graph toggle, a choice made at 768 leaked into the phone run and
        // that iteration no longer measured the default it claimed to. Ordering
        // must not change the numbers.
        await page.evaluateOnNewDocument(() => {
          try { localStorage.clear(); sessionStorage.clear(); } catch (_) { /* private mode */ }
        });
        const pageErrors = [];
        page.on('pageerror', e => pageErrors.push(e.message.slice(0, 120)));

        const url = `${baseUrl}${route}`;
        let measure = null, shot = null, err = null, scroll = null, subviews = [], menus = null, vitality = null, fold = null;
        try {
          await page.goto(url, { waitUntil: 'networkidle2', timeout: 45000 }).catch(async () => {
            // networkidle2 can hang on long-poll feeds; fall back to domcontentloaded
            await page.goto(url, { waitUntil: 'domcontentloaded', timeout: 30000 });
          });
          await new Promise(r => setTimeout(r, 4500)); // client-side render + data fetch
          measure = await page.evaluate(MEASURE_FN, width, TAP_MIN, FONT_MIN, chromeDecl);
          scroll = await page.evaluate(SCROLL_FN);
          // Paper fold, on the fresh load before anything below clicks or
          // scrolls. Report-only; a probe error is recorded, never thrown.
          const foldSel = paperFoldFor(route);
          if (foldSel) {
            fold = await page.evaluate(PAPER_FOLD_FN, foldSel)
              .catch((e) => ({ proseSel: foldSel, error: String(e.message || e).slice(0, 120) }));
          }
          // Ghost probe ONLY where a real data source exists: --local-shell
          // (live production data) or an explicit --url. The default mode
          // spins up wrangler dev with EMPTY KV, where every data-driven view
          // is legitimately empty — a ghost verdict there measures the
          // harness, not the page (this exact confusion cost an hour on
          // 2026-08-21: three "production" ghost findings were localhost).
          if (localShell || urlFlagIdx !== -1) {
            // Data views can render their loading shell for a while on a cold
            // ~10 MB fetch; retry before declaring a page dead. A genuinely
            // empty page stays failed through every retry.
            vitality = await page.evaluate(GHOST_FN, route).catch(() => null);
            for (let vr = 0; vr < 2 && vitality && vitality.fail; vr++) {
              await new Promise(r => setTimeout(r, 6000));
              vitality = await page.evaluate(GHOST_FN, route).catch(() => vitality);
            }
          }
          const file = `${slug(route)}__${vpLabel}.png`;
          shot = path.join(outDir, file);
          await page.screenshot({ path: shot, fullPage: true }).catch(async () => {
            await page.screenshot({ path: shot, fullPage: false });
          });

          // Drive the phone bottom-tab bar (Graph / Live / Journals / Heartbeats /
          // More) and re-probe scroll per sub-view. This reproduces the exact
          // "tap a tab, can't scroll" report — the sub-views share one .live-container
          // and toggle via body.mobile-view-* classes, so each must be checked.
          // Sub-view driving. Phone: the bottom tab bar. Tablet: the in-content
          // Live segmented control + the graph List/Graph toggle. Both tiers get
          // the same scroll/overlap re-probe per state.
          const driveSel = isPhone ? '.bottom-tab-item'
            : (tier === 'tablet'
                ? (route === '/live' ? '.live-subnav [role="tab"]' : '.graph-mode-toggle button')
                : null);
          if (driveSel) {
            const tabCount = await page.$$eval(driveSel, els => els.length).catch(() => 0);
            for (let ti = 0; ti < tabCount; ti++) {
              try {
                const label = await page.$$eval(driveSel,
                  (els, i) => (els[i] && els[i].textContent || '').trim().slice(0, 16), ti);
                await page.$$eval(driveSel, (els, i) => { if (els[i]) els[i].click(); }, ti);
                await new Promise(r => setTimeout(r, 1100));
                const sp = await page.evaluate(SCROLL_FN);
                const sm = await page.evaluate(OVERLAP_FN);
                const slabel = (label || ('tab' + ti)).replace(/[^a-z0-9]/gi, '').toLowerCase() || ('tab' + ti);
                const sfile = `${slug(route)}__${vpLabel}__${slabel}.png`;
                await page.screenshot({ path: path.join(outDir, sfile), fullPage: true }).catch(() => {});
                subviews.push({ tab: label, ...sp, ...sm, screenshot: path.relative(__dirname, path.join(outDir, sfile)) });
              } catch { /* best-effort per tab */ }
            }
          }

          // Menu reachability: open More (phone sheet or header popover) and
          // count what it actually offers, then check Search opens the palette.
          try {
            menus = await page.evaluate(async () => {
              const vis = (el) => {
                if (!el) return false;
                const s = getComputedStyle(el);
                if (s.display === 'none' || s.visibility === 'hidden') return false;
                const r = el.getBoundingClientRect();
                return r.width > 0 && r.height > 0;
              };
              const sleep = (ms) => new Promise(r => setTimeout(r, ms));
              const out = { moreItems: 0, paperItems: 0, routeItems: 0, searchOpens: false, kind: null };
              const navMore = document.getElementById('nav-more-btn');
              const tabMore = document.getElementById('tab-more-toggle');
              const btn = vis(navMore) ? navMore : (vis(tabMore) ? tabMore : null);
              if (!btn) return out;
              out.kind = btn.id;
              // The sub-view drive loop may have already opened the phone sheet
              // (More is one of the bottom tabs); clicking again would TOGGLE it
              // shut and report zero items.
              const findMenu = () => {
                const cands = [document.getElementById('tab-more-menu'), document.getElementById('nav-more-popover')];
                return cands.find(m => m && vis(m)) || null;
              };
              // The sub-view drive loop may already have opened the phone sheet
              // (More is one of the bottom tabs); clicking again would toggle it
              // shut and report zero items. Pick the VISIBLE container: the
              // desktop popover is in the DOM at phone width too, inside a
              // display:none nav, and choosing it reported 0 items.
              if (!findMenu()) { btn.click(); await sleep(400); }
              const menu = findMenu();
              if (menu) {
                const items = Array.from(menu.querySelectorAll('a, button')).filter(vis);
                out.moreItems = items.length;
                out.routeItems = items.filter(a => (a.getAttribute('href') || '').indexOf('/') === 0 || a.hasAttribute('data-nav')).length;
                out.paperItems = items.filter(a => /awareness|in-verse|chiang|cyclic|common-model|validation-as-proof|compression|aware-sun|proof-indigestion|language-of-thought|objectivity|einselection|extractable|p-vs-np|learning-curve|math-2-0/.test(a.getAttribute('href') || '')).length;
                const search = items.find(a => /search/i.test((a.textContent || '')));
                if (search) {
                  search.click();
                  await sleep(500);
                  out.searchOpens = !!(document.getElementById('cmdk-overlay') || document.querySelector('.cmdk-overlay'));
                  const esc = document.getElementById('cmdk-close');
                  if (esc) esc.click();
                }
              }
              await sleep(150);
              const still = document.getElementById('nav-more-popover');
              if (still && still.classList.contains('open')) btn.click();
              const sheet = document.getElementById('tab-more-menu');
              if (sheet) sheet.remove();
              return out;
            });
          } catch (e) { menus = { error: String(e.message || e).slice(0, 80) }; }
        } catch (e) {
          err = e.message.slice(0, 160);
        }
        const entry = {
          route, width, height, viewport: vpLabel, short: isShort(height), chromeDecl, url,
          screenshot: shot ? path.relative(__dirname, shot) : null,
          pageErrors: pageErrors.slice(0, 5),
          error: err,
          tier,
          ...(measure || {}),
          scroll,
          subviews,
          menus,
          vitality,
          paperFold: fold,
        };
        report.results.push(entry);
        const trapNote = scroll && scroll.trapped
          ? `SCROLL-TRAPPED(${scroll.traps[0] ? scroll.traps[0].sel + ' clips ' + scroll.traps[0].clippedPx + 'px' : '?'})`
          : (scroll ? `scroll=${scroll.contentScrollable ? 'ok' : 'none'}` : '');
        const subTrapped = subviews.filter(s => s.trapped).map(s => (s.tab || '?'));
        const subNote = subTrapped.length ? `subviews-trapped[${subTrapped.join(',')}]` : '';
        const subOverlaps = subviews.reduce((n, sv) => n + ((sv.overlaps || []).length), 0);
        const ovNote = (measure && measure.overlaps && measure.overlaps.length) || subOverlaps
          ? `OVERLAP=${(measure.overlaps || []).length + subOverlaps}` : '';
        const hdrNote = measure ? (measure.chromeDeclared === 'none' ? 'chrome=none(declared)' : `chrome=${measure.chromeSel || '?'} ${measure.chromeFound ? measure.chromePx + 'px(' + Math.round(measure.chromePct * 100) + '%)' : 'NOT-FOUND'}`) : '';
        const menuNote = menus && !menus.error
          ? `more=${menus.moreItems}(papers ${menus.paperItems}${menus.searchOpens ? ',search ok' : ''})` : '';
        const foldNote = !fold ? ''
          : (fold.error ? 'fold=ERROR'
            : (fold.proseFound ? `fold=${fold.proseTopPx}px(${Math.round(fold.proseTopFrac * 100)}%${fold.aboveFold ? ',above' : ''})`
              : `fold=NOT-FOUND(${fold.proseSel})`));
        const tag = err ? `ERROR ${err}` :
          `overflow=${measure.overflowPx}px ${hdrNote} tap<44=${measure.tapTooSmallCount} tinyFont=${measure.tinyFontsCount}(min ${measure.minFontPx}) ${trapNote} ${ovNote} ${subNote} ${menuNote} ${foldNote} ${measure.blank ? 'BLANK' : ''}`;
        console.log(`  ${route} @${vpLabel}  ${tag}`);
        await page.close();
      }
    }

    // Paper-fold roll-up (REPORT-ONLY): recorded under report.paperFold and
    // printed below, and deliberately absent from the gate verdict further
    // down. A declared first-prose selector that matched nothing, or a page
    // with no findable title block, is listed here as a finding.
    const foldRows = report.results.filter((r) => r.paperFold);
    const foldFindings = [];
    for (const r of foldRows) {
      const where = `${r.route}@${r.viewport || r.width}`;
      const f = r.paperFold;
      if (f.error) { foldFindings.push(`${where}: paper-fold probe error -- ${f.error}`); continue; }
      if (!f.proseFound) foldFindings.push(`${where}: first-prose selector ${f.proseSel} matched nothing visible -- the fold was NOT measured (a finding, not a 0)`);
      if (!f.titleFound) foldFindings.push(`${where}: no title block found (header.masthead, header.titleblock, or title matter before the first prose)`);
    }
    report.paperFold = {
      gated: false,
      measured: foldRows.length,
      aboveFold: foldRows.filter((r) => r.paperFold.aboveFold === true).length,
      findings: foldFindings,
    };

    const reportPath = path.join(outDir, 'report.json');
    fs.writeFileSync(reportPath, JSON.stringify(report, null, 2));
    console.log(`\nReport written: ${reportPath}`);
    console.log(`Screenshots in: ${outDir}`);

    // ---- compact console summary ----
    console.log('\n=== Mobile Audit Summary ===');
    const byRoute = {};
    for (const r of report.results) {
      if (r.error) continue;
      const k = r.route;
      byRoute[k] = byRoute[k] || { overflow: 0, tap: 0, tiny: 0, minFont: 99, blankW: [], trapped: new Set() };
      byRoute[k].overflow = Math.max(byRoute[k].overflow, r.overflowPx || 0);
      byRoute[k].tap = Math.max(byRoute[k].tap, r.tapTooSmallCount || 0);
      byRoute[k].tiny = Math.max(byRoute[k].tiny, r.tinyFontsCount || 0);
      if (r.minFontPx != null) byRoute[k].minFont = Math.min(byRoute[k].minFont, r.minFontPx);
      if (r.blank) byRoute[k].blankW.push(r.width);
      if (r.scroll && r.scroll.trapped) byRoute[k].trapped.add('view@' + r.width);
      (r.subviews || []).forEach(sv => { if (sv.trapped) byRoute[k].trapped.add((sv.tab || 'tab') + '@' + r.width); });
    }
    for (const [route, s] of Object.entries(byRoute)) {
      const flags = [];
      if (s.trapped.size) flags.push(`SCROLL-TRAPPED{${[...s.trapped].join(',')}}`);
      if (s.overflow > 1) flags.push(`OVERFLOW ${s.overflow}px`);
      if (s.tap > 0) flags.push(`${s.tap} small-tap`);
      if (s.tiny > 0) flags.push(`${s.tiny} tiny-font(min ${s.minFont}px)`);
      if (s.blankW.length) flags.push(`BLANK@${s.blankW.join(',')}`);
      console.log(`  ${route.padEnd(20)} ${flags.length ? flags.join('  ') : 'clean'}`);
    }
    if (foldRows.length) {
      console.log('\n=== Paper fold (report-only, not gated) ===');
      for (const r of foldRows) {
        const f = r.paperFold;
        const where = `${r.route}@${r.viewport || r.width}`;
        if (f.error || !f.proseFound) { console.log(`  ${where.padEnd(40)} not measured`); continue; }
        console.log(`  ${where.padEnd(40)} title ends ${String(f.titleBottomPx).padStart(5)}px   prose starts ${String(f.proseTopPx).padStart(5)}px = ${Math.round(f.proseTopFrac * 100)}% of ${f.innerH}px   ${f.aboveFold ? 'ABOVE the fold' : 'below the fold'}`);
      }
      foldFindings.forEach((f) => console.log('  ? ' + f));
      console.log(`  ${report.paperFold.aboveFold} of ${report.paperFold.measured} measured rows start the paper on the first screen.`);
    }
    // ---- gate verdict (opt-in via --gate) ----
    // Thresholds are the acceptance numbers from the responsive-tier plan.
    const failures = [];
    const ghostSeen = new Set();
    for (const r of report.results) {
      if (r.error) { failures.push(`${r.route}@${r.viewport || r.width}: ${r.error}`); continue; }
      const where = `${r.route}@${r.viewport || r.width}`;
      if (r.blank) failures.push(`${where}: BLANK`);
      // Ghost-page tripwire: content vitality against live data, one finding
      // per route (the emptiness does not vary by viewport).
      if (r.vitality && r.vitality.fail && !ghostSeen.has(r.route)) {
        ghostSeen.add(r.route);
        failures.push(`${r.route}: GHOST-PAGE — ${r.vitality.detail}`);
      }
      if ((r.overflowPx || 0) > 1) failures.push(`${where}: horizontal overflow ${r.overflowPx}px`);
      if (r.scroll && r.scroll.trapped) failures.push(`${where}: scroll trap`);
      if ((r.subviews || []).some(sv => sv.trapped)) failures.push(`${where}: sub-view scroll trap`);
      const ov = (r.overlaps || []).length + (r.subviews || []).reduce((n, sv) => n + ((sv.overlaps || []).length), 0);
      if (ov > 0) failures.push(`${where}: ${ov} panel overlap(s)`);
      // Chrome declaration. A budget probe pointed at an element the page does
      // not have reports 0px and PASSES -- it reads as a green cell exactly
      // like a real pass, which is how /atlas carried an unmeasured 81px bar
      // through every audit. So the route must declare what carries its
      // chrome, an undeclared route is a finding, and a declared selector that
      // is absent is a finding rather than a zero.
      if (!r.chromeDecl) {
        failures.push(`${where}: route not declared in the CHROME map -- add it (selector, or 'none' if it genuinely has no chrome). An undeclared route would otherwise be measured against an element it may not have.`);
      } else if (r.chromeDecl === 'none' && (r.pinnedOffenders || []).length) {
        const o = r.pinnedOffenders[0];
        failures.push(`${where}: route declares chrome 'none' but ${o.sel} is ${o.pos} and ${o.h}px tall -- the declaration is false, give the route a real chrome selector`);
      } else if (r.chromeDecl !== 'none' && !r.chromeFound) {
        failures.push(`${where}: declared chrome ${r.chromeDecl} not found or not visible -- the vertical budget measured nothing (this is the /atlas hdr=0 defect class, not a pass)`);
      }
      // Header budget, measured two ways because neither alone is honest.
      // The RATIO catches a header that swallows a tall screen; the ABSOLUTE
      // px catches nothing on a short one (an iPhone SE is 568px tall, so a
      // perfectly compact 284px header still reads as 50% there). A tier fails
      // only when it breaches BOTH, i.e. the header is both large in itself and
      // large relative to the screen. The phone header legitimately carries the
      // logo, wordmark, two identity chips, a 3-line subtitle and the headline
      // metric; the pre-fix values it must keep catching were 339px / 40% on a
      // phone and 566px / 55% on a tablet.
      const hdrPctMax = r.tier === 'phone' ? 0.34 : (r.tier === 'tablet' ? 0.32 : 0.42);
      const hdrPxMax = r.tier === 'desktop' ? 340 : 300;
      if (r.headerPct > hdrPctMax && r.headerPx > hdrPxMax) {
        failures.push(`${where}: header ${r.headerPx}px (${Math.round(r.headerPct * 100)}%) > ${hdrPxMax}px + ${Math.round(hdrPctMax * 100)}%`);
      }
      // Type floor per tier. The compact tiers carry a real floor (11px) set in
      // styles/responsive.js. Desktop keeps its historic density -- a handful of
      // 7.5px micro-labels in the live feed predate this work and are read at
      // arm's length on a large screen -- so its bar is set where that density
      // sits rather than pretending the pass changed it.
      const fontMin = r.tier === 'desktop' ? 7 : 11;
      if (r.minFontPx != null && r.minFontPx < fontMin) failures.push(`${where}: font ${r.minFontPx}px < ${fontMin}px`);
      if (r.hamburgerVisible && r.tier !== 'phone') failures.push(`${where}: orphaned hamburger visible`);
      // The same defect class, for the two tier-scoped Live controls. Both are
      // built unconditionally by client-app.js and confined to their tier by
      // CSS alone, so one missing rule leaks an unstyled, dead row into a tier
      // that has no job for it. The subnav did exactly that above 1023 from
      // s851 until 2026-08-31 -- and this very probe was already recording
      // liveSubnavTabs:3 at 1024 and 1280 while the gate stayed green, because
      // the number fed the printout and nothing else. A probe is not a gate.
      const tierNav = r.nav || {};
      if (tierNav.liveSubnavTabs > 0 && r.tier !== 'tablet') {
        failures.push(`${where}: orphaned Live subnav visible (${tierNav.liveSubnavTabs} tabs) -- it is tablet-only`);
      }
      if (tierNav.bottomTabItems > 0 && r.tier !== 'phone') {
        failures.push(`${where}: orphaned bottom tab bar visible (${tierNav.bottomTabItems} items) -- it is phone-only`);
      }
    }
    if (failures.length) {
      console.log('\n=== Gate findings (' + failures.length + ') ===');
      failures.forEach(f => console.log('  ! ' + f));
    } else {
      console.log('\nGate: clean across ' + report.results.length + ' route/width combinations.');
    }
    report.gate = { failures, clean: failures.length === 0 };
    fs.writeFileSync(reportPath, JSON.stringify(report, null, 2));
    if (gate && failures.length) { exitCode = 1; }
  } catch (err) {
    console.error(`\nFATAL: ${err.message}`);
    exitCode = 1;
  } finally {
    if (browser) await browser.close().catch(() => {});
    if (wranglerProc) {
      try { process.kill(-wranglerProc.pid, 'SIGTERM'); } catch { wranglerProc.kill('SIGTERM'); }
      await new Promise(r => setTimeout(r, 1000));
      try { process.kill(-wranglerProc.pid, 'SIGKILL'); } catch { /* dead */ }
    }
    // Exit 0 unless --gate was requested and something failed: this stays an
    // audit by default, and becomes a gate only when asked.
    process.exit(exitCode);
  }
})();
