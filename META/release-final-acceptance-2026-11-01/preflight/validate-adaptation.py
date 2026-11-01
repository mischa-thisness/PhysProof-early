#!/usr/bin/env python3
"""Bounded wrapper controls only; never invoke the producer, clone or guard."""
import ast
import datetime as dt
import hashlib
import json
from pathlib import Path
import re
import subprocess
from types import SimpleNamespace

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
TARGET = 'a45df3cc18b83246bf5fa7a4647ba3ddd7583acd'


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def save(path, value):
    with path.open('x') as stream:
        json.dump(value, stream, indent=2)
        stream.write('\n')


def main():
    old_path = HERE / 'prepare-public-attempt.worker-only.py'
    new_path = HERE / 'prepare-public-attempt.py'
    old = ast.parse(old_path.read_text())
    new = ast.parse(new_path.read_text())
    for path in HERE.glob('*.py'):
        ast.parse(path.read_text(), filename=str(path))
        assert all(line == line.rstrip() for line in path.read_text().splitlines()), path
    old_helpers = {n.name: ast.dump(n) for n in old.body if isinstance(n, ast.FunctionDef) and n.name != 'main'}
    new_helpers = {n.name: ast.dump(n) for n in new.body if isinstance(n, ast.FunctionDef) and n.name != 'main'}
    assert old_helpers == new_helpers
    function = next(n for n in new.body if isinstance(n, ast.FunctionDef) and n.name == 'main')
    condition = next(n.test for n in function.body if isinstance(n, ast.If))
    selector = compile(ast.Expression(condition), str(new_path), 'eval')
    controls = []
    for branch, commit, accepted in [
        ('main', TARGET, True), ('codex/release-final-acceptance-2026-11-01', TARGET, True),
        ('main/other', TARGET, False), ('MAIN', TARGET, False),
        ('refs/heads/main', TARGET, False), ('gemini/reviewed', TARGET, False),
        ('claude/reviewed', TARGET, False), ('', TARGET, False),
        ('main', TARGET[:-1], False), ('main', TARGET.upper(), False),
    ]:
        observed = not eval(selector, {'re': re}, {'a': SimpleNamespace(branch=branch, commit=commit)})
        assert observed is accepted, (branch, commit, observed)
        controls.append({'branch': branch, 'commit': commit, 'accepted': observed, 'passed': True})
    environment = next(n.value for n in function.body if isinstance(n, ast.Assign)
                       and any(isinstance(t, ast.Name) and t.id == 'env' for t in n.targets))
    identity = next(value.value for key, value in zip(environment.keys, environment.values)
                    if isinstance(key, ast.Constant) and key.value == 'PHYSPROOF_AGENT')
    assert identity == 'Codex final acceptance worker'
    commands = []
    for label, argv in [
        ('help', ['python3', '-B', str(new_path.relative_to(ROOT)), '--help']),
        ('scheduler-gate-controls', ['python3', '-B', str((HERE / 'test-scheduler-gate.py').relative_to(ROOT))]),
    ]:
        start = dt.datetime.now(dt.timezone.utc).isoformat()
        result = subprocess.run(argv, cwd=ROOT, capture_output=True, timeout=30)
        stdout = HERE / (label + '.stdout.txt')
        stderr = HERE / (label + '.stderr.txt')
        with stdout.open('xb') as stream:
            stream.write(result.stdout)
        with stderr.open('xb') as stream:
            stream.write(result.stderr)
        commands.append({'argv': argv, 'cwd': str(ROOT), 'started_at': start,
                         'exit_code': result.returncode,
                         'stdout': stdout.name, 'stdout_sha256': sha(stdout),
                         'stderr': stderr.name, 'stderr_sha256': sha(stderr)})
        assert result.returncode == 0, label
        if label == 'scheduler-gate-controls':
            suite = json.loads(result.stdout)
            assert suite['all_passed'] is True and suite['control_count'] == 70
    record = {
        'schema_version': 1, 'kind': 'public-final-acceptance-wrapper-adaptation',
        'recorded_at': dt.datetime.now(dt.timezone.utc).isoformat(),
        'task': 'release-final-acceptance-2026-11-01', 'target_commit': TARGET,
        'target_public_branch': 'main',
        'target_public_url': 'https://git.sr.ht/~thisness-us/PhysProof-alpha',
        'agent': identity, 'passed': True, 'ast_and_whitespace': 'passed',
        'helper_functions_ast_unchanged': sorted(old_helpers),
        'existing_scheduler_controls_passed': 70, 'selector_controls': controls,
        'commands': commands,
        'artifact_sha256': {p.name: sha(p) for p in sorted(HERE.iterdir()) if p.is_file()},
        'boundaries': [
            'Only wrapper selector, identity and corresponding wording changed.',
            'No real clone, guard child, build, release admission or publication executed.',
            'Existing 70 controls use synthetic scheduler identities and actual schema; execution identity separately checked in AST.',
            'Prepared exit 3 remains review-required, with scheduler cleanup and completed capture required.',
            'Installed runtime trust and resource-advisory limitations remain unchanged.',
        ],
    }
    save(HERE / 'adaptation-receipt.json', record)
    print(json.dumps({'passed': True, 'existing_controls': 70, 'selector_controls': len(controls),
                      'wrapper_sha256': sha(new_path), 'receipt_sha256': sha(HERE / 'adaptation-receipt.json')}))


if __name__ == '__main__':
    main()
