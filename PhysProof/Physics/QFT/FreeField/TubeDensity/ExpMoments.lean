import PhysProof.Physics.QFT.FreeField.TubeDensity.Defs
import Mathlib.Topology.ContinuousMap.StoneWeierstrass
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.MeasureTheory.Integral.IntegrableOn
import Mathlib.MeasureTheory.Measure.OpenPos

/-! Exponential moments on a closed ball determine a continuous function on the ball. -/

noncomputable section
open MeasureTheory

namespace PhysProof.TubeDensity

theorem eq_zero_of_exp_moments {h : E3 → ℝ} (hc : Continuous h) {R : ℝ}
    (hm : ∀ a : E3, ∫ x in Metric.closedBall (0 : E3) R, Real.exp (inner ℝ a x) * h x = 0) :
    ∀ x ∈ Metric.ball (0 : E3) R, h x = 0 := by
  classical
  set K := Metric.closedBall (0 : E3) R with hK
  have hKc : IsCompact K := isCompact_closedBall 0 R
  let e : E3 → C(E3, ℝ) := fun a => ⟨fun x => Real.exp (inner ℝ a x), by fun_prop⟩
  have he_apply : ∀ a x, e a x = Real.exp (inner ℝ a x) := fun _ _ => rfl
  let p : Submodule ℝ C(E3, ℝ) := Submodule.span ℝ (Set.range e)
  have h1 : (1 : C(E3, ℝ)) ∈ p := Submodule.subset_span ⟨0, by ext x; simp [he_apply]⟩
  have hmul : ∀ x y : C(E3, ℝ), x ∈ p → y ∈ p → x * y ∈ p := by
    intro x y hx hy
    have hxy : x * y ∈ p * p := Submodule.mul_mem_mul hx hy
    rw [Submodule.span_mul_span] at hxy
    refine Submodule.span_mono ?_ hxy
    rintro _ ⟨_, ⟨a, rfl⟩, _, ⟨b, rfl⟩, rfl⟩
    refine ⟨a + b, ?_⟩
    ext x
    simp [he_apply, inner_add_left, Real.exp_add]
  let A : Subalgebra ℝ C(E3, ℝ) := p.toSubalgebra h1 hmul
  have hsep : A.SeparatesPoints := by
    intro x y hxy
    refine ⟨fun z => e (x - y) z, ⟨e (x - y), Submodule.subset_span ⟨_, rfl⟩, rfl⟩, ?_⟩
    intro heq
    have h3 : inner ℝ (x - y) x = inner ℝ (x - y) y := Real.exp_injective heq
    have h4 : inner ℝ (x - y) (x - y) = 0 := by
      rw [inner_sub_right, h3, sub_self]
    exact hxy (sub_eq_zero.mp (inner_self_eq_zero.mp h4))
  have hint : ∀ g : C(E3, ℝ), IntegrableOn (fun x => g x * h x) K := fun g =>
    (g.continuous.mul hc).continuousOn.integrableOn_compact hKc
  have hvan : ∀ g ∈ p, ∫ x in K, g x * h x = 0 := by
    intro g hg
    induction hg using Submodule.span_induction with
    | mem g hg =>
      obtain ⟨a, rfl⟩ := hg
      exact hm a
    | zero => simp
    | add g1 g2 _ _ h1 h2 =>
      have he : ∀ x, (g1 + g2) x * h x = g1 x * h x + g2 x * h x := fun x => by
        simp [add_mul]
      simp_rw [he]
      rw [integral_add (hint g1) (hint g2), h1, h2, add_zero]
    | smul r g _ h1 =>
      have he : ∀ x, (r • g) x * h x = r * (g x * h x) := fun x => by
        simp [mul_assoc]
      simp_rw [he]
      rw [integral_const_mul, h1, mul_zero]
  let hC : C(E3, ℝ) := ⟨h, hc⟩
  have hsqint : IntegrableOn (fun x => h x * h x) K := hint hC
  have habsint : IntegrableOn (fun x => |h x|) K := (hc.abs).continuousOn.integrableOn_compact hKc
  set S := ∫ x in K, h x * h x with hS
  set I := ∫ x in K, |h x| with hI
  have hI0 : 0 ≤ I := setIntegral_nonneg_of_ae (Filter.Eventually.of_forall fun _ => abs_nonneg _)
  have hS0 : 0 ≤ S := setIntegral_nonneg_of_ae (Filter.Eventually.of_forall fun x => mul_self_nonneg _)
  have hbound : ∀ ε : ℝ, 0 < ε → S ≤ ε * I := by
    intro ε hε
    obtain ⟨g, hgA, hg⟩ :=
      ContinuousMap.exists_mem_subalgebra_near_continuous_of_isCompact_of_separatesPoints
        hsep hC hKc hε
    have hgp : g ∈ p := hgA
    have hg0 := hvan g hgp
    have hsplit : S = ∫ x in K, (h x - g x) * h x := by
      have he : ∀ x, (h x - g x) * h x = h x * h x - g x * h x := fun x => by ring
      simp_rw [he]
      rw [integral_sub hsqint (hint g), hg0, sub_zero]
    rw [hsplit]
    have hnorm : ∀ x ∈ K, ‖(h x - g x) * h x‖ ≤ ε * |h x| := by
      intro x hx
      rw [norm_mul, Real.norm_eq_abs, Real.norm_eq_abs]
      have := hg x hx
      rw [Real.norm_eq_abs, abs_sub_comm] at this
      exact mul_le_mul_of_nonneg_right this.le (abs_nonneg _)
    have hgi : IntegrableOn (fun x => (h x - g x) * h x) K :=
      ((hc.sub g.continuous).mul hc).continuousOn.integrableOn_compact hKc
    calc ∫ x in K, (h x - g x) * h x
        ≤ ∫ x in K, ε * |h x| :=
          setIntegral_mono_on hgi (habsint.const_mul ε) hKc.measurableSet
            (fun x hx => (le_abs_self _).trans (by simpa [Real.norm_eq_abs] using hnorm x hx))
      _ = ε * I := integral_const_mul _ _
  have hS_zero : S = 0 := by
    by_contra hne
    have hSpos : 0 < S := lt_of_le_of_ne hS0 (Ne.symm hne)
    have hle := hbound (S / (I + 1)) (by positivity)
    have hlt : S / (I + 1) * I < S := by
      have hI1 : 0 < I + 1 := by linarith
      rw [div_mul_eq_mul_div, div_lt_iff₀ hI1]
      nlinarith
    linarith
  have hae : (fun x => h x * h x) =ᵐ[(volume : Measure E3).restrict K] 0 :=
    (setIntegral_eq_zero_iff_of_nonneg_ae
      (Filter.Eventually.of_forall fun x => mul_self_nonneg _) hsqint).1 hS_zero
  have hae2 : h =ᵐ[(volume : Measure E3).restrict (Metric.ball (0 : E3) R)] 0 := by
    have h3 := ae_restrict_of_ae_restrict_of_subset Metric.ball_subset_closedBall hae
    filter_upwards [h3] with x hx
    simpa using hx
  exact Measure.eqOn_open_of_ae_eq hae2 Metric.isOpen_ball hc.continuousOn continuousOn_const

#print axioms eq_zero_of_exp_moments

end PhysProof.TubeDensity
