#!/usr/bin/env python3
"""Run retained final regression controls against the complete exact old module."""
import hashlib
from pathlib import Path
import sys
import types
import unittest

OUT = Path(__file__).resolve().parent
ROOT = OUT.parents[2]
sys.path.insert(0, str(ROOT / 'scripts'))
producer = OUT / 'baseline-producer.py.txt'
tests = OUT / 'final-controls-for-baseline.py.txt'
print('baseline_producer_sha256=' + hashlib.sha256(producer.read_bytes()).hexdigest(), flush=True)
print('controls_sha256=' + hashlib.sha256(tests.read_bytes()).hexdigest(), flush=True)
atlas = types.ModuleType('retained_baseline_atlas')
atlas.__file__ = str(ROOT / 'scripts/build-proof-atlas.py')
exec(compile(producer.read_bytes(), atlas.__file__, 'exec'), atlas.__dict__)
controls = types.ModuleType('retained_final_atlas_controls')
controls.__file__ = str(ROOT / 'tests/test-atlas-freshness.py')
exec(compile(tests.read_bytes(), controls.__file__, 'exec'), controls.__dict__)
controls.atlas = atlas
suite = unittest.defaultTestLoader.loadTestsFromModule(controls)
result = unittest.TextTestRunner(verbosity=2).run(suite)
raise SystemExit(0 if result.wasSuccessful() else 1)
