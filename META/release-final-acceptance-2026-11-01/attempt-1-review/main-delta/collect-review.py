#!/usr/bin/env python3
"""Read fixed local Git objects and registry status; write only this review directory."""
import datetime as dt
import hashlib
import json
from pathlib import Path
import subprocess

ROOT = Path('/home/mischa/.codex/worktrees/release-final-acceptance-2026-11-01/PhysProof')
OUT = Path(__file__).resolve().parent
OLD = 'a45df3cc18b83246bf5fa7a4647ba3ddd7583acd'
NEW = '022dc74eaf0f4d0a2f78606fe618ca364761ddd4'
commands = []


def sha(data):
    return hashlib.sha256(data).hexdigest()


def save(name, value):
    with (OUT / name).open('x') as stream:
        json.dump(value, stream, indent=2)
        stream.write('\n')


def run(argv, label=None, allow_nonzero=False):
    result = subprocess.run(argv, cwd=ROOT, capture_output=True, timeout=40)
    row = {'argv': argv, 'cwd': str(ROOT), 'exit_code': result.returncode,
           'stdout_sha256': sha(result.stdout), 'stderr_sha256': sha(result.stderr)}
    if label:
        for channel in ('stdout', 'stderr'):
            name = label + '.' + channel + '.txt'
            with (OUT / name).open('xb') as stream:
                stream.write(getattr(result, channel))
            row[channel] = name
    commands.append(row)
    if not allow_nonzero and result.returncode:
        raise RuntimeError(f'Failed read-only command: {argv[0]}')
    return result


def git(*args, **kwargs):
    return run(['git', *args], **kwargs)


def inventory(commit):
    raw = git('ls-tree', '-rz', commit).stdout
    result = {}
    for record in raw.split(b'\0'):
        if not record:
            continue
        metadata, path = record.decode().split('\t', 1)
        mode, kind, oid = metadata.split()
        result[path] = {'mode': mode, 'kind': kind, 'object': oid}
    return result


def main():
    git('cat-file', '-t', NEW, label='new-object')
    ancestry = git('merge-base', '--is-ancestor', OLD, NEW, allow_nonzero=True).returncode == 0
    git('log', '--format=%H %P %s', OLD + '..' + NEW, label='history')
    names = git('diff', '--name-status', OLD, NEW, label='name-status').stdout.decode().splitlines()
    changes = [{'status': line.split('\t')[0], 'path': line.split('\t')[1]} for line in names]
    git('diff', '--numstat', OLD, NEW, label='numstat')
    git('diff', OLD, NEW, '--', 'scripts/build-decl-index.py', label='indexer-diff')
    metadata = git('show', '-s', '--format=%H%n%T%n%P%n%s', NEW, label='new-metadata').stdout.decode().splitlines()
    parents = metadata[2].split()
    signatures = {}
    for commit in [NEW, *parents]:
        check = git('verify-commit', '--raw', commit, label='signature-' + commit[:12], allow_nonzero=True)
        signatures[commit] = {'exit_code': check.returncode,
                              'validsig': [line for line in check.stderr.decode().splitlines() if 'VALIDSIG ' in line]}
    old, new = inventory(OLD), inventory(NEW)
    all_paths = set(old) | set(new)
    groups = {
        'production_lean': sorted(p for p in all_paths if p == 'PhysProof.lean' or p.startswith('PhysProof/') and p.endswith('.lean')),
        'all_lean_outside_meta': sorted(p for p in all_paths if p.endswith('.lean') and not p.startswith('META/')),
        'lean_and_dependency_pins': [p for p in ('lean-toolchain', 'lakefile.toml', 'lakefile.lean', 'lake-manifest.json') if p in all_paths],
        'verification_scope_and_contracts': sorted(p for p in all_paths if p.startswith('verification/')),
        'build_release_configuration': [p for p in ('Makefile', '.build.yml', 'dashboard/package.json', 'dashboard/package-lock.json', 'tests/package.json', 'tests/package-lock.json') if p in all_paths],
        'all_scripts': sorted(p for p in all_paths if p.startswith('scripts/')),
    }
    comparisons = {}
    for label, paths in groups.items():
        rows = [{'path': p, 'old': old.get(p), 'new': new.get(p), 'equal': old.get(p) == new.get(p)} for p in paths]
        save(label + '-inventory.json', rows)
        comparisons[label] = {'count': len(paths), 'equal': all(r['equal'] for r in rows),
                              'changed': [r['path'] for r in rows if not r['equal']],
                              'inventory': label + '-inventory.json'}
    scoped_names = json.loads(git('show', NEW + ':verification/selected-theorems.json').stdout)
    save('selected-manifest.json', scoped_names)
    evidence = {}
    for filename in ('receipt.json', 'validation-build.json', 'build-tail.log'):
        object_path = 'META/gemini-source-dashboard-integration-2026-11-01/' + filename
        data = git('show', NEW + ':' + object_path).stdout
        with (OUT / ('integration-' + filename)).open('xb') as stream:
            stream.write(data)
        evidence[object_path] = {'sha256': sha(data), 'retained_as': 'integration-' + filename}
    registry_data = run(['python3', 'scripts/coordination.py', 'status']).stdout
    registry = json.loads(registry_data)['tasks']
    registry = list(registry.values()) if isinstance(registry, dict) else registry
    wanted = {'source-dashboard-audit-2026-11-01', 'decl-index-unicode-2026-11-01',
              'atlas-frontier-truthfulness-2026-11-01', 'atlas-frontier-glossary-2026-11-01',
              'live-graph-truthfulness-2026-11-01', 'gemini-source-dashboard-integration-2026-11-01',
              'release-final-acceptance-2026-11-01'}
    rows = []
    for task in registry:
        if task.get('task') not in wanted:
            continue
        fields = ('task', 'state', 'disposition', 'head', 'tree', 'base', 'branch', 'owner', 'scopes', 'released_at')
        row = {k: task[k] for k in fields if k in task}
        row['terminal_history_metadata'] = [
            {k: event[k] for k in ('at', 'time', 'timestamp', 'action', 'event', 'state', 'head', 'origin_main', 'disposition') if k in event}
            for event in task.get('history', [])[-2:]]
        if task.get('head'):
            row['fixed_head_ancestor_of_new'] = git('merge-base', '--is-ancestor', task['head'], NEW, allow_nonzero=True).returncode == 0
        rows.append(row)
    save('registry-observation.json', {'observed_at': dt.datetime.now(dt.timezone.utc).isoformat(),
                                     'tasks': rows, 'requested_absent': sorted(wanted - {r['task'] for r in rows})})
    receipt = json.loads((OUT / 'integration-validation-build.json').read_text())
    tail = (OUT / 'integration-build-tail.log').read_bytes()
    result = {
        'schema_version': 1, 'kind': 'fixed-main-delta-review',
        'observed_at': dt.datetime.now(dt.timezone.utc).isoformat(),
        'attempt_source': OLD, 'new_commit': NEW, 'new_tree': metadata[1], 'parents': parents,
        'attempt_source_is_ancestor': ancestry, 'changed_path_count': len(changes),
        'changed_paths': changes, 'category_counts': {
            label: sum(r['path'].startswith(prefix) for r in changes)
            for label, prefix in [('meta', 'META/'), ('dashboard', 'dashboard/'), ('tests', 'tests/'), ('scripts', 'scripts/'), ('hidden_root', '.')]
        },
        'signatures': signatures, 'input_comparisons': comparisons, 'integration_evidence': evidence,
        'retained_build_tail_matches_receipt': sha(tail) == receipt.get('log_sha256'),
        'retained_build_source_revision': receipt.get('source_revision'),
        'full_build_log_not_retained_in_this_object': True,
        'judgment': {
            'old_attempt_invalidated_as_an_attempt_of_old_commit': False,
            'old_attempt_certifies_new_exact_commit': False,
            'lean_source_or_dependency_pin_change_found': False,
            'selected_scope_or_contract_change_found': False,
            'release_tooling_and_dashboard_tree_changed': True,
            'can_claim_same_tree': False,
            'requires_new_release_binding_and_changed_surface_validation': True,
        },
        'limits': ['Read-only local fixed-object and cooperative registry review; no fetch, build or test execution.',
                   'No independent public-ref or deployment readback in this review.',
                   'Matching Lean and pin blobs are content observations, not authorization to relabel receipts or bypass exact-commit gates.',
                   'Existing source-bound attempt should finish and retain its own receipts; how to validate a later source is a separate parent decision.'],
    }
    save('review.json', result)
    save('commands.json', commands)
    save('file-hashes.json', {p.name: sha(p.read_bytes()) for p in sorted(OUT.iterdir()) if p.is_file()})
    print(json.dumps({'changed_paths': len(changes), 'comparisons': comparisons,
                      'signature_exit': signatures[NEW]['exit_code'], 'review_sha256': sha((OUT / 'review.json').read_bytes())}, indent=2))


if __name__ == '__main__':
    main()
