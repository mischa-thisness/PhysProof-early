import DensityLeafPieces

namespace PhysProof
open PhysProof.DensityRoute

/-- The statement exactly as the leaf specifies it, ascribed against the compiled constant. -/
theorem statement_check (L : SchwartzSpace4 →L[ℝ] ℝ) (S : Set (EuclideanSpace ℝ (Fin 4))) {r : ℝ} (hr : 0 < r) (hlocal : ∀ y ∈ S, ∀ f : SchwartzSpace4, tsupport f ⊆ Metric.closedBall y r → L f = 0) (g : SchwartzSpace4) (hg : HasCompactSupport (g : EuclideanSpace ℝ (Fin 4) → ℝ)) (hS : tsupport g ⊆ S) : L g = 0 :=
  eq_zero_of_local L S hr hlocal g hg hS

#print SchwartzSpace4
#print axioms statement_check

/-- Non-vacuity control: `L` is evaluation at `p`, generally nonzero, and `S` is the set of points
further than `r` from `p`. The hypothesis `hlocal` then holds by support reasoning, and the leaf
yields the true conclusion that a test supported in `S` vanishes at `p`. -/
theorem control_delta (p : EuclideanSpace ℝ (Fin 4)) {r : ℝ} (hr : 0 < r)
    (g : SchwartzSpace4) (hg : HasCompactSupport (g : EuclideanSpace ℝ (Fin 4) → ℝ))
    (hS : tsupport g ⊆ {y | r < dist y p}) : g p = 0 := by
  let L : SchwartzSpace4 →L[ℝ] ℝ :=
    (BoundedContinuousFunction.evalCLM ℝ p).comp (SchwartzMap.toBoundedContinuousFunctionCLM ℝ _ ℝ)
  have hL : ∀ f : SchwartzSpace4, L f = f p := fun f => rfl
  rw [← hL]
  refine eq_zero_of_local L {y | r < dist y p} hr ?_ g hg hS
  intro y hy f hf
  rw [hL]
  by_contra hne
  have hmem : p ∈ Metric.closedBall y r := hf (subset_tsupport f hne)
  have h1 : dist p y ≤ r := hmem
  have h2 : r < dist y p := hy
  rw [dist_comm] at h1
  linarith

#print axioms control_delta

end PhysProof
