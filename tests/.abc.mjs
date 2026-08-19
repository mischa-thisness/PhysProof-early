import puppeteer from 'puppeteer';
import { readFileSync, writeFileSync, existsSync, mkdirSync } from 'node:fs';
const OUT = process.argv[2], REPS = +(process.argv[3] || 5), DIR = OUT + '/apicache';
mkdirSync(DIR, { recursive: true });
const key = (u) => (u.pathname + u.search).replace(/[^a-z0-9]/gi, '_').slice(0, 120);
const b = await puppeteer.launch({ headless: true, args: ['--no-sandbox','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist'], env: { ...process.env, VK_LOADER_DRIVERS_SELECT: '' } });
// ---- capture once (both arms need the union of endpoints) ----
if (!existsSync(DIR + '/_manifest.json')) {
  const seen = {};
  for (const file of ['spa-before.html', 'spa-after.html']) {
    const html = readFileSync(OUT + '/' + file, 'utf8');
    const p = await b.newPage(); await p.setViewport({ width: 1440, height: 900 });
    await p.setRequestInterception(true);
    p.on('request', (r) => { const u = new URL(r.url());
      if (u.pathname === '/' || u.pathname === '/index.html') return r.respond({ status: 200, contentType: 'text/html', body: html });
      if (u.host === 'physproof.thisness.us') return r.continue();
      return r.abort('blockedbyclient'); });
    p.on('response', async (r) => { const u = new URL(r.url()); if (!u.pathname.startsWith('/api/')) return;
      try { const buf = await r.buffer(); writeFileSync(DIR + '/' + key(u), buf); seen[u.pathname + u.search] = { k: key(u), type: (r.headers()['content-type']||'application/json').split(';')[0], bytes: buf.length }; } catch (e) {} });
    await p.goto('https://physproof.thisness.us/', { waitUntil: 'load', timeout: 90000 });
    await new Promise(r => setTimeout(r, 12000));
    // click a node so panel-only endpoints are captured too
    await p.evaluate(() => { try { selectedNode = NODE_MAP['compact_simple']; renderDetail(); } catch (e) {} });
    await new Promise(r => setTimeout(r, 4000));
    await p.close();
  }
  writeFileSync(DIR + '/_manifest.json', JSON.stringify(seen, null, 1));
  console.log('captured ' + Object.keys(seen).length + ' endpoints, ' + Math.round(Object.values(seen).reduce((a,v)=>a+v.bytes,0)/1024) + ' KB');
}
const man = JSON.parse(readFileSync(DIR + '/_manifest.json', 'utf8'));
async function run(file) {
  const html = readFileSync(OUT + '/' + file, 'utf8');
  const misses = [];
  const p = await b.newPage();
  await p.setViewport({ width: 1440, height: 900, deviceScaleFactor: 1 });
  await p.setCacheEnabled(false);
  const errs = []; p.on('pageerror', e => errs.push(String(e.message)));
  await p.setRequestInterception(true);
  p.on('request', (r) => { const u = new URL(r.url());
    if (u.pathname === '/' || u.pathname === '/index.html') return r.respond({ status: 200, contentType: 'text/html', body: html });
    const hit = man[u.pathname + u.search];
    if (hit) return r.respond({ status: 200, contentType: hit.type, body: readFileSync(DIR + '/' + hit.k) });
    if (u.pathname.startsWith('/api/')) { misses.push(u.pathname + u.search); return r.respond({ status: 200, contentType: 'application/json', body: '{}' }); }
    return r.abort('blockedbyclient'); });
  const t0 = Date.now();
  await p.goto('https://physproof.thisness.us/', { waitUntil: 'domcontentloaded', timeout: 60000 });
  const g = await p.waitForFunction(() => document.querySelectorAll('#graph-svg rect').length > 1000, { timeout: 45000, polling: 20 }).then(() => Date.now(), () => null);
  const ttGraph = g ? g - t0 : null;
  await new Promise(r => setTimeout(r, 3000));
  const m = await p.evaluate(() => { const n = performance.getEntriesByType('navigation')[0] || {};
    const paints = Object.fromEntries(performance.getEntriesByType('paint').map(e => [e.name, Math.round(e.startTime)]));
    const st = performance.getEntriesByType('resource').filter(r => /\/api\/state/.test(r.name))[0];
    return { fcp: paints['first-contentful-paint'] ?? null, dcl: Math.round(n.domContentLoadedEventEnd),
      stateStart: st ? Math.round(st.startTime) : null, rects: document.querySelectorAll('#graph-svg rect').length }; });
  await p.close();
  const critMiss = misses.filter(u => /\/api\/state/.test(u)).length;
  return { ...m, ttGraph, errs: errs.length, misses: misses.length, valid: m.rects > 1000 && errs.length === 0 && critMiss === 0 && ttGraph != null };
}
const R = { before: [], after: [] };
for (let i = 0; i < REPS; i++) { R.before.push(await run('spa-before.html')); R.after.push(await run('spa-after.html')); }
const med = (a) => { const s = a.filter(v => typeof v === 'number').sort((x,y)=>x-y); return s.length ? s[Math.floor(s.length/2)] : null; };
const B = R.before.filter(r => r.valid), A = R.after.filter(r => r.valid);
console.log('offline replay of captured API bytes · no production load · ' + REPS + ' reps interleaved · valid ' + B.length + '/' + A.length);
console.log('metric          before      after      delta');
for (const k of ['fcp','dcl','stateStart','ttGraph']) {
  const bV = med(B.map(r=>r[k])), aV = med(A.map(r=>r[k]));
  console.log('  ' + String(k).padEnd(12) + String(bV+'ms').padStart(9) + String(aV+'ms').padStart(11) + String((aV-bV>=0?'+':'')+(aV-bV)+'ms').padStart(10));
}
console.log('  rects ' + med(B.map(r=>r.rects)) + '/' + med(A.map(r=>r.rects)) + ' · cache misses ' + B.reduce((a,r)=>a+r.misses,0) + '/' + A.reduce((a,r)=>a+r.misses,0) + ' · errors ' + B.reduce((a,r)=>a+r.errs,0) + '/' + A.reduce((a,r)=>a+r.errs,0));
await b.close();
