import PhysProof.Targets.SpectralGapUndecidability

/-!
TWIN of M3 -- EXPECTED TO PASS (positive control). The data of `penaltyDesc` (1s at indices
10 and 15), with the same per-entry script as `penaltyDesc_interaction`.
-/

open PhysProof

def twinDesc : LatticeHamiltonianDesc where
  localDim := 2
  localDim_ge := le_refl 2
  interactionData := [(0, 0), (0, 0), (0, 0), (0, 0),
    (0, 0), (0, 0), (0, 0), (0, 0),
    (0, 0), (0, 0), (1, 0), (0, 0),
    (0, 0), (0, 0), (0, 0), (1, 0)]
  interactionData_length := by decide

example (i j : Fin (2 * 2)) :
    twinDesc.interaction i j = if i = j ∧ 2 ≤ i.val then 1 else 0 := by
  fin_cases i <;> fin_cases j <;>
    simp [LatticeHamiltonianDesc.interaction, twinDesc] <;> apply Complex.ext <;> simp
