/-
Copyright (c) 2026 PhysProof contributors. All rights reserved.
Released under Apache 2.0 license.
-/

import META.«os-reconstruction-axiom-free-field-2026-11-15».OSAxiomFreeFieldWitness

/-!
# Mutant control (EXPECTED TO FAIL): the free field of mass parameter `Δ/(4π)`

The proof of `os_reconstruction_property_of_freeField` with the mass parameter halved, from
`Δ/(2π)` to `Δ/(4π)`. That field's gap set is `(0, Δ/2]`, so the gap step must fail: the residual
goal `Δ ≤ 2π · (Δ/(4π))` is false for `Δ > 0`. `light_free_field_misses_gap` in the main file
proves the negation.
-/

set_option autoImplicit false

namespace PhysProof.OSAxiomFreeFieldWitness.MutantLightMass

open PhysProof PhysProof.OSAxiomFreeFieldWitness WightmanTie

theorem mutant_light_mass {FI : Type} [Fintype FI] [DecidableEq FI] [Nonempty FI]
    (os : OSTheory) (Δ : ℝ) (hΔ : 0 < Δ) (hos : os.hasMassGap Δ) :
    OSReconstructionWithMassGapProperty FI os Δ hΔ hos := by
  have hm : 0 < Δ / (4 * Real.pi) := by positivity
  refine ⟨ScalarFockSpace (Δ / (4 * Real.pi)) hm, inferInstance, inferInstance, inferInstance,
    replicate (freeWightman (Δ / (4 * Real.pi)) hm) FI,
    replicate_isNontrivial _ FI (freeWightman_isNontrivial _ hm), ?_, twoPointTie_zero os _⟩
  apply replicate_hasMassGap
  rw [freeWightman_hasMassGap_iff]
  refine ⟨hΔ, le_of_eq ?_⟩
  field_simp

end PhysProof.OSAxiomFreeFieldWitness.MutantLightMass
