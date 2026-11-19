import «META».«s1062-cpw-gap-nonconstant».CPWGapNonconstant

/-!
MUTANT M1 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

Flip the verdict on the zero interaction: claim `(zeroDesc 2 _).hasSpectralGap` with
`Δ = 1`, `L₀ = 1`, the witnesses that prove the penalty model gapped. After rewriting with
the proved `zeroDesc_finiteVolumeGap` (gap = 0 at every `L`), the remaining goal is
`0 ≥ 1`. That is false, so `norm_num` must fail. The twin `M1ZeroClaimedGappedTwin.lean`
runs the same script on the true bound `gap ≥ -1` and passes, so the failure comes from the
false claim, not from the tactic. The main file proves the negation
(`zeroDesc_not_hasSpectralGap`).
-/

open PhysProof.S1062CPWGap

example : (zeroDesc 2 le_rfl).hasSpectralGap :=
  ⟨1, one_pos, 1, fun L _ => by rw [zeroDesc_finiteVolumeGap]; norm_num⟩
