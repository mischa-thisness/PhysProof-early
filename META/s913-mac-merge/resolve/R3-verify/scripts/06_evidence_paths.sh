#!/usr/bin/env bash
WT=/home/mischa/projects/.physproof-merge-s913
R=$WT/META/s913-mac-merge/resolve/R3
python3 - <<'PY'
import json,glob,os,subprocess
WT='/home/mischa/projects/.physproof-merge-s913'
R=WT+'/META/s913-mac-merge/resolve/R3/records'
paths={}
for f in sorted(glob.glob(R+'/*.json')+glob.glob(R+'/*/*.json')):
    r=json.load(open(f))
    for e in r['evidence']:
        paths.setdefault(e.get('path') or e.get('url'),[]).append(os.path.relpath(f,R))
for p,users in sorted(paths.items()):
    full=os.path.join(WT,p)
    parts=p.split('/'); sym=[]
    cur=WT
    for part in parts:
        cur=os.path.join(cur,part)
        if os.path.islink(cur): sym.append(cur)
    st=subprocess.run(['git','-C',WT,'status','--porcelain','--',p],capture_output=True,text=True).stdout.strip()
    ls=subprocess.run(['git','-C',WT,'ls-files','-s','--',p],capture_output=True,text=True).stdout.strip().replace('\t',' ')
    ign=subprocess.run(['git','-C',WT,'check-ignore','-v','--',p],capture_output=True,text=True).stdout.strip()
    print(f'{p}\n   exists={os.path.isfile(full)} symlinks={sym} status=[{st}] index=[{ls}] ignored=[{ign}] used_by={len(users)}')
PY
echo "== status of META/s913-mac-merge in worktree"
git -C $WT status --porcelain -- META/s913-mac-merge | head -5
git -C $WT check-ignore -v META/s913-mac-merge/MERGE-RECORD.md META/s913-mac-merge/understand2/X1a/incident/main-activity-log-lines.txt; echo "check-ignore exit=$?"
echo "== heartbeats.md status"
git -C $WT status --porcelain -- heartbeats.md JOURNAL/session-912.md JOURNAL/mac-continuation-912-2026-09-28.md JOURNAL/continuity .session-continuity.json
echo "== conflict markers in heartbeats.md?"
grep -c -E '^(<<<<<<<|=======|>>>>>>>)' $WT/heartbeats.md
echo "== Provenance lines in worktree heartbeats.md"
grep -c 'Provenance (merged s917' $WT/heartbeats.md
ls -la $WT/META/s913-mac-merge/MERGE-RECORD.md; 
