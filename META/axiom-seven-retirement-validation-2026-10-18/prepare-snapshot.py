"""Prepare a private seven-source snapshot from actual completed six-build metadata."""
from pathlib import Path
import argparse,datetime,hashlib,json,subprocess
m=Path(__file__).resolve().parent
prior=Path('/home/mischa/.codex/worktrees/axiom-cohort-validation/PhysProof/META/axiom-cohort-validation-2026-10-18')
oldroot=prior/'scratch/six-retirement-source'
r=m/'scratch/seven-retirement-source';gd=m/'scratch/seven-retirement-git'
old='ab20d1b3198a6dbb76f1c0d5b0f078787e1acd21'
def run(args,cwd):return subprocess.check_output(args,cwd=cwd)
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def inputs(root):
 return {str(p.relative_to(root)):{'sha256':sha(p),'mtime_ns':p.stat().st_mtime_ns} for p in sorted([root/'PhysProof.lean',*(root/'PhysProof').rglob('*.lean'),root/'lakefile.toml',root/'lake-manifest.json',root/'lean-toolchain'])}
def now():return datetime.datetime.now(datetime.timezone.utc).isoformat()
ap=argparse.ArgumentParser();ap.add_argument('--seed',action='store_true');ap.add_argument('--freeze');a=ap.parse_args()
if a.seed:
 assert not r.exists() and not gd.exists()
 assert not (oldroot/'.env').exists() and not (oldroot/'.lake').is_symlink()
 rec=json.loads((prior/'six-full-build01-result.json').read_text());lineage=json.loads((prior/'six-build-lineage.json').read_text())
 assert rec['revision']==old and rec['exit_code']==0 and rec['jobs']==9182 and lineage['passed']
 assert sha(prior/'six-full-build01.log')==rec['log_sha256']
 old_inputs=inputs(oldroot);assert len(old_inputs)==868
 assert {k:v['sha256'] for k,v in old_inputs.items()}==rec['inputs']
 before=json.loads((prior/'six-snapshot-before.json').read_text())['inputs_before']
 assert old_inputs==before
 (m/'scratch').mkdir(exist_ok=True)
 subprocess.run(['cp','-a','--reflink=auto',str(oldroot),str(r)],check=True)
 subprocess.run(['cp','-a','--reflink=auto',str(prior/'scratch/six-retirement-git'),str(gd)],check=True)
 (r/'.git').write_text('gitdir: '+str(gd)+'\n')
 run(['git','config','core.worktree',str(r)],r)
 assert inputs(r)==old_inputs
 record=dict(recorded_utc=now(),predecessor_source=old,predecessor_snapshot=str(oldroot),snapshot=str(r),private_git=str(gd),predecessor_build_log_sha256=rec['log_sha256'],inputs=old_inputs,source_input_count=868,timestamp_normalization=False,copy_method='cp -a --reflink=auto preserves actual source/artifact metadata',seventh_source_pending=True)
 (m/'seed-lineage.json').write_text(json.dumps(record,indent=2)+'\n')
 print(json.dumps({k:v for k,v in record.items() if k!='inputs'},indent=2))
if a.freeze:
 seed=json.loads((m/'seed-lineage.json').read_text());new=a.freeze
 assert len(new)==40 and run(['git','rev-parse',new],r).decode().strip()==new
 assert not (m/'snapshot-before.json').exists()
 changed=run(['git','diff','--name-only','-z',old,new],r).decode().split('\0');changed=[x for x in changed if x]
 run(['git','update-ref','HEAD',new],r);run(['git','read-tree',new],r)
 restore=run(['git','diff','--name-only','-z'],r).decode().split('\0');restore=[x for x in restore if x]
 if restore:run(['git','restore','--worktree','--source='+new,'--',*restore],r)
 current=inputs(r)
 for rel,v in current.items():assert v['sha256']==hashlib.sha256(run(['git','show',new+':'+rel],r)).hexdigest(),rel
 preserved=[rel for rel,v in current.items() if rel in seed['inputs'] and seed['inputs'][rel]['sha256']==v['sha256']]
 assert all(current[rel]==seed['inputs'][rel] for rel in preserved)
 traces={str(p.relative_to(r)):{'sha256':sha(p),'mtime_ns':p.stat().st_mtime_ns} for p in (r/'.lake/build').rglob('*.trace')}
 rec=dict(source_commit=new,predecessor_source=old,recorded_utc=now(),snapshot=str(r),private_git=str(gd),changed_tracked_paths=changed,restored_paths=restore,inputs_before=current,input_count=len(current),unchanged_inputs_preserved_count=len(preserved),project_trace_before=traces,timestamp_normalization=False,artifact_cache=False)
 (m/'snapshot-before.json').write_text(json.dumps(rec,indent=2)+'\n')
 print(json.dumps({k:v for k,v in rec.items() if k not in ['inputs_before','project_trace_before','changed_tracked_paths','restored_paths']},indent=2))
