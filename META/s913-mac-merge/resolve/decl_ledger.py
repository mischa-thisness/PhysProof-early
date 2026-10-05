#!/usr/bin/env python3
"""Declaration ledger for the merge: every declaration name present at OURS
(fa82c1040), THEIRS2 (39e63df19) or CODEX (d9a7e1e9b) in any Lean file changed
on any side must be present in the merged worktree (in any of those files), or
be listed here with the reason.  Regex-based (see decl_map.py); the kernel-level
guarantee is the root module's assert_pure_kernel pins and the full build."""
import importlib.util, json, pathlib, subprocess, sys

WT = '/home/mischa/projects/.physproof-merge-s913'
REPO = '/home/mischa/projects/PhysProof'
spec = importlib.util.spec_from_file_location('dm', WT + '/META/s913-mac-merge/decl_map.py')
src = pathlib.Path(WT + '/META/s913-mac-merge/decl_map.py').read_text().split('\ndef changed(')[0]
src = src.replace('BASE, OURS, THEIRS = sys.argv[1:4]', 'BASE = OURS = THEIRS = None')
ns = {}
exec(compile(src, 'decl_map_head', 'exec'), ns)
decls, git_show = ns['decls'], ns['git_show']

REFS = {'BASE': '93871365e', 'OURS': 'fa82c1040', 'THEIRS2': '39e63df19', 'CODEX': 'd9a7e1e9b'}


def changed(a, b):
    r = subprocess.run(['git', '-C', REPO, 'diff', '--name-only', a, b, '--', 'PhysProof', 'PhysProof.lean'],
                       capture_output=True, text=True)
    return {x for x in r.stdout.split('\n') if x.endswith('.lean')}

files = sorted(changed(REFS['BASE'], REFS['OURS']) | changed(REFS['BASE'], REFS['THEIRS2']) | changed(REFS['BASE'], REFS['CODEX']))
side = {k: {} for k in REFS}
merged = {}
for f in files:
    for k, ref in REFS.items():
        for name, d in decls(git_show(ref, f)).items():
            side[k].setdefault(name, []).append(f)
    p = pathlib.Path(WT, f)
    if p.exists():
        for name, d in decls(p.read_text()).items():
            merged.setdefault(name, []).append(f)
out = {'files': files, 'counts': {k: len(v) for k, v in side.items()}, 'merged': len(merged), 'missing': {}}
for k in ('OURS', 'THEIRS2', 'CODEX'):
    miss = sorted(n for n in side[k] if n not in merged)
    out['missing'][k] = {n: side[k][n] for n in miss}
dups = {n: fs for n, fs in merged.items() if len(fs) > 1}
out['declared_in_more_than_one_merged_file'] = dups
out['new_in_merged_only'] = sorted(n for n in merged if not any(n in side[k] for k in ('OURS', 'THEIRS2', 'CODEX')))
json.dump(out, sys.stdout, indent=1, ensure_ascii=False)
