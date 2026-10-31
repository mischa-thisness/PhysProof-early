#!/usr/bin/env python3
"""Bounded local rollout; preserve foreign hook settings and private backups."""
import argparse
import copy
import hashlib
import json
import os
from pathlib import Path
import shlex
import subprocess
import tempfile

RUNTIME = Path('/home/mischa/.local/share/physproof-agent-mailbox/agent-mailbox.py')
STATE = Path('/home/mischa/projects/PhysProof/.git/physproof-agent-mailbox')
CONFIGS = {'claude': Path('/home/mischa/.claude/settings.json'),
           'gemini': Path('/home/mischa/.gemini/config/hooks.json')}


def sha(data):
    return hashlib.sha256(data).hexdigest()


def hook_command(agent, runtime=RUNTIME, state=STATE):
    command = ['/usr/bin/timeout', '--kill-after=0.2s', '3.5s', 'python3', str(runtime), '--state', str(state),
               'hook', '--agent', agent]
    return ("mailbox_hook_output=$(" + shlex.join(command) + " 2>/dev/null) && "
            "printf '%s\\n' \"$mailbox_hook_output\" || printf '{}\\n'")


def patch_hooks(document, agent):
    result = copy.deepcopy(document)
    old = shlex.join(['python3', str(RUNTIME), '--state', str(STATE), 'hook', '--agent', agent])
    new = hook_command(agent)
    entries = []
    if agent == 'claude':
        for event in ('UserPromptSubmit', 'PostToolUse', 'Stop'):
            found = [h for group in result.get('hooks', {}).get(event, [])
                     for h in group.get('hooks', []) if h.get('command') in (old, new)]
            if len(found) != 1:
                raise ValueError(f'{event}: expected exactly one known mailbox command')
            entries.extend(found)
    else:
        entries = result.get('physproof-agent-mailbox', {}).get('PreInvocation', [])
        if len(entries) != 1 or entries[0].get('command') not in (old, new):
            raise ValueError('expected exactly one known Gemini mailbox command')
    for entry in entries:
        if entry.get('type') != 'command' or entry.get('timeout') != 5:
            raise ValueError('hook contract changed; inspect before installing')
        entry['command'] = new
    return result, len(entries)


def atomic_replace(path, old, new, mode):
    # Same-user cooperative compare-and-swap; not a lock against every writer.
    if path.read_bytes() != old:
        raise RuntimeError(f'{path}: changed since inspection; stopped')
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as out:
        temp = Path(out.name)
        out.write(new)
        out.flush()
        os.fsync(out.fileno())
    try:
        temp.chmod(mode)
        if path.read_bytes() != old:
            raise RuntimeError(f'{path}: changed before replacement; stopped')
        os.replace(temp, path)
    finally:
        temp.unlink(missing_ok=True)


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--source', type=Path, required=True)
    p.add_argument('--expected-source-sha', required=True)
    p.add_argument('--receipt', type=Path, required=True)
    p.add_argument('--apply', action='store_true')
    args = p.parse_args()
    source = args.source.read_bytes()
    if sha(source) != args.expected_source_sha:
        raise ValueError('reviewed source hash differs')
    compile(source, str(args.source), 'exec')
    changes = []
    for agent, path in CONFIGS.items():
        old = path.read_bytes()
        doc, count = patch_hooks(json.loads(old), agent)
        new = (json.dumps(doc, indent=2) + '\n').encode()
        changes.append((path, old, new, path.stat().st_mode & 0o777))
    changes.append((RUNTIME, RUNTIME.read_bytes(), source, RUNTIME.stat().st_mode & 0o777))
    backup = STATE / ('install-backup-' + args.expected_source_sha[:16])
    receipt = {'source': str(args.source.resolve()), 'source_sha256': sha(source),
               'mode': 'apply' if args.apply else 'dry-run', 'changes': [],
               'foreign_settings_preserved': True,
               'private_backup_directory': str(backup),
               'runtime_and_hook_file_install_is_not_host_reload_evidence': True}
    for index, (path, old, new, mode) in enumerate(changes):
        entry = {'path': str(path), 'before_sha256': sha(old), 'after_sha256': sha(new),
                 'before_mode': oct(path.stat().st_mode & 0o777), 'after_mode': oct(mode),
                 'applied': False, 'backup': str(backup / f'{index}.before')}
        receipt['changes'].append(entry)
    try:
        if args.apply:
            if backup.is_symlink():
                raise ValueError('backup directory must not be a symlink')
            backup.mkdir(mode=0o700, exist_ok=True)
            if not backup.is_dir() or backup.stat().st_uid != os.getuid():
                raise ValueError('backup directory is not owned by this user')
            backup.chmod(0o700)
            args.receipt.write_text(json.dumps(receipt, indent=2) + '\n')
            for entry, (path, old, new, mode) in zip(receipt['changes'], changes):
                receipt['phase'] = 'replace ' + str(path)
                saved = Path(entry['backup'])
                if saved.is_symlink():
                    raise ValueError('backup file must not be a symlink')
                try:
                    fd = os.open(saved, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
                    with os.fdopen(fd, 'wb') as f:
                        f.write(old)
                        f.flush()
                        os.fsync(f.fileno())
                except FileExistsError:
                    if not saved.is_file() or saved.stat().st_uid != os.getuid():
                        raise ValueError('backup file is not an owned regular file')
                    saved.chmod(0o600)
                    if saved.read_bytes() != old:
                        raise ValueError('backup already exists for different inputs; inspect before retry')
                atomic_replace(path, old, new, mode)
                entry['applied'] = path.read_bytes() == new
                args.receipt.write_text(json.dumps(receipt, indent=2) + '\n')
            receipt['phase'] = 'runtime status readback'
            check = subprocess.run(['python3', str(RUNTIME), '--state', str(STATE), 'status'],
                                   text=True, capture_output=True, timeout=10)
            receipt['runtime_status_exit_code'] = check.returncode
            if check.returncode:
                raise RuntimeError('installed runtime status failed')
            state = json.loads(check.stdout)
            receipt['runtime_status_routes'] = state['config']['routes']
        receipt['phase'] = 'complete'
    except Exception as exc:
        receipt['failure'] = {'phase': receipt.get('phase'), 'class': type(exc).__name__,
                              'message': str(exc)}
        raise
    finally:
        args.receipt.write_text(json.dumps(receipt, indent=2) + '\n')
    print(json.dumps(receipt, indent=2))
    if args.apply and receipt.get('runtime_status_exit_code'):
        raise SystemExit(1)


if __name__ == '__main__':
    main()
