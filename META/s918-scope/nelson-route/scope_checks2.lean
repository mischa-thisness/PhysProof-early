import PhysProof.Analysis.UnboundedOperator.AnalyticVector
import Mathlib.Analysis.SpecialFunctions.Exponential
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
#check @NormedSpace.expSeries_div_hasSum_exp
#check @NormedSpace.exp_eq_tsum_div
#check @Complex.exp_eq_exp_ℂ
#check @HasDerivAt.cexp
example (z : ℂ) : HasSum (fun n : ℕ => z ^ n / (Nat.factorial n : ℂ)) (Complex.exp z) := by
  rw [Complex.exp_eq_exp_ℂ]; exact NormedSpace.expSeries_div_hasSum_exp z
