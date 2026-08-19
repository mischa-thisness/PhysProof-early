import puppeteer from 'puppeteer';
import { readFileSync } from 'node:fs';
const OUT = process.argv[2], REPS = +(process.argv[3] || 5);
const b = await puppeteer.launch({ headless: true, args: ['--no-sandbox','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist'], env: { ...process.env, VK_LOADER_DRIVERS_SELECT: '' } });
async function run(file, slowConn) {
  const html = readFileSync(OUT + '/' + file, 'utf8');
  const p = await b.newPage();
  await p.setViewport({ width: 1440, height: 900, deviceScaleFactor: 1 });
  await p.setCacheEnabled(false);
  const errs = []; p.on('pageerror', e => errs.push(String(e.message)));
  if (slowConn) await p.evaluateOnNewDocument(() => { try { Object.defineProperty(navigator, 'connection', { get: () => ({ effectiveType: '3g', downlink: 1.2, saveData: false }) }); } catch (e) {} });
  await p.setRequestInterception(true);
  p.on('request', (r) => { const u = new URL(r.url());
    if (u.pathname === '/' || u.pathname === '/index.html') return r.respond({ status: 200, contentType: 'text/html', body: html });
    if (u.host === 'physproof.thisness.us') return r.continue();     // live API, real bytes
    return r.abort('blockedbyclient'); });
  const t0 = Date.now();
  await p.goto('https://physproof.thisness.us/', { waitUntil: 'domcontentloaded', timeout: 120000 });
  const g = await p.waitForFunction(() => document.querySelectorAll('#graph-svg rect').length > 1000, { timeout: 90000, polling: 25 }).then(() => Date.now(), () => null);
  const ttGraph = g ? g - t0 : null;
  await new Promise(r => setTimeout(r, 4000));
  const m = await p.evaluate(() => { const n = performance.getEntriesByType('navigation')[0] || {};
    const paints = Object.fromEntries(performance.getEntriesByType('paint').map(e => [e.name, Math.round(e.startTime)]));
    const st = performance.getEntriesByType('resource').filter(r => /\/api\/state/.test(r.name))[0];
    return { fcp: paints['first-contentful-paint'] ?? null, dcl: Math.round(n.domContentLoadedEventEnd),
      stateStart: st ? Math.round(st.startTime) : null, rects: document.querySelectorAll('#graph-svg rect').length,
      preload: typeof window.__ppStatePreload }; });
  await p.close();
  return { ...m, ttGraph, errs: errs.length, valid: m.rects > 1000 && errs.length === 0 };
}
const med = (a) => { const s = a.filter(v => typeof v === 'number').sort((x,y)=>x-y); return s.length ? s[Math.floor(s.length/2)] : null; };
for (const [label, slowConn] of [['normal connection', false], ['navigator.connection = 3g/1.2 (preload must self-disable)', true]]) {
  const R = { before: [], after: [] };
  for (let i = 0; i < REPS; i++) { R.before.push(await run('spa-before.html', slowConn)); R.after.push(await run('spa-after.html', slowConn)); }
  const bad = [...R.before, ...R.after].filter(r => !r.valid).length;
  console.log('--- ' + label + '  (reps ' + REPS + ', invalid discarded: ' + bad + ')');
  const B = R.before.filter(r => r.valid), A = R.after.filter(r => r.valid);
  for (const k of ['fcp','dcl','stateStart','ttGraph']) {
    const bV = med(B.map(r=>r[k])), aV = med(A.map(r=>r[k]));
    console.log('  ' + String(k).padEnd(12) + String(bV+'ms').padStart(9) + String(aV+'ms').padStart(11) + String((aV-bV>=0?'+':'')+(aV-bV)+'ms').padStart(10));
  }
  console.log('  rects ' + med(B.map(r=>r.rects)) + '/' + med(A.map(r=>r.rects)) + ' · valid ' + B.length + '/' + A.length + ' · errors ' + B.reduce((a,r)=>a+r.errs,0) + '/' + A.reduce((a,r)=>a+r.errs,0));
}
await b.close();
