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

    def test_real_dimension_contract_cannot_be_hidden_by_fixtures(self):
        module = load()
        with tempfile.TemporaryDirectory() as tmp, patch.object(module, 'ROOT', Path(tmp)):
            source = Path(tmp) / 'scripts/integrity-summary.py'
            source.parent.mkdir()
            for value in ('CHECKS = [\n' + "    ('fixture',),\n" * 23 + ']\n', 'invalid'):
                source.write_text(value)
                with contextlib.redirect_stdout(io.StringIO()):
                    self.assertEqual(module.self_test(), 2)

    def test_missing_evidence_cannot_print_fresh_cli_verdict(self):
        module = load()
        with tempfile.TemporaryDirectory() as tmp, patch.object(module, 'ROOT', Path(tmp)):
            doc = Path(tmp) / 'claim.md'
            doc.write_text('| Heartbeats | 481 |')
            output = io.StringIO()
            with contextlib.redirect_stdout(output):
                self.assertEqual(module.main(['check-doc-freshness.py', str(doc)]), 0)
            self.assertIn('UNVERIFIED', output.getvalue())
            self.assertNotIn('All doc files pass', output.getvalue())
            self.assertNotIn(': fresh', output.getvalue())

    def test_exempt_historical_claim_needs_no_current_report(self):
        module = load()
        with tempfile.TemporaryDirectory() as tmp, patch.object(module, 'ROOT', Path(tmp)):
            doc = Path(tmp) / 'claim.md'
            doc.write_text('| Heartbeats | 481 | <!-- freshness-ok: historical record -->')
            output = io.StringIO()
            with contextlib.redirect_stdout(output):
                self.assertEqual(module.main(['check-doc-freshness.py', str(doc)]), 0)
            self.assertNotIn('UNVERIFIED', output.getvalue())

    def test_update_doc_state_check_mode_is_readonly_and_catches_drift(self):
        update_src = Path(__file__).resolve().parents[1] / 'scripts/update-doc-state.py'
        spec = importlib.util.spec_from_file_location('update_doc_state', update_src)
        uds = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(uds)
        self.assertEqual(uds.render_proof_kinds(), '7')
        self.assertEqual(uds.render_briefing_sections(), '64')
        # The live companion-paper route count (PP_PAPERS plus runtime pushes).
        # 24 since the cluster-area-law paper (2026-11-06); bump it when a
        # companion route is added or removed.
        self.assertEqual(uds.render_papers(), '24')
        with tempfile.TemporaryDirectory() as tmp:
            doc = Path(tmp) / 'sample.md'
            original = '<!-- AUTO-STATE:proof-kinds -->6<!-- /AUTO-STATE:proof-kinds -->\n'
            doc.write_text(original)
            res = subprocess.run([sys.executable, str(update_src), '--check', str(doc)],
                                 capture_output=True, text=True)
            self.assertEqual(res.returncode, 1)
            self.assertIn('stale AUTO-STATE marker', res.stdout)
            self.assertEqual(doc.read_text(), original)

if __name__ == '__main__':
    unittest.main()
