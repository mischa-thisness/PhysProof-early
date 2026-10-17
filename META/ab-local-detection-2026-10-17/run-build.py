"""Owned reproducible wrapper: preserve source for every attempt and the full receipt."""
import os,sys,subprocess,hashlib,json,datetime
from pathlib import Path
root=Path(__file__).resolve().parents[2]
assert Path.cwd()==root
meta=Path(__file__).parent
attempt=sys.argv[1]; full='--full' in sys.argv; preflight='--no-build' in sys.argv
paths=[Path('PhysProof/Physics/Quantum/AharonovBohmLocalMeasurement.lean'),Path('PhysProof/Validation/QuantumInfo/AharonovBohmLocalDetectionBridge.lean')]
cmd=['bash','scripts/lake-build.sh']+(['--no-build'] if preflight else [])+(['PhysProof'] if full else [])+['PhysProof.Physics.Quantum.AharonovBohmLocalMeasurement','PhysProof.Validation.QuantumInfo.AharonovBohmLocalDetectionBridge']
hashes={str(p):hashlib.sha256(p.read_bytes()).hexdigest() for p in paths}
for p in paths:(meta/(attempt+'-'+p.name+'.txt')).write_bytes(p.read_bytes())
rec={'command':cmd,'source_sha256':hashes,'source_frozen':True,'time':datetime.datetime.now(datetime.timezone.utc).isoformat(),'attempt':attempt,'log':attempt+'.log'}
(meta/(attempt+'.json')).write_text(json.dumps(rec,indent=2)+'\n')
e=os.environ.copy();e.pop('PHYSPROOF_SESSION_ID',None);e.update(PHYSPROOF_COORDINATION_ROLE='worker',LAKE_NO_EMIT='1',PHYSPROOF_AGENT='Codex AB local detection worker',PHYSPROOF_INVESTIGATION_ID='ab-local-detection-2026-10-17')
with (meta/(attempt+'.log')).open('w') as log:r=subprocess.run(cmd,env=e,stdout=log,stderr=subprocess.STDOUT)
actual=Path('.last-build-output').read_bytes()
console=(meta/(attempt+'.log')).read_bytes()
if actual != console:
 (meta/(attempt+'.console.log')).write_bytes(console)
 (meta/(attempt+'.log')).write_bytes(actual)
rec['actual_wrapper_log_verified']=True
rec['console_log_sha256']=hashlib.sha256(console).hexdigest()
for suffix in ['exit','target']:
 (meta/(attempt+'.log.'+suffix)).write_bytes(Path('.last-build-output.'+suffix).read_bytes())
rec.update(finished_at=datetime.datetime.now(datetime.timezone.utc).isoformat(),exit=r.returncode,source_frozen=hashes=={str(p):hashlib.sha256(p.read_bytes()).hexdigest() for p in paths},log_sha256=hashlib.sha256((meta/(attempt+'.log')).read_bytes()).hexdigest())
(meta/(attempt+'.json')).write_text(json.dumps(rec,indent=2)+'\n')
if full and not preflight:(meta/'full-build-receipt.json').write_text(json.dumps(rec,indent=2)+'\n')
print(attempt,'exit',r.returncode)
print('\n'.join((meta/(attempt+'.log')).read_text().splitlines()[-40:]))
sys.exit(r.returncode)
