#!/usr/bin/env python3
"""Apply owner patch only in a temporary extracted fixture and exercise routing."""
import ast
import argparse
import contextlib
import hashlib
import importlib.util
import io
import json
from pathlib import Path
import subprocess
import sys
import tempfile
from unittest.mock import patch
import yaml

sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parents[3]
OUT = Path(__file__).resolve().parent
BASE = '6e341a1436d059a9c86ec545f910422becbad5ae'
PATCH = OUT / 'integration-wiring.patch'
PATHS = ('scripts/verify-checkout.py', 'Makefile', '.build.yml')
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--output', type=Path, default=OUT / 'integration-wiring-controls.json',
                    help='new create-only controls receipt; no Lean builds are run')
args = parser.parse_args()
assert not args.output.exists(), 'Use a new output path; previous receipts are immutable'


def sha(path): return hashlib.sha256(path.read_bytes()).hexdigest()


def write(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(value if isinstance(value, str) else json.dumps(value))


def command(root, argv, **kwargs):
    p = subprocess.run(argv, cwd=root, text=True, capture_output=True, **kwargs)
    assert p.returncode == 0, (argv, p.stdout, p.stderr)
    return p.stdout


def load(path):
    sys.path.insert(0, str(path.parent))
    try:
        spec = importlib.util.spec_from_file_location('wiring_fixture', path)
        module = importlib.util.module_from_spec(spec); spec.loader.exec_module(module)
        return module
    finally: sys.path.pop(0)


unchanged = {p: sha(ROOT / p) for p in PATHS}
frozen_validator = sha(ROOT / 'scripts/validate-proof-release.py')
checks = []
with tempfile.TemporaryDirectory(prefix='wiring-fixture-', dir=OUT) as temp:
    fixture = Path(temp) / 'checkout'
    fixture.mkdir()
    command(fixture, ['git', 'init', '-q'])
    for name in (*PATHS, 'scripts/repo_state.py'):
        write(fixture / name, command(ROOT, ['git', 'show', BASE + ':' + name]))
    command(fixture, ['git', 'apply', '--check', str(PATCH)])
    command(fixture, ['git', 'apply', str(PATCH)])
    command(fixture, ['git', 'diff', '--check'])
    ast.parse((fixture / 'scripts/verify-checkout.py').read_text())
    checks.append('patch applies to exact base and Python parses')
    tree = yaml.safe_load((fixture / '.build.yml').read_text())
    shell = next(row['verify'] for row in tree['tasks'] if 'verify' in row)
    command(fixture, ['bash', '-n'], input=shell)
    assert '--proof-evidence' in shell and 'exit "$rc"' in shell
    checks.append('CI YAML and shell parse; exit status retained')
    dry = command(fixture, ['make', '-n', 'test-proof-evidence'])
    assert all(name in dry for name in ('test-honesty-evidence.py', 'test-axiom-census-cache.py',
        'test-census-contract-root-module.py', 'test-proof-declaration-audit.py',
        'test-compiled-honesty.py', 'test-validate-proof-release.py'))
    command(fixture, ['make', '-n', 'proof-evidence-prepare', 'PROOF_EVIDENCE_OUTPUT=/external/review-fixture'])
    checks.append('Make targets route all six offline tests and external preparation')
    module = load(fixture / 'scripts/verify-checkout.py')
    plan = module.planned_steps(True, fixture / 'selected.json', fixture / 'output/selected-kernels')
    names = [name for name, _ in plan]
    assert names.index('selected-kernels') < names.index('compiled-census') < names.index('catalogue-classification')
    assert names.count('proof-evidence-tests') == 1
    assert dict(plan)['selected-kernels'][:3] == ['python3', 'scripts/verify-kernels.py', '--manifest']
    checks.append('selected runner preserved; compiled census precedes classifier')

    case_count = 0
    def run_case(status='review_required', declaration_exit=3, overrides=None, complete=True, omit_raw=False, main=False):
        global case_count
        case_count += 1
        output = fixture.parent / ('case-' + str(case_count))
        write(fixture / 'lean-toolchain', 'leanprover/lean4:v4.36.0-rc2\n')
        write(fixture / '.lake/envcheck-coverage.json', {'completed': True})
        write(fixture / '.envcheck-result', 'fixture only\n')
        def fake_step(name, argv, root, out, env):
            # Deliberately a routing fixture, not simulated proof acceptance.
            log = out / (name + '.log'); write(log, 'ROUTING FIXTURE ONLY\n')
            if name == 'selected-kernels': write(out / 'selected-kernels/receipt.json', {'fixture_only': True})
            if name == 'compiled-honesty-controls': write(out / 'compiled-honesty/receipt.json', {'fixture_only': True})
            if name == 'declaration-audit':
                for file in ('snapshot.json', 'source-artifact-binding.json', 'build.command.json',
                             'export.command.json', 'build.log', 'export.log'):
                    write(out / 'declarations' / file, 'FIXTURE ONLY\n')
                if not omit_raw: write(out / 'declarations/declarations.raw.jsonl', 'FIXTURE ONLY\n')
                write(out / 'declarations/report.json', {'status': status, 'passed': status == 'pass',
                    'semantic_review_needed': status != 'pass', 'coverage': {'complete': complete},
                    'violations': [], 'unknown_reasons': []})
            if name == 'release-census':
                for file in ('.axiom-closure-census.json', '.axiom-closure-pure.json'):
                    write(out / 'census' / file, {'fixture_only': True})
            code = declaration_exit if name == 'declaration-audit' else (overrides or {}).get(name, 0)
            return {'name': name, 'command': argv, 'exit_code': code, 'log': log.name, 'log_sha256': sha(log)}
        with patch.object(module, 'run_step', side_effect=fake_step):
            if not main:
                output.mkdir()
                return module.prepare_proof_evidence(output, {})
            argv = ['verify-checkout.py', '--output', str(output), '--kernel-manifest', str(fixture / 'selected.json'), '--proof-evidence']
            def fake_git(*args, **kwargs):
                if args == ('rev-parse', 'HEAD'): return '0' * 40
                if args == ('rev-parse', 'HEAD^{tree}'): return '1' * 40
                if args == ('rev-parse', '--is-shallow-repository'): return 'false'
                return ''
            with patch.object(sys, 'argv', argv), patch.object(module, 'git', side_effect=fake_git), \
                    patch.object(module, 'inputs', return_value={}), patch.object(module, 'dependencies', return_value=[]), \
                    patch.object(module, 'checker_identity', return_value={'available': True}), \
                    patch.object(module.repo_state, 'inventory', return_value=[]), contextlib.redirect_stdout(io.StringIO()):
                code = module.main()
            return code, json.loads((output / 'receipt.json').read_text())

    for status, code in [('review_required', 3), ('pass', 0)]:
        result = run_case(status, code)
        assert result['generation_passed'] is True
        assert result['semantic_review_status'] == 'review_required'
        assert result['release_admitted'] is False
        assert result['declaration_report_exit_code'] == code
        assert result['artifacts']
    checks.append('both initial review_required and structural pass retain external review requirement')
    for kwargs in [dict(status='unknown', declaration_exit=0), dict(status='fail', declaration_exit=1),
                   dict(status='pass', declaration_exit=3), dict(complete=False), dict(omit_raw=True),
                   dict(overrides={'release-census-status': 2}), dict(overrides={'compiled-honesty-controls': 1}),
                   dict(overrides={'ordinary-envcheck': 1})]:
        assert run_case(**kwargs)['generation_passed'] is False
    checks.append('eight malformed/incomplete/failed generation cases refuse readiness')
    code, receipt = run_case(main=True)
    assert code == 3 and receipt['exit_code'] == 3
    assert receipt['passed'] is True  # legacy build/tooling scope only
    assert receipt['overall_status'] == 'review_required' and receipt['publication_admitted'] is False
    assert receipt['proof_evidence']['steps'][1]['exit_code'] == 3
    checks.append('CLI returns 3 while preserving legacy build receipt and raw declaration exit 3')
    code, receipt = run_case(main=True, overrides={'ordinary-envcheck': 1})
    assert code == 1 and receipt['passed'] is False and receipt['overall_status'] == 'failed'
    checks.append('CLI returns 1 on actual proof-evidence generation failure')

assert unchanged == {p: sha(ROOT / p) for p in PATHS}, 'Actual owner files changed'
assert frozen_validator == sha(ROOT / 'scripts/validate-proof-release.py'), 'Frozen validator changed'
result = {'schema_version': 1, 'kind': 'integration-wiring-patch-controls', 'passed': True,
          'base_commit': BASE, 'patch_sha256': sha(PATCH), 'checks': checks, 'routing_cases': case_count,
          'actual_owner_files_unchanged': unchanged, 'frozen_validator_sha256': frozen_validator,
          'scope': 'Extracted fixture patch application, syntax and mocked routing controls only.',
          'lean_build_executed': False, 'integration_executed': False, 'publication_executed': False}
with args.output.open('x') as stream: json.dump(result, stream, indent=2); stream.write('\n')
print(json.dumps(result, indent=2))
