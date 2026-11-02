#!/usr/bin/env python3
"""One bounded completion notice for one existing run; never approval or retry."""
import datetime as dt
import hashlib
import json
from pathlib import Path
import subprocess
import time

META = Path(__file__).resolve().parent
STATE = Path('/home/mischa/projects/PhysProof/.git/physproof-agent-mailbox')
CLI = '/home/mischa/.local/share/physproof-agent-mailbox/agent-mailbox.py'
SHA = '081be3365fb7fb281243f0c5e87e034b577febda'
TASK = 'release-final-acceptance-2026-11-01'
ATTEMPT = Path('/home/mischa/.codex/verification-runs/081be3365fb7-2026-11-01-attempt-2')


def now():
    return dt.datetime.now(dt.timezone.utc).isoformat()


def main():
    started = now()
    # At most fourteen hours; no timer service, cron, recurring job or second producer.
    deadline = time.monotonic() + 50400
    finish = META / 'launch-attempt-2-finish.json'
    observation = {'status': 'deadline_without_finish', 'exit_code': None}
    while time.monotonic() < deadline:
        if finish.is_file():
            try:
                data = finish.read_bytes()
                value = json.loads(data)
                if (value.get('source_commit') != SHA or value.get('task') != TASK
                        or value.get('status') != 'finished'
                        or type(value.get('exit_code')) is not int):
                    raise ValueError('Finish receipt identity or terminal status mismatch')
                observation = {'status': 'finish_observed', 'exit_code': value['exit_code'],
                               'finish_receipt_sha256': hashlib.sha256(data).hexdigest()}
            except (OSError, ValueError, TypeError, AttributeError) as exc:
                observation = {'status': 'invalid_finish_receipt', 'exit_code': None,
                               'error_class': type(exc).__name__}
            break
        time.sleep(10)

    body = (
        f'Completion observation for task {TASK}, fixed source {SHA}.\n'
        f'Status: {observation["status"]}; observed process exit: {observation["exit_code"]}.\n'
        f'Launcher receipt: {finish}\nAttempt bundle: {ATTEMPT}\n'
        'Read the actual capture, scheduler, checkout and phase receipts before judging the result. '
        'Raw exit 3 means review-required preparation only; it is not admission. '
        'Missing/malformed receipts or deadline expiry are not success. '
        'This relay ran no build, cleanup, retry, scientific review, integration or deployment. '
        'It sends this one notice through the installed mailbox to the existing Codex chat.\n'
    )
    body_path = META / 'completion-notice-attempt-2.txt'
    with body_path.open('x') as stream:
        stream.write(body)
    command = ['python3', CLI, '--state', str(STATE), 'send', '--sender', 'codex',
               '--recipient', 'codex', '--subject', 'Final acceptance attempt needs receipt review',
               '--body-file', str(body_path), '--task', TASK, '--sha', SHA,
               '--key', 'codex-081-attempt2-completion-notice-2026-11-01']
    result = {'schema_version': 1, 'kind': 'one-attempt-completion-notice',
              'started_at': started, 'observed_at': now(), 'task': TASK, 'source_commit': SHA,
              'observation': observation, 'argv': command, 'admission_established': False}
    try:
        sent = subprocess.run(command, capture_output=True, text=True, timeout=30)
        result.update(send_exit_code=sent.returncode, stdout=sent.stdout, stderr=sent.stderr)
    except subprocess.TimeoutExpired:
        # Outcome may be stored/queued already. Never duplicate or retry it here.
        result.update(send_exit_code=None, send_outcome='unknown_timeout')
    result['finished_at'] = now()
    with (META / 'completion-notice-attempt-2-receipt.json').open('x') as stream:
        json.dump(result, stream, indent=2)
        stream.write('\n')
    print(json.dumps({'observation': observation, 'send_exit_code': result.get('send_exit_code'),
                      'admission_established': False}))


if __name__ == '__main__':
    main()
