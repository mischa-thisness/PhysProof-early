import Mathlib.Analysis.CStarAlgebra.Unitary.Span
import Mathlib.Analysis.CStarAlgebra.Unitary.Connected
import PhysProof.Util.AssertPureKernel

/-!
# Four actual exponentials with a uniform coefficient bound

Normalization by twice the operator norm keeps the constructed unitaries away
from the logarithm's cut. Every logarithm and exponential lives in the same
C-star algebra as the input. No logarithm of an arbitrary unitary is assumed.
-/

noncomputable section
open Complex selfAdjoint Unitary
open scoped ComplexStarModule

namespace PhysProof.FourExponentialDecomposition
variable {A : Type*} [CStarAlgebra A]

/-- A unitary with real part of norm at most one half lies inside the logarithm chart. -/
theorem norm_sub_one_lt_two (u : unitary A) (hu : ‖ℜ (u : A)‖ ≤ 1 / 2) :
    ‖(u : A) - 1‖ < 2 := by
  nontriviality A
  have he : star ((u : A) - 1) * ((u : A) - 1) =
      (2 : ℝ) • (1 - (ℜ (u : A) : A)) := by
    rw [star_sub, star_one, sub_mul, mul_sub, Unitary.coe_star_mul_self,
      mul_one, one_mul, realPart_apply_coe]
    module
  have hn : ‖(u : A) - 1‖ ^ 2 ≤ 3 := by
    calc
      _ = ‖star ((u : A) - 1) * ((u : A) - 1)‖ := by
        rw [CStarRing.norm_star_mul_self, pow_two]
      _ = 2 * ‖1 - (ℜ (u : A) : A)‖ := by rw [he, norm_smul]; norm_num
      _ ≤ 2 * (1 + ‖ℜ (u : A)‖) := by
        gcongr
        simpa only [norm_one, AddSubgroupClass.coe_norm] using! norm_sub_le (1 : A) (ℜ (u : A))
      _ ≤ 3 := by linarith
  nlinarith [norm_nonneg ((u : A) - 1)]

/-- The same strict chart bound holds for the inverse unitary. -/
theorem norm_star_sub_one_lt_two (u : unitary A) (hu : ‖(u : A) - 1‖ < 2) :
    ‖((star u : unitary A) : A) - 1‖ < 2 := by
  rw [Unitary.coe_star, show star (u : A) - 1 = star ((u : A) - 1) by
    rw [star_sub, star_one], norm_star]
  exact hu

section Ordered
variable [PartialOrder A] [StarOrderedRing A]

/-- The normalized construction produces four actual exponential unitaries. -/
theorem exists_four_exponentials_ordered (x : A) :
    ∃ c : Fin 4 → ℂ, ∃ h : Fin 4 → selfAdjoint A,
      x = ∑ i, c i • (expUnitary (h i) : A) ∧ ∀ i, ‖c i‖ ≤ ‖x‖ := by
  by_cases hx : x = 0
  · subst x
    exact ⟨0, 0, by simp⟩
  have hn : 0 < ‖x‖ := norm_pos_iff.mpr hx
  let y : A := (2 * ‖x‖)⁻¹ • x
  have hy : ‖y‖ = 1 / 2 := by
    dsimp [y]
    rw [norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr (by positivity))]
    field_simp
  have hr : ‖ℜ y‖ ≤ 1 / 2 := (realPart.norm_le y).trans_eq hy
  have hi : ‖ℑ y‖ ≤ 1 / 2 := (imaginaryPart.norm_le y).trans_eq hy
  let u := selfAdjoint.unitarySelfAddISMul (ℜ y) (hr.trans (by norm_num : (1 / 2 : ℝ) ≤ 1))
  let v := selfAdjoint.unitarySelfAddISMul (ℑ y) (hi.trans (by norm_num : (1 / 2 : ℝ) ≤ 1))
  have hur : ℜ (u : A) = ℜ y := realPart_unitarySelfAddISMul _ _
  have hvr : ℜ (v : A) = ℑ y := realPart_unitarySelfAddISMul _ _
  have hu : ‖(u : A) - 1‖ < 2 := norm_sub_one_lt_two u (by rw [hur]; exact hr)
  have hv : ‖(v : A) - 1‖ < 2 := norm_sub_one_lt_two v (by rw [hvr]; exact hi)
  have htwo (w : unitary A) : (w + star w : A) = (2 : ℝ) • (ℜ (w : A) : A) := by
    rw [realPart_apply_coe, smul_smul]
    norm_num
  have hs : (u + star u + I • (v + star v) : A) = (2 : ℝ) • y := by
    rw [htwo u, htwo v, smul_comm I (2 : ℝ), ← smul_add, hur, hvr,
      realPart_add_I_smul_imaginaryPart]
  have hxrep : x = ‖x‖ • (u + star u + I • (v + star v) : A) := by
    rw [hs, smul_smul]
    dsimp [y]
    rw [smul_smul]
    have he : ‖x‖ * 2 * (2 * ‖x‖)⁻¹ = 1 := by field_simp
    rw [he, one_smul]
  refine ⟨![(‖x‖ : ℂ), (‖x‖ : ℂ), (‖x‖ : ℂ) * I, (‖x‖ : ℂ) * I],
    ![argSelfAdjoint u, argSelfAdjoint (star u), argSelfAdjoint v, argSelfAdjoint (star v)], ?_, ?_⟩
  · rw [Fin.sum_univ_four]
    change x = (‖x‖ : ℂ) • (expUnitary (argSelfAdjoint u) : A) +
      (‖x‖ : ℂ) • (expUnitary (argSelfAdjoint (star u)) : A) +
      ((‖x‖ : ℂ) * I) • (expUnitary (argSelfAdjoint v) : A) +
      ((‖x‖ : ℂ) * I) • (expUnitary (argSelfAdjoint (star v)) : A)
    rw [expUnitary_argSelfAdjoint hu,
      expUnitary_argSelfAdjoint (norm_star_sub_one_lt_two u hu),
      expUnitary_argSelfAdjoint hv,
      expUnitary_argSelfAdjoint (norm_star_sub_one_lt_two v hv)]
    apply hxrep.trans
    simp only [← Complex.coe_smul]
    module
  · intro i
    fin_cases i <;> simp [Complex.norm_I]

end Ordered

/-- Every element is a sum of four exponentials in its own algebra, with total coefficient norm
at most four times its norm. No connectedness of the entire unitary group is required. -/
theorem exists_four_exponentials (x : A) :
    ∃ c : Fin 4 → ℂ, ∃ h : Fin 4 → selfAdjoint A,
      x = ∑ i, c i • (expUnitary (h i) : A) ∧ ∀ i, ‖c i‖ ≤ ‖x‖ := by
  let _ := CStarAlgebra.spectralOrder
  let _ := CStarAlgebra.spectralOrderedRing
  exact exists_four_exponentials_ordered x

/-- The coefficient bound is the uniform factor four used in finite-vector approximation. -/
theorem coefficient_sum_le {x : A} {c : Fin 4 → ℂ} (hc : ∀ i, ‖c i‖ ≤ ‖x‖) :
    ∑ i, ‖c i‖ ≤ 4 * ‖x‖ := by
  calc
    _ ≤ ∑ _ : Fin 4, ‖x‖ := Finset.sum_le_sum fun i _ => hc i
    _ = _ := by simp

/-- The logarithm-chart premise is substantive: the negative identity is at the excluded edge. -/
theorem negative_identity_control :
    (-1 : ℂ) ∈ unitary ℂ ∧ ‖(-1 : ℂ) - 1‖ = 2 := by
  norm_num [Unitary.mem_iff, Complex.norm_def]

#check @exists_four_exponentials
assert_pure_kernel norm_sub_one_lt_two
assert_pure_kernel norm_star_sub_one_lt_two
assert_pure_kernel exists_four_exponentials_ordered
assert_pure_kernel exists_four_exponentials
assert_pure_kernel coefficient_sum_le
assert_pure_kernel negative_identity_control
#print axioms norm_sub_one_lt_two
#print axioms exists_four_exponentials
#print axioms negative_identity_control

end PhysProof.FourExponentialDecomposition
