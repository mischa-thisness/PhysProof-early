/-
  Fixture: unused-hypothesis fraud.

  detect-unused-hypothesis.py flags theorems whose declared explicit
  binders are never referenced in the proof body. These are theorems
  that pretend to depend on more than they actually do.
-/

namespace HonestyFraudCorpus.UnusedHypothesis

opaque P : ℕ → Prop
opaque Q : ℕ → Prop

/-- Two unused explicit binders. The proof never uses `hP` or `hQ`. -/
theorem fraud_unused_binders -- CORPUS-unused_hypothesis
    (n : ℕ) (hP : P n) (hQ : Q n) : n + 0 = n := by
  exact Nat.add_zero n

/-- One used (`n`) and one unused (`m`) binder. The detector flags
    cosmetic binders even when other binders are honest. -/
theorem fraud_one_unused -- CORPUS-unused_hypothesis
    (n m : ℕ) : n + 0 = n := by
  exact Nat.add_zero n

/-- Negative control: every binder used. -/
theorem clean_all_used -- CORPUS-CLEAN
    (n : ℕ) (hP : P n) : P n := hP

/-- Negative control: trivial-prefix proof — detector exempts these
    because `rfl`/`decide`/`norm_num` typically have no room for hyps. -/
theorem clean_trivial_proof -- CORPUS-CLEAN
    (a b : ℕ) : 1 + 1 = 2 := by decide

end HonestyFraudCorpus.UnusedHypothesis
