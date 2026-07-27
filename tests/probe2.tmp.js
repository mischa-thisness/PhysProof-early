const puppeteer = require('puppeteer');
const fs = require('fs');
const SP = process.env.SP;
const html = fs.readFileSync(SP + '/honesty-offline.html', 'utf8');
const hst = JSON.parse(fs.readFileSync('/home/mischa/projects/PhysProof/.honesty-self-test.json', 'utf8'));
const t0 = Date.now();
const log = (...a) => console.log(((Date.now()-t0)/1000).toFixed(1) + 's', ...a);
async function step(name, p, fn, arg) {
  try { const r = await p.evaluate(fn, arg); log(name, '=>', JSON.stringify(r).slice(0, 400)); return r; }
  catch (e) { log(name, 'FAILED:', e.message.slice(0, 140)); return null; }
}
(async () => {
  const b = await puppeteer.launch({ headless: 'new', args: ['--no-sandbox','--disable-dev-shm-usage'], protocolTimeout: 12000 });
  const p = await b.newPage();
  p.on('pageerror', e => log('PAGEERROR', e.message.slice(0,160)));
  await p.setOfflineMode(true);
  await p.setContent(html, { waitUntil: 'domcontentloaded', timeout: 25000 }).catch(e => log('setContent ERR', e.message.slice(0,80)));
  await step('inject', p, (h) => { window.intelData = { honesty_self_test: h }; return typeof intelData + ':' + !!(intelData && intelData.honesty_self_test); }, hst);
  await step('confusion', p, () => JSON.stringify(hstConfusion(intelData.honesty_self_test.cases)));
  await step('matrix', p, () => hstMatrixHtml(hstConfusion(intelData.honesty_self_test.cases)).length);
  await step('flow', p, () => hstFlowHtml('tests/honesty-fraud-corpus/').length);
  await step('stack', p, () => hstStackHtml(63).length);
  await step('ledger', p, () => hstLedgerHtml(intelData.honesty_self_test.cases).length);
  await step('ensureModal', p, () => { ensureReportModal('honesty-modal'); return !!document.getElementById('honesty-modal-body'); });
  await step('showStatTip', p, () => { showStatTip('honesty'); return document.getElementById('honesty-modal-body').innerHTML.length; });
  await b.close();
  log('done');
})().catch(e => log('FATAL', e.message.slice(0,140)));
