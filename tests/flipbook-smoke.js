const puppeteer = require('puppeteer');
const path = require('path');

(async () => {
  const browser = await puppeteer.launch({
    headless: 'new',
    args: ['--use-gl=swiftshader', '--no-sandbox']
  });
  const page = await browser.newPage();
  await page.setViewport({width: 1440, height: 900, deviceScaleFactor: 1});
  const errors = [];
  const consoleErrs = [];
  page.on('pageerror', e => errors.push(e.message));
  page.on('console', m => { if (m.type() === 'error') consoleErrs.push(m.text()); });

  const filePath = 'file://' + path.resolve(__dirname, '..', 'flipbook/index.html');
  await page.goto(filePath, { waitUntil: 'networkidle0' });

  const rootTitle = await page.$eval('#page-title', el => el.textContent);
  const rootHotspots = await page.$$eval('.hotspot', els => els.length);

  const pageIds = ['universe-as-computer','it-from-bit','mass-gap','bridge','sorry-sky','honest-count','awareness','living-proof','trust-pyramid','effort-protocol','note'];
  const results = [{id: 'codex', title: rootTitle, hotspots: rootHotspots}];
  for (const id of pageIds) {
    await page.evaluate(h => location.hash = '#' + h, id);
    await new Promise(r => setTimeout(r, 100));
    const title = await page.$eval('#page-title', el => el.textContent);
    const hs = await page.$$eval('.hotspot', els => els.length);
    const svgPresent = await page.evaluate(() => !!document.querySelector('.page-frame svg'));
    results.push({id, title, hotspots: hs, hasSvg: svgPresent});
  }

  console.log('--- Per-page results ---');
  for (const r of results) {
    console.log(`  ${(r.id+'').padEnd(22)} svg=${r.hasSvg ? 'Y' : 'N'} hotspots=${String(r.hotspots).padStart(2)}  title="${r.title}"`);
  }
  console.log(`--- Errors: page=${errors.length}  console=${consoleErrs.length} ---`);
  errors.forEach(e => console.log('  PAGE ERR:', e));
  consoleErrs.forEach(e => console.log('  CONSOLE ERR:', e));

  // Screenshots
  await page.evaluate(() => location.hash = '#codex');
  await new Promise(r => setTimeout(r, 250));
  await page.screenshot({path: path.resolve(__dirname, '..', 'flipbook/screenshot-codex.png'), fullPage: true});
  await page.evaluate(() => location.hash = '#sorry-sky');
  await new Promise(r => setTimeout(r, 250));
  await page.screenshot({path: path.resolve(__dirname, '..', 'flipbook/screenshot-sorry-sky.png'), fullPage: true});
  await page.evaluate(() => location.hash = '#note');
  await new Promise(r => setTimeout(r, 250));
  await page.screenshot({path: path.resolve(__dirname, '..', 'flipbook/screenshot-note.png'), fullPage: true});

  await browser.close();
  process.exit(errors.length + consoleErrs.length);
})().catch(e => { console.error('FATAL:', e.message); process.exit(1); });
