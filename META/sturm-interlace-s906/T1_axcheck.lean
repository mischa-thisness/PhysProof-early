import PhysProof.Foundations.ComputableAnalysis.FiniteDimSpectral
import PhysProof.Analysis.Hermitian.CauchyInterlacing

open Finset Matrix Polynomial
open PhysProof.Hermitian

namespace PhysProof

section T1
open Polynomial

variable {n : ℕ}

/-- Symmetry passes to the leading block (it is a principal submatrix). -/
theorem lead_symm (A : Matrix (Fin n) (Fin n) ℚ) (hA : ∀ i j, A i j = A j i)
    (k : ℕ) (hk : k ≤ n) : ∀ i j, lead A k hk i j = lead A k hk j i := by
  intro i j; exact hA _ _

/-- The complexification of the real `k × k` leading block is Hermitian. -/
theorem blockHerm (A : Matrix (Fin n) (Fin n) ℚ) (hA : ∀ i j, A i j = A j i)
    (k : ℕ) (hk : k ≤ n) :
    ((leadR A k hk).map (fun r : ℝ => (r : ℂ))).IsHermitian :=
  isHermitian_of_symm (lead A k hk) (lead_symm A hA k hk)

/-- `blockCount A hA k hk t` is the number of eigenvalues of the `k`-th leading
principal block of `A` that lie strictly below `t`. -/
noncomputable def blockCount (A : Matrix (Fin n) (Fin n) ℚ) (hA : ∀ i j, A i j = A j i)
    (k : ℕ) (hk : k ≤ n) (t : ℝ) : ℕ :=
  (Finset.univ.filter (fun i : Fin k => (blockHerm A hA k hk).eigenvalues i < t)).card

/-- The block of a block is a block, at the level of the Hermitian eigenvalue family. -/
theorem blockHerm_submatrix_eigenvalues (A : Matrix (Fin n) (Fin n) ℚ)
    (hA : ∀ i j, A i j = A j i) {k : ℕ} (hk : k + 1 ≤ n) :
    ((blockHerm A hA (k + 1) hk).submatrix Fin.castSucc).eigenvalues
      = (blockHerm A hA k (by omega)).eigenvalues := rfl

/-- **(1) Weak Cauchy interlacing in block-count form.** -/
theorem blockCount_interlace (A : Matrix (Fin n) (Fin n) ℚ) (hA : ∀ i j, A i j = A j i)
    {k : ℕ} (hk : k + 1 ≤ n) (t : ℝ) :
    blockCount A hA k (by omega) t ≤ blockCount A hA (k + 1) hk t
    ∧ blockCount A hA (k + 1) hk t ≤ blockCount A hA k (by omega) t + 1 := by
  have h := countLt_interlace (blockHerm A hA (k + 1) hk) t
  rw [blockHerm_submatrix_eigenvalues A hA hk] at h
  exact h

/-- **(2)** The empty block has no eigenvalues. -/
theorem blockCount_zero (A : Matrix (Fin n) (Fin n) ℚ) (hA : ∀ i j, A i j = A j i)
    (t : ℝ) : blockCount A hA 0 (Nat.zero_le n) t = 0 := by
  simp [blockCount]

/-- **(3)** The full block is the matrix itself. -/
theorem blockCount_n (H : RatHermitian n) (t : ℝ) :
    blockCount H.entries H.sym n le_rfl t
      = (Finset.univ.filter (fun i : Fin n => H.isHermitian.eigenvalues i < t)).card := rfl

/-- The roots of the signed leading-minor polynomial are exactly the block eigenvalues. -/
theorem leadPoly_roots (A : Matrix (Fin n) (Fin n) ℚ) (hA : ∀ i j, A i j = A j i)
    (k : ℕ) (hk : k ≤ n) :
    (leadPoly A k hk).roots = Multiset.map (blockHerm A hA k hk).eigenvalues Finset.univ.val := by
  rw [leadPoly, Polynomial.roots_C_mul _ (by simp : ((-1 : ℝ) ^ k) ≠ 0)]
  exact roots_charpoly_real_of_isHermitian (leadR A k hk) (blockHerm A hA k hk)

/-- The root count of `leadPoly` below `t` is exactly `blockCount`. -/
theorem card_leadPoly_roots_lt (A : Matrix (Fin n) (Fin n) ℚ) (hA : ∀ i j, A i j = A j i)
    (k : ℕ) (hk : k ≤ n) (t : ℝ) :
    Multiset.card ((leadPoly A k hk).roots.filter (fun r => r < t)) = blockCount A hA k hk t := by
  rw [leadPoly_roots A hA k hk, card_filter_map_eq]
  rfl

/-- `leadPoly` is real-rooted: its root multiset has full cardinality. -/
theorem leadPoly_roots_card (A : Matrix (Fin n) (Fin n) ℚ) (hA : ∀ i j, A i j = A j i)
    (k : ℕ) (hk : k ≤ n) :
    Multiset.card (leadPoly A k hk).roots = (leadPoly A k hk).natDegree := by
  rw [leadPoly_roots A hA k hk, Multiset.card_map, leadPoly_natDegree]
  simp

/-- **(4) The sign law, in count form.** -/
theorem leadPoly_eval_pos_iff_even (A : Matrix (Fin n) (Fin n) ℚ) (hA : ∀ i j, A i j = A j i)
    (k : ℕ) (hk : k ≤ n) (t : ℝ) (ht : (leadPoly A k hk).eval t ≠ 0) :
    0 < (leadPoly A k hk).eval t ↔ Even (blockCount A hA k hk t) := by
  have key := eval_mul_neg_one_pow_card_lt_pos (leadPoly A k hk) k
    (leadPoly_roots_card A hA k hk) (leadPoly_natDegree A k hk) (leadPoly_leadingCoeff A k hk) t ht
  rw [card_leadPoly_roots_lt A hA k hk t] at key
  rcases Nat.even_or_odd (blockCount A hA k hk t) with he | ho
  · rw [he.neg_one_pow, mul_one] at key
    exact ⟨fun _ => he, fun _ => key⟩
  · rw [ho.neg_one_pow] at key
    constructor
    · intro hpos; nlinarith
    · intro he'; exact absurd he' (Nat.not_even_iff_odd.mpr ho)

/-- **(5)** Nonvanishing of the `k`-th leading minor of `A - t·1` is nonvanishing of `p_k(t)`. -/
theorem minor_ne_zero_iff (A : Matrix (Fin n) (Fin n) ℚ) (t : ℚ) (k : Fin (n + 1)) :
    leadingMinorSeq (A - t • 1) k ≠ 0
      ↔ (leadPoly A k (by omega)).eval (t : ℝ) ≠ 0 := by
  rw [← leadingMinorSeq_eq_leadPoly_eval A t k]
  exact ⟨fun h hc => h (by exact_mod_cast hc), fun h hc => h (by exact_mod_cast hc)⟩

/-- **(6, bonus)** The sign law directly over ℚ, in the form the flag uses: a
nonvanishing leading minor of `A - t·1` is POSITIVE exactly when the number of
block eigenvalues below `t` is even. -/
theorem minor_pos_iff_even (A : Matrix (Fin n) (Fin n) ℚ) (hA : ∀ i j, A i j = A j i)
    (t : ℚ) (k : Fin (n + 1)) (hk : leadingMinorSeq (A - t • 1) k ≠ 0) :
    0 < leadingMinorSeq (A - t • 1) k
      ↔ Even (blockCount A hA k (by omega) ((t : ℝ))) := by
  have hne : (leadPoly A k (by omega)).eval (t : ℝ) ≠ 0 := (minor_ne_zero_iff A t k).mp hk
  have hcast : (0 : ℝ) < ((leadingMinorSeq (A - t • 1) k : ℚ) : ℝ)
      ↔ 0 < leadingMinorSeq (A - t • 1) k := by exact_mod_cast Iff.rfl
  rw [← hcast, leadingMinorSeq_eq_leadPoly_eval A t k]
  exact leadPoly_eval_pos_iff_even A hA k (by omega) (t : ℝ) hne


#print axioms blockHerm
#print axioms blockCount
#print axioms blockHerm_submatrix_eigenvalues
#print axioms blockCount_interlace
#print axioms blockCount_zero
#print axioms blockCount_n
#print axioms leadPoly_roots
#print axioms card_leadPoly_roots_lt
#print axioms leadPoly_roots_card
#print axioms leadPoly_eval_pos_iff_even
#print axioms minor_ne_zero_iff
#print axioms minor_pos_iff_even
#print axioms lead_symm

end T1

end PhysProof
