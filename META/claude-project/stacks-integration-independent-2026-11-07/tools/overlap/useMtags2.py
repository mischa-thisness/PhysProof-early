import os, re, sys, json, collections
W=sys.argv[1]; rows=json.load(open(sys.argv[2]))
ident=re.compile(r"[A-Za-z_][\w'.]*")
occ=collections.defaultdict(list)  # token -> [(file,line)]
for dp,dn,fn in os.walk(os.path.join(W,'PhysProof')):
    for f in fn:
        if not f.endswith('.lean') or f.startswith('StacksCore'): continue
        p=os.path.join(dp,f); rel=os.path.relpath(p,W)
        for ln,L in enumerate(open(p,encoding='utf-8',errors='replace'),1):
            for tok in ident.findall(L):
                parts=tok.split('.')
                keys={tok}
                if len(parts)>=2: keys.add('.'.join(parts[-2:]))
                keys.add(parts[-1])
                for k in keys: occ[k].append((rel,ln))
hits={}
for r in rows:
    full=r['full']; parts=full.split('.'); last=parts[-1]
    found=[]
    if len(parts)>=2: found+=occ.get('.'.join(parts[-2:]),[])
    if '_' in last and len(last)>=12: found+=occ.get(last,[])
    if found: hits[(r['tag'],full,r['file'],r['line'])]=sorted(set(found))
for k,v in sorted(hits.items(), key=lambda kv:-len(kv[1])):
    print(k[0], k[1], f'{k[2]}:{k[3]}', len(v), v[:3])
print('distinct tagged decls used:', len(hits), 'tags:', len({k[0] for k in hits}), 'files:', len({f for v in hits.values() for f,_ in v}))
