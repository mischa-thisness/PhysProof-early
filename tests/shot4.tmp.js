const puppeteer = require('puppeteer');
const fs = require('fs');
const SP = process.env.SP;
const html = fs.readFileSync(SP + '/honesty-offline.html', 'utf8');
const hst = JSON.parse(fs.readFileSync('/home/mischa/projects/PhysProof/.honesty-self-test.json', 'utf8'));
(async () => {
  const b = await puppeteer.launch({ headless: 'new', args: ['--no-sandbox','--disable-dev-shm-usage','--hide-scrollbars','--force-device-scale-factor=1'], protocolTimeout: 45000 });
  const p = await b.newPage();
  await p.setOfflineMode(true);
  await p.setViewport({ width: 1460, height: 1150, deviceScaleFactor: 1 });
  await p.setContent(html, { waitUntil: 'domcontentloaded', timeout: 25000 }).catch(() => {});
  const h = await p.evaluate((hh) => {
    window.intelData = { honesty_self_test: hh };
    showStatTip('honesty');
    document.querySelectorAll('.hst-det').forEach(d => { d.open = true; });
    const ov = document.getElementById('honesty-modal');
    const mc = document.querySelector('#honesty-modal .modal-content');
    ov.style.position = 'absolute'; ov.style.height = 'auto'; ov.style.alignItems = 'flex-start';
    mc.style.maxHeight = 'none'; mc.style.overflow = 'visible';
    document.body.style.height = 'auto';
    return mc.getBoundingClientRect().height;
  }, hst);
  console.log('modal height', h);
  const slices = Math.ceil(h / 1100);
  for (let i = 0; i < slices; i++) {
    await p.screenshot({ path: SP + '/slice-' + i + '.png', clip: { x: 20, y: i * 1100, width: 1420, height: Math.min(1100, h - i * 1100 + 40) }, captureBeyondViewport: true });
  }
  console.log('slices', slices);
  await b.close();
})().catch(e => console.log('FATAL', e.message.slice(0,200)));
