#!/usr/bin/env python3
"""Bind final successful attempts to exact source and independent review."""
import argparse, hashlib, json, re
from pathlib import Path
p=argparse.ArgumentParser();p.add_argument('--target',default='build-02');a=p.parse_args()
m=Path(__file__).resolve().parent;root=m.parent.parent
sources=['PhysProof/Physics/CondensedMatter/TorsionalLocalPotential.lean',
         'PhysProof/Validation/CondensedMatter/CasimirLocalGapBridge.lean']
current={p:hashlib.sha256((root/p).read_bytes()).hexdigest() for p in sources}
def receipt(attempt):
    r=json.loads((m/(attempt+'-receipt.json')).read_text())
    assert r['exit_code']==0 and r['source_frozen']
    assert r['source_sha256']==r['source_before_sha256']==r['source_after_sha256']==current
    raw=(m/r['log']).read_bytes();assert hashlib.sha256(raw).hexdigest()==r['log_sha256']
    if 'preflight' not in attempt:
        log=raw.decode();jobs=re.findall(r'Build completed successfully \((\d+) jobs\)',log)
        assert jobs; r['jobs']=int(jobs[-1])
        assert not re.search(r'warning: PhysProof/(?:Physics/CondensedMatter/TorsionalLocalPotential|Validation/CondensedMatter/CasimirLocalGapBridge)\.lean:',log)
    r['exit']=0
    return r
r=receipt(a.target);r['owned_warnings']=0
f=receipt('build-full-01');f['root_linter_errors']=0
assert 'PhysProof' in f['command'] and all(p[:-5].replace('/','.') in f['command'] for p in sources)
assert 'Found 0 errors' in (m/f['log']).read_text()
review=json.loads((m/'independent-review.json').read_text())
assert review['status']=='PASS' and review['source_sha256']==current
for name,value in [('target-build-receipt.json',r),('full-build-receipt.json',f)]:
    (m/name).write_text(json.dumps(value,indent=2)+'\n')
v=dict(task='casimir-local-gap-2026-10-17',
    base='02e452de949a9f699c33cef178cdc9be141f1f5b',
    dependency_task='casimir-potential-error-2026-10-17',source_sha256=current,source_frozen=True,
    targeted_build={k:r[k] for k in ['attempt','command','exit','jobs','owned_warnings']},
    full_build={k:f[k] for k in ['attempt','command','exit','jobs','root_linter_errors']},
    preflight=dict(status='not run',reason='Coordinator granted normal full directly after successful final targeted build; no preflight result claimed'),
    pure_kernel_guards=15,
    preservation='preservation.json and check-preservation.py: sixteen old source/data/root/toolchain/report files',
    review='independent-review.json: exact-hash mathematical/source PASS',
    scholarly_selftest='6 suites PASS',enrichment_selftest='20/20 PASS',
    honesty_audits='scoped-audits-final.json: no conditional-form, axiom-discharge, exfalso or sorry findings; valid PLAIN blocks',
    failed_attempts=[json.loads(p.read_text())['attempt'] for p in sorted(m.glob('build-*-receipt.json')) if json.loads(p.read_text())['exit_code'] != 0],
    evidence_grade='Incremental private-cache wrapper validation and strict axiom-closure guards; not independent clean replay, hosted CI, integration or publication',
    remaining=['Integrator dependency ordering and combined landing validation; root imports unchanged',
    'Local lifetime only; no continuation, return time, period or fitted resonance',
    'Local C2 is required only on positive gaps; contact is excluded and no smooth extension is asserted',
    'Material force, geometry/pressure sign conversion, drive/damping and apparatus uncertainty calibration remain separate',
    'The point-curvature counterexample refutes that certificate, not confinement or physical dynamics',
    'All old observations, signatures and admissions preserved'])
(m/'validation.json').write_text(json.dumps(v,indent=2)+'\n')
print('PASS: final sources, target/full, review and explicit targets agree')
