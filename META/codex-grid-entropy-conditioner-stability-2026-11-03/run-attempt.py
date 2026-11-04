from pathlib import Path
import datetime,hashlib,json,os,subprocess,sys,time
n=int(sys.argv[1]); root=Path.cwd();meta=root/'META/codex-grid-entropy-conditioner-stability-2026-11-03'
source=root/'PhysProof/Physics/Quantum/GridEntropyConditionerStability.lean'
snapshot=meta/f'source-attempt-{n}.lean.txt';log=meta/f'build-attempt-{n}.log'
if snapshot.exists() or log.exists():raise SystemExit('Attempt already exists; refusing overwrite')
snapshot.write_bytes(source.read_bytes())
env=os.environ.copy();env.pop('PHYSPROOF_SESSION_ID',None)
env.update(PHYSPROOF_AGENT='codex',PHYSPROOF_INVESTIGATION_ID='codex-grid-entropy-conditioner-stability-2026-11-03',PHYSPROOF_COORDINATION_ROLE='worker',LAKE_NO_EMIT='1')
command=['bash','scripts/lake-build.sh','PhysProof.Physics.Quantum.GridEntropyConditionerStability']
start=datetime.datetime.now(datetime.timezone.utc).isoformat();t=time.monotonic()
with log.open('wb') as out:p=subprocess.run(command,cwd=root,env=env,stdout=out,stderr=subprocess.STDOUT)
(meta/f'build-attempt-{n}.exit').write_text(str(p.returncode)+'\n')
receipt={'attempt':n,'cwd':str(root),'base':subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip(),'command':command,'identity':{k:env[k] for k in ['PHYSPROOF_AGENT','PHYSPROOF_INVESTIGATION_ID','PHYSPROOF_COORDINATION_ROLE','LAKE_NO_EMIT']},'PHYSPROOF_SESSION_ID':'unset','started_utc':start,'finished_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'elapsed_seconds':round(time.monotonic()-t,3),'exit_code':p.returncode,'source_snapshot':snapshot.name,'source_sha256':hashlib.sha256(snapshot.read_bytes()).hexdigest(),'raw_log':log.name,'raw_log_sha256':hashlib.sha256(log.read_bytes()).hexdigest(),'raw_log_bytes':log.stat().st_size}
(meta/f'attempt-{n}.json').write_text(json.dumps(receipt,indent=2)+'\n')
print(json.dumps(receipt,indent=2));print(log.read_text(errors='replace')[-16000:])
