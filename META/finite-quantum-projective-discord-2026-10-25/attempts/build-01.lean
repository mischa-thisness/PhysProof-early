/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcastConditionalIndependence
import Mathlib.Topology.Algebra.Star.Unitary

/- @dashboard
id: finite_quantum_projective_discord
label: Actual optimized projective discord
phase: 6
difficulty: hard
blocks:
blockedBy: spectrum_broadcast_conditional_independence
desc: Actual measurement information has an attained optimum over all unitary bases.
relevance: Supplies measured conditional entropy without altering the original opaque QD interface.
integrity: 100
findings: 0
contagion: 0
---
Measurements act on the first factor. Swap the state to measure the other side.
The optimization is over complete rank-one projective measurements, not arbitrary
POVMs. No converse classicality classification or common-pointer claim is made.
-/

set_option autoImplicit false
noncomputable section
open scoped BigOperators RealInnerProductSpace Matrix ComplexOrder MatrixOrder Kronecker

namespace PhysProof.QuantumDarwinism.FiniteQuantumProjectiveDiscord
open SpectrumBroadcastInformationLoss SpectrumBroadcastPointerDephasing
open SpectrumBroadcastQuantumCriterion FiniteQuantumHolevoSaturation
open SpectrumBroadcastDiagonalCriterion

variable {a b : Type*} [Fintype a] [DecidableEq a] [Fintype b] [DecidableEq b]

/-- Apply a basis-changing unitary only to the measured factor. -/
def liftedUnitary (U : Matrix.unitaryGroup a ℂ) : Matrix.unitaryGroup (a × b) ℂ :=
  ⟨(U : Matrix a a ℂ) ⊗ₖ (1 : Matrix b b ℂ),
    Matrix.kronecker_mem_unitary U.property (by simp)⟩

/-- The actual density matrix before the coordinate projective measurement. -/
def rotated (ρ : MState (a × b)) (U : Matrix.unitaryGroup a ℂ) : MState (a × b) :=
  ρ.U_conj (liftedUnitary U)

theorem rotated_apply (ρ : MState (a × b)) (U : Matrix.unitaryGroup a ℂ)
    (i j : a) (x y : b) :
    (rotated ρ U).m (i,x) (j,y) =
      ∑ k, ∑ l, U.val i k * ρ.m (k,x) (l,y) * star (U.val j l) := by
  change (((U.val ⊗ₖ (1 : Matrix b b ℂ)) * ρ.m) *
    (U.val ⊗ₖ (1 : Matrix b b ℂ)).conjTranspose) (i,x) (j,y) = _
  simp only [Matrix.mul_apply, Fintype.sum_prod_type, Matrix.kroneckerMap_apply,
    Matrix.conjTranspose_apply, Matrix.one_apply, mul_ite, mul_one, mul_zero,
    star_ite, star_one, star_zero, ite_mul, zero_mul, Finset.sum_ite_eq',
    Finset.sum_ite_eq, Finset.sum_mul]
  rw [Finset.sum_comm]

theorem rotated_traceRight (ρ : MState (a × b)) (U : Matrix.unitaryGroup a ℂ) :
    (rotated ρ U).traceRight = ρ.traceRight.U_conj U := by
  apply MState.ext_m
  ext i j
  change (∑ x, (rotated ρ U).m (i,x) (j,x)) =
    (U.val * ρ.traceRight.m * U.val.conjTranspose) i j
  simp_rw [rotated_apply, Matrix.mul_apply, Matrix.conjTranspose_apply,
    Finset.sum_mul]
  change (∑ x, ∑ k, ∑ l, U.val i k * ρ.m (k,x) (l,x) * star (U.val j l)) =
    ∑ l, ∑ k, U.val i k * (∑ x, ρ.m (k,x) (l,x)) * star (U.val j l)
  simp_rw [Finset.mul_sum, Finset.sum_mul]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro k hk
  rw [Finset.sum_comm]
  conv_rhs => rw [Finset.sum_comm]

theorem rotated_traceLeft (ρ : MState (a × b)) (U : Matrix.unitaryGroup a ℂ) :
    (rotated ρ U).traceLeft = ρ.traceLeft := by
  apply MState.ext_m
  ext x y
  change (∑ i, (rotated ρ U).m (i,x) (i,y)) = ∑ k, ρ.m (k,x) (k,y)
  simp_rw [rotated_apply]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro k hk
  rw [Finset.sum_comm]
  have hu (l : a) : (∑ i, star (U.val i l) * U.val i k) = if l = k then 1 else 0 := by
    have h := congrArg (fun M : Matrix a a ℂ => M l k) U.property.1
    simpa only [Matrix.mul_apply, Matrix.star_apply, Matrix.one_apply] using h
  calc
    (∑ l, ∑ i, U.val i k * ρ.m (k,x) (l,y) * star (U.val i l)) =
        ∑ l, ρ.m (k,x) (l,y) * (∑ i, star (U.val i l) * U.val i k) := by
      congr 1; ext l; rw [Finset.mul_sum]; congr 1; ext i; ring
    _ = ρ.m (k,x) (k,y) := by simp_rw [hu]; simp

theorem rotated_entropy (ρ : MState (a × b)) (U : Matrix.unitaryGroup a ℂ) :
    Sᵥₙ (rotated ρ U) = Sᵥₙ ρ := by
  simp [rotated, Sᵥₙ]

theorem rotated_information (ρ : MState (a × b)) (U : Matrix.unitaryGroup a ℂ) :
    qMutualInfo (rotated ρ U) = qMutualInfo ρ := by
  simp only [qMutualInfo,rotated_traceLeft,rotated_traceRight,rotated_entropy]
  simp [Sᵥₙ]

theorem rotated_one (ρ : MState (a × b)) : rotated ρ 1 = ρ := by
  apply MState.ext_m
  ext ⟨i,x⟩ ⟨j,y⟩
  simp [rotated_apply, Matrix.one_apply]

/-- Actual measured mutual information in a chosen complete projective basis. -/
def projectiveInformation (ρ : MState (a × b)) (U : Matrix.unitaryGroup a ℂ) : ℝ :=
  qMutualInfo (pointerDephase (rotated ρ U))

/-- Information lost by this particular measurement; natural logarithms throughout. -/
def projectiveLoss (ρ : MState (a × b)) (U : Matrix.unitaryGroup a ℂ) : ℝ :=
  qMutualInfo ρ - projectiveInformation ρ U

theorem projectiveInformation_born (ρ : MState (a × b)) (U : Matrix.unitaryGroup a ℂ) :
    projectiveInformation ρ U = Sᵥₙ ρ.traceLeft -
      ∑ k, (pointerPrior (rotated ρ U) k : ℝ) *
        Sᵥₙ (pointerConditional (rotated ρ U) k) := by
  have hm := congrArg MState.traceLeft (pointerDephase_eq_cq (rotated ρ U))
  rw [dephase_traceLeft,rotated_traceLeft] at hm
  rw [projectiveInformation,pointerDephase_eq_cq,cq_mutualInfo_eq_holevo,holevoInformation]
  rw [← hm]

theorem projectiveInformation_nonneg (ρ : MState (a × b)) (U : Matrix.unitaryGroup a ℂ) :
    0 ≤ projectiveInformation ρ U := mutualInfo_nonneg _

theorem projectiveInformation_le (ρ : MState (a × b)) (U : Matrix.unitaryGroup a ℂ) :
    projectiveInformation ρ U ≤ qMutualInfo ρ := by
  simpa only [projectiveInformation,rotated_information] using
    pointer_measurement_information_le (rotated ρ U)

theorem projectiveInformation_le_entropy (ρ : MState (a × b)) (U : Matrix.unitaryGroup a ℂ) :
    projectiveInformation ρ U ≤ Sᵥₙ ρ.traceLeft := by
  rw [projectiveInformation_born]
  exact sub_le_self _ (Finset.sum_nonneg fun k _ =>
    mul_nonneg (pointerPrior (rotated ρ U) k).2.1 (Sᵥₙ_nonneg _))

theorem projectiveLoss_bounds (ρ : MState (a × b)) (U : Matrix.unitaryGroup a ℂ) :
    0 ≤ projectiveLoss ρ U ∧ projectiveLoss ρ U ≤ qMutualInfo ρ := by
  constructor
  · exact sub_nonneg.mpr (projectiveInformation_le ρ U)
  · exact sub_le_self _ (projectiveInformation_nonneg ρ U)

#check projectiveInformation_born
assert_pure_kernel rotated_traceLeft
assert_pure_kernel rotated_traceRight
assert_pure_kernel projectiveInformation_born
#print axioms projectiveInformation_born
end PhysProof.QuantumDarwinism.FiniteQuantumProjectiveDiscord
