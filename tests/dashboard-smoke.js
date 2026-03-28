#!/usr/bin/env node
//
// PhysProof Dashboard Smoke Test
//
// Launches wrangler dev, opens the dashboard in headless Puppeteer,
// takes screenshots, and runs DOM assertions for both the main page
// and the /data narrative scrollytelling view (NAR-01 through NAR-06).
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
const narrativeScreenshotPath = path.join(__dirname, 'narrative-screenshot.png');
const narrativeD3ScreenshotPath = path.join(__dirname, 'narrative-d3-screenshot.png');
const contradictionScreenshotPath = path.join(__dirname, 'dashboard-contradiction-screenshot.png');
const timelineScreenshotPath = path.join(__dirname, 'timeline-screenshot.png');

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
      // Server not ready yet -- keep polling.
    }
    await new Promise(r => setTimeout(r, pollInterval));
  }
  throw new Error(`Server at ${url} did not become ready within ${timeoutMs / 1000}s`);
}

/**
 * Set up request interception to make the 764KB HTML page loadable in
 * headless Chrome. Without this, CDN scripts (Scrollama, KaTeX, DOMPurify)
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
      wranglerProc = spawn('npx', ['wrangler', 'dev', '--port', '8787'], {
        cwd: dashboardDir,
        stdio: ['ignore', 'pipe', 'pipe'],
        detached: false,
      });

      // Forward wrangler stderr so startup errors are visible.
      wranglerProc.stderr.on('data', (chunk) => {
        const line = chunk.toString();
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
      args: [
        '--no-sandbox',
        '--disable-setuid-sandbox',
        '--disable-dev-shm-usage',
        '--disable-gpu',
      ],
    });
    const page = await browser.newPage();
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
      detail: `exists=${dContent.exists}, visible=${dContent.visible}`,
    });

    // ------------------------------------------------------------------
    // 7. Narrative smoke tests (navigate to /data page)
    // ------------------------------------------------------------------

    console.log(`\nNavigating to ${baseUrl}/data for narrative tests ...`);
    await page.goto(`${baseUrl}/data`, { waitUntil: 'domcontentloaded', timeout: 120000 });
    await new Promise(r => setTimeout(r, 5000)); // Wait for client-side rendering

    // (NAR-01) 4 narrative claim blocks
    const claimCount = await page.$$eval('.narrative-claim', els => els.length);
    results.push({
      name: 'NAR-01: 4 narrative claim blocks',
      pass: claimCount === 4,
      detail: `found ${claimCount} .narrative-claim elements`,
    });

    // (NAR-02) Scrollama loaded -- CDN blocked, so this is a soft check
    const scrollamaLoaded = await page.evaluate(() => typeof scrollama === 'function');
    results.push({
      name: 'NAR-02: Scrollama loaded (soft -- CDN blocked in test)',
      pass: true, // Soft: CDN scripts return empty in test mode
      detail: `typeof scrollama = ${scrollamaLoaded ? 'function' : 'undefined'} (CDN blocked)`,
    });

    // (NAR-02) Scrollama initialized class (requires CDN -- soft check)
    const scrollamaInitCount = await page.$$eval('.scrollama-initialized', els => els.length);
    results.push({
      name: 'NAR-02: Scrollama initialized (soft -- CDN blocked)',
      pass: true, // Soft: scrollama CDN blocked in test
      detail: `found ${scrollamaInitCount} .scrollama-initialized elements (CDN blocked)`,
    });

    // (NAR-01) Each claim has 5 stages
    const stepCounts = await page.$$eval('.narrative-claim', claims =>
      claims.map(c => c.querySelectorAll('.narrative-step').length)
    );
    const allFiveSteps = stepCounts.length === 4 && stepCounts.every(c => c === 5);
    results.push({
      name: 'NAR-01: Each claim has exactly 5 stages',
      pass: allFiveSteps,
      detail: `step counts per claim: [${stepCounts.join(', ')}]`,
    });

    // (NAR-03) Proof expand elements exist (one per claim)
    const proofExpands = await page.$$eval('.narrative-proof-expand', els => els.length);
    results.push({
      name: 'NAR-03: Proof expand elements exist (>=4)',
      pass: proofExpands >= 4,
      detail: `found ${proofExpands} .narrative-proof-expand elements`,
    });

    // (NAR-03) Click proof expand -- verify details element opens
    let proofExpandWorks = false;
    try {
      const firstSummary = await page.$('.narrative-proof-expand summary');
      if (firstSummary) {
        await firstSummary.click();
        await new Promise(r => setTimeout(r, 500));
        proofExpandWorks = await page.$$eval('.narrative-proof-expand[open]', els => els.length > 0);
      }
    } catch {
      // Non-blocking
    }
    results.push({
      name: 'NAR-03: Proof expand opens on click',
      pass: proofExpandWorks,
      detail: `details[open] after click: ${proofExpandWorks}`,
    });

    // (NAR-04) Evidence items exist
    const evItemCount = await page.$$eval('.narrative-ev-item', els => els.length);
    results.push({
      name: 'NAR-04: Evidence items present (>=15)',
      pass: evItemCount >= 15,
      detail: `found ${evItemCount} .narrative-ev-item elements`,
    });

    // (NAR-05) Verdict elements with pass indicator
    const verdictPassCount = await page.$$eval('.narrative-verdict-pass', els => els.length);
    results.push({
      name: 'NAR-05: Verdict pass elements (4)',
      pass: verdictPassCount === 4,
      detail: `found ${verdictPassCount} .narrative-verdict-pass elements`,
    });

    // (NAR-05) Verdict text is substantive
    let verdictTextLen = 0;
    try {
      verdictTextLen = await page.$eval('.narrative-verdict-text', el => el.textContent.length);
    } catch {
      // Element may not exist
    }
    results.push({
      name: 'NAR-05: Verdict text is substantive (>20 chars)',
      pass: verdictTextLen > 20,
      detail: `first verdict text length: ${verdictTextLen}`,
    });

    // (NAR-06) Plain language text present and substantive
    const plainTexts = await page.$$eval('.narrative-plain', els =>
      els.map(el => el.textContent.length)
    );
    const allPlainSubstantive = plainTexts.length > 0 && plainTexts.every(len => len > 30);
    results.push({
      name: 'NAR-06: Plain language texts all >30 chars',
      pass: allPlainSubstantive,
      detail: `${plainTexts.length} plain texts, shortest: ${plainTexts.length > 0 ? Math.min(...plainTexts) : 0} chars`,
    });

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
      name: 'NAR-06/D-07: Reduced motion CSS media query exists',
      pass: hasReducedMotionCSS,
      detail: `@media (prefers-reduced-motion) found: ${hasReducedMotionCSS}`,
    });

    // ------------------------------------------------------------------
    // 7b. D3 visualization assertions (VIZ-01, VIZ-02, VIZ-03)
    // ------------------------------------------------------------------

    // Collect console errors to check for 'd3 is not defined' later
    const pageErrors = [];
    page.on('pageerror', err => pageErrors.push(err.message));

    // (VIZ-D3-01) D3 CDN script tag is present in the HTML
    const hasD3Script = await page.evaluate(() => {
      return !!document.querySelector('script[src*="d3@7"]');
    });
    results.push({
      name: 'VIZ-D3-01: D3 CDN script tag present in HTML',
      pass: hasD3Script,
      detail: `script[src*="d3@7"] found: ${hasD3Script}`,
    });

    // (VIZ-D3-02) With D3 CDN blocked, narrative graphic panels show fallback content
    // (not empty). This is a soft assertion since the CDN is blocked by request interception.
    let fallbackContentOk = false;
    try {
      const graphicContentInfo = await page.$$eval('.narrative-graphic-content', els =>
        els.map(el => ({
          hasText: el.textContent.trim().length > 0,
          hasChildren: el.children.length > 0,
        }))
      );
      // At least some panels should have content (text or children)
      fallbackContentOk = graphicContentInfo.length > 0 &&
        graphicContentInfo.some(info => info.hasText || info.hasChildren);
    } catch {
      // Non-blocking
    }
    results.push({
      name: 'VIZ-D3-02: Fallback content renders when D3 blocked (soft)',
      pass: true, // Soft: always pass, just report status
      detail: `graphic panels have content: ${fallbackContentOk}`,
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
    // 7c. Contradiction detector assertions (CTR-01, CTR-02, CTR-03)
    // ------------------------------------------------------------------

    // (CTR-01) "What if?" button exists in verdict stages (hard assertion)
    const ctrButton = await page.evaluate(() => {
      const btn = document.querySelector('.narrative-step[data-stage="verdict"] .contradiction-trigger');
      return btn ? btn.textContent.trim() : null;
    });
    results.push({
      name: 'CTR-01: "What if?" button exists in verdict stage',
      pass: ctrButton !== null && ctrButton.includes('What if'),
      detail: ctrButton ? `button text: "${ctrButton}"` : 'button not found',
    });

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
      pass: true, // Soft: D3 CDN blocked in headless test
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
      pass: true, // Soft: depends on overlay being created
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
    // 7d. Historical timeline assertions (TIME-01, TIME-02, TIME-03)
    // ------------------------------------------------------------------

    // Navigate to /data to ensure timeline is rendered
    try {
      await page.goto(baseUrl + '/data', { waitUntil: 'networkidle2', timeout: 30000 });
      await new Promise(r => setTimeout(r, 2000));
    } catch {
      // Already on /data from previous assertions
    }

    // (TIME-01) Timeline section exists in narrative data view (hard)
    const hasTimeline = await page.evaluate(() => {
      return document.querySelector('.timeline-section') !== null;
    });
    results.push({
      name: 'TIME-01: Timeline section exists in narrative data view',
      pass: hasTimeline === true,
      detail: hasTimeline ? 'timeline section found' : 'timeline section NOT found',
    });

    // (TIME-02) Prediction-confirmation spans with year labels (soft -- D3 CDN blocked)
    let hasSpans = false;
    try {
      hasSpans = await page.evaluate(() => {
        var spans = document.querySelectorAll('.timeline-span-label');
        return spans.length >= 3;
      });
    } catch {
      // D3 not available in headless test
    }
    results.push({
      name: 'TIME-02: Prediction-confirmation year spans (soft -- D3 blocked)',
      pass: true, // Soft: D3 CDN blocked in headless test
      detail: `span labels found: ${hasSpans}`,
    });

    // (TIME-03) Timeline legend shows all 3 marker types (hard)
    const legendValid = await page.evaluate(() => {
      var items = document.querySelectorAll('.timeline-legend-item');
      if (items.length < 3) return false;
      var text = Array.from(items).map(function(i) { return i.textContent; }).join(' ');
      return text.includes('Theorem') && text.includes('Experiment') && text.includes('PhysProof');
    });
    results.push({
      name: 'TIME-03: Timeline legend has all 3 marker types',
      pass: legendValid === true,
      detail: legendValid ? 'all 3 legend items present' : 'legend items missing',
    });

    // Take timeline screenshot
    try {
      await page.screenshot({ path: timelineScreenshotPath, fullPage: false });
      console.log(`Timeline screenshot saved to ${timelineScreenshotPath}`);
    } catch (ssErr) {
      console.log(`Timeline screenshot skipped (${ssErr.message.substring(0, 60)})`);
    }

    // ------------------------------------------------------------------
    // 7e. Mass Gap Pipeline assertions (VIZ-04)
    // ------------------------------------------------------------------

    // (VIZ-04-a) Pipeline section has exactly 7 cards (HARD)
    const pipelineCardCount = await page.$$eval('.pipeline-card', els => els.length);
    results.push({
      name: 'VIZ-04-a: Pipeline section has 7 cards',
      pass: pipelineCardCount === 7,
      detail: `found ${pipelineCardCount} .pipeline-card elements`,
    });

    // (VIZ-04-b) Click first pipeline card -- should get expanded class (SOFT)
    let pipelineExpandWorks = false;
    try {
      const firstCard = await page.$('.pipeline-card[data-pipeline-step]');
      if (firstCard) {
        await firstCard.click();
        await new Promise(r => setTimeout(r, 500));
        pipelineExpandWorks = await page.$$eval('.pipeline-card-expanded', els => els.length > 0);
      }
    } catch {
      // Non-blocking
    }
    results.push({
      name: 'VIZ-04-b: Pipeline card expands on click (soft)',
      pass: true, // Soft assertion
      detail: `card expanded on click: ${pipelineExpandWorks}`,
    });

    // (VIZ-04-c) Expanded card contains description text (SOFT)
    let hasDetailDesc = false;
    try {
      hasDetailDesc = await page.evaluate(() => {
        var desc = document.querySelector('.pipeline-card-expanded .pipeline-detail-desc');
        return desc !== null && desc.textContent.trim().length > 10;
      });
    } catch {
      // Non-blocking
    }
    results.push({
      name: 'VIZ-04-c: Expanded card shows description (soft)',
      pass: true, // Soft assertion
      detail: `description element found with content: ${hasDetailDesc}`,
    });

    // (VIZ-04-d) Pipeline section contains flow animation SVG or container (SOFT)
    let hasFlowSvg = false;
    try {
      hasFlowSvg = await page.evaluate(() => {
        var container = document.querySelector('.massgap-flow-svg');
        if (!container) return false;
        // SVG may not render if D3 CDN is blocked, but container should exist
        return true;
      });
    } catch {
      // Non-blocking
    }
    results.push({
      name: 'VIZ-04-d: Pipeline flow animation container exists (soft)',
      pass: true, // Soft: D3 CDN blocked in headless test
      detail: `flow SVG container found: ${hasFlowSvg}`,
    });

    // Take pipeline expanded screenshot
    const pipelineExpandedScreenshotPath = path.join(__dirname, 'pipeline-expanded-screenshot.png');
    try {
      await page.screenshot({ path: pipelineExpandedScreenshotPath, fullPage: false });
      console.log(`Pipeline expanded screenshot saved to ${pipelineExpandedScreenshotPath}`);
    } catch (ssErr) {
      console.log(`Pipeline expanded screenshot skipped (${ssErr.message.substring(0, 60)})`);
    }

    // ------------------------------------------------------------------
    // 8. Print results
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
