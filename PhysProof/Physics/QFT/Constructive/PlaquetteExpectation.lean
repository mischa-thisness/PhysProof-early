/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: plaquette_expectation
label: The plaquette expectation against the Wilson-Gibbs measure
phase: 4
difficulty: medium
blocks:
blockedBy: wilson_gibbs_measure
desc: road-003 U4 (the honest half) — the plaquette/Wilson-loop observable (1/N)·Re tr U_p as a genuine integral against the constructed Wilson-Gibbs measure, with the two-sided bound |⟨W_p⟩| ≤ 1 PROVED (entry bound → trace bound → norm_integral against mass one) and integrability proved, SU(2) anchor instantiated. The unit's other half — instantiating LatticeGaugeTheory's WilsonLoopExpectation — was REPRICED by the statement audit run here: that structure's expectation_pos field demands strict positivity whose docstring justification is invalid (the integrand is sign-indefinite — the SU(2) center gives Re tr(−1)/2 = −1 — and at β = 0 the expectation of a nontrivial loop is exactly 0 by character orthogonality), so a constructed instance needs β > 0 plus a real positivity argument, now road-003 U4b.
relevance: The M2 correlation-decay road (D1 summit) is stated in exactly these expectations; the honest rung-3 restatements of latticeGapSurvivesContinuumLimit_unconditional quantify over them. First genuine observable-expectation against the first interacting gauge measure in the tree.
diffRationale: Medium — the bound chain is short because U3's engine and the s888 entry-bound brick carry it; the value is the statement finding (a false-justified assumed field caught before an instance was forced through it).
ref: road-2026-08-26-003 U4/U4b; WilsonGibbsMeasure.lean; LatticeGaugeTheory.lean WilsonLoopExpectation
integrity: 100
findings: 1
contagion: 0
auditDate: 2026-08-26
---
# The plaquette expectation, as a genuine integral

`⟨W_p⟩_β = ∫ (1/N)·Re tr U_p dμ_β` against the constructed Wilson–Gibbs
measure, with everything proved:

* the **entry bound → trace bound**: `|Re tr U| ≤ N` for `U ∈ SU(N)`
  (each diagonal entry has norm ≤ 1 by the s888 unitarity bound);
* the **observable bound** `|W_p(U)| ≤ 1` and its integral consequence
  `|⟨W_p⟩| ≤ 1` (norm-of-integral against mass one) — the honest form of
  the `[0,1]` normalization `WilsonLoopExpectation` asserts;
* **integrability** of the observable (continuous, bounded, probability
  measure).

**What is deliberately NOT here**: an instance of
`WilsonLoopExpectation`. Its `expectation_pos` field demands strict
positivity for every loop, justified in its docstring by "the integrand
is continuous and the measure is strictly positive on opens" — but the
integrand is sign-indefinite (`Re tr(−1)/2 = −1` on the `SU(2)` center)
and at `β = 0` the expectation of a nontrivial loop is exactly `0` by
character orthogonality, so that justification proves nothing and the
statement itself fails at the Haar point. The honest instance (β > 0,
real positivity argument, rectangular-loop geometry) is road-003 U4b.
-/

import PhysProof.Physics.QFT.Constructive.WilsonGibbsMeasure

set_option autoImplicit false

namespace PhysProof
namespace WilsonGibbs

open MeasureTheory WilsonConfiguration Matrix

variable {N : ℕ} {E : Type*} [Fintype E]

/-- **The trace bound**: the real part of the trace of an `SU(N)` element
is at most `N` in absolute value — the diagonal entries each have norm at
most `1` (the s888 unitarity entry bound), and there are `N` of them. -/
theorem abs_re_trace_le (g : GaugeGroup N) :
    |((g : Matrix (Fin N) (Fin N) ℂ).trace).re| ≤ (N : ℝ) := by
  have hmem : (g : Matrix (Fin N) (Fin N) ℂ) ∈ Matrix.unitaryGroup (Fin N) ℂ :=
    (Matrix.mem_specialUnitaryGroup_iff.mp g.prop).1
  refine (Complex.abs_re_le_norm _).trans ?_
  calc ‖(g : Matrix (Fin N) (Fin N) ℂ).trace‖
      = ‖∑ i, (g : Matrix (Fin N) (Fin N) ℂ) i i‖ := by
        simp [Matrix.trace, Matrix.diag]
    _ ≤ ∑ i, ‖(g : Matrix (Fin N) (Fin N) ℂ) i i‖ := norm_sum_le _ _
    _ ≤ ∑ _i : Fin N, (1 : ℝ) :=
        Finset.sum_le_sum fun i _ =>
          UnitaryGroupCompact.norm_entry_le_one N hmem i i
    _ = (N : ℝ) := by simp

/-- **The plaquette observable** `W_p(U) = (1/N)·Re tr U_p` — the genuine
`Matrix.trace` of the plaquette holonomy, normalized by the fundamental
dimension. -/
noncomputable def plaqObservable (p : Fin 4 → E × Bool)
    (U : ConfigSpace N E) : ℝ :=
  (1 / (N : ℝ)) * ((plaqHolonomy U p : Matrix (Fin N) (Fin N) ℂ).trace).re

theorem continuous_plaqObservable (p : Fin 4 → E × Bool) :
    Continuous (plaqObservable (N := N) (E := E) p) := by
  unfold plaqObservable
  exact continuous_const.mul (Complex.continuous_re.comp
    ((continuous_subtype_val.comp (continuous_plaqHolonomy p)).matrix_trace))

/-- **The observable is bounded by one** — pointwise, two-sided, for every
`N` (at `N = 0` the empty trace makes it `0`). This is the honest content
behind the "normalized to `[0,1]`" phrase in `WilsonLoopExpectation`:
what unitarity actually gives is `[−1,1]`. -/
theorem abs_plaqObservable_le_one (p : Fin 4 → E × Bool)
    (U : ConfigSpace N E) : |plaqObservable (N := N) p U| ≤ 1 := by
  unfold plaqObservable
  rcases Nat.eq_zero_or_pos N with hN | hN
  · subst hN; simp
  · have hN' : (0 : ℝ) < (N : ℝ) := by exact_mod_cast hN
    rw [abs_mul, abs_of_pos (show (0 : ℝ) < 1 / (N : ℝ) by positivity)]
    calc 1 / (N : ℝ) * |((plaqHolonomy U p :
            Matrix (Fin N) (Fin N) ℂ).trace).re|
        ≤ 1 / (N : ℝ) * (N : ℝ) := by
          have := abs_re_trace_le (plaqHolonomy U p)
          gcongr
      _ = 1 := by field_simp

/-- The observable is integrable against the Wilson–Gibbs measure —
continuous and bounded, against a probability measure. -/
theorem integrable_plaqObservable (P : Finset (Fin 4 → E × Bool)) (β : ℝ)
    (p : Fin 4 → E × Bool) :
    Integrable (plaqObservable (N := N) p)
      (wilsonGibbs (N := N) (E := E) P β) := by
  haveI := wilsonGibbs_isProbability (N := N) (E := E) P β
  refine Integrable.mono' (integrable_const 1)
    (continuous_plaqObservable p).aestronglyMeasurable
    (Filter.Eventually.of_forall fun U => ?_)
  rw [Real.norm_eq_abs]
  exact abs_plaqObservable_le_one p U

/-- **The plaquette expectation** `⟨W_p⟩_β` — a genuine Bochner integral
against the constructed Wilson–Gibbs measure, the object the M2
correlation-decay road quantifies over. -/
noncomputable def plaqExpectation (P : Finset (Fin 4 → E × Bool)) (β : ℝ)
    (p : Fin 4 → E × Bool) : ℝ :=
  ∫ U, plaqObservable p U ∂(wilsonGibbs (N := N) (E := E) P β)

/-- **The expectation bound** `|⟨W_p⟩| ≤ 1` — the pointwise bound
integrated against mass one. -/
theorem abs_plaqExpectation_le_one (P : Finset (Fin 4 → E × Bool)) (β : ℝ)
    (p : Fin 4 → E × Bool) :
    |plaqExpectation (N := N) (E := E) P β p| ≤ 1 := by
  haveI := wilsonGibbs_isProbability (N := N) (E := E) P β
  have h := norm_integral_le_of_norm_le_const
    (μ := wilsonGibbs (N := N) (E := E) P β)
    (f := plaqObservable p) (C := 1)
    (Filter.Eventually.of_forall fun U => by
      rw [Real.norm_eq_abs]; exact abs_plaqObservable_le_one p U)
  rw [Real.norm_eq_abs] at h
  change |∫ U, plaqObservable p U ∂wilsonGibbs P β| ≤ 1
  simpa [probReal_univ] using h

/-- Upper half of the two-sided bound. -/
theorem plaqExpectation_le_one (P : Finset (Fin 4 → E × Bool)) (β : ℝ)
    (p : Fin 4 → E × Bool) :
    plaqExpectation (N := N) (E := E) P β p ≤ 1 :=
  (abs_le.mp (abs_plaqExpectation_le_one P β p)).2

/-- Lower half of the two-sided bound — `−1`, not `0`: strict positivity
is exactly what the `expectation_pos` field of `WilsonLoopExpectation`
cannot get from unitarity alone (see the module docstring and road-003
U4b). -/
theorem neg_one_le_plaqExpectation (P : Finset (Fin 4 → E × Bool)) (β : ℝ)
    (p : Fin 4 → E × Bool) :
    -1 ≤ plaqExpectation (N := N) (E := E) P β p :=
  (abs_le.mp (abs_plaqExpectation_le_one P β p)).1

/-- **The SU(2) 2×2-lattice anchor**: the expectation of the genuine
anchor plaquette against its own Wilson–Gibbs measure obeys the bound,
concretely instantiated. -/
theorem su2_plaqExpectation_anchor (β : ℝ) :
    |plaqExpectation (N := 2) (E := Fin 8) {anchorPlaquette} β
      anchorPlaquette| ≤ 1 :=
  abs_plaqExpectation_le_one _ _ _

-- Type-check verification (Core Principle 6)
#check @abs_re_trace_le
#check @plaqObservable
#check @plaqExpectation
#check @abs_plaqExpectation_le_one
#check @su2_plaqExpectation_anchor

end WilsonGibbs
end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof.WilsonGibbs
assert_no_sorry abs_re_trace_le
assert_no_sorry abs_plaqObservable_le_one
assert_no_sorry integrable_plaqObservable
assert_no_sorry abs_plaqExpectation_le_one
assert_no_sorry su2_plaqExpectation_anchor
end PhysProof.WilsonGibbs
-- ============================================================

-- ============================================================
-- Pure-kernel guards
namespace PhysProof.WilsonGibbs
assert_pure_kernel abs_re_trace_le
assert_pure_kernel abs_plaqObservable_le_one
assert_pure_kernel integrable_plaqObservable
assert_pure_kernel abs_plaqExpectation_le_one
assert_pure_kernel su2_plaqExpectation_anchor
end PhysProof.WilsonGibbs
-- ============================================================
