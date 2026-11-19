import «META».«s1062-transfer-sqrt-reverify».TransferSqrtWitness

set_option autoImplicit false

/-!
Control M2, mutant (must FAIL). The same route as `M2SwapRouteTwin.lean`, applied to the
transposition `swap01` of `0` and `1` on `ℂ`. Its homogeneity obligation is false
(`swap01_not_homogeneous`, kernel-checked in `TransferSqrtWitness.lean`), and so is the
claimed conclusion (`swap01_no_sqrt`), so no proof of this example exists.
-/

open PhysProof.S1062TransferSqrt

example : ∃ g : ℂ → ℂ, ∀ v, swap01 v = g (g v) :=
  homogeneous_has_sqrt (fun c v => by simp only [smul_eq_mul]; ring)
