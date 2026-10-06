import PhysProof.Foundations.InformationThermodynamics.MargolusLevitin

set_option autoImplicit false

/-! s919 margolus-levitin repair, evidence (AFTER): compiled against the overlay holding the
patched `Axioms/MathLibDebt` and `Foundations/InformationThermodynamics/MargolusLevitin` oleans.
Same `OE` / `MLFor` / `TrueML` as `PreRepairModels.lean`. After the repair, every reading of the
opaque predicate whose pairs obey the true Margolus-Levitin floor `h / 4` is a model of the
axiom, and some joint model accepts the saturating 1 J two-level gate. -/

namespace S919MLPost
open PhysProof.Axioms PhysProof.InformationThermodynamics

structure OE (P : ℝ → ℝ → Prop) where
  E : ℝ
  τ : ℝ
  E_pos : 0 < E
  τ_pos : 0 < τ
  arises : P E τ

def MLFor (P : ℝ → ℝ → Prop) : Prop := ∀ e : OE P, e.E * e.τ ≥ piHbarHalfJouleSeconds

noncomputable def hQuarter : ℝ := (662607015 / 100000000) * (10 : ℝ) ^ (-34 : ℤ) / 4

def TrueML (P : ℝ → ℝ → Prop) : Prop := ∀ E τ, P E τ → hQuarter ≤ E * τ

/-- AFTER: true Margolus-Levitin (exact floor) implies the axiom under every reading. -/
theorem true_ml_gives_axiom : ∀ P, TrueML P → MLFor P := by
  intro P hP e
  have h1 := hP e.E e.τ e.arises
  have h2 := piHbarHalfJouleSeconds_le_planck_div_four
  unfold hQuarter at h1
  exact le_trans h2 h1

/-- AFTER: a joint model accepts the saturating 1 J gate (`⟨E⟩ = 1 J`, `τ = h / 4` s). -/
theorem saturating_gate_in_a_joint_model :
    ∃ P : ℝ → ℝ → Prop, MLFor P ∧ P 1 hQuarter :=
  ⟨fun E τ => hQuarter ≤ E * τ, true_ml_gives_axiom _ (fun _ _ h => h), by simp⟩

end S919MLPost

#print axioms S919MLPost.true_ml_gives_axiom
#print axioms S919MLPost.saturating_gate_in_a_joint_model
