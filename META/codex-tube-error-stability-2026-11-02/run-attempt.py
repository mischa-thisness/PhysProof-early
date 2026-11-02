from pathlib import Path
import subprocess,os,hashlib,json,datetime,time,shutil,sys
root=Path.cwd(); out=root/'META/codex-tube-error-stability-2026-11-02'; source=root/'PhysProof/Physics/QFT/FreeField/FreeScalarTubeErrorStability.lean'; attempt=sys.argv[1]
assert not (out/f'attempt-{attempt}.json').exists()
shutil.copyfile(source,out/f'attempt-{attempt}.lean')
env=os.environ.copy(); env.update(PHYSPROOF_AGENT='Codex tube error stability worker',PHYSPROOF_INVESTIGATION_ID='codex-tube-error-stability-2026-11-02',PHYSPROOF_COORDINATION_ROLE='worker',PHYSPROOF_SESSION_ID='1029',LAKE_NO_EMIT='1',LAKE_BUILD_LOG=str(out/f'build-{attempt}.log'))
command=['bash','scripts/lake-build.sh','PhysProof.Physics.QFT.FreeField.FreeScalarTubeErrorStability']; start=time.monotonic(); run=subprocess.run(command,cwd=root,env=env,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
(out/f'wrapper-{attempt}.log').write_text(run.stdout)
receipt={'timestamp':datetime.datetime.now(datetime.timezone.utc).isoformat(),'command':command,'exit_code':run.returncode,'seconds':time.monotonic()-start,'source_sha256':hashlib.sha256(source.read_bytes()).hexdigest(),'base':subprocess.check_output(['git','rev-parse','HEAD'],cwd=root,text=True).strip(),'toolchain':(root/'lean-toolchain').read_text().strip(),'log':f'build-{attempt}.log','source_snapshot':f'attempt-{attempt}.lean','scope':'Targeted wrapper build using private copied cache; not independent clean replay.'}
(out/f'attempt-{attempt}.json').write_text(json.dumps(receipt,indent=2)+'\n'); print(json.dumps(receipt)); print('\n'.join(line for line in run.stdout.splitlines() if 'FreeScalarTubeErrorStability.lean:' in line or 'error:' in line)[-12000:]); raise SystemExit(run.returncode)
