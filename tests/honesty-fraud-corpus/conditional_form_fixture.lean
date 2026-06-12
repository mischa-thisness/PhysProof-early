/-
  Fixture: conditional-form fraud.

  detect-conditional-form.py PRIMARY signal: anonymous-constructor proof
  whose elements are predominantly hypothesis parameter names.

  The tag `-- CORPUS-conditional_form` on the theorem line tells
  test-honesty-detectors.py to expect this declaration in the report.
-/

namespace HonestyFraudCorpus.ConditionalForm

-- A made-up QFT type stub so the fixture parses standalone-ish.
-- The detectors don't run Lean, so the body need not actually compile.
opaque WightmanTheory : Type
opaque hasMassGap : WightmanTheory → ℝ → Prop

/-- Conditional-form: takes the conclusion as a hypothesis and repackages
    it as an existential. The proof body `⟨qft, hgap⟩` is the textbook
    fraud pattern. -/
theorem fraud_qft_existence -- CORPUS-conditional_form
    (qft : WightmanTheory) (Δ : ℝ) (hgap : hasMassGap qft Δ) :
    ∃ q : WightmanTheory, ∃ d : ℝ, hasMassGap q d :=
  ⟨qft, Δ, hgap⟩

/-- Conditional-form via tuple-of-hypotheses (4-element tuple, all hyps). -/
theorem fraud_four_tuple_existence -- CORPUS-conditional_form
    (a : WightmanTheory) (b : ℝ) (h1 : hasMassGap a b) (h2 : hasMassGap a b) :
    ∃ x : WightmanTheory, ∃ y : ℝ, hasMassGap x y ∧ hasMassGap x y :=
  ⟨a, b, h1, h2⟩

/-- Conditional-form hidden behind `private` — the s647 regression class.
    The old detector regex skipped every `private theorem`. -/
private theorem fraud_private_conditional -- CORPUS-conditional_form
    (qft : WightmanTheory) (Δ : ℝ) (hgap : hasMassGap qft Δ) :
    ∃ q : WightmanTheory, ∃ d : ℝ, hasMassGap q d :=
  ⟨qft, Δ, hgap⟩

/-- Conditional-form declared as `lemma` — the old detector regex only
    matched `theorem`, so every lemma was invisible. -/
lemma fraud_lemma_conditional -- CORPUS-conditional_form
    (a : WightmanTheory) (b : ℝ) (h1 : hasMassGap a b) :
    ∃ x : WightmanTheory, ∃ y : ℝ, hasMassGap x y :=
  ⟨a, b, h1⟩

/-- Negative control: real proof, anonymous constructor uses a NEW value
    not present in the hypotheses (`Real.pi`). Detector must NOT flag. -/
theorem clean_constant_witness -- CORPUS-CLEAN
    (_unused : WightmanTheory) : ∃ r : ℝ, r > 0 :=
  ⟨1, by norm_num⟩

/-- Negative control: tactic proof using lemma application, no hypothesis
    repackaging. -/
theorem clean_tactic_proof -- CORPUS-CLEAN
    (n : ℕ) : n + 0 = n := by
  exact Nat.add_zero n

end HonestyFraudCorpus.ConditionalForm
