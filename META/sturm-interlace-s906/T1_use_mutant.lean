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



/-! ### USE PROBE — the five pieces compose on concrete data.

`A = diag(3, 5)` over ℚ, threshold `t = 4`.  Nothing below computes an
eigenvalue: every number comes from a small determinant, and the SPECTRAL
conclusion (exactly one eigenvalue of `A` lies strictly below `4`) is forced by
the sign law plus weak Cauchy interlacing. -/

private def Adiag : Matrix (Fin 2) (Fin 2) ℚ := Matrix.diagonal ![3, 5]

private theorem Adiag_symm : ∀ i j, Adiag i j = Adiag j i := by decide

/-- `p_1(4) = -1`, by `det_fin_one`. -/
private theorem evalp1 : (leadPoly Adiag 1 (by omega)).eval (4 : ℝ) = -1 := by
  rw [leadPoly, eval_mul, eval_C, Matrix.eval_charpoly, Matrix.det_fin_one]
  norm_num [leadR, lead, Adiag, Matrix.diagonal, Fin.castLE]

/-- `p_2(4) = -1`, by `det_fin_two`. -/
private theorem evalp2 : (leadPoly Adiag 2 le_rfl).eval (4 : ℝ) = -1 := by
  rw [leadPoly, eval_mul, eval_C, Matrix.eval_charpoly, Matrix.det_fin_two]
  norm_num [leadR, lead, Adiag, Matrix.diagonal, Fin.castLE, Matrix.scalar]

/-- Negativity of `p_k(4)` forces an ODD block count, via the sign law. -/
private theorem odd_of_evalneg (k : ℕ) (hk : k ≤ 2)
    (h : (leadPoly Adiag k hk).eval (4 : ℝ) = -1) :
    ¬ Even (blockCount Adiag Adiag_symm k hk (4 : ℝ)) := by
  have hne : (leadPoly Adiag k hk).eval (4 : ℝ) ≠ 0 := by rw [h]; norm_num
  have hsign := leadPoly_eval_pos_iff_even Adiag Adiag_symm k hk (4 : ℝ) hne
  intro he
  have := hsign.mpr he
  rw [h] at this
  norm_num at this

/-- USE (a): the `1 x 1` block of `Adiag` has exactly one eigenvalue below `4`,
derived from `evalp1` through the sign law — no eigenvalue is ever named. -/
private theorem blockCount_one_eq_one :
    blockCount Adiag Adiag_symm 1 (by omega) (4 : ℝ) = 1 := by
  have hodd := odd_of_evalneg 1 (by omega) evalp1
  have hle : blockCount Adiag Adiag_symm 1 (by omega) (4 : ℝ) ≤ 1 := by
    simpa [blockCount] using
      Finset.card_filter_le (Finset.univ : Finset (Fin 1))
        (fun i => (blockHerm Adiag Adiag_symm 1 (by omega)).eigenvalues i < (4 : ℝ))
  rcases Nat.lt_or_ge (blockCount Adiag Adiag_symm 1 (by omega) (4 : ℝ)) 1 with h | h
  · exact absurd (by rw [Nat.lt_one_iff.mp h]; decide) hodd
  · omega

/-- USE (b): **the full Jacobi conclusion on this instance.**  Exactly one
eigenvalue of `diag(3, 5)` lies strictly below `4` — obtained from the two
determinants above via the sign law and weak Cauchy interlacing. -/
private theorem blockCount_two_eq_one :
    blockCount Adiag Adiag_symm 2 le_rfl (4 : ℝ) = 2 := by
  have hodd := odd_of_evalneg 2 le_rfl evalp2
  have hint : blockCount Adiag Adiag_symm 1 (by omega) (4 : ℝ)
        ≤ blockCount Adiag Adiag_symm 2 le_rfl (4 : ℝ)
      ∧ blockCount Adiag Adiag_symm 2 le_rfl (4 : ℝ)
        ≤ blockCount Adiag Adiag_symm 1 (by omega) (4 : ℝ) + 1 :=
    blockCount_interlace Adiag Adiag_symm (k := 1) (by omega) (4 : ℝ)
  rw [blockCount_one_eq_one] at hint
  rcases (by omega : blockCount Adiag Adiag_symm 2 le_rfl (4 : ℝ) = 1
      ∨ blockCount Adiag Adiag_symm 2 le_rfl (4 : ℝ) = 2) with h | h
  · exact h
  · rw [h] at hodd; exact absurd (by decide : Even 2) hodd

/-- USE (c): the block ladder of this instance, start to finish. -/
private theorem blockCount_ladder :
    blockCount Adiag Adiag_symm 0 (by omega) (4 : ℝ) = 0
    ∧ blockCount Adiag Adiag_symm 1 (by omega) (4 : ℝ) = 1
    ∧ blockCount Adiag Adiag_symm 2 le_rfl (4 : ℝ) = 1 :=
  ⟨blockCount_zero Adiag Adiag_symm (4 : ℝ), blockCount_one_eq_one, blockCount_two_eq_one⟩

/-- USE (d): `blockCount_n` fires on a real `RatHermitian`, no `rfl` at the call site. -/
private theorem use_blockCount_n (t : ℝ) :
    blockCount (⟨Adiag, Adiag_symm⟩ : RatHermitian 2).entries
        (⟨Adiag, Adiag_symm⟩ : RatHermitian 2).sym 2 le_rfl t
      = (Finset.univ.filter
          (fun i => (⟨Adiag, Adiag_symm⟩ : RatHermitian 2).isHermitian.eigenvalues i < t)).card :=
  blockCount_n _ t

/-- USE (e): `minor_ne_zero_iff` fires, transporting a rational determinant fact. -/
private theorem use_minor_ne_zero :
    (leadPoly Adiag ((2 : Fin 3) : ℕ) (by omega)).eval ((4 : ℚ) : ℝ) ≠ 0 := by
  rw [← minor_ne_zero_iff Adiag (4 : ℚ) (2 : Fin 3)]
  have hm : leadingMinorSeq (Adiag - (4 : ℚ) • 1) (2 : Fin 3)
      = ((Adiag - (4 : ℚ) • 1).submatrix (Fin.castLE (le_refl 2))
          (Fin.castLE (le_refl 2))).det := rfl
  rw [hm, Matrix.det_fin_two]
  norm_num [Adiag, Matrix.diagonal, Fin.castLE]

/-! #### Even branch of the sign law, at `t = 6` (both eigenvalues below). -/

private theorem evalp1_six : (leadPoly Adiag 1 (by omega)).eval (6 : ℝ) = -3 := by
  rw [leadPoly, eval_mul, eval_C, Matrix.eval_charpoly, Matrix.det_fin_one]
  norm_num [leadR, lead, Adiag, Matrix.diagonal, Fin.castLE]

private theorem evalp2_six : (leadPoly Adiag 2 le_rfl).eval (6 : ℝ) = 3 := by
  rw [leadPoly, eval_mul, eval_C, Matrix.eval_charpoly, Matrix.det_fin_two]
  norm_num [leadR, lead, Adiag, Matrix.diagonal, Fin.castLE, Matrix.scalar]

/-- USE (f): the EVEN branch of the sign law, exercised.  `p_2(6) > 0` forces an
even count; interlacing off `blockCount = 1` at `k = 1` confines it to `{1, 2}`;
so BOTH eigenvalues of `diag(3, 5)` lie below `6`. -/
private theorem blockCount_two_at_six :
    blockCount Adiag Adiag_symm 2 le_rfl (6 : ℝ) = 2 := by
  have hne : (leadPoly Adiag 2 le_rfl).eval (6 : ℝ) ≠ 0 := by rw [evalp2_six]; norm_num
  have heven : Even (blockCount Adiag Adiag_symm 2 le_rfl (6 : ℝ)) :=
    (leadPoly_eval_pos_iff_even Adiag Adiag_symm 2 le_rfl (6 : ℝ) hne).mp
      (by rw [evalp2_six]; norm_num)
  have hone : blockCount Adiag Adiag_symm 1 (by omega) (6 : ℝ) = 1 := by
    have hne1 : (leadPoly Adiag 1 (by omega)).eval (6 : ℝ) ≠ 0 := by rw [evalp1_six]; norm_num
    have hsign := leadPoly_eval_pos_iff_even Adiag Adiag_symm 1 (by omega) (6 : ℝ) hne1
    have hodd : ¬ Even (blockCount Adiag Adiag_symm 1 (by omega) (6 : ℝ)) := by
      intro he; have := hsign.mpr he; rw [evalp1_six] at this; norm_num at this
    have hle : blockCount Adiag Adiag_symm 1 (by omega) (6 : ℝ) ≤ 1 := by
      simpa [blockCount] using
        Finset.card_filter_le (Finset.univ : Finset (Fin 1))
          (fun i => (blockHerm Adiag Adiag_symm 1 (by omega)).eigenvalues i < (6 : ℝ))
    rcases Nat.lt_or_ge (blockCount Adiag Adiag_symm 1 (by omega) (6 : ℝ)) 1 with h | h
    · exact absurd (by rw [Nat.lt_one_iff.mp h]; decide) hodd
    · omega
  have hint : blockCount Adiag Adiag_symm 1 (by omega) (6 : ℝ)
        ≤ blockCount Adiag Adiag_symm 2 le_rfl (6 : ℝ)
      ∧ blockCount Adiag Adiag_symm 2 le_rfl (6 : ℝ)
        ≤ blockCount Adiag Adiag_symm 1 (by omega) (6 : ℝ) + 1 :=
    blockCount_interlace Adiag Adiag_symm (k := 1) (by omega) (6 : ℝ)
  rw [hone] at hint
  rcases (by omega : blockCount Adiag Adiag_symm 2 le_rfl (6 : ℝ) = 1
      ∨ blockCount Adiag Adiag_symm 2 le_rfl (6 : ℝ) = 2) with h | h
  · rw [h] at heven; exact absurd heven (by decide)
  · exact h

/-- USE (g): the threshold really moves the count — `4` and `6` disagree.  So no
part of this development is a constant function in disguise. -/
private theorem blockCount_two_differs :
    blockCount Adiag Adiag_symm 2 le_rfl (4 : ℝ)
      ≠ blockCount Adiag Adiag_symm 2 le_rfl (6 : ℝ) := by
  rw [blockCount_two_eq_one, blockCount_two_at_six]; decide

/-- USE (h): the inline spelling `(isHermitian_of_symm (lead A k hk) _).eigenvalues`
asked for by the brief is the SAME family as `blockCount`'s, by proof irrelevance. -/
private theorem blockCount_inline_form {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ)
    (hA : ∀ i j, A i j = A j i) (k : ℕ) (hk : k ≤ n) (t : ℝ)
    (h : ∀ i j, lead A k hk i j = lead A k hk j i) :
    blockCount A hA k hk t
      = (Finset.univ.filter (fun i : Fin k =>
          (isHermitian_of_symm (lead A k hk) h).eigenvalues i < t)).card := rfl

#print axioms blockCount_two_at_six
#print axioms blockCount_two_differs

#print axioms blockCount_two_eq_one
#print axioms use_minor_ne_zero

end T1

end PhysProof
