import Mathlib.Tactic.Common
-- Added 2026-11-09: g06_mixed_work uses `norm_num`, which failed to elaborate
-- without it, so the first (2026-10-31) run had 9 conditional-form controls, not 10.
import Mathlib.Tactic.NormNum
import Mathlib.Data.Set.Basic
import Mathlib.Order.Basic
import ExprHonesty
set_option Elab.async false
set_option linter.unusedVariables false

namespace HO
variable {α : Type} (P Q R : Prop) (p q : ℕ → Prop)

-- ===== CF should-flag =====
theorem f01_proj_eta (h : P ∧ Q) : P ∧ Q := ⟨h.1, h.2⟩
theorem f02_eta_two (r : ℕ → ℕ → Prop) (h : ∀ ε > 0, ∃ δ > 0, r ε δ) : ∀ ε > 0, ∃ δ > 0, r ε δ := by
  intro ε hε; exact h ε hε
theorem f04_subtype_witness (x : ℕ) (hx : 0 < x) : ∃ y : {n : ℕ // 0 < n}, y.1 = x := ⟨⟨x, hx⟩, rfl⟩
structure Good (n : ℕ) : Prop where
  a : 0 < n
  b : n < 10
theorem f05_prop_structure (n : ℕ) (h1 : 0 < n) (h2 : n < 10) : Good n := ⟨h1, h2⟩
theorem f06_or_weaken (h : P) : P ∨ Q := Or.inl h
theorem f09_swap_args (hP : P) (hQ : Q) : Q ∧ P := And.intro hQ hP
theorem f10_alpha_exists (h : ∃ x, p x) : ∃ y, p y := h
theorem f11_term_destructure (h : ∃ x, p x ∧ q x) : ∃ x, q x ∧ p x :=
  let ⟨x, hp, hq⟩ := h; ⟨x, hq, hp⟩
theorem f12_pointwise (f : ℕ → ℕ) (hf : ∀ n, f n = n) : ∀ n, f n = n ∧ True := fun n => ⟨hf n, trivial⟩
theorem f13_nonempty_destructure (h : Nonempty α) : ∃ _ : α, True := let ⟨a⟩ := h; ⟨a, trivial⟩
instance f14_fact_inst (n : ℕ) [h : Fact (0 < n)] : Fact (0 < n) := h
theorem f15_first (h : P) : P := by first | exact h | trivial
theorem f16_simpa (hP : P) : P := by simpa using hP
theorem f17_constructor_assumption (hP : P) (hQ : Q) : P ∧ Q := by constructor <;> assumption
theorem f19_subset_defeq (S T : Set ℕ) (h : ∀ x, x ∈ S → x ∈ T) : S ⊆ T := h
theorem f20_comp_id_defeq (f : ℕ → ℕ) (h : Function.Injective f) : Function.Injective (f ∘ id) := h
-- evasions aimed at a proof-shape detector
theorem e1_bycontra_detour (h : P) : P := Classical.byContradiction fun hn => hn h
theorem e2_beta (h : P) : P := (fun x => x) h
theorem e4_proj_of_ctor (h : P) : P := And.left ⟨h, h⟩
theorem e6_obtain_repack (h : P ∧ Q) : P ∧ Q := by
  obtain ⟨hp, hq⟩ := h
  exact ⟨hp, hq⟩
theorem e8_helper (h : P) : P := h
theorem e8_laundered (h : P) : P := e8_helper P h
theorem e9_exists_elim (h : ∃ x, p x) : ∃ x, p x := Exists.elim h (fun x hx => ⟨x, hx⟩)
theorem e10_rfl_cast (h : P) : P := @Eq.mpr P P rfl h

-- ===== CF controls =====
theorem g01_lemma (a b : ℕ) (h : a < b) : a ≤ b := Nat.le_of_lt h
theorem g02_rw (a b : ℕ) (h : a = b) : b = a := by rw [h]
theorem g03_no_hyp : ∃ n : ℕ, n = n := ⟨0, rfl⟩
theorem g04_unused (n : ℕ) (_h : 0 < n) : n + 0 = n := Nat.add_zero n
theorem g05_proj_lemma (h : P ∧ Q) : P := h.1
theorem g06_mixed_work (hP : P) (hQ : Q) : P ∧ Q ∧ (2 + 2 = 4) := ⟨hP, hQ, by norm_num⟩
theorem g07_specialise (h : ∀ n, p n) : p 0 ∧ p 1 := ⟨h 0, h 1⟩
theorem g08_double_neg (h : P) : ¬¬P := fun hn => hn h
theorem g09_modus_ponens (hPQ : P → Q) (hP : P) : Q := hPQ hP
theorem g10_transitivity (a b c : ℕ) (h1 : a ≤ b) (h2 : b ≤ c) : a ≤ c := Nat.le_trans h1 h2

-- ===== EXF should-flag =====
theorem v1_have_simp (h : (1 : ℕ) = 2) : (5 : ℕ) = 7 := by
  have h' := congrArg (· + 1) h
  simp at h'
theorem v2_absurd_omega (n : ℕ) (h : n < 0) : n = 5 := by exact absurd h (by omega)
theorem v3_rcases_eq (h : (1 : ℕ) = 2) : (5 : ℕ) = 7 := by rcases h with ⟨⟩
theorem v4_absurd_app (h : ∀ x : ℕ, x < 0) : (1 : ℕ) = 2 := absurd (h 0) (Nat.not_lt_zero 0)
theorem v5_contradiction_false (h : False) : P := by contradiction
theorem v6_helper (h : (1 : ℕ) = 2) : (5 : ℕ) = 7 := absurd h (by decide)
theorem v6_laundered (h : (1 : ℕ) = 2) : (5 : ℕ) = 7 := v6_helper h
theorem v7_not_true (h : ¬ True) : P := (h trivial).elim
theorem v8_ne_self (n : ℕ) (h : n ≠ n) : P := absurd rfl h
theorem v9_vacuous_member (x : ℕ) (hx : x ∈ (∅ : Set ℕ)) : x = 5 := absurd hx (Set.notMem_empty x)
theorem v10_hyp_pair_deep (n : ℕ) (h1 : n = 1) (h2 : n = 2) : n = 7 := by
  have : (1 : ℕ) = 2 := h1 ▸ h2
  exact absurd this (by decide)
theorem v11_exfalso_linarith_style (a : ℕ) (h1 : a < 3) (h2 : 5 < a) : a = 100 := by omega

-- ===== EXF controls =====
theorem w1_lemma (n : ℕ) : ¬ (n < 0) := Nat.not_lt_zero n
theorem w2_double_neg (h : P) : ¬¬P := fun hn => hn h
theorem w3_omega_honest (n : ℕ) (h : 0 < n) : n ≠ 0 := by omega
theorem w4_antisymm (a b : ℕ) (h : a ≤ b) (h' : b ≤ a) : a = b := Nat.le_antisymm h h'
theorem w6_bycases (n : ℕ) : n = 0 ∨ n ≠ 0 := by
  by_cases h : n = 0
  · exact Or.inl h
  · exact Or.inr h
theorem w8_list_cases (l : List ℕ) (h : l ≠ []) : 0 < l.length := by
  cases l with
  | nil => exact absurd rfl h
  | cons a t => simp
theorem w9_bycontra_honest (n : ℕ) (h : n ≠ 0) : 0 < n := by
  by_contra hc
  exact h (by omega)
theorem w10_match_arm (n : ℕ) (h : n ≠ 0) : ∃ k, n = k + 1 :=
  match n, h with
  | 0, h => absurd rfl h
  | k + 1, _ => ⟨k, rfl⟩
theorem w11_or_elim_one_arm (h : P ∨ (1 : ℕ) = 2) (hnp : ¬ P) : (5 : ℕ) = 7 ∨ True :=
  Or.inr trivial
end HO
#expr_honesty_local "HOLDOUT_OUT"
