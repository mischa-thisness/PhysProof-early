const pup = require('puppeteer');
(async () => {
  const b = await pup.launch({ headless: 'new', args: ['--no-sandbox','--use-gl=swiftshader'] });
  const p = await b.newPage();
  const errs = [];
  p.on('pageerror', e => errs.push(e.message));
  p.on('console', m => { if (m.type() === 'error') console.log('[console err]', m.text()); });
  await p.goto('http://localhost:8789/', { waitUntil: 'networkidle2', timeout: 25000 });
  await new Promise(r => setTimeout(r, 3500));
  if (errs.length) { console.log('PAGE ERRORS:', errs.slice(0,3)); process.exit(2); }
  const pillCount = await p.evaluate(() => [...document.querySelectorAll('.pp-stat-clickable')].filter(e=>e.textContent.includes('validated')).length);
  console.log('validated pills found:', pillCount);
  const clicked = await p.evaluate(() => {
    const v = [...document.querySelectorAll('.pp-stat-clickable')].find(e=>e.textContent.includes('validated'));
    if (!v) return 'NF';
    v.click();
    return 'ok';
  });
  console.log('click:', clicked);
  await new Promise(r => setTimeout(r, 700));
  const info = await p.evaluate(() => {
    const m = document.getElementById('validated-modal');
    if (!m) return null;
    const snip = (m.innerText || '').slice(0, 900);
    return { class: m.className, display: getComputedStyle(m).display, hasFail: (m.innerText||'').includes('not-passing'), hasPass: (m.innerText||'').includes('passing'), textSnippet: snip };
  });
  console.log(JSON.stringify(info, null, 2));
  await p.screenshot({ path: '/tmp/validated-modal.png' });
  await b.close();
})().catch(e => { console.error('FAIL', e); process.exit(1); });
