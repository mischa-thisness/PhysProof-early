"""Check that EDITED differs from ORIGINAL only by the identifier renames in RENAMES.json
plus `@[deprecated NEW (since := ...)] alias OLD := NEW` declarations, ignoring comments.
Usage: python3 check_renames.py RENAMES.json ORIGINAL EDITED"""
import json, re, sys
sys.path.insert(0, __import__('os').path.dirname(__file__))

def strip(src):
    out = []; i = 0; n = len(src); depth = 0
    while i < n:
        if depth == 0 and src.startswith('--', i):
            j = src.find('\n', i); i = n if j < 0 else j; continue
        if src.startswith('/-', i):
            depth += 1; i += 2; continue
        if depth > 0 and src.startswith('-/', i):
            depth -= 1; i += 2; continue
        if depth > 0:
            i += 1; continue
        if src[i] == '"':
            j = i + 1
            while j < n and src[j] != '"':
                if src[j] == '\\': j += 1
                j += 1
            out.append(src[i:j + 1]); i = j + 1; continue
        out.append(src[i]); i += 1
    if depth != 0:
        raise SystemExit(f'UNBALANCED block comments, depth={depth}')
    return re.sub(r'\s+', ' ', ''.join(out)).strip()

m = json.load(open(sys.argv[1]))
orig = strip(open(sys.argv[2]).read())
new = strip(open(sys.argv[3]).read())
pat = re.compile(r"(?<![A-Za-z0-9_'.])(" + "|".join(sorted(map(re.escape, m), key=len, reverse=True)) + r")(?![A-Za-z0-9_'])")
expected = pat.sub(lambda mo: m[mo.group(1)], orig)
aliases = re.findall(r'@\[deprecated (\S+) \(since := "[0-9-]+"\)\] alias (\S+) := (\S+) ', new + ' ')
for tgt, old, new_name in aliases:
    if m.get(old) != new_name or tgt != new_name:
        raise SystemExit(f'BAD ALIAS {old} -> {new_name} (target {tgt})')
new_wo = re.sub(r'@\[deprecated \S+ \(since := "[0-9-]+"\)\] alias \S+ := \S+ ?', '', new + ' ').strip()
new_wo = re.sub(r'\s+', ' ', new_wo)
print('ONLY RENAMES AND ALIASES' if new_wo == expected else 'OTHER CODE CHANGED', f'({len(aliases)} aliases)')
if new_wo != expected:
    a, b = expected.split(' '), new_wo.split(' ')
    for k, (x, y) in enumerate(zip(a, b)):
        if x != y:
            print('first diff token', k, repr(x), repr(y)); break
