from pathlib import Path
import sys, subprocess, os, json, hashlib, gzip
from datetime import datetime, timezone
root=Path(__file__).resolve().parents[2]; meta=Path(__file__).resolve().parent
attempt=sys.argv[1]; targets=sys.argv[2:]
files=[p for p in ['PhysProof/Physics/Quantum/FiniteMetrologyEstimator.lean','PhysProof/Validation/MetrologyEstimatorBridge.lean'] if (root/p).exists()]
def hashes(): return {p:hashlib.sha256((root/p).read_bytes()).hexdigest() for p in files}
before=hashes()
for p in files:
 with gzip.open(meta/(attempt+'-'+Path(p).name+'.gz'),'wb') as f:f.write((root/p).read_bytes())
env=os.environ.copy();env.pop('PHYSPROOF_SESSION_ID',None);env.update(PHYSPROOF_AGENT='Codex finite sample metrology worker',PHYSPROOF_INVESTIGATION_ID='metrology-finite-sample-2026-10-17',PHYSPROOF_COORDINATION_ROLE='worker',LAKE_NO_EMIT='1',LAKE_BUILD_LOG=str((meta/(attempt+'.log')).relative_to(root)))
command=['bash','scripts/lake-build.sh']+targets
receipt={'attempt':attempt,'command':command,'source_sha256':before,'started_at':datetime.now(timezone.utc).isoformat()}
(meta/(attempt+'.json')).write_text(json.dumps(receipt,indent=2)+'\n')
with (meta/(attempt+'-console.log')).open('w') as f:r=subprocess.run(command,cwd=root,env=env,stdout=f,stderr=subprocess.STDOUT)
receipt.update(exit=r.returncode,source_after_sha256=hashes(),source_frozen=before==hashes(),finished_at=datetime.now(timezone.utc).isoformat())
(meta/(attempt+'.json')).write_text(json.dumps(receipt,indent=2)+'\n');print(json.dumps({k:receipt[k] for k in ['attempt','exit','source_frozen']}));sys.exit(r.returncode)
