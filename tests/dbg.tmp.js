const puppeteer = require('puppeteer');
(async () => {
  const b = await puppeteer.launch({ headless: 'new', args: ['--no-sandbox','--disable-dev-shm-usage'] });
  const p = await b.newPage();
  p.on('pageerror', e => console.log('PAGEERROR:', e.message.slice(0,300)));
  p.on('requestfailed', r => console.log('REQFAIL:', r.url().slice(0,80)));
  p.on('response', r => console.log('RESP:', r.status(), r.url().slice(0,80)));
  await p.setRequestInterception(true);
  p.on('request', r => (r.url().startsWith('http://127.0.0.1:8731') ? r.continue() : r.abort()));
  p.goto('http://127.0.0.1:8731/honesty.html', { waitUntil: 'domcontentloaded', timeout: 30000 }).catch(e => console.log('NAV:', e.message.slice(0,80)));
  await new Promise(r => setTimeout(r, 12000));
  console.log('readyState', await p.evaluate(() => document.readyState).catch(e => 'EVAL-FAIL ' + e.message.slice(0,120)));
  console.log('scripts', await p.evaluate(() => document.querySelectorAll('script').length).catch(() => -1));
  console.log('bodylen', await p.evaluate(() => document.body ? document.body.innerHTML.length : -1).catch(() => -1));
  console.log('hasFn', await p.evaluate(() => typeof window.showStatTip).catch(() => 'x'));
  await b.close();
})();
