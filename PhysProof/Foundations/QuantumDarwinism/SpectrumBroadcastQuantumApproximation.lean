/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcastQuantumCriterion
import Mathlib.LinearAlgebra.Matrix.Vec

/- @dashboard
id: spectrum_broadcast_quantum_approximation
label: Quantum square-root approximation
phase: 6
difficulty: very-hard
blocks:
blockedBy: spectrum_broadcast_quantum_criterion
desc: Actual quantum cq product reference and a dimension-free square-root correlation bound.
relevance: Quantitative SBS with arbitrary quantum conditional states and singular supports.
integrity: 100
findings: 0
contagion: 0
---
# Quantum square-root approximation

The bound here is `sqrt C`, in natural-log units and the half-trace-norm
convention. The sharper quantum Pinsker bound `sqrt (C / 2)` is not claimed.
The original opaque Quantum Darwinism predicates remain unchanged.
-/

set_option autoImplicit false
noncomputable section
open scoped BigOperators RealInnerProductSpace Matrix ComplexOrder Kronecker
open HermitianMat

namespace PhysProof.QuantumDarwinism.SpectrumBroadcastQuantumApproximation
open SpectrumBroadcastQuantumCriterion SpectrumBroadcastDiagonalCriterion
open FiniteQuantumRecordDiscrimination FiniteQuantumPerfectRecords
open PhysProof.InformationTheory

variable {d : Type*} [Fintype d] [DecidableEq d]

/-- Scalar relative entropy dominates squared square-root distance on its actual support. -/
theorem scalar_hellinger_le (a b : ℝ) (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hs : b = 0 → a = 0) :
    (Real.sqrt a - Real.sqrt b)^2 ≤ a * Real.log (a / b) - a + b := by
  by_cases ha0 : a = 0
  · subst a
    simp only [Real.sqrt_zero, zero_sub, neg_sq, zero_mul, sub_zero, zero_add]
    exact (Real.sq_sqrt hb).le
  have hap : 0 < a := lt_of_le_of_ne ha (Ne.symm ha0)
  have hb0 : b ≠ 0 := fun h => ha0 (hs h)
  have hbp : 0 < b := lt_of_le_of_ne hb (Ne.symm hb0)
  have hxa := Real.sqrt_pos.mpr hap
  have hxb := Real.sqrt_pos.mpr hbp
  have hl := Real.log_le_sub_one_of_pos (div_pos hxb hxa)
  rw [Real.log_div hxb.ne' hxa.ne', Real.log_sqrt hb, Real.log_sqrt ha] at hl
  have hm := mul_le_mul_of_nonneg_left hl (show 0 ≤ 2*a by positivity)
  have hr : a * (Real.sqrt b / Real.sqrt a) = Real.sqrt a * Real.sqrt b := by
    field_simp
    nlinarith [Real.sq_sqrt ha]
  rw [Real.log_div ha0 hb0]
  nlinarith [Real.sq_sqrt ha, Real.sq_sqrt hb]

/-- Finite classical Hellinger bound, including zero probability weights. -/
theorem finite_hellinger_le {α : Type*} [Fintype α] (p q : FinDist α)
    (hs : ∀ i, q.prob i = 0 → p.prob i = 0) :
    ∑ i, (Real.sqrt (p.prob i) - Real.sqrt (q.prob i))^2 ≤ klDivD p q := by
  have h := Finset.sum_le_sum (s := Finset.univ) fun i _ =>
    scalar_hellinger_le (p.prob i) (q.prob i) (p.nonneg i) (q.nonneg i) (hs i)
  simpa only [Finset.sum_add_distrib, Finset.sum_sub_distrib, p.sum_one, q.sum_one,
    sub_add_cancel, klDivD] using h

theorem norm_sqrt_state (ρ : MState d) : ‖ρ.M.sqrt‖^2 = 1 := by
  rw [← real_inner_self_eq_norm_sq]
  change (ρ.M.sqrt.mat * ρ.M.sqrt.mat).trace.re = 1
  rw [sqrt_sq ρ.nonneg]
  exact ρ.tr

/-- Actual operator square-root distance equals Hellinger distance of the spectral coupling. -/
theorem sqrt_distance_spectral (ρ σ : MState d) :
    ‖ρ.M.sqrt - σ.M.sqrt‖^2 =
      ∑ ij, (Real.sqrt ((spectralLeft ρ σ).prob ij) -
        Real.sqrt ((spectralRight ρ σ).prob ij))^2 := by
  have hc := inner_cfc_spectral ρ.M σ.M Real.sqrt Real.sqrt
  change ⟪ρ.M.sqrt,σ.M.sqrt⟫ = _ at hc
  rw [norm_sub_sq_real, norm_sqrt_state, norm_sqrt_state]
  change 1 - 2 * (ρ.M.sqrt.mat * σ.M.sqrt.mat).trace.re + 1 = _
  change (ρ.M.sqrt.mat * σ.M.sqrt.mat).trace.re = _ at hc
  rw [hc]
  have hs (ij : d × d) :
      (Real.sqrt ((spectralLeft ρ σ).prob ij) -
        Real.sqrt ((spectralRight ρ σ).prob ij))^2 =
      (spectralLeft ρ σ).prob ij + (spectralRight ρ σ).prob ij -
        2 * (Real.sqrt (ρ.M.H.eigenvalues ij.1) *
          Real.sqrt (σ.M.H.eigenvalues ij.2) * spectralWeight ρ.M σ.M ij.1 ij.2) := by
    change (Real.sqrt (ρ.M.H.eigenvalues ij.1 * spectralWeight ρ.M σ.M ij.1 ij.2) -
      Real.sqrt (σ.M.H.eigenvalues ij.2 * spectralWeight ρ.M σ.M ij.1 ij.2))^2 = _
    rw [Real.sqrt_mul (show 0 ≤ ρ.M.H.eigenvalues ij.1 from ρ.psd.eigenvalues_nonneg ij.1),
      Real.sqrt_mul (show 0 ≤ σ.M.H.eigenvalues ij.2 from σ.psd.eigenvalues_nonneg ij.2)]
    change _ = ρ.M.H.eigenvalues ij.1 * spectralWeight ρ.M σ.M ij.1 ij.2 +
      σ.M.H.eigenvalues ij.2 * spectralWeight ρ.M σ.M ij.1 ij.2 - _
    ring_nf
    rw [Real.sq_sqrt (show 0 ≤ ρ.M.H.eigenvalues ij.1 from ρ.psd.eigenvalues_nonneg ij.1),
      Real.sq_sqrt (show 0 ≤ σ.M.H.eigenvalues ij.2 from σ.psd.eigenvalues_nonneg ij.2),
      Real.sq_sqrt (spectralWeight_nonneg ρ.M σ.M ij.1 ij.2)]
    ring
  simp_rw [hs]
  rw [Finset.sum_sub_distrib, Finset.sum_add_distrib,
    (spectralLeft ρ σ).sum_one, (spectralRight ρ σ).sum_one,
    ← Finset.mul_sum, Fintype.sum_prod_type]
  ring

/-- A dimension-free operator square-root bound from the genuine Umegaki trace. -/
theorem sqrt_distance_le_relative_inner (ρ σ : MState d)
    (hs : σ.M.ker ≤ ρ.M.ker) :
    ‖ρ.M.sqrt - σ.M.sqrt‖^2 ≤ ⟪ρ.M,ρ.M.log - σ.M.log⟫ := by
  rw [sqrt_distance_spectral, relative_inner_eq_kl ρ σ hs]
  exact finite_hellinger_le _ _ (spectral_domination ρ σ hs)

/-- Euclidean vectorization fixes the Hilbert--Schmidt norm explicitly. -/
def hsVector (A : Matrix d d ℂ) : EuclideanSpace ℂ (d × d) := WithLp.toLp 2 A.vec

omit [DecidableEq d] in
theorem hsVector_inner (A B : Matrix d d ℂ) :
    inner ℂ (hsVector A) (hsVector B) = (Aᴴ * B).trace := by
  rw [EuclideanSpace.inner_eq_star_dotProduct]
  change B.vec ⬝ᵥ star A.vec = _
  rw [dotProduct_comm]
  exact Matrix.star_vec_dotProduct_vec A B

omit [DecidableEq d] in
theorem hsVector_norm_sq (A : Matrix d d ℂ) :
    ‖hsVector A‖^2 = (Aᴴ * A).trace.re := by
  rw [@norm_sq_eq_re_inner ℂ, hsVector_inner]
  rfl

omit [DecidableEq d] in
theorem hsVector_hermitian_norm (A : HermitianMat d ℂ) :
    ‖hsVector A.mat‖ = ‖A‖ := by
  apply (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).mp
  rw [hsVector_norm_sq, A.H]
  change ⟪A,A⟫ = ‖A‖^2
  exact real_inner_self_eq_norm_sq A

theorem hsVector_unitary_left (S A : Matrix d d ℂ) (hS : Sᴴ * S = 1) :
    ‖hsVector (S*A)‖ = ‖hsVector A‖ := by
  apply (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).mp
  rw [hsVector_norm_sq, hsVector_norm_sq, Matrix.conjTranspose_mul]
  simp only [Matrix.mul_assoc, ← Matrix.mul_assoc Sᴴ, hS, one_mul]

theorem hsVector_unitary_right (S A : Matrix d d ℂ) (hS : S * Sᴴ = 1) :
    ‖hsVector (A*S)‖ = ‖hsVector A‖ := by
  apply (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).mp
  rw [hsVector_norm_sq, hsVector_norm_sq, Matrix.conjTranspose_mul]
  congr 1
  simp only [Matrix.mul_assoc]
  rw [Matrix.trace_mul_comm Sᴴ]
  simp only [Matrix.mul_assoc, hS, mul_one]

omit [DecidableEq d] in
theorem re_trace_inner_le (A B : Matrix d d ℂ) :
    (Aᴴ * B).trace.re ≤ ‖hsVector A‖ * ‖hsVector B‖ := by
  rw [← hsVector_inner]
  exact re_inner_le_norm (𝕜 := ℂ) _ _

/-- The sign of the actual difference, with a harmless positive choice on its kernel. -/
def helstromSign (ρ σ : MState d) : Matrix d d ℂ :=
  (2 : ℝ) • (projLE 0 (ρ.M-σ.M)).mat - 1

theorem helstromSign_hermitian (ρ σ : MState d) :
    (helstromSign ρ σ)ᴴ = helstromSign ρ σ := by
  simp only [helstromSign, Matrix.conjTranspose_sub, Matrix.conjTranspose_smul,
    HermitianMat.conjTranspose_mat, Matrix.conjTranspose_one, star_trivial]

theorem helstromSign_sq (ρ σ : MState d) :
    helstromSign ρ σ * helstromSign ρ σ = 1 := by
  have hP := congrArg HermitianMat.mat (projLE_sq 0 (ρ.M-σ.M))
  rw [mat_pow,pow_two] at hP
  dsimp only [helstromSign]
  simp only [sub_mul, mul_sub, smul_mul_assoc, mul_smul_comm,
    hP, mul_one, one_mul]
  module

theorem helstromSign_attains (ρ σ : MState d) :
    (helstromSign ρ σ * (ρ.M-σ.M).mat).trace.re = 2 * TrDistance ρ σ := by
  have h := spectral_effect_attains (ρ.M-σ.M)
  rw [difference_posPart_trace] at h
  change ((projLE 0 (ρ.M-σ.M)).mat * (ρ.M-σ.M).mat).trace.re = _ at h
  simp only [helstromSign, sub_mul, smul_mul_assoc, one_mul,
    Matrix.trace_sub, Matrix.trace_smul, Complex.sub_re, Complex.smul_re, smul_eq_mul]
  change 2 * ((projLE 0 (ρ.M-σ.M)).mat * (ρ.M-σ.M).mat).trace.re -
    (ρ.M-σ.M).trace = _
  rw [h, trace_sub, ρ.tr, σ.tr]
  ring

/-- Actual half trace norm is bounded by operator square-root distance.
The argument uses the earned Helstrom sign and Euclidean Cauchy--Schwarz. -/
theorem traceDistance_le_sqrt_distance (ρ σ : MState d) :
    TrDistance ρ σ ≤ ‖ρ.M.sqrt-σ.M.sqrt‖ := by
  let S := helstromSign ρ σ
  let X := ρ.M.sqrt
  let Y := σ.M.sqrt
  let H := X-Y
  have hSh : Sᴴ = S := helstromSign_hermitian ρ σ
  have hSS : S*S = 1 := helstromSign_sq ρ σ
  have hX : ‖hsVector X.mat‖ = 1 := by
    rw [hsVector_hermitian_norm]
    have h := norm_sqrt_state ρ
    change ‖X‖^2 = 1 at h
    nlinarith [norm_nonneg X]
  have hY : ‖hsVector Y.mat‖ = 1 := by
    rw [hsVector_hermitian_norm]
    have h := norm_sqrt_state σ
    change ‖Y‖^2 = 1 at h
    nlinarith [norm_nonneg Y]
  have hn1 : ‖hsVector (X.mat*S)‖ = 1 :=
    (hsVector_unitary_right S X.mat (by rw [hSh,hSS])).trans hX
  have hn2 : ‖hsVector (S*Y.mat)‖ = 1 :=
    (hsVector_unitary_left S Y.mat (by rw [hSh,hSS])).trans hY
  have h1 := re_trace_inner_le (X.mat*S) H.mat
  have h2 := re_trace_inner_le (S*Y.mat) H.mat
  rw [hn1,one_mul,hsVector_hermitian_norm] at h1
  rw [hn2,one_mul,hsVector_hermitian_norm] at h2
  have hdecomp : (ρ.M-σ.M).mat = X.mat*H.mat + H.mat*Y.mat := by
    change ρ.M.mat-σ.M.mat = X.mat*(X.mat-Y.mat)+(X.mat-Y.mat)*Y.mat
    rw [mul_sub,sub_mul]
    have hx : X.mat*X.mat = ρ.M.mat := sqrt_sq ρ.nonneg
    have hy : Y.mat*Y.mat = σ.M.mat := sqrt_sq σ.nonneg
    rw [hx,hy]
    abel
  have he : 2*TrDistance ρ σ =
      ((X.mat*S)ᴴ*H.mat).trace.re + ((S*Y.mat)ᴴ*H.mat).trace.re := by
    rw [← helstromSign_attains, hdecomp, mul_add, Matrix.trace_add, Complex.add_re]
    dsimp only [S]
    rw [Matrix.conjTranspose_mul, Matrix.conjTranspose_mul,
      X.H,Y.H,helstromSign_hermitian]
    congr 1
    · rw [mul_assoc]
    · congr 1
      rw [← mul_assoc, Matrix.trace_mul_cycle]
  have hn : ‖H‖ = ‖ρ.M.sqrt-σ.M.sqrt‖ := rfl
  nlinarith

/-- A dimension-free, non-sharp quantum relative-entropy bound in natural-log units. -/
theorem traceDistance_sq_le_relative_inner (ρ σ : MState d)
    (hs : σ.M.ker ≤ ρ.M.ker) :
    (TrDistance ρ σ)^2 ≤ ⟪ρ.M,ρ.M.log-σ.M.log⟫ := by
  have h := traceDistance_le_sqrt_distance ρ σ
  have hg := sqrt_distance_le_relative_inner ρ σ hs
  have ht : 0 ≤ TrDistance ρ σ :=
    mul_nonneg (by norm_num : (0 : ℝ) ≤ 1/2) (Matrix.traceNorm_nonneg _)
  nlinarith [norm_nonneg (ρ.M.sqrt-σ.M.sqrt)]

/-- Support mismatch remains infinity, so this extended-real form has no missing case. -/
theorem traceDistance_sq_le_umegaki (ρ σ : MState d) :
    ENNReal.ofReal ((TrDistance ρ σ)^2) ≤ umegakiEntropy ρ σ := by
  classical
  unfold umegakiEntropy
  split_ifs with hs
  · exact ENNReal.ofReal_le_ofReal (traceDistance_sq_le_relative_inner ρ σ hs)
  · exact le_top

variable {a b c ι : Type*} [Fintype a] [Fintype b] [Fintype c] [Fintype ι]
  [DecidableEq a] [DecidableEq b] [DecidableEq c] [DecidableEq ι]

/-- Support containment of a reference for the second marginal lifts to the joint state. -/
theorem right_reference_support_mul (ρ : MState (a × b)) (Q : MState b)
    (hs : Q.M.ker ≤ ρ.traceLeft.M.ker) :
    ρ.m * ((1 : Matrix a a ℂ) ⊗ₖ Q.M.supportProj.mat) = ρ.m := by
  let P := Q.M.supportProj
  have hQ : 0 ≤ (1 : HermitianMat a ℂ) ⊗ₖ (1-P) :=
    kronecker_nonneg (by exact zero_le_one)
      (sub_nonneg.mpr (supportProjection_effect _).2)
  have hz : ⟪ρ.M,(1 : HermitianMat a ℂ) ⊗ₖ (1-P)⟫ = 0 := by
    rw [inner_one_kron]
    change ⟪ρ.traceLeft.M,1-Q.M.supportProj⟫ = 0
    rw [HermitianMat.inner_sub_left,inner_one,inner_supportProj_of_ker_le hs,sub_self]
  have hmul := (inner_zero_iff_mul_zero _ _ ρ.nonneg hQ).mp hz
  have hc : (1 : HermitianMat a ℂ) ⊗ₖ (1-P) = 1-(1 : HermitianMat a ℂ) ⊗ₖ P := by
    apply eq_sub_iff_add_eq.mpr
    rw [← kronecker_add,sub_add_cancel,kronecker_one_one]
  rw [hc] at hmul
  change ρ.m * (1-((1 : Matrix a a ℂ) ⊗ₖ P.mat)) = 0 at hmul
  rw [mul_sub,mul_one,sub_eq_zero] at hmul
  exact hmul.symm

theorem inner_marginal_reference_log (ρ : MState (a × b)) (Q : MState b)
    (hs : Q.M.ker ≤ ρ.traceLeft.M.ker) :
    ⟪ρ.M,(ρ.traceRight.prod Q).M.log⟫ =
      ⟪ρ.traceRight.M,ρ.traceRight.M.log⟫ + ⟪ρ.traceLeft.M,Q.M.log⟫ := by
  change ⟪ρ.M,(ρ.traceRight.M ⊗ₖ Q.M).log⟫ = _
  rw [log_kron_with_proj,HermitianMat.inner_add_right]
  congr 1
  · rw [inner_eq_re_trace,inner_eq_re_trace]
    have hf : (ρ.traceRight.M.log ⊗ₖ Q.M.supportProj).mat =
        ((1 : Matrix a a ℂ) ⊗ₖ Q.M.supportProj.mat) *
          (ρ.traceRight.M.log.mat ⊗ₖ (1 : Matrix b b ℂ)) := by
      rw [← Matrix.mul_kronecker_mul,one_mul,mul_one]
      rfl
    have hr := right_reference_support_mul ρ Q hs
    change ρ.M.mat * ((1 : Matrix a a ℂ) ⊗ₖ Q.M.supportProj.mat) = ρ.M.mat at hr
    rw [hf,← mul_assoc,hr,Matrix.trace_mul_kron_one_right]
    rfl
  · rw [inner_eq_re_trace,inner_eq_re_trace]
    have hf : (ρ.traceRight.M.supportProj ⊗ₖ Q.M.log).mat =
        (ρ.traceRight.M.supportProj.mat ⊗ₖ (1 : Matrix b b ℂ)) *
          ((1 : Matrix a a ℂ) ⊗ₖ Q.M.log.mat) := by
      rw [← Matrix.mul_kronecker_mul,mul_one,one_mul]
      rfl
    have hr := marginal_support_left_mul ρ
    change ρ.M.mat * (ρ.traceRight.M.supportProj.mat ⊗ₖ (1 : Matrix b b ℂ)) = ρ.M.mat at hr
    rw [hf,← mul_assoc,hr,Matrix.trace_mul_one_kron_right]
    rfl

/-- The actual product of all three conditional marginals. -/
def quantumProduct (τ : MState (a × b × c)) : MState (a × b × c) :=
  τ.traceRight.prod (τ.traceLeft.traceRight.prod τ.traceLeft.traceLeft)

theorem quantumProduct_kernel_le (τ : MState (a × b × c)) :
    (quantumProduct τ).M.ker ≤ τ.M.ker := by
  apply le_trans ?_ (marginal_product_kernel_le τ)
  exact ker_kron_le_of_le τ.traceRight.m τ.traceRight.m
    (τ.traceLeft.traceRight.prod τ.traceLeft.traceLeft).m τ.traceLeft.m
    le_rfl (marginal_product_kernel_le τ.traceLeft)

/-- The trace against the triple product is full correlation, including singular marginals. -/
theorem relative_inner_quantumProduct (τ : MState (a × b × c)) :
    ⟪τ.M,τ.M.log-(quantumProduct τ).M.log⟫ = totalCorrelation τ := by
  rw [HermitianMat.inner_sub_left]
  change ⟪τ.M,τ.M.log⟫ - ⟪τ.M,
    (τ.traceRight.prod (τ.traceLeft.traceRight.prod τ.traceLeft.traceLeft)).M.log⟫ = _
  rw [inner_marginal_reference_log τ _ (marginal_product_kernel_le τ.traceLeft),
    inner_marginal_product_log]
  simp only [totalCorrelation,Sᵥₙ_eq_neg_trace_log]
  rw [HermitianMat.inner_comm τ.M.log τ.M,
    HermitianMat.inner_comm τ.traceRight.M.log τ.traceRight.M,
    HermitianMat.inner_comm τ.traceLeft.traceRight.M.log τ.traceLeft.traceRight.M,
    HermitianMat.inner_comm τ.traceLeft.traceLeft.M.log τ.traceLeft.traceLeft.M]
  ring

theorem traceDistance_quantumProduct_le (τ : MState (a × b × c)) :
    TrDistance τ (quantumProduct τ) ≤ Real.sqrt (totalCorrelation τ) := by
  apply Real.le_sqrt_of_sq_le
  exact (traceDistance_sq_le_relative_inner τ _ (quantumProduct_kernel_le τ)).trans_eq
    (relative_inner_quantumProduct τ)

/-- Compress an actual global effect into one classical pointer block. -/
def pointerBlock (E : HermitianMat (ι × d) ℂ) (s : ι) : HermitianMat d ℂ :=
  ⟨E.mat.submatrix (Prod.mk s) (Prod.mk s),E.H.submatrix _⟩

omit [Fintype d] [DecidableEq d] [Fintype ι] [DecidableEq ι] in
theorem pointerBlock_nonneg (E : HermitianMat (ι × d) ℂ) (s : ι) (h : 0 ≤ E) :
    0 ≤ pointerBlock E s := by
  exact zero_le_iff.mpr ((zero_le_iff.mp h).submatrix _)

omit [Fintype d] [Fintype ι] in
theorem pointerBlock_effect (E : HermitianMat (ι × d) ℂ) (s : ι)
    (h0 : 0 ≤ E) (h1 : E ≤ 1) :
    0 ≤ pointerBlock E s ∧ pointerBlock E s ≤ 1 := by
  refine ⟨pointerBlock_nonneg E s h0,sub_nonneg.mp ?_⟩
  have h := pointerBlock_nonneg (1-E) s (sub_nonneg.mpr h1)
  have he : pointerBlock (1-E) s = 1-pointerBlock E s := by
    ext i j
    change ((1 : Matrix (ι × d) (ι × d) ℂ) (s,i) (s,j) - E.mat (s,i) (s,j)) =
      (1 : Matrix d d ℂ) i j - E.mat (s,i) (s,j)
    simp [Matrix.one_apply]
  rwa [he] at h

theorem inner_cq (E : HermitianMat (ι × d) ℂ) (p : ProbDistribution ι)
    (τ : ι → MState d) :
    ⟪E,(FiniteQuantumRecordNondisturbance.cqState p τ).M⟫ =
      ∑ s, (p s : ℝ) * ⟪pointerBlock E s,(τ s).M⟫ := by
  have ht : (E.mat*(FiniteQuantumRecordNondisturbance.cqState p τ).m).trace =
      ∑ s, (p s : ℂ) * ((pointerBlock E s).mat*(τ s).m).trace := by
    simp only [Matrix.trace,Matrix.diag_apply,Matrix.mul_apply,Fintype.sum_prod_type]
    simp_rw [quantum_cq_blocks]
    simp only [mul_ite,mul_zero,Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro s _
    apply Finset.sum_congr rfl
    intro e _
    rw [Finset.sum_comm]
    simp only [Finset.sum_ite_eq',Finset.mem_univ,ite_true]
    apply Finset.sum_congr rfl
    intro f _
    change E.mat (s,e) (s,f) * ((p s : ℂ) * (τ s).m f e) =
      (p s : ℂ) * (E.mat (s,e) (s,f) * (τ s).m f e)
    ring
  rw [inner_eq_re_trace]
  change (E.mat*(FiniteQuantumRecordNondisturbance.cqState p τ).m).trace.re = _
  rw [ht]
  rw [Complex.re_sum]
  apply Finset.sum_congr rfl
  intro s _
  change ((p s : ℂ) * ((pointerBlock E s).mat * (τ s).m).trace).re =
    (p s : ℝ) * ((pointerBlock E s).mat * (τ s).m).trace.re
  simp

/-- A direct cq trace-distance bound from compression of the global Helstrom effect. -/
theorem traceDistance_cq_le (p : ProbDistribution ι) (τ ω : ι → MState d) :
    TrDistance (FiniteQuantumRecordNondisturbance.cqState p τ)
      (FiniteQuantumRecordNondisturbance.cqState p ω) ≤
        ∑ s, (p s : ℝ) * TrDistance (τ s) (ω s) := by
  let ρ := FiniteQuantumRecordNondisturbance.cqState p τ
  let σ := FiniteQuantumRecordNondisturbance.cqState p ω
  let P := projLE 0 (ρ.M-σ.M)
  have hp := spectral_effect_attains (ρ.M-σ.M)
  rw [difference_posPart_trace] at hp
  change ⟪P,ρ.M-σ.M⟫ = TrDistance ρ σ at hp
  rw [← hp,HermitianMat.inner_sub_left]
  change ⟪P,(FiniteQuantumRecordNondisturbance.cqState p τ).M⟫ -
    ⟪P,(FiniteQuantumRecordNondisturbance.cqState p ω).M⟫ ≤ _
  rw [inner_cq,inner_cq,← Finset.sum_sub_distrib]
  apply Finset.sum_le_sum
  intro s _
  rw [← mul_sub,← HermitianMat.inner_sub_left]
  apply mul_le_mul_of_nonneg_left _ Prob.zero_le_coe
  have he := pointerBlock_effect P s (projLE_nonneg _ _) (projLE_le_one _ _)
  exact (effect_inner_le_posPart ((τ s).M-(ω s).M) (pointerBlock P s) he.1 he.2).trans_eq
    (difference_posPart_trace (τ s) (ω s))

/-- The cq product reference keeps the actual pointer probabilities and actual marginals. -/
def quantumProductReference (p : ProbDistribution ι) (τ : ι → MState (a × b × c)) :=
  FiniteQuantumRecordNondisturbance.cqState p (fun s => quantumProduct (τ s))

theorem quantumProductReference_sbs (p : ProbDistribution ι)
    (τ : ι → MState (a × b × c)) (horth : QuantumOrthogonalRecords p τ) :
    FixedPointerSBS3 p (quantumProductReference p τ) := by
  refine ⟨fun s => (τ s).traceRight,fun s => (τ s).traceLeft.traceRight,
    fun s => (τ s).traceLeft.traceLeft,horth,?_⟩
  exact (quantum_cq_product_blocks_iff p (fun s => quantumProduct (τ s)) _ _ _).mpr
    (fun _ _ => rfl)

/-- Arbitrary quantum conditional blocks obey the non-sharp square-root correlation bound.
Orthogonal records are not needed for this distance inequality. -/
theorem traceDistance_quantumProductReference_le (p : ProbDistribution ι)
    (τ : ι → MState (a × b × c)) :
    TrDistance (FiniteQuantumRecordNondisturbance.cqState p τ) (quantumProductReference p τ) ≤
      Real.sqrt (quantumConditionalCorrelation p τ) := by
  apply (traceDistance_cq_le p τ (fun s => quantumProduct (τ s))).trans
  apply (Finset.sum_le_sum (s := Finset.univ) (fun s _ =>
    mul_le_mul_of_nonneg_left (traceDistance_quantumProduct_le (τ s)) Prob.zero_le_coe)).trans
  have h := Real.sum_sqrt_mul_sqrt_le Finset.univ
    (f := fun s => (p s : ℝ)) (g := fun s => (p s : ℝ)*totalCorrelation (τ s))
    (fun _ => Prob.zero_le_coe)
    (fun s => mul_nonneg Prob.zero_le_coe (totalCorrelation_nonneg (τ s)))
  have he (s : ι) : Real.sqrt (p s : ℝ)*Real.sqrt ((p s : ℝ)*totalCorrelation (τ s)) =
      (p s : ℝ)*Real.sqrt (totalCorrelation (τ s)) := by
    rw [Real.sqrt_mul Prob.zero_le_coe,← mul_assoc,Real.mul_self_sqrt Prob.zero_le_coe]
  simpa only [he,p.normalized,Real.sqrt_one,one_mul,quantumConditionalCorrelation] using h

/-- A concrete SBS reference and an actual trace-distance estimate under perfect local records. -/
theorem quantum_approximation (p : ProbDistribution ι) (τ : ι → MState (a × b × c))
    (hread : PerfectLocalReadout p τ) :
    FixedPointerSBS3 p (quantumProductReference p τ) ∧
      TrDistance (FiniteQuantumRecordNondisturbance.cqState p τ) (quantumProductReference p τ) ≤
        Real.sqrt (quantumConditionalCorrelation p τ) :=
  ⟨quantumProductReference_sbs p τ ((perfectLocalReadout_iff p τ).mp hread),
    traceDistance_quantumProductReference_le p τ⟩


/-- A Schmidt vector with unequal positive coefficients, giving a genuinely noncommuting
joint state and product of its marginals. -/
def tiltedKet : Ket (Fin 2 × Fin 2) where
  vec ij := if ij.1=ij.2 then
    (if ij.1=0 then (3 : ℂ) else 1) / (Real.sqrt 10 : ℂ) else 0
  normalized' := by
    norm_num [Fintype.sum_prod_type, Fin.sum_univ_two, ← Complex.normSq_eq_norm_sq,
      Complex.normSq_div, Complex.normSq_ofReal,
      Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 10)]

def tiltedDensity : MState (Fin 2 × Fin 2) := MState.pure tiltedKet

def tiltedPolarization : Prob := ⟨4/5, by constructor <;> norm_num⟩

theorem tiltedDensity_matrix (i j k l : Fin 2) :
    tiltedDensity.m (i,j) (k,l) = if i=j ∧ k=l then
      ((if i=0 then (3 : ℂ) else 1) * (if k=0 then (3 : ℂ) else 1)) / 10 else 0 := by
  have hs : (Real.sqrt 10 : ℂ)⁻¹ * (Real.sqrt 10 : ℂ)⁻¹ = (10 : ℂ)⁻¹ := by
    rw [← mul_inv, ← Complex.ofReal_mul, Real.mul_self_sqrt (by norm_num)]
    norm_num
  simp only [tiltedDensity, MState.pure_apply, tiltedKet, Ket.apply]
  fin_cases i <;> fin_cases j <;> fin_cases k <;> fin_cases l <;>
    norm_num [div_eq_mul_inv, Complex.conj_ofReal, map_ofNat]
  · linear_combination 9 * hs
  · linear_combination 3 * hs
  · linear_combination 3 * hs
  · simpa using hs

theorem tiltedDensity_marginals :
    tiltedDensity.traceRight = zState tiltedPolarization ∧
    tiltedDensity.traceLeft = zState tiltedPolarization := by
  constructor
  · apply MState.ext_m
    ext i j
    change (∑ k, tiltedDensity.m (i,k) (j,k)) = (zState tiltedPolarization).m i j
    simp_rw [tiltedDensity_matrix]
    rw [zState_matrix]
    fin_cases i <;> fin_cases j <;> norm_num [tiltedPolarization, Fin.sum_univ_two]
  · apply MState.ext_m
    ext i j
    change (∑ k, tiltedDensity.m (k,i) (k,j)) = (zState tiltedPolarization).m i j
    simp_rw [tiltedDensity_matrix]
    rw [zState_matrix]
    fin_cases i <;> fin_cases j <;> norm_num [tiltedPolarization, Fin.sum_univ_two]

def tiltedReference := (zState tiltedPolarization).prod (zState tiltedPolarization)

theorem tilted_noncommuting :
    (tiltedDensity.m * tiltedReference.m - tiltedReference.m * tiltedDensity.m) (0,0) (1,1) =
      (-6/25 : ℂ) := by
  simp only [Matrix.sub_apply,Matrix.mul_apply,Fintype.sum_prod_type]
  simp_rw [tiltedDensity_matrix]
  simp only [tiltedReference,SpectrumBroadcastIndependenceBoundary.prod_apply,zState_matrix]
  norm_num [tiltedPolarization,Fin.sum_univ_two]

theorem tilted_mutualInfo : qMutualInfo tiltedDensity = 2 * Real.binEntropy (9/10) := by
  rw [qMutualInfo,tiltedDensity_marginals.1,tiltedDensity_marginals.2]
  simp only [tiltedDensity,Sᵥₙ_of_pure_zero,sub_zero]
  have hs : Sᵥₙ (zState tiltedPolarization) = Real.binEntropy (9/10) := by
    rw [zState,Sᵥₙ_ofClassical,Hₛ_coin]
    norm_num [tiltedPolarization]
  rw [hs]
  ring

theorem tilted_mutualInfo_range :
    0 < qMutualInfo tiltedDensity ∧ qMutualInfo tiltedDensity < 1 := by
  rw [tilted_mutualInfo]
  constructor
  · exact mul_pos (by norm_num) (Real.binEntropy_pos (by norm_num) (by norm_num))
  · have h1 := Real.log_le_sub_one_of_pos (by norm_num : (0 : ℝ) < 10/9)
    have h2 := Real.log_le_sub_one_of_pos (by norm_num : (0 : ℝ) < 2)
    have h3 : Real.log (10 : ℝ) < Real.log ((2 : ℝ)^4) :=
      Real.log_lt_log (by norm_num) (by norm_num)
    rw [Real.log_pow] at h3
    norm_num [Real.binEntropy] at *
    linarith

/-- The non-sharp bound is already nontrivial on a noncommuting joint/product pair. -/
theorem tilted_quantitative_control :
    0 < TrDistance tiltedDensity tiltedReference ∧
    TrDistance tiltedDensity tiltedReference ≤ Real.sqrt (2 * Real.binEntropy (9/10)) ∧
    Real.sqrt (2 * Real.binEntropy (9/10)) < 1 ∧
    tiltedDensity.m * tiltedReference.m ≠ tiltedReference.m * tiltedDensity.m := by
  have hs : tiltedReference.M.ker ≤ tiltedDensity.M.ker := by
    simpa only [tiltedDensity_marginals.1,tiltedDensity_marginals.2,tiltedReference] using
      marginal_product_kernel_le tiltedDensity
  have he : ⟪tiltedDensity.M,tiltedDensity.M.log-tiltedReference.M.log⟫ =
      2 * Real.binEntropy (9/10) := by
    rw [← tilted_mutualInfo]
    simpa only [tiltedDensity_marginals.1,tiltedDensity_marginals.2,tiltedReference] using
      relative_inner_eq_mutualInfo tiltedDensity
  have hn : tiltedDensity.m * tiltedReference.m ≠ tiltedReference.m * tiltedDensity.m := by
    intro h
    have hc := tilted_noncommuting
    rw [h,sub_self] at hc
    norm_num at hc
  have hpos : 0 < TrDistance tiltedDensity tiltedReference := by
    have hnon : 0 ≤ TrDistance tiltedDensity tiltedReference :=
      mul_nonneg (by norm_num : (0 : ℝ) ≤ 1/2) (Matrix.traceNorm_nonneg _)
    apply lt_of_le_of_ne hnon
    intro hz
    have hzero : (tiltedDensity.m-tiltedReference.m).traceNorm = 0 := by
      change 0 = (1/2 : ℝ) * (tiltedDensity.m-tiltedReference.m).traceNorm at hz
      linarith
    have heq := sub_eq_zero.mp ((Matrix.traceNorm_zero_iff _).mp hzero)
    exact hn (by rw [heq])
  refine ⟨hpos,Real.le_sqrt_of_sq_le ((traceDistance_sq_le_relative_inner _ _ hs).trans_eq he),
    ?_,hn⟩
  have hr := tilted_mutualInfo_range.2
  rw [tilted_mutualInfo] at hr
  exact (Real.sqrt_lt' (by norm_num : (0 : ℝ) < 1)).mpr (by simpa using hr)

/-- All three positive mixed records remain exactly their product reference. -/
theorem three_mixed_reference_control :
    FixedPointerSBS3 (ProbDistribution.uniform : ProbDistribution (Fin 3))
      (quantumProductReference ProbDistribution.uniform mixedTriple) ∧
    TrDistance (FiniteQuantumRecordNondisturbance.cqState ProbDistribution.uniform mixedTriple)
      (quantumProductReference ProbDistribution.uniform mixedTriple) = 0 := by
  have hs := (quantum_sbs_iff _ _).mp three_mixed_sbs_control.1
  refine ⟨quantumProductReference_sbs _ _ hs.1,?_⟩
  have h := traceDistance_quantumProductReference_le
    (ProbDistribution.uniform : ProbDistribution (Fin 3)) mixedTriple
  rw [hs.2,Real.sqrt_zero] at h
  exact le_antisymm h (mul_nonneg (by norm_num) (Matrix.traceNorm_nonneg _))

/-- A zero-weight entangled block does not disturb the exact active cq reference. -/
theorem inactive_reference_control :
    TrDistance (FiniteQuantumRecordNondisturbance.cqState
      (ProbDistribution.constant (0 : Fin 2)) inactiveQuantumBlocks)
      (quantumProductReference (ProbDistribution.constant 0) inactiveQuantumBlocks) = 0 ∧
    0 < totalCorrelation (inactiveQuantumBlocks 1) ∧
    (ProbDistribution.constant (0 : Fin 2) 1 : ℝ) = 0 := by
  have hs := (quantum_sbs_iff _ _).mp inactive_entangled_control.1
  refine ⟨?_,inactive_entangled_control.2.2.1,inactive_entangled_control.2.1⟩
  have h := traceDistance_quantumProductReference_le
    (ProbDistribution.constant (0 : Fin 2)) inactiveQuantumBlocks
  rw [hs.2,Real.sqrt_zero] at h
  exact le_antisymm h (mul_nonneg (by norm_num) (Matrix.traceNorm_nonneg _))


/-- Trace distance separates actual states, using only the proved trace-norm zero criterion. -/
theorem traceDistance_eq_zero_iff (ρ σ : MState d) : TrDistance ρ σ = 0 ↔ ρ=σ := by
  constructor
  · intro h
    have hz : (ρ.m-σ.m).traceNorm = 0 := by
      change (1/2 : ℝ) * (ρ.m-σ.m).traceNorm = 0 at h
      linarith
    exact MState.ext_m (sub_eq_zero.mp ((Matrix.traceNorm_zero_iff _).mp hz))
  · rintro rfl
    simp [TrDistance]

/-- Vanishing distance to this actual reference is equivalent to vanishing full correlation. -/
theorem traceDistance_quantumProductReference_eq_zero_iff (p : ProbDistribution ι)
    (τ : ι → MState (a × b × c)) :
    TrDistance (FiniteQuantumRecordNondisturbance.cqState p τ)
      (quantumProductReference p τ) = 0 ↔ quantumConditionalCorrelation p τ = 0 := by
  constructor
  · intro h
    have heq := (traceDistance_eq_zero_iff _ _).mp h
    apply (quantumConditionalCorrelation_zero_iff p τ).mpr
    intro s hs
    apply MState.ext_m
    ext e f
    have he := congrArg (fun q : MState (ι × (a × b × c)) => q.m (s,e) (s,f)) heq
    change (FiniteQuantumRecordNondisturbance.cqState p τ).m (s,e) (s,f) =
      (FiniteQuantumRecordNondisturbance.cqState p (fun t => quantumProduct (τ t))).m
        (s,e) (s,f) at he
    rw [quantum_cq_blocks,quantum_cq_blocks,if_pos rfl,if_pos rfl] at he
    have hp : (p s : ℂ) ≠ 0 := by exact_mod_cast hs.ne'
    exact mul_left_cancel₀ hp he
  · intro h
    have hd := traceDistance_quantumProductReference_le p τ
    rw [h,Real.sqrt_zero] at hd
    exact le_antisymm hd (mul_nonneg (by norm_num : (0 : ℝ) ≤ 1/2) (Matrix.traceNorm_nonneg _))

def tiltedTriple := basisZero.prod tiltedDensity

theorem tiltedTriple_correlation : totalCorrelation tiltedTriple =
    2 * Real.binEntropy (9/10) := by
  rw [totalCorrelation_split]
  have hz : qMutualInfo tiltedTriple = 0 := by
    apply (mutualInfo_zero_iff_product _).mpr
    simp [tiltedTriple]
  rw [hz,zero_add]
  simpa [tiltedTriple] using tilted_mutualInfo

/-- A positive quantum-correlation cq control with a bound strictly below one.
The singleton pointer isolates the quantum conditional block; three active pointer labels
are independently exercised by `three_mixed_reference_control`. -/
theorem tilted_cq_control :
    let p : ProbDistribution Unit := ProbDistribution.constant ()
    let τ : Unit → MState (Fin 2 × Fin 2 × Fin 2) := fun _ => tiltedTriple
    FixedPointerSBS3 p (quantumProductReference p τ) ∧
    quantumConditionalCorrelation p τ = 2 * Real.binEntropy (9/10) ∧
    0 < TrDistance (FiniteQuantumRecordNondisturbance.cqState p τ)
      (quantumProductReference p τ) ∧
    TrDistance (FiniteQuantumRecordNondisturbance.cqState p τ)
      (quantumProductReference p τ) ≤ Real.sqrt (2 * Real.binEntropy (9/10)) ∧
    Real.sqrt (2 * Real.binEntropy (9/10)) < 1 := by
  dsimp only
  let p : ProbDistribution Unit := ProbDistribution.constant ()
  let τ : Unit → MState (Fin 2 × Fin 2 × Fin 2) := fun _ => tiltedTriple
  have ho : QuantumOrthogonalRecords p τ := by
    intro i j _ _ hij
    exact (hij (Subsingleton.elim _ _)).elim
  have hs := quantumProductReference_sbs p τ ho
  have hc : quantumConditionalCorrelation p τ = 2 * Real.binEntropy (9/10) := by
    change (∑ s : Unit, (p s : ℝ) * totalCorrelation tiltedTriple) = _
    rw [Fintype.sum_unique]
    have hp : (p default : ℝ) = 1 := by
      norm_num [p,ProbDistribution.constant,ProbDistribution.funlike_apply]
    rw [hp,one_mul,tiltedTriple_correlation]
  have hd := traceDistance_quantumProductReference_le p τ
  rw [hc] at hd
  refine ⟨hs,hc,?_,hd,tilted_quantitative_control.2.2.1⟩
  apply lt_of_le_of_ne (mul_nonneg (by norm_num : (0 : ℝ) ≤ 1/2) (Matrix.traceNorm_nonneg _))
  intro hz
  have hzero := (traceDistance_quantumProductReference_eq_zero_iff p τ).mp hz.symm
  rw [hc,← tilted_mutualInfo] at hzero
  exact (ne_of_gt tilted_mutualInfo_range.1) hzero

/-- The eigenvalues are fixed as a set, with no assumption on their canonical ordering. -/
theorem qubit_eigenvalues_of_det (ρ : MState (Fin 2))
    (hd : ρ.m.det = (3 / 16 : ℂ)) (i : Fin 2) :
    ρ.M.H.eigenvalues i = 1/4 ∨ ρ.M.H.eigenvalues i = 3/4 := by
  have hs := HermitianMat.sum_eigenvalues_eq_trace ρ.M
  rw [Fin.sum_univ_two,ρ.tr] at hs
  have hp : ρ.M.H.eigenvalues 0 * ρ.M.H.eigenvalues 1 = (3 / 16 : ℝ) := by
    have h := ρ.Hermitian.det_eq_prod_eigenvalues
    rw [hd,Fin.prod_univ_two] at h
    have hr := congrArg Complex.re h
    norm_num at hr
    exact hr.symm
  have h0 : (ρ.M.H.eigenvalues 0-1/4)*(ρ.M.H.eigenvalues 0-3/4)=0 := by
    linear_combination (ρ.M.H.eigenvalues 0) * hs - hp
  have h1 : (ρ.M.H.eigenvalues 1-1/4)*(ρ.M.H.eigenvalues 1-3/4)=0 := by
    linear_combination (ρ.M.H.eigenvalues 1) * hs - hp
  have hpoly : (ρ.M.H.eigenvalues i-1/4)*(ρ.M.H.eigenvalues i-3/4)=0 := by
    fin_cases i
    · exact h0
    · exact h1
  rcases mul_eq_zero.mp hpoly with h | h
  · left; linarith
  · right; linarith

theorem qubit_spectral_tv (ρ σ : MState (Fin 2))
    (hρ : ρ.m.det = (3 / 16 : ℂ)) (hσ : σ.m.det = (3 / 16 : ℂ)) :
    (∑ ij, |(spectralLeft ρ σ).prob ij - (spectralRight ρ σ).prob ij|)/2 =
      ‖ρ.M-σ.M‖^2 := by
  have hgap (i j : Fin 2) : |ρ.M.H.eigenvalues i-σ.M.H.eigenvalues j| =
      2*(ρ.M.H.eigenvalues i-σ.M.H.eigenvalues j)^2 := by
    rcases qubit_eigenvalues_of_det ρ hρ i with hi | hi <;>
      rcases qubit_eigenvalues_of_det σ hσ j with hj | hj <;> rw [hi,hj] <;> norm_num
  rw [norm_sub_sq_spectral,Fintype.sum_prod_type]
  change (∑ i, ∑ j, |ρ.M.H.eigenvalues i * spectralWeight ρ.M σ.M i j -
    σ.M.H.eigenvalues j * spectralWeight ρ.M σ.M i j|)/2 = _
  simp_rw [← sub_mul,abs_mul,abs_of_nonneg (spectralWeight_nonneg _ _ _ _),hgap]
  simp_rw [mul_assoc,← Finset.mul_sum]
  ring

/-- On compatible support, actual spectral couplings preserve relative entropy, but their
total variation need not bound quantum trace distance. This blocks a sharp Pinsker shortcut. -/
theorem spectral_tv_counterexample :
    let r : Prob := ⟨1/2, by constructor <;> norm_num⟩
    (∑ ij, |(spectralLeft (zState r) (xState r)).prob ij -
      (spectralRight (zState r) (xState r)).prob ij|)/2 = (1/4 : ℝ) ∧
    (1/4 : ℝ) < TrDistance (zState r) (xState r) := by
  dsimp only
  let r : Prob := ⟨1/2, by constructor <;> norm_num⟩
  have hρ : (zState r).m.det = (3 / 16 : ℂ) := by
    convert (mixed_determinants r).1 using 1; norm_num [r]
  have hσ : (xState r).m.det = (3 / 16 : ℂ) := by
    convert (mixed_determinants r).2 using 1; norm_num [r]
  constructor
  · rw [qubit_spectral_tv _ _ hρ hσ,← real_inner_self_eq_norm_sq]
    change ⟪(zState r).M-(xState r).M,(zState r).M-(xState r).M⟫ = (1/4 : ℝ)
    rw [HermitianMat.inner_eq_re_trace]
    change (((zState r).m-(xState r).m)*((zState r).m-(xState r).m)).trace.re = _
    rw [zState_matrix,xState_matrix]
    norm_num [r,Matrix.trace,Matrix.mul_apply,Fin.sum_univ_two]
  · rw [rotated_traceDistance]
    dsimp [r]
    nlinarith [Real.sq_sqrt (show (0 : ℝ) ≤ 1/2 by norm_num),Real.sqrt_nonneg (1/2)]

#check quantumProduct
#check quantumProductReference
#check traceDistance_sq_le_umegaki
#check quantum_approximation
#check tilted_cq_control
#check spectral_tv_counterexample

assert_pure_kernel scalar_hellinger_le
assert_pure_kernel finite_hellinger_le
assert_pure_kernel norm_sqrt_state
assert_pure_kernel sqrt_distance_spectral
assert_pure_kernel sqrt_distance_le_relative_inner
assert_pure_kernel hsVector
assert_pure_kernel hsVector_inner
assert_pure_kernel hsVector_norm_sq
assert_pure_kernel hsVector_hermitian_norm
assert_pure_kernel hsVector_unitary_left
assert_pure_kernel hsVector_unitary_right
assert_pure_kernel re_trace_inner_le
assert_pure_kernel helstromSign
assert_pure_kernel helstromSign_hermitian
assert_pure_kernel helstromSign_sq
assert_pure_kernel helstromSign_attains
assert_pure_kernel traceDistance_le_sqrt_distance
assert_pure_kernel traceDistance_sq_le_relative_inner
assert_pure_kernel traceDistance_sq_le_umegaki
assert_pure_kernel right_reference_support_mul
assert_pure_kernel inner_marginal_reference_log
assert_pure_kernel quantumProduct
assert_pure_kernel quantumProduct_kernel_le
assert_pure_kernel relative_inner_quantumProduct
assert_pure_kernel traceDistance_quantumProduct_le
assert_pure_kernel pointerBlock
assert_pure_kernel pointerBlock_nonneg
assert_pure_kernel pointerBlock_effect
assert_pure_kernel inner_cq
assert_pure_kernel traceDistance_cq_le
assert_pure_kernel quantumProductReference
assert_pure_kernel quantumProductReference_sbs
assert_pure_kernel traceDistance_quantumProductReference_le
assert_pure_kernel quantum_approximation
assert_pure_kernel tiltedKet
assert_pure_kernel tiltedDensity
assert_pure_kernel tiltedPolarization
assert_pure_kernel tiltedDensity_matrix
assert_pure_kernel tiltedDensity_marginals
assert_pure_kernel tiltedReference
assert_pure_kernel tilted_noncommuting
assert_pure_kernel tilted_mutualInfo
assert_pure_kernel tilted_mutualInfo_range
assert_pure_kernel tilted_quantitative_control
assert_pure_kernel three_mixed_reference_control
assert_pure_kernel inactive_reference_control
assert_pure_kernel traceDistance_eq_zero_iff
assert_pure_kernel traceDistance_quantumProductReference_eq_zero_iff
assert_pure_kernel tiltedTriple
assert_pure_kernel tiltedTriple_correlation
assert_pure_kernel tilted_cq_control
assert_pure_kernel qubit_eigenvalues_of_det
assert_pure_kernel qubit_spectral_tv
assert_pure_kernel spectral_tv_counterexample

#print axioms sqrt_distance_le_relative_inner
#print axioms traceDistance_sq_le_umegaki
#print axioms quantum_approximation
#print axioms traceDistance_quantumProductReference_eq_zero_iff
#print axioms tilted_quantitative_control
#print axioms three_mixed_reference_control
#print axioms inactive_reference_control
#print axioms tilted_cq_control
#print axioms spectral_tv_counterexample
end PhysProof.QuantumDarwinism.SpectrumBroadcastQuantumApproximation
