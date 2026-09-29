import PhysProof.Analysis.UnboundedOperator.StonesTheorem
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

/-!
# Mutation control for headline (a)

Mutant: the sign in the integrand flipped, `‖g t − f t‖²  ↦  ‖g t + f t‖²`.
The original proof is replayed verbatim against the mutated statement (expected: FAIL),
and the mutated statement is then kernel-refuted on `dirac 1`, `f = g = 1`, `x ≠ 0`.
-/

open MeasureTheory Filter

namespace PhysProof
namespace BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

open ProjectionValuedMeasure (symTrunc symTrunc_measurable symTrunc_norm_le symTrunc_tendsto
  norm_symTrunc_le)

theorem norm_sub_sq_le_two_mul {V : Type*} [NormedAddCommGroup V] (a b : V) :
    ‖a - b‖ ^ 2 ≤ 2 * ‖a‖ ^ 2 + 2 * ‖b‖ ^ 2 := by
  have h1 : ‖a - b‖ ≤ ‖a‖ + ‖b‖ := norm_sub_le a b
  have h0 : 0 ≤ ‖a - b‖ := norm_nonneg _
  nlinarith [sq_nonneg (‖a‖ - ‖b‖), norm_nonneg a, norm_nonneg b]

/-- MUTANT of `norm_offDiagOpB_sub_unbOpB_sq`: `‖g − f‖²` replaced by `‖g + f‖²`. -/
theorem norm_offDiagOpB_sub_unbOpB_sq_MUTANT (E : BorelPVM H) (f g : ℝ → ℂ)
    (hf : Measurable f) {C : ℝ} (hg : Measurable g) (hgb : ∀ t, ‖g t‖ ≤ C)
    {x : H} (hx : x ∈ unbDomainB E f) :
    ‖offDiagOpB E g hg hgb x - unbOpB E f hf x‖ ^ 2
      = ∫ t, ‖g t + f t‖ ^ 2 ∂(scalarPVMMeasureB E x) := by
  have hL : Tendsto (fun n : ℕ => ‖offDiagOpB E g hg hgb x
      - (offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n)) x‖ ^ 2)
      atTop (nhds (‖offDiagOpB E g hg hgb x - unbOpB E f hf x‖ ^ 2)) :=
    (tendsto_const_nhds.sub (tendsto_unbOpB E f hf hx)).norm.pow 2
  refine tendsto_nhds_unique hL ?_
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
  have hsq : Integrable (fun t => ‖f t‖ ^ 2) (scalarPVMMeasureB E x) := hx
  have hdom : Integrable (fun t => 2 * C ^ 2 + 2 * ‖f t‖ ^ 2) (scalarPVMMeasureB E x) :=
    (integrable_const (2 * C ^ 2)).add (hsq.const_mul 2)
  refine tendsto_integral_of_dominated_convergence (fun t => 2 * C ^ 2 + 2 * ‖f t‖ ^ 2)
    (fun n => ((hg.sub (symTrunc_measurable hf n)).norm.pow_const 2).aestronglyMeasurable)
    hdom (fun n => Eventually.of_forall fun t => ?_)
    (Eventually.of_forall fun t => ?_)
  · rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
    have h1 := norm_sub_sq_le_two_mul (g t) (symTrunc f n t)
    have h2 : ‖g t‖ ^ 2 ≤ C ^ 2 := pow_le_pow_left₀ (norm_nonneg _) (hgb t) 2
    have h3 : ‖symTrunc f n t‖ ^ 2 ≤ ‖f t‖ ^ 2 :=
      pow_le_pow_left₀ (norm_nonneg _) (norm_symTrunc_le f n t) 2
    linarith
  · exact (tendsto_const_nhds.sub (symTrunc_tendsto f t)).norm.pow 2

#print axioms norm_offDiagOpB_sub_unbOpB_sq_MUTANT

/-- KERNEL REFUTATION of the mutated statement, on any nontrivial `H`:
at `E = dirac 1`, `f = g = 1`, `x ≠ 0` the left side is `‖x − x‖² = 0` and the mutated
right side is `∫ ‖1 + 1‖² dμ_x = 4‖x‖² ≠ 0`. -/
theorem mutant_a_false [Nontrivial H] :
    ¬ (∀ (E : BorelPVM H) (f g : ℝ → ℂ) (hf : Measurable f) (C : ℝ) (hg : Measurable g)
        (hgb : ∀ t, ‖g t‖ ≤ C) (x : H) (_hx : x ∈ unbDomainB E f),
        ‖offDiagOpB E g hg hgb x - unbOpB E f hf x‖ ^ 2
          = ∫ t, ‖g t + f t‖ ^ 2 ∂(scalarPVMMeasureB E x)) := by
  intro hmut
  obtain ⟨x, hx0⟩ := exists_ne (0 : H)
  have hm : Measurable fun _ : ℝ => (1 : ℂ) := measurable_const
  have hb : ∀ _t : ℝ, ‖(1 : ℂ)‖ ≤ 1 := fun _ => by simp
  have h := hmut (dirac 1) (fun _ => (1 : ℂ)) (fun _ => (1 : ℂ)) hm 1 hm hb x
    (mem_unbDomainB_of_bounded (dirac 1) hm hb x)
  rw [unbOpB_eq_offDiagOpB (dirac 1) (fun _ => (1 : ℂ)) hm hb x, offDiagOpB_one,
    ContinuousLinearMap.one_apply, sub_self, norm_zero] at h
  have hrhs : (∫ t, ‖(1 : ℂ) + 1‖ ^ 2 ∂(scalarPVMMeasureB (dirac 1) x)) = ‖x‖ ^ 2 * 4 := by
    have h4 : (fun _ : ℝ => ‖(1 : ℂ) + 1‖ ^ 2) = fun _ => (4 : ℝ) := by
      funext _; norm_num
    rw [h4, integral_const, scalarPVMMeasureB_real_univ, smul_eq_mul]
  rw [hrhs] at h
  have hx : ‖x‖ ^ 2 = 0 := by nlinarith
  exact hx0 (norm_eq_zero.mp (pow_eq_zero_iff (n := 2) (by norm_num) |>.mp hx))

#print axioms mutant_a_false

end BorelPVM
end PhysProof
