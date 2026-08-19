import puppeteer from 'puppeteer';
import { readFileSync } from 'node:fs';
const OUT = process.argv[2], REPS = +(process.argv[3] || 4);
const b = await puppeteer.launch({ headless: true, args: ['--no-sandbox','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist'], env: { ...process.env, VK_LOADER_DRIVERS_SELECT: '' } });
async function run(file) {
  const html = readFileSync(OUT + '/' + file, 'utf8');
  const p = await b.newPage();
  await p.setViewport({ width: 1440, height: 900, deviceScaleFactor: 1 });
  await p.setCacheEnabled(false);
  const errs = []; p.on('pageerror', e => errs.push(String(e.message)));
  await p.setRequestInterception(true);
  p.on('request', (r) => { const u = new URL(r.url());
    if (u.pathname === '/' || u.pathname === '/index.html') return r.respond({ status: 200, contentType: 'text/html', body: html });
    if (u.host === 'physproof.thisness.us') return r.continue();
    return r.abort('blockedbyclient'); });
  const t0 = Date.now();
  await p.goto('https://physproof.thisness.us/', { waitUntil: 'domcontentloaded', timeout: 60000 });
  const g = await p.waitForFunction(() => document.querySelectorAll('#graph-svg rect').length > 1000, { timeout: 45000, polling: 20 }).then(() => Date.now(), () => null);
  const ttGraph = g ? g - t0 : null;
  await new Promise(r => setTimeout(r, 2500));
  const m = await p.evaluate(() => { const n = performance.getEntriesByType('navigation')[0] || {};
    const paints = Object.fromEntries(performance.getEntriesByType('paint').map(e => [e.name, Math.round(e.startTime)]));
    const rs = performance.getEntriesByType('resource');
    const st = rs.filter(r => /\/api\/state/.test(r.name))[0];
    const kb = Math.round(rs.filter(r => /\/api\//.test(r.name)).reduce((a,r)=>a+(r.transferSize||0),0)/1024);
    const before2s = Math.round(rs.filter(r => /\/api\//.test(r.name) && r.startTime < 2000).reduce((a,r)=>a+(r.transferSize||0),0)/1024);
    return { fcp: paints['first-contentful-paint'] ?? null, dcl: Math.round(n.domContentLoadedEventEnd),
      stateStart: st ? Math.round(st.startTime) : null, rects: document.querySelectorAll('#graph-svg rect').length, apiKB: kb, apiKBfirst2s: before2s }; });
  await p.close();
  return { ...m, ttGraph, errs: errs.length, valid: m.rects > 1000 && errs.length === 0 && ttGraph != null };
}
const R = { before: [], after: [] };
for (let i = 0; i < REPS; i++) {
  R.before.push(await run('spa-before.html'));
  await new Promise(r => setTimeout(r, 3000));
  R.after.push(await run('spa-after.html'));
  await new Promise(r => setTimeout(r, 3000));
}
const med = (a) => { const s = a.filter(v => typeof v === 'number').sort((x,y)=>x-y); return s.length ? s[Math.floor(s.length/2)] : null; };
const B = R.before.filter(r=>r.valid), A = R.after.filter(r=>r.valid);
console.log('live production API · working-tree HTML both arms · interleaved, 3s spacing · valid ' + B.length + '/' + REPS + ' vs ' + A.length + '/' + REPS);
console.log('metric            before      after      delta');
for (const k of ['fcp','dcl','stateStart','ttGraph','apiKBfirst2s','apiKB']) {
  const bV = med(B.map(r=>r[k])), aV = med(A.map(r=>r[k])); const u = k.startsWith('apiKB') ? ' KB' : 'ms';
  console.log('  ' + String(k).padEnd(14) + String(bV+u).padStart(9) + String(aV+u).padStart(11) + String((aV-bV>=0?'+':'')+(aV-bV)+u).padStart(10));
}
console.log('  rects ' + med(B.map(r=>r.rects)) + '/' + med(A.map(r=>r.rects)) + ' · errors ' + B.reduce((a,r)=>a+r.errs,0) + '/' + A.reduce((a,r)=>a+r.errs,0));
await b.close();
