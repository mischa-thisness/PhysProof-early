const puppeteer = require('puppeteer');
(async () => {
  const browser = await puppeteer.launch({ headless: true, args: ['--no-sandbox','--disable-setuid-sandbox','--disable-dev-shm-usage','--disable-gpu','--use-gl=swiftshader'] });
  const page = await browser.newPage();
  await page.setViewport({ width: 1280, height: 800, deviceScaleFactor: 2 });
  await page.evaluateOnNewDocument(() => { try { localStorage.clear(); sessionStorage.clear(); } catch (_) {} });
  const logs = [];
  page.on('console', m => logs.push(m.type() + ': ' + m.text().slice(0, 160)));
  page.on('response', async r => {
    if (r.url().includes('/api/state')) {
      logs.push('RESP ' + r.status() + ' ' + r.url().slice(0, 110) + ' len=' + ((await r.buffer().catch(()=>({length:-1}))).length));
    }
  });
  await page.goto('https://physproof.thisness.us/sorrys', { waitUntil: 'networkidle2', timeout: 45000 }).catch(()=>{});
  await new Promise(r => setTimeout(r, 8000));
  const st = await page.evaluate(() => {
    var out = {};
    try {
      out.hasAppData = typeof appData !== 'undefined' && !!appData;
      out.stateKeys = out.hasAppData && appData.state ? Object.keys(appData.state).slice(0,8) : null;
      var sb = out.hasAppData && appData.state && appData.state.sorry_db;
      out.sorrys = sb && sb.sorrys ? sb.sorrys.length : null;
      out.stats = sb && sb.stats ? sb.stats.done : null;
      out.lastSync = out.hasAppData ? appData.lastSync : null;
      out.cards = document.querySelectorAll('.sorry-card').length;
      out.bodyHas0 = /0 total open/.test(document.body.innerText);
    } catch (e) { out.err = String(e); }
    return out;
  });
  console.log(JSON.stringify(st));
  console.log(logs.slice(0, 25).join('\n'));
  await browser.close();
})();
