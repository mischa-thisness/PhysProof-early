/-
lensR_01_resolventAtI.lean — refute-identify-I1-SCAN, s913-land-verify.
Checks the finding's claim that `resolventAtI`/`resolventAtNegI` (PVMBridge.lean:671/687)
are instances of the identify lens's lensX_03 route (copied in verbatim, since META files
cannot be imported). If this compiles, the two "family members" are identified at THE
spectral measure by pure instantiation, i.e. they are B19 instances, not new residuals.
Run: cd /home/mischa/projects/PhysProof && timeout 300 lake env lean -DmaxHeartbeats=500000 META/s913-land-verify/refute-identify-I1-SCAN/lensR_01_resolventAtI.lean
-/
import PhysProof.Analysis.SpectralTheory.SpectralUniqueness
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

open BoundedTransformLift in
/-- lensX_03's general statement, verbatim (identify lens, KERNEL-CHECKED there). -/
theorem lensR_resolvent_eq_integralBoundedB (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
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

open BoundedTransformLift in
theorem lensR_resolvent_eq_offDiagOpB (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : BorelPVM H) (hbw : RepresentsBW T hsa E) (z : ℂ) (hz : z.im ≠ 0)
    (hres : z ∈ T.resolventSet) :
    T.resolvent z hres
      = BorelPVM.offDiagOpB E (fun t : ℝ => ((t : ℂ) - z)⁻¹)
          (resolventSymbol_uniformContinuous hz).continuous.measurable
          (resolventSymbol_norm_le hz) := by
  rw [lensR_resolvent_eq_integralBoundedB T hsa E hbw z hz hres (by positivity)
    (resolventSymbol_norm_le hz) (resolventSymbol_uniformContinuous hz),
    BorelPVM.integralBoundedB_eq_offDiagOpB]

open BoundedTransformLift in
/-- **resolventAtI is a B19 instance** at THE spectral measure: `z = i`. -/
theorem lensR_resolventAtI_eq_offDiagOpB (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    [Nontrivial H] :
    resolventAtI T hsa
      = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa)
          (fun t : ℝ => ((t : ℂ) - Complex.I)⁻¹)
          (resolventSymbol_uniformContinuous (z := Complex.I) (by simp)).continuous.measurable
          (resolventSymbol_norm_le (z := Complex.I) (by simp)) :=
  lensR_resolvent_eq_offDiagOpB T hsa _ (representsBW_lift T hsa) Complex.I (by simp) _

open BoundedTransformLift in
/-- **resolventAtNegI is a B19 instance**: `z = −i`. -/
theorem lensR_resolventAtNegI_eq_offDiagOpB (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    [Nontrivial H] :
    resolventAtNegI T hsa
      = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa)
          (fun t : ℝ => ((t : ℂ) - (-Complex.I))⁻¹)
          (resolventSymbol_uniformContinuous (z := -Complex.I) (by simp)).continuous.measurable
          (resolventSymbol_norm_le (z := -Complex.I) (by simp)) :=
  lensR_resolvent_eq_offDiagOpB T hsa _ (representsBW_lift T hsa) (-Complex.I) (by simp) _

#print axioms lensR_resolventAtI_eq_offDiagOpB
#print axioms lensR_resolventAtNegI_eq_offDiagOpB

end PhysProof
