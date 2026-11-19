import «META».«s1062-os-hamiltonian-rq6-controls».OSHilbertSpaceControls

set_option autoImplicit false

/-!
TWIN of M1 -- EXPECTED TO PASS (positive control). The same route and tactics at `τ = 2`, where
the landing point `(-1, 0, 0, 0)` has non-positive time. Shows that M1 fails on the time value,
not on the tactic.
-/

open PhysProof PhysProof.ReflPos PhysProof.S1062RQ6

example : Descends pointReflectionPositive (timeTranslateOnPositiveTime 2 (by norm_num)) := by
  rw [descends_iff]
  simp only [point_null_iff, timeTranslate_apply_unitTimePoint]
  intro f _
  by_contra hne
  have hg : ReflPos.supportedInPositiveTime (f : E4 → ℝ) := f.prop
  exact timePoint_not_mem (by norm_num) (hg _ hne)
