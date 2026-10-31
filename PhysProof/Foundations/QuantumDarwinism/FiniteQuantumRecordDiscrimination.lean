/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import QuantumInfo.Finite.POVM
import QuantumInfo.Finite.Distance.TraceDistance
import QuantumInfo.Finite.Qubit.Basic
import QuantumInfo.Finite.Unitary
import PhysProof.Util.AssertPureKernel

/- @dashboard
id: finite_quantum_record_discrimination
label: Finite quantum record discrimination
phase: 6
difficulty: hard
blocks:
blockedBy: qd_spectrum_broadcast_diagonal_approximation
desc: Actual finite Holevo–Helstrom discrimination, attaining POVM and noncommuting mixed controls.
relevance: Operational finite records; the opaque strong Darwinism specification is unchanged.
ref: Watrous, The Theory of Quantum Information, Theorem 3.4
links:
  - Watrous, The Theory of Quantum Information, Chapter 3 | https://cs.uwaterloo.ca/~watrous/TQI/TQI.3.pdf | book
integrity: 100
findings: 0
contagion: 0
---
# Finite quantum record discrimination

The inputs are actual density matrices. Outcomes are actual Born probabilities.
The trace distance is the existing half trace norm. Equal priors are explicit.
This formalizes the known Holevo–Helstrom theorem, not a new discrimination bound.
The original opaque Quantum Darwinism axiom and its entropy fields are unchanged.
-/

set_option autoImplicit false
noncomputable section
open scoped BigOperators RealInnerProductSpace Matrix ComplexOrder MatrixOrder
open HermitianMat

namespace PhysProof.QuantumDarwinism.FiniteQuantumRecordDiscrimination

variable {d : Type*} [Fintype d] [DecidableEq d]

/-- Turn an actual binary effect into a normalized binary POVM. -/
def effectPOVM (E : HermitianMat d ℂ) (h0 : 0 ≤ E) (h1 : E ≤ 1) : POVM (Fin 2) d where
  mats := ![E, 1 - E]
  nonneg := by
    intro i
    fin_cases i
    · exact h0
    · exact sub_nonneg.mpr h1
  normalized := by simp [Fin.sum_univ_two]

/-- Equal-prior success: outcome zero guesses `ρ`; outcome one guesses `σ`. -/
def binarySuccess (ρ σ : MState d) (Λ : POVM (Fin 2) d) : ℝ :=
  ((Λ.measure ρ 0 : ℝ) + (Λ.measure σ 1 : ℝ)) / 2

#check effectPOVM
#check binarySuccess

/-- Direct Hermitian spectral identity; no generic trace-norm triangle inequality. -/
theorem twice_trace_posPart (A : HermitianMat d ℂ) :
    2 * A⁺.trace = A.trace + A.mat.traceNorm := by
  rw [posPart_eq_cfc_max, trace_cfc_eq, ← sum_eigenvalues_eq_trace A,
    Matrix.traceNorm_Hermitian_eq_sum_abs_eigenvalues A.H, Finset.mul_sum,
    ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro i _
  change 2 * max (A.H.eigenvalues i) 0 = A.H.eigenvalues i + |A.H.eigenvalues i|
  by_cases h : 0 ≤ A.H.eigenvalues i
  · rw [max_eq_left h, abs_of_nonneg h]; ring
  · rw [max_eq_right (le_of_not_ge h), abs_of_neg (lt_of_not_ge h)]; ring

/-- Every effect is bounded by the actual positive spectral mass. -/
theorem effect_inner_le_posPart (A E : HermitianMat d ℂ) (h0 : 0 ≤ E) (h1 : E ≤ 1) :
    ⟪E, A⟫ ≤ A⁺.trace := by
  calc
    ⟪E, A⟫ ≤ ⟪E, A⁺⟫ := inner_mono h0 (posPart_le A)
    _ ≤ ⟪1, A⁺⟫ := inner_mono' (posPart_nonneg A) h1
    _ = _ := one_inner _

/-- The nonnegative spectral projection attains that bound. Zero eigenvalues contribute zero. -/
theorem spectral_effect_attains (A : HermitianMat d ℂ) :
    ⟪projLE 0 A, A⟫ = A⁺.trace := by
  have hm : (projLE 0 A).mat * A.mat = A⁺.mat := by
    rw [projLE_zero_cfc]
    calc
      _ = (A.cfc (fun x => if 0 ≤ x then 1 else 0)).mat * (A.cfc id).mat := by
        rw [cfc_id]
      _ = (A.cfc (fun x => (if 0 ≤ x then 1 else 0) * x)).mat :=
        (mat_cfc_mul_apply _ _ _).symm
      _ = A⁺.mat := by
        rw [posPart_eq_cfc_max]
        congr 2
        funext x
        by_cases h : 0 ≤ x
        · simp [h]
        · simp [h, max_eq_right (le_of_not_ge h)]
  rw [inner_eq_re_trace, hm, trace_eq_re_trace]

theorem difference_posPart_trace (ρ σ : MState d) :
    (ρ.M - σ.M)⁺.trace = TrDistance ρ σ := by
  have h := twice_trace_posPart (ρ.M - σ.M)
  simp only [trace_sub, ρ.tr, σ.tr, sub_self, zero_add] at h
  change _ = 1 / 2 * (ρ.M - σ.M).mat.traceNorm
  linarith

/-- The concrete spectral binary measurement, not an assumed optimal measurement. -/
def helstromPOVM (ρ σ : MState d) : POVM (Fin 2) d :=
  effectPOVM (projLE 0 (ρ.M - σ.M)) (projLE_nonneg _ _) (projLE_le_one _ _)

theorem binarySuccess_eq (ρ σ : MState d) (Λ : POVM (Fin 2) d) :
    binarySuccess ρ σ Λ = (1 + ⟪Λ.mats 0, ρ.M - σ.M⟫) / 2 := by
  have h := Λ.normalized
  simp only [Fin.sum_univ_two] at h
  have hm : Λ.mats 1 = 1 - Λ.mats 0 := by rw [← h]; abel
  change (⟪Λ.mats 0, ρ.M⟫ + ⟪Λ.mats 1, σ.M⟫) / 2 = _
  rw [hm]
  simp only [HermitianMat.inner_sub_left, HermitianMat.inner_sub_right, one_inner, σ.tr]
  ring

/-- Universal binary-POVM upper bound, with the existing half-trace-norm convention. -/
theorem binarySuccess_le (ρ σ : MState d) (Λ : POVM (Fin 2) d) :
    binarySuccess ρ σ Λ ≤ (1 + TrDistance ρ σ) / 2 := by
  have h := Λ.normalized
  simp only [Fin.sum_univ_two] at h
  have h1 : Λ.mats 0 ≤ 1 := by
    rw [← h]
    exact le_add_of_nonneg_right (Λ.nonneg 1)
  rw [binarySuccess_eq]
  have hb := effect_inner_le_posPart (ρ.M - σ.M) (Λ.mats 0) (Λ.nonneg 0) h1
  rw [difference_posPart_trace] at hb
  linarith

/-- The supplied POVM attains the upper bound for every pair of finite states. -/
theorem binarySuccess_helstrom (ρ σ : MState d) :
    binarySuccess ρ σ (helstromPOVM ρ σ) = (1 + TrDistance ρ σ) / 2 := by
  rw [binarySuccess_eq]
  change (1 + ⟪projLE 0 (ρ.M - σ.M), ρ.M - σ.M⟫) / 2 = _
  rw [spectral_effect_attains, difference_posPart_trace]

theorem binarySuccess_isGreatest (ρ σ : MState d) :
    IsGreatest {s : ℝ | ∃ Λ : POVM (Fin 2) d, binarySuccess ρ σ Λ = s}
      ((1 + TrDistance ρ σ) / 2) := by
  constructor
  · exact ⟨helstromPOVM ρ σ, binarySuccess_helstrom ρ σ⟩
  · rintro s ⟨Λ, rfl⟩
    exact binarySuccess_le ρ σ Λ

/-- The accepting effect is itself the earned spectral projection. -/
theorem helstrom_accept_projective (ρ σ : MState d) :
    (helstromPOVM ρ σ).mats 0 ^ 2 = (helstromPOVM ρ σ).mats 0 := by
  exact projLE_sq 0 (ρ.M - σ.M)

/-- An attained success cannot exceed one; this independently earns the trace-distance bound. -/
theorem binarySuccess_le_one (ρ σ : MState d) (Λ : POVM (Fin 2) d) :
    binarySuccess ρ σ Λ ≤ 1 := by
  unfold binarySuccess
  have h0 := (Λ.measure ρ 0).2.2
  have h1 := (Λ.measure σ 1).2.2
  linarith

theorem traceDistance_le_one (ρ σ : MState d) : TrDistance ρ σ ≤ 1 := by
  have h := binarySuccess_le_one ρ σ (helstromPOVM ρ σ)
  rw [binarySuccess_helstrom] at h
  linarith

/-- Perfect readout is earned by an actual POVM precisely at distance one. -/
theorem perfect_readout_iff (ρ σ : MState d) :
    (∃ Λ : POVM (Fin 2) d, (Λ.measure ρ 0 : ℝ) = 1 ∧ (Λ.measure σ 1 : ℝ) = 1) ↔
      TrDistance ρ σ = 1 := by
  constructor
  · rintro ⟨Λ, h0, h1⟩
    have h := binarySuccess_le ρ σ Λ
    simp only [binarySuccess, h0, h1] at h
    linarith [traceDistance_le_one ρ σ]
  · intro h
    refine ⟨helstromPOVM ρ σ, ?_⟩
    have hs := binarySuccess_helstrom ρ σ
    rw [h] at hs
    unfold binarySuccess at hs
    have h0 := ((helstromPOVM ρ σ).measure ρ 0).2.2
    have h1 := ((helstromPOVM ρ σ).measure σ 1).2.2
    constructor <;> linarith

/-- Identical states have no better equal-prior strategy than guessing. -/
theorem identical_control (ρ : MState d) :
    TrDistance ρ ρ = 0 ∧
    binarySuccess ρ ρ (helstromPOVM ρ ρ) = 1 / 2 ∧
    ∀ Λ : POVM (Fin 2) d, binarySuccess ρ ρ Λ = 1 / 2 := by
  have hd : TrDistance ρ ρ = 0 := by simp [TrDistance]
  refine ⟨hd, ?_, ?_⟩
  · rw [binarySuccess_helstrom, hd]; norm_num
  · intro Λ
    rw [binarySuccess_eq]
    simp

/-- A diagonal qubit of polarization `r`, including the maximally mixed endpoint. -/
def zState (r : Prob) : MState (Fin 2) :=
  MState.ofClassical (ProbDistribution.coin
    ⟨(1 + (r : ℝ)) / 2, by constructor <;> linarith [r.2.1, r.2.2]⟩)

/-- The same spectrum in the conjugate Hadamard basis. -/
def xState (r : Prob) : MState (Fin 2) := (zState r).U_conj Qubit.H

#check zState
#check xState

theorem zState_matrix (r : Prob) :
    (zState r).m = !![(1 + (r : ℂ)) / 2, 0; 0, (1 - (r : ℂ)) / 2] := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [zState, ← MState.mat_M, MState.coe_ofClassical, HermitianMat.diagonal_mat,
      Matrix.diagonal, Prob.coe_one_minus, -HermitianMat.mat_apply]
  ring

theorem xState_matrix (r : Prob) :
    (xState r).m = !![1 / 2, (r : ℂ) / 2; (r : ℂ) / 2, 1 / 2] := by
  change (Qubit.H.val * (zState r).m * Qubit.H.valᴴ) = _
  rw [zState_matrix]
  matrix_expand [Qubit.H] <;> ring

/-- Both matrices have positive determinant when `r < 1`, so these are mixed full-rank controls. -/
theorem mixed_determinants (r : Prob) :
    (zState r).m.det = (((1 - (r : ℝ)^2) / 4 : ℝ) : ℂ) ∧
    (xState r).m.det = (((1 - (r : ℝ)^2) / 4 : ℝ) : ℂ) := by
  rw [zState_matrix, xState_matrix]
  simp [Matrix.det_fin_two]
  constructor <;> ring

theorem mixed_determinants_pos (r : Prob) (hr : (r : ℝ) < 1) :
    0 < (zState r).m.det.re ∧ 0 < (xState r).m.det.re := by
  rw [(mixed_determinants r).1, (mixed_determinants r).2]
  simp only [Complex.ofReal_re]
  constructor <;> nlinarith [r.2.1]

/-- A direct matrix entry witnesses noncommutation for every nonzero polarization. -/
theorem commutator_entry (r : Prob) :
    ((zState r).m * (xState r).m - (xState r).m * (zState r).m) 0 1 =
      (((r : ℝ)^2 / 2 : ℝ) : ℂ) := by
  rw [zState_matrix, xState_matrix]
  simp
  ring

theorem states_noncommute (r : Prob) (hr : 0 < (r : ℝ)) :
    (zState r).m * (xState r).m ≠ (xState r).m * (zState r).m := by
  intro h
  have he := commutator_entry r
  rw [h, sub_self, Matrix.zero_apply] at he
  have hz := congrArg Complex.re he
  simp only [Complex.zero_re, Complex.ofReal_re] at hz
  nlinarith

/-- Direct matrix square root; no generic trace-norm optimization theorem. -/
theorem rotated_traceDistance (r : Prob) :
    TrDistance (zState r) (xState r) = (r : ℝ) * Real.sqrt (1 / 2) := by
  let A : Matrix (Fin 2) (Fin 2) ℂ := (zState r).m - (xState r).m
  let B : Matrix (Fin 2) (Fin 2) ℂ :=
    Matrix.diagonal (fun _ => (((r : ℝ) * Real.sqrt (1 / 2) : ℝ) : ℂ))
  have hb : 0 ≤ B := by
    apply Matrix.PosSemidef.nonneg
    apply Matrix.posSemidef_diagonal_iff.mpr
    intro i
    exact_mod_cast mul_nonneg r.2.1 (Real.sqrt_nonneg _)
  have hA : Aᴴ = A := (zState r).Hermitian.sub (xState r).Hermitian
  have hs : B * B = Aᴴ * A := by
    rw [hA]
    dsimp [A, B]
    rw [zState_matrix, xState_matrix]
    matrix_expand
  have hroot := CFC.sqrt_unique hs hb
  change 1 / 2 * A.traceNorm = _
  rw [Matrix.traceNorm, hroot]
  change 1 / 2 * B.trace.re = _
  simp only [B, Matrix.trace_diagonal, Fin.sum_univ_two, Complex.add_re, Complex.ofReal_re]
  ring

/-- A concrete mixed noncommuting pair, with strictly imperfect optimal readout. -/
theorem mixed_noncommuting_control :
    let r : Prob := ⟨1 / 2, by constructor <;> norm_num⟩
    0 < (zState r).m.det.re ∧ 0 < (xState r).m.det.re ∧
    (zState r).m * (xState r).m ≠ (xState r).m * (zState r).m ∧
    TrDistance (zState r) (xState r) = Real.sqrt (1 / 2) / 2 ∧
    binarySuccess (zState r) (xState r) (helstromPOVM (zState r) (xState r)) =
      1 / 2 + Real.sqrt (1 / 2) / 4 ∧
    ∀ Λ : POVM (Fin 2) (Fin 2), binarySuccess (zState r) (xState r) Λ < 1 := by
  dsimp only
  let r : Prob := ⟨1 / 2, by constructor <;> norm_num⟩
  have hdet := mixed_determinants_pos r (by norm_num [r])
  have hd := rotated_traceDistance r
  have hn := states_noncommute r (by norm_num [r])
  refine ⟨hdet.1, hdet.2, hn, ?_, ?_, ?_⟩
  · simpa [r, div_eq_mul_inv, mul_comm] using hd
  · rw [binarySuccess_helstrom, rotated_traceDistance]
    dsimp [r]
    ring
  · intro Λ
    have h := binarySuccess_le (zState r) (xState r) Λ
    rw [rotated_traceDistance] at h
    have hs : Real.sqrt (1 / 2) < 1 := by
      nlinarith [Real.sq_sqrt (show (0 : ℝ) ≤ 1 / 2 by norm_num), Real.sqrt_nonneg (1 / 2)]
    dsimp [r] at h
    linarith

/-- Zero polarization gives the same maximally mixed matrix in both bases. -/
theorem zero_polarization_control :
    zState 0 = xState 0 ∧ TrDistance (zState 0) (xState 0) = 0 := by
  constructor
  · apply MState.ext
    apply Subtype.ext
    change (zState 0).m = (xState 0).m
    rw [zState_matrix, xState_matrix]
    norm_num
  · rw [rotated_traceDistance]
    simp

/-- Two orthogonal basis records, realized as actual states and a concrete binary effect. -/
def basisZero : MState (Fin 2) := MState.ofClassical (ProbDistribution.coin 1)
def basisOne : MState (Fin 2) := MState.ofClassical (ProbDistribution.coin 0)

def basisPOVM : POVM (Fin 2) (Fin 2) :=
  effectPOVM (HermitianMat.diagonal ℂ ![1, 0])
    (by
      apply HermitianMat.zero_le_iff.mpr
      apply Matrix.posSemidef_diagonal_iff.mpr
      intro i
      fin_cases i <;> norm_num)
    (by
      apply sub_nonneg.mp
      have he : (1 : HermitianMat (Fin 2) ℂ) - HermitianMat.diagonal ℂ ![1, 0] =
          HermitianMat.diagonal ℂ ![0, 1] := by
        ext i j
        fin_cases i <;> fin_cases j <;>
          norm_num [HermitianMat.mat_sub, HermitianMat.mat_one,
            HermitianMat.diagonal_mat, Matrix.diagonal, -HermitianMat.mat_apply, Matrix.one_apply]
      rw [he]
      apply HermitianMat.zero_le_iff.mpr
      apply Matrix.posSemidef_diagonal_iff.mpr
      intro i
      fin_cases i <;> norm_num)

theorem orthogonal_control :
    (basisPOVM.measure basisZero 0 : ℝ) = 1 ∧
    (basisPOVM.measure basisOne 1 : ℝ) = 1 ∧ TrDistance basisZero basisOne = 1 := by
  have h0 : (basisPOVM.measure basisZero 0 : ℝ) = 1 := by
    change ⟪basisPOVM.mats 0, basisZero.M⟫ = 1
    rw [HermitianMat.inner_eq_re_trace]
    norm_num [basisPOVM, effectPOVM, basisZero, MState.coe_ofClassical,
      HermitianMat.diagonal_mat, Matrix.diagonal_mul_diagonal, Matrix.trace_diagonal,
      Fin.sum_univ_two, -HermitianMat.mat_apply, -MState.mat_M]
  have h1 : (basisPOVM.measure basisOne 1 : ℝ) = 1 := by
    change ⟪basisPOVM.mats 1, basisOne.M⟫ = 1
    rw [HermitianMat.inner_eq_re_trace]
    norm_num [basisPOVM, effectPOVM, basisOne, MState.coe_ofClassical,
      HermitianMat.mat_sub, HermitianMat.mat_one,
      HermitianMat.diagonal_mat, Matrix.diagonal, Matrix.trace, Matrix.mul_apply,
      Fin.sum_univ_two, Matrix.one_apply, -HermitianMat.mat_apply, -MState.mat_M]
  exact ⟨h0, h1, (perfect_readout_iff basisZero basisOne).mp ⟨basisPOVM, h0, h1⟩⟩

assert_pure_kernel effectPOVM
assert_pure_kernel helstromPOVM
assert_pure_kernel twice_trace_posPart
assert_pure_kernel effect_inner_le_posPart
assert_pure_kernel spectral_effect_attains
assert_pure_kernel difference_posPart_trace
assert_pure_kernel binarySuccess_eq
assert_pure_kernel binarySuccess_le
assert_pure_kernel binarySuccess_helstrom
assert_pure_kernel binarySuccess_isGreatest
assert_pure_kernel helstrom_accept_projective
assert_pure_kernel binarySuccess_le_one
assert_pure_kernel traceDistance_le_one
assert_pure_kernel perfect_readout_iff
assert_pure_kernel identical_control
assert_pure_kernel zState_matrix
assert_pure_kernel xState_matrix
assert_pure_kernel mixed_determinants
assert_pure_kernel mixed_determinants_pos
assert_pure_kernel commutator_entry
assert_pure_kernel states_noncommute
assert_pure_kernel rotated_traceDistance
assert_pure_kernel mixed_noncommuting_control
assert_pure_kernel zero_polarization_control
assert_pure_kernel basisPOVM
assert_pure_kernel orthogonal_control

#print axioms twice_trace_posPart
#print axioms spectral_effect_attains
#print axioms binarySuccess_le
#print axioms binarySuccess_helstrom
#print axioms binarySuccess_isGreatest
#print axioms perfect_readout_iff
#print axioms identical_control
#print axioms mixed_determinants_pos
#print axioms states_noncommute
#print axioms rotated_traceDistance
#print axioms mixed_noncommuting_control
#print axioms zero_polarization_control
#print axioms orthogonal_control

end PhysProof.QuantumDarwinism.FiniteQuantumRecordDiscrimination
