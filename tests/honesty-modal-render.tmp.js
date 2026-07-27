const puppeteer = require('puppeteer');
const fs = require('fs');
const SP = process.env.SP;
const hst = JSON.parse(fs.readFileSync('/home/mischa/projects/PhysProof/.honesty-self-test.json', 'utf8'));
const html = fs.readFileSync(SP + '/honesty-offline.html', 'utf8');

(async () => {
  const browser = await puppeteer.launch({ headless: 'new', args: ['--no-sandbox', '--disable-dev-shm-usage'], protocolTimeout: 180000 });
  const page = await browser.newPage();
  const errs = [];
  page.on('pageerror', e => errs.push('PAGEERROR: ' + e.message.slice(0, 200)));
  page.on('console', m => { if (m.type() === 'error') errs.push('CONSOLE: ' + m.text().slice(0, 160)); });
  await page.setOfflineMode(true);
  await page.setViewport({ width: 1440, height: 1200, deviceScaleFactor: 2 });
  await page.setContent(html, { waitUntil: 'domcontentloaded', timeout: 45000 }).catch(e => console.log('setContent:', e.message.slice(0,80)));
  await new Promise(r => setTimeout(r, 1000));

  const res = await page.evaluate((hst) => {
    window.intelData = window.intelData || {};
    window.intelData.honesty_self_test = hst;
    try { showStatTip('honesty'); } catch (e) { return { error: String(e) }; }
    const body = document.getElementById('honesty-modal-body');
    const modal = document.getElementById('honesty-modal');
    return {
      visible: modal ? modal.style.display : 'MISSING',
      len: body ? body.innerHTML.length : 0,
      cells: document.querySelectorAll('.hst-cm-cell').length,
      steps: document.querySelectorAll('.hst-step').length,
      layers: document.querySelectorAll('.hst-layer').length,
      ledgers: document.querySelectorAll('.hst-led').length,
      limits: document.querySelectorAll('.hst-limits li').length,
      drill: document.querySelectorAll('#honesty-modal-body .mreport-drill-row').length,
      glance: document.querySelectorAll('#honesty-modal-body .mreport-glance-card').length,
      cmNums: Array.from(document.querySelectorAll('.hst-cm-n')).map(e => e.textContent),
      headerVal: (document.querySelector('#honesty-modal-body .mreport-value') || {}).textContent,
      fixChips: document.querySelectorAll('.hst-fix span').length,
      ledNames: Array.from(document.querySelectorAll('.hst-led-name')).map(e => e.textContent)
    };
  }, hst);
  console.log(JSON.stringify(res, null, 2));

  await page.evaluate(() => document.querySelectorAll('.hst-det').forEach(d => { d.open = true; }));
  await new Promise(r => setTimeout(r, 300));
  const el = await page.$('#honesty-modal .modal-content');
  if (el) await el.screenshot({ path: SP + '/honesty-desktop.png' });

  await page.setViewport({ width: 390, height: 900, deviceScaleFactor: 2 });
  await new Promise(r => setTimeout(r, 500));
  const el2 = await page.$('#honesty-modal .modal-content');
  if (el2) await el2.screenshot({ path: SP + '/honesty-mobile.png' });

  console.log('ERRORS:', errs.slice(0, 6).join(' | ') || 'none');
  await browser.close();
})().catch(e => { console.error('FATAL', e.message); process.exit(1); });
