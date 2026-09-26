import json,glob,os,collections,datetime
base=os.path.expanduser('~/.claude/projects/-home-mischa-projects-PhysProof/')
for d in sorted(glob.glob(base+'*/subagents/workflows/*/'), key=os.path.getmtime):
    j=d+'journal.jsonl'
    phases=collections.Counter(); labels=[]
    if os.path.exists(j):
        for line in open(j):
            try: e=json.loads(line)
            except: continue
            if e.get('type')=='started':
                phases[e.get('phase')]+=1; labels.append(e.get('label'))
    m=datetime.datetime.fromtimestamp(os.path.getmtime(d)).strftime('%Y-%m-%d')
    print(m, d.replace(base,''), dict(phases), labels[:3])
