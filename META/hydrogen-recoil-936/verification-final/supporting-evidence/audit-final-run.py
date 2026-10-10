from pathlib import Path
import datetime as dt
import hashlib
import json
import re
import subprocess

clone = Path('/home/mischa/.codex/verification/physproof-hydrogen-recoil-936-rerun-20261010T190524Z-aa8375')
out = Path('/home/mischa/.codex/verification/hydrogen-recoil-936-87cb6529c-20261010T192255Z-aa8375')
previous = Path('/home/mischa/.codex/verification/hydrogen-recoil-936-abbe530bb-20261010T190524Z-aa8375')
setup = Path('/home/mischa/.codex/verification/hydrogen-recoil-936-rerun-20261010T190524Z-aa8375-setup')
expected_commit = '87cb6529cb3d5eb119eb0c639c8f0d9f33bc5ad8'
expected_fp = '363bcd0ecf42a261fc74ddaee6536e6c0d248c7cd7148a93481d9d791332218f'
sha = lambda p: hashlib.sha256(p.read_bytes()).hexdigest()
r = json.loads((out / 'receipt.json').read_text())
expected_steps = ['lean-version', 'node-version', 'npm-version', 'python-version', 'build', 'statement-regressions', 'catalogue-scan', 'catalogue-classification', 'integrity', 'tooling-tests', 'replay-wrapper-tests', 'docs-verifier', 'state-policy', 'dashboard-build', 'dashboard-syntax', 'dashboard-smoke']
assert r['commit'] == expected_commit
assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=clone, text=True).strip() == expected_commit
assert r['initial_status'] == '' and not r['source_changed']
assert r['passed'] and r['errors'] == []
assert [s['name'] for s in r['steps']] == expected_steps
assert all(s['exit_code'] == 0 for s in r['steps'])
assert all(sha(out / s['log']) == s['log_sha256'] for s in r['steps'])
assert sha(out / 'receipt.json') == (out / 'receipt.sha256').read_text().split()[0]
assert len(r['dependencies']) == 10 and all(d['matches_pin'] and not d['dirty'] for d in r['dependencies'])
assert not r['bootstrap'] and r['preexisting_lake']
assert r['checker']['actual_revision'] == r['checker']['expected_revision'] == '91a7f0e8e9dffe927089f5a6edcfeeb8a0e07709'
files = sorted(clone.glob('PhysProof/**/*.lean')) + [clone / p for p in ['PhysProof.lean', 'lakefile.toml', 'lake-manifest.json', 'lean-toolchain']]
fp = hashlib.sha256(''.join(str(p.relative_to(clone)) + ':' + sha(p) + '\n' for p in files).encode()).hexdigest()
assert fp == expected_fp
assert all(r['input_sha256'][str(p.relative_to(clone))] == sha(p) for p in files)
log = (out / 'integrity.log').read_text()
assert 'reachable from root:      683' in log
assert 'Replaying PhysProof environment through lean4checker' not in log
assert 'Environment replay: CLEAN (684 modules verified) [cached 2026-10-10T19:21:35Z' in log
assert 'artifacts changed' not in log
assert '[cached' in log
assert 'Full integrity suite complete (' in log
raw = (clone / '.envcheck-result').read_text()
replay = raw.splitlines()
assert len(replay) == 3 and replay[2].startswith('Environment replay: CLEAN')
assert raw == (previous / 'fresh-replay-result.txt').read_text()
assert dt.datetime.fromisoformat(replay[1].replace('Z', '+00:00')) < dt.datetime.fromisoformat(r['started_at'])
current_artifact_fp = subprocess.check_output(['bash', 'scripts/envcheck.sh', '--fingerprint'], cwd=clone, text=True).strip()
assert current_artifact_fp == replay[0]
assert not (out / 'independent-summary.json').exists()
(out / 'reused-replay-result.txt').write_text(raw)
reviewed = ['PhysProof/Physics/Quantum/CoulombFiniteMass.lean', 'PhysProof/Validation/ParticlePhysics/HydrogenDiracEnclosure.lean', 'PhysProof/Validation/ParticlePhysics/HydrogenRecoilEnclosure.lean', 'PhysProof/Validation/ParticlePhysics/Hydrogen2026Test.lean', 'PhysProof/Validation/ParticlePhysics/HydrogenRecoilTest.lean', 'PhysProof/Validation/Unified.lean', 'PhysProof/Validation/Omnibus.lean', 'PhysProof/Computable/HydrogenDiracEnclosure.lean', 'PhysProof.lean', 'scripts/generate-validation-omnibus.py', 'scripts/axiom-closure-census.py', 'tests/test-axiom-census-cache.py']
for name, count in [('final-census-regressions.log', 33), ('final-progress-regressions.log', 27)]:
    text = (setup / name).read_text()
    assert f'Ran {count} tests' in text and '\nOK' in text
summary = {
    'schema_version': 1, 'recorded_at': dt.datetime.now(dt.timezone.utc).isoformat(),
    'author': 'Codex independent verifier, recoil_review', 'session': '936',
    'commit': r['commit'], 'tree': r['tree'], 'source_fingerprint': fp,
    'clone': str(clone), 'verification_output': str(out),
    'receipt_sha256': sha(out / 'receipt.json'),
    'setup_receipt': str(setup / 'final-preparation.json'), 'setup_receipt_sha256': sha(setup / 'final-preparation.json'),
    'passed': True, 'all_16_steps_pass': True,
    'steps': [{k: s[k] for k in ['name', 'exit_code', 'log', 'log_sha256']} for s in r['steps']],
    'initial_checkout_clean': True, 'source_unchanged': True,
    'dependency_pins_match': 10, 'checker': r['checker'],
    'kernel_replay': {'fingerprint': replay[0], 'completed_at': replay[1], 'verdict': replay[2], 'current_artifact_fingerprint_matches': True, 'cached_verdict_used': True, 'fresh_origin_commit': 'abbe530bb91313628fabf868ca479da9c7e73dcc', 'fresh_origin_receipt_sha256': sha(previous / 'receipt.json'), 'result_sha256': sha(out / 'reused-replay-result.txt')},
    'source_sha256': {p: sha(clone / p) for p in reviewed},
    'extra_regression_logs': {p: sha(setup / p) for p in ['final-census-regressions.log', 'final-progress-regressions.log']},
    'changed_tracked_inputs': {p: v['kind'] for p, v in r['changed_tracked_inputs'].items()},
    'untracked_after': r['untracked_after'],
    'limitations': ['Local exact-commit verification with copied dependency, npm and project build caches; bootstrap skipped explicitly.', 'No claim of from-source Mathlib rebuild, independent kernel implementation, fresh public bootstrap, hosted CI, or dashboard publication.', 'Integrity contains advisory scientific and documentation findings; successful command exit is not a zero-finding claim.'],
    'prior_failed_verification': {'commit': 'd682bab15ce8046db01c30d484d1fb0d69483bab', 'failed_step': 'integrity', 'cause': 'Published legacy import shim was unreachable from PhysProof.lean; corrected in this revision.', 'output_preserved': '/home/mischa/.codex/verification/hydrogen-recoil-936-d682bab15-20261010T185908Z-d0f2ca'}
}
(out / 'independent-summary.json').write_text(json.dumps(summary, indent=2) + '\n')
print(json.dumps({k: summary[k] for k in ['commit', 'tree', 'source_fingerprint', 'receipt_sha256', 'passed', 'kernel_replay']}, indent=2))
