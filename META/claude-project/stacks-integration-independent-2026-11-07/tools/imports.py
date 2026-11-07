import os, re, sys, json
root = sys.argv[1]; lib = sys.argv[2]; out = sys.argv[3]
imp_re = re.compile(r'^\s*(?:public\s+)?(?:meta\s+)?import\s+(?:all\s+)?([A-Za-z0-9_.«»\']+)')
mods = {}
for dp, dn, fn in os.walk(os.path.join(root, lib)):
    for f in fn:
        if f.endswith('.lean'):
            p = os.path.join(dp, f)
            mod = os.path.relpath(p, root)[:-5].replace(os.sep, '.')
            imps = []
            with open(p, encoding='utf-8') as fh:
                in_block = False
                for line in fh:
                    s = line.strip()
                    if in_block:
                        if '-/' in s: in_block = False
                        continue
                    if s.startswith('/-'):
                        if '-/' not in s[2:]: in_block = True
                        continue
                    if s == '' or s.startswith('--') or s == 'module' or s.startswith('prelude'):
                        continue
                    m = imp_re.match(line)
                    if m: imps.append(m.group(1)); continue
                    break
            mods[mod] = imps
top = os.path.join(root, lib + '.lean')
json.dump(mods, open(out, 'w'), indent=0)
ext = {}
for m, imps in mods.items():
    for i in imps:
        if not i.startswith(lib + '.'):
            ext[i.split('.')[0]] = ext.get(i.split('.')[0], 0) + 1
print(len(mods), 'modules;', 'external import roots:', ext)
