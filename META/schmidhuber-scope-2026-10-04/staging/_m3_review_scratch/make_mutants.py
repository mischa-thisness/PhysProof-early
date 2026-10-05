#!/usr/bin/env python3
"""Reviewer controls: build mutants of the staged file. Each must FAIL to compile.
Mutants live only in the scratch directory."""
import sys, os

src_path, out_dir = sys.argv[1], sys.argv[2]
src = open(src_path, encoding="utf-8").read()

def one(old, new):
    assert src.count(old) == 1, (src.count(old), old)
    return src.replace(old, new)

mutants = {
    # M1: headline expectation identity off by a factor 2
    "mutant1_expected_factor2.lean": one(
        "    ∑ a, d.fst.prob a * bayesSurprise d a = mutualInfo d := by",
        "    ∑ a, d.fst.prob a * bayesSurprise d a = 2 * mutualInfo d := by"),
    # M2: observer-independence iff with the wrong entropy value
    "mutant2_observer_iff_H1.lean": one(
        "    (∀ d : FinDist (X × X), d.fst = p → mutualInfo d = 0) ↔ H p = 0 := by",
        "    (∀ d : FinDist (X × X), d.fst = p → mutualInfo d = 0) ↔ H p = 1 := by"),
    # M3: live-hypotheses iff with the support guard dropped on one side (kernel-false by the in-file control)
    "mutant3_boring_iff_unguarded.lean": one(
        "      ∀ θ θ', 0 < w.prob θ → 0 < w.prob θ' → K θ = K θ' := by",
        "      ∀ θ θ', 0 < w.prob θ → K θ = K θ' := by"),
    # M4: guards must fire on a sorry
    "mutant4_guard_canary.lean": src + (
        "\nnamespace PhysProof.InformationTheory.Bayes\n"
        "theorem m3_review_canary : (1 : ℕ) = 1 := sorry\n"
        "assert_no_sorry m3_review_canary\n"
        "assert_pure_kernel m3_review_canary\n"
        "end PhysProof.InformationTheory.Bayes\n"),
    # M5: pointwise zero set with the evidence replaced by a wrong constant
    "mutant5_infoGain_zero_iff_wrong.lean": one(
        "    infoGain w K x h = 0 ↔ ∀ θ, 0 < w.prob θ → (K θ).prob x = evidence w K x := by",
        "    infoGain w K x h = 0 ↔ ∀ θ, 0 < w.prob θ → (K θ).prob x = 1 := by"),
}
for name, text in mutants.items():
    open(os.path.join(out_dir, name), "w", encoding="utf-8").write(text)
    print("wrote", name)
