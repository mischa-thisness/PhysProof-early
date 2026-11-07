import os, re, sys, collections
R = sys.argv[1]
n = 0; total = 0; ns = collections.Counter(); physproof_hits = 0; axiom_decl = 0; sorry_tok = 0
ns_re = re.compile(r'^\s*namespace\s+([A-Za-z_][A-Za-z0-9_]*)', re.M)
ax_re = re.compile(r'^\s*(?:private\s+|protected\s+)?axiom\s', re.M)
sorry_re = re.compile(r'\bsorry\b')
for root, dirs, files in os.walk(R):
    dirs[:] = [d for d in dirs if d not in ('.git', '.lake')]
    for f in files:
        if not f.endswith('.lean'): continue
        p = os.path.join(root, f)
        n += 1; total += os.path.getsize(p)
        t = open(p, encoding='utf-8', errors='replace').read()
        for m in ns_re.findall(t): ns[m] += 1
        if 'PhysProof' in t: physproof_hits += 1
        axiom_decl += len(ax_re.findall(t))
        sorry_tok += len(sorry_re.findall(t))
print('lean_files', n, 'apparent_bytes', total)
print('files_mentioning_PhysProof', physproof_hits)
print('axiom_keyword_lines', axiom_decl, 'sorry_word_tokens', sorry_tok)
print('top_namespaces', ns.most_common(15))
