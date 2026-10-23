from pathlib import Path
import datetime,hashlib,json,os,subprocess,sys
root=Path.cwd();m=root/'META/borel-pvm-isometric-compression-2026-10-22'
tag=sys.argv[1]
files=sorted([*root.glob('PhysProof/**/*.lean'),root/'PhysProof.lean',root/'lakefile.toml',root/'lake-manifest.json',root/'lean-toolchain'])
def snap():return {str(p.relative_to(root)):{'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'mtime_ns':p.stat().st_mtime_ns} for p in files}
before=snap();(m/f'{tag}-inputs.json').write_text(json.dumps(before,indent=2)+'\n')
env=os.environ.copy();env.pop('PHYSPROOF_SESSION_ID',None);env.update(PHYSPROOF_AGENT='Codex Borel PVM compression worker',PHYSPROOF_INVESTIGATION_ID='borel-pvm-isometric-compression-2026-10-22',LAKE_NO_EMIT='1',LEAN_NUM_THREADS='4')
cmd=['bash','scripts/lake-build.sh','PhysProof.Analysis.SpectralTheory.BorelPVMIsometricCompression'];start=datetime.datetime.now(datetime.timezone.utc).isoformat()
with (m/f'{tag}.log').open('w') as f:r=subprocess.run(cmd,stdout=f,stderr=subprocess.STDOUT,env=env)
after=snap();log=m/f'{tag}.log'
result={'command':cmd,'source_commit':subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip(),'start_utc':start,'end_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'exit':r.returncode,'inputs':len(before),'changed_inputs':[p for p in before if before[p]!=after[p]],'log_sha256':hashlib.sha256(log.read_bytes()).hexdigest(),'owned_source_sha256':after['PhysProof/Analysis/SpectralTheory/BorelPVMIsometricCompression.lean']['sha256']}
(m/f'{tag}-result.json').write_text(json.dumps(result,indent=2)+'\n');print(json.dumps(result));print(log.read_text()[-14000:]);sys.exit(r.returncode)
