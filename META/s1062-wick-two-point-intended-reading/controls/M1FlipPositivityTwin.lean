import META.«s1062-wick-two-point-intended-reading».WickTwoPointIntendedReading

/-! Twin of mutant M1 (must PASS): identical script, unflipped inequality. -/

open PhysProof PhysProof.S1062WickReading

example {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (E : BorelPVM H) {v : H} (hv : v ≠ 0) {τ : ℝ} (hτ : 0 ≤ τ) :
    0 < (BorelPVM.spectralLaplaceB E v τ).re := by
  have h := re_spectralLaplaceB_pos E hv hτ
  linarith
