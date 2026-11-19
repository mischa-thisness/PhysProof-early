import META.«s1063-rq5-unbounded-witness-uniqueness».ForwardTubeEdgeUniqueness

/-!
# Must-fail control: boundary values that differ at one point

**This file must fail to elaborate (exit 1).** The zero-field witness is the function `0`.
The mutant `bumped` changes its value at the single real point `0` to `1`; everywhere else,
the open tube included, it is still `0`. The mutant claims that `bumped` equals `0` on the
closed tube, and tries to prove it with `eqOn_closure_of_real_unbounded`.

Analyticity on the tube and the boundary agreement at every real point `x ≠ 0` are discharged
below. Lean is left with exactly two unsolved goals, and both are false:

* `ContinuousOn bumped (closure cptTube)`, refuted by `one_point_defect_control`;
* `(0 : ℂ) = 1`, the boundary equation at the changed point.

`one_point_defect_control` in `ForwardTubeEdgeUniqueness.lean` proves, for every continuous
`F`, that the one-point change is not continuous on the closed tube and is not equal to `F`
there. `controls/MutantTwins.lean` (must pass) proves the two goals left here false for this
`bumped`: `bumped (realPoint 0) = 1` and `¬ ContinuousOn bumped (closure cptTube)`.
-/

open Set

namespace PhysProof.ForwardTubeTie

open ForwardConeLaplace (realPoint)

/-- The zero function with its value at the real origin changed to `1` (classical decidable
equality, as in `one_point_defect_control`). The same definition is in `MutantTwins.lean`. -/
noncomputable def bumped : (Fin 4 → ℂ) → ℂ :=
  letI := Classical.decEq (Fin 4 → ℂ)
  Function.update (fun _ => (0 : ℂ)) (realPoint 0) 1

/-- **Mutant (must fail).** A one-point change of boundary data is invisible to uniqueness. -/
theorem mutant_one_point_defect : EqOn (fun _ : Fin 4 → ℂ => (0 : ℂ)) bumped (closure cptTube) := by
  let _ : DecidableEq (Fin 4 → ℂ) := Classical.decEq _
  have ha : AnalyticOn ℂ bumped cptTube := analyticOn_const.congr fun z hz => by
    have hne : z ≠ realPoint 0 := by
      rintro rfl
      exact realPoint_not_mem_cptTube 0 hz
    simp only [bumped]
    exact Function.update_of_ne hne (1 : ℂ) (fun _ : Fin 4 → ℂ => (0 : ℂ))
  have hoff : ∀ x : MinkowskiSpace, x ≠ 0 → (0 : ℂ) = bumped (realPoint x) := fun x hx => by
    simp only [bumped]
    exact (Function.update_of_ne (fun he => hx (funext fun i =>
      Complex.ofReal_injective (congrFun he i))) (1 : ℂ) (fun _ : Fin 4 → ℂ => (0 : ℂ))).symm
  -- Boundary agreement: true at every `x ≠ 0`; at `x = 0` the goal left is `0 = 1`.
  have hb : ∀ x : MinkowskiSpace, (0 : ℂ) = bumped (realPoint x) := by
    intro x
    by_cases hx : x = 0
    · subst hx
      simp only [bumped, Function.update_self]
    · exact hoff x hx
  -- The goal left here is `ContinuousOn bumped (closure cptTube)`.
  refine eqOn_closure_of_real_unbounded analyticOn_const ha continuousOn_const ?_ hb

end PhysProof.ForwardTubeTie
