import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
open PhysProof
-- K3: Mathlib's norm_mul_le_of_le subsumes the public BGU copy (0 ≤ Ca unused)
example {a b : ℝ → ℂ} {Ca Cb : ℝ} (_hCa : 0 ≤ Ca) (ha : ∀ t, ‖a t‖ ≤ Ca)
    (hb : ∀ t, ‖b t‖ ≤ Cb) (t : ℝ) : ‖a t * b t‖ ≤ Ca * Cb :=
  norm_mul_le_of_le (ha t) (hb t)
#check @BorelPVM.mul_bound_of_le
#check @BorelPVM.indicator_mul_bound
#check @BorelPVM.indicator_mul_measurable
-- K4: the 0 ≤ C hypothesis of indicator_mul_bound is derivable
example {S : Set ℝ} {g : ℝ → ℂ} {C : ℝ} (hg : ∀ t, ‖g t‖ ≤ C) (t : ℝ) :
    ‖S.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C :=
  BorelPVM.indicator_mul_bound ((norm_nonneg _).trans (hg 0)) hg t
