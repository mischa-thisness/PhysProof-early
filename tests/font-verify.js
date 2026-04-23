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
  // Papers are served from /paper?name=... (per routes.js)
  const url = 'https://physproof.thisness.us/paper?name=PhysProof_Algebra_LieGroup_SU2Irreps.html';
  console.log('Loading', url);
  await page.goto(url, { waitUntil: 'networkidle0', timeout: 30000 });
  await new Promise(r => setTimeout(r, 3000));
  console.log('\n=== KaTeX font loads ===');
  fontLoads.slice(0, 10).forEach(f => console.log(`  ${f.status} ${f.url}`));
  if (fontLoads.length === 0) console.log('  (no KaTeX font requests — paper may not use math, or KaTeX fell back to metric-only)');
  console.log('\n=== CSP font violations ===');
  if (fontCsp.length === 0) console.log('  (none)');
  fontCsp.slice(0, 3).forEach(v => console.log(' ', v.slice(0, 160)));
  const ok = fontCsp.length === 0 && fontLoads.some(f => f.status >= 200 && f.status < 300);
  console.log('\nVERDICT:', ok ? 'PASS — KaTeX fonts load, no CSP violations' : 'FAIL');
  await browser.close();
  process.exit(ok ? 0 : 1);
})();
