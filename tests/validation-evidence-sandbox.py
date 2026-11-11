#!/usr/bin/env python3
"""Integration: rederive matrix and roadmap in the real no-Lean/no-network sandbox.

Requires a built checkout and current .validation-axiom-evidence.json, generated
by scripts/axiom-dependency-matrix.py outside the sandbox first.
"""
import hashlib
import json
import sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts/dashboard-freshness'))
# sandbox.py imports _input_fingerprint from scripts/; its other callers put
# that directory on the path, and this test did not, so it failed when run alone.
sys.path.insert(1, str(ROOT / 'scripts'))
from sandbox import Sandbox

manifest = json.loads((ROOT / 'scripts/dashboard-freshness/manifest.json').read_text())
paths = [ROOT / p for p in ('.axiom-dependency-matrix.json', '.validation-axiom-evidence.json', 'ROADMAP.md')]
before = {str(p): hashlib.sha256(p.read_bytes()).hexdigest() for p in paths}
box = Sandbox(ROOT, manifest['sandbox'])
try:
    info = box.build()
    for forbidden in ('lake', 'lean', 'curl', 'wget'):
        proc = box.popen([forbidden, '--version']); out, err = proc.communicate(timeout=20)
        assert proc.returncode == 97, (forbidden, proc.returncode, err)
    for producer in ('matrix', 'roadmap'):
        proc = box.popen(manifest['producers'][producer]['cmd'])
        out, err = proc.communicate(timeout=300)
        assert proc.returncode == 0, (producer, proc.returncode, out[-2000:], err[-4000:])
    real = json.loads(paths[0].read_text())
    fresh = json.loads(box.path('.axiom-dependency-matrix.json').read_text())
    for field in ('stats', 'matrix', 'experiments', 'witness_nonkernel_axiom_closures'):
        assert fresh[field] == real[field], field
    assert {str(p): hashlib.sha256(p.read_bytes()).hexdigest() for p in paths} == before
    print(json.dumps({'result': 'PASS', 'sandbox': info, 'stats': fresh['stats'],
                      'checks': ['Lean/network shims still exit97', 'matrix fresh producer succeeds',
                                 'roadmap fresh producer succeeds', 'measured fields match',
                                 'source stores unchanged']}, indent=2))
finally:
    box.cleanup()
