import assert from 'node:assert/strict';
import puppeteer from 'puppeteer';
import { buildSpaHtml } from '../dashboard/src/html/shell.js';
import { graphFileHref } from '../dashboard/src/atlas/ui/inspect.js';

// Exercise the real boot script and fetch/render ordering. Calling the resolver
// directly misses history.replaceState stripping the incoming URL at startup.
const origin = 'https://physproof.test';
const html = buildSpaHtml({});
const nodes = [
  { id: 'permalink_alpha', label: 'Permalink Alpha', file: 'PhysProof/PermalinkFixture/Alpha/Duplicate.lean', phase: 0, status: 'done', sorry: 0 },
  { id: 'permalink_beta', label: 'Permalink Beta', file: 'PhysProof/PermalinkFixture/Beta/Duplicate.lean', phase: 0, status: 'done', sorry: 0 },
];
const missingFile = 'PhysProof/PermalinkFixture/Missing/Duplicate.lean';
const query = '?lens=layer&color=kind&imp=1';
const cases = [
  ...nodes.map(node => ({ name: node.id, href: query + graphFileHref(node.file).slice(1), selected: node.id })),
  { name: 'missing exact file', href: query + graphFileHref(missingFile).slice(1), status: 'missing' },
  { name: 'ambiguous legacy name', href: query + '#node:Duplicate', status: 'ambiguous' },
  { name: 'query-only selection', href: query + '&node=permalink_beta', selected: 'permalink_beta', queryOnly: true },
];
const browser = await puppeteer.launch({ headless: true, args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage', '--disable-gpu', '--use-gl=swiftshader'] });
let passed = 0;
try {
  for (const viewport of [{ width: 1400, height: 900 }, { width: 390, height: 844 }]) {
    for (const test of cases) {
      const page = await browser.newPage();
      await page.setViewport(viewport);
      const errors = [];
      page.on('pageerror', error => errors.push(error.message));
      let revision = 1;
      let apiNodes = nodes;
      let releaseIntel;
      const intelReady = new Promise(resolve => { releaseIntel = resolve; });
      await page.setRequestInterception(true);
      page.on('request', async request => {
        const url = new URL(request.url());
        if (url.origin !== origin) return request.abort();
        if (url.pathname === '/') return request.respond({ status: 200, contentType: 'text/html', body: html });
        if (url.pathname === '/api/state') return request.respond({ status: 200, contentType: 'application/json', body: JSON.stringify({
          state: { git_hash: 'fixture-' + revision, synced_at: '2026-11-02T00:00:0' + revision + 'Z', sorry_db: { stats: {}, sorrys: [], nodes: apiNodes } },
          sessions: [], events: [], history: [], lastSync: '2026-11-02T00:00:0' + revision + 'Z', sessionsSig: 'fixture',
        }) });
        if (url.pathname === '/api/intelligence') {
          await intelReady;
          if (!page.isClosed()) return request.respond({ status: 200, contentType: 'application/json', body: JSON.stringify({ module_graph: { modules: [], edges: [] } }) });
          return;
        }
        return request.respond({ status: 404, contentType: 'application/json', body: '{}' });
      });
      const expectedURL = origin + '/' + test.href;
      async function ready() {
        await page.waitForFunction(() => typeof appData !== 'undefined' && appData && !window._fetchInFlight
          && typeof NODE_MAP !== 'undefined' && NODE_MAP.permalink_alpha && document.getElementById('graph-node-link-notice'));
        // Let layout/focus work scheduled by the render finish before observing.
        await page.evaluate(() => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve))));
      }
      async function check(stage) {
        const state = await page.evaluate(() => ({
          url: location.href, selected: selectedNode && selectedNode.id, file: selectedNode && selectedNode.file,
          lens: GRAPH_LENS, color: GRAPH_COLOR_MODE, imports: GRAPH_OVERLAYS.imports,
          resolution: _graphNodeLinkResolution && _graphNodeLinkResolution.status,
          notice: document.getElementById(_isCompact() ? 'list-node-link-notice' : 'graph-node-link-notice').innerText,
          noticeHeight: document.getElementById(_isCompact() ? 'list-node-link-notice' : 'graph-node-link-notice').getBoundingClientRect().height,
          drawerOpen: document.getElementById('detail-drawer').classList.contains('open'),
          drawerText: document.getElementById('detail-drawer-content').innerText,
          detailText: document.getElementById('detail-panel').innerText,
        }));
        const label = viewport.width + 'px ' + test.name + ' ' + stage;
        assert.equal(state.url, expectedURL, label + ': URL preserved');
        assert.equal(state.lens, 'layer', label + ': lens restored');
        assert.equal(state.color, 'kind', label + ': color restored');
        assert.equal(state.imports, true, label + ': import overlay restored');
        if (test.selected) {
          const node = nodes.find(node => node.id === test.selected);
          assert.equal(state.selected, node.id, label + ': exact selection');
          assert.equal(state.file, node.file.replace(/^PhysProof\//, ''), label + ': exact source file');
          assert.ok(state.detailText.includes(node.label), label + ': detail rendered');
          if (viewport.width === 390 && !test.queryOnly) {
            assert.equal(state.drawerOpen, true, label + ': phone inspector open');
            assert.ok(state.drawerText.includes(node.label), label + ': phone inspector populated');
          }
        } else {
          assert.equal(state.selected, null, label + ': no substitute selection');
          assert.equal(state.resolution, test.status, label + ': exact resolution state');
          assert.match(state.notice, test.status === 'missing' ? /not represented/ : /several curated nodes/, label);
          assert.ok(state.noticeHeight > 0, label + ': notice visible');
          assert.equal(state.drawerOpen, false, label + ': no stale phone inspector');
        }
        assert.deepEqual(errors, [], label + ': no page errors');
        passed++;
        console.log('PASS ' + label);
      }
      try {
        await page.goto(expectedURL, { waitUntil: 'domcontentloaded' });
        await ready();
        await check('fresh navigation');
        releaseIntel();
        await page.waitForFunction(() => typeof intelData !== 'undefined' && intelData);
        await check('after delayed intelligence');
        await page.reload({ waitUntil: 'domcontentloaded' });
        await ready();
        await check('reload');
        if (test.status) {
          // A later publication can change map coverage. Refresh that notice,
          // but do not turn data arriving in the background into navigation.
          apiNodes = test.status === 'ambiguous' ? [nodes[0]]
            : [...nodes, { ...nodes[1], id: 'permalink_new', file: missingFile }];
          revision++;
          await page.evaluate(() => fetchData());
          await ready();
          const refreshed = await page.evaluate(() => ({
            resolution: _graphNodeLinkResolution.status, selected: selectedNode,
            notice: document.getElementById(_isCompact() ? 'list-node-link-notice' : 'graph-node-link-notice').innerText,
            drawerOpen: document.getElementById('detail-drawer').classList.contains('open'),
          }));
          assert.equal(refreshed.resolution, 'found');
          assert.equal(refreshed.notice, '');
          assert.equal(refreshed.selected, null);
          assert.equal(refreshed.drawerOpen, false);
          passed++;
          console.log('PASS ' + viewport.width + 'px ' + test.name + ' publication refresh updates notice without navigation');
        }
        if (viewport.width === 390 && test.selected && !test.queryOnly) {
          await page.click('[aria-label="Close drawer"]');
          revision++;
          await page.evaluate(() => fetchData());
          await ready();
          await page.evaluate(() => loadIntelData(true));
          assert.equal(await page.$eval('#detail-drawer', el => el.classList.contains('open')), false,
            'background state/intelligence refresh must not reopen a dismissed permalink');
          passed++;
          console.log('PASS 390px ' + test.name + ' stays dismissed across state/intelligence refresh');
        }
      } finally {
        releaseIntel();
        await page.close();
      }
    }
  }
  console.log('All ' + passed + ' graph permalink browser checks passed. Query-only selection preserves the existing selection behavior; opening its phone drawer is not asserted.');
} finally {
  await browser.close();
}
