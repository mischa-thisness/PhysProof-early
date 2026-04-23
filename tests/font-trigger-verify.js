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
  console.log('Loading homepage, triggering KaTeX via ensureKatexAutoRender ...');
  await page.goto('https://physproof.thisness.us/', { waitUntil: "load", timeout: 60000 });
  await new Promise(r => setTimeout(r, 3000));
  const result = await page.evaluate(async () => {
    return new Promise((resolve) => {
      if (typeof ensureKatexAutoRender !== 'function') {
        resolve({ ok: false, reason: 'ensureKatexAutoRender not defined' });
        return;
      }
      ensureKatexAutoRender(function() {
        const div = document.createElement('div');
        div.style.cssText = 'position:fixed;top:0;left:0;z-index:9999;background:#fff;padding:20px;font-size:30px';
        div.textContent = '$\\int_0^\\infty \\frac{x^2}{e^x-1}\\,dx = \\frac{\\pi^4}{15}$ and $\\mathbb{R} \\oplus \\mathbb{C} \\oplus \\mathfrak{su}(2)$';
        document.body.appendChild(div);
        window.renderMathInElement(div, { delimiters: [{ left: '$', right: '$', display: false }] });
        resolve({ ok: true, rendered: div.innerHTML.length });
      });
      setTimeout(() => resolve({ ok: false, reason: 'timeout' }), 10000);
    });
  });
  console.log('Render:', result);
  await new Promise(r => setTimeout(r, 5000));
  console.log('\n=== jsDelivr font requests (', fontLoads.length, ') ===');
  fontLoads.slice(0, 10).forEach(f => console.log(`  ${f.status} ${f.url}`));
  console.log('\n=== Font CSP violations (', fontCsp.length, ') ===');
  fontCsp.slice(0, 2).forEach(v => console.log(' ', v.slice(0, 140)));
  const ok = fontCsp.length === 0 && fontLoads.length > 0 && fontLoads.every(f => f.status >= 200 && f.status < 400);
  console.log('\nVERDICT:', ok ? 'PASS — KaTeX fonts load under CSP' : (fontCsp.length ? 'FAIL — CSP still blocking' : 'INCONCLUSIVE'));
  await browser.close();
  process.exit(ok ? 0 : 1);
})();
