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

    def test_ack_mutant_applies_to_the_live_adapter_and_needs_a_refusal(self):
        live = (c.ROOT / 'scripts/EnvcheckCoverage.lean').read_text()
        mutant = c.mutate_skip_last(live)
        self.assertIsNotNone(mutant)
        self.assertIn('for arg in arr.pop do', mutant)
        self.assertIn('while h : idx + 1 < arr.size do', mutant)
        moved = live.replace('while h : idx < arr.size do', 'while h : idx < arr.size ∧ True do')
        self.assertIsNone(c.mutate_skip_last(moved))
        def run(workers, exit_code, log, effective=None, timed_out=False, branch=None):
            return {'workers': workers, 'effective_workers': int(workers) if effective is None else effective,
                    'branch': branch or ('single' if workers == '1' else 'strided'),
                    'receipt': {'exit_code': exit_code, 'timed_out': timed_out}, 'log': log}
        refusal = 'error: ' + c.ACK_REFUSAL
        good = [run('1', 1, refusal), run('2', 1, refusal)]
        self.assertTrue(c.assess_ack_mutant(good))
        for runs in ([run('1', 1, refusal), run('2', 0, 'CLEAN')],          # one loop acknowledges a skip
                     [run('1', 1, 'error: kernel crashed'), run('2', 1, refusal)],  # refused for another reason
                     [run('1', None, refusal, timed_out=True), run('2', 1, refusal)],
                     [run('1', 1, refusal, effective=2), run('2', 1, refusal)],     # the one-worker loop never ran
                     [run('1', 1, refusal, branch='strided'), run('2', 1, refusal)],  # adapter took the other loop
                     [run('2', 1, refusal)], []):
            self.assertFalse(c.assess_ack_mutant(runs))

    def test_bypass_worker_comes_from_the_adapter_attestation(self):
        started = [{'module': 'PhysProof', 'worker': 0}, {'module': c.MODULE, 'worker': 1}]
        self.assertEqual(c.bypass_worker({'started': started}), 1)
        self.assertIsNone(c.bypass_worker({'started': [{'module': 'PhysProof', 'worker': 0}]}))
        self.assertIsNone(c.bypass_worker({}))

    def test_table_drop_requires_every_carrier_accounted_for(self):
        t0, s0, opq = c.PREFIX + 't0', c.PREFIX + 's0', c.PREFIX + 'Opq'
        planted = {t0: 'sorryAx', s0: opq}
        def result(impure, mismatches, **extra):
            check = {'method': c.census.TABLE_CHECK_METHOD, 'nodes': 2, 'seeds': 2,
                     'compared': 2, 'foreign_axioms': [], 'upstream_sorry': [],
                     'upstream_imports_outside': [], 'unprintable_names': 0,
                     'unattributed_constants': 0, 'modules_without_axiom_table': 0,
                     'duplicate_axiom_tables': 0, 'foreign_table_entries': 0, 'redeclared_impure': [],
                     'mismatches': mismatches}
            check.update(extra)
            return {'scanned': 2, 'impure': impure, 'table_check': check}
        drop = {'name': s0, 'missing': [opq], 'surplus': []}
        caught = result({t0: {'axioms': ['sorryAx']}}, [drop])
        self.assertEqual(c.assess_table_drop(caught, planted)[:2], (True, 1))
        # No drop reproduced: the control has nothing to catch, so it fails.
        reported = result({t0: {'axioms': ['sorryAx']}, s0: {'axioms': [opq]}}, [])
        self.assertEqual(c.assess_table_drop(reported, planted)[:2], (False, 0))
        # A drop the walk misses.
        self.assertFalse(c.assess_table_drop(result({t0: {'axioms': ['sorryAx']}}, []), planted)[0])
        # The walk blind to what the table has (surplus) is not a drop caught.
        blind = result({t0: {'axioms': ['sorryAx']}, s0: {'axioms': [opq]}},
                       [{'name': s0, 'missing': [], 'surplus': [opq]}])
        self.assertFalse(c.assess_table_drop(blind, planted)[0])
        both = result({t0: {'axioms': ['sorryAx']}}, [drop, {'name': t0, 'missing': ['sorryAx'],
                                                             'surplus': [opq]}])
        self.assertFalse(c.assess_table_drop(both, planted)[0])
        # A mismatch outside the fixture, or of an axiom nobody planted.
        stray = result({t0: {'axioms': ['sorryAx']}}, [drop, {'name': 'Other.x', 'missing': [opq],
                                                              'surplus': []}])
        self.assertFalse(c.assess_table_drop(stray, planted)[0])
        alien = result({t0: {'axioms': ['sorryAx']}}, [{'name': s0, 'missing': [opq, 'X.ax'],
                                                        'surplus': []}])
        self.assertFalse(c.assess_table_drop(alien, planted)[0])
        # A refusal for some other reason does not count as catching the drop.
        foreign = result({t0: {'axioms': ['sorryAx']}}, [drop], foreign_axioms=['Mathlib.ax'])
        self.assertFalse(c.assess_table_drop(foreign, planted)[0])
        for broken in (None, {'impure': {}}, result({}, [])):
            self.assertFalse(c.assess_table_drop(broken, planted)[0])

if __name__ == '__main__':
    unittest.main()
