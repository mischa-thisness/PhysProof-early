// Empirical evidence explorer. This string is inserted into the dashboard SPA.
export const VALIDATION_REPORT_JS = String.raw`
var evState = { query: '', domain: '', verdict: '', selected: -1, limit: 12, mode: 'atlas' };
var evRows = [];
var evEvidence = { status: 'idle', rows: [] };
var evEvidencePromise = null;

// The catalogue is the same source-hash-bound review authority used by /validation.
// A recorded pass and a source naming convention cannot confer a reviewed trail.
function evReviewedRow(row, identityOnly) {
  if (evEvidence.status !== 'ready') return null;
  return evEvidence.rows.find(function(r) {
    return r.source_path === row.source_path && r.name === row.name
      // The public benchmark projection omits citation text and declaration names.
      // Supplied provenance must match; scientific fields and recorded DOI stay exact.
      && (identityOnly || (['lean_def', 'reference'].every(function(k) { return !Object.hasOwn(row, k) || r[k] === row[k]; })
        && ['value', 'uncertainty', 'unit', 'theory_bound'].every(function(k) { return r[k] === row[k]; })
        && (r.doi || '') === (row.doi || '')));
  }) || null;
}

function evReviewDetails(row) {
  var r = evReviewedRow(row);
  if (!r) return '<p class="ev-note">' + (evEvidence.status === 'loading' ? 'Loading derivation reviews…' : evEvidence.status === 'ready' ? 'No derivation review is available for this record.' : 'Derivation review data unavailable. Open the full catalogue to inspect its evidence.') + '</p>';
  var link = '<a href="/validation?experiment=' + encodeURIComponent(r.id) + '" target="_blank" rel="noopener">Open this validation trail ↗</a>';
  if (r.review_status !== 'reviewed_bound' || !r.review) return '<div class="ev-provenance"><span class="ev-kicker">' + (r.review_status === 'stale_review' ? 'Review needs refresh' : 'Derivation trail unreviewed') + '</span><p class="ev-note">' + (r.review_status === 'stale_review' ? 'The reviewed source hashes no longer match. This trail is not counted as current.' : 'A recorded pass does not establish a reviewed derivation.') + '</p>' + link + '</div>';
  return '<div class="ev-provenance"><span class="ev-kicker">Reviewed derivation trail</span><p>' + evEscape(r.review.claim) + '</p><p class="ev-note"><strong>Inputs.</strong> ' + evEscape(r.review.inputs_note) + '</p><p class="ev-note"><strong>Limits.</strong> ' + evEscape(r.review.limits) + '</p><p class="ev-note">Review by ' + evEscape(r.review.author) + ' · ' + evEscape(r.review.date) + '. A source review is separate from a build receipt and from experimental source authentication.</p>' + link + '</div>';
}

function evReviewSummary() {
  if (evEvidence.status !== 'ready') return '<p class="ev-note" role="status">' + (evEvidence.status === 'loading' ? 'Loading reviewed validation trails…' : 'Derivation review data unavailable. The benchmark ledger remains available.') + '</p>';
  var reviewed = evEvidence.rows.filter(function(r) { return r.review_status === 'reviewed_bound'; }).length;
  return '<p class="ev-note"><strong>' + reviewed + ' reviewed bound rows</strong> in the validation catalogue. This is a separate count from benchmark records and source-marked derivation bridges. <a href="/validation" target="_blank" rel="noopener">Inspect the review catalogue ↗</a></p>';
}


// These counts describe evidence rows; they are not a completion score.
function evUnificationProgress() {
  if (evEvidence.status !== 'ready' || !evValidCatalogue({schema_version:1, rows:evEvidence.rows})) {
    return '<p class="ev-note" role="status">' + (evEvidence.status === 'loading' ? 'Loading current evidence counts…' : 'Current evidence counts unavailable. The goals and source-linked model map remain inspectable.') + '</p>';
  }
  var rows = evEvidence.rows;
  var metrics = [
    ['records', rows.length, 'catalogue records'],
    ['reviewed', rows.filter(function(r) { return r.review_status === 'reviewed_bound'; }).length, 'reviewed bound rows'],
    ['audited', rows.filter(function(r) { return r.evidence_audit && r.evidence_audit.current === true; }).length, 'source-audited rows']
  ];
  return '<dl class="ev-unification-metrics">' + metrics.map(function(m) {
    return '<div><dt>' + m[2] + '</dt><dd data-ev-unification-count="' + m[0] + '">' + m[1] + '</dd></div>';
  }).join('') + '</dl><p class="ev-note">These overlapping row counts describe the catalogue, not independent experiments or a percentage of physics unified. Source-name markers are a separate measure. An audit can establish a source limitation as well as support a record.</p>';
}

function evUnificationSource(file, label) {
  return '<a href="/?file=' + encodeURIComponent(file) + '" target="_blank" rel="noopener">' + evEscape(label) + ' ↗</a>';
}

function evUnificationMilestone() {
  var connections = [
    {id:'quantum', status:'Proved in finite models', grade:'proved', title:'Quantum operations → communication limits',
     copy:'A shared state-and-channel formalism supports the sharp classical teleportation average 2/3 and four perfectly distinguishable dense-coding messages: log₂(4) = 2 bits.',
     limit:'Teleportation bounds the uniform average over six Pauli eigenstates, with a channel attaining 2/3 on every pure input; it is not an upper bound on one known input. Dense coding is single-use and zero-error, not a noisy-channel capacity theorem. The normalized spatial and polarized HOM amplitudes now give the same probabilities as the density-state, unitary-channel and coincidence-measurement model. The law V = |a|² still leaves experimental overlap calibration external, so its observed windows remain unreviewed as derived bounds.',
     links:[['PhysProof/Physics/Quantum/ClassicalTeleportationBound.lean','Teleportation channel'],['PhysProof/Physics/Quantum/SuperdenseCoding.lean','Dense-coding protocol'],['PhysProof/Physics/Quantum/HongOuMandel.lean','HOM interference law'],['PhysProof/Physics/Quantum/HOMMeasurementBridge.lean','Checked HOM measurement bridge'],['PhysProof/Validation/Unified.lean','Checked protocol certificates']]},
    {id:'energy-time', status:'Proved in a finite model', grade:'proved', title:'Energy → orthogonalization time',
     copy:'Explicit diagonal Schrödinger evolution connects a normalized state’s mean energy to the time required to become orthogonal to its starting state.',
     limit:'The bound Ēt ≥ πℏ/2 assumes nonnegative finite energies and genuine state orthogonality; a two-level state attains it. This does not establish an operation-rate limit for arbitrary computing hardware. The broader opaque Margolus–Levitin formulation remains axiom-backed.',
     links:[['PhysProof/Physics/Quantum/MargolusLevitinFinite.lean','Finite evolution and bound'],['PhysProof/Foundations/InformationThermodynamics/MargolusLevitin.lean','Broader assumptions']]},
    {id:'atomic', status:'Proved model-specific exclusion', grade:'proved', title:'One atomic model → two spectral lines',
     copy:'Regular radial states feed a displayed hydrogen approximation. One common scale cannot fit both recorded lines in the stated coupling range, for any positive mass parameter.',
     limit:'The first line is independently shown fittable, so the exclusion is substantive. It rules out this approximation for the paired intervals and quantifies missing correction terms; it does not derive those terms from QED or reject full atomic physics.',
     links:[['PhysProof/Validation/ParticlePhysics/HydrogenRecoilTest.lean','Paired-line exclusion'],['PhysProof/Validation/ParticlePhysics/Hydrogen2026Test.lean','Radial-state bridge']]},
    {id:'circuit', status:'Proved for prepared finite states', grade:'proved', title:'Circuit geometry → entanglement entropy',
     copy:'A reduced density matrix connects to the quantum-state library. For a state prepared from a product state by a circuit using each grid edge at most D times, entropy is bounded by the region’s boundary.',
     limit:'The coefficient depends on local dimension and edge-use budget. This is a theorem about that preparation procedure, not a general gapped-ground-state area law or a derivation of gravitational entropy.',
     links:[['PhysProof/Physics/Quantum/GridEntropy.lean','Reduced density bridge'],['PhysProof/Targets/GridCircuitBoundary.lean','Circuit boundary theorem']]},
    {id:'heat', status:'Model-conditional', grade:'conditional', title:'Information → heat and extracted work',
     copy:'Certified ln 2 enclosures connect declared erasure budgets and recorded engine intervals to exact constants.',
     limit:'The heat budget already assumes a Landauer floor, and the Szilard/Sagawa–Ueda work inequality is a cited premise. These checks do not derive heat or work from a common microscopic dynamics.',
     links:[['PhysProof/Foundations/Awareness/Thermo.lean','Accounting premise'],['PhysProof/Validation/InformationEngineTest.lean','Engine comparison limits']]},
    {id:'spacetime', status:'Open physical bridge', grade:'open', title:'Spacetime geometry → entropy',
     copy:'A physical derivation connecting gravitational geometry to entropy remains an open connection in this map.',
     limit:'The holographic statements retain an opaque Bousso axiom or an assumed S = A/(4G) relation. The finite circuit theorem above does not discharge these assumptions. Named similarities between formulas are not a common physical model.',
     links:[['PhysProof/Targets/HolographicEntropy.lean','Gravitational assumptions']]}
  ];
  return '<section class="ev-unification" aria-labelledby="ev-unification-title"><span class="ev-kicker">The next milestone</span><h3 id="ev-unification-title">Toward one computational model.</h3><p class="ev-unification-goal">Fix a model <strong>M</strong>, a specified corpus <strong>C</strong>, an independently calibrated admissible parameter set <strong>Θ<sub>cal</sub></strong>, and each experimental setup independently of the result it tests. Seek <strong>one shared θ in Θ<sub>cal</sub> that works across C</strong> under declared deterministic or statistical agreement rules, including uncertainty, correlations and the role of fitted parameters.</p><p class="ev-unification-formula"><code>∃ θ ∈ Θ_cal · ∀ e ∈ C · agrees(M, θ, setup(e), data(e))</code><span>One shared choice across the corpus; separate per-record retuning does not meet this goal.</span></p><div id="ev-unification-progress" aria-live="polite">' + evUnificationProgress() + '</div><div class="ev-unification-heading"><h4>Connections we can inspect</h4><p class="ev-note">Source map reviewed 13 October 2026. Labels describe the linked statements and their assumptions.</p></div><div class="ev-unification-connections">' + connections.map(function(c) {
    return '<details class="ev-unification-connection" data-ev-connection="' + c.id + '"><summary><span class="ev-unification-status ev-unification-' + c.grade + '">' + c.status + '</span><strong>' + c.title + '</strong><span class="ev-unification-open">Inspect scope and sources</span></summary><div><p>' + c.copy + '</p><p class="ev-note"><strong>Boundary.</strong> ' + c.limit + '</p><nav aria-label="' + evEscape(c.title) + ' sources">' + c.links.map(function(l) { return evUnificationSource(l[0], l[1]); }).join('') + '</nav></div></details>';
  }).join('') + '</div><div class="ev-unification-next"><h4>What would advance the milestone?</h4><ol><li><strong>Share the model.</strong> Freeze the corpus, admissible parameter set and calibration rules before held-out comparisons.</li><li><strong>Connect the observables.</strong> Carry each setup through a common state, evolution and measurement model. Checked finite-model progress: the unified validation theorem now carries explicit teleportation, dense-coding and HOM interference certificates plus the operational HOM measurement bridge. Calibrating shared parameters and connecting the other physical domains remain open.</li><li><strong>Compute with guarantees.</strong> Build an executable predictor with certified error bounds and test its outputs against the declared agreement rules and negative controls.</li></ol><p class="ev-note">A noncomputable Lean definition or a proof that a prediction exists does not itself provide an executable simulator. Shared-model computational unification remains open.</p><a href="/validation-as-proof#unification" target="_blank" rel="noopener">Read the unification goal and acceptance criteria ↗</a></div></section>';
}

function evReviewedAdvances() {
  var targets = [
    ['PhysProof/Validation/QuantumSpeedLimitTest.lean', 'margolus_levitin_saturation_coefficient'],
    ['PhysProof/Validation/CondensedMatter/SuperconductorTest.lean', 'bcs_gap_ratio'],
    ['PhysProof/Validation/QuantumCloningTest.lean', 'buzek_hillery_universal_1to2_ceiling'],
    ['PhysProof/Validation/QuantumCloningTest.lean', 'lamas_linares_photon_cloning_fidelity'],
    ['PhysProof/Validation/QuantumInfo/TeleportationTest.lean', 'teleportation_fidelity'],
    ['PhysProof/Validation/QuantumInfo/SuperDenseCodingTest.lean', 'sdc_quantum_theoretical_maximum']
  ];
  var hom = evReviewedRow({source_path:'PhysProof/Validation/QuantumInfo/HOMDipTest.lean', name:'hom_dip_hom_1987'}, true);
  var homModel = hom && Array.isArray(hom.source_leads) && hom.source_leads.some(function(s) { return s && s.name === 'PhysProof.hom_polarization_visibility_matches_derived'; });
  return evReviewSummary() + targets.map(function(t) {
    var r = evReviewedRow({source_path:t[0], name:t[1]}, true);
    return r ? '<article style="border:1px solid var(--border);border-radius:6px;margin:12px 0;padding:14px 16px;font-size:13px;line-height:1.65"><details><summary style="cursor:pointer;color:var(--text);font-weight:600;min-height:28px">' + evEscape(r.display_name || r.name) + '</summary><div style="padding-top:12px;overflow-wrap:anywhere">' + evReviewDetails(r) + '</div></details></article>' : '';
  }).join('') + (homModel ? '<aside class="ev-note" data-ev-model-law="hom"><strong>Separate HOM model law.</strong> Unitary two-photon evolution derives the interference dip and polarization-overlap visibility. The recorded visibility windows remain unreviewed as derived bounds: this formalization does not supply an independently measured overlap parameter that predicts those windows. <a href="/?file=PhysProof%2FPhysics%2FQuantum%2FHongOuMandel.lean" target="_blank" rel="noopener">Inspect the finite HOM state derivation ↗</a></aside>' : '');
}

function evUpdateReviewRegion(region, html) {
  if (!region || region._evReviewHtml === html) return;
  if (region.innerHTML === html) { region._evReviewHtml = html; return; }
  var openDetails = Array.from(region.querySelectorAll('details')).map(function(d) { return d.open; });
  var active = document.activeElement;
  var heldFocus = active && region.contains(active);
  var href = heldFocus && active.getAttribute('href');
  region.innerHTML = html; region._evReviewHtml = html;
  Array.from(region.querySelectorAll('details')).forEach(function(d, i) { if (openDetails[i]) d.open = true; });
  if (heldFocus) {
    var replacement = href && Array.from(region.querySelectorAll('a[href]')).find(function(a) { return a.getAttribute('href') === href; });
    if (replacement) {
      var disclosure = replacement.closest('details');
      if (disclosure) disclosure.open = true;
      replacement.focus({preventScroll:true});
    }
    else { region.setAttribute('tabindex', '-1'); region.focus({preventScroll:true}); }
  }
}

function evRefreshReviews() {
  var summary = document.getElementById('ev-review-summary');
  evUpdateReviewRegion(summary, evReviewSummary());
  var progress = document.getElementById('ev-unification-progress');
  evUpdateReviewRegion(progress, evUnificationProgress());
  var review = document.getElementById('ev-record-review');
  if (evRows[evState.selected]) evUpdateReviewRegion(review, evReviewDetails(evRows[evState.selected]));
  var advances = document.getElementById('dv-review-summary');
  evUpdateReviewRegion(advances, evReviewedAdvances());
}

function evValidCatalogue(data) {
  if (!data || data.schema_version !== 1 || !Array.isArray(data.rows) || !data.rows.length) return false;
  var identities = new Set(), ids = new Set();
  return data.rows.every(function(r) {
    if (!r || !['id','name','source_path'].every(function(k) { return typeof r[k] === 'string' && r[k].length; })) return false;
    if (!['reviewed_bound','stale_review','unreviewed'].includes(r.review_status)) return false;
    var key = r.source_path + '\n' + r.name;
    if (identities.has(key) || ids.has(r.id)) return false;
    identities.add(key); ids.add(r.id);
    return r.review_status !== 'reviewed_bound' || (r.review && ['claim','inputs_note','limits','author','date'].every(function(k) { return typeof r.review[k] === 'string' && r.review[k].trim().length; }));
  });
}

function evLoadReviews() {
  if (evEvidencePromise) return evEvidencePromise;
  if (evEvidence.status !== 'ready') {
    evEvidence = { status:'loading', rows:[] };
    evRefreshReviews();
  }
  var controller = new AbortController();
  var timer = setTimeout(function() { controller.abort(); }, 12000);
  evEvidencePromise = Promise.resolve().then(function() {
    return fetch('/api/unified-validation', {cache:'no-store', signal:controller.signal});
  }).then(function(response) {
    if (!response.ok) throw new Error('Review catalogue unavailable');
    return response.json();
  }).then(function(data) {
    if (!evValidCatalogue(data)) throw new Error('Review catalogue malformed');
    evEvidence = {status:'ready', rows:data.rows};
  }).catch(function() {
    evEvidence = {status:'unavailable', rows:[]};
  }).finally(function() {
    clearTimeout(timer); evEvidencePromise = null; evRefreshReviews();
  });
  return evEvidencePromise;
}


function evEscape(value) {
  return esc(value == null ? '' : String(value));
}

function evNumber(value) {
  return typeof value === 'number' && Number.isFinite(value) ? String(value) : 'not recorded';
}

function evDomain(value) {
  return ({quantum_info:'Quantum information', cosmology_gravity:'Cosmology & gravity', quantum_gravity:'Quantum gravity', particle_physics:'Particle physics', information_theory:'Information theory', condensed_matter:'Condensed matter', other:'Other records'})[value] || String(value || 'Unclassified').replaceAll('_', ' ');
}

function evVerdict(row) {
  return row.pass === true ? 'pass' : row.pass === false ? 'flagged' : 'unscored';
}

function evDoi(value) {
  return typeof value === 'string' && /^10\.\d{4,9}\/\S+$/i.test(value.trim()) ? 'https://doi.org/' + encodeURI(value.trim()).replaceAll('"', '%22').replaceAll("'", '%27') : '';
}

function evRelative(row) {
  if (typeof row.value !== 'number' || !Number.isFinite(row.value) || row.value === 0 || typeof row.uncertainty !== 'number' || !Number.isFinite(row.uncertainty) || row.uncertainty <= 0) return null;
  var ratio = row.uncertainty / Math.abs(row.value);
  return Number.isFinite(ratio) && ratio > 0 ? ratio : null;
}

function evFiltered(rows, state) {
  var query = state.query.trim().toLowerCase();
  return rows.map(function(row, index) { return { row: row, index: index }; }).filter(function(item) {
    var r = item.row;
    return (!state.domain || r.domain === state.domain) && (!state.verdict || evVerdict(r) === state.verdict) && (!query || [r.display_name, r.name, r.lab, r.reference, r.source_path, r.theory_bound_name, r.doi].join(' ').toLowerCase().includes(query));
  });
}

// Only a complete, finite interval is plotted; arbitrary algebra is never eval'd.
function evInterval(text) {
  var match = /^\s*([[(])\s*(.*?)\s*,\s*(.*?)\s*([\])])\s*$/.exec(String(text || ''));
  if (!match) return null;
  function endpoint(value) {
    var s = value.replace(/\s/g, '');
    if (s === '2*sqrt(2)') return 2 * Math.sqrt(2);
    return /^[+-]?(?:\d+\.?\d*|\.\d+)(?:e[+-]?\d+)?$/i.test(s) ? Number(s) : NaN;
  }
  var lo = endpoint(match[2]), hi = endpoint(match[3]);
  return Number.isFinite(lo) && Number.isFinite(hi) && lo <= hi ? { lo: lo, hi: hi, leftOpen: match[1] === '(', rightOpen: match[4] === ')' } : null;
}

function evIntervalFigure(row) {
  var b = evInterval(row.theory_bound), v = row.value, u = row.uncertainty;
  if (!b || typeof v !== 'number' || !Number.isFinite(v) || typeof u !== 'number' || !Number.isFinite(u) || u < 0) return '<p class="ev-note">The stated band is preserved below. This record has no finite interval diagram.</p>';
  var low = Math.min(b.lo, v - u), high = Math.max(b.hi, v + u);
  if (!Number.isFinite(low) || !Number.isFinite(high) || !Number.isFinite(high-low)) return '<p class="ev-note">These stored values exceed the finite range of the browser diagram.</p>';
  var span = high - low || Math.abs(v) * 0.1 || 1;
  var x = function(n) { return 36 + (n - low + span * 0.12) / (span * 1.24) * 308; };
  var color = row.pass === false ? 'var(--amber)' : 'var(--cyan)';
  return '<figure class="ev-interval"><svg viewBox="0 0 380 138" role="img" aria-label="Stored value ' + evEscape(evNumber(v)) + ', uncertainty ' + evEscape(evNumber(u)) + ', stated band ' + evEscape(row.theory_bound) + '">'
    + '<text x="18" y="18">STATED BAND</text><line x1="' + x(b.lo) + '" x2="' + x(b.hi) + '" y1="43" y2="43" stroke="var(--cyan)" stroke-width="13" opacity=".35"/>'
    + '<circle cx="' + x(b.lo) + '" cy="43" r="4" fill="' + (b.leftOpen ? 'var(--bg1)' : 'var(--cyan)') + '" stroke="var(--cyan)"/><circle cx="' + x(b.hi) + '" cy="43" r="4" fill="' + (b.rightOpen ? 'var(--bg1)' : 'var(--cyan)') + '" stroke="var(--cyan)"/>'
    + '<text x="18" y="80">VALUE ± UNCERTAINTY</text><line x1="' + x(v-u) + '" x2="' + x(v+u) + '" y1="105" y2="105" stroke="' + color + '" stroke-width="3"/><circle cx="' + x(v) + '" cy="105" r="6" fill="' + color + '"/>'
    + '<line x1="' + x(v-u) + '" x2="' + x(v-u) + '" y1="98" y2="112" stroke="' + color + '"/><line x1="' + x(v+u) + '" x2="' + x(v+u) + '" y1="98" y2="112" stroke="' + color + '"/>'
    + '<line x1="' + x(b.lo) + '" x2="' + x(b.lo) + '" y1="54" y2="120" stroke="var(--text3)" stroke-dasharray="2 5" opacity=".3"/><line x1="' + x(b.hi) + '" x2="' + x(b.hi) + '" y1="54" y2="120" stroke="var(--text3)" stroke-dasharray="2 5" opacity=".3"/></svg>'
    + '<figcaption>Same horizontal scale. Values below retain the stored precision.</figcaption></figure>';
}

function evInspector(row, index) {
  if (!row) return '<div class="ev-empty"><span class="ev-kicker">Record inspector</span><h3 id="ev-selected-title">Follow a point.</h3><p>Select a dot or a record to see what was compared, and where it came from.</p></div>';
  var verdict = evVerdict(row), flag = row.pass === false ? experimentFlagInfo(row) : null;
  var doi = evDoi(row.doi);
  var note = flag ? flag.story : row.name === 'hensen2015' ? 'The encoded interval [2.22, 2.62] sits below the quantum ceiling 2√2. Its lower edge also exceeds the local-hidden-variable ceiling 2. The experimental significance calculation is a separate argument.' : 'This is the verdict recorded in the benchmark metadata. Inspect the source for the exact statement, premises, and proof.';
  return '<div class="ev-inspector-head"><span class="ev-kicker">Record ' + (index + 1) + ' / ' + evRows.length + '</span><span class="ev-badge ev-' + verdict + '">' + (flag ? evEscape(flag.kind) : verdict === 'pass' ? '✓ recorded pass' : '? unscored') + '</span></div>'
    + '<h3 tabindex="-1" id="ev-selected-title">' + evEscape(row.display_name || row.name || 'Unnamed record') + '</h3><p class="ev-interpretation">' + evEscape(note) + '</p>'
    + evIntervalFigure(row) + '<div id="ev-record-review">' + evReviewDetails(row) + '</div>'
    + '<dl class="ev-facts"><div><dt>Stored value</dt><dd>' + evEscape(evNumber(row.value)) + ' <span>± ' + evEscape(evNumber(row.uncertainty)) + '</span></dd></div><div><dt>Unit</dt><dd>' + evEscape(row.unit || 'not recorded') + '</dd></div><div><dt>Stated band</dt><dd>' + evEscape(row.theory_bound || 'not recorded') + '</dd></div></dl>'
    + '<p class="ev-note">' + evEscape(row.theory_bound_name || '') + '</p><div class="ev-provenance"><span class="ev-kicker">Provenance supplied with this record</span><p>' + evEscape(row.reference || 'See the Lean source for reference details.') + '</p><p class="ev-note">' + evEscape(row.lab || 'Source not recorded') + (row.year ? ' · ' + evEscape(row.year) : '') + '</p>'
    + '<div class="ev-actions">' + (row.source_path ? '<button type="button" data-ev-source="' + index + '">Open Lean source ↗</button>' : '') + (doi ? '<a href="' + evEscape(doi) + '" target="_blank" rel="noopener">Read reference ↗</a>' : '<span class="ev-note">No DOI recorded</span>') + '</div></div>';
}

function evAtlas(items) {
  var plotted = items.filter(function(item) { return evRelative(item.row) !== null; });
  if (!plotted.length) return '<div class="ev-empty"><h3>No plottable uncertainty here.</h3><p>The ' + items.length + ' matching records remain in the list. A position requires a nonzero value and positive, finite uncertainty.</p></div>';
  var domains = [...new Set(plotted.map(function(i) { return i.row.domain || ''; }))].sort();
  var min = Math.min(-3, Math.floor(Math.min.apply(null, plotted.map(function(i) { return Math.log10(evRelative(i.row)); }))));
  var max = Math.max(0, Math.ceil(Math.max.apply(null, plotted.map(function(i) { return Math.log10(evRelative(i.row)); }))));
  var W = 690, H = domains.length * 52 + 66, left = 154, width = 508;
  var out = '<div class="ev-atlas-scroll" tabindex="0" role="region" aria-label="Uncertainty atlas; scroll horizontally on small screens"><svg class="ev-atlas" viewBox="0 0 ' + W + ' ' + H + '" role="group" aria-label="Relative uncertainty by domain. Select a dot; use left and right arrows to move between dots.">';
  for (var tick = max; tick >= min; tick -= Math.max(1, Math.ceil((max-min)/5))) {
    var tx = left + (max-tick)/(max-min)*width;
    out += '<line x1="' + tx + '" x2="' + tx + '" y1="26" y2="' + (H-32) + '" stroke="var(--border)"/><text x="' + tx + '" y="17" text-anchor="middle">10<tspan baseline-shift="super" font-size="9">' + tick + '</tspan></text>';
  }
  domains.forEach(function(domain, d) {
    var y = 50 + d*52;
    out += '<rect x="0" y="' + (y-22) + '" width="690" height="48" fill="var(--text)" opacity="' + (d%2 ? '.015' : '.035') + '"/><text x="10" y="' + (y+4) + '">' + evEscape(evDomain(domain)) + '</text>';
    plotted.filter(function(i) { return (i.row.domain || '') === domain; }).forEach(function(item, j) {
      var x = left + (max-Math.log10(evRelative(item.row)))/(max-min)*width, cy = y + ((j%5)-2)*6;
      var selected = item.index === evState.selected, tab = selected || (!plotted.some(function(p) { return p.index === evState.selected; }) && item === plotted[0]);
      out += '<g class="ev-point ev-' + evVerdict(item.row) + '" role="button" tabindex="' + (tab ? '0' : '-1') + '" data-ev-select="' + item.index + '" aria-pressed="' + selected + '" aria-label="' + evEscape(item.row.display_name || item.row.name) + ', ' + evVerdict(item.row) + ', relative uncertainty ' + evRelative(item.row).toExponential(2) + '"><title>' + evEscape(item.row.display_name || item.row.name) + '</title><circle class="ev-point-hit" cx="' + x + '" cy="' + cy + '" r="11" fill="transparent"/>' + (item.row.pass === false ? '<rect class="ev-point-dot" x="' + (x-4) + '" y="' + (cy-4) + '" width="8" height="8" transform="rotate(45 ' + x + ' ' + cy + ')"/>' : '<circle class="ev-point-dot" cx="' + x + '" cy="' + cy + '" r="' + (selected ? 7 : 4) + '"/>') + (selected ? '<circle cx="' + x + '" cy="' + cy + '" r="11" fill="none" stroke="var(--text)"/>' : '') + '</g>';
    });
  });
  return out + '<text x="154" y="' + (H-7) + '">Larger relative uncertainty</text><text x="662" y="' + (H-7) + '" text-anchor="end">Smaller →</text></svg></div><p class="ev-note ev-plot-note">' + plotted.length + ' plotted · ' + (items.length-plotted.length) + ' without usable relative uncertainty. Position = uncertainty / |value|; vertical offsets separate nearby dots. Use ← → on a focused dot to explore. Precision alone does not establish validation strength.</p>';
}

function evChecksHtml() {
  var rows = [];
  if (typeof FORMAL_BOUNDS !== 'undefined' && typeof PHYS_DATASETS !== 'undefined') FORMAL_BOUNDS.forEach(function(fb) {
    if (!fb.bound) return;
    var ds = PHYS_DATASETS[fb.dataset];
    if (ds) (ds.entries || []).forEach(function(entry) {
      if ((fb.matchSymbols || []).includes(entry.symbol)) rows.push({ fb: fb, entry: entry, ds: ds, result: checkBound(fb, entry) });
    });
  });
  var pass = rows.filter(function(r) { return r.result.status === 'pass'; }).length;
  var fail = rows.filter(function(r) { return r.result.status === 'fail'; }).length;
  var out = '<div class="ev-section-heading"><div><span class="ev-kicker">A separate dataset</span><h3>What does this browser actually check?</h3></div><div class="ev-check-totals"><b>' + pass + '</b> pass <b>' + fail + '</b> fail <b>' + (rows.length-pass-fail) + '</b> unevaluated</div></div>'
    + '<p class="ev-intro">These comparisons use values bundled with the website. Lower bounds test value − uncertainty &gt; threshold; equality checks allow a difference of three uncertainties. With zero uncertainty, the existing fallback allows an absolute difference up to 0.03. A Bell row also checks its upper edge. Range and tension entries require comparison logic that this checker does not implement.</p><p class="ev-note">This is a JavaScript calculation, separate from the benchmark ledger and from running Lean. A passing result concerns the displayed rule, including its assumptions and tolerances.</p><div class="ev-check-list">';
  rows.forEach(function(r) {
    var state = r.result.status === 'pass' ? 'pass' : r.result.status === 'fail' ? 'flagged' : 'unscored';
    out += '<article class="ev-check"><div><h4>' + evEscape(r.fb.name) + '</h4><p class="ev-note">' + evEscape(r.entry.symbol) + ' = ' + evEscape(evNumber(r.entry.value)) + ' ± ' + evEscape(evNumber(r.entry.uncertainty)) + ' ' + evEscape(r.entry.unit || r.fb.unit || '') + '</p><p>' + evEscape(r.fb.bound.label || '') + '</p></div><span class="ev-badge ev-' + state + '">' + (state === 'pass' ? '✓ pass' : state === 'flagged' ? '× fail' : '? unevaluated') + '</span><p class="ev-check-detail">' + (r.result.details || []).map(evEscape).join('<br>') + '</p><div class="ev-actions"><button type="button" data-ev-bound="' + evEscape(r.fb.id) + '">Open Lean source ↗</button>' + (/^https?:\/\//.test(r.ds.sourceUrl || '') ? '<a href="' + evEscape(r.ds.sourceUrl) + '" target="_blank" rel="noopener">Dataset reference ↗</a>' : '') + '</div></article>';
  });
  return out + (rows.length ? '' : '<p class="ev-empty">Bundled comparisons are unavailable.</p>') + '</div>';
}

function evShell(bundle) {
  var rows = bundle && Array.isArray(bundle.experiments) ? bundle.experiments : [], verdicts = experimentVerdicts(bundle);
  var domains = [...new Set(rows.map(function(r) { return r.domain || ''; }))].sort();
  var stories = [
    {name:'hensen2015', title:'A quantum ceiling', tag:'01 / Agreement', copy:'A Bell experiment fits below 2√2. What, exactly, has been checked?', icon:'⌁'},
    {name:'bbn_lithium7_observed', title:'The missing lithium', tag:'02 / Open tension', copy:'The observed abundance and the encoded prediction remain apart.', icon:'↔'},
    {name:'alpha_inverse_mutant_rejected', title:'A number, corrupted', tag:'03 / Negative control', copy:'Transpose two digits. Does the stated band notice the difference?', icon:'±'}
  ];
  var storyHtml = '';
  stories.forEach(function(s) {
    var index = rows.findIndex(function(r) { return r.name === s.name; });
    if (index >= 0) storyHtml += '<button class="ev-story" type="button" data-ev-story="' + index + '"><span class="ev-kicker">' + s.tag + '</span><span class="ev-story-title">' + s.title + '<span aria-hidden="true">' + s.icon + '</span></span><span>' + s.copy + '</span><span class="ev-story-link">Explore this record ↗</span></button>';
  });
  var out = '<div class="ev-report"><header class="ev-hero"><div><span class="ev-kicker">PhysProof / Empirical evidence</span><h2 id="ev-title">Where the proof <br>meets the world<span>.</span></h2><p>Every comparison has a story.<br>A number. A chosen band.<br>And a claim whose reach we can inspect.</p><a href="/validation-as-proof" target="_blank" rel="noopener">How validation becomes a proof ↗</a></div><div class="ev-census"><span class="ev-kicker">The recorded ledger</span><div class="ev-big-number">' + (bundle ? verdicts.total : '—') + '</div><div class="ev-count-label">benchmark records</div><div class="ev-census-bar" aria-hidden="true"><span style="flex:' + verdicts.pass + '"></span><i style="flex:' + verdicts.fail + '"></i><em style="flex:' + verdicts.unscored + '"></em></div><div class="ev-counts"><span><b>' + verdicts.pass + '</b> recorded pass</span><span><b>' + verdicts.fail + '</b> flagged</span>' + (verdicts.unscored ? '<span><b>' + verdicts.unscored + '</b> unscored</span>' : '') + '</div><p class="ev-note">Measurements, theoretical identities, self-measurements, and controls. These are records, not a count of independent experiments.</p>' + (bundle && bundle.generated ? '<p class="ev-stamp">Index generated <time>' + evEscape(String(bundle.generated).slice(0,16).replace('T',' ')) + ' UTC</time></p>' : '') + '</div></header>';
  out += '<div id="ev-review-summary" aria-live="polite">' + evReviewSummary() + '</div>';
  out += evUnificationMilestone();
  out += '<div class="ev-stories">' + storyHtml + '</div><nav class="ev-nav" aria-label="Evidence views"><button type="button" data-ev-mode="atlas" aria-pressed="true">Evidence atlas</button><button type="button" data-ev-mode="exceptions" aria-pressed="false">Read the exceptions <span>' + verdicts.fail + '</span></button><button type="button" data-ev-mode="checks" aria-pressed="false">Bundled checks</button></nav>';
  out += '<section id="ev-explore"><div class="ev-section-heading"><div><span class="ev-kicker" id="ev-view-kicker">Follow the evidence</span><h3 id="ev-view-title">From a constellation to one claim.</h3></div><span class="ev-map-key"><i></i> pass <i class="ev-key-flag"></i> flagged <i class="ev-key-unknown"></i> unscored</span></div><p class="ev-intro" id="ev-view-copy">Select a dot, follow a story, or search the ledger. The atlas places records by their reported relative uncertainty; the inspector shows the band each record actually uses.</p><div class="ev-controls"><label>Search the records<input id="ev-query" type="search" placeholder="Bell, lithium, a lab, a DOI…" autocomplete="off"></label><label>Domain<select id="ev-domain"><option value="">All domains</option>' + domains.map(function(d) { return '<option value="' + evEscape(d) + '">' + evEscape(evDomain(d)) + '</option>'; }).join('') + '</select></label><label>Recorded verdict<select id="ev-verdict"><option value="">All verdicts</option><option value="pass">Pass</option><option value="flagged">Flagged</option><option value="unscored">Unscored</option></select></label><button type="button" data-ev-reset>Reset</button></div><p id="ev-result-count" class="ev-note" role="status" aria-live="polite"></p><div class="ev-workbench"><div class="ev-main-column"><div id="ev-plot"></div><div id="ev-list"></div></div><aside class="ev-inspector" id="ev-inspector" aria-labelledby="ev-selected-title"></aside></div></section><section id="ev-checks" hidden>' + evChecksHtml() + '</section>';
  out += '<footer class="ev-footer"><div><span class="ev-kicker">Reading the evidence</span><h3>A green result has a boundary.</h3><p>A consistency proof establishes its encoded comparison under its premises. The source, uncertainty model, physical interpretation, and sensitivity to a wrong value each deserve their own inspection.</p></div><div><p>The atlas uses the extracted benchmark metadata. Diagrams use approximate browser arithmetic; the stored numbers and source links are available in each record. A failing comparison can be a control, a mismatch, or a physical tension.</p><a href="/validation" target="_blank" rel="noopener">Open the full validation catalogue ↗</a></div></footer></div>';
  return out;
}

function evRefresh() {
  var items = evFiltered(evRows, evState);
  if (!items.some(function(i) { return i.index === evState.selected; })) evState.selected = items.length ? items[0].index : -1;
  var count = document.getElementById('ev-result-count');
  if (!count) return;
  count.textContent = items.length + ' matching records · ' + evRows.length + ' available to explore';
  document.getElementById('ev-plot').innerHTML = evState.mode === 'exceptions' ? '' : evAtlas(items);
  var list = items.slice(0, evState.limit).map(function(item) {
    var r = item.row, flag = r.pass === false ? experimentFlagInfo(r) : null;
    return '<button type="button" class="ev-record ev-' + evVerdict(r) + '" data-ev-select="' + item.index + '" aria-pressed="' + (evState.selected === item.index) + '"><span class="ev-record-glyph" aria-hidden="true">' + (r.pass === true ? '✓' : r.pass === false ? '△' : '?') + '</span><span><strong>' + evEscape(r.display_name || r.name) + '</strong><span class="ev-record-meta">' + evEscape(flag ? flag.kind : evDomain(r.domain)) + ' · ' + evEscape(r.year || 'year unknown') + '</span>' + (evState.mode === 'exceptions' && flag ? '<span class="ev-record-story">' + evEscape(flag.story) + '</span>' : '') + '</span><span aria-hidden="true">↗</span></button>';
  }).join('');
  document.getElementById('ev-list').innerHTML = '<div class="ev-list-heading"><h4>' + (evState.mode === 'exceptions' ? 'Different reasons to stay visible' : 'The record ledger') + '</h4><span>' + Math.min(items.length, evState.limit) + ' / ' + items.length + '</span></div>' + (list || '<div class="ev-empty"><h3>No matching records.</h3><p>Try a shorter search or reset the filters.</p></div>') + (items.length > evState.limit ? '<button class="ev-more" type="button" data-ev-more>Show 12 more records</button>' : '');
  document.getElementById('ev-inspector').innerHTML = evInspector(evRows[evState.selected], evState.selected);
}

function evSetMode(mode) {
  evState.mode = mode;
  document.getElementById('ev-explore').setAttribute('data-mode', mode);
  document.getElementById('ev-explore').hidden = mode === 'checks';
  document.getElementById('ev-checks').hidden = mode !== 'checks';
  document.querySelectorAll('#validation-modal [data-ev-mode]').forEach(function(b) { b.setAttribute('aria-pressed', String(b.getAttribute('data-ev-mode') === mode)); });
  if (mode !== 'checks') {
    evState.verdict = mode === 'exceptions' ? 'flagged' : '';
    evState.query = ''; evState.domain = ''; evState.limit = 12;
    document.getElementById('ev-query').value = '';
    document.getElementById('ev-domain').value = '';
    document.getElementById('ev-verdict').value = evState.verdict;
    document.getElementById('ev-verdict').disabled = mode === 'exceptions';
    document.getElementById('ev-view-title').textContent = mode === 'exceptions' ? 'Disagreement is part of the evidence.' : 'From a constellation to one claim.';
    document.getElementById('ev-view-copy').textContent = mode === 'exceptions' ? 'A flagged row is a starting point for interpretation. Read each comparison in its own context: a planted error, an idealized model, or an unresolved physical tension.' : 'Select a dot, follow a story, or search the ledger. The atlas places records by their reported relative uncertainty; the inspector shows the band each record actually uses.';
    evRefresh();
  }
}

function evBind(body) {
  body.oninput = function(event) {
    if (event.target.id !== 'ev-query') return;
    evState.query = event.target.value; evState.limit = 12; evRefresh();
  };
  body.onchange = function(event) {
    if (event.target.id === 'ev-domain') evState.domain = event.target.value;
    else if (event.target.id === 'ev-verdict') evState.verdict = event.target.value;
    else return;
    evState.limit = 12; evRefresh();
  };
  body.onclick = function(event) {
    var target = event.target.closest('[data-ev-select], [data-ev-story], [data-ev-mode], [data-ev-source], [data-ev-more], [data-ev-reset], [data-ev-bound]');
    if (!target || !body.contains(target)) return;
    if (target.hasAttribute('data-ev-bound')) { var fb = FORMAL_BOUNDS.find(function(b) { return b.id === target.getAttribute('data-ev-bound'); }); if (fb) { closeModal('validation-modal'); openLeanFile(leanModulePath(fb.leanModule)); } return; }
    if (target.hasAttribute('data-ev-mode')) { evSetMode(target.getAttribute('data-ev-mode')); return; }
    if (target.hasAttribute('data-ev-reset')) { evSetMode(evState.mode); return; }
    if (target.hasAttribute('data-ev-source')) { var r = evRows[Number(target.getAttribute('data-ev-source'))]; if (r && r.source_path) { closeModal('validation-modal'); openLeanFile(r.source_path); } return; }
    if (target.hasAttribute('data-ev-more')) { var previous = evState.limit; evState.limit += 12; evRefresh(); var next = body.querySelectorAll('.ev-record')[previous]; if (next) next.focus(); return; }
    var story = target.hasAttribute('data-ev-story'), index = Number(target.getAttribute(story ? 'data-ev-story' : 'data-ev-select'));
    if (!evRows[index]) return;
    if (story) evSetMode('atlas');
    evState.selected = index; evRefresh();
    if (story || window.matchMedia('(max-width: 760px)').matches) document.getElementById('ev-selected-title').focus({preventScroll:false});
    else { var nextTarget = body.querySelector((target.classList.contains('ev-point') ? '.ev-point' : '.ev-record') + '[data-ev-select="' + index + '"]'); if (nextTarget) nextTarget.focus({preventScroll:true}); }
  };
  body.onkeydown = function(event) {
    var point = event.target.closest('.ev-point');
    if (!point) return;
    var key = event.key;
    if (key === 'Enter' || key === ' ') { event.preventDefault(); point.dispatchEvent(new MouseEvent('click', {bubbles:true})); return; }
    if (key !== 'ArrowLeft' && key !== 'ArrowRight') return;
    event.preventDefault();
    var points = Array.from(body.querySelectorAll('.ev-point')), index = points.indexOf(point), next = points[(index + (key === 'ArrowRight' ? 1 : -1) + points.length)%points.length];
    evState.selected = Number(next.getAttribute('data-ev-select')); evRefresh();
    body.querySelector('.ev-point[data-ev-select="' + evState.selected + '"]').focus({preventScroll:true});
  };
}

function evRenderLoaded() {
  var body = document.getElementById('validation-modal-body');
  if (!body) return;
  var bundle = intelData && intelData.experiment_benchmark;
  evRows = bundle && Array.isArray(bundle.experiments) ? bundle.experiments : [];
  evState = { query:'', domain:'', verdict:'', selected:evRows.findIndex(function(r) { return r.name === 'hensen2015'; }), limit:12, mode:'atlas' };
  body.innerHTML = evShell(bundle);
  if (!bundle || !Array.isArray(bundle.experiments)) {
    body.querySelector('.ev-census').innerHTML = '<span class="ev-kicker">The recorded ledger</span><h3>Record data unavailable.</h3><p>No benchmark index was supplied. The separate bundled checks remain accessible.</p>';
  }
  evBind(body); evRefresh();
  evLoadReviews();
  if (body.parentElement) body.parentElement.scrollTop = 0;
}
`;
