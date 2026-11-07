#!/usr/bin/env python3
"""Compile the Lean files exactly as committed in the evidence folder, per directory, in import order,
into a private build tree. No replay, no shims: this is the check of what the branch actually holds."""
import os, re, subprocess, shutil, sys, time, json
W = '/home/mischa/projects/PhysProof/.claude/worktrees/gifted-khayyam-0e1c4c'
E = W + '/META/claude-project/hasmassgap-vacuity-2026-11-01-evidence'
OUT = '/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/evcheck'
MAIN = '/home/mischa/projects/PhysProof'
LP = [MAIN + '/.lake/build/lib/lean'] + [p + '/.lake/build/lib/lean' for p in sorted(map(lambda x: os.path.join(MAIN, '.lake/packages', x), os.listdir(MAIN + '/.lake/packages'))) if os.path.isdir(p + '/.lake/build/lib/lean')]
SKIP = {'CollarCandidateCheck.lean', 'Transfer.lean', 'OverlayCheck.lean', 'InitialCensus.lean', 'Census2.lean', 'Census3.lean', 'Census.lean'}
GROUPS = sys.argv[1:] or ['round1/chain', 'round1/density', 'round1/rods', 'round1/rate', 'round1/operator', 'round1/completed', 'round1/audit',
          'density-kernel', 'fredenhagen', 'fredenhagen/tie/deps', 'fredenhagen/tie', 'commutation', 'doublecone']
imp = re.compile(r'^\s*import\s+([\w.]+)', re.M)
FLAGS = ['-DmaxHeartbeats=500000', '-DautoImplicit=false', '-DrelaxedAutoImplicit=false']
results = []
def compile_group(g, extra):
    src = os.path.join(E, g)
    files = sorted(f for f in os.listdir(src) if f.endswith('.lean') and f not in SKIP)
    work = os.path.join(OUT, 'src', g.replace('/', '__')); build = os.path.join(OUT, 'build', g.replace('/', '__'))
    shutil.rmtree(work, ignore_errors=True); shutil.rmtree(build, ignore_errors=True)
    os.makedirs(work); os.makedirs(build)
    for f in files: shutil.copy2(os.path.join(src, f), work)
    os.makedirs(os.path.join(work, 'notes', 'integrator'), exist_ok=True)
    local = {f[:-5] for f in files}
    deps = {f[:-5]: {m for m in imp.findall(open(os.path.join(work, f)).read()) if m in local} for f in files}
    done = set(); order = []
    while len(done) < len(deps):
        ready = [m for m in sorted(deps) if m not in done and deps[m] <= done]
        if not ready:
            order += sorted(set(deps) - done); break
        for m in ready: order.append(m); done.add(m)
    env = dict(os.environ); env['LEAN_PATH'] = ':'.join([build] + extra + LP)
    for m in order:
        t = time.time()
        r = subprocess.run(['timeout', '1200', 'elan', 'run', 'leanprover/lean4:v4.36.0-rc2', 'lean'] + FLAGS + ['-o', os.path.join(build, m + '.olean'), m + '.lean'], cwd=work, env=env, capture_output=True, text=True)
        out = r.stdout + r.stderr
        open(os.path.join(build, m + '.log'), 'w').write(out)
        prints = re.findall(r"'([^']+)' depends on axioms: \[([^\]]*)\]", out)
        nonstd = [(n, a) for n, a in prints if set(x.strip() for x in a.replace('\n', ' ').split(',')) - {'propext', 'Classical.choice', 'Quot.sound'}]
        res = dict(group=g, module=m, rc=r.returncode, secs=round(time.time() - t), errors=out.count(': error'), sorry=out.count("declaration uses 'sorry'"), prints=len(prints), nonstandard=[n for n, _ in nonstd])
        results.append(res); print(json.dumps(res), flush=True)
    return build
builds = {}
for g in GROUPS:
    extra = []
    if g == 'fredenhagen/tie': extra = [builds.get('fredenhagen/tie/deps', '')]
    builds[g] = compile_group(g, [x for x in extra if x])
json.dump(results, open(os.path.join(OUT, 'results-' + ('-'.join(g.replace('/', '_') for g in GROUPS) if sys.argv[1:] else 'all') + '.json'), 'w'), indent=1)
bad = [r for r in results if r['rc'] != 0 or r['errors'] or r['sorry'] or r['nonstandard']]
print('MODULES', len(results), 'PRINTS', sum(r['prints'] for r in results), 'PROBLEMS', json.dumps(bad))
