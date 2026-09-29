/- m12: spectralUnitaryOp_eq_pvmBorelOp with expFun t → expFun (−t) on the right.
   The unmutated `_m` copy sits first as the instrument check for this file. -/
import PhysProof.Analysis.UnboundedOperator.StonesTheorem

open scoped InnerProductSpace ComplexConjugate
open MeasureTheory intervalIntegral

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
variable {A : UnboundedOperator H} {hsa : A.IsSelfAdjoint}

theorem spectralUnitaryOp_eq_pvmBorelOp_m (E : SpectralMeasure A hsa) (t : ℝ) :
    spectralUnitaryOp E t
      = ProjectionValuedMeasure.pvmBorelOp E.pvm (expFun t) (expFun_measurable t)
          (expFun_bdd t).choose_spec := by
  unfold spectralUnitaryOp
  rw [ProjectionValuedMeasure.pvmBorelOp_eq_integralBoundedContinuous E.pvm (expFun t)
    (le_trans (norm_nonneg _) ((expFun_bdd t).choose_spec 0)) (expFun_bdd t).choose_spec
    (expFun_continuous t) (expFun_bdd t)]

theorem spectralUnitaryOp_eq_pvmBorelOp_MUTANT (E : SpectralMeasure A hsa) (t : ℝ) :
    spectralUnitaryOp E t
      = ProjectionValuedMeasure.pvmBorelOp E.pvm (expFun (-t)) (expFun_measurable (-t))
          (expFun_bdd (-t)).choose_spec := by
  unfold spectralUnitaryOp
  rw [ProjectionValuedMeasure.pvmBorelOp_eq_integralBoundedContinuous E.pvm (expFun (-t))
    (le_trans (norm_nonneg _) ((expFun_bdd (-t)).choose_spec 0)) (expFun_bdd (-t)).choose_spec
    (expFun_continuous (-t)) (expFun_bdd (-t))]

end PhysProof

#print axioms PhysProof.spectralUnitaryOp_eq_pvmBorelOp_m
#print axioms PhysProof.spectralUnitaryOp_eq_pvmBorelOp_MUTANT
