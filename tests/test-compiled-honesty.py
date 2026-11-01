#!/usr/bin/env python3
"""Fast runner error-classification tests. Actual Lean tests are opt-in separately."""
import importlib.util
from pathlib import Path
import sys
import unittest
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
spec = importlib.util.spec_from_file_location('compiled_honesty', ROOT / 'scripts/compiled-honesty-check.py')
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)


class Controls(unittest.TestCase):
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


if __name__ == '__main__':
    unittest.main()
