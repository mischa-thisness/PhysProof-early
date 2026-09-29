import re, os
root = 'PhysProof'
ret = re.compile(r':\s*(UnboundedOperator\s+\w+|\w+\s*→L\[ℂ\]\s*\w+|BoundedSelfAdjoint\s+\w+|\w+\s*→ₗ\.\[ℂ\]\s*\w+)\s*(:=|where|$)')
decl = re.compile(r'^(noncomputable\s+)?(private\s+)?(protected\s+)?(def|abbrev)\s+([\w.₀-₉ℂℓ\']+)', re.M)
for dp, dn, fns in os.walk(root):
    for fn in fns:
        if not fn.endswith('.lean'): continue
        p = os.path.join(dp, fn)
        src = open(p, encoding='utf-8').read()
        lines = src.split('\n')
        for m in decl.finditer(src):
            start = src[:m.start()].count('\n')
            sig = '\n'.join(lines[start:start+40])
            cut = re.search(r':=|\swhere\b', sig)
            sigc = sig[:cut.end()] if cut else sig
            if ret.search(sigc.replace('\n', ' ')):
                print(f"{p}:{start+1}: {m.group(5)}")
