#!/usr/bin/env python3
"""Private source/cache identity and full-target build receipts; never writes donor."""
from pathlib import Path
import datetime, hashlib, json, os, subprocess, sys, time
ROOT=Path(__file__).resolve().parents[2]
META=Path(__file__).resolve().parent
PREVIEW=ROOT/'.lake/preview'
DONOR=Path('/home/mischa/.codex/worktrees/lean436-kernel-verification/PhysProof/.lake/analysis-frontier-preview')
TARGET='PhysProof.Foundations.ItFromBit.GapCorrectnessStructure'
TARGET_PATH=TARGET.replace('.','/')+'.lean'
def sha(p):
 p=Path(p); before=p.stat();h=hashlib.sha256()
 with p.open('rb') as f:
  for b in iter(lambda:f.read(2**20),b''):h.update(b)
 after=p.stat()
 if (before.st_size,before.st_mtime_ns)!=(after.st_size,after.st_mtime_ns):raise RuntimeError(f'Input changed during hashing: {p}')
 return h.hexdigest()
def save(name,data):(META/name).write_text(json.dumps(data,indent=2)+'\n')
def inputs():
 return {str(p.relative_to(PREVIEW)):sha(p) for p in sorted((PREVIEW/'PhysProof').rglob('*.lean'))}|{p:sha(PREVIEW/p) for p in ['PhysProof.lean','lean-toolchain','lakefile.toml','lake-manifest.json']}
def preflight():
 receipt_path=DONOR.parents[1]/'META/lean436-scan-checks-2026-10-23/full-validation.json'
 assert sha(receipt_path)=='f2ac926d7bde3931fb8ce314718086d8542e59a39936f94cc22e843c323ec3f3'
 donor_receipt=json.loads(receipt_path.read_text())
 setup=json.loads((DONOR/'.lake/build/ir/PhysProof/Foundations/ItFromBit/GapCorrectnessStructureScanChecks.setup.json').read_text())
 paths=set(donor_receipt['transfer_files'])
 for groups in setup['importArts'].values():
  for group in groups:
   for p in group:paths.add(str(Path(p).relative_to(DONOR)))
 artifacts={p:{'donor_sha256':sha(DONOR/p),'private_sha256':sha(PREVIEW/p),'distinct_inode':(DONOR/p).stat().st_ino!=(PREVIEW/p).stat().st_ino} for p in sorted(paths)}
 sources={name:{'donor_sha256':sha(DONOR/(name.replace('.','/')+'.lean')),'worker_sha256':sha(ROOT/(name.replace('.','/')+'.lean')),'private_sha256':sha(PREVIEW/(name.replace('.','/')+'.lean'))} for name in donor_receipt['project_source_closure']}
 pins={}
 for x in json.loads((PREVIEW/'lake-manifest.json').read_text())['packages']:
  p=PREVIEW/'.lake/packages'/x['name'];head=subprocess.check_output(['git','rev-parse','HEAD'],cwd=p,text=True).strip();status=subprocess.check_output(['git','status','--porcelain','--untracked-files=no'],cwd=p,text=True)
  pins[x['name']]={'manifest_rev':x['rev'],'head':head,'tracked_status':status}
 configs={p:{'donor_sha256':sha(DONOR/p),'worker_sha256':sha(ROOT/p),'private_sha256':sha(PREVIEW/p)} for p in ['lean-toolchain','lakefile.toml','lake-manifest.json']}
 out={'scope':'Before build: completed donor artifacts copied privately; no donor or combined writes','base_commit':subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip(),'donor':str(DONOR),'private':str(PREVIEW),'donor_receipt_sha256':sha(receipt_path),'donor_receipt':donor_receipt,'module_count':len(setup['importArts']),'quantuminfo_in_imports':any(n.startswith('QuantumInfo') for n in setup['importArts']),'artifacts':artifacts,'project_sources':sources,'configs':configs,'pins':pins}
 save('cache-preflight.json',out)
 assert all(v['donor_sha256']==v['private_sha256'] and v['distinct_inode'] for v in artifacts.values())
 assert all(len(set(v.values()))==1 for v in sources.values())
 assert all(v['head']==v['manifest_rev'] and not v['tracked_status'] for v in pins.values())
 assert all(v['worker_sha256']==v['private_sha256'] for v in configs.values())
 print(json.dumps({'artifacts':len(artifacts),'project_sources':len(sources),'module_count':len(setup['importArts']),'all_match':True,'pins_match':True,'quantuminfo_in_imports':out['quantuminfo_in_imports']}),flush=True)
def build(label):
 before=inputs();env=os.environ.copy();env.pop('PHYSPROOF_SESSION_ID',None);env.update(ELAN_TOOLCHAIN='leanprover/lean4:v4.36.0-rc1',PHYSPROOF_AGENT='Codex Scan structure compatibility worker',PHYSPROOF_INVESTIGATION_ID='lean436-scan-structure-2026-10-24',LAKE_NO_EMIT='1',LAKE_QUIET='1',LEAN_NUM_THREADS='2',LAKE_LOCK_WAIT='60',LAKE_BUILD_LOG=str(META/(label+'.log')))
 cmd=['bash',str(ROOT/'scripts/lake-build.sh'),TARGET];start=time.monotonic();utc=datetime.datetime.now(datetime.timezone.utc).isoformat()
 with (META/(label+'-console.log')).open('w') as f:r=subprocess.run(cmd,cwd=PREVIEW,env=env,stdout=f,stderr=subprocess.STDOUT)
 after=inputs();out={'command':cmd,'cwd':str(PREVIEW),'started_at':utc,'elapsed_seconds':time.monotonic()-start,'exit_code':r.returncode,'environment':{k:env[k] for k in ['ELAN_TOOLCHAIN','PHYSPROOF_AGENT','PHYSPROOF_INVESTIGATION_ID','LAKE_NO_EMIT','LAKE_QUIET','LEAN_NUM_THREADS','LAKE_LOCK_WAIT','LAKE_BUILD_LOG']},'source_sha256_before':before,'source_sha256_after':after,'inputs_unchanged':before==after,'log_sha256':sha(META/(label+'.log'))}
 save(label+'-receipt.json',out);print(json.dumps({k:v for k,v in out.items() if k not in ['source_sha256_before','source_sha256_after']}),flush=True)
 raise SystemExit(r.returncode)
if __name__ == '__main__':
 if sys.argv[1]=='preflight':preflight()
 elif sys.argv[1]=='build':build(sys.argv[2])
