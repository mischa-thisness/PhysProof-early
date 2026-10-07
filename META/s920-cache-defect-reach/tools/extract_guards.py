#!/usr/bin/env python3
"""Extract every collectAxioms-based guard line from the PhysProof tree, with the namespace
and `open` context at its position, so the Lean probe can resolve each identifier the way
`realizeGlobalConstNoOverloadWithInfo` did at the guard site.

Output TSV columns: file, line, site_module, kind, ident, arg, namespace, opens(;-joined)
"""
import os, re, sys

ROOT = '/home/mischa/projects/PhysProof'
KINDS = ['assert_pure_kernel', 'assert_not_axiom_matching', 'assert_not_axiom',
         'assert_uses_axiom_matching', 'assert_axiom_retired', 'assert_no_sorry']

def strip_comments(src):
    """Replace comments (nested block /- -/ and line --) and string contents' comment markers
    by spaces, preserving newlines and string literals."""
    out = []
    i, n, depth = 0, len(src), 0
    in_str = False
    while i < n:
        c = src[i]
        if depth == 0 and not in_str and c == '"':
            in_str = True; out.append(c); i += 1; continue
        if in_str:
            if c == '\\' and i + 1 < n:
                out.append(src[i:i+2]); i += 2; continue
            if c == '"':
                in_str = False
            out.append(c); i += 1; continue
        if src.startswith('/-', i):
            depth += 1; out.append('  '); i += 2; continue
        if depth > 0 and src.startswith('-/', i):
            depth -= 1; out.append('  '); i += 2; continue
        if depth > 0:
            out.append('\n' if c == '\n' else ' '); i += 1; continue
        if src.startswith('--', i):
            j = src.find('\n', i)
            if j < 0: j = n
            out.append(' ' * (j - i)); i = j; continue
        out.append(c); i += 1
    return ''.join(out)

IDENT = r"[^\s\"()\[\],:]+"
TOK = re.compile(
    r"(?m)^[ \t]*(?:(?P<ns>namespace)\s+(?P<nsname>\S+)"
    r"|(?P<sec>(?:noncomputable\s+)?section)\b(?:[ \t]+(?P<secname>[^\s]+))?"
    r"|(?P<end>end)\b(?:[ \t]+(?P<endname>[^\s]+))?"
    r"|(?P<open>open)\s+(?P<openargs>[^\n]*)"
    r"|(?P<kind>" + "|".join(KINDS) + r")\b\s+(?P<rest>[^\n]*(?:\n[ \t]+[^\n]*)?))")

def module_of(path):
    rel = os.path.relpath(path, ROOT)
    return rel[:-5].replace('/', '.')

def parse(path):
    src = open(path, encoding='utf-8').read()
    s = strip_comments(src)
    scopes = [('root', '', [])]   # (type, ns-full, opens)
    res = []
    for m in TOK.finditer(s):
        line = s.count('\n', 0, m.start()) + 1
        if m.group('ns'):
            cur = scopes[-1][1]
            full = (cur + '.' if cur else '') + m.group('nsname')
            scopes.append(('ns', full, []))
        elif m.group('sec'):
            scopes.append(('sec', scopes[-1][1], []))
        elif m.group('end'):
            if len(scopes) > 1:
                scopes.pop()
        elif m.group('open'):
            args = m.group('openargs')
            if re.search(r"\bin\s*$", args):
                continue   # `open X in` scopes over the next command only
            args = re.sub(r"\(.*?\)|hiding.*|renaming.*", "", args)
            toks = [t for t in args.split() if t not in ('scoped', 'in')]
            scopes[-1][2].extend(toks)
        elif m.group('kind'):
            kind = m.group('kind')
            rest = m.group('rest')
            ns = scopes[-1][1]
            opens = [o for sc in scopes for o in sc[2]]
            if kind == 'assert_axiom_retired':
                mm = re.match(r'\s*"([^"]*)"', rest)
                ident, arg = '', (mm.group(1) if mm else '?')
            else:
                mm = re.match(r"\s*(" + IDENT + r")(?:\s+uses\s+(\"[^\"]*\"|" + IDENT + r"))?", rest)
                if not mm:
                    ident, arg = '?', ''
                else:
                    ident = mm.group(1)
                    arg = (mm.group(2) or '')
            res.append((os.path.relpath(path, ROOT), line, module_of(path), kind, ident, arg, ns,
                        ';'.join(opens)))
    return res

def main():
    files = [os.path.join(ROOT, 'PhysProof.lean')]
    for d, _, fs in os.walk(os.path.join(ROOT, 'PhysProof')):
        for f in fs:
            if f.endswith('.lean'):
                files.append(os.path.join(d, f))
    rows = []
    for f in sorted(files):
        rows.extend(parse(f))
    out = sys.argv[1]
    with open(out, 'w', encoding='utf-8') as fh:
        for r in rows:
            fh.write('\t'.join(str(x) for x in r) + '\n')
    from collections import Counter
    print(len(rows), 'guard lines from', len(files), 'files')
    print(Counter(r[3] for r in rows))

main()
