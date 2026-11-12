// Progress observatory: reviewed mathematical changes, with their evidence limits.
// The client code is injected into CLIENT_APP_JS. String.raw keeps regular
// expressions intact across the dashboard's HTML/template-literal boundary.
export const PROGRESS_CSS = String.raw`
.pp-observatory { max-width:1200px; margin:0 auto; padding:32px 4px 80px; color:var(--text); font-size:14px; line-height:1.65; }
.pp-observatory * { box-sizing:border-box; min-width:0; }
.pp-observatory h1,.pp-observatory h2,.pp-observatory h3,.pp-observatory h4 { color:var(--heading-color); line-height:1.3; margin:0; font-weight:600; }
.pp-observatory h1 { font-size:clamp(28px,4.2vw,44px); letter-spacing:-.04em; max-width:760px; }
.pp-observatory h2 { font-size:23px; letter-spacing:-.02em; }
.pp-observatory h3 { font-size:17px; }
.pp-observatory h4 { font-size:14px; }
.pp-observatory p { margin:8px 0 14px; }
.pp-observatory a { color:var(--cyan); text-underline-offset:4px; overflow-wrap:anywhere; }
.pp-observatory a:hover { color:var(--heading-color); }
.pp-observatory a:focus-visible,.pp-observatory button:focus-visible,.pp-observatory summary:focus-visible { outline:2px solid var(--cyan); outline-offset:4px; border-radius:3px; }
.pp-observatory button { font:inherit; color:var(--text-bright); background:var(--bg2); border:1px solid var(--border3); border-radius:6px; min-height:44px; padding:8px 14px; cursor:pointer; }
.pp-observatory button:disabled { cursor:wait; color:var(--text2); }
.pp-observatory code { font:inherit; font-size:12px; overflow-wrap:anywhere; }
.pp-observatory .po-eyebrow { color:var(--cyan); font-size:12px; text-transform:uppercase; letter-spacing:.12em; margin:0 0 12px; }
.pp-observatory .po-hero { display:flex; justify-content:space-between; gap:24px; align-items:flex-start; margin-bottom:22px; }
.pp-observatory .po-intro { color:var(--text2); max-width:730px; font-size:15px; }
.pp-observatory .po-freshness { color:var(--text2); font-size:12px; }
.pp-observatory .po-session-records { border-block:1px solid var(--border3); padding:18px 0; }
.pp-observatory .po-session-records article { margin-top:16px; }
.pp-observatory .po-session-records article p { margin:5px 0; }
.pp-observatory .po-muted { color:var(--text2); font-size:13px; }
.pp-observatory .po-evidence { display:grid; grid-template-columns:repeat(4,minmax(0,1fr)); border:1px solid var(--border3); border-radius:8px; background:var(--bg1); margin:18px 0 12px; }
.pp-observatory .po-receipt { padding:15px 16px; border-left:1px solid var(--border3); }
.pp-observatory .po-receipt:first-child { border-left:0; }
.pp-observatory .po-receipt h3 { font-size:13px; margin-bottom:7px; }
.pp-observatory .po-receipt .po-revision { display:block; color:var(--text-bright); font-size:13px; margin:7px 0; }
.pp-observatory .po-receipt p { font-size:12px; margin:5px 0 0; color:var(--text2); overflow-wrap:anywhere; }
.pp-observatory .po-receipt details { margin-top:4px; }
.pp-observatory .po-receipt summary { padding:6px 0; }
.pp-observatory .po-status { display:inline-flex; align-items:center; gap:6px; font-size:12px; color:var(--text2); border:1px solid var(--border3); padding:2px 8px; border-radius:99px; vertical-align:middle; }
.pp-observatory .po-status::before { content:''; width:6px; height:6px; border:1px solid currentColor; border-radius:50%; flex-shrink:0; }
.pp-observatory .po-status.good::before { background:currentColor; }
.pp-observatory .po-status.good { color:var(--green); }
.pp-observatory .po-status.warn { color:var(--amber); border-style:dashed; }
.pp-observatory .po-status.bad { color:var(--red); }
.pp-observatory .po-jumps { display:grid; grid-template-columns:repeat(6,minmax(0,1fr)); border-top:1px solid var(--border3); border-bottom:1px solid var(--border3); margin:28px 0 12px; }
.pp-observatory .po-jump { display:flex; flex-direction:column; gap:3px; min-height:112px; padding:17px 12px; text-decoration:none; border-left:1px solid var(--border); }
.pp-observatory .po-jump:first-child { border-left:0; }
.pp-observatory .po-jump strong { color:var(--heading-color); font-size:28px; line-height:1.2; font-variant-numeric:tabular-nums; font-weight:500; }
.pp-observatory .po-jump span { color:var(--text); font-size:12px; }
.pp-observatory .po-jump small { color:var(--text2); font-size:11px; }
.pp-observatory .po-section { padding:34px 0; border-bottom:1px solid var(--border3); scroll-margin-top:20px; }
.pp-observatory .po-section-head { display:flex; gap:15px; align-items:flex-start; margin-bottom:20px; }
.pp-observatory .po-section-number { font-size:12px; color:var(--text2); border:1px solid var(--border3); border-radius:50%; width:30px; height:30px; display:grid; place-items:center; flex-shrink:0; margin-top:1px; }
.pp-observatory .po-section-heading { flex:1; }
.pp-observatory .po-section-heading p { color:var(--text2); max-width:820px; margin:8px 0 0; }
.pp-observatory .po-grid { display:grid; grid-template-columns:repeat(2,minmax(0,1fr)); gap:16px; }
.pp-observatory .po-card { background:var(--bg1); border:1px solid var(--border); border-radius:8px; padding:20px; overflow-wrap:anywhere; }
.pp-observatory .po-card-head { display:flex; gap:12px; justify-content:space-between; align-items:flex-start; flex-wrap:wrap; }
.pp-observatory .po-card-head h3 { flex:1 1 180px; }
.pp-observatory .po-timeline { list-style:none; padding:0 0 0 22px; margin:0 0 0 6px; border-left:1px solid var(--border3); }
.pp-observatory .po-timeline>li { position:relative; margin:0 0 20px; }
.pp-observatory .po-timeline>li:last-child { margin-bottom:0; }
.pp-observatory .po-timeline>li::before { content:''; position:absolute; left:-28px; top:26px; width:11px; height:11px; background:var(--bg); border:2px solid var(--cyan); border-radius:50%; }
.pp-observatory .po-revisions { display:flex; flex-wrap:wrap; gap:8px; color:var(--text2); font-size:12px; margin:9px 0 14px; }
.pp-observatory .po-scores { display:grid; grid-template-columns:repeat(3,minmax(0,1fr)); gap:12px; margin:16px 0; }
.pp-observatory .po-score { border-top:1px solid var(--border3); padding-top:10px; }
.pp-observatory .po-score strong { display:block; font-size:29px; font-weight:500; line-height:1.2; color:var(--heading-color); font-variant-numeric:tabular-nums; }
.pp-observatory .po-score span { display:block; color:var(--text2); font-size:12px; margin-top:5px; }
.pp-observatory .po-limits { font-size:12px; color:var(--text2); border-left:2px solid var(--border3); margin:16px 0 0; padding:0 0 0 12px; list-style:none; }
.pp-observatory .po-limits li+li { margin-top:5px; }
.pp-observatory .po-empty { padding:18px 20px; border:1px dashed var(--border3); border-radius:6px; color:var(--text2); font-size:13px; }
.pp-observatory .po-alert { padding:14px 18px; border-left:3px solid var(--amber); background:var(--bg2); margin:15px 0; color:var(--text); }
.pp-observatory details { margin-top:13px; }
.pp-observatory summary { min-height:44px; padding:10px 0; cursor:pointer; color:var(--text-bright); font-size:13px; overflow-wrap:anywhere; }
.pp-observatory .po-ref-list { list-style:none; margin:0; padding:0; }
.pp-observatory .po-ref-list li { padding:9px 0; border-top:1px solid var(--border); overflow-wrap:anywhere; }
.pp-observatory .po-ref { display:inline-block; min-height:32px; padding:5px 0; font-size:12px; }
.pp-observatory .po-atlas { display:inline-flex; min-height:44px; align-items:center; padding:6px 10px; font-size:12px; margin-left:8px; border:1px solid var(--border3); border-radius:5px; text-decoration:none; }
.pp-observatory .po-ref-note { color:var(--text2); font-size:11px; display:block; }
.pp-observatory .po-assumption-total { display:flex; gap:12px; align-items:baseline; margin:16px 0; }
.pp-observatory .po-assumption-total strong { color:var(--heading-color); font-size:35px; line-height:1; font-weight:500; }
.pp-observatory .po-stack { display:flex; height:13px; gap:3px; margin:14px 0; }
.pp-observatory .po-stack span { background:var(--text2); border-radius:2px; min-width:4px; }
.pp-observatory .po-category-mathematical_debt { --po-cat:var(--blue); }
.pp-observatory .po-category-physical_assumption { --po-cat:var(--amber); }
.pp-observatory .po-category-permanent_admission { --po-cat:var(--purple); }
.pp-observatory .po-category-sorry { --po-cat:var(--red); }
.pp-observatory .po-category-native_decide { --po-cat:var(--cyan); }
.pp-observatory .po-category-open_proof { --po-cat:var(--red); }
.pp-observatory .po-category-compiler_trust { --po-cat:var(--cyan); }
.pp-observatory .po-category-unclassified { --po-cat:var(--text2); }
.pp-observatory .po-stack .po-segment { background:var(--po-cat); }
.pp-observatory .po-categories { display:flex; flex-wrap:wrap; gap:8px 15px; padding:0; margin:0; list-style:none; font-size:12px; color:var(--text2); }
.pp-observatory .po-categories li::before { content:''; display:inline-block; width:8px; height:8px; background:var(--po-cat); margin-right:6px; }
.pp-observatory .po-scope { display:grid; grid-template-columns:1fr 1fr; gap:0; margin:17px 0 12px; border-top:1px solid var(--border3); border-bottom:1px solid var(--border3); }
.pp-observatory .po-scope>div { padding:16px 18px 16px 0; }
.pp-observatory .po-scope>div+div { padding-left:18px; border-left:1px solid var(--border3); }
.pp-observatory .po-scope small { display:block; text-transform:uppercase; letter-spacing:.08em; font-size:11px; color:var(--text2); margin-bottom:8px; }
.pp-observatory .po-scope .po-after small { color:var(--cyan); }
.pp-observatory .po-scope p { margin:0; font-size:14px; white-space:pre-wrap; }
.pp-observatory .po-branches { list-style:none; padding:0 0 0 18px; margin:16px 0 0 4px; border-left:1px solid var(--border3); }
.pp-observatory .po-branches>li { position:relative; padding:5px 0 9px; }
.pp-observatory .po-branches>li::before { content:''; position:absolute; left:-19px; top:18px; width:12px; height:1px; background:var(--border3); }
.pp-observatory .po-stream h3 { border-top:3px solid var(--cyan); padding-top:15px; margin-bottom:12px; }
.pp-observatory .po-stream.po-questions h3 { border-top-color:var(--amber); }
.pp-observatory .po-stream article { border-top:1px solid var(--border); padding:15px 0; }
.pp-observatory .po-question { font-size:15px; color:var(--text-bright); }
.pp-observatory .po-counterexample { border-top:3px solid var(--coral); }
.pp-observatory .po-counterexample .po-lesson { font-size:15px; margin:16px 0; color:var(--text-bright); }
.pp-observatory .po-method { color:var(--text2); font-size:12px; padding-top:22px; }
.pp-observatory .po-method dl { margin:12px 0 0; }
.pp-observatory .po-method dt { font-weight:600; color:var(--text); margin-top:12px; }
.pp-observatory .po-method dd { margin:4px 0 0; }
.pp-observatory-summary { color:var(--cyan); text-decoration:none; font-size:11px; display:inline-flex; flex-wrap:wrap; align-items:center; gap:5px; min-height:32px; }
.pp-observatory-summary:focus-visible { outline:2px solid var(--cyan); outline-offset:3px; }
.pp-observatory .tao-pipeline-card { background:var(--bg1); border:1px solid var(--border3); border-radius:8px; padding:18px 20px; margin:20px 0 12px; }
.pp-observatory .tao-pipeline-head { display:flex; justify-content:space-between; align-items:flex-start; gap:12px; flex-wrap:wrap; margin-bottom:12px; }
.pp-observatory .tao-pipeline-sliders { display:grid; grid-template-columns:repeat(2,minmax(0,1fr)); gap:14px; margin:12px 0; }
.pp-observatory .tao-slider-field label { display:flex; justify-content:space-between; gap:8px; font-size:12px; color:var(--text-bright); margin-bottom:4px; }
.pp-observatory .tao-slider-field input[type="range"] { width:100%; accent-color:var(--cyan); }
.pp-observatory .tao-metrics { display:grid; grid-template-columns:repeat(4,minmax(0,1fr)); gap:10px; margin:12px 0; }
.pp-observatory .tao-metric { border:1px solid var(--border); border-radius:6px; padding:10px 12px; background:var(--bg); }
.pp-observatory .tao-metric strong { display:block; font-size:20px; font-weight:600; color:var(--heading-color); font-variant-numeric:tabular-nums; }
.pp-observatory .tao-metric span { display:block; font-size:11px; color:var(--text2); margin-top:3px; }
.pp-observatory .tao-chart { width:100%; height:auto; display:block; margin-top:8px; border-top:1px solid var(--border); padding-top:8px; }
@media(max-width:850px) { .pp-observatory .tao-metrics { grid-template-columns:repeat(2,minmax(0,1fr)); } }
@media(max-width:599px) { .pp-observatory .tao-pipeline-sliders { grid-template-columns:1fr; } }
@media(max-width:850px) { .pp-observatory .po-jumps { grid-template-columns:repeat(3,minmax(0,1fr)); } .pp-observatory .po-jump:nth-child(4) { border-left:0; } .pp-observatory .po-jump:nth-child(n+4) { border-top:1px solid var(--border); } .pp-observatory .po-evidence { grid-template-columns:repeat(2,minmax(0,1fr)); } .pp-observatory .po-receipt:nth-child(3) { border-left:0; } .pp-observatory .po-receipt:nth-child(n+3) { border-top:1px solid var(--border3); } }
@media(max-width:599px) { .pp-observatory { padding:20px 12px 70px; font-size:14px; } .pp-observatory .po-hero { display:block; } .pp-observatory .po-hero button { margin-top:8px; } .pp-observatory .po-grid { grid-template-columns:1fr; } .pp-observatory h2 { font-size:21px; } .pp-observatory .po-section { padding:27px 0; } .pp-observatory .po-section-head { flex-wrap:wrap; gap:10px; } .pp-observatory .po-section-head>.po-status { margin-left:40px; } .pp-observatory .po-card { padding:15px; } .pp-observatory .po-jump { min-height:111px; padding:13px 8px; } .pp-observatory .po-jump small { font-size:12px; } .pp-observatory .po-jump span { font-size:13px; } .pp-observatory .po-receipt { padding:12px; } .pp-observatory .po-scores { gap:8px; } .pp-observatory .po-score strong { font-size:25px; } .pp-observatory .po-score span { font-size:13px; } .pp-observatory .po-scope { grid-template-columns:1fr; } .pp-observatory .po-scope>div { padding:13px 0; } .pp-observatory .po-scope>div+div { padding:13px 0; border-left:0; border-top:1px solid var(--border); } .pp-observatory .po-ref { min-height:44px; padding:9px 0; } .pp-observatory .po-timeline { padding-left:15px; margin-left:3px; } .pp-observatory .po-timeline>li::before { left:-21px; } }
@media(prefers-reduced-motion:reduce) { .pp-observatory,.pp-observatory * { scroll-behavior:auto!important; animation:none!important; transition:none!important; } }
@media(max-width:599px) { .pp-observatory p,.pp-observatory span,.pp-observatory small,.pp-observatory code,.pp-observatory li,.pp-observatory a,.pp-observatory summary,.pp-observatory dt,.pp-observatory dd { font-size:14px; } .pp-observatory .po-jump { min-height:140px; } .pp-observatory-summary { font-size:14px; min-height:44px; } }
`;

// s920 (header freshness, C6): the Progress status line names the latest
// REVIEWED comparison. When the producer reports that the Lean source changed
// since that review (methodology.annotation_status "stale", with
// review_lag_commits when present) the line says so, whatever the panel
// status; "unavailable" reads "review status unknown". A failed load is
// retried by the next stats render instead of pinning "evidence unavailable"
// for the life of the tab, and the SPA poll forces a refetch whenever a push
// rotates lastSync (client-app.js).
export const PROGRESS_JS = String.raw`
var PP_PROGRESS = { data:null, phase:'idle', error:null, promise:null, events:false, fetchedAt:0, tao:{lambda:12,cap:8} };
var PP_PROGRESS_CSS = ${JSON.stringify(PROGRESS_CSS)};
var PP_PROGRESS_SECTIONS = [
  ['dividends','Proof dividend','Compared milestones'],
  ['landmarks','Remaining assumptions','Tracked landmarks'],
  ['scope_gains','Mathematical scope','Reviewed scope gains'],
  ['reuse','Reuse','Shared results'],
  ['frontier','Frontier','Tracked targets'],
  ['dead_ends','Dead ends','Reviewed counterexamples']
];
function poText(value) { return typeof value==='string' || typeof value==='number' ? String(value) : ''; }
function poEsc(value) { return poText(value).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;').replace(/'/g,'&#39;'); }
function poArray(value) { return Array.isArray(value) ? value : []; }
function poCount(value) { return typeof value==='number' && Number.isFinite(value) && value>=0 && Number.isInteger(value) ? value : null; }
function poNumber(value) { var n=poCount(value); return n===null ? 'Unknown' : n.toLocaleString('en-US'); }
function poLabel(value) { return poText(value).replace(/_/g,' '); }
function poStatus(value) {
  var labels={available:'Available',partial:'Partial evidence',unavailable:'Unavailable',stale:'Stale evidence',dirty:'Uncommitted source',verified:'Verified',kernel_pure:'Kernel-pure',assumptions_remaining:'Assumptions remain',unknown:'Unknown',loading:'Loading',failed:'Fetch failed',ready:'Prerequisites cleared',prerequisites_cleared:'Recorded prerequisites cleared',cleared:'Cleared in current snapshot',blocked:'Prerequisites remain',kernel_refuted:'Refuted claim',model_limitation:'Model separation'};
  return labels[value] || (poLabel(value) || 'Unknown');
}
function poBadge(status) {
  var cls=['available','verified','kernel_pure'].indexOf(status)>=0 ? 'good' : ['stale','partial','dirty'].indexOf(status)>=0 ? 'warn' : status==='failed' ? 'bad' : '';
  return '<span class="po-status '+cls+'">'+poEsc(poStatus(status))+'</span>';
}
function poPanel(data,key) { var p=data && data[key]; return p && typeof p==='object' ? p : {status:'unavailable',items:[],limits:['Evidence for this section is not available.']}; }
function poLimits(value) { var rows=poArray(value).filter(function(v){return poText(v);}); return rows.length ? '<ul class="po-limits">'+rows.map(function(v){return '<li>'+poEsc(v)+'</li>';}).join('')+'</ul>' : ''; }
function poEmpty(text) { return '<p class="po-empty">'+poEsc(text)+'</p>'; }
function poRevision(value) { var s=poText(value); return /^[a-f0-9]{7,64}$/i.test(s) ? s : null; }
function poRevisionLink(value) { var rev=poRevision(value); return rev ? '<a href="https://git.sr.ht/~thisness-us/PhysProof-alpha/commit/'+encodeURIComponent(rev)+'" target="_blank" rel="noopener noreferrer" title="'+poEsc(rev)+'" aria-label="View commit '+poEsc(rev)+'"><code>'+poEsc(rev.slice(0,12))+'</code></a>' : '<span>Revision not recorded</span>'; }
function poFile(value) {
  var f=poText(value);
  return /^(PhysProof\.lean|PhysProof\/[^?#\\\u0000]+\.lean)$/.test(f) && !f.split('/').some(function(p){return p==='..'||p==='.'||!p;}) ? f : null;
}
function poRepoFile(value) {
  var f=poText(value);
  return poFile(f) || (/^(?:(?:META|docs|data)\/[A-Za-z0-9_./-]+\.(?:md|json)|\.roads\.json)$/.test(f) && !f.split('/').some(function(p){return p==='..'||p==='.'||!p;}) ? f : null);
}
function poRef(ref,data,atlas) {
  ref=ref && typeof ref==='object' ? ref : {};
  var label=poText(ref.name)||poText(ref.file)||'Source reference unavailable';
  var file=poRepoFile(ref.file), lean=poFile(ref.file), line=poCount(ref.line), rev=poRevision(ref.revision);
  if(line===0) line=null;
  var historical=!!ref.revision && rev!==poRevision(data && data.source_revision);
  var html;
  var repository=historical || !lean, linkRev=rev||poRevision(data && data.source_revision);
  if(file && (!ref.revision || rev) && (!repository || linkRev)) {
    var url=repository ? 'https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/'+encodeURIComponent(linkRev)+'/item/'+file.split('/').map(encodeURIComponent).join('/')+(line?'#L'+line:'') : '/?file='+encodeURIComponent(file)+(line?'#L'+line:'');
    html='<a class="po-ref" href="'+poEsc(url)+'"'+(repository?' target="_blank" rel="noopener noreferrer"':' data-progress-source="'+poEsc(file)+'" data-progress-line="'+(line||1)+'"')+'>'+poEsc(label)+'</a>';
  } else { html='<span class="po-ref">'+poEsc(label)+'</span>'; }
  var current=historical ? ref.current_ref : ref;
  if(atlas && current && poFile(current.file) && poText(current.name)) html+='<a class="po-atlas" href="/atlas?focus='+encodeURIComponent('d:'+current.name)+'&amp;names=lean" aria-label="Find '+poEsc(current.name)+' in current Proof Atlas">'+(historical?'Current Atlas':'Atlas')+' ↗</a>';
  if(historical && rev) html+='<span class="po-ref-note">Historical source · '+poEsc(rev)+'</span>';
  if(ref.promotion_kind) html+='<span class="po-ref-note">'+poEsc(ref.promotion_kind==='axiom_to_theorem'?'Axiom replaced by theorem':ref.promotion_kind==='existing_declaration'?'Existing declaration made kernel-pure':poLabel(ref.promotion_kind))+'</span>';
  return html;
}
function poRefs(refs,data,atlas) { return '<ul class="po-ref-list">'+poArray(refs).map(function(ref){return '<li>'+poRef(ref,data,atlas)+(ref.status?' '+poBadge(ref.status):'')+'</li>';}).join('')+'</ul>'; }
function poDetails(label,refs,data,key,atlas) {
  if(!Array.isArray(refs)) return '<p class="po-muted">'+poEsc(label)+': evidence unavailable.</p>';
  if(!refs.length) return '';
  return '<details data-progress-detail="'+poEsc(key)+'"><summary>'+poEsc(label)+' · '+refs.length+'</summary>'+poRefs(refs,data,atlas)+'</details>';
}
function poDate(value) { var s=poText(value), d=new Date(s); return s && Number.isFinite(d.getTime()) ? d.toISOString().slice(0,16).replace('T',' ')+' UTC' : 'Time not recorded'; }
function poEvidence(data) {
  return '<div class="po-evidence" aria-label="Separate verification receipts">'+[['source','Source'],['build','Build'],['replay','Kernel replay'],['publication','Publication']].map(function(pair){
    var e=data && data.evidence && data.evidence[pair[0]] || {};
    return '<article class="po-receipt" data-progress-evidence="'+pair[0]+'"><h3>'+pair[1]+'</h3>'+poBadge(e.status)+'<span class="po-revision">'+poRevisionLink(e.revision)+'</span><details data-progress-detail="evidence-'+pair[0]+'"><summary>Evidence details</summary><p>'+poEsc(poDate(e.recorded_at))+'</p><p>'+poEsc(e.detail||'No receipt available.')+'</p>'+(e.reference?poRef(e.reference,data,false):'')+'</details></article>';
  }).join('')+'</div><p class="po-muted">These receipts can name different revisions. A build, a kernel replay, and a publication are separate evidence.</p>';
}
function poScore(value,label) { return '<div class="po-score"><strong>'+poNumber(value)+'</strong><span>'+poEsc(label)+'</span></div>'; }
function poDividends(p,data) {
  var items=poArray(p.items);
  if(!items.length) return poEmpty(p.status==='available'?'No retirement comparisons are recorded in this inventory.':'Retirement comparisons are not available.');
  return '<ol class="po-timeline">'+items.map(function(item,i){
    var c=item.cohort||{}, key='dividend-'+i;
    var reduced=poArray(item.reduced_assumptions);
    return '<li><article class="po-card"><div class="po-card-head"><h3>'+poEsc(item.label||item.id||'Retirement comparison')+'</h3>'+poBadge(item.status||p.status)+'</div><div class="po-revisions"><span>Before</span>'+poRevisionLink(item.before_revision)+'<span aria-hidden="true">→</span><span>After</span>'+poRevisionLink(item.after_revision)+'</div><div class="po-scores">'+poScore(Array.isArray(item.retired_axioms)?item.retired_axioms.length:null,'retired assumptions')+poScore(Array.isArray(item.newly_pure)?item.newly_pure.length:null,'newly kernel-pure declarations')+poScore(Array.isArray(item.reduced_assumptions)?item.reduced_assumptions.length:null,'smaller assumption sets')+'</div><p class="po-muted">Compared '+poNumber(c.matched)+' matching names · inventories '+poNumber(c.before)+' before / '+poNumber(c.after)+' after.</p>'+poDetails('Retired assumptions',item.retired_axioms,data,key+'-retired',true)+poDetails('Declarations made kernel-pure',item.newly_pure,data,key+'-pure',true)+(reduced.length?'<details data-progress-detail="'+key+'-reduced"><summary>Declarations with fewer assumptions · '+reduced.length+'</summary>'+reduced.map(function(r){return '<div>'+poRef(r,data,true)+'<p class="po-muted">Removed: '+poEsc(poArray(r.removed).join(', ')||'none recorded')+'<br>Added: '+poEsc(poArray(r.added).join(', ')||'none recorded')+'</p></div>';}).join('')+'</details>':'')+poDetails('Introduced declarations — separate from promotions',item.introduced,data,key+'-introduced',true)+poDetails('Removed declarations — not proof gains',item.removed,data,key+'-removed',false)+poDetails('Regressions',item.regressions,data,key+'-regressions',true)+poDetails('Excluded or uncertain declarations',item.unknown||[],data,key+'-unknown',true)+poDetails('Changed statements — excluded from promotions',item.statement_changes||[],data,key+'-statement-changes',true)+poLimits(item.limits)+'</article></li>';
  }).join('')+'</ol>';
}
function poCategory(value) { return ['mathematical_debt','physical_assumption','permanent_admission','sorry','native_decide','open_proof','compiler_trust'].indexOf(value)>=0?value:'unclassified'; }
function poLandmarks(p,data) {
  if(!poArray(p.items).length) return poEmpty(p.status==='available'?'No landmarks are selected in this inventory.':'Landmark assumption evidence is unavailable.');
  return '<div class="po-grid">'+p.items.map(function(item,i){
    var count=poCount(item.assumption_count), assumptions=poArray(item.assumptions), groups={};
    assumptions.forEach(function(a){var key=poCategory(a.category); groups[key]=(groups[key]||0)+1;});
    if(count!==null && count>assumptions.length) groups.unclassified=(groups.unclassified||0)+count-assumptions.length;
    var keys=Object.keys(groups), total=keys.reduce(function(n,k){return n+groups[k];},0);
    var stack=total?'<div class="po-stack" aria-hidden="true">'+keys.map(function(k){return '<span class="po-segment po-category-'+k+'" style="flex:'+groups[k]+'"></span>';}).join('')+'</div><ul class="po-categories">'+keys.map(function(k){return '<li class="po-category-'+k+'">'+poEsc(poLabel(k))+' · '+groups[k]+'</li>';}).join('')+'</ul>':'';
    var message=count===0 && item.kernel_pure===true ? 'No assumptions beyond the standard Lean axioms occur in this closure.' : count===null ? 'This declaration has no usable axiom census; its count is unknown.' : 'Nonstandard assumptions in the transitive axiom closure.';
    return '<article class="po-card"><div class="po-card-head"><h3>'+poEsc(item.label||'Landmark')+'</h3>'+poBadge(item.status||p.status)+'</div>'+poRef(item.declaration,data,true)+(item.summary?'<p>'+poEsc(item.summary)+'</p>':'')+'<div class="po-assumption-total"><strong>'+poNumber(count)+'</strong><span class="po-muted">nonstandard assumptions</span></div><p class="po-muted">'+message+'</p>'+stack+(assumptions.length?'<details data-progress-detail="landmark-'+i+'"><summary>Read the assumptions</summary><ul class="po-ref-list">'+assumptions.map(function(a){return '<li>'+poBadge(poCategory(a.category))+' '+(a.reference?poRef(a.reference,data,true):'<span class="po-ref">'+poEsc(a.name)+'</span>')+'</li>';}).join('')+'</ul></details>':'')+poLimits(item.limits)+'</article>';
  }).join('')+'</div>';
}
function poScope(p,data) {
  if(!poArray(p.items).length) return poEmpty(p.status==='available'?'No reviewed scope changes are recorded.':'Reviewed scope evidence is unavailable.');
  return '<div class="po-grid">'+p.items.map(function(item,i){
    return '<article class="po-card"><div class="po-card-head"><h3>'+poEsc(item.label||'Reviewed scope change')+'</h3>'+poBadge(item.status||'unknown')+'</div><div class="po-scope"><div><small>Before</small><p>'+poEsc(item.before||'Before-state not recorded.')+'</p></div><div class="po-after"><small>After</small><p>'+poEsc(item.after||'After-state not recorded.')+'</p></div></div>'+poRef(item.source,data,true)+(item.before_source?'<p class="po-muted">Before statement: '+poRef(item.before_source,data,false)+'</p>':'')+poDetails('Supporting declarations',item.supporting_sources||[],data,'scope-'+i+'-support',true)+poLimits(item.limits)+'</article>';
  }).join('')+'</div>';
}
function poReuse(p,data) {
  if(!poArray(p.items).length) return poEmpty(p.status==='available'?'No reusable declarations are selected in this inventory.':'Compiler-use evidence is unavailable; this is not a zero-consumer result.');
  return '<div class="po-grid">'+p.items.map(function(item,i){return '<article class="po-card"><div class="po-card-head"><h3>'+poEsc(item.declaration && item.declaration.name ||'Shared result')+'</h3>'+poBadge(item.status||p.status)+'</div><div class="po-assumption-total"><strong>'+poNumber(item.consumer_count)+'</strong><span class="po-muted">direct declaration consumers</span></div>'+poRef(item.declaration,data,true)+'<ul class="po-branches">'+poArray(item.domains).map(function(domain,j){return '<li><h4>'+poEsc(domain.name||'Unclassified domain')+'</h4>'+poDetails('Compiler-recorded consumers',domain.consumers,data,'reuse-'+i+'-'+j,true)+'</li>';}).join('')+'</ul>'+poLimits(item.limits)+'</article>';}).join('')+'</div>';
}
function poFrontier(p,data) {
  var m=p.movement||{status:'unavailable',items:[],newly_exposed:[],limits:['No comparable prerequisite baseline is recorded.']};
  var changed=poArray(m.items), exposed=poArray(m.newly_exposed);
  var left=changed.length?changed.map(function(item,i){
    var from=item.from_revision||m.from_revision, to=item.to_revision||m.to_revision;
    var arrays=['cleared','became_blocked','unknown','introduced','removed'];
    var unchanged=item.status==='available' && arrays.every(function(key){return Array.isArray(item[key]) && item[key].length===0;});
    return '<article><h4>'+poEsc(item.label||'Prerequisite change')+'</h4>'+poBadge(item.status||m.status)+'<div class="po-revisions"><span>Before</span>'+poRevisionLink(from)+'<span>→</span><span>After</span>'+poRevisionLink(to)+'</div>'+poRef(item.target,data,true)+(!from?'<p class="po-muted">Historical baseline unavailable; movement is unknown.</p>':'')+(unchanged?'<p class="po-muted">No recorded prerequisite changes in this interval.</p>':'')+poDetails('Cleared prerequisites',item.cleared,data,'cleared-'+i,true)+poDetails('Prerequisites that became blocked',item.became_blocked,data,'blocked-'+i,true)+poDetails('Comparison state unknown',poArray(item.unknown).map(function(ref){return Object.assign({},ref,{status:'unknown'});}),data,'unknown-'+i,true)+poDetails('Newly recorded prerequisites — not cleared blockers',item.introduced||[],data,'new-prerequisite-'+i,true)+poDetails('Removed prerequisites — not counted as cleared',item.removed||[],data,'removed-prerequisite-'+i,false)+poLimits(item.limits)+'</article>';
  }).join(''):poEmpty(m.status==='available'?'No prerequisite changes were observed on the compared inventory.':'Prerequisite movement is unknown without a comparable baseline.');
  var right=exposed.length?exposed.map(function(item){return '<article><p class="po-question">'+poEsc(item.label||item.name||'Recorded new question')+'</p>'+poRef(item.target||item,data,true)+(item.source?'<p class="po-muted">Review source: '+poRef(item.source,data,false)+'</p>':'')+poLimits(item.limits)+'</article>';}).join(''):poEmpty('No newly exposed questions are explicitly recorded. This does not imply there are none.');
  var snapshot=poArray(p.items).length?'<details data-progress-detail="frontier-snapshot"><summary>Current prerequisite inventory — a snapshot, not a change count</summary><div class="po-grid">'+p.items.map(function(item,i){return '<article class="po-card"><h4>'+poEsc(item.label||'Tracked target')+'</h4>'+poRef(item.target,data,true)+'<div class="po-scores">'+poScore(item.cleared_count,'recorded prerequisites cleared')+poScore(item.remaining_count,'recorded prerequisites remaining')+poScore(item.unknown_count,'prerequisites with unknown state')+'</div>'+poBadge(item.status||'unknown')+poDetails('Recorded prerequisites',item.prerequisites,data,'frontier-'+i,true)+(item.source?'<p class="po-muted">Registry source: '+poRef(item.source,data,false)+'</p>':'')+(item.pending_decision?'<p class="po-muted">Pending decision: '+poEsc(item.pending_decision)+'</p>':'')+poLimits(item.limits)+'</article>';}).join('')+'</div></details>':poEmpty('No current prerequisite snapshot is available.');
  return '<div class="po-revisions">'+poBadge(m.status)+(m.from_revision?poRevisionLink(m.from_revision)+'<span>→</span>'+poRevisionLink(m.to_revision):changed.length?'<span>Comparison intervals are shown per target below.</span>':'')+'</div><div class="po-grid"><div class="po-stream"><h3>Prerequisites cleared</h3>'+left+'</div><div class="po-stream po-questions"><h3>New questions exposed</h3>'+right+'</div></div>'+poLimits(m.limits)+snapshot;
}
function poDeadEnds(p,data) {
  if(!poArray(p.items).length) return poEmpty(p.status==='available'?'No reviewed counterexamples are recorded in this inventory.':'Counterexample evidence is unavailable.');
  return '<div class="po-grid">'+p.items.map(function(item,i){
    var model=item.status==='model_limitation';
    return '<article class="po-card po-counterexample" data-progress-dead-end="'+(model?'model-separation':'refutation')+'"><div class="po-card-head"><h3>'+poEsc(item.label||'Reviewed closed route')+'</h3>'+poBadge(item.verification_status||'unknown')+'</div><p class="po-muted">'+(model?'Model separation':'Refuted claim')+'</p><p class="po-lesson">'+poEsc(item.lesson||'Lesson not recorded.')+'</p><p class="po-muted">'+(model?'Overinterpretation ruled out':'Refuted target')+': <code>'+poEsc(typeof item.retired_target==='object'?item.retired_target.name:item.retired_target||'Target not recorded')+'</code></p><h4>'+(model?'Model separation witness':'Counterexample witness')+'</h4>'+poRef(item.witness,data,true)+poDetails('Supporting declarations',item.supporting_sources||[],data,'dead-end-'+i+'-support',true)+poLimits(item.limits)+'</article>';
  }).join('')+'</div>';
}
function poCoverage(value) {
  if(!value || typeof value!=='object' || Array.isArray(value)) return poEsc(value||'Coverage evidence not supplied.');
  var items=[['modules_measured','modules measured'],['excluded_unresolved_consumers','unresolved consumers excluded']];
  var text=items.map(function(pair){return poNumber(value[pair[0]])+' '+pair[1];}).join(' · ');
  var modules=['missing_modules','stale_modules','malformed_modules'].map(function(key){
    var list=value[key];
    return '<p>'+poEsc(poLabel(key))+': '+(Array.isArray(list)?list.length:'Unknown')+(Array.isArray(list)&&list.length?' — '+list.map(poEsc).join(', '):'')+'</p>';
  }).join('');
  return poEsc(text)+modules;
}
function poJump(data,section) {
  var p=poPanel(data,section[0]),known=data && p.status!=='unavailable' && Array.isArray(p.items);
  var number=known?p.items.length:'—',label=section[2],note=known?poStatus(p.status):'Evidence unknown';
  if(known && section[0]==='dead_ends') {
    var verified=p.items.filter(function(item){return item.verification_status==='verified';});
    number=verified.filter(function(item){return item.status==='kernel_refuted';}).length+' / '+verified.filter(function(item){return item.status==='model_limitation';}).length;
    label='Refutations / model separations'; note='Verified records · '+poStatus(p.status);
    var unknown=p.items.length-verified.length; if(unknown) note+=' · '+unknown+' unverified';
  }
  return '<a class="po-jump" href="#progress-'+section[0]+'"><strong>'+number+'</strong><span>'+poEsc(label)+'</span><small>'+poEsc(note)+'</small></a>';
}
function renderProgressSummary(data) {
  if(arguments.length===0) data=PP_PROGRESS.data;
  var p=poPanel(data,'dividends');
  var known=data && p.status!=='unavailable' && Array.isArray(p.items);
  var available=known?p.items.filter(function(item){return (item.status==='available'||item.status==='verified') && Array.isArray(item.retired_axioms) && Array.isArray(item.newly_pure);}):[];
  var latest=available.reduce(function(best,item){return !best || (poCount(item.session)||0)>(poCount(best.session)||0)?item:best;},null);
  var text=latest ? 'Latest reviewed: '+poText(latest.label||latest.id||'comparison')+' · '+latest.retired_axioms.length+' assumption'+(latest.retired_axioms.length===1?'':'s')+' retired · '+latest.newly_pure.length+' declaration'+(latest.newly_pure.length===1?'':'s')+' made kernel-pure' : known ? p.items.length+' comparison record'+(p.items.length===1?'':'s')+' · no verified comparison summary' : PP_PROGRESS.phase==='loading'?'loading evidence':'evidence unavailable';
  if(PP_PROGRESS.error && data) text+=' · refresh failed';
  else if(p.status==='stale'||p.status==='partial') text+=' · '+poStatus(p.status).toLowerCase();
  var review=data && data.methodology ? data.methodology : null;
  if(review && review.annotation_status==='stale') { var lag=poCount(review.review_lag_commits); text+=' · source changed since this review'+(lag?' · '+lag+' commit'+(lag===1?'':'s')+' since review':''); }
  else if(review && review.annotation_status==='unavailable') text+=' · review status unknown';
  var compact=latest ? 'review s'+poText(latest.session)+' · '+latest.retired_axioms.length+' retired' : known ? 'review records' : PP_PROGRESS.phase==='loading'?'loading':'unavailable';
  if(PP_PROGRESS.error && data) compact+=' · refresh failed';
  else if(review && review.annotation_status==='stale') compact+=' · review stale';
  else if(review && review.annotation_status==='unavailable') compact+=' · status unknown';
  else if(p.status==='stale'||p.status==='partial') compact+=' · '+poStatus(p.status).toLowerCase();
  var activity=data && data.session_activity, latestRecord=activity && poArray(activity.items)[0];
  var detail=text;
  if(latestRecord) {
    text='Latest recorded: s'+poText(latestRecord.session_id)+' · '+poText(latestRecord.title);
    compact='recorded s'+poText(latestRecord.session_id);
    if(latestRecord.conflict) { text+=' · conflicting accounts'; compact+=' · conflict'; }
    if(latestRecord.evidence_valid===false) { text+=' · evidence missing'; compact+=' · evidence missing'; }
    if(PP_PROGRESS.error) { text+=' · refresh failed'; compact+=' · refresh failed'; }
    else if(review && review.annotation_status==='stale') { text+=' · proof review needs updating'; compact+=' · review pending'; }
  }
  var stamp=data && data.generated_at ? 'Snapshot updated '+poDate(data.generated_at) : 'Snapshot time unavailable';
  var events=typeof appData!=='undefined'&&appData?poArray(appData.events):[];
  var types={strategy:'Next move',discovery:'Finding',insight:'Insight',pivot:'Route changed',counterexample:'Counterexample',stuck:'Open obstacle',milestone:'Milestone record',proved:'Closure record',calibration:'Reassessment',connection:'Connection',session_start:'Session opened',session_end:'Session recorded',build:'Build record',error:'Build report'};
  var pulse=events.filter(function(e){return e&&types[e.type]&&!/<svg[\s>]/i.test(poText(e.message))&&Number.isFinite(Date.parse(e.timestamp||e.received_at))&&Date.parse(e.timestamp||e.received_at)<=Date.now()+30000;}).sort(function(a,b){return Date.parse(b.timestamp||b.received_at)-Date.parse(a.timestamp||a.received_at);})[0];
  if(pulse&&latestRecord&&Date.parse(latestRecord.recorded_at)>Date.parse(pulse.timestamp||pulse.received_at)) pulse=null;
  var pulseTime=pulse&&(pulse.timestamp||pulse.received_at);
  var pulseText=pulse?poText(pulse.message||pulse.target).replace(/<[^>]*>/g,' ').replace(/\s+/g,' ').replace(/^Session\s+\d+\s*(?:strategy)?\s*[:—-]\s*/i,'').trim():'';
  var label=pulse?'Recorded · '+types[pulse.type]:'Latest recorded';
  var headline=pulseText||text;
  var when=pulseTime||(latestRecord&&latestRecord.recorded_at);
  var time=when&&Number.isFinite(Date.parse(when))?new Date(when):null;
  var clock=time?time.toLocaleString(undefined,{month:'short',day:'numeric',hour:'2-digit',minute:'2-digit',timeZoneName:'short'}):'Time unavailable';
  var shortClock=time?time.toLocaleString(undefined,{month:'numeric',day:'numeric',hour:'2-digit',minute:'2-digit',hour12:false}):'No time';
  var sid=pulse&&(pulse.session_id||pulse._scSession);
  var outcome=latestRecord?'Outcome s'+poText(latestRecord.session_id)+' · '+poText(latestRecord.title):detail;
  if(review&&review.annotation_status==='stale') outcome+=' · review pending';
  if(PP_PROGRESS.error) outcome+=' · refresh failed';
  var warnings=[];
  if(PP_PROGRESS.error) warnings.push('Refresh failed');
  if(latestRecord&&latestRecord.conflict) warnings.push('Conflicting accounts');
  if(latestRecord&&latestRecord.evidence_valid===false) warnings.push('Evidence missing');
  if(review&&review.annotation_status==='stale') warnings.push('Review pending');
  else if(review&&review.annotation_status==='unavailable') warnings.push('Review status unknown');
  if(!data&&PP_PROGRESS.phase!=='loading') warnings.push('Evidence unavailable');
  var warning=warnings.length?'<span class="pp-latest-warning" title="'+poEsc(warnings.join(' · '))+'">'+poEsc(warnings[0])+(warnings.length>1?' +'+(warnings.length-1):'')+'</span>':'';
  var full=label+(sid?' · s'+sid:'')+' · '+clock+' · '+headline+' · '+text+' · '+stamp+' · '+detail;
  return '<div class="pp-progress-latest"><a class="pp-observatory-summary" href="/progress" data-progress-route="true" title="'+poEsc(full)+'" aria-label="Progress: '+poEsc(full)+'"><span class="pp-latest-meta"><strong>Progress latest</strong><span>'+poEsc(label+(sid?' · s'+sid:''))+'</span><time datetime="'+poEsc(time?time.toISOString():'')+'" title="'+poEsc(clock)+'"><span class="pp-time-full">'+poEsc(clock)+'</span><span class="pp-time-short">'+poEsc(shortClock)+'</span></time></span><span class="pp-latest-story"><span class="pp-latest-headline">'+poEsc(headline)+'</span>'+warning+'</span><span class="surface-sr-only">'+poEsc(outcome)+'</span></a></div>';
}
function poSessionActivity(data) {
  var items=poArray(data && data.session_activity && data.session_activity.items);
  if(!items.length) return '';
  var updates=poArray(data.session_activity.followups).map(function(r){return '<article class="po-session-update"><p><strong>Dated update · '+poEsc(poDate(r.recorded_at))+'</strong> · '+poEsc(r.author)+'</p><p>'+poEsc(r.summary)+'</p>'+((r.conflict||r.evidence_valid===false)?'<p class="po-muted">'+(r.conflict?'Conflicting accounts':'Evidence missing')+'</p>':'')+'</article>';}).join('');
  return '<section class="po-session-records" aria-labelledby="po-sessions-title"><h2 id="po-sessions-title">Latest session outcomes</h2><p class="po-muted">Authored accounts, refreshed with each publication. Reviewed proof comparisons follow below.</p>'+items.map(function(r){
    return '<article><h3><a href="/live?session='+encodeURIComponent(poText(r.session_id))+'">Session '+poEsc(r.session_id)+' · '+poEsc(r.title)+'</a></h3><p>'+poEsc(r.outcome)+'</p><p class="po-freshness">'+poEsc(r.author)+' · Recorded '+poEsc(poDate(r.recorded_at))+(r.conflict?' · Conflicting accounts':r.evidence_valid===false?' · Evidence missing':'')+'</p></article>';
  }).join('')+updates+'</section>';
}
function poTaoPipelineBody(lambda,cap) {
  var lam=Math.max(1,Math.min(24,Number(lambda)||12));
  var kCap=Math.max(1,Math.min(18,Number(cap)||8));
  var tSig=Math.max(1,Math.round(lam*0.35));
  var q10=Math.max(0,10*(lam-kCap));
  var screened=Math.min(kCap,tSig);
  var unscreened=Math.min(kCap,lam)*(tSig/lam);
  var gain=(screened/Math.max(0.1,unscreened)).toFixed(2)+'x';
  var stable=lam<=kCap;
  var bars='', maxB=Math.max(10,q10,lam);
  for(var step=1;step<=10;step++) {
    var qk=Math.max(0,step*(lam-kCap));
    var bh=Math.max(2,Math.round((qk/maxB)*68));
    var bx=28+(step-1)*46, by=84-bh;
    bars+='<rect x="'+bx+'" y="'+by+'" width="28" height="'+bh+'" rx="3" fill="'+(stable?'var(--green)':'var(--amber)')+'" opacity="0.82"/>';
    bars+='<text x="'+(bx+14)+'" y="99" text-anchor="middle" font-size="11" fill="var(--text2)">s'+step+'</text>';
    bars+='<text x="'+(bx+14)+'" y="'+(by-4)+'" text-anchor="middle" font-size="11" fill="var(--text)">'+qk+'</text>';
  }
  return '<div class="tao-metrics">'
    +'<div class="tao-metric"><strong id="po-tao-q10">'+q10+'</strong><span>10-session backlog q₁₀ ≥ max(0, 10(λ−K))</span></div>'
    +'<div class="tao-metric"><strong id="po-tao-regime">'+(stable?'Stable':'+'+(lam-kCap)+'/step')+'</strong><span>'+(stable?'Queue clears each session (λ ≤ K)':'Supercritical backlog growth (λ > K)')+'</span></div>'
    +'<div class="tao-metric"><strong id="po-tao-screened">'+screened+' / '+tSig+'</strong><span>Red/Blue screened signal min(K, t)</span></div>'
    +'<div class="tao-metric"><strong id="po-tao-gain">'+gain+' ('+unscreened.toFixed(1)+')</strong><span>Triage gain vs unscreened random intake</span></div>'
    +'</div>'
    +'<svg class="tao-chart" viewBox="0 0 500 106" role="img" aria-label="Ten-session queue backlog lower bound q_k">'+bars+'</svg>';
}
function poTaoPipelineWidget() {
  var st=PP_PROGRESS.tao||{lambda:12,cap:8};
  return '<section class="tao-pipeline-card" id="tao-pipeline-widget" aria-labelledby="tao-pipeline-title">'
    +'<div class="tao-pipeline-head"><div><p class="po-eyebrow" style="margin-bottom:4px">Proof-Economy Triage Model · Pipeline.lean &amp; RedBlueTeam.lean</p><h2 id="tao-pipeline-title" style="font-size:18px">Tao Pipeline &amp; Red/Blue Triage Simulator</h2><p class="po-muted" style="margin:4px 0 0">Interactive illustration of candidate proof generation rate λ against verification &amp; adversarial Red/Blue triage capacity K. <a href="/labs#proof-economy">Open full Proof-Economy Lab ↗</a></p></div>'+poBadge(st.lambda<=st.cap?'verified':'partial')+'</div>'
    +'<div class="tao-pipeline-sliders">'
    +'<div class="tao-slider-field"><label for="po-tao-lambda"><span>AI candidate rate λ (per session)</span><strong id="po-tao-lambda-val">'+st.lambda+'</strong></label><input type="range" id="po-tao-lambda" data-tao-slider="lambda" min="1" max="24" step="1" value="'+st.lambda+'"></div>'
    +'<div class="tao-slider-field"><label for="po-tao-cap"><span>Verification &amp; Red/Blue capacity K</span><strong id="po-tao-cap-val">'+st.cap+'</strong></label><input type="range" id="po-tao-cap" data-tao-slider="cap" min="1" max="18" step="1" value="'+st.cap+'"></div>'
    +'</div>'
    +'<div id="tao-pipeline-body">'+poTaoPipelineBody(st.lambda,st.cap)+'</div>'
    +'<p class="po-muted" style="margin:8px 0 0;font-size:12px">Kernel anchors: <code>PhysProof/Foundations/Metatheory/Pipeline.lean</code> (queue lower bound <code>q_k ≥ max(0, k(λ − μ))</code>) · <code>PhysProof/Foundations/Metatheory/RedBlueTeam.lean</code> (adversarial screening signal capture <code>min(K, t)</code>).</p>'
    +'</section>';
}
function renderProgress(data) {
  if(arguments.length===0) data=PP_PROGRESS.data;
  var descriptions={
    dividends:'A retired assumption can strengthen many existing declarations. Compare the same named inventory; additions and removals are disclosed separately.',
    landmarks:'Read what each landmark still assumes. Kernel-pure describes its axiom closure, not scientific correctness or the strength of its statement.',
    scope_gains:'A proof can cover more mathematics without increasing the proof count. These before-and-after claims are individually reviewed.',
    reuse:'Follow actual compiler-recorded uses of a declaration across domains. Imports alone do not count as reuse.',
    frontier:'Two distinct streams: cleared recorded prerequisites and explicitly recorded new questions. Neither establishes proof feasibility.',
    dead_ends:'A checked counterexample closes a route honestly. Refuted claims and model separations are counted separately; each keeps its witness and lesson.'
  };
  var renderers={dividends:poDividends,landmarks:poLandmarks,scope_gains:poScope,reuse:poReuse,frontier:poFrontier,dead_ends:poDeadEnds};
  var busy=PP_PROGRESS.phase==='loading';
  var banner=PP_PROGRESS.error?'<div class="po-alert" role="alert">Progress evidence could not be refreshed. '+(data?'The previous snapshot remains below; it is not current verification.':'No measurements are being reported.')+' <span>'+poEsc(PP_PROGRESS.error)+'</span></div>':!data?'<p class="po-empty" role="status">'+(busy?'Loading progress evidence…':'Unavailable: progress evidence has not been loaded.')+'</p>':'';
  var jumps='<nav class="po-jumps" aria-label="Progress sections">'+PP_PROGRESS_SECTIONS.map(function(s){return poJump(data,s);}).join('')+'</nav>';
  var sections=PP_PROGRESS_SECTIONS.map(function(s,i){var p=poPanel(data,s[0]);return '<section class="po-section" id="progress-'+s[0]+'" aria-labelledby="progress-title-'+s[0]+'"><div class="po-section-head"><span class="po-section-number" aria-hidden="true">0'+(i+1)+'</span><div class="po-section-heading"><h2 id="progress-title-'+s[0]+'">'+s[1]+'</h2><p>'+descriptions[s[0]]+'</p></div>'+poBadge(PP_PROGRESS.error && data?'stale':p.status)+'</div>'+renderers[s[0]](p,data)+poLimits(p.limits)+'</section>';}).join('');
  var method=data && data.methodology || {};
  var methodology='<details class="po-method" data-progress-detail="methodology"><summary>How to read these measurements</summary><dl>'+[['kernel_pure','Kernel-pure'],['comparison','Historical comparisons'],['reuse','Reuse'],['frontier','Frontier'],['coverage','Coverage']].map(function(pair){return '<dt>'+pair[1]+'</dt><dd>'+(pair[0]==='coverage'?poCoverage(method.coverage):poEsc(method[pair[0]]||'Methodology evidence not supplied.'))+'</dd>';}).join('')+'</dl></details>';
  var crossLinks='<nav class="po-cross-links" aria-label="Related observatory tools" style="display:flex;gap:10px;flex-wrap:wrap;margin:10px 0 18px;font-size:13px"><span class="po-muted">Companion surfaces:</span><a href="/honest-history">Count history ↗</a><span>·</span><a href="/axiom-simulator">Axiom simulator ↗</a><span>·</span><a href="/falsifiers">Empirical falsifiers ↗</a><span>·</span><a href="/sorrys">Open sorrys ↗</a><span>·</span><a href="/roadmap">Roadmap decisions ↗</a></nav>';
  return '<div class="pp-observatory" id="progress-observatory" aria-busy="'+busy+'"><header class="po-hero"><div><p class="po-eyebrow">The work, made visible</p><h1>What changed in the proof?</h1><p class="po-intro">Fewer assumptions. Broader statements. Results used elsewhere. Progress also includes finding a route that cannot work.</p><p class="po-freshness">Snapshot updated <time datetime="'+poEsc(data && data.generated_at)+'">'+poEsc(poDate(data && data.generated_at))+'</time> · Checks for updates every minute.</p>'+crossLinks+'</div><button type="button" data-progress-refresh="true" data-progress-focus="refresh"'+(busy?' disabled':'')+'>'+(busy?'Loading…':PP_PROGRESS.error?'Retry evidence':'Refresh evidence')+'</button></header>'+banner+poSessionActivity(data)+jumps+poEvidence(data)+poTaoPipelineWidget()+sections+methodology+'<p class="po-method">Snapshot generated '+poEsc(poDate(data && data.generated_at))+'. Counts describe this published inventory, not all mathematical progress.</p></div>';
}
function poInstallStyles() {
  if(document.getElementById('progress-observatory-style')) return;
  var style=document.createElement('style'); style.id='progress-observatory-style'; style.textContent=PP_PROGRESS_CSS; var contract=document.getElementById('pp-design-system'); if(contract) document.head.insertBefore(style,contract); else document.head.appendChild(style);
}
function poUpdateMounted() {
  var root=document.getElementById('progress-observatory');
  if(root) {
    var opened=Array.prototype.map.call(root.querySelectorAll('details[open][data-progress-detail]'),function(el){return el.getAttribute('data-progress-detail');});
    var focused=document.activeElement && root.contains(document.activeElement) ? document.activeElement.getAttribute('data-progress-focus') : null;
    root.outerHTML=renderProgress(); root=document.getElementById('progress-observatory');
    if(root) {
      root.querySelectorAll('details[data-progress-detail]').forEach(function(el){if(opened.indexOf(el.getAttribute('data-progress-detail'))>=0) el.open=true;});
      if(focused) root.querySelectorAll('[data-progress-focus]').forEach(function(el){if(el.getAttribute('data-progress-focus')===focused && !el.disabled) el.focus({preventScroll:true});});
    }
  }
  var summary=document.getElementById('progress-summary');
  if(summary) summary.innerHTML=renderProgressSummary();
}
function poBindEvents() {
  if(PP_PROGRESS.events) return;
  PP_PROGRESS.events=true;
  document.addEventListener('input',function(event){
    var slider=event.target && event.target.getAttribute ? event.target.getAttribute('data-tao-slider') : null;
    if(!slider) return;
    if(!PP_PROGRESS.tao) PP_PROGRESS.tao={lambda:12,cap:8};
    var val=Number(event.target.value);
    if(slider==='lambda') { PP_PROGRESS.tao.lambda=val; var lv=document.getElementById('po-tao-lambda-val'); if(lv) lv.textContent=String(val); }
    if(slider==='cap') { PP_PROGRESS.tao.cap=val; var cv=document.getElementById('po-tao-cap-val'); if(cv) cv.textContent=String(val); }
    var body=document.getElementById('tao-pipeline-body');
    if(body) body.innerHTML=poTaoPipelineBody(PP_PROGRESS.tao.lambda,PP_PROGRESS.tao.cap);
  });
  document.addEventListener('click',function(event){
    if(event.defaultPrevented || event.button>0 || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
    var target=event.target && event.target.closest ? event.target.closest('[data-progress-source],[data-progress-refresh],[data-progress-route]') : null;
    if(!target) return;
    if(target.hasAttribute('data-progress-refresh')) { event.preventDefault(); poLoad(true); return; }
    if(target.hasAttribute('data-progress-route') && typeof navigateTo==='function') { event.preventDefault(); navigateTo('progress'); return; }
    if(target.hasAttribute('data-progress-source')) {
      var file=poFile(target.getAttribute('data-progress-source')),line=Number(target.getAttribute('data-progress-line'))||1;
      if(!file) return;
      if(typeof openLeanFile==='function') { event.preventDefault(); openLeanFile(file,line); }
      else if(typeof window!=='undefined' && window.PPLeanRefs && typeof window.PPLeanRefs.open==='function') { event.preventDefault(); window.PPLeanRefs.open(file,line); }
    }
  });
}
function poLoad(force) {
  if(PP_PROGRESS.promise) return PP_PROGRESS.promise;
  if(!force && PP_PROGRESS.phase==='ready' && Date.now()-PP_PROGRESS.fetchedAt<60000) return Promise.resolve(PP_PROGRESS.data);
  PP_PROGRESS.phase='loading'; PP_PROGRESS.error=null; poUpdateMounted();
  PP_PROGRESS.promise=(async function(){
    var controller=typeof AbortController!=='undefined'?new AbortController():null;
    var timer=setTimeout(function(){if(controller) controller.abort();},15000);
    try {
      var response=await fetch('/api/progress',{cache:'no-store',signal:controller?controller.signal:undefined});
      if(!response.ok) throw new Error('HTTP '+response.status);
      var data=await response.json();
      if(!data || data.schema_version!==1) throw new Error('Unsupported progress evidence format.');
      PP_PROGRESS.data=data; PP_PROGRESS.phase='ready'; PP_PROGRESS.fetchedAt=Date.now();
      return data;
    } catch(error) {
      PP_PROGRESS.error=error && error.name==='AbortError'?'The request timed out.':poText(error && error.message)||'Request failed.';
      PP_PROGRESS.phase='failed'; return PP_PROGRESS.data;
    } finally { clearTimeout(timer); PP_PROGRESS.promise=null; poUpdateMounted(); }
  })();
  return PP_PROGRESS.promise;
}
function initProgressView() { poInstallStyles(); poBindEvents(); return poLoad(false); }
`;
