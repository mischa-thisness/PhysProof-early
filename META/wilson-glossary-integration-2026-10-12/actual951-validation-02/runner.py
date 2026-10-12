#!/usr/bin/env python3
"""PREPARATION ONLY: actual-951 integration validation and installer-ready evidence.

Do not run until the named integrator fills and reviews the final combined source configuration.
Fill CONFIG only after the real signed STRATEGY handoff and signed source commit.
The source commit must precede the evidence commit. This runner makes no Git
commits, claims, source renewals, session reservations, Lean builds or deployment.
An independent reviewer, not this runner, supplies review.json binding readiness.

Future invocation requires explicit integrator identity/session951, SESSION_ID absent,
LAKE_NO_EMIT=1 and live main/auxiliary claims. Only the two actual canonical951
generator inputs may differ unstaged from the signed source checkout; they are
pinned as validation inputs and never committed by this runner. The active root
claim owns only its META outputs here; exact glossary source authorization comes
from the fixed submitted worker SHA, verified signed ancestry and six byte hashes.
This is named integration, not a claim that the root owns the worker's source paths.
Use a NEW attempt name after any failure; earlier948 evidence is never rewritten.
Normal full dashboard generation temporarily touches exactly the 11 separately
claimed outputs. Their bytes/diffs are retained, then only those verified bytes
are restored. Unexpected tracked/new untracked changes refuse restoration.
Check the preserved failure evidence manually before retrying.
"""
from pathlib import Path
import datetime
import gzip
import hashlib
import json
import os
import re
import signal
import socket
import subprocess
import sys
import time
import urllib.request

ROOT = Path('/home/mischa/projects/PhysProof')
TREE = Path('/home/mischa/.codex/worktrees/wilson-glossary-integration/PhysProof')
TASK = 'wilson-glossary-integration-2026-10-12'
OWNER = 'Codex loop integrator'
META = 'META/' + TASK
WORKER_TASK = 'wilson-glossary-maintenance-2026-10-12'
WORKER_TIP = '528acf74bc48956db5589aa2789670769b56f83c'
WORKER_READY = 'META/' + WORKER_TASK + '/actual951-validation-01/readiness.json'
WORKER_READY_SHA = '6f9e65ceaa2f9775f35b48ce495a5b4ec9962e64dbac2119f0a282410581216a'
WORKER_REVIEW = 'META/' + WORKER_TASK + '/actual951-validation-01/independent-review.json'
WORKER_REVIEW_SHA = '7f659edfe46974b9ddfca96a211d3f530e7847807d77d4a533f794f579471fd4'
AUXILIARY_TASK = 'wilson-glossary-integration-validation-951-2026-10-12'
CONFIG = {'strategy_input_tip': '78278af5f0ee7c7dd0cc8bc69dcad459387c6674', 'source_commit': 'c44659e5690ae0aa5f299e5f3c5c39d0127a709c', 'auxiliary_task': 'wilson-glossary-integration-validation-951-2026-10-12', 'attempt': 'actual951-validation-02', 'integration_authorization': 'Named active-loop integrator under user make loop-start integrates fixed reviewed worker528acf and guard20c2. Exact submitted glossary bytes are preserved; root owns META and separately claimed11 generated outputs.'}
SOURCES = {
    'dashboard/src/data/glossary-entries.json',
    'dashboard/src/data/glossary-coverage.json',
    'dashboard/src/html/glossary-template.html',
    'dashboard/src/html/glossary.js',
    'dashboard/src/lib/glossary-index.js',
    'docs/generated/dashboard-glossary.md',
}
GENERATED = [
    'Papers/heritable-whole/index.html', 'Papers/heritable-whole/plain-language.md',
    'Papers/materials-technology/index.html', 'Papers/materials-technology/claim-audit.json',
    'Papers/materials-technology/paper.md', 'dashboard/src/html/astra-nature-text.js',
    'dashboard/src/lib/surface-receipt.js', 'dashboard/src/data/openai-math.json',
    'dashboard/src/data/unified-validation.json',
    'META/openai-math-review-2026-10-06/INTEGRATION-LEDGER.md',
    'dashboard/src/atlas/data/gloss.gen.js',
]
PIPELINE_PINS = {
    'dashboard/esbuild.config.mjs': '9cfe2170b251658b2bc612ab93e752962ea44a298d204805cca045652076c457',
    'dashboard/package.json': 'c70f4f0aad2cae851056636b86a4e400cd00e4417d50909cd90723ff020cd145',
}
PORT = 19552
GENERATOR_INPUTS = ('.session-number', '.proof-kind-summary.json')
PINNED_GENERATOR_INPUTS = {}
PINNED_INDEX = None


def require(ok, message):
    if not ok:
        raise RuntimeError(message)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def now():
    return datetime.datetime.now(datetime.timezone.utc).isoformat()


def git(*args):
    return subprocess.check_output(['git', *args], cwd=TREE)


def write(path, data):
    with path.open('xb') as out:
        out.write(data)


def record(path, value):
    write(path, (json.dumps(value, indent=2, ensure_ascii=False) + '\n').encode())


def path_bytes(name):
    p = TREE / name
    require(not p.is_symlink(), 'Generated output must not be a symlink: ' + name)
    return p.read_bytes() if p.exists() else None


def inventory():
    result = {}
    for name in git('ls-files', '-z').decode().split('\0'):
        if not name:
            continue
        p = TREE / name
        if p.is_symlink():
            result[name] = {'kind': 'symlink', 'sha256': sha(os.readlink(p).encode())}
        else:
            result[name] = {'kind': 'file', 'sha256': sha(p.read_bytes()) if p.exists() else None}
    return result


def untracked():
    return {p for p in git('ls-files', '--others', '--exclude-standard', '-z').decode().split('\0') if p}


def session_guard():
    require(os.environ.get('PHYSPROOF_AGENT') == OWNER
            and os.environ.get('PHYSPROOF_INVESTIGATION_ID') == TASK
            and os.environ.get('PHYSPROOF_SESSION_ID') == '951'
            and 'SESSION_ID' not in os.environ and os.environ.get('LAKE_NO_EMIT') == '1',
            'Explicit actual951 named-integrator environment is required')
    require(all((p / '.session-number').read_text().strip() == '951' for p in [ROOT, TREE]),
            'Actual canonical/private allocation is not951; stop before next check')
    require(git('rev-parse', 'HEAD').decode().strip() == CONFIG['source_commit'],
            'Signed source HEAD changed during validation')
    for name, data in PINNED_GENERATOR_INPUTS.items():
        require((TREE/name).read_bytes() == data == (ROOT/name).read_bytes(),
                'Canonical/private generator input changed: ' + name)
    if PINNED_INDEX is not None:
        require(git('ls-files', '--stage', '-z') == PINNED_INDEX, 'Git index changed during validation')


def claim_guard():
    data = json.loads(subprocess.check_output(['python3', 'scripts/coordination.py', 'status'], cwd=TREE))
    def row(task):
        rows = [r for r in data['tasks'] if r['task'] == task]
        require(len(rows) == 1, 'Missing/ambiguous claim: ' + task)
        r = rows[0]
        require(r['owner'] == OWNER and Path(r['worktree']).resolve() == TREE
                and not r['stale'], 'Wrong owner/tree or stale claim: ' + task)
        return r
    main = row(TASK)
    require(main['state'] == 'active' and META in set(main['scopes']),
            'Root integration claim must own this META output directory')
    require(CONFIG['integration_authorization'].strip(), 'Record named integration authorization')
    require(CONFIG['auxiliary_task'] == AUXILIARY_TASK, 'Expected exact integration auxiliary task')
    workers = [r for r in data['tasks'] if r['task'] == WORKER_TASK]
    require(len(workers) == 1 and workers[0]['state'] == 'submitted'
            and workers[0]['head'] == WORKER_TIP
            and workers[0]['owner'] == 'Codex Wilson glossary reviewer'
            and SOURCES <= set(workers[0]['scopes']),
            'Exact six glossary sources require the reviewed fixed worker submission')
    aux = row(CONFIG['auxiliary_task'])
    require(aux['state'] == 'active' and str(aux['session_id']) == '951'
            and set(aux['scopes']) == set(GENERATED),
            'A fresh exact11-output auxiliary claim is required before generation')


def submitted_worker_sources():
    raw = git('show', WORKER_TIP + ':' + WORKER_READY)
    review_raw = git('show', WORKER_TIP + ':' + WORKER_REVIEW)
    require(sha(raw) == WORKER_READY_SHA and sha(review_raw) == WORKER_REVIEW_SHA,
            'Fixed worker readiness/review bytes changed')
    ready, review = json.loads(raw), json.loads(review_raw)
    require(ready['actual_session_observed'] == 951 and set(ready['source_hashes']) == SOURCES
            and review['verdict'] == 'PASS' and review['source_commit'] == ready['source_commit']
            and review['readiness_sha256'] == WORKER_READY_SHA,
            'Worker source/evidence review does not bind this submitted candidate')
    subprocess.run(['git', 'verify-commit', ready['source_commit']], cwd=TREE, check=True,
                   stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
    subprocess.run(['git', 'merge-base', '--is-ancestor', ready['source_commit'], WORKER_TIP],
                   cwd=TREE, check=True)
    for name, digest in ready['source_hashes'].items():
        require(sha((TREE/name).read_bytes()) == digest
                == sha(git('show', WORKER_TIP + ':' + name))
                == sha(git('show', ready['source_commit'] + ':' + name))
                == sha(git('show', CONFIG['source_commit'] + ':' + name)),
                'Submitted worker/integration glossary bytes differ: ' + name)
    require(sha((TREE/'docs/STRATEGY.md').read_bytes()) == ready['strategy_sha256'],
            'Integration STRATEGY differs from renewed worker review')
    return ready['source_hashes']


def free_port(port):
    with socket.socket() as sock:
        sock.bind(('127.0.0.1', port))


def stop_owned(proc):
    if proc.poll() is None:
        os.killpg(proc.pid, signal.SIGTERM)
        try:
            proc.wait(timeout=10)
        except subprocess.TimeoutExpired:
            os.killpg(proc.pid, signal.SIGKILL)
            proc.wait()


def run_check(out, name, command, env):
    session_guard()
    started = now()
    log = out / (name + '.log')
    with log.open('xb') as f:
        result = subprocess.run(command, cwd=TREE, env=env, stdout=f, stderr=subprocess.STDOUT)
    raw = log.read_bytes()
    write(out / (name + '.log.gz'), gzip.compress(raw, mtime=0))
    receipt = {
        'command': command, 'cwd': str(TREE), 'started_at': started, 'finished_at': now(),
        'exit': result.returncode, 'log_sha256': sha(raw), 'source_commit': CONFIG['source_commit'],
        'actual_session_observed': 951,
        'environment': {k: env.get(k) for k in ['PHYSPROOF_AGENT', 'PHYSPROOF_INVESTIGATION_ID',
                                               'PHYSPROOF_SESSION_ID', 'SESSION_ID', 'LAKE_NO_EMIT',
                                               'GLOSSARY_SCREENSHOT_DIR']},
    }
    record(out / (name + '.json'), receipt)
    print(name + ': exit ' + str(result.returncode), flush=True)
    require(result.returncode == 0, 'Check failed; complete receipt retained: ' + name)
    session_guard()
    return {'receipt': bind(out / (name + '.json')), 'log': bind(log)}


def bind(path):
    return {'path': str(path.relative_to(TREE)), 'sha256': sha(path.read_bytes())}


def snapshot_and_restore(out, before, initial_inventory, initial_untracked):
    after = {p: path_bytes(p) for p in GENERATED}
    current = inventory()
    changed = {p for p in set(current) | set(initial_inventory) if current.get(p) != initial_inventory.get(p)}
    new = untracked() - initial_untracked
    unexpected = sorted(changed - set(GENERATED))
    unexpected_new = sorted(p for p in new if p not in GENERATED
                            and not p.startswith(str(out.relative_to(TREE)) + '/'))
    for i, name in enumerate(GENERATED):
        if after[name] is not None:
            write(out / f'output-{i:02d}.after.gz', gzip.compress(after[name], mtime=0))
        if after[name] != before[name]:
            write(out / f'output-{i:02d}.diff.gz', gzip.compress(git('diff', '--', name), mtime=0))
    record(out / 'generated-after.json', {
        'outputs': {p: sha(b) if b is not None else None for p, b in after.items()},
        'changed_tracked': sorted(changed), 'unexpected_tracked': unexpected,
        'unexpected_untracked': unexpected_new,
        'index_unchanged': git('ls-files', '--stage', '-z') == PINNED_INDEX,
    })
    require(git('ls-files', '--stage', '-z') == PINNED_INDEX,
            'Index changed; no restoration attempted. Owner review required.')
    require(not unexpected and not unexpected_new,
            'Unexpected changes; no restoration attempted. Owner review required.')
    require(all(path_bytes(p) == after[p] for p in GENERATED), 'Concurrent output change; refusing restoration')
    restored = []
    for p in GENERATED:
        if before[p] == after[p]:
            continue
        require(path_bytes(p) == after[p], 'Concurrent output change: ' + p)
        if before[p] is None:
            (TREE/p).unlink()
        else:
            (TREE/p).write_bytes(before[p])
        restored.append(p)
    require(inventory() == initial_inventory, 'Post-restoration source inventory differs')
    record(out / 'restoration.json', {'restored': restored, 'all_tracked_hashes_unchanged': True,
                                    'only_verified_run_outputs_restored': True})


def main():
    global PINNED_INDEX
    require(all(isinstance(v, str) and v and 'PENDING' not in v for v in CONFIG.values()),
            'Unresolved CONFIG; preparation template cannot run')
    require(re.fullmatch(r'[0-9a-f]{40}', CONFIG['source_commit'])
            and re.fullmatch(r'[0-9a-f]{40}', CONFIG['strategy_input_tip']), 'Exact fixed commits required')
    require(re.fullmatch(r'actual951-validation-[0-9]{2}', CONFIG['attempt']), 'Use a fresh bounded attempt name')
    require(TREE.is_dir() and TREE.resolve() == TREE, 'Integration path missing or traverses symlink')
    session_guard()
    for tip in [CONFIG['source_commit'], CONFIG['strategy_input_tip'], WORKER_TIP]:
        subprocess.run(['git', 'verify-commit', tip], cwd=TREE, check=True,
                       stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
    for base in [WORKER_TIP, CONFIG['strategy_input_tip']]:
        subprocess.run(['git', 'merge-base', '--is-ancestor', base, CONFIG['source_commit']], cwd=TREE, check=True)
    require(not git('diff', '--cached', '--name-only').strip(), 'Source index must be fully committed')
    dirty = set(git('diff', '--name-only').decode().splitlines())
    require(dirty <= set(GENERATOR_INPUTS) and not untracked(),
            'Only the two canonical generator inputs may differ before new evidence')
    for name in GENERATOR_INPUTS:
        require(not (TREE/name).is_symlink() and not (ROOT/name).is_symlink(), 'Unsafe generator input')
        data = (TREE/name).read_bytes()
        require(data == (ROOT/name).read_bytes(), 'Generator input differs from actual canonical951: ' + name)
        PINNED_GENERATOR_INPUTS[name] = data
    PINNED_INDEX = git('ls-files', '--stage', '-z')
    claim_guard()
    worker_source_hashes = submitted_worker_sources()
    for name, digest in PIPELINE_PINS.items():
        require(sha((TREE/name).read_bytes()) == digest, 'Pipeline changed; source review required: ' + name)
    strategy = (TREE/'docs/STRATEGY.md').read_bytes()
    require(strategy == (ROOT/'docs/STRATEGY.md').read_bytes()
            == git('show', CONFIG['strategy_input_tip'] + ':docs/STRATEGY.md')
            == git('show', CONFIG['source_commit'] + ':docs/STRATEGY.md')
            and b'<!-- AUTO-STATE:session -->951<!-- /AUTO-STATE:session -->' in strategy,
            'Actual951 signed STRATEGY source handoff differs')
    free_port(PORT)
    free_port(18936)  # The direct glossary browser test owns this separate server.
    out = TREE/META/CONFIG['attempt']
    out.mkdir(exist_ok=False)
    write(out/'runner.py', Path(__file__).read_bytes())
    write(out/'index-before.bin', PINNED_INDEX)
    record(out/'generator-inputs.json', {name: sha(data) for name, data in PINNED_GENERATOR_INPUTS.items()})
    for name, data in PINNED_GENERATOR_INPUTS.items():
        write(out/('input-' + name.lstrip('.')), data)
    before = {p: path_bytes(p) for p in GENERATED}
    original = inventory()
    old_untracked = untracked()
    write(out/'tracked-before.json.gz', gzip.compress(json.dumps(original, sort_keys=True).encode(), mtime=0))
    for i, name in enumerate(GENERATED):
        if before[name] is not None:
            write(out/f'output-{i:02d}.before.gz', gzip.compress(before[name], mtime=0))
    record(out/'generated-before.json', {p: sha(b) if b is not None else None for p, b in before.items()})
    source_hashes = worker_source_hashes
    record(out/'worker-source-authorization.json', {
        'task': WORKER_TASK, 'submitted_tip': WORKER_TIP, 'readiness_sha256': WORKER_READY_SHA,
        'independent_review_sha256': WORKER_REVIEW_SHA, 'source_hashes': source_hashes,
        'scope': 'Named integration of exact submitted source bytes. Root claim owns META, not six worker source paths.',
    })
    env = os.environ.copy()
    env['PYTHONDONTWRITEBYTECODE'] = '1'
    env['GLOSSARY_SCREENSHOT_DIR'] = str(out/'screenshots')
    require(not any(k.startswith('SKIP_') for k in env), 'Unset build bypass variables before validation')
    checks = {}
    error = None
    try:
        checks['full_dashboard_build'] = run_check(out, 'full_dashboard_build', ['npm', '--prefix', 'dashboard', 'run', 'build'], env)
        # Run strict tests after the actual standard generator/bundle pipeline.
        report = str((out/'strict-coverage-report.json').relative_to(TREE))
        checks['strict_coverage'] = run_check(out, 'strict_coverage', ['python3', 'scripts/check-glossary-coverage.py', '--gate', '--require-reviewed', '--corpus', '--output', report], env)
        checks['strict_coverage']['report'] = bind(TREE/report)
        checks['generation'] = run_check(out, 'generation', ['node', 'tests/glossary-generation.mjs'], env)
        checks['semantic'] = run_check(out, 'semantic', ['python3', 'scripts/check-glossary-semantic.py'], env)
        server_command = ['node', 'node_modules/wrangler/bin/wrangler.js', 'dev', '--port', str(PORT), '--inspector-port', '0']
        server_started = now()
        with (out/'smoke-server.log').open('xb') as log:
            proc = subprocess.Popen(server_command, cwd=TREE/'dashboard', env=env, stdout=log,
                                    stderr=subprocess.STDOUT, start_new_session=True)
            try:
                for _ in range(120):
                    require(proc.poll() is None, 'Owned smoke server exited')
                    try:
                        with urllib.request.urlopen(f'http://127.0.0.1:{PORT}/live', timeout=1) as response:
                            if response.status == 200:
                                break
                    except (OSError, TimeoutError):
                        time.sleep(.25)
                else:
                    raise RuntimeError('Owned smoke server did not become ready')
                checks['dashboard_smoke'] = run_check(out, 'dashboard_smoke', ['node', 'tests/dashboard-smoke.js', '--skip-server', '--url', f'http://127.0.0.1:{PORT}'], env)
            finally:
                stop_owned(proc)
                record(out/'smoke-server.json', {'command': server_command, 'cwd': str(TREE/'dashboard'),
                       'started_at': server_started, 'finished_at': now(), 'pid': proc.pid,
                       'stopped_owned_process': True, 'log_sha256': sha((out/'smoke-server.log').read_bytes())})
        checks['glossary_browser'] = run_check(out, 'glossary_browser', ['node', 'tests/glossary-tooltips-pages.mjs'], env)
    except Exception as exc:
        error = str(exc)
    finally:
        # Never restore broad Git state or any output outside the exact auxiliary scope.
        snapshot_and_restore(out, before, original, old_untracked)
    if error:
        record(out/'failure.json', {'at': now(), 'error': error, 'source_commit': CONFIG['source_commit'],
                                  'completed_checks': sorted(checks), 'readiness_created': False})
        raise RuntimeError(error)
    session_guard()
    claim_guard()
    require(submitted_worker_sources() == source_hashes, 'Submitted source authorization changed')
    require((ROOT/'docs/STRATEGY.md').read_bytes() == strategy == (TREE/'docs/STRATEGY.md').read_bytes(),
            'Actual reviewed STRATEGY changed during checks')
    coverage = json.loads((TREE/report).read_text())
    structural = coverage['structural']
    require(coverage['glossary_entries'] == 631 and len(coverage['inventory']['modules']) == 717
            and coverage['hard_findings'] == coverage['advisory_findings'] == 0
            and structural['reviewed_entries'] == 631 and not structural['pending_source_verification']
            and not structural['unbound_source_reviews'] and not structural['stale_reviews'],
            'Strict coverage does not match the reviewed outcome')
    require(all(sha((TREE/p).read_bytes()) == h for p, h in coverage['input_sha256'].items()),
            'Strict coverage inputs changed after the check')
    require(all(sha((TREE/p).read_bytes()) == h == sha(git('show', CONFIG['source_commit'] + ':' + p))
                for p, h in source_hashes.items()), 'Signed glossary source changed')
    artifacts = {str(p.relative_to(out)): sha(p.read_bytes()) for p in out.rglob('*') if p.is_file()}
    readiness = {'source_commit': CONFIG['source_commit'], 'actual_session_observed': 951,
                 'strategy_sha256': sha(strategy), 'source_hashes': source_hashes, 'checks': checks,
                 'strategy_input_tip': CONFIG['strategy_input_tip'], 'recorded_at': now(),
                 'submitted_worker_tip': WORKER_TIP, 'worker_readiness_sha256': WORKER_READY_SHA,
                 'integration_authorization': CONFIG['integration_authorization'],
                 'generator_input_sha256': {name: sha(data) for name, data in PINNED_GENERATOR_INPUTS.items()},
                 'index_sha256': sha(PINNED_INDEX),
                 'artifact_sha256': artifacts,
                 'scope': 'Private actual951 integration validation of the exact submitted worker sources; no new Lean theorem/experiment count or public result. Preserve earlier948/951 worker evidence. Independent review, evidence commit and post-closeout STRATEGY gate remain required.'}
    record(out/'readiness.json', readiness)
    print(json.dumps({'readiness': bind(out/'readiness.json'),
                     'next': 'Independent review must bind this SHA and source_commit; commit evidence normally afterward.'}), flush=True)


if __name__ == '__main__':
    try:
        main()
    except (OSError, ValueError, KeyError, RuntimeError, subprocess.CalledProcessError) as exc:
        raise SystemExit('Integration validation refused or failed: ' + str(exc)) from exc
