// Source-bounded explanations and host telemetry. Embedded as actual client code.
import { SURFACE_RECEIPT } from '../lib/surface-receipt.js';
export const SURFACE_REFRESH_JS = 'var surfaceReceipt = ' + JSON.stringify(SURFACE_RECEIPT) + ';\n' + String.raw`
function surfaceEsc(value) { return esc(String(value == null ? "" : value)); }
function surfaceSource(path, label) {
  return '<a href="/api/file?path=' + encodeURIComponent(path) + '" target="_blank" rel="noopener">' + surfaceEsc(label) + ' ↗</a>';
}
function buildLogoContent() {
  return '<h2 id="logo-dialog-title">A loop still being built</h2>'
    + '<p>Inspired by Wheeler’s participatory-universe image, the mark connects formal proof with physical inquiry. The open loop expresses the research program; individual theorems establish its results.</p>'
    + '<dl class="surface-definitions"><dt>Filled dot · Bit</dt><dd>Formal statements and proof terms that Lean can check.</dd><dt>Open dot · It</dt><dd>The physical world our models seek to describe, with room for new evidence.</dd><dt>Broken turnstile</dt><dd>The distance between a stated claim and a completed proof. The Yang–Mills mass gap remains open.</dd><dt>Rainbow arch</dt><dd>The project’s mathematical strands coming together, with a nod to spectral theory.</dd></dl>'
    + '<details><summary>What the symbolism establishes</summary><p>The mark is an analogy. The AWARENESS theorem establishes a specified structural property of the project’s model. It establishes neither consciousness nor the formal system’s own consistency.</p>'
    + surfaceSource('PhysProof/Foundations/Awareness/PhysProof.lean', 'Read the AWARENESS statement') + '</details>';
}
function buildItFromBitContent() {
  var r = surfaceReceipt;
  return '<h2 id="itfrombit-title">It from Bit: the checked result</h2>'
    + '<p>For a finite spectrum of natural-number energy levels, PhysProof proves that its formal gap condition holds exactly when a concrete Brainfuck detector returns <code>[1]</code> on the specified encoding, given sufficient execution fuel.</p>'
    + '<div class="surface-proof-path" aria-label="Spectrum, encoding, detector, output"><span>Finite spectrum</span><b>→</b><span>Encoding</span><b>→</b><span>Detector</span><b>→</b><span>[1] ⇔ gap</span></div>'
    + '<section class="surface-card"><h3>Trust and encoding</h3><p><span class="surface-badge">' + (r.verified ? 'Build checked' : 'Verification unavailable') + '</span> '
    + (r.verified ? 'The build guards pass for these sources: no unfinished proof or project axiom in the detector theorems’ dependency closure. Standard Lean foundations remain: propext, Classical.choice and Quot.sound.' : 'A matching build receipt is required before displaying a verified trust claim.') + '</p>'
    + '<p class="surface-note">Receipt ' + surfaceEsc(r.checked_at || 'unavailable') + ' · revision <code>' + surfaceEsc((r.revision || 'unknown').slice(0, 12)) + '</code> · ' + surfaceEsc(r.scope || '') + ' · <a href="' + surfaceEsc(r.receipt) + '" target="_blank" rel="noopener">Build receipt ↗</a></p>'
    + '<details><summary>Exact condition and a small example</summary><p>The spectrum contains 0, has an occupied level at or above an integer Δ ≥ 2, and every occupied level is either 0 or at least Δ. The unary encoding uses 2 for a present level, 1 for an absent level and 0 as its terminator.</p><p>Example: the spectrum <code>[0, 2]</code> encodes as <code>[2, 1, 2, 0]</code> and has gap witness Δ = 2. <code>[0, 1]</code> fails this condition. This is a convention of the finite model.</p><p>The main theorem requires fuel ≥ 25 × encoding length + 1200. A separate 19-instruction detector works on valid encodings; no minimality claim is made.</p></details>'
    + '<p>' + surfaceSource('PhysProof/Foundations/ItFromBit/ItFromBit.lean', 'Statement and build guards') + ' · ' + surfaceSource('PhysProof/Foundations/ItFromBit/ShortGapDetector.lean', 'Short detector') + '</p></section>'
    + '<section class="surface-card"><h3>Open bridge to physics</h3><p>The encoding and finite model matter. This result does not establish Wheeler’s philosophical thesis or solve the Yang–Mills problem. The constructive Yang–Mills endpoint still depends on a named, unproved axiom.</p><p>' + surfaceSource('PhysProof/Targets/YangMillsMassGap.lean', 'Open Yang–Mills endpoint') + ' · <a href="/openai-math#workshop">Follow the proof workshop →</a></p></section>'
    + '<details><summary>Other boundaries worth keeping clear</summary><p>Bell’s theorem constrains models satisfying its local hidden-variable assumptions; it does not rule out every deterministic theory. The dashboard’s graph connectivity is a dependency-graph statistic, not a physical mass gap. Machine power is CPU package telemetry, not a measurement of energy per proof.</p><p>' + surfaceSource('PhysProof/Physics/Quantum/BellTheorem.lean', 'Bell assumptions') + ' · <a href="/glossary#it-from-bit">Glossary</a></p></details>';
}
function openSurfaceDialog(id, trigger) {
  var body = document.getElementById(id === 'logo-tooltip' ? 'logo-content' : 'itfrombit-content');
  if (body) body.innerHTML = id === 'logo-tooltip' ? buildLogoContent() : buildItFromBitContent();
  openModal(id, trigger);
}
function telemetryState(samples, now) {
  var s = samples && samples.length ? samples[samples.length - 1] : null;
  // Collector timestamps are UTC; received_at is only a legacy fallback.
  var time = s && Date.parse(s.sampled_at || s.received_at || '');
  var age = Number.isFinite(time) ? Math.max(0, (now - time) / 1000) : Infinity;
  return {sample:s || {}, age:age, state:age > 300 ? 'unavailable' : age > 60 ? 'stale' : 'fresh'};
}
function metricValue(value, unit, digits) {
  return typeof value === 'number' && Number.isFinite(value) ? value.toFixed(digits == null ? 1 : digits) + (unit ? ' ' + unit : '') : 'Unavailable';
}
function renderTelemetryHeader() {
  var t = telemetryState(appData && appData.sysmetrics, Date.now()), s = t.sample;
  var live = (typeof currentView !== 'undefined' ? currentView === 'live' : location.pathname === '/live');
  var label = t.state === 'fresh' ? 'Host telemetry' : 'Host telemetry ' + t.state;
  var age = Number.isFinite(t.age) ? Math.floor(t.age) + 's ago' : 'No sample';
  return '<div class="host-status ' + (live ? 'host-status-row' : 'host-status-chip') + '" data-freshness="' + t.state + '">'
    + '<span class="host-state"><i aria-hidden="true"></i><strong>' + label + '</strong></span>'
    + (live && t.state !== 'unavailable' ? '<span>CPU <b>' + metricValue(s.cpu_avg, '%') + '</b></span><span>RAM available <b>' + metricValue(s.mem_avail_gb, 'GiB') + '</b></span><span>' + (t.state === 'fresh' ? (s.lake_building === true ? 'Build process observed' : s.lake_building === false ? 'No build process' : 'Build state unknown') : 'Build state unknown') + '</span>' : '')
    + '<span class="host-age">' + age + '</span><button type="button" onclick="openTelemetry(this)" aria-haspopup="dialog">Details</button></div>';
}
function refreshTelemetry() {
  var el = document.getElementById('host-status-slot');
  if (!el) return;
  // Preserve the Details button (and keyboard focus) while replacing passive text.
  var next = document.createElement('div'); next.innerHTML = renderTelemetryHeader();
  var previousButton = el.querySelector('button'), button = next.querySelector('button');
  if (previousButton && button) button.replaceWith(previousButton);
  el.replaceChildren(next.firstElementChild);
  var state = telemetryState(appData && appData.sysmetrics, Date.now()).state;
  var announcer = document.getElementById('host-state-announcement');
  if (announcer && el.dataset.state && el.dataset.state !== state) announcer.textContent = 'Host telemetry ' + state;
  el.dataset.state = state;
}
var telemetryFahrenheit = false;
function openTelemetry(trigger) {
  renderTelemetryDetails(); openModal('host-details-modal', trigger);
}
function telemetryChart(samples, key, label, max) {
  var values = samples.map(function(s) { return s[key]; });
  var valid = values.filter(function(v) { return typeof v === 'number' && Number.isFinite(v); });
  if (!valid.length) return '<p>' + surfaceEsc(label) + ': unavailable</p>';
  var ceiling = max || Math.max(1, Math.max.apply(null, valid));
  var commands = [], drawing = false, points = [];
  var times = samples.map(function(s) { return Date.parse(s.sampled_at || s.received_at || ''); });
  var timed = times.length > 1 && times.every(Number.isFinite) && times[times.length-1] > times[0];
  values.forEach(function(v, i) {
    if (typeof v !== 'number' || !Number.isFinite(v)) { drawing = false; return; }
    if (timed && i && times[i]-times[i-1] > 60000) drawing = false;
    var x = timed ? (times[i]-times[0])*300/(times[times.length-1]-times[0]) : i*300/Math.max(1,values.length-1);
    var y = 50 - Math.min(ceiling, Math.max(0, v)) / ceiling * 48;
    commands.push((drawing ? 'L' : 'M') + x.toFixed(1) + ',' + y.toFixed(1));
    points.push('<circle cx="'+x.toFixed(1)+'" cy="'+y.toFixed(1)+'" r="1.6" fill="currentColor"/>'); drawing = true;
  });
  return '<figure class="host-chart"><figcaption>' + surfaceEsc(label) + ' · 0–' + ceiling.toFixed(0) + '</figcaption><svg viewBox="0 0 300 54" role="img" aria-label="' + surfaceEsc(label) + '; missing samples leave gaps"><path d="' + commands.join(' ') + '" fill="none" stroke="currentColor" stroke-width="2"/>' + points.join('') + '</svg></figure>';
}
function renderTelemetryDetails() {
  var samples = appData && appData.sysmetrics || [], t = telemetryState(samples, Date.now()), s = t.sample;
  var body = document.getElementById('host-details-body'); if (!body) return;
  var activeId = body.contains(document.activeElement) ? document.activeElement.id : '';
  var pressure = s.pressure || {};
  var rows = [['Logical processors',metricValue(s.cpu_count,'',0)],['CPU utilization',metricValue(s.cpu_avg,'%')],['Available / total RAM',metricValue(s.mem_avail_gb,'GiB') + ' / ' + metricValue(s.mem_total_gb,'GiB')],['CPU package power',metricValue(s.pkg_watts,'W')],['CPU package temperature',metricValue(s.cpu_temp == null ? null : telemetryFahrenheit ? s.cpu_temp : (s.cpu_temp-32)*5/9,telemetryFahrenheit ? '°F' : '°C')],['Lean processes / RAM',metricValue(s.lean_count,'',0) + ' / ' + metricValue(s.lean_rss_gb,'GiB',2)],['Load average (1 minute)',metricValue(s.load && s.load[0],'')],['Disk read / write',metricValue(s.disk_read_mbs,'MiB/s') + ' / ' + metricValue(s.disk_write_mbs,'MiB/s')],['Swap occupied',metricValue(s.swap_used_gb,'GiB')],['Swap in / out',metricValue(s.swap_in_mibs,'MiB/s',3) + ' / ' + metricValue(s.swap_out_mibs,'MiB/s',3)]];
  ['cpu','memory','io'].forEach(function(k) { rows.push([k.toUpperCase() + ' pressure · some / full (10s)',metricValue(pressure[k] && pressure[k].some,'%') + ' / ' + metricValue(pressure[k] && pressure[k].full,'%')]); });
  var first = samples[0] || {}, start = first.sampled_at || first.received_at;
  body.innerHTML = '<h2 id="host-details-title">The machine behind the work</h2><p><span class="surface-badge">' + surfaceEsc(t.state) + '</span> Host-wide measurements. CPU activity does not establish an active agent or a mathematical result.</p><p class="surface-note">Snapshot ' + surfaceEsc(s.sampled_at || s.received_at || 'unavailable') + '. ' + (t.state === 'fresh' ? 'Fresh within 60 seconds.' : 'Last values are historical; current activity is unknown.') + '</p><div class="surface-actions"><button id="host-refresh-snapshot" onclick="renderTelemetryDetails()">Refresh snapshot</button><button id="host-toggle-units" onclick="telemetryFahrenheit=!telemetryFahrenheit;renderTelemetryDetails()">Show ' + (telemetryFahrenheit ? '°C' : '°F') + '</button></div>'
    + '<dl class="host-metrics">' + rows.map(function(r) { return '<div><dt>' + surfaceEsc(r[0]) + '</dt><dd>' + surfaceEsc(r[1]) + '</dd></div>'; }).join('') + '</dl>'
    + '<details open><summary>Recent samples</summary><p class="surface-note">' + surfaceEsc(start || 'No start time') + ' → ' + surfaceEsc(s.sampled_at || s.received_at || 'No end time') + ' · ' + samples.length + ' samples. Gaps mean missing data; CPU scale is fixed.</p>' + telemetryChart(samples,'cpu_avg','CPU %',100) + telemetryChart(samples,'pkg_watts','CPU package W') + '</details>'
    + '<details><summary>Build and agent evidence</summary><p>' + (t.state === 'fresh' && s.lake_building === true ? 'Lake process observed. ' : 'No current build claim. ') + 'Elapsed time: ' + metricValue(s.build_elapsed_s,'s',0) + '. Reported jobs: ' + metricValue(s.build_completed,'',0) + ' / ' + metricValue(s.build_total,'',0) + '.</p><p>Last verified build revision: <code>' + surfaceEsc(s.verified_build_revision || 'Unavailable') + '</code></p>'
    + ((s.agent_heartbeats || []).filter(function(a) { return Date.now()-Date.parse(a.reported_at) <= Math.min(300,a.ttl_seconds || 120)*1000; }).map(function(a) { return '<p>' + surfaceEsc(a.agent) + ' · ' + surfaceEsc(a.phase) + ' · reported ' + surfaceEsc(a.reported_at) + ' · expires after ' + surfaceEsc(a.ttl_seconds) + 's</p>'; }).join('') || '<p>No fresh attributed agent heartbeat. Historical feed events are not worker liveness.</p>') + '</details><p class="surface-note">Pressure is the fraction of time tasks wait for CPU, memory or I/O: “some” means at least one task is stalled; “full” means all non-idle tasks are stalled. Package power excludes the rest of the machine. Swap traffic measures movement; occupancy alone does not mean current pressure.</p>';
  if (activeId && document.getElementById(activeId)) document.getElementById(activeId).focus();
}
setInterval(function() { if (!document.hidden) refreshTelemetry(); }, 5000);
`;

export const SURFACE_REFRESH_CSS = String.raw`
button.logo-wrap {background:transparent;border:0;padding:0;color:inherit;cursor:pointer;flex-shrink:0}
button.itfrombit-trigger {font:inherit;color:inherit;background:none;border:0;padding:0;text-align:left}
.surface-dialog {max-width:680px!important;width:calc(100vw - 32px);font-size:15px;line-height:1.65}
.surface-dialog h2 {font-size:25px;margin:0 40px 14px 0}.surface-dialog h3{font-size:18px;margin:0 0 8px}
.surface-dialog p{margin:10px 0}.surface-dialog details{margin-top:14px}.surface-dialog summary{cursor:pointer;font-weight:600;min-height:30px}
.surface-definitions dt{font-weight:700;color:var(--accent)}.surface-definitions dd{margin:0 0 14px}
.surface-note{font-size:12px;color:var(--text3);overflow-wrap:anywhere}.surface-badge{display:inline-block;border:1px solid var(--border);border-radius:20px;padding:1px 9px;color:var(--green);font-size:12px}
.surface-card{padding:16px;border:1px solid var(--border);border-radius:10px;margin:16px 0;background:var(--bg2)}
.surface-proof-path{display:flex;gap:10px;align-items:center;justify-content:space-between;flex-wrap:wrap;padding:16px 0;color:var(--green)}
.surface-actions{display:flex;gap:8px;flex-wrap:wrap}.surface-actions button,.host-status button{background:var(--bg2);border:1px solid var(--border);color:var(--text);border-radius:6px;padding:5px 10px;font:inherit;cursor:pointer}
.host-status{display:flex;gap:16px;align-items:center;flex-wrap:wrap;font-size:12px;line-height:1.4;color:var(--text2);padding:7px 0;border-top:1px solid var(--border)}
.live-status-bar{display:flex;flex-wrap:wrap;align-items:center;gap:4px 24px;flex-shrink:0;padding:4px 12px 8px}
.live-status-bar #host-status-slot{min-width:0}.sc-live .host-status{border-top:0;padding:5px 0}
.live-status-bar .pp-summary-links{flex:1 1 380px;width:auto;min-width:0;border-top:0;padding-top:0}
.live-status-bar #progress-summary{flex:1 1 260px;min-width:0}
.live-status-bar .pp-summary-links a{white-space:normal;overflow-wrap:anywhere}
.live-status-bar .pp-summary-links a>strong{flex-shrink:0;white-space:nowrap}
.live-status-bar .pp-summary-full{min-width:0}
.host-status-chip{justify-content:flex-end;font-size:11px;border:0;padding:3px 0}.host-state{display:flex;align-items:center;gap:7px}.host-state i{width:6px;height:6px;border-radius:50%;background:var(--green)}
.host-status[data-freshness=stale] .host-state i{background:var(--amber)}.host-status[data-freshness=unavailable] .host-state i{background:var(--text3)}.host-age{color:var(--text3)}
.host-metrics{display:grid;grid-template-columns:1fr 1fr;gap:14px}.host-metrics div{border-bottom:1px solid var(--border);padding-bottom:8px}.host-metrics dt{color:var(--text3);font-size:12px}.host-metrics dd{margin:2px 0;font-variant-numeric:tabular-nums}
.host-chart{margin:12px 0}.host-chart svg{width:100%;height:75px;color:var(--accent)}.host-chart figcaption{font-size:12px;color:var(--text3)}
.surface-sr-only{position:absolute;width:1px;height:1px;overflow:hidden;clip-path:inset(50%)}
@media(max-width:599px){.surface-dialog{padding:20px!important;font-size:14px}.host-status-row{gap:6px 12px;font-size:11px}.host-status-row .host-age{margin-left:auto}.host-metrics{grid-template-columns:1fr}.host-status-chip{padding:1px 0}.host-status-chip .host-age{display:none}}
@media(max-height:500px){.host-status-row>span:not(.host-state){display:none}.host-status-row{padding:2px 0}}
@media(prefers-reduced-motion:reduce){.surface-proof-path *{animation:none!important;transition:none!important}}
`;
