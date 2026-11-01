#!/usr/bin/env python3
"""Bounded direct controls only: no guard process, Git mutation, clone or Lean."""
import ast
import copy
import hashlib
import importlib.util
import json
from pathlib import Path
import tempfile
from types import SimpleNamespace

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
spec = importlib.util.spec_from_file_location('planned_public_capture', HERE / 'prepare-public-attempt.py')
wrapper = importlib.util.module_from_spec(spec)
spec.loader.exec_module(wrapper)


def main():
    source = ROOT / 'META/honesty-evidence-2026-10-31/gemini-review/fixed-eec1/direct-37-receipt.json'
    original = json.loads(source.read_text())
    expected = {'task': 'synthetic-scheduler-gate-control', 'head': 'a' * 40,
                'worktree': '/synthetic/public-attempt/checkout',
                'command': ['python3', '-B', 'scripts/verify-checkout.py', '--output', '/synthetic/public-attempt/bundle',
                            '--kernel-manifest', 'verification/selected-theorems.json',
                            '--kernel-timeout', '21600', '--proof-evidence'],
                'seat': 'codex', 'agent': 'Codex acceptance worker', 'configured_workers': 2,
                'timeout_seconds': 28800, 'wait_timeout_seconds': 1800}
    terminal = {'schema_version': 1, 'status': 'failed', 'exit_code': 3,
                'cleanup_complete': True, 'residual_pids': [], 'timed_out': False,
                'signal': None, 'startup_error': None, 'subreaper_enabled': True,
                'subreaper_error': None, 'proc_discovery_errors': 0,
                'workers_mode': 'configured_advisory', 'actual_workers': None}
    fixture = {**original, **expected, **terminal}
    assert set(fixture) == set(original), 'Fixture must retain the actual guard schema'
    rows = []

    def check(name, passed, **detail):
        rows.append({'control': name, 'passed': bool(passed), **detail})
        assert passed, name

    check('actual-schema-exit3-positive', wrapper.scheduler_problems(fixture, expected) == [])
    for key, wanted in {**expected, **terminal}.items():
        absent = copy.deepcopy(fixture)
        del absent[key]
        check('missing-' + key, bool(wrapper.scheduler_problems(absent, expected)))
        changed = copy.deepcopy(fixture)
        wrong = (None if type(wanted) in (str, int, bool, list) else 'unexpected')
        changed[key] = wrong
        check('wrong-' + key, bool(wrapper.scheduler_problems(changed, expected)))
    for key, wrong in [('schema_version', True), ('exit_code', True), ('cleanup_complete', 1),
                       ('residual_pids', [12345]), ('timed_out', True), ('signal', 'SIGTERM'),
                       ('startup_error', 'OSError'), ('subreaper_enabled', False),
                       ('proc_discovery_errors', False), ('proc_discovery_errors', 1),
                       ('status', 'ok'), ('command', expected['command'] + ['--skip-bootstrap'])]:
        changed = copy.deepcopy(fixture)
        changed[key] = wrong
        check('strict-' + key + '-' + repr(wrong), bool(wrapper.scheduler_problems(changed, expected)))

    # Evaluate the prior wrapper's real prepared expression with an otherwise
    # complete checkout receipt, demonstrating why raw exit 3 alone was insufficient.
    old_source = HERE / 'prepare-public-attempt.before-scheduler-gate.py'
    tree = ast.parse(old_source.read_text())
    old_expression = next(node.value for node in ast.walk(tree) if isinstance(node, ast.Assign)
        and isinstance(node.value, ast.BoolOp) and 'raw == 3' in ast.unparse(node.value))
    receipt = {'exit_code': 3, 'passed': True, 'commit': expected['head'], 'tree': 'b' * 40,
               'bootstrap': True, 'preexisting_lake': False, 'overall_status': 'review_required',
               'publication_admitted': False, 'errors': []}
    nested = {'generation_passed': True, 'release_admitted': False, 'semantic_review_status': 'review_required',
              'errors': [], 'artifacts': {'retained': 'c' * 64}}
    declaration = [{'name': 'declaration-audit', 'exit_code': 3}]
    scope = {'raw': 3, 'receipt': receipt, 'nested': nested, 'steps': [{'exit_code': 0}],
             'phase_steps': declaration, 'declaration': declaration,
             'a': SimpleNamespace(commit=expected['head']), 'record': {'source_tree': 'b' * 40}}
    old_ready = bool(eval(compile(ast.Expression(old_expression), str(old_source), 'eval'), {}, scope))
    for key, value in [('cleanup_complete', False), ('residual_pids', [12345])]:
        bad = {**fixture, key: value}
        check('original-regression-' + key, old_ready and bool(wrapper.scheduler_problems(bad, expected)),
              old_wrapper_prepared=old_ready, corrected_scheduler_accepts=False, raw_producer_exit=3)

    controls = HERE / 'scheduler-gate-controls'
    controls.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(prefix='predicate-fixture-', dir=controls) as temporary:
        path = Path(temporary) / 'scheduler.json'
        check('missing-file', wrapper.read_scheduler_receipt(path, expected)['passed'] is False)
        for name, text in [('malformed', '{'), ('nonobject', '[]'), ('null', 'null'),
                           ('duplicate-key', '{"schema_version":1,"schema_version":1}'),
                           ('non-json-number', '{"schema_version":NaN}')]:
            path.write_text(text)
            check(name, wrapper.read_scheduler_receipt(path, expected)['passed'] is False)
        path.write_text(json.dumps(fixture))
        positive = wrapper.read_scheduler_receipt(path, expected)
        check('parsed-positive-and-hash', positive['passed'] is True and positive['sha256'] == hashlib.sha256(path.read_bytes()).hexdigest())
        link = Path(temporary) / 'link.json'
        link.symlink_to(path)
        check('symlink-rejected', wrapper.read_scheduler_receipt(link, expected)['passed'] is False)

    record = {'prepared': False, 'producer_raw_exit_code': 3, 'admitted': False}
    check('capture-success', wrapper.finish_capture(record, True, lambda: None) == 3
          and record['prepared'] is True and record['admitted'] is False)
    check('ineligible-capture', wrapper.finish_capture(record, False, lambda: None) == 1
          and record['prepared'] is False and record['producer_raw_exit_code'] == 3)

    def fail_capture():
        raise OSError('synthetic capture write failure')

    record['prepared'] = True
    try:
        wrapper.finish_capture(record, True, fail_capture)
    except OSError:
        check('capture-failure-clears-prepared', record['prepared'] is False
              and record['producer_raw_exit_code'] == 3 and record['admitted'] is False)
    else:
        raise AssertionError('Expected the capture-failure control to raise')
    print(json.dumps({'schema_version': 1, 'scope': 'Synthetic direct predicate/capture controls; no child build or guard process executed.',
        'actual_schema_source': str(source.relative_to(ROOT)), 'actual_schema_source_sha256': hashlib.sha256(source.read_bytes()).hexdigest(),
        'synthetic_schema1_exit3_fixture': fixture, 'previous_wrapper_sha256': hashlib.sha256(old_source.read_bytes()).hexdigest(),
        'current_wrapper_sha256': hashlib.sha256((HERE / 'prepare-public-attempt.py').read_bytes()).hexdigest(),
        'control_count': len(rows), 'all_passed': all(row['passed'] for row in rows), 'controls': rows}, indent=2))


if __name__ == '__main__':
    main()
