"""Draw the deterministic faithfulness sample from the tags.py row set.
usage: python3 -I sample.py <tags.json from tools/tags.py> <out.json>
Order: sha256("physproof-2026-11-07|" + tag + "|" + decl); first 24 distinct Frontier tags and
first 8 distinct Core tags among theorem/lemma rows. Reproduces faithfulness-sample.json.
"""
import hashlib, json, sys
rows = json.load(open(sys.argv[1]))
def key(r): return hashlib.sha256(('physproof-2026-11-07|' + r['tag'] + '|' + r['decl']).encode()).hexdigest()
def pick(tier, n):
    cand = sorted([r for r in rows if r['tier'] == tier and r['kind'] in ('theorem', 'lemma')], key=key)
    seen, out = set(), []
    for r in cand:
        if r['tag'] in seen: continue
        seen.add(r['tag']); out.append(r)
        if len(out) == n: break
    return out
json.dump(pick('StacksFrontier', 24) + pick('StacksCore', 8), open(sys.argv[2], 'w'), indent=1)
