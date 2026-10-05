import Mathlib
open Filter
-- fidelity skeptic: how close is Mathlib to the two "joke" laws?
example (L : ℕ → ℕ) (hL : Antitone L) : ∃ T, ∀ t, T ≤ t → L t - L (t + 1) = 0 := by
  obtain ⟨T, hT⟩ := WellFoundedGT.monotone_chain_condition' (α := ℕᵒᵈ)
    ⟨fun n => OrderDual.toDual (L n), fun _ _ h => hL h⟩
  refine ⟨T, fun t ht => ?_⟩
  have h1 := hT t ht
  have h2 := hT (t + 1) (by omega)
  have := hL (Nat.le_succ t)
  have a : ¬ L t < L T := fun h => h1 (OrderDual.toDual_lt_toDual.2 h)
  have b : ¬ L (t+1) < L T := fun h => h2 (OrderDual.toDual_lt_toDual.2 h)
  have c := hL ht
  omega
example (L : ℕ → ℝ) (hL : Antitone L) (hbdd : BddBelow (Set.range L)) :
    Tendsto (fun t => L t - L (t + 1)) atTop (nhds 0) := by
  have h := tendsto_atTop_ciInf hL hbdd
  simpa using h.sub ((tendsto_add_atTop_iff_nat 1).2 h)
example (n : ℕ) : ∏ t ∈ Finset.range n, (((t:ℝ)+1)/((t:ℝ)+2)) = 1/((n:ℝ)+1) := by
  induction n with
  | zero => simp
  | succ k ih => rw [Finset.prod_range_succ, ih]; push_cast; field_simp; ring
