// First-screen screenshots in both themes + a direct visibility probe of the
// dateline and disclaimer. usage: node shots.js <port> <outdir>
const puppeteer = require('puppeteer');
const fs = require('fs');
const path = require('path');
const [, , port, outDir] = process.argv;
const base = 'http://127.0.0.1:' + port;
fs.mkdirSync(outDir, { recursive: true });
const SHOT_ROUTES = ['/awareness', '/in-verse', '/einselection-coarse-grained', '/wheeler-universe'];
const PROBE_ROUTES = ['/awareness', '/in-verse', '/chiang-reply', '/cyclic-universe', '/compression-intelligence',
  '/aware-sun', '/proof-indigestion', '/language-of-thought', '/common-model', '/extractable-fraction', '/p-vs-np',
  '/yang-mills', '/bootstrap', '/gup', '/riemann', '/signed-riesz'];
const UA = 'Mozilla/5.0 (iPad; CPU OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1';
(async () => {
  const browser = await puppeteer.launch({ headless: true,
    args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage', '--disable-gpu', '--use-gl=swiftshader'] });
  const open = async (route, w, h, theme) => {
    const page = await browser.newPage();
    await page.setViewport({ width: w, height: h, deviceScaleFactor: 1, isMobile: true, hasTouch: true });
    await page.setUserAgent(UA);
    await page.emulateMediaFeatures([{ name: 'prefers-color-scheme', value: theme }]);
    await page.goto(base + route, { waitUntil: 'networkidle2', timeout: 45000 }).catch(() => {});
    await new Promise((r) => setTimeout(r, 1500));
    return page;
  };
  for (const route of SHOT_ROUTES) for (const theme of ['light', 'dark']) for (const [w, h] of [[844, 390], [390, 844], [1280, 800]]) {
    if (theme === 'dark' && w !== 844) continue;
    const page = await open(route, w, h, theme);
    await page.screenshot({ path: path.join(outDir, route.slice(1) + '__' + w + 'x' + h + '__' + theme + '.png') });
    await page.close();
  }
  const probe = {};
  for (const route of PROBE_ROUTES) {
    const page = await open(route, 844, 390, 'light');
    probe[route] = await page.evaluate(() => ['.dateline', '.disclaimer'].map((sel) => {
      const el = document.querySelector(sel);
      if (!el) return { sel, present: false };
      const cs = getComputedStyle(el); const r = el.getBoundingClientRect();
      return { sel, present: true, visible: cs.display !== 'none' && cs.visibility !== 'hidden' && r.height > 0,
        clipped: el.scrollHeight > el.clientHeight + 1 && /(hidden|clip)/.test(cs.overflowY),
        fontPx: parseFloat(cs.fontSize), lineHeight: cs.lineHeight, marginTop: cs.marginTop, padding: cs.padding,
        heightPx: Math.round(r.height), chars: el.textContent.trim().length };
    }));
    await page.close();
  }
  fs.writeFileSync(path.join(outDir, 'probe.json'), JSON.stringify(probe, null, 2));
  console.log(JSON.stringify(probe['/awareness']));
  await browser.close();
})().catch((e) => { console.error('shots failed', e.message); process.exit(1); });
