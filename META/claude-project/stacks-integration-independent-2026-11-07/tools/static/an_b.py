import json, sys, collections, re
S = sys.argv[1]
recs = [json.loads(l) for f in ('core', 'frontier') for l in open(f'{S}/out/{f}.jsonl')]
ml = [json.loads(l) for l in open(f'{S}/out/mathlib.jsonl')]
tier = lambda r: r['p'].split('/')[0]
Mnames = set(n for r in ml for n in r['names'])
Rnames = set(n for r in recs for n in r['names'])
Mlast = collections.Counter(n.rsplit('.', 1)[-1] for n in Mnames)
Rlast = collections.Counter(n.rsplit('.', 1)[-1] for n in Rnames)
print('name index sizes M', len(Mnames), 'R', len(Rnames))
rows = collections.Counter(); loose = 0
tagset = collections.defaultdict(set)   # (tier, source) -> set
withc = collections.Counter(); comments = collections.Counter()
validtag = re.compile(r'^[0-9A-Z]{4}$')
bad = []
declkinds = collections.Counter()
for r in recs:
    t = tier(r); loose += r['loose']
    for k, tag, c, line, dk, dn, mode in r['tags']:
        rows[(t, k, mode)] += 1
        if k in ('stacks', 'stacks_fixed'):
            if not validtag.match(tag): bad.append((r['p'], line, tag))
            tagset[(t, 'attr')].add(tag)
            declkinds[(t, dk)] += 1
            if c: withc[(t, 'attr')] += 1; comments[c] += 1
    for k, tag, c, tgt, line in r['adds']:
        rows[(t, 'add_to_' + k, 'cmd')] += 1
        if k == 'stacks':
            tagset[(t, 'add')].add(tag)
            if c: withc[(t, 'add')] += 1
print('rows', sorted(rows.items()))
print('total stacks rows', sum(v for (t, k, m), v in rows.items() if k in ('stacks', 'stacks_fixed', 'add_to_stacks')))
print('loose(unparsed) attr entries', loose, 'invalid tags', len(bad), bad[:5])
print('declkinds', declkinds.most_common())
for t in ('StacksCore', 'StacksFrontier'):
    a, d = tagset[(t, 'attr')], tagset[(t, 'add')]
    print(t, 'distinct attr', len(a), 'add', len(d), 'union', len(a | d), 'add-only', len(d - a))
allA = tagset[('StacksCore', 'attr')] | tagset[('StacksFrontier', 'attr')]
allD = tagset[('StacksCore', 'add')] | tagset[('StacksFrontier', 'add')]
U = allA | allD
C = tagset[('StacksCore', 'attr')] | tagset[('StacksCore', 'add')]
F = tagset[('StacksFrontier', 'attr')] | tagset[('StacksFrontier', 'add')]
print('ALL distinct', len(U), 'attr', len(allA), 'add', len(allD), 'add-only (no attribute anywhere)', len(allD - allA), 'core', len(C), 'frontier', len(F), 'frontier-only', len(F - C), 'core-only', len(C - F), 'both', len(C & F))
print('rows with comment', dict(withc))
# Mathlib's own tags
Mtags = set(tag for r in ml for k, tag, c, line, dk, dn, mode in r['tags'] if k == 'stacks')
print('mathlib @[stacks] distinct', len(Mtags), 'overlap with R union', len(Mtags & U), 'Mathlib tags not mentioned in R', len(Mtags - U))
# classify add_to_stacks targets
cls = collections.Counter(); ex = collections.defaultdict(list)
for r in recs:
    t = tier(r)
    for k, tag, c, tgt, line in r['adds']:
        if k != 'stacks': continue
        n = tgt.lstrip('@').replace('_root_.', '')
        inM, inR = n in Mnames, n in Rnames
        if inM and not inR: c2 = 'mathlib'
        elif inR and not inM: c2 = 'stacks'
        elif inR and inM: c2 = 'both'
        else:
            last = n.rsplit('.', 1)[-1]
            c2 = 'unresolved:' + ('lastM' if Mlast[last] and not Rlast[last] else 'lastR' if Rlast[last] and not Mlast[last] else 'lastBoth' if Mlast[last] else 'none')
        cls[(t, c2)] += 1
        if len(ex[(t, c2)]) < 4: ex[(t, c2)].append((r['p'], line, tag, n))
print('add_to_stacks target classes', sorted(cls.items()))
for k, v in ex.items():
    if k[1] != 'mathlib': print(k, v)
# tags whose only carriers are add_to_stacks on Mathlib-resolved targets
addM = set(); addOther = set()
for r in recs:
    for k, tag, c, tgt, line in r['adds']:
        if k != 'stacks': continue
        n = tgt.lstrip('@').replace('_root_.', '')
        (addM if (n in Mnames and n not in Rnames) else addOther).add(tag)
print('tags only via add_to_stacks:', len(allD - allA), 'of which every add target resolves to Mathlib only', len((allD - allA) & (addM - addOther)), 'mixed/unresolved', len((allD - allA) - (addM - addOther)))
# where are add_to_stacks rows
loc = collections.Counter()
for r in recs:
    for a in r['adds']:
        if a[0] == 'stacks': loc['/'.join(r['p'].split('/')[:2])] += 1
print('add_to_stacks locations', loc.most_common(10))
# comment classification
cat = collections.Counter()
pats = [('part/clause', r'\bpart\b|^\(?[ivx]+\)|\(\d+\)|\(\w\)|clause|item|direction|⇒|→|implication|converse|forward|backward|one direction|if direction|only if'),
        ('special/restricted', r'special case|case\b|affine|noetherian|field|finite|local|reduced|smooth|quasi-compact|separated|over a|when |if '),
        ('weaker/conditional', r'weak|conditional|assum|under |given |hypothes|provided'),
        ('definition', r'defin|construction|structure|data'),]
for c, v in comments.items():
    lc = c.lower(); hit = 'other'
    for name, p in pats:
        if re.search(p, lc): hit = name; break
    cat[hit] += v
print('attr comment categories (first match wins)', cat.most_common())
print('top comments', comments.most_common(25))
json.dump({'U': sorted(U), 'C': sorted(C), 'F': sorted(F), 'addonly': sorted(allD - allA)}, open(f'{S}/out/tagsets.json', 'w'))
