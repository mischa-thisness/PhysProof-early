import META.«s1062-wick-two-point-intended-reading».WickTwoPointIntendedReading

/-! Mutant M1 (must FAIL). The positivity theorem with its inequality flipped: for `v ≠ 0` and
`τ ≥ 0`, `Re ⟨v, e^{-τH} v⟩ < 0`. Same script as the twin `M1FlipPositivityTwin.lean`; the only
change is `0 < x` → `x < 0`. Expected failure: `linarith` cannot close a goal the proved
positivity contradicts. Scope: a sign sanity check on an already-proved lemma, not a test of a
theorem's content. The flipped claim is refuted in the kernel, not only by this tactic failure:
`flipped_positivity_false` (main file) refutes it at the free field's vacuum. -/

open PhysProof PhysProof.S1062WickReading

example {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (E : BorelPVM H) {v : H} (hv : v ≠ 0) {τ : ℝ} (hτ : 0 ≤ τ) :
    (BorelPVM.spectralLaplaceB E v τ).re < 0 := by
  have h := re_spectralLaplaceB_pos E hv hτ
  linarith
