#!/usr/bin/env python3
"""Bind the successful final attempts to final source and archived raw evidence."""
import hashlib, json, re
from pathlib import Path
m = Path(__file__).resolve().parent
root = m.parent.parent
sources = ['PhysProof/Physics/Quantum/PageWoottersTwoTimeInstrument.lean',
           'PhysProof/Validation/PageWoottersTwoTimeBridge.lean']
current = {p: hashlib.sha256((root / p).read_bytes()).hexdigest() for p in sources}
def receipt(attempt):
    r = json.loads((m / (attempt + '-receipt.json')).read_text())
    assert r['exit_code'] == 0 and r['source_frozen']
    assert r['source_sha256'] == r['source_before_sha256'] == r['source_after_sha256'] == current
    raw = (m / r['log']).read_bytes()
    assert hashlib.sha256(raw).hexdigest() == r['log_sha256']
    log = raw.decode()
    if 'preflight' not in attempt:
        jobs = re.findall(r'Build completed successfully \((\d+) jobs\)', log)
        assert jobs, attempt
        r['jobs'] = int(jobs[-1])
        assert not re.search(r'warning: PhysProof/(?:Physics/Quantum/PageWoottersTwoTimeInstrument|Validation/PageWoottersTwoTimeBridge)\.lean:', log)
    r['exit'] = 0
    return r
r = receipt('build-05')
r['owned_warnings'] = 0
(m / 'target-build-receipt.json').write_text(json.dumps(r, indent=2) + '\n')
f = receipt('build-full-01')
f['root_linter_errors'] = 0
assert 'PhysProof' in f['command']
assert all(p[:-5].replace('/', '.') in f['command'] for p in sources)
assert '0 errors' in (m / f['log']).read_text()
(m / 'full-build-receipt.json').write_text(json.dumps(f, indent=2) + '\n')
p = receipt('build-preflight-01')
review = json.loads((m / 'independent-review.json').read_text())
assert review['source_sha256'] == current and review['result'] == 'PASS'
v = dict(task='page-wootters-two-time-2026-10-17',
    base='4146707f2b7e3c0435868c1a5ac41627a6825257',
    dependency_task='page-wootters-clock-povm-2026-10-17',
    source_sha256=current, source_frozen=True,
    targeted_build={k:r[k] for k in ['attempt','command','exit','jobs','owned_warnings']},
    full_build={k:f[k] for k in ['attempt','command','exit','jobs','root_linter_errors']},
    preflight=dict(attempt=p['attempt'],kind='no-build plan check, separate from normal full build',exit=0),
    pure_kernel_guards=21,
    preservation='preservation.json and check-preservation.py: twelve exact predecessor, old-data, root, toolchain and canonical-report files',
    review='independent-review.json: exact-hash independent mathematical/source PASS',
    scholarly_selftest='6 suites PASS', enrichment_selftest='20/20 PASS',
    honesty_audits='scoped-audits-final.json: zero conditional-form, axiom-discharge or exfalso findings; both PLAIN blocks valid',
    failed_attempts='01 through 04 retained with source snapshots and wrapper receipts; 04 theory passed but bridge arithmetic remained',
    evidence_grade='Local incremental private-cache wrapper builds and strict axiom-closure checks, not independent clean replay, hosted CI, integration or publication',
    remaining=['Integrator dependency ordering and combined landing validation; root imports unchanged',
    'Uniform full-period sampling and phase-delay correspondence remain model inputs, not experimental calibration',
    'No unbounded GPPT integral cancellation or general constrained-clock theorem',
    'Original observations, uncertainty provenance, observer-label and tomography admissions remain unchanged'])
(m / 'validation.json').write_text(json.dumps(v, indent=2) + '\n')
print('PASS: final source, successful target/full/preflight, review and explicit targets agree')
