// Reader-facing ledger helpers. These are client JavaScript, embedded in the SPA.
export const LEDGER_JS = String.raw`
var LEDGER_PAGES = [['/validation','Unified validation'],['/openai-math','Math sidequest'],['/sorrys','Open sorrys'],['/falsifiers','Falsifiers'],['/honest-history','Count history'],['/axiom-simulator','Axiom simulator']];
function ledgerNav() {
  return '<nav class="ledger-nav" aria-label="The Honest Ledger">' + LEDGER_PAGES.map(function(p) {
    return '<a href="' + p[0] + '"' + (location.pathname === p[0] ? ' aria-current="page"' : '') + '>' + p[1] + '</a>';
  }).join('') + '</nav>';
}
function ledgerNumber(v) { return typeof v === 'number' && isFinite(v) ? String(Math.round(v * 100) / 100) : 'not recorded'; }
function ledgerSource(file, line, label) {
  return file ? '<a href="/?file=' + encodeURIComponent(file) + (line ? '#L' + encodeURIComponent(line) : '') + '">' + esc(label || file) + '</a>' : '<span>Source not recorded</span>';
}
function ledgerReceipt(label, generated, provenance) {
  var pub = provenance || (typeof intelData !== 'undefined' && intelData && intelData.publish) || {};
  return '<p class="ledger-receipt">' + esc(label) + ' · ' + esc(generated || 'generation time not recorded')
    + (pub.git_hash_full ? ' · published source ' + esc(pub.git_hash_full.slice(0,12)) + ((typeof pub.source_dirty === 'boolean' ? pub.source_dirty : pub.tree_dirty) ? ' + uncommitted edits' : '') : '')
    + '. This describes the loaded record; it is not a fresh build receipt. <a href="/api/intelligence">Inspect data</a>.</p>';
}
function ledgerWaiting(view, title, key) {
  _surfaceShell(title, 'The evidence record is not available yet.', '<p>No result or zero count is inferred from missing data.</p><button type="button" id="ledger-retry">Retry loading evidence</button>');
  document.getElementById('ledger-retry').onclick = function() { location.reload(); };
  var loads = window._ledgerLoads || (window._ledgerLoads = {});
  if (typeof loadIntelData === 'function' && !loads[view]) { loads[view] = true; loadIntelData().then(function(d) {
    if (currentView === view && d && d[key]) {
      if (view === 'falsifiers') renderFalsifiersView();
      if (view === 'honest-history') renderHonestHistoryView();
    }
  }).catch(function(){}); }
}
var ledgerEvidence = {status:'idle', rows:[]};
function ledgerLoadEvidence() {
  if (ledgerEvidence.status !== 'idle') return;
  ledgerEvidence.status = 'loading';
  fetch('/api/unified-validation').then(function(r) {
    if (!r.ok) throw new Error('Catalogue unavailable');
    return r.json();
  }).then(function(d) {
    if (d.schema_version !== 1 || !Array.isArray(d.rows) || !d.rows.length) throw new Error('Invalid catalogue');
    ledgerEvidence = {status:'ready', rows:d.rows};
  }).catch(function() { ledgerEvidence = {status:'error', rows:[]}; }).finally(function() {
    if (currentView === 'falsifiers') renderFalsifiersView();
  });
}
function ledgerAudit(row) {
  var matches = ledgerEvidence.rows.filter(function(r) {return r.source_path === row.source_path && r.name === row.name && (!row.lean_def || r.lean_def === row.lean_def);});
  var audit = matches.length === 1 && matches[0].evidence_audit;
  if (!audit) return '';
  // KV benchmark data and the bundled catalogue can be published separately.
  // Never attach a current review to a different loaded annotation.
  // push-dashboard's public projection omits lean_def and reference. Match all
  // published evidence fields; compare the omitted fields too if provided.
  var keys = Object.keys(audit.annotation).filter(function(k) {return !['lean_def','reference'].includes(k) || Object.prototype.hasOwnProperty.call(row,k);});
  var normalized = function(v) { return v == null || v === '' ? null : v; };
  var current = audit.current && keys.every(function(k) {
    return JSON.stringify(normalized(audit.annotation[k])) === JSON.stringify(normalized(row[k]));
  });
  return '<section class="ledger-source-audit" data-audit="'+esc(row.name)+'" data-current="'+current+'"><h3>'+esc(audit.title)+'</h3><p class="ledger-receipt">Source audit · '+esc(audit.author)+' · '+esc(audit.date)+' · '+(current ? 'Matches this source snapshot' : 'Stale — source or loaded annotation differs; refresh required')+'. This is not a physical derivation review.</p><p>'+esc(audit.finding)+'</p><dl><dt>Exact check</dt><dd>'+esc(audit.check)+'</dd><dt>Limits</dt><dd>'+esc(audit.limits)+'</dd><dt>What remains</dt><dd>'+esc(audit.next_action)+'</dd></dl><ul>'+audit.steps.map(function(s) {return '<li>'+ledgerSource(s.file,s.line,s.label)+'</li>';}).join('')+'</ul>'+audit.primary_sources.map(function(s) {return '<p><a href="'+esc(s.url)+'" target="_blank" rel="noopener noreferrer">'+esc(s.label)+'</a> · '+esc(s.note)+'</p>';}).join('')+'</section>';
}
function renderFalsifiersView() {
  var intel = typeof intelData !== 'undefined' && intelData;
  var bench = intel && intel.experiment_benchmark;
  if (!bench || !Array.isArray(bench.experiments)) { ledgerWaiting('falsifiers','What could change the claim?','experiment_benchmark'); return; }
  var all = bench.experiments;
  ledgerLoadEvidence();
  var state = window._ledgerFalsifiers || (window._ledgerFalsifiers = {q:'',status:'all',domain:'all',sort:'default'});
  var flagged = all.filter(function(r) { return r.pass === false; }).length;
  var annotated = all.filter(function(r) { return r.pass === true; }).length;
  var rows = all.filter(function(r) {
    return (!state.q || [r.name,r.display_name,r.theory_bound_name,r.source_path,r.lab].join(' ').toLowerCase().includes(state.q.toLowerCase()))
      && (state.domain === 'all' || r.domain === state.domain)
      && (state.status === 'all' || (state.status === 'flagged' ? r.pass === false : state.status === 'pass' ? r.pass === true : typeof r.pass !== 'boolean'));
  }).sort(function(a,b) {
    if (state.sort === 'alpha') return (a.display_name || a.name).localeCompare(b.display_name || b.name);
    if (state.sort === 'domain') return (a.domain || '').localeCompare(b.domain || '') || (a.display_name || a.name).localeCompare(b.display_name || b.name);
    if (state.sort === 'year') return (Number(b.year) || 0) - (Number(a.year) || 0) || (a.display_name || a.name).localeCompare(b.display_name || b.name);
    return Number(b.pass === false)-Number(a.pass === false) || (a.display_name || a.name).localeCompare(b.display_name || b.name);
  });
  var domains = Array.from(new Set(all.map(function(r) {return r.domain || 'other';}))).sort();
  var intro = '<div class="ledger-cards"><article><h2>A theorem has hypotheses</h2><p>A Lean proof establishes its stated conclusion under its assumptions. An observation tests whether a physical model and its inputs apply to the world. These are different checks.</p></article><article><h2>A flag needs investigation</h2><p>A recorded pass flag is benchmark metadata. A failed flag may describe a comparison, a deliberately refuted alternative, or an annotation error. Open the source and the registered claim before drawing a physical conclusion.</p></article><article><h2>A useful test can fail</h2><p>Identify the predicted set, the observation and uncertainty, and the assumptions connecting them. A broad interval or an encoded value compared with itself can pass without discriminating between models.</p></article></div>';
  var controls = '<div class="ledger-controls"><label>Search records<input id="fals-search" type="search" value="' + esc(state.q) + '" placeholder="Name, source, laboratory, bound"></label><label>Recorded annotation<select id="fals-status">' + [['all','All records'],['flagged','Flagged false'],['pass','Annotated true'],['unknown','No annotation']].map(function(o){return '<option value="'+o[0]+'"'+(state.status===o[0]?' selected':'')+'>'+o[1]+'</option>';}).join('') + '</select></label><label>Domain<select id="fals-domain"><option value="all">Every domain</option>' + domains.map(function(d){return '<option'+(state.domain===d?' selected':'')+' value="'+esc(d)+'">'+esc(d.replace(/_/g,' '))+'</option>';}).join('') + '</select></label><label>Sort<select id="fals-sort">' + [['default','Flagged first'],['domain','By domain'],['year','Newest year'],['alpha','Alphabetical']].map(function(o){return '<option value="'+o[0]+'"'+(state.sort===o[0]?' selected':'')+'>'+o[1]+'</option>';}).join('') + '</select></label><button id="fals-reset" type="button">Reset</button></div>';
  var domainCounts = {};
  all.forEach(function(r) { var d = r.domain || 'other'; domainCounts[d] = (domainCounts[d] || 0) + 1; });
  var domainPills = '<div class="ledger-domain-pills" style="display:flex;gap:6px;flex-wrap:wrap;margin:10px 0 14px">'
    + '<button type="button" data-domain-pill="all" style="padding:4px 10px;border-radius:14px;font-size:12px;border:1px solid ' + (state.domain==='all'?'var(--accent)':'var(--border)') + ';background:' + (state.domain==='all'?'var(--accent-soft)':'var(--bg1)') + ';color:' + (state.domain==='all'?'var(--accent)':'var(--text2)') + ';cursor:pointer">All domains (' + all.length + ')</button>'
    + domains.map(function(d) {
      var active = state.domain === d;
      return '<button type="button" data-domain-pill="' + esc(d) + '" style="padding:4px 10px;border-radius:14px;font-size:12px;border:1px solid ' + (active?'var(--accent)':'var(--border)') + ';background:' + (active?'var(--accent-soft)':'var(--bg1)') + ';color:' + (active?'var(--accent)':'var(--text2)') + ';cursor:pointer">' + esc(d.replace(/_/g,' ')) + ' (' + (domainCounts[d]||0) + ')</button>';
    }).join('') + '</div>';
  var list = '<p role="status" aria-live="polite">Showing ' + rows.length + ' of ' + all.length + ' rows · ' + flagged + ' flagged false · ' + annotated + ' annotated true · ' + (all.length-flagged-annotated) + ' without annotation.</p>' + domainPills + '<div class="ledger-records">';
  rows.forEach(function(r) {
    var statusColor = r.pass === false ? 'var(--amber)' : r.pass === true ? 'var(--green)' : 'var(--text3)';
    var hasUnc = r.uncertainty != null && r.value != null && Number(r.value) !== 0;
    var relPrecision = hasUnc ? Math.abs(Number(r.uncertainty) / Number(r.value)) : null;
    var barPct = relPrecision !== null && relPrecision > 0 ? Math.min(100, Math.max(12, Math.round(Math.min(12, -Math.log10(relPrecision)) / 12 * 100))) : (r.pass === true ? 70 : 35);
    var visualBar = '<div style="margin:8px 0 10px;padding:6px 10px;background:var(--bg2);border-radius:5px;border-left:3px solid ' + statusColor + ';display:flex;align-items:center;gap:12px;flex-wrap:wrap"><span style="font:11px var(--font-mono);color:var(--text2)">Domain: <strong>' + esc((r.domain || 'other').replace(/_/g, ' ')) + '</strong></span><div style="flex:1;min-width:120px;height:6px;background:var(--border);border-radius:3px;overflow:hidden" title="Relative measurement precision / comparison coverage"><div style="width:' + barPct + '%;height:100%;background:' + statusColor + '"></div></div>' + (relPrecision !== null && isFinite(relPrecision) ? '<span style="font:10px var(--font-mono);color:var(--text3)">|σ/val| ≈ ' + relPrecision.toExponential(1) + '</span>' : '') + '</div>';
    list += '<details class="fals-record"><summary><span>' + esc(r.display_name || r.name) + '</span><small style="color:' + statusColor + '">' + (r.pass === false ? 'Flagged false' : r.pass === true ? 'Annotated true' : 'Not annotated') + '</small></summary><div class="ledger-record-body">' + visualBar + '<dl><dt>Recorded value</dt><dd>' + esc(r.value == null ? 'not recorded' : String(r.value)) + (r.uncertainty == null ? ' · uncertainty not recorded' : ' ± ' + esc(String(r.uncertainty))) + ' ' + esc(r.unit || '') + '</dd><dt>Declared comparison set</dt><dd>' + esc(r.theory_bound || 'not recorded') + '<br>' + esc(r.theory_bound_name || '') + '</dd><dt>Provenance</dt><dd>' + esc([r.lab,r.year,r.reference].filter(Boolean).join(' · ') || 'not recorded') + '</dd></dl><p>' + ledgerSource(r.source_path, r.line, 'Read the Lean source') + (/^10\.\d{4,9}\//.test(String(r.doi || '').replace(/^https?:\/\/(?:dx\.)?doi\.org\//,'')) ? ' · <a href="https://doi.org/' + encodeURI(String(r.doi).replace(/^https?:\/\/(dx\.)?doi\.org\//,'')) + '" target="_blank" rel="noopener noreferrer">Recorded publication</a>' : '') + ' · <a href="/validation?q=' + encodeURIComponent(r.name || '') + '">Find the registered comparison</a></p><p class="ledger-receipt">The set above is recorded metadata. Check in source whether the theorem tests a central value, an uncertainty interval, or a negated claim. This annotation does not establish a physical falsification.</p>' + ledgerAudit(r) + '</div></details>';
  });
  if (!rows.length) list += '<p>No matching records. Reset the filters to see the full catalogue.</p>';
  list += '</div>';
  var report = intel.empirical_slack;
  var audit = '<details class="ledger-method"><summary>How demanding are the encoded comparisons?</summary><p>The source scanner measures interval width and distance to a bound where it can parse them. Its classes are review prompts, not statistical significance or a probability that a theory is true. Unparsed and zero-width comparisons need separate inspection.</p>';
  if (report && Array.isArray(report.claims)) {
    audit += '<p>Scanner generated ' + esc(report.generated || 'at an unrecorded time') + '. ' + report.claims.length + ' claim sites.</p><div class="ledger-table-wrap"><table><caption>All scanned claim sites, including missing margins</caption><thead><tr><th>Source claim</th><th>Scanner class</th><th>Approach margin (decades)</th><th>Encoded bound</th></tr></thead><tbody>' + report.claims.map(function(c){return '<tr><td>'+ledgerSource(c.file,c.line,c.name)+'</td><td>'+esc(c.klass || 'unparsed')+'</td><td>'+ledgerNumber(c.approach_margin)+'</td><td><code>'+esc(c.bound_raw || 'not recorded')+'</code></td></tr>';}).join('') + '</tbody></table></div>';
  } else audit += '<p>No scanner report loaded.</p>';
  audit += '</details>';
  var evidenceStatus = ledgerEvidence.status === 'ready' ? '<p class="ledger-receipt">Dated source audits are attached to '+all.filter(function(r){return !!ledgerAudit(r);}).length+' loaded rows, covering controls, mismatches and selected passing checks. Each audit reports whether its source and annotation still match.</p>' : '<p class="ledger-receipt">'+(ledgerEvidence.status === 'error' ? 'Source audits could not be loaded. <button id="fals-audit-retry" type="button">Retry source audits</button>' : 'Loading source audits…')+'</p>';
  _surfaceShell('What could change the claim?', 'An inspectable ledger of observations, comparison sets, and limits. Start with the flagged records, then follow the source to determine what was actually tested.', ledgerReceipt('Benchmark generated',bench.generated) + intro + evidenceStatus + controls + list + audit);
  var retry = document.getElementById('fals-audit-retry');
  if (retry) retry.onclick = function() { ledgerEvidence.status='idle';renderFalsifiersView(); };
  function refresh() { renderFalsifiersView(); }
  document.getElementById('fals-search').oninput = function(e) {
    state.q=e.target.value; var pos=e.target.selectionStart; refresh(); var input=document.getElementById('fals-search'); input.focus(); input.setSelectionRange(pos,pos);
  };
  ['status','domain','sort'].forEach(function(k){var el=document.getElementById('fals-'+k);if(el)el.onchange=function(e){state[k]=e.target.value;refresh();var nel=document.getElementById('fals-'+k);if(nel)nel.focus();};});
  document.querySelectorAll('[data-domain-pill]').forEach(function(btn) {
    btn.onclick = function() { state.domain = btn.getAttribute('data-domain-pill') || 'all'; refresh(); };
  });
  document.getElementById('fals-reset').onclick=function(){window._ledgerFalsifiers=null;refresh();document.getElementById('fals-search').focus();};
}
function renderHonestHistoryView() {
  var pk = typeof intelData !== 'undefined' && intelData && intelData.proof_kind;
  if (!pk || !Array.isArray(pk.history) || !pk.history.length) {ledgerWaiting('honest-history','The count can go down','proof_kind');return;}
  // Preserve the producer's record order and duplicates. The horizontal axis is
  // explicitly record index; it does not invent elapsed time between sessions.
  var records = pk.history;
  var finite = function(v){return typeof v === 'number' && isFinite(v);};
  var values=[];records.forEach(function(r){['raw','trust_weighted'].forEach(function(k){if(finite(r[k]))values.push(r[k]);});});
  if (!values.length) {_surfaceShell('The count can go down','','<p>No finite count values were recorded. Inspect <a href="/api/intelligence">the source data</a>.</p>');return;}
  var zero=!!window._ledgerHistoryZero, lo=zero?0:Math.min.apply(null,values), hi=Math.max.apply(null,values);
  if(lo===hi){lo=Math.max(0,lo-1);hi+=1;}
  var w=1000,h=320,pad=54,x=function(i){return pad+(records.length===1?.5:i/(records.length-1))*(w-2*pad);},y=function(v){return h-pad-(v-lo)/(hi-lo)*(h-2*pad);};
  function path(key){var open=false;return records.map(function(r,i){if(!finite(r[key])){open=false;return '';}var command=open?'L':'M';open=true;return command+x(i).toFixed(2)+','+y(r[key]).toFixed(2);}).join(' ');}
  var dropEvents=[];
  records.forEach(function(r,i){
    if(i&&finite(r.raw)&&finite(records[i-1].raw)&&r.raw<records[i-1].raw){
      dropEvents.push({idx:i, session:r.session, prevSession:records[i-1].session, date:r.date, raw:r.raw, prevRaw:records[i-1].raw, delta:r.raw-records[i-1].raw, weighted:r.trust_weighted});
    }
  });
  var svg='<svg class="honest-chart" id="honest-history-svg" viewBox="0 0 '+w+' '+h+'" role="img" aria-labelledby="history-title history-desc"><title id="history-title">Raw and trust-weighted counts by recorded snapshot</title><desc id="history-desc">Solid line: raw. Dashed line: trust-weighted. Missing values break the line. Complete values are in the table below. Vertical scale '+lo+' to '+hi+'.</desc>';
  for(var i=0;i<=4;i++){var v=lo+(hi-lo)*i/4;svg+='<line x1="'+pad+'" x2="'+(w-pad)+'" y1="'+y(v)+'" y2="'+y(v)+'" stroke="var(--border)"/><text x="'+(pad-8)+'" y="'+(y(v)+4)+'" text-anchor="end" fill="var(--text2)" font-size="12">'+ledgerNumber(v)+'</text>';}
  svg+='<path data-series="raw" d="'+path('raw')+'" fill="none" stroke="var(--green)" stroke-width="2"/><path data-series="trust" d="'+path('trust_weighted')+'" fill="none" stroke="var(--blue)" stroke-width="2" stroke-dasharray="6 4"/>';
  dropEvents.forEach(function(d){
    svg+='<circle cx="'+x(d.idx).toFixed(2)+'" cy="'+y(d.raw).toFixed(2)+'" r="4.5" fill="var(--amber)" stroke="var(--bg1)" stroke-width="1.5"><title>Session '+(d.session!=null?d.session:'?')+': '+d.delta+' ('+d.prevRaw+' → '+d.raw+')</title></circle>';
  });
  [0,Math.floor((records.length-1)/2),records.length-1].filter(function(v,i,a){return a.indexOf(v)===i;}).forEach(function(i){svg+='<text x="'+x(i)+'" y="'+(h-20)+'" text-anchor="middle" fill="var(--text2)" font-size="12">'+(records[i].session!=null?'s'+esc(String(records[i].session))+' · ':'')+'record '+(i+1)+'</text>';});
  svg+='</svg>';
  var drops=dropEvents.length;
  var latest=records[records.length-1], summary='<div class="ledger-cards"><article><h2>'+ledgerNumber(latest.raw)+'</h2><p>Raw count in the latest recorded snapshot</p></article><article><h2>'+ledgerNumber(latest.trust_weighted)+'</h2><p>Trust-weighted count in that snapshot</p></article><article><h2>'+drops+'</h2><p>Recorded decreases in consecutive raw counts</p></article></div>';
  var dropHighlights = '';
  if (dropEvents.length) {
    dropHighlights = '<section style="margin:18px 0"><h2 style="font-size:20px;margin-bottom:6px">Moments of epistemic correction (' + dropEvents.length + ' recorded decreases)</h2><p style="font-size:14px;color:var(--text2);margin-bottom:10px">Amber markers on the curve mark snapshots where the raw count decreased—for example when a vacuous statement, specification-form theorem, or inconsistent axiom pair was audited and reverted to an open sorry.</p><div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(220px,1fr));gap:10px">'
      + dropEvents.slice(-6).reverse().map(function(d) {
        var sid = d.session != null ? String(d.session) : '';
        return '<div style="padding:10px 12px;border:1px solid var(--border);border-left:3px solid var(--amber);border-radius:6px;background:var(--bg1)"><div style="display:flex;justify-content:space-between;align-items:center;font-family:var(--font-mono);font-size:12px"><strong>' + (sid ? 'Session s' + esc(sid) : 'Record #' + (d.idx + 1)) + '</strong><span style="color:var(--amber);font-weight:600">' + ledgerNumber(d.delta) + ' (' + ledgerNumber(d.prevRaw) + ' → ' + ledgerNumber(d.raw) + ')</span></div><div style="font-size:12px;color:var(--text3);margin-top:4px">' + esc(d.date || 'date not recorded') + (sid ? ' · <a href="/live?session=' + encodeURIComponent(sid) + '">Inspect session record →</a>' : '') + '</div></div>';
      }).join('') + '</div></section>';
  }
  var table='<details class="ledger-method"><summary>Inspect all '+records.length+' snapshots and their changes</summary><div class="ledger-table-wrap"><table><caption>Producer order, newest record first. Changes compare adjacent records; missing counts remain missing.</caption><thead><tr><th>Session</th><th>Recorded date</th><th>Raw</th><th>Weighted</th><th>Raw change</th></tr></thead><tbody>';
  records.map(function(r,i){var delta=i&&finite(r.raw)&&finite(records[i-1].raw)?r.raw-records[i-1].raw:null;var sid=r.session!=null?String(r.session):'';return '<tr><td>'+(sid?'<a href="/live?session='+encodeURIComponent(sid)+'">s'+esc(sid)+'</a>':'not recorded')+'</td><td>'+esc(r.date || 'not recorded')+'</td><td>'+ledgerNumber(r.raw)+'</td><td>'+ledgerNumber(r.trust_weighted)+'</td><td>'+(finite(delta)&&delta>0?'+':'')+ledgerNumber(delta)+'</td></tr>';}).reverse().forEach(function(r){table+=r;});table+='</tbody></table></div></details>';
  var buckets='<h2>Current classifier categories</h2><p>This separate snapshot classifies tracked entries. The headline includes genuine, specified and axiom-discharged entries; it is not the total of every category below. Historical definitions and populations can change.</p><div class="ledger-table-wrap"><table><thead><tr><th>Category</th><th>Recorded count</th><th>Classifier meaning</th></tr></thead><tbody>';
  Object.keys(pk.counts || {}).forEach(function(k){buckets+='<tr><td>'+esc(k.replace(/_/g,' '))+'</td><td>'+ledgerNumber(pk.counts[k])+'</td><td>'+esc((pk.methodology||{})[k] || 'See the classifier source and the glossary for this category.')+'</td></tr>';});buckets+='</tbody></table></div>';
  _surfaceShell('The count can go down', 'A count is a record of a classification, not a measure of how much physics is true. Decreases deserve an explanation; a chart alone does not establish why they happened.', ledgerReceipt('Latest history record',latest.date)+summary+'<p>Solid green: raw. Dashed blue: trust-weighted. Weights are project accounting rules, not probabilities. <a href="/glossary#honest-count">Read the definitions</a>.</p><label class="ledger-scale"><input id="history-zero" type="checkbox"'+(zero?' checked':'')+'> Start the vertical axis at zero</label><div id="history-hover-readout" style="min-height:22px;font:12px var(--font-mono);color:var(--text2);margin:4px 0">Hover or tap the chart to inspect individual snapshots.</div>'+svg+'<p class="ledger-receipt">Horizontal spacing is one recorded snapshot per step, not elapsed time. '+(zero?'Zero-based':'Zoomed')+' vertical scale: '+ledgerNumber(lo)+'–'+ledgerNumber(hi)+'. Gaps stay gaps; no causal annotations are inferred.</p>'+dropHighlights+table+buckets+'<p><a href="/api/intelligence" download="physproof-intelligence.json">Download the source data</a> · <a href="/live">Read the session records</a> · <a href="/progress">Inspect current proof progress</a></p>');
  document.getElementById('history-zero').onchange=function(e){window._ledgerHistoryZero=e.target.checked;renderHonestHistoryView();document.getElementById('history-zero').focus();};
  var chartEl = document.getElementById('honest-history-svg'), readoutEl = document.getElementById('history-hover-readout');
  if (chartEl && readoutEl && records.length > 0) {
    chartEl.addEventListener('mousemove', function(ev) {
      var rect = chartEl.getBoundingClientRect();
      if (!rect.width) return;
      var relX = (ev.clientX - rect.left) / rect.width * w;
      var frac = Math.max(0, Math.min(1, (relX - pad) / Math.max(1, w - 2 * pad)));
      var idx = Math.round(frac * (records.length - 1));
      var rec = records[idx];
      if (!rec) return;
      var prev = idx > 0 ? records[idx - 1] : null;
      var dRaw = prev && finite(rec.raw) && finite(prev.raw) ? rec.raw - prev.raw : null;
      readoutEl.textContent = 'Record #' + (idx + 1) + (rec.session != null ? ' (s' + rec.session + ')' : '') + ' · ' + (rec.date || 'date unrecorded') + ' · Raw: ' + ledgerNumber(rec.raw) + (dRaw !== null ? ' (' + (dRaw > 0 ? '+' : '') + ledgerNumber(dRaw) + ')' : '') + ' · Trust-weighted: ' + ledgerNumber(rec.trust_weighted);
    });
  }
}
`;
