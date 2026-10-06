import assert from 'node:assert/strict';
import vm from 'node:vm';
import { CLIENT_APP_JS } from '../dashboard/src/html/client-app.js';

// Execute the shipped functions, including template-literal escaping. The DOM
// and charts are peripheral to these tests; the metric/text logic is real.
function functionSource(name) {
  const start = CLIENT_APP_JS.indexOf('\nfunction ' + name + '(');
  assert.ok(start >= 0, 'Production function exists: ' + name);
  const next = CLIENT_APP_JS.slice(start + 1).search(/\n(?:async )?function /);
  return CLIENT_APP_JS.slice(start + 1, next < 0 ? undefined : start + 1 + next);
}
function harness(rows, stats = {}, db = {}) {
  const elements = new Map(['stats-inline', 'validation-modal', 'validation-modal-body'].map(id => [id, { innerHTML: '' }]));
  const context = vm.createContext({
    appData: { state: { sorry_db: { stats: {}, ...db } }, sessions: [] },
    intelData: { experiment_benchmark: { experiments: rows, stats } },
    NODES: [], refData: null, narrativeData: null,
    document: { getElementById: id => elements.get(id) || null },
    esc: x => String(x).replaceAll('&', '&amp;').replaceAll('"', '&quot;').replaceAll('<', '&lt;'),
    relTime: x => x, openModal() {},
    ppHardChipTitle: () => '', ppHardChipInner: () => '', recentProofTrend: () => ({}),
    validationPapers: () => [], validationPaperLinksHtml: () => '',
    vzMicroColsSvg: () => '', vzPrecisionLadderSvg: () => '', vzDecadeColsSvg: () => '',
    vzExperimentRowHtml: () => '', vzBandDotSvg: () => '', vzParseBandStr: () => null,
    // The separate progress rendering/browser suites cover its async evidence
    // lifecycle; this harness isolates the existing header metric semantics.
    renderProgressSummary: () => '', initProgressView() {},
    // Likewise the roadmap link beside it (tests/roadmap-rendering.js).
    renderRoadmapSummary: () => '', rmInstallStyles() {}, rmBindEvents() {},
  });
  for (const name of ['experimentFlagInfo', 'experimentVerdicts', 'experimentFlagSummary', 'renderStats', 'renderValidationModal']) {
    if (CLIENT_APP_JS.includes('\nfunction ' + name + '(')) vm.runInContext(functionSource(name), context);
  }
  return { context, elements, render(name, id) { vm.runInContext(name + '()', context); return elements.get(id).innerHTML; } };
}
const row = (name, source_path) => ({ name, source_path, pass: false, domain: 'other' });
const co = row('co_vibrational_spacing_ratio', 'PhysProof/Validation/COVibrationTest.lean');
const li = row('bbn_lithium7_observed', 'PhysProof/Validation/CosmologyGravity/BBNDeuteriumTest.lean');
const hogan = row('hogan_holographic_noise_prediction', 'PhysProof/Validation/DigitalTest.lean');
const mutants = [row('z_mass_mutant_rejected', 'PhysProof/Validation/MutationTest.lean'), row('alpha_inverse_mutant_rejected', 'PhysProof/Validation/MutationTest.lean')];
let failures = 0;
function test(name, run) { try { run(); console.log('PASS ' + name); } catch (error) { failures++; console.error('FAIL ' + name + ': ' + error.message.split('\n')[0]); } }

test('header accounts for every failing row by its actual provenance', () => {
  const h = harness([co, li, hogan, ...mutants], { total_experiments: 5, pass_count: 0, fail_count: 5 });
  const text = h.render('renderStats', 'stats-inline');
  assert.match(text, /5 flagged/);
  assert.match(text, /2 negative controls/);
  assert.match(text, /1 model mismatch/);
  assert.match(text, /1 refuted prediction/);
  assert.match(text, /1 open tension/);
});
test('each flagged card explains its own source and unknown rows stay unclassified', () => {
  for (const [r, expected] of [[co, /anharmonic/], [hogan, /Holometer/], [li, /primordial lithium/], [mutants[0], /deliberately wrong/]]) {
    const text = harness([r]).render('renderValidationModal', 'validation-modal-body');
    assert.match(text, expected);
    if (r !== li) assert.doesNotMatch(text, /primordial lithium/);
  }
  const text = harness([row('new_mutant_like_name', 'PhysProof/Validation/NewTest.lean')]).render('renderValidationModal', 'validation-modal-body');
  assert.match(text, /flagged comparison/);
  assert.doesNotMatch(text, /falsifier fired|primordial lithium|deliberately wrong/);
});
test('missing verdict metadata does not turn unscored rows into failures', () => {
  const h = harness([{ name: 'unscored', domain: 'other' }, co], { total_experiments: 2 });
  const text = h.render('renderStats', 'stats-inline');
  assert.match(text, /1 flagged/);
  assert.match(text, /1 unscored/);
  assert.doesNotMatch(text, /2 flagged|negative controls/);
});
test('zero failures remain zero when the corpus includes an unscored row', () => {
  const h = harness([{ name: 'unscored' }], { total_experiments: 1, pass_count: 0, fail_count: 0 });
  assert.doesNotMatch(h.render('renderStats', 'stats-inline'), /1 flagged/);
});
test('session odometer is distinct from journal count and survives omitted journals', () => {
  const h = harness([], {}, { session: 910 });
  const text = h.render('renderStats', 'stats-inline');
  assert.match(text, /latest session #910/);
  assert.doesNotMatch(text, /910 work sessions|honest proofs\/session/);
});
test('activity events cannot make old metric data look freshly synchronized', () => {
  const h = harness([], {});
  h.context.appData.lastSync = '2026-09-19T00:00:00Z';
  h.context.appData.lastActivity = '2026-09-22T00:00:00Z';
  assert.match(h.render('renderStats', 'stats-inline'), /⧖ 2026-09-19T00:00:00Z/);
});
if (failures) process.exitCode = 1;
