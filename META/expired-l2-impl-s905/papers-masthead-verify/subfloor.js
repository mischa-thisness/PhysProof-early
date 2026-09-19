// Text inside the title matter rendered below 11px. usage: node subfloor.js <port> [WxH]
const puppeteer = require('puppeteer');
const [, , port, vp] = process.argv;
const [W, H] = (vp || '844x390').split('x').map(Number);
const ROUTES = ['/awareness', '/in-verse', '/validation-as-proof', '/chiang-reply', '/cyclic-universe',
  '/compression-intelligence', '/aware-sun', '/proof-indigestion', '/language-of-thought', '/common-model',
  '/objectivity-geometry', '/einselection-coarse-grained', '/extractable-fraction', '/p-vs-np',
  '/yang-mills', '/bootstrap', '/gup', '/riemann', '/signed-riesz'];
(async () => {
  const browser = await puppeteer.launch({ headless: true, args: ['--no-sandbox', '--disable-gpu'] });
  const out = {};
  for (const r of ROUTES) {
    const page = await browser.newPage();
    await page.setViewport({ width: W, height: H, isMobile: true, hasTouch: true });
    await page.goto('http://127.0.0.1:' + port + r, { waitUntil: 'networkidle2', timeout: 45000 }).catch(() => {});
    await new Promise((res) => setTimeout(res, 1200));
    out[r] = await page.evaluate(() => {
      const roots = Array.from(document.querySelectorAll('.masthead, .titleblock, .eyebrow, h1.title, h1.subtitle, .byline, .affil, .dateline, .disclaimer'));
      const seen = new Set(); const hits = [];
      for (const root of roots) for (const el of [root, ...root.querySelectorAll('*')]) {
        if (seen.has(el)) continue; seen.add(el);
        if (el.tagName === 'SUB' || el.tagName === 'SUP') continue;
        const direct = Array.from(el.childNodes).some((n) => n.nodeType === 3 && n.textContent.trim().length > 1);
        if (!direct) continue;
        const fs = parseFloat(getComputedStyle(el).fontSize);
        if (fs < 11) hits.push(el.tagName.toLowerCase() + ' in ' + (root.className || root.tagName) + ' @' + Math.round(fs * 10) / 10);
      }
      return [...new Set(hits)];
    });
    await page.close();
  }
  console.log(JSON.stringify(out));
  await browser.close();
})();
