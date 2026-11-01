/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Foundations.QuantumDarwinism.FiniteQuantumPOVMDecoding

/- @dashboard
id: finite_quantum_povm_orthogonalization
label: Actual finite POVM orthogonalization
phase: 6
difficulty: hard
blocks:
blockedBy: finite_quantum_povm_decoding
desc: One shared isometry constructs orthogonal conditional records with a quantitative cq bound.
relevance: Closes the enlarged-space record construction while preserving original-space SBS limits.
integrity: 100
findings: 0
contagion: 0
-/

/-!
# Simultaneous orthogonal records after an actual finite POVM dilation

The same rectangular isometry is used for every conditional state. The reference
records live in that common enlarged space. Natural logarithms and the existing
half trace norm are retained. Original-dimensional SBS and the original opaque
Quantum Darwinism interfaces are separate obligations. The MAP coarse graining
may depend on the ensemble and prior, but the resulting isometry is the same for
every label. The cq reference preserves that prior and pointer basis.

The gentle projection constant is sharp: the coherent qubit control attains it.
The weighted information-deficit bound is not claimed sharp. A zero Born branch
uses the actual remaining marginal as a normalized fallback inside its own
coordinate sector. No division by a zero weight enters the proof. The input
states need not commute or have full rank; inactive inputs remain unrestricted.

This does not tensor three fragment maps together, transport the full conditional
correlation estimate, or construct SBS in the original fragment dimensions.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators RealInnerProductSpace Matrix ComplexOrder MatrixOrder Kronecker

namespace PhysProof.QuantumDarwinism.FiniteQuantumPOVMOrthogonalization
open HermitianMat
open FiniteQuantumPOVMDecoding FiniteQuantumPOVMInformation
open FiniteQuantumRecordDiscrimination FiniteQuantumPerfectRecords
open SpectrumBroadcastQuantumApproximation SpectrumBroadcastPointerDephasing
open FiniteQuantumRecordNondisturbance (cqState)

variable {d : Type*} [Fintype d] [DecidableEq d]

private theorem overlap_scalar (t h k c : ℝ) (ht : 0 ≤ t)
    (hb : 2 * t ≤ h * k) (hh : h ^ 2 = 2 - 2 * c) (hk : k ^ 2 = 2 + 2 * c) :
    t ^ 2 ≤ 1-c ^ 2 := by
  have hsq : (2 * t) ^ 2 ≤ (h * k) ^ 2 := pow_le_pow_left₀ (by linarith) hb 2
  have hp : (h * k) ^ 2 = (2-2 * c) * (2 + 2 * c) := by rw [mul_pow,hh,hk]
  nlinarith only [hsq,hp]

/-- Actual density-matrix factors obey a dimension-free overlap bound. -/
theorem traceDistance_sq_le_factor_overlap (ρ σ : MState d) (A B : Matrix d d ℂ)
    (hA : A * Aᴴ = ρ.m) (hB : B * Bᴴ = σ.m) :
    (TrDistance ρ σ) ^ 2 ≤ 1-((Aᴴ * B).trace.re) ^ 2 := by
  let S := helstromSign ρ σ
  let H := A-B
  let K := A + B
  have hSh : Sᴴ = S := helstromSign_hermitian ρ σ
  have hSS : Sᴴ * S = 1 := by rw [hSh]; exact helstromSign_sq ρ σ
  have hnA : ‖hsVector A‖^2 = 1 := by
    rw [hsVector_norm_sq,Matrix.trace_mul_comm,hA,ρ.tr']
    rfl
  have hnB : ‖hsVector B‖^2 = 1 := by
    rw [hsVector_norm_sq,Matrix.trace_mul_comm,hB,σ.tr']
    rfl
  have hnH : ‖hsVector H‖^2 = 2-2 * (Aᴴ * B).trace.re := by
    change ‖hsVector A-hsVector B‖^2= _
    rw [norm_sub_sq (𝕜 := ℂ),hnA,hnB,hsVector_inner]
    change 1 - 2 * (Aᴴ * B).trace.re + 1 = _
    ring
  have hnK : ‖hsVector K‖^2 = 2 + 2 * (Aᴴ * B).trace.re := by
    change ‖hsVector A + hsVector B‖^2= _
    rw [norm_add_sq (𝕜 := ℂ),hnA,hnB,hsVector_inner]
    change 1 + 2 * (Aᴴ * B).trace.re + 1 = _
    ring
  have hD : H * Kᴴ + K * Hᴴ = (2 : ℝ) • (ρ.m-σ.m) := by
    dsimp only [H,K]
    simp only [Matrix.conjTranspose_add,Matrix.conjTranspose_sub,mul_add,add_mul,mul_sub,sub_mul]
    rw [hA,hB]
    module
  have he : 4 * TrDistance ρ σ =
      ((S * K)ᴴ * H).trace.re + ((S * H)ᴴ * K).trace.re := by
    have hh := congrArg (fun M : Matrix d d ℂ => (S * M).trace.re) hD
    simp only [mul_add,Matrix.trace_add,Complex.add_re,mul_smul_comm,
      Matrix.trace_smul,Complex.smul_re,smul_eq_mul] at hh
    have hc1 : ((S * K)ᴴ * H).trace = ((S * H) * Kᴴ).trace := by
      rw [Matrix.conjTranspose_mul,hSh,Matrix.mul_assoc,Matrix.trace_mul_comm]
    have hc2 : ((S * H)ᴴ * K).trace = ((S * K) * Hᴴ).trace := by
      rw [Matrix.conjTranspose_mul,hSh,Matrix.mul_assoc,Matrix.trace_mul_comm]
    rw [hc1,hc2]
    have ha : (S * (ρ.m-σ.m)).trace.re = 2 * TrDistance ρ σ := helstromSign_attains ρ σ
    simp only [← Matrix.mul_assoc,ha] at hh
    linarith only [hh]
  have hc1 := re_trace_inner_le (S * K) H
  have hc2 := re_trace_inner_le (S * H) K
  rw [hsVector_unitary_left S K hSS] at hc1
  rw [hsVector_unitary_left S H hSS] at hc2
  have hbound : 2 * TrDistance ρ σ ≤ ‖hsVector H‖*‖hsVector K‖ := by nlinarith only [he, hc1, hc2]
  exact overlap_scalar (TrDistance ρ σ) ‖hsVector H‖ ‖hsVector K‖
    (Aᴴ * B).trace.re
    (mul_nonneg (by norm_num) (Matrix.traceNorm_nonneg _)) hbound hnH hnK

/-- A normalized actual projection branch satisfies the sharp gentle bound.
The branch equation states the concrete compressed matrix; its normalization is
not replaced by an entropy or distance premise. -/
theorem traceDistance_projected_le (ρ σ : MState d) (P : HermitianMat d ℂ)
    (hP : P.mat * P.mat = P.mat) (q : ℝ) (hq : 0 < q)
    (hbranch : q • σ.m = P.mat * ρ.m * P.mat) :
    TrDistance ρ σ ≤ Real.sqrt (1-q) := by
  let A := ρ.M.sqrt.mat
  let r := (Real.sqrt q)⁻¹
  let B := r • (P.mat * A)
  have hAh : Aᴴ = A := ρ.M.sqrt.H
  have hAA : A * A = ρ.m := HermitianMat.sqrt_sq ρ.nonneg
  have hs0 : Real.sqrt q ≠ 0 := (Real.sqrt_pos.mpr hq).ne'
  have hrq : r * q = Real.sqrt q := by
    calc r * q = r * (Real.sqrt q * Real.sqrt q) := by rw [Real.mul_self_sqrt hq.le]
         _ = Real.sqrt q := by dsimp [r]; rw [← mul_assoc, inv_mul_cancel₀ hs0, one_mul]
  have hrrq : (r * r) * q = 1 := by rw [mul_assoc,hrq]; exact inv_mul_cancel₀ hs0
  have ht : (P.mat * ρ.m).trace.re = q := by
    have h := congrArg (fun M : Matrix d d ℂ => M.trace.re) hbranch
    dsimp only at h
    rw [Matrix.trace_smul,Complex.smul_re,smul_eq_mul,σ.tr',Complex.one_re,mul_one] at h
    rw [Matrix.trace_mul_cycle,hP] at h
    exact h.symm
  have hB : B * Bᴴ = σ.m := by
    calc B * Bᴴ = (r * r) • (P.mat * (A * A) * P.mat) := by
           dsimp only [B]
           simp only [Matrix.conjTranspose_smul,star_trivial,Matrix.conjTranspose_mul,
             hAh,P.H.eq,smul_mul_smul,Matrix.mul_assoc]
         _ = σ.m := by rw [hAA,← hbranch,smul_smul,hrrq,one_smul]
  have hov : (Aᴴ * B).trace.re = Real.sqrt q := by
    have hc : (A * (P.mat * A)).trace = (P.mat * ρ.m).trace := by
      rw [← Matrix.mul_assoc,Matrix.trace_mul_cycle,hAA,Matrix.trace_mul_comm]
    change (Aᴴ * (r • (P.mat * A))).trace.re = Real.sqrt q
    rw [hAh,mul_smul_comm,Matrix.trace_smul,Complex.smul_re,smul_eq_mul,hc,ht,hrq]
  apply Real.le_sqrt_of_sq_le
  have h := traceDistance_sq_le_factor_overlap ρ σ A B (by rw [hAh,hAA]) hB
  rwa [hov,Real.sq_sqrt hq.le] at h

variable {ι X : Type*} [Fintype ι] [DecidableEq ι] [Fintype X] [DecidableEq X]

/-- A normalized state supported on the chosen outcome, even when its Born weight is zero. -/
def pointerRecord (θ : MState (ι × d)) (i : ι) : MState (ι × d) :=
  (coordinateRecord i).prod (pointerConditional θ i)

theorem coordinateRecord_apply (i s t : ι) :
    (coordinateRecord i).m s t = if s = i ∧ t = i then 1 else 0 := by
  simp only [coordinateRecord, SpectrumBroadcastIndependenceBoundary.classical_apply,
    ProbDistribution.constant_eq]
  by_cases hs : s = i <;> by_cases ht : t = i <;> simp_all [eq_comm]

/-- Concrete normalization of the projected branch, including the zero matrix at zero weight. -/
theorem pointerRecord_weighted (θ : MState (ι × d)) (i : ι) :
    (pointerPrior θ i : ℝ) • (pointerRecord θ i).m =
      (pointerProjection i).mat * θ.m * (pointerProjection i).mat := by
  ext ⟨s,x⟩ ⟨t,y⟩
  rw [Matrix.smul_apply, pointer_right_apply, pointer_left_apply]
  change (pointerPrior θ i : ℝ) •
    ((coordinateRecord i).m s t * (pointerConditional θ i).m x y) = _
  rw [coordinateRecord_apply]
  by_cases hs : s = i <;> by_cases ht : t = i
  · subst s; subst t
    simp only [and_self, if_true, one_mul]
    simpa only [Complex.real_smul] using conditional_weighted_apply θ i x y
  · simp [hs,ht]
  · simp [hs,ht]
  · simp [hs,ht]

theorem pointerRecord_zero (θ : MState (ι × d)) (i : ι) (hi : pointerPrior θ i = 0) :
    pointerRecord θ i = (coordinateRecord i).prod θ.traceLeft := by
  simp [pointerRecord,pointerConditional,hi]

/-- Sharp normalized projection estimate; zero Born weight uses a genuine normalized fallback. -/
theorem pointerRecord_gentle (θ : MState (ι × d)) (i : ι) :
    TrDistance θ (pointerRecord θ i) ≤ Real.sqrt (1-(pointerPrior θ i : ℝ)) := by
  by_cases hi : pointerPrior θ i = 0
  · simpa only [hi,Prob.coe_zero,sub_zero,Real.sqrt_one] using
      FiniteQuantumRecordDiscrimination.traceDistance_le_one θ (pointerRecord θ i)
  · exact traceDistance_projected_le θ _ (pointerProjection i)
      (pointer_projective i).isIdempotentElem _ (Prob.zero_lt_coe hi)
      (pointerRecord_weighted θ i)

/-- All constructed records have disjoint supports in one common space. -/
theorem pointerRecord_orthogonal (θ ω : MState (ι × d)) (i j : ι) (hij : i ≠ j) :
    (pointerRecord θ i).m * (pointerRecord ω j).m = 0 := by
  change ((coordinateRecord i).m ⊗ₖ (pointerConditional θ i).m) *
    ((coordinateRecord j).m ⊗ₖ (pointerConditional ω j).m) = 0
  rw [← Matrix.mul_kronecker_mul,coordinateRecord_orthogonal i j hij]
  simp

/-- One POVM isometry, independent of the input label, supplies the common enlarged state space. -/
def orthogonalRecord (Γ : POVM ι d) (ρ : ι → MState d) (i : ι) :
    MState (ι × (d × ι)) := pointerRecord (povmEmbedded Γ (ρ i)) i

theorem embedded_prior (Γ : POVM ι d) (σ : MState d) (i : ι) :
    pointerPrior (povmEmbedded Γ σ) i = Γ.measure σ i := by
  apply Subtype.ext
  have h := SpectrumBroadcastInformationLoss.pointerPrior_diagonal (povmEmbedded Γ σ) i
  rw [povmEmbedded_retained,SpectrumBroadcastIndependenceBoundary.classical_apply,if_pos rfl] at h
  exact_mod_cast h.symm

theorem orthogonalRecord_gentle (Γ : POVM ι d) (ρ : ι → MState d) (i : ι) :
    TrDistance (povmEmbedded Γ (ρ i)) (orthogonalRecord Γ ρ i) ≤
      Real.sqrt (1-(Γ.measure (ρ i) i : ℝ)) := by
  simpa only [orthogonalRecord,embedded_prior] using pointerRecord_gentle (povmEmbedded Γ (ρ i)) i

theorem orthogonalRecord_supports (Γ : POVM ι d) (ρ : ι → MState d)
    (i j : ι) (hij : i ≠ j) :
    (orthogonalRecord Γ ρ i).m * (orthogonalRecord Γ ρ j).m = 0 :=
  pointerRecord_orthogonal _ _ i j hij

/-- Weighted gentle bound for the actual ensemble, not a pairwise-distance surrogate. -/
theorem orthogonalRecord_weighted_distance (p : ProbDistribution ι) (ρ : ι → MState d)
    (Γ : POVM ι d) :
    ∑ i, (p i : ℝ) * TrDistance (povmEmbedded Γ (ρ i)) (orthogonalRecord Γ ρ i) ≤
      Real.sqrt (1-weightedSuccess p ρ Γ) := by
  refine (Finset.sum_le_sum (fun i _ => mul_le_mul_of_nonneg_left
    (orthogonalRecord_gentle Γ ρ i) (p i).2.1)).trans ?_
  have h := Real.sum_sqrt_mul_sqrt_le Finset.univ
    (f := fun i => (p i : ℝ)) (g := fun i => (p i : ℝ) * (1-(Γ.measure (ρ i) i : ℝ)))
    (fun _ => Prob.zero_le_coe)
    (fun i => mul_nonneg Prob.zero_le_coe (sub_nonneg.mpr (Γ.measure (ρ i) i).2.2))
  have he (i : ι) : Real.sqrt (p i : ℝ) * Real.sqrt ((p i : ℝ) * (1-(Γ.measure (ρ i) i : ℝ))) =
      (p i : ℝ) * Real.sqrt (1-(Γ.measure (ρ i) i : ℝ)) := by
    rw [Real.sqrt_mul Prob.zero_le_coe,← mul_assoc,Real.mul_self_sqrt Prob.zero_le_coe]
  simpa only [he,p.normalized,Real.sqrt_one,one_mul,← weightedError_eq_sum] using h

/-- The MAP-decoded POVM is used once, as a common isometry for every label. -/
def mapLabelPOVM (p : ProbDistribution ι) (ρ : ι → MState d) (Λ : POVM X d) : POVM ι d :=
  coarsePOVM Λ (mapDecoder p ρ Λ)

def decodedRecord (p : ProbDistribution ι) (ρ : ι → MState d) (Λ : POVM X d) (i : ι) :
    MState (ι × (d × ι)) := orthogonalRecord (mapLabelPOVM p ρ Λ) ρ i

omit [DecidableEq X] in
theorem decodedRecord_supports (p : ProbDistribution ι) (ρ : ι → MState d) (Λ : POVM X d)
    (i j : ι) (hij : i ≠ j) :
    (decodedRecord p ρ Λ i).m * (decodedRecord p ρ Λ j).m = 0 :=
  orthogonalRecord_supports _ _ i j hij

theorem decodedRecord_weighted_distance (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) :
    ∑ i, (p i : ℝ) * TrDistance (povmEmbedded (mapLabelPOVM p ρ Λ) (ρ i))
      (decodedRecord p ρ Λ i) ≤ Real.sqrt (Hₛ p-measuredInformation p ρ Λ) :=
  (orthogonalRecord_weighted_distance p ρ _).trans
    (Real.sqrt_le_sqrt (mapPOVM_error_le_deficit p ρ Λ))

/-- Full fixed-pointer cq distance in the common enlarged environment. -/
theorem decodedRecord_cq_distance (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) :
    TrDistance (cqState p (fun i => povmEmbedded (mapLabelPOVM p ρ Λ) (ρ i)))
      (cqState p (decodedRecord p ρ Λ)) ≤ Real.sqrt (Hₛ p-measuredInformation p ρ Λ) :=
  (traceDistance_cq_le p _ _).trans (decodedRecord_weighted_distance p ρ Λ)


omit [DecidableEq X] in
/-- The same explicit rectangular isometry acts on every conditional input. -/
theorem decoded_shared_isometry (p : ProbDistribution ι) (ρ : ι → MState d) (Λ : POVM X d) :
    let V := povmDilation (mapLabelPOVM p ρ Λ)
    Vᴴ * V = 1 ∧ ∀ i, (povmEmbedded (mapLabelPOVM p ρ Λ) (ρ i)).m = V * (ρ i).m * Vᴴ := by
  exact ⟨povmDilation_isometry _,fun i => embedState_matrix _ _ (ρ i)⟩

omit [DecidableEq d] [DecidableEq ι] in
/-- The common environment has `card ι` squared times the input dimension. -/
theorem enlarged_dimension : Fintype.card (ι × (d × ι)) =
    Fintype.card ι ^ 2 * Fintype.card d := by
  simp only [Fintype.card_prod]
  ring

/-- At zero decoding error the full enlarged cq reference is the actual embedded ensemble. -/
theorem zeroError_cq (p : ProbDistribution ι) (ρ : ι → MState d) (Γ : POVM ι d)
    (hΓ : weightedSuccess p ρ Γ = 1) :
    cqState p (fun i => povmEmbedded Γ (ρ i)) = cqState p (orthogonalRecord Γ ρ) := by
  apply (traceDistance_eq_zero_iff _ _).mp
  apply le_antisymm
  · have h := (traceDistance_cq_le p (fun i => povmEmbedded Γ (ρ i))
        (orthogonalRecord Γ ρ)).trans (orthogonalRecord_weighted_distance p ρ Γ)
    simpa only [hΓ,sub_self,Real.sqrt_zero] using h
  · exact mul_nonneg (by norm_num : (0 : ℝ) ≤ 1/2) (Matrix.traceNorm_nonneg _)

theorem coordinate_zero_error (p : ProbDistribution ι) :
    cqState p (fun i => povmEmbedded coordinatePOVM (coordinateRecord i)) =
      cqState p (orthogonalRecord coordinatePOVM coordinateRecord) := by
  apply zeroError_cq
  simp only [weightedSuccess,coordinateRecord,coordinatePOVM_measure,
    ProbDistribution.constant_eq,ite_true,Prob.coe_one,mul_one,p.normalized]

/-- The actual nonprojective half-Z/half-X readout gives distortion at most one half. -/
theorem halfZX_orthogonalization_control :
    (∑ i, (SpectrumBroadcastDiagonalCriterion.fairWeights i : ℝ) *
      TrDistance (povmEmbedded (mapLabelPOVM SpectrumBroadcastDiagonalCriterion.fairWeights
        coordinateRecord halfZX) (coordinateRecord i))
        (decodedRecord SpectrumBroadcastDiagonalCriterion.fairWeights
          coordinateRecord halfZX i)) ≤ 1/2 ∧
    (decodedRecord SpectrumBroadcastDiagonalCriterion.fairWeights coordinateRecord halfZX 0).m *
      (decodedRecord SpectrumBroadcastDiagonalCriterion.fairWeights
        coordinateRecord halfZX 1).m = 0 := by
  constructor
  · have h := orthogonalRecord_weighted_distance SpectrumBroadcastDiagonalCriterion.fairWeights
      coordinateRecord (mapLabelPOVM SpectrumBroadcastDiagonalCriterion.fairWeights
        coordinateRecord halfZX)
    rw [mapLabelPOVM,coarsePOVM_error,halfZX_decoding_control.1] at h
    rw [show Real.sqrt (1/4) = (1/2 : ℝ) by norm_num] at h
    exact h
  · exact decodedRecord_supports _ _ _ 0 1 (by decide)

/-- Inactive inputs may overlap; every constructed output label has orthogonal support. -/
theorem inactive_orthogonalization_control :
    inactivePrior 2 = 0 ∧ (inactiveRecords 0).m * (inactiveRecords 2).m ≠ 0 ∧
    ∃ Γ : POVM (Fin 3) (Fin 2),
      cqState inactivePrior (fun i => povmEmbedded Γ (inactiveRecords i)) =
        cqState inactivePrior (orthogonalRecord Γ inactiveRecords) ∧
      (orthogonalRecord Γ inactiveRecords 0).m * (orthogonalRecord Γ inactiveRecords 2).m = 0 := by
  obtain ⟨h0,hno,⟨Γ,hΓ⟩,_⟩ := inactive_nonorthogonal_control
  exact ⟨h0,hno,Γ,zeroError_cq _ _ _ hΓ,orthogonalRecord_supports _ _ 0 2 (by decide)⟩

/-- A nonempty zero-Born branch still has a normalized supported state, at maximal distance. -/
theorem zeroBorn_control (κ : MState d) :
    let θ := (coordinateRecord (1 : Fin 2)).prod κ
    pointerPrior θ 0 = 0 ∧
    pointerRecord θ 0 = (coordinateRecord (0 : Fin 2)).prod κ ∧
    TrDistance θ (pointerRecord θ 0) = 1 := by
  dsimp only
  have hz : pointerPrior ((coordinateRecord (1 : Fin 2)).prod κ) 0 = 0 := by
    apply Subtype.ext
    have h := SpectrumBroadcastInformationLoss.pointerPrior_diagonal
      ((coordinateRecord (1 : Fin 2)).prod κ) 0
    rw [MState.traceRight_prod_eq,coordinateRecord_apply] at h
    norm_num at h
    exact_mod_cast h.symm
  have hr := pointerRecord_zero ((coordinateRecord (1 : Fin 2)).prod κ) 0 hz
  rw [MState.traceLeft_prod_eq] at hr
  refine ⟨hz,hr,?_⟩
  rw [hr]
  apply (perfect_readout_iff _ _).mp
  apply (binaryPerfect_iff_mul_zero _ _).mpr
  change ((coordinateRecord (1 : Fin 2)).m ⊗ₖ κ.m) *
    ((coordinateRecord (0 : Fin 2)).m ⊗ₖ κ.m) = 0
  rw [← Matrix.mul_kronecker_mul,coordinateRecord_orthogonal 1 0 (by decide)]
  simp

/-- Exact sharpness: a coherent pure input has a normalized branch at distance four fifths. -/
theorem coherent_sharp_control :
    let ρ := MState.pure SpectrumBroadcastInformationLoss.coherentPointerKet
    let σ := coordinateRecord (0 : Fin 2)
    (coordinatePOVM.measure ρ 0 : ℝ) = 9/25 ∧
    (9/25 : ℝ) • σ.m = σ.m * ρ.m * σ.m ∧
    σ.m * σ.m = σ.m ∧
    TrDistance ρ σ = 4/5 ∧ TrDistance ρ σ = Real.sqrt (1-9/25) := by
  dsimp only
  let ρ := MState.pure SpectrumBroadcastInformationLoss.coherentPointerKet
  let σ := coordinateRecord (0 : Fin 2)
  have hρ : ρ.m = !![9/25,12/25;12/25,16/25] := by
    ext i j
    fin_cases i <;> fin_cases j <;>
      norm_num [ρ,MState.pure_apply,SpectrumBroadcastInformationLoss.coherentPointerKet,
        Ket.apply,map_ofNat]
  have hσ : σ.m = !![1,0;0,0] := by
    ext i j
    fin_cases i <;> fin_cases j <;> norm_num [σ,coordinateRecord_apply]
  have hd : TrDistance ρ σ = 4/5 := by
    let A := ρ.m-σ.m
    let B : Matrix (Fin 2) (Fin 2) ℂ := Matrix.diagonal (fun _ => (4/5 : ℂ))
    have hb : 0 ≤ B := by
      apply Matrix.PosSemidef.nonneg
      apply Matrix.posSemidef_diagonal_iff.mpr
      intro i
      change (0 : ℂ) ≤ 4/5
      norm_num [Complex.nonneg_iff,Complex.div_re,Complex.div_im]
    have hA : Aᴴ = A := ρ.Hermitian.sub σ.Hermitian
    have hs : B*B = Aᴴ*A := by
      rw [hA]
      dsimp only [A,B]
      rw [hρ,hσ]
      matrix_expand
    have hroot := CFC.sqrt_unique hs hb
    change (1/2 : ℝ)*A.traceNorm = 4/5
    rw [Matrix.traceNorm,hroot]
    change (1/2 : ℝ)*B.trace.re = 4/5
    norm_num [B,Matrix.trace_diagonal,Fin.sum_univ_two]
  refine ⟨?_,?_,?_,hd,?_⟩
  · change ⟪σ.M,ρ.M⟫ = 9/25
    rw [inner_eq_re_trace]
    change (σ.m*ρ.m).trace.re = 9/25
    rw [hρ,hσ]
    norm_num [Matrix.trace,Matrix.mul_apply,Fin.sum_univ_two]
  · change (9/25 : ℝ) • σ.m = σ.m*ρ.m*σ.m
    rw [hρ,hσ]
    matrix_expand
  · change σ.m*σ.m = σ.m
    rw [hσ]
    matrix_expand
  · change TrDistance ρ σ = _
    rw [hd]
    norm_num

/-- A one-dimensional input cannot itself contain two orthogonal density operators. -/
theorem finOne_no_orthogonal_pair (ρ σ : MState (Fin 1)) : ρ.m * σ.m ≠ 0 := by
  have hM (τ : MState (Fin 1)) : τ.M = 1 := by
    rw [Subsingleton.allEq τ (default : MState (Fin 1))]
    exact MState.M_default
  change ρ.M.mat * σ.M.mat ≠ 0
  simp only [hM ρ,hM σ,HermitianMat.mat_one,one_mul]
  exact one_ne_zero

/-- Arbitrarily small information deficit alone does not overcome the original dimension. -/
theorem original_dimension_boundary :
    Filter.Tendsto (fun t : Prob => Hₛ (ProbDistribution.coin t) -
      measuredInformation (ProbDistribution.coin t)
        (fun _ => coordinateRecord (0 : Fin 1)) coordinatePOVM) (nhds 0) (nhds 0) ∧
    ¬ ∃ R : Fin 2 → MState (Fin 1), (R 0).m * (R 1).m = 0 := by
  refine ⟨(nearlyDeterministic_identical_tendsto
    (coordinateRecord (0 : Fin 1)) coordinatePOVM).2,?_⟩
  rintro ⟨R,hR⟩
  exact finOne_no_orthogonal_pair _ _ hR

#check traceDistance_projected_le
#check decodedRecord_cq_distance
#check decoded_shared_isometry

assert_pure_kernel traceDistance_sq_le_factor_overlap
assert_pure_kernel traceDistance_projected_le
assert_pure_kernel pointerRecord
assert_pure_kernel coordinateRecord_apply
assert_pure_kernel pointerRecord_weighted
assert_pure_kernel pointerRecord_zero
assert_pure_kernel pointerRecord_gentle
assert_pure_kernel pointerRecord_orthogonal
assert_pure_kernel orthogonalRecord
assert_pure_kernel embedded_prior
assert_pure_kernel orthogonalRecord_gentle
assert_pure_kernel orthogonalRecord_supports
assert_pure_kernel orthogonalRecord_weighted_distance
assert_pure_kernel mapLabelPOVM
assert_pure_kernel decodedRecord
assert_pure_kernel decodedRecord_supports
assert_pure_kernel decodedRecord_weighted_distance
assert_pure_kernel decodedRecord_cq_distance
assert_pure_kernel decoded_shared_isometry
assert_pure_kernel enlarged_dimension
assert_pure_kernel zeroError_cq
assert_pure_kernel coordinate_zero_error
assert_pure_kernel halfZX_orthogonalization_control
assert_pure_kernel inactive_orthogonalization_control
assert_pure_kernel zeroBorn_control
assert_pure_kernel coherent_sharp_control
assert_pure_kernel finOne_no_orthogonal_pair
assert_pure_kernel original_dimension_boundary
#print axioms traceDistance_sq_le_factor_overlap
#print axioms traceDistance_projected_le
#print axioms pointerRecord_gentle
#print axioms decoded_shared_isometry
#print axioms decodedRecord_supports
#print axioms decodedRecord_cq_distance
#print axioms zeroBorn_control
#print axioms coherent_sharp_control
#print axioms original_dimension_boundary

end PhysProof.QuantumDarwinism.FiniteQuantumPOVMOrthogonalization
