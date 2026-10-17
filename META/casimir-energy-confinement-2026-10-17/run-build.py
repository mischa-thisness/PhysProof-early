#!/usr/bin/env python3
"""Capture a frozen-source wrapper attempt; root grants resource slots separately."""
import argparse,hashlib,json,os,subprocess
from pathlib import Path
p=argparse.ArgumentParser();p.add_argument('attempt');p.add_argument('--full',action='store_true');p.add_argument('--preflight',action='store_true');a=p.parse_args();assert not a.preflight or a.full
m=Path(__file__).resolve().parent;root=m.parent.parent;os.chdir(root)
ps=['PhysProof/Physics/CondensedMatter/TorsionalEnergy.lean','PhysProof/Validation/CondensedMatter/CasimirEnergyBridge.lean']
def hashes():return {p:hashlib.sha256(Path(p).read_bytes()).hexdigest() for p in ps}
before=hashes()
assert not (m/(a.attempt+'.log')).exists(),'attempt is create-only'
for p in ps:(m/(a.attempt+'-'+Path(p).name+'.txt')).write_bytes(Path(p).read_bytes())
(m/(a.attempt+'-before.json')).write_text(json.dumps(before,indent=2)+'\n')
e=os.environ.copy();e.pop('PHYSPROOF_SESSION_ID',None)
e.update(PHYSPROOF_AGENT='Codex Casimir energy confinement worker',PHYSPROOF_INVESTIGATION_ID='casimir-energy-confinement-2026-10-17',PHYSPROOF_COORDINATION_ROLE='worker',LAKE_NO_EMIT='1',LAKE_BUILD_LOG=str(m/(a.attempt+'.log')))
cmd=['bash','scripts/lake-build.sh']+(['--no-build'] if a.preflight else [])+(['PhysProof'] if a.full else [])+[p[:-5].replace('/','.') for p in ps]
with (m/(a.attempt+'.console')).open('w') as f:r=subprocess.run(cmd,env=e,stdout=f,stderr=subprocess.STDOUT)
after=hashes();log=m/(a.attempt+'.log')
receipt={'attempt':a.attempt,'command':cmd,'exit_code':r.returncode,'log':log.name,'log_sha256':hashlib.sha256(log.read_bytes()).hexdigest(),'source_sha256':before,'source_before_sha256':before,'source_after_sha256':after,'source_frozen':before==after}
(m/(a.attempt+'-receipt.json')).write_text(json.dumps(receipt,indent=2)+'\n')
print(json.dumps(receipt,indent=2));raise SystemExit(r.returncode)
