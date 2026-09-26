import json,glob,os,collections,re
base=os.path.expanduser('~/.claude/projects/-home-mischa-projects-PhysProof/')
pat=re.compile(r'900x70|900×70|900 70|art-per-activity|artist|finaliz|explain card|art strip|art loop|adversarial reviewer',re.I)
for d in glob.glob(base+'*/subagents/workflows/*/'):
    ts=[]
    for f in glob.glob(d+'agent-*.jsonl'):
        with open(f) as fh:
            for line in fh:
                m=re.search(r'"timestamp":"(20\d\d-\d\d-\d\dT[\d:]+)',line)
                if m: ts.append(m.group(1)); break
    phases=collections.Counter(); labels=[]
    j=d+'journal.jsonl'
    if os.path.exists(j):
        for line in open(j):
            try: e=json.loads(line)
            except: continue
            if e.get('type')=='started': phases[e.get('phase')]+=1; labels.append(e.get('label'))
    hits=collections.Counter()
    for f in glob.glob(d+'*.jsonl'):
        txt=open(f,errors='ignore').read()
        for h in pat.findall(txt): hits[h.lower()]+=1
    first=min(ts) if ts else 'NA'
    print(first[:16], d.replace(base,'').split('/')[-2], dict(phases), labels[:4], dict(hits))
