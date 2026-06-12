/-
  Fixture: axiom-discharge fraud.

  detect-axiom-discharge.py flags theorems whose proof body's first token
  is the name of a project axiom — the proof IS the assumption.
-/

namespace HonestyFraudCorpus.AxiomDischarge

opaque SomeProp : Prop
opaque SpecialProp : ℕ → Prop

/-- The axiom that will be illicitly discharged. -/
axiom fraud_some_axiom : SomeProp

/-- An axiom taking arguments. -/
axiom fraud_special_axiom (n : ℕ) : SpecialProp n

/-- Axiom-discharged: term-mode, body is the axiom name verbatim. -/
theorem fraud_term_mode -- CORPUS-axiom_discharge
    : SomeProp :=
  fraud_some_axiom

/-- Axiom-discharged: term-mode with arguments. -/
theorem fraud_term_with_args -- CORPUS-axiom_discharge
    (n : ℕ) : SpecialProp n :=
  fraud_special_axiom n

/-- Axiom-discharged: tactic-mode `by exact`. -/
theorem fraud_tactic_exact -- CORPUS-axiom_discharge
    : SomeProp := by
  exact fraud_some_axiom

/-- Axiom-discharged: tactic-mode `by apply`. -/
theorem fraud_tactic_apply -- CORPUS-axiom_discharge
    (n : ℕ) : SpecialProp n := by
  apply fraud_special_axiom

/-- A private axiom — the census must see it (s647: 43 `private axiom`
    declarations were invisible to the `^axiom` regex). -/
private axiom fraud_private_axiom : SomeProp

/-- Axiom-discharged AND hidden behind `private` — the s647 regression
    class (SpectralTheorem.lean's private wrapper theorems). -/
private theorem fraud_private_discharge -- CORPUS-axiom_discharge
    : SomeProp :=
  fraud_private_axiom

/-- Negative control: actual proof using `decide`/`rfl`. -/
theorem clean_decide -- CORPUS-CLEAN
    : 1 + 1 = 2 := by decide

/-- Negative control: proof uses a Mathlib lemma, not a project axiom. -/
theorem clean_mathlib_lemma -- CORPUS-CLEAN
    (n : ℕ) : n + 0 = n :=
  Nat.add_zero n

end HonestyFraudCorpus.AxiomDischarge
