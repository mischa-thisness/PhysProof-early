import META.«s1063-rq5-unbounded-witness-uniqueness».ForwardTubeEdgeUniqueness

/-!
# Must-fail control: uniqueness without continuity on the closure

**This file must fail to elaborate (exit 1).** It states the uniqueness theorem
`eqOn_closure_of_real_unbounded` with its two closure clauses `ContinuousOn Fᵢ (closure cptTube)`
weakened to continuity on the open tube, and tries to prove it by the real theorem. Every other
hypothesis is passed through, so the only goals Lean reports as unsolved are the two dropped
clauses `ContinuousOn F₁ (closure cptTube)` and `ContinuousOn F₂ (closure cptTube)`.

The mutant is not merely unproved here: `unbounded_uniqueness_needs_closure_continuity` in
`ForwardTubeEdgeUniqueness.lean` proves it false (the constant `1` against the function that is
`1` on `ℝ⁴` and `0` on the tube). `controls/MutantTwins.lean` (must pass) runs the same proof
with the closure clauses restored.
-/

open Set

namespace PhysProof.ForwardTubeTie

open ForwardConeLaplace (realPoint)

/-- **Mutant (must fail).** Uniqueness with continuity asked only on the open tube. -/
theorem mutant_uniqueness_without_closure {F₁ F₂ : (Fin 4 → ℂ) → ℂ}
    (ha₁ : AnalyticOn ℂ F₁ cptTube) (ha₂ : AnalyticOn ℂ F₂ cptTube)
    (hc₁ : ContinuousOn F₁ cptTube) (hc₂ : ContinuousOn F₂ cptTube)
    (hb : ∀ x : MinkowskiSpace, F₁ (realPoint x) = F₂ (realPoint x)) :
    EqOn F₁ F₂ (closure cptTube) := by
  refine eqOn_closure_of_real_unbounded ha₁ ha₂ ?_ ?_ hb

end PhysProof.ForwardTubeTie
