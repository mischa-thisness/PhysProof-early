#!/usr/bin/env node
//
// PhysProof Dashboard Smoke Test
//
// Launches wrangler dev, opens the dashboard in headless Puppeteer,
// takes screenshots, and runs DOM assertions on the main page and the
// standalone /atlas page.
//
// Usage:
//   node dashboard-smoke.js                  # start wrangler dev, test, stop
//   node dashboard-smoke.js --skip-server    # assume wrangler already running
//   node dashboard-smoke.js --url https://physproof.thisness.us  # test production
//   node dashboard-smoke.js --soft           # structural failures warn instead of
//                                            # failing (local wrangler can serve the
//                                            # papers index instead of the SPA)
//
// Requires: npm install (in this directory) to get puppeteer.
// Browser: normal Puppeteer config/env/cache first; installed stable Chrome is
// a fallback only for an absent, unpinned default Chrome cache. An explicit
// PUPPETEER_EXECUTABLE_PATH, configured executable, version, or Firefox wins.

const { spawn } = require('child_process');
const crypto = require('crypto');
const fs = require('fs');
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
// --soft: downgrade the structural SPA assertions (#app-shell/#header/#content)
// from hard FAILs to warnings. For local wrangler quirks only — the deploy
// gate (scripts/deploy-dashboard.sh Layer 3) runs WITHOUT this flag so a
// blank production dashboard actually fails verification.
const softMode = args.includes('--soft');
const urlFlagIdx = args.indexOf('--url');
const baseUrl = urlFlagIdx !== -1 && args[urlFlagIdx + 1]
  ? args[urlFlagIdx + 1]
  : 'http://localhost:8787';
const screenshotPath = path.join(__dirname, 'dashboard-screenshot.png');
const narrativeScreenshotPath = path.join(__dirname, 'narrative-screenshot.png');
const narrativeD3ScreenshotPath = path.join(__dirname, 'narrative-d3-screenshot.png');
const contradictionScreenshotPath = path.join(__dirname, 'dashboard-contradiction-screenshot.png');

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/**
 * Poll a URL until it returns a 2xx response, or time out. `gone` (optional)
 * returns a reason once the server we started has exited, so a wrangler that
 * failed to bind fails here instead of leaving the port to whoever holds it.
 */
async function waitForServer(url, timeoutMs = 30000, gone = () => null) {
  const start = Date.now();
  const pollInterval = 500;
  while (Date.now() - start < timeoutMs) {
    const reason = gone();
    if (reason) throw new Error(reason);
    try {
      const resp = await fetch(url);
      if (resp.ok) return;
    } catch {
      // Server not ready yet -- keep polling.
    }
    await new Promise(r => setTimeout(r, pollInterval));
  }
  throw new Error(`Server at ${url} did not become ready within ${timeoutMs / 1000}s`);
}

/**
 * Prove the server at `url` is the wrangler dev this run started. It was
 * given SYNC_KEY=token, so only it lets an authenticated DELETE of the
 * session id `token` reach the handler, which answers 404 "Session not
 * found" (no such session can exist, so nothing is deleted). Any other
 * server answers 401 for the wrong key, or something else entirely.
 */
async function assertOwnServer(url, token) {
  let status = 'no response';
  try {
    const resp = await fetch(`${url}/api/session/${token}`, {
      method: 'DELETE', headers: { 'X-Sync-Key': token },
    });
    status = `HTTP ${resp.status}`;
    if (resp.status === 404 && (await resp.text()).includes('Session not found')) return;
  } catch (err) {
    status = err.message;
  }
  throw new Error(`${url} is not the wrangler dev this run started (identity probe: ${status}); `
    + 'another server holds the port. Stop it and re-run.');
}

/**
 * Set up request interception to make the multi-megabyte HTML page loadable
 * in headless Chrome. Without this, CDN scripts (D3, DOMPurify, KaTeX)
 * and API calls stall navigation past 60s. Strategy:
 *  - Allow same-origin requests through
 *  - Return empty JS/CSS for CDN scripts/stylesheets (resolves defer)
 *  - Short-circuit /api/ calls with empty JSON (avoids KV store waits)
 *  - Block font downloads
 */
function setupRequestInterception(page) {
  page.on('request', req => {
    const url = req.url();
    if (url.startsWith(baseUrl) || url.startsWith('data:') || url.startsWith('blob:')) {
      if (url.includes('/api/')) {
        req.respond({ status: 200, contentType: 'application/json', body: '{}' });
      } else if (url.includes('/fonts/')) {
        req.abort('blockedbyclient');
      } else {
        req.continue();
      }
    } else if (req.resourceType() === 'script') {
      req.respond({ status: 200, contentType: 'application/javascript', body: '' });
    } else if (req.resourceType() === 'stylesheet') {
      req.respond({ status: 200, contentType: 'text/css', body: '' });
    } else {
      req.abort('blockedbyclient');
    }
  });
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
      // Use the lockfile-installed binary directly: npx may consult the network
      // before startup and consume the readiness timeout on an empty npm cache.
      const wranglerBin = path.join(dashboardDir, 'node_modules', '.bin', 'wrangler');
      // --config is mandatory: wrangler 4.x walks up the tree and would
      // otherwise pick up the repository root's wrangler.papers.jsonc (the
      // Papers/ Pages config) instead of dashboard/wrangler.toml. The per-run
      // SYNC_KEY is what assertOwnServer checks below; it is a throwaway
      // local token, so its place in argv exposes nothing.
      const runToken = 'smoke-' + crypto.randomBytes(16).toString('hex');
      wranglerProc = spawn(wranglerBin, ['dev', '--config', './wrangler.toml', '--port', '8787',
        '--var', `SYNC_KEY:${runToken}`], {
        cwd: dashboardDir,
        stdio: ['ignore', 'pipe', 'pipe'],
        detached: false,
      });
      let wranglerExit = null;
      wranglerProc.on('exit', (code, signal) => { wranglerExit = signal || `exit ${code}`; });

      // Forward wrangler stderr so startup errors are visible.
      wranglerProc.stderr.on('data', (chunk) => {
        const line = chunk.toString();
        if (line.includes('Error') || line.includes('error') || line.includes('Ready')) {
          process.stderr.write(`  [wrangler] ${line}`);
        }
      });

      wranglerProc.on('error', (err) => {
        console.error(`Failed to start wrangler: ${err.message}`);
        console.error('Install the pinned dashboard dependencies: npm ci --prefix dashboard');
        process.exit(1);
      });

      console.log(`Waiting for ${baseUrl} to be ready (max 30s) ...`);
      await waitForServer(baseUrl, 30000,
        () => wranglerExit && `wrangler dev stopped (${wranglerExit}) before ${baseUrl} was ready`);
      await assertOwnServer(baseUrl, runToken);
      console.log('Server is ready (identity confirmed).');
    } else if (!skipServer) {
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
    const launchOptions = {
      headless: true,
      args: [
        '--no-sandbox',
        '--disable-setuid-sandbox',
        '--disable-dev-shm-usage',
        '--disable-gpu',
        '--use-gl=swiftshader',
      ],
    };
    const browserConfig = puppeteer.default.configuration;
    if (!browserConfig.executablePath && browserConfig.defaultBrowser === 'chrome'
        && !browserConfig.chrome?.version && !fs.existsSync(puppeteer.executablePath())) {
      try {
        // Puppeteer knows the installed stable Chrome path on macOS, Linux,
        // and Windows. Do not retry a failed launch with a different browser:
        // an explicit bad path/version or an actual crash must remain visible.
        launchOptions.executablePath = puppeteer.executablePath('chrome');
        console.log(`Cached Chrome unavailable; using installed Chrome: ${launchOptions.executablePath}`);
      } catch {
        // No system Chrome: let Puppeteer report its normal missing-browser
        // diagnostic. The deploy gate will reject this nonzero/zero-test run.
      }
    }
    browser = await puppeteer.launch(launchOptions);
    const page = await browser.newPage();
    // Collect uncaught page errors from the very first navigation. This
    // listener used to be registered in section 7b — after goto + the 5 s
    // render wait — which made the error assertions blind to load-time
    // exceptions, the exact failure class that produces a blank dashboard.
    const pageErrors = [];
    page.on('pageerror', err => pageErrors.push(err.message));
    await page.setViewport({ width: 1280, height: 800 });

    // Set up interception before any navigation
    await page.setRequestInterception(true);
    setupRequestInterception(page);

    // ------------------------------------------------------------------
    // 3. Navigate to the dashboard
    // ------------------------------------------------------------------
    console.log(`Navigating to ${baseUrl}/ ...`);
    await page.goto(`${baseUrl}/`, { waitUntil: 'domcontentloaded', timeout: 120000 });

    // ------------------------------------------------------------------
    // 4. Wait for client-side rendering
    // ------------------------------------------------------------------
    console.log('Waiting 5s for JS rendering ...');
    await new Promise(r => setTimeout(r, 5000));

    // ------------------------------------------------------------------
    // 5. Screenshot
    // ------------------------------------------------------------------
    try {
      await page.screenshot({ path: screenshotPath, fullPage: false });
      console.log(`Screenshot saved to ${screenshotPath}`);
    } catch (ssErr) {
      console.log(`Screenshot skipped (${ssErr.message.substring(0, 60)})`);
    }

    // ------------------------------------------------------------------
    // 6. Main page assertions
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
      return { exists: true, visible: rect.width > 0 && rect.height > 0 };
    });
    results.push({
      name: '#app-shell exists and is visible',
      pass: bAppShell.exists && bAppShell.visible,
      soft: softMode, // --soft: local wrangler may serve papers index instead of SPA
      detail: `exists=${bAppShell.exists}, visible=${bAppShell.visible}`,
    });

    // (c) #header exists and is visible.
    const cHeader = await page.evaluate(() => {
      const el = document.querySelector('#header');
      if (!el) return { exists: false, visible: false };
      const rect = el.getBoundingClientRect();
      return { exists: true, visible: rect.width > 0 && rect.height > 0 };
    });
    results.push({
      name: '#header exists and is visible',
      pass: cHeader.exists && cHeader.visible,
      soft: softMode, // --soft: depends on SPA rendering
      detail: `exists=${cHeader.exists}, visible=${cHeader.visible}`,
    });

    // (d) #content exists and is visible.
    const dContent = await page.evaluate(() => {
      const el = document.querySelector('#content');
      if (!el) return { exists: false, visible: false };
      const rect = el.getBoundingClientRect();
      return { exists: true, visible: rect.width > 0 && rect.height > 0 };
    });
    results.push({
      name: '#content exists and is visible',
      pass: dContent.exists && dContent.visible,
      soft: softMode, // --soft: depends on SPA rendering
      detail: `exists=${dContent.exists}, visible=${dContent.visible}`,
    });

    // ------------------------------------------------------------------
    // 7. General UI quality tests (on main graph page)
    // ------------------------------------------------------------------

    // (NAR-06 / D-07) Reduced motion: check CSS rules exist for prefers-reduced-motion
    let hasReducedMotionCSS = false;
    try {
      hasReducedMotionCSS = await page.evaluate(() => {
        for (const sheet of document.styleSheets) {
          try {
            for (const rule of sheet.cssRules) {
              if (rule.conditionText && rule.conditionText.includes('prefers-reduced-motion')) return true;
            }
          } catch { /* cross-origin stylesheet */ }
        }
        return false;
      });
    } catch {
      // Non-blocking
    }
    results.push({
      name: 'NAR-06/D-07: Reduced motion CSS media query exists (soft)',
      pass: hasReducedMotionCSS,
      soft: true, // Soft: reports that the inline CSS keeps its reduced-motion rules
      detail: `@media (prefers-reduced-motion) found: ${hasReducedMotionCSS}`,
    });

    // ------------------------------------------------------------------
    // 7b. D3 degradation and page errors (VIZ-D3-01, VIZ-D3-03, PAGE-ERR)
    // ------------------------------------------------------------------
    // NOTE: pageErrors is collected from a listener registered right after
    // browser.newPage() (section 2), so load-time exceptions are captured.

    // (VIZ-D3-01) D3 CDN script tag is present in the HTML
    const hasD3Script = await page.evaluate(() => {
      return !!document.querySelector('script[src*="d3@7"]');
    });
    results.push({
      name: 'VIZ-D3-01: D3 CDN script tag present in HTML (soft)',
      pass: hasD3Script,
      soft: true, // Soft: D3 CDN not loaded in headless local test
      detail: `script[src*="d3@7"] found: ${hasD3Script}`,
    });

    // (VIZ-D3-03) No 'd3 is not defined' errors in console -- validates graceful degradation
    // Wait a moment to let any deferred errors surface
    await new Promise(r => setTimeout(r, 1000));
    const d3Errors = pageErrors.filter(msg => msg.toLowerCase().includes('d3'));
    results.push({
      name: 'VIZ-D3-03: No d3-related console errors (graceful degradation)',
      pass: d3Errors.length === 0,
      detail: d3Errors.length === 0
        ? 'no d3 errors (typeof d3 guard works)'
        : `${d3Errors.length} d3 errors: ${d3Errors[0].substring(0, 80)}`,
    });

    // (PAGE-ERR) Any uncaught page error since load fails. The client degrades
    // without throwing when setupRequestInterception stubs the CDN and /api/*
    // (no recorded run, local or production, has shown one), so an error here
    // is an unguarded path. Evaluated before the overlay steps, which run with
    // D3 stubbed and are not checked for page errors; /atlas has its own
    // check (ATLAS-03).
    results.push({
      name: 'PAGE-ERR: No uncaught page errors since load',
      pass: pageErrors.length === 0,
      detail: pageErrors.length === 0
        ? 'no uncaught page errors'
        : `${pageErrors.length} errors: ${pageErrors[0].substring(0, 80)}`,
    });

    // Take narrative screenshot
    try {
      await page.screenshot({ path: narrativeScreenshotPath, fullPage: false });
      console.log(`Narrative screenshot saved to ${narrativeScreenshotPath}`);
    } catch (ssErr) {
      console.log(`Narrative screenshot skipped (${ssErr.message.substring(0, 60)})`);
    }

    // Take D3 visualization screenshot (same page, different name for clarity)
    // NOTE: To fully test D3 visualizations (force subgraphs, pipeline animation,
    // error bars), run: node dashboard-smoke.js --url https://physproof.thisness.us
    // In production, the CDN loads and D3 renders the actual SVG visualizations.
    try {
      await page.screenshot({ path: narrativeD3ScreenshotPath, fullPage: false });
      console.log(`D3 visualization screenshot saved to ${narrativeD3ScreenshotPath}`);
    } catch (ssErr) {
      console.log(`D3 screenshot skipped (${ssErr.message.substring(0, 60)})`);
    }

    // ------------------------------------------------------------------
    // 7c. Contradiction detector assertions (CTR-02, CTR-03)
    // ------------------------------------------------------------------

    // (CTR-02) Clicking the button creates the overlay (soft -- D3 CDN blocked)
    let overlayCreated = false;
    let overlayHasGraph = false;
    let overlayHasSlider = false;
    try {
      await page.evaluate(() => {
        if (typeof launchContradiction === 'function') {
          launchContradiction('mass-gap');
        }
      });
      await new Promise(r => setTimeout(r, 500));
      const overlayInfo = await page.evaluate(() => {
        const overlay = document.querySelector('.contradiction-overlay');
        if (!overlay) return null;
        return {
          hasGraph: !!overlay.querySelector('.cascade-graph-container'),
          hasSlider: !!overlay.querySelector('.cascade-slider'),
        };
      });
      if (overlayInfo) {
        overlayCreated = true;
        overlayHasGraph = overlayInfo.hasGraph;
        overlayHasSlider = overlayInfo.hasSlider;
      }
    } catch {
      // Non-blocking -- D3 CDN blocked in test
    }
    results.push({
      name: 'CTR-02: Overlay created with graph + slider (soft -- D3 blocked)',
      pass: overlayCreated && overlayHasGraph && overlayHasSlider,
      soft: true, // Soft: D3 CDN blocked in headless test
      detail: `overlay: ${overlayCreated}, graph: ${overlayHasGraph}, slider: ${overlayHasSlider}`,
    });

    // (CTR-03) Close button removes overlay (soft -- depends on CTR-02)
    let overlayRemoved = false;
    try {
      if (overlayCreated) {
        await page.evaluate(() => {
          const closeBtn = document.querySelector('.contradiction-overlay-close');
          if (closeBtn) closeBtn.click();
        });
        await new Promise(r => setTimeout(r, 300));
        overlayRemoved = await page.evaluate(() => !document.querySelector('.contradiction-overlay'));
      }
    } catch {
      // Non-blocking
    }
    results.push({
      name: 'CTR-03: Close button removes overlay (soft -- depends on CTR-02)',
      pass: overlayCreated ? overlayRemoved : true,
      soft: true, // Soft: depends on overlay being created
      detail: overlayCreated ? `overlay removed: ${overlayRemoved}` : 'skipped (no overlay)',
    });

    // Take contradiction detector screenshot
    try {
      await page.screenshot({ path: contradictionScreenshotPath, fullPage: false });
      console.log(`Contradiction screenshot saved to ${contradictionScreenshotPath}`);
    } catch (ssErr) {
      console.log(`Contradiction screenshot skipped (${ssErr.message.substring(0, 60)})`);
    }

    // ------------------------------------------------------------------
    // 7d. Proof Atlas (/atlas) — standalone GPU page (ATLAS-01..06)
    // ------------------------------------------------------------------
    // /atlas is a separate Worker route (dashboard/src/atlas/serve.js), not an
    // SPA view. setupRequestInterception short-circuits /api/atlas/* to {}, so
    // the page must enter its honest "not published" state without throwing;
    // the same-origin /atlas/atlas.<hash>.js script passes through. Headless
    // Chrome here runs SwiftShader, so a WebGL2 context may or may not exist —
    // ATLAS-06 only reports the tier. The deploy gate rejects hard failures;
    // checks affected by intentionally blocked CDN/API calls stay soft.
    const atlasErrors = [];
    const atlasErrHandler = (err) => atlasErrors.push(String((err && err.message) || err));
    page.on('pageerror', atlasErrHandler);
    let atlasLoaded = false;
    let atlasHttp = 0;
    try {
      const atlasResp = await page.goto(`${baseUrl}/atlas`, { waitUntil: 'domcontentloaded', timeout: 60000 });
      atlasHttp = atlasResp ? atlasResp.status() : 0;
      await new Promise(r => setTimeout(r, 3000));
      atlasLoaded = true;
    } catch (e) {
      atlasErrors.push('goto /atlas failed: ' + e.message);
    }
    // Until the atlas route is deployed to the target, /atlas answers 404 —
    // report that honestly as a soft "not deployed" rather than a hard FAIL, so
    // the SPA-only gates stay meaningful for other work in flight.
    const atlasLive = atlasHttp === 200;
    const atlasInfo = atlasLoaded ? await page.evaluate(() => {
      const app = document.getElementById('atlas-app');
      const vis = !!(app && (app.offsetWidth > 0 || app.offsetHeight > 0));
      const statusEl = document.getElementById('atlas-status');
      const status = statusEl ? (statusEl.innerText || statusEl.textContent || '') : '';
      const fb = document.getElementById('atlas-fallback');
      const fbVisible = !!(fb && !fb.hidden && fb.offsetHeight > 0);
      const script = !!document.querySelector('script[src*="/atlas/atlas."]');
      const dbg = (window.__atlas && window.__atlas.debug) || null;
      let lit = -1;
      try { if (dbg && typeof dbg.sample === 'function') lit = dbg.sample().lit; } catch (_) { lit = -2; }
      return {
        hasApp: !!app, vis, textLen: (document.body.innerText || '').length,
        status, fbVisible, script, gl: dbg ? String(dbg.gl) : 'unknown', lit,
      };
    }).catch(() => null) : null;
    page.off('pageerror', atlasErrHandler);
    const aOK = !!atlasInfo;
    results.push({
      name: 'ATLAS-01: /atlas renders its root element',
      pass: aOK && atlasInfo.hasApp && atlasInfo.vis,
      soft: softMode || !atlasLive,
      detail: !atlasLive ? `route not deployed here (HTTP ${atlasHttp})` : (aOK ? `atlas-app present=${atlasInfo.hasApp} visible=${atlasInfo.vis}` : 'page did not load'),
    });
    results.push({
      name: 'ATLAS-02: /atlas has explanatory text (> 100 chars)',
      pass: aOK && atlasInfo.textLen > 100,
      soft: softMode || !atlasLive,
      detail: !atlasLive ? `route not deployed here (HTTP ${atlasHttp})` : (aOK ? `${atlasInfo.textLen} chars` : 'page did not load'),
    });
    results.push({
      name: 'ATLAS-03: no uncaught page errors on /atlas',
      pass: atlasErrors.length === 0,
      soft: false,
      detail: atlasErrors.length === 0 ? 'clean' : `${atlasErrors.length} errors: ${atlasErrors[0].substring(0, 100)}`,
    });
    results.push({
      name: 'ATLAS-04: unpublished-data state shown, or points lit (soft)',
      pass: aOK && (/not published|unpublished|unavailable|no atlas/i.test(atlasInfo.status) || atlasInfo.fbVisible || atlasInfo.lit > 0),
      soft: true,
      detail: aOK ? `status="${atlasInfo.status.substring(0, 60)}" fallback=${atlasInfo.fbVisible} lit=${atlasInfo.lit}` : 'page did not load',
    });
    results.push({
      name: 'ATLAS-05: same-origin atlas script tag present (soft)',
      pass: aOK && atlasInfo.script,
      soft: true,
      detail: aOK ? `script=${atlasInfo.script}` : 'page did not load',
    });
    results.push({
      name: 'ATLAS-06: WebGL tier under headless Chrome (report only)',
      pass: true,
      soft: true,
      detail: aOK ? `gl=${atlasInfo.gl}` : 'page did not load',
    });

    // ------------------------------------------------------------------
    // 8. Print results
    // ------------------------------------------------------------------
    console.log('\n--- Smoke Test Results ---');
    // Hard assertions print FAIL and set the exit code; assertions marked
    // soft print WARN and never gate. deploy-dashboard.sh Layer 3 requires
    // these structural PASS lines, the completion summary, and exit 0, so
    // keep this output contract and run without --soft for deployment.
    let warnCount = 0;
    for (const r of results) {
      const isWarn = !r.pass && r.soft;
      const status = r.pass ? 'PASS' : (isWarn ? 'WARN' : 'FAIL');
      const icon = r.pass ? '\u2713' : (isWarn ? '\u26a0' : '\u2717');
      console.log(`  ${icon} ${status}: ${r.name} (${r.detail})`);
      if (isWarn) warnCount++;
      if (!r.pass && !r.soft) exitCode = 1;
    }
    console.log('');

    if (exitCode === 0) {
      console.log(warnCount > 0
        ? `All hard assertions passed (${warnCount} soft warning${warnCount === 1 ? '' : 's'}).`
        : 'All assertions passed.');
    } else {
      console.log('Some assertions FAILED.');
    }

  } catch (err) {
    console.error(`\nFATAL: ${err.message}`);
    exitCode = 1;
  } finally {
    // ------------------------------------------------------------------
    // 9. Cleanup
    // ------------------------------------------------------------------
    if (browser) {
      await browser.close().catch(() => {});
    }
    if (wranglerProc) {
      console.log('Stopping wrangler dev ...');
      try {
        process.kill(-wranglerProc.pid, 'SIGTERM');
      } catch {
        wranglerProc.kill('SIGTERM');
      }
      await new Promise(r => setTimeout(r, 1000));
      try {
        process.kill(-wranglerProc.pid, 'SIGKILL');
      } catch {
        // Already dead -- fine.
      }
    }
    process.exit(exitCode);
  }
})();
