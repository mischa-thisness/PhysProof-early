from pathlib import Path
import datetime,hashlib,json,os,re,subprocess,sys
root=Path.cwd();m=root/'META/scalar-joint-spectral-construction-2026-10-22'
tag=sys.argv[1];targets=sys.argv[2:]
assert targets and not (m/f'{tag}-result.json').exists()
def snap():
 files=sorted([*root.glob('PhysProof/**/*.lean'),root/'PhysProof.lean',root/'lakefile.toml',root/'lake-manifest.json',root/'lean-toolchain'])
 return {str(p.relative_to(root)):{'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'mtime_ns':p.stat().st_mtime_ns} for p in files}
before=snap();(m/f'{tag}-inputs.json').write_text(json.dumps(before,indent=2)+'\n')
env=os.environ.copy();env.pop('PHYSPROOF_SESSION_ID',None)
env.update(PHYSPROOF_AGENT='codex:axiom-retirement',PHYSPROOF_INVESTIGATION_ID='scalar-joint-spectral-construction-2026-10-22',LAKE_NO_EMIT='1')
cmd=['bash','scripts/lake-build.sh',*targets];start=datetime.datetime.now(datetime.timezone.utc).isoformat()
with (m/f'{tag}.log').open('w') as f:r=subprocess.run(cmd,stdout=f,stderr=subprocess.STDOUT,env=env)
after=snap();log=m/f'{tag}.log';text=log.read_text(errors='replace')
jobs=re.findall(r'Build completed successfully \((\d+) jobs\)',text)
result={'command':cmd,'base_commit':subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip(),'start_utc':start,'end_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'exit':r.returncode,'inputs':len(before),'jobs':int(jobs[-1]) if jobs else None,'changed_inputs':[p for p in before if before[p]!=after.get(p)],'added_inputs':list(set(after)-set(before)),'log_sha256':hashlib.sha256(log.read_bytes()).hexdigest(),'owned_sources':{p:v['sha256'] for p,v in after.items() if p in ['PhysProof/Physics/QFT/FreeField/ScalarJointSpectralConstruction.lean','PhysProof/Physics/QFT/FreeField/ScalarField.lean']}}
(m/f'{tag}-result.json').write_text(json.dumps(result,indent=2)+'\n');print(json.dumps(result));print("\n".join(line for line in text.splitlines() if "error:" in line or "Build completed successfully" in line));sys.exit(r.returncode)
