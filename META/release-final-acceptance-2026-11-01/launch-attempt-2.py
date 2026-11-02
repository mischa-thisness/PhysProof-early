#!/usr/bin/env python3
"""Launch one reviewed acceptance attempt and retain its actual process result."""
import datetime as dt
import hashlib
import json
from pathlib import Path
import subprocess

META = Path(__file__).resolve().parent
ROOT = META.parent.parent
SOURCE = '081be3365fb7fb281243f0c5e87e034b577febda'
TASK = 'release-final-acceptance-2026-11-01'
ATTEMPT = '/home/mischa/.codex/verification-runs/081be3365fb7-2026-11-01-attempt-2'
WRAPPER = META / 'preflight-attempt-2/prepare-public-attempt.py'
WRAPPER_SHA = '89098199d25da42df8ce502731af5ea488ff1a93c049745d46d5a2effddc0971'
SCOPE = 'physproof-acceptance-081be336-20261101-2'


def now():
    return dt.datetime.now(dt.timezone.utc).isoformat()


def main():
    if hashlib.sha256(WRAPPER.read_bytes()).hexdigest() != WRAPPER_SHA:
        raise RuntimeError('Reviewed wrapper bytes changed; refuse launch')
    if Path(ATTEMPT).exists() or Path(ATTEMPT).is_symlink():
        raise RuntimeError('Attempt directory already exists; refuse reuse')
    command = ['systemd-run', '--user', '--scope', '--unit=' + SCOPE,
        '--property=MemoryAccounting=yes', '--property=MemoryHigh=32G', '--property=MemoryMax=48G',
        '--', 'python3', '-B', str(WRAPPER), '--commit', SOURCE, '--branch', 'main',
        '--attempt-root', ATTEMPT,
        '--toolchain-root', '/home/mischa/.elan/toolchains/leanprover--lean4---v4.36.0-rc2',
        '--heavy-lock-dir', '/home/mischa/projects/PhysProof/.git/physproof-coordination',
        '--chrome', '/usr/bin/google-chrome-stable', '--task', TASK, '--workers', '2',
        '--kernel-timeout', '21600', '--envcheck-timeout', '7200',
        '--total-timeout', '43200', '--queue-timeout', '1800']
    record = {'schema_version': 1, 'kind': 'actual-one-shot-launch', 'task': TASK,
        'source_commit': SOURCE, 'wrapper_sha256': WRAPPER_SHA, 'cwd': str(ROOT),
        'argv': command, 'attempt_root': ATTEMPT, 'started_at': now(), 'status': 'started'}
    log = META / 'launch-attempt-2.log'
    finish = META / 'launch-attempt-2-finish.json'
    if finish.exists() or finish.is_symlink():
        raise RuntimeError('Terminal receipt already exists; refuse overwrite')
    with log.open('xb') as stream:
        with (META / 'launch-attempt-2-start.json').open('x') as output:
            json.dump(record, output, indent=2)
            output.write('\n')
        try:
            result = subprocess.run(command, cwd=ROOT, stdout=stream, stderr=subprocess.STDOUT)
            record.update(status='finished', finished_at=now(), exit_code=result.returncode)
        except OSError as error:
            record.update(status='finished', finished_at=now(), exit_code=1,
                          launcher_error=type(error).__name__)
    record['log_sha256'] = hashlib.sha256(log.read_bytes()).hexdigest()
    with finish.open('x') as output:
        json.dump(record, output, indent=2)
        output.write('\n')
    print(json.dumps({'status': record['status'], 'source_commit': SOURCE,
                      'exit_code': record['exit_code'], 'receipt': str(finish)}))
    return record['exit_code']


if __name__ == '__main__':
    raise SystemExit(main())
