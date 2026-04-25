// Visual smoke test for the honesty signals injected into the proof-kind modal.
// Loads the dashboard, injects synthetic intelData, opens the modal,
// asserts each of the three new sections renders.
//
// Run: node tests/honesty-modal-smoke.js
//
// Requires: dashboard built (cd dashboard && node esbuild.config.mjs) + wrangler
// running locally on localhost:' + PORT + ' (started + torn down by this script).

const { spawn } = require('child_process');
const path = require('path');
const fs = require('fs');

const DASH = path.resolve(__dirname, '..', 'dashboard');
const PROJECT = path.resolve(__dirname, '..');

function loadJson(p) {
  return JSON.parse(fs.readFileSync(p, 'utf8'));
}

async function waitForServer(url, timeoutMs) {
  const start = Date.now();
  while (Date.now() - start < timeoutMs) {
    try {
      const res = await fetch(url);
      if (res.ok || res.status < 500) return true;
    } catch (_) { /* keep trying */ }
    await new Promise(r => setTimeout(r, 250));
  }
  return false;
}

(async () => {
  const PORT = '8788';
  const wrangler = spawn('npx', ['wrangler', 'dev', '--port', PORT],
    { cwd: DASH, stdio: ['ignore', 'pipe', 'pipe'] });
  process.on('exit', () => { try { wrangler.kill(); } catch {} });
  // Surface any wrangler errors immediately so we can see why startup fails.
  wrangler.stderr.on('data', (chunk) => {
    const line = chunk.toString();
    if (line.includes('Error') || line.includes('error') || line.includes('Ready')) {
      process.stderr.write('  [wrangler] ' + line);
    }
  });

  const ready = await waitForServer('http://localhost:' + PORT, 60000);
  if (!ready) { console.error('Wrangler did not start in time.'); wrangler.kill(); process.exit(2); }

  const puppeteer = require(path.join(PROJECT, 'tests', 'node_modules', 'puppeteer'));
  // Match dashboard-smoke.js's puppeteer args exactly — they're known to work
  const browser = await puppeteer.launch({ headless: true,
    args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage',
           '--disable-gpu', '--use-gl=swiftshader'] });
  const page = await browser.newPage();
  await page.setViewport({ width: 1400, height: 1100 });

  // Synthetic intelData injection: pull our 3 new JSON reports + the
  // existing proof-kind summary.
  const intelInject = {
    proof_kind: loadJson(path.join(PROJECT, '.proof-kind-summary.json')),
    honesty_self_test: loadJson(path.join(PROJECT, '.honesty-self-test.json')),
    witness_depth: loadJson(path.join(PROJECT, '.witness-depth-report.json')),
    trust_weighted: loadJson(path.join(PROJECT, '.trust-weighted.json')),
  };
  // Load page with longer timeout, ignoring lingering subresource fetches.
  await page.goto('http://localhost:' + PORT + '/', { waitUntil: 'domcontentloaded', timeout: 90000 });
  await new Promise(r => setTimeout(r, 5000));

  // Capture browser console for debugging
  page.on('console', msg => console.log('  [browser]', msg.text()));

  // Stub fetch + log the call
  const fetchInfo = await page.evaluate((fakeIntel) => {
    const orig = window.fetch.bind(window);
    let calls = 0;
    let lastResponse = null;
    window.fetch = (input, init) => {
      const url = typeof input === 'string' ? input : (input && input.url) || '';
      if (url.includes('/api/intelligence')) {
        calls += 1;
        const body = JSON.stringify(fakeIntel);
        lastResponse = body.length;
        return Promise.resolve(new Response(body,
          { status: 200, headers: { 'Content-Type': 'application/json' } }));
      }
      return orig(input, init);
    };
    window.__fetchStats = () => ({ calls, lastResponse });
    if (typeof window.showStatTip === 'function') {
      window.showStatTip('proof-kind');
    }
    return { stubInstalled: true };
  }, intelInject);
  console.log('  stub:', fetchInfo);
  await new Promise(r => setTimeout(r, 4000));
  const stats = await page.evaluate(() => window.__fetchStats && window.__fetchStats());
  console.log('  fetch stats:', stats);
  // Second click — by now intelData should be populated from our stubbed fetch
  await page.evaluate(() => {
    if (typeof window.showStatTip === 'function') {
      window.showStatTip('proof-kind');
    }
  });
  await new Promise(r => setTimeout(r, 1500));

  const result = await page.evaluate(() => {
    const body = document.getElementById('proof-kind-modal-body');
    if (!body) return { ok: false, reason: 'modal body not found' };
    const text = body.innerText || '';
    return {
      ok: true,
      length: text.length,
      hasTrustWeighted: text.includes('Trust-weighted aggregate'),
      hasSelfTest: text.includes('Honesty machinery self-test'),
      hasWitnessDepth: text.includes('Witness-depth ladder'),
      hasTrustRatio: /Trust ratio/i.test(text),
      preview: text.slice(0, 500),
    };
  });

  await page.screenshot({
    path: path.join(PROJECT, 'tests', 'honesty-modal-screenshot.png'),
    fullPage: true,
  });

  await browser.close();
  wrangler.kill();

  console.log('--- Honesty modal smoke results ---');
  console.log('  modal text length :', result.length);
  console.log('  trust-weighted    :', result.hasTrustWeighted ? 'YES' : 'NO');
  console.log('  honesty self-test :', result.hasSelfTest ? 'YES' : 'NO');
  console.log('  witness-depth     :', result.hasWitnessDepth ? 'YES' : 'NO');
  console.log('  trust ratio shown :', result.hasTrustRatio ? 'YES' : 'NO');
  console.log('  preview           :', JSON.stringify(result.preview));
  const allGood = result.hasTrustWeighted && result.hasSelfTest && result.hasWitnessDepth;
  process.exit(allGood ? 0 : 1);
})().catch(e => { console.error(e); process.exit(2); });
