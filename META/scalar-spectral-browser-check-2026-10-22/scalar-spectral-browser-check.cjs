#!/usr/bin/env node
'use strict';
// Actual served data only. This runner never intercepts or substitutes API responses.
// Adapted from META/axiom-main-release-2026-10-22/fifteen-browser-check.cjs.
const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const assert = require('node:assert/strict');
const {execFileSync} = require('node:child_process');

const SCALAR = 'PhysProof/Physics/QFT/FreeField/ScalarField.lean';
const LOCALITY = 'freeScalarField_locality_axiom';
const LOGICAL = ['Classical.choice', 'Quot.sound', 'propext'];
const TARGETS = [
  {name: 'freeScalarField_jointSpectralMeasure_axiom', kind: 'def', file: SCALAR, closure: []},
  {name: 'freeScalarField_spectralCondition_axiom', kind: 'theorem', file: SCALAR, closure: []},
  {name: 'freeScalarField', kind: 'def', file: SCALAR, closure: [LOCALITY]},
];
const sha = bytes => crypto.createHash('sha256').update(bytes).digest('hex');
const sorted = xs => [...new Set(xs)].sort();
function closureName(name) {
  // Lean sometimes prints a private name in full and sometimes its local alias.
  // Retain other namespaces: an unrelated axiom with the same suffix is not locality.
  const n = String(name).replace(/^_private\..*?\.\d+\./, '');
  return n === LOCALITY ? 'PhysProof.' + LOCALITY : n;
}
const normClosure = xs => sorted(xs.map(closureName));
const same = (a, b) => JSON.stringify(a) === JSON.stringify(b);
const matches = (name, short) => name === short || String(name).endsWith('.' + short);
const json = file => JSON.parse(fs.readFileSync(file, 'utf8'));
const relPath = p => typeof p === 'string' && p.length > 0 && !path.isAbsolute(p) &&
  !p.includes('\\') && p.split('/').every(s => s && s !== '.' && s !== '..');

function options(argv, env = process.env) {
  const opts = {root: env.PHYSPROOF_BROWSER_ROOT, url: env.PHYSPROOF_BROWSER_URL,
    revision: env.PHYSPROOF_EXPECTED_SOURCE_REVISION, receipt: env.PHYSPROOF_BUILD_RECEIPT,
    out: env.PHYSPROOF_BROWSER_OUTPUT, publish: env.PHYSPROOF_EXPECTED_PUBLISH_REVISION,
    axioms: '107', extra: null, receiptUrl: null, selfTest: false, help: false};
  const keys = {'--root': 'root', '--url': 'url', '--revision': 'revision', '--receipt': 'receipt',
    '--out': 'out', '--publish-revision': 'publish', '--axioms': 'axioms',
    '--extra-targets': 'extra', '--receipt-url': 'receiptUrl'};
  for (let i = 0; i < argv.length; i++) {
    if (argv[i] === '--self-test') opts.selfTest = true;
    else if (argv[i] === '--help') opts.help = true;
    else {
      assert(keys[argv[i]], 'Unknown argument: ' + argv[i]);
      assert(argv[i + 1] && !argv[i + 1].startsWith('--'), 'Missing value: ' + argv[i]);
      opts[keys[argv[i]]] = argv[++i];
    }
  }
  if (opts.selfTest || opts.help) return opts;
  for (const key of ['root', 'url', 'revision', 'receipt', 'out']) assert(opts[key], 'Required: --' + key);
  assert(/^[a-f0-9]{40}$/.test(opts.revision), 'Expected full 40-character source revision');
  opts.publish ||= opts.revision;
  assert(/^[a-f0-9]{40}$/.test(opts.publish), 'Expected full publication revision');
  assert(relPath(opts.receipt), '--receipt must be repository-relative');
  opts.root = fs.realpathSync(path.resolve(opts.root));
  opts.out = path.resolve(opts.out);
  const u = new URL(opts.url);
  assert(['http:', 'https:'].includes(u.protocol) && !u.username && !u.password &&
    u.pathname === '/' && !u.search && !u.hash, '--url must be an HTTP(S) origin without credentials');
  opts.url = u.origin;
  opts.axioms = Number(opts.axioms);
  assert(Number.isSafeInteger(opts.axioms) && opts.axioms > 0, 'Invalid expected axiom count');
  opts.receiptUrl ||= 'https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/main/item/' +
    opts.receipt.split('/').map(encodeURIComponent).join('/');
  return opts;
}

function validateTargets(extra = []) {
  assert(Array.isArray(extra), 'Extra targets must be a JSON array');
  const targets = [...TARGETS.map(t => ({...t})), ...extra];
  const names = new Set();
  for (const t of targets) {
    assert(typeof t.name === 'string' && /^[A-Za-z_][A-Za-z0-9_]*$/.test(t.name), 'Use a bare declaration name');
    assert(!names.has(t.name), 'Duplicate target: ' + t.name); names.add(t.name);
    assert(['def', 'theorem'].includes(t.kind), 'Unsupported target kind');
    assert(relPath(t.file) && t.file.endsWith('.lean'), 'Invalid target source path');
    assert(Array.isArray(t.closure) && t.closure.every(x => typeof x === 'string'), 'Explicit project closure required');
    assert(!t.closure.some(x => LOGICAL.includes(x)), 'Project closure excludes the three logical axioms');
  }
  return targets;
}

function declarationLine(source, target) {
  const re = new RegExp('^\\s*(?:(?:private|noncomputable|protected)\\s+)*' + target.kind +
    '\\s+' + target.name + '(?=\\s|[:({]|$)');
  const hits = source.split('\n').flatMap((line, i) => re.test(line) ? [i + 1] : []);
  assert.equal(hits.length, 1, 'Expected exactly one ' + target.kind + ' ' + target.name);
  return hits[0];
}

function printedClosures(log, name) {
  return [...log.matchAll(/'([^'\n]+)' depends on axioms:\s*\[([^\]]*)\]/g)]
    .filter(m => matches(m[1], name)).map(m => normClosure(m[2].split(',').map(x => x.trim()).filter(Boolean)));
}

function selfTest() {
  // These are parser/assertion controls, not browser, API, build or publication evidence.
  assert.equal(validateTargets().length, 3);
  assert.throws(() => validateTargets([{...TARGETS[0]}]), /Duplicate/);
  assert.throws(() => validateTargets([{name: 'x', kind: 'theorem', file: '../x.lean', closure: []}]), /path/);
  assert.throws(() => options(['--revision']), /Missing/);
  assert.throws(() => options(['--unknown', 'x']), /Unknown/);
  assert.equal(options(['--self-test'], {}).selfTest, true);
  assert.equal(declarationLine('-- def sample fake\nprivate noncomputable def sample\n : Nat := 0',
    {name: 'sample', kind: 'def'}), 2);
  assert.throws(() => declarationLine('axiom sample : Nat', {name: 'sample', kind: 'def'}));
  assert.throws(() => declarationLine('def sample : Nat := 0\ndef sample : Nat := 1', {name: 'sample', kind: 'def'}));
  const expected = normClosure([...LOGICAL, LOCALITY]);
  const fixture = "'PhysProof.freeScalarField' depends on axioms: [propext,\nClassical.choice, Quot.sound, " +
    '_private.Some.Module.0.PhysProof.' + LOCALITY + ']';
  assert.deepEqual(printedClosures(fixture, 'freeScalarField'), [expected]);
  assert(!same(printedClosures(fixture.replace('Quot.sound', 'sorryAx'), 'freeScalarField')[0], expected));
  assert(!same(normClosure([LOCALITY, 'hidden_extra_axiom']), normClosure([LOCALITY])));
  assert(!same(normClosure(['Other.' + LOCALITY]), normClosure([LOCALITY])));
  assert(matches('PhysProof.' + TARGETS[0].name, TARGETS[0].name));
  assert(!matches('PhysProof.' + TARGETS[0].name + '_old', TARGETS[0].name));
  console.log('PASS structural controls: configuration, target kinds, closure equality, and negative cases.');
  console.log('No browser, network, Lean build, deployment or publication was tested.');
}

async function run(o) {
  fs.mkdirSync(o.out, {recursive: true});
  assert.equal(fs.readdirSync(o.out).length, 0, 'Use an empty output directory; preserve earlier receipts/screenshots');
  const destination = path.join(o.out, 'scalar-spectral-browser-check.json');
  assert(!fs.existsSync(destination), 'Use a new output directory; do not overwrite prior evidence');
  const report = {schema_version: 1, checked_utc: new Date().toISOString(), source_commit: o.revision,
    expected_publish_revision: o.publish, release_root: o.root, origin: o.url, expected_axioms: o.axioms,
    api_interception: false, evidence_grade: 'actual-data browser readback; not a Lean replay',
    assertions: [], targets: [], page_errors: [], console_errors: [], resource_errors: [], requests_failed: []};
  const check = (name, ok, detail) => {
    report.assertions.push({name, ok: Boolean(ok), detail});
    console.log(`${ok ? 'PASS' : 'FAIL'} ${name}`); assert(ok, typeof detail === 'string' ? detail : name);
  };
  const fetchBytes = async route => {
    const response = await fetch(new URL(route, o.url), {signal: AbortSignal.timeout(60000)});
    check('HTTP ' + route, response.ok, {status: response.status, url: response.url});
    return Buffer.from(await response.arrayBuffer());
  };
  let browser;
  try {
    const targets = validateTargets(o.extra ? json(path.resolve(o.extra)) : []);
    const receiptPath = path.join(o.root, o.receipt);
    const receipt = json(receiptPath);
    check('selected receipt is successful, full-build scoped and source-bound', receipt.revision === o.revision &&
      receipt.exit_code === 0 && /\bfull\b/i.test(receipt.scope));
    // Existing authoritative checker is read-only in --check mode; it validates the full input set and log.
    const checked = JSON.parse(execFileSync(process.execPath,
      [path.join(o.root, 'scripts/build-surface-receipt.mjs'), '--check', '--receipt', o.receipt],
      {cwd: o.root, encoding: 'utf8', timeout: 120000}));
    check('authoritative complete-source receipt check passed', checked.verified === true, checked);
    const tree = new Map(execFileSync('git', ['ls-tree', '-rz', o.revision], {cwd: o.root, maxBuffer: 32 * 1024 * 1024})
      .toString().split('\0').filter(Boolean).map(entry => {
        const tab = entry.indexOf('\t'); return [entry.slice(tab + 1), entry.slice(0, tab).split(' ')[2]];
      }));
    const drift = [];
    for (const [file, hash] of Object.entries(receipt.inputs)) {
      const bytes = fs.readFileSync(path.join(o.root, file));
      const blob = crypto.createHash('sha1').update(`blob ${bytes.length}\0`).update(bytes).digest('hex');
      if (sha(bytes) !== hash || tree.get(file) !== blob) drift.push(file);
    }
    check('all receipt input bytes match the exact Git revision', drift.length === 0, {inputs: Object.keys(receipt.inputs).length, drift});
    report.build_receipt = {path: o.receipt, sha256: sha(fs.readFileSync(receiptPath)),
      revision: receipt.revision, checked_at: receipt.checked_at, scope: receipt.scope,
      log_sha256: receipt.log_sha256, inputs: Object.keys(receipt.inputs).length};
    const fullLog = fs.readFileSync(path.join(o.root, receipt.log), 'utf8');
    const closures = printedClosures(fullLog, 'freeScalarField');
    check('full constructor print has exactly locality plus three logical axioms', closures.length > 0 &&
      closures.every(c => same(c, normClosure([...LOGICAL, LOCALITY]))), closures);
    report.constructor_printed_closures = closures;
    const census = json(path.join(o.root, '.axiom-closure-census.json'));
    const pure = new Set(json(path.join(o.root, '.axiom-closure-pure.json')).pure_names);
    for (const t of targets) {
      const entries = Object.entries(census.impure || {}).filter(([n]) => matches(n, t.name));
      const pureHits = [...pure].filter(n => matches(n, t.name));
      const actual = entries.length === 1 ? entries[0][1].axioms : pureHits.length === 1 ? [] : null;
      check(t.name + ' local measured closure is exact', actual !== null &&
        entries.length + pureHits.length === 1 && same(normClosure(actual), normClosure(t.closure)), actual);
    }
    const intel = JSON.parse(await fetchBytes('/api/intelligence'));
    const ledgers = {axioms: intel.axioms};
    if (intel.axiom_stratification?.axioms) ledgers.stratification = intel.axiom_stratification.axioms;
    for (const [label, axioms] of Object.entries(ledgers)) {
      check(label + ' actual axiom count', Array.isArray(axioms) && axioms.length === o.axioms, axioms?.length);
      for (const t of TARGETS.slice(0, 2)) check(label + ' excludes ' + t.name, !axioms.some(a => matches(a.name, t.name)));
      const scalar = axioms.filter(a => a.file === SCALAR);
      check(label + ' Scalar ledger retains exactly locality', scalar.length === 1 && matches(scalar[0].name, LOCALITY), scalar);
    }
    report.actual_ledger = ledgers;
    const state = JSON.parse(await fetchBytes('/api/state?include=')).state;
    check('state reports clean build', state?.build_status === 'clean', state?.build_status);
    check('state publication revision matches expectation', typeof state?.git_hash === 'string' &&
      state.git_hash.length >= 7 && o.publish.startsWith(state.git_hash), state?.git_hash);
    report.state_identity = {git_hash: state.git_hash, build_status: state.build_status, publish: state.sorry_db?.publish};
    const files = new Map();
    for (const t of targets) {
      if (!files.has(t.file)) {
        const local = fs.readFileSync(path.join(o.root, t.file));
        const served = await fetchBytes('/api/file?path=' + encodeURIComponent(t.file));
        check(t.file + ' served source matches checked inputs', sha(local) === receipt.inputs[t.file] && sha(served) === sha(local));
        files.set(t.file, local.toString('utf8'));
      }
      report.targets.push({...t, source_sha256: sha(files.get(t.file)), line: declarationLine(files.get(t.file), t)});
    }
    const expectedAtlas = json(path.join(o.root, '.proof-atlas/manifest.json')).hash;
    const puppeteer = require(path.join(o.root, 'tests/node_modules/puppeteer'));
    const env = {...process.env}; delete env.VK_LOADER_DRIVERS_SELECT; delete env.VK_LOADER_DRIVERS_DISABLE;
    const launch = {headless: true, env, protocolTimeout: 120000,
      args: ['--no-sandbox', '--disable-dev-shm-usage', '--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader']};
    if (!process.env.PUPPETEER_EXECUTABLE_PATH && !fs.existsSync(puppeteer.executablePath()))
      launch.executablePath = puppeteer.executablePath('chrome');
    browser = await puppeteer.launch(launch);
    const page = await browser.newPage(); await page.setViewport({width: 1600, height: 1050});
    page.on('pageerror', e => report.page_errors.push(String(e)));
    page.on('console', m => { if (m.type() === 'error') report.console_errors.push(m.text()); });
    page.on('response', r => { if (r.status() >= 400) report.resource_errors.push({url: r.url(), status: r.status()}); });
    page.on('requestfailed', r => report.requests_failed.push({url: r.url(), failure: r.failure()}));
    await page.goto(o.url, {waitUntil: 'networkidle2', timeout: 120000});
    await page.waitForFunction(n => Array.from(document.querySelectorAll('.pp-stat')).some(e =>
      e.querySelector('.pp-stat-label')?.textContent === 'axioms' &&
      Number(e.querySelector('.pp-stat-value')?.textContent.trim().match(/^\d+/)?.[0]) === n), {timeout: 60000}, o.axioms);
    report.axiom_pill = await page.evaluate(() => Array.from(document.querySelectorAll('.pp-stat'))
      .find(e => e.querySelector('.pp-stat-label')?.textContent === 'axioms').innerText);
    check('visible axiom header matches expected count', new RegExp('\\b' + o.axioms + '\\b').test(report.axiom_pill), report.axiom_pill);
    await page.screenshot({path: path.join(o.out, 'dashboard.png')});
    report.surface_receipt = await page.evaluate(() => surfaceReceipt);
    check('browser selects exact verified build receipt', report.surface_receipt.verified === true &&
      report.surface_receipt.revision === o.revision && report.surface_receipt.checked_at === receipt.checked_at &&
      report.surface_receipt.scope === receipt.scope && report.surface_receipt.receipt === o.receiptUrl, report.surface_receipt);
    await page.evaluate(() => openSurfaceDialog('itfrombit-tooltip'));
    await page.waitForSelector('#itfrombit-tooltip', {visible: true});
    report.surface_dialog = await page.$eval('#itfrombit-content', e => e.innerText);
    check('visible receipt names revision and qualified build scope', report.surface_dialog.includes('Build checked') &&
      report.surface_dialog.includes(o.revision.slice(0, 12)) && report.surface_dialog.includes(receipt.scope), report.surface_dialog);
    await page.screenshot({path: path.join(o.out, 'build-receipt.png')}); await page.click('#itfrombit-close');
    await page.evaluate(() => showStatTip('axioms'));
    await page.waitForFunction(name => document.querySelector('#axiom-ledger-modal-body')?.textContent.includes(name),
      {timeout: 60000}, LOCALITY);
    report.axiom_ledger_text = await page.$eval('#axiom-ledger-modal-body', e => e.textContent);
    check('rendered ledger retains locality and excludes both retirements', report.axiom_ledger_text.includes(LOCALITY) &&
      TARGETS.slice(0, 2).every(t => !report.axiom_ledger_text.includes(t.name)));
    await page.screenshot({path: path.join(o.out, 'axiom-ledger.png')});
    await page.goto(o.url + '/atlas', {waitUntil: 'networkidle2', timeout: 120000});
    await page.waitForFunction(() => window.__atlas?.atlas, {timeout: 60000});
    await page.evaluate(() => window.__atlas.ready);
    report.atlas = await page.evaluate(() => ({hash: window.__atlas.atlas.manifest.hash,
      gl: window.__atlas.debug.gl, errors: window.__atlas.debug.errors, nodes: window.__atlas.atlas.N,
      hasInspector: typeof window.__atlas.debug.focusNode === 'function'}));
    check('actual Atlas has matching manifest and working WebGL2 inspector', report.atlas.hash === expectedAtlas &&
      report.atlas.nodes > 1000 && report.atlas.hasInspector && report.atlas.gl === 'webgl2' && report.atlas.errors.length === 0, report.atlas);
    for (const t of report.targets) {
      const row = await page.evaluate(async name => {
        const a = window.__atlas.atlas;
        const hits = [...a.byName.entries()].filter(([n]) => n === name || n.endsWith('.' + name));
        if (hits.length !== 1) return {hits: hits.length};
        const [fullName, index] = hits[0];
        const detail = await a.detail(a.S.REGN[index]);
        const nd = detail?.nodes?.[String(index)];
        window.__atlas.debug.focusNode(index, {fly: false});
        return {hits: 1, fullName, index, kind: a.S.KIND[index], status: a.S.STAT[index],
          trust: a.S.TRST[index], line: a.S.LINE[index], file: a.moduleFile(a.S.MODL[index]),
          closure: nd?.closure?.map(x => typeof x === 'number' ? a.name(x) : x), signature: nd?.sig};
      }, t.name);
      check(t.name + ' Atlas declaration kind/file/line match', row.hits === 1 &&
        row.kind === (t.kind === 'def' ? 2 : 0) && row.file === t.file && row.line === t.line, row);
      check(t.name + ' actual Atlas closure is exact', Array.isArray(row.closure) &&
        same(normClosure(row.closure), normClosure(t.closure)), row.closure);
      check(t.name + ' Atlas trust is consistent with measured closure', t.closure.length ? row.trust > 0 : row.trust === 0, row);
      if (!t.closure.length) check(t.name + ' Atlas records completed pure declaration', row.status === (t.kind === 'def' ? 10 : 9), row);
      await page.waitForFunction(name => {
        const text = document.querySelector('#atlas-inspect')?.textContent || '';
        return text.includes(name) && text.includes('axiom closure');
      }, {timeout: 30000}, t.name);
      t.atlas = {...row, inspector_text: await page.$eval('#atlas-inspect', e => e.innerText)};
      await page.screenshot({path: path.join(o.out, 'atlas-' + t.name + '.png')});
      await page.evaluate((file, line) => window.PPLeanRefs.open(file, line), t.file, t.line);
      await page.waitForFunction(x => document.querySelector('.lrv-hit')?.textContent.includes(x.kind + ' ' + x.name), {timeout: 30000}, t);
      t.source_viewer_line = await page.$eval('.lrv-hit', e => e.innerText);
      check(t.name + ' source viewer shows exact declaration', t.source_viewer_line.includes(t.kind + ' ' + t.name));
      await page.screenshot({path: path.join(o.out, 'source-' + t.name + '.png')}); await page.click('.lrv-close');
    }
    check('no uncaught browser exceptions', report.page_errors.length === 0, report.page_errors);
    report.resource_error_scope = 'Resource and console errors are retained for triage; required data, viewer and Atlas failures are hard assertions.';
    report.pass = true;
  } catch (error) {
    report.pass = false; report.error = String(error.stack || error); process.exitCode = 1; console.error(report.error);
  } finally {
    if (browser) await browser.close().catch(error => {
      report.pass = false; report.browser_close_error = String(error); process.exitCode = 1;
    });
    report.finished_utc = new Date().toISOString();
    fs.writeFileSync(destination, JSON.stringify(report, null, 2) + '\n', {flag: 'wx'});
  }
}

if (require.main === module) {
  try {
    const o = options(process.argv.slice(2));
    if (o.help) console.log('Usage: node scalar-spectral-browser-check.cjs --root RELEASE_ROOT --url ORIGIN --revision SHA40 --receipt META/.../full-build01-result.json --out NEW_OUTPUT_DIR [--publish-revision SHA40] [--extra-targets JSON] [--axioms 107] [--receipt-url URL]\nUse --self-test for local structural controls only.');
    else if (o.selfTest) selfTest();
    else run(o).catch(e => { console.error(e); process.exitCode = 1; });
  } catch (error) { console.error(error.message); process.exitCode = 1; }
}
module.exports = {options, validateTargets, declarationLine, printedClosures, normClosure, selfTest};
