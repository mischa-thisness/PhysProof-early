const puppeteer = require('puppeteer');
(async () => {
  const browser = await puppeteer.launch({ headless: 'new', args: ['--no-sandbox'], protocolTimeout: 240000 });
  const page = await browser.newPage();
  await page.setViewport({ width: 320, height: 800, deviceScaleFactor: 1, isMobile: false });
  try { await page.goto('https://physproof.thisness.us/gup', { waitUntil: 'domcontentloaded', timeout: 45000 }); } catch {}
  await new Promise(r => setTimeout(r, 15000)); // let MathJax settle
  const res = await page.evaluate(() => {
    const out = [];
    const cands = document.querySelectorAll('mjx-container, pre, table, svg, figure, img');
    let i = 0;
    for (const el of cands) {
      if (++i > 3000) break;
      const r = el.getBoundingClientRect();
      if (r.right <= 324 && r.width <= 324) continue;
      out.push({
        tag: el.tagName.toLowerCase(),
        w: Math.round(r.width), right: Math.round(r.right),
        style: (el.getAttribute('style') || '').slice(0, 60),
        text: (el.textContent || '').trim().replace(/\s+/g, ' ').slice(0, 60),
      });
    }
    out.sort((a, b) => b.right - a.right);
    return { docW: document.documentElement.scrollWidth, n: cands.length, out: out.slice(0, 12) };
  });
  console.log(JSON.stringify(res, null, 1));
  await browser.close();
})();
