#!/usr/bin/env python3
"""Bind actual full-target compilation to private sources, pins, and import artifacts."""
import json,subprocess,re
from pathlib import Path
from validate import ROOT,META,PREVIEW,DONOR,TARGET,TARGET_PATH,sha,save
setup=json.loads((PREVIEW/'.lake/build/ir'/(TARGET.replace('.','/')+'.setup.json')).read_text())
artifacts={}
for name,groups in setup['importArts'].items():
 for group in groups:
  for value in group:
   relative=str(Path(value).relative_to(PREVIEW));dp=DONOR/relative
   artifacts[relative]={'private_sha256':sha(PREVIEW/relative),'donor_sha256':sha(dp) if dp.exists() else None,'distinct_inode':dp.stat().st_ino!=(PREVIEW/relative).stat().st_ino if dp.exists() else None}
project=[TARGET]+[n for n in setup['importArts'] if n.startswith('PhysProof.')]
sources={n:{'worker_sha256':sha(ROOT/(n.replace('.','/')+'.lean')),'private_sha256':sha(PREVIEW/(n.replace('.','/')+'.lean')),'donor_sha256':sha(DONOR/(n.replace('.','/')+'.lean'))} for n in sorted(set(project))}
assert all(v['worker_sha256']==v['private_sha256'] for v in sources.values())
assert all(v['worker_sha256']==v['donor_sha256'] for n,v in sources.items() if n!=TARGET)
old=json.loads((META/'cache-artifact-binding.json').read_text())['artifacts']
post={p:{'donor_sha256':sha(DONOR/p),'private_sha256':sha(PREVIEW/p)} for p in old}
assert all(v['donor_sha256']==v['private_sha256']==old[p]['donor_sha256'] for p,v in post.items())
pre=json.loads((META/'cache-preflight.json').read_text());pins={}
for name,v in pre['pins'].items():
 p=PREVIEW/'.lake/packages'/name;head=subprocess.check_output(['git','rev-parse','HEAD'],cwd=p,text=True).strip();status=subprocess.check_output(['git','status','--porcelain','--untracked-files=no'],cwd=p,text=True)
 pins[name]={'head':head,'manifest_rev':v['manifest_rev'],'tracked_status':status};assert head==v['manifest_rev'] and not status
package_sources={}
for n in setup['importArts']:
 if n.startswith('PhysProof.'):continue
 rel=n.replace('.','/')+'.lean'; matches=[PREVIEW/'.lake/packages'/name/rel for name in pins if (PREVIEW/'.lake/packages'/name/rel).exists()]
 assert len(matches)==1,(n,matches)
 p=matches[0];r=p.relative_to(PREVIEW);package_sources[n]={'path':str(r),'private_sha256':sha(p),'donor_sha256':sha(DONOR/r)}
assert all(v['private_sha256']==v['donor_sha256'] for v in package_sources.values())
receipt=json.loads((META/'build04-port-receipt.json').read_text());assert receipt['exit_code']==0 and receipt['inputs_unchanged']
log=(META/'build04-port.log').read_text();jobs=re.findall(r'Build completed successfully \((\d+) jobs\)',log)
out={'scope':'Full cached target compile; not whole-project rebuild or strict multi-kernel certificate','target':TARGET,'base_commit':'313fa34f7597c0f6667aa07c68a3831653e282de','source_sha256':sha(ROOT/TARGET_PATH),'jobs':int(jobs[-1]) if jobs else None,'elapsed_seconds':receipt['elapsed_seconds'],'source_input_count':len(receipt['source_sha256_before']),'source_inputs_unchanged':True,'receipt_sha256':sha(META/'build04-port-receipt.json'),'log_sha256':receipt['log_sha256'],'lean_toolchain':(ROOT/'lean-toolchain').read_text().strip(),'actual_import_modules':len(setup['importArts']),'actual_import_artifacts':len(artifacts),'import_artifacts':artifacts,'import_artifacts_same_as_donor':sum(v['private_sha256']==v['donor_sha256'] for v in artifacts.values()),'import_artifacts_changed_or_new':sum(v['private_sha256']!=v['donor_sha256'] for v in artifacts.values()),'project_sources':sources,'project_source_count':len(sources),'package_sources':package_sources,'package_source_count':len(package_sources),'original_scan_donor_artifacts_count':len(post),'original_scan_artifacts_and_donor_unchanged':True,'pins':pins,'quantuminfo_in_imports':any(n.startswith('QuantumInfo') for n in setup['importArts']),'preservation_sha256':sha(META/'preservation.json'),'limits':['Dependency caches were copied privately and accepted or rebuilt by Lake normally. Existing ScanChecks native proofs were reused, not rerun.','Existing three source axioms remain. The 42 retained source guards passed, including 24 assert_pure_kernel checks; no all-export strict-kernel claim.','Full root integration, publication and whole-project build remain coordinator responsibilities.','Initial cache-preflight path extraction recorded zero artifacts; cache-artifact-binding.json explicitly records corrected supplemental comparison after baseline started.']}
save('validation.json',out)
print(json.dumps({k:v for k,v in out.items() if k not in ['import_artifacts','project_sources','package_sources','pins','limits']},indent=2))
