"""Renew source bindings after the reviewed STOKE app integration."""
import copy,datetime,hashlib,importlib.util,json,pathlib,subprocess
root=pathlib.Path(__file__).resolve().parents[2]
base=pathlib.Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('coverage',root/'scripts/check-glossary-coverage.py')
m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
revision=subprocess.check_output(['git','rev-parse','HEAD'],cwd=root,text=True).strip()
assert revision=='5d93177998194fdcc039aaf522a2ee29ed73503b'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def save(p,d):p.write_text(json.dumps(d,ensure_ascii=False,indent=2)+'\n')
entries=json.loads((root/m.ENTRY_PATH).read_text())
before={e['id']:m.entry_fingerprint(e) for e in entries}
findings={
 'pillar':'The final client prefers source-extracted narrative and labels historical generated fallbacks. Its paper fallback links current source and explicitly archived prose; Roadmap is scrollable. Configured strategic research pillars and their qualified glossary meaning are unchanged.',
 'graph-lenses':'Source-first prose, archived-paper fallbacks and Roadmap scrolling do not modify lens grouping, underlying graph dependencies, band placement or metadata meaning. The existing definition remains accurate.',
 'frontier-lens':'The final client leaves frontier membership and its immediate one-hop context unchanged. New prose provenance notices and Roadmap scrolling do not certify prerequisites or close proof obligations.',
 'graph-color-modes':'Heat blocks_count and recency last_proved_session/session_last behavior are unchanged in the final client. The source-first prose and archived-paper notices do not alter these display overlays or imply proof certification.',
 'empirical-pill':'The final client leaves empirical header values and reviewed-bound semantics unchanged. Source-first module narratives and historical-paper notices do not add experimental measurements, source authentication or statistical validation.',
 'precision-ladder':'The final client leaves the uncertainty atlas and precision semantics unchanged. The retained definition still distinguishes uncertainty and logarithmic precision from proof completeness or independent experiment verification.'}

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
   s['lines_or_sections']='final app freshness and interaction repairs diff and unchanged glossary-relevant source sections'
   s['supports']=findings[e['id']]
 review={k:copy.deepcopy(old[k]) for k in ['source','sources'] if k in old}
 review.update(date='2026-10-13',source_revision=revision,scope='Local semantic review of the final app freshness and interaction repairs by Codex integrator and independent reviewer a1_reflection_map. Reader-facing definitions retained; external source dates inherited, not re-fetched.')
 recorded=copy.deepcopy(e);recorded['review']=copy.deepcopy(review)
 receipt={'id':e['id'],'author':'Codex app publication integrator with independent source review','recorded_at':datetime.datetime.now(datetime.timezone.utc).isoformat(),'supersedes_receipt':prior,'entry':recorded,'evidence':{'sources':sources,'findings':[findings[e['id']],'All 631 reader-facing entry fingerprints and pictograph source bytes are retained.'],'disposition':'source-reviewed-retained','limits':'Local semantic and production-shape review only; no new physical claim or external-source authentication.'}}
 dest=base/'glossary-final'/(e['id']+'.json');dest.parent.mkdir(exist_ok=True);assert not dest.exists();save(dest,receipt)
 e['review']={**review,'schema_version':2,'content_sha256':before[e['id']],'receipt':{'path':str(dest.relative_to(root)),'sha256':sha(dest)},'source_snapshots':[{'path':s['path_or_url'],'sha256':s['sha256_if_local']} for s in sources if not s['path_or_url'].startswith('https://')]}
 assert m.entry_fingerprint(e)==before[e['id']]
assert {e['id']:m.entry_fingerprint(e) for e in entries}==before
save(root/m.ENTRY_PATH,entries)
save(base/'glossary-review-final.json',{'revision':revision,'reviewed_entries':list(findings),'findings':findings,'retained_reader_fingerprints':len(before),'validation_report_sha256':sha(root/'dashboard/src/html/validation-report.js'),'prior_receipts_preserved':True})
print('Renewed 6 source reviews; retained all',len(before),'reader-facing fingerprints')
