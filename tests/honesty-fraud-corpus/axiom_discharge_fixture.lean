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

/-- An iff-valued axiom, to be illicitly discharged via a projection. -/
axiom fraud_iff_axiom : SomeProp ↔ SpecialProp 0

/-- Axiom-discharged via term-mode PROJECTION `.mp` (audit 2026-06-16 #11):
    the projection adds no content, the axiom is the proof. -/
theorem fraud_axiom_projection -- CORPUS-axiom_discharge
    (h : SomeProp) : SpecialProp 0 :=
  fraud_iff_axiom.mp h

/-- Axiom-discharged via ETA-wrapper `fun … => AXIOM …` (audit 2026-06-16 #11):
    the lambda adds no content. -/
theorem fraud_axiom_eta -- CORPUS-axiom_discharge
    : ∀ n, SpecialProp n :=
  fun n => fraud_special_axiom n

/-- Negative control: actual proof using `decide`/`rfl`. -/
theorem clean_decide -- CORPUS-CLEAN
    : 1 + 1 = 2 := by decide

/-- Negative control: proof uses a Mathlib lemma, not a project axiom. -/
theorem clean_mathlib_lemma -- CORPUS-CLEAN
    (n : ℕ) : n + 0 = n :=
  Nat.add_zero n

/-- Negative control: projection of a HYPOTHESIS (not an axiom) — must not flag.
    Guards the #11 projection detector against false positives. -/
theorem clean_hyp_projection -- CORPUS-CLEAN
    (h : SomeProp ↔ SpecialProp 0) (hs : SomeProp) : SpecialProp 0 :=
  h.mp hs

/-- Negative control: eta-wrapper of a non-axiom — must not flag. -/
theorem clean_eta_lemma -- CORPUS-CLEAN
    (n : ℕ) : n + 0 = n :=
  fun _ => Nat.add_zero n

end HonestyFraudCorpus.AxiomDischarge
