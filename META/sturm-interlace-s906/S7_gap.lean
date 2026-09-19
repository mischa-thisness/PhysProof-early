import PhysProof.Foundations.ComputableAnalysis.FiniteDimSpectral

open Finset Matrix Submodule Module

namespace SturmInterlaceS906

/-! ## S7 — the gap lemma and the zero law

Pure combinatorics over finite families of reals.  No matrices, no spectral
theory.  Everything here is `sorry`-free. -/

/-- **Gap lemma (one family).**  For a finite family `e : Fin a → ℝ` and a
threshold `t`, there is a strictly positive bump `δ` so small that the
predicates `e i < t + δ` and `e i ≤ t` select exactly the same indices.

Take `δ` below the smallest positive value of `e i - t` over the finitely many
`i` with `t < e i`; the empty case (no such `i`) is handled separately. -/
theorem exists_gap {a : ℕ} (e : Fin a → ℝ) (t : ℝ) :
    ∃ δ > 0, ∀ i, e i < t + δ ↔ e i ≤ t := by
  classical
  by_cases hne : (Finset.univ.filter (fun i => t < e i) : Finset (Fin a)).Nonempty
  · have hpos : 0 < (Finset.univ.filter (fun i => t < e i) : Finset (Fin a)).inf'
        hne (fun i => e i - t) := by
      rw [Finset.lt_inf'_iff]
      intro i hi
      have hti : t < e i := by
        simpa using (Finset.mem_filter.mp hi).2
      linarith
    refine ⟨_, hpos, fun i => ?_⟩
    constructor
    · intro hlt
      by_contra hge
      rw [not_le] at hge
      have hiS : i ∈ (Finset.univ.filter (fun i => t < e i) : Finset (Fin a)) := by
        simp [hge]
      have hle := Finset.inf'_le (f := fun i => e i - t) hiS
      linarith
    · intro hle
      linarith
  · refine ⟨1, one_pos, fun i => ?_⟩
    have hi : ¬ (t < e i) := by
      intro h
      exact hne ⟨i, by simp [h]⟩
    constructor
    · intro _; exact not_lt.mp hi
    · intro _; have := not_lt.mp hi; linarith

/-- **Gap lemma (two families).**  A single `δ > 0` works for both families:
take the minimum of the two bumps supplied by `exists_gap`. -/
theorem exists_gap₂ {a b : ℕ} (e₁ : Fin a → ℝ) (e₂ : Fin b → ℝ) (t : ℝ) :
    ∃ δ > 0, (∀ i, e₁ i < t + δ ↔ e₁ i ≤ t) ∧ (∀ j, e₂ j < t + δ ↔ e₂ j ≤ t) := by
  obtain ⟨δ₁, hδ₁, h₁⟩ := exists_gap e₁ t
  obtain ⟨δ₂, hδ₂, h₂⟩ := exists_gap e₂ t
  refine ⟨min δ₁ δ₂, lt_min hδ₁ hδ₂, ?_, ?_⟩
  · intro i
    constructor
    · intro h
      exact (h₁ i).mp (lt_of_lt_of_le h (by simp))
    · intro h
      have : (0:ℝ) < min δ₁ δ₂ := lt_min hδ₁ hδ₂
      linarith
  · intro j
    constructor
    · intro h
      exact (h₂ j).mp (lt_of_lt_of_le h (by simp))
    · intro h
      have : (0:ℝ) < min δ₁ δ₂ := lt_min hδ₁ hδ₂
      linarith

/-- **Counting helper.**  If some member of the family attains the value `t`
exactly, then bumping the threshold from `t` to `t + δ` (with `δ > 0`) strictly
increases the count: the count below `t + δ` is at least the count below `t`
plus one. -/
theorem card_filter_lt_add_one_le_of_mem {b : ℕ} (e₂ : Fin b → ℝ) (t δ : ℝ)
    (hδ : 0 < δ) {j : Fin b} (hj : e₂ j = t) :
    (Finset.univ.filter (fun k => e₂ k < t)).card + 1 ≤
      (Finset.univ.filter (fun k => e₂ k < t + δ)).card := by
  classical
  have hnotmem : j ∉ (Finset.univ.filter (fun k => e₂ k < t) : Finset (Fin b)) := by
    simp [hj]
  have hsub : insert j (Finset.univ.filter (fun k => e₂ k < t) : Finset (Fin b)) ⊆
      (Finset.univ.filter (fun k => e₂ k < t + δ) : Finset (Fin b)) := by
    intro x hx
    rcases Finset.mem_insert.mp hx with rfl | hx
    · simp only [Finset.mem_filter, Finset.mem_univ, true_and, hj]
      linarith
    · simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hx ⊢
      linarith
  have hcard := Finset.card_le_card hsub
  rwa [Finset.card_insert_of_notMem hnotmem] at hcard

/-- **The zero law.**  Suppose the counting functions of two finite families of
reals interlace: at every threshold `s`, the `e₁`-count below `s` is at most the
`e₂`-count below `s`, which in turn is at most the `e₁`-count plus one.

If `t` IS attained by the bigger family `e₂` and is NOT attained by the smaller
family `e₁`, then the two counts strictly below `t` agree exactly — the slack of
one in the interlacing inequality is used up at `t`, so it contributes zero. -/
theorem countLt_eq_of_interlace_of_mem {a b : ℕ} (e₁ : Fin a → ℝ) (e₂ : Fin b → ℝ)
    (hinter : ∀ s : ℝ,
       (Finset.univ.filter (fun i => e₁ i < s)).card
         ≤ (Finset.univ.filter (fun j => e₂ j < s)).card
     ∧ (Finset.univ.filter (fun j => e₂ j < s)).card
         ≤ (Finset.univ.filter (fun i => e₁ i < s)).card + 1)
    (t : ℝ) (h₂ : ∃ j, e₂ j = t) (h₁ : ∀ i, e₁ i ≠ t) :
    (Finset.univ.filter (fun j => e₂ j < t)).card
      = (Finset.univ.filter (fun i => e₁ i < t)).card := by
  classical
  obtain ⟨δ, hδ, hg₁, _hg₂⟩ := exists_gap₂ e₁ e₂ t
  obtain ⟨j, hj⟩ := h₂
  -- (A) the `e₁` count does not move when the threshold is bumped: no `e₁ i` equals `t`.
  have hA : (Finset.univ.filter (fun i => e₁ i < t + δ) : Finset (Fin a))
      = (Finset.univ.filter (fun i => e₁ i < t) : Finset (Fin a)) := by
    refine Finset.filter_congr ?_
    intro i _
    constructor
    · intro h
      exact lt_of_le_of_ne ((hg₁ i).mp h) (h₁ i)
    · intro h; linarith
  have hA' : (Finset.univ.filter (fun i => e₁ i < t + δ) : Finset (Fin a)).card
      = (Finset.univ.filter (fun i => e₁ i < t) : Finset (Fin a)).card :=
    congrArg Finset.card hA
  -- (B) the `e₂` count strictly increases, because `e₂ j = t` is newly included.
  have hB := card_filter_lt_add_one_le_of_mem e₂ t δ hδ hj
  -- the two interlacing inequalities, at `t + δ` and at `t`.
  have hUp := (hinter (t + δ)).2
  have hLo := (hinter t).1
  omega

/-! ### Sanity checks -/

section Checks

example : ∃ δ > 0, ∀ i : Fin 3, ![(0:ℝ), 1, 2] i < (1:ℝ) + δ ↔ ![(0:ℝ), 1, 2] i ≤ 1 :=
  exists_gap _ _

-- the zero law is not vacuous: `e₁ = ![0]`, `e₂ = ![0, 1]`, `t = 1`.
-- `e₂` attains `1`, `e₁` does not, so the counts below `1` must agree (both are `1`).
private lemma check_count_one (s : ℝ) :
    (Finset.univ.filter (fun i : Fin 1 => ![(0:ℝ)] i < s)).card
      = if (0:ℝ) < s then 1 else 0 := by
  rw [Finset.card_filter, Fin.sum_univ_one]
  simp

private lemma check_count_two (s : ℝ) :
    (Finset.univ.filter (fun j : Fin 2 => ![(0:ℝ), 1] j < s)).card
      = (if (0:ℝ) < s then 1 else 0) + (if (1:ℝ) < s then 1 else 0) := by
  rw [Finset.card_filter, Fin.sum_univ_two]
  simp

-- non-degeneracy: the common value is `1`, not `0`, so the equality below has content.
example : (Finset.univ.filter (fun j : Fin 2 => ![(0:ℝ), 1] j < 1)).card = 1 := by
  rw [check_count_two]; norm_num

example :
    (Finset.univ.filter (fun j : Fin 2 => ![(0:ℝ), 1] j < 1)).card
      = (Finset.univ.filter (fun i : Fin 1 => ![(0:ℝ)] i < 1)).card := by
  refine countLt_eq_of_interlace_of_mem _ _ ?_ 1 ⟨1, by norm_num⟩ ?_
  · intro s
    rw [check_count_one, check_count_two]
    constructor <;> split_ifs <;> omega
  · intro i
    fin_cases i
    norm_num

-- signature pins (silent inline tests: these elaborate iff the statements are as intended)
example := @exists_gap
example := @exists_gap₂
example := @card_filter_lt_add_one_le_of_mem
example := @countLt_eq_of_interlace_of_mem

end Checks

end SturmInterlaceS906
