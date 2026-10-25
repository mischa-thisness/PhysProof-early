import PhysProof.Algebra.LieGroup.CompactSimple
import PhysProof.Util.AssertPureKernel

/-!
# Coordinate rotations generate the actual special orthogonal group

This additive leaf adapts the column-elimination argument in SOConnectivity to
subgroup membership. Every correction is a specified Givens rotation; the final
lower block is handled inductively. The existing private connectivity proof and
all original source files remain unchanged. No normality or connectedness premise
is used to infer the generation result.
-/

noncomputable section
namespace PhysProof.SpecialOrthogonalGivensGeneration
open Matrix

private lemma exists_angle_of_unit_circle (c s : ℝ) (h : c ^ 2 + s ^ 2 = 1) :
    ∃ θ : ℝ, Real.cos θ = c ∧ Real.sin θ = s := by
  have hc : c ∈ Set.Icc (-1 : ℝ) 1 :=
    ⟨by nlinarith [sq_nonneg s], by nlinarith [sq_nonneg s]⟩
  by_cases hs : 0 ≤ s
  · exact ⟨Real.arccos c, Real.cos_arccos hc.1 hc.2,
      by rw [Real.sin_arccos, show 1 - c ^ 2 = s ^ 2 from by linarith]; exact Real.sqrt_sq hs⟩
  · push_neg at hs
    exact ⟨-(Real.arccos c), by simp [Real.cos_arccos hc.1 hc.2],
      by simp only [Real.sin_neg]
         rw [Real.sin_arccos, show 1 - c ^ 2 = s ^ 2 from by linarith,
             Real.sqrt_sq_eq_abs, abs_of_nonpos (le_of_lt hs), neg_neg]⟩

private def blockEmbedMatrix {m : ℕ} (B : Matrix (Fin m) (Fin m) ℝ) :
    Matrix (Fin (m + 1)) (Fin (m + 1)) ℝ :=
  Fin.cons (Fin.cons 1 (fun _ => 0))
    (fun i => Fin.cons 0 (fun j => B i j))

@[simp]
private lemma blockEmbedMatrix_zero_zero {m : ℕ} (B : Matrix (Fin m) (Fin m) ℝ) :
    blockEmbedMatrix B 0 0 = 1 := by simp [blockEmbedMatrix]

@[simp]
private lemma blockEmbedMatrix_zero_succ {m : ℕ} (B : Matrix (Fin m) (Fin m) ℝ) (j : Fin m) :
    blockEmbedMatrix B 0 j.succ = 0 := by simp [blockEmbedMatrix]

@[simp]
private lemma blockEmbedMatrix_succ_zero {m : ℕ} (B : Matrix (Fin m) (Fin m) ℝ) (i : Fin m) :
    blockEmbedMatrix B i.succ 0 = 0 := by simp [blockEmbedMatrix]

@[simp]
private lemma blockEmbedMatrix_succ_succ {m : ℕ} (B : Matrix (Fin m) (Fin m) ℝ) (i j : Fin m) :
    blockEmbedMatrix B i.succ j.succ = B i j := by simp [blockEmbedMatrix]

private lemma blockEmbedMatrix_one {m : ℕ} :
    blockEmbedMatrix (1 : Matrix (Fin m) (Fin m) ℝ) = 1 := by
  ext i j
  refine Fin.cases ?_ (fun i' => ?_) i <;> refine Fin.cases ?_ (fun j' => ?_) j
  · simp
  · simp [Matrix.one_apply, Ne.symm (Fin.succ_ne_zero j')]
  · simp [Matrix.one_apply, Fin.succ_ne_zero i']
  · simp [Matrix.one_apply, Fin.succ_inj]

private lemma blockEmbedMatrix_mul {m : ℕ} (A B : Matrix (Fin m) (Fin m) ℝ) :
    blockEmbedMatrix (A * B) = blockEmbedMatrix A * blockEmbedMatrix B := by
  ext i j
  refine Fin.cases ?_ (fun i' => ?_) i <;> refine Fin.cases ?_ (fun j' => ?_) j <;>
    simp only [blockEmbedMatrix_zero_zero, blockEmbedMatrix_zero_succ,
      blockEmbedMatrix_succ_zero, blockEmbedMatrix_succ_succ, Matrix.mul_apply]
  · -- (0,0)
    conv_rhs => rw [Fin.sum_univ_succ]
    simp [Fin.sum_univ_succ]
  · -- (0, j'.succ)
    conv_rhs => rw [Fin.sum_univ_succ]
    simp [Fin.sum_univ_succ]
  · -- (i'.succ, 0)
    conv_rhs => rw [Fin.sum_univ_succ]
    simp [Fin.sum_univ_succ]
  · -- (i'.succ, j'.succ)
    conv_rhs => rw [Fin.sum_univ_succ]
    simp [Fin.sum_univ_succ]

private lemma blockEmbedMatrix_transpose {m : ℕ} (B : Matrix (Fin m) (Fin m) ℝ) :
    (blockEmbedMatrix B).transpose = blockEmbedMatrix B.transpose := by
  ext i j
  refine Fin.cases ?_ (fun i' => ?_) i <;> refine Fin.cases ?_ (fun j' => ?_) j <;>
    simp [Matrix.transpose_apply]

private lemma blockEmbedMatrix_orthogonal {m : ℕ} (B : Matrix (Fin m) (Fin m) ℝ)
    (hB : B * B.transpose = 1) :
    blockEmbedMatrix B * (blockEmbedMatrix B).transpose = 1 := by
  rw [blockEmbedMatrix_transpose, ← blockEmbedMatrix_mul, hB, blockEmbedMatrix_one]

private lemma blockEmbedMatrix_det {m : ℕ} (B : Matrix (Fin m) (Fin m) ℝ) :
    (blockEmbedMatrix B).det = B.det := by

  rw [Matrix.det_succ_row_zero]

  rw [Fin.sum_univ_succ]

  simp only [Fin.val_zero, pow_zero, one_mul, blockEmbedMatrix_zero_zero]

  have hrest : (∑ j : Fin m, (-1) ^ (j.succ : Fin (m + 1)).val *
      blockEmbedMatrix B 0 j.succ *
      ((blockEmbedMatrix B).submatrix Fin.succ j.succ.succAbove).det) = 0 :=
    Finset.sum_eq_zero (fun j _ => by simp [blockEmbedMatrix_zero_succ])
  rw [hrest, add_zero]; congr 1

private def blockEmbedSO {m : ℕ} (B : SpecialOrthogonalGroup m) :
    SpecialOrthogonalGroup (m + 1) :=
  ⟨blockEmbedMatrix B.val,
   blockEmbedMatrix_orthogonal B.val B.prop.1,
   by rw [blockEmbedMatrix_det]; exact B.prop.2⟩

private lemma blockEmbedSO_one {m : ℕ} :
    blockEmbedSO (⟨1, by simp [Matrix.transpose_one], by simp⟩ : SpecialOrthogonalGroup m) =
    ⟨1, by simp [Matrix.transpose_one], by simp⟩ := by
  apply Subtype.ext; exact blockEmbedMatrix_one

private lemma first_col_implies_first_row {m : ℕ} (C : SpecialOrthogonalGroup (m + 1))
    (hcol : ∀ i : Fin (m + 1), C.val i 0 = if i = 0 then 1 else 0) :
    ∀ j : Fin (m + 1), C.val 0 j = if j = 0 then 1 else 0 := by
  intro j
  have hTOC : C.val.transpose * C.val = 1 := mul_eq_one_comm.mp C.prop.1
  have h0j := congr_fun (congr_fun hTOC 0) j
  simp only [Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply] at h0j

  have hsum : (∑ x, C.val x 0 * C.val x j) = C.val 0 j := by
    rw [Fin.sum_univ_succ]
    simp only [hcol, ite_true, one_mul]
    convert add_zero _
    apply Finset.sum_eq_zero; intro k _
    simp [hcol, Fin.succ_ne_zero]
  rw [hsum] at h0j

  rw [h0j]; simp only [eq_comm]

private lemma first_col_e0_eq_blockEmbed {m : ℕ} (C : SpecialOrthogonalGroup (m + 1))
    (hcol : ∀ i : Fin (m + 1), C.val i 0 = if i = 0 then 1 else 0) :
    ∃ B : SpecialOrthogonalGroup m, C = blockEmbedSO B := by
  have hrow := first_col_implies_first_row C hcol

  set B : Matrix (Fin m) (Fin m) ℝ := fun i j => C.val i.succ j.succ

  have hBorth : B * B.transpose = 1 := by
    ext i j
    simp only [Matrix.mul_apply, Matrix.transpose_apply, B, Matrix.one_apply]
    have hOT : C.val * C.val.transpose = 1 := C.prop.1
    have := congr_fun (congr_fun hOT i.succ) j.succ
    simp only [Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply] at this
    rw [Fin.sum_univ_succ] at this
    simp only [hcol, Fin.succ_ne_zero, ite_false, zero_mul, zero_add] at this
    convert this using 1 <;> simp [Fin.succ_inj]

  have hBdet : B.det = 1 := by
    have hCeq : C.val = blockEmbedMatrix B := by
      ext i j
      refine Fin.cases ?_ (fun i' => ?_) i <;> refine Fin.cases ?_ (fun j' => ?_) j
      · simp [hrow]
      · simp [hrow, Fin.succ_ne_zero]
      · simp [hcol, Fin.succ_ne_zero]
      · simp [B]
    have := C.prop.2; rw [hCeq, blockEmbedMatrix_det] at this; exact this
  exact ⟨⟨B, hBorth, hBdet⟩,
    Subtype.ext (by
      ext i j
      refine Fin.cases ?_ (fun i' => ?_) i <;> refine Fin.cases ?_ (fun j' => ?_) j
      · simp [blockEmbedSO, hrow]
      · simp [blockEmbedSO, hrow, Fin.succ_ne_zero]
      · simp [blockEmbedSO, hcol, Fin.succ_ne_zero]
      · simp [blockEmbedSO, B])⟩

private lemma givens_zero_entry (a b : ℝ) (hab : 0 < a ^ 2 + b ^ 2) :
    ∃ θ : ℝ, Real.cos θ * a + Real.sin θ * b = Real.sqrt (a ^ 2 + b ^ 2) ∧
             -(Real.sin θ) * a + Real.cos θ * b = 0 := by
  set r := Real.sqrt (a ^ 2 + b ^ 2)
  have hr_pos : 0 < r := Real.sqrt_pos_of_pos hab
  have hr_sq : r ^ 2 = a ^ 2 + b ^ 2 := Real.sq_sqrt (le_of_lt hab)
  have hunit : (a / r) ^ 2 + (b / r) ^ 2 = 1 := by
    field_simp; linarith [hr_sq]
  obtain ⟨θ, hcos, hsin⟩ := exists_angle_of_unit_circle (a / r) (b / r) hunit
  exact ⟨θ,
    by rw [hcos, hsin]; field_simp; linarith [hr_sq],
    by rw [hcos, hsin]; ring⟩


private lemma givens_mul_entry_00 {m : ℕ} (k : Fin (m + 1)) (hk : (0 : Fin (m + 1)) ≠ k)
    (θ : ℝ) (C : Matrix (Fin (m + 1)) (Fin (m + 1)) ℝ) :
    (givensRotation 0 k θ * C) 0 0 = Real.cos θ * C 0 0 - Real.sin θ * C k 0 := by
  simp only [Matrix.mul_apply]
  rw [finsum_pair hk (fun j => givensRotation (0 : Fin (m + 1)) k θ 0 j * C j 0)
    (fun j hj0 hjk => by
      have : givensRotation (0 : Fin (m + 1)) k θ 0 j = 0 := by
        unfold givensRotation; simp [hj0, hjk, hk, Ne.symm hk, Ne.symm hj0, Ne.symm hjk]
      simp [this])]
  unfold givensRotation; simp [hk, Ne.symm hk]; ring

private lemma givens_mul_entry_k0 {m : ℕ} (k : Fin (m + 1)) (hk : (0 : Fin (m + 1)) ≠ k)
    (θ : ℝ) (C : Matrix (Fin (m + 1)) (Fin (m + 1)) ℝ) :
    (givensRotation 0 k θ * C) k 0 = Real.sin θ * C 0 0 + Real.cos θ * C k 0 := by
  simp only [Matrix.mul_apply]
  rw [finsum_pair hk (fun j => givensRotation (0 : Fin (m + 1)) k θ k j * C j 0)
    (fun j hj0 hjk => by
      have : givensRotation (0 : Fin (m + 1)) k θ k j = 0 := by
        unfold givensRotation; simp [hj0, hjk, hk, Ne.symm hk, Ne.symm hj0, Ne.symm hjk]
      simp [this])]
  unfold givensRotation; simp [hk, Ne.symm hk]

private lemma givens_mul_preserves_col0 {m : ℕ} (k : Fin (m + 1))
    (hk : (0 : Fin (m + 1)) ≠ k)
    (θ : ℝ) (C : Matrix (Fin (m + 1)) (Fin (m + 1)) ℝ) (i : Fin (m + 1))
    (hi0 : i ≠ 0) (hik : i ≠ k) :
    (givensRotation 0 k θ * C) i 0 = C i 0 := by
  simp only [Matrix.mul_apply]
  have hG : ∀ j, j ≠ i → givensRotation (0 : Fin (m + 1)) k θ i j * C j 0 = 0 := by
    intro j hji; unfold givensRotation; simp [hi0, hik, hji, Ne.symm hji]
  have hGi : givensRotation (0 : Fin (m + 1)) k θ i i = 1 := by
    unfold givensRotation; simp [hi0, hik]
  rw [Finset.sum_eq_single i (fun j _ hji => hG j hji)
    (fun h => absurd (Finset.mem_univ i) h)]
  simp [hGi]



private def blockEmbedHom {m : ℕ} : SpecialOrthogonalGroup m →* SpecialOrthogonalGroup (m + 1) where
  toFun := blockEmbedSO
  map_one' := blockEmbedSO_one
  map_mul' A B := Subtype.ext (blockEmbedMatrix_mul A.val B.val)

private theorem blockEmbedSO_givens {m : ℕ} (p q : Fin m) (hpq : p ≠ q) (θ : ℝ) :
    blockEmbedSO (givensRotationSO p q hpq θ) =
      givensRotationSO p.succ q.succ (by simpa using hpq) θ := by
  apply Subtype.ext
  ext i j
  refine Fin.cases ?_ (fun i' => ?_) i <;> refine Fin.cases ?_ (fun j' => ?_) j <;>
    simp [blockEmbedSO, givensRotationSO, givensRotation, Fin.succ_ne_zero]

/-- Every subgroup containing all coordinate-plane rotations contains every SO matrix.
The induction records subgroup membership at every column-elimination step. -/
theorem mem_of_givens_mem : ∀ k : ℕ, ∀ N : Subgroup (SpecialOrthogonalGroup k),
    (∀ (p q : Fin k) (hpq : p ≠ q) (θ : ℝ), givensRotationSO p q hpq θ ∈ N) →
    ∀ C : SpecialOrthogonalGroup k, C ∈ N := by
  intro k
  induction k using Nat.strongRecOn with
  | ind k ih =>
  intro N hN C
  match k with
  | 0 =>

    have : C = ⟨1, by simp [Matrix.transpose_one], by simp⟩ := by
      apply Subtype.ext; ext i; exact Fin.elim0 i
    rw [this]
    exact N.one_mem
  | 1 =>

    have hC : C = ⟨1, by simp [Matrix.transpose_one], by simp⟩ := by
      apply Subtype.ext; ext i j; fin_cases i; fin_cases j
      have := C.prop.2; simp at this; exact this
    rw [hC]
    exact N.one_mem
  | 2 =>

    set c := C.val 0 0 with hc_def
    set s := C.val 1 0 with hs_def

    have hcs : c ^ 2 + s ^ 2 = 1 := by
      have hOT : C.val.transpose * C.val = 1 := mul_eq_one_comm.mp C.prop.1
      have h00 := congr_fun (congr_fun hOT 0) (0 : Fin 2)
      simp only [Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply,
        ite_true, Fin.sum_univ_two] at h00
      nlinarith [sq_nonneg c, sq_nonneg s]
    obtain ⟨θ, hcos, hsin⟩ := exists_angle_of_unit_circle c s hcs

    have h_orth : c * C.val 0 1 + s * C.val 1 1 = 0 := by
      have hOT : C.val.transpose * C.val = 1 := mul_eq_one_comm.mp C.prop.1
      have h01 := congr_fun (congr_fun hOT 0) (1 : Fin 2)
      simp only [Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply,
        Fin.sum_univ_two, Fin.isValue, Fin.val_zero, Fin.val_one] at h01
      norm_num at h01
      linarith

    have h_det : c * C.val 1 1 - C.val 0 1 * s = 1 := by
      have := C.prop.2; simp only [Matrix.det_fin_two] at this; linarith

    have h01 : C.val 0 1 = -(Real.sin θ) := by

      have hA : c * (c * C.val 0 1 + s * C.val 1 1) = 0 := by rw [h_orth]; ring

      have hB : s * (c * C.val 1 1 - C.val 0 1 * s) = s := by rw [h_det]; ring
      have : (c ^ 2 + s ^ 2) * C.val 0 1 = -s := by ring_nf; ring_nf at hA hB; linarith
      rw [hcs, one_mul] at this; rw [this, hsin]
    have h11 : C.val 1 1 = Real.cos θ := by
      have hA : s * (c * C.val 0 1 + s * C.val 1 1) = 0 := by rw [h_orth]; ring
      have hB : c * (c * C.val 1 1 - C.val 0 1 * s) = c := by rw [h_det]; ring
      have : (c ^ 2 + s ^ 2) * C.val 1 1 = c := by ring_nf; ring_nf at hA hB; linarith
      rw [hcs, one_mul] at this; rw [this, hcos]

    have hCeq : C.val = givensRotation 0 1 θ := by
      ext i j; fin_cases i <;> fin_cases j <;>
        simp [givensRotation, c, s, hcos, hsin, h01, h11]
    have hpq : (0 : Fin 2) ≠ 1 := by omega
    rw [show C = givensRotationSO 0 1 hpq θ from Subtype.ext hCeq]
    exact hN 0 1 hpq θ
  | (n + 3) =>

    suffices hcol_elim : ∀ D : SpecialOrthogonalGroup (n + 3),
        ∃ G : SpecialOrthogonalGroup (n + 3),
          G ∈ N ∧
          (∀ i : Fin (n + 3), (G * D).val i 0 = if i = 0 then 1 else 0) by
      obtain ⟨G, hGJ, hGcol⟩ := hcol_elim C
      obtain ⟨B, hGCeq⟩ := first_col_e0_eq_blockEmbed (G * C) hGcol
      have hBJ : blockEmbedSO B ∈ N := by
        apply ih (n + 2) (by omega) (N.comap blockEmbedHom) _ B
        intro p q hpq θ
        change blockEmbedSO (givensRotationSO p q hpq θ) ∈ N
        rw [blockEmbedSO_givens]
        exact hN _ _ _ _
      rw [show C = G⁻¹ * (G * C) from by rw [inv_mul_cancel_left], hGCeq]
      exact N.mul_mem (N.inv_mem hGJ) hBJ

    intro D

    have hsub : ∀ j : ℕ, j ≤ n + 2 →
        ∃ G : SpecialOrthogonalGroup (n + 3),
          G ∈ N ∧
          (∀ i : Fin (n + 3), 1 ≤ i.val → i.val ≤ j → (G * D).val i 0 = 0) ∧
          0 ≤ (G * D).val 0 0 := by
      intro j
      induction j with
      | zero =>
        intro _

        by_cases h0 : 0 ≤ D.val 0 0
        · exact ⟨1, N.one_mem, fun _ h1 h2 => absurd h2 (by omega), by simpa⟩
        · push_neg at h0

          have h01 : (0 : Fin (n + 3)) ≠ ⟨1, by omega⟩ := by simp [Fin.ext_iff]
          set Gflip := givensRotationSO 0 ⟨1, by omega⟩ h01 Real.pi
          have hflipJ : Gflip ∈ N := hN _ _ _ _
          refine ⟨Gflip, hflipJ, fun _ h1 h2 => absurd h2 (by omega), ?_⟩

          have hval : (Gflip * D).val 0 0 =
              (givensRotation (0 : Fin (n + 3)) ⟨1, by omega⟩ Real.pi * D.val) 0 0 := rfl
          rw [hval, givens_mul_entry_00 ⟨1, by omega⟩ h01 Real.pi D.val]
          simp only [Real.cos_pi, Real.sin_pi]; linarith
      | succ j' ihj =>
        intro hj
        obtain ⟨G', hG'J, hG'zero, hG'pos⟩ := ihj (by omega)
        set idx : Fin (n + 3) := ⟨j' + 1, by omega⟩
        set a := (G' * D).val 0 0
        set b := (G' * D).val idx 0
        by_cases hb : b = 0
        · exact ⟨G', hG'J, fun i h1 hi => by
            rcases Nat.eq_or_lt_of_le hi with heq | hlt
            · have : i = idx := Fin.ext heq; subst this; exact hb
            · exact hG'zero i h1 (by omega), hG'pos⟩
        · -- b ≠ 0: apply G(0, idx, -θ) where θ comes from givens_zero_entry
          have hab : 0 < a ^ 2 + b ^ 2 := by positivity
          obtain ⟨θ, hcos_eq, hsin_eq⟩ := givens_zero_entry a b hab
          have h0idx : (0 : Fin (n + 3)) ≠ idx := by simp [idx]
          set Gk := givensRotationSO 0 idx h0idx (-θ)
          have hGkJ : Gk ∈ N := hN _ _ _ _
          have hGk_mul : (Gk * G' * D).val = Gk.val * (G' * D).val :=
            Matrix.mul_assoc Gk.val G'.val D.val
          refine ⟨Gk * G', N.mul_mem hGkJ hG'J, fun i h1 hi => ?_, ?_⟩
          · -- Show (Gk * G' * D)(i, 0) = 0 for 1 ≤ i ≤ j'+1
            change (Gk * G' * D).val i 0 = 0
            rw [hGk_mul]
            change (givensRotation 0 idx (-θ) * (G' * D).val) i 0 = 0
            rcases Nat.eq_or_lt_of_le hi with heq | hlt
            · -- i = idx: the entry we're zeroing
              have : i = idx := Fin.ext heq; subst this
              rw [givens_mul_entry_k0 idx h0idx (-θ) (G' * D).val]
              simp only [Real.sin_neg, Real.cos_neg, neg_mul]; linarith
            · -- i < idx: already zeroed, preserved by G
              have hi0' : i ≠ (0 : Fin (n + 3)) := by
                intro h; subst h; simp at h1
              have hiidx : i ≠ idx := by
                intro h; subst h; exact absurd hlt (Nat.not_lt.mpr (Nat.le_refl _))
              rw [givens_mul_preserves_col0 idx h0idx (-θ) (G' * D).val i hi0' hiidx]
              exact hG'zero i h1 (Nat.le_of_lt_succ hlt)
          · -- (Gk * G' * D)(0,0) = sqrt(a² + b²) ≥ 0
            change 0 ≤ (Gk * G' * D).val 0 0
            rw [hGk_mul]
            change 0 ≤ (givensRotation 0 idx (-θ) * (G' * D).val) 0 0
            rw [givens_mul_entry_00 idx h0idx (-θ) (G' * D).val]
            simp only [Real.cos_neg, Real.sin_neg, neg_neg, neg_mul, sub_neg_eq_add]

            rw [hcos_eq]; exact Real.sqrt_nonneg _

    obtain ⟨G, hGJ, hGzero, hGpos⟩ := hsub (n + 2) (le_refl _)
    refine ⟨G, hGJ, fun i => ?_⟩
    split_ifs with hi
    · -- i = 0: show (G*D)(0,0) = 1 using unit norm + non-negativity
      subst hi

      have hOT : (G * D).val.transpose * (G * D).val = 1 :=
        mul_eq_one_comm.mp (G * D).prop.1
      have h00 := congr_fun (congr_fun hOT 0) 0
      simp only [Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply, ite_true] at h00
      rw [Fin.sum_univ_succ] at h00

      have hrest : ∀ k : Fin (n + 2),
          (G * D).val k.succ 0 * (G * D).val k.succ 0 = 0 := by
        intro k
        have h1 : (1 : ℕ) ≤ (k.succ : Fin (n + 3)).val := by simp [Fin.val_succ]
        have h2 : (k.succ : Fin (n + 3)).val ≤ n + 2 := by
          simp [Fin.val_succ]; exact Nat.lt_succ_iff.mp k.isLt
        simp [hGzero k.succ h1 h2]
      simp only [Finset.sum_eq_zero (fun k _ => hrest k), add_zero] at h00

      nlinarith [sq_nonneg ((G * D).val 0 0)]
    · -- i ≠ 0: entry (G*D)(i,0) = 0
      have h1 : (1 : ℕ) ≤ i.val := Nat.one_le_iff_ne_zero.mpr (Fin.val_ne_of_ne hi)
      have h2 : i.val ≤ n + 2 := by exact Nat.le_of_lt_succ i.isLt
      exact hGzero i h1 h2


/-- The actual coordinate Givens family generates the full special orthogonal group. -/
theorem eq_top_of_givens_mem {n : ℕ} (N : Subgroup (SpecialOrthogonalGroup n))
    (hN : ∀ (p q : Fin n) (hpq : p ≠ q) (θ : ℝ), givensRotationSO p q hpq θ ∈ N) :
    N = ⊤ := by
  apply Subgroup.eq_top_iff'.mpr
  exact mem_of_givens_mem n N hN

/-- In dimension six, a right-angle rotation moves the first axis to the second. -/
theorem quarter_turn_control :
    (givensRotationSO (0 : Fin 6) 1 (by decide) (Real.pi / 2)).val 1 0 = 1 ∧
      givensRotationSO (0 : Fin 6) 1 (by decide) (Real.pi / 2) ≠ 1 := by
  constructor
  · norm_num [givensRotationSO, givensRotation]
  · intro h
    have he := congrArg (fun A : SpecialOrthogonalGroup 6 => A.val 1 0) h
    norm_num [givensRotationSO, givensRotation] at he

example (N : Subgroup (SpecialOrthogonalGroup 0)) : N = ⊤ := by
  apply eq_top_of_givens_mem
  intro p
  exact Fin.elim0 p

assert_pure_kernel mem_of_givens_mem
assert_pure_kernel eq_top_of_givens_mem
assert_pure_kernel quarter_turn_control
#print axioms mem_of_givens_mem
#print axioms eq_top_of_givens_mem
#print axioms quarter_turn_control

end PhysProof.SpecialOrthogonalGivensGeneration
