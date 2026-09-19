// Trivial-page control: can headless Chrome launch and render at all here?
const puppeteer = require('puppeteer');
(async () => {
  const t0 = Date.now();
  const browser = await puppeteer.launch({
    headless: true,
    args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage', '--disable-gpu', '--use-gl=swiftshader'],
  });
  console.log('launched in', Date.now() - t0, 'ms; version', await browser.version());
  const page = await browser.newPage();
  await page.setViewport({ width: 844, height: 390 });
  await page.setContent('<html><body><h1 id="x" style="font-size:40px;margin:0">control</h1></body></html>');
  const r = await page.evaluate(() => { const b = document.getElementById('x').getBoundingClientRect(); return { h: b.height, iw: innerWidth, ih: innerHeight }; });
  console.log('rendered', JSON.stringify(r), 'total', Date.now() - t0, 'ms');
  await browser.close();
})().catch((e) => { console.error('CONTROL FAILED', e.message); process.exit(1); });
