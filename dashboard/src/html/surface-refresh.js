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
function telemetrySamples(samples, now) {
  var byTime = new Map();
  (Array.isArray(samples) ? samples : []).forEach(function(s) {
    if (!s || typeof s !== 'object') return;
    var time = Date.parse(s.sampled_at || s.received_at || '');
    // Bad clocks and late deliveries must not manufacture current activity.
    if (Number.isFinite(time) && time <= now + 5000) byTime.set(time, s);
  });
  return Array.from(byTime.keys()).sort(function(a,b) { return a-b; }).map(function(t) { return byTime.get(t); });
}
function telemetryState(samples, now) {
  var ordered = telemetrySamples(samples, now);
  var s = ordered.length ? ordered[ordered.length - 1] : null;
  // Collector timestamps are UTC; received_at is only a legacy fallback.
  var time = s && Date.parse(s.sampled_at || s.received_at || '');
  var age = Number.isFinite(time) ? Math.max(0, (now - time) / 1000) : Infinity;
  return {sample:s || {}, age:age, state:age > 300 ? 'unavailable' : age > 60 ? 'stale' : 'fresh'};
}
function metricValue(value, unit, digits) {
  return typeof value === 'number' && Number.isFinite(value) ? value.toFixed(digits == null ? 1 : digits) + (unit ? ' ' + unit : '') : 'Unavailable';
}
function telemetryNumber(value) { return typeof value === 'number' && Number.isFinite(value) && value >= 0 ? value : null; }
function telemetryDuration(seconds) {
  if (telemetryNumber(seconds) === null) return 'unavailable';
  if (seconds < 60) return Math.floor(seconds) + 's';
  if (seconds < 3600) return Math.floor(seconds / 60) + 'm ' + Math.floor(seconds % 60) + 's';
  return Math.floor(seconds / 3600) + 'h ' + Math.floor(seconds % 3600 / 60) + 'm';
}
function telemetryWindow(samples) {
  if (samples.length < 2) return samples.length ? '1 recorded sample' : 'No recorded samples';
  var span = (Date.parse(samples[samples.length-1].sampled_at || samples[samples.length-1].received_at) - Date.parse(samples[0].sampled_at || samples[0].received_at)) / 1000;
  return telemetryDuration(span) + ' history · ' + samples.length + ' samples';
}
function telemetryTrend(samples, key, unit) {
  var valid = samples.filter(function(s) { return telemetryNumber(s[key]) !== null; });
  if (valid.length < 2 || telemetryNumber(samples[samples.length-1] && samples[samples.length-1][key]) === null) return 'Trend unavailable';
  var delta = valid[valid.length-1][key] - valid[0][key];
  return (Math.abs(delta) < 0.05 ? 'Steady' : (delta > 0 ? '↑ ' : '↓ ') + Math.abs(delta).toFixed(1) + ' ' + unit) + ' across window';
}
function telemetrySpark(samples, series, ceiling, label) {
  var all = [];
  series.forEach(function(line) { samples.forEach(function(s) { if (telemetryNumber(s[line.key]) !== null) all.push(s[line.key]); }); });
  if (!all.length || !samples.length) return '<div class="host-spark-empty">History unavailable</div>';
  var top = ceiling || Math.max(1, Math.max.apply(null, all));
  var times = samples.map(function(s) { return Date.parse(s.sampled_at || s.received_at); });
  var span = times[times.length-1] - times[0], paths = '';
  series.forEach(function(line) {
    var parts = [], points = [], drawing = false;
    samples.forEach(function(s,i) {
      var value = telemetryNumber(s[line.key]);
      if (value === null) { drawing = false; return; }
      if (i && times[i] - times[i-1] > 60000) drawing = false;
      var x = span > 0 ? 2 + 296 * (times[i]-times[0]) / span : 150;
      var y = 36 - Math.min(top, value) / top * 32;
      parts.push((drawing ? 'L' : 'M') + x.toFixed(1) + ',' + y.toFixed(1));
      points.push('<circle cx="' + x.toFixed(1) + '" cy="' + y.toFixed(1) + '" r="1.5"><title>' + surfaceEsc(line.label + ': ' + metricValue(value,line.unit) + ' · ' + (s.sampled_at || s.received_at)) + '</title></circle>');
      drawing = true;
    });
    paths += '<g class="' + line.className + '"><path d="' + parts.join(' ') + '" fill="none" stroke="currentColor" stroke-width="1.8" vector-effect="non-scaling-stroke"/>' + points.join('') + '</g>';
  });
  return '<svg class="host-spark" viewBox="0 0 300 40" preserveAspectRatio="none" role="img" aria-label="' + surfaceEsc(label + '. Time-scaled recorded samples; gaps over one minute stay open. Scale 0 to ' + top.toFixed(1)) + '"><path class="host-spark-grid" d="M0 4H300 M0 20H300 M0 36H300"/>' + paths + '</svg>';
}
function telemetryBuildCard(samples, t) {
  var s = t.sample, fresh = t.state === 'fresh';
  var title = fresh ? (s.lake_building === true ? 'Build observed' : s.lake_building === false ? 'No build observed' : 'Build state unknown') : 'Last observation';
  var processes = Array.isArray(s.lean_procs) ? s.lean_procs : [];
  var lakes = Array.isArray(s.lake_procs) ? s.lake_procs : [];
  var target = (lakes.find(function(p) { return p.module; }) || processes.find(function(p) { return p.module; }) || {}).module;
  var done = telemetryNumber(s.build_completed), total = telemetryNumber(s.build_total);
  var progress = fresh && s.lake_building === true && done !== null && total !== null && total > 0 && done <= total;
  return '<article class="host-instrument host-build" title="' + surfaceEsc(title + ' · ' + (target || 'Build target not reported')) + '"><div class="host-instrument-label">Lean <span>' + title + '</span></div>'
    + '<div class="host-reading">' + metricValue(s.lean_count,'',0) + (telemetryNumber(s.lean_count) !== null ? '<small> compilers<span class="host-reading-secondary"> · ' + metricValue(s.lean_rss_gb,'GiB',2) + '</span></small>' : '') + '</div>'
    + '<div class="host-build-target" title="' + surfaceEsc(target || 'Build target not reported') + '">' + surfaceEsc(target || (s.lake_building === false ? 'No Lake build process in sample' : 'Build target not reported')) + '</div>'
    + (progress ? '<div class="host-build-progress" role="progressbar" aria-label="Reported Lake jobs" title="' + done + ' / ' + total + ' jobs reported · ' + telemetryDuration(s.build_elapsed_s) + ' elapsed" aria-valuenow="' + done + '" aria-valuemin="0" aria-valuemax="' + total + '"><i style="width:' + (100*done/total).toFixed(1) + '%"></i></div><div class="host-instrument-note">' + done + ' / ' + total + ' jobs reported · ' + telemetryDuration(s.build_elapsed_s) + ' elapsed</div>'
      : telemetrySpark(samples,[{key:'lean_count',label:'Lean processes',unit:'',className:'host-line-primary'}],null,'Observed Lean compiler count') + '<div class="host-instrument-note">' + (s.lake_building === true ? telemetryDuration(s.build_elapsed_s) + ' elapsed · job progress unavailable' : 'Compiler count across the recorded window') + '</div>') + '</article>';
}
function renderTelemetryHeader() {
  var samples = telemetrySamples(appData && appData.sysmetrics, Date.now());
  var t = telemetryState(samples, Date.now()), s = t.sample;
  var live = (typeof currentView !== 'undefined' ? currentView === 'live' : location.pathname === '/live');
  var label = t.state === 'fresh' ? 'Host telemetry' : 'Host telemetry ' + t.state;
  var age = Number.isFinite(t.age) ? Math.floor(t.age) + 's ago' : 'No sample';
  var heading = '<span class="host-state"><i aria-hidden="true"></i><strong>' + label + '</strong></span>';
  var action = '<button type="button" onclick="openTelemetry(this)" aria-haspopup="dialog">Details &amp; history</button>';
  if (!live) return '<div class="host-status host-status-chip" data-freshness="' + t.state + '">' + heading + '<span class="host-age">' + age + '</span>' + action + '</div>';
  var stamp = s.sampled_at || s.received_at;
  var clock = stamp ? new Date(stamp).toLocaleTimeString([], {hour:'2-digit',minute:'2-digit',second:'2-digit'}) : '';
  var cpuValues = samples.map(function(p) { return p.cpu_avg; }).filter(function(v) { return telemetryNumber(v) !== null; });
  var cpuMean = cpuValues.length ? cpuValues.reduce(function(a,b) { return a+b; },0) / cpuValues.length : null;
  var io = [{key:'disk_read_mbs',label:'Drive read',unit:'MiB/s',className:'host-line-primary'}, {key:'disk_write_mbs',label:'Drive write',unit:'MiB/s',className:'host-line-secondary'}];
  var free = telemetryNumber(s.disk_free_gb);
  var read = telemetryNumber(s.disk_read_mbs), write = telemetryNumber(s.disk_write_mbs);
  var ioReading = read === null && write === null ? 'Unavailable' : '<span><small>R</small> ' + (read === null ? '<abbr title="Read unavailable">—</abbr>' : metricValue(read,'',1)) + '</span><span><small>W</small> ' + (write === null ? '<abbr title="Write unavailable">—</abbr>' : metricValue(write,'',1)) + '</span><small>MiB/s</small>';
  return '<section class="host-status host-status-row host-observatory" data-freshness="' + t.state + '" aria-label="Machine telemetry and recent history">'
    + '<div class="host-observatory-heading">' + heading + '<span class="host-window">' + telemetryWindow(samples) + '</span><span class="host-age" title="' + surfaceEsc(stamp || 'No sample timestamp') + '">' + surfaceEsc(clock) + ' · ' + age + '</span>' + action + '</div>'
    + '<div class="host-instruments">' + telemetryBuildCard(samples,t)
    + '<article class="host-instrument"><div class="host-instrument-label">CPU <span>' + metricValue(s.cpu_count,'threads',0) + '</span></div><div class="host-reading">' + metricValue(s.cpu_avg,'%') + '</div>'
    + telemetrySpark(samples,[{key:'cpu_avg',label:'CPU',unit:'%',className:'host-line-primary'}],100,'CPU utilization, percent')
    + '<div class="host-instrument-note">Sample mean ' + metricValue(cpuMean,'%') + ' · peak ' + metricValue(cpuValues.length ? Math.max.apply(null,cpuValues) : null,'%') + '</div></article>'
    + '<article class="host-instrument"><div class="host-instrument-label">RAM <span>' + metricValue(s.mem_total_gb,'GiB') + ' total</span></div><div class="host-reading">' + metricValue(s.mem_avail_gb,'') + (telemetryNumber(s.mem_avail_gb) !== null ? '<small> GiB available</small>' : '') + '</div>'
    + telemetrySpark(samples,[{key:'mem_avail_gb',label:'Available RAM',unit:'GiB',className:'host-line-primary'}],telemetryNumber(s.mem_total_gb),'Available memory, GiB')
    + '<div class="host-instrument-note">' + telemetryTrend(samples,'mem_avail_gb','GiB') + '</div></article>'
    + '<article class="host-instrument"><div class="host-instrument-label">Drive <span>' + (free !== null ? metricValue(free,'GiB') + ' free' : 'Host I/O') + '</span></div><div class="host-reading host-io-reading" aria-label="Drive read and write, MiB per second">' + ioReading + '</div>'
    + telemetrySpark(samples,io,null,'Drive read and write throughput, MiB/s')
    + '<div class="host-instrument-note"><span class="host-read-key">Read</span> / <span class="host-write-key">write</span>' + (free !== null ? ' · ' + telemetryTrend(samples,'disk_free_gb','GiB') : ' · capacity not reported') + '</div></article></div>'
    + (t.state !== 'fresh' ? '<p class="host-history-notice">' + (samples.length ? 'Historical samples · current machine activity is unknown.' : 'Waiting for a timestamped machine sample.') + '</p>' : '') + '</section>';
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
  return '<figure class="host-chart"><figcaption>' + surfaceEsc(label) + ' · 0–' + String(ceiling) + '</figcaption><svg viewBox="0 0 300 54" role="img" aria-label="' + surfaceEsc(label) + '; missing samples leave gaps"><path d="' + commands.join(' ') + '" fill="none" stroke="currentColor" stroke-width="2"/>' + points.join('') + '</svg></figure>';
}
function renderTelemetryDetails() {
  var samples = telemetrySamples(appData && appData.sysmetrics, Date.now()), t = telemetryState(samples, Date.now()), s = t.sample;
  var body = document.getElementById('host-details-body'); if (!body) return;
  var activeId = body.contains(document.activeElement) ? document.activeElement.id : '';
  var pressure = s.pressure || {};
  var rows = [['Logical processors',metricValue(s.cpu_count,'',0)],['CPU utilization',metricValue(s.cpu_avg,'%')],['Available / total RAM',metricValue(s.mem_avail_gb,'GiB') + ' / ' + metricValue(s.mem_total_gb,'GiB')],['CPU package power',metricValue(s.pkg_watts,'W')],['CPU package temperature',metricValue(s.cpu_temp == null ? null : telemetryFahrenheit ? s.cpu_temp : (s.cpu_temp-32)*5/9,telemetryFahrenheit ? '°F' : '°C')],['Lean processes / RAM',metricValue(s.lean_count,'',0) + ' / ' + metricValue(s.lean_rss_gb,'GiB',2)],['Load average (1 minute)',metricValue(s.load && s.load[0],'')],['Disk read / write',metricValue(s.disk_read_mbs,'MiB/s') + ' / ' + metricValue(s.disk_write_mbs,'MiB/s')],['Swap occupied',metricValue(s.swap_used_gb,'GiB')],['Swap in / out',metricValue(s.swap_in_mibs,'MiB/s',3) + ' / ' + metricValue(s.swap_out_mibs,'MiB/s',3)]];
  rows.push(['Project filesystem · used / total',metricValue(s.disk_used_gb,'GiB') + ' / ' + metricValue(s.disk_total_gb,'GiB')]);
  rows.push(['Project filesystem · free',metricValue(s.disk_free_gb,'GiB')]);
  ['cpu','memory','io'].forEach(function(k) { rows.push([k.toUpperCase() + ' pressure · some / full (10s)',metricValue(pressure[k] && pressure[k].some,'%') + ' / ' + metricValue(pressure[k] && pressure[k].full,'%')]); });
  var first = samples[0] || {}, start = first.sampled_at || first.received_at;
  body.innerHTML = '<h2 id="host-details-title">The machine behind the work</h2><p><span class="surface-badge">' + surfaceEsc(t.state) + '</span> Host-wide measurements. CPU activity does not establish an active agent or a mathematical result.</p><p class="surface-note">Snapshot ' + surfaceEsc(s.sampled_at || s.received_at || 'unavailable') + '. ' + (t.state === 'fresh' ? 'Fresh within 60 seconds.' : 'Last values are historical; current activity is unknown.') + '</p><div class="surface-actions"><button id="host-refresh-snapshot" onclick="renderTelemetryDetails()">Refresh snapshot</button><button id="host-toggle-units" onclick="telemetryFahrenheit=!telemetryFahrenheit;renderTelemetryDetails()">Show ' + (telemetryFahrenheit ? '°C' : '°F') + '</button></div>'
    + '<dl class="host-metrics">' + rows.map(function(r) { return '<div><dt>' + surfaceEsc(r[0]) + '</dt><dd>' + surfaceEsc(r[1]) + '</dd></div>'; }).join('') + '</dl>'
    + '<details open><summary>Recorded history · ' + telemetryWindow(samples) + '</summary><p class="surface-note">' + surfaceEsc(start || 'No start time') + ' → ' + surfaceEsc(s.sampled_at || s.received_at || 'No end time') + '. The server retains the latest 60 observations; the available time span depends on collection cadence. Gaps mean missing data. Drive throughput is host-wide; capacity describes the filesystem containing the project.</p><div class="host-history-charts">' + telemetryChart(samples,'cpu_avg','CPU %',100) + telemetryChart(samples,'mem_avail_gb','Available RAM · GiB',s.mem_total_gb) + telemetryChart(samples,'lean_rss_gb','Lean process RAM · GiB') + telemetryChart(samples,'disk_free_gb','Free drive capacity · GiB',s.disk_total_gb) + telemetryChart(samples,'disk_read_mbs','Drive reads · MiB/s') + telemetryChart(samples,'disk_write_mbs','Drive writes · MiB/s') + telemetryChart(samples,'pkg_watts','CPU package · W') + '</div></details>'
    + '<details><summary>Build and agent evidence</summary><p>' + (t.state === 'fresh' && s.lake_building === true ? 'Lake process observed. ' : 'No current build claim. ') + 'Elapsed time: ' + metricValue(s.build_elapsed_s,'s',0) + '. Reported jobs: ' + metricValue(s.build_completed,'',0) + ' / ' + metricValue(s.build_total,'',0) + '.</p><p>Last verified build revision: <code>' + surfaceEsc(s.verified_build_revision || 'Unavailable') + '</code></p>'
    + '<p class="surface-note">Processes observed in the last sample (up to eight of each kind). A running compiler is activity evidence; only a completed build receipt establishes a build result.</p><div class="host-process-list">'
    + (Array.isArray(s.lake_procs) ? s.lake_procs : []).map(function(p) { return '<div><strong>Lake</strong><code>' + surfaceEsc(p.module || 'Full / unspecified build target') + '</code><span>' + telemetryDuration(p.elapsed_s) + ' elapsed</span></div>'; }).join('')
    + (Array.isArray(s.lean_procs) ? s.lean_procs : []).map(function(p) { return '<div><strong>Lean</strong><code>' + surfaceEsc(p.module || 'Module unavailable') + '</code><span>' + metricValue(p.rss_mb,'MiB') + ' · ' + telemetryDuration(p.elapsed_s) + ' elapsed</span></div>'; }).join('') + '</div>'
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
.live-status-bar #host-status-slot{width:100%;flex:1 1 100%}
.sc-live .host-observatory{display:flex;flex-direction:column;align-items:stretch;gap:0;width:100%;padding:0;border:1px solid var(--border);border-radius:8px;background:var(--bg1);overflow:hidden}
.host-observatory-heading{display:flex;align-items:center;gap:12px;padding:2px 10px;border-bottom:1px solid var(--border);font-size:11px;min-width:0}
.host-observatory-heading .host-state{font-size:12px;white-space:nowrap}.host-window{color:var(--text3)}
.host-observatory-heading .host-age{margin-left:auto;white-space:nowrap}.host-observatory-heading button{font-size:11px;line-height:16px;min-height:24px;padding:2px 8px;white-space:nowrap}
.host-instruments{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));min-width:0}
.host-instrument{display:grid;grid-template-columns:auto minmax(0,1fr);align-items:center;column-gap:8px;min-width:0;padding:3px 10px;border-right:1px solid var(--border)}.host-instrument:last-child{border-right:0}
.host-instrument-label{display:flex;align-items:baseline;justify-content:space-between;gap:8px;font-weight:600;font-size:11px;color:var(--text);text-transform:uppercase;letter-spacing:.07em}
.host-instrument-label span{font-size:10px;text-transform:none;letter-spacing:0;font-weight:400;color:var(--text2);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.host-reading{font:600 16px/22px var(--font-mono);color:var(--text);white-space:nowrap;margin:0;text-align:right;letter-spacing:-.04em}
.host-reading small{font:400 11px var(--font-ui);letter-spacing:0;color:var(--text2)}
.host-spark{grid-column:1/-1;display:block;width:100%;height:16px;overflow:visible}.host-spark-grid{fill:none;stroke:var(--border);stroke-width:.5}
.host-line-primary{color:var(--cyan);fill:currentColor}.host-line-secondary{color:var(--amber);fill:currentColor}
.host-instrument-note,.host-build-target{font-size:11px;line-height:1.3;color:var(--text2);overflow:hidden;white-space:nowrap;text-overflow:ellipsis}
.host-instrument-note,.host-build-target,.host-reading-secondary,.host-instrument-label span{display:none}
.host-build-progress{grid-column:1/-1;height:4px;margin:6px 0;background:var(--bg3);border-radius:2px;overflow:hidden}.host-build-progress i{display:block;background:var(--cyan);height:100%}
.host-io-reading{display:flex;justify-content:flex-end;align-items:baseline;gap:8px;font-size:16px}.host-io-reading span:nth-child(2){color:var(--amber)}
.host-read-key{color:var(--cyan)}.host-write-key{color:var(--amber)}.host-spark-empty{grid-column:1/-1;height:16px;display:flex;align-items:center;color:var(--text3);font-size:11px}
.host-history-notice{padding:4px 10px;margin:0;border-top:1px solid var(--border);font-size:11px;color:var(--text2)}
.host-history-charts{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:8px 18px}.host-history-charts>*{min-width:0}
.host-process-list>div{display:grid;grid-template-columns:42px minmax(0,1fr);gap:2px 8px;border-top:1px solid var(--border);padding:8px 0;font-size:12px}
.host-process-list code{overflow-wrap:anywhere;white-space:normal}.host-process-list span{grid-column:2;color:var(--text2)}
.host-observatory[data-freshness=unavailable] .host-reading{color:var(--text2)}
@media(max-width:1023px){.host-instruments{grid-template-columns:repeat(2,minmax(0,1fr))}.host-instrument:nth-child(2){border-right:0}.host-instrument:nth-child(-n+2){border-bottom:1px solid var(--border)}.host-observatory-heading{gap:8px}.host-window{display:none}.host-observatory-heading button{min-height:44px}.host-observatory-heading .host-age{font-size:11px}}
@media(max-width:599px){.host-instrument{grid-template-columns:minmax(0,1fr);padding:3px 8px}.host-instrument-label{font-size:11px;line-height:14px;letter-spacing:0}.host-reading{text-align:left}.host-io-reading{justify-content:flex-start;flex-wrap:wrap;gap:0 6px;font-size:14px}.host-history-charts{grid-template-columns:1fr}.host-observatory-heading .host-age{display:none}.host-observatory-heading button{margin-left:auto}}
@media(max-height:500px) and (min-width:600px){.host-instruments{grid-template-columns:repeat(4,minmax(0,1fr))}.host-instrument{padding:3px 8px}.host-window{display:none}}
.surface-sr-only{position:absolute;width:1px;height:1px;overflow:hidden;clip-path:inset(50%)}
@media(max-width:599px){.surface-dialog{padding:20px!important;font-size:14px}.host-status-row{gap:6px 12px;font-size:11px}.host-status-row .host-age{margin-left:auto}.host-metrics{grid-template-columns:1fr}.host-status-chip{padding:1px 0}.host-status-chip .host-age{display:none}}
@media(max-height:500px){.host-status-row>span:not(.host-state){display:none}.host-status-row{padding:2px 0}}
@media(prefers-reduced-motion:reduce){.surface-proof-path *{animation:none!important;transition:none!important}}
`;
