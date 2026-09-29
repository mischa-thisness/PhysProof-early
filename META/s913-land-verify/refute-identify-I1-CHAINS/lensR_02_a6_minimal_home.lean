/-
lensR_02_a6_minimal_home.lean — refute-identify-I1-CHAINS.
Question: can the A6 identification live in BorelGradeUnbounded.lean with ONE extra import
(DiagonalOperatorSpectrum), i.e. is the finding's "neither can live in BorelGradeUnbounded"
a hard constraint or only a description of the current import list?
This file imports EXACTLY those two modules and nothing else.
Run: cd /home/mischa/projects/PhysProof && timeout 300 lake env lean -DmaxHeartbeats=500000 META/s913-land-verify/refute-identify-I1-CHAINS/lensR_02_a6_minimal_home.lean
-/
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
import PhysProof.Analysis.UnboundedOperator.DiagonalOperatorSpectrum

namespace PhysProof

open UnboundedOperator in
/-- A6: closure of the core diagonal operator IS the Borel calculus of its diagonal PVM. -/
theorem lensR_closure_diagOp_eq_unbOperatorB (lam : ℕ → ℝ) :
    (diagOp lam).closure
      = BorelPVM.unbOperatorB (diagPVM stdHilbertBasis lam).toBorelPVM idℂ idℂ_measurable :=
  (closure_diagOp_eq_diagOpMax lam).trans (diagOpMax_eq_unbOperatorB lam)

#print axioms lensR_closure_diagOp_eq_unbOperatorB

-- The STATEMENT alone elaborates in BGU's existing closure (diagOp, closure, diagPVM,
-- stdHilbertBasis, unbOperatorB, idℂ are all below BGU); only the proof needs DOS.
open UnboundedOperator in
#check (∀ lam : ℕ → ℝ, (diagOp lam).closure
      = BorelPVM.unbOperatorB (diagPVM stdHilbertBasis lam).toBorelPVM idℂ idℂ_measurable)

end PhysProof
