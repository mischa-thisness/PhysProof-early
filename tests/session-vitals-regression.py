"""The live 'open' pill counts source-backed work, not orphan DB records."""
import importlib.util
import json
import os
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location('session_vitals', ROOT / 'scripts/session-vitals.py')
VITALS = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(VITALS)


class SessionVitalsCounts(unittest.TestCase):
    def count(self, stats):
        with tempfile.TemporaryDirectory() as tmp:
            database = Path(tmp) / 'sorry-db.json'
            database.write_text(json.dumps({'stats': stats}))
            with patch.object(VITALS, 'SORRY_DB', database):
                return VITALS.get_sorry_counts()

    def test_orphan_excluded_and_permanent_admissions_already_separate(self):
        self.assertEqual(self.count({'total': 8, 'open': 7, 'orphaned': 1,
                                     'permanent': 32, 'done': 649}), (7, 649))

    def test_zero_open_with_orphan_and_permanent_admissions(self):
        self.assertEqual(self.count({'total': 1, 'open': 0, 'orphaned': 1,
                                     'permanent': 32, 'done': 649}), (0, 649))

    def test_other_live_work_statuses_and_legacy_counts_are_preserved(self):
        # 'open' alone omits ready/blocked/in-progress work included in total.
        self.assertEqual(self.count({'total': 5, 'open': 2, 'ready': 2,
                                     'orphaned': 1, 'permanent': 32, 'done': 649}), (4, 649))
        self.assertEqual(self.count({'total': 7, 'done': 649}), (7, 649))


class BuildEvidence(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        self.root.joinpath('PhysProof').mkdir()
        for name, value in [('PROJECT_ROOT', self.root),
                            ('BUILD_TRACE', self.root / 'old.trace'),
                            ('BUILD_STATUS_FILE', self.root / '.build-status')]:
            patcher = patch.object(VITALS, name, value)
            patcher.start()
            self.addCleanup(patcher.stop)
        clock = patch.object(VITALS.time, 'time', return_value=1000)
        clock.start()
        self.addCleanup(clock.stop)
        self.write('PhysProof/Main.lean', '', 50)
        for name in ('PhysProof.lean', 'lakefile.lean', 'lake-manifest.json', 'lean-toolchain'):
            self.write(name, '', 50)

    def write(self, name, content='', stamp=100):
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content)
        os.utime(path, (stamp, stamp))

    def full_build(self):
        self.write('.last-build-output.target', '', 80)
        self.write('.last-build-output', 'Build completed successfully', 90)
        self.write('.last-build-output.exit', '0', 90)
        self.write('.build-clean-stamp', '', 100)

    def test_trace_or_legacy_success_is_not_whole_project_evidence(self):
        self.write('old.trace')
        self.assertEqual(VITALS.get_build_status()[0], 'unknown')
        self.write('.build-status', 'unsuccessful')
        self.assertEqual(VITALS.get_build_status()[0], 'unknown')

    def test_full_build_reports_stamp_age_not_older_trace_age(self):
        self.full_build()
        self.write('old.trace', '', 10)
        self.assertEqual(VITALS.get_build_status(), ('clean', 900))

    def test_new_failure_overrides_previous_clean(self):
        self.full_build()
        self.write('.build-status', 'clean', 90)
        self.write('.last-build-output.target', 'PhysProof.Main', 110)
        self.write('.last-build-output.exit', '1', 120)
        self.assertEqual(VITALS.get_build_status(), ('broken', 880))

    def test_missing_or_invalid_completion_cannot_report_clean(self):
        for result in [None, '', 'junk', '-1', '256']:
            with self.subTest(result=result):
                self.full_build()
                self.write('.last-build-output.target', '', 110)
                (self.root / '.last-build-output.exit').unlink()
                if result is not None:
                    self.write('.last-build-output.exit', result, 120)
                self.assertEqual(VITALS.get_build_status()[0], 'unknown')

    def test_targeted_success_does_not_certify_or_refresh_full_build(self):
        self.write('.last-build-output.target', 'PhysProof.Main', 110)
        self.write('.last-build-output.exit', '0', 120)
        self.assertEqual(VITALS.get_build_status()[0], 'unknown')
        self.write('.build-clean-stamp', '', 100)
        self.assertEqual(VITALS.get_build_status(), ('clean', 900))

    def test_source_or_build_configuration_changed_after_full_build(self):
        for name in ['PhysProof/Main.lean', 'PhysProof.lean', 'lakefile.lean',
                     'lakefile.toml', 'lake-manifest.json', 'lean-toolchain']:
            with self.subTest(name=name):
                self.full_build()
                self.write(name, '', 110)
                self.assertEqual(VITALS.get_build_status()[0], 'unknown')
                self.write(name, '', 50)

    def test_new_full_stamp_supersedes_an_old_failed_log(self):
        self.full_build()
        self.write('.last-build-output.exit', '1', 90)
        self.assertEqual(VITALS.get_build_status(), ('clean', 900))

    def test_incomplete_attempt_cannot_be_hidden_by_late_stamp(self):
        self.full_build()
        (self.root / '.last-build-output.exit').unlink()
        self.assertEqual(VITALS.get_build_status()[0], 'unknown')

    def test_exit_from_prior_attempt_cannot_certify_new_target(self):
        self.full_build()
        self.write('.last-build-output.target', 'PhysProof.Main', 110)
        self.assertEqual(VITALS.get_build_status()[0], 'unknown')

    def test_missing_required_build_input_is_not_clean(self):
        for name in ('PhysProof.lean', 'lakefile.lean', 'lake-manifest.json', 'lean-toolchain'):
            with self.subTest(name=name):
                self.full_build()
                (self.root / name).unlink()
                self.assertEqual(VITALS.get_build_status()[0], 'unknown')
                self.write(name, '', 50)


if __name__ == '__main__':
    unittest.main()
