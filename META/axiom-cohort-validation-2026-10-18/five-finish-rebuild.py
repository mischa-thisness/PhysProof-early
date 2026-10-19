"""Bind the genuine snapshot rebuild to fixed source and preserved artifact inventory."""
from pathlib import Path
import json, hashlib, datetime, re
m=Path(__file__).resolve().parent
r=m/'scratch/five-retirement-source'
before=json.loads((m/'five-fresh-rebuild-before.json').read_text())
h=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
source_changes=[]
for rel,old in before['inputs_before'].items():
 p=r/rel
 if not p.exists() or h(p)!=old['sha256'] or p.stat().st_mtime_ns!=old['mtime_ns']:source_changes.append(rel)
dep_changes=[]
for rel,old in before['dependency_trace_before'].items():
 p=r/rel
 if not p.exists() or h(p)!=old['sha256']:dep_changes.append(rel)
artifacts={};stale=[];missing=[]
for p in [r/'PhysProof.lean',*(r/'PhysProof').rglob('*.lean')]:
 rel=p.relative_to(r).with_suffix('');ip=r/'.lake/build/lib/lean'/rel.with_suffix('.ilean')
 if not ip.exists():missing.append(str(p.relative_to(r)))
 elif ip.stat().st_mtime<p.stat().st_mtime:stale.append(str(p.relative_to(r)))
 for base in ['.lake/build/lib/lean','.lake/build/ir']:
  stem=r/base/rel
  for a in sorted(stem.parent.glob(stem.name+'.*')):
   if a.is_file():artifacts[str(a.relative_to(r))]={'sha256':h(a),'mtime_ns':a.stat().st_mtime_ns,'size':a.stat().st_size}
log=m/'five-fresh-full01.log';s=log.read_text(errors='replace')
code=int((m/'five-fresh-full01.log.exit').read_text())
record={'source_commit':before['source_commit'],'recorded_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'build_exit':code,'log_sha256':h(log),'source_input_count':len(before['inputs_before']),'source_hash_or_mtime_changes':source_changes,'dependency_trace_hash_changes':dep_changes,'genuinely_built_modules':re.findall(r'\[\d+/\d+\] Built ([^\n]+)',s),'stale_ileans':stale,'missing_ileans':missing,'all_project_artifacts_after':artifacts,'build_status':json.loads((r/'.build-status.json').read_text()),'timestamp_normalization':False,'limits':'Local wrapper regeneration of project artifacts with retained dependency artifacts, not independent clean kernel replay.'}
record['passed']=code==0 and not source_changes and not dep_changes and not stale and not missing
(m/'five-fresh-rebuild-after.json').write_text(json.dumps(record,indent=2)+'\n')
print(json.dumps({k:v for k,v in record.items() if k not in ['all_project_artifacts_after','genuinely_built_modules','build_status']},indent=2))
print('Genuinely compiled modules:',len(record['genuinely_built_modules']))
raise SystemExit(0 if record['passed'] else 1)
