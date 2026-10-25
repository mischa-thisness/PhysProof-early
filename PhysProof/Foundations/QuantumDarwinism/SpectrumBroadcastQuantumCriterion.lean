/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Foundations.QuantumDarwinism.FiniteQuantumRecordNondisturbance
import QuantumInfo.Finite.Entropy.Relative
import PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcastDiagonalCriterion

/- @dashboard
id: spectrum_broadcast_quantum_criterion
label: Quantum entropy and product criterion
phase: 6
difficulty: very-hard
blocks:
blockedBy: finite_quantum_record_nondisturbance
desc: Actual quantum relative entropy, marginal products and fixed-pointer SBS.
relevance: Earns independence from entropy equality with singular supports retained.
integrity: 100
findings: 0
contagion: 0
---
# Quantum entropy and actual products

The original opaque Quantum Darwinism interfaces remain unchanged. The proofs
here use actual finite density matrices and retain zero eigenvalues explicitly.
Neither admitted quantum DPI nor joint convexity is used.
-/

set_option autoImplicit false
noncomputable section
open scoped BigOperators RealInnerProductSpace Matrix ComplexOrder Kronecker
open HermitianMat

namespace PhysProof.QuantumDarwinism.SpectrumBroadcastQuantumCriterion
open SpectrumBroadcastDiagonalCriterion FiniteQuantumPerfectRecords
open FiniteQuantumRecordDiscrimination
open PhysProof.InformationTheory

variable {d : Type*} [Fintype d] [DecidableEq d]

/-- The actual change of orthonormal eigenbasis between two Hermitian matrices. -/
def overlapUnitary (A B : HermitianMat d ℂ) : Matrix.unitaryGroup d ℂ :=
  star A.H.eigenvectorUnitary * B.H.eigenvectorUnitary

/-- Squared spectral overlaps, with both row and column sums equal to one. -/
def spectralWeight (A B : HermitianMat d ℂ) (i j : d) : ℝ :=
  ‖overlapUnitary A B i j‖ ^ 2

theorem spectralWeight_nonneg (A B : HermitianMat d ℂ) (i j : d) :
    0 ≤ spectralWeight A B i j := sq_nonneg _

theorem spectralWeight_row (A B : HermitianMat d ℂ) (i : d) :
    ∑ j, spectralWeight A B i j = 1 := by
  apply Matrix.unitary_row_sum_norm_sq
  exact Unitary.coe_mul_star_self (overlapUnitary A B)

theorem spectralWeight_col (A B : HermitianMat d ℂ) (j : d) :
    ∑ i, spectralWeight A B i j = 1 := by
  apply Matrix.unitary_col_sum_norm_sq
  exact Unitary.coe_star_mul_self (overlapUnitary A B)

theorem inner_conj_left (A B : HermitianMat d ℂ) (U : Matrix.unitaryGroup d ℂ) :
    ⟪A.conj U.val, B⟫ = ⟪A, B.conj U.val.conjTranspose⟫ := by
  simp only [inner_eq_re_trace, conj_apply_mat, Matrix.conjTranspose_conjTranspose]
  congr 1
  rw [Matrix.mul_assoc, Matrix.trace_mul_cycle]
  simpa only [Matrix.mul_assoc] using
    Matrix.trace_mul_comm (U.val.conjTranspose * B.mat * U.val) A.mat

theorem inner_diagonal_conj (a b : d → ℝ) (C : Matrix d d ℂ) :
    ⟪diagonal ℂ a, (diagonal ℂ b).conj C⟫ =
      ∑ i, ∑ j, a i * b j * ‖C i j‖ ^ 2 := by
  have ht : ((diagonal ℂ a).mat * ((diagonal ℂ b).conj C).mat).trace =
      ∑ i, ∑ j, ((a i * b j : ℝ) : ℂ) * (C i j * star (C i j)) := by
    simp only [conj_apply_mat, diagonal_mat]
    suffices hh : (∑ i, (a i : ℂ) * ∑ j, C i j * (b j : ℂ) * star (C i j)) =
        ∑ i, ∑ j, (a i : ℂ) * (b j : ℂ) * (C i j * star (C i j)) by
      simpa [Matrix.trace, Matrix.mul_apply, Matrix.diagonal, Finset.sum_ite_eq] using hh
    simp only [Finset.mul_sum]
    exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring
  rw [inner_eq_re_trace, ht]
  simp [Complex.mul_conj, Complex.normSq_eq_norm_sq, -Complex.ofReal_pow]

/-- Spectral functional calculus uses the original eigenbases, including repeated eigenvalues. -/
theorem inner_cfc_spectral (A B : HermitianMat d ℂ) (f g : ℝ → ℝ) :
    ⟪A.cfc f, B.cfc g⟫ = ∑ i, ∑ j,
      f (A.H.eigenvalues i) * g (B.H.eigenvalues j) * spectralWeight A B i j := by
  have hf : A.cfc f = (diagonal ℂ (f ∘ A.H.eigenvalues)).conj A.H.eigenvectorUnitary := by
    conv_lhs => rw [A.eq_conj_diagonal]
    rw [cfc_conj_unitary, cfc_diagonal]
  have hg : B.cfc g = (diagonal ℂ (g ∘ B.H.eigenvalues)).conj B.H.eigenvectorUnitary := by
    conv_lhs => rw [B.eq_conj_diagonal]
    rw [cfc_conj_unitary, cfc_diagonal]
  rw [hf, hg, inner_conj_left, conj_conj, inner_diagonal_conj]
  rfl

theorem spectralWeight_eq_inner (A B : HermitianMat d ℂ) (i j : d) :
    spectralWeight A B i j =
      ‖inner ℂ (A.H.eigenvectorBasis i) (B.H.eigenvectorBasis j)‖ ^ 2 := by
  change ‖(A.H.eigenvectorUnitary.val.conjTranspose * B.H.eigenvectorUnitary.val) i j‖ ^ 2 = _
  simp only [Matrix.mul_apply,
    Matrix.conjTranspose_apply, Matrix.IsHermitian.eigenvectorUnitary_apply,
    EuclideanSpace.inner_eq_star_dotProduct, dotProduct, Pi.star_apply, mul_comm]

theorem spectral_support (ρ σ : MState d) (h : σ.M.ker ≤ ρ.M.ker)
    (i j : d) (hj : σ.M.H.eigenvalues j = 0) :
    ρ.M.H.eigenvalues i * spectralWeight ρ.M σ.M i j = 0 := by
  by_cases hi : ρ.M.H.eigenvalues i = 0
  · rw [hi, zero_mul]
  have hv : σ.M.H.eigenvectorBasis j ∈ σ.M.ker := by
    rw [mem_ker_iff_mulVec_zero, σ.M.H.mulVec_eigenvectorBasis, hj, zero_smul]
  have hz := (mulVec_eq_zero_iff_inner_eigenvector_zero ρ.M _).mp
    ((mem_ker_iff_mulVec_zero ρ.M _).mp (h hv)) i hi
  rw [spectralWeight_eq_inner, hz, norm_zero, _root_.zero_pow (by omega), mul_zero]

/-- A normalized spectral coupling, weighted by the first state's eigenvalues. -/
def spectralLeft (ρ σ : MState d) : FinDist (d × d) where
  prob ij := ρ.M.H.eigenvalues ij.1 * spectralWeight ρ.M σ.M ij.1 ij.2
  nonneg ij := mul_nonneg (ρ.psd.eigenvalues_nonneg _) (spectralWeight_nonneg _ _ _ _)
  sum_one := by
    rw [Fintype.sum_prod_type]
    simp_rw [← Finset.mul_sum, spectralWeight_row, mul_one]
    rw [sum_eigenvalues_eq_trace, ρ.tr]

/-- The same overlaps, weighted by the second state's eigenvalues. -/
def spectralRight (ρ σ : MState d) : FinDist (d × d) where
  prob ij := σ.M.H.eigenvalues ij.2 * spectralWeight ρ.M σ.M ij.1 ij.2
  nonneg ij := mul_nonneg (σ.psd.eigenvalues_nonneg _) (spectralWeight_nonneg _ _ _ _)
  sum_one := by
    rw [Fintype.sum_prod_type, Finset.sum_comm]
    simp_rw [← Finset.mul_sum, spectralWeight_col, mul_one]
    rw [sum_eigenvalues_eq_trace, σ.tr]

theorem spectral_domination (ρ σ : MState d) (h : σ.M.ker ≤ ρ.M.ker) :
    ∀ ij, (spectralRight ρ σ).prob ij = 0 → (spectralLeft ρ σ).prob ij = 0 := by
  intro ⟨i,j⟩ hz
  change σ.M.H.eigenvalues j * spectralWeight ρ.M σ.M i j = 0 at hz
  change ρ.M.H.eigenvalues i * spectralWeight ρ.M σ.M i j = 0
  rcases mul_eq_zero.mp hz with hb | hw
  · exact spectral_support ρ σ h i j hb
  · rw [hw, mul_zero]

/-- Cancellation is only used on nonzero support; zero spectral weights remain valid. -/
theorem weighted_log_ratio (a b w : ℝ) (hs : b = 0 → a * w = 0) :
    (a*w) * Real.log ((a*w)/(b*w)) = a*w*(Real.log a - Real.log b) := by
  by_cases ha : a = 0
  · simp [ha]
  by_cases hw : w = 0
  · simp [hw]
  have hb : b ≠ 0 := fun h => mul_ne_zero ha hw (hs h)
  rw [mul_div_mul_right _ _ hw, Real.log_div ha hb]

theorem inner_self_log (A : HermitianMat d ℂ) :
    ⟪A,A.log⟫ = ∑ i, A.H.eigenvalues i * Real.log (A.H.eigenvalues i) := by
  rw [inner_eq_re_trace, HermitianMat.log, trace_mul_cfc]
  simp

theorem inner_cross_log (A B : HermitianMat d ℂ) :
    ⟪A,B.log⟫ = ∑ i, ∑ j,
      A.H.eigenvalues i * Real.log (B.H.eigenvalues j) * spectralWeight A B i j := by
  simpa only [cfc_id, id_eq, HermitianMat.log] using
    inner_cfc_spectral A B id Real.log

/-- The actual quantum relative-entropy trace equals finite KL in the spectral coupling. -/
theorem relative_inner_eq_kl (ρ σ : MState d) (h : σ.M.ker ≤ ρ.M.ker) :
    ⟪ρ.M,ρ.M.log - σ.M.log⟫ = klDivD (spectralLeft ρ σ) (spectralRight ρ σ) := by
  rw [HermitianMat.inner_sub_left, inner_self_log, inner_cross_log]
  unfold klDivD
  rw [Fintype.sum_prod_type]
  change _ = ∑ i, ∑ j, (ρ.M.H.eigenvalues i * spectralWeight ρ.M σ.M i j) *
    Real.log ((ρ.M.H.eigenvalues i * spectralWeight ρ.M σ.M i j) /
      (σ.M.H.eigenvalues j * spectralWeight ρ.M σ.M i j))
  simp_rw [weighted_log_ratio _ _ _ (spectral_support ρ σ h _ _)]
  have hr : ∑ i, ∑ j, ρ.M.H.eigenvalues i * Real.log (ρ.M.H.eigenvalues i) *
      spectralWeight ρ.M σ.M i j = ∑ i, ρ.M.H.eigenvalues i * Real.log (ρ.M.H.eigenvalues i) := by
    simp_rw [← Finset.mul_sum, spectralWeight_row, mul_one]
  rw [← hr, ← Finset.sum_sub_distrib]
  apply Finset.sum_congr rfl
  intro i _
  rw [← Finset.sum_sub_distrib]
  apply Finset.sum_congr rfl
  intro j _
  ring

theorem norm_sub_sq_spectral (A B : HermitianMat d ℂ) :
    ‖A-B‖ ^ 2 = ∑ i, ∑ j,
      (A.H.eigenvalues i - B.H.eigenvalues j)^2 * spectralWeight A B i j := by
  have ha : ∑ i, ∑ j, (A.H.eigenvalues i)^2 * spectralWeight A B i j = ‖A‖^2 := by
    simp_rw [← Finset.mul_sum, spectralWeight_row, mul_one]
    exact (norm_eq_sum_eigenvalues_sq A).symm
  have hb : ∑ i, ∑ j, (B.H.eigenvalues j)^2 * spectralWeight A B i j = ‖B‖^2 := by
    rw [Finset.sum_comm]
    simp_rw [← Finset.mul_sum, spectralWeight_col, mul_one]
    exact (norm_eq_sum_eigenvalues_sq B).symm
  have hab : ⟪A,B⟫ = ∑ i, ∑ j, A.H.eigenvalues i * B.H.eigenvalues j *
      spectralWeight A B i j := inner_eq_doubly_stochastic_sum A B
  have hn : ‖A-B‖^2 = ‖A‖^2 - 2*⟪A,B⟫ + ‖B‖^2 := norm_sub_sq_real A B
  rw [hn, ha.symm, hb.symm, hab]
  simp only [Finset.mul_sum, ← Finset.sum_sub_distrib, ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro j _
  ring

/-- Equality of the two spectral couplings forces equality of the original operators. -/
theorem spectral_equal_states (ρ σ : MState d)
    (h : spectralLeft ρ σ = spectralRight ρ σ) : ρ = σ := by
  have hsq : ‖ρ.M-σ.M‖^2 = 0 := by
    rw [norm_sub_sq_spectral]
    apply Finset.sum_eq_zero
    intro i _
    apply Finset.sum_eq_zero
    intro j _
    have hij := congrArg (fun p : FinDist (d × d) => p.prob (i,j)) h
    change ρ.M.H.eigenvalues i * spectralWeight ρ.M σ.M i j =
      σ.M.H.eigenvalues j * spectralWeight ρ.M σ.M i j at hij
    have hd : (ρ.M.H.eigenvalues i - σ.M.H.eigenvalues j) * spectralWeight ρ.M σ.M i j = 0 := by
      rw [sub_mul, hij, sub_self]
    calc
      _ = (ρ.M.H.eigenvalues i - σ.M.H.eigenvalues j) *
          ((ρ.M.H.eigenvalues i - σ.M.H.eigenvalues j) * spectralWeight ρ.M σ.M i j) := by ring
      _ = 0 := by rw [hd, mul_zero]
  have hM : ρ.M = σ.M := sub_eq_zero.mp (norm_eq_zero.mp (eq_zero_of_pow_eq_zero hsq))
  exact MState.ext hM

/-- The Umegaki trace is nonnegative on the actual support, without the admitted
proof embedded in the upstream general Rényi definition. -/
theorem relative_inner_nonneg (ρ σ : MState d) (h : σ.M.ker ≤ ρ.M.ker) :
    0 ≤ ⟪ρ.M,ρ.M.log - σ.M.log⟫ := by
  rw [relative_inner_eq_kl ρ σ h]
  exact kl_nonneg_support _ _ (spectral_domination ρ σ h)

theorem relative_inner_eq_zero_iff (ρ σ : MState d) (h : σ.M.ker ≤ ρ.M.ker) :
    ⟪ρ.M,ρ.M.log - σ.M.log⟫ = 0 ↔ ρ = σ := by
  constructor
  · intro hz
    rw [relative_inner_eq_kl ρ σ h] at hz
    exact spectral_equal_states ρ σ ((kl_zero_iff_support _ _ (spectral_domination ρ σ h)).mp hz)
  · rintro rfl
    simp

/-- Actual finite Umegaki entropy with infinity for support mismatch. The use of
`ofReal` is justified by `relative_inner_nonneg`; it does not hide a negative trace.
The upstream `qRelativeEnt` definition embeds an admitted proof of general Rényi
nonnegativity, so naming it would itself contaminate a strict kernel closure. -/
def umegakiEntropy (ρ σ : MState d) : ENNReal := by
  classical
  exact if σ.M.ker ≤ ρ.M.ker then ENNReal.ofReal ⟪ρ.M,ρ.M.log - σ.M.log⟫ else ⊤

theorem umegakiEntropy_eq_zero_iff (ρ σ : MState d) :
    umegakiEntropy ρ σ = 0 ↔ ρ = σ := by
  classical
  unfold umegakiEntropy
  split_ifs with h
  · rw [ENNReal.ofReal_eq_zero]
    constructor
    · intro hz
      exact (relative_inner_eq_zero_iff ρ σ h).mp (le_antisymm hz (relative_inner_nonneg ρ σ h))
    · rintro rfl
      simp
  · constructor
    · simp
    · rintro rfl
      exact (h le_rfl).elim

variable {a b : Type*} [Fintype a] [Fintype b] [DecidableEq a] [DecidableEq b]

omit [DecidableEq a] in
theorem inner_kron_one (M : HermitianMat (a × b) ℂ) (X : HermitianMat a ℂ) :
    ⟪M, X ⊗ₖ (1 : HermitianMat b ℂ)⟫ = ⟪M.traceRight,X⟫ := by
  simp only [inner_eq_re_trace, kronecker_mat, mat_one, traceRight_mat]
  exact congrArg Complex.re (Matrix.trace_mul_kron_one_right M.mat X.mat)

omit [DecidableEq b] in
theorem inner_one_kron (M : HermitianMat (a × b) ℂ) (Y : HermitianMat b ℂ) :
    ⟪M, (1 : HermitianMat a ℂ) ⊗ₖ Y⟫ = ⟪M.traceLeft,Y⟫ := by
  simp only [inner_eq_re_trace, kronecker_mat, mat_one, traceLeft_mat]
  exact congrArg Complex.re (Matrix.trace_mul_one_kron_right M.mat Y.mat)

/-- The actual joint state is supported on the support of its first marginal. -/
theorem marginal_support_left_mul (ρ : MState (a × b)) :
    ρ.m * (ρ.traceRight.M.supportProj.mat ⊗ₖ (1 : Matrix b b ℂ)) = ρ.m := by
  let P := ρ.traceRight.M.supportProj
  have hQ : 0 ≤ (1-P) ⊗ₖ (1 : HermitianMat b ℂ) :=
    kronecker_nonneg (sub_nonneg.mpr (supportProjection_effect _).2) (by exact zero_le_one)
  have hz : ⟪ρ.M,(1-P) ⊗ₖ (1 : HermitianMat b ℂ)⟫ = 0 := by
    rw [inner_kron_one]
    change ⟪ρ.traceRight.M,1-ρ.traceRight.M.supportProj⟫ = 0
    rw [HermitianMat.inner_sub_left, inner_one, inner_supportProj_self, sub_self]
  have hmul := (inner_zero_iff_mul_zero _ _ ρ.nonneg hQ).mp hz
  have hc : (1-P) ⊗ₖ (1 : HermitianMat b ℂ) = 1-P ⊗ₖ (1 : HermitianMat b ℂ) := by
    apply eq_sub_iff_add_eq.mpr
    rw [← add_kronecker, sub_add_cancel, kronecker_one_one]
  rw [hc] at hmul
  change ρ.m * (1 - (P.mat ⊗ₖ (1 : Matrix b b ℂ))) = 0 at hmul
  rw [mul_sub, mul_one, sub_eq_zero] at hmul
  exact hmul.symm

/-- The second marginal's support also contains the actual joint state. -/
theorem marginal_support_right_mul (ρ : MState (a × b)) :
    ρ.m * ((1 : Matrix a a ℂ) ⊗ₖ ρ.traceLeft.M.supportProj.mat) = ρ.m := by
  let P := ρ.traceLeft.M.supportProj
  have hQ : 0 ≤ (1 : HermitianMat a ℂ) ⊗ₖ (1-P) :=
    kronecker_nonneg (by exact zero_le_one) (sub_nonneg.mpr (supportProjection_effect _).2)
  have hz : ⟪ρ.M,(1 : HermitianMat a ℂ) ⊗ₖ (1-P)⟫ = 0 := by
    rw [inner_one_kron]
    change ⟪ρ.traceLeft.M,1-ρ.traceLeft.M.supportProj⟫ = 0
    rw [HermitianMat.inner_sub_left, inner_one, inner_supportProj_self, sub_self]
  have hmul := (inner_zero_iff_mul_zero _ _ ρ.nonneg hQ).mp hz
  have hc : (1 : HermitianMat a ℂ) ⊗ₖ (1-P) = 1-(1 : HermitianMat a ℂ) ⊗ₖ P := by
    apply eq_sub_iff_add_eq.mpr
    rw [← kronecker_add, sub_add_cancel, kronecker_one_one]
  rw [hc] at hmul
  change ρ.m * (1 - ((1 : Matrix a a ℂ) ⊗ₖ P.mat)) = 0 at hmul
  rw [mul_sub, mul_one, sub_eq_zero] at hmul
  exact hmul.symm

/-- Support containment in the product of the actual marginals is earned from positivity. -/
theorem marginal_product_kernel_le (ρ : MState (a × b)) :
    (ρ.traceRight ⊗ᴹ ρ.traceLeft).M.ker ≤ ρ.M.ker := by
  let A := ρ.traceRight.M
  let B := ρ.traceLeft.M
  let PA := A.supportProj
  let PB := B.supportProj
  have htransport : (A ⊗ₖ B).ker ≤ (PA ⊗ₖ PB).ker := by
    apply ker_kron_le_of_le A.mat PA.mat B.mat PB.mat
    · change A.ker ≤ A.supportProj.ker
      rw [supportProjection_ker]
    · change B.ker ≤ B.supportProj.ker
      rw [supportProjection_ker]
  have hf : (PA.mat ⊗ₖ (1 : Matrix b b ℂ)) * ((1 : Matrix a a ℂ) ⊗ₖ PB.mat) =
      PA.mat ⊗ₖ PB.mat := by
    rw [← Matrix.mul_kronecker_mul, mul_one, one_mul]
  have hp : ρ.m * (PA.mat ⊗ₖ PB.mat) = ρ.m := by
    rw [← hf, ← mul_assoc, marginal_support_left_mul, marginal_support_right_mul]
  intro v hv
  have hpv := (mem_ker_iff_mulVec_zero (PA ⊗ₖ PB) v).mp (htransport hv)
  apply (mem_ker_iff_mulVec_zero ρ.M v).mpr
  have hh := congrArg (fun M : Matrix (a × b) (a × b) ℂ => M.mulVec v) hp
  dsimp only at hh
  change (PA.mat ⊗ₖ PB.mat).mulVec v = 0 at hpv
  rw [← Matrix.mulVec_mulVec, hpv, Matrix.mulVec_zero] at hh
  exact hh.symm

/-- The logarithm of a singular marginal product has support projections;
those projections are removed using the earned support of the actual joint state. -/
theorem inner_marginal_product_log (ρ : MState (a × b)) :
    ⟪ρ.M,(ρ.traceRight ⊗ᴹ ρ.traceLeft).M.log⟫ =
      ⟪ρ.traceRight.M,ρ.traceRight.M.log⟫ + ⟪ρ.traceLeft.M,ρ.traceLeft.M.log⟫ := by
  change ⟪ρ.M,(ρ.traceRight.M ⊗ₖ ρ.traceLeft.M).log⟫ = _
  rw [log_kron_with_proj, HermitianMat.inner_add_right]
  congr 1
  · rw [inner_eq_re_trace, inner_eq_re_trace]
    have hf : (ρ.traceRight.M.log ⊗ₖ ρ.traceLeft.M.supportProj).mat =
        ((1 : Matrix a a ℂ) ⊗ₖ ρ.traceLeft.M.supportProj.mat) *
          (ρ.traceRight.M.log.mat ⊗ₖ (1 : Matrix b b ℂ)) := by
      rw [← Matrix.mul_kronecker_mul, one_mul, mul_one]
      rfl
    have hr := marginal_support_right_mul ρ
    change ρ.M.mat * ((1 : Matrix a a ℂ) ⊗ₖ ρ.traceLeft.M.supportProj.mat) = ρ.M.mat at hr
    rw [hf, ← mul_assoc, hr, Matrix.trace_mul_kron_one_right]
    rfl
  · rw [inner_eq_re_trace, inner_eq_re_trace]
    have hf : (ρ.traceRight.M.supportProj ⊗ₖ ρ.traceLeft.M.log).mat =
        (ρ.traceRight.M.supportProj.mat ⊗ₖ (1 : Matrix b b ℂ)) *
          ((1 : Matrix a a ℂ) ⊗ₖ ρ.traceLeft.M.log.mat) := by
      rw [← Matrix.mul_kronecker_mul, mul_one, one_mul]
      rfl
    have hr := marginal_support_left_mul ρ
    change ρ.M.mat * (ρ.traceRight.M.supportProj.mat ⊗ₖ (1 : Matrix b b ℂ)) = ρ.M.mat at hr
    rw [hf, ← mul_assoc, hr, Matrix.trace_mul_one_kron_right]
    rfl

/-- Exact mutual information equals the actual Umegaki trace, including singular marginals. -/
theorem relative_inner_eq_mutualInfo (ρ : MState (a × b)) :
    ⟪ρ.M,ρ.M.log - (ρ.traceRight ⊗ᴹ ρ.traceLeft).M.log⟫ = qMutualInfo ρ := by
  rw [HermitianMat.inner_sub_left, inner_marginal_product_log]
  simp only [qMutualInfo, Sᵥₙ_eq_neg_trace_log]
  rw [HermitianMat.inner_comm ρ.M.log ρ.M,
    HermitianMat.inner_comm ρ.traceRight.M.log ρ.traceRight.M,
    HermitianMat.inner_comm ρ.traceLeft.M.log ρ.traceLeft.M]
  ring

theorem mutualInfo_nonneg (ρ : MState (a × b)) : 0 ≤ qMutualInfo ρ := by
  rw [← relative_inner_eq_mutualInfo]
  exact relative_inner_nonneg _ _ (marginal_product_kernel_le ρ)

/-- Zero quantum mutual information is equivalent to the actual operator product. -/
theorem mutualInfo_zero_iff_product (ρ : MState (a × b)) :
    qMutualInfo ρ = 0 ↔ ρ = ρ.traceRight ⊗ᴹ ρ.traceLeft := by
  rw [← relative_inner_eq_mutualInfo]
  exact relative_inner_eq_zero_iff _ _ (marginal_product_kernel_le ρ)

theorem umegakiEntropy_marginal_product (ρ : MState (a × b)) :
    umegakiEntropy ρ (ρ.traceRight ⊗ᴹ ρ.traceLeft) = ENNReal.ofReal (qMutualInfo ρ) := by
  rw [umegakiEntropy, if_pos (marginal_product_kernel_le ρ), relative_inner_eq_mutualInfo]

variable {c ι : Type*} [Fintype c] [DecidableEq c] [Fintype ι] [DecidableEq ι]

/-- Full three-party correlation splits into two genuine quantum mutual informations. -/
theorem totalCorrelation_split (τ : MState (a × b × c)) :
    totalCorrelation τ = qMutualInfo τ + qMutualInfo τ.traceLeft := by
  simp only [totalCorrelation, qMutualInfo]
  ring

theorem totalCorrelation_nonneg (τ : MState (a × b × c)) : 0 ≤ totalCorrelation τ := by
  rw [totalCorrelation_split]
  exact add_nonneg (mutualInfo_nonneg τ) (mutualInfo_nonneg τ.traceLeft)

/-- Vanishing full correlation earns the product of all three actual quantum marginals. -/
theorem totalCorrelation_zero_iff (τ : MState (a × b × c)) :
    totalCorrelation τ = 0 ↔ τ = τ.traceRight.prod
      (τ.traceLeft.traceRight.prod τ.traceLeft.traceLeft) := by
  rw [totalCorrelation_split]
  constructor
  · intro hz
    have h1 : qMutualInfo τ = 0 := by
      linarith [mutualInfo_nonneg τ, mutualInfo_nonneg τ.traceLeft]
    have h2 : qMutualInfo τ.traceLeft = 0 := by
      linarith [mutualInfo_nonneg τ, mutualInfo_nonneg τ.traceLeft]
    exact ((mutualInfo_zero_iff_product τ).mp h1).trans
      (congrArg (MState.prod τ.traceRight) ((mutualInfo_zero_iff_product τ.traceLeft).mp h2))
  · intro h
    have h2 : τ.traceLeft = τ.traceLeft.traceRight.prod τ.traceLeft.traceLeft := by
      simpa only [MState.traceLeft_prod_eq] using congrArg MState.traceLeft h
    have h1 : τ = τ.traceRight.prod τ.traceLeft :=
      h.trans (congrArg (MState.prod τ.traceRight) h2.symm)
    rw [(mutualInfo_zero_iff_product τ).mpr h1,
      (mutualInfo_zero_iff_product τ.traceLeft).mpr h2, add_zero]

/-- Full conditional correlation for arbitrary quantum conditional blocks. -/
def quantumConditionalCorrelation (p : ProbDistribution ι) (τ : ι → MState (a × b × c)) : ℝ :=
  ∑ s, (p s : ℝ) * totalCorrelation (τ s)

omit [DecidableEq ι] in
theorem quantumConditionalCorrelation_nonneg (p : ProbDistribution ι)
    (τ : ι → MState (a × b × c)) : 0 ≤ quantumConditionalCorrelation p τ :=
  Finset.sum_nonneg fun s _ => mul_nonneg Prob.zero_le_coe (totalCorrelation_nonneg (τ s))

omit [DecidableEq ι] in
theorem quantumConditionalCorrelation_zero_iff (p : ProbDistribution ι)
    (τ : ι → MState (a × b × c)) : quantumConditionalCorrelation p τ = 0 ↔
      ∀ s, 0 < (p s : ℝ) → τ s = (τ s).traceRight.prod
        ((τ s).traceLeft.traceRight.prod (τ s).traceLeft.traceLeft) := by
  rw [quantumConditionalCorrelation, Finset.sum_eq_zero_iff_of_nonneg (fun s _ =>
    mul_nonneg Prob.zero_le_coe (totalCorrelation_nonneg (τ s)))]
  simp only [Finset.mem_univ, forall_true_left]
  constructor
  · intro h s hs
    exact (totalCorrelation_zero_iff (τ s)).mp ((mul_eq_zero.mp (h s)).resolve_left hs.ne')
  · intro h s
    by_cases hs : 0 < (p s : ℝ)
    · rw [(totalCorrelation_zero_iff (τ s)).mpr (h s hs), mul_zero]
    · have hz : (p s : ℝ) = 0 := le_antisymm (not_lt.mp hs) Prob.zero_le_coe
      rw [hz, zero_mul]

/-- The actual cq density matrix has precisely the conditional quantum blocks. -/
theorem quantum_cq_blocks (p : ProbDistribution ι) (τ : ι → MState d)
    (s t : ι) (e f : d) :
    (FiniteQuantumRecordNondisturbance.cqState p τ).m (s,e) (t,f) =
      if s = t then (p s : ℂ) * (τ s).m e f else 0 := by
  change (∑ i, (p i : ℝ) • ((MState.ofClassical (ProbDistribution.constant i)).prod (τ i)).M).mat
    (s,e) (t,f) = _
  simp only [HermitianMat.mat_finset_sum, Matrix.sum_apply, HermitianMat.mat_smul,
    Matrix.smul_apply]
  change (∑ i, (p i : ℂ) * ((MState.ofClassical (ProbDistribution.constant i)).prod (τ i)).m
    (s,e) (t,f)) = _
  simp only [SpectrumBroadcastIndependenceBoundary.prod_apply,
    SpectrumBroadcastIndependenceBoundary.classical_apply]
  by_cases hst : s = t
  · subst t
    simp [ProbDistribution.constant, ProbDistribution.funlike_apply, apply_ite]
  · simp [hst]

/-- Cancellation of positive pointer weights earns actual conditional product matrices. -/
theorem quantum_cq_product_blocks_iff (p : ProbDistribution ι)
    (τ : ι → MState (a × b × c))
    (A : ι → MState a) (B : ι → MState b) (C : ι → MState c) :
    (∀ s t (e f : a × b × c),
      (FiniteQuantumRecordNondisturbance.cqState p τ).m (s,e) (t,f) =
      if s = t then (p s : ℂ) * ((A s).prod ((B s).prod (C s))).m e f else 0) ↔
    ∀ s, 0 < (p s : ℝ) → τ s = (A s).prod ((B s).prod (C s)) := by
  constructor
  · intro h s hs
    apply MState.ext_m
    ext e f
    have he := h s s e f
    rw [quantum_cq_blocks, if_pos rfl, if_pos rfl] at he
    have hp : (p s : ℂ) ≠ 0 := by exact_mod_cast hs.ne'
    exact mul_left_cancel₀ hp he
  · intro h s t e f
    rw [quantum_cq_blocks]
    by_cases hst : s = t
    · subst t
      simp only [ite_true]
      by_cases hs : 0 < (p s : ℝ)
      · rw [h s hs]
      · have hz : (p s : ℝ) = 0 := le_antisymm (not_lt.mp hs) Prob.zero_le_coe
        have hz' : (p s : ℂ) = 0 := by exact_mod_cast hz
        rw [hz', zero_mul, zero_mul]
    · simp [hst]

/-- Actual active local records, defined from the quantum conditional marginals. -/
def QuantumOrthogonalRecords (p : ProbDistribution ι) (τ : ι → MState (a × b × c)) : Prop :=
  ActiveOrthogonal p (fun s => (τ s).traceRight)
    (fun s => (τ s).traceLeft.traceRight) (fun s => (τ s).traceLeft.traceLeft)

/-- An exact finite arbitrary-quantum SBS criterion at a fixed classical pointer basis.
The full product is a conclusion of entropy equality, and inactive blocks stay unrestricted. -/
theorem quantum_sbs_iff (p : ProbDistribution ι) (τ : ι → MState (a × b × c)) :
    FixedPointerSBS3 p (FiniteQuantumRecordNondisturbance.cqState p τ) ↔
      QuantumOrthogonalRecords p τ ∧ quantumConditionalCorrelation p τ = 0 := by
  constructor
  · rintro ⟨A,B,C,horth,hblocks⟩
    have hf := (quantum_cq_product_blocks_iff p τ A B C).mp hblocks
    have h1 (s) (hs : 0 < (p s : ℝ)) : (τ s).traceRight = A s := by rw [hf s hs]; simp
    have h2 (s) (hs : 0 < (p s : ℝ)) : (τ s).traceLeft.traceRight = B s := by rw [hf s hs]; simp
    have h3 (s) (hs : 0 < (p s : ℝ)) : (τ s).traceLeft.traceLeft = C s := by rw [hf s hs]; simp
    constructor
    · intro s t hs ht hst
      simpa only [h1 s hs, h1 t ht, h2 s hs, h2 t ht, h3 s hs, h3 t ht] using
        horth s t hs ht hst
    · apply (quantumConditionalCorrelation_zero_iff p τ).mpr
      intro s hs
      rw [h1 s hs, h2 s hs, h3 s hs]
      exact hf s hs
  · rintro ⟨horth,hzero⟩
    refine ⟨fun s => (τ s).traceRight, fun s => (τ s).traceLeft.traceRight,
      fun s => (τ s).traceLeft.traceLeft, horth, ?_⟩
    exact (quantum_cq_product_blocks_iff p τ _ _ _).mpr
      ((quantumConditionalCorrelation_zero_iff p τ).mp hzero)

/-- Each actual marginal ensemble admits a perfect Born-rule POVM readout. -/
def PerfectLocalReadout (p : ProbDistribution ι) (τ : ι → MState (a × b × c)) : Prop :=
  (∃ Λ : POVM ι a, weightedSuccess p (fun s => (τ s).traceRight) Λ = 1) ∧
  (∃ Λ : POVM ι b, weightedSuccess p (fun s => (τ s).traceLeft.traceRight) Λ = 1) ∧
  (∃ Λ : POVM ι c, weightedSuccess p (fun s => (τ s).traceLeft.traceLeft) Λ = 1)

omit [DecidableEq ι] in
theorem perfectLocalReadout_iff (p : ProbDistribution ι) (τ : ι → MState (a × b × c)) :
    PerfectLocalReadout p τ ↔ QuantumOrthogonalRecords p τ := by
  simp only [PerfectLocalReadout, weighted_perfect_readout_iff]
  constructor
  · rintro ⟨h1,h2,h3⟩ s t hs ht hst
    have hs' : p s ≠ 0 := by intro hz; simp [hz] at hs
    have ht' : p t ≠ 0 := by intro hz; simp [hz] at ht
    exact ⟨h1 s t hst hs' ht', h2 s t hst hs' ht', h3 s t hst hs' ht'⟩
  · intro h
    refine ⟨?_,?_,?_⟩
    · intro s t hst hs ht
      exact (h s t (Prob.zero_lt_coe hs) (Prob.zero_lt_coe ht) hst).1
    · intro s t hst hs ht
      exact (h s t (Prob.zero_lt_coe hs) (Prob.zero_lt_coe ht) hst).2.1
    · intro s t hst hs ht
      exact (h s t (Prob.zero_lt_coe hs) (Prob.zero_lt_coe ht) hst).2.2

/-- Operational perfect local records and zero full quantum conditional correlation
are exactly the content-bearing fixed-pointer SBS property. -/
theorem quantum_sbs_iff_perfect_readout (p : ProbDistribution ι)
    (τ : ι → MState (a × b × c)) :
    FixedPointerSBS3 p (FiniteQuantumRecordNondisturbance.cqState p τ) ↔
      PerfectLocalReadout p τ ∧ quantumConditionalCorrelation p τ = 0 := by
  rw [quantum_sbs_iff, perfectLocalReadout_iff]

/-- Finiteness is exactly support containment; infinity is not projected to a real zero. -/
theorem umegakiEntropy_ne_top_iff (ρ σ : MState d) :
    umegakiEntropy ρ σ ≠ ⊤ ↔ σ.M.ker ≤ ρ.M.ker := by
  classical
  simp only [umegakiEntropy]
  split_ifs with h <;> simp [h]

theorem umegakiEntropy_toReal (ρ σ : MState d) (h : σ.M.ker ≤ ρ.M.ker) :
    (umegakiEntropy ρ σ).toReal = ⟪ρ.M,ρ.M.log - σ.M.log⟫ := by
  rw [umegakiEntropy, if_pos h, ENNReal.toReal_ofReal (relative_inner_nonneg ρ σ h)]

theorem umegakiEntropy_full_rank (ρ σ : MState d) [σ.M.NonSingular] :
    umegakiEntropy ρ σ ≠ ⊤ := by
  apply (umegakiEntropy_ne_top_iff ρ σ).mpr
  rw [(nonSingular_iff_ker_bot).mp (inferInstance : σ.M.NonSingular)]
  exact bot_le

theorem totalCorrelation_product (A : MState a) (B : MState b) (C : MState c) :
    totalCorrelation (A.prod (B.prod C)) = 0 := by
  apply (totalCorrelation_zero_iff _).mpr
  simp

/-- Mixed full-rank noncommuting states have strictly positive finite Umegaki entropy. -/
theorem mixed_noncommuting_entropy_control :
    let r : Prob := ⟨1/2, by constructor <;> norm_num⟩
    0 < (zState r).m.det.re ∧ 0 < (xState r).m.det.re ∧
    (zState r).m * (xState r).m ≠ (xState r).m * (zState r).m ∧
    0 < umegakiEntropy (zState r) (xState r) ∧
    umegakiEntropy (zState r) (xState r) ≠ ⊤ := by
  dsimp only
  let r : Prob := ⟨1/2, by constructor <;> norm_num⟩
  have hd := mixed_determinants_pos r (by norm_num [r])
  have hn := states_noncommute r (by norm_num [r])
  have hne : zState r ≠ xState r := by intro h; exact hn (by rw [h])
  have hdet : (xState r).M.mat.det ≠ 0 := by
    intro h
    have he := congrArg Complex.re h
    exact (ne_of_gt hd.2) he
  letI : (xState r).M.NonSingular := nonSingular_iff_det_ne_zero.mpr hdet
  exact ⟨hd.1,hd.2,hn,bot_lt_iff_ne_bot.mpr
    (fun hz => hne ((umegakiEntropy_eq_zero_iff _ _).mp hz)),umegakiEntropy_full_rank _ _⟩

/-- A product with genuine off-diagonal quantum coherence still has zero full correlation. -/
theorem coherent_product_control :
    let r : Prob := ⟨1/2, by constructor <;> norm_num⟩
    totalCorrelation ((xState r).prod ((zState r).prod (xState r))) = 0 ∧
      (xState r).m 0 1 ≠ 0 := by
  dsimp only
  constructor
  · exact totalCorrelation_product _ _ _
  · rw [xState_matrix]
    norm_num

/-- Three positive pointer labels carry mixed orthogonal records in every fragment. -/
def mixedTriple (i : Fin 3) := (blockRecord i).prod ((blockRecord i).prod (blockRecord i))

theorem three_mixed_sbs_control :
    FixedPointerSBS3 (ProbDistribution.uniform : ProbDistribution (Fin 3))
      (FiniteQuantumRecordNondisturbance.cqState ProbDistribution.uniform mixedTriple) ∧
    ∀ i : Fin 3, (0 : ℝ) < (ProbDistribution.uniform i : ℝ) ∧
      (blockRecord i).m * (blockRecord i).m ≠ (blockRecord i).m := by
  constructor
  · refine ⟨blockRecord,blockRecord,blockRecord,?_,?_⟩
    · intro i j _ _ hij
      exact ⟨blockRecord_orthogonal i j hij,blockRecord_orthogonal i j hij,
        blockRecord_orthogonal i j hij⟩
    · exact (quantum_cq_product_blocks_iff _ _ _ _ _).mpr (fun _ _ => rfl)
  · intro i
    exact ⟨by norm_num [ProbDistribution.uniform],blockRecord_mixed i⟩

/-- Zero conditional correlation alone cannot make identical active records readable. -/
theorem identical_active_obstruction_control :
    let τ : Fin 2 → MState (Fin 2 × Fin 2 × Fin 2) :=
      fun _ => basisZero.prod (basisZero.prod basisZero)
    quantumConditionalCorrelation fairWeights τ = 0 ∧
      ¬ FixedPointerSBS3 fairWeights (FiniteQuantumRecordNondisturbance.cqState fairWeights τ) := by
  dsimp only
  constructor
  · simp [quantumConditionalCorrelation, totalCorrelation_product]
  · intro h
    have ho := ((quantum_sbs_iff _ _).mp h).1
    have hz := (ho 0 1 (by norm_num) (by norm_num) (by decide)).1
    exact basisZero_mul_self_ne_zero (by simpa using hz)

/-- A concrete Bell density operator supplies an entangled, nonproduct boundary. -/
def bellDensity : MState (Fin 2 × Fin 2) := MState.pure (Ket.MES (Fin 2))

theorem bellDensity_matrix (i j k l : Fin 2) :
    bellDensity.m (i,j) (k,l) = if i=j ∧ k=l then (1/2 : ℂ) else 0 := by
  have hs : (Real.sqrt 2 : ℂ)⁻¹ * (Real.sqrt 2 : ℂ)⁻¹ = (2 : ℂ)⁻¹ := by
    rw [← mul_inv, ← Complex.ofReal_mul, Real.mul_self_sqrt (by norm_num)]
    norm_num
  simp only [bellDensity, MState.pure_apply, Ket.MES, Ket.apply]
  split_ifs <;> simp_all [Complex.conj_ofReal]

theorem bellDensity_marginals :
    bellDensity.traceRight = zState 0 ∧ bellDensity.traceLeft = zState 0 := by
  constructor
  · apply MState.ext_m
    ext i j
    change (∑ k, bellDensity.m (i,k) (j,k)) = (zState 0).m i j
    simp_rw [bellDensity_matrix]
    rw [zState_matrix]
    fin_cases i <;> fin_cases j <;> norm_num [Fin.sum_univ_two]
  · apply MState.ext_m
    ext i j
    change (∑ k, bellDensity.m (k,i) (k,j)) = (zState 0).m i j
    simp_rw [bellDensity_matrix]
    rw [zState_matrix]
    fin_cases i <;> fin_cases j <;> norm_num [Fin.sum_univ_two]

theorem bellDensity_nonproduct :
    bellDensity ≠ bellDensity.traceRight.prod bellDensity.traceLeft := by
  intro h
  have he := congrArg (fun ρ : MState (Fin 2 × Fin 2) => ρ.m (0,0) (1,1)) h
  dsimp only at he
  rw [bellDensity_marginals.1,bellDensity_marginals.2,
    SpectrumBroadcastIndependenceBoundary.prod_apply, zState_matrix,
    bellDensity_matrix] at he
  norm_num at he

theorem bell_exact_mutualInfo_control : qMutualInfo bellDensity = 2 * Real.log 2 := by
  simp only [bellDensity, qMutualInfo, Sᵥₙ_of_partial_eq,
    traceRight_pure_MES, Sᵥₙ_of_pure_zero]
  rw [MState.uniform, Sᵥₙ_ofClassical, Hₛ_uniform]
  norm_num
  ring

theorem bell_positive_mutualInfo_control :
    (Ket.MES (Fin 2)).IsEntangled ∧ 0 < qMutualInfo bellDensity := by
  refine ⟨Ket.MES_isEntangled, lt_of_le_of_ne (mutualInfo_nonneg _) ?_⟩
  intro h
  exact bellDensity_nonproduct ((mutualInfo_zero_iff_product _).mp h.symm)

/-- An inactive entangled block shares its first local support with the active record. -/
def inactiveQuantumBlocks (i : Fin 2) : MState (Fin 2 × Fin 2 × Fin 2) :=
  if i=0 then basisZero.prod (basisZero.prod basisZero) else basisZero.prod bellDensity

theorem inactive_entangled_control :
    FixedPointerSBS3 (ProbDistribution.constant (0 : Fin 2))
      (FiniteQuantumRecordNondisturbance.cqState
      (ProbDistribution.constant 0) inactiveQuantumBlocks) ∧
    (ProbDistribution.constant (0 : Fin 2) 1 : ℝ) = 0 ∧
    0 < totalCorrelation (inactiveQuantumBlocks 1) ∧
    (inactiveQuantumBlocks 0).traceRight.m * (inactiveQuantumBlocks 1).traceRight.m ≠ 0 := by
  have hsbs : FixedPointerSBS3 (ProbDistribution.constant (0 : Fin 2))
      (FiniteQuantumRecordNondisturbance.cqState
        (ProbDistribution.constant 0) inactiveQuantumBlocks) := by
    refine ⟨fun _ => basisZero,fun _ => basisZero,fun _ => basisZero,?_,?_⟩
    · intro i j hi hj hij
      fin_cases i <;> fin_cases j <;> simp_all [ProbDistribution.constant]
    · apply (quantum_cq_product_blocks_iff _ _ _ _ _).mpr
      intro i hi
      fin_cases i
      · rfl
      · norm_num [ProbDistribution.constant] at hi
  refine ⟨hsbs,by norm_num [ProbDistribution.constant],?_,?_⟩
  · have he : totalCorrelation (inactiveQuantumBlocks 1) = qMutualInfo bellDensity := by
      rw [totalCorrelation_split]
      simp only [inactiveQuantumBlocks, show (1 : Fin 2) ≠ 0 by decide, if_false,
        MState.traceLeft_prod_eq]
      have hz : qMutualInfo (basisZero.prod bellDensity) = 0 := by
        apply (mutualInfo_zero_iff_product _).mpr
        simp
      rw [hz,zero_add]
    rw [he]
    exact bell_positive_mutualInfo_control.2
  · simpa [inactiveQuantumBlocks] using basisZero_mul_self_ne_zero

/-- Orthogonal singular states have infinite relative entropy, while self entropy is zero. -/
theorem singular_support_control :
    umegakiEntropy basisZero basisOne = ⊤ ∧ umegakiEntropy basisZero basisZero = 0 := by
  have hn : ¬ basisOne.M.ker ≤ basisZero.M.ker := by
    intro h
    let v : EuclideanSpace ℂ (Fin 2) := EuclideanSpace.single 0 1
    have hv : v ∈ basisOne.M.ker := by
      rw [mem_ker_iff_mulVec_zero]
      ext i
      fin_cases i <;>
        norm_num [v,basisOne,MState.ofClassical,HermitianMat.diagonal,
          ProbDistribution.coin,ProbDistribution.funlike_apply,Matrix.mulVec,dotProduct,
          Fin.sum_univ_two,EuclideanSpace.single, -HermitianMat.mat_apply]
    have hz := (mem_ker_iff_mulVec_zero basisZero.M v).mp (h hv)
    have he := congrFun hz 0
    norm_num [v,basisZero,MState.ofClassical,HermitianMat.diagonal,
      ProbDistribution.coin,ProbDistribution.funlike_apply,Matrix.mulVec,dotProduct,
      Fin.sum_univ_two,EuclideanSpace.single, -HermitianMat.mat_apply] at he
  exact ⟨by rw [umegakiEntropy,if_neg hn],(umegakiEntropy_eq_zero_iff _ _).mpr rfl⟩

#print axioms mixed_noncommuting_entropy_control
#print axioms three_mixed_sbs_control
#print axioms bell_exact_mutualInfo_control
#print axioms bell_positive_mutualInfo_control
#print axioms inactive_entangled_control
#print axioms identical_active_obstruction_control
#print axioms singular_support_control

#print axioms totalCorrelation_zero_iff
#print axioms quantum_sbs_iff_perfect_readout

#check umegakiEntropy_eq_zero_iff
#check mutualInfo_zero_iff_product
#print axioms relative_inner_eq_zero_iff
#print axioms umegakiEntropy_eq_zero_iff
#print axioms marginal_product_kernel_le
#print axioms mutualInfo_zero_iff_product


-- Every new definition and theorem has its actual transitive closure checked.
assert_pure_kernel overlapUnitary
assert_pure_kernel spectralWeight
assert_pure_kernel spectralWeight_nonneg
assert_pure_kernel spectralWeight_row
assert_pure_kernel spectralWeight_col
assert_pure_kernel inner_conj_left
assert_pure_kernel inner_diagonal_conj
assert_pure_kernel inner_cfc_spectral
assert_pure_kernel spectralWeight_eq_inner
assert_pure_kernel spectral_support
assert_pure_kernel spectralLeft
assert_pure_kernel spectralRight
assert_pure_kernel spectral_domination
assert_pure_kernel weighted_log_ratio
assert_pure_kernel inner_self_log
assert_pure_kernel inner_cross_log
assert_pure_kernel relative_inner_eq_kl
assert_pure_kernel norm_sub_sq_spectral
assert_pure_kernel spectral_equal_states
assert_pure_kernel relative_inner_nonneg
assert_pure_kernel relative_inner_eq_zero_iff
assert_pure_kernel umegakiEntropy
assert_pure_kernel umegakiEntropy_eq_zero_iff
assert_pure_kernel inner_kron_one
assert_pure_kernel inner_one_kron
assert_pure_kernel marginal_support_left_mul
assert_pure_kernel marginal_support_right_mul
assert_pure_kernel marginal_product_kernel_le
assert_pure_kernel inner_marginal_product_log
assert_pure_kernel relative_inner_eq_mutualInfo
assert_pure_kernel mutualInfo_nonneg
assert_pure_kernel mutualInfo_zero_iff_product
assert_pure_kernel umegakiEntropy_marginal_product
assert_pure_kernel totalCorrelation_split
assert_pure_kernel totalCorrelation_nonneg
assert_pure_kernel totalCorrelation_zero_iff
assert_pure_kernel quantumConditionalCorrelation
assert_pure_kernel quantumConditionalCorrelation_nonneg
assert_pure_kernel quantumConditionalCorrelation_zero_iff
assert_pure_kernel quantum_cq_blocks
assert_pure_kernel quantum_cq_product_blocks_iff
assert_pure_kernel QuantumOrthogonalRecords
assert_pure_kernel quantum_sbs_iff
assert_pure_kernel PerfectLocalReadout
assert_pure_kernel perfectLocalReadout_iff
assert_pure_kernel quantum_sbs_iff_perfect_readout
assert_pure_kernel umegakiEntropy_ne_top_iff
assert_pure_kernel umegakiEntropy_toReal
assert_pure_kernel umegakiEntropy_full_rank
assert_pure_kernel totalCorrelation_product
assert_pure_kernel mixed_noncommuting_entropy_control
assert_pure_kernel coherent_product_control
assert_pure_kernel mixedTriple
assert_pure_kernel three_mixed_sbs_control
assert_pure_kernel identical_active_obstruction_control
assert_pure_kernel bellDensity
assert_pure_kernel bellDensity_matrix
assert_pure_kernel bellDensity_marginals
assert_pure_kernel bellDensity_nonproduct
assert_pure_kernel bell_exact_mutualInfo_control
assert_pure_kernel bell_positive_mutualInfo_control
assert_pure_kernel inactiveQuantumBlocks
assert_pure_kernel inactive_entangled_control
assert_pure_kernel singular_support_control

end PhysProof.QuantumDarwinism.SpectrumBroadcastQuantumCriterion
