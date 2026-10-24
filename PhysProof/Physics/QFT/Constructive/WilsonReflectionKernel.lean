import Mathlib.MeasureTheory.Integral.Prod
import PhysProof.Util.AssertPureKernel

/-!
# The product-integral step in reflection positivity

Holding the links on a reflection plane fixed leaves two independent halves.
When a weighted observable on each half is the same function, their product
integrates to the square of one half's integral. A nonnegative boundary weight
therefore gives a nonnegative answer. This file proves that integration step;
the geometric partition and the factorization of the actual Wilson action are
separate obligations, not hypotheses labelled as reflection positivity.

The main identity asks for genuine integrability on the whole product space.
The bounded-measurable corollary supplies it for finite measures. In particular,
the positivity conclusion is not obtained by making a divergent integral zero.
-/

set_option autoImplicit false
noncomputable section

namespace PhysProof.WilsonReflectionKernel

open MeasureTheory

variable {Z X : Type*} [MeasurableSpace Z] [MeasurableSpace X]
variable (μ : Measure Z) (ν : Measure X) [SFinite μ] [SFinite ν]

/-- Fubini and independence identify the reflected pairing with an integral
of products of the two conditional averages. -/
theorem integral_pairing_eq (c : Z → ℝ) (f g : Z → X → ℝ)
    (h : Integrable (fun p : Z × (X × X) =>
      c p.1 * (f p.1 p.2.1 * g p.1 p.2.2)) (μ.prod (ν.prod ν))) :
    (∫ p : Z × (X × X), c p.1 * (f p.1 p.2.1 * g p.1 p.2.2)
      ∂μ.prod (ν.prod ν)) =
      ∫ z, c z * ((∫ x, f z x ∂ν) * ∫ y, g z y ∂ν) ∂μ := by
  rw [integral_prod _ h]
  apply integral_congr_ae
  exact Filter.Eventually.of_forall fun z => by
    dsimp only
    rw [integral_const_mul, integral_prod_mul]

#check integral_pairing_eq

/-- A factorized reflected pairing is nonnegative. This is the scalar
integration lemma; it does not assert the factorization for any gauge model. -/
theorem integral_self_pairing_nonneg (c : Z → ℝ) (f : Z → X → ℝ)
    (hc : ∀ z, 0 ≤ c z)
    (h : Integrable (fun p : Z × (X × X) =>
      c p.1 * (f p.1 p.2.1 * f p.1 p.2.2)) (μ.prod (ν.prod ν))) :
    0 ≤ ∫ p : Z × (X × X), c p.1 * (f p.1 p.2.1 * f p.1 p.2.2)
      ∂μ.prod (ν.prod ν) := by
  rw [integral_pairing_eq μ ν c f f h]
  exact integral_nonneg fun z => mul_nonneg (hc z) (mul_self_nonneg _)

#check integral_self_pairing_nonneg

omit [SFinite μ] [SFinite ν] in
/-- Uniform boundedness gives the full-product integrability needed above. -/
theorem integrable_pairing [IsFiniteMeasure μ] [IsFiniteMeasure ν]
    {c : Z → ℝ} {f g : Z → X → ℝ}
    (hc : Measurable c) (hf : Measurable (Function.uncurry f))
    (hg : Measurable (Function.uncurry g))
    {C F G : ℝ} (hC : ∀ z, |c z| ≤ C)
    (hF : ∀ z x, |f z x| ≤ F) (hG : ∀ z x, |g z x| ≤ G) :
    Integrable (fun p : Z × (X × X) =>
      c p.1 * (f p.1 p.2.1 * g p.1 p.2.2)) (μ.prod (ν.prod ν)) := by
  have hfm : Measurable (fun p : Z × (X × X) => f p.1 p.2.1) :=
    hf.comp (measurable_fst.prodMk measurable_snd.fst)
  have hgm : Measurable (fun p : Z × (X × X) => g p.1 p.2.2) :=
    hg.comp (measurable_fst.prodMk measurable_snd.snd)
  apply Integrable.mono' (integrable_const (|C| * (|F| * |G|)))
    ((hc.comp measurable_fst).mul (hfm.mul hgm)).aestronglyMeasurable
  exact Filter.Eventually.of_forall fun p => by
    simp only [Pi.mul_apply, Function.comp_apply, Real.norm_eq_abs, abs_mul]
    exact mul_le_mul
      ((hC p.1).trans (le_abs_self C))
      (mul_le_mul ((hF p.1 p.2.1).trans (le_abs_self F))
        ((hG p.1 p.2.2).trans (le_abs_self G)) (abs_nonneg _) (abs_nonneg _))
      (mul_nonneg (abs_nonneg _) (abs_nonneg _)) (abs_nonneg _)

/-- Bounded measurable half-observables have a nonnegative reflected pairing
for every nonnegative bounded measurable boundary weight. -/
theorem bounded_self_pairing_nonneg [IsFiniteMeasure μ] [IsFiniteMeasure ν]
    {c : Z → ℝ} {f : Z → X → ℝ}
    (hc : Measurable c) (hf : Measurable (Function.uncurry f))
    (hc0 : ∀ z, 0 ≤ c z) {C F : ℝ}
    (hC : ∀ z, |c z| ≤ C) (hF : ∀ z x, |f z x| ≤ F) :
    0 ≤ ∫ p : Z × (X × X), c p.1 * (f p.1 p.2.1 * f p.1 p.2.2)
      ∂μ.prod (ν.prod ν) :=
  integral_self_pairing_nonneg μ ν c f hc0
    (integrable_pairing μ ν hc hf hf hC hF hF)

-- Nonconstant finite controls: cancellation on each independent half gives
-- zero, whereas a constant nonzero observable gives a strictly positive value.
example :
    (∫ p : Unit × (Bool × Bool),
      (if p.2.1 then (1 : ℝ) else -1) * (if p.2.2 then (1 : ℝ) else -1)
      ∂(Measure.dirac ()).prod (Measure.count.prod Measure.count)) = 0 := by
  rw [Measure.dirac_prod, integral_map measurable_prodMk_left.aemeasurable
    (measurable_of_countable _).aestronglyMeasurable]
  dsimp only [Function.comp_def]
  rw [integral_prod_mul (fun b : Bool => if b then (1 : ℝ) else -1)
    (fun b : Bool => if b then (1 : ℝ) else -1)]
  simp [integral_count]

example :
    0 < ∫ _p : Unit × (Unit × Unit), (2 : ℝ) * (3 * 3)
      ∂(Measure.dirac ()).prod ((Measure.dirac ()).prod (Measure.dirac ())) := by
  norm_num

assert_pure_kernel integral_pairing_eq
assert_pure_kernel integral_self_pairing_nonneg
assert_pure_kernel integrable_pairing
assert_pure_kernel bounded_self_pairing_nonneg

#print axioms integral_pairing_eq
#print axioms bounded_self_pairing_nonneg

end PhysProof.WilsonReflectionKernel
