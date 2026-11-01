#!/usr/bin/env python3
"""PLANNED ONLY: one public-clone producer attempt, then stop for real review.

No push, main mutation, deployment, cleanup, review approval or release admission.
Parent must review this script and the final signed public source SHA first.
"""
import argparse
import datetime as dt
import hashlib
import json
import math
import os
from pathlib import Path
import re
import subprocess


def now():
    return dt.datetime.now(dt.timezone.utc).isoformat()


def sha(path):
    value = hashlib.sha256()
    with path.open('rb') as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b''):
            value.update(block)
    return value.hexdigest()


def save(path, value):
    with path.open('x') as stream:
        json.dump(value, stream, indent=2)
        stream.write('\n')


def scheduler_problems(receipt, expected):
    """Check the guard's actual schema-1 terminal receipt, not just child exit 3.

The guard labels a normal nonzero child exit (including review-required 3)
"failed". Cleanup must independently be complete before preparation is ready.
"""
    if type(receipt) is not dict:
        return ['Scheduler receipt is not a JSON object']
    required = {**expected, 'schema_version': 1, 'status': 'failed', 'exit_code': 3,
                'cleanup_complete': True, 'residual_pids': [], 'timed_out': False,
                'signal': None, 'startup_error': None, 'subreaper_enabled': True,
                'subreaper_error': None, 'proc_discovery_errors': 0,
                'workers_mode': 'configured_advisory', 'actual_workers': None}
    errors = []
    for key, wanted in required.items():
        if key not in receipt:
            errors.append(f'Scheduler receipt missing {key}')
        elif type(receipt[key]) is not type(wanted) or receipt[key] != wanted:
            errors.append(f'Scheduler receipt mismatch: {key}')
    return errors


def read_scheduler_receipt(path, expected):
    """Missing/malformed/duplicate-key receipts fail closed, retaining raw exit."""
    def unique(pairs):
        result = {}
        for key, value in pairs:
            if key in result:
                raise ValueError(f'Duplicate scheduler key: {key}')
            result[key] = value
        return result

    result = {'passed': False, 'sha256': None, 'errors': []}
    try:
        if path.is_symlink() or not path.is_file():
            raise ValueError('Scheduler receipt is missing or not a regular non-symlink file')
        data = path.read_bytes()
        result['sha256'] = hashlib.sha256(data).hexdigest()
        receipt = json.loads(data, object_pairs_hook=unique,
                             parse_constant=lambda value: (_ for _ in ()).throw(ValueError(value)))
        result['errors'] = scheduler_problems(receipt, expected)
        result['passed'] = not result['errors']
    except (OSError, ValueError, TypeError) as error:
        result['errors'].append(f'{type(error).__name__}: {error}')
    return result


def finish_capture(record, eligible, write_capture):
    """Only publish prepared=true after all required capture writes succeed."""
    record['prepared'] = False
    write_capture()
    record['prepared'] = bool(eligible)
    return 3 if record['prepared'] else 1


def positive_finite_seconds(value):
    """A whole-second duration that remains finite in subprocess deadline arithmetic."""
    try:
        seconds = int(value)
        if seconds < 1 or not math.isfinite(float(seconds)):
            raise ValueError
    except (ValueError, OverflowError):
        raise argparse.ArgumentTypeError('Timeout must be a positive finite integer number of seconds') from None
    return seconds


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--commit', required=True, help='final reviewed signed SHA, already on the selected public ref')
    p.add_argument('--branch', required=True, help='literal main or public codex/ worker branch, without refs/heads/')
    p.add_argument('--public-url', default='https://git.sr.ht/~thisness-us/PhysProof-alpha')
    p.add_argument('--attempt-root', type=Path, required=True, help='new absolute directory; never /tmp or inside a checkout')
    p.add_argument('--toolchain-root', type=Path, required=True)
    p.add_argument('--heavy-lock-dir', type=Path, required=True, help='existing shared host coordination directory, not the fresh clone .git')
    p.add_argument('--chrome', type=Path, default=Path('/usr/bin/google-chrome-stable'))
    p.add_argument('--task', required=True, help='actual parent-approved acceptance task ID')
    p.add_argument('--workers', type=int, default=2)
    p.add_argument('--total-timeout', type=positive_finite_seconds, default=28800,
                   help='independent whole-producer guard budget; select separately from kernel timeout')
    p.add_argument('--queue-timeout', type=positive_finite_seconds, default=1800)
    p.add_argument('--envcheck-timeout', type=positive_finite_seconds, default=7200)
    p.add_argument('--kernel-timeout', type=positive_finite_seconds, default=21600,
                   help='selected-kernel subprocess budget in seconds; does not enlarge the total guard budget')
    a = p.parse_args()
    if not re.fullmatch('[0-9a-f]{40}', a.commit) or not (a.branch == 'main' or a.branch.startswith('codex/')):
        p.error('An exact SHA and literal main or own codex/ worker ref are required')
    if a.public_url != 'https://git.sr.ht/~thisness-us/PhysProof-alpha':
        p.error('Only the currently approved anonymous HTTPS source is allowed')
    if not 1 <= a.workers <= 2 or min(a.total_timeout, a.queue_timeout, a.envcheck_timeout, a.kernel_timeout) < 1:
        p.error('This bounded host plan permits 1–2 workers and positive finite timeouts')
    attempt = a.attempt_root.parent.resolve() / a.attempt_root.name
    if not a.attempt_root.is_absolute() or attempt.exists() or attempt.is_symlink():
        p.error('Attempt root must be a new absolute path')
    if Path('/tmp') == attempt or Path('/tmp') in attempt.parents:
        p.error('Use a retained non-/tmp attempt directory')
    if not attempt.parent.is_dir() or any((x / '.git').exists() for x in attempt.parents):
        p.error('Existing attempt parent must be outside a Git checkout')
    prefix = a.toolchain_root.resolve()
    elan_home = prefix.parent.parent
    lock_dir = a.heavy_lock_dir.resolve()
    if not lock_dir.is_dir() or not (elan_home / 'bin/elan').is_file():
        p.error('Require the existing shared lock directory and installed elan home')
    for executable in ('lean', 'lake', 'leanexport', 'leanchecker', 'leanchecker-paranoid',
                       'lean4lean', 'nanoda_bin', 'con-leche', 'con-ron'):
        if not os.access(prefix / 'bin' / executable, os.X_OK):
            p.error(f'Missing pinned toolchain executable: {executable}')
    if not os.access(a.chrome, os.X_OK) or not os.access('/usr/bin/bwrap', os.X_OK):
        p.error('Require the explicit browser and bubblewrap executables')
    operator_home = os.environ.get('HOME')
    if operator_home and os.path.lexists(Path(operator_home) / '.netrc'):
        p.error('Operator .netrc exists; metadata-only check refuses credential-contaminated retrieval')

    attempt.mkdir(mode=0o700)
    npm_global_config = attempt / 'empty-npm-global.npmrc'
    with npm_global_config.open('x'):
        pass
    checkout, bundle = attempt / 'checkout', attempt / 'bundle'
    # Construct an allowlisted environment; never dump or inherit operator secrets,
    # Git credential/config injection, object alternates, proxy credentials or make flags.
    env = {'PATH': f'{prefix}/bin:{elan_home}/bin:/usr/bin:/bin',
           'ELAN_HOME': str(elan_home), 'LANG': 'C.UTF-8', 'LC_ALL': 'C.UTF-8', 'TZ': 'UTC',
           'GIT_CONFIG_GLOBAL': '/dev/null', 'GIT_CONFIG_NOSYSTEM': '1', 'GIT_TERMINAL_PROMPT': '0',
           'GIT_NO_REPLACE_OBJECTS': '1', 'GIT_CONFIG_COUNT': '1',
           'GIT_CONFIG_KEY_0': 'credential.helper', 'GIT_CONFIG_VALUE_0': '',
           'PYTHONNOUSERSITE': '1', 'PYTHONDONTWRITEBYTECODE': '1',
           'PHYSPROOF_AGENT': 'Codex final acceptance worker', 'PHYSPROOF_SEAT': 'codex',
           'PHYSPROOF_INVESTIGATION_ID': a.task, 'PHYSPROOF_COORDINATION_ROLE': 'worker',
           'PHYSPROOF_HEAVY_LOCK_DIR': str(lock_dir), 'LAKE_NO_EMIT': '1',
           'LEAN_NUM_THREADS': '2', 'ENVCHECK_WORKERS': str(a.workers),
           'ENVCHECK_TIMEOUT': str(a.envcheck_timeout),
           # npm rejects loading the very same path as both user and global config.
           'npm_config_userconfig': '/dev/null', 'npm_config_globalconfig': str(npm_global_config),
           'PUPPETEER_EXECUTABLE_PATH': str(a.chrome.resolve()), 'PUPPETEER_SKIP_DOWNLOAD': 'true'}
    if operator_home is not None:
        env['HOME'] = operator_home  # Preserve the actual operator value; never repurpose HOME.
    record = {'schema_version': 1, 'kind': 'public-attempt-capture', 'started_at': now(),
              'requested_commit': a.commit, 'requested_branch': a.branch, 'public_url': a.public_url,
              'capture_script_sha256': sha(Path(__file__)), 'environment_allowlist': env,
              'timeout_budgets_seconds': {'kernel': a.kernel_timeout, 'total': a.total_timeout,
                                          'queue': a.queue_timeout, 'envcheck': a.envcheck_timeout},
              'resource_scope': 'LEAN_NUM_THREADS=2 is requested, not a measured Lake-job/RSS cap; shared guard is cooperative and envcheck has its own worker count.',
              'commands': [], 'producer_raw_exit_code': None, 'prepared': False,
              'admitted': False, 'errors': []}

    def run(argv, cwd, log, timeout=None):
        started = now()
        with log.open('ab') as stream:
            stream.write((json.dumps({'argv': argv, 'cwd': str(cwd), 'started_at': started}) + '\n').encode())
            stream.flush()
            try:
                result = subprocess.run(argv, cwd=cwd, env=env, stdout=stream,
                                        stderr=subprocess.STDOUT, timeout=timeout)
                code = result.returncode
            except subprocess.TimeoutExpired:
                code = 124
        record['commands'].append({'argv': argv, 'cwd': str(cwd), 'started_at': started,
                                   'finished_at': now(), 'exit_code': code, 'log': log.name})
        return code

    def read_git(*args):
        argv = ['/usr/bin/git', *args]
        result = subprocess.run(argv, cwd=checkout, env=env, capture_output=True, text=True, timeout=30)
        with (attempt / 'clone.log').open('a') as stream:
            stream.write(json.dumps({'argv': argv, 'cwd': str(checkout), 'exit_code': result.returncode}) + '\n')
            stream.write(result.stdout + result.stderr)
        record['commands'].append({'argv': argv, 'cwd': str(checkout), 'exit_code': result.returncode,
                                   'stdout': result.stdout, 'stderr': result.stderr, 'log': 'clone.log'})
        if result.returncode:
            raise RuntimeError('Public checkout Git inspection failed')
        return result.stdout.strip()

    code = 1
    try:
        # Full history/all advertised public refs; no local clone, shallow option,
        # reference repository, alternate object directory or private fetch.
        if run(['/usr/bin/git', 'clone', '--no-local', a.public_url, str(checkout)],
               attempt, attempt / 'clone.log', 1800):
            raise RuntimeError('Anonymous public clone failed')
        if read_git('rev-parse', '--verify', f'refs/remotes/origin/{a.branch}') != a.commit:
            raise RuntimeError('Selected public ref does not equal the reviewed SHA')
        if run(['/usr/bin/git', 'checkout', '--detach', a.commit], checkout, attempt / 'clone.log', 60):
            raise RuntimeError('Exact public checkout failed')
        if read_git('rev-parse', 'HEAD') != a.commit or read_git('status', '--porcelain', '--untracked-files=all'):
            raise RuntimeError('Checkout is dirty or not at the requested SHA')
        if read_git('rev-parse', '--is-shallow-repository') != 'false':
            raise RuntimeError('Unexpected shallow checkout')
        if read_git('remote', 'get-url', 'origin') != a.public_url:
            raise RuntimeError('Unexpected public remote URL')
        if (checkout / '.lake').exists() or (checkout / '.git/objects/info/alternates').exists():
            raise RuntimeError('Preexisting compilation cache or object alternate')
        record['source_tree'] = read_git('rev-parse', 'HEAD^{tree}')
        read_git('config', '--local', '--list')  # new anonymous clone metadata only
        if (checkout / 'lean-toolchain').read_text().strip() != 'leanprover/lean4:v4.36.0-rc2':
            raise RuntimeError('This plan requires the reviewed RC2 pin; re-review a changed toolchain')
        allowed_urls = {
            'https://git.sr.ht/~thisness-us/Lean-QuantumInfo',
            'https://github.com/leanprover-community/mathlib4',
            'https://github.com/leanprover-community/plausible',
            'https://github.com/leanprover-community/LeanSearchClient',
            'https://github.com/leanprover-community/import-graph',
            'https://github.com/leanprover-community/ProofWidgets4',
            'https://github.com/leanprover-community/aesop',
            'https://github.com/leanprover-community/quote4',
            'https://github.com/leanprover-community/batteries',
            'https://github.com/leanprover/lean4-cli'}
        packages = json.loads((checkout / 'lake-manifest.json').read_text())['packages']
        if not all(row.get('type') == 'git' and row.get('url') in allowed_urls for row in packages):
            raise RuntimeError('Dependency retrieval changed; review it before a public-only claim')
        if run(['/usr/bin/bwrap', '--ro-bind', '/', '/', '--tmpfs', '/home', '--tmpfs', '/root',
                '--proc', '/proc', '--dev', '/dev', '--unshare-all', '--die-with-parent',
                '--new-session', '--', '/usr/bin/true'], attempt, attempt / 'namespace-probe.log', 15):
            raise RuntimeError('Required sandbox namespaces are unavailable')
        producer_command = ['python3', '-B', 'scripts/verify-checkout.py', '--output', str(bundle),
                            '--kernel-manifest', 'verification/selected-theorems.json',
                            '--kernel-timeout', str(a.kernel_timeout), '--proof-evidence']
        command = ['bash', 'scripts/heavy-job-guard.sh', '--task', a.task, '--seat', 'codex',
                   '--workers', str(a.workers), '--timeout', str(a.total_timeout),
                   '--wait-timeout', str(a.queue_timeout), '--receipt', str(attempt / 'scheduler-receipt.json'),
                   '--', *producer_command]
        # Guard owns timeout/process cleanup. Do not impose a competing direct-child wait/kill.
        raw = run(command, checkout, attempt / 'producer.log')
        record['producer_raw_exit_code'] = raw
        record['scheduler_verification'] = read_scheduler_receipt(attempt / 'scheduler-receipt.json', {
            'task': a.task, 'head': a.commit, 'worktree': str(checkout), 'command': producer_command,
            'seat': 'codex', 'agent': env['PHYSPROOF_AGENT'], 'configured_workers': a.workers,
            'timeout_seconds': a.total_timeout, 'wait_timeout_seconds': a.queue_timeout})
        record['errors'].extend(record['scheduler_verification']['errors'])
        receipt_path = bundle / 'receipt.json'
        if not receipt_path.is_file():
            raise RuntimeError('Producer did not finish a checkout receipt')
        receipt = json.loads(receipt_path.read_text())
        nested = receipt.get('proof_evidence', {})
        steps = receipt.get('steps', [])
        phase_steps = nested.get('steps', [])
        declaration = [row for row in phase_steps if row.get('name') == 'declaration-audit']
        eligible = (record['scheduler_verification']['passed'] and raw == 3
            and receipt.get('exit_code') == 3 and receipt.get('passed') is True
            and receipt.get('commit') == a.commit and receipt.get('tree') == record['source_tree']
            and receipt.get('bootstrap') is True and receipt.get('preexisting_lake') is False
            and receipt.get('overall_status') == 'review_required' and receipt.get('publication_admitted') is False
            and receipt.get('errors') == [] and steps and all(row.get('exit_code') == 0 for row in steps)
            and nested.get('generation_passed') is True and nested.get('release_admitted') is False
            and nested.get('semantic_review_status') == 'review_required' and nested.get('errors') == []
            and bool(nested.get('artifacts')) and len(declaration) == 1 and declaration[0].get('exit_code') in (0, 3)
            and all(row.get('exit_code') == 0 for row in phase_steps if row.get('name') != 'declaration-audit'))

        def write_capture():
            (bundle / 'clone.log').write_bytes((attempt / 'clone.log').read_bytes())
            save(bundle / 'public-clone-provenance.captured.json', {
                'schema_version': 1, 'kind': 'public-clone-provenance', 'source_url': a.public_url,
                'source_commit': a.commit, 'source_tree': record['source_tree'],
                'checkout_receipt_sha256': sha(receipt_path), 'public_only': True,
                'git_config_isolated': True, 'private_fetch_used': False,
                'clone_log': {'path': 'clone.log', 'sha256': sha(bundle / 'clone.log')},
                'reviewer': None, 'review_status': 'pending',
                'boundary': 'Captured execution facts; requires an actual reviewer. No off-LAN or remote-CI claim.'})

        code = finish_capture(record, eligible, write_capture)
        if not record['prepared']:
            record['errors'].append('Producer failed or did not reach the complete review-required state')
    except Exception as error:
        record['prepared'] = False
        code = 1
        record['errors'].append(f'{type(error).__name__}: {error}')
    finally:
        record['finished_at'] = now()
        record['artifact_sha256'] = {name: sha(attempt / name) for name in
            ('empty-npm-global.npmrc', 'clone.log', 'namespace-probe.log', 'producer.log', 'scheduler-receipt.json')
            if (attempt / name).is_file()}
        save(attempt / 'capture-receipt.json', record)
    print(json.dumps({'attempt_root': str(attempt), 'prepared': record['prepared'],
                      'producer_raw_exit_code': record['producer_raw_exit_code'], 'admitted': False,
                      'errors': record['errors']}))
    return code


if __name__ == '__main__':
    raise SystemExit(main())
