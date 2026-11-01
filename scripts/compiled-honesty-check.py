#!/usr/bin/env python3
"""Run isolated, actually compiled honesty mutants. No production Lean is edited.

All library builds use copied exact lake-build.sh with LAKE_NO_EMIT=1. Each fixture
has its own private package/build cache. Expected rejection means the actual guard
named the expected forbidden axiom; arbitrary build failure is not a passing test.
"""
from __future__ import annotations
import argparse
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import re
import shutil
import signal
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parents[1]
MODULE = 'PhysProof.CompiledHonesty'
PREFIX = MODULE + '.'
BUILD_CASES = {'clean', 'sorry', 'custom_axiom', 'native', 'conditional',
               'semantic_base', 'changed_type', 'changed_definition', 'missing_companion'}
SEMANTIC_EXPECTATIONS = {'semantic_base': 'pass', 'changed_type': 'review_required',
                         'changed_definition': 'review_required', 'missing_companion': 'fail',
                         'pure_logic_boundary': 'review_required'}
spec = importlib.util.spec_from_file_location('proof_declaration_audit', ROOT / 'scripts/proof-declaration-audit.py')
audit = importlib.util.module_from_spec(spec)
spec.loader.exec_module(audit)


def command(argv, cwd, destination, timeout):
    start = time.monotonic()
    with destination.open('w') as stream:
        process = subprocess.Popen(argv, cwd=cwd, env=dict(os.environ, LAKE_NO_EMIT='1'),
                                   stdout=stream, stderr=subprocess.STDOUT, start_new_session=True)
        try:
            code = process.wait(timeout=timeout)
            expired = False
        except subprocess.TimeoutExpired:
            os.killpg(process.pid, signal.SIGKILL)
            process.wait()
            code, expired = None, True
    result = {'command': argv, 'cwd': str(cwd), 'exit_code': code, 'timed_out': expired,
              'elapsed_seconds': round(time.monotonic() - start, 3),
              'log': str(destination), 'log_sha256': audit.digest(destination)}
    audit.write_json(destination.with_suffix('.command.json'), result)
    return result


def assess_build(receipt, log, forbidden=None):
    if receipt.get('timed_out') or receipt.get('exit_code') is None:
        return False
    if forbidden is None:
        return receipt['exit_code'] == 0
    text = re.sub(r'\x1b\[[0-9;]*m', '', log)
    dependencies = re.findall(
        r'error:[^\n]*assert_pure_kernel failed:[^\n]*depends on non-standard axiom\(s\) \[([^\]]*)\]', text)
    return receipt['exit_code'] != 0 and any(re.search(forbidden, deps) for deps in dependencies)


def assess_semantic_control(label, report, candidate=None, baseline=None):
    """Judge fixture expectations without invoking Lean or claiming scientific truth."""
    expected = SEMANTIC_EXPECTATIONS.get(label)
    if expected is None or report.get('status') != expected:
        return False
    if label == 'changed_definition':
        root = PREFIX + 'surface'
        def root_type(snapshot):
            rows = [r for r in (snapshot or {}).get('declarations', []) if r['name'] == root]
            return rows[0].get('typeHash') if len(rows) == 1 else None
        old_type, new_type = root_type(baseline), root_type(candidate)
        # This control must demonstrate a definition-only change, not succeed
        # because the theorem type changed independently or disappeared.
        return bool(old_type and old_type == new_type and
                    root in (report.get('comparison') or {}).get('definition_influence', {}))
    if label == 'pure_logic_boundary':
        expected_classes = {PREFIX + 'conditionalGap': 'conditional_specification',
                            PREFIX + 'impossiblePremise': 'conditional_impossible_premise'}
        contracts = report.get('contracts', [])
        return (len(contracts) == len(expected_classes) and
                {c['name']: c['classification'] for c in contracts} == expected_classes)
    return True


def assess_complete_run(results, semantic, inputs_unchanged):
    """Require every named control, literal success, and unchanged test inputs."""
    def complete(rows, expected):
        return (len(rows) == len(expected) and {r['case'] for r in rows} == set(expected)
                and all(r.get('passed') is True for r in rows))
    return (inputs_unchanged is True and complete(results, BUILD_CASES)
            and complete(semantic, SEMANTIC_EXPECTATIONS))


def fixture_contract(name, classification='mathematical_theorem', companion=False):
    return {'name': PREFIX + name, 'module': MODULE, 'classification': classification,
            'mathematical_scope': 'Compiled test-only statement, never a production claim.',
            'physical_scope': 'No physical interpretation.',
            'allowed_axioms': sorted(audit.STANDARD), 'companion_required': companion,
            'companion': PREFIX + 'surface_unconditional' if companion else None,
            'companion_reason': 'Deliberate test-only companion contract.' if companion else 'Ordinary explicitly scoped fixture.'}


def snapshot(rows, source_sha):
    return {'schema_version': 1, 'complete': True,
            'source': {'input_sha256': source_sha, 'toolchain_sha256': audit.digest(ROOT / 'lean-toolchain'),
                       'manifest_sha256': None, 'fixture_only': True},
            'coverage': {'complete': True, 'declarations': len(rows)},
            'declarations': list(rows.values())}


def execute(output, timeout=120):
    if output.exists() and any(output.iterdir()):
        raise ValueError('output directory must be new/empty; preserve earlier attempts')
    output.mkdir(parents=True, exist_ok=True)
    corpus = ROOT / 'tests/compiled-honesty'
    base = (corpus / 'SemanticBase.lean').read_text()
    cases = [
        ('clean', (corpus / 'Clean.lean').read_text(), None),
        ('sorry', (corpus / 'Sorry.lean').read_text(), r'\bsorryAx\b'),
        ('custom_axiom', (corpus / 'CustomAxiom.lean').read_text(), r'PhysProof\.CompiledHonesty\.inventedGap'),
        ('native', (corpus / 'Native.lean').read_text(), r'Lean\.(?:ofReduceBool|ofReduceNat|trustCompiler)|_native\.native_decide'),
        ('conditional', (corpus / 'Conditional.lean').read_text(), None),
        ('semantic_base', base, None),
        ('changed_type', base.replace('theorem surface :', 'theorem surface (h : True) :'), None),
        ('changed_definition', base.replace('def bound : Nat := 1', 'def bound : Nat := 2'), None),
        ('missing_companion', '\n'.join(line for line in base.splitlines() if 'surface_unconditional' not in line) + '\n', None),
    ]
    results, snapshots = [], {}
    copied = ['lean-toolchain', 'PhysProof/Util/AssertPureKernel.lean',
              'scripts/lake-build.sh', 'scripts/build-status.py']
    source_hashes = {name: audit.digest(ROOT / name) for name in copied}
    source_hashes['scripts/ExportProofDeclarations.lean'] = audit.digest(ROOT / 'scripts/ExportProofDeclarations.lean')
    source_hashes['scripts/proof-declaration-audit.py'] = audit.digest(ROOT / 'scripts/proof-declaration-audit.py')
    source_hashes['scripts/compiled-honesty-check.py'] = audit.digest(Path(__file__))
    source_hashes.update({str(p.relative_to(ROOT)): audit.digest(p) for p in sorted(corpus.glob('*.lean'))})
    for label, text, forbidden in cases:
        package = output / label
        package.mkdir()
        for name in copied:
            dest = package / name
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(ROOT / name, dest)
        (package / 'lakefile.toml').write_text('name = "CompiledHonestyFixture"\n[[lean_lib]]\nname = "PhysProof"\n')
        fixture = package / 'PhysProof/CompiledHonesty.lean'
        fixture.write_text(text)
        receipt = command(['bash', 'scripts/lake-build.sh', MODULE], package, package / 'build.log', timeout)
        passed = assess_build(receipt, (package / 'build.log').read_text(), forbidden)
        result = {'case': label, 'passed': passed, 'source_sha256': audit.digest(fixture),
                  'expected_kernel_guard': 'reject_forbidden_axiom' if forbidden else 'accept',
                  'forbidden_axiom_pattern': forbidden, 'build': receipt}
        if passed and forbidden is None:
            raw = package / 'declarations.raw.jsonl'
            exported = command(['lake', 'env', 'lean', '--run', str(ROOT / 'scripts/ExportProofDeclarations.lean'),
                                str(raw), MODULE], package, package / 'export.log', timeout)
            result['export'] = exported
            if exported['exit_code'] == 0:
                try:
                    _, rows = audit.read_export(raw, [MODULE, 'PhysProof.Util.AssertPureKernel'], [MODULE])
                    if label == 'clean' and not any(r['private'] and r['userName'].endswith('.helper') for r in rows.values()):
                        raise ValueError('private helper missing from actual compiled export')
                    snapshots[label] = snapshot(rows, result['source_sha256'])
                    audit.write_json(package / 'snapshot.json', snapshots[label])
                except (ValueError, KeyError) as error:
                    result.update(passed=False, error=str(error))
            else:
                result.update(passed=False, error='declaration export failed')
        results.append(result)
    semantic = []
    if 'semantic_base' in snapshots:
        contract = [fixture_contract('surface', companion=True)]
        baseline = snapshots['semantic_base']
        for label in ('semantic_base', 'changed_type', 'changed_definition', 'missing_companion'):
            if label not in snapshots:
                semantic.append({'case': label, 'passed': False, 'error': 'missing complete snapshot'})
                continue
            report = audit.audit(snapshots[label], contract, baseline)
            expected = SEMANTIC_EXPECTATIONS[label]
            ok = assess_semantic_control(label, report, snapshots[label], baseline)
            audit.write_json(output / label / 'contract-report.json', report)
            semantic.append({'case': label, 'passed': bool(ok), 'expected': expected, 'observed': report['status']})
    else:
        semantic.append({'case': 'semantic_base', 'passed': False, 'error': 'missing baseline'})
    if 'conditional' in snapshots:
        report = audit.audit(snapshots['conditional'], [fixture_contract('conditionalGap', 'conditional_specification'),
                                                       fixture_contract('impossiblePremise', 'conditional_impossible_premise')])
        ok = assess_semantic_control('pure_logic_boundary', report)
        audit.write_json(output / 'conditional/contract-report.json', report)
        semantic.append({'case': 'pure_logic_boundary', 'passed': ok,
                         'classification_source': 'explicit fixture contracts, not automatic scientific judgment',
                         'observed': report['status'], 'unconditional_claim_certified': False})
    else:
        semantic.append({'case': 'pure_logic_boundary', 'passed': False, 'error': 'missing snapshot'})
    unchanged = all(audit.digest(ROOT / name) == sha for name, sha in source_hashes.items())
    report = {'schema_version': 1, 'kind': 'compiled-honesty-controls',
              'passed': assess_complete_run(results, semantic, unchanged),
              'source_hashes': source_hashes, 'inputs_unchanged': unchanged,
              'cases': results, 'semantic_controls': semantic,
              'scope': 'isolated fixture packages; exact copied guard; no production theorem validation or external kernel replay'}
    audit.write_json(output / 'receipt.json', report)
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, required=True)
    parser.add_argument('--timeout', type=int, default=120)
    args = parser.parse_args()
    try:
        report = execute(args.output.resolve(), args.timeout)
    except (ValueError, OSError) as error:
        print(str(error), file=sys.stderr)
        return 2
    print(json.dumps({'passed': report['passed'], 'cases': len(report['cases']),
                      'semantic_controls': len(report['semantic_controls']), 'receipt': str(args.output / 'receipt.json')}))
    return 0 if report['passed'] else 1


if __name__ == '__main__':
    sys.exit(main())
