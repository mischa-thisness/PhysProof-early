import PhysProof.Analysis.UnboundedOperator.StonesTheorem
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

/-!
# Unit "group", part (a): the symbol-level norm identity

For `f` measurable, `x ∈ D_f` and `g` bounded measurable,
`‖T_g x − T_f x‖² = ∫ ‖g − f‖² dμ_x`.
-/

open MeasureTheory Filter

namespace PhysProof
namespace BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

open ProjectionValuedMeasure (symTrunc symTrunc_measurable symTrunc_norm_le symTrunc_tendsto
  norm_symTrunc_le)

/-- `‖a − b‖² ≤ 2‖a‖² + 2‖b‖²` in any normed group. -/
theorem norm_sub_sq_le_two_mul {V : Type*} [NormedAddCommGroup V] (a b : V) :
    ‖a - b‖ ^ 2 ≤ 2 * ‖a‖ ^ 2 + 2 * ‖b‖ ^ 2 := by
  have h1 : ‖a - b‖ ≤ ‖a‖ + ‖b‖ := norm_sub_le a b
  have h0 : 0 ≤ ‖a - b‖ := norm_nonneg _
  nlinarith [sq_nonneg (‖a‖ - ‖b‖), norm_nonneg a, norm_nonneg b]

/-- **The symbol-level norm identity.** For a measurable `f`, a state `x ∈ D_f`, and a
bounded measurable `g`, the distance between the bounded calculus at `g` and the
unbounded calculus at `f` is the `L²(μ_x)` distance of the symbols:
`‖T_g x − T_f x‖² = ∫ ‖g − f‖² dμ_x`.
Proof: `T_g x − T_{f_n} x = T_{g − f_n} x` where `f_n = symTrunc f n`, whose norm² is
`∫ ‖g − f_n‖² dμ_x` (`norm_offDiagOpB_apply_sq`); let `n → ∞` with `tendsto_unbOpB` on
the left and dominated convergence (dominator `2C² + 2‖f‖²`) on the right. -/
theorem norm_offDiagOpB_sub_unbOpB_sq (E : BorelPVM H) (f g : ℝ → ℂ)
    (hf : Measurable f) {C : ℝ} (hg : Measurable g) (hgb : ∀ t, ‖g t‖ ≤ C)
    {x : H} (hx : x ∈ unbDomainB E f) :
    ‖offDiagOpB E g hg hgb x - unbOpB E f hf x‖ ^ 2
      = ∫ t, ‖g t - f t‖ ^ 2 ∂(scalarPVMMeasureB E x) := by
  -- the left-hand limit
  have hL : Tendsto (fun n : ℕ => ‖offDiagOpB E g hg hgb x
      - (offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n)) x‖ ^ 2)
      atTop (nhds (‖offDiagOpB E g hg hgb x - unbOpB E f hf x‖ ^ 2)) :=
    (tendsto_const_nhds.sub (tendsto_unbOpB E f hf hx)).norm.pow 2
  refine tendsto_nhds_unique hL ?_
  -- each term is the isometry identity at `g − f_n`
  have hterm : ∀ n : ℕ, ‖offDiagOpB E g hg hgb x
      - (offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n)) x‖ ^ 2
      = ∫ t, ‖g t - symTrunc f n t‖ ^ 2 ∂(scalarPVMMeasureB E x) := by
    intro n
    have hms : Measurable fun t => g t - symTrunc f n t := hg.sub (symTrunc_measurable hf n)
    have hbs : ∀ t, ‖g t - symTrunc f n t‖ ≤ C + n := fun t =>
      (norm_sub_le _ _).trans (add_le_add (hgb t) (symTrunc_norm_le f n t))
    rw [← ContinuousLinearMap.sub_apply,
      ← offDiagOpB_sub E g (symTrunc f n) hg hgb (symTrunc_measurable hf n)
        (symTrunc_norm_le f n) hms hbs,
      norm_offDiagOpB_apply_sq]
  simp only [hterm]
  -- dominated convergence on the right
  have hsq : Integrable (fun t => ‖f t‖ ^ 2) (scalarPVMMeasureB E x) := hx
  have hdom : Integrable (fun t => 2 * C ^ 2 + 2 * ‖f t‖ ^ 2) (scalarPVMMeasureB E x) :=
    (integrable_const (2 * C ^ 2)).add (hsq.const_mul 2)
  refine tendsto_integral_of_dominated_convergence (fun t => 2 * C ^ 2 + 2 * ‖f t‖ ^ 2)
    (fun n => ((hg.sub (symTrunc_measurable hf n)).norm.pow_const 2).aestronglyMeasurable)
    hdom (fun n => Eventually.of_forall fun t => ?_)
    (Eventually.of_forall fun t => ?_)
  · rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
    have h1 := norm_sub_sq_le_two_mul (g t) (symTrunc f n t)
    have h2 : ‖g t‖ ^ 2 ≤ C ^ 2 := by
      have hC : 0 ≤ C := (norm_nonneg _).trans (hgb t)
      exact pow_le_pow_left₀ (norm_nonneg _) (hgb t) 2
    have h3 : ‖symTrunc f n t‖ ^ 2 ≤ ‖f t‖ ^ 2 :=
      pow_le_pow_left₀ (norm_nonneg _) (norm_symTrunc_le f n t) 2
    linarith
  · exact (tendsto_const_nhds.sub (symTrunc_tendsto f t)).norm.pow 2

#print axioms norm_offDiagOpB_sub_unbOpB_sq

end BorelPVM
end PhysProof
