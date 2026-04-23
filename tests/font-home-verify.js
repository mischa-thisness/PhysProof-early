const puppeteer = require('puppeteer');
(async () => {
  const browser = await puppeteer.launch({ headless: true, args: ['--no-sandbox','--use-gl=swiftshader'] });
  const page = await browser.newPage();
  const fontCsp = [];
  const fontLoads = [];
  page.on('console', m => { if (/refused to.*font/i.test(m.text())) fontCsp.push(m.text()); });
  page.on('pageerror', e => { if (/refused to.*font/i.test(e.message)) fontCsp.push(e.message); });
  page.on('response', r => {
    const u = r.url();
    if (u.includes('cdn.jsdelivr.net') && /\.(woff2?|ttf)(\?|$)/.test(u)) {
      fontLoads.push({ status: r.status(), url: u.split('/').pop().split('?')[0] });
    }
  });
  console.log('Loading homepage (exercises KaTeX in live feed + journals)...');
  await page.goto('https://physproof.thisness.us/', { waitUntil: 'networkidle0', timeout: 30000 });
  await new Promise(r => setTimeout(r, 6000));
  console.log('\n=== jsDelivr font requests (', fontLoads.length, ') ===');
  fontLoads.slice(0, 8).forEach(f => console.log(`  ${f.status} ${f.url}`));
  if (fontLoads.length > 8) console.log(`  ... + ${fontLoads.length - 8} more`);
  console.log('\n=== Font CSP violations (', fontCsp.length, ') ===');
  fontCsp.slice(0, 2).forEach(v => console.log(' ', v.slice(0, 140)));
  const ok = fontCsp.length === 0;
  console.log('\nVERDICT:', ok ? 'PASS — no CSP font violations on jsDelivr' : 'FAIL');
  await browser.close();
  process.exit(ok ? 0 : 1);
})();
