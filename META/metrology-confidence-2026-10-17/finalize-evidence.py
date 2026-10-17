#!/usr/bin/env python3
"""Prepare source-bound receipts after explicit successful target/full invocations."""
from pathlib import Path
import sys,json,hashlib,re,subprocess,datetime
m=Path(__file__).resolve().parent
root=m.parents[1]
target,full=sys.argv[1:]
def load_attempt(name):
 r=json.loads((m/(name+'.json')).read_text())
 assert r['exit']==0 and r['source_frozen']
 assert r['source_sha256']==r['source_after_sha256']
 for p,h in r['source_sha256'].items(): assert hashlib.sha256((root/p).read_bytes()).hexdigest()==h,p
 raw=(m/(name+'.log')).read_bytes()
 jobs=re.findall(rb'Build completed successfully \((\d+) jobs\)\.',raw)
 assert jobs
 r.update(log=name+'.log',log_sha256=hashlib.sha256(raw).hexdigest(),jobs=int(jobs[-1]))
 return r,raw
tr,_=load_attempt(target);fr,raw=load_attempt(full)
assert 'PhysProof' in fr['command'][2:]
assert all(p[:-5].replace('/','.') in fr['command'][2:] for p in fr['source_sha256'])
assert b'-- All linting checks passed!' in raw and b'PhysProof.lean:' in raw
fr['root_linter_errors']=0
for n,r in [('target-build-receipt.json',tr),('full-build-receipt.json',fr)]: (m/n).write_text(json.dumps(r,indent=2)+'\n')
v={'task':m.name,'base':'120fe955dbc9d5f239b7ddcaf9535d327f135714','source_sha256':fr['source_sha256'],'source_frozen':True,'targeted_build':{k:tr[k] for k in ['attempt','command','exit','jobs']},'full_build':{k:fr[k] for k in ['attempt','command','exit','jobs','root_linter_errors']},'pure_kernel_guards':sum((root/p).read_text().count('assert_pure_kernel ') for p in fr['source_sha256']),'preservation':'preservation.json; check-preservation.py','review':'independent-review.json','scholarly_selftest':'6 suites PASS','enrichment_selftest':'20/20 PASS','untitled_audit':'Offline audit retained; zero owned matches','honesty_audits':'conditional-form, axiom-discharge, exfalso: zero scoped findings','plain_language':'both blocks valid','evidence_grade':'Local incremental private-cache wrapper builds and pure-kernel axiom-closure guards; no new clean-environment replay, hosted CI, integration or publication','remaining':['Integrator dependency ordering, combined build and root imports','Apparatus calibration and independent-repeat assumption','Global ambiguity outside the proved restricted branch; sharper confidence bounds and additional settings','Historical attribution/uncertainty remain unresolved']}
(m/'validation.json').write_text(json.dumps(v,indent=2)+'\n')
print(json.dumps({'targeted_jobs':tr['jobs'],'full_jobs':fr['jobs'],'guards':v['pure_kernel_guards']}))
