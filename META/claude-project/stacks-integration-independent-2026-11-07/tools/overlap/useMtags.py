import os, re, sys, json, collections
W=sys.argv[1]; rows=json.load(open(sys.argv[2]))
texts={}
for dp,dn,fn in os.walk(os.path.join(W,'PhysProof')):
    for f in fn:
        if f.endswith('.lean') and not f.startswith('StacksCore'):
            p=os.path.join(dp,f); texts[os.path.relpath(p,W)]=open(p,encoding='utf-8',errors='replace').read()
hits=collections.defaultdict(list)
seen=set()
for r in rows:
    full=r['full']
    if full in seen: continue
    seen.add(full)
    parts=full.split('.')
    last=parts[-1]
    pats=[]
    if len(parts)>=2: pats.append(re.escape('.'.join(parts[-2:])))
    if '_' in last and len(last)>=12: pats.append(r'(?<![\w.])'+re.escape(last)+r'(?![\w])')
    if not pats: continue
    rx=re.compile('|'.join(pats))
    for f,t in texts.items():
        for m in rx.finditer(t):
            line=t.count('\n',0,m.start())+1
            hits[(r['tag'],full,r['file'])].append((f,line))
for k,v in sorted(hits.items(), key=lambda kv:-len(kv[1])):
    print(k[0], k[1], k[2], len(v), v[:3])
print('distinct tagged decls used:', len(hits), 'tags:', len({k[0] for k in hits}))
