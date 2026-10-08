import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Tactic
import PhysProof.Util.AssertPureKernel

/-!
# Scalar activation estimates for the Wilson strong-coupling road

For a normalized plaquette action `s ∈ [0,2]`, its weight splits into a
constant inactive weight and a nonnegative activated contribution. The local
activation probability is bounded by `1 - exp (-2β) ≤ 2β` for `β ≥ 0`.

These are scalar estimates. No independent percolation domination, gauge
covariance bound, graph degree, or mass gap is assumed to follow automatically.
The Wilson trace bound and the joint-measure comparison remain separate tasks.
-/

noncomputable section
namespace PhysProof.ActivatedPlaquette

/-- Nonnegative excess over the uniform inactive weight when `β ≥ 0`, `s ≤ 2`. -/
def activity (β s : ℝ) : ℝ := Real.exp (β * (2 - s)) - 1

/-- Conditional activated fraction of this one-plaquette expansion. -/
def activationProbability (β s : ℝ) : ℝ := 1 - Real.exp (-β * (2 - s))

theorem weight_split (β s : ℝ) :
    Real.exp (-β * s) = Real.exp (-2 * β) * (1 + activity β s) := by
  have he : 1 + activity β s = Real.exp (β * (2 - s)) := by unfold activity; ring
  rw [he, ← Real.exp_add]
  congr 1
  ring

theorem activity_nonneg {β s : ℝ} (hβ : 0 ≤ β) (hs : s ≤ 2) :
    0 ≤ activity β s := by
  exact sub_nonneg.mpr (Real.one_le_exp_iff.mpr (mul_nonneg hβ (sub_nonneg.mpr hs)))

theorem activationProbability_eq_ratio (β s : ℝ) :
    activationProbability β s = activity β s / (1 + activity β s) := by
  simp only [activationProbability, activity]
  rw [neg_mul, Real.exp_neg]
  field_simp
  ring

theorem activationProbability_nonneg {β s : ℝ} (hβ : 0 ≤ β) (hs : s ≤ 2) :
    0 ≤ activationProbability β s := by
  apply sub_nonneg.mpr
  apply Real.exp_le_one_iff.mpr
  nlinarith [mul_nonneg hβ (sub_nonneg.mpr hs)]

theorem activationProbability_le_uniform {β s : ℝ} (hβ : 0 ≤ β) (hs : 0 ≤ s) :
    activationProbability β s ≤ 1 - Real.exp (-2 * β) := by
  unfold activationProbability
  have h := Real.exp_le_exp.mpr (show -2 * β ≤ -β * (2 - s) by nlinarith)
  linarith

theorem uniformActivation_le_two_mul (β : ℝ) :
    1 - Real.exp (-2 * β) ≤ 2 * β := by
  linarith [Real.add_one_le_exp (-2 * β)]

/-- A sufficient scalar smallness condition once an actual degree bound is proved. -/
theorem degree_weight_lt_one {β degree : ℝ} (hd : 0 < degree)
    (hβ : β < 1 / (2 * degree)) :
    degree * (1 - Real.exp (-2 * β)) < 1 := by
  have hsmall := (lt_div_iff₀ (show 0 < 2 * degree by positivity)).mp hβ
  have hbound := mul_le_mul_of_nonneg_left (uniformActivation_le_two_mul β) hd.le
  nlinarith

#check weight_split
#check degree_weight_lt_one
example : (8 : ℝ) * (1 - Real.exp (-2 * (1 / 32))) < 1 :=
  degree_weight_lt_one (by norm_num) (by norm_num)

assert_pure_kernel weight_split
assert_pure_kernel activationProbability_eq_ratio
assert_pure_kernel degree_weight_lt_one
end PhysProof.ActivatedPlaquette
