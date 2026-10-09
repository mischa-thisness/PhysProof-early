#!/usr/bin/env node
// Semantic rendering controls. Browser layout/navigation is covered by the root harness.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const modulePath = path.join(__dirname, '../dashboard/src/html/progress.js');
const reference = { name: 'PhysProof.Stone.generator', file: 'PhysProof/Analysis/Stone.lean', line: 42 };
const panel = items => ({ status: 'available', items, limits: [] });
const fixture = () => ({
  schema_version: 1, generated_at: '2026-10-04T12:00:00Z', source_revision: 'abcdef123456',
  evidence: Object.fromEntries(['source', 'build', 'replay', 'publication'].map(key =>
    [key, { status: key === 'replay' ? 'stale' : 'available', revision: key === 'replay' ? '0123456789ab' : 'abcdef123456', recorded_at: '2026-10-04T12:00:00Z', detail: key + ' evidence' }])),
  dividends: panel([{ id: 'stone', label: 'Stone correspondence', status: 'available',
    before_revision: '0123456789ab', after_revision: 'abcdef123456',
    retired_axioms: [reference], newly_pure: [{ ...reference, promotion_kind: 'existing_theorem' }],
    reduced_assumptions: [], introduced: [], removed: [{ ...reference, name: 'RemovedDeclaration' }], regressions: [],
    cohort: { matched: 7, before: 8, after: 7 }, limits: ['Common named inventory only.'] }]),
  landmarks: panel([{ id: 'stone', label: 'Stone', declaration: reference, status: 'kernel_pure',
    kernel_pure: true, assumptions: [], assumption_count: 0, limits: [] },
    { id: 'clay', label: 'Yang–Mills', declaration: reference, status: 'assumptions_remaining', kernel_pure: false,
      assumptions: [{ name: 'mass_gap_axiom', category: 'mathematical_debt', reference }], assumption_count: 1, limits: [] }]),
  scope_gains: panel([{ id: 'domain', label: 'Full generator domain', status: 'verified', before: 'Bounded operator', after: 'Unbounded operator with exact domain', source: reference, limits: [] }]),
  reuse: panel([{ declaration: reference, consumer_count: 3, status: 'available', domains: [{ name: 'Analysis', consumers: [reference] }], limits: ['Direct compiler-use edges.'] }]),
  frontier: { ...panel([{ id: 'next', label: 'Next proof', target: reference, prerequisites: [{ ...reference, status: 'kernel_pure' }], cleared_count: 1, remaining_count: 0, unknown_count: 0, limits: [] }]),
    movement: { status: 'unavailable', items: [], newly_exposed: [], limits: ['No comparable baseline.'] } },
  dead_ends: panel([{ id: 'sample', label: 'Point sampling fails', status: 'kernel_refuted', verification_status: 'verified', witness: reference, retired_target: 'point_sample_converges', lesson: 'Point values do not determine an integral.', limits: ['This refutes a sampling rule, not all integration.'] }]),
  methodology: { kernel_pure: 'Kernel-pure does not certify scientific correctness.', frontier: 'Recorded prerequisites do not establish proof feasibility.' }
});

async function main() {
  const src = fs.readFileSync(modulePath, 'utf8');
  const mod = await import('data:text/javascript;base64,' + Buffer.from(src).toString('base64'));
  assert.equal(typeof mod.PROGRESS_JS, 'string');
  assert.equal(typeof mod.PROGRESS_CSS, 'string');
  const script = new vm.Script(mod.PROGRESS_JS, { filename: 'progress-client.js' });
  const context = vm.createContext({ console, URL, AbortController, setTimeout, clearTimeout });
  script.runInContext(context);
  const render = value => context.renderProgress(value);
  const data = fixture();
  const html = render(data);
  for (const name of ['Proof dividend', 'Remaining assumptions', 'Mathematical scope', 'Reuse', 'Frontier', 'Dead ends']) {
    assert.ok(html.includes(name), 'section missing: ' + name);
  }
  assert.equal((html.match(/data-progress-evidence=/g) || []).length, 4, 'four distinct revision receipts');
  assert.ok(html.indexOf('class="po-jumps"') < html.indexOf('class="po-evidence"'), 'progress summary precedes verification receipts');
  for (const key of ['source', 'build', 'replay', 'publication']) {
    assert.ok(html.includes('data-progress-detail="evidence-' + key + '"><summary>Evidence details</summary>'), 'receipt details are collapsed but keyboard-accessible');
  }
  const fullRevision = '0123456789abcdef0123456789abcdef01234567';
  const compact = fixture();
  compact.evidence.source.revision = fullRevision;
  const compactHTML = render(compact);
  assert.ok(compactHTML.includes('title="' + fullRevision + '"'));
  assert.ok(compactHTML.includes('aria-label="View commit ' + fullRevision + '"'));
  assert.ok(compactHTML.includes('<code>' + fullRevision.slice(0, 12) + '</code>'));
  assert.ok(!compactHTML.includes('<code>' + fullRevision + '</code>'), 'full hashes do not occupy visible receipt space');
  assert.ok(html.includes('0123456789ab'), 'stale replay keeps its own revision');
  assert.ok(html.includes('RemovedDeclaration'), 'removed declarations are disclosed');
  assert.ok(html.includes('No comparable baseline.'), 'snapshot cannot masquerade as movement');
  assert.ok(html.includes('mathematical debt') || html.includes('Mathematical debt'));
  assert.ok(html.includes('Unbounded operator with exact domain'));
  assert.ok(html.includes('/atlas?focus=d%3APhysProof.Stone.generator'), 'Atlas selects a declaration');
  assert.ok(html.includes('data-progress-source'), 'current source uses the source viewer');
  assert.ok(html.includes('scientific correctness'));
  assert.ok(html.includes('proof feasibility'));
  const summaries = fixture();
  summaries.dividends.items[0].session = 914;
  summaries.dividends.items[0].newly_pure.push({ ...reference, name: 'AnotherPureDeclaration' });
  summaries.dividends.items.unshift({ ...summaries.dividends.items[0], session: 900, label: 'Older milestone', newly_pure: [] });
  const latestSummary = context.renderProgressSummary(summaries);
  assert.ok(latestSummary.includes('Latest reviewed: Stone correspondence'));
  assert.ok(latestSummary.includes('1 assumption retired'));
  assert.ok(latestSummary.includes('2 declarations made kernel-pure'));
  assert.ok(!latestSummary.includes('Older milestone'), 'summary selects one latest named record rather than summing overlaps');

  // s920 C6 (iii): the status line discloses review lag from methodology.
  const lagged = fixture();
  lagged.methodology.annotation_status = 'stale';
  lagged.methodology.review_lag_commits = 63;
  const laggedSummary = context.renderProgressSummary(lagged);
  assert.ok(laggedSummary.includes('Latest reviewed: Stone correspondence'), 'the reviewed record is still named');
  assert.ok(laggedSummary.includes('source changed since this review · 63 commits since review'), 'stale review with its commit lag');
  lagged.methodology.review_lag_commits = 1;
  assert.ok(context.renderProgressSummary(lagged).includes('· 1 commit since review'), 'singular commit');
  lagged.methodology.review_lag_commits = null;
  const noLag = context.renderProgressSummary(lagged);
  assert.ok(noLag.includes('source changed since this review') && !noLag.includes('since review<') && !noLag.includes('commits since review'), 'lag omitted when not measured');
  lagged.dividends.status = 'partial';
  const partialLag = context.renderProgressSummary(lagged);
  assert.ok(partialLag.includes('· partial') && partialLag.includes('source changed since this review'), 'a partial panel does not hide the review lag');
  const unreviewed = fixture();
  unreviewed.methodology.annotation_status = 'unavailable';
  assert.ok(context.renderProgressSummary(unreviewed).includes('· review status unknown'));
  const current = fixture();
  current.methodology.annotation_status = 'available';
  current.methodology.review_lag_commits = 4;
  const currentSummary = context.renderProgressSummary(current);
  assert.ok(!currentSummary.includes('since this review') && !currentSummary.includes('review status unknown'), 'a current review adds no suffix');
  const sessions = fixture();
  sessions.methodology.annotation_status = 'stale';
  sessions.session_activity = {items: [{session_id:'928', title:'Recovered heartbeat loading', outcome:'Cold loads recover.', author:'Codex', recorded_at:'2026-10-09T12:00:00Z', evidence_valid:true}]};
  sessions.session_activity.followups = [{author:'Codex',recorded_at:'2026-10-09T13:00:00Z',summary:'Public readback checked.',evidence_valid:true}];
  assert.match(render(sessions), /Dated update[\s\S]*Public readback checked/);
  assert.match(context.renderProgressSummary(sessions), /Latest recorded: s928/);
  assert.match(context.renderProgressSummary(sessions), /proof review needs updating/);
  assert.match(render(sessions), /<time datetime="2026-10-04T12:00:00Z">/);
  assert.match(render(sessions), /href="\/live\?session=928"/);
  sessions.session_activity.items[0].conflict = true;
  assert.match(render(sessions), /Conflicting accounts/);

  const unknown = fixture();
  unknown.reuse = { status: 'unavailable', items: [], limits: ['Compiler evidence missing.'] };
  unknown.landmarks.items = [{ label: 'Uncensused', declaration: reference, status: 'unknown', assumption_count: null, assumptions: [], kernel_pure: null }];
  const unknownHTML = render(unknown);
  assert.ok(unknownHTML.includes('Compiler evidence missing.'));
  assert.ok(unknownHTML.includes('Unknown'), 'unknown counts remain explicitly unknown');
  assert.ok(!unknownHTML.includes('Uncensused</h3><p>0'), 'unknown is not zero');
  const noData = render(null);
  assert.ok(noData.includes('Loading') || noData.includes('Unavailable'));
  assert.ok(!context.renderProgressSummary(null).includes('0 '), 'summary absence is not a measured zero');

  const hostile = fixture();
  hostile.scope_gains.items[0].label = '<img src=x onerror=alert(1)>';
  hostile.scope_gains.items[0].before = '</script><script>alert(1)</script>';
  hostile.scope_gains.items[0].source = { name: 'unsafe', file: '../private.lean', line: 1, revision: 'javascript:alert(1)' };
  const escaped = render(hostile);
  assert.ok(!escaped.includes('<img src=x'));
  assert.ok(!escaped.includes('</script><script>'));
  assert.ok(!escaped.includes('href="javascript:'));
  assert.ok(!escaped.includes('path=..'));
  assert.ok(escaped.includes('&lt;img'));

  const historical = fixture();
  historical.scope_gains.items[0].source.revision = '0123456789ab';
  assert.ok(render(historical).includes('git.sr.ht/~thisness-us/PhysProof-alpha/tree/0123456789ab/item/PhysProof/Analysis/Stone.lean#L42'));
  assert.ok(mod.PROGRESS_CSS.includes('prefers-reduced-motion'));
  assert.ok(mod.PROGRESS_CSS.includes('.pp-observatory'));
  assert.ok(!mod.PROGRESS_CSS.includes('.pp-progress '), 'legacy progress bars must not be styled');

  const enriched = fixture();
  enriched.dividends.items[0].newly_pure = [{ ...reference, revision: '0123456789ab', current_ref: { ...reference, name: 'PhysProof.Current' }, promotion_kind: 'axiom_to_theorem' }];
  enriched.dividends.items[0].unknown = [{ ...reference, name: 'UnmeasuredDeclaration' }];
  enriched.landmarks.items[0].summary = 'A plain-language landmark description.';
  enriched.landmarks.items[1].assumptions[0].category = 'compiler_trust';
  enriched.scope_gains.items[0].status = 'unknown';
  enriched.scope_gains.items[0].before_source = { ...reference, revision: '0123456789ab' };
  enriched.dead_ends.items.push({ id: 'model', label: 'Model separation example', status: 'model_limitation', verification_status: 'unknown', witness: reference, retired_target: 'A richer claim' });
  enriched.methodology.coverage = { modules_measured: 450, missing_modules: ['PhysProof.Missing'], stale_modules: [], malformed_modules: [], excluded_unresolved_consumers: 7281 };
  enriched.evidence.build.reference = { name: 'Publication receipt', file: 'META/milestone/publication-receipt.json', line: 1 };
  const enrichedHTML = render(enriched);
  assert.ok(enrichedHTML.includes('/atlas?focus=d%3APhysProof.Current'), 'historical beneficiaries select their explicitly recorded current declarations');
  assert.ok(enrichedHTML.includes('Axiom replaced by theorem'));
  assert.ok(enrichedHTML.includes('UnmeasuredDeclaration'));
  assert.ok(enrichedHTML.includes('A plain-language landmark description.'));
  assert.ok(enrichedHTML.includes('compiler trust'), 'backend category remains recognizable');
  assert.match(enrichedHTML, /Full generator domain<\/h3>[\s\S]*?<span class="po-status [^"]*">Unknown/);
  assert.match(enrichedHTML, /Model separation example<\/h3>[\s\S]*?<span class="po-status [^"]*">Unknown/);
  assert.ok(enrichedHTML.includes('Model separation witness'));
  assert.ok(enrichedHTML.includes('7,281'), 'coverage object is readable');
  assert.ok(enrichedHTML.includes('/item/META/milestone/publication-receipt.json#L1'), 'non-Lean repository receipt is linked safely');
  assert.ok(enrichedHTML.includes('Before statement'));

  const moving = fixture();
  moving.frontier.movement = { status: 'partial', from_revision: null, to_revision: 'abcdef123456',
    items: [{ label: 'Unknown change', target: reference, status: 'unknown', cleared: [], became_blocked: [], unknown: [{ ...reference, status: 'cleared' }] }],
    newly_exposed: [{ ...reference, label: 'A new reviewed question', source: { name: 'Registry', file: '.roads.json', line: 1 } }], limits: [] };
  const movingHTML = render(moving);
  assert.ok(movingHTML.includes('Historical baseline unavailable; movement is unknown.'));
  assert.ok(movingHTML.includes('Comparison state unknown'));
  assert.ok(movingHTML.includes('A new reviewed question'));
  const movementSection = movingHTML.split('Current prerequisite inventory')[0];
  assert.ok(!movementSection.includes('Cleared in current snapshot'), 'unknown historical movement cannot inherit current cleared status');
  moving.frontier.movement.items[0] = { label: 'Measured unchanged interval', target: reference, status: 'available', from_revision: '0123456789ab', to_revision: 'abcdef123456', cleared: [], became_blocked: [], unknown: [], introduced: [], removed: [] };
  const unchanged = render(moving);
  assert.ok(unchanged.includes('No recorded prerequisite changes in this interval.'));
  const movementCard = unchanged.split('Measured unchanged interval')[1].split('New questions exposed')[0];
  assert.ok(movementCard.includes('0123456789ab'), 'each historical interval keeps its own baseline');

  const reportPath = path.join(__dirname, '../.progress-observatory.json');
  if (fs.existsSync(reportPath)) {
    const generated = render(JSON.parse(fs.readFileSync(reportPath, 'utf8')));
    assert.ok(!generated.includes('[object Object]'), 'generated report has readable values');
    assert.equal((generated.match(/class="po-section"/g) || []).length, 6);
    assert.ok(generated.includes('Current Atlas'), 'real dividend beneficiaries expose current graph selection');
  }

  let fetches = 0;
  const summary = { innerHTML: '' };
  let clickHandler;
  const document = {
    getElementById: id => id === 'progress-summary' ? summary : null,
    createElement: () => ({ textContent: '', id: '' }), head: { appendChild() {} },
    addEventListener(type, handler) { if (type === 'click') clickHandler = handler; }, querySelectorAll: () => []
  };
  context.document = document;
  context.fetch = async () => { fetches++; return { ok: true, json: async () => fixture() }; };
  await Promise.all([context.initProgressView(), context.initProgressView()]);
  assert.equal(fetches, 1, 'initialization deduplicates fetches');
  assert.ok(summary.innerHTML.includes('/progress'), 'mounted stats summary updated without rerendering all stats');
  await context.initProgressView();
  assert.equal(fetches, 1, 'stats redraw does not refetch recursively');
  let richViewer = 0, fallbackViewer = 0;
  context.openLeanFile = (file, line) => { assert.equal(file, reference.file); assert.equal(line, reference.line); richViewer++; };
  context.window = { PPLeanRefs: { open() { fallbackViewer++; } } };
  const sourceTarget = { hasAttribute: key => key === 'data-progress-source', getAttribute: key => key === 'data-progress-source' ? reference.file : String(reference.line) };
  clickHandler({ button: 0, target: { closest: () => sourceTarget }, preventDefault() {} });
  assert.equal(richViewer, 1, 'source link opens the rich lexical dashboard viewer');
  assert.equal(fallbackViewer, 0, 'simple fallback does not displace rich viewer');
  context.fetch = async () => ({ ok: false, status: 503 });
  await context.poLoad(true);
  assert.ok(context.renderProgress().includes('previous snapshot remains'), 'failed refresh retains explicitly stale evidence');
  assert.ok(context.renderProgressSummary().includes('refresh failed'));
  context.fetch = async () => ({ ok: true, json: async () => ({ schema_version: 2 }) });
  await context.poLoad(true);
  assert.ok(context.renderProgress().includes('Unsupported progress evidence format'));
  context.fetch = async () => ({ ok: true, json: async () => fixture() });
  await context.poLoad(true);
  assert.equal(context.PP_PROGRESS.error, null, 'retry can recover');
  // s920 C6 (ii): a failed load is retried by the next stats render (which
  // calls initProgressView), instead of pinning the failure for the tab.
  let failedFetches = 0;
  context.fetch = async () => { failedFetches++; return { ok: false, status: 503 }; };
  await context.poLoad(true);
  assert.equal(context.PP_PROGRESS.phase, 'failed');
  context.fetch = async () => { failedFetches++; return { ok: true, json: async () => fixture() }; };
  await context.initProgressView();
  assert.equal(failedFetches, 2, 'a stats redraw after a failure refetches');
  assert.equal(context.PP_PROGRESS.phase, 'ready');
  await context.initProgressView();
  assert.equal(failedFetches, 2, 'and a redraw after recovery does not');
  console.log('PASS: Progress rendering, missing evidence, safe references, distinct revisions, review-lag summary, and fetch lifecycle (failed-load retry)');
}
main().catch(error => { console.error(error); process.exitCode = 1; });
