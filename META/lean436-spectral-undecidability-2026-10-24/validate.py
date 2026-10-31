#!/usr/bin/env python3
"""Private source/cache identity and full-target build receipts; never writes donor."""
from pathlib import Path
import datetime, hashlib, json, os, subprocess, sys, time
ROOT=Path(__file__).resolve().parents[2]
META=Path(__file__).resolve().parent
PREVIEW=ROOT/'.lake/preview'
DONOR=Path('/home/mischa/.codex/worktrees/lean436-scan-structure/PhysProof/.lake/preview')
TARGET='PhysProof.Targets.SpectralGapUndecidability'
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
def build(label):
 before=inputs();env=os.environ.copy();env.pop('PHYSPROOF_SESSION_ID',None);env.update(ELAN_TOOLCHAIN='leanprover/lean4:v4.36.0-rc1',PHYSPROOF_AGENT='Codex spectral undecidability compatibility worker',PHYSPROOF_INVESTIGATION_ID='lean436-spectral-undecidability-2026-10-24',LAKE_NO_EMIT='1',LAKE_QUIET='1',LEAN_NUM_THREADS='2',LAKE_LOCK_WAIT='60',LAKE_BUILD_LOG=str(META/(label+'.log')))
 cmd=['bash',str(ROOT/'scripts/lake-build.sh'),TARGET];start=time.monotonic();utc=datetime.datetime.now(datetime.timezone.utc).isoformat()
 with (META/(label+'-console.log')).open('w') as f:r=subprocess.run(cmd,cwd=PREVIEW,env=env,stdout=f,stderr=subprocess.STDOUT)
 after=inputs();out={'command':cmd,'cwd':str(PREVIEW),'started_at':utc,'elapsed_seconds':time.monotonic()-start,'exit_code':r.returncode,'environment':{k:env[k] for k in ['ELAN_TOOLCHAIN','PHYSPROOF_AGENT','PHYSPROOF_INVESTIGATION_ID','LAKE_NO_EMIT','LAKE_QUIET','LEAN_NUM_THREADS','LAKE_LOCK_WAIT','LAKE_BUILD_LOG']},'source_sha256_before':before,'source_sha256_after':after,'inputs_unchanged':before==after,'log_sha256':sha(META/(label+'.log'))}
 save(label+'-receipt.json',out);print(json.dumps({k:v for k,v in out.items() if k not in ['source_sha256_before','source_sha256_after']}),flush=True)
 raise SystemExit(r.returncode)
if __name__ == '__main__':
 if sys.argv[1]=='build':build(sys.argv[2])
