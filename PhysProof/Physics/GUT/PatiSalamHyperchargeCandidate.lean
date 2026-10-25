import PhysProof.Physics.GUT.GUTEmbeddingKernelBoundary

/-!
# A separate Pati–Salam hypercharge candidate

The homomorphism `betaPlus` has factors `diag(a h, a⁻³)`, `g`, and
`diag(a³, a⁻³)`. These are the exponents in Baez–Huerta, §3.3 (arXiv:0904.1556,
PDF page 54), with the factors reordered to the repository's convention.
The original maps are unchanged. The results below concern actual matrix
kernels; they do not construct the Pati–Salam inclusion in Spin(10), a full
commuting square, or a fermion representation.
-/

noncomputable section

namespace PhysProof.PatiSalamHyperchargeCandidate

private def flipHypercharge : StandardModelGroup →* StandardModelGroup where
  toFun x := (x.1, x.2.1, x.2.2⁻¹)
  map_one' := by
    change (1, 1, (1 : Circle)⁻¹) = (1, 1, 1)
    rw [inv_one]
  map_mul' x y := by
    change (x.1 * y.1, x.2.1 * y.2.1, (x.2.2 * y.2.2)⁻¹) =
      (x.1 * y.1, x.2.1 * y.2.1, x.2.2⁻¹ * y.2.2⁻¹)
    rw [mul_inv]

/-- The separately named candidate with positive SU(4) color exponent. -/
def betaPlus : StandardModelGroup →* PatiSalamGroup where
  toFun x := ((inclSM_PS (flipHypercharge x)).1, x.2.1, (inclSM_PS x).2.2)
  map_one' := by simp only [map_one]; rfl
  map_mul' x y := by simp only [map_mul]; rfl

#check betaPlus

/-- Exact SU(4) block matrix, including the lepton exponent. -/
theorem betaPlus_SU4 (x : StandardModelGroup) : (betaPlus x).1.val =
    Matrix.reindex finSumFinEquiv finSumFinEquiv
      (Matrix.fromBlocks ((x.2.2 : ℂ) • x.1.val) 0 0
        ((x.2.2 : ℂ) ^ (-3 : ℤ) • (1 : Matrix (Fin 1) (Fin 1) ℂ))) := by
  change Matrix.reindex finSumFinEquiv finSumFinEquiv
    (Matrix.fromBlocks (((x.2.2⁻¹ : Circle) : ℂ) ^ (-1 : ℤ) • x.1.val) 0 0
      (((x.2.2⁻¹ : Circle) : ℂ) ^ (3 : ℤ) • (1 : Matrix (Fin 1) (Fin 1) ℂ))) = _
  simp only [Circle.coe_inv, inv_inv, inv_zpow, zpow_neg, zpow_one]

/-- The weak left factor is unchanged. -/
theorem betaPlus_SU2L (x : StandardModelGroup) : (betaPlus x).2.1 = x.2.1 := rfl

/-- The weak right diagonal has the ordered exponents `3, -3`. -/
theorem betaPlus_SU2R (x : StandardModelGroup) : (betaPlus x).2.2.val =
    Matrix.diagonal ![(x.2.2 : ℂ) ^ (3 : ℤ), (x.2.2 : ℂ) ^ (-3 : ℤ)] := rfl

private theorem block_scalar_iff {m n : ℕ}
    (A : Matrix (Fin m) (Fin m) ℂ) (D : Matrix (Fin n) (Fin n) ℂ) (c : ℂ) :
    Matrix.reindex finSumFinEquiv finSumFinEquiv (Matrix.fromBlocks A 0 0 D) =
      c • (1 : Matrix (Fin (m + n)) (Fin (m + n)) ℂ) ↔
      A = c • 1 ∧ D = c • 1 := by
  have hc : Matrix.reindex finSumFinEquiv finSumFinEquiv
      (Matrix.fromBlocks (c • (1 : Matrix (Fin m) (Fin m) ℂ)) 0 0
        (c • (1 : Matrix (Fin n) (Fin n) ℂ))) = c • 1 := by
    have hb := Matrix.fromBlocks_smul c (1 : Matrix (Fin m) (Fin m) ℂ)
      (0 : Matrix (Fin m) (Fin n) ℂ) (0 : Matrix (Fin n) (Fin m) ℂ) 1
    simp only [smul_zero, Matrix.fromBlocks_one] at hb
    rw [← hb]
    simp only [Matrix.reindex_apply, Matrix.submatrix_smul, Pi.smul_apply]
    rw [Matrix.submatrix_one_equiv]
  rw [← hc, Equiv.apply_eq_iff_eq, Matrix.fromBlocks_inj]
  simp

private theorem scalar_one_iff (a b : ℂ) :
    a • (1 : Matrix (Fin 1) (Fin 1) ℂ) = b • 1 ↔ a = b := by
  constructor
  · intro h
    simpa using congrArg (fun M : Matrix (Fin 1) (Fin 1) ℂ => M 0 0) h
  · rintro rfl; rfl

private theorem inclSM_one_iff (x : StandardModelGroup) : inclSM x = 1 ↔
    (x.2.2 : ℂ) ^ (-2 : ℤ) • x.1.val = 1 ∧
      (x.2.2 : ℂ) ^ (3 : ℤ) • x.2.1.val = 1 := by
  rw [Subtype.ext_iff]
  change Matrix.reindex finSumFinEquiv finSumFinEquiv
    (Matrix.fromBlocks ((x.2.2 : ℂ) ^ (-2 : ℤ) • x.1.val) 0 0
      ((x.2.2 : ℂ) ^ (3 : ℤ) • x.2.1.val)) = 1 ↔ _
  simpa using block_scalar_iff
    ((x.2.2 : ℂ) ^ (-2 : ℤ) • x.1.val)
    ((x.2.2 : ℂ) ^ (3 : ℤ) • x.2.1.val) 1

/-- The exact kernel of the candidate in the actual product group. -/
theorem betaPlus_eq_one_iff (x : StandardModelGroup) : betaPlus x = 1 ↔
    (x.2.2 : ℂ) ^ (3 : ℤ) = 1 ∧
      x.1.val = (x.2.2 : ℂ)⁻¹ • 1 ∧ x.2.1 = 1 := by
  constructor
  · intro h
    have h4 := congrArg (fun y : PatiSalamGroup => y.1.val) h
    change (betaPlus x).1.val = (1 : Matrix (Fin 4) (Fin 4) ℂ) at h4
    rw [betaPlus_SU4] at h4
    have hb := (block_scalar_iff _ _ 1).mp (by simpa using h4)
    have ha : (x.2.2 : ℂ) ^ (-3 : ℤ) = 1 :=
      (scalar_one_iff _ 1).mp (by simpa using hb.2)
    refine ⟨?_, ?_, congrArg (fun y : PatiSalamGroup => y.2.1) h⟩
    · exact inv_eq_one.mp (by simpa only [zpow_neg] using ha)
    · exact (eq_inv_smul_iff₀ (Circle.coe_ne_zero x.2.2)).mpr (by simpa using hb.1)
  · rintro ⟨ha, hh, hg⟩
    refine Prod.ext (Subtype.ext ?_) (Prod.ext hg (Subtype.ext ?_))
    · rw [betaPlus_SU4, hh, smul_smul, mul_inv_cancel₀ (Circle.coe_ne_zero x.2.2),
        zpow_neg, ha, inv_one, one_smul, one_smul, Matrix.fromBlocks_one]
      exact Matrix.submatrix_one_equiv finSumFinEquiv.symm
    · change (betaPlus x).2.2.val = (1 : Matrix (Fin 2) (Fin 2) ℂ)
      rw [betaPlus_SU2R, zpow_neg, ha, inv_one]
      ext i j
      fin_cases i <;> fin_cases j <;> simp [Matrix.diagonal]

private def minusIdentity (n : ℕ) : Matrix.specialUnitaryGroup (Fin (2 * n)) ℂ :=
  ⟨-1, by
    rw [Matrix.mem_specialUnitaryGroup_iff]
    constructor
    · rw [Matrix.mem_unitaryGroup_iff']
      change star (- (1 : Matrix (Fin (2*n)) (Fin (2*n)) ℂ)) * (-1) = 1
      rw [star_neg, star_one, neg_mul_neg, one_mul]
    · simp [Matrix.det_neg, pow_mul]⟩

/-- The diagonal sign subgroup generator in the unquotiented Pati–Salam carrier. -/
def diagonalSign : PatiSalamGroup := (minusIdentity 2, minusIdentity 1, minusIdentity 1)

theorem diagonalSign_sq : diagonalSign ^ 2 = 1 := by
  refine Prod.ext (Subtype.ext ?_) (Prod.ext (Subtype.ext ?_) (Subtype.ext ?_)) <;>
    change (-1 : Matrix _ _ ℂ) ^ 2 = 1 <;> simp

theorem diagonalSign_ne_one : diagonalSign ≠ 1 := by
  intro h
  have h00 := congrArg (fun y : PatiSalamGroup => y.2.1.val 0 0) h
  change (- (1 : Matrix (Fin 2) (Fin 2) ℂ)) 0 0 = (1 : Matrix (Fin 2) (Fin 2) ℂ) 0 0 at h00
  norm_num at h00

theorem mem_sign_iff (y : PatiSalamGroup) :
    y ∈ Subgroup.zpowers diagonalSign ↔ y = 1 ∨ y = diagonalSign := by
  classical
  have ho : orderOf diagonalSign = 2 :=
    orderOf_eq_prime_iff.mpr ⟨diagonalSign_sq, diagonalSign_ne_one⟩
  have hf : IsOfFinOrder diagonalSign :=
    isOfFinOrder_iff_pow_eq_one.mpr ⟨2, by decide, diagonalSign_sq⟩
  rw [hf.mem_zpowers_iff_mem_range_orderOf, ho]
  simp only [Finset.mem_image, Finset.mem_range]
  constructor
  · rintro ⟨k, hk, rfl⟩
    interval_cases k <;> simp
  · rintro (rfl | rfl)
    · exact ⟨0, by decide, pow_zero _⟩
    · exact ⟨1, by decide, pow_one _⟩

private theorem beta_scalar_of_inclSM_one (x : StandardModelGroup) (hx : inclSM x = 1) :
    ((x.2.2 : ℂ) ^ (3 : ℤ)) ^ 2 = 1 ∧
      (betaPlus x).1.val = (x.2.2 : ℂ) ^ (3 : ℤ) • 1 ∧
      (betaPlus x).2.1.val = (x.2.2 : ℂ) ^ (3 : ℤ) • 1 ∧
      (betaPlus x).2.2.val = (x.2.2 : ℂ) ^ (3 : ℤ) • 1 := by
  obtain ⟨hh, hg⟩ := (inclSM_one_iff x).mp hx
  have hc : ((x.2.2 : ℂ) ^ (3 : ℤ)) ^ 2 = 1 := by
    have hd := congrArg Matrix.det hg
    have hgdet : x.2.1.val.det = 1 := x.2.1.prop.2
    simpa only [Matrix.det_smul, Fintype.card_fin, hgdet, mul_one, Matrix.det_one] using hd
  have hi : ((x.2.2 : ℂ) ^ (3 : ℤ))⁻¹ = (x.2.2 : ℂ) ^ (3 : ℤ) := by
    rcases sq_eq_one_iff.mp hc with h | h <;> rw [h] <;> norm_num
  have hn : (x.2.2 : ℂ) ^ (-3 : ℤ) = (x.2.2 : ℂ) ^ (3 : ℤ) := by
    rw [zpow_neg, hi]
  have hh' : (x.2.2 : ℂ) • x.1.val = (x.2.2 : ℂ) ^ (3 : ℤ) • 1 := by
    have he := congrArg (fun M : Matrix (Fin 3) (Fin 3) ℂ =>
      (x.2.2 : ℂ) ^ (3 : ℤ) • M) hh
    simpa only [smul_smul, ← zpow_add₀ (Circle.coe_ne_zero x.2.2),
      show (3 : ℤ) + -2 = 1 from rfl, zpow_one] using he
  refine ⟨hc, ?_, ?_, ?_⟩
  · rw [betaPlus_SU4]
    exact (block_scalar_iff _ _ _).mpr ⟨hh', by rw [hn]⟩
  · change x.2.1.val = _
    rw [← hi]
    exact (eq_inv_smul_iff₀ (zpow_ne_zero _ (Circle.coe_ne_zero x.2.2))).mpr hg
  · rw [betaPlus_SU2R, hn]
    ext i j
    fin_cases i <;> fin_cases j <;> simp [Matrix.diagonal]

private theorem inclSM_one_of_beta_scalar (x : StandardModelGroup) (c : ℂ)
    (hc : c ^ 2 = 1) (h4 : (betaPlus x).1.val = c • 1)
    (hL : x.2.1.val = c • 1) : inclSM x = 1 := by
  rw [betaPlus_SU4] at h4
  obtain ⟨hh, ha⟩ := (block_scalar_iff _ _ c).mp h4
  have ha' : (x.2.2 : ℂ) ^ (-3 : ℤ) = c := (scalar_one_iff _ _).mp ha
  apply (inclSM_one_iff x).mpr
  constructor
  · calc
      (x.2.2 : ℂ) ^ (-2 : ℤ) • x.1.val =
          (x.2.2 : ℂ) ^ (-3 : ℤ) • ((x.2.2 : ℂ) • x.1.val) := by
        rw [smul_smul]
        congr 1
        calc
          (x.2.2 : ℂ) ^ (-2 : ℤ) = (x.2.2 : ℂ) ^ ((-3 : ℤ) + 1) := rfl
          _ = (x.2.2 : ℂ) ^ (-3 : ℤ) * (x.2.2 : ℂ) ^ (1 : ℤ) :=
            zpow_add₀ (Circle.coe_ne_zero x.2.2) _ _
          _ = (x.2.2 : ℂ) ^ (-3 : ℤ) * (x.2.2 : ℂ) := by rw [zpow_one]
      _ = 1 := by rw [hh, smul_smul, ha', ← sq, hc, one_smul]
  · rw [hL, smul_smul, ← ha', zpow_neg,
      mul_inv_cancel₀ (zpow_ne_zero _ (Circle.coe_ne_zero x.2.2)), one_smul]

/-- The exact preimage of the diagonal sign subgroup is the existing SU(5) kernel. -/
theorem betaPlus_mem_sign_iff (x : StandardModelGroup) :
    betaPlus x ∈ Subgroup.zpowers diagonalSign ↔ inclSM x = 1 := by
  rw [mem_sign_iff]
  constructor
  · rintro (h | h)
    · apply inclSM_one_of_beta_scalar x 1 (by norm_num)
      · rw [h]; change (1 : Matrix (Fin 4) (Fin 4) ℂ) = 1 • 1; simp
      · have he := congrArg (fun y : PatiSalamGroup => y.2.1.val) h
        change x.2.1.val = (1 : Matrix (Fin 2) (Fin 2) ℂ) at he
        simpa using he
    · apply inclSM_one_of_beta_scalar x (-1) (by norm_num)
      · rw [h]; change (- (1 : Matrix (Fin 4) (Fin 4) ℂ)) = (-1 : ℂ) • 1; simp
      · have he := congrArg (fun y : PatiSalamGroup => y.2.1.val) h
        change x.2.1.val = - (1 : Matrix (Fin 2) (Fin 2) ℂ) at he
        simpa using he
  · intro hx
    obtain ⟨hc, h4, hL, hR⟩ := beta_scalar_of_inclSM_one x hx
    rcases sq_eq_one_iff.mp hc with h | h
    · left
      refine Prod.ext (Subtype.ext ?_) (Prod.ext (Subtype.ext ?_) (Subtype.ext ?_))
      · change (betaPlus x).1.val = 1; simpa [h] using h4
      · change (betaPlus x).2.1.val = 1; simpa [h] using hL
      · change (betaPlus x).2.2.val = 1; simpa [h] using hR
    · right
      refine Prod.ext (Subtype.ext ?_) (Prod.ext (Subtype.ext ?_) (Subtype.ext ?_))
      · change (betaPlus x).1.val = -1; simpa [h] using h4
      · change (betaPlus x).2.1.val = -1; simpa [h] using hL
      · change (betaPlus x).2.2.val = -1; simpa [h] using hR

/-- Bundled subgroup equality, on the existing Standard Model carrier. -/
theorem sign_preimage_eq_SU5_kernel :
    (Subgroup.zpowers diagonalSign).comap betaPlus = inclSM.ker := by
  ext x
  exact betaPlus_mem_sign_iff x

/-- The old mismatch is no longer killed by the candidate. -/
theorem old_mismatch_not_one :
    betaPlus GUTEmbeddingKernelBoundary.kernelMismatch ≠ 1 := by
  intro h
  exact GUTEmbeddingKernelBoundary.mismatch_not_one_SU5
    ((betaPlus_mem_sign_iff _).mp (by rw [h]; exact Subgroup.one_mem _))

/-- Direct comparison control: the old and candidate maps differ on the fixed witness. -/
theorem candidate_differs_from_original : betaPlus ≠ inclSM_PS := by
  intro h
  exact old_mismatch_not_one (by rw [h, GUTEmbeddingKernelBoundary.mismatch_maps_to_one_PS])

/-- The existing positive-phase SM kernel generator maps to the diagonal sign. -/
theorem sm_generator_maps_to_sign : betaPlus smKernelGenerator = diagonalSign := by
  have hm := (mem_sign_iff _).mp
    ((betaPlus_mem_sign_iff _).mpr inclSM_smKernelGenerator_eq_one)
  rcases hm with h | h
  · have h00 := congrArg (fun y : PatiSalamGroup => y.2.1.val 0 0) h
    change (- (1 : Matrix (Fin 2) (Fin 2) ℂ)) 0 0 = (1 : Matrix (Fin 2) (Fin 2) ℂ) 0 0 at h00
    norm_num at h00
  · exact h

/-- Its square, in the genuine product carrier, lies in the candidate kernel. -/
theorem sm_generator_square_maps_to_one : betaPlus (smKernelGenerator ^ 2) = 1 := by
  rw [map_pow, sm_generator_maps_to_sign, diagonalSign_sq]

assert_pure_kernel betaPlus
assert_pure_kernel betaPlus_SU4
assert_pure_kernel betaPlus_SU2L
assert_pure_kernel betaPlus_SU2R
assert_pure_kernel betaPlus_eq_one_iff
assert_pure_kernel diagonalSign
assert_pure_kernel diagonalSign_sq
assert_pure_kernel diagonalSign_ne_one
assert_pure_kernel mem_sign_iff
assert_pure_kernel betaPlus_mem_sign_iff
assert_pure_kernel sign_preimage_eq_SU5_kernel
assert_pure_kernel old_mismatch_not_one
assert_pure_kernel candidate_differs_from_original
assert_pure_kernel sm_generator_maps_to_sign
assert_pure_kernel sm_generator_square_maps_to_one

#print axioms betaPlus_eq_one_iff
#print axioms sign_preimage_eq_SU5_kernel
#print axioms old_mismatch_not_one
#print axioms sm_generator_maps_to_sign

end PhysProof.PatiSalamHyperchargeCandidate
