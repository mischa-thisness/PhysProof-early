import PhysProof.Physics.Quantum.BellTheorem
import PhysProof.Physics.Quantum.EntangledGames
import PhysProof.Util.AssertPureKernel

/-!
# The singlet correlation from state amplitudes and observables

Real amplitudes are a closed subcase of complex quantum amplitudes. We give
an explicit unit singlet vector and real symmetric involutions representing
spin measurements in the x–z plane. Their tensor-product Born expectation
is the cosine correlation used in BellTheorem. No hidden-variable model is
assumed, and the general entangled-game repetition theorem is not imported.
-/
noncomputable section
namespace PhysProof.SingletBorn
open scoped BigOperators

/-- The unit singlet in the ordered two-qubit computational basis. -/
def singlet (i : Fin 2 × Fin 2) : ℝ :=
  if i = (0, 1) then 1 / Real.sqrt 2 else
  if i = (1, 0) then -(1 / Real.sqrt 2) else 0

/-- Spin observable cos θ σz + sin θ σx, with outcomes ±1. -/
def axis (θ : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  !![Real.cos θ, Real.sin θ; Real.sin θ, -Real.cos θ]

/-- Real-amplitude specialization of the tensor-product Born expectation. -/
def expectation (a b : ℝ) : ℝ :=
  ∑ i : Fin 2 × Fin 2, ∑ j : Fin 2 × Fin 2,
    singlet i * (axis a i.1 j.1 * axis b i.2 j.2) * singlet j

theorem singlet_unit : ∑ i : Fin 2 × Fin 2, singlet i ^ 2 = 1 := by
  have h := Real.sq_sqrt (show (0 : ℝ) ≤ 2 by norm_num)
  have hn : Real.sqrt 2 ≠ 0 := ne_of_gt (Real.sqrt_pos.mpr (by norm_num))
  simp [singlet, Fintype.sum_prod_type, Fin.sum_univ_two]
  field_simp
  nlinarith

theorem axis_symmetric (θ : ℝ) : (axis θ).transpose = axis θ := by
  ext i j
  fin_cases i <;> fin_cases j <;> rfl

theorem axis_sq (θ : ℝ) : axis θ * axis θ = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [axis, Matrix.mul_apply, Fin.sum_univ_two] <;>
    nlinarith [Real.sin_sq_add_cos_sq θ]

theorem expectation_eq_neg_cos (a b : ℝ) : expectation a b = -Real.cos (a - b) := by
  have h := Real.sq_sqrt (show (0 : ℝ) ≤ 2 by norm_num)
  have hn : Real.sqrt 2 ≠ 0 := ne_of_gt (Real.sqrt_pos.mpr (by norm_num))
  simp [expectation, singlet, axis, Fintype.sum_prod_type, Fin.sum_univ_two,
    Real.cos_sub]
  field_simp
  rw [h]
  ring

theorem expectation_eq_bell_correlation (a b : ℝ) :
    expectation a b = quantumCorrelation_singlet a b :=
  expectation_eq_neg_cos a b

#check expectation_eq_neg_cos
example : expectation 0 0 = -1 := by rw [expectation_eq_neg_cos]; norm_num
assert_pure_kernel singlet_unit
assert_pure_kernel axis_sq
assert_pure_kernel expectation_eq_neg_cos
assert_pure_kernel expectation_eq_bell_correlation
end PhysProof.SingletBorn
