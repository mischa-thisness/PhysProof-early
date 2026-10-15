#!/usr/bin/env node
// Real dashboard rendering and controls. Local mode supplies the generated
// report and source bytes; --url uses the published API without intercepting it.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { spawn } = require('node:child_process');
const puppeteer = require('puppeteer');
const root = path.resolve(__dirname, '..');
const args = process.argv.slice(2);
const idx = args.indexOf('--url');
const live = idx !== -1;
const base = live ? args[idx + 1] : 'http://localhost:18789';
const report = JSON.parse(fs.readFileSync(path.join(root, '.progress-observatory.json')));
const shotDir = process.env.PROGRESS_SCREENSHOT_DIR || '/tmp/physproof-progress-browser';
fs.mkdirSync(shotDir, { recursive: true });
let mode = 'normal', calls = 0;
async function ready(url) {
  for (let n = 0; n < 60; n++) {
    try { if ((await fetch(url)).ok) return; } catch {}
    await new Promise(r => setTimeout(r, 500));
  }
  throw new Error('Dashboard server did not start');
}
async function main() {
  let worker, browser, page;
  const errors = [];
  try {
    if (!live) {
      worker = spawn(process.execPath, [path.join(root, 'dashboard/node_modules/wrangler/bin/wrangler.js'), 'dev', '--port', '18789'], { cwd: path.join(root, 'dashboard'), stdio: 'ignore', detached: true });
      await ready(base + '/progress');
    }
    const launch = { headless: true, args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage', '--disable-gpu', '--use-gl=swiftshader'] };
    const config = puppeteer.default.configuration;
    if (!config.executablePath && config.defaultBrowser === 'chrome' && !config.chrome?.version && !fs.existsSync(puppeteer.executablePath())) {
      launch.executablePath = puppeteer.executablePath('chrome');
    }
    browser = await puppeteer.launch(launch);
    page = await browser.newPage();
    page.on('pageerror', e => errors.push(e.stack || e.message));
    await page.setViewport({ width: 1440, height: 1000 });
    await page.setRequestInterception(true);
    page.on('request', async req => {
      try {
        const url = new URL(req.url());
        if (url.origin !== new URL(base).origin && !['data:', 'blob:'].includes(url.protocol)) {
          // Fail the optional syntax CDN explicitly so the real plain-source
          // fallback renders; an empty cross-origin module can remain pending.
          if (url.pathname.includes('shiki')) return req.abort();
          if (req.resourceType() === 'script') return req.respond({ contentType: 'application/javascript', body: '' });
          if (req.resourceType() === 'stylesheet') return req.respond({ contentType: 'text/css', body: '' });
          return req.abort();
        }
        if (!live && url.pathname === '/api/progress') {
          calls++;
          if (mode === 'failed') return req.respond({ status: 503, contentType: 'application/json', body: '{"status":"unavailable"}' });
          const fixture = structuredClone(report);
          if (mode === 'unknown') {
            fixture.reuse = { status: 'unavailable', items: [], limits: ['Compiler evidence missing.'] };
            fixture.landmarks.items[0].assumption_count = null;
            fixture.landmarks.items[0].kernel_pure = null;
            fixture.landmarks.items[0].status = 'unknown';
          }
          if (mode === 'empty') for (const key of ['dividends', 'landmarks', 'scope_gains', 'reuse', 'frontier', 'dead_ends']) fixture[key] = { status: 'available', items: [], limits: [] };
          return req.respond({ contentType: 'application/json', body: JSON.stringify(fixture) });
        }
        if (!live && url.pathname === '/api/file') {
          const file = url.searchParams.get('path');
          if (!file || !/^(PhysProof\.lean|PhysProof\/[\w/]+\.lean)$/.test(file)) throw new Error('Unexpected source path');
          return req.respond({ contentType: 'text/plain', body: fs.readFileSync(path.join(root, file), 'utf8') });
        }
        if (!live && url.pathname === '/api/decl-index') return req.respond({ contentType: 'application/json', body: fs.readFileSync(path.join(root, '.decl-index.json'), 'utf8') });
        if (!live && url.pathname.startsWith('/api/atlas/')) {
          // Exercise the real Atlas client against the published compiler graph.
          const response = await fetch('https://physproof.thisness.us' + url.pathname + url.search);
          return req.respond({ status: response.status, contentType: response.headers.get('content-type') || 'application/octet-stream', body: Buffer.from(await response.arrayBuffer()) });
        }
        if (!live && url.pathname.startsWith('/api/')) return req.respond({ contentType: 'application/json', body: '{}' });
        return req.continue();
      } catch (error) { errors.push('request: ' + error.message); if (!req.isInterceptResolutionHandled()) await req.abort(); }
    });
    async function loaded() { await page.waitForFunction(() => document.querySelectorAll('#progress-observatory .po-card').length > 10, { timeout: 30000 }); }
    await page.goto(base + '/progress', { waitUntil: 'domcontentloaded' });
    await loaded();
    assert.equal(await page.$$eval('.po-section', els => els.length), 6);
    assert.equal(await page.$$eval('[data-progress-evidence]', els => els.length), 4);
    assert.match(await page.$eval('#progress-dividends', el => el.innerText), /newly kernel-pure/);
    // Each detail is opened through the actual native control, including keyboard.
    await page.focus('[data-progress-detail="dividend-0-pure"] summary');
    await page.keyboard.press('Enter');
    assert.equal(await page.$eval('[data-progress-detail="dividend-0-pure"]', el => el.open), true);
    await page.click('[data-progress-detail="landmark-4"] summary');
    assert.match(await page.$eval('[data-progress-detail="landmark-4"]', el => el.innerText), /constructive_yang_mills_existence_axiom/);
    await page.click('[data-progress-detail="reuse-0-0"] summary');
    assert.ok(await page.$eval('[data-progress-detail="reuse-0-0"]', el => el.open && el.querySelectorAll('.po-ref').length > 0));
    await page.click('[data-progress-detail="frontier-snapshot"] summary');
    assert.match(await page.$eval('#progress-frontier', el => el.innerText), /prerequisites|Prerequisites/);
    assert.match(await page.$eval('#progress-dead_ends', el => el.innerText), /limitation|separation/i);
    const source = '#progress-landmarks [data-progress-source]';
    await page.click(source);
    await page.waitForFunction(() => document.querySelector('#lean-file-body')?.innerText.includes('stones_theorem_unconditional'));
    assert.equal(await page.$eval('#lean-file-modal', el => getComputedStyle(el).display !== 'none'), true);
    await page.keyboard.press('Escape');
    await page.goto(base + '/progress', { waitUntil: 'domcontentloaded' });
    await loaded();
    // Explainer belongs only to overflow navigation.
    const headerLinks = await page.$$eval('.pp-header-nav > a', els => els.map(el => ({ text: el.textContent, href: el.getAttribute('href') })));
    assert.ok(!headerLinks.some(x => /explainer/i.test(x.text) || x.href?.includes('spectral-gap')));
    assert.ok(!headerLinks.some(x => x.href === '/progress'), 'Progress is reached from Live and overflow navigation');
    await page.click('#nav-more-btn');
    const explainer = await page.$('#nav-more-popover a[href="/explain/spectral-gap"]');
    assert.ok(explainer, 'Explainer remains in More');
    assert.ok(await explainer.evaluate(el => el.getBoundingClientRect().height > 0 && getComputedStyle(el).visibility !== 'hidden'));
    await page.keyboard.press('Escape');
    // Both themes, narrowest supported phone width and desktop, no horizontal loss.
    for (const width of [320, 390, 1440]) for (const theme of ['dark', 'light']) {
      await page.setViewport({ width, height: width < 600 ? 900 : 1000 });
      await page.evaluate(theme => document.documentElement.setAttribute('data-theme', theme), theme);
      await page.$eval('#content', el => { el.scrollTop = 0; });
      const dims = await page.evaluate(() => {
        const el = document.getElementById('progress-observatory');
        const box = el.getBoundingClientRect();
        return { left: box.left, right: box.right, scroll: el.scrollWidth, client: el.clientWidth, viewport: innerWidth, font: parseFloat(getComputedStyle(el).fontSize) };
      });
      assert.ok(dims.left >= -1 && dims.right <= width + 1 && dims.scroll <= dims.client + 1, `overflow at ${width}/${theme}: ${JSON.stringify(dims)}`);
      assert.ok(dims.font >= 14, 'phone body font floor');
      await page.screenshot({ path: path.join(shotDir, `progress-${width}-${theme}.png`) });
      if (width === 320 && theme === 'light') {
        await page.locator('#tab-more-toggle').click();
        const phoneExplainer = await page.$('#tab-more-menu a[href="/explain/spectral-gap"]');
        assert.ok(phoneExplainer, 'phone More includes Explainer');
        await phoneExplainer.evaluate(el => el.scrollIntoView({ block: 'center' }));
        assert.ok(await phoneExplainer.evaluate(el => {
          const box = el.getBoundingClientRect();
          return box.width > 0 && box.top >= 0 && box.bottom < innerHeight;
        }), 'phone Explainer is visibly reachable');
        assert.ok(await page.$('#tab-more-menu a[href="/progress"]'), 'phone More includes Progress');
        await page.keyboard.press('Escape');
        assert.equal(await page.$('#tab-more-menu'), null);
      }
    }
    await page.emulateMediaFeatures([{ name: 'prefers-reduced-motion', value: 'reduce' }]);
    assert.equal(await page.$eval('.pp-observatory', el => getComputedStyle(el).animationName), 'none');
    await page.setViewport({ width: 1440, height: 1000 });
    if (!live) {
      mode = 'failed';
      await page.click('[data-progress-refresh]');
      await page.waitForSelector('.po-alert');
      assert.match(await page.$eval('.po-alert', el => el.innerText), /previous snapshot|not current verification/);
      mode = 'unknown';
      await page.click('[data-progress-refresh]');
      await page.waitForFunction(() => document.querySelector('#progress-reuse').innerText.includes('Compiler evidence missing.'));
      assert.match(await page.$eval('#progress-landmarks .po-assumption-total', el => el.innerText), /Unknown/);
      mode = 'empty';
      await page.click('[data-progress-refresh]');
      await page.waitForFunction(() => document.querySelector('#progress-dividends').innerText.includes('No retirement comparisons'));
      mode = 'normal';
      await page.click('[data-progress-refresh]');
      await loaded();
      assert.ok(calls < 12, 'no recursive refetch loop');
    }
    // The destination must show a real selected declaration, not just a changed URL.
    await page.click('#progress-landmarks .po-atlas');
    await page.waitForFunction(() => document.querySelector('#atlas-inspect')?.innerText.includes('stones_theorem_unconditional'), { timeout: 45000 });
    assert.match(page.url(), /focus=d%3APhysProof.stones_theorem_unconditional/);
    await page.screenshot({ path: path.join(shotDir, 'progress-atlas-focus.png') });
    await page.goBack({ waitUntil: 'domcontentloaded' });
    await loaded();
    assert.equal(new URL(page.url()).pathname, '/progress');
    assert.deepEqual(errors, [], 'no uncaught client errors');
    console.log(`PASS Progress browser (${live ? 'published API' : 'local fixtures'}): six panels, keyboard details, source viewer, desktop/phone More-only Explainer, 320/390/1440 dark/light, ${live ? '' : 'retry/unknown/empty, '}actual Atlas focus and back navigation`);
  } catch (error) {
    console.error('Client errors:', errors);
    if (page) {
      await page.screenshot({ path: path.join(shotDir, 'failure.png') }).catch(() => {});
      console.error(await page.evaluate(() => ({ url: location.href, text: document.body.innerText.slice(-2000) })).catch(() => 'page unavailable'));
    }
    throw error;
  } finally { if (browser) await browser.close(); if (worker) { try { process.kill(-worker.pid, 'SIGTERM'); } catch {} } }
}
main().catch(error => { console.error(error); process.exitCode = 1; });
