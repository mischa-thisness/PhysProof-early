#!/usr/bin/env python3
"""Freshness self-tests must not require generated project snapshots."""
import contextlib
import importlib.util
import io
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

SOURCE = Path(__file__).resolve().parents[1] / 'scripts/check-doc-freshness.py'

def load():
    spec = importlib.util.spec_from_file_location('doc_freshness', SOURCE)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module

class FreshnessSelfTests(unittest.TestCase):
    def test_self_test_succeeds_without_project_reports(self):
        with tempfile.TemporaryDirectory() as tmp:
            source = Path(tmp) / 'scripts/check-doc-freshness.py'
            source.parent.mkdir()
            source.write_bytes(SOURCE.read_bytes())
            result = subprocess.run([sys.executable, str(source), '--self-test'], cwd=tmp,
                                    capture_output=True, text=True)
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            self.assertIn('22 fixtures PASS', result.stdout)
            self.assertEqual(list(Path(tmp).iterdir()), [source.parent])

    def test_detector_mutation_is_caught(self):
        module = load()
        root = module.ROOT
        with patch.object(module, 'lint_file', return_value=[]), contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(module.self_test(), 2)
        self.assertEqual(module.ROOT, root)

    def test_missing_runtime_report_is_still_unknown(self):
        module = load()
        with tempfile.TemporaryDirectory() as tmp, patch.object(module, 'ROOT', Path(tmp)):
            self.assertIsNone(module.live_heartbeat_count())
            (Path(tmp) / 'heartbeats.json').write_text('{"count": 481}')
            self.assertEqual(module.live_heartbeat_count(), 481)

if __name__ == '__main__':
    unittest.main()
