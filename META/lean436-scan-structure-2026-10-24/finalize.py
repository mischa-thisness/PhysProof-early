#!/usr/bin/env python3
"""Bind full target success to exact source, actual imports, and unchanged donor copies."""
import json,subprocess,hashlib
from pathlib import Path
from validate import ROOT,META,PREVIEW,DONOR,TARGET,TARGET_PATH,sha,save
before=json.loads((META/'cache-preflight.json').read_text())
setup=json.loads((PREVIEW/'.lake/build/ir'/(TARGET.replace('.','/')+'.setup.json')).read_text())
artifacts={}
for name,groups in setup['importArts'].items():
 for group in groups:
  for value in group:
   relative=str(Path(value).relative_to(PREVIEW));artifacts[relative]={'private_sha256':sha(PREVIEW/relative),'donor_sha256':sha(DONOR/relative)}
assert all(v['private_sha256']==v['donor_sha256'] for v in artifacts.values())
project=[TARGET]+[n for n in setup['importArts'] if n.startswith('PhysProof.')]
sources={n:{'worker_sha256':sha(ROOT/(n.replace('.','/')+'.lean')),'private_sha256':sha(PREVIEW/(n.replace('.','/')+'.lean'))} for n in sorted(set(project))}
assert all(v['worker_sha256']==v['private_sha256'] for v in sources.values())
post={p:{'donor_sha256':sha(DONOR/p),'private_sha256':sha(PREVIEW/p)} for p in before['artifacts']}
assert all(v['donor_sha256']==v['private_sha256']==before['artifacts'][p]['donor_sha256'] for p,v in post.items())
pins={}
for name,v in before['pins'].items():
 p=PREVIEW/'.lake/packages'/name;head=subprocess.check_output(['git','rev-parse','HEAD'],cwd=p,text=True).strip();status=subprocess.check_output(['git','status','--porcelain','--untracked-files=no'],cwd=p,text=True)
 pins[name]={'head':head,'manifest_rev':v['manifest_rev'],'tracked_status':status};assert head==v['manifest_rev'] and not status
receipt=json.loads((META/'build02-port-receipt.json').read_text());assert receipt['exit_code']==0 and receipt['inputs_unchanged']
out={'scope':'Full cached target compile with exact project/import identity; not whole-project rebuild or strict multi-kernel certificate','target':TARGET,'base_commit':'eabea5e3fc8216bd6639b0f24c7e11c2f51c6212','source_sha256':sha(ROOT/TARGET_PATH),'jobs':1803,'elapsed_seconds':receipt['elapsed_seconds'],'source_input_count':len(receipt['source_sha256_before']),'source_inputs_unchanged':True,'receipt_sha256':sha(META/'build02-port-receipt.json'),'log_sha256':receipt['log_sha256'],'lean_toolchain':(ROOT/'lean-toolchain').read_text().strip(),'actual_import_modules':len(setup['importArts']),'actual_import_artifacts':len(artifacts),'import_artifacts':artifacts,'project_sources':sources,'project_source_count':len(sources),'copied_artifacts_count':len(post),'copied_artifacts_and_donor_unchanged':True,'pins':pins,'quantuminfo_in_imports':any(n.startswith('QuantumInfo') for n in setup['importArts']),'independent_review_sha256':sha(META/'independent-source-review.json'),'preservation_sha256':sha(META/'preservation.json'),'limits':['ScanChecks and its preserved native checks were reused from byte-identical completed cache accepted by Lake; not rerun here.','Existing imported native-evaluation axioms remain permitted; no strict axiom-policy claim.','Full root integration, publication and whole-project build remain coordinator responsibilities.']}
save('validation.json',out)
print(json.dumps({k:v for k,v in out.items() if k not in ['import_artifacts','project_sources','pins','limits']},indent=2))
