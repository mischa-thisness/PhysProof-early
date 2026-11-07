import os, sys, re, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lexmask import mask
root = sys.argv[1]
cnt = collections.Counter(); ex = collections.defaultdict(list); n = 0
for dp, dn, fn in os.walk(root):
    for f in fn:
        if not f.endswith('.lean'): continue
        n += 1
        p = os.path.join(dp, f)
        t = open(p, encoding='utf-8', errors='replace').read()
        _, co, _ = mask(t)
        first = next((l.strip() for l in co.split('\n') if l.strip()), '')
        k = 'module' if first == 'module' or first.startswith('module ') else first.split()[0] if first else '<empty>'
        cnt[k] += 1
        if len(ex[k]) < 3: ex[k].append(os.path.relpath(p, root))
print('files', n)
for k, v in cnt.most_common(): print(v, k, ex[k])
