import os, re, sys, collections
roots = {'TNLean': sys.argv[1], 'QICLean': sys.argv[2], 'Gametheory': sys.argv[3]}
start = sys.argv[4]
def path_of(mod):
    top = mod.split('.')[0]
    for base in roots.values():
        p = os.path.join(base, *mod.split('.')) + '.lean'
        if os.path.exists(p): return p
    return None
seen = {}; ext = collections.Counter(); stack=[start]
imp_re = re.compile(r'^\s*(?:public\s+)?(?:meta\s+)?import\s+(.*)$')
while stack:
    m = stack.pop()
    if m in seen: continue
    p = path_of(m)
    if p is None:
        ext[m.split('.')[0]] += 1; seen[m]=None; continue
    seen[m]=p
    for line in open(p, encoding='utf-8'):
        mm = imp_re.match(line)
        if mm:
            for t in mm.group(1).split():
                if t.startswith('--'): break
                stack.append(t)
local = {m:p for m,p in seen.items() if p}
bylib = collections.Counter(); lines = collections.Counter()
for m,p in local.items():
    lib = m.split('.')[0]; bylib[lib]+=1
    lines[lib] += sum(1 for _ in open(p, encoding='utf-8'))
print('modules by lib', dict(bylib)); print('lines by lib', dict(lines)); print('external roots', dict(ext))
if len(sys.argv)>5:
    with open(sys.argv[5],'w') as f:
        for m,p in sorted(local.items()): f.write(f"{m}\t{p}\n")
