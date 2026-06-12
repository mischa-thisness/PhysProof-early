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
//
// It writes a JSON report + full-page PNG screenshots, one per (route,width).
//
// Usage:
//   node dashboard-mobile-audit.js                              # local wrangler dev
//   node dashboard-mobile-audit.js --url https://physproof.thisness.us
//   node dashboard-mobile-audit.js --skip-server --url http://localhost:8787
//   node dashboard-mobile-audit.js --widths 360,390 --routes /,/live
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
const baseUrl = (urlFlagIdx !== -1 && args[urlFlagIdx + 1]) ? args[urlFlagIdx + 1] : 'http://localhost:8787';
const outDir = path.join(__dirname, 'mobile-audit-papers');

// Mobile viewport widths to test. 320 = narrowest in use (iPhone SE 1st gen,
// fold outer). 360 = most common Android. 390 = most common iPhone. 768 = the
// "tablet dead zone" between the 599px phone breakpoint and the 1023px one.
const WIDTHS = flag('--widths', '320,360,390,768').split(',').map(Number);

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
];
const ROUTES = flag('--routes', DEFAULT_ROUTES.join(',')).split(',');

const TAP_MIN = 44;       // px — minimum comfortable tap target
const FONT_MIN = 12;      // px — below this body text is hard to read on phones

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------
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
const MEASURE_FN = (viewportW, TAP_MIN, FONT_MIN) => {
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
  const bottomTab = document.querySelector('.mobile-tab-bar, .bottom-tab-bar, [class*="bottom-tab"], nav[class*="mobile"]');
  const hamburger = document.querySelector('.mobile-menu-btn, .hamburger, [class*="hamburger"], [aria-label*="menu" i]');
  let bottomTabH = 0;
  if (bottomTab) {
    const rb = bottomTab.getBoundingClientRect();
    const sb = getComputedStyle(bottomTab);
    if (sb.display !== 'none' && sb.visibility !== 'hidden') bottomTabH = Math.round(rb.height);
  }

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
    bottomTabPresent: !!bottomTab,
    bottomTabH,
    hamburgerPresent: !!hamburger,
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

  // "Trapped" = the visible content overflows the viewport but #content can't
  // scroll to reveal it. That's the user-facing failure.
  const trapped = !contentScrollable && traps.length > 0 && traps[0].clippedPx > 40;

  return {
    docScrollable,
    contentScrollable,
    contentOverflow: Math.round(contentOverflow),
    contentClientH: Math.round(contentClientH),
    contentScrollH: Math.round(contentScrollH),
    trapped,
    traps: traps.slice(0, 8),
  };
};

// ---------------------------------------------------------------------------
// Main
// ---------------------------------------------------------------------------
(async () => {
  let wranglerProc = null;
  let browser = null;
  const report = { baseUrl, generatedAt: new Date().toISOString(), widths: WIDTHS, routes: ROUTES, results: [] };

  if (!fs.existsSync(outDir)) fs.mkdirSync(outDir, { recursive: true });

  try {
    const needLocalServer = !skipServer && urlFlagIdx === -1;
    if (needLocalServer) {
      console.log('Starting wrangler dev in dashboard/ ...');
      wranglerProc = spawn('npx', ['wrangler', 'dev', '--port', '8787'], {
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
    } else if (!skipServer) {
      console.log(`Testing external URL: ${baseUrl}`);
      await waitForServer(baseUrl, 15000);
    }

    console.log('Launching headless browser ...');
    browser = await puppeteer.launch({
      headless: true,
      args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage', '--disable-gpu', '--use-gl=swiftshader'],
    });

    for (const route of ROUTES) {
      for (const width of WIDTHS) {
        const page = await browser.newPage();
        const isPhone = width < 600;
        await page.setViewport({
          width, height: Math.round(width * 2.1),
          deviceScaleFactor: 2, isMobile: isPhone, hasTouch: isPhone,
        });
        // A real mobile UA so any UA-sniffing path takes the phone branch.
        await page.setUserAgent(
          'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1'
        );
        const pageErrors = [];
        page.on('pageerror', e => pageErrors.push(e.message.slice(0, 120)));

        const url = `${baseUrl}${route}`;
        let measure = null, shot = null, err = null, scroll = null, subviews = [];
        try {
          await page.goto(url, { waitUntil: 'networkidle2', timeout: 45000 }).catch(async () => {
            // networkidle2 can hang on long-poll feeds; fall back to domcontentloaded
            await page.goto(url, { waitUntil: 'domcontentloaded', timeout: 30000 });
          });
          await new Promise(r => setTimeout(r, 4500)); // client-side render + data fetch
          measure = await page.evaluate(MEASURE_FN, width, TAP_MIN, FONT_MIN);
          scroll = await page.evaluate(SCROLL_FN);
          const file = `${slug(route)}__${width}.png`;
          shot = path.join(outDir, file);
          await page.screenshot({ path: shot, fullPage: true }).catch(async () => {
            await page.screenshot({ path: shot, fullPage: false });
          });

          // Drive the phone bottom-tab bar (Graph / Live / Journals / Heartbeats /
          // More) and re-probe scroll per sub-view. This reproduces the exact
          // "tap a tab, can't scroll" report — the sub-views share one .live-container
          // and toggle via body.mobile-view-* classes, so each must be checked.
          if (isPhone) {
            const tabCount = await page.$$eval('.bottom-tab-item', els => els.length).catch(() => 0);
            for (let ti = 0; ti < tabCount; ti++) {
              try {
                const label = await page.$$eval('.bottom-tab-item',
                  (els, i) => (els[i] && els[i].textContent || '').trim().slice(0, 16), ti);
                await page.$$eval('.bottom-tab-item', (els, i) => { if (els[i]) els[i].click(); }, ti);
                await new Promise(r => setTimeout(r, 900));
                const sp = await page.evaluate(SCROLL_FN);
                const slabel = (label || ('tab' + ti)).replace(/[^a-z0-9]/gi, '').toLowerCase() || ('tab' + ti);
                const sfile = `${slug(route)}__${width}__${slabel}.png`;
                await page.screenshot({ path: path.join(outDir, sfile), fullPage: true }).catch(() => {});
                subviews.push({ tab: label, ...sp, screenshot: path.relative(__dirname, path.join(outDir, sfile)) });
              } catch { /* best-effort per tab */ }
            }
          }
        } catch (e) {
          err = e.message.slice(0, 160);
        }
        const entry = {
          route, width, url,
          screenshot: shot ? path.relative(__dirname, shot) : null,
          pageErrors: pageErrors.slice(0, 5),
          error: err,
          ...(measure || {}),
          scroll,
          subviews,
        };
        report.results.push(entry);
        const trapNote = scroll && scroll.trapped
          ? `SCROLL-TRAPPED(${scroll.traps[0] ? scroll.traps[0].sel + ' clips ' + scroll.traps[0].clippedPx + 'px' : '?'})`
          : (scroll ? `scroll=${scroll.contentScrollable ? 'ok' : 'none'}` : '');
        const subTrapped = subviews.filter(s => s.trapped).map(s => (s.tab || '?'));
        const subNote = subTrapped.length ? `subviews-trapped[${subTrapped.join(',')}]` : '';
        const tag = err ? `ERROR ${err}` :
          `overflow=${measure.overflowPx}px tap<44=${measure.tapTooSmallCount} tinyFont=${measure.tinyFontsCount}(min ${measure.minFontPx}) ${trapNote} ${subNote} ${measure.blank ? 'BLANK' : ''}`;
        console.log(`  ${route} @${width}  ${tag}`);
        await page.close();
      }
    }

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
  } catch (err) {
    console.error(`\nFATAL: ${err.message}`);
  } finally {
    if (browser) await browser.close().catch(() => {});
    if (wranglerProc) {
      try { process.kill(-wranglerProc.pid, 'SIGTERM'); } catch { wranglerProc.kill('SIGTERM'); }
      await new Promise(r => setTimeout(r, 1000));
      try { process.kill(-wranglerProc.pid, 'SIGKILL'); } catch { /* dead */ }
    }
    process.exit(0);
  }
})();
