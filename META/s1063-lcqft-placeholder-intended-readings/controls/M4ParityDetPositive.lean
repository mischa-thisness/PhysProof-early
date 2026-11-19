import «META».«s1063-lcqft-placeholder-intended-readings».LCQFTPlaceholderReadings

/-!
MUTANT M4 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

Claim that the parity matrix has positive determinant, i.e. that parity satisfies the
determinant reading at its own representation. Its determinant is `-1`
(`parityMatrix_det`), so the goal reduces to `0 < -1`. The main file proves the negation
(`parity_not_detSign`).
-/

open PhysProof.S1063LCQFTReadings

example : 0 < parityMatrix.det := by
  rw [parityMatrix_det]
  norm_num
