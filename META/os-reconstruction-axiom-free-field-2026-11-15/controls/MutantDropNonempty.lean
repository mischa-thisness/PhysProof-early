/-
Copyright (c) 2026 PhysProof contributors. All rights reserved.
Released under Apache 2.0 license.
-/

import META.«os-reconstruction-axiom-free-field-2026-11-15».OSAxiomFreeFieldWitness

/-!
# Mutant control (EXPECTED TO FAIL): drop `[Nonempty FI]`

The proof of `os_reconstruction_property_of_freeField`, verbatim, with the instance binder
`[Nonempty FI]` removed. `OSReconstructionWithMassGapProperty` itself demands that instance, so the
conclusion is written unfolded. Elaboration must fail at `replicate_isNontrivial` (no
`Nonempty FI` instance). `nonempty_needed` in the main file shows that no other proof can
succeed either: the unfolded statement is false at `FI = Empty`.
-/

set_option autoImplicit false

namespace PhysProof.OSAxiomFreeFieldWitness.MutantDropNonempty

open PhysProof PhysProof.OSAxiomFreeFieldWitness WightmanTie

theorem mutant_drop_nonempty {FI : Type} [Fintype FI] [DecidableEq FI]
    (os : OSTheory) (Δ : ℝ) (hΔ : 0 < Δ) (_hos : os.hasMassGap Δ) :
    ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H) (_ : CompleteSpace H)
      (qft : WightmanTheory FI H),
      qft.isNontrivial ∧ qft.hasMassGap Δ ∧ OSReconstructionTwoPointTie os qft := by
  have hm : 0 < Δ / (2 * Real.pi) := by positivity
  exact ⟨ScalarFockSpace (Δ / (2 * Real.pi)) hm, inferInstance, inferInstance, inferInstance,
    replicate (freeWightman (Δ / (2 * Real.pi)) hm) FI,
    replicate_isNontrivial _ FI (freeWightman_isNontrivial _ hm),
    replicate_hasMassGap _ FI (freeWightman_hasMassGap_div hΔ hm),
    twoPointTie_zero os _⟩

end PhysProof.OSAxiomFreeFieldWitness.MutantDropNonempty
