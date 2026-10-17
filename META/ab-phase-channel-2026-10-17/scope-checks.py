"""Read-only source checks on a private copy of precisely the two owned modules."""
from pathlib import Path
import hashlib, json, shutil, subprocess
root=Path(__file__).resolve().parents[2]
meta=Path(__file__).resolve().parent
files=['PhysProof/Physics/Quantum/AharonovBohmPhaseChannel.lean',
       'PhysProof/Validation/QuantumInfo/AharonovBohmPhaseChannelBridge.lean']
gitdir=Path(subprocess.check_output(['git','rev-parse','--absolute-git-dir'],cwd=root,text=True).strip())
scope=gitdir/'ab-phase-channel-scope-check'
for f in files:
    q=scope/f;q.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(root/f,q)
checks=[]
cmd=['bash',str(root/'scripts/dashboard-yaml-lint.sh'),'--summary']
r=subprocess.run(cmd,cwd=scope,capture_output=True,text=True)
(meta/'dashboard-lint.log').write_text(r.stdout+r.stderr)
checks.append({'name':'dashboard-yaml','command':cmd,'cwd':str(scope),'exit':r.returncode,'summary':r.stdout.strip()})
assert r.returncode==0
for name in ['conditional-form','axiom-discharge','exfalso-vacuous']:
    cmd=['python3',str(root/('scripts/detect-'+name+'.py')),'--root',str(scope/'PhysProof'),'--json']
    r=subprocess.run(cmd,cwd=root,capture_output=True,text=True)
    (meta/(name+'.json')).write_text(r.stdout)
    assert r.returncode==0,(name,r.stderr)
    d=json.loads(r.stdout)
    checks.append({'name':name,'command':cmd,'exit':r.returncode,'stats':d.get('stats',{k:d[k] for k in ('total_findings','high_severity') if k in d})})
sources={f:hashlib.sha256((root/f).read_bytes()).hexdigest() for f in files}
for f in files:assert (root/f).read_bytes()==(scope/f).read_bytes()
(meta/'scoped-checks.json').write_text(json.dumps({'source_sha256':sources,'checks':checks},indent=2)+'\n')
print(json.dumps({'sources':sources,'checks':checks},indent=2))
