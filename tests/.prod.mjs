import puppeteer from 'puppeteer';
const REPS = +(process.argv[2] || 5), TAG = process.argv[3] || 'run';
const b = await puppeteer.launch({ headless: true, args: ['--no-sandbox','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist'], env: { ...process.env, VK_LOADER_DRIVERS_SELECT: '' } });
const rows = [];
for (let i = 0; i < REPS; i++) {
  const p = await b.newPage();
  await p.setViewport({ width: 1440, height: 900, deviceScaleFactor: 1 });
  await p.setCacheEnabled(false);          // cold load every rep; NO interception at all
  const errs = []; p.on('pageerror', e => errs.push(String(e.message)));
  const t0 = Date.now();
  await p.goto('https://physproof.thisness.us/', { waitUntil: 'domcontentloaded', timeout: 60000 });
  const g = await p.waitForFunction(() => document.querySelectorAll('#graph-svg rect').length > 1000, { timeout: 45000, polling: 20 }).then(() => Date.now(), () => null);
  const ttGraph = g ? g - t0 : null;
  await new Promise(r => setTimeout(r, 2500));
  const m = await p.evaluate(() => { const n = performance.getEntriesByType('navigation')[0] || {};
    const paints = Object.fromEntries(performance.getEntriesByType('paint').map(e => [e.name, Math.round(e.startTime)]));
    const rs = performance.getEntriesByType('resource');
    const st = rs.filter(r => /\/api\/state/.test(r.name))[0];
    const at = (re) => { const e = rs.filter(r => re.test(r.name))[0]; return e ? Math.round(e.startTime) : null; };
    return { fcp: paints['first-contentful-paint'] ?? null, dcl: Math.round(n.domContentLoadedEventEnd),
      stateStart: st ? Math.round(st.startTime) : null, stateEnd: st ? Math.round(st.responseEnd) : null,
      refsStart: at(/\/api\/references/), declStart: at(/\/api\/decl-index/), intelStart: at(/\/api\/intelligence/),
      rects: document.querySelectorAll('#graph-svg rect').length }; });
  rows.push({ ...m, ttGraph, errs: errs.length, valid: m.rects > 1000 && errs.length === 0 && ttGraph != null });
  await p.close();
  await new Promise(r => setTimeout(r, 2500));
}
const V = rows.filter(r => r.valid);
const med = (k) => { const s = V.map(r => r[k]).filter(v => typeof v === 'number').sort((a,b2)=>a-b2); return s.length ? s[Math.floor(s.length/2)] : null; };
console.log('PROD ' + TAG + ' · no interception · ' + V.length + '/' + REPS + ' valid · rects ' + med('rects'));
for (const k of ['fcp','dcl','stateStart','stateEnd','ttGraph','refsStart','declStart','intelStart'])
  console.log('  ' + String(k).padEnd(12) + String(med(k) + 'ms').padStart(9));
console.log('  errors ' + V.reduce((a,r)=>a+r.errs,0));
await b.close();
