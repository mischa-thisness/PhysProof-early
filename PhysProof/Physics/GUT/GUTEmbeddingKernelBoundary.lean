import PhysProof.Physics.GUT.GeorgiGlashow
import PhysProof.Physics.GUT.PatiSalam
import PhysProof.Algebra.LieGroup.EuclideanSpin
import PhysProof.Util.AssertPureKernel

/-!
# The existing Standard Model maps have incompatible kernels

The concrete element `(ω I₃, I₂, ω)`, where `ω = exp(2πi/3)`, maps to
the identity under `inclSM_PS` but not under `inclSM`. Consequently these
two fixed maps admit no commuting square whose SU(5) leg is injective,
regardless of the target group or the Pati–Salam leg.

This is a boundary on strengthening the retained GUT inclusions. It does
not refute the current bare-hom axioms, which allow noninjective maps.
Neither `Spin10Model` nor its commuting-square axiom is imported here.
All named results have standard-only proof dependencies. The existing
maps and their hypercharge conventions are preserved exactly.
-/

noncomputable section

namespace PhysProof.GUTEmbeddingKernelBoundary

/-- The primitive cube root used in the concrete kernel mismatch. -/
def phase : ℂ := Complex.exp (2 * Real.pi * Complex.I / 3)

private theorem phase_primitive : IsPrimitiveRoot phase 3 := by
  simpa [phase] using Complex.isPrimitiveRoot_exp 3 (by decide)

private theorem phase_cube : phase ^ 3 = 1 := phase_primitive.pow_eq_one

private theorem phase_ne_one : phase ≠ 1 := phase_primitive.ne_one (by decide)

private theorem phase_norm : ‖phase‖ = 1 := phase_primitive.norm'_eq_one (by decide)

private theorem phase_ne_zero : phase ≠ 0 := by
  exact norm_ne_zero_iff.mp (by rw [phase_norm]; norm_num)

/-- The same phase as an actual element of the existing hypercharge circle. -/
def phaseCircle : Circle := ⟨phase, mem_sphere_zero_iff_norm.mpr phase_norm⟩

/-- The scalar SU(3) matrix with all three diagonal entries equal to `ω`. -/
def phaseSU3 : Matrix.specialUnitaryGroup (Fin 3) ℂ :=
  ⟨phase • 1, by
    rw [Matrix.mem_specialUnitaryGroup_iff]
    constructor
    · rw [Matrix.mem_unitaryGroup_iff']
      simp only [star_smul, star_one, smul_mul_smul_comm, mul_one]
      have hs : star phase * phase = 1 := by
        rw [Complex.star_def, Complex.conj_mul', phase_norm]
        norm_num
      rw [hs, one_smul]
    · simp [phase_cube]⟩

/-- This actual element is killed by the Pati–Salam map but survives in SU(5). -/
def kernelMismatch : StandardModelGroup := (phaseSU3, 1, phaseCircle)

#check kernelMismatch

private theorem phase_zpow_three : phase ^ (3 : ℤ) = 1 := by
  simpa using phase_cube

private theorem phase_zpow_neg_two_mul : phase ^ (-2 : ℤ) * phase = phase⁻¹ := by
  calc
    phase ^ (-2 : ℤ) * phase = phase ^ (-2 : ℤ) * phase ^ (1 : ℤ) := by simp
    _ = phase ^ (-1 : ℤ) := by rw [← zpow_add₀ phase_ne_zero]; norm_num
    _ = phase⁻¹ := by simp

/-- Exact evaluation of the existing SM → Pati–Salam definition on the witness. -/
theorem mismatch_maps_to_one_PS : inclSM_PS kernelMismatch = 1 := by
  refine Prod.ext ?_ (Prod.ext rfl ?_)
  · apply Subtype.ext
    change Matrix.reindex finSumFinEquiv finSumFinEquiv
      (Matrix.fromBlocks (phase ^ (-1 : ℤ) • (phase • (1 : Matrix (Fin 3) (Fin 3) ℂ)))
        0 0 (phase ^ (3 : ℤ) • (1 : Matrix (Fin 1) (Fin 1) ℂ))) = 1
    rw [smul_smul, zpow_neg_one, inv_mul_cancel₀ phase_ne_zero,
      phase_zpow_three, one_smul, one_smul, Matrix.fromBlocks_one]
    exact Matrix.submatrix_one_equiv finSumFinEquiv.symm
  · apply Subtype.ext
    change Matrix.diagonal ![phase ^ (3 : ℤ), phase ^ (-3 : ℤ)] =
      (1 : Matrix (Fin 2) (Fin 2) ℂ)
    have hn : phase ^ (-3 : ℤ) = 1 := by rw [zpow_neg, phase_zpow_three, inv_one]
    ext i j
    fin_cases i <;> fin_cases j <;> simp [phase_cube, phase_zpow_three, hn, Matrix.diagonal]

/-- Exact SU(5) image: a nonidentity scalar color block and the identity weak block. -/
theorem mismatch_SU5_matrix : (inclSM kernelMismatch).val =
    Matrix.reindex finSumFinEquiv finSumFinEquiv
      (Matrix.fromBlocks (phase⁻¹ • (1 : Matrix (Fin 3) (Fin 3) ℂ))
        0 0 (1 : Matrix (Fin 2) (Fin 2) ℂ)) := by
  change Matrix.reindex finSumFinEquiv finSumFinEquiv
    (Matrix.fromBlocks (phase ^ (-2 : ℤ) • (phase • (1 : Matrix (Fin 3) (Fin 3) ℂ)))
      0 0 (phase ^ (3 : ℤ) • (1 : Matrix (Fin 2) (Fin 2) ℂ))) = _
  rw [smul_smul, phase_zpow_neg_two_mul, phase_zpow_three, one_smul]

/-- The SU(5) map does not kill the same witness. -/
theorem mismatch_not_one_SU5 : inclSM kernelMismatch ≠ 1 := by
  intro h
  have hm := congrArg (fun U : SU5 => U.val) h
  change (inclSM kernelMismatch).val = (1 : Matrix (Fin 5) (Fin 5) ℂ) at hm
  rw [mismatch_SU5_matrix] at hm
  have h00 := congrArg (fun M : Matrix (Fin 5) (Fin 5) ℂ =>
    M (finSumFinEquiv (Sum.inl 0 : Fin 3 ⊕ Fin 2))
      (finSumFinEquiv (Sum.inl 0 : Fin 3 ⊕ Fin 2))) hm
  have hi : phase⁻¹ = 1 := by
    simpa [Matrix.reindex_apply, Matrix.submatrix_apply] using h00
  exact phase_ne_one (inv_eq_one.mp hi)

/-- Nonvacuity: the witness is not the identity of the actual Standard Model product. -/
theorem mismatch_ne_one : kernelMismatch ≠ 1 := by
  intro h
  exact mismatch_not_one_SU5 (by rw [h, map_one])

/-- The necessary kernel containment for such a commuting square actually fails. -/
theorem kernel_not_contained : ¬ inclSM_PS.ker ≤ inclSM.ker := by
  intro h
  exact mismatch_not_one_SU5
    (h (show kernelMismatch ∈ inclSM_PS.ker from mismatch_maps_to_one_PS))

/-- No target group can complete the current square with an injective SU(5) leg. -/
theorem no_injective_commuting_square {G : Type*} [Group G]
    (f : SU5 →* G) (hf : Function.Injective f) (g : PatiSalamGroup →* G) :
    f.comp inclSM ≠ g.comp inclSM_PS := by
  intro h
  have hx := DFunLike.congr_fun h kernelMismatch
  have he : f (inclSM kernelMismatch) = f 1 := by
    simpa only [MonoidHom.comp_apply, mismatch_maps_to_one_PS, map_one] using hx
  exact mismatch_not_one_SU5 (hf he)

/-- The obstruction applies to the genuine Clifford Spin(10) carrier. -/
theorem no_spin10_injective_square
    (f : SU5 →* EuclideanSpin.Spin 10) (hf : Function.Injective f)
    (g : PatiSalamGroup →* EuclideanSpin.Spin 10) :
    f.comp inclSM ≠ g.comp inclSM_PS :=
  no_injective_commuting_square f hf g

/-- Control with an explicit injective leg: the identity map of native SU(5). -/
theorem identity_leg_control :
    (MonoidHom.id SU5).comp inclSM ≠ (1 : PatiSalamGroup →* SU5).comp inclSM_PS :=
  no_injective_commuting_square _ Function.injective_id _

/-- Bare homomorphisms still allow the trivial square; injectivity is essential. -/
theorem trivial_square_control {G : Type*} [Group G] :
    (1 : SU5 →* G).comp inclSM = (1 : PatiSalamGroup →* G).comp inclSM_PS := by
  ext x
  rfl

assert_pure_kernel kernelMismatch
assert_pure_kernel mismatch_maps_to_one_PS
assert_pure_kernel mismatch_SU5_matrix
assert_pure_kernel mismatch_not_one_SU5
assert_pure_kernel mismatch_ne_one
assert_pure_kernel kernel_not_contained
assert_pure_kernel no_injective_commuting_square
assert_pure_kernel no_spin10_injective_square
assert_pure_kernel identity_leg_control
assert_pure_kernel trivial_square_control

#print axioms mismatch_maps_to_one_PS
#print axioms mismatch_not_one_SU5
#print axioms no_injective_commuting_square
#print axioms no_spin10_injective_square

end PhysProof.GUTEmbeddingKernelBoundary
