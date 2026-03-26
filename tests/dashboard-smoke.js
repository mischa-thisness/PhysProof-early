#!/usr/bin/env node
//
// PhysProof Dashboard Smoke Test
//
// Launches wrangler dev, opens the dashboard in headless Puppeteer,
// takes a screenshot, and runs basic DOM assertions.
//
// Usage:
//   node dashboard-smoke.js                  # start wrangler dev, test, stop
//   node dashboard-smoke.js --skip-server    # assume wrangler already running
//   node dashboard-smoke.js --url https://physproof.thisness.us  # test production
//
// Requires: npm install (in this directory) to get puppeteer.

const { spawn } = require('child_process');
const path = require('path');

// ---------------------------------------------------------------------------
// Dependency check
// ---------------------------------------------------------------------------

let puppeteer;
try {
  puppeteer = require('puppeteer');
} catch {
  console.error('ERROR: puppeteer is not installed.');
  console.error('Run: cd tests && npm install');
  process.exit(1);
}

// ---------------------------------------------------------------------------
// CLI flags
// ---------------------------------------------------------------------------

const args = process.argv.slice(2);
const skipServer = args.includes('--skip-server');
const urlFlagIdx = args.indexOf('--url');
const baseUrl = urlFlagIdx !== -1 && args[urlFlagIdx + 1]
  ? args[urlFlagIdx + 1]
  : 'http://localhost:8787';
const screenshotPath = path.join(__dirname, 'dashboard-screenshot.png');

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/** Poll a URL until it returns a 2xx response, or time out. */
async function waitForServer(url, timeoutMs = 30000) {
  const start = Date.now();
  const pollInterval = 500;
  while (Date.now() - start < timeoutMs) {
    try {
      const resp = await fetch(url);
      if (resp.ok) return;
    } catch {
      // Server not ready yet — keep polling.
    }
    await new Promise(r => setTimeout(r, pollInterval));
  }
  throw new Error(`Server at ${url} did not become ready within ${timeoutMs / 1000}s`);
}

// ---------------------------------------------------------------------------
// Main
// ---------------------------------------------------------------------------

(async () => {
  let wranglerProc = null;
  let browser = null;
  const results = [];
  let exitCode = 0;

  try {
    // ------------------------------------------------------------------
    // 1. Optionally start wrangler dev
    // ------------------------------------------------------------------
    const needLocalServer = !skipServer && urlFlagIdx === -1;

    if (needLocalServer) {
      console.log('Starting wrangler dev in dashboard/ ...');
      const dashboardDir = path.resolve(__dirname, '..', 'dashboard');
      wranglerProc = spawn('npx', ['wrangler', 'dev', '--port', '8787'], {
        cwd: dashboardDir,
        stdio: ['ignore', 'pipe', 'pipe'],
        detached: false,
      });

      // Forward wrangler stderr so startup errors are visible.
      wranglerProc.stderr.on('data', (chunk) => {
        const line = chunk.toString();
        // Only show meaningful lines, not noisy polling output.
        if (line.includes('Error') || line.includes('error') || line.includes('Ready')) {
          process.stderr.write(`  [wrangler] ${line}`);
        }
      });

      wranglerProc.on('error', (err) => {
        console.error(`Failed to start wrangler: ${err.message}`);
        console.error('Make sure wrangler is installed: npm i -g wrangler');
        process.exit(1);
      });

      console.log(`Waiting for ${baseUrl} to be ready (max 30s) ...`);
      await waitForServer(baseUrl, 30000);
      console.log('Server is ready.');
    } else if (!skipServer) {
      // --url was provided; just verify the remote URL is reachable.
      console.log(`Testing against external URL: ${baseUrl}`);
      console.log('Checking reachability ...');
      await waitForServer(baseUrl, 15000);
      console.log('URL is reachable.');
    } else {
      console.log(`--skip-server: assuming ${baseUrl} is already running.`);
    }

    // ------------------------------------------------------------------
    // 2. Launch Puppeteer
    // ------------------------------------------------------------------
    console.log('Launching headless browser ...');
    browser = await puppeteer.launch({
      headless: 'new',
      args: ['--no-sandbox', '--disable-setuid-sandbox'],
    });
    const page = await browser.newPage();
    await page.setViewport({ width: 1280, height: 800 });

    // ------------------------------------------------------------------
    // 3. Navigate to the dashboard
    // ------------------------------------------------------------------
    console.log(`Navigating to ${baseUrl}/ ...`);
    await page.goto(`${baseUrl}/`, { waitUntil: 'networkidle2', timeout: 30000 });

    // ------------------------------------------------------------------
    // 4. Wait for client-side rendering and animations
    // ------------------------------------------------------------------
    console.log('Waiting 3s for JS rendering ...');
    await new Promise(r => setTimeout(r, 3000));

    // ------------------------------------------------------------------
    // 5. Screenshot
    // ------------------------------------------------------------------
    await page.screenshot({ path: screenshotPath, fullPage: true });
    console.log(`Screenshot saved to ${screenshotPath}`);

    // ------------------------------------------------------------------
    // 6. Assertions
    // ------------------------------------------------------------------

    // (a) Page is not blank: body text has substance.
    const bodyTextLen = await page.evaluate(() => document.body.innerText.length);
    const aNotBlank = bodyTextLen > 100;
    results.push({
      name: 'Page is not blank (body.innerText.length > 100)',
      pass: aNotBlank,
      detail: `body.innerText.length = ${bodyTextLen}`,
    });

    // (b) #app-shell exists and is visible.
    const bAppShell = await page.evaluate(() => {
      const el = document.querySelector('#app-shell');
      if (!el) return { exists: false, visible: false };
      const rect = el.getBoundingClientRect();
      return {
        exists: true,
        visible: rect.width > 0 && rect.height > 0,
      };
    });
    results.push({
      name: '#app-shell exists and is visible',
      pass: bAppShell.exists && bAppShell.visible,
      detail: `exists=${bAppShell.exists}, visible=${bAppShell.visible}`,
    });

    // (c) #header exists and is visible.
    const cHeader = await page.evaluate(() => {
      const el = document.querySelector('#header');
      if (!el) return { exists: false, visible: false };
      const rect = el.getBoundingClientRect();
      return {
        exists: true,
        visible: rect.width > 0 && rect.height > 0,
      };
    });
    results.push({
      name: '#header exists and is visible',
      pass: cHeader.exists && cHeader.visible,
      detail: `exists=${cHeader.exists}, visible=${cHeader.visible}`,
    });

    // (d) #content exists and is visible.
    const dContent = await page.evaluate(() => {
      const el = document.querySelector('#content');
      if (!el) return { exists: false, visible: false };
      const rect = el.getBoundingClientRect();
      return {
        exists: true,
        visible: rect.width > 0 && rect.height > 0,
      };
    });
    results.push({
      name: '#content exists and is visible',
      pass: dContent.exists && dContent.visible,
      detail: `exists=${dContent.exists}, visible=${dContent.visible}`,
    });

    // ------------------------------------------------------------------
    // 7. Print results
    // ------------------------------------------------------------------
    console.log('\n--- Smoke Test Results ---');
    for (const r of results) {
      const status = r.pass ? 'PASS' : 'FAIL';
      const icon = r.pass ? '\u2713' : '\u2717';
      console.log(`  ${icon} ${status}: ${r.name} (${r.detail})`);
      if (!r.pass) exitCode = 1;
    }
    console.log('');

    if (exitCode === 0) {
      console.log('All assertions passed.');
    } else {
      console.log('Some assertions FAILED.');
    }

  } catch (err) {
    console.error(`\nFATAL: ${err.message}`);
    exitCode = 1;
  } finally {
    // ------------------------------------------------------------------
    // 8. Cleanup
    // ------------------------------------------------------------------
    if (browser) {
      await browser.close().catch(() => {});
    }
    if (wranglerProc) {
      console.log('Stopping wrangler dev ...');
      // Kill the process group so child processes (esbuild, etc.) also die.
      try {
        process.kill(-wranglerProc.pid, 'SIGTERM');
      } catch {
        wranglerProc.kill('SIGTERM');
      }
      // Give it a moment to exit cleanly, then force-kill.
      await new Promise(r => setTimeout(r, 1000));
      try {
        process.kill(-wranglerProc.pid, 'SIGKILL');
      } catch {
        // Already dead — fine.
      }
    }
    process.exit(exitCode);
  }
})();
