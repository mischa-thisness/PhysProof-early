#!/usr/bin/env node
// Temp probe v3: candidate-only scan for width-forcers on paper routes.
const puppeteer = require('puppeteer');

const BASE = 'https://physproof.thisness.us';
const ROUTES = process.argv[2]
  ? process.argv[2].split(',')
  : ['/gup', '/in-verse', '/riemann', '/glossary', '/the-field-that-wants-me',
     '/yang-mills', '/bootstrap', '/compression-intelligence',
     '/validation-as-proof', '/signed-riesz', '/chsh', '/wheeler-universe',
     '/read-me-against-the-evidence'];
const W = Number(process.argv[3] || 320);

const PROBE = (deviceW) => {
  const SEL = 'table, pre, svg, img, figure, iframe, canvas, ' +
    '.katex-display, .katex, mjx-container, math, ' +
    '[style*="width"], [width], code, .graph-wrap, .fig, .toc, blockquote';
  const cands = document.querySelectorAll(SEL);
  const out = [];
  let n = 0;
  for (const el of cands) {
    if (el.closest('svg') && el.tagName.toLowerCase() !== 'svg') continue; // skip svg internals
    if (++n > 8000) break;
    const r = el.getBoundingClientRect();
    const sw = el.scrollWidth || 0;
    if (r.width <= deviceW + 4 && r.right <= deviceW + 4 && sw <= deviceW + 4) continue;
    const s = getComputedStyle(el);
    if (s.display === 'none' || s.visibility === 'hidden') continue;
    let clipped = false, p = el.parentElement;
    while (p && p !== document.body) {
      const ps = getComputedStyle(p);
      if (/(hidden|scroll|auto|clip)/.test(ps.overflowX)) { clipped = true; break; }
      p = p.parentElement;
    }
    const id = el.id ? '#' + el.id : '';
    const cls = (el.className && typeof el.className === 'string')
      ? '.' + el.className.trim().split(/\s+/).slice(0, 3).join('.') : '';
    out.push({
      sel: (el.tagName.toLowerCase() + id + cls).slice(0, 90),
      w: Math.round(r.width),
      right: Math.round(r.right),
      sw,
      clipped,
      ws: s.whiteSpace,
      text: (el.textContent || '').trim().replace(/\s+/g, ' ').slice(0, 60),
    });
  }
  // widest unclipped first
  out.sort((a, b) => (b.clipped ? 0 : Math.max(b.w, b.right)) - (a.clipped ? 0 : Math.max(a.w, a.right)));
  return {
    innerW: window.innerWidth,
    docW: document.documentElement.scrollWidth,
    bodySW: document.body.scrollWidth,
    offenders: out.slice(0, 10),
    nWide: out.length,
  };
};

(async () => {
  const browser = await puppeteer.launch({ headless: 'new', args: ['--no-sandbox'], protocolTimeout: 180000 });
  for (const route of ROUTES) {
    const page = await browser.newPage();
    try {
      await page.setViewport({ width: W, height: 800, deviceScaleFactor: 1, isMobile: false, hasTouch: false });
      try {
        await page.goto(BASE + route, { waitUntil: 'networkidle2', timeout: 45000 });
      } catch {
        await page.goto(BASE + route, { waitUntil: 'domcontentloaded', timeout: 30000 });
      }
      await new Promise(r => setTimeout(r, 1500));
      const res = await page.evaluate(PROBE, W);
      console.log(`=== ${route} @ ${W}  innerW=${res.innerW} docW=${res.docW} bodySW=${res.bodySW} wideCands=${res.nWide}`);
      for (const o of res.offenders) {
        console.log(`  w=${String(o.w).padStart(5)} right=${String(o.right).padStart(5)} sw=${String(o.sw).padStart(5)} clip=${o.clipped ? 'Y' : 'N'} ws=${o.ws.padEnd(8)} ${o.sel}`);
        console.log(`           | ${o.text}`);
      }
    } catch (e) {
      console.log(`=== ${route}  FAILED: ${e.message.slice(0, 120)}`);
    } finally {
      await page.close().catch(() => {});
    }
  }
  await browser.close();
})();
