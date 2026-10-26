/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Foundations.QuantumDarwinism.FiniteQuantumPOVMInformation

/-!
# Actual finite POVM decoding

A zero-safe posterior and a maximum-posterior decoder convert actual measured
information into an average readout-error bound. All entropy units are natural.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators RealInnerProductSpace Matrix ComplexOrder MatrixOrder

namespace PhysProof.QuantumDarwinism.FiniteQuantumPOVMDecoding
open FiniteQuantumPOVMInformation FiniteQuantumHolevoSaturation
open FiniteQuantumPerfectRecords FiniteQuantumRecordDiscrimination
open SpectrumBroadcastDiagonalCriterion (fairWeights fairWeights_apply)

variable {ι d X : Type*} [Fintype ι] [DecidableEq ι]
  [Fintype d] [DecidableEq d] [Fintype X] [DecidableEq X]

theorem sum_bornJoint (p : ProbDistribution ι) (ρ : ι → MState d) (Λ : POVM X d) (x : X) :
    ∑ i, (bornJoint p ρ Λ (i,x) : ℝ) = (Λ.measure (ensembleMean p ρ) x : ℝ) := by
  simp only [bornJoint_apply,measure_mean_apply]

theorem bornJoint_zero_of_outcome_zero (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) (x : X) (hx : (Λ.measure (ensembleMean p ρ) x : ℝ) = 0) (i : ι) :
    (bornJoint p ρ Λ (i,x) : ℝ) = 0 := by
  have h := (sum_bornJoint p ρ Λ x).trans hx
  exact (Finset.sum_eq_zero_iff_of_nonneg
    (fun j (_ : j ∈ Finset.univ) => (bornJoint p ρ Λ (j,x)).2.1)).mp h i (Finset.mem_univ _)

/-- The actual posterior; impossible outcomes use the prior as a normalized fallback. -/
def posterior (p : ProbDistribution ι) (ρ : ι → MState d) (Λ : POVM X d) (x : X) :
    ProbDistribution ι :=
  if hx : (Λ.measure (ensembleMean p ρ) x : ℝ) = 0 then p else
  ProbDistribution.mk'
    (fun i => (bornJoint p ρ Λ (i,x) : ℝ) / (Λ.measure (ensembleMean p ρ) x : ℝ))
    (fun _ => div_nonneg Prob.zero_le_coe Prob.zero_le_coe)
    (by rw [← Finset.sum_div,sum_bornJoint,div_self hx])

theorem posterior_weighted (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) (x : X) (i : ι) :
    (Λ.measure (ensembleMean p ρ) x : ℝ) * (posterior p ρ Λ x i : ℝ) =
      (bornJoint p ρ Λ (i,x) : ℝ) := by
  by_cases hx : (Λ.measure (ensembleMean p ρ) x : ℝ) = 0
  · rw [hx,zero_mul,bornJoint_zero_of_outcome_zero p ρ Λ x hx i]
  · simp only [posterior,dif_neg hx,ProbDistribution.mk',ProbDistribution.funlike_apply]
    field_simp

/-- Exact conditional entropy identity, with no omitted zero-probability terms. -/
theorem posterior_entropy_chain (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) :
    Hₛ (bornJoint p ρ Λ) = Hₛ (Λ.measure (ensembleMean p ρ)) +
      ∑ x, (Λ.measure (ensembleMean p ρ) x : ℝ) * Hₛ (posterior p ρ Λ x) := by
  simp only [Hₛ,H₁,ProbDistribution.prob,Fintype.sum_prod_type]
  rw [Finset.sum_comm]
  simp_rw [← posterior_weighted p ρ Λ,Real.negMulLog_mul]
  simp only [Finset.sum_add_distrib,← Finset.sum_mul,ProbDistribution.normalized,
    one_mul,← Finset.mul_sum]

theorem information_deficit_eq (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) : Hₛ p - measuredInformation p ρ Λ =
      ∑ x, (Λ.measure (ensembleMean p ρ) x : ℝ) * Hₛ (posterior p ρ Λ x) := by
  rw [measuredInformation_shannon,posterior_entropy_chain]
  ring

/-- A maximizing label is earned from the actual finite normalized distribution. -/
def maxLabel (r : ProbDistribution ι) : ι := by
  classical
  letI := r.nonempty
  exact Classical.choose (Finset.exists_max_image Finset.univ
    (fun i => (r i : ℝ)) Finset.univ_nonempty)

theorem maxLabel_spec (r : ProbDistribution ι) (i : ι) :
    (r i : ℝ) ≤ (r (maxLabel r) : ℝ) := by
  classical
  letI := r.nonempty
  exact (Classical.choose_spec (Finset.exists_max_image Finset.univ
    (fun i => (r i : ℝ)) Finset.univ_nonempty)).2 i (Finset.mem_univ _)

theorem quadratic_le_negMulLog (t : ℝ) (ht : 0 ≤ t) : t*(1-t) ≤ Real.negMulLog t := by
  by_cases hz : t=0
  · simp [hz]
  have hp : 0<t := lt_of_le_of_ne ht (Ne.symm hz)
  have h := mul_le_mul_of_nonneg_left (Real.log_le_sub_one_of_pos hp) ht
  dsimp [Real.negMulLog]
  nlinarith

theorem maxLabel_error_le_entropy (r : ProbDistribution ι) :
    1-(r (maxLabel r) : ℝ) ≤ Hₛ r := by
  have hq := Finset.sum_le_sum (s := Finset.univ)
    (fun i _ => quadratic_le_negMulLog (r i : ℝ) Prob.zero_le_coe)
  have hm := Finset.sum_le_sum (s := Finset.univ) (fun i _ =>
    mul_le_mul_of_nonneg_left (maxLabel_spec r i) (Prob.zero_le_coe (p := r i)))
  simp only [← Finset.sum_mul,ProbDistribution.normalized,one_mul] at hm
  simp_rw [mul_sub,mul_one] at hq
  simp only [Finset.sum_sub_distrib,ProbDistribution.normalized] at hq
  change 1-∑ i, (r i : ℝ)*(r i : ℝ) ≤ Hₛ r at hq
  linarith

/-- The decoder selects an actual maximum-posterior label for each measured outcome. -/
def mapDecoder (p : ProbDistribution ι) (ρ : ι → MState d) (Λ : POVM X d) : X → ι :=
  fun x => maxLabel (posterior p ρ Λ x)

/-- Actual probability of incorrect labels after a deterministic outcome postprocessor. -/
def decodingError (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) (g : X → ι) : ℝ :=
  1-∑ x, (bornJoint p ρ Λ (g x,x) : ℝ)

theorem decodingError_posterior (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) (g : X → ι) : decodingError p ρ Λ g =
      ∑ x, (Λ.measure (ensembleMean p ρ) x : ℝ) * (1-(posterior p ρ Λ x (g x) : ℝ)) := by
  simp only [decodingError,mul_sub,mul_one,Finset.sum_sub_distrib,
    ProbDistribution.normalized,posterior_weighted]

theorem mapDecoder_optimal (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) (g : X → ι) :
    decodingError p ρ Λ (mapDecoder p ρ Λ) ≤ decodingError p ρ Λ g := by
  rw [decodingError_posterior,decodingError_posterior]
  apply Finset.sum_le_sum
  intro x _
  apply mul_le_mul_of_nonneg_left _ Prob.zero_le_coe
  exact sub_le_sub_left (maxLabel_spec (posterior p ρ Λ x) (g x)) 1

/-- Actual posterior decoding error is bounded by missing measured information, in nats. -/
theorem mapDecoder_error_le_deficit (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) : decodingError p ρ Λ (mapDecoder p ρ Λ) ≤
      Hₛ p-measuredInformation p ρ Λ := by
  rw [decodingError_posterior,information_deficit_eq]
  exact Finset.sum_le_sum (fun x _ => mul_le_mul_of_nonneg_left
    (maxLabel_error_le_entropy (posterior p ρ Λ x)) Prob.zero_le_coe)

/-- Classical postprocessing is an actual normalized POVM on the guessed labels. -/
def coarsePOVM (Λ : POVM X d) (g : X → ι) : POVM ι d where
  mats i := ∑ x, if g x=i then Λ.mats x else 0
  nonneg i := Finset.sum_nonneg (fun x _ => by split_ifs <;> simp_all [Λ.nonneg])
  normalized := by
    rw [Finset.sum_comm]
    simpa using Λ.normalized

theorem coarsePOVM_measure (Λ : POVM X d) (g : X → ι) (ρ : MState d) (i : ι) :
    ((coarsePOVM Λ g).measure ρ i : ℝ) =
      ∑ x, if g x=i then (Λ.measure ρ x : ℝ) else 0 := by
  change ⟪∑ x, if g x=i then Λ.mats x else 0, ρ.M⟫ = _
  change (HermitianMat.innerₗ.flip ρ.M) (∑ x, if g x=i then Λ.mats x else 0) = _
  rw [map_sum]
  apply Finset.sum_congr rfl
  intro x _
  split_ifs <;> simp

theorem coarsePOVM_error (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) (g : X → ι) :
    1-weightedSuccess p ρ (coarsePOVM Λ g) = decodingError p ρ Λ g := by
  simp only [weightedSuccess,coarsePOVM_measure,Finset.mul_sum]
  rw [Finset.sum_comm]
  simp only [mul_ite,mul_zero,Finset.sum_ite_eq,Finset.mem_univ,if_true,
    decodingError,bornJoint_apply]

theorem weightedError_eq_sum (p : ProbDistribution ι) (ρ : ι → MState d)
    (Γ : POVM ι d) : 1-weightedSuccess p ρ Γ =
      ∑ i, (p i : ℝ)*(1-(Γ.measure (ρ i) i : ℝ)) := by
  simp only [mul_sub,mul_one,Finset.sum_sub_distrib,ProbDistribution.normalized,
    weightedSuccess]

theorem weightedError_bounds (p : ProbDistribution ι) (ρ : ι → MState d)
    (Γ : POVM ι d) : 0 ≤ 1-weightedSuccess p ρ Γ ∧ 1-weightedSuccess p ρ Γ ≤ 1 := by
  constructor
  · rw [weightedError_eq_sum]
    exact Finset.sum_nonneg (fun i _ => mul_nonneg (p i).2.1
      (sub_nonneg.mpr (Γ.measure (ρ i) i).2.2))
  · have h : 0 ≤ weightedSuccess p ρ Γ :=
      Finset.sum_nonneg (fun i _ => mul_nonneg (p i).2.1 (Γ.measure (ρ i) i).2.1)
    linarith

/-- The constructed, coarse-grained MAP POVM has error at most the measured deficit. -/
theorem mapPOVM_error_le_deficit (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) : 1-weightedSuccess p ρ (coarsePOVM Λ (mapDecoder p ρ Λ)) ≤
      Hₛ p-measuredInformation p ρ Λ := by
  rw [coarsePOVM_error]
  exact mapDecoder_error_le_deficit p ρ Λ

theorem nearFullInformation_readout (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) (ε : ℝ) (hε : Hₛ p-measuredInformation p ρ Λ ≤ ε) :
    ∃ Γ : POVM ι d, 1-weightedSuccess p ρ Γ ≤ ε :=
  ⟨coarsePOVM Λ (mapDecoder p ρ Λ), (mapPOVM_error_le_deficit p ρ Λ).trans hε⟩

/-- Any label POVM separates two labels only up to their two error probabilities. -/
theorem pair_trace_defect_le_errors (ρ : ι → MState d) (Γ : POVM ι d)
    (i j : ι) (hij : i ≠ j) : 1-TrDistance (ρ i) (ρ j) ≤
      (1-(Γ.measure (ρ i) i : ℝ))+(1-(Γ.measure (ρ j) j : ℝ)) := by
  have hs : (Γ.measure (ρ j) i : ℝ)+(Γ.measure (ρ j) j : ℝ) ≤ 1 := by
    have h := Finset.sum_le_univ_sum_of_nonneg (s := {i,j})
      (f := fun k => (Γ.measure (ρ j) k : ℝ)) (fun k => (Γ.measure (ρ j) k).2.1)
    simpa [Finset.sum_pair hij,ProbDistribution.normalized] using h
  have hb := binarySuccess_le (ρ i) (ρ j)
    (effectPOVM (Γ.mats i) (Γ.nonneg i) (povm_effect_le_one Γ i))
  rw [binarySuccess_eq] at hb
  change (1+⟪Γ.mats i,(ρ i).M-(ρ j).M⟫)/2 ≤ _ at hb
  rw [HermitianMat.inner_sub_left] at hb
  change (1+((Γ.measure (ρ i) i : ℝ)-(Γ.measure (ρ j) i : ℝ)))/2 ≤ _ at hb
  linarith

/-- Division-free separation; zero priors and arbitrarily rare labels are retained. -/
theorem weighted_pair_trace_bound (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) (i j : ι) (hij : i ≠ j) :
    min (p i : ℝ) (p j : ℝ) * (1-TrDistance (ρ i) (ρ j)) ≤
      Hₛ p-measuredInformation p ρ Λ := by
  let Γ := coarsePOVM Λ (mapDecoder p ρ Λ)
  let a := fun k => 1-(Γ.measure (ρ k) k : ℝ)
  have ha : ∀ k, 0 ≤ a k := fun k => sub_nonneg.mpr (Γ.measure (ρ k) k).2.2
  have hp : 0 ≤ min (p i : ℝ) (p j : ℝ) := le_min (p i).2.1 (p j).2.1
  have hpair := mul_le_mul_of_nonneg_left (pair_trace_defect_le_errors ρ Γ i j hij) hp
  have hi := mul_le_mul_of_nonneg_right (min_le_left (p i : ℝ) (p j : ℝ)) (ha i)
  have hj := mul_le_mul_of_nonneg_right (min_le_right (p i : ℝ) (p j : ℝ)) (ha j)
  have hsum := Finset.sum_le_univ_sum_of_nonneg (s := {i,j})
    (f := fun k => (p k : ℝ)*a k) (fun k => mul_nonneg (p k).2.1 (ha k))
  rw [Finset.sum_pair hij,← weightedError_eq_sum] at hsum
  have he := mapPOVM_error_le_deficit p ρ Λ
  change 1-weightedSuccess p ρ Γ ≤ _ at he
  change min (p i : ℝ) (p j : ℝ)*(1-TrDistance (ρ i) (ρ j)) ≤
    min (p i : ℝ) (p j : ℝ)*(a i+a j) at hpair
  nlinarith

/-- Equal binary priors remove the prior factor, without changing the trace convention. -/
theorem fairBinary_trace_bound (ρ : Fin 2 → MState d) (Λ : POVM X d) :
    1-2*(Hₛ fairWeights-measuredInformation fairWeights ρ Λ) ≤
      TrDistance (ρ 0) (ρ 1) := by
  have h := weighted_pair_trace_bound fairWeights ρ Λ 0 1 (by decide)
  simp only [fairWeights_apply,min_self] at h
  linarith

theorem fairBinary_helstrom_error (ρ : Fin 2 → MState d) (Λ : POVM X d) :
    1-binarySuccess (ρ 0) (ρ 1) (helstromPOVM (ρ 0) (ρ 1)) ≤
      Hₛ fairWeights-measuredInformation fairWeights ρ Λ := by
  rw [binarySuccess_helstrom]
  linarith [fairBinary_trace_bound ρ Λ]

theorem mapDecoder_joint_max (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) (x : X) (i : ι) :
    (bornJoint p ρ Λ (i,x) : ℝ) ≤ (bornJoint p ρ Λ (mapDecoder p ρ Λ x,x) : ℝ) := by
  rw [← posterior_weighted,← posterior_weighted]
  exact mul_le_mul_of_nonneg_left (maxLabel_spec (posterior p ρ Λ x) i) Prob.zero_le_coe

/-- A nonprojective, noncommuting measurement has a tie-independent exact MAP error. -/
theorem halfZX_decoding_control :
    decodingError fairWeights coordinateRecord halfZX
      (mapDecoder fairWeights coordinateRecord halfZX) = 1/4 ∧
    Hₛ fairWeights-measuredInformation fairWeights coordinateRecord halfZX = Real.log 2/2 := by
  have hz (k : Fin 2) : mapDecoder fairWeights coordinateRecord halfZX (0,k)=k := by
    have h := mapDecoder_joint_max fairWeights coordinateRecord halfZX (0,k) k
    simp only [bornJoint_apply,fairWeights_apply,halfZX_born,ite_true] at h
    by_contra he
    simp [Ne.symm he] at h
    norm_num at h
  constructor
  · simp only [decodingError,Fintype.sum_prod_type,Fin.sum_univ_two,hz,
      bornJoint_apply,fairWeights_apply,halfZX_born]
    norm_num
  · rw [halfZX_information_control.1,halfZX_information_control.2.2]
    ring

/-- A full-rank noisy classical channel, with a tunable strictly positive error. -/
def noisyBinary (t : Prob) (i : Fin 2) : MState (Fin 2) :=
  MState.ofClassical (ProbDistribution.coin (if i=0 then 1-t else t))

theorem noisyBinary_readout (t : Prob) :
    readoutState fairWeights (noisyBinary t) coordinatePOVM = cqState fairWeights (noisyBinary t) := by
  unfold readoutState noisyBinary
  simp_rw [coordinatePOVM_measure]

theorem noisyBinary_mean (t : Prob) : ensembleMean fairWeights (noisyBinary t) = MState.uniform := by
  ext a b
  rw [ensembleMean_apply]
  fin_cases a <;> fin_cases b <;>
    simp [Fin.sum_univ_two,fairWeights_apply,noisyBinary,
      SpectrumBroadcastIndependenceBoundary.classical_apply,ProbDistribution.coin,
      MState.coe_uniform,Matrix.one_apply,Prob.coe_one_sub] <;> ring

theorem noisyBinary_entropy (t : Prob) (i : Fin 2) :
    Sᵥₙ (noisyBinary t i) = Real.binEntropy (t : ℝ) := by
  rw [noisyBinary,Sᵥₙ_ofClassical,Hₛ_coin]
  split_ifs
  · simp only [Prob.coe_one_sub,Real.binEntropy_one_sub]
  · rfl

theorem noisyBinary_deficit (t : Prob) :
    Hₛ fairWeights-measuredInformation fairWeights (noisyBinary t) coordinatePOVM =
      Real.binEntropy (t : ℝ) := by
  rw [measuredInformation,noisyBinary_readout,cq_mutualInfo_eq_holevo]
  simp only [holevoInformation,noisyBinary_mean,noisyBinary_entropy,
    ← Finset.sum_mul,ProbDistribution.normalized,one_mul]
  simp [fairWeights,Hₛ_uniform,Sᵥₙ_uniform]

theorem noisyBinary_support (t : Prob) (ht : 0 < (t : ℝ)) (ht1 : (t : ℝ) < 1)
    (i : Fin 2) : (noisyBinary t i).M.supportProj = 1 := by
  have hpos : (noisyBinary t i).m.PosDef := by
    change (Matrix.diagonal (fun j => ((ProbDistribution.coin
      (if i=0 then 1-t else t) j : ℝ) : ℂ))).PosDef
    apply Matrix.PosDef.diagonal
    intro j
    fin_cases i <;> fin_cases j <;>
      simp only [ProbDistribution.coin,ProbDistribution.mk',ProbDistribution.funlike_apply,
        Fin.isValue,ite_true,show (1:Fin 2)≠0 by decide,ite_false,Prob.coe_one_sub]
    all_goals
      rw [← Complex.ofReal_zero,Complex.real_lt_real]
      linarith
  letI : HermitianMat.NonSingular (noisyBinary t i).M := HermitianMat.nonSingular_of_posDef hpos
  exact HermitianMat.supportProj_of_nonSingular _

/-- Small deficit does not force disjoint (or nearly disjoint) support projectors. -/
theorem noisyBinary_deficit_tendsto :
    Filter.Tendsto (fun t : Prob => Hₛ fairWeights-
      measuredInformation fairWeights (noisyBinary t) coordinatePOVM) (nhds 0) (nhds 0) := by
  simp_rw [noisyBinary_deficit]
  have hc : Continuous (fun t : Prob => Real.binEntropy (t : ℝ)) :=
    Real.binEntropy_continuous.comp continuous_subtype_val
  simpa only [Prob.coe_zero,Real.binEntropy_zero] using hc.tendsto (0 : Prob)

#check mapPOVM_error_le_deficit
assert_pure_kernel posterior
assert_pure_kernel information_deficit_eq
assert_pure_kernel mapPOVM_error_le_deficit
assert_pure_kernel weighted_pair_trace_bound
assert_pure_kernel halfZX_decoding_control
assert_pure_kernel noisyBinary_deficit
assert_pure_kernel noisyBinary_support
#print axioms weighted_pair_trace_bound
#print axioms noisyBinary_support

end PhysProof.QuantumDarwinism.FiniteQuantumPOVMDecoding
