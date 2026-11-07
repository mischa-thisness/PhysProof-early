import json, sys, collections
S = sys.argv[1]
recs = [json.loads(l) for f in ('core', 'frontier') for l in open(f'{S}/out/{f}.jsonl')]
tier = lambda r: r['p'].split('/')[0]
T = collections.defaultdict(lambda: [0, 0, 0])
for r in recs:
    t = T[tier(r)]; t[0] += 1; t[1] += r['L']; t[2] += r['B']
print('tier files/lines/bytes', dict(T))
for tn in ('StacksCore', 'StacksFrontier'):
    D = collections.defaultdict(lambda: [0, 0])
    for r in recs:
        if tier(r) != tn: continue
        parts = r['p'].split('/'); d = parts[1] if len(parts) > 2 else '(root files)'
        D[d][0] += 1; D[d][1] += r['L']
    print(tn, sorted(((k, v[0], v[1]) for k, v in D.items()), key=lambda x: -x[2]))
big = sorted(recs, key=lambda r: -r['L'])[:12]
print('largest', [(r['p'], r['L']) for r in big])
Ls = sorted(r['L'] for r in recs if tier(r) == 'StacksFrontier')
n = len(Ls); print('frontier median lines', Ls[n//2], 'p90', Ls[int(n*.9)], 'p99', Ls[int(n*.99)], 'files>5000', sum(1 for x in Ls if x > 5000), 'files>2000', sum(1 for x in Ls if x > 2000))
# second level for AG
D = collections.Counter(); DL = collections.Counter()
for r in recs:
    p = r['p'].split('/')
    if p[0] == 'StacksFrontier' and p[1] == 'AlgebraicGeometry' and len(p) > 3:
        D[p[2]] += 1; DL[p[2]] += r['L']
print('AG sub', [(k, D[k], DL[k]) for k, _ in DL.most_common(15)])
# 'first' line
print('first-line kinds', collections.Counter(('module' if r['first'] == 'module' else r['first'].split()[0] if r['first'] else '<empty>', tier(r)) for r in recs))
# decl counts
DC = collections.defaultdict(collections.Counter)
for r in recs:
    for k, v in r['decls'].items(): DC[tier(r)][k] += v
print('decls', {k: dict(v) for k, v in DC.items()})
# specials
for pre in ('StacksFrontier/MathlibRegistrations', 'StacksFrontier/EgaSgaIndex', 'StacksFrontier/Exercises', 'StacksFrontier/Examples', 'StacksCore/Counterexamples', 'StacksCore/Examples'):
    rs = [r for r in recs if r['p'].startswith(pre + '/')]
    ct = collections.Counter(t[0] for r in rs for t in r['tags'])
    ad = collections.Counter(a[0] for r in rs for a in r['adds'])
    dc = collections.Counter(); [dc.update(r['decls']) for r in rs]
    print(pre, 'files', len(rs), 'lines', sum(r['L'] for r in rs), 'attr', dict(ct), 'adds', dict(ad), 'decls', dict(dc))
