/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcastQuantumApproximation

/- @dashboard
id: finite_quantum_holevo_saturation
label: Holevo saturation and perfect quantum records
phase: 6
difficulty: very-hard
blocks:
blockedBy: spectrum_broadcast_quantum_approximation
desc: Actual cq entropy saturation earns orthogonal active quantum records.
relevance: Connects mutual-information saturation to the content-bearing SBS criterion.
integrity: 100
findings: 0
contagion: 0
---
# Exact Holevo saturation

Finite actual density matrices are retained, including singular states and
zero-weight labels. The original opaque Quantum Darwinism interfaces remain
unchanged. Saturation here means chi equals pointer entropy; it does not mean
accessible information merely attains chi. Full conditional independence remains
an independent requirement for SBS.
-/

set_option autoImplicit false
noncomputable section
open scoped BigOperators RealInnerProductSpace Matrix ComplexOrder Kronecker
open HermitianMat Complex

namespace PhysProof.QuantumDarwinism.FiniteQuantumHolevoSaturation
open SpectrumBroadcastQuantumCriterion SpectrumBroadcastQuantumApproximation
open SpectrumBroadcastDiagonalCriterion FiniteQuantumPerfectRecords
open FiniteQuantumRecordNondisturbance FiniteQuantumRecordDiscrimination

variable {d ι : Type*} [Fintype d] [DecidableEq d] [Fintype ι] [DecidableEq ι]

/-- Pairing with a diagonal operator depends only on the actual matrix diagonal. -/
theorem inner_diagonal_eq (G : MState d) (q : ProbDistribution d)
    (hdiag : ∀ i, G.m i i = (q i : ℂ)) (f : ℝ → ℝ) :
    ⟪G.M,diagonal ℂ (fun i => f (q i : ℝ))⟫ =
      ⟪(MState.ofClassical q).M,diagonal ℂ (fun i => f (q i : ℝ))⟫ := by
  rw [inner_eq_re_trace,inner_eq_re_trace]
  congr 1
  simp only [Matrix.trace,Matrix.diag_apply,Matrix.mul_apply,diagonal_mat,
    Matrix.diagonal,Matrix.of_apply,mul_ite,mul_zero,Finset.sum_ite_eq',
    Finset.mem_univ,ite_true]
  apply Finset.sum_congr rfl
  intro i _
  change G.m i i * _ = (MState.ofClassical q).m i i * _
  simp [hdiag,SpectrumBroadcastIndependenceBoundary.classical_apply]

/-- Positivity earns support containment even when diagonal probabilities vanish. -/
theorem diagonal_kernel_le (G : MState d) (q : ProbDistribution d)
    (hdiag : ∀ i, G.m i i = (q i : ℂ)) :
    (MState.ofClassical q).M.ker ≤ G.M.ker := by
  let D := (MState.ofClassical q).M
  let P := D.supportProj
  have hpair : ⟪G.M,P⟫ = ⟪D,P⟫ := by
    simp only [P,supportProj_eq_cfc]
    change ⟪G.M,(diagonal ℂ (fun i => (q i : ℝ))).cfc
      (fun x => if x = 0 then 0 else 1)⟫ =
      ⟪D,(diagonal ℂ (fun i => (q i : ℝ))).cfc (fun x => if x = 0 then 0 else 1)⟫
    simp only [cfc_diagonal]
    exact inner_diagonal_eq G q hdiag (fun x => if x = 0 then 0 else 1)
  have hz : ⟪G.M,1-P⟫ = 0 := by
    rw [HermitianMat.inner_sub_left,inner_one,G.tr,hpair]
    change 1 - ⟪D,D.supportProj⟫ = 0
    rw [inner_supportProj_self]
    rw [show D.trace = 1 from (MState.ofClassical q).tr]
    ring
  have hm := (inner_zero_iff_mul_zero G.M (1-P) G.nonneg
    (sub_nonneg.mpr (supportProjection_effect D).2)).mp hz
  change G.m * (1-P.mat) = 0 at hm
  rw [mul_sub,mul_one,sub_eq_zero] at hm
  intro v hv
  have hp : v ∈ P.ker := by simpa only [P,supportProjection_ker] using hv
  rw [mem_ker_iff_mulVec_zero] at hp ⊢
  change G.m.mulVec (v : d → ℂ) = 0
  rw [hm,← Matrix.mulVec_mulVec,hp,Matrix.mulVec_zero]

/-- The actual relative-entropy trace is the diagonal entropy gain, with support earned. -/
theorem diagonal_relative_inner (G : MState d) (q : ProbDistribution d)
    (hdiag : ∀ i, G.m i i = (q i : ℂ)) :
    ⟪G.M,G.M.log-(MState.ofClassical q).M.log⟫ = Hₛ q-Sᵥₙ G := by
  have hpair : ⟪G.M,(MState.ofClassical q).M.log⟫ =
      ⟪(MState.ofClassical q).M,(MState.ofClassical q).M.log⟫ := by
    change ⟪G.M,(diagonal ℂ (fun i => (q i : ℝ))).cfc Real.log⟫ =
      ⟪(MState.ofClassical q).M,(diagonal ℂ (fun i => (q i : ℝ))).cfc Real.log⟫
    simp only [cfc_diagonal]
    exact inner_diagonal_eq G q hdiag Real.log
  rw [HermitianMat.inner_sub_left,hpair,← Sᵥₙ_ofClassical q]
  simp only [Sᵥₙ_eq_neg_trace_log]
  rw [HermitianMat.inner_comm G.M.log G.M,
    HermitianMat.inner_comm (MState.ofClassical q).M.log (MState.ofClassical q).M]
  ring

theorem entropy_le_diagonal (G : MState d) (q : ProbDistribution d)
    (hdiag : ∀ i, G.m i i = (q i : ℂ)) : Sᵥₙ G ≤ Hₛ q := by
  have h := relative_inner_nonneg G (MState.ofClassical q) (diagonal_kernel_le G q hdiag)
  rw [diagonal_relative_inner G q hdiag] at h
  linarith

theorem entropy_eq_diagonal_iff (G : MState d) (q : ProbDistribution d)
    (hdiag : ∀ i, G.m i i = (q i : ℂ)) :
    Sᵥₙ G = Hₛ q ↔ G = MState.ofClassical q := by
  rw [← relative_inner_eq_zero_iff G _ (diagonal_kernel_le G q hdiag),
    diagonal_relative_inner G q hdiag,sub_eq_zero,eq_comm]

/-- The actual mean state is the quantum marginal of the cq ensemble. -/
def ensembleMean (p : ProbDistribution ι) (ρ : ι → MState d) : MState d :=
  (cqState p ρ).traceLeft

#check ensembleMean

theorem ensembleMean_apply (p : ProbDistribution ι) (ρ : ι → MState d) (x y : d) :
    (ensembleMean p ρ).m x y = ∑ i, (p i : ℂ)*(ρ i).m x y := by
  change (∑ i, (cqState p ρ).m (i,x) (i,y)) = _
  simp only [quantum_cq_blocks,ite_true]

theorem cq_pointer_marginal (p : ProbDistribution ι) (ρ : ι → MState d) :
    (cqState p ρ).traceRight = MState.ofClassical p := by
  apply MState.ext_m
  ext i j
  change (∑ x, (cqState p ρ).m (i,x) (j,x)) = _
  simp only [quantum_cq_blocks]
  rw [SpectrumBroadcastIndependenceBoundary.classical_apply]
  by_cases hij : i=j
  · subst j
    simp only [ite_true,← Finset.mul_sum]
    rw [show (∑ x, (ρ i).m x x) = 1 from (ρ i).tr']
    ring
  · simp [hij]

/-- Joint label and eigenvalue probabilities; zero weights and eigenvalues remain. -/
def spectralPrior (p : ProbDistribution ι) (ρ : ι → MState d) : ProbDistribution (ι × d) :=
  ProbDistribution.mk' (fun z => (p z.1 : ℝ)*((ρ z.1).spectrum z.2 : ℝ))
    (fun z => mul_nonneg Prob.zero_le_coe Prob.zero_le_coe) (by
      rw [Fintype.sum_prod_type]
      simp_rw [← Finset.mul_sum,ProbDistribution.normalized,mul_one]
      exact p.normalized)

omit [DecidableEq ι] in
theorem spectralPrior_apply (p : ProbDistribution ι) (ρ : ι → MState d) (i : ι) (k : d) :
    (spectralPrior p ρ (i,k) : ℝ) = (p i : ℝ)*((ρ i).spectrum k : ℝ) := rfl

omit [DecidableEq ι] in
theorem spectralPrior_entropy (p : ProbDistribution ι) (ρ : ι → MState d) :
    Hₛ (spectralPrior p ρ) = Hₛ p + ∑ i, (p i : ℝ)*Sᵥₙ (ρ i) := by
  change (∑ z, Real.negMulLog (spectralPrior p ρ z : ℝ)) =
    (∑ i, Real.negMulLog (p i : ℝ)) + ∑ i, (p i : ℝ)*∑ k, Real.negMulLog ((ρ i).spectrum k : ℝ)
  rw [Fintype.sum_prod_type]
  simp_rw [spectralPrior_apply,Real.negMulLog_mul,Finset.sum_add_distrib,
    ← Finset.sum_mul,← Finset.mul_sum,ProbDistribution.normalized,one_mul]

theorem weighted_norm (r : Prob) (z : ℂ) :
    ‖(Real.sqrt (r : ℝ) : ℂ)*z‖^2 = (r : ℝ)*‖z‖^2 := by
  rw [Complex.norm_mul,mul_pow,Complex.norm_real,Real.norm_eq_abs,sq_abs,
    Real.sq_sqrt r.2.1]

theorem weighted_outer (r : Prob) (z w : ℂ) :
    ((Real.sqrt (r : ℝ) : ℂ)*z)*(starRingEnd ℂ) ((Real.sqrt (r : ℝ) : ℂ)*w) =
      (r : ℂ)*(z*(starRingEnd ℂ) w) := by
  rw [map_mul,Complex.conj_ofReal]
  calc
    _ = ((Real.sqrt (r : ℝ) : ℂ)*(Real.sqrt (r : ℝ) : ℂ))*(z*(starRingEnd ℂ) w) := by ring
    _ = _ := by rw [← Complex.ofReal_mul,Real.mul_self_sqrt r.2.1]

theorem purify_norm (ρ : MState d) : ∑ x, ∑ k, ‖ρ.purify (x,k)‖^2 = 1 := by
  simpa only [Fintype.sum_prod_type,Ket.apply] using ρ.purify.normalized'

theorem purify_row_pair (ρ : MState d) (x y : d) :
    (∑ k, ρ.purify (x,k)*(starRingEnd ℂ) (ρ.purify (y,k))) = ρ.m x y := by
  have h := congrArg (fun σ : MState d => σ.m x y) (MState.purify_spec ρ)
  exact h

/-- A normalized spectral purification whose physical marginal is the actual mean. -/
def ensemblePurification (p : ProbDistribution ι) (ρ : ι → MState d) : Ket (d × (ι × d)) where
  vec z := (Real.sqrt (p z.2.1 : ℝ) : ℂ)*(ρ z.2.1).purify (z.1,z.2.2)
  normalized' := by
    simp only [Fintype.sum_prod_type,weighted_norm]
    rw [Finset.sum_comm]
    simp_rw [← Finset.mul_sum,purify_norm,mul_one]
    exact p.normalized

#check ensemblePurification

theorem ensemblePurification_marginal (p : ProbDistribution ι) (ρ : ι → MState d) :
    (MState.pure (ensemblePurification p ρ)).traceRight = ensembleMean p ρ := by
  apply MState.ext_m
  ext x y
  change (∑ z : ι × d, ((Real.sqrt (p z.1 : ℝ) : ℂ)*(ρ z.1).purify (x,z.2))*
    (starRingEnd ℂ) ((Real.sqrt (p z.1 : ℝ) : ℂ)*(ρ z.1).purify (y,z.2))) = _
  rw [ensembleMean_apply,Fintype.sum_prod_type]
  simp_rw [weighted_outer,← Finset.mul_sum,purify_row_pair]

/-- The actual complementary Gram density state. -/
def gramState (p : ProbDistribution ι) (ρ : ι → MState d) : MState (ι × d) :=
  (MState.pure (ensemblePurification p ρ)).traceLeft

theorem gramState_entropy (p : ProbDistribution ι) (ρ : ι → MState d) :
    Sᵥₙ (gramState p ρ) = Sᵥₙ (ensembleMean p ρ) := by
  change Sᵥₙ (MState.pure (ensemblePurification p ρ)).traceLeft = _
  rw [Sᵥₙ_of_partial_eq,ensemblePurification_marginal]

/-- Spectral cross-amplitudes retain the conjugated change-of-basis coefficient. -/
theorem purify_cross_pair (ρ σ : MState d) (k l : d) :
    (∑ x, ρ.purify (x,k)*(starRingEnd ℂ) (σ.purify (x,l))) =
      (Real.sqrt (ρ.M.H.eigenvalues k) : ℂ)*(Real.sqrt (σ.M.H.eigenvalues l) : ℂ)*
        (starRingEnd ℂ) (overlapUnitary ρ.M σ.M k l) := by
  have ho : (starRingEnd ℂ) (overlapUnitary ρ.M σ.M k l) =
      ∑ x, ρ.M.H.eigenvectorUnitary x k * (starRingEnd ℂ) (σ.M.H.eigenvectorUnitary x l) := by
    simp [overlapUnitary,Matrix.mul_apply]
  rw [ho,Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro x _
  change (_ * (Real.sqrt (ρ.M.H.eigenvalues k) : ℂ))*
    (starRingEnd ℂ) (_ * (Real.sqrt (σ.M.H.eigenvalues l) : ℂ)) = _
  rw [map_mul,Complex.conj_ofReal]
  simp only [MState.m]
  ring

theorem purify_column_pair (ρ : MState d) (k l : d) :
    (∑ x, ρ.purify (x,k)*(starRingEnd ℂ) (ρ.purify (x,l))) =
      if k=l then ((ρ.spectrum k : ℝ) : ℂ) else 0 := by
  rw [purify_cross_pair]
  have hs : overlapUnitary ρ.M ρ.M = 1 := by simp [overlapUnitary]
  rw [hs]
  change _ * (starRingEnd ℂ) ((1 : Matrix d d ℂ) k l) = _
  by_cases h : k=l
  · subst l
    simp only [Matrix.one_apply,ite_true,map_one,mul_one]
    rw [← Complex.ofReal_mul]
    have hn : 0 ≤ ρ.M.H.eigenvalues k := ρ.eigenvalue_nonneg k
    rw [Real.mul_self_sqrt hn]
    rfl
  · simp [h]

theorem gramState_apply (p : ProbDistribution ι) (ρ : ι → MState d)
    (i j : ι) (k l : d) :
    (gramState p ρ).m (i,k) (j,l) =
      (Real.sqrt (p i : ℝ) : ℂ)*(Real.sqrt (p j : ℝ) : ℂ)*
        ∑ x, (ρ i).purify (x,k)*(starRingEnd ℂ) ((ρ j).purify (x,l)) := by
  change (∑ x, ((Real.sqrt (p i : ℝ) : ℂ)*(ρ i).purify (x,k))*
    (starRingEnd ℂ) ((Real.sqrt (p j : ℝ) : ℂ)*(ρ j).purify (x,l))) = _
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro x _
  rw [map_mul,Complex.conj_ofReal]
  ring

theorem gramState_same_label (p : ProbDistribution ι) (ρ : ι → MState d)
    (i : ι) (k l : d) :
    (gramState p ρ).m (i,k) (i,l) =
      if k=l then (spectralPrior p ρ (i,k) : ℂ) else 0 := by
  rw [gramState_apply,purify_column_pair,← Complex.ofReal_mul,Real.mul_self_sqrt (p i).2.1]
  by_cases h : k=l
  · subst l
    simp only [ite_true]
    change (p i : ℂ)*((ρ i).spectrum k : ℂ) = ((p i : ℝ)*((ρ i).spectrum k : ℝ) : ℝ)
    norm_cast
  · simp [h]

theorem gramState_diagonal (p : ProbDistribution ι) (ρ : ι → MState d) (z : ι × d) :
    (gramState p ρ).m z z = (spectralPrior p ρ z : ℂ) := by
  simpa only [ite_true] using gramState_same_label p ρ z.1 z.2 z.2

/-- A copied label in the purifying register earns the cq entropy identity. -/
def flaggedPurification (p : ProbDistribution ι) (ρ : ι → MState d) :
    Ket ((ι × d) × (ι × d)) where
  vec z := if z.1.1 = z.2.1 then
    (Real.sqrt (p z.1.1 : ℝ) : ℂ)*(ρ z.1.1).purify (z.1.2,z.2.2) else 0
  normalized' := by
    simp only [Fintype.sum_prod_type]
    have h (i : ι) (x : d) :
        (∑ j : ι, ∑ k : d, ‖if i=j then
          (Real.sqrt (p i : ℝ) : ℂ)*(ρ i).purify (x,k) else 0‖^2) =
        ∑ k : d, (p i : ℝ)*‖(ρ i).purify (x,k)‖^2 := by
      rw [Finset.sum_comm]
      simp [apply_ite,mul_pow,sq_abs,Real.sq_sqrt (p i).2.1]
    simp_rw [h,← Finset.mul_sum,purify_norm,mul_one]
    exact p.normalized

#check flaggedPurification

theorem flaggedPurification_cq (p : ProbDistribution ι) (ρ : ι → MState d) :
    (MState.pure (flaggedPurification p ρ)).traceRight = cqState p ρ := by
  apply MState.ext_m
  ext ⟨i,x⟩ ⟨j,y⟩
  change (∑ z : ι × d,
    (if i=z.1 then (Real.sqrt (p i : ℝ) : ℂ)*(ρ i).purify (x,z.2) else 0)*
    (starRingEnd ℂ) (if j=z.1 then (Real.sqrt (p j : ℝ) : ℂ)*(ρ j).purify (y,z.2) else 0)) = _
  rw [Fintype.sum_prod_type,quantum_cq_blocks]
  by_cases hij : i=j
  · subst j
    simp only [apply_ite,map_zero,ite_mul,zero_mul,mul_zero]
    simp only [↓reduceIte,map_mul,conj_ofReal,Finset.sum_ite_irrel,
      Finset.sum_const_zero,Finset.sum_ite_eq,Finset.mem_univ]
    rw [← purify_row_pair (ρ i) x y,Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro k _
    have h := weighted_outer (p i) ((ρ i).purify (x,k)) ((ρ i).purify (y,k))
    simpa only [map_mul,Complex.conj_ofReal] using h
  · simp [apply_ite,hij]

theorem flaggedPurification_diagonal (p : ProbDistribution ι) (ρ : ι → MState d) :
    (MState.pure (flaggedPurification p ρ)).traceLeft = MState.ofClassical (spectralPrior p ρ) := by
  apply MState.ext_m
  ext ⟨i,k⟩ ⟨j,l⟩
  change (∑ z : ι × d,
    (if z.1=i then (Real.sqrt (p z.1 : ℝ) : ℂ)*(ρ z.1).purify (z.2,k) else 0)*
    (starRingEnd ℂ) (if z.1=j then (Real.sqrt (p z.1 : ℝ) : ℂ)*(ρ z.1).purify (z.2,l) else 0)) = _
  rw [Fintype.sum_prod_type,SpectrumBroadcastIndependenceBoundary.classical_apply]
  by_cases hij : i=j
  · subst j
    simp only [apply_ite,map_zero,ite_mul,zero_mul,mul_zero]
    simp only [Finset.sum_ite_irrel]
    simp only [Finset.sum_const_zero,Finset.sum_ite_eq',Finset.mem_univ,ite_true]
    simp_rw [weighted_outer,← Finset.mul_sum,purify_column_pair]
    by_cases hkl : k=l
    · subst l
      simp only [ite_true]
      change (p i : ℂ)*((ρ i).spectrum k : ℂ) = ((p i : ℝ)*((ρ i).spectrum k : ℝ) : ℝ)
      norm_cast
    · simp [hkl]
  · simp [apply_ite,hij,Ne.symm hij]

/-- Actual cq entropy, in natural logarithms, including zero-probability blocks. -/
theorem cq_entropy (p : ProbDistribution ι) (ρ : ι → MState d) :
    Sᵥₙ (cqState p ρ) = Hₛ p + ∑ i, (p i : ℝ)*Sᵥₙ (ρ i) := by
  have h := Sᵥₙ_of_partial_eq (flaggedPurification p ρ)
  rw [flaggedPurification_cq,flaggedPurification_diagonal,Sᵥₙ_ofClassical] at h
  exact h.symm.trans (spectralPrior_entropy p ρ)

/-- The actual ensemble Holevo information. -/
def holevoInformation (p : ProbDistribution ι) (ρ : ι → MState d) : ℝ :=
  Sᵥₙ (ensembleMean p ρ) - ∑ i, (p i : ℝ)*Sᵥₙ (ρ i)

theorem cq_mutualInfo_eq_holevo (p : ProbDistribution ι) (ρ : ι → MState d) :
    qMutualInfo (cqState p ρ) = holevoInformation p ρ := by
  rw [qMutualInfo,cq_pointer_marginal,Sᵥₙ_ofClassical,cq_entropy]
  change Sᵥₙ (ensembleMean p ρ)+Hₛ p-(Hₛ p+_) = _
  unfold holevoInformation
  ring

/-- The Shannon upper bound is earned from the entropy of the actual Gram state. -/
theorem cq_mutualInfo_le_pointerEntropy (p : ProbDistribution ι) (ρ : ι → MState d) :
    qMutualInfo (cqState p ρ) ≤ Hₛ p := by
  have h := entropy_le_diagonal (gramState p ρ) (spectralPrior p ρ) (gramState_diagonal p ρ)
  rw [gramState_entropy,spectralPrior_entropy] at h
  rw [cq_mutualInfo_eq_holevo,holevoInformation]
  linarith

/-- Squared Gram entries retain the actual spectral overlaps, not only eigenvalues. -/
theorem gram_entry_norm_sq (p : ProbDistribution ι) (ρ : ι → MState d)
    (i j : ι) (k l : d) :
    ‖(gramState p ρ).m (i,k) (j,l)‖^2 = (p i : ℝ)*(p j : ℝ)*
      ((ρ i).M.H.eigenvalues k * (ρ j).M.H.eigenvalues l *
        spectralWeight (ρ i).M (ρ j).M k l) := by
  have hi : 0 ≤ (ρ i).M.H.eigenvalues k := (ρ i).eigenvalue_nonneg k
  have hj : 0 ≤ (ρ j).M.H.eigenvalues l := (ρ j).eigenvalue_nonneg l
  rw [gramState_apply,purify_cross_pair]
  simp only [Complex.norm_mul,mul_pow,Complex.norm_real,Real.norm_eq_abs,sq_abs,
    Complex.norm_conj,Real.sq_sqrt (p i).2.1,Real.sq_sqrt (p j).2.1,
    Real.sq_sqrt hi,Real.sq_sqrt hj]
  rfl

/-- Off-label Gram block mass is the actual PSD overlap of the density matrices. -/
theorem gram_block_norm_sq (p : ProbDistribution ι) (ρ : ι → MState d) (i j : ι) :
    (∑ k, ∑ l, ‖(gramState p ρ).m (i,k) (j,l)‖^2) =
      (p i : ℝ)*(p j : ℝ)*⟪(ρ i).M,(ρ j).M⟫ := by
  have h : ⟪(ρ i).M,(ρ j).M⟫ = ∑ k, ∑ l,
      (ρ i).M.H.eigenvalues k * (ρ j).M.H.eigenvalues l *
        spectralWeight (ρ i).M (ρ j).M k l := by
    simpa only [HermitianMat.cfc_id,id_eq] using inner_cfc_spectral (ρ i).M (ρ j).M id id
  rw [h]
  simp_rw [gram_entry_norm_sq,← Finset.mul_sum]

/-- Gram diagonality is exactly orthogonality of the active quantum records. -/
theorem gram_eq_diagonal_iff (p : ProbDistribution ι) (ρ : ι → MState d) :
    gramState p ρ = MState.ofClassical (spectralPrior p ρ) ↔
      ∀ i j, i ≠ j → p i ≠ 0 → p j ≠ 0 → (ρ i).m*(ρ j).m = 0 := by
  constructor
  · intro h i j hij hi hj
    have hz : (∑ k, ∑ l, ‖(gramState p ρ).m (i,k) (j,l)‖^2) = 0 := by
      rw [h]
      simp [SpectrumBroadcastIndependenceBoundary.classical_apply,hij]
    rw [gram_block_norm_sq] at hz
    have hc : (p i : ℝ)*(p j : ℝ) ≠ 0 :=
      mul_ne_zero (Prob.zero_lt_coe hi).ne' (Prob.zero_lt_coe hj).ne'
    exact (inner_zero_iff_mul_zero _ _ (ρ i).nonneg (ρ j).nonneg).mp
      ((mul_eq_zero.mp hz).resolve_left hc)
  · intro h
    apply MState.ext_m
    ext ⟨i,k⟩ ⟨j,l⟩
    by_cases hij : i=j
    · subst j
      rw [gramState_same_label,SpectrumBroadcastIndependenceBoundary.classical_apply]
      simp only [Prod.mk.injEq,true_and]
    · have hz : (∑ k, ∑ l, ‖(gramState p ρ).m (i,k) (j,l)‖^2) = 0 := by
        rw [gram_block_norm_sq]
        by_cases hi : p i = 0
        · simp [hi]
        by_cases hj : p j = 0
        · simp [hj]
        rw [(inner_zero_iff_mul_zero _ _ (ρ i).nonneg (ρ j).nonneg).mpr (h i j hij hi hj),mul_zero]
      have hk := (Finset.sum_eq_zero_iff_of_nonneg (fun k _ =>
        Finset.sum_nonneg (fun l _ => sq_nonneg ‖(gramState p ρ).m (i,k) (j,l)‖))).mp
        hz k (Finset.mem_univ k)
      have hl := (Finset.sum_eq_zero_iff_of_nonneg (fun l _ =>
        sq_nonneg ‖(gramState p ρ).m (i,k) (j,l)‖)).mp hk l (Finset.mem_univ l)
      have he : (gramState p ρ).m (i,k) (j,l) = 0 :=
        norm_eq_zero.mp (eq_zero_of_pow_eq_zero hl)
      simp [he,SpectrumBroadcastIndependenceBoundary.classical_apply,hij]

/-- Exact cq saturation earns pairwise orthogonal supports for every active label. -/
theorem cq_mutualInfo_eq_pointerEntropy_iff (p : ProbDistribution ι) (ρ : ι → MState d) :
    qMutualInfo (cqState p ρ) = Hₛ p ↔
      ∀ i j, i ≠ j → p i ≠ 0 → p j ≠ 0 → (ρ i).m*(ρ j).m = 0 := by
  have h : qMutualInfo (cqState p ρ) = Hₛ p ↔
      Sᵥₙ (gramState p ρ) = Hₛ (spectralPrior p ρ) := by
    rw [cq_mutualInfo_eq_holevo,holevoInformation,gramState_entropy,spectralPrior_entropy]
    constructor <;> intro hh <;> linarith
  rw [h,entropy_eq_diagonal_iff _ _ (gramState_diagonal p ρ),gram_eq_diagonal_iff]

/-- Saturation is operational: an actual finite Born-rule POVM reads every active record. -/
theorem cq_saturation_iff_perfect_readout (p : ProbDistribution ι) (ρ : ι → MState d) :
    qMutualInfo (cqState p ρ) = Hₛ p ↔
      ∃ Λ : POVM ι d, weightedSuccess p ρ Λ = 1 := by
  rw [cq_mutualInfo_eq_pointerEntropy_iff,weighted_perfect_readout_iff]

variable {a b c : Type*} [Fintype a] [DecidableEq a] [Fintype b] [DecidableEq b]
  [Fintype c] [DecidableEq c]

/-- Tracing out the second quantum factor of the actual cq state retains the first record. -/
theorem cq_first_fragment (p : ProbDistribution ι) (ρ : ι → MState (a × b)) :
    (cqState p ρ).assoc'.traceRight = cqState p (fun i => (ρ i).traceRight) := by
  apply MState.ext_m
  ext ⟨i,x⟩ ⟨j,y⟩
  change (∑ z, (cqState p ρ).m (i,(x,z)) (j,(y,z))) = _
  simp_rw [quantum_cq_blocks]
  rw [Finset.sum_ite_irrel,Finset.sum_const_zero]
  congr 1
  rw [← Finset.mul_sum]
  rfl

/-- A concrete factor permutation and partial trace retain the second quantum record. -/
theorem cq_second_fragment (p : ProbDistribution ι) (ρ : ι → MState (a × b)) :
    ((cqState p ρ).relabel ((Equiv.refl ι).prodCongr (Equiv.prodComm b a))).assoc'.traceRight =
      cqState p (fun i => (ρ i).traceLeft) := by
  apply MState.ext_m
  ext ⟨i,x⟩ ⟨j,y⟩
  change (∑ z, (cqState p ρ).m (i,(z,x)) (j,(z,y))) = _
  simp_rw [quantum_cq_blocks]
  rw [Finset.sum_ite_irrel,Finset.sum_const_zero]
  congr 1
  rw [← Finset.mul_sum]
  rfl

/-- Three actual pointer-fragment mutual informations saturate the pointer entropy. -/
def LocalInformationSaturation (p : ProbDistribution ι) (τ : ι → MState (a × b × c)) : Prop :=
  qMutualInfo (cqState p (fun i => (τ i).traceRight)) = Hₛ p ∧
  qMutualInfo (cqState p (fun i => (τ i).traceLeft.traceRight)) = Hₛ p ∧
  qMutualInfo (cqState p (fun i => (τ i).traceLeft.traceLeft)) = Hₛ p

theorem local_saturation_iff_perfect (p : ProbDistribution ι) (τ : ι → MState (a × b × c)) :
    LocalInformationSaturation p τ ↔ PerfectLocalReadout p τ := by
  simp only [LocalInformationSaturation,PerfectLocalReadout,cq_saturation_iff_perfect_readout]

/-- The actual fixed-pointer SBS criterion from entropy saturation and full correlation. -/
theorem quantum_sbs_iff_local_saturation (p : ProbDistribution ι) (τ : ι → MState (a × b × c)) :
    FixedPointerSBS3 p (cqState p τ) ↔
      LocalInformationSaturation p τ ∧ quantumConditionalCorrelation p τ = 0 := by
  rw [quantum_sbs_iff_perfect_readout,local_saturation_iff_perfect]

/-- Exact information saturation supplies the readout premise for the non-sharp bound. -/
theorem saturation_quantum_approximation (p : ProbDistribution ι) (τ : ι → MState (a × b × c))
    (h : LocalInformationSaturation p τ) :
    FixedPointerSBS3 p (quantumProductReference p τ) ∧
      TrDistance (cqState p τ) (quantumProductReference p τ) ≤
        Real.sqrt (quantumConditionalCorrelation p τ) := by
  apply quantum_approximation
  exact (local_saturation_iff_perfect p τ).mp h

/-- Vanishing actual cq mutual information makes every active record equal to the mean. -/
theorem cq_mutualInfo_zero_active (p : ProbDistribution ι) (ρ : ι → MState d)
    (h : qMutualInfo (cqState p ρ) = 0) (i : ι) (hi : p i ≠ 0) :
    ρ i = ensembleMean p ρ := by
  have he := (mutualInfo_zero_iff_product _).mp h
  rw [cq_pointer_marginal] at he
  apply MState.ext_m
  ext x y
  have hh := congrArg (fun σ : MState (ι × d) => σ.m (i,x) (i,y)) he
  dsimp only at hh
  rw [quantum_cq_blocks,SpectrumBroadcastIndependenceBoundary.prod_apply,
    SpectrumBroadcastIndependenceBoundary.classical_apply] at hh
  simp only [ite_true] at hh
  have hp : (p i : ℂ) ≠ 0 := by exact_mod_cast (Prob.zero_lt_coe hi).ne'
  exact mul_left_cancel₀ hp hh

/-- Identical records give a product cq state for every prior, including zero weights. -/
theorem cq_constant_product (p : ProbDistribution ι) (ρ : MState d) :
    cqState p (fun _ => ρ) = (MState.ofClassical p).prod ρ := by
  apply MState.ext_m
  ext ⟨i,x⟩ ⟨j,y⟩
  rw [quantum_cq_blocks,SpectrumBroadcastIndependenceBoundary.prod_apply,
    SpectrumBroadcastIndependenceBoundary.classical_apply]
  split_ifs <;> simp

theorem identical_records_information (p : ProbDistribution ι) (ρ : MState d) :
    qMutualInfo (cqState p (fun _ => ρ)) = 0 := by
  rw [cq_constant_product]
  apply (mutualInfo_zero_iff_product _).mpr
  simp

/-- Three active, genuinely mixed, singular records saturate log 3. -/
theorem three_mixed_saturation_control :
    qMutualInfo (cqState (ProbDistribution.uniform : ProbDistribution (Fin 3)) blockRecord) =
      Real.log 3 ∧
    (∀ i, (blockRecord i).m*(blockRecord i).m ≠ (blockRecord i).m) ∧
    LocalInformationSaturation (ProbDistribution.uniform : ProbDistribution (Fin 3)) mixedTriple ∧
    quantumConditionalCorrelation (ProbDistribution.uniform : ProbDistribution (Fin 3))
      mixedTriple = 0 := by
  have hs := (cq_mutualInfo_eq_pointerEntropy_iff
    (ProbDistribution.uniform : ProbDistribution (Fin 3)) blockRecord).mpr
      (fun i j hij _ _ => blockRecord_orthogonal i j hij)
  have hq := (quantum_sbs_iff_local_saturation _ _).mp three_mixed_sbs_control.1
  refine ⟨?_,blockRecord_mixed,hq⟩
  simpa only [Hₛ_uniform,Finset.card_univ,Fintype.card_fin] using hs

/-- Two active orthogonal records saturate even when a zero-prior record overlaps them. -/
theorem inactive_saturation_control :
    qMutualInfo (cqState inactivePrior inactiveRecords) = Hₛ inactivePrior ∧
    inactivePrior 2 = 0 ∧ (inactiveRecords 0).m*(inactiveRecords 2).m ≠ 0 := by
  refine ⟨(cq_saturation_iff_perfect_readout _ _).mpr
    inactive_nonorthogonal_control.2.2.1,inactive_nonorthogonal_control.1,?_⟩
  exact inactive_nonorthogonal_control.2.1

/-- Full-rank noncommuting qubit records carry positive but strictly incomplete information. -/
theorem noncommuting_information_control :
    let r : Prob := ⟨1/2, by constructor <;> norm_num⟩
    let ρ : Fin 2 → MState (Fin 2) := ![zState r,xState r]
    0 < qMutualInfo (cqState fairWeights ρ) ∧
    qMutualInfo (cqState fairWeights ρ) < Real.log 2 ∧
    (zState r).m*(xState r).m ≠ (xState r).m*(zState r).m ∧
    (zState r).m.det = (3/16 : ℂ) ∧ (xState r).m.det = (3/16 : ℂ) := by
  dsimp only
  let r : Prob := ⟨1/2, by constructor <;> norm_num⟩
  let ρ : Fin 2 → MState (Fin 2) := ![zState r,xState r]
  have hn := states_noncommute r (by norm_num [r])
  have hp (i : Fin 2) : fairWeights i ≠ 0 := by
    intro h
    have hh := fairWeights_apply i
    rw [h] at hh
    norm_num at hh
  have hi : 0 < qMutualInfo (cqState fairWeights ρ) := by
    apply lt_of_le_of_ne (mutualInfo_nonneg _)
    intro hz
    have h0 := cq_mutualInfo_zero_active fairWeights ρ hz.symm 0 (hp 0)
    have h1 := cq_mutualInfo_zero_active fairWeights ρ hz.symm 1 (hp 1)
    have he : zState r = xState r := h0.trans h1.symm
    exact hn (by rw [he])
  have hh : Hₛ fairWeights = Real.log 2 := by
    simp [fairWeights,Hₛ_uniform]
  have hu : qMutualInfo (cqState fairWeights ρ) < Hₛ fairWeights := by
    apply lt_of_le_of_ne (cq_mutualInfo_le_pointerEntropy _ _)
    intro he
    have ho := (cq_mutualInfo_eq_pointerEntropy_iff fairWeights ρ).mp he
    exact hn ((ho 0 1 (by decide) (hp 0) (hp 1)).trans
      (ho 1 0 (by decide) (hp 1) (hp 0)).symm)
  refine ⟨hi,hh ▸ hu,hn,?_,?_⟩
  · convert (mixed_determinants r).1 using 1; norm_num [r]
  · convert (mixed_determinants r).2 using 1; norm_num [r]

/-- Identical active records give zero information despite a positive-entropy pointer. -/
theorem identical_active_control (ρ : MState d) :
    qMutualInfo (cqState fairWeights (fun _ => ρ)) = 0 ∧
    0 < Hₛ fairWeights ∧
    ¬ ∃ Λ : POVM (Fin 2) d, weightedSuccess fairWeights (fun _ => ρ) Λ = 1 := by
  have hh : Hₛ fairWeights = Real.log 2 := by simp [fairWeights,Hₛ_uniform]
  have hp : 0 < Hₛ fairWeights := hh ▸ Real.log_pos (by norm_num)
  refine ⟨identical_records_information _ _,hp,?_⟩
  intro h
  have hz := (cq_saturation_iff_perfect_readout _ _).mpr h
  rw [identical_records_information] at hz
  exact hp.ne' hz.symm

/-- Deterministic pointers saturate zero entropy for arbitrary unused quantum records. -/
theorem constant_prior_saturation (i : ι) (ρ : ι → MState d) :
    qMutualInfo (cqState (ProbDistribution.constant i) ρ) = 0 ∧
    Hₛ (ProbDistribution.constant i) = 0 := by
  have hu := cq_mutualInfo_le_pointerEntropy (ProbDistribution.constant i) ρ
  rw [Hₛ_constant_eq_zero] at hu
  exact ⟨le_antisymm hu (mutualInfo_nonneg _),Hₛ_constant_eq_zero⟩

/-- Inactive entanglement and overlapping supports coexist with zero-prior saturation. -/
theorem inactive_entanglement_saturation_control :
    LocalInformationSaturation (ProbDistribution.constant (0 : Fin 2)) inactiveQuantumBlocks ∧
    quantumConditionalCorrelation (ProbDistribution.constant (0 : Fin 2))
      inactiveQuantumBlocks = 0 ∧
    0 < totalCorrelation (inactiveQuantumBlocks 1) ∧
    (inactiveQuantumBlocks 0).traceRight.m*(inactiveQuantumBlocks 1).traceRight.m ≠ 0 := by
  have h := (quantum_sbs_iff_local_saturation _ _).mp inactive_entangled_control.1
  exact ⟨h.1,h.2,inactive_entangled_control.2.2⟩

open SpectrumBroadcastIndependenceBoundary in
/-- The earlier parity example is the same actual cq density matrix used here. -/
theorem parity_actual_cq : cqState fairWeights conditionalState = jointState := by
  apply MState.ext_m
  ext ⟨s,e⟩ ⟨t,f⟩
  rw [quantum_cq_blocks,joint_blocks]
  have hp : (fairWeights s : ℂ) = 1/2 := by
    change ((fairWeights s : ℝ) : ℂ) = _
    rw [fairWeights_apply]
    norm_num
  rw [hp]

open SpectrumBroadcastIndependenceBoundary in
/-- Exact local information saturation and pairwise conditional products still do not give SBS. -/
theorem parity_saturation_without_sbs :
    LocalInformationSaturation fairWeights conditionalState ∧
    quantumConditionalCorrelation fairWeights conditionalState = (1/2 : ℝ)*Real.log 2 ∧
    0 < quantumConditionalCorrelation fairWeights conditionalState ∧
    (∀ s, pair12 (conditionalState s) = (localRecord s).prod (localRecord s) ∧
      pair13 (conditionalState s) = (localRecord s).prod (localRecord s) ∧
      pair23 (conditionalState s) = (localRecord s).prod (localRecord s)) ∧
    ¬ FixedPointerSBS3 fairWeights (cqState fairWeights conditionalState) := by
  have ho : QuantumOrthogonalRecords fairWeights conditionalState := by
    intro s t hs ht hst
    simpa only [(conditional_singles s).1,(conditional_singles s).2.1,
      (conditional_singles s).2.2,(conditional_singles t).1,(conditional_singles t).2.1,
      (conditional_singles t).2.2] using localRecord_activeOrthogonal s t hs ht hst
  have hc : quantumConditionalCorrelation fairWeights conditionalState =
      (1/2 : ℝ)*Real.log 2 := by
    simp only [quantumConditionalCorrelation,Fin.sum_univ_two,fairWeights_apply]
    change (1/2 : ℝ)*totalCorrelation zeroState+(1/2 : ℝ)*totalCorrelation parityState = _
    rw [zero_totalCorrelation,parity_totalCorrelation]
    ring
  refine ⟨(local_saturation_iff_perfect _ _).mpr ((perfectLocalReadout_iff _ _).mpr ho),
    hc,?_,conditional_pair_products,?_⟩
  · rw [hc]
    exact mul_pos (by norm_num) (Real.log_pos (by norm_num))
  · rw [parity_actual_cq]
    exact parity_not_sbs

assert_pure_kernel inner_diagonal_eq
assert_pure_kernel diagonal_kernel_le
assert_pure_kernel diagonal_relative_inner
assert_pure_kernel entropy_le_diagonal
assert_pure_kernel entropy_eq_diagonal_iff
assert_pure_kernel ensembleMean
assert_pure_kernel ensembleMean_apply
assert_pure_kernel cq_pointer_marginal
assert_pure_kernel spectralPrior
assert_pure_kernel spectralPrior_apply
assert_pure_kernel spectralPrior_entropy
assert_pure_kernel weighted_norm
assert_pure_kernel weighted_outer
assert_pure_kernel purify_norm
assert_pure_kernel purify_row_pair
assert_pure_kernel ensemblePurification
assert_pure_kernel ensemblePurification_marginal
assert_pure_kernel gramState
assert_pure_kernel gramState_entropy
assert_pure_kernel purify_cross_pair
assert_pure_kernel purify_column_pair
assert_pure_kernel gramState_apply
assert_pure_kernel gramState_same_label
assert_pure_kernel gramState_diagonal
assert_pure_kernel flaggedPurification
assert_pure_kernel flaggedPurification_cq
assert_pure_kernel flaggedPurification_diagonal
assert_pure_kernel cq_entropy
assert_pure_kernel holevoInformation
assert_pure_kernel cq_mutualInfo_eq_holevo
assert_pure_kernel cq_mutualInfo_le_pointerEntropy
assert_pure_kernel gram_entry_norm_sq
assert_pure_kernel gram_block_norm_sq
assert_pure_kernel gram_eq_diagonal_iff
assert_pure_kernel cq_mutualInfo_eq_pointerEntropy_iff
assert_pure_kernel cq_saturation_iff_perfect_readout
assert_pure_kernel cq_first_fragment
assert_pure_kernel cq_second_fragment
assert_pure_kernel LocalInformationSaturation
assert_pure_kernel local_saturation_iff_perfect
assert_pure_kernel quantum_sbs_iff_local_saturation
assert_pure_kernel saturation_quantum_approximation
assert_pure_kernel cq_mutualInfo_zero_active
assert_pure_kernel cq_constant_product
assert_pure_kernel identical_records_information
assert_pure_kernel three_mixed_saturation_control
assert_pure_kernel inactive_saturation_control
assert_pure_kernel noncommuting_information_control
assert_pure_kernel identical_active_control
assert_pure_kernel constant_prior_saturation
assert_pure_kernel inactive_entanglement_saturation_control
assert_pure_kernel parity_actual_cq
assert_pure_kernel parity_saturation_without_sbs
assert_pure_kernel MState.purify
assert_pure_kernel MState.purify_spec
assert_pure_kernel Sᵥₙ_of_partial_eq
#print axioms cq_entropy
#print axioms cq_mutualInfo_eq_holevo
#print axioms cq_mutualInfo_le_pointerEntropy
#print axioms cq_mutualInfo_eq_pointerEntropy_iff
#print axioms cq_saturation_iff_perfect_readout
#print axioms cq_first_fragment
#print axioms cq_second_fragment
#print axioms quantum_sbs_iff_local_saturation
#print axioms saturation_quantum_approximation
#print axioms three_mixed_saturation_control
#print axioms inactive_saturation_control
#print axioms noncommuting_information_control
#print axioms identical_active_control
#print axioms constant_prior_saturation
#print axioms inactive_entanglement_saturation_control
#print axioms parity_saturation_without_sbs
end PhysProof.QuantumDarwinism.FiniteQuantumHolevoSaturation
