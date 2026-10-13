"""Renew source bindings after the reviewed STOKE app integration."""
import copy,datetime,hashlib,importlib.util,json,pathlib,subprocess
root=pathlib.Path(__file__).resolve().parents[2]
base=pathlib.Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('coverage',root/'scripts/check-glossary-coverage.py')
m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
revision=subprocess.check_output(['git','rev-parse','HEAD'],cwd=root,text=True).strip()
assert revision=='949e2f55b49f4f5a8580d9828b2c9156bd8a4300'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def save(p,d):p.write_text(json.dumps(d,ensure_ascii=False,indent=2)+'\n')
entries=json.loads((root/m.ENTRY_PATH).read_text())
before={e['id']:m.entry_fingerprint(e) for e in entries}
findings={
 'pillar':'The new STOKE project-context paragraph states a bounded certified-search model and expressly disclaims global optimality, x86 reproduction and general stochastic termination. Existing strategic pillars and glossary meaning are unchanged; the client change adds only its companion card.',
 'graph-lenses':'The client diff adds one PP_PAPERS card only. Layer, track, pillar, cluster, historical phase and frontier grouping logic is byte-for-byte unchanged.',
 'frontier-lens':'The client diff adds one companion paper card. Frontier membership and one-hop context logic are unchanged, retaining the distinction between displayed neighborhood and established prerequisite proofs.',
 'graph-color-modes':'The client diff adds one companion paper card. Heat blocks_count and recency last_proved_session/session_last logic are unchanged; neither overlay gains a proof-certification meaning.',
 'empirical-pill':'The client diff adds one companion paper card. Empirical header fields, reviewed-bound counts, and the previously repaired compact-record provenance matching are unchanged. Registry agreement is still distinct from independent experimental replication.',
 'precision-ladder':'The client diff adds one companion paper card. Measurement-atlas grouping, logarithmic precision scale, uncertainty treatment and reviewed provenance matching remain unchanged.'}

for e in entries:
 if e['id'] not in findings:continue
 old=e['review'];prior=copy.deepcopy(old['receipt']);previous=json.loads((root/prior['path']).read_text())
 sources=copy.deepcopy(previous['evidence']['sources'])
 for s in sources:
  p=s['path_or_url']
  if p.startswith('https://'):continue
  raw=subprocess.check_output(['git','show',revision+':'+p],cwd=root)
  assert raw==(root/p).read_bytes(),p
  s['sha256_if_local']=sha(root/p);s['revision_or_access_date']='Git revision '+revision
  if p in ['dashboard/src/html/client-app.js','docs/PROJECT-CONTEXT.md']:
   s['lines_or_sections']='STOKE integration diff and unchanged glossary-relevant source sections'
   s['supports']=findings[e['id']]
 review={k:copy.deepcopy(old[k]) for k in ['source','sources'] if k in old}
 review.update(date='2026-10-13',source_revision=revision,scope='Local semantic review of the STOKE integration by Codex integrator and independent reviewer a1_reflection_map. Reader-facing definitions retained; external source dates inherited, not re-fetched.')
 recorded=copy.deepcopy(e);recorded['review']=copy.deepcopy(review)
 receipt={'id':e['id'],'author':'Codex app publication integrator with independent source review','recorded_at':datetime.datetime.now(datetime.timezone.utc).isoformat(),'supersedes_receipt':prior,'entry':recorded,'evidence':{'sources':sources,'findings':[findings[e['id']],'All 631 reader-facing entry fingerprints and pictograph source bytes are retained.'],'disposition':'source-reviewed-retained','limits':'Local semantic and production-shape review only; no new physical claim or external-source authentication.'}}
 dest=base/'glossary'/(e['id']+'.json');dest.parent.mkdir(exist_ok=True);assert not dest.exists();save(dest,receipt)
 e['review']={**review,'schema_version':2,'content_sha256':before[e['id']],'receipt':{'path':str(dest.relative_to(root)),'sha256':sha(dest)},'source_snapshots':[{'path':s['path_or_url'],'sha256':s['sha256_if_local']} for s in sources if not s['path_or_url'].startswith('https://')]}
 assert m.entry_fingerprint(e)==before[e['id']]
assert {e['id']:m.entry_fingerprint(e) for e in entries}==before
save(root/m.ENTRY_PATH,entries)
save(base/'glossary-review.json',{'revision':revision,'reviewed_entries':list(findings),'findings':findings,'retained_reader_fingerprints':len(before),'validation_report_sha256':sha(root/'dashboard/src/html/validation-report.js'),'prior_receipts_preserved':True})
print('Renewed 6 source reviews; retained all',len(before),'reader-facing fingerprints')
