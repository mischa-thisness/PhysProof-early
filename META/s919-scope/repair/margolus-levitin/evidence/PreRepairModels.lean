import PhysProof.Axioms.MathLibDebt

set_option autoImplicit false

/-! s919 margolus-levitin repair, evidence (BEFORE): compiled against the built HEAD oleans.
`MLFor P` is the ML axiom's statement under reading `P` of the opaque predicate (the scout's
`S919ML.OE` / `MLFor`, META/s919-scope/axiom-sweep/analysis-debt/MargolusLevitinModels.lean).
`TrueML P` says every pair `P` accepts obeys the true Margolus-Levitin floor `h / 4`.
Before the repair, the true floor does NOT imply the axiom under any reading that accepts a
saturating pair: the intended reading is not a model. -/

namespace S919MLPre
open PhysProof.Axioms

structure OE (P : ℝ → ℝ → Prop) where
  E : ℝ
  τ : ℝ
  E_pos : 0 < E
  τ_pos : 0 < τ
  arises : P E τ

def MLFor (P : ℝ → ℝ → Prop) : Prop := ∀ e : OE P, e.E * e.τ ≥ piHbarHalfJouleSeconds

noncomputable def hQuarter : ℝ := (662607015 / 100000000) * (10 : ℝ) ^ (-34 : ℤ) / 4

def TrueML (P : ℝ → ℝ → Prop) : Prop := ∀ E τ, P E τ → hQuarter ≤ E * τ

/-- BEFORE: the exact-floor reading obeys true ML yet is not a model of the axiom. -/
theorem true_ml_does_not_give_axiom : ¬ ∀ P, TrueML P → MLFor P := by
  intro h
  have hpos : (0 : ℝ) < hQuarter := by unfold hQuarter; positivity
  have h1 := h (fun E τ => hQuarter ≤ E * τ) (fun _ _ hP => hP)
    ⟨1, hQuarter, one_pos, hpos, by simp⟩
  simp only [one_mul] at h1
  unfold hQuarter piHbarHalfJouleSeconds at h1
  norm_num at h1

end S919MLPre

#print axioms S919MLPre.true_ml_does_not_give_axiom
