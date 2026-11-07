import json, sys, collections, re
S = sys.argv[1]
recs = [json.loads(l) for l in open(f'{S}/out/frontier.jsonl')]
N = len(recs)
untag = set(l.strip() for l in open(f'{S}/out/untagged_files.txt'))
print('frontier files', N)
keys = ['conditional', 'unconditional', 'defer', 'special_case', 'weaker', 'restriction_of_generality', 'case_restriction', 'untagged', 'named_hypothesis', 'not_in_library', 'stronger_hyp']
for k in keys:
    fs = [r for r in recs if r['prose'].get(k)]
    tagged = [r for r in fs if any(t[0] in ('stacks', 'stacks_fixed') for t in r['tags'])]
    print(f'{k:28s} files={len(fs):6d} occ={sum(r["prose"][k] for r in fs):7d} files_with_stacks_attr={len(tagged):6d} attrs_in_them={sum(sum(1 for t in r["tags"] if t[0] in ("stacks","stacks_fixed")) for r in fs)}')
cd = [r for r in recs if r['prose'].get('conditional') or r['prose'].get('defer')]
print('conditional-or-defer files', len(cd), 'with >=1 stacks attr', sum(1 for r in cd if any(t[0] in ('stacks','stacks_fixed') for t in r['tags'])))
anyq = [r for r in recs if any(r['prose'].get(k) for k in ('conditional','defer','special_case','weaker','restriction_of_generality','case_restriction','stronger_hyp'))]
print('any qualifier files', len(anyq), f'{100*len(anyq)/N:.1f}%')
print('explicit untagged-statement files (grep list)', len(untag), 'of which still carry >=1 stacks attr', sum(1 for r in recs if r['p'] in untag and any(t[0] in ('stacks','stacks_fixed') for t in r['tags'])))
# tag comments that self-describe a restriction/condition
pat = {
 'case': re.compile(r'\bcase\b', re.I), 'special case': re.compile(r'special case', re.I),
 'conditional/assuming/under/given': re.compile(r'\bconditional|\bassum|\bunder (?:the )?hypothes|\bgiven\b|\bprovided\b', re.I),
 'weaker/partial': re.compile(r'\bweak|\bpartial', re.I),
 'restricted base (noetherian/affine/field/finite)': re.compile(r'noetherian|affine|over a field|\bfield case|finite type|finite[- ]dimensional|algebraically closed', re.I),
 'one direction/implication': re.compile(r'direction|implies|⇒|→|converse', re.I),
 'part/clause marker': re.compile(r'\bpart|\(\d+\)|\([ivx]+\)|\([a-z]\)|clause|condition', re.I),
}
C = collections.Counter(); tot = 0; ex = collections.defaultdict(list)
for r in recs:
    for t in r['tags']:
        if t[0] not in ('stacks', 'stacks_fixed'): continue
        tot += 1
        c = t[2] or ''
        for k, p in pat.items():
            if p.search(c):
                C[k] += 1
                if len(ex[k]) < 3 and len(c) < 160: ex[k].append((r['p'], t[3], t[1], c))
print('frontier stacks attrs', tot, 'no comment', sum(1 for r in recs for t in r['tags'] if t[0] in ('stacks','stacks_fixed') and not t[2]))
for k, v in C.most_common(): print(f'  {k}: {v}  e.g. {ex[k][:2]}')
