const puppeteer = require('puppeteer');
const fs = require('fs');
const SP = process.env.SP;
const html = fs.readFileSync(SP + '/honesty-offline.html', 'utf8');
const hst = JSON.parse(fs.readFileSync('/home/mischa/projects/PhysProof/.honesty-self-test.json', 'utf8'));
(async () => {
  const b = await puppeteer.launch({ headless: 'new', args: ['--no-sandbox','--disable-dev-shm-usage','--use-gl=swiftshader','--disable-gpu','--hide-scrollbars'], protocolTimeout: 45000 });
  const p = await b.newPage();
  await p.setOfflineMode(true);
  await p.setViewport({ width: 1500, height: 1000, deviceScaleFactor: 1 });
  await p.setContent(html, { waitUntil: 'domcontentloaded', timeout: 25000 }).catch(() => {});
  const r = await p.evaluate((h) => {
    window.intelData = { honesty_self_test: h };
    showStatTip('honesty');
    document.querySelectorAll('.hst-det').forEach(d => { d.open = true; });
    const ov = document.getElementById('honesty-modal');
    const mc = document.querySelector('#honesty-modal .modal-content');
    const cs = ov ? getComputedStyle(ov) : {};
    const mcs = mc ? getComputedStyle(mc) : {};
    return {
      nOverlays: document.querySelectorAll('.modal-overlay').length,
      nHonesty: document.querySelectorAll('#honesty-modal').length,
      nContent: document.querySelectorAll('#honesty-modal .modal-content').length,
      ovPos: cs.position, ovDisplay: cs.display, ovInset: cs.top + ',' + cs.left,
      mcMaxH: mcs.maxHeight, mcOverflow: mcs.overflowY,
      mcScrollH: mc ? mc.scrollHeight : 0, mcClientH: mc ? mc.clientHeight : 0,
      bodyScrollH: document.body.scrollHeight
    };
  }, hst);
  console.log(JSON.stringify(r, null, 1));
  await b.close();
})().catch(e => console.log('FATAL', e.message.slice(0,160)));
