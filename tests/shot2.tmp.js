const puppeteer = require('puppeteer');
const fs = require('fs');
const SP = process.env.SP;
const html = fs.readFileSync(SP + '/honesty-offline.html', 'utf8');
const hst = JSON.parse(fs.readFileSync('/home/mischa/projects/PhysProof/.honesty-self-test.json', 'utf8'));
const t0 = Date.now();
const log = (...a) => console.log(((Date.now()-t0)/1000).toFixed(1) + 's', ...a);
(async () => {
  const b = await puppeteer.launch({ headless: 'new', args: ['--no-sandbox','--disable-dev-shm-usage','--use-gl=swiftshader','--disable-gpu','--hide-scrollbars'], protocolTimeout: 45000 });
  const p = await b.newPage();
  const errs = [];
  p.on('pageerror', e => { const m = e.message.slice(0,120); if (!/replaceState/.test(m)) errs.push('PAGEERROR ' + m); });
  p.on('console', m => { if (m.type() === 'error') errs.push('CONSOLE ' + m.text().slice(0,120)); });
  await p.setOfflineMode(true);
  await p.setViewport({ width: 1500, height: 1000, deviceScaleFactor: 1 });
  await p.setContent(html, { waitUntil: 'domcontentloaded', timeout: 25000 }).catch(e => log('setContent', e.message.slice(0,60)));
  const stats = await p.evaluate((h) => {
    window.intelData = { honesty_self_test: h };
    showStatTip('honesty');
    document.querySelectorAll('.hst-det').forEach(d => { d.open = true; });
    const mc = document.querySelector('#honesty-modal .modal-content');
    const r = mc ? mc.getBoundingClientRect() : null;
    return {
      cells: document.querySelectorAll('.hst-cm-cell').length,
      cmNums: Array.from(document.querySelectorAll('.hst-cm-n')).map(e => e.textContent),
      steps: document.querySelectorAll('.hst-step').length,
      layers: document.querySelectorAll('.hst-layer').length,
      ledgers: document.querySelectorAll('.hst-led').length,
      ledNames: Array.from(document.querySelectorAll('.hst-led-name')).map(e => e.textContent),
      limits: document.querySelectorAll('.hst-limits li').length,
      drill: document.querySelectorAll('#honesty-modal-body .mreport-drill-row').length,
      glance: document.querySelectorAll('#honesty-modal-body .mreport-glance-card').length,
      fixChips: document.querySelectorAll('.hst-fix span').length,
      headerVal: (document.querySelector('#honesty-modal-body .mreport-value')||{}).textContent,
      modalBox: r ? { w: Math.round(r.width), h: Math.round(r.height) } : null,
      overflowX: document.documentElement.scrollWidth > document.documentElement.clientWidth
    };
  }, hst);
  log(JSON.stringify(stats, null, 1));
  log('capturing desktop');
  await p.screenshot({ path: SP + '/honesty-desktop.png', fullPage: false });
  await p.evaluate(() => { const m = document.querySelector('#honesty-modal .modal-content'); if (m) m.scrollTop = 900; });
  await p.screenshot({ path: SP + '/honesty-desktop-2.png' });
  await p.evaluate(() => { const m = document.querySelector('#honesty-modal .modal-content'); if (m) m.scrollTop = 2100; });
  await p.screenshot({ path: SP + '/honesty-desktop-3.png' });
  await p.evaluate(() => { const m = document.querySelector('#honesty-modal .modal-content'); if (m) m.scrollTop = 3400; });
  await p.screenshot({ path: SP + '/honesty-desktop-4.png' });
  log('capturing mobile');
  await p.setViewport({ width: 390, height: 844, deviceScaleFactor: 1 });
  await new Promise(r => setTimeout(r, 400));
  const mob = await p.evaluate(() => ({ overflowX: document.documentElement.scrollWidth > document.documentElement.clientWidth + 1, sw: document.documentElement.scrollWidth }));
  log('mobile', JSON.stringify(mob));
  await p.evaluate(() => { const m = document.querySelector('#honesty-modal .modal-content'); if (m) m.scrollTop = 700; });
  await p.screenshot({ path: SP + '/honesty-mobile.png' });
  log('ERRORS:', errs.slice(0,5).join(' | ') || 'none');
  await b.close();
})().catch(e => log('FATAL', e.message.slice(0,160)));
