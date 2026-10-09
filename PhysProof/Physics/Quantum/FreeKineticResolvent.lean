import PhysProof.Physics.Quantum.KineticMultiplierCore
import PhysProof.Analysis.UnboundedOperator.ConjugateBoundedRange

/-!
# Positive real resolvents of free kinetic energy

For every positive `a`, the reciprocal of `a + 2 π² ‖p‖²` is bounded by
`a⁻¹`. Fourier conjugation gives a bounded right inverse of `freeKinetic + a`,
including explicit membership in the maximal kinetic domain.

PLAIN: Adding a positive offset makes division by kinetic energy safe even
at zero momentum. Increasing the offset uniformly shrinks this inverse.
PLG confidence: 95 — this inverse concerns the free operator, before the potential.
-/
noncomputable section
namespace PhysProof.HydrogenForm
open MeasureTheory CoulombAtom

def shiftedKineticInverseSymbol (a : ℝ) (p : Space) : ℂ :=
  ((a + 2 * Real.pi ^ 2 * ‖p‖ ^ 2 : ℝ)⁻¹ : ℝ)

theorem shiftedKineticInverseSymbol_measurable (a : ℝ) :
    Measurable (shiftedKineticInverseSymbol a) := by
  unfold shiftedKineticInverseSymbol
  fun_prop

theorem shiftedKineticInverseSymbol_norm_le (a : ℝ) (ha : 0 < a) (p : Space) :
    ‖shiftedKineticInverseSymbol a p‖ ≤ a⁻¹ := by
  unfold shiftedKineticInverseSymbol
  rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (by positivity)]
  exact (inv_le_inv₀ (by positivity) ha).mpr (le_add_of_nonneg_right (by positivity))

theorem shiftedKineticInverseSymbol_cancel (a : ℝ) (ha : 0 < a) (p : Space) :
    ((a : ℂ) + kineticSymbol p) * shiftedKineticInverseSymbol a p = 1 := by
  have hp : (a + 2 * Real.pi ^ 2 * ‖p‖ ^ 2 : ℝ) ≠ 0 := by positivity
  have hc : ((a + 2 * Real.pi ^ 2 * ‖p‖ ^ 2 : ℝ) : ℂ) ≠ 0 := by exact_mod_cast hp
  change ((a : ℂ) + ((2 * Real.pi ^ 2 * ‖p‖ ^ 2 : ℝ) : ℂ)) *
    (((a + 2 * Real.pi ^ 2 * ‖p‖ ^ 2 : ℝ)⁻¹ : ℝ) : ℂ) = 1
  rw [Complex.ofReal_inv, ← Complex.ofReal_add]
  exact mul_inv_cancel₀ hc

/-- At zero shift and zero momentum the cancellation law fails.
This is a direct computation from the symbol definitions (a tautology of
construction), used only to show why the positive-shift hypothesis matters. -/
theorem shiftedKineticInverse_zero_shift_control :
    ((0 : ℂ) + kineticSymbol 0) * shiftedKineticInverseSymbol 0 0 ≠ 1 := by
  simp [kineticSymbol, shiftedKineticInverseSymbol]

def shiftedKineticInverse (a : ℝ) (ha : 0 < a) :
    CoulombHilbert →L[ℂ] CoulombHilbert :=
  UnboundedOperator.mulL2 (shiftedKineticInverseSymbol_measurable a)
    (Filter.Eventually.of_forall (shiftedKineticInverseSymbol_norm_le a ha))
    (by positivity)

theorem shiftedKineticInverse_norm_le (a : ℝ) (ha : 0 < a) (g : CoulombHilbert) :
    ‖shiftedKineticInverse a ha g‖ ≤ a⁻¹ * ‖g‖ := by
  exact ((shiftedKineticInverse a ha).le_opNorm g).trans
    (mul_le_mul_of_nonneg_right (UnboundedOperator.mulL2_norm_le _ _ _) (norm_nonneg g))

theorem shiftedKineticInverse_action_ae (a : ℝ) (ha : 0 < a) (g : CoulombHilbert) :
    (fun p => kineticSymbol p * (shiftedKineticInverse a ha g : Space → ℂ) p) =ᵐ[volume]
      (g - (a : ℂ) • shiftedKineticInverse a ha g : CoulombHilbert) := by
  filter_upwards [UnboundedOperator.mulL2_coeFn
    (shiftedKineticInverseSymbol_measurable a)
    (Filter.Eventually.of_forall (shiftedKineticInverseSymbol_norm_le a ha))
    (by positivity) g,
    Lp.coeFn_sub g ((a : ℂ) • shiftedKineticInverse a ha g),
    Lp.coeFn_smul (a : ℂ) (shiftedKineticInverse a ha g)] with p hb hs hc
  change (shiftedKineticInverse a ha g : Space → ℂ) p =
    shiftedKineticInverseSymbol a p * (g : Space → ℂ) p at hb
  rw [hs, Pi.sub_apply, hc, Pi.smul_apply, smul_eq_mul, hb]
  have hi := congrArg (fun z : ℂ => z * (g : Space → ℂ) p)
    (shiftedKineticInverseSymbol_cancel a ha p)
  linear_combination hi

theorem shiftedKineticInverse_mem_domain (a : ℝ) (ha : 0 < a) (g : CoulombHilbert) :
    shiftedKineticInverse a ha g ∈ kineticMultiplier.domain := by
  exact (memLp_congr_ae (shiftedKineticInverse_action_ae a ha g)).mpr (Lp.memLp _)

theorem shiftedKineticInverse_action (a : ℝ) (ha : 0 < a) (g : CoulombHilbert) :
    kineticMultiplier.toFun
      ⟨shiftedKineticInverse a ha g, shiftedKineticInverse_mem_domain a ha g⟩ =
        g - (a : ℂ) • shiftedKineticInverse a ha g := by
  apply Lp.ext
  exact (UnboundedOperator.unbdMulOp_coeFn
    ⟨shiftedKineticInverse a ha g, shiftedKineticInverse_mem_domain a ha g⟩).trans
      (shiftedKineticInverse_action_ae a ha g)

def freeKineticResolvent (a : ℝ) (ha : 0 < a) :
    CoulombHilbert →L[ℂ] CoulombHilbert :=
  UnboundedOperator.conjugateBoundedMap (Lp.fourierTransformₗᵢ Space ℂ)
    (shiftedKineticInverse a ha)

theorem freeKineticResolvent_fourier (a : ℝ) (ha : 0 < a) (g : CoulombHilbert) :
    (Lp.fourierTransformₗᵢ Space ℂ) (freeKineticResolvent a ha g) =
      shiftedKineticInverse a ha ((Lp.fourierTransformₗᵢ Space ℂ) g) := by
  exact (Lp.fourierTransformₗᵢ Space ℂ).apply_symm_apply _

theorem freeKineticResolvent_norm_le (a : ℝ) (ha : 0 < a) (g : CoulombHilbert) :
    ‖freeKineticResolvent a ha g‖ ≤ a⁻¹ * ‖g‖ := by
  change ‖(Lp.fourierTransformₗᵢ Space ℂ).symm
    (shiftedKineticInverse a ha ((Lp.fourierTransformₗᵢ Space ℂ) g))‖ ≤ _
  rw [LinearIsometryEquiv.norm_map]
  simpa only [LinearIsometryEquiv.norm_map] using
    shiftedKineticInverse_norm_le a ha ((Lp.fourierTransformₗᵢ Space ℂ) g)

theorem freeKineticResolvent_mem_domain (a : ℝ) (ha : 0 < a) (g : CoulombHilbert) :
    freeKineticResolvent a ha g ∈ freeKinetic.domain := by
  exact UnboundedOperator.conjugateBoundedMap_mem_domain
    (Lp.fourierTransformₗᵢ Space ℂ) kineticMultiplier
    (shiftedKineticInverse a ha) (shiftedKineticInverse_mem_domain a ha) g

theorem freeKineticResolvent_action (a : ℝ) (ha : 0 < a) (g : CoulombHilbert) :
    freeKinetic.toFun
      ⟨freeKineticResolvent a ha g, freeKineticResolvent_mem_domain a ha g⟩ =
        g - (a : ℂ) • freeKineticResolvent a ha g := by
  exact UnboundedOperator.conjugateBoundedMap_action
    (Lp.fourierTransformₗᵢ Space ℂ) kineticMultiplier
    (shiftedKineticInverse a ha) (shiftedKineticInverse_mem_domain a ha) (a : ℂ)
    (shiftedKineticInverse_action a ha) g

#check freeKineticResolvent_action
example (g : CoulombHilbert) : ‖freeKineticResolvent 1 (by norm_num) g‖ ≤ ‖g‖ := by
  simpa using freeKineticResolvent_norm_le 1 (by norm_num) g
assert_pure_kernel shiftedKineticInverseSymbol_measurable
assert_pure_kernel shiftedKineticInverseSymbol_norm_le
assert_pure_kernel shiftedKineticInverseSymbol_cancel
assert_pure_kernel shiftedKineticInverse_zero_shift_control
assert_pure_kernel shiftedKineticInverse_norm_le
assert_pure_kernel shiftedKineticInverse_action_ae
assert_pure_kernel shiftedKineticInverse_mem_domain
assert_pure_kernel shiftedKineticInverse_action
assert_pure_kernel freeKineticResolvent_fourier
assert_pure_kernel freeKineticResolvent_norm_le
assert_pure_kernel freeKineticResolvent_mem_domain
assert_pure_kernel freeKineticResolvent_action
end PhysProof.HydrogenForm
