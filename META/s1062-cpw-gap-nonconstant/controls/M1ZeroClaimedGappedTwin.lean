import «META».«s1062-cpw-gap-nonconstant».CPWGapNonconstant

/-!
TWIN of M1 -- EXPECTED TO PASS (positive control). Same script and same `gap ≥ c` shape,
with the true bound `c = -1`. (With `c = 0`, `rw` closes `0 ≥ 0` by `le_refl` and `norm_num`
reports "no goals", so the twin uses a bound that leaves the same residual goal type.)
-/

open PhysProof.S1062CPWGap

example : ∀ L : ℕ, L ≥ 1 → (zeroDesc 2 le_rfl).finiteVolumeGap L ≥ -1 :=
  fun L _ => by rw [zeroDesc_finiteVolumeGap]; norm_num
