// Preview candidate fixes for the Proof Stories popover overlap, injected onto
// the live page (no build/deploy). variant: current | elevate | backdrop
const puppeteer = require('puppeteer');

const VARIANTS = {
  current: { css: '', backdrop: false },
  elevate: {
    css: `.proof-stories-popover{ z-index:150 !important; background:var(--bg2) !important;
            border:1px solid var(--border3) !important; box-shadow:0 14px 44px rgba(0,0,0,.8) !important; }`,
    backdrop: false,
  },
  backdrop: {
    css: `.proof-stories-popover{ z-index:201 !important; background:var(--bg2) !important;
            border:1px solid var(--border3) !important; box-shadow:0 14px 44px rgba(0,0,0,.85) !important; }
          #__ps_scrim{ position:fixed; inset:0; background:rgba(0,0,0,.45); z-index:200; }`,
    backdrop: true,
  },
};

(async () => {
  const variant = process.argv[2] || 'current';
  const vw = parseInt(process.argv[3] || '1100', 10);
  const out = process.argv[4] || ('/tmp/ps-' + variant + '.png');
  const v = VARIANTS[variant];
  const browser = await puppeteer.launch({
    headless: true,
    args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage', '--disable-gpu', '--use-gl=swiftshader'],
  });
  const page = await browser.newPage();
  await page.setViewport({ width: vw, height: 820, deviceScaleFactor: 2 });
  await page.goto('https://physproof.thisness.us/', { waitUntil: 'domcontentloaded', timeout: 120000 });
  await new Promise(r => setTimeout(r, 4000));
  await page.evaluate((v) => {
    if (v.css) { const s = document.createElement('style'); s.textContent = v.css; document.head.appendChild(s); }
    const pill = document.getElementById('proof-stories-pill');
    const pop = document.getElementById('proof-stories-popover');
    if (v.backdrop) {
      const sc = document.createElement('div'); sc.id = '__ps_scrim'; document.body.appendChild(sc);
    }
    if (pill) pill.click();
  }, v);
  await new Promise(r => setTimeout(r, 500));
  await page.screenshot({ path: out, clip: { x: 0, y: 0, width: Math.min(vw, 1000), height: 480 } });
  console.log('variant', variant, '@', vw, '->', out);
  await browser.close();
})();
