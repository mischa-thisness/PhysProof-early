/-
SPDX-License-Identifier: Apache-2.0
Adapted from OpenAI math adc7f1241b42e322a6451854ab7e4b4c146bf78a.
Source: lean/OAI/Analysis/CoulombIonization/Ionization/IntegratedStability.lean
PhysProof changes: namespace/imports; IntegratedStability retains only the
Hardy and energy-lower-bound section. See LICENSES/Apache-2.0.txt.
-/
import Mathlib.Analysis.CStarAlgebra.Classes
import Mathlib.Analysis.Calculus.ContDiff.Defs
import Mathlib.Analysis.Calculus.LineDeriv.Basic
import Mathlib.Analysis.Convolution
import Mathlib.Analysis.Normed.Lp.MeasurableSpace
import Mathlib.Data.Real.StarOrdered
import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.MeasureTheory.Measure.Lebesgue.EqHaar
import Mathlib.Tactic
import PhysProof.Analysis.CoulombForm.FormDomain.TrialSmoothTest
import PhysProof.Analysis.CoulombForm.FieldAnalysis.HardyField
import PhysProof.Analysis.CoulombForm.Variational.Electrostatic

namespace PhysProof

noncomputable section

open MeasureTheory Filter
open scoped Topology BigOperators ContDiff
open MeasureTheory Filter
open scoped Topology BigOperators ContDiff InnerProductSpace Convolution
namespace CoulombAtom

lemma linearMap_ne_zero_ae {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    [FiniteDimensional ℝ E] [MeasureSpace E] [BorelSpace E]
    [(volume : Measure E).IsAddHaarMeasure]
    (P : E →L[ℝ] Space) (hP : P ≠ 0) : ∀ᵐ x : E, P x ≠ 0 := by
  rw [ae_iff]
  have hk : P.toLinearMap.ker ≠ ⊤ := by
    rw [Ne, LinearMap.ker_eq_top]
    intro h
    apply hP
    ext1 x
    exact LinearMap.congr_fun h x
  have he : {a | P a = 0} = (P.toLinearMap.ker : Set E) := by
    ext x
    rfl
  simpa only [not_not, he] using
    Measure.addHaar_submodule (volume : Measure E) P.toLinearMap.ker hk

lemma configuration_ae_nonsingular (N : ℕ) :
    ∀ᵐ x : Configuration N, (∀ i, x i ≠ 0) ∧ Function.Injective x := by
  have h0 : ∀ i : Fin N, ∀ᵐ x : Configuration N, x i ≠ 0 := by
    intro i
    apply linearMap_ne_zero_ae (ContinuousLinearMap.proj i : Configuration N →L[ℝ] Space)
    intro h
    have hh := congrArg (fun F : Configuration N →L[ℝ] Space => F (direction i 0)) h
    have ht := congrArg (fun y : Space => y 0) hh
    simp [direction, EuclideanSpace.single] at ht
  have hp : ∀ i j : Fin N, ∀ᵐ x : Configuration N, i ≠ j → x i ≠ x j := by
    intro i j
    by_cases hij : i = j
    · subst j; exact Eventually.of_forall fun _ => by simp
    · have hh := linearMap_ne_zero_ae
        ((ContinuousLinearMap.proj i : Configuration N →L[ℝ] Space) - ContinuousLinearMap.proj j)
        (by
          intro h
          have hq := congrArg (fun F : Configuration N →L[ℝ] Space => F (direction i 0)) h
          have ht := congrArg (fun y : Space => y 0) hq
          simp [direction, Ne.symm hij, EuclideanSpace.single] at ht)
      filter_upwards [hh] with x hx
      exact fun _ => sub_ne_zero.mp hx
  filter_upwards [ae_all_iff.mpr h0, ae_all_iff.mpr fun i => ae_all_iff.mpr (hp i)] with x hx hxp
  refine ⟨hx, ?_⟩
  intro i j hij
  by_contra h
  exact hxp i j h hij

lemma nuclear_hardy {N : ℕ} (i : Fin N)
    {f : Configuration N → ℂ} {g : Fin 3 → Configuration N → ℂ}
    (hf : MemLp f 2) (hg : ∀ a, MemLp (g a) 2)
    (hweak : ∀ a (φ : Configuration N → ℝ), ContDiff ℝ ∞ φ → HasCompactSupport φ →
      (∫ y, f y * Complex.ofReal (lineDeriv ℝ φ y (direction i a))) =
        -(∫ y, g a y * (φ y : ℂ))) :
    Integrable (fun x => ‖f x‖ ^ 2 / ‖x i‖ ^ 2) ∧
    (∫ x, ‖f x‖ ^ 2 / ‖x i‖ ^ 2) ≤ 4 * ∑ a, ∫ x, ‖g a x‖ ^ 2 := by
  let P : Configuration N →L[ℝ] Space := ContinuousLinearMap.proj i
  have hp : ∀ a, P (direction i a) = EuclideanSpace.single a 1 := by
    intro a
    change direction i a i = _
    simp [direction]
  exact linear_hardy_integrable_bound P (direction i) hp hf hg hweak

lemma integrated_potential_stability {N M : ℕ} {Z : ℝ} (hZ : 0 ≤ Z) (hM : 2 * Z ≤ M)
    {f : Configuration N → ℂ} (hf : MemLp f 2)
    (hnu : ∀ i, Integrable (fun x => ‖f x‖ ^ 2 / ‖x i‖))
    (hrep : ∀ i j, i ≠ j → Integrable (fun x => ‖f x‖ ^ 2 / ‖x i - x j‖))
    (hH : ∀ i, Integrable (fun x => ‖f x‖ ^ 2 / ‖x i‖ ^ 2)) :
    -(1 / 8 : ℝ) * (∑ i, ∫ x, ‖f x‖ ^ 2 / ‖x i‖ ^ 2) -
      2 * Z ^ 2 * M * (∫ x, ‖f x‖ ^ 2) ≤
      -Z * (∑ i, ∫ x, ‖f x‖ ^ 2 / ‖x i‖) +
        ∑ i, ∑ j, if i < j then (∫ x, ‖f x‖ ^ 2 / ‖x i - x j‖) else 0 := by
  classical
  have hpair (i j : Fin N) : Integrable
      (fun x => if j < i then ‖f x‖ ^ 2 / ‖x i - x j‖ else 0) := by
    by_cases h : j < i
    · simpa only [h, ite_true] using hrep i j h.ne'
    · simp only [h, ite_false]; exact integrable_zero _ ℝ volume
  have hp := integral_mono_ae
    (((integrable_finset_sum _ fun i _ => hH i).const_mul (-(1 / 8 : ℝ))).sub
      (hf.norm.integrable_sq.const_mul (2 * Z ^ 2 * M)))
    (((integrable_finset_sum _ fun i _ => hnu i).const_mul (-Z)).add
      (integrable_finset_sum _ fun i _ => integrable_finset_sum _ fun j _ => hpair i j))
    (show ∀ᵐ x : Configuration N,
      -(1 / 8 : ℝ) * (∑ i, ‖f x‖ ^ 2 / ‖x i‖ ^ 2) - 2 * Z ^ 2 * M * ‖f x‖ ^ 2 ≤
        -Z * (∑ i, ‖f x‖ ^ 2 / ‖x i‖) +
          ∑ i, ∑ j, if j < i then ‖f x‖ ^ 2 / ‖x i - x j‖ else 0 from by
      filter_upwards [configuration_ae_nonsingular N] with x hx
      have hh := mul_le_mul_of_nonneg_right (potential_stability hZ hM x hx.1 hx.2)
        (sq_nonneg ‖f x‖)
      simp only [sub_mul, add_mul, pairPotential, Finset.sum_mul, ite_mul, zero_mul] at hh
      simp only [mul_assoc, Finset.sum_mul, Finset.mul_sum] at hh
      simpa only [Finset.mul_sum, div_eq_mul_inv, one_mul, mul_assoc, mul_left_comm, mul_comm] using hh)
  simp only [Pi.sub_apply, Pi.add_apply] at hp
  rw [integral_sub
    ((integrable_finset_sum _ fun i _ => hH i).const_mul (-(1 / 8 : ℝ)))
    (hf.norm.integrable_sq.const_mul (2 * Z ^ 2 * M)),
    integral_add ((integrable_finset_sum _ fun i _ => hnu i).const_mul (-Z))
    (integrable_finset_sum _ fun i _ => integrable_finset_sum _ fun j _ => hpair i j)] at hp
  simp only [integral_const_mul] at hp
  rw [integral_finset_sum _ (fun i _ => hH i), integral_finset_sum _ (fun i _ => hnu i),
    integral_finset_sum _ (fun i _ => integrable_finset_sum _ fun j _ => hpair i j)] at hp
  simp_rw [integral_finset_sum _ (fun j _ => hpair _ j)] at hp
  have he : (∑ i : Fin N, ∑ j : Fin N,
      ∫ x, if j < i then ‖f x‖ ^ 2 / ‖x i - x j‖ else 0) =
      ∑ i : Fin N, ∑ j : Fin N,
        if i < j then (∫ x, ‖f x‖ ^ 2 / ‖x i - x j‖) else 0 := by
    rw [Finset.sum_comm]
    apply Finset.sum_congr rfl
    intro i _
    apply Finset.sum_congr rfl
    intro j _
    by_cases h : i < j
    · simp only [h, ite_true]
      congr 1; funext x; rw [norm_sub_rev]
    · simp only [h, ite_false, integral_zero]
  rwa [he] at hp

theorem formEnergy_uniform_lower_bound {N M : ℕ} {Z : ℝ}
    (hZ : 0 ≤ Z) (hM : 2 * Z ≤ M) {ψ : FormVector N} (hψ : FormAdmissible ψ) :
    -2 * Z ^ 2 * M ≤ formEnergy Z ψ := by
  rcases hψ with ⟨hf, hg, hw, _, hnorm, hnu, hrep⟩
  have hh (s : Spins N) (i : Fin N) := nuclear_hardy i (hf s) (hg s i) (hw s i)
  have hp (s : Spins N) := integrated_potential_stability hZ hM (hf s) (hnu s) (hrep s)
    (fun i => (hh s i).1)
  have ht (s : Spins N) : (∑ i : Fin N, ∫ x, ‖ψ.value s x‖ ^ 2 / ‖x i‖ ^ 2) ≤
      4 * ∑ i : Fin N, ∑ a : Fin 3, ∫ x, ‖ψ.gradient s i a x‖ ^ 2 := by
    simpa only [← Finset.mul_sum] using
      Finset.sum_le_sum (s := Finset.univ) (fun i _ => (hh s i).2)
  have hps := Finset.sum_le_sum (s := Finset.univ) fun s _ => hp s
  have hts := Finset.sum_le_sum (s := Finset.univ) fun s _ => ht s
  simp only [Finset.sum_sub_distrib, Finset.sum_add_distrib, ← Finset.mul_sum, hnorm,
    mul_one] at hps hts
  unfold formEnergy
  nlinarith


end CoulombAtom
end
end PhysProof
