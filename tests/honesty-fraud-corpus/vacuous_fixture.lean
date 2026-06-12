/-
  Fixture: vacuous-statement fraud.

  detect-vacuous.py flags declarations whose conclusion is literally
  `True`, an existential with True body, etc.
-/

namespace HonestyFraudCorpus.Vacuous

/-- Vacuous: conclusion is literally True. -/
theorem fraud_conclusion_true -- CORPUS-vacuous_conclusion_true
    (_n : ℕ) : True := trivial

/-- Vacuous: existential with True body. -/
theorem fraud_exists_true -- CORPUS-vacuous_exists_true
    : ∃ x : ℕ, True := ⟨0, trivial⟩

/-- Vacuous: unique existential with True body — the highest-severity
    pattern. The "spectral measure exists uniquely" pretense is the
    canonical example the detector was built for. -/
theorem fraud_exists_unique_true -- CORPUS-vacuous_exists_unique_true
    : ∃! x : ℕ, True := ⟨0, ⟨trivial, fun _ _ => rfl⟩⟩

/-- Vacuous: structure field typed as True. The whole structure is
    a placeholder. -/
structure FraudStructure where
  size : ℕ
  vacuous_field : True := trivial -- CORPUS-vacuous_field_true

/-- Vacuous AND hidden behind `private` — the s647 regression class.
    The old detector regex skipped every `private theorem`. -/
private theorem fraud_private_conclusion_true -- CORPUS-vacuous_conclusion_true
    (_n : ℕ) : True := trivial

/-- Vacuous with a same-line attribute — the old regex could not see past
    a leading `@[…]` block. -/
@[simp] theorem fraud_attr_exists_true -- CORPUS-vacuous_exists_true
    : ∃ x : ℕ, True := ⟨0, trivial⟩

/-- Negative control: real existential with content. -/
theorem clean_real_exists -- CORPUS-CLEAN
    : ∃ x : ℕ, x > 0 := ⟨1, Nat.one_pos⟩

/-- Negative control: real conclusion (not True). -/
theorem clean_real_conclusion -- CORPUS-CLEAN
    (n : ℕ) : n + 0 = n := by rfl

end HonestyFraudCorpus.Vacuous
