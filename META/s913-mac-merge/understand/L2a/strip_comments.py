#!/usr/bin/env python3
"""Strip Lean comments (nested /- -/ incl. docstrings, and -- line comments) and blank lines."""
import sys
src = open(sys.argv[1]).read()
out = []; i = 0; depth = 0; n = len(src)
while i < n:
    if depth == 0 and src.startswith('--', i):
        j = src.find('\n', i); i = n if j < 0 else j
    elif src.startswith('/-', i):
        depth += 1; i += 2
    elif depth > 0 and src.startswith('-/', i):
        depth -= 1; i += 2
    elif depth > 0:
        if src[i] == '\n': out.append('\n')
        i += 1
    else:
        out.append(src[i]); i += 1
lines = [l.rstrip() for l in ''.join(out).split('\n')]
print('\n'.join(l for l in lines if l.strip()))
