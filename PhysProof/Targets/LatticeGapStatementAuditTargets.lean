/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.Constructive.LatticeLimitStatementAudit
import PhysProof.Targets.MassGapFromLattice
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# The lattice-gap statement audit over the defined 4-D Targets pair

Companion of `PhysProof/Physics/QFT/Constructive/LatticeLimitStatementAudit.lean`
(section "Rung 3 revisited", s920). It holds the part of that audit which is
stated over the defined 4-D `sSup` transfer-matrix pair of
`Targets/MassGapFromLattice.lean`:

* `targets_near_continuum_iff` (s920 P3): at one fixed coupling `β`, the
  near-continuum form `∃ c > 0, ∀ a ∈ (0, a₀], c ≤ latticeMassGap β a` over
  that pair holds iff `0 < -log (λ₁ / λ₀)`, the sign of one lattice number;
* the pure-kernel guards on `transferMatrix_largestEigenvalue`,
  `transferMatrix_secondEigenvalue`, `latticeMassGap` and
  `lattice_massGap_uniform_hbound_unsatisfiable`. They back the words
  "defined, axiom-free 4-D pair" in the audit, in `LatticeLimit.lean` and in
  `TransferMatrix.lean`.

Why a separate module: the audit is a `Physics` module, and an import of a
`Targets` module from it would be an upward edge in the layer map of
`scripts/check-architecture-layers.py` that is not in
`.architecture-layers-baseline.json`, so `--gate` would reject it. A `Targets`
module may import `Physics`, so this one imports the audit and
`MassGapFromLattice`. The declaration name, its statement, its proof, its
docstring and its guards are the ones the audit carried at `2ff0eb5d5`,
unchanged, in the same namespace
`PhysProof.Constructive.LatticeLimitStatementAudit`.

## What this does NOT prove

Anything about the sign of `-log (λ₁ / λ₀)`. The pair's spectral facts
(nonemptiness, boundedness, simplicity of the top eigenvalue) are unproved, so
it is not "the 4-D spectrum", and an empty or unbounded eigenvalue set makes
the `sSup` a junk value. `latticeGapSurvivesContinuumLimit_unconditional`
(`LatticeLimit.lean`) keeps its `sorry`; nothing here touches it.
-/

set_option autoImplicit false

namespace PhysProof.Constructive

namespace LatticeLimitStatementAudit

open Real

/-- **The defined 4-D pair at a fixed coupling, near the continuum, is one
number's positivity (s920 P3).** Over the axiom-free `sSup` pair of
`Targets/MassGapFromLattice.lean`, the near-continuum form
`∃ c > 0, ∀ a ∈ (0, a₀], c ≤ latticeMassGap β a` holds iff
`0 < -log (λ₁ / λ₀)` at the one coupling `β`. The spacing binder is inert,
because that transfer matrix takes no spacing and `latticeMassGap = C / a`.

Together with `lattice_massGap_uniform_hbound_unsatisfiable` (the all-spacings
form is false), this shows that restating the target over this pair at fixed
`β`, "exactly as 2-D is stated", is either false or a finite-lattice
statement. What this does NOT prove: anything about the sign of
`-log (λ₁ / λ₀)`; the pair's spectral facts are unproved, and an empty or
unbounded eigenvalue set makes the `sSup` a junk value. -/
theorem targets_near_continuum_iff {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [PhysProof.CompactSimpleLieGroup G]
    [SecondCountableTopology G]
    (N : ℕ) (β : ℝ) (trace : G → ℝ) (n : ℕ) (htrace : Continuous trace)
    (a₀ : ℝ) (ha₀ : 0 < a₀) :
    (∃ c : ℝ, 0 < c ∧ ∀ a : ℝ, 0 < a → a ≤ a₀ →
        c ≤ PhysProof.latticeMassGap (G := G) (N := N) β a trace n htrace) ↔
      0 < -Real.log
        (PhysProof.transferMatrix_secondEigenvalue (G := G) (N := N) β trace n htrace /
          PhysProof.transferMatrix_largestEigenvalue (G := G) (N := N) β trace n htrace) := by
  set C : ℝ := -Real.log
    (PhysProof.transferMatrix_secondEigenvalue (G := G) (N := N) β trace n htrace /
      PhysProof.transferMatrix_largestEigenvalue (G := G) (N := N) β trace n htrace)
    with hC
  have hgap : ∀ a : ℝ,
      PhysProof.latticeMassGap (G := G) (N := N) β a trace n htrace = C / a := by
    intro a; simp only [PhysProof.latticeMassGap, hC]; ring
  simp only [hgap]
  constructor
  · rintro ⟨c, hc, h⟩
    have h1 := h a₀ ha₀ le_rfl
    rw [le_div_iff₀ ha₀] at h1
    nlinarith
  · intro hCpos
    refine ⟨C / a₀, div_pos hCpos ha₀, fun a ha hle => ?_⟩
    exact div_le_div_of_nonneg_left hCpos.le ha hle

-- Type-check verification (Core Principle 6)
#check @targets_near_continuum_iff

end LatticeLimitStatementAudit

end PhysProof.Constructive

-- ============================================================
-- Sorry regression guard (moved from LatticeLimitStatementAudit.lean with the theorem)
namespace PhysProof.Constructive
assert_no_sorry LatticeLimitStatementAudit.targets_near_continuum_iff
end PhysProof.Constructive
-- ============================================================

-- ============================================================
-- Pure-kernel guards (moved from LatticeLimitStatementAudit.lean): the audit
-- lemma over the 4-D Targets pair, and the defined 4-D Targets pair that the
-- corrected LatticeLimit.lean NOTE cites as axiom-free.
namespace PhysProof.Constructive.LatticeLimitStatementAudit
assert_pure_kernel targets_near_continuum_iff
assert_pure_kernel PhysProof.transferMatrix_largestEigenvalue
assert_pure_kernel PhysProof.transferMatrix_secondEigenvalue
assert_pure_kernel PhysProof.latticeMassGap
assert_pure_kernel PhysProof.lattice_massGap_uniform_hbound_unsatisfiable
end PhysProof.Constructive.LatticeLimitStatementAudit
-- ============================================================
