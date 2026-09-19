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


end T1
section T2
open Polynomial

variable {n : ℕ}

/-- **Parity helper.** Two naturals that differ by at most one have the same parity
exactly when they are equal. -/
theorem eq_iff_even_iff_even {m p : ℕ} (h1 : m ≤ p) (h2 : p ≤ m + 1) :
    m = p ↔ (Even m ↔ Even p) := by
  rw [Nat.even_iff, Nat.even_iff]
  omega

/-- **Flag helper.** For two nonzero rationals the Boolean flag is exactly
"the signs disagree"; the second disjunct of `flagB` is vacuous. -/
theorem flagB_eq_true_iff_of_ne_zero {a b : ℚ} (ha : a ≠ 0) (hb : b ≠ 0) :
    flagB a b = true ↔ ¬ ((0 < a) ↔ (0 < b)) := by
  rw [flagB_iff]
  constructor
  · rintro (h | ⟨h0, _⟩)
    · rw [mul_neg_iff] at h
      rcases h with ⟨hpa, hnb⟩ | ⟨hna, hpb⟩
      · intro hiff; have := hiff.mp hpa; linarith
      · intro hiff; have := hiff.mpr hpb; linarith
    · exact absurd h0 ha
  · intro h
    left
    rcases lt_or_gt_of_ne ha with hna | hpa
    · rcases lt_or_gt_of_ne hb with hnb | hpb
      · exact absurd (iff_of_false (by linarith) (by linarith)) h
      · exact mul_neg_of_neg_of_pos hna hpb
    · rcases lt_or_gt_of_ne hb with hnb | hpb
      · exact mul_neg_of_pos_of_neg hpa hnb
      · exact absurd (iff_of_true hpa hpb) h


/-- **THE PER-LEVEL STEP.**  One sign-change flag is exactly one count increment.

Under nonvanishing of the `k`-th and `(k+1)`-st leading minors of `A - t·1`, the number
of eigenvalues below `t` of the `(k+1)`-st leading block exceeds that of the `k`-th block
by exactly the Boolean flag between the two minors. -/
theorem flagB_eq_count_step (A : Matrix (Fin n) (Fin n) ℚ) (hA : ∀ i j, A i j = A j i)
    (t : ℚ) {k : ℕ} (hk : k + 1 ≤ n)
    (h0 : leadingMinorSeq (A - t • 1) ⟨k, by omega⟩ ≠ 0)
    (h1 : leadingMinorSeq (A - t • 1) ⟨k + 1, by omega⟩ ≠ 0) :
    blockCount A hA (k + 1) hk (t : ℝ)
      = blockCount A hA k (by omega) (t : ℝ)
        + (if flagB (leadingMinorSeq (A - t • 1) ⟨k, by omega⟩)
                    (leadingMinorSeq (A - t • 1) ⟨k + 1, by omega⟩) then 1 else 0) := by
  have hp0 : 0 < leadingMinorSeq (A - t • 1) (⟨k, by omega⟩ : Fin (n + 1))
      ↔ Even (blockCount A hA k (by omega) (t : ℝ)) :=
    minor_pos_iff_even A hA t ⟨k, by omega⟩ h0
  have hp1 : 0 < leadingMinorSeq (A - t • 1) (⟨k + 1, by omega⟩ : Fin (n + 1))
      ↔ Even (blockCount A hA (k + 1) hk (t : ℝ)) :=
    minor_pos_iff_even A hA t ⟨k + 1, by omega⟩ h1
  obtain ⟨hle, hle'⟩ := blockCount_interlace A hA hk (t : ℝ)
  by_cases hflag : flagB (leadingMinorSeq (A - t • 1) ⟨k, by omega⟩)
                         (leadingMinorSeq (A - t • 1) ⟨k + 1, by omega⟩) = true
  · rw [if_pos hflag]
    have hsig := (flagB_eq_true_iff_of_ne_zero h0 h1).mp hflag
    have hne : blockCount A hA k (by omega) (t : ℝ) ≠ blockCount A hA (k + 1) hk (t : ℝ) := by
      intro he
      have hev : Even (blockCount A hA k (by omega) (t : ℝ))
          ↔ Even (blockCount A hA (k + 1) hk (t : ℝ)) := by rw [he]
      exact hsig (hp0.trans (hev.trans hp1.symm))
    omega
  · rw [if_neg hflag]
    have hsig : ((0 : ℚ) < leadingMinorSeq (A - t • 1) ⟨k, by omega⟩)
        ↔ (0 < leadingMinorSeq (A - t • 1) ⟨k + 1, by omega⟩) := by
      by_contra hc
      exact hflag ((flagB_eq_true_iff_of_ne_zero h0 h1).mpr hc)
    have heq := (eq_iff_even_iff_even hle hle').mpr (hp0.symm.trans (hsig.trans hp1))
    omega


/-- The `0`-th leading minor is `1` by definition, for every matrix. -/
theorem leadingMinorSeq_zero (A : Matrix (Fin n) (Fin n) ℚ) (j : Fin (n + 1)) (hj : j.val = 0) :
    leadingMinorSeq A j = 1 := by
  rw [leadingMinorSeq, dif_pos hj]

/-- **The per-level step, in the form the Jacobi hypothesis supplies it.**  `hminors`
constrains only the indices `≥ 1`; the `k = 0` minor is `1`, hence nonzero for free. -/
theorem flagB_eq_count_step_of_hminors (A : Matrix (Fin n) (Fin n) ℚ)
    (hA : ∀ i j, A i j = A j i) (t : ℚ)
    (hminors : ∀ j : Fin (n + 1), j.val ≠ 0 → leadingMinorSeq (A - t • 1) j ≠ 0)
    {k : ℕ} (hk : k + 1 ≤ n) :
    blockCount A hA (k + 1) hk (t : ℝ)
      = blockCount A hA k (by omega) (t : ℝ)
        + (if flagB (leadingMinorSeq (A - t • 1) ⟨k, by omega⟩)
                    (leadingMinorSeq (A - t • 1) ⟨k + 1, by omega⟩) then 1 else 0) := by
  refine flagB_eq_count_step A hA t hk ?_ (hminors ⟨k + 1, by omega⟩ (Nat.succ_ne_zero k))
  rcases Nat.eq_zero_or_pos k with rfl | hpos
  · rw [leadingMinorSeq_zero _ _ rfl]; exact one_ne_zero
  · exact hminors ⟨k, by omega⟩ hpos.ne'


/-! ### Are the nonvanishing hypotheses load-bearing?  `A = diag(1,0)`, `t = 1`. -/

private def Abad : Matrix (Fin 2) (Fin 2) ℚ := Matrix.diagonal ![1, 0]

private theorem Abad_symm : ∀ i j, Abad i j = Abad j i := by decide

/-- `blockCount` is monotone in the threshold. -/
theorem blockCount_mono (A : Matrix (Fin n) (Fin n) ℚ) (hA : ∀ i j, A i j = A j i)
    (k : ℕ) (hk : k ≤ n) {s t : ℝ} (hst : s ≤ t) :
    blockCount A hA k hk s ≤ blockCount A hA k hk t := by
  apply Finset.card_le_card
  intro i hi
  simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hi ⊢
  linarith

private theorem bad_m0 : leadingMinorSeq (Abad - (1 : ℚ) • 1) ⟨0, by omega⟩ = 1 := by
  rw [leadingMinorSeq, dif_pos rfl]

private theorem bad_m1 : leadingMinorSeq (Abad - (1 : ℚ) • 1) ⟨1, by omega⟩ = 0 := by
  rw [leadingMinorSeq, dif_neg (by norm_num), Matrix.det_fin_one]
  norm_num [Abad, Matrix.diagonal, Fin.castLE, Matrix.one_apply]

private theorem bad_m2 : leadingMinorSeq (Abad - (1 : ℚ) • 1) ⟨2, by omega⟩ = 0 := by
  rw [leadingMinorSeq, dif_neg (by norm_num), Matrix.det_fin_two]
  norm_num [Abad, Matrix.diagonal, Fin.castLE, Matrix.one_apply]

private theorem half_m2 : leadingMinorSeq (Abad - (1/2 : ℚ) • 1) ⟨2, by omega⟩ = -1/4 := by
  rw [leadingMinorSeq, dif_neg (by norm_num), Matrix.det_fin_two]
  norm_num [Abad, Matrix.diagonal, Fin.castLE, Matrix.one_apply]

#print axioms bad_m1
/-- At `t = 1/2` the second minor is `-1/4 < 0`, so by the sign law the count is ODD;
being at most `2` it is exactly `1`.  (All hypotheses hold here: `-1/4 ≠ 0`.) -/
private theorem half_nu2 :
    blockCount Abad Abad_symm 2 le_rfl (((1/2 : ℚ) : ℝ)) = 1 := by
  have hne : leadingMinorSeq (Abad - (1/2 : ℚ) • 1) ⟨2, by omega⟩ ≠ 0 := by
    rw [half_m2]; norm_num
  have hsign := minor_pos_iff_even Abad Abad_symm (1/2) ⟨2, by omega⟩ hne
  have hnotpos : ¬ (0 < leadingMinorSeq (Abad - (1/2 : ℚ) • 1) ⟨2, by omega⟩) := by
    rw [half_m2]; norm_num
  have hodd : ¬ Even (blockCount Abad Abad_symm 2 le_rfl (((1/2 : ℚ) : ℝ))) := by
    intro he; exact hnotpos (hsign.mpr he)
  have hub : blockCount Abad Abad_symm 2 le_rfl (((1/2 : ℚ) : ℝ)) ≤ 2 := by
    simpa [blockCount] using
      Finset.card_filter_le (Finset.univ : Finset (Fin 2))
        (fun i => (blockHerm Abad Abad_symm 2 le_rfl).eigenvalues i < (((1/2 : ℚ) : ℝ)))
  rw [Nat.even_iff] at hodd
  omega

/-- **The two nonvanishing hypotheses of `flagB_eq_count_step` are load-bearing.**
Dropping BOTH makes the statement FALSE: at `A = diag(1,0)`, `t = 1` both the first
and the second leading minor of `A - 1·1` vanish, both flags are therefore `false`,
so the hypothesis-free claim telescopes to "no eigenvalue of `diag(1,0)` is below 1" —
contradicted by the count at `1/2`, which is `1` and is monotone in the threshold. -/
theorem flagB_eq_count_step_needs_nonvanishing :
    ¬ (∀ (m : ℕ) (A : Matrix (Fin m) (Fin m) ℚ) (hA : ∀ i j, A i j = A j i) (t : ℚ)
         (k : ℕ) (hk : k + 1 ≤ m),
         blockCount A hA (k + 1) hk (t : ℝ)
           = blockCount A hA k (by omega) (t : ℝ)
             + (if flagB (leadingMinorSeq (A - t • 1) ⟨k, by omega⟩)
                         (leadingMinorSeq (A - t • 1) ⟨k + 1, by omega⟩) then 1 else 0)) := by
  intro H
  have h1 := H 2 Abad Abad_symm 1 0 (by omega)
  have h2 := H 2 Abad Abad_symm 1 1 (by omega)
  rw [bad_m0, bad_m1] at h1
  rw [bad_m1, bad_m2] at h2
  norm_num [flagB, blockCount_zero] at h1 h2
  rw [h1] at h2
  have hmono := blockCount_mono Abad Abad_symm 2 le_rfl
    (s := (((1/2 : ℚ) : ℝ))) (t := (1 : ℝ)) (by norm_num)
  rw [half_nu2, h2] at hmono
  omega

#print axioms half_nu2
#print axioms flagB_eq_count_step_needs_nonvanishing

end T2

end PhysProof
