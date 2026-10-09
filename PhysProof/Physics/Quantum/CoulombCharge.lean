import PhysProof.Physics.Quantum.CoulombRealization

/-!
# The realized Coulomb operator determines its charge

Equality of two realized operators forces equality of their actions on an
explicit test supported away from the singularity. Almost-everywhere equality
becomes pointwise equality there by continuity, recovering the nuclear charge.
At zero charge, uniqueness identifies the realization with free kinetic energy.
-/
noncomputable section
namespace PhysProof.HydrogenForm
open MeasureTheory CoulombAtom

/-- The fixed nonzero test distinguishes every pair of real charges in L². -/
theorem coulombTestAction_charge_injective :
    Function.Injective (fun Z : ℝ => coulombTestAction Z coulombControl) := by
  intro Z W h
  change coulombTestAction Z coulombControl = coulombTestAction W coulombControl at h
  have ha : coulombAction Z coulombControl =ᵐ[volume] coulombAction W coulombControl :=
    (coulombTestAction_ae Z coulombControl).symm.trans
      ((show (coulombTestAction Z coulombControl : Space → ℂ) =ᵐ[volume]
          (coulombTestAction W coulombControl : Space → ℂ) from by rw [h]).trans
        (coulombTestAction_ae W coulombControl))
  have he := Measure.eqOn_open_of_ae_eq (μ := volume) (ae_restrict_of_ae ha)
    isClosed_singleton.isOpen_compl
    (coulombAction_continuousOn Z coulombControl)
    (coulombAction_continuousOn W coulombControl)
  have hc := he (x := EuclideanSpace.single (0 : Fin 3) (1 : ℝ)) (by
    simp only [Set.mem_compl_iff, Set.mem_singleton_iff]
    intro hz
    have := congrArg (fun x : Space => x 0) hz
    norm_num [EuclideanSpace.single] at this)
  simp only [coulombAction, coulombControl_center] at hc
  norm_num [PiLp.norm_single, Complex.real_smul] at hc
  exact_mod_cast hc

/-- The full self-adjoint operator retains the real nuclear charge. -/
theorem coulombOperator_charge_injective : Function.Injective coulombOperator := by
  intro Z W h
  apply coulombTestAction_charge_injective
  have hr : RealizesCoulomb Z (coulombOperator W) := h ▸ coulombOperator_realizes Z
  obtain ⟨hf, hv⟩ := hr coulombControl
  change ((coulombOperator W).toFun ⟨schwartzEmbedding coulombControl, hf⟩ : Space → ℂ)
    =ᵐ[volume] coulombAction Z coulombControl at hv
  rw [coulombOperator_apply_test W coulombControl] at hv
  exact Lp.ext ((coulombTestAction_ae Z coulombControl).trans hv.symm)

/-- Uniqueness identifies zero charge with the already constructed free operator. -/
theorem coulombOperator_zero : coulombOperator 0 = freeKinetic :=
  (freeKinetic_realizes_zero.eq_coulombOperator freeKinetic_isSelfAdjoint).symm

theorem coulombOperator_eq_free_iff (Z : ℝ) :
    coulombOperator Z = freeKinetic ↔ Z = 0 := by
  rw [← coulombOperator_zero]
  exact coulombOperator_charge_injective.eq_iff

example : coulombOperator (-1) ≠ coulombOperator 1 := by
  intro h
  have := coulombOperator_charge_injective h
  norm_num at this

#check coulombOperator_charge_injective
#check coulombOperator_eq_free_iff
assert_pure_kernel coulombTestAction_charge_injective
assert_pure_kernel coulombOperator_charge_injective
assert_pure_kernel coulombOperator_zero
assert_pure_kernel coulombOperator_eq_free_iff
end PhysProof.HydrogenForm
