from pathlib import Path
import os,sys,subprocess,json,hashlib,datetime,time
root=Path(__file__).resolve().parents[2]
meta=Path(__file__).resolve().parent
label=sys.argv[1]
source=root/'PhysProof/Physics/QFT/FreeField/FockStrongContinuity.lean'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
inputs={str(p.relative_to(root)):sha(p) for p in root.joinpath('PhysProof').rglob('*.lean')}
for p in [root/'lean-toolchain',root/'lakefile.toml',root/'lake-manifest.json']: inputs[str(p.relative_to(root))]=sha(p)
env=os.environ.copy();env.pop('PHYSPROOF_SESSION_ID',None)
env.update(PHYSPROOF_AGENT='Codex Fock strong continuity worker',PHYSPROOF_INVESTIGATION_ID='fock-strong-continuity-2026-10-21',LAKE_NO_EMIT='1')
(meta/(label+'-inputs.json')).write_text(json.dumps(inputs,indent=2)+'\n')
start=datetime.datetime.now(datetime.timezone.utc).isoformat(); t=time.monotonic()
cmd=['bash','scripts/lake-build.sh','PhysProof.Physics.QFT.FreeField.FockStrongContinuity']
with (meta/(label+'.log')).open('w') as out: r=subprocess.run(cmd,cwd=root,env=env,stdout=out,stderr=subprocess.STDOUT)
changes=[f for f,h in inputs.items() if sha(root/f)!=h]
receipt={'command':cmd,'exit_code':r.returncode,'start_utc':start,'seconds':time.monotonic()-t,'source_sha256':sha(source),'input_count':len(inputs),'changed_inputs':changes,'log_sha256':sha(meta/(label+'.log'))}
(meta/(label+'.json')).write_text(json.dumps(receipt,indent=2)+'\n')
print(json.dumps(receipt,indent=2));sys.exit(r.returncode)
