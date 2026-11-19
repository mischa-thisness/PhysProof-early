import META.«s1063-rq5-unbounded-witness-uniqueness».ForwardTubeEdgeUniqueness
import PhysProof.Util.AssertPureKernel

/-!
# Must-pass twins of the two must-fail mutants

**This file must elaborate (exit 0).** It shows that the two must-fail controls fail because
of the false claim, not because of their scaffolding.

* `twin_uniqueness_with_closure` is `MutantDropClosure.lean` with the two closure clauses
  restored: the same `refine` then closes.
* `mutant_one_point_goals_false` proves that the two goals `MutantOnePointDefect.lean` leaves
  unsolved are false for its `bumped` (the zero function with value `1` at the real origin):
  `bumped (realPoint 0) = 1`, so the boundary goal `0 = bumped (realPoint 0)` is `0 = 1`; and
  `bumped` is not continuous on the closed tube. Its conclusion `EqOn 0 bumped (closure cptTube)`
  is false as well.
-/

open Set

namespace PhysProof.ForwardTubeTie

open ForwardConeLaplace (realPoint)

/-- Twin of `MutantDropClosure.lean`: with `ContinuousOn Fᵢ (closure cptTube)` restored, the
same `refine` proof closes. -/
theorem twin_uniqueness_with_closure {F₁ F₂ : (Fin 4 → ℂ) → ℂ}
    (ha₁ : AnalyticOn ℂ F₁ cptTube) (ha₂ : AnalyticOn ℂ F₂ cptTube)
    (hc₁ : ContinuousOn F₁ (closure cptTube)) (hc₂ : ContinuousOn F₂ (closure cptTube))
    (hb : ∀ x : MinkowskiSpace, F₁ (realPoint x) = F₂ (realPoint x)) :
    EqOn F₁ F₂ (closure cptTube) := by
  refine eqOn_closure_of_real_unbounded ha₁ ha₂ ?_ ?_ hb
  · exact hc₁
  · exact hc₂

/-- The zero function with its value at the real origin changed to `1`; the same definition as
in `MutantOnePointDefect.lean`. -/
noncomputable def bumped : (Fin 4 → ℂ) → ℂ :=
  letI := Classical.decEq (Fin 4 → ℂ)
  Function.update (fun _ => (0 : ℂ)) (realPoint 0) 1

/-- **The goals left open by `MutantOnePointDefect.lean` are false.** `bumped` takes the value
`1` at the real origin, is not continuous on the closed tube, and is not `0` there. -/
theorem mutant_one_point_goals_false :
    bumped (realPoint 0) = 1 ∧ ¬ ContinuousOn bumped (closure cptTube) ∧
      ¬ EqOn (fun _ : Fin 4 → ℂ => (0 : ℂ)) bumped (closure cptTube) := by
  let _ : DecidableEq (Fin 4 → ℂ) := Classical.decEq _
  have h1 : bumped (realPoint 0) = 1 := by
    simp only [bumped, Function.update_self]
  have hoff : ∀ x : MinkowskiSpace, x ≠ 0 →
      (fun _ : Fin 4 → ℂ => (0 : ℂ)) (realPoint x) = bumped (realPoint x) := fun x hx => by
    simp only [bumped]
    exact (Function.update_of_ne (fun he => hx (funext fun i =>
      Complex.ofReal_injective (congrFun he i))) (1 : ℂ) (fun _ : Fin 4 → ℂ => (0 : ℂ))).symm
  refine ⟨h1, fun hc => ?_, fun he => ?_⟩
  · have h := eq_at_real_of_eq_off_point continuousOn_const hc 0 hoff
    rw [h1] at h
    exact zero_ne_one h
  · have h := he (realPoint_mem_closure 0)
    rw [h1] at h
    exact zero_ne_one h

assert_pure_kernel twin_uniqueness_with_closure
assert_pure_kernel bumped
assert_pure_kernel mutant_one_point_goals_false

#print axioms twin_uniqueness_with_closure
#print axioms mutant_one_point_goals_false

end PhysProof.ForwardTubeTie
