#!/usr/bin/env python3
"""Compile Codex's ORIGINAL sources (scratch merge 5bbe7080f) under RC2 with the
probe frontend (writes oleans even with errors) into a private mirror, in import
order, then dump declaration types. Reference only; never build evidence."""
import json, os, subprocess, sys, time
S = os.path.dirname(os.path.abspath(__file__))
W = '/home/mischa/projects/PhysProof/.claude/worktrees/objective-visvesvaraya-a9b761'
T = '/home/mischa/.elan/toolchains/leanprover--lean4---v4.36.0-rc2'
REV = '5bbe7080f75e11a36e0f605ca915124c7639a4f1'
imp = json.load(open(os.path.join(S, '..', 'newimports.json')))
order, seen = [], set()
def visit(m):
    if m in seen: return
    seen.add(m)
    for d in imp[m]: visit(d)
    order.append(m)
for m in sorted(imp): visit(m)
mirror = '/home/mischa/projects/PhysProof/.claude/worktrees/objective-visvesvaraya-a9b761/.lake/ref-mirror/lib'
lp = mirror + ':' + ':'.join(open(os.path.join(S, 'lp-base.txt')).read().strip().rstrip(':').split(':')[1:])
env = dict(os.environ, LEAN_PATH=lp, LEAN_SYSROOT=T, PATH=T + '/bin:' + os.environ['PATH'])
res = {}
ONLY=set(__import__('os').environ.get('ONLY','').split())
for m in order:
    if ONLY and m not in ONLY: continue
    rel = m.replace('.', '/') + '.lean'
    src = subprocess.run(['git', '-C', W, 'show', f'{REV}:{rel}'], capture_output=True, check=True).stdout
    sp = os.path.join(S, 'src', rel); os.makedirs(os.path.dirname(sp), exist_ok=True); open(sp, 'wb').write(src)
    op = os.path.join(mirror, m.replace('.', '/') + '.olean'); os.makedirs(os.path.dirname(op), exist_ok=True)
    t0 = time.time()
    r = subprocess.run(['lean', '--run', os.path.join(S, 'tools', 'ForceFrontend.lean'), sp, m, op], env=env, cwd=S,
                       capture_output=True, text=True)
    errs = sum(1 for l in r.stdout.splitlines() + r.stderr.splitlines() if ': error' in l)
    res[m] = dict(rc=r.returncode, errors=errs, seconds=round(time.time() - t0, 1), olean=os.path.exists(op))
    open(os.path.join(S, 'logs', m + '.log'), 'w').write(r.stdout + r.stderr)
    print(m, res[m], flush=True)
prev=json.load(open(os.path.join(S,'ref-build.json'))) if os.path.exists(os.path.join(S,'ref-build.json')) else dict(results={})
prev['results'].update(res); prev.update(rev=REV, order=order)
json.dump(prev, open(os.path.join(S, 'ref-build.json'), 'w'), indent=1)
d = subprocess.run(['lean', '--run', os.path.join(S, 'tools', 'DumpTypes.lean'), os.path.join(S, 'dump-rc2-original.jsonl')] + order,
                   env=env, cwd=S, capture_output=True, text=True)
print('DUMP rc', d.returncode, d.stderr[-500:])
