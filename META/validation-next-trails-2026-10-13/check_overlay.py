#!/usr/bin/env python3
"""Check scoped metadata against exact submitted proof blobs without editing canonical stores."""
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[2]
HERE = Path(__file__).resolve().parent
DEPENDENCIES = json.loads((HERE / 'dependencies.json').read_text())

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def run(args, cwd, filename):
    result = subprocess.run(args, cwd=cwd, capture_output=True, text=True)
    (HERE / filename).write_text(result.stdout + result.stderr)
    print(f'{filename}: exit {result.returncode}')
    result.check_returncode()


(ROOT / '.work').mkdir(exist_ok=True)
with tempfile.TemporaryDirectory(prefix='validation-trails-', dir=ROOT / '.work') as temp:
    staged = Path(temp)
    for directory in ['PhysProof', 'scripts', 'dashboard/src']:
        shutil.copytree(ROOT / directory, staged / directory)
    for file in ['PhysProof.lean', 'lean-toolchain', 'lake-manifest.json', 'lakefile.lean',
                 'lakefile.toml', '.sorry-db',
                 'data/validation-trails.json', 'data/validation-evidence-reviews.json',
                 'data/validation-build-receipts.json', 'data/experiment-benchmark.json',
                 'data/validation-omnibus.json', 'tests/test-unified-validation.py',
                 'tests/validation-report-test.mjs', 'tests/fixtures/validation-production-records.json',
                 'dashboard/package.json']:
        src = ROOT / file
        if src.exists():
            (staged / file).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(src, staged / file)
    # Historical audits also bind retained source-provenance material under
    # META. Preserve those inputs in the fixture so a missing copy cannot
    # masquerade as an actual stale review.
    trails = json.loads((ROOT / 'data/validation-trails.json').read_text())
    audits = json.loads((ROOT / 'data/validation-evidence-reviews.json').read_text())
    for review in trails['trails'] + [trails['chsh_certificate']] + audits['reviews']:
        for file in review['inputs']:
            src = ROOT / file
            if src.is_file() and not (staged / file).exists():
                (staged / file).parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(src, staged / file)
    for dependency in DEPENDENCIES:
        for file, expected in dependency['source_hashes'].items():
            content = subprocess.check_output(['git', 'show', dependency['commit'] + ':' + file], cwd=ROOT)
            assert hashlib.sha256(content).hexdigest() == expected, file
            path = staged / file
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(content)
    run(['python3', 'scripts/build-unified-validation.py'], staged, 'catalogue-generation.log')
    run(['python3', 'tests/test-unified-validation.py'], staged, 'catalogue-tests.log')
    run(['node', 'tests/validation-report-test.mjs'], staged, 'validation-report-tests.log')
    run(['node', str(HERE / 'source_smoke.mjs'), str(staged)], ROOT, 'source-shell-smoke.log')
    data = json.loads((staged / 'dashboard/src/data/unified-validation.json').read_text())
    authored = json.loads((staged / 'data/validation-trails.json').read_text())
    assert data['counts']['reviewed'] == 22
    assert data['counts']['source_audited'] == 10
    assert data['counts']['rows'] == 359
    assert all(r['review_status'] != 'stale_review' for r in data['rows'])
    rows = {r['lean_def']: r for r in data['rows']}
    selected = ['teleportation_fidelity', 'sdc_quantum_theoretical_maximum',
                'barreiro_2008_sdc_capacity', 'williams2017_sdc_capacity',
                'hom_dip_hom_1987', 'hom_dip_on_chip_modern', 'hom_classical_ceiling',
                'entanglement_distance', 'sycamore_xeb', 'sdc_linear_optics_classical_bound']
    changed_sources = ['data/validation-trails.json', 'scripts/build-unified-validation.py',
                       'tests/test-unified-validation.py', 'dashboard/src/html/validation-report.js',
                       'tests/validation-report-test.mjs']
    tested_hashes = {p: sha(staged / p) for p in changed_sources}
    assert all(sha(ROOT / p) == tested_hashes[p] for p in changed_sources), 'Source changed during check'
    summary = dict(source_fingerprint=data['source_fingerprint'], counts=data['counts'],
                   dependencies=DEPENDENCIES,
                   rows={k: {'review_status': rows[k]['review_status'],
                             'source_audited': bool(rows[k].get('evidence_audit')),
                             'declarations': [s['name'] for s in rows[k]['trail']]}
                         for k in selected},
                   metadata_sha256=tested_hashes['data/validation-trails.json'],
                   changed_source_hashes=tested_hashes,
                   receipt_binding='Hashes taken from tested staged copies; all five current source files match.',
                   browser_fixture_limits='Source shell and real review fragments only; no Worker bundle, Atlas route, API publication or public readback claim. See smoke log for soft warnings.',
                   build_claim='No new Lean build in metadata worker; exact accepted proof blobs only.',
                   canonical_generated_files_changed=False,
                   checks=['14 catalogue evidence-boundary tests',
                           'production-projection inspector regressions',
                           'changed source-shell syntax and browser smoke',
                           'six-card keyboard and phone-touch disclosure fixture',
                           'exact dependency source hashes',
                           'no stale derivation review',
                           '359 rows and all stored numerical values unchanged',
                           'source-audit count unchanged at 10'])
    (HERE / 'validation.json').write_text(json.dumps(summary, indent=2) + '\n')
    print(json.dumps(data['counts'], sort_keys=True))
