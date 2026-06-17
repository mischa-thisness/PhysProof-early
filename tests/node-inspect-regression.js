// node-inspect-regression.js — regression test for the graph node INSPECT PANEL
// (renderDetail in dashboard/src/html/shell.js, the dashboard's most complex
// client function — ~1,500 lines, ~40 sections, and ZERO coverage from
// dashboard-smoke.js, which never selects a node).
//
// Why this exists: a numeric `axes.axioms` value hit `(_ax.axioms || []).map`
// and threw, breaking the panel for every rated file — shipped live, invisible
// to the smoke test and to reading the code. The only way to catch that class
// is to RENDER every node against real data and watch for throws + malformed
// HTML. That is what this does.
//
// Approach: launch wrangler dev, intercept /api/* and serve REAL data fetched
// from production (PHYSPROOF_API_BASE, default https://physproof.thisness.us),
// block external CDNs, then call renderDetail() for EVERY node and assert:
//   1. renderDetail never throws            (the axioms-crash class)
//   2. no malformed `>label" title="` tags  (the dead-tooltip class)
//   3. every panel is non-empty + .detail-content
//   4. structural markers present where expected (pillar link, diagnostics)
//
// Network/data unavailable -> SOFT SKIP (exit 0), never a false failure.
//
// Usage:
//   node tests/node-inspect-regression.js                 # start wrangler dev, test, stop
//   node tests/node-inspect-regression.js --skip-server   # assume wrangler already on :8788
//   PHYSPROOF_API_BASE=https://physproof.thisness.us node tests/node-inspect-regression.js

const { spawn } = require('child_process');
const http = require('http');
const path = require('path');

let puppeteer;
try { puppeteer = require('puppeteer'); }
catch (e) { console.error('ERROR: puppeteer not installed (cd tests && npm install).'); process.exit(1); }

const SKIP_SERVER = process.argv.includes('--skip-server');
const PORT = SKIP_SERVER ? 8788 : 8797;
const BASE = 'http://localhost:' + PORT;
const API_BASE = process.env.PHYSPROOF_API_BASE || 'https://physproof.thisness.us';
const ENDPOINTS = ['/api/state', '/api/intelligence', '/api/references', '/api/narratives'];

function sleep(ms) { return new Promise(r => setTimeout(r, ms)); }
function ping(url) { return new Promise(res => { const q = http.get(url, r => { r.resume(); res(true); }); q.on('error', () => res(false)); q.setTimeout(2000, () => { q.destroy(); res(false); }); }); }
async function waitSrv(t = 45000) { const s = Date.now(); while (Date.now() - s < t) { if (await ping(BASE + '/')) return true; await sleep(800); } return false; }

function softSkip(msg) {
  console.log('\n⚠ SKIP (soft, exit 0): ' + msg);
  console.log('  This test needs network access to ' + API_BASE + ' for real node data.');
  process.exit(0);
}

async function fetchApi() {
  const data = {};
  for (const ep of ENDPOINTS) {
    try {
      const r = await fetch(API_BASE + ep, { signal: AbortSignal.timeout(40000) });
      if (!r.ok) return null;
      data[ep] = await r.text();
    } catch (e) { return null; }
  }
  return data;
}

(async () => {
  console.log('Fetching real API data from ' + API_BASE + ' ...');
  const API = await fetchApi();
  if (!API || !API['/api/state'] || API['/api/state'].length < 1000) softSkip('could not fetch live API data');

  let wr = null;
  if (!SKIP_SERVER) {
    console.log('Starting wrangler dev on :' + PORT + ' ...');
    wr = spawn('npx', ['wrangler', 'dev', '--config', './wrangler.toml', '--port', String(PORT)],
      { cwd: path.join(__dirname, '..', 'dashboard'), stdio: ['ignore', 'ignore', 'ignore'] });
  }

  let browser, hardFail = 0, softWarn = 0;
  try {
    if (!(await waitSrv())) softSkip('wrangler dev did not become ready');
    await sleep(1200);
    browser = await puppeteer.launch({ headless: true, args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage', '--disable-gpu'] });
    const page = await browser.newPage();
    const pageErrors = [];
    page.on('pageerror', e => pageErrors.push(String(e)));
    await page.setRequestInterception(true);
    page.on('request', req => {
      const u = req.url();
      if (u.startsWith(BASE)) {
        const p = u.slice(BASE.length).split('?')[0];
        if (API[p]) return req.respond({ status: 200, contentType: 'application/json', body: API[p] });
        if (p.startsWith('/api/')) return req.respond({ status: 200, contentType: 'application/json', body: '{}' });
        return req.continue();
      }
      const rt = req.resourceType();
      if (rt === 'script') return req.respond({ status: 200, contentType: 'application/javascript', body: '' });
      if (rt === 'stylesheet') return req.respond({ status: 200, contentType: 'text/css', body: '' });
      return req.abort('blockedbyclient');
    });
    await page.goto(BASE + '/', { waitUntil: 'domcontentloaded', timeout: 60000 });
    await sleep(5500);

    const res = await page.evaluate(async () => {
      try { if (typeof loadIntelData === 'function') await loadIntelData(true); } catch (e) {}
      try { refData = await (await fetch('/api/references')).json(); } catch (e) {}
      try { narrativeData = await (await fetch('/api/narratives')).json(); } catch (e) {}
      var out = { nodeCount: 0, rendered: 0, threw: [], malformed: [], empty: [], pillarSeen: 0, diagSeen: 0, panelMissing: false };
      if (typeof NODES === 'undefined' || !NODES) return out;
      if (!document.getElementById('detail-panel')) { out.panelMissing = true; return out; }
      out.nodeCount = NODES.length;
      // malformed section-title: title= placed AFTER the closing > (dead tooltip + literal text)
      var malformedRe = /<div class="detail-section-title"[^>]*>[^<]*" title="/;
      NODES.forEach(function(node) {
        var id = node.id;
        try { selectedNode = NODE_MAP[id]; renderDetail(); }
        catch (e) { out.threw.push(id + ': ' + String(e)); return; }
        var html = (document.getElementById('detail-panel') || {}).innerHTML || '';
        out.rendered++;
        if (!html || html.indexOf('detail-content') < 0) out.empty.push(id);
        if (malformedRe.test(html)) out.malformed.push(id);
        if (html.indexOf('Pillar Paper') >= 0 || html.indexOf('Signed Riesz Representation') >= 0) out.pillarSeen++;
        if (html.indexOf('Diagnostics &amp; metrics') >= 0 || html.indexOf('Diagnostics & metrics') >= 0) out.diagSeen++;
      });
      return out;
    });

    console.log('\n--- Node-inspect regression ---');
    console.log('  nodes: ' + res.nodeCount + ' · rendered: ' + res.rendered + ' · pillar-links seen: ' + res.pillarSeen + ' · diagnostics-collapse seen: ' + res.diagSeen);

    function hard(name, ok, detail) { console.log('  ' + (ok ? '✓ PASS' : '✗ FAIL') + ': ' + name + (detail ? ' (' + detail + ')' : '')); if (!ok) hardFail++; }
    function soft(name, ok, detail) { console.log('  ' + (ok ? '✓ PASS' : '⚠ WARN') + ': ' + name + (detail ? ' (' + detail + ')' : '')); if (!ok) softWarn++; }

    hard('detail-panel exists', !res.panelMissing);
    hard('node data loaded (NODES non-empty)', res.nodeCount > 50, res.nodeCount + ' nodes');
    hard('renderDetail never throws', res.threw.length === 0, res.threw.length ? res.threw.slice(0, 5).join(' | ') : 'all ' + res.rendered + ' nodes');
    hard('no malformed section-title tags', res.malformed.length === 0, res.malformed.length ? res.malformed.slice(0, 8).join(', ') : 'clean');
    hard('every panel non-empty + .detail-content', res.empty.length === 0, res.empty.length ? res.empty.slice(0, 8).join(', ') : 'clean');
    soft('pillar-paper links render (data-driven)', res.pillarSeen > 0, res.pillarSeen + ' nodes');
    soft('diagnostics collapse renders (IA)', res.diagSeen > 0, res.diagSeen + ' nodes');
    soft('no uncaught page errors', pageErrors.length === 0, pageErrors.slice(0, 3).join(' | '));

    console.log('\n' + (hardFail === 0 ? 'All hard assertions passed' : hardFail + ' HARD FAILURE(S)') + (softWarn ? ' (' + softWarn + ' soft warning' + (softWarn > 1 ? 's' : '') + ')' : '') + '.');
  } catch (e) {
    console.error('TEST ERROR:', e.message); hardFail++;
  } finally {
    if (browser) try { await browser.close(); } catch (e) {}
    if (wr) try { wr.kill('SIGTERM'); } catch (e) {}
    await sleep(400);
  }
  process.exit(hardFail === 0 ? 0 : 1);
})();
