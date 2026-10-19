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
    simpa only [hcn, one_pow, RCLike.ofReal_one] using RCLike.mul_conj (K := ℂ) c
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
  rw [Matrix.conjTranspose_smul, Matrix.smul_mul, Matrix.mul_smul, smul_smul,
    hcu, one_smul]
  rfl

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

#check unitary_conj_eq_specialUnitary_conj
#check mem_of_unitary_conj

assert_pure_kernel unitary_det_norm_one
assert_pure_kernel unitary_conj_eq_specialUnitary_conj
assert_pure_kernel mem_of_unitary_conj

end PhysProof.SpecialUnitaryDiagonalReduction
