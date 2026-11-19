import Mathlib.Analysis.SpecialFunctions.Log.Basic
set_option autoImplicit false

/-!
# s920 wall re-verify, probe 4: the "renormalise by the gap itself" trap

If the coupling-vs-spacing map β is DEFINED by the renormalisation condition
"lattice gap at β(a) equals M·a" (i.e. by the very quantity the theorem is about),
the honest shape holds for every positive M by construction. A restatement must
fix β(a) by an INDEPENDENT prescription (perturbative asymptotic scaling, or a
different observable such as the string tension).
-/

namespace S920LGSCL4

def HonestShape (m β : ℝ → ℝ) (a₀ : ℝ) : Prop :=
  ∃ c : ℝ, 0 < c ∧ ∀ a : ℝ, 0 < a → a < a₀ → c ≤ m (β a) / a

theorem gap_renormalised_trap (m β : ℝ → ℝ) (M a₀ : ℝ) (hM : 0 < M)
    (hren : ∀ a : ℝ, 0 < a → m (β a) = M * a) : HonestShape m β a₀ := by
  refine ⟨M, hM, fun a ha _ => ?_⟩
  rw [hren a ha, mul_div_assoc, div_self ha.ne', mul_one]

/-- non-vacuity: such a (m, β) pair exists (m = id, β a = M·a). -/
example : ∃ m β : ℝ → ℝ, ∀ a : ℝ, 0 < a → m (β a) = 2 * a :=
  ⟨id, fun a => 2 * a, fun _ _ => rfl⟩

end S920LGSCL4

#print axioms S920LGSCL4.gap_renormalised_trap
