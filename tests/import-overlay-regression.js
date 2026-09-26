// Exercise the assembled SPA and actual SVG renderer without a server or network.
// Catches the loss of every import edge when buildNodes strips PhysProof/ from
// file paths but the overlay indexes them without restoring the module prefix.
// Usage: node tests/import-overlay-regression.js (self-contained fixture)
//        node tests/import-overlay-regression.js --local (current repo caches)
//        node tests/import-overlay-regression.js state.json intelligence.json
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const puppeteer = require('puppeteer');
const esbuild = require('../dashboard/node_modules/esbuild');

const root = path.resolve(__dirname, '..');
const read = file => JSON.parse(fs.readFileSync(file, 'utf8'));
const localData = process.argv[2] === '--local';
const fixtureNodes = [
  { id: 'target', file: 'PhysProof/Targets/OverlayProbe.lean', label: 'Target', phase: 5, status: 'done' },
  { id: 'middle', file: 'Analysis/OverlayMiddle.lean', label: 'Middle', phase: 1, status: 'done' },
  { id: 'leaf', file: 'PhysProof/Analysis/OverlayLeaf.lean', label: 'Leaf', phase: 1, status: 'done' },
  { id: 'planned_middle', file: 'PhysProof/Analysis/OverlayMiddle.lean', label: 'Future target', phase: 1, status: 'planned' }
];
const fixtureGraph = {
  modules: ['PhysProof.Targets.OverlayProbe', 'PhysProof.Analysis.OverlayMiddle', 'PhysProof.Analysis.OverlayLeaf'],
  edges: [
    { from: 'PhysProof.Targets.OverlayProbe', to: 'PhysProof.Analysis.OverlayMiddle' },
    { from: 'PhysProof.Analysis.OverlayMiddle', to: 'PhysProof.Analysis.OverlayLeaf' },
    { from: 'PhysProof.Targets.OverlayProbe', to: 'PhysProof.Analysis.OverlayMiddle' },
    { from: 'PhysProof.Analysis.Unrepresented', to: 'PhysProof.Analysis.OverlayLeaf' }
  ]
};
const state = !localData && process.argv[2] ? read(process.argv[2]) : {
  state: { sorry_db: localData ? read(path.join(root, '.sorry-db'))
    : { nodes: fixtureNodes, sorrys: [], stats: {} } },
  sessions: [], events: [], history: [], lastSync: 'import-overlay-regression'
};
const intel = process.argv[3] ? read(process.argv[3]) : {
  module_graph: localData ? read(path.join(root, '.module-import-graph.json')) : fixtureGraph
};
const bundled = esbuild.buildSync({
  entryPoints: [path.join(root, 'dashboard/src/html/shell.js')],
  bundle: true, write: false, platform: 'node', format: 'cjs'
});
const context = { module: { exports: {} }, exports: {} };
vm.runInNewContext(bundled.outputFiles[0].text, context);
const html = context.module.exports.buildSpaHtml();

async function render(page, nodes, graph) {
  return page.evaluate(({ nodes, graph }) => {
    // Exercise buildNodes too: production canonicalizes API file paths here.
    if (nodes) { FALLBACK_NODES = []; buildNodes(nodes, []); }
    intelData = { module_graph: graph };
    selectedNode = null;
    GRAPH_OVERLAYS.imports = true;
    renderGraph();
    return {
      nodes: NODES.map(n => ({ id: n.id, file: n.file, status: n.status })),
      edges: Array.from(document.querySelectorAll('.import-edge'), e =>
        e.dataset.impFrom + '>' + e.dataset.impTo).sort(),
      critical: document.querySelectorAll('.import-critical').length,
      spine: _importCritLen,
      error: document.getElementById('graph-svg').textContent.includes('Graph render error')
    };
  }, { nodes, graph });
}

(async () => {
  // The standard launch flags (docs/DASHBOARD-GUIDE.md § Puppeteer): without them
  // headless Chrome 131+ on the Linux builder never finishes navigation and this
  // test times out at 30 s, while the same file passes on macOS (s911 merge).
  const browser = await puppeteer.launch({ headless: true, args: [
    '--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage',
    '--disable-gpu', '--use-gl=swiftshader'] });
  try {
    const page = await browser.newPage();
    await page.setViewport({ width: 1440, height: 1000 });
    const errors = [];
    page.on('pageerror', e => errors.push(e.message));
    await page.setRequestInterception(true);
    page.on('request', req => {
      const url = new URL(req.url());
      if (req.isNavigationRequest())
        return req.respond({ status: 200, contentType: 'text/html', body: html });
      const data = url.pathname === '/api/state' ? state
        : url.pathname === '/api/intelligence' ? intel : {};
      if (url.pathname.startsWith('/api/'))
        return req.respond({ status: 200, contentType: 'application/json', body: JSON.stringify(data) });
      if (req.resourceType() === 'script' || req.resourceType() === 'stylesheet')
        return req.respond({ status: 200, contentType: req.resourceType() === 'script'
          ? 'application/javascript' : 'text/css', body: '' });
      return req.abort();
    });
    await page.goto('http://physproof.test/graph?imp=1', { waitUntil: 'domcontentloaded' });
    await page.waitForFunction(() => typeof NODES !== 'undefined' && NODES.length > 0
      && document.querySelector('#graph-svg svg'));

    const real = await render(page, null, intel.module_graph);
    const fixtureIds = new Set(fixtureNodes.map(n => n.id));
    const missingFiles = real.nodes.filter(n => n.status === 'done' && !fixtureIds.has(n.id)
      && (!n.file || !fs.existsSync(path.join(root, 'PhysProof', n.file.replace(/^PhysProof\//, '')))));
    assert.deepEqual(missingFiles.map(n => n.id), [],
      'completed graph nodes must resolve to current source files: '
      + missingFiles.map(n => n.id + ' (' + n.file + ')').join(', '));
    // Source module representatives take precedence over conceptual future
    // targets. Build the expected map in two separate passes; the fixture
    // below also pins the desired endpoint IDs explicitly.
    const representatives = [
      ...real.nodes.filter(n => n.status === 'planned'),
      ...real.nodes.filter(n => n.status !== 'planned')
    ];
    const byModule = new Map(representatives.filter(n => n.file).map(n => [
      ['PhysProof', ...n.file.replace(/^PhysProof\//, '').split('/')].join('.').replace(/\.lean$/, ''), n.id
    ]));
    const expected = [...new Set(intel.module_graph.edges.flatMap(e => {
      const from = byModule.get(e.from), to = byModule.get(e.to);
      return from && to && from !== to ? [from + '>' + to] : [];
    }))].sort();
    assert.ok(expected.length > 0, 'real dataset must contain drawable import edges');
    console.log(`Dataset: rendered ${real.edges.length}/${expected.length} drawable imports; ${real.critical} critical segments`);
    assert.equal(real.error, false, 'the real graph must render without errors');
    assert.deepEqual(real.edges, expected, 'every represented real import must have one SVG edge');
    assert.ok(real.critical > 0, 'the real Target import spine must be visible');

    // Historical rows cannot establish completion of a current future target.
    // The real .sorry-db retains wrong_statistics_trivial in a deleted file.
    const plannedStatus = await page.evaluate(() => {
      mergeApiData([{ file: 'PhysProof/Physics/QFT/Axioms/SpinStatistics.lean',
        name: 'theorem historical_statistics', status: 'done', provenance: 'missing', sorry_count: 1 }]);
      return NODE_MAP.spin_statistics.status;
    });
    assert.equal(plannedStatus, 'planned', 'historical done rows must not promote planned targets');
    const sourceStatus = await page.evaluate(() => {
      buildNodes([{ id: 'spin_statistics', label: 'Source-provided result', status: 'done', phase: 3,
        file: 'PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean' }], []);
      return NODE_MAP.spin_statistics.status;
    });
    assert.equal(sourceStatus, 'done', 'actual source metadata must supersede a planned fallback');

    const nodes = fixtureNodes;
    const graph = fixtureGraph;
    const synthetic = await render(page, nodes, graph);
    assert.deepEqual(synthetic.edges, ['middle>leaf', 'target>middle'],
      'imports use source middle, not its later planned target; duplicate and unrepresented edges are omitted');
    assert.equal(synthetic.critical, 2, 'both Target spine segments render');
    assert.equal(synthetic.spine, 3, 'Target spine contains all three modules');
    const importLinks = await page.evaluate(() => sec_lean_imports({ n: NODE_MAP.target }));
    assert.ok(importLinks.includes('data-node-id="middle"') && !importLinks.includes('data-node-id="planned_middle"'),
      'the Lean-import inspector navigates to the source module, not its future target');
    const reversed = await render(page, [...nodes].reverse(), graph);
    assert.deepEqual(reversed.edges, ['middle>leaf', 'target>middle'],
      'source modules win regardless of node order');
    const plannedOnly = await render(page, nodes.filter(n => n.id !== 'middle'), graph);
    assert.deepEqual(plannedOnly.edges, ['planned_middle>leaf', 'target>planned_middle'],
      'a planned target remains usable when it is the only representative');
    await page.evaluate(() => { GRAPH_OVERLAYS.imports = false; renderGraph(); });
    assert.equal(await page.$$eval('.import-edge, .import-critical', es => es.length), 0,
      'turning Imports off removes import and critical edges');
    assert.deepEqual(errors, [], 'no uncaught browser errors');
    console.log('PASS: exact import set, current source links, planned/source priority, inspector links, Target spine, duplicate/missing endpoints, toggle off');
  } finally { await browser.close(); }
})().catch(e => { console.error(e.message.split('\n')[0]); process.exitCode = 1; });
