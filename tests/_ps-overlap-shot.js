// Throwaway: screenshot the Proof Stories popover to inspect the overlap bug.
const puppeteer = require('puppeteer');

(async () => {
  const url = process.argv[2] || 'https://physproof.thisness.us/';
  const out = process.argv[3] || '/tmp/ps-overlap.png';
  const vw = parseInt(process.argv[4] || '1100', 10);
  const browser = await puppeteer.launch({
    headless: true,
    args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage', '--disable-gpu', '--use-gl=swiftshader'],
  });
  const page = await browser.newPage();
  await page.setViewport({ width: vw, height: 800, deviceScaleFactor: 2 });
  await page.goto(url, { waitUntil: 'domcontentloaded', timeout: 120000 });
  await new Promise(r => setTimeout(r, 4000));
  // open the popover
  const clicked = await page.evaluate(() => {
    const pill = document.getElementById('proof-stories-pill');
    if (!pill) return false;
    pill.click();
    return true;
  });
  await new Promise(r => setTimeout(r, 600));
  // report computed stacking info for diagnosis
  const info = await page.evaluate(() => {
    const pop = document.getElementById('proof-stories-popover');
    if (!pop) return { error: 'no popover' };
    const cs = getComputedStyle(pop);
    const r = pop.getBoundingClientRect();
    // what element is painted at the popover's own center?
    const cx = r.left + r.width / 2, cy = r.top + r.height / 2;
    const topEl = document.elementFromPoint(cx, cy);
    return {
      display: cs.display, zIndex: cs.zIndex, position: cs.position,
      background: cs.backgroundColor, opacity: cs.opacity,
      rect: { x: Math.round(r.x), y: Math.round(r.y), w: Math.round(r.width), h: Math.round(r.height) },
      topElementAtCenter: topEl ? (topEl.className || topEl.tagName) + ' :: ' + (topEl.textContent || '').slice(0, 40) : null,
      popoverContains_topEl: pop.contains(topEl),
    };
  });
  console.log(JSON.stringify(info, null, 2));
  await page.screenshot({ path: out, clip: { x: 0, y: 0, width: Math.min(vw, 900), height: 460 } });
  console.log('shot ->', out);
  await browser.close();
})();
