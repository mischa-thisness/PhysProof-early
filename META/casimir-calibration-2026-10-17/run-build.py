"""Owned reproducible wrapper: preserve source for every attempt and the full receipt."""
import os,sys,subprocess,hashlib,json,datetime
from pathlib import Path
root=Path(__file__).resolve().parents[2]
assert Path.cwd()==root
meta=Path(__file__).parent
attempt=sys.argv[1]; full='--full' in sys.argv
paths=[Path('PhysProof/Physics/CondensedMatter/TorsionalCalibration.lean'),Path('PhysProof/Validation/CondensedMatter/CasimirCalibrationBridge.lean')]
cmd=['bash','scripts/lake-build.sh']+(['PhysProof'] if full else [])+['PhysProof.Physics.CondensedMatter.TorsionalCalibration','PhysProof.Validation.CondensedMatter.CasimirCalibrationBridge']
hashes={str(p):hashlib.sha256(p.read_bytes()).hexdigest() for p in paths}
for p in paths:(meta/(attempt+'-'+p.name+'.txt')).write_bytes(p.read_bytes())
rec={'command':cmd,'source_sha256':hashes,'source_frozen':True,'time':datetime.datetime.now(datetime.timezone.utc).isoformat(),'attempt':attempt,'log':attempt+'.log'}
(meta/(attempt+'.json')).write_text(json.dumps(rec,indent=2)+'\n')
e=os.environ.copy();e.pop('PHYSPROOF_SESSION_ID',None);e.update(LAKE_NO_EMIT='1',PHYSPROOF_AGENT='Codex torsional calibration worker',PHYSPROOF_INVESTIGATION_ID='casimir-calibration-2026-10-17')
with (meta/(attempt+'.log')).open('w') as log:r=subprocess.run(cmd,env=e,stdout=log,stderr=subprocess.STDOUT)
rec.update(exit=r.returncode,source_frozen=hashes=={str(p):hashlib.sha256(p.read_bytes()).hexdigest() for p in paths},log_sha256=hashlib.sha256((meta/(attempt+'.log')).read_bytes()).hexdigest())
(meta/(attempt+'.json')).write_text(json.dumps(rec,indent=2)+'\n')
if full:(meta/'full-build-receipt.json').write_text(json.dumps(rec,indent=2)+'\n')
print(attempt,'exit',r.returncode)
print('\n'.join((meta/(attempt+'.log')).read_text().splitlines()[-40:]))
sys.exit(r.returncode)
