#!/usr/bin/env python3
"""Fast runner error-classification tests. Actual Lean tests are opt-in separately."""
import importlib.util
import copy
from pathlib import Path
import sys
import unittest
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
spec = importlib.util.spec_from_file_location('compiled_honesty', ROOT / 'scripts/compiled-honesty-check.py')
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)


class Controls(unittest.TestCase):
    def test_accept_control_requires_actual_success_without_timeout(self):
        self.assertTrue(c.assess_build({'exit_code': 0, 'timed_out': False}, 'clean build'))
        for receipt in ({'exit_code': 1}, {'exit_code': 37}, {'exit_code': -15},
                        {'exit_code': None}, {'exit_code': 0, 'timed_out': True}, {}):
            with self.subTest(receipt=receipt):
                self.assertFalse(c.assess_build(receipt, ''))

    def test_arbitrary_failure_is_not_a_guard_success(self):
        for log in ('error: unknown identifier sorryAx', 'error: import failed', ''):
            self.assertFalse(c.assess_build({'exit_code': 1}, log, 'sorryAx'))

    def test_timeout_or_success_cannot_pass_negative_control(self):
        log = "error: assert_pure_kernel failed: 'bad' depends on non-standard axiom(s) [sorryAx]"
        self.assertFalse(c.assess_build({'exit_code': None, 'timed_out': True}, log, 'sorryAx'))
        self.assertFalse(c.assess_build({'exit_code': 0}, log, 'sorryAx'))
        self.assertTrue(c.assess_build({'exit_code': 1}, log, 'sorryAx'))

    def test_other_axiom_does_not_satisfy_expected_rejection(self):
        log = "error: assert_pure_kernel failed: 'bad' depends on non-standard axiom(s) [custom]\nwarning: sorryAx elsewhere"
        self.assertFalse(c.assess_build({'exit_code': 1}, log, 'sorryAx'))

    def test_boundary_is_explicitly_conditional(self):
        contract = c.fixture_contract('conditionalGap', 'conditional_specification')
        self.assertFalse(contract['companion_required'])
        self.assertEqual(contract['classification'], 'conditional_specification')

    def test_semantic_expected_statuses_reject_wrong_or_unknown_verdicts(self):
        for label, expected in [('semantic_base', 'pass'), ('changed_type', 'review_required'),
                                ('missing_companion', 'fail')]:
            self.assertTrue(c.assess_semantic_control(label, {'status': expected}))
            for status in ('pass', 'review_required', 'fail', 'unknown', None):
                if status != expected:
                    with self.subTest(case=label, status=status):
                        self.assertFalse(c.assess_semantic_control(label, {'status': status}))
        self.assertFalse(c.assess_semantic_control('invented_case', {'status': 'pass'}))

    def test_changed_definition_requires_unchanged_present_type_and_influence(self):
        root = c.PREFIX + 'surface'
        baseline = {'declarations': [{'name': root, 'typeHash': 'same-type'}]}
        candidate = copy.deepcopy(baseline)
        report = {'status': 'review_required', 'comparison': {'definition_influence': {root: ['helper']}}}
        self.assertTrue(c.assess_semantic_control('changed_definition', report, candidate, baseline))
        candidate['declarations'][0]['typeHash'] = 'changed-type'
        self.assertFalse(c.assess_semantic_control('changed_definition', report, candidate, baseline))
        for missing in ({'declarations': []}, {'declarations': [{'name': root, 'typeHash': None}]}, None):
            self.assertFalse(c.assess_semantic_control('changed_definition', report, missing, baseline))
        candidate = copy.deepcopy(baseline)
        for wrong in ({'status': 'pass', 'comparison': report['comparison']},
                      {'status': 'review_required', 'comparison': {'definition_influence': {}}}):
            self.assertFalse(c.assess_semantic_control('changed_definition', wrong, candidate, baseline))

    def test_pure_logic_boundary_requires_both_exact_conditional_contracts(self):
        contracts = [c.fixture_contract('conditionalGap', 'conditional_specification'),
                     c.fixture_contract('impossiblePremise', 'conditional_impossible_premise')]
        good = {'status': 'review_required', 'contracts': contracts}
        self.assertTrue(c.assess_semantic_control('pure_logic_boundary', good))
        wrong = copy.deepcopy(good); wrong['contracts'][1]['classification'] = 'mathematical_theorem'
        self.assertFalse(c.assess_semantic_control('pure_logic_boundary', wrong))
        for bad in ({'status': 'pass', 'contracts': contracts},
                    {'status': 'review_required', 'contracts': []},
                    {'status': 'review_required', 'contracts': [contracts[0], contracts[0]]}):
            self.assertFalse(c.assess_semantic_control('pure_logic_boundary', bad))

    def test_complete_run_requires_all_controls_and_stable_inputs(self):
        builds = [{'case': name, 'passed': True} for name in sorted(c.BUILD_CASES)]
        semantic = [{'case': name, 'passed': True} for name in sorted(c.SEMANTIC_EXPECTATIONS)]
        trust = [{'case': name, 'passed': True} for name in sorted(c.TRUST_CASES)]
        self.assertTrue(c.assess_complete_run(builds, semantic, True, trust))
        for unchanged in (False, None, 'true'):
            self.assertFalse(c.assess_complete_run(builds, semantic, unchanged, trust))
        self.assertFalse(c.assess_complete_run(builds[:-1], semantic, True, trust))
        self.assertFalse(c.assess_complete_run(builds, semantic[:-1], True, trust))
        self.assertFalse(c.assess_complete_run(builds, semantic, True, trust[:-1]))
        self.assertFalse(c.assess_complete_run(builds, semantic, True))
        self.assertFalse(c.assess_complete_run([], [], True, []))
        failed = copy.deepcopy(semantic); failed[0]['passed'] = False
        self.assertFalse(c.assess_complete_run(builds, failed, True, trust))
        failed_trust = copy.deepcopy(trust); failed_trust[0]['passed'] = False
        self.assertFalse(c.assess_complete_run(builds, semantic, True, failed_trust))
        duplicate = builds[:-1] + [builds[0]]
        self.assertFalse(c.assess_complete_run(duplicate, semantic, True, trust))

    def test_replay_rejection_must_come_from_the_kernel(self):
        kernel = ("while replaying declaration 'PhysProof.CompiledHonesty.bypassed':\n"
                  "(kernel) declaration type mismatch")
        self.assertTrue(c.assess_replay({'exit_code': 1}, kernel, True))
        for receipt, log in (({'exit_code': 0}, kernel), ({'exit_code': 1}, 'error: helper crashed'),
                             ({'exit_code': 139}, 'Segmentation fault'), ({'exit_code': None, 'timed_out': True}, kernel),
                             ({'exit_code': 1}, "(kernel) declaration type mismatch in 'other'")):
            with self.subTest(receipt=receipt, log=log):
                self.assertFalse(c.assess_replay(receipt, log, True))
        self.assertTrue(c.assess_replay({'exit_code': 0}, 'Environment replay: CLEAN (3 modules)', False))
        self.assertFalse(c.assess_replay({'exit_code': 0}, 'TIMEOUT after 300s', False))
        self.assertFalse(c.assess_replay({'exit_code': 1}, 'CLEAN', False))

    def test_table_drop_requires_every_carrier_accounted_for(self):
        planted = {'P.t0': 'sorryAx', 'P.s0': 'P.Opq'}
        def result(impure, mismatches):
            return {'scanned': 2, 'impure': impure,
                    'table_check': {'method': c.census.TABLE_CHECK_METHOD, 'nodes': 2, 'seeds': 2,
                                    'compared': 2, 'foreign_axioms': [], 'mismatches': mismatches}}
        reported = result({'P.t0': {'axioms': ['sorryAx']}, 'P.s0': {'axioms': ['P.Opq']}}, [])
        self.assertEqual(c.assess_table_drop(reported, planted), (True, 0))
        caught = result({'P.t0': {'axioms': ['sorryAx']}},
                        [{'name': 'P.s0', 'missing': ['P.Opq'], 'surplus': []}])
        self.assertEqual(c.assess_table_drop(caught, planted), (True, 1))
        silent = result({'P.t0': {'axioms': ['sorryAx']}}, [])
        self.assertFalse(c.assess_table_drop(silent, planted)[0])
        for broken in (None, {'impure': {}}, result({}, [])):
            self.assertFalse(c.assess_table_drop(broken, planted)[0])


if __name__ == '__main__':
    unittest.main()
