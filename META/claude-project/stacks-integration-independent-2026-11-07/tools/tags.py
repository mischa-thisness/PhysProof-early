import os, re, sys, json, hashlib
root, out = sys.argv[1], sys.argv[2]
attr_re = re.compile(r'stacks(?:_fixed)?\s+([0-9A-Z]{4})(?:\s+"([^"]*)")?')
decl_re = re.compile(r'^\s*(?:@\[[^\]]*\]\s*)*(?:(?:private|protected|noncomputable|nonrec|partial|unsafe|public|meta)\s+)*(theorem|lemma|def|abbrev|instance|structure|class|inductive|opaque|axiom|example)\b\s*([^\s:({\[]*)')
add_re = re.compile(r'^\s*add_to_stacks\s+([0-9A-Z]{4})(?:\s+"([^"]*)")?\s+(\S+)')
rows = []
for tier in ('StacksCore', 'StacksFrontier'):
    for dp, dn, fn in os.walk(os.path.join(root, tier)):
        for f in sorted(fn):
            if not f.endswith('.lean'): continue
            p = os.path.join(dp, f); rel = os.path.relpath(p, root)
            lines = open(p, encoding='utf-8').read().split('\n')
            i = 0
            while i < len(lines):
                L = lines[i]
                m = add_re.match(L)
                if m:
                    rows.append(dict(tier=tier, kind='add_to_stacks', tag=m.group(1), comment=m.group(2) or '', decl=m.group(3), file=rel, line=i+1))
                    i += 1; continue
                if '@[' in L and 'stacks' in L:
                    # gather attribute block possibly multi-line
                    blk = L; j = i
                    while blk.count('[') > blk.count(']') and j + 1 < len(lines):
                        j += 1; blk += ' ' + lines[j]
                    tags = attr_re.findall(blk)
                    if tags:
                        # find the declaration line
                        k = j; kind = name = None
                        rest = blk.split(']', 1)[1] if ']' in blk else ''
                        dm = decl_re.match(rest) if rest.strip() else None
                        while dm is None and k + 1 < len(lines) and k - j < 12:
                            k += 1; dm = decl_re.match(lines[k])
                        if dm: kind, name = dm.group(1), dm.group(2)
                        for t, c in tags:
                            rows.append(dict(tier=tier, kind=kind or '?', tag=t, comment=c, decl=name or '?', file=rel, line=i+1))
                    i = j + 1; continue
                i += 1
json.dump(rows, open(out, 'w'))
from collections import Counter
print('rows', len(rows))
print('by tier/kind', Counter((r['tier'], r['kind']) for r in rows).most_common(20))
print('distinct tags', len({r['tag'] for r in rows}), 'core', len({r['tag'] for r in rows if r['tier']=='StacksCore'}), 'frontier', len({r['tag'] for r in rows if r['tier']=='StacksFrontier'}))
print('with partial comment', sum(1 for r in rows if r['comment']))
