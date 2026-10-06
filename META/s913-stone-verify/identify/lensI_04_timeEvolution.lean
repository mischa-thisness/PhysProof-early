import PhysProof.Physics.Quantum.HilbertSpaceQM
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

/-! identify lens, probe 04 (I1): is the Physics-layer `timeEvolution` (NormedSpace.exp of a
bounded `Observable`) reachable from the Borel calculus? Step 0: the two bounded
self-adjoint packagings are interconvertible; step 1: Mathlib's CFC spelling of the
exponential. The Borel-calculus half needs a complex-symbol CFC bridge (§11 is real-only). -/

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- The Physics-layer `Observable` as the spectral-theory `BoundedSelfAdjoint`. -/
noncomputable def lensI_obsToBSA (O : Observable H) : BoundedSelfAdjoint H where
  toClm := O.op
  self_adjoint := fun x y => by
    have h := O.isSelfAdj
    rw [IsSelfAdjoint, ContinuousLinearMap.star_eq_adjoint] at h
    rw [← ContinuousLinearMap.adjoint_inner_left, h]

#check @timeEvolution
#print axioms lensI_obsToBSA

/-- Step 1: `timeEvolution O t = cfc (fun x : ℂ => exp (-i t x)) O.op` (Mathlib CFC). -/
theorem lensI_timeEvolution_eq_cfc (O : Observable H) (t : ℝ) :
    timeEvolution O t = cfc (fun x : ℂ => Complex.exp ((-Complex.I * (t : ℂ)) * x)) O.op := by
  unfold timeEvolution
  have hn : IsStarNormal ((-Complex.I * (t : ℂ)) • O.op) := by
    have hsa : IsSelfAdjoint O.op := O.isSelfAdj
    exact (hsa.isStarNormal).smul _
  rw [← CFC.exp_eq_normedSpace_exp (𝕜 := ℂ) (a := (-Complex.I * (t : ℂ)) • O.op) hn, cfc_comp_smul (-Complex.I * (t : ℂ)) O.op Complex.exp]
  rfl

#print axioms lensI_timeEvolution_eq_cfc

end PhysProof
