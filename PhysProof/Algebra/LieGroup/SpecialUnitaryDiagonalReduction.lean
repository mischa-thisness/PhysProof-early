import PhysProof.Algebra.LieGroup.MatrixLieGroup
import PhysProof.Util.AssertPureKernel

/-!
# Diagonal reduction for normal subgroups of SU(n)

A scalar nth-root corrects the determinant of any unitary conjugator without
changing its conjugation action. Consequently a normal subgroup of SU(n) is
also invariant under conjugation by U(n). The spectral theorem then supplies a
diagonal element whenever the subgroup contains a noncentral element.
-/

namespace PhysProof.SpecialUnitaryDiagonalReduction

open Matrix

abbrev SU (n : ℕ) := SpecialUnitaryGroup n

theorem unitary_det_norm_one {n : ℕ} (V : Matrix.unitaryGroup (Fin n) ℂ) :
    ‖V.val.det‖ = 1 := by
  have hd := congrArg Matrix.det (Unitary.coe_mul_star_self V)
  have hp : ‖V.val.det‖ ^ 2 = 1 := by
    have h := congrArg norm hd
    simpa [Matrix.det_mul, Matrix.star_eq_conjTranspose, Matrix.det_conjTranspose,
      norm_mul, norm_star, pow_two] using h
  nlinarith [norm_nonneg V.val.det]

/-- Every unitary conjugation is implemented by a determinant-one conjugator. -/
theorem unitary_conj_eq_specialUnitary_conj {n : ℕ} (hn : 0 < n)
    (V : Matrix.unitaryGroup (Fin n) ℂ) :
    ∃ W : SU n, ∀ A : Matrix (Fin n) (Fin n) ℂ,
      V.val * A * star V.val = W.val * A * W.val.conjTranspose := by
  obtain ⟨c, hc⟩ := IsAlgClosed.exists_pow_nat_eq (V.val.det)⁻¹ hn
  have hcn : ‖c‖ = 1 := by
    apply (pow_left_inj₀ (norm_nonneg c) (by norm_num : (0 : ℝ) ≤ 1)
      (Nat.ne_of_gt hn)).mp
    rw [← norm_pow, hc, norm_inv, unitary_det_norm_one, inv_one, one_pow]
  have hcu : c * star c = 1 := by
    simpa only [starRingEnd_apply, hcn, one_pow, RCLike.ofReal_one] using RCLike.mul_conj (K := ℂ) c
  have hVd : V.val.det ≠ 0 := by
    intro h
    have := unitary_det_norm_one V
    simp [h] at this
  let W : SU n := ⟨c • V.val, by
    constructor
    · rw [Matrix.conjTranspose_smul, Matrix.smul_mul, Matrix.mul_smul, smul_smul,
        hcu, one_smul]
      exact Unitary.coe_mul_star_self V
    · rw [Matrix.det_smul, Fintype.card_fin, hc, inv_mul_cancel₀ hVd]⟩
  refine ⟨W, ?_⟩
  intro A
  change V.val * A * star V.val = (c • V.val) * A * (c • V.val).conjTranspose
  simp only [Matrix.conjTranspose_smul, Matrix.smul_mul, Matrix.mul_smul, smul_smul,
    mul_comm (star c) c, hcu, one_smul, Matrix.star_eq_conjTranspose]

/-- Normality in SU(n) already gives invariance under every unitary conjugation. -/
theorem mem_of_unitary_conj {n : ℕ} (hn : 0 < n) (N : Subgroup (SU n)) [N.Normal]
    (V : Matrix.unitaryGroup (Fin n) ℂ) (A B : SU n) (hA : A ∈ N)
    (hB : B.val = V.val * A.val * star V.val) : B ∈ N := by
  obtain ⟨W, hW⟩ := unitary_conj_eq_specialUnitary_conj hn V
  have he : B = W * A * W⁻¹ := by
    apply Subtype.ext
    change B.val = W.val * A.val * W.val.conjTranspose
    exact hB.trans (hW A.val)
  rw [he]
  exact Subgroup.Normal.conj_mem inferInstance A hA W

/-- A noncentral normal subgroup contains a diagonal matrix with two distinct
entries. The diagonalization is performed inside the same subgroup. -/
theorem exists_diagonal_mem_of_noncentral {n : ℕ} (hn : 0 < n)
    (N : Subgroup (SU n)) [N.Normal] (hN : ¬N ≤ Subgroup.center (SU n)) :
    ∃ D : SU n, D ∈ N ∧ ∃ f : Fin n → ℂ,
      D.val = Matrix.diagonal f ∧ ∃ i j, f i ≠ f j := by
  classical
  obtain ⟨A, hAN, hAc⟩ := Set.not_subset.mp hN
  let U : Matrix.unitaryGroup (Fin n) ℂ :=
    ⟨A.val, Matrix.mem_unitaryGroup_iff.mpr A.prop.1⟩
  obtain ⟨V, f, hf, hAf⟩ := SpecialUnitaryGroup.unitary_diag n U
  obtain ⟨W, hW⟩ := unitary_conj_eq_specialUnitary_conj hn V
  have hAW : A.val = W.val * Matrix.diagonal f * W.val.conjTranspose :=
    hAf.trans (hW (Matrix.diagonal f))
  let D : SU n := W⁻¹ * A * W
  have hDN : D ∈ N := Subgroup.Normal.conj_mem' inferInstance A hAN W
  have hD : D.val = Matrix.diagonal f := by
    change W.val.conjTranspose * A.val * W.val = _
    rw [hAW]
    have hleft : W.val.conjTranspose * W.val = 1 := mul_eq_one_comm.mp W.prop.1
    calc
      W.val.conjTranspose * (W.val * Matrix.diagonal f * W.val.conjTranspose) * W.val =
          (W.val.conjTranspose * W.val) * Matrix.diagonal f *
            (W.val.conjTranspose * W.val) := by noncomm_ring
      _ = Matrix.diagonal f := by rw [hleft]; simp
  refine ⟨D, hDN, f, hD, ?_⟩
  by_contra hall
  push Not at hall
  have hDc : D ∈ Subgroup.center (SU n) := by
    apply Subgroup.mem_center_iff.mpr
    intro B
    apply Subtype.ext
    change B.val * D.val = D.val * B.val
    rw [hD]
    ext i j
    simp only [Matrix.mul_diagonal, Matrix.diagonal_mul]
    rw [hall j i]
    exact mul_comm _ _
  apply hAc
  change A ∈ Subgroup.center (SU n)
  have h := Subgroup.Normal.conj_mem
    (inferInstance : (Subgroup.center (SU n)).Normal) D hDc W
  simpa only [D, mul_assoc, mul_inv_cancel_left, mul_inv_cancel, mul_one] using h

/-- Spectral diagonalization with the diagonal itself in SU(n). -/
theorem exists_diagonalization {n : ℕ} (hn : 0 < n) (A : SU n) :
    ∃ V : Matrix.unitaryGroup (Fin n) ℂ, ∃ D : SU n, ∃ f : Fin n → ℂ,
      (∀ i, ‖f i‖ = 1) ∧ D.val = Matrix.diagonal f ∧
        A.val = V.val * D.val * star V.val := by
  let U : Matrix.unitaryGroup (Fin n) ℂ :=
    ⟨A.val, Matrix.mem_unitaryGroup_iff.mpr A.prop.1⟩
  obtain ⟨V, f, hf, hAf⟩ := SpecialUnitaryGroup.unitary_diag n U
  obtain ⟨W, hW⟩ := unitary_conj_eq_specialUnitary_conj hn V
  have hAW : A.val = W.val * Matrix.diagonal f * W.val.conjTranspose :=
    hAf.trans (hW (Matrix.diagonal f))
  let D : SU n := W⁻¹ * A * W
  have hD : D.val = Matrix.diagonal f := by
    change W.val.conjTranspose * A.val * W.val = _
    rw [hAW]
    have hleft : W.val.conjTranspose * W.val = 1 := mul_eq_one_comm.mp W.prop.1
    calc
      W.val.conjTranspose * (W.val * Matrix.diagonal f * W.val.conjTranspose) * W.val =
          (W.val.conjTranspose * W.val) * Matrix.diagonal f *
            (W.val.conjTranspose * W.val) := by noncomm_ring
      _ = Matrix.diagonal f := by rw [hleft]; simp
  exact ⟨V, D, f, hf, hD, hD ▸ hAf⟩

/-- Determinant one gives exactly the finite product constraint on a diagonal. -/
theorem diagonal_det_prod {n : ℕ} (D : SU n) (f : Fin n → ℂ)
    (hD : D.val = Matrix.diagonal f) : ∏ i, f i = 1 := by
  have h := D.prop.2
  rw [hD, Matrix.det_diagonal] at h
  exact h

#check unitary_conj_eq_specialUnitary_conj
#check mem_of_unitary_conj

example (A : SU 3) :
    ∃ V : Matrix.unitaryGroup (Fin 3) ℂ, ∃ D : SU 3, ∃ f : Fin 3 → ℂ,
      (∀ i, ‖f i‖ = 1) ∧ D.val = Matrix.diagonal f ∧
        A.val = V.val * D.val * star V.val := exists_diagonalization (by decide) A

assert_pure_kernel unitary_det_norm_one
assert_pure_kernel unitary_conj_eq_specialUnitary_conj
assert_pure_kernel mem_of_unitary_conj
assert_pure_kernel exists_diagonal_mem_of_noncentral
assert_pure_kernel exists_diagonalization
assert_pure_kernel diagonal_det_prod

end PhysProof.SpecialUnitaryDiagonalReduction
