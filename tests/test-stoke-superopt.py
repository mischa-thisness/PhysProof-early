"""Adversarial checks for the finite search/certification boundary."""
import importlib.util
import math
from pathlib import Path
import unittest

SPEC = importlib.util.spec_from_file_location("stoke", Path(__file__).resolve().parents[1] / "scripts/stoke-superopt.py")
stoke = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(stoke)


class CertifiedSearchTests(unittest.TestCase):
    def test_wraparound_and_invalid_instruction(self):
        self.assertEqual(stoke.evaluate(("add1",), 15), 0)
        self.assertEqual(stoke.evaluate(("not",), 0), 15)
        self.assertEqual(stoke.evaluate(("shl1",), 15), 14)
        with self.assertRaises(ValueError):
            stoke.evaluate(("bogus",), 0)
        with self.assertRaises(ValueError):
            stoke.evaluate(("nop",), 16)

    def test_paper_erratum(self):
        self.assertEqual(stoke.acceptance_probability(2, 1), 1)
        self.assertEqual(stoke.acceptance_probability(0, 0), 1)
        self.assertAlmostEqual(stoke.acceptance_probability(1, 2), math.exp(-1))
        self.assertEqual(stoke.acceptance_probability(0, 100, 0), 1)
        self.assertEqual(stoke.acceptance_probability(-1e308, 1e308, 0), 1)
        for invalid in (-1, float("nan"), float("inf")):
            with self.assertRaises(ValueError):
                stoke.acceptance_probability(1, 2, invalid)

    def test_testcases_do_not_certify(self):
        target = stoke.TARGETS["increment_twice"]
        impostor = ("xor2", "nop", "nop", "nop")
        self.assertEqual(stoke.sample_error(target, impostor, [0, 1]), 0)
        witness = stoke.counterexample(target, impostor)
        self.assertEqual(witness, 2)
        self.assertGreater(stoke.sample_error(target, impostor, [0, 1, witness]), 0)
        self.assertEqual(stoke.certified_update(target, target, impostor), target)

    def test_hard_gate_accepts_only_cheaper_equivalent(self):
        target = stoke.TARGETS["increment_twice"]
        good = ("add2", "nop", "nop", "nop")
        self.assertEqual(stoke.certified_update(target, target, good), good)
        self.assertEqual(stoke.certified_update(target, good, target), good)

    def test_disconnected_correct_region(self):
        result = stoke.barrier_control()
        self.assertTrue(result["goal_equivalent"])
        self.assertEqual(result["correct_one_slot_neighbors"], [])
        self.assertIsNotNone(result["intermediate_counterexample"])
        self.assertLess(result["goal_cost"], result["start_cost"])
        for left, right in ((result["start"], result["intermediate"]),
                            (result["intermediate"], result["goal"])):
            self.assertEqual(sum(a != b for a, b in zip(left, right)), 1)

    def test_seeded_runs_preserve_invariant_and_refine(self):
        saw_refinement = False
        saw_wrong_move = False
        for target in stoke.TARGETS.values():
            for seed in range(4):
                for mode in ("stochastic", "correct_only"):
                    result = stoke.search(target, seed, 150, mode)
                    self.assertEqual(result, stoke.search(target, seed, 150, mode))
                    costs = [row["cost"] for row in result["trajectory"]]
                    self.assertEqual(costs, sorted(costs, reverse=True))
                    for row in result["trajectory"]:
                        self.assertIsNone(stoke.counterexample(target, tuple(row["program"])))
                    for refinement in result["refinements"]:
                        candidate = tuple(refinement["candidate"])
                        witness = refinement["input"]
                        self.assertNotEqual(stoke.evaluate(target, witness), stoke.evaluate(candidate, witness))
                    self.assertEqual(len(result["samples"]), len(set(result["samples"])))
                    self.assertIsNone(stoke.counterexample(target, tuple(result["best"])))
                    saw_refinement |= bool(result["refinements"])
                    saw_wrong_move |= bool(result["accepted_incorrect_moves"])
                    if mode == "correct_only":
                        self.assertEqual(result["accepted_incorrect_moves"], 0)
        self.assertTrue(saw_refinement)
        self.assertTrue(saw_wrong_move)

    def test_bounded_optimum_and_zero_budget(self):
        for name, target in stoke.TARGETS.items():
            optimum = stoke.exhaustive_optimum(target)
            self.assertIsNone(stoke.counterexample(target, tuple(optimum["program"])))
            self.assertEqual(optimum["cost"], 2 if name == "shift_after_increment" else 1)
            self.assertEqual(optimum["correct_component_size"], 1)
            self.assertEqual(optimum["correct_component_min_cost"], stoke.instruction_count(target))
            self.assertEqual(stoke.search(target, 0, 0)["best"], list(target))

    def test_validator_accounting(self):
        original = stoke.counterexample
        calls = []
        def counted(target, candidate):
            calls.append(candidate)
            return original(target, candidate)
        stoke.counterexample = counted
        try:
            result = stoke.search(stoke.TARGETS["increment_twice"], 0, 500)
        finally:
            stoke.counterexample = original
        # One diagnostic check per accepted move, one final invariant check.
        self.assertEqual(len(calls), result["validator_calls"] + result["accepted_moves"] + 1)


if __name__ == "__main__":
    unittest.main()
