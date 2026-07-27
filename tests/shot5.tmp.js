const puppeteer = require('puppeteer');
const fs = require('fs');
const SP = process.env.SP;
const html = fs.readFileSync(SP + '/honesty-offline.html', 'utf8');
const hst = JSON.parse(fs.readFileSync('/home/mischa/projects/PhysProof/.honesty-self-test.json', 'utf8'));
const COMBOS = [
  { tag: 'a', args: ['--no-sandbox','--disable-dev-shm-usage','--hide-scrollbars','--disable-gpu','--disable-gpu-compositing','--use-gl=swiftshader'] },
  { tag: 'b', args: ['--no-sandbox','--disable-dev-shm-usage','--hide-scrollbars','--use-angle=swiftshader','--disable-lcd-text'] }
];
(async () => {
  for (const c of COMBOS) {
    const t = Date.now();
    try {
      const b = await puppeteer.launch({ headless: 'new', args: c.args, protocolTimeout: 30000 });
      const p = await b.newPage();
      await p.setOfflineMode(true);
      await p.setViewport({ width: 1400, height: 1000, deviceScaleFactor: 1 });
      await p.setContent(html, { waitUntil: 'domcontentloaded', timeout: 25000 }).catch(() => {});
      await p.evaluate((hh) => {
        window.intelData = { honesty_self_test: hh };
        showStatTip('honesty');
        document.querySelectorAll('.hst-det').forEach(d => { d.open = true; });
      }, hst);
      await new Promise(r => setTimeout(r, 500));
      for (let i = 0; i < 5; i++) {
        await p.evaluate((n) => { const m = document.querySelector('#honesty-modal .modal-content'); if (m) m.scrollTop = n * 900; }, i);
        await new Promise(r => setTimeout(r, 250));
        await p.screenshot({ path: SP + '/x' + c.tag + '-' + i + '.png' });
      }
      await b.close();
      console.log(c.tag, 'ok', ((Date.now()-t)/1000).toFixed(1) + 's');
    } catch (e) { console.log(c.tag, 'FAIL', e.message.slice(0,90)); }
  }
})();
