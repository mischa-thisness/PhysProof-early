/- M2 calibrations: the m13 and m14 mutated statements are FALSE (their negations are theorems). -/
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

open MeasureTheory
namespace PhysProof
open BorelPVM UnboundedOperator

/-- m13 mutant `¬ (unbOperatorB (dirac 1) idℂ _).IsSelfAdjoint` is FALSE: idℂ is real. -/
theorem R13_idℂ_mutant_FALSE :
    ¬ ¬ (unbOperatorB (dirac (H := ℂ) 1) idℂ idℂ_measurable).IsSelfAdjoint :=
  fun h => h (unbOperatorB_isSelfAdjoint _ _ _ idℂ_real)

/-- m14 mutant (both slots in the domain, negated) is FALSE: `inner_unbOpB` proves the inner
statement. -/
theorem R14_calibration_mutant_FALSE :
    ¬ ¬ (∀ (E : BorelPVM DiagH) (f : ℝ → ℂ) (hf : Measurable f) (x y : DiagH),
        x ∈ unbDomainB E f → y ∈ unbDomainB E f →
        @inner ℂ DiagH _ y (unbOpB E f hf x) = offDiagIntegralB E f y x) :=
  fun h => h (fun E f hf x y hx hy => inner_unbOpB E f hf hx hy)

end PhysProof

#print axioms PhysProof.R13_idℂ_mutant_FALSE
#print axioms PhysProof.R14_calibration_mutant_FALSE
