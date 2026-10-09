import PhysProof.Physics.Quantum.FreeKineticResolvent
import PhysProof.Physics.Quantum.CoulombGraphExtension
import PhysProof.Analysis.UnboundedOperator.RealResolventCriterion
import Mathlib.Analysis.SpecificLimits.Normed

/-!
# A real resolvent for the concrete Coulomb operator

The positive free resolvent maps continuously into the full kinetic graph.
For the explicit shift `1 + 32 Z²`, the potential composed with this map has
norm at most `3/4`. The Neumann inverse then solves every shifted Coulomb
equation. Symmetry and the real-shift criterion give self-adjointness.

PLAIN: The free equation is solved first. At a sufficiently large offset,
the potential is a small correction, and a convergent geometric inverse
solves the corrected equation on the same domain.
PLG confidence: 93 — smallness is measured after the inverse, not for the raw potential.
-/
noncomputable section
namespace PhysProof.HydrogenForm
open MeasureTheory CoulombAtom
set_option backward.isDefEq.respectTransparency false

def freeGraphResolvent (a : ℝ) (ha : 0 < a) :
    CoulombHilbert →L[ℂ] freeKinetic.graph :=
  ((freeKineticResolvent a ha).prod
    (ContinuousLinearMap.id ℂ CoulombHilbert - (a : ℂ) • freeKineticResolvent a ha)).codRestrict
      freeKinetic.graph (fun g =>
        ⟨⟨freeKineticResolvent a ha g, freeKineticResolvent_mem_domain a ha g⟩,
          Prod.ext rfl (freeKineticResolvent_action a ha g)⟩)

theorem freeGraphResolvent_fst_bound (a : ℝ) (ha : 0 < a) (g : CoulombHilbert) :
    ‖(freeGraphResolvent a ha g).val.1‖ ≤ a⁻¹ * ‖g‖ :=
  freeKineticResolvent_norm_le a ha g

theorem freeGraphResolvent_snd_bound (a : ℝ) (ha : 0 < a) (g : CoulombHilbert) :
    ‖(freeGraphResolvent a ha g).val.2‖ ≤ 2 * ‖g‖ := by
  change ‖g - (a : ℂ) • freeKineticResolvent a ha g‖ ≤ _
  have hb := mul_le_mul_of_nonneg_left (freeKineticResolvent_norm_le a ha g) ha.le
  have hn : ‖(a : ℂ)‖ = a := by
    rw [Complex.norm_real, Real.norm_eq_abs, abs_of_pos ha]
  calc
    _ ≤ ‖g‖ + ‖(a : ℂ) • freeKineticResolvent a ha g‖ := norm_sub_le _ _
    _ = ‖g‖ + a * ‖freeKineticResolvent a ha g‖ := by rw [norm_smul, hn]
    _ ≤ ‖g‖ + a * (a⁻¹ * ‖g‖) := add_le_add le_rfl hb
    _ = 2 * ‖g‖ := by rw [← mul_assoc, mul_inv_cancel₀ ha.ne', one_mul]; ring

def coulombShift (Z : ℝ) : ℝ := 1 + 32 * Z ^ 2

theorem coulombShift_pos (Z : ℝ) : 0 < coulombShift Z := by
  unfold coulombShift
  positivity

def coulombResolventCorrection (Z : ℝ) : CoulombHilbert →L[ℂ] CoulombHilbert :=
  (coulombPotentialGraph Z).comp (freeGraphResolvent (coulombShift Z) (coulombShift_pos Z))

theorem coulombResolventCorrection_bound (Z : ℝ) (g : CoulombHilbert) :
    ‖coulombResolventCorrection Z g‖ ≤ (3 / 4 : ℝ) * ‖g‖ := by
  have hp := coulombPotentialGraph_relative_bound Z (1 / 4) (by norm_num)
    (freeGraphResolvent (coulombShift Z) (coulombShift_pos Z) g)
  have hf := freeGraphResolvent_fst_bound (coulombShift Z) (coulombShift_pos Z) g
  have hs := freeGraphResolvent_snd_bound (coulombShift Z) (coulombShift_pos Z) g
  have hc : 8 * Z ^ 2 * (coulombShift Z)⁻¹ ≤ (1 / 4 : ℝ) := by
    rw [← div_eq_mul_inv, div_le_iff₀ (coulombShift_pos Z)]
    unfold coulombShift
    nlinarith [sq_nonneg Z]
  have hcf := mul_le_mul_of_nonneg_left hf (by positivity : 0 ≤ 8 * Z ^ 2)
  have hcg := mul_le_mul_of_nonneg_right hc (norm_nonneg g)
  change ‖coulombPotentialGraph Z
    (freeGraphResolvent (coulombShift Z) (coulombShift_pos Z) g)‖ ≤ _
  norm_num at hp
  nlinarith

theorem coulombResolventCorrection_norm_lt_one (Z : ℝ) :
    ‖coulombResolventCorrection Z‖ < 1 := by
  exact lt_of_le_of_lt ((coulombResolventCorrection Z).opNorm_le_bound
    (by norm_num : (0 : ℝ) ≤ 3 / 4) (coulombResolventCorrection_bound Z)) (by norm_num)

theorem coulombCorrection_surjective (Z : ℝ) :
    Function.Surjective (1 - coulombResolventCorrection Z :
      CoulombHilbert →L[ℂ] CoulombHilbert) := by
  obtain ⟨u, hu⟩ := isUnit_one_sub_of_norm_lt_one (coulombResolventCorrection_norm_lt_one Z)
  intro g
  refine ⟨(↑u⁻¹ : CoulombHilbert →L[ℂ] CoulombHilbert) g, ?_⟩
  rw [← hu]
  exact congrArg (fun L : CoulombHilbert →L[ℂ] CoulombHilbert => L g) u.val_inv

theorem coulombOperator_shift_surjective (Z : ℝ) :
    Function.Surjective ((coulombOperator Z).shiftByScalar (-(coulombShift Z : ℂ))) := by
  intro y
  obtain ⟨g, hg⟩ := coulombCorrection_surjective Z y
  refine ⟨⟨freeKineticResolvent (coulombShift Z) (coulombShift_pos Z) g,
    freeKineticResolvent_mem_domain (coulombShift Z) (coulombShift_pos Z) g⟩, ?_⟩
  have he : freeDomainGraph
      ⟨freeKineticResolvent (coulombShift Z) (coulombShift_pos Z) g,
        freeKineticResolvent_mem_domain (coulombShift Z) (coulombShift_pos Z) g⟩ =
      freeGraphResolvent (coulombShift Z) (coulombShift_pos Z) g := by
    apply Subtype.ext
    exact Prod.ext rfl (freeKineticResolvent_action _ _ g)
  change freeKinetic.toFun _ - coulombPotentialGraph Z (freeDomainGraph _) -
    (-(coulombShift Z : ℂ)) • freeKineticResolvent _ _ g = y
  have hv := congrArg (coulombPotentialGraph Z) he
  have hstep := congrArg₂ (fun u v : CoulombHilbert => u - v)
    (freeKineticResolvent_action (coulombShift Z) (coulombShift_pos Z) g) hv
  have hfull := congrArg (fun v : CoulombHilbert =>
    v - (-(coulombShift Z : ℂ)) •
      freeKineticResolvent (coulombShift Z) (coulombShift_pos Z) g) hstep
  apply hfull.trans
  change g - coulombResolventCorrection Z g = y at hg
  calc
    _ = g - coulombResolventCorrection Z g := by
      change (g - (coulombShift Z : ℂ) • freeKineticResolvent _ _ g -
        coulombResolventCorrection Z g) -
        (-(coulombShift Z : ℂ)) • freeKineticResolvent _ _ g = _
      simp only [neg_smul]
      abel
    _ = y := hg

/-- The full kinetic-domain Coulomb operator is self-adjoint for every real charge. -/
theorem coulombOperator_isSelfAdjoint (Z : ℝ) : (coulombOperator Z).IsSelfAdjoint := by
  apply UnboundedOperator.isSelfAdjoint_of_surjective_real_shift
    (coulombOperator_isSymmetric Z) (-coulombShift Z)
  simpa only [Complex.ofReal_neg] using coulombOperator_shift_surjective Z

#check coulombOperator_isSelfAdjoint
example : (coulombOperator 1).IsSelfAdjoint := coulombOperator_isSelfAdjoint 1
assert_pure_kernel freeGraphResolvent_fst_bound
assert_pure_kernel freeGraphResolvent_snd_bound
assert_pure_kernel coulombShift_pos
assert_pure_kernel coulombResolventCorrection_bound
assert_pure_kernel coulombResolventCorrection_norm_lt_one
assert_pure_kernel coulombCorrection_surjective
assert_pure_kernel coulombOperator_shift_surjective
assert_pure_kernel coulombOperator_isSelfAdjoint
end PhysProof.HydrogenForm
