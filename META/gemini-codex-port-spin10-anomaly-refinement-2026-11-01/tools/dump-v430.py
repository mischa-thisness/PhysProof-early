#!/usr/bin/env python3
"""Dump declaration types of each Codex task's own modules from that task's own
Lean 4.30 worktree build (read-only use of Codex's build outputs)."""
import json, os, subprocess, glob
S = os.path.dirname(os.path.abspath(__file__))
T = '/home/mischa/.elan/toolchains/leanprover--lean4---v4.30.0-rc1'
out = json.load(open(os.path.join(S, '..', 'codex_subs.json')))
lines, rep = [], {}
for t in out:
    if t['task'].startswith('axiom-loop'): continue
    wt = t['worktree']
    mods = [f[:-5].replace('/', '.') for f in t['lean_files'] if f.startswith('PhysProof/')]
    srcs_ok = {}
    for f in t['lean_files']:
        if not f.startswith('PhysProof/'): continue
        src = os.path.join(wt, f); ol = os.path.join(wt, '.lake/build/lib/lean', f[:-5] + '.olean')
        blob = subprocess.run(['git', '-C', wt, 'show', f"{t['head']}:{f}"], capture_output=True).stdout
        srcs_ok[f] = dict(worktree_source_matches_head=open(src, 'rb').read() == blob,
                          olean_newer_than_source=os.path.getmtime(ol) >= os.path.getmtime(src))
    lp = [wt + '/.lake/build/lib/lean'] + sorted(glob.glob(wt + '/.lake/packages/*/.lake/build/lib/lean'))
    env = dict(os.environ, LEAN_PATH=':'.join(lp), LEAN_SYSROOT=T, PATH=T + '/bin:' + os.environ['PATH'])
    o = os.path.join(S, 'v430', t['task'] + '.jsonl'); os.makedirs(os.path.dirname(o), exist_ok=True)
    r = subprocess.run(['lean', '--run', os.path.join(S, 'tools', 'DumpTypes.lean'), o] + mods, env=env, cwd=S, capture_output=True, text=True)
    rep[t['task']] = dict(rc=r.returncode, stderr=r.stderr[-300:], modules=mods, sources=srcs_ok)
    print(t['task'], r.returncode, r.stderr.strip()[-120:], flush=True)
    if r.returncode == 0:
        lines += [l for l in open(o).read().splitlines() if l.strip()]
open(os.path.join(S, 'dump-v430-original.jsonl'), 'w').write('\n'.join(sorted(set(lines))) + '\n')
json.dump(rep, open(os.path.join(S, 'dump-v430.json'), 'w'), indent=1)
