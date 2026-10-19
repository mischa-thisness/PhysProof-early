"""Derive six-source snapshot from genuinely regenerated five build without mtime normalization."""
from pathlib import Path
import subprocess,json,hashlib,datetime,os
m=Path(__file__).resolve().parent;five=m/'scratch/five-retirement-source';six=m/'scratch/six-retirement-source';gd=m/'scratch/six-retirement-git'
old='6494125080b1363ca415ee6c3520a56b473b3825';new='ab20d1b3198a6dbb76f1c0d5b0f078787e1acd21'
def run(args,cwd=five):return subprocess.check_output(args,cwd=cwd)
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def inputs(r):
 return {str(p.relative_to(r)):{'sha256':sha(p),'mtime_ns':p.stat().st_mtime_ns} for p in sorted([r/'PhysProof.lean',*(r/'PhysProof').rglob('*.lean'),r/'lakefile.toml',r/'lake-manifest.json',r/'lean-toolchain'])}
assert json.loads((m/'five-fresh-rebuild-after.json').read_text())['passed']
assert json.loads((m/'five-browser02/five-browser-check.json').read_text())['pass']
assert not six.exists() and not gd.exists()
old_inputs=inputs(five)
changed=run(['git','diff','--name-only','-z',old,new]).decode().split('\0');changed=[x for x in changed if x]
# Preserve real input/output metadata by ordinary reflink copying. No touch/utime.
subprocess.run(['cp','-a','--reflink=auto',str(five),str(six)],check=True)
subprocess.run(['cp','-a',str(m/'scratch/five-retirement-git'),str(gd)],check=True)
(six/'.git').write_text('gitdir: '+str(gd)+'\n')
run(['git','config','core.worktree',str(six)],six)
run(['git','update-ref','HEAD',new],six)
run(['git','read-tree',new],six)
# Restore changed tracked bytes and disposable generated reports to exact candidate.
# Equal Lean files are never included in this checkout set.
restore=run(['git','diff','--name-only','-z'],six).decode().split('\0');restore=[x for x in restore if x]
if restore:run(['git','restore','--worktree','--source='+new,'--',*restore],six)
new_inputs=inputs(six)
for rel,v in new_inputs.items():
 expected=run(['git','show',new+':'+rel],six)
 assert v['sha256']==hashlib.sha256(expected).hexdigest(),rel
preserved=[rel for rel in old_inputs if rel in new_inputs and old_inputs[rel]['sha256']==new_inputs[rel]['sha256']]
assert all(old_inputs[rel]==new_inputs[rel] for rel in preserved)
scan='PhysProof/Foundations/Complexity/GapCorrectnessStructureScanChecks'
traces={str(p.relative_to(six)):{'sha256':sha(p),'mtime_ns':p.stat().st_mtime_ns} for p in (six/'.lake/build').rglob('*.trace')}
record=dict(source_commit=new,predecessor_source=old,recorded_utc=datetime.datetime.now(datetime.timezone.utc).isoformat(),snapshot=str(six),private_git=str(gd),changed_tracked_paths=changed,restored_paths=restore,inputs_before=new_inputs,input_count=len(new_inputs),unchanged_inputs_preserved_count=len(preserved),project_trace_before=traces,timestamp_normalization=False,artifact_cache=False,reason='Single genuine incremental six-source build from verified fresh five-source artifacts; parent will copy completed cache and matching real input metadata.')
(m/'six-snapshot-before.json').write_text(json.dumps(record,indent=2)+'\n')
print(json.dumps({k:v for k,v in record.items() if k not in ['inputs_before','project_trace_before','changed_tracked_paths','restored_paths']},indent=2))
