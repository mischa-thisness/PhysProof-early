-- s704 scratch probe 4: alpha shift significance 3.1 <= Delta/sigma_comb < 3.2
import PhysProof.Validation.FundamentalConstantsTest

set_option autoImplicit false

namespace PhysProof

theorem alpha_codata_shift_is_3_1_sigma_probe :
    ((31 : ℝ)/10)^2 * ((alpha_inverse_codata2018.uncertainty : ℝ)^2 +
        (alpha_inverse_codata2022.uncertainty : ℝ)^2) ≤
      ((alpha_inverse_codata2022.value : ℝ) - (alpha_inverse_codata2018.value : ℝ))^2 ∧
    ((alpha_inverse_codata2022.value : ℝ) - (alpha_inverse_codata2018.value : ℝ))^2 <
      ((32 : ℝ)/10)^2 * ((alpha_inverse_codata2018.uncertainty : ℝ)^2 +
        (alpha_inverse_codata2022.uncertainty : ℝ)^2) := by
  constructor <;>
  · simp only [alpha_inverse_codata2018, alpha_inverse_codata2022]
    push_cast
    norm_num

end PhysProof
