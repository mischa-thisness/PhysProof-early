import json, sys, collections
S = sys.argv[1]
recs = [json.loads(l) for f in ('core', 'frontier') for l in open(f'{S}/out/{f}.jsonl')]
tier = lambda r: r['p'].split('/')[0]
isTac = lambda r: '/Tactic/' in r['p']
C = collections.Counter(); ex = collections.defaultdict(list)
for r in recs:
    for k, line, snip in r['trust']:
        key = (tier(r), 'Tactic' if isTac(r) else 'other', k)
        C[key] += 1
        if len(ex[key]) < 6: ex[key].append((r['p'], line, snip))
for k in sorted(C): print(k, C[k])
print('=== examples (non-Tactic) ===')
for k, v in sorted(ex.items()):
    if k[1] == 'other' and k[2] not in ('modifyEnv',): print(k, v)
M = collections.Counter(); mex = collections.defaultdict(list)
for r in recs:
    for kw, line in r['meta']:
        key = (tier(r), 'Tactic' if isTac(r) else 'other', kw)
        M[key] += 1
        if len(mex[key]) < 5: mex[key].append((r['p'], line))
print('=== meta keywords ===')
for k in sorted(M): print(k, M[k], mex[k] if k[1] == 'other' else '')
SO = collections.Counter()
for r in recs:
    for k, v in r['setopt'].items(): SO[(tier(r), k)] += v
print('=== set_option ===')
for k, v in sorted(SO.items(), key=lambda x: -x[1])[:60]: print(k, v)
TU = collections.Counter(); TF = collections.Counter()
for r in recs:
    for k, v in r['tacuse'].items():
        TU[(tier(r), k)] += v; TF[(tier(r), k)] += 1
print('=== custom tactic uses (occurrences, files) ===')
for k in sorted(TU): print(k, TU[k], TF[k])
