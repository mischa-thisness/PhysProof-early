import «META».«s1062-transfer-sqrt-reverify».TransferSqrtWitness

set_option autoImplicit false

/-!
Control M2, passing twin. `homogeneous_has_sqrt` applied to the ℂ-homogeneous map
`z ↦ 2 * z` on `ℂ`; the homogeneity obligation is discharged by `simp only [smul_eq_mul]; ring`.
The mutant `M2SwapRoute.lean` differs only in the map (`swap01` instead of `z ↦ 2 * z`).
-/

open PhysProof.S1062TransferSqrt

example : ∃ g : ℂ → ℂ, ∀ v, (fun z : ℂ => 2 * z) v = g (g v) :=
  homogeneous_has_sqrt (fun c v => by simp only [smul_eq_mul]; ring)
