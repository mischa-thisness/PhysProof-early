import Mathlib
open scoped InnerProductSpace
open Real
example {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    (f : ℝ → ℂ) (ψ K Hψ : H) (t : ℝ) (hψ : ‖ψ‖ = 1)
    (hf : HasDerivAt f (-Complex.I * (inner ℂ ψ K : ℂ)) t)
    (hspeed : ‖K‖ = ‖Hψ‖) :
    ‖deriv f t‖ ≤ ‖Hψ‖ := by
  rw [hf.deriv, norm_mul, norm_neg, Complex.norm_I, one_mul]
  calc ‖(inner ℂ ψ K : ℂ)‖ ≤ ‖ψ‖ * ‖K‖ := norm_inner_le_norm _ _
    _ = ‖Hψ‖ := by rw [hψ, hspeed]; ring
