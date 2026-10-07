import PhysProof.Physics.QFT.Axioms.Reconstruction
set_option autoImplicit false

/-!
# s920 SKEPTIC 2 — mutant control (MUST FAIL to compile, EXIT != 0)

Mutant of `OSTheory_schwinger_eq_zero` with the `0 < n` side condition dropped, at `n = 0`.
It is false (`S₀(1) = 1` by `schwinger_zero`), so the runner must report an error. This checks
that the probe runner's EXIT=0 on WallProbe/SingletonProbe is not an instrument artefact.
-/

open PhysProof

theorem mutant_S0_one_eq_zero (os : OSTheory) : os.schwingerFn 0 (fun _ => 1) = 0 := by
  first
  | simp
  | linarith [os.schwinger_zero]
  | exact (by rw [os.schwinger_zero] : os.schwingerFn 0 (fun _ => 1) = 0)

#print axioms mutant_S0_one_eq_zero
