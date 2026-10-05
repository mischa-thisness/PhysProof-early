#!/usr/bin/env python3
"""R3-verify: independent acceptance test of the staged record inputs with the Mac line's own
validator (scripts/session-record.py at 39e63df19), in a scratch tree OUTSIDE every git worktree.
Runs only: session-record.py add / check, build-session-continuity.py (all three read in full
by this verifier; none emits or touches the network)."""
import json, os, shutil, subprocess, sys, hashlib
from pathlib import Path
REPO='/home/mischa/projects/PhysProof'
WT=Path('/home/mischa/projects/.physproof-merge-s913')
R3=WT/'META/s913-mac-merge/resolve/R3'
SCR=Path('/tmp/claude-1000/-home-mischa-projects-PhysProof/56d83e35-9b1e-40dd-9338-9d018650731e/scratchpad/R3-verify')
OUT=WT/'META/s913-mac-merge/resolve/R3-verify/checks/validate'
OUT.mkdir(parents=True,exist_ok=True)
THEIRS2='39e63df19'
def sh(*a,**k): return subprocess.run(a,capture_output=True,text=True,**k)
def fresh(name):
    tree=SCR/name/'tree'
    if (SCR/name).exists(): shutil.rmtree(SCR/name)
    tree.mkdir(parents=True)
    # not inside any git worktree
    r=sh('git','-C',str(tree),'rev-parse','--show-toplevel')
    assert r.returncode!=0, 'scratch is inside a git worktree: '+r.stdout
    # evidence paths cited by the 12 Mac records
    ev=set()
    for line in subprocess.check_output(['git','-C',REPO,'ls-tree','-r','--name-only',THEIRS2,'--','JOURNAL/continuity']).decode().split():
        r=json.loads(subprocess.check_output(['git','-C',REPO,'show',f'{THEIRS2}:{line}']))
        ev|={e['path'] for e in r['evidence'] if 'path' in e}
    paths=['scripts/_session_continuity.py','scripts/session-record.py','scripts/build-session-continuity.py','JOURNAL/continuity','JOURNAL/events']+sorted(ev)
    p1=subprocess.Popen(['git','-C',REPO,'archive',THEIRS2,*paths],stdout=subprocess.PIPE)
    subprocess.check_call(['tar','-x','-C',str(tree)],stdin=p1.stdout); p1.wait(); assert p1.returncode==0
    return tree
def place_evidence(tree, heartbeats_src):
    for rel in ['META/s913-mac-merge/MERGE-RECORD.md','META/s913-mac-merge/understand2/X1a/incident/main-activity-log-lines.txt',
                'PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean','tests/test-emission-identity.py',
                'PhysProof/Targets/ItFromBitBridge.lean','PhysProof/Analysis/UnboundedOperator/BorelSpectralSupport.lean',
                'PhysProof/Analysis/UnboundedOperator/BorelGradeUnbounded.lean']:
        d=tree/rel; d.parent.mkdir(parents=True,exist_ok=True); shutil.copy2(WT/rel,d)
    if heartbeats_src: shutil.copy2(heartbeats_src,tree/'heartbeats.md')
def env(tree):
    e={k:v for k,v in os.environ.items() if not k.startswith('PHYSPROOF_')}
    e['GIT_CEILING_DIRECTORIES']=str(tree.parent); return e
def digest_dir(d): return {p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in sorted(d.glob('*.json'))}
def build(tree,tag):
    out=SCR/(tag+'.session-continuity.json')
    r=sh('python3',str(tree/'scripts/build-session-continuity.py'),'--root',str(tree),'--output',str(out),env=env(tree))
    return r, json.loads(out.read_text())
def run(name, inputs, heartbeats_src, log):
    tree=fresh(name); place_evidence(tree,heartbeats_src)
    before_digest=digest_dir(tree/'JOURNAL/continuity')
    r0,rep0=build(tree,name+'.before')
    log.append(f'## scenario {name}\nbefore: {r0.stdout.strip()} rc={r0.returncode}')
    for p in inputs:
        r=sh('python3',str(tree/'scripts/session-record.py'),'add','--file',str(p),env=env(tree))
        log.append(f'add {p.name}: rc={r.returncode} out={r.stdout.strip().replace(str(tree),"<tree>")} err={r.stderr.strip()}')
    after_digest=digest_dir(tree/'JOURNAL/continuity')
    mac_unchanged=all(after_digest.get(k)==v for k,v in before_digest.items())
    log.append(f'12 Mac record files byte-identical after adds: {mac_unchanged}; files now: {len(after_digest)}')
    r1,rep1=build(tree,name+'.after')
    log.append(f'after: {r1.stdout.strip()} rc={r1.returncode}')
    log.append('warnings after: '+json.dumps(rep1['warnings'],ensure_ascii=False))
    for sid in ('913','916','917'):
        c=sh('python3',str(tree/'scripts/session-record.py'),'check','--session',sid,env=env(tree))
        log.append(f'check --session {sid}: rc={c.returncode} {c.stdout.strip()} {c.stderr.strip()}')
    # effect on Mac rows
    def rows(rep):
        d={}
        for k in ('investigations','followups','decisions'):
            for r in rep[k]: d[r['id']]=r
        for sid,s in rep['sessions'].items(): d['session:'+sid]=s
        return d
    a,b=rows(rep0),rows(rep1)
    for k in a:
        if a[k]!=b.get(k):
            diff={f:(a[k].get(f),b[k].get(f)) for f in set(a[k])|set(b[k]) if a[k].get(f)!=b[k].get(f)}
            log.append(f'MAC ROW CHANGED {k}: {json.dumps(diff,ensure_ascii=False)}')
    for k in b:
        if k not in a:
            r=b[k]
            log.append(f'NEW {k}: kind={r["kind"]} status={r.get("status")} eff={r.get("effective_status")} match={r.get("match_status")} conflict={r.get("conflict")} ev_valid={r.get("evidence_valid")} recorded_at={r.get("recorded_at")} matched_records={r.get("matched_record_ids")} matched_events={r.get("matched_event_ids")}')
    log.append(f'events {len(rep0["events"])} -> {len(rep1["events"])}; sessions {sorted(rep1["sessions"])}')
    # stored form of new records: keys and recorded_at
    return tree,rep0,rep1
if __name__=='__main__':
    log=[]
    staged=R3/'dryrun-2026-10-05/META/s913-mac-merge/continuity-inputs'
    recs=R3/'records'
    # staged inputs byte-identical to records/?
    same=all((staged/p.name).read_bytes()==p.read_bytes() for p in sorted(recs.glob('0*.json')))
    log.append(f'dryrun staged 01-07 byte-identical to records/: {same}')
    default=sorted(recs.glob('0*.input.json'))
    byid=sorted((recs/'alt-event-by-id').glob('*.json')); opt=sorted((recs/'optional').glob('*.json'))
    r1merged=WT/'META/s913-mac-merge/resolve/R1'
    hb=None
    for cand in sorted(r1merged.glob('*heartbeats*merged*')): hb=cand
    log.append(f'heartbeats source for scratch: {hb}')
    run('A-default',default,hb,log)
    run('B-byid',default[:4]+byid,hb,log)
    run('C-default+o1',default+opt,hb,log)
    # D: heartbeats.md as it is in the worktree NOW (conflicted) -> does the tool notice?
    run('D-default-with-conflicted-heartbeats',default,WT/'heartbeats.md',log)
    # E: no heartbeats.md at all
    run('E-default-no-heartbeats',default,None,log)
    # F: reverse order (02 before 01)
    run('F-order-02-first',[default[1],default[0]]+default[2:],hb,log)
    # G: both event sets together (the forbidden combination)
    run('G-both-event-sets',default+byid,hb,log)
    (OUT/'validate.log').write_text('\n'.join(log)+'\n')
    print('\n'.join(log))
