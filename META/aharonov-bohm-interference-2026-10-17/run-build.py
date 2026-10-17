#!/usr/bin/env python3
import pathlib,subprocess,os,hashlib,json,sys,datetime
root=pathlib.Path(__file__).resolve().parents[2];meta=pathlib.Path(__file__).resolve().parent
label=sys.argv[1];targets=sys.argv[2:] or ['PhysProof.Physics.Quantum.AharonovBohmInterference']
paths=['PhysProof/Physics/Quantum/AharonovBohmInterference.lean','PhysProof/Validation/QuantumInfo/AharonovBohmInterferenceBridge.lean'];paths=[p for p in paths if (root/p).exists()]
hashes={p:hashlib.sha256((root/p).read_bytes()).hexdigest() for p in paths}
for p in paths:(meta/(label+'-'+pathlib.Path(p).name+'.txt')).write_bytes((root/p).read_bytes())
cmd=['bash','scripts/lake-build.sh']+targets
env=os.environ.copy();env.pop('PHYSPROOF_SESSION_ID',None);env.update(PHYSPROOF_AGENT='Codex Aharonov Bohm interference worker',PHYSPROOF_INVESTIGATION_ID='aharonov-bohm-interference-2026-10-17',PHYSPROOF_COORDINATION_ROLE='worker',LAKE_NO_EMIT='1',LAKE_QUIET='1')
with (meta/(label+'.log')).open('w') as out:r=subprocess.run(cmd,cwd=root,env=env,stdout=out,stderr=subprocess.STDOUT)
receipt={'command':cmd,'exit':r.returncode,'source_sha256':hashes,'source_frozen':hashes=={p:hashlib.sha256((root/p).read_bytes()).hexdigest() for p in paths},'time':datetime.datetime.now(datetime.timezone.utc).isoformat()}
(meta/(label+'.json')).write_text(json.dumps(receipt,indent=2)+'\n')
print(json.dumps(receipt));print('\n'.join((meta/(label+'.log')).read_text().splitlines()[-60:]));sys.exit(r.returncode)
