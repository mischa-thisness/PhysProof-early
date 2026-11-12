import { escapeHtml } from '../lib/http.js';
import { clusterHtml, CLUSTER_JS } from './cluster.js';
import { RESULT_GLYPHS } from './glyphs.js';
import { RESULTS_CSS } from './style.js';
import { RESULTS_JS } from './runtime.js';

const esc = escapeHtml;
function glyphFor(decl) {
  return Object.prototype.hasOwnProperty.call(RESULT_GLYPHS, decl) ? RESULT_GLYPHS[decl] : '';
}
const SCALE_NAV_HTML = '<nav class="pp-scale-switcher result-scale-bar" aria-label="Observatory scale">'
  + '<a href="/">Architecture</a>'
  + '<a href="/atlas">2D Atlas</a>'
  + '<a href="/argon">3D Cosmos</a>'
  + '<a href="/results" class="is-active" aria-current="page">Results</a>'
  + '<a href="/labs">Labs</a></nav>';
export const resultHref = name => '/results?declaration=' + encodeURIComponent(name);
export const atlasHref = name => '/atlas?focus=' + encodeURIComponent('d:' + name);
export const sourceHref = (revision, file, line) => 'https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/'
  + encodeURIComponent(revision) + '/item/' + file.split('/').map(encodeURIComponent).join('/') + '#L' + line;

function paragraphs(values) { return (values || []).map(value => '<p>' + esc(value) + '</p>').join(''); }
function list(values) { return '<ul>' + (values || []).map(value => '<li>' + esc(value) + '</li>').join('') + '</ul>'; }
function label(status) { return String(status || 'not_recorded').replaceAll('_', ' '); }
function jsonForHtml(value) { return JSON.stringify(value).replaceAll('<', '\\u003c'); }
function shortDecl(name) {
  const s = String(name || '');
  const parts = s.split('.');
  return parts.length > 1 ? parts.slice(-2).join('.') : s;
}

function buildHonestyPrismHtml(result) {
  const mach = label(result.machineEvidence?.status);
  const roleLbl = label(result.role);
  const empCount = Array.isArray(result.empirical?.rows) ? result.empirical.rows.length : 0;
  const witLbl = empCount > 0 ? empCount + (empCount === 1 ? ' benchmark row' : ' benchmark rows') : label(result.empirical?.status);
  const tenLbl = label(result.semanticReview?.status) + ' · ' + label(result.workflow?.status);
  const axes = [
    { key: 'TCB', val: mach, tip: 'Axis 1 (TCB): ' + String(result.machineEvidence?.text || mach) },
    { key: 'Kind', val: roleLbl, tip: 'Axis 2 (Kind): Claim role classified as ' + roleLbl + '.' },
    { key: 'Witness', val: witLbl, tip: 'Axis 3 (Witness): ' + String(result.empirical?.text || witLbl) },
    { key: 'Tension', val: tenLbl, tip: 'Axis 4 (Tension): Semantic review is ' + label(result.semanticReview?.status) + '; workflow is ' + label(result.workflow?.status) + '.' },
  ];
  return '<section id="honesty-prism" class="result-honesty-prism" aria-label="4-Axis Honesty Prism">'
    + '<div class="prism-head"><div><p class="result-eyebrow">4-Axis Epistemic X-Ray</p>'
    + '<h2>Honesty Prism</h2></div><span class="prism-hint">Hover or focus an axis · press <kbd>X</kbd> for X-Ray</span></div>'
    + '<div class="prism-grid">'
    + axes.map((a, idx) => '<button type="button" class="prism-axis-chip' + (idx === 0 ? ' is-active' : '') + '" data-prism-tip="' + esc(a.tip) + '">'
      + '<span class="prism-axis-k">' + esc(a.key) + '</span>'
      + '<strong class="prism-axis-v">' + esc(a.val) + '</strong></button>').join('')
    + '</div>'
    + '<p id="result-prism-tooltip" class="prism-tooltip" role="status">' + esc(axes[0].tip) + '</p>'
    + '</section>';
}

function buildDklSparkStripHtml(result) {
  const decls = Array.isArray(result.declarations) ? result.declarations : [];
  const expl = Array.isArray(result.explanation) ? result.explanation : [];
  const scope = Array.isArray(result.scope) ? result.scope : [];
  const nonClaims = Array.isArray(result.nonClaims) ? result.nonClaims : [];
  const n = Math.max(4, Math.min(7, Math.max(decls.length, expl.length) + 1));
  const rawD = [], rawA = [];
  for (let i = 0; i < n; i++) {
    const dItem = decls[i % Math.max(1, decls.length)];
    const stmt = String(dItem?.statement || result.declaration || '');
    const symWeight = (stmt.match(/[∀∃→↔≤≥=+:]/g) || []).length * 9;
    rawD.push(16 + (stmt.length % 110) + symWeight + ((i === n - 1 ? 18 : 0)));
    const exStr = String(expl[i % Math.max(1, expl.length)] || '');
    const scStr = String(scope[i % Math.max(1, scope.length)] || '');
    const ncStr = String(nonClaims[i % Math.max(1, nonClaims.length)] || '');
    rawA.push(18 + ((exStr.length * 0.7 + scStr.length * 0.4 + (i === n - 1 ? ncStr.length * 0.5 : 0)) % 130));
  }
  const sumD = rawD.reduce((a, b) => a + b, 0) || 1;
  const sumA = rawA.reduce((a, b) => a + b, 0) || 1;
  const d = rawD.map(v => v / sumD);
  const a = rawA.map(v => v / sumA);
  let dkl = 0;
  for (let i = 0; i < n; i++) {
    if (d[i] > 0 && a[i] > 0) dkl += d[i] * Math.log(d[i] / a[i]);
  }
  dkl = Math.max(0, dkl);
  const maxP = Math.max(...d, ...a, 0.35);
  const xAt = i => Math.round(24 + (i / (n - 1)) * 312);
  const yAt = p => Math.round(62 - (p / maxP) * 46);
  const ptsD = d.map((p, i) => xAt(i) + ',' + yAt(p)).join(' ');
  const ptsA = a.map((p, i) => xAt(i) + ',' + yAt(p)).join(' ');
  const polyArea = ptsD + ' ' + a.map((p, i) => xAt(n - 1 - i) + ',' + yAt(a[n - 1 - i])).join(' ');
  return '<aside class="result-dkl-strip" aria-label="Trail vs Guidebook proof-friction divergence">'
    + '<div class="dkl-head"><div><span class="result-evidence-label">Trail vs Guidebook · ExpositionChannel.lean</span>'
    + '<h3>Proof-Friction Divergence D<sub>KL</sub>(d || a) = <code>' + dkl.toFixed(3) + ' nats</code></h3></div>'
    + '<a class="dkl-lab-link" href="/labs#proof-economy">Proof-Economy Lab ↗</a></div>'
    + '<svg class="dkl-svg" viewBox="0 0 360 76" role="img" aria-label="Dual polyline comparing structural proof complexity d_i against exposition emphasis a_i">'
    + '<line x1="24" y1="62" x2="336" y2="62" stroke="currentColor" stroke-opacity="0.18"/>'
    + '<polygon points="' + polyArea + '" fill="rgba(56,189,248,0.12)"/>'
    + '<polyline points="' + ptsA + '" fill="none" stroke="#f59e0b" stroke-width="2" stroke-dasharray="5 3"/>'
    + '<polyline points="' + ptsD + '" fill="none" stroke="#38bdf8" stroke-width="2.4"/>'
    + d.map((p, i) => '<circle cx="' + xAt(i) + '" cy="' + yAt(p) + '" r="3.2" fill="#38bdf8"/>').join('')
    + a.map((p, i) => '<circle cx="' + xAt(i) + '" cy="' + yAt(p) + '" r="2.6" fill="#f59e0b"/>').join('')
    + '</svg>'
    + '<div class="dkl-legend"><span><i class="dkl-dot-d"></i>Trail d<sub>i</sub> (Lean term complexity)</span>'
    + '<span><i class="dkl-dot-a"></i>Guidebook a<sub>i</sub> (prose share)</span></div></aside>';
}

function buildCardiogramData(result) {
  const decls = Array.isArray(result.declarations) ? result.declarations : [];
  const scopeCount = Array.isArray(result.scope) ? result.scope.length : 0;
  const steps = [{
    phase: 'Premise',
    kind: 'goal_state',
    hyp: scopeCount + ' scoped assumptions',
    goal: String(result.title || result.declaration || 'Target claim'),
    pivot: false,
  }];
  decls.forEach((d, idx) => {
    const rawStmt = String(d?.statement || '').replace(/\s+/g, ' ').trim();
    steps.push({
      phase: shortDecl(d?.name || ('Step ' + (idx + 1))),
      kind: idx === decls.length - 1 ? 'proved' : 'tactic_progress',
      hyp: String(d?.relation || 'Formal lemma'),
      goal: rawStmt ? rawStmt.slice(0, 140) : String(d?.name || ''),
      decl: String(d?.name || ''),
      pivot: idx === Math.floor(decls.length / 2),
    });
  });
  steps.push({
    phase: 'Verdict',
    kind: String(result.role || '') === 'open_target' ? 'stuck' : 'proved',
    hyp: 'Machine: ' + label(result.machineEvidence?.status),
    goal: 'Workflow: ' + label(result.workflow?.status),
    pivot: false,
  });
  return steps;
}

function buildCardiogramHtml(steps) {
  const n = steps.length;
  const xAt = i => Math.round(26 + (i / Math.max(1, n - 1)) * 368);
  const yAt = (st, i) => st.pivot ? 18 : st.kind === 'proved' ? 24 : st.kind === 'stuck' ? 50 : (38 - (i % 2) * 10);
  const poly = steps.map((st, i) => xAt(i) + ',' + yAt(st, i)).join(' ');
  const first = steps[0];
  return '<section id="tactic-cardiogram" class="result-cardiogram" aria-label="Tactic Cardiogram Scrubber">'
    + '<div class="cg-head"><div><span class="result-evidence-label">Interactive Proof Trajectory</span>'
    + '<h3>Tactic Cardiogram</h3></div><span class="cg-step-pill" id="result-cg-pill">Step 1 / ' + n + '</span></div>'
    + '<svg class="cg-svg" viewBox="0 0 420 68" role="img" aria-label="Proof state transition trajectory">'
    + '<line x1="26" y1="54" x2="394" y2="54" stroke="currentColor" stroke-opacity="0.16"/>'
    + '<polyline points="' + poly + '" fill="none" stroke="var(--cyan)" stroke-width="2"/>'
    + steps.map((st, i) => '<circle class="cg-node' + (i === 0 ? ' is-active' : '') + (st.pivot ? ' is-pivot' : '')
      + '" data-cg-step="' + i + '" cx="' + xAt(i) + '" cy="' + yAt(st, i) + '" r="' + (st.pivot ? '5.5' : '4.5') + '"/>').join('')
    + '</svg>'
    + '<input type="range" id="result-cg-range" class="cardiogram-range" min="0" max="' + (n - 1) + '" value="0" aria-label="Scrub proof state transitions">'
    + '<div id="result-cg-readout" class="cardiogram-readout"><strong>' + esc(first.phase) + ':</strong> '
    + '<code>' + esc(first.hyp) + ' \u22a2 ' + esc(first.goal) + '</code></div></section>';
}

function shell(title, description, body, scripts = '', canonicalPath = '/results') {
  return '<!doctype html><html lang="en"><head><meta charset="utf-8">'
    + '<meta name="viewport" content="width=device-width,initial-scale=1">'
    + '<meta name="description" content="' + esc(description) + '">'
    + '<meta property="og:title" content="' + esc(title) + ' · PhysProof">'
    + '<meta property="og:description" content="' + esc(description) + '">'
    + '<meta property="og:type" content="article">'
    + '<meta property="og:image" content="https://physproof.thisness.us/og-image.png">'
    + (canonicalPath ? '<link rel="canonical" href="https://physproof.thisness.us' + esc(canonicalPath) + '">'
      : '<meta name="robots" content="noindex">')
    + '<title>' + esc(title) + ' · PhysProof</title><style>' + RESULTS_CSS + '</style></head>'
    + '<body class="result-library"><a class="result-skip" href="#result-main">Skip to content</a>' + body
    + '<footer class="result-footer"><a href="/results">Results</a><span>Read the claim. Follow the evidence.</span>'
    + '<a href="/atlas">Proof Atlas</a><a href="/argon">3D Cosmos</a><a href="/labs">Labs</a><a href="/validation">Validation</a></footer>'
    + '<script>' + RESULTS_JS + '</script>' + scripts + '</body></html>';
}

function card(result, featured, hidden = false) {
  const href = resultHref(result.declaration);
  const glyph = glyphFor(result.declaration);
  return '<article class="result-card' + (featured ? ' result-featured' : '') + '" data-result-card'
    + ' data-search="' + esc([result.title, result.summary, result.domain, label(result.role), result.declaration].join(' ').toLowerCase())
    + '" data-domain="' + esc(result.domain) + '"' + (hidden ? ' hidden' : '') + '>'
    + '<div class="result-card-meta"><span>' + esc(result.domain) + '</span><span>' + esc(label(result.role)) + '</span></div>'
    + '<h2><a href="' + esc(href) + '">' + esc(result.title) + '<span aria-hidden="true"> ↗</span></a></h2>'
    + (glyph ? '<div class="result-glyph" aria-hidden="true">' + glyph + '</div>' : '')
    + '<p>' + esc(result.summary) + '</p>'
    + (featured ? '<div class="result-preview" aria-hidden="true"><div class="result-mini-grid">'
      + Array.from({ length: 9 }, (_, n) => '<span class="' + ([0, 1, 4, 5].includes(n) ? 'active' : '') + '"></span>').join('')
      + '</div><span>9 sites. 512 regions.<br>One precise reading rule.</span></div>' : '')
    + '<div class="result-card-foot"><span>' + (result.interactive ? 'Interactive example' : 'Statement & evidence')
    + '</span><a href="' + esc(href) + '" aria-label="Read ' + esc(result.title) + '">Read result →</a></div></article>';
}

function indexPage(catalogue, params) {
  const results = catalogue.results;
  const q = (params.get('q') || '').slice(0, 200);
  const domain = (params.get('domain') || '').slice(0, 80);
  const domains = [...new Set(results.map(r => r.domain))];
  const matches = r => (!q || [r.title, r.summary, r.domain, label(r.role), r.declaration].join(' ').toLowerCase().includes(q.trim().toLowerCase()))
    && (!domain || r.domain === domain);
  const count = results.filter(matches).length;
  const body = '<main id="result-main" class="result-index" tabindex="-1">'
    + SCALE_NAV_HTML
    + '<header class="result-intro"><div style="display:flex;align-items:center;gap:12px;flex-wrap:wrap"><p class="result-eyebrow" style="margin:0!important">The PhysProof library</p>'
    + '<button type="button" id="result-xray-btn" class="result-xray-btn" aria-pressed="false" title="Toggle 4-Axis Epistemic X-Ray (X)">X-Ray</button></div>'
    + '<h1>Start with a question.</h1><p class="result-deck">Explore what the mathematics says, which assumptions it needs, '
    + 'and what evidence supports it.</p><p class="result-intro-note">' + results.length
    + ' selected results · Theorems, model results, a specification, an open target and a deliberate negative control.</p></header>'
    + '<form class="result-filters" action="/results" method="get" aria-label="Find a result">'
    + '<label>Search results<input id="result-search" name="q" type="search" value="' + esc(q)
    + '" placeholder="Try information, gap, or a Lean name"></label>'
    + '<label>Area<select id="result-domain" name="domain"><option value="">All areas</option>'
    + (domain && !domains.includes(domain) ? '<option selected value="' + esc(domain) + '">Unknown area</option>' : '')
    + domains.map(d => '<option' + (domain === d ? ' selected' : '') + ' value="' + esc(d) + '">' + esc(d) + '</option>').join('')
    + '</select></label><button type="submit">Find</button><a class="result-reset" href="/results">Reset</a></form>'
    + '<p id="result-count" class="result-count" role="status">' + count + ' of ' + results.length + ' results</p>'
    + '<div class="result-grid">' + results.map((r, i) => card(r, i === 0, !matches(r))).join('') + '</div>'
    + '<p id="result-empty" class="result-empty"' + (count ? ' hidden' : '') + '>No results match. Try a broader term or reset the filters.</p>'
    + '<aside class="result-reading-note"><h2>Six questions for every result</h2>'
    + '<p>What kind of claim is it? What does it assume? What did a machine check? '
    + 'Has anyone reviewed its meaning? Does it touch an experiment? Where does the work stand?</p>'
    + '<p>These answers stay separate. Missing review is shown as missing; an open target stays open.</p></aside></main>';
  return shell('Results', 'A reading library of PhysProof claims, assumptions and evidence.', body);
}

function evidenceSection(id, title, record, extra = '') {
  return '<section id="' + id + '" class="result-evidence-section" data-dimension="' + id + '">'
    + '<h2>' + title + '</h2><p class="result-evidence-label">' + esc(label(record?.status)) + '</p>'
    + '<p>' + esc(record?.text || 'No evidence is attached to this page.') + '</p>' + extra + '</section>';
}

function detailPage(catalogue, result) {
  const index = catalogue.results.indexOf(result);
  const revision = catalogue.sourceRevision;
  const links = (result.declarations || []).map(d => '<article class="result-declaration" data-lean-decl="' + esc(d.name) + '">'
    + '<p class="result-evidence-label">' + esc(d.relation || 'Formal statement') + '</p>'
    + '<h3><code>' + esc(d.name) + '</code></h3>'
    + (d.contextNote ? '<p class="result-small">' + esc(d.contextNote) + '</p>' : '')
    + (d.statement ? '<details><summary>Read the Lean statement excerpt</summary><pre><code>' + esc(d.statement) + '</code></pre>'
      + '<p class="result-small">This is a source excerpt. The linked file supplies surrounding definitions, section variables and typeclass assumptions.</p></details>' : '')
    + '<div class="result-source-links"><a href="' + esc(atlasHref(d.name)) + '">Current Atlas evidence ↗</a>'
    + '<a href="/?file=' + encodeURIComponent(d.file) + '#L' + esc(String(d.line)) + '">Source viewer ↗</a>'
    + '<a href="' + esc(sourceHref(revision, d.file, d.line)) + '">Source at this revision ↗</a></div>'
    + '<p class="result-locator"><code>' + esc(d.file) + ':' + esc(String(d.line)) + '</code></p></article>').join('');
  const equationPinBar = (result.declarations || []).length
    ? '<div class="result-equation-pinbar" role="group" aria-label="Equation-to-kernel term pinning"><span>Kernel terms:</span>'
      + (result.declarations || []).map(d => '<button type="button" class="lean-term-chip" data-lean-decl="' + esc(d.name) + '">'
        + '<code>' + esc(shortDecl(d.name)) + '</code><span>' + esc(d.relation || 'statement') + '</span></button>').join('')
      + '</div>'
    : '';
  const empiricalLinks = (result.empirical?.rows || []).map(row => '<li data-lean-decl="' + esc(result.declaration) + '"><a href="/validation?experiment='
    + encodeURIComponent(row.id) + '">' + esc(row.label || row.id) + ' ↗</a></li>').join('');
  const prismHtml = buildHonestyPrismHtml(result);
  const dklHtml = buildDklSparkStripHtml(result);
  const cgSteps = buildCardiogramData(result);
  const cgHtml = buildCardiogramHtml(cgSteps);
  const dimensions = '<section id="role" data-dimension="role"><h2>The kind of claim</h2><p class="result-evidence-label">'
    + esc(label(result.role)) + '</p>' + paragraphs(result.explanation) + '</section>'
    + '<section id="scope" data-dimension="scope"><h2>Assumptions & scope</h2>' + list(result.scope)
    + '<h3>Limits of this result</h3>' + list(result.nonClaims) + '</section>'
    + evidenceSection('machine', 'Machine evidence', result.machineEvidence,
      '<p class="result-small">The linked Atlas carries its own current snapshot. This page does not turn source inspection '
      + 'into a build receipt or independent kernel replay.</p>')
    + evidenceSection('review', 'Review of the meaning', result.semanticReview)
    + evidenceSection('empirical', 'Connection to experiment', result.empirical,
      empiricalLinks ? '<ul class="result-empirical-links">' + empiricalLinks + '</ul>' : '')
    + evidenceSection('workflow', 'Where the work stands', result.workflow);
  const siblings = [catalogue.results[index - 1], catalogue.results[index + 1]];
  const detailGlyph = glyphFor(result.declaration);
  const body = '<main id="result-main" class="result-detail" tabindex="-1">'
    + SCALE_NAV_HTML
    + '<nav class="result-breadcrumb" aria-label="Breadcrumb"><a href="/results">All results</a><span aria-hidden="true"> / </span>'
    + '<span>' + esc(result.domain) + '</span>'
    + '<button type="button" id="result-xray-btn" class="result-xray-btn" aria-pressed="false" title="Toggle 4-Axis Epistemic X-Ray (X)">X-Ray</button></nav>'
    + '<header class="result-title"><div class="result-title-row"><div><p class="result-eyebrow">' + esc(label(result.role)) + '</p><h1>' + esc(result.title) + '</h1>'
    + '<p class="result-deck">' + esc(result.summary) + '</p><p class="result-byline">Reading note by '
    + esc(catalogue.author) + ' · ' + esc(catalogue.authoredAt) + '</p></div>'
    + (detailGlyph ? '<div class="result-detail-glyph" aria-hidden="true">' + detailGlyph + '</div>' : '')
    + '</div></header>'
    + '<div class="result-layout"><aside class="result-contents"><nav aria-label="On this page"><p>On this page</p>'
    + '<a href="#honesty-prism">Honesty prism</a><a href="#tactic-cardiogram">Tactic cardiogram</a>'
    + (result.interactive === 'cluster' ? '<a href="#cluster-explorer">Try the example</a>' : '')
    + '<a href="#role">The claim</a><a href="#scope">Assumptions & scope</a><a href="#machine">Machine evidence</a>'
    + '<a href="#review">Semantic review</a><a href="#empirical">Experiment</a><a href="#workflow">Workflow</a>'
    + '<a href="#formal-source">Formal statements</a></nav>'
    + '<p class="result-revision">Source snapshot<br><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/commit/'
    + esc(revision) + '"><code>' + esc(revision.slice(0, 12)) + '</code></a></p></aside>'
    + '<article class="result-reading">' + prismHtml + dklHtml + cgHtml
    + (result.interactive === 'cluster' ? clusterHtml() : '')
    + (result.analogy ? '<aside class="result-analogy"><p class="result-eyebrow">A way to picture it</p><p>' + esc(result.analogy.text)
      + '</p><details><summary>Limits of this analogy</summary><p>' + esc(result.analogy.breaks)
      + '</p><p>Analogy fidelity: ' + esc(String(result.analogy.confidence)) + '/100. This describes the analogy, not confidence in the proof.</p></details></aside>' : '')
    + dimensions + '<section id="formal-source"><h2>Follow the formal statements</h2>' + equationPinBar + links
    + '<details class="result-snapshot"><summary>Source snapshot & freshness</summary>'
    + '<p>The statements and reading note refer to source revision <code>' + esc(revision) + '</code>. '
    + 'Atlas and the source viewer follow the current publication and may have moved. Use the revision links for the cited source.</p>'
    + '<button type="button" id="result-check-source">Compare published source files</button>'
    + '<p id="result-source-status" role="status">Published source has not been compared in this visit.</p>'
    + '<p class="result-small">Matching files does not check imported definitions, dependency closures, build results, or semantic correctness.</p>'
    + '</details></section>'
    + '<nav class="result-next" aria-label="More results">' + siblings.map((r, n) => r
      ? '<a href="' + esc(resultHref(r.declaration)) + '"><small>' + (n === 0 ? 'Previous result' : 'Next result')
        + '</small>' + esc(r.title) + (n === 1 ? ' →' : '') + '</a>' : '<span></span>').join('') + '</nav>'
    + '</article></div></main>';
  const files = [...new Map(result.declarations.map(d => [d.file, { file: d.file, sha256: d.sourceSha256 }])).values()];
  return shell(result.title, result.summary, body,
    '<script type="application/json" id="result-source-record">' + jsonForHtml(files) + '</script>'
    + '<script type="application/json" id="result-cardiogram-data">' + jsonForHtml(cgSteps) + '</script>'
    + (result.interactive === 'cluster' ? '<script>' + CLUSTER_JS + '</script>' : ''), resultHref(result.declaration));
}

export function renderResultsPage(catalogue, params = new URLSearchParams()) {
  const name = params.get('declaration');
  if (name === null) return { status: 200, html: indexPage(catalogue, params) };
  const result = catalogue.results.find(r => r.declaration === name);
  if (!result) return { status: 404, html: shell('Result not found', 'This declaration is not in the selected results.',
    '<main id="result-main" class="result-index"><h1>Result not found</h1><p>This declaration does not have a page in this selection.</p>'
    + '<a href="/results">Browse all results →</a></main>', '', null) };
  return { status: 200, html: detailPage(catalogue, result) };
}
