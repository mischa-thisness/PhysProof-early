"""Validate review receipts without claiming semantic verification by automation."""
import json,hashlib,collections,subprocess
from pathlib import Path
B=Path(__file__).resolve().parent;R=B.parents[3]
base={e['id']:e for e in json.loads((B/'baseline.json').read_text())}
manifest=json.loads((B/'manifest.json').read_text());rev=manifest['source_revision'];errors=[]
receipts=[json.loads(p.read_text()) for p in sorted((B/'entries').glob('*.json'))]
ids=[x['id'] for x in receipts]
if len(ids)!=141 or len(set(ids))!=141 or set(ids)!=set(base):errors.append('Incorrect ID coverage')
local_sources={};web_sources=set()
for r in receipts:
 i=r['id'];e=r['entry'];ev=r['evidence']
 if not set(base[i]).issubset(e):errors.append(i+': missing original canonical keys')
 for k in ('id','title','category','aliases','match_terms','code_terms'):
  if e.get(k)!=base[i].get(k):errors.append(i+': vocabulary/identity changed '+k)
 if e.get('review',{}).get('source_revision')!=rev or e['review'].get('date')!='2026-10-11':errors.append(i+': review provenance')
 if not ev.get('findings') or not ev.get('sources'):errors.append(i+': missing findings/sources')
 for s in ev['sources']:
  if any(k not in s for k in ('path_or_url','revision_or_access_date','sha256_if_local','lines_or_sections','supports')):errors.append(i+': incomplete source schema')
  if not s['lines_or_sections'] or not s['supports']:errors.append(i+': empty source explanation')
  if s['path_or_url'].startswith('http'):web_sources.add(s['path_or_url'])
  else:local_sources[s['path_or_url']]=s['sha256_if_local']
findings=json.loads((B/'source-findings.json').read_text())
for f in findings['findings']:
 if not set(f['glossary_entries']).issubset(base):errors.append(f['id']+': unknown glossary term')
 if not f['sources'] or not f['scope_limit']:errors.append(f['id']+': missing evidence')
 for s in f['sources']:
  if not s['path_or_url'].startswith('http'):local_sources[s['path_or_url']]=s['sha256_if_local']
for path,digest in local_sources.items():
 p=R/path
 if not p.exists() or hashlib.sha256(p.read_bytes()).hexdigest()!=digest:errors.append(path+': current file hash mismatch');continue
 blob=subprocess.run(['git','show',rev+':'+path],cwd=R,capture_output=True)
 if blob.returncode or hashlib.sha256(blob.stdout).hexdigest()!=digest:errors.append(path+': pinned commit hash mismatch')
if set(manifest['completed'])!=set(base) or manifest['pending']:errors.append('Manifest incomplete')
# Only the claimed evidence directory may differ from the inspected source revision.
changes=subprocess.check_output(['git','diff','--name-only',rev],cwd=R,text=True).splitlines()
allowed=str(B.relative_to(R))+'/'
if any(not p.startswith(allowed) for p in changes):errors.append('Changes outside owned scope')
report={'schema_version':1,'review_date':'2026-10-11','source_revision':rev,'baseline_revision':manifest['baseline_revision'],'entry_count':len(receipts),'categories':dict(collections.Counter(r['entry']['category']['id'] for r in receipts)),'dispositions':dict(collections.Counter(r['evidence']['disposition'] for r in receipts)),'pending_count':len(manifest['pending']),'source_findings':len(findings['findings']),'distinct_local_sources_hash_verified':len(local_sources),'distinct_web_sources_cited':len(web_sources),'checks':['141 expected IDs exactly once','complete canonical payload and stable title/category/vocabulary','review date/revision and per-entry findings/sources','every local evidence hash equals working file and exact pinned Git blob','source-findings references valid receipts','manifest complete','tracked changes only inside claimed evidence directory'],'errors':errors,'semantic_limit':'These structural/hash checks do not themselves verify definitions. Entry decisions were authored after source reading; no Lean build, axiom replay, experimental replication, canonical glossary edit or deployment was performed by this batch.','receipt_sha256':[{'file':p.name,'sha256':hashlib.sha256(p.read_bytes()).hexdigest()} for p in sorted((B/'entries').glob('*.json'))],'source_findings_sha256':hashlib.sha256((B/'source-findings.json').read_bytes()).hexdigest()}
(B/'verification.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n')
print(json.dumps({k:v for k,v in report.items() if k not in ('receipt_sha256','checks')},ensure_ascii=False,indent=2))
raise SystemExit(bool(errors))
