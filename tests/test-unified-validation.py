#!/usr/bin/env python3
"""Evidence boundaries: name collisions, stale review, and catalogue scope."""
import importlib.util
import json
import tempfile
import unittest
from copy import deepcopy
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('unified', ROOT / 'scripts/build-unified-validation.py')
unified = importlib.util.module_from_spec(spec)
spec.loader.exec_module(unified)


class EvidenceBoundaries(unittest.TestCase):
    def test_build_receipt_requires_matching_source_exit_and_log(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / 'data').mkdir()
            (root / unified.RECEIPT_INDEX).write_text(json.dumps(['missing.json', 'build.json']))
            (root / 'build.log').write_text('Build completed successfully')
            receipt = dict(source_fingerprint='source', exit_code=0, checked_at='2026-10-09',
                           command='bash scripts/lake-build.sh',
                           log='build.log', log_sha256=unified.sha(root / 'build.log'))
            def write(): (root / 'build.json').write_text(json.dumps(receipt))
            write()
            self.assertTrue(unified.build_receipt(root, 'source')[2])
            self.assertFalse(unified.build_receipt(root, 'other-source')[2])
            receipt['exit_code'] = 1
            write()
            self.assertFalse(unified.build_receipt(root, 'source')[2])
            receipt['exit_code'] = 0
            write()
            (root / 'build.log').write_text('changed log')
            self.assertFalse(unified.build_receipt(root, 'source')[2])

    def test_audit_invalidates_changed_annotation_and_source(self):
        authored = json.loads((ROOT / unified.EVIDENCE_REVIEW).read_text())
        audit = deepcopy(authored['reviews'][0])
        row = deepcopy(audit['annotation'])
        key = (row['source_path'], row['name'], row['lean_def'])
        def check(audit, row):
            return unified.evidence_reviews(ROOT, [row], dict(schema_version=1, reviews=[audit]))[key]['current']
        self.assertTrue(check(audit, row))
        changed = dict(row, value=row['value'] + 1)
        self.assertFalse(check(audit, changed))
        changed = dict(row, **{'pass': not row['pass']})
        self.assertFalse(check(audit, changed))
        audit['inputs'][row['source_path']] = '0' * 64
        self.assertFalse(check(audit, row))

    def test_audit_rejects_wrong_identity_and_incomplete_binding(self):
        audit = json.loads((ROOT / unified.EVIDENCE_REVIEW).read_text())['reviews'][0]
        row = audit['annotation']
        def run(reviews, rows):
            return unified.evidence_reviews(ROOT, rows, dict(schema_version=1, reviews=reviews))
        with self.assertRaises(ValueError): run([audit], [dict(row, source_path='Elsewhere.lean')])
        with self.assertRaises(ValueError): run([audit], [dict(row, name='different_parameter')])
        with self.assertRaises(ValueError): run([audit, audit], [row])
        incomplete = deepcopy(audit)
        del incomplete['inputs'][row['source_path']]
        with self.assertRaises(ValueError): run([incomplete], [row])
        incomplete = deepcopy(audit)
        del incomplete['annotation']['uncertainty']
        with self.assertRaises(ValueError): run([incomplete], [row])

    def test_source_audits_do_not_promote_derivation_reviews(self):
        data = json.loads((ROOT / unified.OUTPUT).read_text())
        audited = [r for r in data['rows'] if r.get('evidence_audit')]
        self.assertEqual(len(audited), 10)
        self.assertEqual(data['counts']['source_audited'], 10)
        self.assertTrue(all(r['evidence_audit']['current'] for r in audited))
        self.assertEqual(sum(r['metadata_pass'] is False for r in audited), 6)
        self.assertTrue(all(r['review_status'] == 'unreviewed' for r in audited if r['name'] != 'hydrogen_2s_6p_2026'))
        self.assertEqual(sum(r['review_status'] == 'reviewed_bound' for r in audited), 1)
        self.assertEqual(data['counts']['reviewed'], 22)
        for row in audited:
            for step in row['evidence_audit']['steps']:
                line = (ROOT / step['file']).read_text().splitlines()[step['line'] - 1]
                self.assertIn(step['name'].split('.')[-1], line)

    def test_same_name_in_other_file_does_not_gain_coverage(self):
        rows = [dict(id='a', source_path='A.lean', lean_def='datum'),
                dict(id='b', source_path='B.lean', lean_def='datum')]
        scanned = dict(predictions=[], bands=[dict(file='A.lean', measurement='datum',
                       theorem='datum_ok', bound='band')], refutations=[], instances={})
        result = unified.join_claims(rows, scanned)
        self.assertEqual(len(result['a']), 1)
        self.assertEqual(result['b'], [])

    def test_derivation_batch_reviews_only_the_four_justified_rows(self):
        data = json.loads((ROOT / unified.OUTPUT).read_text())
        rows = {r['lean_def']: r for r in data['rows']}
        expected = {
            'margolus_levitin_saturation_coefficient':
                'PhysProof.margolus_levitin_attained_coefficient_mem_interval',
            'bcs_gap_ratio': 'PhysProof.bcs_gap_ratio_prediction_mem_measurement',
            'buzek_hillery_universal_1to2_ceiling':
                'PhysProof.buzek_hillery_optimality_matches_derived',
            'lamas_linares_photon_cloning_fidelity':
                'PhysProof.lamas_linares_below_derived_cloning_ceiling',
        }
        for name, declaration in expected.items():
            with self.subTest(row=name):
                row = rows[name]
                self.assertEqual(row['review_status'], 'reviewed_bound')
                self.assertIn(declaration, {s['name'] for s in row['trail']})
                self.assertNotIn('evidence_audit', row)
                self.assertIn('external inputs', row['review']['inputs_note'])
        for name in ['mandelstam_tamm_saturation_coefficient',
                     'lloyd_computation_ceiling_coefficient',
                     'cummins_nmr_cloning_fidelity',
                     'sciarrino_1to3_phase_covariant_cloning',
                     'london_penetration_al', 'nb_critical_temp', 'ybco_critical_temp']:
            with self.subTest(unreviewed_neighbor=name):
                self.assertEqual(rows[name]['review_status'], 'unreviewed')
                self.assertNotIn('review', rows[name])

        # A mathematical review must preserve the independently extracted
        # benchmark census and the numerical inputs to each comparison.
        benchmark = json.loads((ROOT / 'data/experiment-benchmark.json').read_text())
        identity = lambda row: (row['source_path'], row['name'])
        original = {identity(r): r for r in benchmark['experiments']}
        self.assertEqual(set(original), {identity(r) for r in data['rows']})
        self.assertEqual(data['counts']['rows'], len(original))
        for name in expected:
            row = rows[name]
            for field in ['value', 'uncertainty', 'theory_bound']:
                self.assertEqual(row.get(field), original[identity(row)].get(field))

    def test_derivation_batch_reviews_bind_every_cited_source_and_pin(self):
        authored = json.loads((ROOT / unified.REVIEW).read_text())
        names = {'margolus_levitin_saturation_coefficient', 'bcs_gap_ratio',
                 'buzek_hillery_universal_1to2_ceiling',
                 'lamas_linares_photon_cloning_fidelity'}
        reviews = [r for r in authored['trails'] if names.intersection(r['measurements'])]
        self.assertEqual(len(reviews), 4)
        for review in reviews:
            required = {review['file'], 'lean-toolchain', 'lake-manifest.json'}
            required.update(s['file'] for s in review['steps'])
            self.assertTrue(required <= set(review['inputs']))
            self.assertTrue(unified.review_current(ROOT, review))
            for source in review['inputs']:
                with self.subTest(row=review['measurements'], stale_source=source):
                    changed = deepcopy(review)
                    changed['inputs'][source] = '0' * 64
                    self.assertFalse(unified.review_current(ROOT, changed))

    def test_quantum_protocol_reviews_preserve_model_and_record_boundaries(self):
        data = json.loads((ROOT / unified.OUTPUT).read_text())
        rows = {r['lean_def']: r for r in data['rows']}
        expected = {
            'teleportation_fidelity': 'PhysProof.teleportation_interval_above_classical_channel',
            'sdc_quantum_theoretical_maximum':
                'PhysProof.sdc_quantum_max_operational_matches_derived',
        }
        for name, declaration in expected.items():
            row = rows[name]
            self.assertEqual(row['review_status'], 'reviewed_bound')
            self.assertIn(declaration, {s['name'] for s in row['trail']})
            self.assertNotIn('evidence_audit', row)
        self.assertIn('six-Pauli-input average', rows['teleportation_fidelity']['review']['claim'])
        self.assertIn('postselection', rows['teleportation_fidelity']['review']['limits'])
        self.assertIn('single-use', rows['sdc_quantum_theoretical_maximum']['review']['claim'])
        self.assertIn('asymptotic', rows['sdc_quantum_theoretical_maximum']['review']['limits'])
        for name in ['hom_dip_hom_1987', 'hom_dip_on_chip_modern', 'hom_classical_ceiling',
                     'entanglement_distance', 'sycamore_xeb', 'sdc_linear_optics_classical_bound']:
            with self.subTest(unreviewed_neighbor=name):
                self.assertEqual(rows[name]['review_status'], 'unreviewed')
                self.assertNotIn('review', rows[name])
                self.assertNotIn('evidence_audit', rows[name])
        self.assertIn('CITATION DEFECT', rows['hom_dip_on_chip_modern']['reference'])
        for name in ['barreiro_2008_sdc_capacity', 'williams2017_sdc_capacity']:
            row = rows[name]
            self.assertEqual(row['review_status'], 'reviewed_bound')
            self.assertIn('does not derive this noisy fitted capacity', row['review']['limits'])
        original = {(r['source_path'], r['name']): r for r in
                    json.loads((ROOT / 'data/experiment-benchmark.json').read_text())['experiments']}
        self.assertEqual(set(original), {(r['source_path'], r['name']) for r in data['rows']})
        for row in data['rows']:
            for field in ['value', 'uncertainty', 'theory_bound']:
                self.assertEqual(row.get(field), original[(row['source_path'], row['name'])].get(field))

    def test_quantum_protocol_reviews_bind_every_cited_source_and_pin(self):
        authored = json.loads((ROOT / unified.REVIEW).read_text())
        names = {'teleportation_fidelity', 'sdc_quantum_theoretical_maximum',
                 'barreiro_2008_sdc_capacity', 'williams2017_sdc_capacity'}
        reviews = [r for r in authored['trails'] if names.intersection(r['measurements'])]
        self.assertEqual(len(reviews), 4)
        for review in reviews:
            required = {review['file'], 'lean-toolchain', 'lake-manifest.json'}
            required.update(s['file'] for s in review['steps'])
            self.assertTrue(required <= set(review['inputs']))
            self.assertTrue(unified.review_current(ROOT, review))
            for source in review['inputs']:
                with self.subTest(row=review['measurements'], stale_source=source):
                    changed = deepcopy(review)
                    changed['inputs'][source] = '0' * 64
                    self.assertFalse(unified.review_current(ROOT, changed))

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
        self.assertIn('PhysProof.hydrogen_refutes_finite_mass_band', {c['name'] for c in row['claims']})
        self.assertEqual(row['review_status'], 'reviewed_bound')
        self.assertIn('not full QED', row['review']['limits'])
        self.assertEqual(data['hub']['name'], 'PhysProof.unified_validation_with_quantum_protocols')
        self.assertEqual(row['trail'][-1]['name'], data['hub']['name'])


if __name__ == '__main__':
    unittest.main()
