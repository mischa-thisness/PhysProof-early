/- @dashboard
id: bounded_borel_integration
label: Bounded-Borel Integration (BorelPVM)
phase: 1
difficulty: hard
blocks: spectral_measure_uniqueness
blockedBy: borel_pvm
desc: The bounded-symbol integration layer at Borel grade — the missing pipe the s776 uniqueness recon identified (the first pre-registered bank risk to survive contact in three stages). Target shape R1-R5 per the program bank §12: port the norm_stepApprox_le family, build the Cauchy limit CLM integralBoundedB for bounded uniformly continuous symbols (the resolvent symbol (t-z)^{-1} is the consumer), matrix elements = offDiagIntegralB, then the resolvent left-inverse over RepresentsBW. Opened s777 with the projection-algebra twins; the Pythagoras/Bessel ports are the s778 brick.
relevance: spectral_uniqueBW (route (ii)) consumes this layer at every step; the legacy all-sets integralBounded rides the weighted_stepFun_L2_convergence debt axiom precisely because this Cauchy leg was never completed — building it at Borel grade for the continuous-bounded class retires the REASON the debt existed, on the grade where the spectral theorem is true.
ref: META/spectral-general-case-program-2026-07-23.md §12, BorelPVM.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Thm VIII.5-VIII.6 | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Schmüdgen, Unbounded Self-adjoint Operators on Hilbert Space, Ch. 4-5 | https://doi.org/10.1007/978-94-007-4753-1 | source
---
# Bounded-Borel integration at Borel grade (Stage 4, R-road)

The integration layer `spectral_uniqueBW`'s resolvent route consumes.
Opened s777; the norm-bound ports and the Cauchy limit are the next bricks.
-/

/- NARRATIVE
The s776 recon found the first genuinely empty drawer of the spectral
general-case program: `BorelPVM.stepApprox` carries only linearity lemmas —
no norm bound, no Cauchy machinery, no limit operator. Route (ii) for
uniqueness needs all three (the resolvent `R_E(z) = ∫ (t − z)⁻¹ dE` is a
limit of step approximations, and the agreement argument runs through its
matrix elements). This file is that layer's home, built brick by brick per
the bank's R1–R5 decomposition. The all-sets file supplies port sources for
the norm bounds (self-contained Pythagoras arguments whose ingredients all
have Borel twins); the Cauchy leg is genuinely new at every grade — the
legacy measurable-symbol route axiomatized it (`weighted_stepFun_L2_convergence`),
and the continuous-bounded class built here dodges that debt honestly.

s777 opens with the projection-algebra twins (`proj_subset`, `proj_commute`,
`proj_subset_zero`): three lines each over `proj_inter`, and the exact
shape the outer-bound port (R1) and the band-localization step (R4) consume.
-/

import PhysProof.Analysis.UnboundedOperator.BorelPVM
import Mathlib.Util.AssertNoSorry

open MeasureTheory Set
open scoped ENNReal

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
  [CompleteSpace H]

namespace BorelPVM

/-! ## R0 — the projection algebra twins (s777)

Borel-grade ports of the all-sets `proj_subset` / `proj_commute` /
`proj_subset_zero` (SpectralMeasure.lean §"projection algebra"): pure
`proj_inter` consequences, quantified over measurable sets. R1's outer
bound factors `stepApprox` summands through the window projection with
exactly `proj_subset`; R4's band localization uses `proj_subset_zero`'s
monotonicity shape. -/

/-- **Nesting law**: for measurable `S ⊆ T`, `E(S) ∘ E(T) = E(S)`.
`proj_inter` at `S ∩ T = S`. -/
theorem proj_subset (E : BorelPVM H) {S T : Set ℝ}
    (hS : MeasurableSet S) (hT : MeasurableSet T) (h : S ⊆ T) :
    (E.proj S hS).toClm.comp (E.proj T hT).toClm = (E.proj S hS).toClm := by
  have hinter := E.proj_inter S T hS hT
  rw [E.proj_congr (Set.inter_eq_left.mpr h) (hS.inter hT) hS] at hinter
  exact hinter.symm

/-- **Spectral projections commute** at Borel grade: `proj_inter` plus
`S ∩ T = T ∩ S`. -/
theorem proj_commute (E : BorelPVM H) {S T : Set ℝ}
    (hS : MeasurableSet S) (hT : MeasurableSet T) :
    (E.proj S hS).toClm.comp (E.proj T hT).toClm =
      (E.proj T hT).toClm.comp (E.proj S hS).toClm := by
  rw [← E.proj_inter S T hS hT, ← E.proj_inter T S hT hS,
    E.proj_congr (Set.inter_comm S T) (hS.inter hT) (hT.inter hS)]

/-- **Monotonicity for zero projections**: measurable `S ⊆ T` with
`E(T) = 0` forces `E(S) = 0`. -/
theorem proj_subset_zero (E : BorelPVM H) {S T : Set ℝ}
    (hS : MeasurableSet S) (hT : MeasurableSet T) (h : S ⊆ T)
    (hzero : E.proj T hT = OrthogonalProjection.zero) :
    E.proj S hS = OrthogonalProjection.zero := by
  have hcomp := E.proj_subset hS hT h
  rw [hzero] at hcomp
  simp only [OrthogonalProjection.zero, ContinuousLinearMap.comp_zero] at hcomp
  have hclm_zero : (E.proj S hS).toClm = 0 := hcomp.symm
  cases h_eq : E.proj S hS
  simp only [OrthogonalProjection.zero, OrthogonalProjection.mk.injEq]
  rw [h_eq] at hclm_zero
  exact hclm_zero

end BorelPVM

/-! ## Inline probes (CLAUDE.md core principle 6) -/

section Probes

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
  [CompleteSpace H]

-- The nesting law at a concrete pair of nested bands.
example (E : BorelPVM H) :
    (E.proj (Ico (0:ℝ) 1) measurableSet_Ico).toClm.comp
      (E.proj (Ico (-1:ℝ) 2) measurableSet_Ico).toClm
    = (E.proj (Ico (0:ℝ) 1) measurableSet_Ico).toClm :=
  E.proj_subset _ _ (fun t ht => ⟨by linarith [ht.1], by linarith [ht.2]⟩)

-- Commutation is symmetric in the two bands.
example (E : BorelPVM H) (S T : Set ℝ) (hS : MeasurableSet S)
    (hT : MeasurableSet T) :
    (E.proj S hS).toClm.comp (E.proj T hT).toClm =
      (E.proj T hT).toClm.comp (E.proj S hS).toClm :=
  E.proj_commute hS hT

end Probes

end PhysProof
