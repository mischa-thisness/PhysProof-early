import sys,os,json,hashlib,subprocess,datetime,time
from pathlib import Path
root=Path(__file__).resolve().parents[2]
meta=root/'META/scalar-poincare-construction-2026-10-22'
idx=sys.argv[1]; targets=sys.argv[2:]
def manifest():
 paths=[root/'PhysProof.lean']+sorted((root/'PhysProof').rglob('*.lean'))+[root/'lakefile.toml',root/'lake-manifest.json',root/'lean-toolchain']
 return {str(p.relative_to(root)):hashlib.sha256(p.read_bytes()).hexdigest() for p in paths}
before=manifest(); start=datetime.datetime.now(datetime.timezone.utc).isoformat(); t=time.monotonic()
(meta/f'build{idx}-inputs.json').write_text(json.dumps(before,indent=2)+'\n')
env=os.environ.copy(); env.pop('PHYSPROOF_SESSION_ID',None)
env.update(PHYSPROOF_AGENT='Codex Scalar Poincare construction worker',PHYSPROOF_INVESTIGATION_ID='scalar-poincare-construction-2026-10-22',PHYSPROOF_COORDINATION_ROLE='worker',LAKE_NO_EMIT='1',LAKE_QUIET='1',LEAN_NUM_THREADS='2',LAKE_BUILD_LOG=str(meta/f'build{idx}.log'))
r=subprocess.run(['bash','scripts/lake-build.sh',*targets],cwd=root,env=env,stdout=subprocess.DEVNULL,stderr=subprocess.STDOUT)
after=manifest();rec={'start_utc':start,'finish_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'seconds':time.monotonic()-t,'command':['bash','scripts/lake-build.sh',*targets],'exit_code':r.returncode,'source_unchanged':before==after,'input_count':len(before),'git_head':subprocess.check_output(['git','rev-parse','HEAD'],cwd=root,text=True).strip(),'log_sha256':hashlib.sha256((meta/f'build{idx}.log').read_bytes()).hexdigest()}
(meta/f'build{idx}-result.json').write_text(json.dumps(rec,indent=2)+'\n'); print(json.dumps(rec)); print((meta/f'build{idx}.log').read_text()[-7000:]);sys.exit(r.returncode)
