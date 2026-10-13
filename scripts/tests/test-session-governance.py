#!/usr/bin/env python3
"""Governance regressions; isolated files only, no lifecycle or network calls."""
import argparse
import contextlib
import importlib.util
import io
import json
import os
from pathlib import Path
import subprocess
import shutil
from datetime import datetime, timedelta, timezone
import sys
import tempfile
import unittest
from unittest.mock import patch

SCRIPTS = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(SCRIPTS))

def load(name):
    spec = importlib.util.spec_from_file_location(name.replace('-', '_'), SCRIPTS / (name + '.py'))
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module

class GovernanceTests(unittest.TestCase):
    def test_multiline_directives_exclude_superseded(self):
        audit = load('directive-audit')
        text = '## Active\n- [s1] Use the wrapper\n  lake-build.sh always.\n- [s2 · **SUPERSEDED\n  s3**] retired\n## Superseded\n- [s0] old\n## Revision — active 2026-10-11\n- [s3] New coordination rule.\n'
        result = audit.parse_active_directives(text)
        self.assertEqual(len(result), 2)
        self.assertIn('lake-build.sh', result[0])

    def test_journals_sort_numerically(self):
        audit = load('directive-audit')
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            for n in (9, 99, 100, 1000): (root / f'session-{n}.md').write_text('content')
            with patch.object(audit, 'JOURNAL_DIR', root):
                self.assertEqual([p.stem for p in audit.recent_sessions(2)], ['session-100', 'session-1000'])

    def test_short_authored_journal_is_not_a_phantom(self):
        audit = load('directive-audit')
        with tempfile.TemporaryDirectory() as tmp:
            journal = Path(tmp) / 'session-1000.md'
            journal.write_text('# Outcome\nThe check reproduced the failure. The repair remains open.\n\n## In plain language\nThe lock is a turnstile: one writer enters at a time.\nAnalogy confidence: 80/100\n')
            self.assertEqual(audit.audit_journal_content(1, [], [journal], [])[0], 'pass')

    def test_malformed_sorry_shapes_fail_closed(self):
        regime = load('regime-detect')
        with tempfile.TemporaryDirectory() as tmp, patch.object(regime, 'PROJECT_DIR', Path(tmp)):
            for bad in ({}, {'sorrys': None}, {'sorrys': {}}, {'sorrys': [None]}, {'sorrys': [{'tags': 3}]}):
                with self.subTest(bad=bad):
                    (Path(tmp) / '.sorry-db').write_text(json.dumps(bad))
                    self.assertEqual(regime.detect()['regime'], 'regime_error')

    def test_missing_scientific_reports_are_unaudited(self):
        meta = load('meta-review')
        with tempfile.TemporaryDirectory() as tmp:
            missing = Path(tmp) / 'absent'
            with patch.object(meta, 'SORRY_DB', missing), patch.object(meta, 'PROOF_KIND_SUMMARY', missing):
                self.assertEqual(meta.check_anchor_progress(2)['status'], 'unaudited')
                self.assertEqual(meta.check_honest_count_health(2)['status'], 'unaudited')

    def test_proposal_id_after_gap_is_unique(self):
        queue = load('proposal-queue')
        now = queue._now()
        prefix = now.strftime('prop-%Y-%m-%d-')
        data = {'proposals': [{'id': prefix + '001'}, {'id': prefix + '003'}]}
        self.assertEqual(queue._next_id(data, now), prefix + '004')

    def test_unknown_queue_shape_is_rejected(self):
        queue = load('proposal-queue')
        with tempfile.TemporaryDirectory() as tmp:
            q = Path(tmp) / 'queue.json'; q.write_text('{"unrelated": true}')
            with patch.object(queue, 'QUEUE_PATH', q), self.assertRaises(ValueError): queue._load()


    def fixture(self, root):
        scripts = root / 'scripts'; scripts.mkdir()
        for name in ('proposal-queue.py', '_atomic_json.py', 'temporal-check.sh',
                     'meta-review.py', 'directive-audit.py', 'journal-quality.py',
                     'plg_lib.py', 'regime-detect.py', '_sorry_classify.py'):
            shutil.copy2(SCRIPTS / name, scripts / name)
        subprocess.run(['git', 'init', '-q', str(root)], check=True, capture_output=True)
        (root / 'JOURNAL').mkdir()
        return scripts

    def test_concurrent_proposal_writes_preserve_all_entries(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp); self.fixture(root)
            processes = [subprocess.Popen([sys.executable, str(root / 'scripts/proposal-queue.py'),
                         'new', '--title', f'Writer {n}', '--level', '2', '--rationale', 'Fixture'],
                         stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True) for n in range(20)]
            for process in processes:
                out, err = process.communicate(timeout=20)
                self.assertEqual(process.returncode, 0, err)
            entries = json.loads((root / '.proposals.json').read_text())['proposals']
            self.assertEqual(len(entries), 20)
            self.assertEqual(len({p['id'] for p in entries}), 20)
            self.assertEqual({p['title'] for p in entries}, {f'Writer {n}' for n in range(20)})

    def test_blank_proposal_rejected_without_queue_mutation(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp); self.fixture(root)
            result = subprocess.run([sys.executable, str(root / 'scripts/proposal-queue.py'),
                                     'new', '--title', ' ', '--rationale', 'why', '--level', '2'], capture_output=True)
            self.assertNotEqual(result.returncode, 0)
            self.assertFalse((root / '.proposals.json').exists())

    def test_regime_cli_invalid_schema_has_empty_stdout(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp); self.fixture(root)
            (root / '.sorry-db').write_text('{"sorrys": {}}')
            command = [sys.executable, str(root / 'scripts/regime-detect.py')]
            result = subprocess.run(command + ['--json'], capture_output=True, text=True)
            self.assertEqual(result.returncode, 3)
            self.assertEqual(result.stdout, '')
            self.assertIn('regime_error', result.stderr)
            gate = subprocess.run(command + ['--loop-gate'], capture_output=True)
            self.assertEqual(gate.returncode, 1)

    def test_housekeeping_survives_zero_commit_streak(self):
        regime = load('regime-detect')
        with patch.object(regime, '_load_sorry_db', return_value={'sorrys': []}), \
             patch.object(regime, '_domain_gaps', return_value=['quantum']), \
             patch.object(regime, '_doc_freshness_has_issues', return_value=False), \
             patch.object(regime, '_glossary_coverage_signal', return_value=None), \
             patch.object(regime, '_loop_consecutive_zero_commits', return_value=4), \
             patch.object(regime, '_read_active_pillar', return_value=None):
            self.assertEqual(regime.detect()['regime'], 'HOUSEKEEPING')

    def test_meta_review_dry_run_is_read_only_and_json_clean(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp); self.fixture(root)
            (root / 'DIRECTIVES.md').write_text('## Active\n- [s1] Use lake-build.sh.\n')
            before = {str(p.relative_to(root)): p.read_bytes() for p in root.rglob('*') if p.is_file()}
            environment = dict(os.environ, PYTHONDONTWRITEBYTECODE='1')
            result = subprocess.run([sys.executable, str(root / 'scripts/meta-review.py'),
                                     '--force', '--dry-run', '--json'], cwd=root, env=environment,
                                    capture_output=True, text=True, timeout=30)
            self.assertEqual(result.returncode, 0, result.stderr)
            report = json.loads(result.stdout)
            self.assertIn('checks', report)
            after = {str(p.relative_to(root)): p.read_bytes() for p in root.rglob('*') if p.is_file()}
            self.assertEqual(before, after)

    def test_governance_unknown_is_not_zero_or_clean(self):
        gov = load('governance-state')
        with tempfile.TemporaryDirectory() as tmp:
            missing = Path(tmp) / 'missing'
            with patch.object(gov, 'PROPOSALS', missing), patch.object(gov, 'PROOF_KIND', missing), patch.object(gov, 'SORRY_DB', missing):
                self.assertIsNone(gov._proposal_summary()['open'])
                self.assertFalse(gov._honest_count()['available'])
                self.assertIn('unknown', gov._anchor_health()['yang_mills'])

    def test_governance_review_first_and_monthly_cadence(self):
        gov = load('governance-state')
        with tempfile.TemporaryDirectory() as tmp:
            state = Path(tmp) / 'state'
            with patch.object(gov, 'META_REVIEW', state):
                self.assertTrue(gov._meta_review_due(100)['due'])
                state.write_text(json.dumps({'last_review_session': 100,
                                             'last_review_date': (gov._now() - timedelta(days=31)).isoformat()}))
                self.assertTrue(gov._meta_review_due(101)['due'])

    def test_temporal_uses_dated_end_and_valid_json(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp); self.fixture(root)
            ended = datetime.now(timezone.utc) - timedelta(days=2)
            (root / '.session-number').write_text('not-a-number')
            log = root / 'JOURNAL/activity.log'
            log.write_text('[12:00:00] session_end | legacy date unknown\n[12:01:00] limits | 5h:40/100/600,7d:0/100/0\n')
            command = ['bash', str(root / 'scripts/temporal-check.sh')]
            subprocess.run(command, cwd=root, check=True, capture_output=True)
            state = json.loads((root / '.temporal-state.json').read_text())
            self.assertIsNone(state['last_session_end'])
            self.assertIsNone(state['session_number'])
            archive = root / 'JOURNAL/events/100'; archive.mkdir(parents=True)
            (archive / 'event.json').write_text(json.dumps({'type': 'session_end', 'timestamp': ended.isoformat()}))
            subprocess.run(command, cwd=root, check=True, capture_output=True)
            state = json.loads((root / '.temporal-state.json').read_text())
            self.assertEqual(state['gap_class'], 'multi-day')
            self.assertGreaterEqual(state['hours_since_last_session'], 48)
            self.assertEqual(state['last_session_end_source'], 'JOURNAL/events/100/event.json')
            self.assertEqual(state['budget_used_pct'], 40)

    def test_mandatory_routing_normalizes_paths_and_rejects_escape(self):
        docs = load('mandatory_docs')
        self.assertIn('papers', docs.topics_for_paths(['scripts/../Papers/example.md']))
        with self.assertRaises(ValueError): docs.topics_for_paths(['../outside.lean'])
        result = subprocess.run([sys.executable, str(SCRIPTS / 'mandatory_docs.py'),
                                 '--all', '--json', '--path', '../outside.lean'], capture_output=True, text=True)
        self.assertEqual(result.returncode, 2)
        self.assertNotIn('Traceback', result.stderr)


    def test_proposal_resolution_and_expiry_preserve_history(self):
        queue = load('proposal-queue')
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp); self.fixture(root)
            now = queue._now()
            entries = [dict(id=f'prop-fixture-{n}', title='Fixture', rationale='Evidence', level=2,
                            created_at=queue._iso(now - timedelta(days=31)),
                            expires_at=queue._iso(now - timedelta(days=1)),
                            status='open', resolved_at=None, resolution_note=None, extra='preserved') for n in (1, 2)]
            path = root / '.proposals.json'; path.write_text(json.dumps({'version': 1, 'proposals': entries}))
            command = [sys.executable, str(root / 'scripts/proposal-queue.py')]
            subprocess.run(command + ['approve', 'prop-fixture-1', '--note', 'Explicit fixture approval'], check=True, capture_output=True)
            subprocess.run(command + ['expire'], check=True, capture_output=True)
            rows = json.loads(path.read_text())['proposals']
            self.assertEqual([row['status'] for row in rows], ['approved', 'expired'])
            self.assertEqual([row['extra'] for row in rows], ['preserved', 'preserved'])
            before = path.read_bytes()
            result = subprocess.run(command + ['reject', 'prop-fixture-1'], capture_output=True)
            self.assertNotEqual(result.returncode, 0)
            self.assertEqual(before, path.read_bytes())

    def test_failed_regime_receipt_write_is_not_success(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp); self.fixture(root)
            result = subprocess.run([sys.executable, str(root / 'scripts/regime-detect.py'),
                                     '--json', '--write-json', str(root / 'missing/path.json')],
                                    capture_output=True, text=True)
            self.assertEqual(result.returncode, 3)
            self.assertEqual(result.stdout, '')
            self.assertIn('write-json failed', result.stderr)

    def test_governance_rejects_legacy_mtime_end_evidence(self):
        gov = load('governance-state')
        with patch.object(gov, '_load_json', return_value={'last_session_end': '2026-10-01T00:00:00Z',
                                                          'gap_class': 'active', 'hours_since_last_session': 0}), \
             patch.object(gov, '_live_budget', return_value=None), \
             patch.object(gov, '_count_directives', return_value=0):
            state = gov.build_state()
            self.assertIsNone(state['temporal']['last_session_end'])
            self.assertEqual(state['temporal']['gap_class'], 'unknown')

    def test_directive_errors_surface_nonzero_exit(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp); self.fixture(root)
            result = subprocess.run([sys.executable, str(root / 'scripts/directive-audit.py'), '--json'],
                                    capture_output=True, text=True)
            self.assertEqual(result.returncode, 1)
            self.assertIn('error', json.loads(result.stdout))

if __name__ == '__main__': unittest.main()
