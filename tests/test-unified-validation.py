#!/usr/bin/env python3
"""Evidence boundaries: name collisions, stale review, and catalogue scope."""
import importlib.util
import json
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('unified', ROOT / 'scripts/build-unified-validation.py')
unified = importlib.util.module_from_spec(spec)
spec.loader.exec_module(unified)


class EvidenceBoundaries(unittest.TestCase):
    def test_same_name_in_other_file_does_not_gain_coverage(self):
        rows = [dict(id='a', source_path='A.lean', lean_def='datum'),
                dict(id='b', source_path='B.lean', lean_def='datum')]
        scanned = dict(predictions=[], bands=[dict(file='A.lean', measurement='datum',
                       theorem='datum_ok', bound='band')], refutations=[], instances={})
        result = unified.join_claims(rows, scanned)
        self.assertEqual(len(result['a']), 1)
        self.assertEqual(result['b'], [])

    def test_parameterized_formula_does_not_cover_two_rows_by_name(self):
        rows = [dict(id=id, source_path='A.lean', lean_def='formula') for id in ['x1', 'x2']]
        scanned = dict(predictions=[], bands=[dict(file='A.lean', measurement='formula',
                       theorem='formula_at_one', bound='band')], refutations=[], instances={})
        self.assertEqual(unified.join_claims(rows, scanned), dict(x1=[], x2=[]))

    def test_source_change_invalidates_authored_review(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / 'Law.lean').write_text('theorem law : 1 = 1 := rfl')
            review = dict(inputs={'Law.lean': unified.sha(root / 'Law.lean')})
            self.assertTrue(unified.review_current(root, review))
            (root / 'Law.lean').write_text('theorem law : 2 = 2 := rfl')
            self.assertFalse(unified.review_current(root, review))
            self.assertFalse(unified.review_current(root, dict(inputs={})))

    def test_catalogue_preserves_evidence_layers(self):
        data = json.loads((ROOT / unified.OUTPUT).read_text())
        rows = data['rows']
        self.assertEqual(len(rows), len({r['id'] for r in rows}))
        self.assertEqual(data['counts']['registered'], sum(r['registered'] for r in rows))
        self.assertEqual(data['counts']['reviewed'], sum(r['review_status'] == 'reviewed_bound' for r in rows))
        self.assertTrue(any(not r['registered'] for r in rows))
        self.assertTrue(any(r['source_leads'] and r['review_status'] == 'unreviewed' for r in rows))
        for row in rows:
            self.assertNotIn('pass', row)
            self.assertNotIn('sorry_free', row)
            self.assertEqual(row['registered'], any(c['kind'] != 'refutation' for c in row['claims']))
            if row['review_status'] == 'reviewed_bound':
                self.assertIn('external inputs', row['review']['inputs_note'])
                self.assertTrue(any(s['role'] == 'law' for s in row['trail']))
            for step in row['trail']:
                self.assertTrue((ROOT / step['file']).is_file())
                self.assertGreater(step['line'], 0)
                if not step.get('reference_only'):
                    line = (ROOT / step['file']).read_text().splitlines()[step['line'] - 1]
                    self.assertIn(step['name'].split('.')[-1], line)

    def test_chsh_certificate_is_distinct_and_current(self):
        data = json.loads((ROOT / unified.OUTPUT).read_text())
        cert = data['chsh_certificate']
        rows = {r['id']: r for r in data['rows']}
        self.assertEqual(len(cert['rows']), 10)
        self.assertEqual(len(set(cert['rows'])), 10)
        self.assertTrue(cert['current'])
        self.assertEqual((cert['numerator'], cert['denominator']), (35, 18))
        selected = [rows[id] for id in cert['rows']]
        self.assertEqual(sum(r['doi'] == '10.1038/nature15759' for r in selected), 1)
        self.assertTrue(all(r['review_status'] == 'reviewed_bound' for r in selected))
        self.assertTrue(any(r['lean_def'] == 'storz_chsh' for r in selected))

    def test_failed_hydrogen_approximation_remains_a_refutation(self):
        data = json.loads((ROOT / unified.OUTPUT).read_text())
        row = next(r for r in data['rows'] if r['lean_def'] == 'hydrogen_2s_6p_2026')
        self.assertFalse(row['metadata_pass'])
        self.assertFalse(row['registered'])
        self.assertEqual({c['kind'] for c in row['claims']}, {'refutation'})
        self.assertIn('PhysProof.hydrogen2026_refutes_dirac_band', {c['name'] for c in row['claims']})
        self.assertEqual(row['review_status'], 'reviewed_bound')
        self.assertIn('not full QED', row['review']['limits'])
        self.assertEqual(data['hub']['name'], 'PhysProof.unified_validation_with_hydrogen_corrections')
        self.assertEqual(row['trail'][-1]['name'], data['hub']['name'])


if __name__ == '__main__':
    unittest.main()
