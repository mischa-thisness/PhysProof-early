/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Foundations.QuantumDarwinism.FiniteQuantumPOVMInformation

/- @dashboard
id: finite_quantum_povm_decoding
label: Actual finite POVM decoding
phase: 6
difficulty: hard
blocks:
blockedBy: finite_quantum_povm_information
desc: The actual MAP readout error of a finite POVM is bounded by the missing measured information.
relevance: Turns measured Born information into operational label-readout and trace-distance bounds.
integrity: 100
findings: 0
contagion: 0
---
A zero-safe posterior, an exact finite entropy chain and the scalar inequality
t(1-t) <= -t log t bound the actual MAP error by the natural-log information
deficit, without generic data processing or Fano inversion. The bound is attained
only at zero deficit; every positive deficit strictly exceeds the MAP error.
Impossible outcomes, inactive labels, identical records and noisy records (full
rank for 0 < t < 1) are controls.
Original opaque Quantum Darwinism interfaces and axioms remain unchanged.
-/

/-!
# Actual finite POVM decoding

A zero-safe posterior and a maximum-posterior decoder convert actual measured
information into an average readout-error bound. All entropy units are natural.

## Main definitions
`posterior` (the Born posterior, with the prior as fallback at impossible outcomes),
`maxLabel`, `mapDecoder`, `decodingError`, `coarsePOVM` (classical postprocessing as an
actual label POVM) and the noisy control family `noisyBinary` (full rank for `0 < t < 1`,
`noisyBinary_support`).

## Main results
* `mapDecoder_optimal`: the MAP decoder has the least actual error among deterministic
  postprocessors of the outcome.
* `mapDecoder_error_le_deficit`, `mapPOVM_error_le_deficit`: MAP error is at most
  `Hₛ p - measuredInformation p ρ Λ`, from the exact chain `posterior_entropy_chain` and
  the scalar inequality `quadratic_le_negMulLog`.
* `weighted_pair_trace_bound`, `fairBinary_trace_bound`, `fairBinary_helstrom_error`:
  division-free pairwise trace-distance consequences, zero priors retained.
* `mapDecoder_error_eq_zero_iff`: MAP decoding is perfect exactly when no prior
  information is missing.
* `mapDecoder_error_lt_deficit`, `mapDecoder_error_eq_deficit_iff`: the deficit bound is
  strict at every positive deficit, so it is attained only at zero deficit.
* `decodingError_maxPosterior`: every maximum-posterior decoder has exactly the error of
  `mapDecoder`, however ties are broken.

## Controls
`halfZX_decoding_control` and `halfZX_decoding_tie_independent` (nonprojective and
noncommuting by `FiniteQuantumPOVMInformation.halfZX_operator_control`, with tied
posteriors at the X-basis outcomes, `halfZX_posterior`),
`noisyBinary_mapDecoder_error` and `small_deficit_full_support` (noisy records, full rank
for `0 < t < 1`), the strict gaps `noisyBinary_error_lt_deficit` and
`halfZX_error_lt_deficit`, `impossible_outcome_control`, `inactive_decoding_control`,
`coordinate_exact_control`, and the identical-record family
`identical_mapDecoder_success_isGreatest`, `identical_weightedSuccess_le`,
`nearlyDeterministic_identical_control`.

## Where it breaks
The bound is not tight: it is attained only at zero deficit
(`mapDecoder_error_eq_deficit_iff`), and every positive deficit strictly exceeds the MAP
error (`mapDecoder_error_lt_deficit`). Noisy records with `0 < t < 1` have MAP error
`min t (1-t)` strictly below the deficit `h(t)` (`noisyBinary_error_lt_deficit`), and
`halfZX` has MAP error `1/4` strictly below the deficit `log 2 / 2`
(`halfZX_error_lt_deficit`). No quantitative bound on the size of the gap is proved.
A small deficit does not imply near-orthogonality of support projectors
(`small_deficit_full_support`), and no approximate spectrum-broadcast conclusion is drawn.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators RealInnerProductSpace Matrix ComplexOrder MatrixOrder

namespace PhysProof.QuantumDarwinism.FiniteQuantumPOVMDecoding
open FiniteQuantumPOVMInformation FiniteQuantumHolevoSaturation
open FiniteQuantumPerfectRecords FiniteQuantumRecordDiscrimination
open FiniteQuantumRecordNondisturbance (cqState)
open SpectrumBroadcastDiagonalCriterion (fairWeights fairWeights_apply)

variable {ι d X : Type*} [Fintype ι] [DecidableEq ι]
  [Fintype d] [DecidableEq d] [Fintype X] [DecidableEq X]

omit [DecidableEq X] in
theorem sum_bornJoint (p : ProbDistribution ι) (ρ : ι → MState d) (Λ : POVM X d) (x : X) :
    ∑ i, (bornJoint p ρ Λ (i,x) : ℝ) = (Λ.measure (ensembleMean p ρ) x : ℝ) := by
  simp only [bornJoint_apply,measure_mean_apply]

omit [DecidableEq X] in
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

omit [DecidableEq X] in
theorem posterior_weighted (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) (x : X) (i : ι) :
    (Λ.measure (ensembleMean p ρ) x : ℝ) * (posterior p ρ Λ x i : ℝ) =
      (bornJoint p ρ Λ (i,x) : ℝ) := by
  by_cases hx : (Λ.measure (ensembleMean p ρ) x : ℝ) = 0
  · rw [hx,zero_mul,bornJoint_zero_of_outcome_zero p ρ Λ x hx i]
  · have hp : posterior p ρ Λ x = ProbDistribution.mk'
        (fun i => (bornJoint p ρ Λ (i,x) : ℝ) / (Λ.measure (ensembleMean p ρ) x : ℝ))
        (fun _ => div_nonneg Prob.zero_le_coe Prob.zero_le_coe)
        (by rw [← Finset.sum_div,sum_bornJoint,div_self hx]) := dif_neg hx
    rw [hp]
    change (Λ.measure (ensembleMean p ρ) x : ℝ) *
      ((bornJoint p ρ Λ (i,x) : ℝ) / (Λ.measure (ensembleMean p ρ) x : ℝ)) = _
    exact mul_div_cancel₀ _ hx

omit [DecidableEq X] in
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

omit [DecidableEq ι] in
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

omit [DecidableEq ι] in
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

omit [DecidableEq X] in
theorem decodingError_posterior (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) (g : X → ι) : decodingError p ρ Λ g =
      ∑ x, (Λ.measure (ensembleMean p ρ) x : ℝ) * (1-(posterior p ρ Λ x (g x) : ℝ)) := by
  simp only [decodingError,mul_sub,mul_one,Finset.sum_sub_distrib,
    ProbDistribution.normalized,posterior_weighted]

omit [DecidableEq X] in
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

omit [DecidableEq X] in
theorem coarsePOVM_measure (Λ : POVM X d) (g : X → ι) (ρ : MState d) (i : ι) :
    ((coarsePOVM Λ g).measure ρ i : ℝ) =
      ∑ x, if g x=i then (Λ.measure ρ x : ℝ) else 0 := by
  change ⟪∑ x, if g x=i then Λ.mats x else 0, ρ.M⟫ = _
  change (HermitianMat.innerₗ.flip ρ.M) (∑ x, if g x=i then Λ.mats x else 0) = _
  rw [map_sum]
  apply Finset.sum_congr rfl
  intro x _
  split_ifs
  · rfl
  · simp

omit [DecidableEq X] in
theorem coarsePOVM_error (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) (g : X → ι) :
    1-weightedSuccess p ρ (coarsePOVM Λ g) = decodingError p ρ Λ g := by
  simp only [weightedSuccess,coarsePOVM_measure,Finset.mul_sum]
  rw [Finset.sum_comm]
  simp only [mul_ite,mul_zero,Finset.sum_ite_eq,Finset.mem_univ,if_true,
    decodingError,bornJoint_apply]

omit [DecidableEq ι] in
theorem weightedError_eq_sum (p : ProbDistribution ι) (ρ : ι → MState d)
    (Γ : POVM ι d) : 1-weightedSuccess p ρ Γ =
      ∑ i, (p i : ℝ)*(1-(Γ.measure (ρ i) i : ℝ)) := by
  simp only [mul_sub,mul_one,Finset.sum_sub_distrib,ProbDistribution.normalized,
    weightedSuccess]

omit [DecidableEq ι] in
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
    (Λ : POVM X d) (ε : ℝ) (hε : Hₛ p - measuredInformation p ρ Λ ≤ ε) :
    ∃ Γ : POVM ι d, 1-weightedSuccess p ρ Γ ≤ ε :=
  ⟨coarsePOVM Λ (mapDecoder p ρ Λ), (mapPOVM_error_le_deficit p ρ Λ).trans hε⟩

omit [DecidableEq ι] in
/-- Any label POVM separates two labels only up to their two error probabilities. -/
theorem pair_trace_defect_le_errors (ρ : ι → MState d) (Γ : POVM ι d)
    (i j : ι) (hij : i ≠ j) : 1-TrDistance (ρ i) (ρ j) ≤
      (1-(Γ.measure (ρ i) i : ℝ))+(1-(Γ.measure (ρ j) j : ℝ)) := by
  classical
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

omit [DecidableEq X] in
theorem mapDecoder_joint_max (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) (x : X) (i : ι) :
    (bornJoint p ρ Λ (i,x) : ℝ) ≤ (bornJoint p ρ Λ (mapDecoder p ρ Λ x,x) : ℝ) := by
  rw [← posterior_weighted,← posterior_weighted]
  exact mul_le_mul_of_nonneg_left (maxLabel_spec (posterior p ρ Λ x) i) Prob.zero_le_coe

/-- A nonprojective, noncommuting measurement (proved in the predecessor,
`FiniteQuantumPOVMInformation.halfZX_operator_control`): the chosen decoder `mapDecoder` has
exact MAP error `1/4` against deficit `log 2 / 2`. The error is tie-independent: every
maximum-posterior decoder, however it breaks the ties at the X-basis outcomes, has the same
error (`halfZX_decoding_tie_independent`; the ties are in `halfZX_posterior`). -/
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

/-- A noisy classical channel with flip probability `t`: label `i` is the diagonal state with
weight `1-t` on coordinate `i` and `t` on the other (by definition, as `MState.ofClassical` of a
coin; `noisyBinary_born` gives the resulting Born table). For `0 < t < 1` both
states are full rank (`noisyBinary_support`) and the MAP error `min t (1-t)`
(`noisyBinary_mapDecoder_error`) is a tunable strictly positive error; at `t = 0` or `t = 1`
that error is zero. -/
def noisyBinary (t : Prob) (i : Fin 2) : MState (Fin 2) :=
  MState.ofClassical (ProbDistribution.coin (if i=0 then 1-t else t))

theorem noisyBinary_readout (t : Prob) :
    readoutState fairWeights (noisyBinary t) coordinatePOVM =
      cqState fairWeights (noisyBinary t) := by
  unfold readoutState noisyBinary
  simp_rw [coordinatePOVM_measure]

theorem noisyBinary_mean (t : Prob) :
    ensembleMean fairWeights (noisyBinary t) = MState.uniform := by
  apply MState.ext_m
  ext a b
  rw [ensembleMean_apply,MState.uniform,SpectrumBroadcastIndependenceBoundary.classical_apply]
  simp only [Fin.sum_univ_two,noisyBinary,SpectrumBroadcastIndependenceBoundary.classical_apply]
  fin_cases a <;> fin_cases b <;>
    simp [fairWeights_apply,ProbDistribution.coin,Prob.coe_one_minus] <;> ring

theorem noisyBinary_entropy (t : Prob) (i : Fin 2) :
    Sᵥₙ (noisyBinary t i) = Real.binEntropy (t : ℝ) := by
  rw [noisyBinary,Sᵥₙ_ofClassical,Hₛ_coin]
  split_ifs
  · simp only [Prob.coe_one_minus,Real.binEntropy_one_sub]
  · rfl

theorem noisyBinary_deficit (t : Prob) :
    Hₛ fairWeights-measuredInformation fairWeights (noisyBinary t) coordinatePOVM =
      Real.binEntropy (t : ℝ) := by
  rw [measuredInformation,noisyBinary_readout,cq_mutualInfo_eq_holevo]
  simp only [holevoInformation,noisyBinary_mean,noisyBinary_entropy,
    ← Finset.sum_mul,ProbDistribution.normalized,one_mul]
  rw [MState.uniform,Sᵥₙ_ofClassical]
  change Hₛ fairWeights-(Hₛ fairWeights-_) = _
  ring

theorem noisyBinary_support (t : Prob) (ht : 0 < (t : ℝ)) (ht1 : (t : ℝ) < 1)
    (i : Fin 2) : (noisyBinary t i).M.supportProj = 1 := by
  set q : Prob := if i=0 then 1-t else t with hq_def
  have hq : 0 < (q : ℝ) ∧ (q : ℝ) < 1 := by
    rw [hq_def]
    split_ifs
    · rw [Prob.coe_one_minus]
      constructor <;> linarith
    · exact ⟨ht,ht1⟩
  have hpos : (noisyBinary t i).m.PosDef := by
    change (Matrix.diagonal (fun j => ((ProbDistribution.coin q j : ℝ) : ℂ))).PosDef
    apply Matrix.PosDef.diagonal
    intro j
    rw [Complex.zero_lt_real]
    fin_cases j
    · simpa using hq.1
    · simp only [Fin.mk_one,ProbDistribution.coin_val_one,Prob.coe_one_minus]
      linarith [hq.2]
  letI : HermitianMat.NonSingular (noisyBinary t i).M := HermitianMat.nonSingular_of_posDef hpos
  exact HermitianMat.supportProj_of_nonSingular _

/-- The information deficit of the noisy coordinate family tends to zero as `t → 0` (it is
`h(t)`, `noisyBinary_deficit`). This statement says nothing about supports: together with
`noisyBinary_support` it gives `small_deficit_full_support`, which is where the claim that a
small deficit does not force disjoint (or nearly disjoint) support projectors is proved. -/
theorem noisyBinary_deficit_tendsto :
    Filter.Tendsto (fun t : Prob => Hₛ fairWeights-
      measuredInformation fairWeights (noisyBinary t) coordinatePOVM) (nhds 0) (nhds 0) := by
  simp_rw [noisyBinary_deficit]
  have hc : Continuous (fun t : Prob => Real.binEntropy (t : ℝ)) :=
    Real.binEntropy_continuous.comp continuous_subtype_val
  simpa only [Prob.coe_zero,Real.binEntropy_zero] using hc.tendsto (0 : Prob)

/-- The actual Born table of the noisy channel, for every `t`. -/
theorem noisyBinary_born (t : Prob) (i x : Fin 2) :
    (bornJoint fairWeights (noisyBinary t) coordinatePOVM (i,x) : ℝ) =
      1/2 * (if i = x then 1 - (t : ℝ) else t) := by
  rw [bornJoint_apply,fairWeights_apply,noisyBinary,coordinatePOVM_measure]
  fin_cases i <;> fin_cases x <;> simp [Prob.coe_one_minus]

/-- The actual error of every deterministic postprocessor of the noisy coordinate readout. -/
theorem noisyBinary_decodingError (t : Prob) (g : Fin 2 → Fin 2) :
    decodingError fairWeights (noisyBinary t) coordinatePOVM g =
      1 - ((if g 0 = 0 then 1 - (t : ℝ) else t) + (if g 1 = 1 then 1 - (t : ℝ) else t)) / 2 := by
  simp only [decodingError,Fin.sum_univ_two,noisyBinary_born]
  ring

/-- Noisy records: for every `t` the exact MAP error is `min t (1-t)`, while the deficit is
the binary entropy `h(t)` (`noisyBinary_deficit`). The error is strictly positive for
`0 < t < 1`, where both records are full rank (`noisyBinary_support`), and zero at `t = 0`
or `t = 1`. -/
theorem noisyBinary_mapDecoder_error (t : Prob) :
    decodingError fairWeights (noisyBinary t) coordinatePOVM
      (mapDecoder fairWeights (noisyBinary t) coordinatePOVM) = min (t : ℝ) (1 - t) := by
  have ht0 : 0 ≤ (t : ℝ) := Prob.zero_le_coe
  have ht1 : (t : ℝ) ≤ 1 := Prob.coe_le_one
  apply le_antisymm
  · apply le_min
    · have h := mapDecoder_optimal fairWeights (noisyBinary t) coordinatePOVM id
      rw [noisyBinary_decodingError t id] at h
      simp only [id,ite_true] at h
      linarith
    · have h := mapDecoder_optimal fairWeights (noisyBinary t) coordinatePOVM ![1,0]
      rw [noisyBinary_decodingError t ![1,0]] at h
      simp only [Matrix.cons_val_zero,Matrix.cons_val_one,Matrix.cons_val_fin_one,
        show (1:Fin 2) ≠ 0 by decide,show (0:Fin 2) ≠ 1 by decide,ite_false] at h
      linarith
  · rw [noisyBinary_decodingError]
    have hl := min_le_left (t : ℝ) (1 - t)
    have hr := min_le_right (t : ℝ) (1 - t)
    split_ifs <;> linarith

/-- Arbitrarily small deficit, yet both support projectors are the identity: a small
information deficit does not imply support near-orthogonality. -/
theorem small_deficit_full_support (ε : ℝ) (hε : 0 < ε) :
    ∃ t : Prob, 0 < (t : ℝ) ∧ (t : ℝ) < 1 ∧
      Hₛ fairWeights - measuredInformation fairWeights (noisyBinary t) coordinatePOVM < ε ∧
      ∀ i, (noisyBinary t i).M.supportProj = 1 := by
  have hc := (Real.binEntropy_continuous.continuousAt (x := 0))
  rw [Metric.continuousAt_iff] at hc
  obtain ⟨δ,hδ,hδε⟩ := hc ε hε
  have hs0 : 0 < min (δ/2) (1/2 : ℝ) := lt_min (by linarith) (by norm_num)
  have hs1 : min (δ/2) (1/2 : ℝ) < 1 := lt_of_le_of_lt (min_le_right _ _) (by norm_num)
  refine ⟨⟨min (δ/2) (1/2 : ℝ),hs0.le,hs1.le⟩,hs0,hs1,?_,
    fun i => noisyBinary_support _ hs0 hs1 i⟩
  rw [noisyBinary_deficit]
  have hd : dist (min (δ/2) (1/2 : ℝ)) 0 < δ := by
    rw [Real.dist_eq,sub_zero,abs_of_pos hs0]
    exact lt_of_le_of_lt (min_le_left _ _) (by linarith)
  have h := hδε hd
  rw [Real.binEntropy_zero,Real.dist_eq,sub_zero] at h
  exact lt_of_abs_lt h

/-! ### Impossible outcomes, exact readout and identical records -/

omit [DecidableEq X] in
/-- At an impossible outcome the posterior is exactly the normalized prior fallback. -/
theorem posterior_of_outcome_zero (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) (x : X) (hx : (Λ.measure (ensembleMean p ρ) x : ℝ) = 0) :
    posterior p ρ Λ x = p := by
  unfold posterior
  rw [dif_pos hx]

omit [DecidableEq X] in
/-- Impossible outcomes carry no error: decoders that agree on possible outcomes tie. -/
theorem decodingError_congr_possible (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) (g g' : X → ι)
    (h : ∀ x, (Λ.measure (ensembleMean p ρ) x : ℝ) ≠ 0 → g x = g' x) :
    decodingError p ρ Λ g = decodingError p ρ Λ g' := by
  rw [decodingError_posterior,decodingError_posterior]
  apply Finset.sum_congr rfl
  intro x _
  by_cases hx : (Λ.measure (ensembleMean p ρ) x : ℝ) = 0
  · rw [hx,zero_mul,zero_mul]
  · rw [h x hx]

/-- The missing information is carried entirely by the possible outcomes. -/
theorem information_deficit_possible (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) : Hₛ p - measuredInformation p ρ Λ =
      ∑ x ∈ Finset.univ.filter (fun x => (Λ.measure (ensembleMean p ρ) x : ℝ) ≠ 0),
        (Λ.measure (ensembleMean p ρ) x : ℝ) * Hₛ (posterior p ρ Λ x) := by
  rw [information_deficit_eq,Finset.sum_filter]
  apply Finset.sum_congr rfl
  intro x _
  split_ifs with hx
  · rfl
  · rw [not_not.mp hx,zero_mul]

omit [DecidableEq ι] [DecidableEq X] in
theorem decodingError_nonneg (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) (g : X → ι) : 0 ≤ decodingError p ρ Λ g := by
  classical
  rw [decodingError_posterior]
  exact Finset.sum_nonneg (fun x _ => mul_nonneg Prob.zero_le_coe
    (sub_nonneg.mpr Prob.coe_le_one))

/-- Exact control: MAP decoding is perfect exactly when no prior information is missing. -/
theorem mapDecoder_error_eq_zero_iff (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) : decodingError p ρ Λ (mapDecoder p ρ Λ) = 0 ↔
      measuredInformation p ρ Λ = Hₛ p := by
  constructor
  · intro h
    rw [decodingError_posterior] at h
    have hterm := (Finset.sum_eq_zero_iff_of_nonneg (fun y (_ : y ∈ Finset.univ) =>
      mul_nonneg (Prob.zero_le_coe (p := Λ.measure (ensembleMean p ρ) y))
        (sub_nonneg.mpr (Prob.coe_le_one (p := posterior p ρ Λ y (mapDecoder p ρ Λ y)))))).mp h
    have hz : ∑ x, (Λ.measure (ensembleMean p ρ) x : ℝ) * Hₛ (posterior p ρ Λ x) = 0 := by
      apply Finset.sum_eq_zero
      intro x hx
      rcases mul_eq_zero.mp (hterm x hx) with hq | hq
      · rw [hq,zero_mul]
      · have h1 : posterior p ρ Λ x (mapDecoder p ρ Λ x) = 1 :=
          Prob.ext (by rw [Prob.coe_one]; linarith)
        rw [ProbDistribution.constant_of_exists_one h1,Hₛ_constant_eq_zero,mul_zero]
    have hd := information_deficit_eq p ρ Λ
    linarith
  · intro h
    apply le_antisymm _ (decodingError_nonneg p ρ Λ _)
    have hb := mapDecoder_error_le_deficit p ρ Λ
    rwa [h,sub_self] at hb

/-- Coordinate records read in their own basis are exact for every prior, zero weights included. -/
theorem coordinate_exact_control (p : ProbDistribution ι) :
    measuredInformation p coordinateRecord coordinatePOVM = Hₛ p ∧
    decodingError p coordinateRecord coordinatePOVM
      (mapDecoder p coordinateRecord coordinatePOVM) = 0 := by
  have hI : measuredInformation p coordinateRecord coordinatePOVM = Hₛ p := by
    have hr : readoutState p coordinateRecord coordinatePOVM = cqState p coordinateRecord := by
      unfold readoutState
      simp_rw [coordinateRecord,coordinatePOVM_measure]
      rfl
    rw [measuredInformation,hr]
    apply (cq_mutualInfo_eq_pointerEntropy_iff p coordinateRecord).mpr
    intro i j hij _ _
    exact coordinateRecord_orthogonal i j hij
  exact ⟨hI,(mapDecoder_error_eq_zero_iff p coordinateRecord coordinatePOVM).mpr hI⟩

/-- An impossible outcome: label 2 has zero prior, so outcome 2 has probability zero and its
posterior falls back to the prior. The guess at that outcome is a prior mode, a label of
prior `1/2` (not the outcome's own coordinate label 2, the only label of prior zero), and
still neither error nor missing information is incurred. -/
theorem impossible_outcome_control :
    (coordinatePOVM.measure (ensembleMean inactivePrior coordinateRecord) 2 : ℝ) = 0 ∧
    posterior inactivePrior coordinateRecord coordinatePOVM 2 = inactivePrior ∧
    mapDecoder inactivePrior coordinateRecord coordinatePOVM 2 ≠ 2 ∧
    (inactivePrior (mapDecoder inactivePrior coordinateRecord coordinatePOVM 2) : ℝ) = 1/2 ∧
    decodingError inactivePrior coordinateRecord coordinatePOVM
      (mapDecoder inactivePrior coordinateRecord coordinatePOVM) = 0 ∧
    Hₛ inactivePrior - measuredInformation inactivePrior coordinateRecord coordinatePOVM = 0 := by
  have h2 : (inactivePrior 2 : ℝ) = 0 := by
    rw [inactive_nonorthogonal_control.1]
    rfl
  have hx : (coordinatePOVM.measure (ensembleMean inactivePrior coordinateRecord) 2 : ℝ) = 0 := by
    rw [measure_mean_apply]
    simp only [coordinateRecord,coordinatePOVM_measure,ProbDistribution.constant_eq,
      Fin.sum_univ_three]
    simp [h2,show (0:Fin 3) ≠ 2 by decide,show (1:Fin 3) ≠ 2 by decide]
  have hpost := posterior_of_outcome_zero inactivePrior coordinateRecord coordinatePOVM 2 hx
  have hex := coordinate_exact_control inactivePrior
  have hm := maxLabel_spec (posterior inactivePrior coordinateRecord coordinatePOVM 2) 0
  change _ ≤ (posterior inactivePrior coordinateRecord coordinatePOVM 2
    (mapDecoder inactivePrior coordinateRecord coordinatePOVM 2) : ℝ) at hm
  rw [hpost] at hm
  have h0 : (inactivePrior 0 : ℝ) = 1/2 := rfl
  rw [h0] at hm
  have hne : mapDecoder inactivePrior coordinateRecord coordinatePOVM 2 ≠ 2 := by
    intro he
    rw [he,h2] at hm
    norm_num at hm
  have hhalf :
      (inactivePrior (mapDecoder inactivePrior coordinateRecord coordinatePOVM 2) : ℝ) = 1/2 := by
    generalize mapDecoder inactivePrior coordinateRecord coordinatePOVM 2 = m at hne ⊢
    fin_cases m
    · rfl
    · rfl
    · exact absurd rfl hne
  exact ⟨hx,hpost,hne,hhalf,hex.2,by rw [hex.1,sub_self]⟩

/-- Overlapping records on an inactive label cost nothing: exact coordinate decoding. -/
theorem inactive_decoding_control :
    decodingError inactivePrior inactiveRecords coordinatePOVM
      (mapDecoder inactivePrior inactiveRecords coordinatePOVM) = 0 ∧
    Hₛ inactivePrior - measuredInformation inactivePrior inactiveRecords coordinatePOVM = 0 ∧
    inactivePrior 2 = 0 ∧ (inactiveRecords 0).m * (inactiveRecords 2).m ≠ 0 := by
  have hc (i : Fin 3) :
      MState.ofClassical (coordinatePOVM.measure (inactiveRecords i)) = inactiveRecords i := by
    fin_cases i <;>
      simp only [inactiveRecords,basisZero,basisOne,Fin.zero_eta,Fin.mk_one,Fin.reduceFinMk,
        Matrix.cons_val,coordinatePOVM_measure]
  have hr : readoutState inactivePrior inactiveRecords coordinatePOVM =
      cqState inactivePrior inactiveRecords := by
    unfold readoutState
    simp_rw [hc]
  have hI : measuredInformation inactivePrior inactiveRecords coordinatePOVM =
      Hₛ inactivePrior := by
    rw [measuredInformation,hr]
    exact inactive_saturation_control.1
  exact ⟨(mapDecoder_error_eq_zero_iff _ _ _).mpr hI,by rw [hI,sub_self],
    inactive_saturation_control.2⟩

/-- Identical records leave the actual mean state unchanged. -/
theorem ensembleMean_const (p : ProbDistribution ι) (σ : MState d) :
    ensembleMean p (fun _ => σ) = σ := by
  apply MState.ext_m
  ext a b
  rw [ensembleMean_apply,← Finset.sum_mul,← Complex.ofReal_sum,p.normalized,
    Complex.ofReal_one,one_mul]

omit [DecidableEq X] in
/-- Identical records leave every posterior equal to the prior, impossible outcomes included. -/
theorem identical_posterior (p : ProbDistribution ι) (σ : MState d) (Λ : POVM X d) (x : X) :
    posterior p (fun _ => σ) Λ x = p := by
  by_cases hx : (Λ.measure (ensembleMean p (fun _ => σ)) x : ℝ) = 0
  · exact posterior_of_outcome_zero p _ Λ x hx
  · apply ProbDistribution.ext
    intro i
    apply Prob.ext
    have hw := posterior_weighted p (fun _ => σ) Λ x i
    rw [bornJoint_apply,ensembleMean_const] at hw
    rw [ensembleMean_const] at hx
    exact mul_left_cancel₀ hx (hw.trans (mul_comm _ _))

theorem identical_information (p : ProbDistribution ι) (σ : MState d) (Λ : POVM X d) :
    measuredInformation p (fun _ => σ) Λ = 0 := by
  unfold measuredInformation readoutState
  exact identical_records_information _ _

/-- With identical records the whole prior entropy is missing. -/
theorem identical_deficit (p : ProbDistribution ι) (σ : MState d) (Λ : POVM X d) :
    Hₛ p - measuredInformation p (fun _ => σ) Λ = Hₛ p := by
  rw [identical_information,sub_zero]

omit [DecidableEq X] in
/-- With identical records the MAP decoder guesses the prior mode at every outcome. -/
theorem identical_mapDecoder_error (p : ProbDistribution ι) (σ : MState d) (Λ : POVM X d) :
    decodingError p (fun _ => σ) Λ (mapDecoder p (fun _ => σ) Λ) =
      1 - (p (maxLabel p) : ℝ) := by
  rw [decodingError_posterior]
  simp only [mapDecoder,identical_posterior]
  rw [← Finset.sum_mul,ProbDistribution.normalized,one_mul]

omit [DecidableEq X] in
/-- The MAP success with identical records is the largest prior weight. The value does not
depend on the tie-break: every maximum-posterior decoder has the same error
(`decodingError_maxPosterior`). -/
theorem identical_mapDecoder_success_isGreatest (p : ProbDistribution ι) (σ : MState d)
    (Λ : POVM X d) : IsGreatest (Set.range fun i => (p i : ℝ))
      (1 - decodingError p (fun _ => σ) Λ (mapDecoder p (fun _ => σ) Λ)) := by
  rw [identical_mapDecoder_error,sub_sub_cancel]
  exact ⟨⟨maxLabel p,rfl⟩,by rintro _ ⟨i,rfl⟩; exact maxLabel_spec p i⟩

omit [DecidableEq ι] in
/-- No label POVM at all beats the prior mode on identical records. -/
theorem identical_weightedSuccess_le (p : ProbDistribution ι) (σ : MState d)
    (Γ : POVM ι d) : weightedSuccess p (fun _ => σ) Γ ≤ (p (maxLabel p) : ℝ) := by
  unfold weightedSuccess
  calc ∑ i, (p i : ℝ) * (Γ.measure σ i : ℝ)
      ≤ ∑ i, (p (maxLabel p) : ℝ) * (Γ.measure σ i : ℝ) :=
        Finset.sum_le_sum (fun i _ => mul_le_mul_of_nonneg_right (maxLabel_spec p i)
          Prob.zero_le_coe)
    _ = (p (maxLabel p) : ℝ) := by
        rw [← Finset.mul_sum,ProbDistribution.normalized,mul_one]

/-- Identical records under the coin prior `coin t`: for every `t` the measured information is
zero, the deficit is the whole prior entropy `h(t)` and the exact MAP error is `min t (1-t)`.
"Nearly deterministic" names the prior, not the records: for `t` near zero the coin prior is
nearly deterministic, and error and deficit both tend to zero
(`nearlyDeterministic_identical_tendsto`) although the records carry no information. -/
theorem nearlyDeterministic_identical_control (t : Prob) (σ : MState d) (Λ : POVM X d) :
    measuredInformation (ProbDistribution.coin t) (fun _ => σ) Λ = 0 ∧
    Hₛ (ProbDistribution.coin t) -
        measuredInformation (ProbDistribution.coin t) (fun _ => σ) Λ = Real.binEntropy t ∧
    decodingError (ProbDistribution.coin t) (fun _ => σ) Λ
      (mapDecoder (ProbDistribution.coin t) (fun _ => σ) Λ) = min (t : ℝ) (1 - t) := by
  refine ⟨identical_information _ _ _,by rw [identical_deficit,Hₛ_coin],?_⟩
  rw [identical_mapDecoder_error]
  have hm0 := maxLabel_spec (ProbDistribution.coin t) 0
  have hm1 := maxLabel_spec (ProbDistribution.coin t) 1
  generalize maxLabel (ProbDistribution.coin t) = m at hm0 hm1 ⊢
  simp only [ProbDistribution.coin_val_zero,ProbDistribution.coin_val_one,
    Prob.coe_one_minus] at hm0 hm1
  fin_cases m
  · simp only [Fin.zero_eta,ProbDistribution.coin_val_zero] at hm1 ⊢
    rw [min_eq_right (by linarith)]
  · simp only [Fin.mk_one,ProbDistribution.coin_val_one,Prob.coe_one_minus] at hm0 ⊢
    rw [min_eq_left (by linarith)]
    ring

/-- As the coin prior becomes deterministic (`t → 0`), the MAP error and the deficit of
identical records both tend to zero. -/
theorem nearlyDeterministic_identical_tendsto (σ : MState d) (Λ : POVM X d) :
    Filter.Tendsto (fun t : Prob => decodingError (ProbDistribution.coin t) (fun _ => σ) Λ
      (mapDecoder (ProbDistribution.coin t) (fun _ => σ) Λ)) (nhds 0) (nhds 0) ∧
    Filter.Tendsto (fun t : Prob => Hₛ (ProbDistribution.coin t) -
      measuredInformation (ProbDistribution.coin t) (fun _ => σ) Λ) (nhds 0) (nhds 0) := by
  simp_rw [fun t : Prob => (nearlyDeterministic_identical_control t σ Λ).2.2,
    fun t : Prob => (nearlyDeterministic_identical_control t σ Λ).2.1]
  constructor
  · have hc : Continuous (fun t : Prob => min (t : ℝ) (1 - t)) := by fun_prop
    simpa only [Prob.coe_zero,sub_zero,min_eq_left zero_le_one] using hc.tendsto (0 : Prob)
  · have hc : Continuous (fun t : Prob => Real.binEntropy (t : ℝ)) :=
      Real.binEntropy_continuous.comp continuous_subtype_val
    simpa only [Prob.coe_zero,Real.binEntropy_zero] using hc.tendsto (0 : Prob)

/-! ### Strict gap and tie-independence -/

/-- Strict form of `quadratic_le_negMulLog` on the open unit interval, from `log t < t - 1`
for `t ≠ 1`. -/
theorem quadratic_lt_negMulLog (t : ℝ) (h0 : 0 < t) (h1 : t < 1) :
    t*(1-t) < Real.negMulLog t := by
  have h := mul_lt_mul_of_pos_left (Real.log_lt_sub_one_of_pos h0 h1.ne) h0
  dsimp [Real.negMulLog]
  nlinarith

omit [DecidableEq ι] in
/-- A distribution of positive entropy has the error of its mode strictly below its entropy. -/
theorem maxLabel_error_lt_entropy (r : ProbDistribution ι) (h : 0 < Hₛ r) :
    1-(r (maxLabel r) : ℝ) < Hₛ r := by
  have hex : ∃ i, 0 < (r i : ℝ) ∧ (r i : ℝ) < 1 := by
    by_contra hno
    have hno' : ∀ i, 0 < (r i : ℝ) → 1 ≤ (r i : ℝ) :=
      fun i h0 => le_of_not_gt (fun h1 => hno ⟨i,h0,h1⟩)
    have hz : Hₛ r = 0 := by
      apply Finset.sum_eq_zero
      intro i _
      rcases (Prob.zero_le_coe (p := r.prob i)).eq_or_lt with h0 | h0
      · change Real.negMulLog (r i : ℝ) = 0
        rw [show (r i : ℝ) = 0 from h0.symm,Real.negMulLog_zero]
      · change Real.negMulLog (r i : ℝ) = 0
        rw [show (r i : ℝ) = 1 from le_antisymm Prob.coe_le_one (hno' i h0),Real.negMulLog_one]
    linarith
  obtain ⟨i,hi0,hi1⟩ := hex
  have hq := Finset.sum_lt_sum (s := Finset.univ)
    (fun j _ => quadratic_le_negMulLog (r j : ℝ) Prob.zero_le_coe)
    ⟨i,Finset.mem_univ _,quadratic_lt_negMulLog _ hi0 hi1⟩
  have hm := Finset.sum_le_sum (s := Finset.univ) (fun i _ =>
    mul_le_mul_of_nonneg_left (maxLabel_spec r i) (Prob.zero_le_coe (p := r i)))
  simp only [← Finset.sum_mul,ProbDistribution.normalized,one_mul] at hm
  simp_rw [mul_sub,mul_one] at hq
  simp only [Finset.sum_sub_distrib,ProbDistribution.normalized] at hq
  change 1-∑ i, (r i : ℝ)*(r i : ℝ) < Hₛ r at hq
  linarith

/-- Strict gap: whenever some information is missing, the actual MAP error is strictly below
the deficit, so `mapDecoder_error_le_deficit` is never attained at a positive deficit. -/
theorem mapDecoder_error_lt_deficit (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) (h : 0 < Hₛ p - measuredInformation p ρ Λ) :
    decodingError p ρ Λ (mapDecoder p ρ Λ) < Hₛ p - measuredInformation p ρ Λ := by
  rw [information_deficit_eq] at h ⊢
  rw [decodingError_posterior]
  have h' : ∑ _x : X, (0 : ℝ) <
      ∑ x, (Λ.measure (ensembleMean p ρ) x : ℝ) * Hₛ (posterior p ρ Λ x) := by
    simpa using h
  obtain ⟨x,-,hx⟩ := Finset.exists_lt_of_sum_lt h'
  have hq : 0 < (Λ.measure (ensembleMean p ρ) x : ℝ) :=
    lt_of_le_of_ne Prob.zero_le_coe (fun h0 => by rw [← h0,zero_mul] at hx; exact lt_irrefl _ hx)
  have hH : 0 < Hₛ (posterior p ρ Λ x) :=
    lt_of_le_of_ne (Hₛ_nonneg _) (fun h0 => by rw [← h0,mul_zero] at hx; exact lt_irrefl _ hx)
  exact Finset.sum_lt_sum (fun y _ => mul_le_mul_of_nonneg_left
      (maxLabel_error_le_entropy (posterior p ρ Λ y)) Prob.zero_le_coe)
    ⟨x,Finset.mem_univ _,mul_lt_mul_of_pos_left (maxLabel_error_lt_entropy _ hH) hq⟩

/-- The deficit bound is attained exactly when no information is missing; both sides are then
zero (`mapDecoder_error_eq_zero_iff`). -/
theorem mapDecoder_error_eq_deficit_iff (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) : decodingError p ρ Λ (mapDecoder p ρ Λ) =
      Hₛ p - measuredInformation p ρ Λ ↔ measuredInformation p ρ Λ = Hₛ p := by
  constructor
  · intro h
    by_contra hne
    have hnn : 0 ≤ Hₛ p - measuredInformation p ρ Λ :=
      (decodingError_nonneg p ρ Λ _).trans (mapDecoder_error_le_deficit p ρ Λ)
    have hpos : 0 < Hₛ p - measuredInformation p ρ Λ :=
      lt_of_le_of_ne hnn (fun h0 => hne (by linarith))
    exact (mapDecoder_error_lt_deficit p ρ Λ hpos).ne h
  · intro h
    rw [(mapDecoder_error_eq_zero_iff p ρ Λ).mpr h,h,sub_self]

/-- Strict gap on the noisy family for `0 < t < 1`: the MAP error `min t (1-t)`
(`noisyBinary_mapDecoder_error`) is strictly below the deficit `h(t)` (`noisyBinary_deficit`). -/
theorem noisyBinary_error_lt_deficit (t : Prob) (ht0 : 0 < (t : ℝ)) (ht1 : (t : ℝ) < 1) :
    decodingError fairWeights (noisyBinary t) coordinatePOVM
        (mapDecoder fairWeights (noisyBinary t) coordinatePOVM) <
      Hₛ fairWeights - measuredInformation fairWeights (noisyBinary t) coordinatePOVM ∧
    min (t : ℝ) (1 - t) < Real.binEntropy t := by
  have hpos : 0 < Hₛ fairWeights -
      measuredInformation fairWeights (noisyBinary t) coordinatePOVM := by
    rw [noisyBinary_deficit]
    exact Real.binEntropy_pos ht0 ht1
  have h := mapDecoder_error_lt_deficit _ _ _ hpos
  refine ⟨h,?_⟩
  rwa [noisyBinary_mapDecoder_error,noisyBinary_deficit] at h

/-- Strict gap on `halfZX`: the MAP error `1/4` is strictly below the deficit `log 2 / 2`
(both values from `halfZX_decoding_control`). -/
theorem halfZX_error_lt_deficit :
    decodingError fairWeights coordinateRecord halfZX
        (mapDecoder fairWeights coordinateRecord halfZX) <
      Hₛ fairWeights - measuredInformation fairWeights coordinateRecord halfZX ∧
    (1/4 : ℝ) < Real.log 2 / 2 := by
  have hpos : 0 < Hₛ fairWeights - measuredInformation fairWeights coordinateRecord halfZX := by
    rw [halfZX_decoding_control.2]
    exact half_pos (Real.log_pos one_lt_two)
  have h := mapDecoder_error_lt_deficit _ _ _ hpos
  refine ⟨h,?_⟩
  rwa [halfZX_decoding_control.1,halfZX_decoding_control.2] at h

omit [DecidableEq X] in
/-- Tie-independence: every decoder that picks a maximum-posterior label at each outcome has
exactly the error of `mapDecoder`, however ties are broken. -/
theorem decodingError_maxPosterior (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) (g : X → ι)
    (hg : ∀ x i, (posterior p ρ Λ x i : ℝ) ≤ (posterior p ρ Λ x (g x) : ℝ)) :
    decodingError p ρ Λ g = decodingError p ρ Λ (mapDecoder p ρ Λ) := by
  rw [decodingError_posterior,decodingError_posterior]
  apply Finset.sum_congr rfl
  intro x _
  have h1 := hg x (mapDecoder p ρ Λ x)
  have h2 := maxLabel_spec (posterior p ρ Λ x) (g x)
  rw [le_antisymm h2 h1]
  rfl

/-- The actual `halfZX` posterior: a Z-basis outcome `(0,k)` determines the label `k`, while
at an X-basis outcome `(1,k)` both labels have posterior `1/2`, a tie. -/
theorem halfZX_posterior (a k s : Fin 2) :
    (posterior fairWeights coordinateRecord halfZX (a,k) s : ℝ) =
      if a = 0 then (if s = k then 1 else 0) else 1/2 := by
  have hw := posterior_weighted fairWeights coordinateRecord halfZX (a,k) s
  rw [halfZX_outcome_apply,bornJoint_apply,fairWeights_apply,halfZX_born] at hw
  have hp : (posterior fairWeights coordinateRecord halfZX (a,k) s : ℝ) =
      2 * (if a = 0 then (if k = s then 1/2 else 0) else 1/4) := by linarith
  rw [hp]
  fin_cases a <;> fin_cases k <;> fin_cases s <;> norm_num

/-- Every maximum-posterior decoder of `halfZX` has error `1/4`, whichever label it guesses at
the tied X-basis outcomes (`halfZX_posterior`). -/
theorem halfZX_decoding_tie_independent (g : Fin 2 × Fin 2 → Fin 2)
    (hg : ∀ x i, (posterior fairWeights coordinateRecord halfZX x i : ℝ) ≤
      (posterior fairWeights coordinateRecord halfZX x (g x) : ℝ)) :
    decodingError fairWeights coordinateRecord halfZX g = 1/4 := by
  rw [decodingError_maxPosterior _ _ _ g hg]
  exact halfZX_decoding_control.1

/-! ### Inline checks on concrete cases -/

/-- The halfZX chain: exact MAP error `1/4` is at most the exact deficit `log 2 / 2`
(strictly below it by `halfZX_error_lt_deficit`). -/
example : (1/4 : ℝ) ≤ Real.log 2 / 2 := by
  have h := mapDecoder_error_le_deficit fairWeights coordinateRecord halfZX
  rwa [halfZX_decoding_control.1,halfZX_decoding_control.2] at h

/-- Identical fair records: the MAP error is exactly one half. -/
example (σ : MState (Fin 2)) :
    decodingError fairWeights (fun _ => σ) coordinatePOVM
      (mapDecoder fairWeights (fun _ => σ) coordinatePOVM) = 1/2 := by
  rw [identical_mapDecoder_error,fairWeights_apply]
  norm_num

/-- Noisy records at `t = 1/4`: exact MAP error `1/4`, both supports full. -/
example : decodingError fairWeights (noisyBinary ⟨1/4,by norm_num,by norm_num⟩) coordinatePOVM
      (mapDecoder fairWeights (noisyBinary ⟨1/4,by norm_num,by norm_num⟩) coordinatePOVM) =
        1/4 ∧
    ∀ i, (noisyBinary ⟨1/4,by norm_num,by norm_num⟩ i).M.supportProj = 1 := by
  refine ⟨?_,noisyBinary_support _ (by norm_num) (by norm_num)⟩
  rw [noisyBinary_mapDecoder_error]
  norm_num

/-- The impossible third outcome falls back to the inactive prior. -/
example : posterior inactivePrior coordinateRecord coordinatePOVM 2 = inactivePrior :=
  impossible_outcome_control.2.1

/-- The guess at the impossible outcome is a label of positive prior `1/2`, not label 2. -/
example : (inactivePrior (mapDecoder inactivePrior coordinateRecord coordinatePOVM 2) : ℝ) =
    1/2 ∧ (inactivePrior 2 : ℝ) = 0 :=
  ⟨impossible_outcome_control.2.2.2.1,by rw [inactive_nonorthogonal_control.1]; rfl⟩

/-- Noisy records at `t = 1/4`: the strict gap reads `1/4 < h(1/4)`. -/
example : (1/4 : ℝ) < Real.binEntropy (1/4) := by
  have h := (noisyBinary_error_lt_deficit ⟨1/4,by norm_num,by norm_num⟩
    (by norm_num) (by norm_num)).2
  change min (1/4 : ℝ) (1 - 1/4) < Real.binEntropy (1/4) at h
  rwa [min_eq_left (by norm_num)] at h

/-- Two maximum-posterior `halfZX` decoders that break the X-basis ties oppositely (guessing
`0`, respectively `1`, at every X-basis outcome) both have error `1/4`. -/
example :
    (∀ x i, (posterior fairWeights coordinateRecord halfZX x i : ℝ) ≤
      (posterior fairWeights coordinateRecord halfZX x (if x.1 = 0 then x.2 else 0) : ℝ)) ∧
    (∀ x i, (posterior fairWeights coordinateRecord halfZX x i : ℝ) ≤
      (posterior fairWeights coordinateRecord halfZX x (if x.1 = 0 then x.2 else 1) : ℝ)) ∧
    decodingError fairWeights coordinateRecord halfZX (fun x => if x.1 = 0 then x.2 else 0) =
      1/4 ∧
    decodingError fairWeights coordinateRecord halfZX (fun x => if x.1 = 0 then x.2 else 1) =
      1/4 := by
  have h0 : ∀ x i, (posterior fairWeights coordinateRecord halfZX x i : ℝ) ≤
      (posterior fairWeights coordinateRecord halfZX x (if x.1 = 0 then x.2 else 0) : ℝ) := by
    rintro ⟨a,k⟩ i
    rw [halfZX_posterior,halfZX_posterior]
    fin_cases a <;> fin_cases k <;> fin_cases i <;> norm_num
  have h1 : ∀ x i, (posterior fairWeights coordinateRecord halfZX x i : ℝ) ≤
      (posterior fairWeights coordinateRecord halfZX x (if x.1 = 0 then x.2 else 1) : ℝ) := by
    rintro ⟨a,k⟩ i
    rw [halfZX_posterior,halfZX_posterior]
    fin_cases a <;> fin_cases k <;> fin_cases i <;> norm_num
  exact ⟨h0,h1,halfZX_decoding_tie_independent _ h0,halfZX_decoding_tie_independent _ h1⟩

#check @mapPOVM_error_le_deficit
#check @mapDecoder_error_lt_deficit
#check @decodingError_maxPosterior
#check @mapDecoder_error_eq_zero_iff
#check @identical_mapDecoder_success_isGreatest
#check @small_deficit_full_support

assert_pure_kernel sum_bornJoint
assert_pure_kernel bornJoint_zero_of_outcome_zero
assert_pure_kernel posterior
assert_pure_kernel posterior_weighted
assert_pure_kernel posterior_entropy_chain
assert_pure_kernel information_deficit_eq
assert_pure_kernel maxLabel
assert_pure_kernel maxLabel_spec
assert_pure_kernel quadratic_le_negMulLog
assert_pure_kernel maxLabel_error_le_entropy
assert_pure_kernel mapDecoder
assert_pure_kernel decodingError
assert_pure_kernel decodingError_posterior
assert_pure_kernel mapDecoder_optimal
assert_pure_kernel mapDecoder_error_le_deficit
assert_pure_kernel coarsePOVM
assert_pure_kernel coarsePOVM_measure
assert_pure_kernel coarsePOVM_error
assert_pure_kernel weightedError_eq_sum
assert_pure_kernel weightedError_bounds
assert_pure_kernel mapPOVM_error_le_deficit
assert_pure_kernel nearFullInformation_readout
assert_pure_kernel pair_trace_defect_le_errors
assert_pure_kernel weighted_pair_trace_bound
assert_pure_kernel fairBinary_trace_bound
assert_pure_kernel fairBinary_helstrom_error
assert_pure_kernel mapDecoder_joint_max
assert_pure_kernel halfZX_decoding_control
assert_pure_kernel noisyBinary
assert_pure_kernel noisyBinary_readout
assert_pure_kernel noisyBinary_mean
assert_pure_kernel noisyBinary_entropy
assert_pure_kernel noisyBinary_deficit
assert_pure_kernel noisyBinary_support
assert_pure_kernel noisyBinary_deficit_tendsto
assert_pure_kernel noisyBinary_born
assert_pure_kernel noisyBinary_decodingError
assert_pure_kernel noisyBinary_mapDecoder_error
assert_pure_kernel small_deficit_full_support
assert_pure_kernel posterior_of_outcome_zero
assert_pure_kernel decodingError_congr_possible
assert_pure_kernel information_deficit_possible
assert_pure_kernel decodingError_nonneg
assert_pure_kernel mapDecoder_error_eq_zero_iff
assert_pure_kernel coordinate_exact_control
assert_pure_kernel impossible_outcome_control
assert_pure_kernel inactive_decoding_control
assert_pure_kernel ensembleMean_const
assert_pure_kernel identical_posterior
assert_pure_kernel identical_information
assert_pure_kernel identical_deficit
assert_pure_kernel identical_mapDecoder_error
assert_pure_kernel identical_mapDecoder_success_isGreatest
assert_pure_kernel identical_weightedSuccess_le
assert_pure_kernel nearlyDeterministic_identical_control
assert_pure_kernel nearlyDeterministic_identical_tendsto
assert_pure_kernel quadratic_lt_negMulLog
assert_pure_kernel maxLabel_error_lt_entropy
assert_pure_kernel mapDecoder_error_lt_deficit
assert_pure_kernel mapDecoder_error_eq_deficit_iff
assert_pure_kernel noisyBinary_error_lt_deficit
assert_pure_kernel halfZX_error_lt_deficit
assert_pure_kernel decodingError_maxPosterior
assert_pure_kernel halfZX_posterior
assert_pure_kernel halfZX_decoding_tie_independent
#print axioms mapDecoder_optimal
#print axioms mapDecoder_error_le_deficit
#print axioms mapPOVM_error_le_deficit
#print axioms weighted_pair_trace_bound
#print axioms fairBinary_helstrom_error
#print axioms halfZX_decoding_control
#print axioms noisyBinary_support
#print axioms noisyBinary_mapDecoder_error
#print axioms small_deficit_full_support
#print axioms mapDecoder_error_eq_zero_iff
#print axioms impossible_outcome_control
#print axioms inactive_decoding_control
#print axioms identical_mapDecoder_success_isGreatest
#print axioms identical_weightedSuccess_le
#print axioms nearlyDeterministic_identical_control
#print axioms mapDecoder_error_lt_deficit
#print axioms mapDecoder_error_eq_deficit_iff
#print axioms noisyBinary_error_lt_deficit
#print axioms halfZX_error_lt_deficit
#print axioms decodingError_maxPosterior
#print axioms halfZX_decoding_tie_independent

end PhysProof.QuantumDarwinism.FiniteQuantumPOVMDecoding
