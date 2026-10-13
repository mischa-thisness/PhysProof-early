"""Renew two source bindings after the production-shaped inspector repair."""
import copy,datetime,hashlib,importlib.util,json,pathlib,subprocess
root=pathlib.Path(__file__).resolve().parents[2]
base=pathlib.Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('coverage',root/'scripts/check-glossary-coverage.py')
m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
revision=subprocess.check_output(['git','rev-parse','HEAD'],cwd=root,text=True).strip()
assert revision=='15e749010bc3c4f576abc1d6db7570e9d2355a8e'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def save(p,d):p.write_text(json.dumps(d,ensure_ascii=False,indent=2)+'\n')
entries=json.loads((root/m.ENTRY_PATH).read_text())
before={e['id']:m.entry_fingerprint(e) for e in entries}
findings={
 'empirical-pill':'The inspector now recognizes the actual compact public records, whose projection omits reference and lean_def. Source path, name, value, uncertainty, unit and bound remain exact; supplied optional provenance and recorded DOI must agree. Review status still comes from the validated source-hash-bound catalogue. The distinction between recorded pass, reviewed derivation and source authentication is unchanged.',
 'precision-ladder':'The repair only changes evReviewedRow provenance matching. evPrecision and uncertainty-atlas inclusion, domain grouping, logarithmic scale and uncertainty semantics are unchanged. The existing definition and uncertainty caveats remain faithful.'}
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
  if p=='dashboard/src/html/validation-report.js':
   s['lines_or_sections']='evReviewedRow and evReviewDetails; evPrecision and evAtlas'
   s['supports']=findings[e['id']]
 review={k:copy.deepcopy(old[k]) for k in ['source','sources'] if k in old}
 review.update(date='2026-10-13',source_revision=revision,scope='Local semantic review of the production-shaped inspector repair by Codex integrator and independent reviewers a1_reflection_map and u0_rectangle_audit. Reader-facing definitions retained; external source dates inherited, not re-fetched.')
 recorded=copy.deepcopy(e);recorded['review']=copy.deepcopy(review)
 receipt={'id':e['id'],'author':'Codex session 954 integrator with independent source reviews','recorded_at':datetime.datetime.now(datetime.timezone.utc).isoformat(),'supersedes_receipt':prior,'entry':recorded,'evidence':{'sources':sources,'findings':[findings[e['id']],'All 631 reader-facing entry fingerprints and pictograph source bytes are retained.'],'disposition':'source-reviewed-retained','limits':'Local semantic and production-shape review only; no new physical claim or external-source authentication.'}}
 dest=base/'glossary'/(e['id']+'.json');assert not dest.exists();save(dest,receipt)
 e['review']={**review,'schema_version':2,'content_sha256':before[e['id']],'receipt':{'path':str(dest.relative_to(root)),'sha256':sha(dest)},'source_snapshots':[{'path':s['path_or_url'],'sha256':s['sha256_if_local']} for s in sources if not s['path_or_url'].startswith('https://')]}
 assert m.entry_fingerprint(e)==before[e['id']]
assert {e['id']:m.entry_fingerprint(e) for e in entries}==before
save(root/m.ENTRY_PATH,entries)
save(base/'glossary-review.json',{'revision':revision,'reviewed_entries':list(findings),'findings':findings,'retained_reader_fingerprints':len(before),'validation_report_sha256':sha(root/'dashboard/src/html/validation-report.js'),'prior_receipts_preserved':True})
print('Renewed 2 source reviews; retained all',len(before),'reader-facing fingerprints')
