from pathlib import Path
import os,sys,json,hashlib,subprocess,datetime,time
root=Path.cwd(); m=root/'META/codex-grid-three-box-cluster-gap-obstruction-2026-11-03'
i=int(sys.argv[1]); src=root/'PhysProof/Targets/GridThreeBoxClusterGapObstruction.lean'
snap=m/f'source-attempt-{i}.lean.txt';snap.write_bytes(src.read_bytes())
log=m/f'build-attempt-{i}.log';env=os.environ.copy();env.pop('PHYSPROOF_SESSION_ID',None)
identity={'PHYSPROOF_AGENT':'codex','PHYSPROOF_INVESTIGATION_ID':'codex-grid-three-box-cluster-gap-obstruction-2026-11-03','PHYSPROOF_COORDINATION_ROLE':'worker','LAKE_NO_EMIT':'1'};env.update(identity);env['LAKE_BUILD_LOG']=str(log)
cmd=['bash','scripts/lake-build.sh','PhysProof.Targets.GridThreeBoxClusterGapObstruction']
start=datetime.datetime.now(datetime.timezone.utc);t=time.monotonic()
with (m/f'wrapper-attempt-{i}.log').open('w') as out: p=subprocess.run(cmd,env=env,stdout=out,stderr=subprocess.STDOUT)
(m/f'build-attempt-{i}.exit').write_text(str(p.returncode)+'\n')
r={'attempt':i,'cwd':str(root),'base':'00012666089832a1e3256a490a46a849e9c591ef','command':cmd,'identity':identity,'PHYSPROOF_SESSION_ID':'unset','started_utc':start.isoformat(),'finished_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'elapsed_seconds':round(time.monotonic()-t,3),'exit_code':p.returncode,'source_snapshot':snap.name,'source_sha256':hashlib.sha256(snap.read_bytes()).hexdigest(),'raw_log':log.name,'raw_log_sha256':hashlib.sha256(log.read_bytes()).hexdigest(),'raw_log_bytes':log.stat().st_size}
(m/f'attempt-{i}.json').write_text(json.dumps(r,indent=2)+'\n');print(json.dumps(r))
lines=log.read_text().splitlines()
for k,l in enumerate(lines):
 if ('error: PhysProof/Targets/GridThreeBoxClusterGapObstruction' in l or 'warning: PhysProof/Targets/GridThreeBoxClusterGapObstruction' in l):print('\n'.join(lines[k:k+18]))
print('\n'.join(lines[-5:]));sys.exit(p.returncode)
