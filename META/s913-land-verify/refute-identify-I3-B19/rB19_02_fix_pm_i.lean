/-
rB19_02_fix_pm_i.lean — refute-identify-I3-B19, s913-land-verify.
Kernel-checks the part of the I3-B19 SUGGESTED FIX that the identify lens only REASONED:
"instantiate at z = ±i to identify PVMBridge.resolventAtI / resolventAtNegI".
Imports only BorelGradeUnbounded (PVMBridge, SpectralUniqueness and BorelGradeCalculus are
all in its closure — python import walk, refute lens R-03).
Run: cd /home/mischa/projects/PhysProof && timeout 300 lake env lean -DmaxHeartbeats=500000 META/s913-land-verify/refute-identify-I3-B19/rB19_02_fix_pm_i.lean
-/
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

open BoundedTransformLift in
/-- B19 as an operator equality (the identify lens's statement, re-proved here). -/
theorem rB19_resolvent_eq_integralBoundedB (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : BorelPVM H) (hbw : RepresentsBW T hsa E) (z : ℂ) (hz : z.im ≠ 0)
    (hres : z ∈ T.resolventSet)
    (hC : (0 : ℝ) ≤ 1 / |z.im|)
    (hf : ∀ t : ℝ, ‖((t : ℂ) - z)⁻¹‖ ≤ 1 / |z.im|)
    (huc : UniformContinuous (fun t : ℝ => ((t : ℂ) - z)⁻¹)) :
    T.resolvent z hres
      = BorelPVM.integralBoundedB E (fun t : ℝ => ((t : ℂ) - z)⁻¹) (1 / |z.im|) hC hf huc := by
  ext y
  obtain ⟨x, hx1, hx2⟩ := hres.2.choose_spec y
  have hR : T.resolvent z hres y = (x : H) := hx2
  rw [hR, ← hx1]
  exact (resolvent_left_inverse_of_representsBW T hsa E hbw z hz hC hf huc x).symm

theorem rB19_I_im_ne : (Complex.I).im ≠ 0 := by simp
theorem rB19_negI_im_ne : (-Complex.I).im ≠ 0 := by simp

open BoundedTransformLift in
/-- The fix's step: `resolventAtI T hsa` IS `offDiagOpB (spectralBorelPVMUnbounded T hsa) (t − i)⁻¹`. -/
theorem rB19_resolventAtI_eq_offDiagOpB (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    [Nontrivial H] :
    resolventAtI T hsa
      = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa)
          (fun t : ℝ => ((t : ℂ) - Complex.I)⁻¹)
          (resolventSymbol_uniformContinuous rB19_I_im_ne).continuous.measurable
          (resolventSymbol_norm_le rB19_I_im_ne) := by
  unfold resolventAtI
  rw [rB19_resolvent_eq_integralBoundedB T hsa _ (representsBW_lift T hsa) Complex.I
      rB19_I_im_ne _ (by positivity) (resolventSymbol_norm_le rB19_I_im_ne)
      (resolventSymbol_uniformContinuous rB19_I_im_ne),
    BorelPVM.integralBoundedB_eq_offDiagOpB]

open BoundedTransformLift in
/-- ...and at `−i`: `resolventAtNegI T hsa` IS `offDiagOpB (spectralBorelPVMUnbounded T hsa) (t + i)⁻¹`. -/
theorem rB19_resolventAtNegI_eq_offDiagOpB (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    [Nontrivial H] :
    resolventAtNegI T hsa
      = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa)
          (fun t : ℝ => ((t : ℂ) - (-Complex.I))⁻¹)
          (resolventSymbol_uniformContinuous rB19_negI_im_ne).continuous.measurable
          (resolventSymbol_norm_le rB19_negI_im_ne) := by
  unfold resolventAtNegI
  rw [rB19_resolvent_eq_integralBoundedB T hsa _ (representsBW_lift T hsa) (-Complex.I)
      rB19_negI_im_ne _ (by positivity) (resolventSymbol_norm_le rB19_negI_im_ne)
      (resolventSymbol_uniformContinuous rB19_negI_im_ne),
    BorelPVM.integralBoundedB_eq_offDiagOpB]

/-- Non-vacuity control: the `RepresentsBW` hypothesis of the identification is inhabited
at THE spectral measure (so the theorem is not true for want of a witness). -/
example (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) [Nontrivial H] :
    BoundedTransformLift.RepresentsBW T hsa (BoundedTransformLift.spectralBorelPVMUnbounded T hsa) :=
  BoundedTransformLift.representsBW_lift T hsa

#print axioms rB19_resolvent_eq_integralBoundedB
#print axioms rB19_resolventAtI_eq_offDiagOpB
#print axioms rB19_resolventAtNegI_eq_offDiagOpB

end PhysProof
