import Mathlib
/-! c04 fidelity skeptic: is the conservation law a one-liner from Mathlib's telescoping lemma? -/
open Finset
variable {R : Type*} [AddCommGroup R]

/-- The conservation law is `Finset.sum_range_sub` at `g t = C 0 t - C t t`. -/
example (C : ℕ → ℕ → R) (n : ℕ) :
    ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
      + ∑ t ∈ range n, ((C 0 (t + 1) - C 0 t) - (C t (t + 1) - C t t)) = C 0 n - C n n := by
  have h := Finset.sum_range_sub (fun t => C 0 t - C t t) n
  simp only [sub_self, sub_zero] at h
  rw [← h, ← sum_add_distrib]
  exact sum_congr rfl fun t _ => by abel

/-- instrument_00 likewise: `sum_range_sub` at `g t = - C t t`. -/
example (C : ℕ → ℕ → R) (n : ℕ) :
    ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
      = ∑ t ∈ range n, (C t (t + 1) - C t t) + C 0 0 - C n n := by
  have h := Finset.sum_range_sub (fun t => C t t) n
  have h2 : ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
      = ∑ t ∈ range n, (C t (t + 1) - C t t) - ∑ t ∈ range n, (C (t + 1) (t + 1) - C t t) := by
    rw [← sum_sub_distrib]; exact sum_congr rfl fun t _ => by abel
  rw [h2, h]; abel
