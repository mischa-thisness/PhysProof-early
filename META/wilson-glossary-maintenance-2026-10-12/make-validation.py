"""Bind the initial reviewed private candidate; later main renewal is separate."""
from pathlib import Path
import json,hashlib,subprocess,gzip
m=Path(__file__).resolve().parent;root=m.parents[1]
def sha(b):return hashlib.sha256(b).hexdigest()
base='78bee2df6ca54f629b527875bab91db348977615';source='de50e1f0b4638b060efea1f92871332c2b818f08'
sources=json.loads((m/'candidate-source-sha256.json').read_text())
for p,h in sources.items():
 assert sha((root/p).read_bytes())==h
 assert sha(subprocess.check_output(['git','show',source+':'+p],cwd=root))==h
sig=subprocess.run(['git','verify-commit',source],cwd=root,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,check=True).stdout.decode()
(m/'source-signature.log').write_text(sig)
changes=subprocess.check_output(['git','diff','--name-only',base,source],cwd=root).decode().splitlines()
assert all(p in sources or p.startswith(str(m.relative_to(root))+'/') for p in changes)
expected_fail={'baseline-coverage':1,'after-new-term-browser':1,'after-new-term-browser-02':1,'staged-diff-check':2}
commands=[]
for p in sorted(m.glob('*.json')):
 j=json.loads(p.read_text())
 if not isinstance(j,dict) or not all(k in j for k in ['command','exit','log_sha256']):continue
 assert j['exit']==expected_fail.get(p.stem,0),(p,j['exit'])
 assert j['environment']=={'PHYSPROOF_AGENT':'Codex Wilson glossary reviewer','PHYSPROOF_INVESTIGATION_ID':'wilson-glossary-maintenance-2026-10-12','PHYSPROOF_SESSION_ID':'948','SESSION_ID':None}
 log=p.with_suffix('.log');assert sha(log.read_bytes())==j['log_sha256']
 commands.append({'receipt':str(p.relative_to(root)),'receipt_sha256':sha(p.read_bytes()),'log':str(log.relative_to(root)),**j})
for label in ['standard-build-01','source-commit-hook']:
 d=m/'validation-outputs'/label;before=json.loads((d/'before.json').read_text());after=json.loads((d/'after.json').read_text());restore=json.loads((d/'restoration.json').read_text())
 assert not after['unexpected_tracked_changes']
 assert after['changed_tracked_paths']==['dashboard/src/data/unified-validation.json']
 assert restore['all_pre_run_tracked_hashes_restored'] and restore['concurrent_change_guard_passed']
 for phase,data in [('before',before),('after',after)]:
  for i,item in enumerate(data['items']):
   if item['exists']:
    b=gzip.decompress((d/f'{i:02d}.{phase}.gz').read_bytes());assert sha(b)==item['sha256'] and len(b)==item['bytes']
 for item in before['items']:assert sha((root/item['path']).read_bytes())==item['sha256']
 a=json.loads(gzip.decompress((d/'08.before.gz').read_bytes()));b=json.loads(gzip.decompress((d/'08.after.gz').read_bytes()));a.pop('source_fingerprint');b.pop('source_fingerprint');assert a==b
artifacts={}
for p in sorted(m.rglob('*')):
 if not p.is_file() or p.name in {'validation.json','submission.md'}:continue
 entry={'sha256':sha(p.read_bytes()),'bytes':p.stat().st_size}
 if p.suffix=='.gz':
  raw=gzip.decompress(p.read_bytes());entry.update(decompressed_sha256=sha(raw),decompressed_bytes=len(raw))
 artifacts[str(p.relative_to(root))]=entry
j={'task':'wilson-glossary-maintenance-2026-10-12','assigned_session':948,'base':base,'source_commit':source,'source_commit_author':subprocess.check_output(['git','show','-s','--format=%an <%ae>',source],cwd=root).decode().strip(),'branch':'codex/wilson-glossary-maintenance','source_hashes':sources,'scope':'Private glossary candidate, no Lean compilation or canonical publication','conceptual_review':'21 module rows; two new concepts; covariance matching; 16 individually renewed source bindings including antiunitary surjectivity correction','coverage_before':{'entries':629,'modules':717,'hard':21,'advisory':17,'current_review_bindings':613,'pending':16},'coverage_after':{'entries':631,'modules':717,'hard':0,'advisory':0,'current_review_bindings':631,'pending':0},'commands':commands,'artifacts':artifacts,'preservation':'Six glossary paths and owned META only; prior receipt/history/SVG/Lean bytes preserved; exact 11 auxiliary outputs restored and auxiliary claim released','known_limits':['Expected baseline coverage failure retained','Two new-term browser harness failures retained; third passed without production repairs','Broad staged diff-check flags three literal Git context spaces in preserved raw STRATEGY diff; authored-source check excluding raw diff evidence passes','Baseline, scoped-after and normal-bundle smoke share one nonfatal D3-blocked warning','Normal full build has existing domain classifier fallbacks, Node module-type warning and unavailable local proof verification; no Lean build was run','Browser/API fixtures are local; no live/publication readback claimed','Final Tower lifecycle/main merge and append-only STRATEGY review renewal remain pending exact coordinator-supplied base']}
(m/'validation.json').write_text(json.dumps(j,indent=2)+'\n');print('PASS:',len(commands),'command receipts;',len(artifacts),'artifact bindings; six signed source hashes; exact auxiliary output restoration')
