"""Compare the non-comment Lean code-token stream of a base file and an edited file.

Tokenizer copied from META/claude-transfer-relabel-2026-10-17/strip_lean.py (nesting-aware
block comments incl. doc comments, line comments, string literals kept), extended with an
insertion check: in INSERT-ONLY mode the edited stream may add tokens but must not delete
or replace any base token, so every pre-existing declaration keeps its code tokens.

Usage: python3 code_token_check.py BASE EDITED [--insert-only]
"""
import difflib
import re
import sys


def strip(src):
    out = []
    i = 0
    n = len(src)
    depth = 0
    while i < n:
        if depth == 0 and src.startswith('--', i):
            j = src.find('\n', i)
            i = n if j < 0 else j
            continue
        if src.startswith('/-', i):
            depth += 1
            i += 2
            continue
        if depth > 0 and src.startswith('-/', i):
            depth -= 1
            i += 2
            continue
        if depth > 0:
            i += 1
            continue
        if src[i] == '"':
            j = i + 1
            while j < n and src[j] != '"':
                if src[j] == '\\':
                    j += 1
                j += 1
            out.append(src[i:j + 1])
            i = j + 1
            continue
        out.append(src[i])
        i += 1
    if depth != 0:
        raise SystemExit(f'UNBALANCED block comments, depth={depth}')
    return re.sub(r'\s+', ' ', ''.join(out)).strip()


a = strip(open(sys.argv[1]).read()).split(' ')
b = strip(open(sys.argv[2]).read()).split(' ')
insert_only = '--insert-only' in sys.argv
if a == b:
    print(f'CODE IDENTICAL ({len(a)} tokens)')
    sys.exit(0)
ops = difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes()
bad = [o for o in ops if o[0] in ('delete', 'replace')]
ins = [o for o in ops if o[0] == 'insert']
print(f'CODE DIFFERS: base {len(a)} tokens, edited {len(b)} tokens; '
      f'{len(ins)} insertion block(s), {len(bad)} delete/replace block(s)')
for tag, i1, i2, j1, j2 in ins:
    print(f'  insert at base token {i1}: {j2 - j1} tokens, starting {" ".join(b[j1:j1 + 8])!r}')
for tag, i1, i2, j1, j2 in bad:
    print(f'  {tag}: base {a[i1:i2][:12]} -> edited {b[j1:j2][:12]}')
if insert_only:
    print('INSERT-ONLY: PASS' if not bad else 'INSERT-ONLY: FAIL')
    sys.exit(0 if not bad else 1)
sys.exit(1)
