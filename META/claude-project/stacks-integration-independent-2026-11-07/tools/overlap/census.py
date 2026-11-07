import os, re, sys, json, collections
W = sys.argv[1]
root = os.path.join(W, 'PhysProof')
files = []
for dp, dn, fn in os.walk(root):
    for f in fn:
        if f.endswith('.lean') and not f.startswith('StacksCore'):
            files.append(os.path.join(dp, f))
imp_re = re.compile(r'^\s*(?:public\s+)?(?:meta\s+)?import\s+(.*)$')
imports = {}
for p in files:
    mods = []
    with open(p, encoding='utf-8', errors='replace') as fh:
        in_block = False
        for line in fh:
            s = line.strip()
            # stop at first non-import, non-comment, non-blank line after header
            if s.startswith('/-'):
                in_block = True
            if in_block:
                if '-/' in s: in_block = False
                continue
            if s == '' or s.startswith('--'):
                continue
            if s.startswith('module'):
                continue
            m = imp_re.match(line)
            if m:
                mods += m.group(1).split('--')[0].split()
                continue
            if s.startswith('prelude'): continue
            break
    imports[os.path.relpath(p, W)] = mods
prefixes = ['Mathlib.AlgebraicGeometry','Mathlib.CategoryTheory.Sites','Mathlib.CategoryTheory.Sheaf','Mathlib.CategoryTheory.Abelian','Mathlib.CategoryTheory.Monoidal','Mathlib.CategoryTheory.Limits','Mathlib.CategoryTheory','Mathlib.Topology.Sheaves','Mathlib.Algebra.Homology','Mathlib.Algebra.Category','Mathlib.RingTheory','Mathlib.RepresentationTheory','Mathlib.FieldTheory','Mathlib.NumberTheory','Mathlib.GroupTheory','Mathlib.LinearAlgebra','Mathlib.Algebra.Module','Mathlib.Algebra.Lie','Mathlib.Geometry.Manifold','Mathlib.Analysis','Mathlib.MeasureTheory','Mathlib.Probability','Mathlib.Topology']
res = {}
for pre in prefixes:
    hit = [f for f, ms in imports.items() if any(m == pre or m.startswith(pre + '.') for m in ms)]
    res[pre] = hit
# CategoryTheory other
ct_sub = ['Sites','Sheaf','Abelian','Monoidal','Limits']
other = [f for f, ms in imports.items() if any(m.startswith('Mathlib.CategoryTheory.') and m.split('.')[2] not in ct_sub for m in ms)]
res['Mathlib.CategoryTheory(other)'] = other
anyM = [f for f, ms in imports.items() if any(m == 'Mathlib' or m.startswith('Mathlib.') for m in ms)]
wholeM = [f for f, ms in imports.items() if 'Mathlib' in ms]
print('total', len(files), 'importing any Mathlib', len(anyM), 'import Mathlib (whole)', len(wholeM))
for k, v in res.items():
    print(f'{k:40s} {len(v)}')
json.dump({'total': len(files), 'res': res, 'imports': imports}, open(sys.argv[2], 'w'), indent=1)
