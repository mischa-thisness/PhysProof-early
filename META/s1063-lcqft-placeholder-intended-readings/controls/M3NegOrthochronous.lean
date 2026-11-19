import «META».«s1063-lcqft-placeholder-intended-readings».LCQFTPlaceholderReadings

/-!
MUTANT M3 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

Run the route that proves `parity_timeOrientation` (Lorentz map + orthochronous, via the
in-tree `IsLorentzMap.isCausalSymmetry`) on `x ↦ -x`. `x ↦ -x` IS a Lorentz map
(`isLorentzMap_neg`), so the only failing step is orthochronicity: `0 ≤ -u 0` does not
follow from `0 ≤ u 0`. The main file proves the negation (`neg_not_timeOrientation`).
-/

open PhysProof PhysProof.S1063LCQFTReadings

example : TimeOrientationReading (fun x => -x) :=
  (IsLorentzMap.isCausalSymmetry isLorentzMap_neg
    (by intro u hu; simp only [Pi.neg_apply]; linarith [hu.1]) isLorentzMap_neg
    (by intro u hu; simp only [Pi.neg_apply]; linarith [hu.1])
    (fun x => neg_neg x) (fun x => neg_neg x)).map_precedes
