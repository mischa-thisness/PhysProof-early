#!/usr/bin/env python3
"""File-level resolution ledger for the three-parent merge.

For every tracked path that differs between any two of BASE / OURS / THEIRS2 /
CODEX, classify the merged (index) content of the merge worktree:

  one-sided-mac     OURS == BASE, merged == THEIRS2
  one-sided-main    THEIRS2 == BASE, merged == OURS
  codex             merged == CODEX blob (and differs from OURS and THEIRS2)
  kept-main         both sides changed (or only the Mac did), merged == OURS
  kept-mac          both sides changed, merged == THEIRS2
  hand              merged differs from OURS, THEIRS2 and CODEX
  absent            path not in the merged index

Everything except the two one-sided classes needs a stated reason; reasons are
read from REASONS.tsv (path-prefix<TAB>reason).  Unexplained rows are printed
and make the script exit 1.  Reads the INDEX of the worktree (what will be
committed), not the working files.
"""
import pathlib, subprocess, sys

WT = '/home/mischa/projects/.physproof-merge-s913'
REFS = {'BASE': '93871365e', 'OURS': 'fa82c1040', 'THEIRS2': '39e63df19', 'CODEX': 'd9a7e1e9b',
        'CBASE': 'b5dbc9c23'}  # CBASE: the Mac commit the CODEX branch forked from
HERE = pathlib.Path(__file__).resolve().parent


def git(*a):
    return subprocess.run(['git', '-C', WT, *a], capture_output=True, text=True, check=True).stdout


def tree(ref):
    out = {}
    for line in git('ls-tree', '-r', ref).splitlines():
        meta, path = line.split('\t', 1)
        out[path] = meta.split()[2]
    return out


def index():
    out = {}
    for line in git('ls-files', '-s').splitlines():
        meta, path = line.split('\t', 1)
        mode, sha, stage = meta.split()
        if stage != '0':
            out[path] = 'UNMERGED'
        else:
            out.setdefault(path, sha)
    return out

T = {k: tree(v) for k, v in REFS.items()}
M = index()
paths = set()
for x, y in (('BASE', 'OURS'), ('BASE', 'THEIRS2'), ('CBASE', 'CODEX')):
    a, b = T[x], T[y]
    paths |= {p for p in set(a) | set(b) if a.get(p) != b.get(p)}
paths |= {p for p in M if M[p] != T['OURS'].get(p)}
reasons = []
rf = HERE / 'REASONS.tsv'
if rf.exists():
    for line in rf.read_text().splitlines():
        if line.strip() and not line.startswith('#'):
            pre, why = line.split('\t', 1)
            reasons.append((pre, why))


def reason(p):
    best = None
    for pre, why in reasons:
        if p == pre or p.startswith(pre):
            if best is None or len(pre) > len(best[0]):
                best = (pre, why)
    return best[1] if best else ''

rows, unexplained, counts = [], [], {}
for p in sorted(paths):
    b, o, t, c, m = (T['BASE'].get(p), T['OURS'].get(p), T['THEIRS2'].get(p), T['CODEX'].get(p), M.get(p))
    if m is None:
        cls = 'absent'
    elif m == 'UNMERGED':
        cls = 'UNMERGED'
    elif m == o and t == b:
        cls = 'one-sided-main'
    elif m == t and o == b:
        cls = 'one-sided-mac'
    elif m == o:
        cls = 'kept-main'
    elif m == t:
        cls = 'kept-mac'
    elif m == c:
        cls = 'codex'
    else:
        cls = 'hand'
    # a path only CODEX changed and the merge did not take: still needs a reason
    codex_only_change = c != T['CBASE'].get(p)   # the CODEX branch itself changed this path
    why = reason(p)
    need = cls not in ('one-sided-main', 'one-sided-mac') or (codex_only_change and m != c)
    if cls == 'one-sided-mac' and codex_only_change and m != c:
        cls = 'one-sided-mac(codex-change-not-taken)'
    if cls == 'one-sided-main' and codex_only_change and m != c:
        cls = 'one-sided-main(codex-change-not-taken)'
    counts[cls] = counts.get(cls, 0) + 1
    rows.append((p, cls, why))
    if need and not why:
        unexplained.append((p, cls))
out = HERE / 'RESOLUTION-LEDGER.tsv'
out.write_text('path\tclass\treason\n' + ''.join(f'{p}\t{c}\t{w}\n' for p, c, w in rows))
print('paths compared:', len(rows))
for k in sorted(counts):
    print(f'  {k:42s} {counts[k]}')
print('unexplained:', len(unexplained))
for p, c in unexplained[:80]:
    print('   ', c, p)
sys.exit(1 if unexplained else 0)
