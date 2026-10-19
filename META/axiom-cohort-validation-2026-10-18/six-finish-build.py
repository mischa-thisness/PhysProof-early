"""Bind six-source wrapper build, genuine cache lineage, and a strict surface receipt."""
from pathlib import Path
import json,hashlib,datetime,re,shutil
m=Path(__file__).resolve().parent;r=m/'scratch/six-retirement-source';b=json.loads((m/'six-snapshot-before.json').read_text());h=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
assert (r/'.last-build-output.exit').exists()
for suffix in ['', '.exit','.target']:shutil.copy2(r/('.last-build-output'+suffix),m/('six-full-build01.log'+suffix))
log=m/'six-full-build01.log';text=log.read_text(errors='replace');code=int((m/'six-full-build01.log.exit').read_text());matches=re.findall(r'Build completed successfully \((\d+) jobs\)\.',text)
changes=[rel for rel,v in b['inputs_before'].items() if h(r/rel)!=v['sha256'] or (r/rel).stat().st_mtime_ns!=v['mtime_ns']]
stale=[];missing=[];artifacts={}
for p in [r/'PhysProof.lean',*(r/'PhysProof').rglob('*.lean')]:
 rel=p.relative_to(r).with_suffix('');ip=r/'.lake/build/lib/lean'/rel.with_suffix('.ilean')
 if not ip.exists():missing.append(str(p.relative_to(r)))
 elif ip.stat().st_mtime_ns<p.stat().st_mtime_ns:stale.append(str(p.relative_to(r)))
 for base in ['.lake/build/lib/lean','.lake/build/ir']:
  stem=r/base/rel
  for a in sorted(stem.parent.glob(stem.name+'.*')):
   if a.is_file():artifacts[str(a.relative_to(r))]={'sha256':h(a),'mtime_ns':a.stat().st_mtime_ns,'bytes':a.stat().st_size}
trace_changes=[rel for rel,v in b['project_trace_before'].items() if not (r/rel).exists() or h(r/rel)!=v['sha256']]
scan_traces={rel:rel not in trace_changes for rel in b['project_trace_before'] if 'GapCorrectnessStructureScanChecks.' in rel};assert scan_traces and all(scan_traces.values())
passed=code==0 and bool(matches) and not changes and not stale and not missing
receipt=dict(schema_version=1,revision=b['source_commit'],checked_at=datetime.datetime.now(datetime.timezone.utc).isoformat(),exit_code=code,scope='Local full wrapper build of six axiom retirements, genuinely regenerated changed project closure using retained fresh five-source and Mathlib artifacts; not independent clean kernel replay',inputs={rel:v['sha256'] for rel,v in b['inputs_before'].items()},log='META/axiom-cohort-validation-2026-10-18/six-full-build01.log',log_sha256=h(log),jobs=int(matches[-1]) if matches else None)
(m/'six-full-build01-result.json').write_text(json.dumps(receipt,indent=2)+'\n')
lineage=dict(source_commit=b['source_commit'],passed=passed,source_input_count=len(b['inputs_before']),source_hash_or_mtime_changes=changes,stale_ileans=stale,missing_ileans=missing,genuinely_built_modules=re.findall(r'\[\d+/\d+\] Built ([^\n]+)',text),changed_project_trace_keys=trace_changes,scan_trace_preserved=scan_traces,project_artifacts_after=artifacts,timestamp_normalization=False,snapshot=str(r),receipt='six-full-build01-result.json',build_log_location_note='An unused PHYSPROOF_BUILD_LOG variable was supplied; wrapper correctly used its documented default .last-build-output, copied here after completion unchanged.')
(m/'six-build-lineage.json').write_text(json.dumps(lineage,indent=2)+'\n')
# Same relative receipt/log paths inside isolated snapshot permit strict normal UI receipt validation.
dest=r/'META/axiom-cohort-validation-2026-10-18';dest.mkdir(exist_ok=True,parents=True)
for name in ['six-full-build01-result.json','six-full-build01.log']:shutil.copy2(m/name,dest/name)
print(json.dumps({k:v for k,v in lineage.items() if k not in ['project_artifacts_after','genuinely_built_modules','changed_project_trace_keys']},indent=2));print('jobs',receipt['jobs'],'compiled',len(lineage['genuinely_built_modules']))
raise SystemExit(0 if passed else 1)
