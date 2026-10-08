#!/usr/bin/env node
// The real SPA, local data, and Chrome: no live services or CDN dependencies.
// Optional --state/--intel pin the same public snapshot for before/after runs.
// --html tests a saved shell; --measure-only omits new-behaviour assertions.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const http = require('node:http');
const crypto = require('node:crypto');
const puppeteer = require('puppeteer');
const root = path.resolve(__dirname, '..');
const args = process.argv.slice(2);
const flag = (key, fallback) => args.includes(key) ? args[args.indexOf(key) + 1] : fallback;
const out = path.resolve(flag('--out', '/tmp/node-graph-check'));
const wait = ms => new Promise(r => setTimeout(r, ms));

async function main() {
  fs.mkdirSync(out, { recursive: true });
  const { buildSpaHtml } = await import(path.join(root, 'dashboard/src/html/shell.js'));
  const html = args.includes('--html') ? fs.readFileSync(flag('--html'), 'utf8') : buildSpaHtml();
  const state = args.includes('--state') ? fs.readFileSync(flag('--state'), 'utf8') : JSON.stringify({
    state: { sorry_db: JSON.parse(fs.readFileSync(path.join(root, '.sorry-db'), 'utf8')) },
    events: [], sessions: [], lastSync: 'node-graph-fixture'
  });
  const intel = args.includes('--intel') ? fs.readFileSync(flag('--intel'), 'utf8') : '{}';
  const server = http.createServer((req, res) => {
    const u = new URL(req.url, 'http://localhost');
    res.setHeader('content-type', u.pathname.startsWith('/api/') ? 'application/json' : 'text/html');
    res.end(u.pathname === '/api/state' ? state : u.pathname === '/api/intelligence' ? intel
      : u.pathname.startsWith('/api/') ? '{}' : u.pathname === '/' ? html : '');
  });
  await new Promise(r => server.listen(0, '127.0.0.1', r));
  const base = 'http://127.0.0.1:' + server.address().port;
  const options = { headless: true, args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage', '--disable-gpu', '--use-gl=swiftshader'] };
  const config = puppeteer.default.configuration;
  if (!config.executablePath && config.defaultBrowser === 'chrome' && !config.chrome?.version && !fs.existsSync(puppeteer.executablePath())) {
    options.executablePath = puppeteer.executablePath('chrome');
  }
  let browser;
  const report = { stateSha256: crypto.createHash('sha256').update(state).digest('hex'), cpuSlowdown: 4, checks: [] };
  try {
    browser = await puppeteer.launch(options);
    const page = await browser.newPage();
    await page.evaluateOnNewDocument(() => localStorage.setItem('physproof.welcome.dismissed.v1', '1'));
    const errors = [];
    page.on('pageerror', e => errors.push(e.message));
    await page.setViewport({ width: 1440, height: 900 });
    await page.setRequestInterception(true);
    page.on('request', r => r.url().startsWith(base) || r.url().startsWith('data:')
      ? r.continue() : r.respond({ status: 200, contentType: r.resourceType() === 'stylesheet' ? 'text/css' : 'application/javascript', body: '' }));
    await page.goto(base, { waitUntil: 'domcontentloaded', timeout: 120000 });
    await page.waitForFunction(() => document.querySelectorAll('#graph-svg g[data-id]').length > 100);
    await page.evaluate(() => loadIntelData());
    await wait(600);
    await page.evaluate(() => clearInterval(_pollTimer));
    const cdp = await page.createCDPSession();
    await cdp.send('Emulation.setCPUThrottlingRate', { rate: 4 });
    report.measurement = await page.evaluate(() => {
      const host = document.getElementById('graph-svg');
      const m = { nodes: NODES.length, elements: host.querySelectorAll('*').length };
      const time = fn => { const a = []; for (let i = 0; i < 5; i++) { const t = performance.now(); fn(i); host.getBoundingClientRect(); a.push(performance.now() - t); } return a; };
      m.renderMs = time(() => renderGraph());
      m.selectionMs = time(i => { selectedNode = NODES[i + 5]; updateSelection(); });
      const observer = new MutationObserver(() => {});
      observer.observe(host, { attributes: true, subtree: true, childList: true });
      selectedNode = NODES[14]; updateSelection();
      m.selectionMutations = observer.takeRecords().length;
      const svg = host.querySelector('svg');
      m.filterMs = time(() => toggleGraphFilter('hideProved'));
      m.filterReplacedSvg = svg !== host.querySelector('svg');
      observer.disconnect();
      GRAPH_FILTERS.hideProved = false; selectedNode = null; renderGraph();
      return m;
    });
    await cdp.send('Emulation.setCPUThrottlingRate', { rate: 1 });
    async function check(name, fn) {
      const value = await page.evaluate(fn);
      assert.equal(value, true, name + ': ' + JSON.stringify(value));
      report.checks.push(name); console.log('PASS:', name);
    }
    if (!args.includes('--measure-only')) {
      await check('Offscreen cards are culled; positions and accessible list size remain complete', () => {
        const r = currentGraphRuntime();
        const visible = r.nodes.filter(n => n.el.style.display !== 'none').length;
        return visible > 0 && visible < r.nodes.length / 2 && r.nodes.length === NODES.length
          && r.nodes.every((n, i) => +n.el.getAttribute('aria-posinset') === i + 1 && +n.el.getAttribute('aria-setsize') === r.nodes.length);
      });
      await check('Static mode stops SMIL and spinner timers', () => !GRAPH_MOTION && currentGraphRuntime().svg.animationsPaused() && !window._nodeSpinnerTimer);
      await check('All filters keep SVG identity and viewport; filtering still matches data', () => {
        const svg = currentGraphRuntime().svg, vb = svg.getAttribute('viewBox');
        for (const key of ['hideProved', 'onlyFrontier', 'axiomOnly']) {
          toggleGraphFilter(key);
          for (const entry of currentGraphRuntime().nodes) {
            if (entry.el.style.display === 'none') continue;
            const n = NODE_MAP[entry.id];
            const allowed = key === 'hideProved' ? !(n.status === 'done' && !n.sorry)
              : key === 'onlyFrontier' ? !!(n.isFrontier || ['open', 'stuck', 'ready'].includes(n.status)) : n.axiom_count > 0;
            if ((entry.el.style.pointerEvents !== 'none') !== allowed) return false;
          }
          toggleGraphFilter(key);
        }
        return currentGraphRuntime().svg === svg && svg.getAttribute('viewBox') === vb;
      });
      await check('Filters defer all style writes on culled cards', () => {
        const r = currentGraphRuntime();
        const hidden = new Set(r.nodes.filter(n => n.el.style.display === 'none').map(n => n.el));
        const observer = new MutationObserver(() => {});
        observer.observe(r.svg, { attributes: true, subtree: true });
        // Exercise several changes before reveal: only the newest state matters.
        toggleGraphFilter('hideProved'); toggleGraphFilter('hideProved');
        toggleGraphFilter('axiomOnly');
        const records = observer.takeRecords(); observer.disconnect();
        r.svg.focus();
        return hidden.size > 0 && !records.some(record => hidden.has(record.target));
      });
      await page.keyboard.press('End');
      await wait(100);
      await check('Keyboard reveal applies the latest deferred filter before painting', () => {
        const r = currentGraphRuntime(), n = r.nodes.at(-1), allowed = NODE_MAP[n.id].axiom_count > 0;
        const ok = document.activeElement === n.el && n.el.style.display !== 'none'
          && getComputedStyle(n.el).opacity === (allowed ? '1' : '0.12')
          && (n.el.style.pointerEvents !== 'none') === allowed;
        toggleGraphFilter('axiomOnly');
        return ok;
      });
      await page.keyboard.press('Home');
      await wait(100);
      await check('Selection defers hidden opacity writes without losing selected state', () => {
        const r = currentGraphRuntime();
        const hidden = new Set(r.nodes.filter(n => n.el.style.display === 'none').map(n => n.el));
        const observer = new MutationObserver(() => {});
        observer.observe(r.svg, { attributes: true, subtree: true });
        selectedNode = NODES[7]; updateSelection();
        const records = observer.takeRecords(); observer.disconnect();
        return !records.some(record => hidden.has(record.target) && record.attributeName === 'opacity')
          && r.nodes.every(n => n.el.getAttribute('aria-selected') === String(n.id === selectedNode.id));
      });
      await check('Repeated selection makes no graph DOM writes', () => {
        selectedNode = NODES[7]; updateSelection();
        const observer = new MutationObserver(() => {});
        observer.observe(currentGraphRuntime().svg, { attributes: true, subtree: true, childList: true });
        updateSelection(); const count = observer.takeRecords().length; observer.disconnect();
        return count === 0;
      });
      await check('Colour-mode selection styles the card and preserves its corner chip', () => {
        setGraphColorMode('kind');
        const entry = currentGraphRuntime().nodes.find(n => NODE_MAP[n.id].status !== 'done' && getNodeStyle(NODE_MAP[n.id], true).modeColor);
        if (!entry) return 'fixture lacks a suitable node';
        const chip = entry.el.querySelector('rect:not(.graph-node-body)'), fill = chip.style.fill;
        selectedNode = NODE_MAP[entry.id]; updateSelection();
        const style = getNodeStyle(selectedNode, true);
        const ok = entry.body.style.stroke === style.stroke && entry.body.style.strokeWidth === String(style.strokeW) && chip.style.fill === fill;
        setGraphColorMode('status'); return ok;
      });
      await page.evaluate(() => currentGraphRuntime().svg.focus());
      await page.keyboard.press('End');
      await wait(100);
      await check('End reveals, scrolls to, and focuses the final node', () => {
        const r = currentGraphRuntime(), n = r.nodes.at(-1), box = n.el.getBoundingClientRect();
        return document.activeElement === n.el && n.el.style.display !== 'none' && selectedNode.id === n.id
          && box.bottom > 0 && box.top < innerHeight;
      });
      await page.keyboard.press('Home');
      await wait(100);
      await check('Home returns to the first node without losing the graph', () => {
        const r = currentGraphRuntime(); return document.activeElement === r.nodes[0].el && r.nodes[0].el.style.display !== 'none';
      });
      await page.keyboard.press('End');
      await wait(100);
      // A data refresh rebuilds the SVG while retaining the lower scroll position.
      await page.evaluate(() => { renderGraph(); currentGraphRuntime().svg.focus(); });
      await page.keyboard.press('Home');
      await wait(100);
      await check('Home reveals the first card after a graph refresh at the bottom', () => {
        const r = currentGraphRuntime(), n = r.nodes[0], box = n.el.getBoundingClientRect();
        return document.activeElement === n.el && n.el.style.display !== 'none' && selectedNode.id === n.id
          && box.bottom > 0 && box.top < innerHeight;
      });
      await check('Scroll reveals lower cards and culls the old viewport', async () => {
        const r = currentGraphRuntime(), wrap = r.root.closest('.graph-wrap');
        const firstVisible = r.nodes.filter(n => n.el.style.display !== 'none').map(n => n.id);
        wrap.scrollTop = wrap.scrollHeight;
        await new Promise(requestAnimationFrame); await new Promise(requestAnimationFrame);
        const now = r.nodes.filter(n => n.el.style.display !== 'none');
        const changed = now.some(n => !firstVisible.includes(n.id)) && r.nodes.some(n => firstVisible.includes(n.id) && n.el.style.display === 'none');
        const restored = now.every(n => n.el.style.opacity === '' && n.el.style.pointerEvents === '');
        wrap.scrollTop = 0;
        await new Promise(requestAnimationFrame); await new Promise(requestAnimationFrame);
        return changed && restored && now.length < r.nodes.length / 2;
      });
      await check('Motion toggles preserve SVG and viewport', () => {
        const s = currentGraphRuntime().svg, vb = s.getAttribute('viewBox'); toggleGraphMotion();
        const moving = !s.animationsPaused(); toggleGraphMotion();
        return moving && s.animationsPaused() && currentGraphRuntime().svg === s && vb === s.getAttribute('viewBox');
      });
      await page.emulateMediaFeatures([{ name: 'prefers-reduced-motion', value: 'reduce' }]);
      await wait(80);
      await check('Reduced motion wins over the saved motion setting', () => { toggleGraphMotion(); return currentGraphRuntime().svg.animationsPaused(); });
      await page.emulateMediaFeatures([{ name: 'prefers-reduced-motion', value: 'no-preference' }]);
      await wait(80);
      await check('Hidden/visible round trip keeps Motion off paused', () => {
        toggleGraphMotion();
        Object.defineProperty(document, 'hidden', { configurable: true, value: true }); document.dispatchEvent(new Event('visibilitychange'));
        const paused = currentGraphRuntime().svg.animationsPaused();
        delete document.hidden; document.dispatchEvent(new Event('visibilitychange')); clearInterval(_pollTimer);
        return paused && currentGraphRuntime().svg.animationsPaused();
      });
      await check('Search focus preserves the SVG', () => {
        const s = currentGraphRuntime().svg; focusNode(NODES[4].id);
        return s === currentGraphRuntime().svg && selectedNode.id === NODES[4].id;
      });
      await check('A pointer selection renders its inspector only once', () => {
        const r = currentGraphRuntime(), original = renderDetail;
        let calls = 0;
        renderDetail = function() { calls++; return original(); };
        const n = r.nodes.find(n => n.el.style.display !== 'none');
        n.el.dispatchEvent(new MouseEvent('click', { bubbles: true }));
        renderDetail = original;
        return calls === 1 && selectedNode.id === n.id;
      });
      await page.screenshot({ path: path.join(out, 'desktop.png') });
      await page.setViewport({ width: 390, height: 844 }); await wait(350);
      await check('Phone list releases graph runtime and timers', () => { setGraphMode('list'); return !currentGraphRuntime() && !window._nodeSpinnerTimer; });
      await page.evaluate(() => setGraphMode('svg')); await wait(100);
      await check('Touch pinch changes the graph once per frame, leaving control icons alone', async () => {
        const svg = currentGraphRuntime().svg;
        const icon = document.querySelector('.graph-controls svg'), iconBox = icon && icon.getAttribute('viewBox');
        const box = svg.getAttribute('viewBox'), r = svg.getBoundingClientRect();
        const emit = (type, gap) => svg.dispatchEvent(new TouchEvent(type, { bubbles: true, cancelable: true,
          touches: [new Touch({ identifier: 1, target: svg, clientX: r.left + 60, clientY: r.top + 80 }),
            new Touch({ identifier: 2, target: svg, clientX: r.left + 60 + gap, clientY: r.top + 80 })] }));
        const observer = new MutationObserver(() => {}); observer.observe(svg, { attributes: true, attributeFilter: ['viewBox'] });
        emit('touchstart', 50); for (let i = 0; i < 25; i++) emit('touchmove', 60 + i);
        const syncWrites = observer.takeRecords().length;
        let writes = 0; observer.disconnect();
        const frameObserver = new MutationObserver(records => { writes += records.length; });
        frameObserver.observe(svg, { attributes: true, attributeFilter: ['viewBox'] });
        await new Promise(requestAnimationFrame); await new Promise(requestAnimationFrame); frameObserver.disconnect();
        svg.dispatchEvent(new TouchEvent('touchend', { bubbles: true, touches: [] }));
        return syncWrites === 0 && writes === 1 && svg.getAttribute('viewBox') !== box && (!icon || icon.getAttribute('viewBox') === iconBox);
      });
      await check('Pinch viewport survives filter and motion changes', () => {
        const s = currentGraphRuntime().svg, box = s.getAttribute('viewBox');
        toggleGraphFilter('hideProved'); toggleGraphFilter('hideProved'); toggleGraphMotion(); toggleGraphMotion();
        return s === currentGraphRuntime().svg && box === s.getAttribute('viewBox');
      });
      await check('All lenses rebuild their own runtime without missing cards', () => {
        for (const lens of ['track', 'layer', 'pillar', 'cluster', 'frontier', 'phase']) {
          setGraphLens(lens);
          const r = currentGraphRuntime();
          if (!r || r.nodes.length !== NODES.filter(n => _bandKeyForLens(lens, n) >= 0).length || !r.nodes.some(n => n.el.style.display !== 'none')) return lens;
        }
        return true;
      });
      await page.screenshot({ path: path.join(out, 'phone.png') });
      await check('Leaving the graph disposes runtime, observers and spinner', () => {
        navigateTo('sorrys'); return !currentGraphRuntime() && _graphRuntime === null && !window._nodeSpinnerTimer;
      });
      assert.deepEqual(errors, [], 'no uncaught browser errors');
      report.checks.push('No uncaught browser errors');
    }
    report.errors = errors;
    fs.writeFileSync(path.join(out, 'report.json'), JSON.stringify(report, null, 2));
    console.log(JSON.stringify(report, null, 2));
  } finally { if (browser) await browser.close(); await new Promise(r => server.close(r)); }
}
main().catch(e => { console.error(e); process.exitCode = 1; });
