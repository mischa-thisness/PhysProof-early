#!/usr/bin/env python3
"""Build and certify one port batch as a candidate tree (local branch only).

usage: assemble.py candidate <batch> <port-commit>

Steps: candidate branch claude/codex-port-cand-<batch> from its base (6e341a143,
or the candidate commit of each prerequisite batch); merge the batch's Codex tips
(history-preserving); apply port.patch (= diff 5bbe7080f..<port-commit> restricted
to the batch's files); full default-target build plus the batch modules; RC2 type
dump and statement-preservation receipt; detector set diff against the base tree.
Evidence lands in scratchpad/batches/<batch>/.
"""
import gzip, hashlib, json, os, re, shutil, subprocess, sys, time

W = '/home/mischa/projects/PhysProof/.claude/worktrees/objective-visvesvaraya-a9b761'
S = os.path.dirname(os.path.abspath(__file__))
T = '/home/mischa/.elan/toolchains/leanprover--lean4---v4.36.0-rc2'
MAIN = '6e341a1436d059a9c86ec545f910422becbad5ae'
SCRATCH = '5bbe7080f75e11a36e0f605ca915124c7639a4f1'


def git(*a, check=True, **kw):
    r = subprocess.run(['git', '-C', W] + list(a), capture_output=True, text=True, **kw)
    if check and r.returncode:
        sys.exit(f'git {a} failed: {r.stderr}')
    return r.stdout.strip()


def sha(p):
    return hashlib.sha256(open(p, 'rb').read()).hexdigest()


def main():
    cmd, key, port = sys.argv[1:4]
    batches = {b['batch']: b for b in json.load(open(os.path.join(S, 'batches.json')))}
    subs = {t['task']: t for t in json.load(open(os.path.join(S, 'codex_subs.json')))}
    b = batches[key]
    out = os.path.join(S, 'batches', key)
    os.makedirs(out, exist_ok=True)
    port = git('rev-parse', port)
    if git('status', '--porcelain', '--untracked-files=no'):
        sys.exit('worktree has tracked changes; refusing')
    # base: main, or the tip of each prerequisite candidate (merged in order)
    deps = b['depends_on']
    base = MAIN
    branch = f'claude/codex-port-cand-{key}'
    git('switch', '-q', '-C', branch, MAIN)
    for d in deps:
        dep_tip = git('rev-parse', f'claude/codex-port-cand-{d}')
        if subprocess.run(['git', '-C', W, 'merge-base', '--is-ancestor', dep_tip, 'HEAD']).returncode != 0:
            if git('rev-parse', 'HEAD') == MAIN:
                git('reset', '-q', '--hard', dep_tip)  # local candidate branch: start from the prerequisite tip
            else:
                git('merge', '--no-ff', '-q', '-m', f'Candidate base: prerequisite port batch {d} (local only)', dep_tip)
    base = git('rev-parse', 'HEAD')
    tips = b['tips']
    git('merge', '--no-ff', '-q', '-m',
        f'Candidate: merge Codex heads for port batch {key} (local only)', *tips)
    merged = git('rev-parse', 'HEAD')
    merged_tree = git('rev-parse', 'HEAD^{tree}')
    patch = subprocess.run(['git', '-C', W, 'diff', '--binary', SCRATCH, port, '--'] + b['files'],
                           capture_output=True, check=True).stdout
    open(os.path.join(out, 'port.patch'), 'wb').write(patch)
    if patch:
        subprocess.run(['git', '-C', W, 'apply', '--index', os.path.join(out, 'port.patch')], check=True)
        git('commit', '-q', '-m', f'Candidate: apply RC2 port.patch for batch {key} (local only)')
    patched = git('rev-parse', 'HEAD')
    patched_tree = git('rev-parse', 'HEAD^{tree}')
    # every batch file must now equal the ported version
    for f in b['files']:
        if git('rev-parse', f'HEAD:{f}') != git('rev-parse', f'{port}:{f}'):
            sys.exit(f'{f} differs from the port commit after apply')
    mods = [f[:-5].replace('/', '.') for f in b['files']]
    log = os.path.join(out, 'build.log')
    t0 = time.time()
    r = subprocess.run(['bash', 'scripts/lake-build.sh', 'PhysProof'] + mods, cwd=W,
                       env=dict(os.environ, LAKE_NO_EMIT='1', LAKE_LOCK_WAIT='3600', LAKE_BUILD_LOG=log,
                                PHYSPROOF_AGENT='Claude Code worker (Opus 5.5)',
                                PHYSPROOF_INVESTIGATION_ID='claude-codex-port-2026-11-01'),
                       capture_output=True, text=True)
    elapsed = round(time.time() - t0, 1)
    text = open(log).read() if os.path.exists(log) else r.stdout + r.stderr
    errors = [l for l in text.splitlines() if re.match(r'^error(\(|:)', l) or re.search(r'\.lean:\d+:\d+: error[:(]', l)]
    tail = text.strip().splitlines()[-6:]
    build = dict(command='LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof ' + ' '.join(mods),
                 head=patched, tree=patched_tree, exit=r.returncode, elapsed_seconds=elapsed,
                 toolchain=open(os.path.join(W, 'lean-toolchain')).read().strip(),
                 mathlib=subprocess.run(['git', '-C', W + '/.lake/packages/mathlib', 'rev-parse', 'HEAD'], capture_output=True, text=True).stdout.strip(),
                 quantumInfo=subprocess.run(['git', '-C', W + '/.lake/packages/quantumInfo', 'rev-parse', 'HEAD'], capture_output=True, text=True).stdout.strip(),
                 error_lines=len(errors), first_errors=errors[:20], log_tail=tail,
                 success=(r.returncode == 0 and any('Build completed successfully' in l for l in tail)))
    with gzip.open(os.path.join(out, 'build.log.gz'), 'wt') as g:
        g.write(text)
    json.dump(build, open(os.path.join(out, 'build-receipt.json'), 'w'), indent=1)
    print('BUILD', key, build['exit'], build['success'], elapsed, tail[-1:] if tail else '')
    # type dump of the ported build, then preservation receipt
    lp = ':'.join([W + '/.lake/build/lib/lean'] + open(os.path.join(S, 'ref', 'lp-base.txt')).read().strip().rstrip(':').split(':')[1:])
    dump = os.path.join(out, 'dump-rc2-ported.jsonl')
    d = subprocess.run(['lean', '--run', os.path.join(S, 'ref', 'tools', 'DumpTypes.lean'), dump] + mods,
                       env=dict(os.environ, LEAN_PATH=lp, LEAN_SYSROOT=T, PATH=T + '/bin:' + os.environ['PATH']),
                       cwd=os.path.join(S, 'ref'), capture_output=True, text=True)
    if d.returncode == 0:
        p = subprocess.run(['python3', os.path.join(S, 'ref', 'preserve-port.py'), W, SCRATCH,
                            os.path.join(out, 'preservation-receipt.json'), dump] + mods, capture_output=True, text=True)
        print('PRESERVE', p.stdout.strip()[-600:], p.stderr.strip()[-400:])
    else:
        print('DUMP FAILED', d.stderr[-600:])
    # detector set diff: base tree vs candidate tree
    rt = os.path.join(W, '.lake', 'ref-trees')
    bdir, cdir = os.path.join(rt, f'base-{key}'), os.path.join(rt, f'cand-{key}')
    for dd, rev in ((bdir, base), (cdir, patched)):
        shutil.rmtree(dd, ignore_errors=True)
        os.makedirs(dd)
        a = subprocess.run(['git', '-C', W, 'archive', rev, 'PhysProof'], capture_output=True, check=True).stdout
        subprocess.run(['tar', '-x', '-C', dd], input=a, check=True)
    lst = os.path.join(out, 'batch-files.txt')
    open(lst, 'w').write('\n'.join(b['files']) + '\n')
    dr = subprocess.run(['python3', os.path.join(S, 'ref', 'detector-diff.py'), W, bdir, cdir,
                         os.path.join(out, 'detector-diff.json'), lst], capture_output=True, text=True)
    print('DETECTORS', dr.stdout.strip(), dr.stderr.strip()[-400:])
    meta = dict(batch=key, tasks=b['tasks'], files=b['files'], tips=tips, depends_on=deps,
                candidate_branch=branch, base_commit=base, merge_commit=merged, merge_tree=merged_tree,
                patched_commit=patched, patched_tree=patched_tree, port_commit=port, scratch_merge=SCRATCH,
                origin_main=MAIN, patch_sha256=sha(os.path.join(out, 'port.patch')),
                patch_files=sorted({l[6:] for l in patch.decode().splitlines() if l.startswith('+++ b/')}))
    json.dump(meta, open(os.path.join(out, 'candidate.json'), 'w'), indent=1)
    print('CANDIDATE', json.dumps({k: meta[k] for k in ('batch', 'patched_tree', 'patch_files')}))


if __name__ == '__main__':
    main()
