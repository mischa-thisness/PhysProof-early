#!/usr/bin/env python3
"""Independent reproduction of counts finding C-01 (refuter lens).

For each ledger snapshot (HEAD worktree, baseline 45a20ce86) and each list
(mathlibDebtItems, frontierResearchItems):
  (a) run the script's own regex   -> parsed set
  (b) run the suggested-fix regex  -> parsed set
  (c) ground truth: quoted identifier-shaped strings on code (non-comment)
      text between the def line and the first line that is exactly `]`
      (whitespace-tolerant), scanning line by line, NOT via regex over the
      whole file.
Report counts, the end line of each regex match, and set differences.
"""
import re, subprocess, sys

IDENT = re.compile(r"^[\w.']+$")

def extract(block, label):
    code = []
    for line in block.split('\n'):
        i = line.find('--')
        code.append(line[:i] if i >= 0 else line)
    names = set()
    for raw in re.findall(r'"([^"\\]+)"', '\n'.join(code)):
        if IDENT.match(raw) and not raw.endswith('.'):
            names.add(raw)
    return names

def script_regex(content, lst):
    m = re.search(r'def\s+' + lst + r'\s*:\s*List\s+String\s*:?=\s*\[(.*?)\]', content, re.DOTALL)
    if not m:
        return None, None
    end_line = content[:m.end()].count('\n') + 1
    return extract(m.group(1), lst), end_line

def fix_regex(content, lst):
    m = re.search(r'def\s+' + lst + r'\s*:\s*List\s+String\s*:?=\s*\[\n(.*?)^\s*\]\s*$', content, re.S | re.M)
    if not m:
        return None, None
    end_line = content[:m.end()].count('\n') + 1
    return extract(m.group(1), lst), end_line

def ground_truth(content, lst):
    lines = content.split('\n')
    start = None
    for i, l in enumerate(lines):
        if re.match(r'\s*def\s+' + lst + r'\s*:\s*List\s+String', l):
            start = i
            break
    if start is None:
        return None, None, None
    names = set()
    close = None
    for j in range(start + 1, len(lines)):
        l = lines[j]
        if re.match(r'^\s*\]\s*$', l):
            close = j + 1
            break
        i = l.find('--')
        code = l[:i] if i >= 0 else l
        for raw in re.findall(r'"([^"\\]+)"', code):
            if IDENT.match(raw) and not raw.endswith('.'):
                names.add(raw)
    # also: any line that is exactly `]` inside a comment? (would break fix regex)
    return names, start + 1, close

def report(tag, content):
    for lst in ('mathlibDebtItems', 'frontierResearchItems'):
        s, s_end = script_regex(content, lst)
        f, f_end = fix_regex(content, lst)
        g, g_start, g_close = ground_truth(content, lst)
        print(f"[{tag}] {lst}: def@{g_start} close@{g_close} truth={len(g) if g is not None else None}")
        print(f"    script-regex parsed={len(s) if s is not None else None} match-ends-line={s_end}")
        print(f"    fix-regex    parsed={len(f) if f is not None else None} match-ends-line={f_end}")
        if s is not None and g is not None:
            miss = sorted(g - s)
            print(f"    script misses {len(miss)}: {miss[:8]}{' ...' if len(miss) > 8 else ''}")
            extra = sorted(s - g)
            print(f"    script extras {len(extra)}: {extra}")
        if f is not None and g is not None:
            print(f"    fix == truth: {f == g}  (fix-truth={sorted(f-g)}, truth-fix={sorted(g-f)})")
        # count quoted-identifier LINES between def and close (the self-check the fix proposes)
        if g_start and g_close:
            lines = content.split('\n')[g_start:g_close - 1]
            qlines = [l for l in lines if re.match(r'^\s*"[^"]+"\s*,?\s*(--.*)?$', l)]
            print(f"    quoted-string lines between def and `]`: {len(qlines)}")
            # lines that are exactly ] with only whitespace before def-close (inside comments would be caught here)
            bare = [g_start + k + 1 for k, l in enumerate(lines) if re.match(r'^\s*\]\s*$', l)]
            print(f"    bare-`]` lines strictly inside block: {bare}")

head = open('PhysProof/Axioms/MathLibDebt.lean', encoding='utf-8').read()
base = subprocess.run(['git', 'show', '45a20ce86:PhysProof/Axioms/MathLibDebt.lean'], capture_output=True, text=True, check=True).stdout
report('HEAD', head)
report('BASE', base)
# extra: how many `]` chars occur inside -- comments within the HEAD mathlibDebtItems block
lines = head.split('\n')
s = next(i for i, l in enumerate(lines) if 'def mathlibDebtItems' in l)
e = next(j for j in range(s, len(lines)) if re.match(r'^\s*\]\s*$', lines[j]))
cm = [(i + 1, lines[i].strip()[:70]) for i in range(s, e) if '--' in lines[i] and ']' in lines[i][lines[i].find('--'):]]
print(f"HEAD: `]` inside a -- comment within mathlibDebtItems block at lines: {[c[0] for c in cm]}")
for c in cm:
    print("   ", c)
