import PhysProof.Targets.SpectralGapUndecidability

/-!
MUTANT M3 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

The row-major decoding of the interaction data is load-bearing, not assumed. Move the
first 1 from index 10 to index 9. In-tree `interaction` decodes index `4 i + j`, so index 9
is entry `(2, 1)`, an off-diagonal entry. The claimed formula "diagonal, 1 exactly at
`(2,2)` and `(3,3)`" is then false at `(2, 1)` and `(2, 2)`, and the same per-entry script
as `penaltyDesc_interaction` must fail. The twin `M3DataLayoutTwin.lean` keeps index 10 and
passes.
-/

open PhysProof

def mutantDesc : LatticeHamiltonianDesc where
  localDim := 2
  localDim_ge := le_refl 2
  interactionData := [(0, 0), (0, 0), (0, 0), (0, 0),
    (0, 0), (0, 0), (0, 0), (0, 0),
    (0, 0), (1, 0), (0, 0), (0, 0),
    (0, 0), (0, 0), (0, 0), (1, 0)]
  interactionData_length := by decide

example (i j : Fin (2 * 2)) :
    mutantDesc.interaction i j = if i = j ∧ 2 ≤ i.val then 1 else 0 := by
  fin_cases i <;> fin_cases j <;>
    simp [LatticeHamiltonianDesc.interaction, mutantDesc] <;> apply Complex.ext <;> simp
