/-
lensX_03_B19_resolvent.lean — identify lens, s913-land-verify, I3 residual B19:
`T.resolvent z hz` (Spectrum.lean:202) vs `integralBoundedB E (t − z)⁻¹` / `offDiagOpB`,
as an OPERATOR EQUALITY (the tree has only the left-inverse theorem
`resolvent_left_inverse_of_representsBW`, SpectralUniqueness.lean:894).
Route: both sides are left inverses of `T − z` on the domain; `z ∈ ρ(T)` makes `T − z`
surjective, so they agree on all of `H`. No density argument needed.
Run: cd /home/mischa/projects/PhysProof && timeout 300 lake env lean -DmaxHeartbeats=500000 META/s913-land-verify/identify/lensX_03_B19_resolvent.lean
-/
import PhysProof.Analysis.SpectralTheory.SpectralUniqueness
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

open BoundedTransformLift in
/-- **B19 as an operator equality.** For any Borel PVM representing `T` at weak grade and
any non-real `z` in the resolvent set, the abstract resolvent IS the bounded Borel integral
of the resolvent symbol. -/
theorem lensX_resolvent_eq_integralBoundedB (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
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
/-- The binder-light form: self-adjointness puts every non-real `z` in the resolvent set
(`selfAdjoint_nonreal_in_resolventSet`), and the symbol facts are tree lemmas. -/
theorem lensX_resolvent_eq_integralBoundedB' (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : BorelPVM H) (hbw : RepresentsBW T hsa E) (z : ℂ) (hz : z.im ≠ 0) :
    T.resolvent z (selfAdjoint_nonreal_in_resolventSet hsa hz)
      = BorelPVM.integralBoundedB E (fun t : ℝ => ((t : ℂ) - z)⁻¹) (1 / |z.im|)
          (by positivity) (resolventSymbol_norm_le hz) (resolventSymbol_uniformContinuous hz) :=
  lensX_resolvent_eq_integralBoundedB T hsa E hbw z hz _ _ _ _

open BoundedTransformLift in
/-- ...and at `offDiagOpB`, through the landed `integralBoundedB_eq_offDiagOpB`. -/
theorem lensX_resolvent_eq_offDiagOpB (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : BorelPVM H) (hbw : RepresentsBW T hsa E) (z : ℂ) (hz : z.im ≠ 0) :
    T.resolvent z (selfAdjoint_nonreal_in_resolventSet hsa hz)
      = BorelPVM.offDiagOpB E (fun t : ℝ => ((t : ℂ) - z)⁻¹)
          (resolventSymbol_uniformContinuous hz).continuous.measurable
          (resolventSymbol_norm_le hz) := by
  rw [lensX_resolvent_eq_integralBoundedB' T hsa E hbw z hz,
    BorelPVM.integralBoundedB_eq_offDiagOpB]

open BoundedTransformLift in
/-- ...and at THE spectral measure of `T` (`spectral_theoremB`'s witness). -/
theorem lensX_resolvent_eq_offDiagOpB_lift (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    [Nontrivial H] (z : ℂ) (hz : z.im ≠ 0) :
    T.resolvent z (selfAdjoint_nonreal_in_resolventSet hsa hz)
      = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa) (fun t : ℝ => ((t : ℂ) - z)⁻¹)
          (resolventSymbol_uniformContinuous hz).continuous.measurable
          (resolventSymbol_norm_le hz) :=
  lensX_resolvent_eq_offDiagOpB T hsa _ (representsBW_lift T hsa) z hz

#print axioms lensX_resolvent_eq_integralBoundedB
#print axioms lensX_resolvent_eq_integralBoundedB'
#print axioms lensX_resolvent_eq_offDiagOpB
#print axioms lensX_resolvent_eq_offDiagOpB_lift

end PhysProof
