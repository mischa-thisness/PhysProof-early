/-
  Fixture: exfalso-from-false-hypothesis fraud.

  detect-exfalso-vacuous.py flags theorems whose first tactic inside
  a `by` block is `exfalso` or `absurd`. High severity additionally
  requires a self-indicting comment phrase nearby.
-/

namespace HonestyFraudCorpus.ExfalsoVacuous

opaque GapStructure : Type
opaque hasGap : GapStructure → Prop

/-- HIGH SEVERITY: exfalso fraud with self-indicting comment.
    The phrase "vacuously true" in the docstring lifts severity to high. -/
/-- Exfalso fraud — the hypothesis is vacuously true on the empty list,
    so we just `exfalso` our way to anything we like. -/
theorem fraud_exfalso_high -- CORPUS-exfalso_vacuous_high
    (h : 0 = 1) : GapStructure := by
  exfalso
  exact absurd h (by decide)

/-- LOW SEVERITY: exfalso start, no self-indicting prose.
    Detector flags this but at low severity. -/
theorem fraud_exfalso_low -- CORPUS-exfalso_vacuous_low
    (h : False) : GapStructure := by
  exfalso
  exact h

/-- LOW SEVERITY: `absurd` as the entry tactic. -/
theorem fraud_absurd_entry -- CORPUS-exfalso_vacuous_low
    (h : True) (h' : ¬ True) : GapStructure := by
  absurd h h'

/-- LOW SEVERITY: exfalso hidden behind `private` — the s647 regression
    class (the old detector regex skipped `private theorem`). -/
private theorem fraud_private_exfalso -- CORPUS-exfalso_vacuous_low
    (h : False) : GapStructure := by
  exfalso
  exact h

/-- Negative control: legitimate proof with no exfalso/absurd opening. -/
theorem clean_direct_proof -- CORPUS-CLEAN
    (n : ℕ) : n + 0 = n := by
  rw [Nat.add_zero]

/-- Negative control: trivial proof — no exfalso/absurd opening. -/
theorem clean_late_exfalso -- CORPUS-CLEAN
    (n : ℕ) : n = n := by
  rfl

end HonestyFraudCorpus.ExfalsoVacuous
