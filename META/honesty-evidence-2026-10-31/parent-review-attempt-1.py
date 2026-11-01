#!/usr/bin/env python3
"""Read-only reconciliation of this worker's retained development evidence.

No tests/builds/checkers are rerun. The result is not release admission.
Large local originals or the adjacent archive are needed for complete readback.
"""
from pathlib import Path
import ast
import hashlib
import json
import subprocess
import tarfile

ROOT = Path(__file__).resolve().parents[2]
META = Path(__file__).resolve().parent


def sha(path):
    with Path(path).open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def read(relative):
    return json.loads((META / relative).read_text())


def main():
    checks = []
    inputs = {}

    def check(label, value):
        checks.append({'check': label, 'passed': bool(value)})

    for rel, field in (
        ('census/validation-final.json', 'source_sha256'),
        ('declarations/compiled-bound-final/receipt.json', 'source_hashes'),
        ('release/python-controls-final-2-receipt.json', 'source_sha256'),
    ):
        receipt = read(rel)
        inputs[rel] = sha(META / rel)
        check(rel + ': success', receipt.get('passed', receipt.get('all_passed')) is True)
        for name, expected in receipt[field].items():
            check(rel + ': ' + name, sha(ROOT / name) == expected)

    command_rows = read('census/validation-final.json')['checks']
    command_rows += read('declarations/final-controls-receipt.json')
    for row in command_rows:
        check('successful command: ' + ' '.join(row['command']), row['exit_code'] == 0)
        check('retained log: ' + row['log'], sha(ROOT / row['log']) == row['log_sha256'])
    release = read('release/python-controls-final-2-receipt.json')
    check('release controls log', sha(META / 'release' / release['log']) == release['log_sha256'])

    full = read('declarations/full-production-attempt-1/report.json')
    inputs['full_report'] = sha(META / 'declarations/full-production-attempt-1/report.json')
    check('full coverage', full['coverage']['complete'] is True
          and full['coverage']['declarations'] == 62475
          and len(full['coverage']['exported_modules']) == 1061)
    check('full report explicitly needs review', full['status'] == 'review_required'
          and full['violations'] == [] and full['unknown_reasons'] == [])
    for name, expected in full['instrument_sha256'].items():
        check('current export instrument: ' + name, sha(ROOT / name) == expected)

    contracts = json.loads((ROOT / 'verification/proof-contracts.json').read_text())['contracts']
    manifest = read('selected-manifest-474eab92.json')
    portfolio = read('portfolio-18-audit/report.json')
    check('18 matching roots', len(contracts) == 18 and
          [c['name'] for c in contracts] == manifest['theorems'] == portfolio['selected_theorems'])
    check('portfolio has no admission/policy failure', portfolio['status'] == 'review_required'
          and portfolio['violations'] == [] and portfolio['unknown_reasons'] == []
          and all(set(c['axioms']) <= {'propext', 'Classical.choice', 'Quot.sound'}
                  for c in portfolio['contracts']))
    check('portfolio contract bytes', portfolio['contracts_sha256'] == sha(ROOT / 'verification/proof-contracts.json'))
    scope = read('contract-scope-review.json')
    check('scope review is bound, not release approval', scope['report_sha256'] == sha(META / 'portfolio-18-audit/report.json')
          and scope['release_admission'] is False and scope['human_approval'] is False
          and len(scope['decisions']) == 18)

    source_paths = ['PhysProof', 'PhysProof.lean', 'lean-toolchain', 'lakefile.toml', 'lake-manifest.json']
    changed = subprocess.check_output(['git', 'status', '--porcelain', '--untracked-files=all', '--', *source_paths],
                                      cwd=ROOT, text=True)
    check('no production Lean or pin changes by worker', changed == '')
    check('whitespace', subprocess.run(['git', 'diff', '--check'], cwd=ROOT).returncode == 0)

    archive = read('large-development-evidence.json')
    check('local archive bytes', sha(META / archive['archive']) == archive['archive_sha256'])
    expected = {r['path']: r for r in archive['files']}
    seen = set()
    with tarfile.open(META / archive['archive'], 'r:gz') as stream:
        for member in stream:
            row = expected.get(member.name)
            valid = member.isfile() and member.name not in seen and row is not None
            check('archive member: ' + member.name, valid)
            if not valid:
                continue
            seen.add(member.name)
            data = stream.extractfile(member)
            check('archive hash: ' + member.name,
                  member.size == row['bytes'] and hashlib.file_digest(data, 'sha256').hexdigest() == row['sha256'])
    check('archive complete', seen == set(expected))

    python_files = sorted({name for rel, field in (
        ('census/validation-final.json', 'source_sha256'),
        ('declarations/compiled-bound-final/receipt.json', 'source_hashes'),
        ('release/python-controls-final-2-receipt.json', 'source_sha256'))
        for name in read(rel)[field] if name.endswith('.py')})
    for name in python_files:
        ast.parse((ROOT / name).read_text(), filename=name)
    check('Python AST parsing', bool(python_files))
    result = {'schema_version': 1, 'kind': 'worker-evidence-reconciliation',
              'passed': all(c['passed'] for c in checks), 'checks': checks,
              'input_receipt_sha256': inputs, 'verifier_sha256': sha(__file__),
              'production_base': '8662eb646037bcf304b973d225dbe65f7fb7b19a',
              'source_root': str(ROOT), 'new_kernel_execution': False,
              'release_admitted': False, 'public_artifact_transport_established': False,
              'scope': 'Readback of retained worker controls, source hashes, complete export, scope review and local archive. Not acceptance of later main or combined candidate.'}
    print(json.dumps(result, indent=2))
    return 0 if result['passed'] else 1


if __name__ == '__main__':
    raise SystemExit(main())
