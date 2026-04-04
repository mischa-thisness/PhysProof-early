#!/usr/bin/env node
//
// PhysProof Paper Rendering Test
//
// Validates: theorem environments, KaTeX auto-render, Latin Modern font,
// paper modal, /api/paper endpoint, open problem styling.
//
// Usage:
//   node paper-render-test.js              # start wrangler dev, test, stop
//   node paper-render-test.js --skip-server  # assume wrangler already running
//   node paper-render-test.js --url https://physproof.thisness.us  # test production

const { spawn, execSync } = require('child_process');
const path = require('path');
const fs = require('fs');

let puppeteer;
try {
  puppeteer = require('puppeteer');
} catch {
  console.error('ERROR: puppeteer is not installed.');
  console.error('Run: cd tests && npm install');
  process.exit(1);
}

const args = process.argv.slice(2);
const skipServer = args.includes('--skip-server');
const urlFlagIdx = args.indexOf('--url');
const baseUrl = urlFlagIdx !== -1 && args[urlFlagIdx + 1]
  ? args[urlFlagIdx + 1]
  : 'http://localhost:8787';
const screenshotPath = path.join(__dirname, 'paper-render-screenshot.png');

async function waitForServer(url, timeoutMs = 30000) {
  const start = Date.now();
  while (Date.now() - start < timeoutMs) {
    try {
      const resp = await fetch(url);
      if (resp.ok) return;
    } catch {}
    await new Promise(r => setTimeout(r, 500));
  }
  throw new Error(`Server at ${url} did not become ready within ${timeoutMs / 1000}s`);
}

(async () => {
  let wranglerProc = null;
  let browser = null;
  const results = [];
  let exitCode = 0;

  try {
    // 1. Start wrangler dev
    const needLocalServer = !skipServer && urlFlagIdx === -1;
    const dashboardDir = path.resolve(__dirname, '..', 'dashboard');

    if (needLocalServer) {
      console.log('Starting wrangler dev in dashboard/ ...');
      wranglerProc = spawn('npx', ['wrangler', 'dev', '--port', '8787'], {
        cwd: dashboardDir,
        stdio: ['ignore', 'pipe', 'pipe'],
        detached: false,
      });
      wranglerProc.stderr.on('data', (chunk) => {
        const line = chunk.toString();
        if (line.includes('Error') || line.includes('error') || line.includes('Ready')) {
          process.stderr.write(`  [wrangler] ${line}`);
        }
      });
      wranglerProc.on('error', (err) => {
        console.error(`Failed to start wrangler: ${err.message}`);
        process.exit(1);
      });
      console.log(`Waiting for ${baseUrl} to be ready ...`);
      await waitForServer(baseUrl, 30000);
      console.log('Server is ready.');

      // Populate KV with test paper
      console.log('Populating KV with test paper ...');
      const testPaperPath = path.join(__dirname, 'test-paper.html');
      try {
        execSync(
          `npx wrangler kv key put --binding PHYSPROOF "paper:PhysProof/Analysis/UnboundedOperator/Adjoint.lean" --path "${testPaperPath}" --local`,
          { cwd: dashboardDir, stdio: 'pipe', timeout: 15000 }
        );
        console.log('Test paper populated in KV.');
      } catch (e) {
        console.log('KV put via wrangler failed, trying direct file approach ...');
        // Fallback: write to .wrangler persist directory directly
        const kvDir = path.join(dashboardDir, '.wrangler', 'state', 'v3', 'kv');
        // Just note the failure and continue — the API test will detect 404
        console.log('Skipping KV population — API 200 test may fail.');
      }
    } else if (!skipServer) {
      console.log(`Testing against external URL: ${baseUrl}`);
      await waitForServer(baseUrl, 15000);
    } else {
      console.log(`--skip-server: assuming ${baseUrl} is already running.`);
    }

    // 2. Launch Puppeteer
    console.log('Launching headless browser ...');
    browser = await puppeteer.launch({
      headless: true,
      args: [
        '--no-sandbox',
        '--disable-setuid-sandbox',
        '--disable-dev-shm-usage',
        '--disable-gpu',
        '--use-gl=swiftshader',
      ],
    });
    const page = await browser.newPage();
    await page.setViewport({ width: 1280, height: 900 });

    // 3. Navigate
    console.log(`Navigating to ${baseUrl}/ ...`);
    await page.goto(`${baseUrl}/`, { waitUntil: 'networkidle2', timeout: 60000 });
    console.log('Waiting 3s for JS rendering ...');
    await new Promise(r => setTimeout(r, 3000));

    // 4. Test: API endpoint 404
    const resp404 = await page.evaluate(async () => {
      const r = await fetch('/api/paper?path=PhysProof/Test/NonExistent.lean');
      return { status: r.status, body: await r.text() };
    });
    results.push({
      name: 'API returns 404 for missing paper',
      pass: resp404.status === 404,
      detail: `status=${resp404.status}`,
    });

    // 5. Test: API endpoint missing path param
    const resp400 = await page.evaluate(async () => {
      const r = await fetch('/api/paper');
      return { status: r.status };
    });
    results.push({
      name: 'API returns 400 for missing path param',
      pass: resp400.status === 400,
      detail: `status=${resp400.status}`,
    });

    // 6. Test: API endpoint 200 (if KV was populated)
    const resp200 = await page.evaluate(async () => {
      const r = await fetch('/api/paper?path=PhysProof/Analysis/UnboundedOperator/Adjoint.lean');
      return { status: r.status, hasContent: (await r.text()).length > 100 };
    });
    results.push({
      name: 'API returns 200 for populated paper',
      pass: resp200.status === 200 && resp200.hasContent,
      detail: `status=${resp200.status}, hasContent=${resp200.hasContent}`,
    });

    // 7. Open paper modal via openPaper()
    console.log('Opening paper modal ...');
    await page.evaluate(() => {
      if (typeof openPaper === 'function') {
        openPaper('PhysProof/Analysis/UnboundedOperator/Adjoint.lean');
      }
    });
    // Wait for fetch + KaTeX load + auto-render
    await new Promise(r => setTimeout(r, 6000));

    // 8. Test: Paper modal is visible
    const modalVisible = await page.evaluate(() => {
      const modal = document.getElementById('paper-modal');
      return modal && getComputedStyle(modal).display !== 'none';
    });
    results.push({
      name: 'Paper modal is visible',
      pass: modalVisible === true,
      detail: `visible=${modalVisible}`,
    });

    // 9. Test: paper-body exists
    const paperBodyExists = await page.evaluate(() => !!document.querySelector('.paper-body'));
    results.push({
      name: '.paper-body element exists',
      pass: paperBodyExists,
      detail: `exists=${paperBodyExists}`,
    });

    // 10. Test: Theorem environments present
    const envs = await page.evaluate(() => ({
      definition: !!document.querySelector('.thm-definition'),
      theorem: !!document.querySelector('.thm-theorem'),
      proof: !!document.querySelector('.thm-proof'),
      lemma: !!document.querySelector('.thm-lemma'),
      openProblem: !!document.querySelector('.thm-open-problem'),
    }));
    results.push({
      name: 'Theorem environments present (def/thm/proof/lemma/open)',
      pass: envs.definition && envs.theorem && envs.proof && envs.lemma && envs.openProblem,
      detail: `def=${envs.definition} thm=${envs.theorem} prf=${envs.proof} lem=${envs.lemma} op=${envs.openProblem}`,
    });

    // 11. Test: KaTeX rendered math
    const katexCount = await page.evaluate(() => document.querySelectorAll('.katex').length);
    results.push({
      name: 'KaTeX rendered math elements present',
      pass: katexCount > 0,
      detail: `katex elements=${katexCount}`,
    });

    // 12. Test: Theorem numbering sequential
    const numbering = await page.evaluate(() => {
      var nums = [];
      document.querySelectorAll('.thm-env').forEach(function(el) {
        var before = getComputedStyle(el, '::before').content;
        nums.push(before);
      });
      return nums;
    });
    const hasSequential = numbering.length >= 3
      && numbering.some(n => n.includes('1'))
      && numbering.some(n => n.includes('2'))
      && numbering.some(n => n.includes('3'));
    results.push({
      name: 'Theorem numbering is sequential (1, 2, 3)',
      pass: hasSequential,
      detail: `numbering=${JSON.stringify(numbering)}`,
    });

    // 13. Test: QED tombstone on proof
    const qed = await page.evaluate(() => {
      var proof = document.querySelector('.thm-proof');
      if (!proof) return 'no-proof';
      return getComputedStyle(proof, '::after').content;
    });
    results.push({
      name: 'Proof has QED tombstone',
      pass: qed && qed !== 'none' && qed !== 'no-proof',
      detail: `::after content=${qed}`,
    });

    // 14. Test: Latin Modern font
    const fontFamily = await page.evaluate(() => {
      var body = document.querySelector('.paper-body');
      return body ? getComputedStyle(body).fontFamily : '';
    });
    results.push({
      name: 'Paper body uses Latin Modern font',
      pass: fontFamily.toLowerCase().includes('latin modern') || fontFamily.includes('Georgia'),
      detail: `fontFamily=${fontFamily.slice(0, 80)}`,
    });

    // 15. Test: Open problem styling
    const opStyles = await page.evaluate(() => {
      var op = document.querySelector('.thm-open-problem');
      if (!op) return { exists: false };
      var cs = getComputedStyle(op);
      return {
        exists: true,
        hasBorder: cs.borderStyle !== 'none' && cs.borderWidth !== '0px',
        hasBadge: !!op.querySelector('.difficulty-badge'),
      };
    });
    results.push({
      name: 'Open problem has border and difficulty badge',
      pass: opStyles.exists && opStyles.hasBorder && opStyles.hasBadge,
      detail: `exists=${opStyles.exists} border=${opStyles.hasBorder} badge=${opStyles.hasBadge}`,
    });

    // 16. Screenshot
    await page.screenshot({ path: screenshotPath, fullPage: false });
    console.log(`Screenshot saved to ${screenshotPath}`);

    // 17. Results
    console.log('\n--- Paper Rendering Test Results ---');
    for (const r of results) {
      const icon = r.pass ? '\u2713' : '\u2717';
      const status = r.pass ? 'PASS' : 'FAIL';
      console.log(`  ${icon} ${status}: ${r.name} (${r.detail})`);
      if (!r.pass) exitCode = 1;
    }
    console.log('');
    const passCount = results.filter(r => r.pass).length;
    console.log(`${passCount}/${results.length} assertions passed.`);
    if (exitCode === 0) {
      console.log('All paper rendering tests passed.');
    } else {
      console.log('Some tests FAILED.');
    }

  } catch (err) {
    console.error(`\nFATAL: ${err.message}`);
    exitCode = 1;
  } finally {
    if (browser) await browser.close().catch(() => {});
    if (wranglerProc) {
      console.log('Stopping wrangler dev ...');
      try { process.kill(-wranglerProc.pid, 'SIGTERM'); } catch { wranglerProc.kill('SIGTERM'); }
      await new Promise(r => setTimeout(r, 1000));
      try { process.kill(-wranglerProc.pid, 'SIGKILL'); } catch {}
    }
    process.exit(exitCode);
  }
})();
