from pathlib import Path
import datetime,hashlib,json,os,subprocess,sys,time
n=int(sys.argv[1]);root=Path.cwd();task='codex-grid-three-box-cluster-two-body-2026-11-03';meta=root/'META'/task
sources={'physics':root/'PhysProof/Physics/Quantum/GridVariational.lean','target':root/'PhysProof/Targets/GridThreeBoxClusterTwoBody.lean'}
log=meta/f'build-attempt-{n}.log';snaps={k:meta/f'source-attempt-{n}.{k}.lean.txt' for k in sources}
if log.exists() or any(p.exists() for p in snaps.values()):raise SystemExit('Attempt already exists; refusing overwrite')
for k,p in sources.items():snaps[k].write_bytes(p.read_bytes())
env=os.environ.copy();env.pop('PHYSPROOF_SESSION_ID',None)
env.update(PHYSPROOF_AGENT='codex',PHYSPROOF_INVESTIGATION_ID=task,PHYSPROOF_COORDINATION_ROLE='worker',LAKE_NO_EMIT='1')
command=['bash','scripts/lake-build.sh','PhysProof.Physics.Quantum.GridVariational','PhysProof.Targets.GridThreeBoxClusterTwoBody']
start=datetime.datetime.now(datetime.timezone.utc).isoformat();t=time.monotonic()
with log.open('wb') as out:p=subprocess.run(command,cwd=root,env=env,stdout=out,stderr=subprocess.STDOUT)
(meta/f'build-attempt-{n}.exit').write_text(str(p.returncode)+'\n')
r={'attempt':n,'cwd':str(root),'base':subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip(),'command':command,'identity':{k:env[k] for k in ['PHYSPROOF_AGENT','PHYSPROOF_INVESTIGATION_ID','PHYSPROOF_COORDINATION_ROLE','LAKE_NO_EMIT']},'PHYSPROOF_SESSION_ID':'unset','started_utc':start,'finished_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'elapsed_seconds':round(time.monotonic()-t,3),'exit_code':p.returncode,'sources':{k:{'path':str(sources[k].relative_to(root)),'snapshot':p.name,'sha256':hashlib.sha256(p.read_bytes()).hexdigest()} for k,p in snaps.items()},'raw_log':log.name,'raw_log_sha256':hashlib.sha256(log.read_bytes()).hexdigest(),'raw_log_bytes':log.stat().st_size}
(meta/f'attempt-{n}.json').write_text(json.dumps(r,indent=2)+'\n')
print(json.dumps(r,indent=2))
lines=log.read_text(errors='replace').splitlines();selected=[]
for i,line in enumerate(lines):
 if any(s in line for s in ['GridVariational','GridThreeBoxClusterTwoBody','Build completed','Some required targets']):
  selected.extend(lines[i:min(i+10,len(lines))])
print('\n'.join(selected)[-16000:])
