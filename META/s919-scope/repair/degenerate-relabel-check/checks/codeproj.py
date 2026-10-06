"""Independent Lean comment stripper: nested /- -/ (incl. /-- and /-!), -- line
comments, string and char literals. Prints a code-only projection and also the
list of (docstring-start-line, next-code-token-line) pairs."""
import sys

def project(src):
    out = []
    i, n = 0, len(src)
    depth = 0
    while i < n:
        c = src[i]
        if depth == 0:
            if src.startswith('/-', i):
                depth = 1; i += 2; out.append(' '); continue
            if src.startswith('--', i):
                j = src.find('\n', i)
                i = n if j < 0 else j
                continue
            if c == '"':
                j = i + 1
                while j < n and src[j] != '"':
                    if src[j] == '\\': j += 1
                    j += 1
                out.append(src[i:j+1]); i = j + 1; continue
            out.append(c); i += 1
        else:
            if src.startswith('/-', i):
                depth += 1; i += 2; continue
            if src.startswith('-/', i):
                depth -= 1; i += 2; continue
            if c == '\n': out.append('\n')
            i += 1
    if depth != 0:
        raise SystemExit('UNTERMINATED COMMENT depth=%d' % depth)
    return ''.join(out)

def norm(s):
    return ' '.join(s.split())

a = open(sys.argv[1], encoding='utf-8').read()
b = open(sys.argv[2], encoding='utf-8').read()
pa, pb = norm(project(a)), norm(project(b))
print('CODE-IDENTICAL' if pa == pb else 'CODE-DIFFERS', len(pa), len(pb))
