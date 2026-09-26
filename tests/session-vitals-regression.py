"""The live 'open' pill counts source-backed work, not orphan DB records."""
import importlib.util
import json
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


if __name__ == '__main__':
    unittest.main()
