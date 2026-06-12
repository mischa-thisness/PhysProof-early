#!/usr/bin/env node
// Verify whether blank bands in full-page screenshots are real on-page
// blanks or capture artifacts: scroll there and take a viewport screenshot.
const puppeteer = require('puppeteer');

(async () => {
  const browser = await puppeteer.launch({ headless: 'new', args: ['--no-sandbox'], protocolTimeout: 120000 });
  const page = await browser.newPage();
  await page.setViewport({ width: 320, height: 800, deviceScaleFactor: 2, isMobile: true, hasTouch: true });
  try {
    await page.goto('https://physproof.thisness.us/bootstrap', { waitUntil: 'networkidle2', timeout: 60000 });
  } catch {}
  console.log('loaded, waiting 90s for MathJax/main thread to settle...');
  const t0 = Date.now();
  await new Promise(r => setTimeout(r, 90000));
  // measure how long a trivial evaluate takes (main-thread availability)
  const tEval = Date.now();
  await page.evaluate(() => 1);
  console.log('settle done; trivial evaluate took', Date.now() - tEval, 'ms at t+', Math.round((Date.now() - t0) / 1000), 's');
  // blank run in full-page png started at device-y 119632 (dsf 2) => CSS y ~59816
  // middle of the 24k device-px run => CSS y ~ (119632+12000)/2 = 65816
  for (const y of [59900, 65800, 70000]) {
    await page.evaluate(yy => window.scrollTo(0, yy), y);
    await new Promise(r => setTimeout(r, 800));
    const info = await page.evaluate(() => {
      const els = document.elementsFromPoint(160, 400);
      return {
        scrollY: Math.round(window.scrollY),
        at: els.slice(0, 4).map(e => e.tagName + (e.className && typeof e.className === 'string' ? '.' + e.className.split(/\s+/)[0] : '')),
        text: (els[0] && els[0].textContent || '').trim().slice(0, 80),
      };
    });
    console.log(JSON.stringify(info));
    await page.screenshot({ path: `blank-verify-${y}.tmp.png` });
  }
  await browser.close();
})();
