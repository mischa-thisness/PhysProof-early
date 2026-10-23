"""Validate an unapplied proposal; never edit or import a patched producer file."""
from pathlib import Path
from unittest import mock
import gzip
import hashlib
import importlib.util
import json
import os
import subprocess
import sys
import types
import unittest

META = Path(__file__).resolve().parent
ROOT = META.parents[1]
os.environ['PHYSPROOF_ROOT'] = str(ROOT)
sys.path.insert(0, str(ROOT / 'scripts'))
binding = json.loads((META / 'compression-proposal.json').read_text())
original = ROOT / 'scripts/build-proof-atlas.py'
original_hash = hashlib.sha256(original.read_bytes()).hexdigest()
candidate = META / 'scratch/build-proof-atlas-proposal.py'
candidate.parent.mkdir(exist_ok=True)
if original_hash == binding['proposal_sha256']:
    candidate.write_bytes(original.read_bytes())
else:
    assert original_hash == binding['current_source_sha256'], 'Producer changed; rebase and review the proposal'
    subprocess.run(['patch', '--silent', '--output', str(candidate), str(original),
                    str(META / 'atlas-compression-proposal.patch')], check=True)
assert hashlib.sha256(candidate.read_bytes()).hexdigest() == binding['proposal_sha256']
proposal = types.ModuleType('atlas_compression_proposal')
proposal.__file__ = str(ROOT / 'scripts/build-proof-atlas.py')
sys.modules[proposal.__name__] = proposal
code = candidate.read_text()
exec(compile(code, proposal.__file__, 'exec'), proposal.__dict__)
spec = importlib.util.spec_from_file_location('compression_tests', ROOT / 'scripts/tests/test_atlas_compression.py')
tests = importlib.util.module_from_spec(spec)
spec.loader.exec_module(tests)
tests.atlas = proposal
raw = gzip.decompress((META / 'atlas-proposal-input.bin.gz').read_bytes())
assert hashlib.sha256(raw).hexdigest() == 'aa881eee711d680faaad57f23081681e8cb354fbf6b50e1fd03a8f63ad5559cc'


class CandidateControls(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        with mock.patch.object(proposal.subprocess, 'run', side_effect=FileNotFoundError):
            cls.baseline = proposal.compress_atlas_gzip(raw)
        assert len(cls.baseline) == 792554

    def test_actual_full_graph_and_repeat(self):
        packed = proposal.compress_atlas_gzip(raw)
        self.assertEqual(len(packed), 762841)
        self.assertEqual(gzip.decompress(packed), raw)
        self.assertEqual(packed, proposal.compress_atlas_gzip(raw))
        self.assertLessEqual(len(packed), proposal.GZ_BUDGET)

    def test_missing_failed_and_timeout_keep_baseline(self):
        errors = [FileNotFoundError(), subprocess.CalledProcessError(1, ['compressor']),
                  subprocess.TimeoutExpired(['compressor'], 10)]
        for error in errors:
            with self.subTest(error=type(error).__name__), mock.patch.object(
                    proposal.subprocess, 'run', side_effect=error):
                self.assertEqual(proposal.compress_atlas_gzip(raw), self.baseline)

    def test_invalid_wrong_truncated_or_multimember_results_are_rejected(self):
        good = subprocess.run(['libdeflate-gzip', '-12', '-c'], input=raw,
                              capture_output=True, check=True, timeout=10).stdout
        cases = [b'bad', gzip.compress(b'wrong', mtime=0), good[:-1],
                 good + gzip.compress(b'', mtime=0), good + b'trailing']
        for candidate in cases:
            with self.subTest(size=len(candidate)), mock.patch.object(
                    proposal.subprocess, 'run', return_value=types.SimpleNamespace(stdout=candidate)):
                self.assertEqual(proposal.compress_atlas_gzip(raw), self.baseline)

    def test_small_or_invalid_input_does_not_call_external_tool(self):
        with mock.patch.object(proposal.subprocess, 'run', side_effect=AssertionError('Unexpected invocation')):
            for payload in [b'', b'PATL', tests.AtlasCompressionTests.fixture]:
                self.assertEqual(gzip.decompress(proposal.compress_atlas_gzip(payload)), payload)


suite = unittest.TestSuite([
    unittest.defaultTestLoader.loadTestsFromTestCase(tests.AtlasCompressionTests),
    unittest.defaultTestLoader.loadTestsFromTestCase(CandidateControls),
])
result = unittest.TextTestRunner(verbosity=2).run(suite)
record = dict(proposal_only=True, tests_run=result.testsRun, failures=len(result.failures),
              errors=len(result.errors), skipped=len(result.skipped), passed=result.wasSuccessful(),
              candidate_bytes=762841, budget=proposal.GZ_BUDGET,
              raw_sha256=hashlib.sha256(raw).hexdigest(),
              producer_source_unchanged=True)
(META / 'compression-proposal-test.json').write_text(json.dumps(record, indent=2) + '\n')
raise SystemExit(0 if result.wasSuccessful() else 1)
