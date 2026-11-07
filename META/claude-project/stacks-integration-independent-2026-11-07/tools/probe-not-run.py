"""Compile a Stacks tier module-by-module against a chosen Lean toolchain + prebuilt package oleans.
usage: probe.py <stacks_root> <imports.json> <lib> <lean_bin> <out_dir> <jobs> <timeout_s> <pkg_libdir>...
"""
import json, os, subprocess, sys, time, threading
from concurrent.futures import ThreadPoolExecutor
root, impf, lib, lean, out, jobs, tmo = sys.argv[1:8]
pkgs = sys.argv[8:]
jobs = int(jobs); tmo = int(tmo)
mods = json.load(open(impf))
deps = {m: [i for i in v if i in mods] for m, v in mods.items()}
os.makedirs(os.path.join(out, 'olean'), exist_ok=True)
os.makedirs(os.path.join(out, 'logs'), exist_ok=True)
lean_path = ':'.join([os.path.join(out, 'olean')] + pkgs)
opts = ['-Dpp.unicode.fun=true', '-DautoImplicit=false', '-DrelaxedAutoImplicit=false',
        '-DmaxSynthPendingDepth=3', '-Dweak.linter.flexible=true',
        '-Dweak.linter.mathlibStandardSet=true', '-Dweak.linter.style.header=false',
        '-Dweak.linter.overlappingInstances=false']
status = {}
lock = threading.Lock()
res = open(os.path.join(out, 'results.jsonl'), 'a')
def compile_one(m):
    for d in deps[m]:
        if status.get(d) != 'ok':
            return m, 'blocked', 0.0, 0
    rel = m.replace('.', '/')
    ol = os.path.join(out, 'olean', rel + '.olean')
    il = os.path.join(out, 'olean', rel + '.ilean')
    os.makedirs(os.path.dirname(ol), exist_ok=True)
    cmd = ['nice', '-n', '19', lean, '-j2', '-R', root] + opts + ['-o', ol, '-i', il, os.path.join(root, rel + '.lean')]
    t0 = time.time()
    try:
        p = subprocess.run(cmd, env={**os.environ, 'LEAN_PATH': lean_path}, capture_output=True, text=True, timeout=tmo)
        rc = p.returncode; outtxt = p.stdout + p.stderr
    except subprocess.TimeoutExpired as e:
        rc = -999; outtxt = 'TIMEOUT\n' + ((e.stdout or b'').decode() if isinstance(e.stdout, bytes) else (e.stdout or ''))
    dt = time.time() - t0
    with open(os.path.join(out, 'logs', m + '.log'), 'w') as fh: fh.write(outtxt)
    nerr = outtxt.count(': error')
    return m, ('ok' if rc == 0 else ('timeout' if rc == -999 else 'fail')), dt, nerr
# Kahn levels with dynamic scheduling
indeg = {m: len(deps[m]) for m in mods}
rdeps = {m: [] for m in mods}
for m, ds in deps.items():
    for d in ds: rdeps[d].append(m)
ready = [m for m in mods if indeg[m] == 0]
pending = set()
with ThreadPoolExecutor(max_workers=jobs) as ex:
    futs = {}
    def submit(m):
        futs[ex.submit(compile_one, m)] = m
    for m in ready: submit(m)
    done_n = 0
    while futs:
        import concurrent.futures as cf
        done, _ = cf.wait(list(futs), return_when=cf.FIRST_COMPLETED)
        for f in done:
            m = futs.pop(f)
            mm, st, dt, nerr = f.result()
            status[m] = st; done_n += 1
            res.write(json.dumps({'module': m, 'status': st, 'seconds': round(dt, 1), 'errors': nerr}) + '\n'); res.flush()
            for r in rdeps[m]:
                indeg[r] -= 1
                if indeg[r] == 0: submit(r)
print('done', done_n, {s: list(status.values()).count(s) for s in set(status.values())})
