/-
SPDX-License-Identifier: Apache-2.0
Adapted from OpenAI math adc7f1241b42e322a6451854ab7e4b4c146bf78a,
OAI/InformationTheory/AmplitudeDamping/{Model,StateEntropy,BlockFactors,CapacityConverse}.lean.
PhysProof changes: specialize to the noiseless identity channel; use Mathlib's
positive factorization; prove operational capacity directly from a dimension bound.
See LICENSES/Apache-2.0.txt. This file retains the upstream Apache-2.0 license.
-/
import Mathlib.Analysis.Matrix.Order
import Mathlib.Analysis.Matrix.Normed
import Mathlib.Tactic
import PhysProof.Util.AssertPureKernel

/-!
# Unassisted classical capacity of the identity qubit channel

An n-qubit block has complex dimension 2^n. Encodings may be arbitrary mixed
states and the decoder is one collective POVM. There is no preshared entanglement.
The converse bounds the total success probability by dimension; the construction
encodes computational basis states and decodes in that basis with zero error.
This is an operational channel capacity statement, distinct from an entropy
formula or the full noisy amplitude-damping theorem.
-/
namespace PhysProof.Quantum.IdentityChannel
noncomputable section
open scoped BigOperators ComplexOrder MatrixOrder Matrix.Norms.Elementwise
open Matrix Filter Topology
open scoped MatrixOrder

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

def IsState (A : Matrix ι ι ℂ) : Prop := A.PosSemidef ∧ A.trace = 1

theorem spectral_weights_sum {P : Matrix ι ι ℂ} (hP : IsState P) :
    ∑ a, hP.1.isHermitian.eigenvalues a = 1 := by
  simpa using congrArg Complex.re
    (hP.1.isHermitian.trace_eq_sum_eigenvalues.symm.trans hP.2)

set_option backward.isDefEq.respectTransparency false in
theorem trace_product_nonneg {A B : Matrix ι ι ℂ}
    (hA : A.PosSemidef) (hB : B.PosSemidef) : 0 ≤ (A * B).trace.re := by
  letI := Matrix.IsHermitian.instContinuousFunctionalCalculus (n := ι) (𝕜 := ℂ)
  letI := Matrix.instNonnegSpectrumClass (n := ι) (𝕜 := ℂ)
  have hfac : ∃ X : Matrix ι ι ℂ, B = star X * X :=
    CStarAlgebra.nonneg_iff_eq_star_mul_self.mp hB.nonneg
  obtain ⟨X, hX⟩ := hfac
  have h := (hA.mul_mul_conjTranspose_same X).trace_nonneg
  rw [Matrix.trace_mul_cycle] at h
  rw [hX, Matrix.star_eq_conjTranspose]
  simpa only [Matrix.trace_mul_comm (Xᴴ * X) A] using (Complex.nonneg_iff.mp h).1

theorem trace_product_mono {P A B : Matrix ι ι ℂ} (hP : P.PosSemidef)
    (hAB : (B-A).PosSemidef) : (P*A).trace.re ≤ (P*B).trace.re := by
  have h := trace_product_nonneg hP hAB
  simpa only [Matrix.mul_sub,Matrix.trace_sub,Complex.sub_re,sub_nonneg] using h

theorem IsState.le_one {A : Matrix ι ι ℂ} (hA : IsState A) : (1-A).PosSemidef := by
  let U := hA.1.isHermitian.eigenvectorUnitary
  let l := hA.1.isHermitian.eigenvalues
  have hl : ∀ i, l i ≤ 1 := by
    intro i
    rw [← spectral_weights_sum hA]
    exact Finset.single_le_sum (fun j _ ↦ hA.1.eigenvalues_nonneg j) (Finset.mem_univ i)
  have hd : (Matrix.diagonal (fun i ↦ ((1-l i:ℝ):ℂ))).PosSemidef := by
    apply Matrix.PosSemidef.diagonal
    intro i
    change (0:ℂ) ≤ ((1-l i:ℝ):ℂ)
    exact_mod_cast sub_nonneg.mpr (hl i)
  have he : 1-A=U.val*Matrix.diagonal (fun i ↦ ((1-l i:ℝ):ℂ))*U.valᴴ := by
    have hs := hA.1.isHermitian.spectral_theorem
    rw [Unitary.conjStarAlgAut_apply] at hs
    have hd' : Matrix.diagonal (fun i ↦ ((1-l i:ℝ):ℂ))=1-Matrix.diagonal (fun i ↦ (l i:ℂ)) := by
      ext i j
      by_cases h : i=j <;> simp [h]
    rw [hd',Matrix.mul_sub,Matrix.sub_mul,Matrix.mul_one]
    have hu : U.val*U.valᴴ=1 := by
      change U.val*star U.val=1
      exact Unitary.mul_star_self_of_mem U.prop
    rw [hu]
    exact congrArg (fun M ↦ 1-M) hs
  rw [he]
  exact hd.mul_mul_conjTranspose_same _

theorem state_measurement_prob_le_trace {A D : Matrix ι ι ℂ} (hA : IsState A)
    (hD : D.PosSemidef) : (D*A).trace.re ≤ D.trace.re := by
  simpa only [Matrix.mul_one] using trace_product_mono hD hA.le_one


abbrev QMatrix (n : ℕ) := Matrix (Fin (2^n)) (Fin (2^n)) ℂ

/-- An arbitrary block encoding and a collective output POVM. -/
structure Code (n : ℕ) where
  messages : ℕ
  messages_pos : 0 < messages
  encoding : Fin messages → QMatrix n
  encoding_state : ∀ a, IsState (encoding a)
  decoding : Fin messages → QMatrix n
  decoding_pos : ∀ a, (decoding a).PosSemidef
  decoding_sum : ∑ a, decoding a = 1

def averageError {n : ℕ} (C : Code n) : ℝ :=
  1 - (∑ a, (C.decoding a * C.encoding a).trace.re) / C.messages

/-- Vanishing average error and eventual lower bounds on the rate in bits/qubit. -/
def Achievable (R : ℝ) : Prop :=
  ∃ C : (n : ℕ) → Code n,
    Tendsto (fun n => averageError (C n)) atTop (𝓝 0) ∧
    ∀ ε : ℝ, 0 < ε → ∀ᶠ n : ℕ in atTop,
      R - ε ≤ Real.log ((C n).messages : ℝ) / Real.log 2 / (n : ℝ)

def capacity : ℝ := sSup {R : ℝ | Achievable R}

theorem code_success_dim_bound {n : ℕ} (C : Code n) :
    (∑ a, (C.decoding a * C.encoding a).trace.re) ≤ (2 : ℝ)^n := by
  calc
    _ ≤ ∑ a, (C.decoding a).trace.re := Finset.sum_le_sum (fun a _ =>
      state_measurement_prob_le_trace (C.encoding_state a) (C.decoding_pos a))
    _ = _ := by
      rw [← Complex.re_sum, ← Matrix.trace_sum, C.decoding_sum, Matrix.trace_one]
      simp only [Fintype.card_fin, Nat.cast_pow, Nat.cast_ofNat]
      rw [← Complex.ofReal_ofNat, ← Complex.ofReal_pow, Complex.ofReal_re]

theorem code_messages_bound {n : ℕ} (C : Code n)
    (he : averageError C ≤ 1/2) : (C.messages : ℝ) ≤ 2 * (2 : ℝ)^n := by
  have hM : 0 < (C.messages : ℝ) := by exact_mod_cast C.messages_pos
  have hs := code_success_dim_bound C
  dsimp [averageError] at he
  have ht : (1/2 : ℝ) * C.messages ≤ ∑ a, (C.decoding a * C.encoding a).trace.re := by
    apply (le_div_iff₀ hM).mp
    linarith
  linarith

theorem code_rate_bound {n : ℕ} (hn : 0 < n) (C : Code n)
    (he : averageError C ≤ 1/2) :
    Real.log (C.messages : ℝ) / Real.log 2 / (n : ℝ) ≤ 1 + 1 / (n : ℝ) := by
  have hM : 0 < (C.messages : ℝ) := by exact_mod_cast C.messages_pos
  have hn' : 0 < (n : ℝ) := by exact_mod_cast hn
  have hlog : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have h := Real.log_le_log hM (code_messages_bound C he)
  rw [Real.log_mul (by norm_num : (2 : ℝ) ≠ 0) (by positivity), Real.log_pow] at h
  apply (div_le_iff₀ hn').mpr
  apply (div_le_iff₀ hlog).mpr
  field_simp
  nlinarith

def basisProjection {n : ℕ} (a : Fin (2^n)) : QMatrix n :=
  Matrix.diagonal (fun i => if i = a then 1 else 0)

theorem basisProjection_state {n : ℕ} (a : Fin (2^n)) : IsState (basisProjection a) := by
  constructor
  · apply Matrix.PosSemidef.diagonal
    intro i
    change (0 : ℂ) ≤ if i = a then 1 else 0
    split_ifs <;> simp
  · simp [basisProjection, Matrix.trace_diagonal]

def basisCode (n : ℕ) : Code n where
  messages := 2^n
  messages_pos := pow_pos (by norm_num) n
  encoding := basisProjection
  encoding_state := basisProjection_state
  decoding := basisProjection
  decoding_pos a := (basisProjection_state a).1
  decoding_sum := by
    ext i j
    simp [basisProjection, Matrix.sum_apply, Matrix.diagonal_apply, Matrix.one_apply]

theorem basisCode_error (n : ℕ) : averageError (basisCode n) = 0 := by
  have hdiag (a : Fin (2^n)) : (basisProjection a * basisProjection a).trace.re = 1 := by
    simp [basisProjection, Matrix.diagonal_mul_diagonal, Matrix.trace_diagonal]
  change 1 - (∑ a : Fin (2 ^ n),
    (basisProjection a * basisProjection a).trace.re) / (2 ^ n : ℕ) = 0
  simp only [hdiag, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
    nsmul_eq_mul, mul_one]
  rw [div_self (by positivity), sub_self]

theorem basisCode_rate {n : ℕ} (hn : 0 < n) :
    Real.log ((basisCode n).messages : ℝ) / Real.log 2 / (n : ℝ) = 1 := by
  have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast hn.ne'
  simp [basisCode, Real.log_pow, (Real.log_pos (by norm_num : (1 : ℝ) < 2)).ne', hn']

/-- Any vanishing-error block code has asymptotic rate at most one bit per qubit. -/
theorem achievable_le_one {R : ℝ} (hR : Achievable R) : R ≤ 1 := by
  obtain ⟨C, herr, hrate⟩ := hR
  apply le_of_forall_pos_le_add
  intro ε hε
  have he : ∀ᶠ n : ℕ in atTop, averageError (C n) ≤ 1/2 :=
    (herr.eventually (eventually_le_nhds (by norm_num : (0 : ℝ) < 1/2)))
  have hb : ∀ᶠ n : ℕ in atTop, R - ε ≤ 1 + 1 / (n : ℝ) := by
    filter_upwards [he, hrate ε hε, eventually_gt_atTop 0] with n hn hr hnpos
    exact hr.trans (code_rate_bound hnpos (C n) hn)
  have hl : Tendsto (fun n : ℕ => (1 : ℝ) + 1 / (n : ℝ)) atTop (𝓝 1) := by
    simpa using (tendsto_const_nhds (x := (1 : ℝ))).add
      (tendsto_one_div_atTop_nhds_zero_nat (𝕜 := ℝ))
  have h := ge_of_tendsto hl hb
  linarith

/-- Computational-basis coding achieves one bit per qubit with zero error. -/
theorem one_achievable : Achievable 1 := by
  refine ⟨basisCode, ?_, ?_⟩
  · simpa only [basisCode_error] using
      (tendsto_const_nhds : Tendsto (fun _ : ℕ => (0 : ℝ)) atTop (𝓝 0))
  · intro ε hε
    filter_upwards [eventually_gt_atTop 0] with n hn
    rw [basisCode_rate hn]
    linarith

/-- The operational unassisted classical capacity of the identity qubit channel. -/
theorem capacity_eq_one : capacity = 1 := by
  apply le_antisymm
  · exact csSup_le ⟨1, one_achievable⟩ (fun _ h => achievable_le_one h)
  · exact le_csSup ⟨1, fun _ h => achievable_le_one h⟩ one_achievable

assert_pure_kernel achievable_le_one
assert_pure_kernel one_achievable
assert_pure_kernel capacity_eq_one

#check code_success_dim_bound
#check code_rate_bound
assert_pure_kernel code_success_dim_bound
assert_pure_kernel code_rate_bound
assert_pure_kernel basisCode_error
end
end PhysProof.Quantum.IdentityChannel
