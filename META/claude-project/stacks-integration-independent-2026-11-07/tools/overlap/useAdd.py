import os, re, sys, json, collections
W=sys.argv[1]; rows=json.load(open(sys.argv[2]))
ident=re.compile(r"[A-Za-z_][\w'.]*")
occ=collections.defaultdict(set)
for dp,dn,fn in os.walk(os.path.join(W,'PhysProof')):
    for f in fn:
        if not f.endswith('.lean') or f.startswith('StacksCore'): continue
        p=os.path.join(dp,f); rel=os.path.relpath(p,W)
        for ln,L in enumerate(open(p,encoding='utf-8',errors='replace'),1):
            if L.lstrip().startswith('--'): continue
            for tok in ident.findall(L):
                parts=tok.split('.')
                keys={tok}
                for i in range(len(parts)-1): keys.add('.'.join(parts[i:]))
                for k in keys: occ[k].add((rel,ln))
add=[r for r in rows if r['kind']=='add_to_stacks' and r['decl'] not in ('?',) and not r['decl'].startswith('"')]
print('add_to_stacks rows with decl name', len(add), 'core', sum(r['tier']=='StacksCore' for r in add))
hits=collections.defaultdict(set); tagof=collections.defaultdict(set)
for r in add:
    d=r['decl']
    if '.' not in d and len(d)<10: continue
    found=occ.get(d,set())
    if found:
        hits[(d,r['tier'])]|=found; tagof[(d,r['tier'])].add(r['tag'])
bad={"Derivation","Specializes","Associated"}
hits={k:v for k,v in hits.items() if k[0] not in bad}
for k,v in sorted(hits.items(), key=lambda kv:(kv[0][1],-len(kv[1]))):
    print(k[1], ','.join(sorted(tagof[k])), k[0], len(v), sorted(v)[:2])
print('decls used', len(hits), 'files', len({f for v in hits.values() for f,_ in v}))
