#!/usr/bin/env python3
"""(A) Test corrected fix-regex variants against ground truth on HEAD + baseline,
both lists. (B) Diff per-level stats and per-axiom reasons between
baseline.axiom-stratification.json (45a20ce86) and the working-tree
.axiom-stratification.json; verify the finding's numbers 54->11, 72->111,
1->4, 3.13->3.73, 149->148, and the '44 names' figure."""
import re, json, subprocess, sys
sys.path.insert(0, 'META/s913-land-verify/refute-counts-C-01')
from repro_parse import extract, ground_truth  # noqa

head = open('PhysProof/Axioms/MathLibDebt.lean', encoding='utf-8').read()
base = subprocess.run(['git', 'show', '45a20ce86:PhysProof/Axioms/MathLibDebt.lean'],
                      capture_output=True, text=True, check=True).stdout

VARIANTS = {
    'finding-as-written (\\[\\n ... ^\\s*\\]\\s*$)':
        lambda l: re.compile(r'def\s+' + l + r'\s*:\s*List\s+String\s*:?=\s*\[\n(.*?)^\s*\]\s*$', re.S | re.M),
    'corrected-A (drop the \\n after \\[)':
        lambda l: re.compile(r'def\s+' + l + r'\s*:\s*List\s+String\s*:?=\s*\[(.*?)^\s*\]\s*$', re.S | re.M),
    'corrected-B (strip -- comments first, then original regex)':
        None,
}

def run_variant(name, content, lst):
    if name.startswith('corrected-B'):
        stripped = '\n'.join((ln[:ln.find('--')] if ln.find('--') >= 0 else ln) for ln in content.split('\n'))
        m = re.search(r'def\s+' + lst + r'\s*:\s*List\s+String\s*:?=\s*\[(.*?)\]', stripped, re.S)
    else:
        m = VARIANTS[name](lst).search(content)
    if not m:
        return None
    return extract(m.group(1), lst)

print("== (A) fix-regex variants vs ground truth ==")
for tag, content in (('HEAD', head), ('BASE', base)):
    for lst in ('mathlibDebtItems', 'frontierResearchItems'):
        g, _, _ = ground_truth(content, lst)
        for name in VARIANTS:
            r = run_variant(name, content, lst)
            ok = (r == g) if r is not None else False
            print(f"[{tag}] {lst:22s} {name:60s} parsed={str(len(r) if r is not None else None):>4} == truth({len(g)}): {ok}")

print("\n== (B) stratification JSON diff ==")
b = json.load(open('META/s913-land-verify/counts/baseline.axiom-stratification.json'))
w = json.load(open('.axiom-stratification.json'))
for tag, d in (('baseline(45a20ce86)', b), ('worktree(now)', w)):
    st = d.get('stats', {})
    print(f"[{tag}] generated={d.get('generated')} total={st.get('total_axioms')} by_level={st.get('by_level')} avg={st.get('avg_axiom_level')}")
bn = {a['name']: a for a in b['axioms']}
wn = {a['name']: a for a in w['axioms']}
gone = sorted(set(bn) - set(wn)); new = sorted(set(wn) - set(bn))
print(f"gone={gone} new={new}")
changed = [(n, bn[n]['level'], wn[n]['level'], bn[n]['reason'], wn[n]['reason'])
           for n in sorted(set(bn) & set(wn)) if (bn[n]['level'], bn[n]['reason']) != (wn[n]['level'], wn[n]['reason'])]
print(f"axioms whose (level, reason) changed: {len(changed)}")
from collections import Counter
print("  transitions:", Counter((c[1], c[2]) for c in changed))
print("  old reasons:", Counter(c[3] for c in changed))
print("  new reasons:", Counter(c[4] for c in changed))
lost_debt = [c[0] for c in changed if 'mathlibDebtItems' in c[3]]
print(f"  names that lost the mathlibDebtItems reason: {len(lost_debt)}")
# cross-check with the ledger ground truth: are all of these in the HEAD ledger list?
g_head, _, _ = ground_truth(head, 'mathlibDebtItems')
print(f"  ...of which listed in HEAD ledger mathlibDebtItems: {sum(1 for n in lost_debt if n in g_head)}")
# ledger entries that are NOT live axioms (explains 50 missed vs 44 demoted)
live = set(wn)
print(f"  HEAD ledger entries not present as live axioms: {sorted(n for n in g_head if n not in live)}")
# which reason strings mention mathlibDebtItems in worktree
print("  worktree reasons containing 'mathlibDebtItems':", sum(1 for a in w['axioms'] if 'mathlibDebtItems' in a['reason']))
print("  baseline reasons containing 'mathlibDebtItems':", sum(1 for a in b['axioms'] if 'mathlibDebtItems' in a['reason']))
print("  worktree level-2 reasons:", Counter(a['reason'] for a in w['axioms'] if a['level'] == 2))
