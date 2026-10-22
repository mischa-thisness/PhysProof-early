import assert from 'node:assert/strict';
import fs from 'node:fs';
import vm from 'node:vm';
import { VALIDATION_REPORT_JS } from '../dashboard/src/html/validation-report.js';
import { BUNDLED_DATA } from '../dashboard/src/lib/bundled-data.js';
import { CLIENT_APP_JS } from '../dashboard/src/html/client-app.js';
function source(name) {
  const start = CLIENT_APP_JS.indexOf('\nfunction ' + name + '(');
  assert.ok(start >= 0, name);
  const next = CLIENT_APP_JS.slice(start+1).search(/\n(?:async )?function /);
  return CLIENT_APP_JS.slice(start+1, next < 0 ? undefined : start+1+next);
}
const ctx = vm.createContext({console, esc:x=>(x || '').replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('"','&quot;')});
vm.runInContext(VALIDATION_REPORT_JS,ctx);
for (const name of ['checkBound','experimentFlagInfo','experimentVerdicts']) vm.runInContext(source(name),ctx);
const all = fs.readFileSync('data/experiment-benchmark.json','utf8');
ctx.bundle = JSON.parse(all); ctx.evRows = ctx.bundle.experiments;
const row = ctx.evRows.find(r=>r.name==='alpha_inverse_mutant_rejected');
assert.match(ctx.evInspector(row,0), /137\.035999717/);
assert.doesNotMatch(ctx.evInspector(row,0), /doi.org\/N\/A/);
assert.equal(ctx.evDoi('N/A'),'');
assert.equal(ctx.evDoi('javascript:alert(1)'),'');
assert.match(ctx.evDoi('10.1038/nature15759'), /^https:\/\/doi.org\//);
for (const r of [{value:0,uncertainty:1},{value:1,uncertainty:0},{value:1},{value:Infinity,uncertainty:1},{value:1,uncertainty:-1},{value:1e-320,uncertainty:1e308},{value:1e308,uncertainty:1e-320}]) assert.equal(ctx.evRelative(r),null);
assert.equal(ctx.evRelative({value:-2,uncertainty:.2}),.1);
for (const band of ['[1garbage,2]', '[1/2,3]', '[0,infinity)', '[-Infinity,2]', '[3,2]', '[NaN,2]']) assert.equal(ctx.evInterval(band),null,band);
assert.equal(ctx.evInterval('[0,2*sqrt(2)]').hi,2*Math.sqrt(2));
assert.equal(ctx.evInterval('(2,2.8284271]').leftOpen,true);
assert.equal(ctx.evInterval('[-1e-3,+2E-3]').lo,-.001);
const initial={query:'',domain:'',verdict:''};
assert.equal(ctx.evFiltered(ctx.evRows,initial).length,ctx.evRows.length);
assert.deepEqual(ctx.evFiltered(ctx.evRows,{...initial,verdict:'flagged'}).map(i=>i.row.name).sort(), ['alpha_inverse_mutant_rejected','bbn_lithium7_observed','co_vibrational_spacing_ratio','hogan_holographic_noise_prediction','hydrogen_2s_6p_2026','z_mass_mutant_rejected'].sort());
assert.equal(ctx.evFiltered(ctx.evRows,{...initial,query:'NATURE15759'}).length,2);
assert.equal(ctx.evFiltered(ctx.evRows,{...initial,query:'nothing matches 927'}).length,0);
assert.equal(ctx.evVerdict({}),'unscored');
assert.match(ctx.evInspector({name:'<img src=x>',pass:null},0),/&lt;img/);
assert.match(ctx.evInspector({name:'unknown'},0),/unscored/);
for (const type of ['range','tension','new_type']) assert.equal(ctx.checkBound({bound:{type,value:1}}, {value:2,uncertainty:.1}).status,'formalized');
for (const measurement of [{value:2},{value:NaN,uncertainty:1},{value:2,uncertainty:-1},{value:2,uncertainty:Infinity}]) assert.equal(ctx.checkBound({bound:{type:'lower',value:1}},measurement).status,'formalized');
assert.equal(ctx.checkBound({bound:{type:'lower',value:1}}, {value:1.2,uncertainty:.2}).status,'fail');
assert.equal(ctx.checkBound({bound:{type:'lower',value:1}}, {value:1.3,uncertainty:.2}).status,'pass');
assert.equal(ctx.checkBound({bound:{type:'equals',value:3}}, {value:2.98,uncertainty:.0082}).status,'pass');
assert.equal(ctx.checkBound({bound:{type:'equals',value:0}}, {value:.02,uncertainty:0}).status,'pass'); // Existing fallback is explicit in UI.
assert.equal(ctx.checkBound({bound:{type:'lower',value:2},tsirelson:{value:2*Math.sqrt(2)}}, {value:2.7,uncertainty:.2}).status,'fail');
console.log('PASS precision, safe links/escaping, finite interval parsing, unknown verdicts, search/filter completeness, unsupported checks, missing-data guards, strict boundaries, equality tolerance, Bell upper edge');
const shell=ctx.evShell(ctx.bundle);
assert.match(shell,/benchmark records/);
assert.match(shell,/A green result has a boundary/);
assert.doesNotMatch(shell,/351 experiments|falsifier fired|tension proved/);
for (const r of ctx.evRows) {
  const figure=ctx.evIntervalFigure(r);
  assert.doesNotMatch(figure, /(?:cx|x1|x2)="(?:NaN|Infinity|undefined)"/);
}
console.log('PASS all '+ctx.evRows.length+' real records render without invalid geometry; shell labels scope and preserves the record count');

const boundsStart = CLIENT_APP_JS.indexOf('var FORMAL_BOUNDS = [');
const boundsEnd = CLIENT_APP_JS.indexOf('// Live validation state', boundsStart);
vm.runInContext(CLIENT_APP_JS.slice(boundsStart,boundsEnd),ctx);
ctx.PHYS_DATASETS = BUNDLED_DATA;
const statuses=[];
for (const fb of ctx.FORMAL_BOUNDS) for (const entry of (BUNDLED_DATA[fb.dataset]?.entries || [])) {
  if (fb.bound && fb.matchSymbols.includes(entry.symbol)) statuses.push(ctx.checkBound(fb,entry).status);
}
assert.deepEqual(['pass','fail','formalized'].map(s=>statuses.filter(t=>t===s).length),[12,4,6]);
const checks=ctx.evChecksHtml();
assert.equal((checks.match(/data-ev-bound=/g)||[]).length,22);
assert.match(checks,/12<\/b> pass/);
assert.match(checks,/6<\/b> unevaluated/);
assert.doesNotMatch(checks,/tension proved|strictest gate/);
console.log('PASS actual bundled dataset: 12 pass, 4 fail, 6 unevaluated; all 22 retain source links');

const sourceEvents=[];
ctx.closeModal=id=>sourceEvents.push('close:'+id);
ctx.openLeanFile=path=>sourceEvents.push('source:'+path);
ctx.leanModulePath=module=>module.replaceAll('.','/')+'.lean';
const body={contains:()=>true};ctx.evBind(body);
const sourceIndex=ctx.evRows.findIndex(r=>r.name==='alpha_inverse_mutant_rejected');
function targetWith(key,value) {return {hasAttribute:k=>k===key,getAttribute:k=>k===key?String(value):null};}
body.onclick({target:{closest:()=>targetWith('data-ev-source',sourceIndex)}});
assert.deepEqual(sourceEvents,['close:validation-modal','source:PhysProof/Validation/MutationTest.lean']);
sourceEvents.length=0;
body.onclick({target:{closest:()=>targetWith('data-ev-bound','chsh-violation')}});
assert.deepEqual(sourceEvents,['close:validation-modal','source:PhysProof/Physics/Quantum/BellTheorem.lean']);
console.log('PASS benchmark and bundled-check source handoffs dismiss the report before opening the source dialog');

vm.runInContext(source('openLeanFile'),ctx);
ctx.leanHistory=[{file:'PhysProof/Validation/MutationTest.lean',line:0}];ctx.leanHistoryIdx=0;
ctx.history={}; const reopened=[]; const cachedViewer={style:{display:'none'}};
ctx.document={getElementById:id=>id==='lean-file-modal'?cachedViewer:null};
ctx.openModal=id=>reopened.push('open:'+id);
ctx.scrollToLeanLine=line=>reopened.push('line:'+line);
ctx.updateLeanNav=()=>{};
ctx.loadLeanFileInto=()=>{throw new Error('Cached reopening should preserve the loaded source');};
ctx.openLeanFile('PhysProof/Validation/MutationTest.lean',12);
assert.deepEqual(reopened,['open:lean-file-modal','line:12']);
assert.equal(ctx.leanHistory.length,1);
console.log('PASS reopening the same cached Lean file reveals the dialog before jumping and preserves history');

reopened.length=0;cachedViewer.style.display='flex';
ctx.openLeanFile('PhysProof/Validation/MutationTest.lean',15);
assert.deepEqual(reopened,['line:15']);
assert.equal(ctx.leanHistory.length,1);
console.log('PASS same-file jumps in an already open viewer preserve the existing focus trap');

// The empirical inspector uses the same authored review authority as /validation.
const catalogue = JSON.parse(fs.readFileSync('dashboard/src/data/unified-validation.json','utf8'));
assert.equal(ctx.evValidCatalogue(catalogue), true);
ctx.evEvidence = {status:'ready', rows:catalogue.rows};
for (const name of ['margolus_levitin_saturation_coefficient','bcs_gap_ratio','buzek_hillery_universal_1to2_ceiling','lamas_linares_photon_cloning_fidelity','teleportation_fidelity','sdc_quantum_theoretical_maximum']) {
  const record=ctx.evRows.find(r=>r.name===name);
  const reviewed=catalogue.rows.find(r=>r.name===name);
  assert.ok(record && reviewed);
  assert.match(ctx.evInspector(record,0), /Reviewed derivation trail/);
  assert.ok(ctx.evInspector(record,0).includes('/validation?experiment='+encodeURIComponent(reviewed.id)));
  assert.ok(ctx.evInspector(record,0).includes(ctx.evEscape(reviewed.review.limits)));
  for(const field of ['value','uncertainty','unit','theory_bound','reference','lean_def','doi']) {
    const changed={...record,[field]:field==='value'||field==='uncertainty'?123:'mismatched'};
    assert.doesNotMatch(ctx.evInspector(changed,0), /Reviewed derivation trail/);
    if(!['lean_def','reference'].includes(field)) { delete changed[field]; assert.doesNotMatch(ctx.evInspector(changed,0), /Reviewed derivation trail/); }
  }
}
// Captured from the actual API: the publisher omits reference and lean_def.
// Numeric comparison and any recorded DOI must still identify the same row.
const production=JSON.parse(fs.readFileSync('tests/fixtures/validation-production-records.json','utf8'));
assert.equal(production.experiments.length,4);
for(const record of production.experiments) {
  assert.equal(Object.hasOwn(record,'reference'),false);
  assert.equal(Object.hasOwn(record,'lean_def'),false);
  const reviewed=catalogue.rows.find(r=>r.source_path===record.source_path&&r.name===record.name);
  assert.ok(reviewed?.review);
  const html=ctx.evInspector(record,0);
  assert.match(html,/Reviewed derivation trail/);
  assert.ok(html.includes('/validation?experiment='+encodeURIComponent(reviewed.id)));
  assert.ok(html.includes(ctx.evEscape(reviewed.review.limits)));
  for(const field of ['source_path','name','value','uncertainty','unit','theory_bound','doi']) {
    const changed={...record,[field]:['value','uncertainty'].includes(field)?123:'mismatched'};
    assert.doesNotMatch(ctx.evInspector(changed,0),/Reviewed derivation trail/);
    delete changed[field];assert.doesNotMatch(ctx.evInspector(changed,0),/Reviewed derivation trail/);
  }
  for(const field of ['reference','lean_def']) {
    for(const value of ['mismatched','',null,undefined]) assert.doesNotMatch(ctx.evInspector({...record,[field]:value},0),/Reviewed derivation trail/);
    assert.match(ctx.evInspector({...record,[field]:reviewed[field]},0),/Reviewed derivation trail/);
  }
}
const emptyDoi=catalogue.rows.find(r=>r.doi==='');assert.ok(emptyDoi);
const compactEmptyDoi={...emptyDoi};delete compactEmptyDoi.doi;delete compactEmptyDoi.reference;delete compactEmptyDoi.lean_def;
assert.equal(ctx.evReviewedRow(compactEmptyDoi)?.id,emptyDoi.id);
console.log('PASS actual production rows omit optional citation/declaration; exact identity, numeric fields and recorded DOI remain required');

const milestone=ctx.evUnificationMilestone();
assert.match(milestone,/Toward one computational model/);
assert.match(milestone,/∃ θ ∈ Θ_cal · ∀ e ∈ C · agrees/);
assert.match(milestone,/deterministic or statistical agreement rules/);
assert.match(milestone,/correlations and the role of fitted parameters/);
assert.match(milestone,/independently calibrated admissible parameter set/);
assert.match(milestone,/separate per-record retuning does not meet this goal/);
assert.match(milestone,/noncomputable Lean definition/);
assert.match(milestone,/executable predictor with certified error bounds/);
assert.doesNotMatch(milestone,/pending verification/);
assert.match(milestone,/Checked finite-model progress/);
assert.match(milestone,/explicit teleportation, dense-coding and HOM interference certificates plus the operational HOM measurement bridge/);
assert.match(milestone,/Calibrating shared parameters and connecting the other physical domains remain open/);
assert.match(milestone,/same probabilities as the density-state, unitary-channel and coincidence-measurement model/);
assert.ok(milestone.includes('/validation-as-proof#unification'));
assert.equal((milestone.match(/data-ev-connection=/g)||[]).length,6);
for(const boundary of ['uniform average over six Pauli eigenstates','product state','at most D times','single-use and zero-error','cited premise','opaque Bousso axiom','common scale','observed windows remain unreviewed']) assert.ok(milestone.includes(boundary),boundary);
const sourceLinks=[...milestone.matchAll(/href="\/?\?file=([^"]+)"/g)].map(m=>decodeURIComponent(m[1]));
assert.equal(sourceLinks.length,14);
assert.ok(sourceLinks.includes('PhysProof/Physics/Quantum/HOMMeasurementBridge.lean'));
assert.ok(sourceLinks.includes('PhysProof/Validation/Unified.lean'));
for(const file of sourceLinks) assert.ok(fs.existsSync(file),file);
let progress=ctx.evUnificationProgress();
const reviewedCount=catalogue.rows.filter(r=>r.review_status==='reviewed_bound').length;
const auditedCount=catalogue.rows.filter(r=>r.evidence_audit?.current===true).length;
for(const [kind,count] of [['records',catalogue.rows.length],['reviewed',reviewedCount],['audited',auditedCount]]) assert.ok(progress.includes('data-ev-unification-count="'+kind+'">'+count+'<'));
assert.match(progress,/overlapping row counts/);
assert.doesNotMatch(progress,/% complete|97 experiments/);
// A stale audit is excluded; metrics always derive from the supplied row set.
const sample={...catalogue.rows[0],review_status:'unreviewed',evidence_audit:{current:false}};
ctx.evEvidence={status:'ready',rows:[sample]};
progress=ctx.evUnificationProgress();
assert.match(progress,/data-ev-unification-count="records">1</);
assert.match(progress,/data-ev-unification-count="reviewed">0</);
assert.match(progress,/data-ev-unification-count="audited">0</);
for(const state of [{status:'idle',rows:[]},{status:'loading',rows:[]},{status:'unavailable',rows:catalogue.rows},{status:'ready',rows:[null]}]) {
  ctx.evEvidence=state;
  assert.doesNotMatch(ctx.evUnificationProgress(),/data-ev-unification-count=/);
  assert.match(ctx.evUnificationMilestone(),/source-linked model map remain inspectable|Loading current evidence counts/);
}
ctx.evEvidence={status:'ready',rows:catalogue.rows};
assert.match(ctx.evShell(ctx.bundle),/id="ev-unification-title"/);
console.log('PASS shared-model goal, six scoped connections, source links, dynamic evidence counts and unavailable/stale-data boundaries');
const advances=ctx.evReviewedAdvances();
assert.match(advances, new RegExp(reviewedCount + ' reviewed bound rows'));
assert.equal((advances.match(/Reviewed derivation trail/g)||[]).length,6);
assert.match(advances, /six-Pauli-input average/);
assert.match(advances, /postselection justification/);
assert.match(advances, /single-use, perfect-decoding theorem/);
assert.match(advances, /general mutual-information or asymptotic capacity/);
assert.match(advances, /Separate HOM model law/);
assert.match(advances, /recorded visibility windows remain unreviewed as derived bounds/);
assert.ok(advances.includes('/?file=PhysProof%2FPhysics%2FQuantum%2FHongOuMandel.lean'));
for (const source_leads of [undefined, [], [null], [{name:'PhysProof.unrelated_declaration'}]]) {
  ctx.evEvidence={status:'ready',rows:catalogue.rows.map(r=>r.name==='hom_dip_hom_1987'?{...r,source_leads}:r)};
  assert.equal(ctx.evValidCatalogue({...catalogue,rows:ctx.evEvidence.rows}),true);
  assert.doesNotMatch(ctx.evReviewedAdvances(), /data-ev-model-law=|Separate HOM model law/);
}
const expectedHomLead={name:'PhysProof.hom_polarization_visibility_matches_derived'};
ctx.evEvidence={status:'ready',rows:catalogue.rows.map(r=>r.name==='hom_dip_hom_1987'?{...r,source_leads:[null,expectedHomLead]}:r)};
assert.equal(ctx.evValidCatalogue({...catalogue,rows:ctx.evEvidence.rows}),true);
assert.match(ctx.evReviewedAdvances(), /Separate HOM model law/);
console.log('PASS null HOM source lead hides safely; null before matching lead preserves model note');
ctx.evEvidence={status:'ready',rows:catalogue.rows.map(r=>['hom_dip_hom_1987','hom_dip_on_chip_modern','hom_classical_ceiling'].includes(r.name)?{...r,review_status:'unreviewed',review:null}:r)};
for (const name of ['hom_dip_hom_1987','hom_dip_on_chip_modern','hom_classical_ceiling']) {
  assert.match(ctx.evInspector(ctx.evRows.find(r=>r.name===name),0), /Derivation trail unreviewed/);
  assert.doesNotMatch(ctx.evInspector(ctx.evRows.find(r=>r.name===name),0), /Reviewed derivation trail/);
}
ctx.evEvidence={status:'ready',rows:catalogue.rows};
assert.doesNotMatch(ctx.evInspector({...ctx.evRows.find(r=>r.name==='bcs_gap_ratio'),source_path:'Other.lean'},0), /Reviewed derivation trail/);
const reviewed=catalogue.rows.find(r=>r.name==='bcs_gap_ratio');
const stale={...reviewed,review_status:'stale_review'};
ctx.evEvidence={status:'ready',rows:[stale]};
assert.match(ctx.evInspector(stale,0), /Review needs refresh/);
assert.match(ctx.evReviewSummary(), /0 reviewed bound rows/);
const hostile={...reviewed,id:'x"<img>',review:{...reviewed.review,claim:'<img src=x onerror=alert(1)>'}};
ctx.evEvidence={status:'ready',rows:[hostile]};
assert.match(ctx.evInspector(hostile,0), /&lt;img/);
assert.doesNotMatch(ctx.evInspector(hostile,0), /<img/);
assert.ok(ctx.evInspector(hostile,0).includes(encodeURIComponent(hostile.id)));
for(const rows of [[null],[{}],[{...reviewed,review:null}],[reviewed,reviewed],[{...reviewed,review_status:'invented'}],[{...reviewed,review:{...reviewed.review,limits:''}}]]) assert.equal(ctx.evValidCatalogue({schema_version:1,rows}),false);
console.log('PASS exact reviewed trails, stale status, snapshot mismatch, malformed rows, duplicate identities and escaped prose');

ctx.document={getElementById:()=>null};
ctx.AbortController=AbortController;ctx.setTimeout=setTimeout;ctx.clearTimeout=clearTimeout;
for(const fetcher of [async()=>{throw Error('offline');}, async()=>({ok:false}), async()=>({ok:true,json:async()=>{throw Error('bad JSON');}}), async()=>({ok:true,json:async()=>({schema_version:1,rows:[null]})})]) {
  ctx.fetch=fetcher;await ctx.evLoadReviews();
  assert.equal(ctx.evEvidence.status,'unavailable');
  assert.match(ctx.evReviewSummary(),/unavailable/);
  assert.doesNotMatch(ctx.evReviewSummary(),/reviewed bound rows/);
}
let resolveFetch,calls=0;
ctx.fetch=()=>{calls++;return new Promise(resolve=>{resolveFetch=resolve;});};
const first=ctx.evLoadReviews(),second=ctx.evLoadReviews();
assert.equal(first,second);await Promise.resolve();
resolveFetch({ok:true,json:async()=>catalogue});await first;
assert.equal(calls,1);assert.equal(ctx.evEvidence.status,'ready');
ctx.fetch=async(_url,{signal})=>new Promise((_,reject)=>signal.addEventListener('abort',()=>reject(Error('timeout'))));
ctx.setTimeout=fn=>setTimeout(fn,1);
await ctx.evLoadReviews();assert.equal(ctx.evEvidence.status,'unavailable');
console.log('PASS fetch failure, malformed JSON, request deduplication, recovery and abort timeout');

let writes=0,focused='source';
const focusedSource={};
const reviewRegion={_html:'loading',get innerHTML(){return this._html;},set innerHTML(v){this._html=v;writes++;},contains:()=>false,querySelectorAll:()=>[]};
ctx.document={activeElement:focusedSource,getElementById:id=>id==='ev-record-review'?reviewRegion:null};
ctx.evEvidence={status:'ready',rows:catalogue.rows};
ctx.evState.selected=ctx.evRows.findIndex(r=>r.name==='bcs_gap_ratio');
ctx.evRefreshReviews();ctx.evRefreshReviews();
assert.equal(writes,1,'unchanged review does not replace DOM again');
assert.equal(ctx.document.activeElement,focusedSource,'asynchronous review refresh leaves the source control intact');
const disclosure={open:false};
const link={closest:()=>disclosure,getAttribute:()=>'/validation?experiment=bcs',focus:()=>{focused='replacement';}};
const region={innerHTML:'old',contains:()=>true,querySelectorAll:selector=>selector==='a[href]'?[link]:[disclosure],setAttribute(){},focus(){focused='region';}};
ctx.document.activeElement={getAttribute:()=>'/validation?experiment=bcs'};
ctx.evUpdateReviewRegion(region,'new');assert.equal(focused,'replacement');assert.equal(disclosure.open,true);
region.querySelectorAll=()=>[];ctx.evUpdateReviewRegion(region,'unavailable');assert.equal(focused,'region');
console.log('PASS asynchronous focus preservation and stable review DOM');
