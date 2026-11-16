/-
Copyright (c) 2026 PhysProof contributors. All rights reserved.
Released under Apache 2.0 license.
-/

import META.«os-reconstruction-axiom-free-field-2026-11-15».OSAxiomFreeFieldWitness

/-!
# Mutant control (EXPECTED TO FAIL): the free field of mass parameter `Δ/(4π)`

One gap-step script, `gap_step`, proves the gap conjunct as an INEQUALITY. It rewrites
`Δ ≤ 2π · (Δ / D)` to `Δ · D ≤ 2π · Δ` and closes that with `nlinarith`, so it handles every mass
parameter whose gap set `(0, 2πm]` contains `Δ`, not only the equality case. Three theorems run
the same script on the main theorem's statement and differ only in the mass parameter:

* `twin_heavy_mass`: mass parameter `Δ/π`, gap set `(0, 2Δ]`. The inequality is strict. Must pass.
* `twin_exact_mass`: mass parameter `Δ/(2π)`, gap set `(0, Δ]`. This is the main file's witness.
  Must pass.
* `mutant_light_mass`: mass parameter `Δ/(4π)`, gap set `(0, Δ/2]`. Must FAIL at `nlinarith`,
  because the residual `Δ · (4π) ≤ 2π · Δ` is false for `Δ > 0`.

The heavy twin passing rules out the reading "the script only handles equality". The failure is
then due to the false gap. The kernel-checked negation is `light_free_field_misses_gap` in the
main file.

Expected log: exactly one error, at `mutant_light_mass`. The `#print axioms` lines show both twins
pure kernel and the mutant carrying `sorryAx` (Lean's error recovery).
-/

set_option autoImplicit false

namespace PhysProof.OSAxiomFreeFieldWitness.MutantLightMass

open PhysProof PhysProof.OSAxiomFreeFieldWitness WightmanTie

/-- The gap step for copies of `freeWightman D`, proved as an inequality (`Δ ≤ 2πD`), never by
`le_of_eq`. -/
macro "gap_step" : tactic => `(tactic| (
    apply replicate_hasMassGap
    rw [freeWightman_hasMassGap_iff]
    refine ⟨by assumption, ?_⟩
    rw [mul_div_assoc', le_div_iff₀ (by positivity)]
    nlinarith [Real.pi_pos]))

/-- Positive twin: mass parameter `Δ/π`, gap set `(0, 2Δ]`, strict inequality. -/
theorem twin_heavy_mass {FI : Type} [Fintype FI] [DecidableEq FI] [Nonempty FI]
    (os : OSTheory) (Δ : ℝ) (hΔ : 0 < Δ) (hos : os.hasMassGap Δ) :
    OSReconstructionWithMassGapProperty FI os Δ hΔ hos := by
  have hm : 0 < Δ / Real.pi := by positivity
  refine ⟨ScalarFockSpace (Δ / Real.pi) hm, inferInstance, inferInstance, inferInstance,
    replicate (freeWightman (Δ / Real.pi) hm) FI,
    replicate_isNontrivial _ FI (freeWightman_isNontrivial _ hm), ?_, twoPointTie_zero os _⟩
  gap_step

/-- Positive twin: mass parameter `Δ/(2π)`, gap set `(0, Δ]` (the main file's witness). -/
theorem twin_exact_mass {FI : Type} [Fintype FI] [DecidableEq FI] [Nonempty FI]
    (os : OSTheory) (Δ : ℝ) (hΔ : 0 < Δ) (hos : os.hasMassGap Δ) :
    OSReconstructionWithMassGapProperty FI os Δ hΔ hos := by
  have hm : 0 < Δ / (2 * Real.pi) := by positivity
  refine ⟨ScalarFockSpace (Δ / (2 * Real.pi)) hm, inferInstance, inferInstance, inferInstance,
    replicate (freeWightman (Δ / (2 * Real.pi)) hm) FI,
    replicate_isNontrivial _ FI (freeWightman_isNontrivial _ hm), ?_, twoPointTie_zero os _⟩
  gap_step

/-- MUTANT (must fail): mass parameter `Δ/(4π)`, gap set `(0, Δ/2]`. -/
theorem mutant_light_mass {FI : Type} [Fintype FI] [DecidableEq FI] [Nonempty FI]
    (os : OSTheory) (Δ : ℝ) (hΔ : 0 < Δ) (hos : os.hasMassGap Δ) :
    OSReconstructionWithMassGapProperty FI os Δ hΔ hos := by
  have hm : 0 < Δ / (4 * Real.pi) := by positivity
  refine ⟨ScalarFockSpace (Δ / (4 * Real.pi)) hm, inferInstance, inferInstance, inferInstance,
    replicate (freeWightman (Δ / (4 * Real.pi)) hm) FI,
    replicate_isNontrivial _ FI (freeWightman_isNontrivial _ hm), ?_, twoPointTie_zero os _⟩
  gap_step

end PhysProof.OSAxiomFreeFieldWitness.MutantLightMass

#print axioms PhysProof.OSAxiomFreeFieldWitness.MutantLightMass.twin_heavy_mass
#print axioms PhysProof.OSAxiomFreeFieldWitness.MutantLightMass.twin_exact_mass
#print axioms PhysProof.OSAxiomFreeFieldWitness.MutantLightMass.mutant_light_mass
