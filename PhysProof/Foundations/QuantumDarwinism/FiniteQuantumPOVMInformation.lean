/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcastPointerAlgebra

/- @dashboard
id: finite_quantum_povm_information
label: Actual finite POVM information
phase: 6
difficulty: hard
blocks:
blockedBy: spectrum_broadcast_pointer_algebra
desc: Actual finite measurements obey the Holevo bound and an active-support saturation criterion.
relevance: Connects general finite POVM readout to the earned fixed-pointer cq SBS criterion.
integrity: 100
findings: 0
contagion: 0
---
An explicit isometric dilation, purification entropy identity and proved strong
subadditivity earn the actual Born-information bound without generic DPI.
Singular states, inactive labels and nonprojective measurements are included.
Original opaque Quantum Darwinism interfaces and axioms remain unchanged.
-/

/-!
# Actual information from finite POVMs

An explicit square-root dilation and proved strong subadditivity earn the
ensemble measurement bound. Rectangular entropy invariance is established
through a purification with an unchanged opposite marginal. Entropies use natural
logarithms. Full prior-information saturation is an existence criterion for a
suitable finite POVM, not a claim about every measurement. This is a finite
ensemble theorem, not a general CPTP data-processing or optimizer theorem.
-/

set_option autoImplicit false
noncomputable section
open scoped BigOperators RealInnerProductSpace Matrix ComplexOrder MatrixOrder Kronecker

namespace PhysProof.QuantumDarwinism.FiniteQuantumPOVMInformation
open FiniteQuantumHolevoSaturation SpectrumBroadcastQuantumCriterion
open SpectrumBroadcastQuantumApproximation SpectrumBroadcastInformationLoss
open FiniteQuantumRecordNondisturbance FiniteQuantumPerfectRecords
open SpectrumBroadcastDiagonalCriterion
  (totalCorrelation FixedPointerSBS3 fairWeights fairWeights_apply)

variable {ι d e X : Type*} [Fintype ι] [DecidableEq ι]
  [Fintype d] [DecidableEq d] [Fintype e] [DecidableEq e]
  [Fintype X] [DecidableEq X]

/-- An actual density matrix embedded by an earned rectangular isometry. -/
def embedState (V : Matrix e d ℂ) (hV : V.conjTranspose * V = 1)
    (ρ : MState d) : MState e where
  M := ρ.M.conj V
  nonneg := ρ.M.conj_nonneg V ρ.nonneg
  tr := by
    rw [HermitianMat.trace_eq_one_iff,HermitianMat.conj_apply_mat,
      Matrix.trace_mul_cycle,hV,Matrix.one_mul]
    exact ρ.tr'

theorem embedState_matrix (V : Matrix e d ℂ) (hV : V.conjTranspose * V = 1)
    (ρ : MState d) : (embedState V hV ρ).m = V * ρ.m * V.conjTranspose := rfl

omit [DecidableEq d] [DecidableEq e] in
/-- Regard the amplitudes of an actual bipartite ket as a rectangular matrix. -/
def ketMatrix (ψ : Ket (d × e)) : Matrix d e ℂ := fun i j => ψ.vec (i,j)

/-- Definitional matrix identity: `ketMatrix` only rearranges the ket amplitudes.
The entropy argument below additionally earns normalization and both lifted marginals. -/
theorem pure_traceRight_matrix (ψ : Ket (d × e)) :
    (MState.pure ψ).traceRight.m = ketMatrix ψ * (ketMatrix ψ).conjTranspose := rfl

theorem pure_traceLeft_matrix (ψ : Ket (d × e)) :
    (MState.pure ψ).traceLeft.m = ((ketMatrix ψ).conjTranspose * ketMatrix ψ).transpose := by
  ext i j
  change (∑ a, ψ (a,i) * (starRingEnd ℂ) (ψ (a,j))) =
    ∑ a, (starRingEnd ℂ) (ψ (a,j)) * ψ (a,i)
  apply Finset.sum_congr rfl
  intro a _
  exact mul_comm _ _

omit [DecidableEq e] in
/-- Lift only the physical half of the actual spectral purification. -/
def embeddedPurification (V : Matrix e d ℂ) (hV : V.conjTranspose * V = 1)
    (ρ : MState d) : Ket (e × d) where
  vec z := ∑ a, V z.1 a * ρ.purify (a,z.2)
  normalized' := by
    letI : DecidableEq e := Classical.decEq e
    have hn (r : d) : (∑ b, ‖∑ a, V b a * ρ.purify (a,r)‖^2) =
        ∑ a, ‖ρ.purify (a,r)‖^2 := by
      have h := congrArg (fun t : ℝ => t^2) (Matrix.isometry_preserves_norm V hV
        (WithLp.toLp 2 (fun a => ρ.purify (a,r))))
      dsimp only at h
      rw [EuclideanSpace.norm_sq_eq,EuclideanSpace.norm_sq_eq] at h
      exact h
    rw [Fintype.sum_prod_type,Finset.sum_comm]
    simp_rw [hn]
    rw [Finset.sum_comm]
    exact purify_norm ρ

omit [DecidableEq e] in
theorem embeddedPurification_matrix (V : Matrix e d ℂ)
    (hV : V.conjTranspose * V = 1) (ρ : MState d) :
    ketMatrix (embeddedPurification V hV ρ) = V * ketMatrix ρ.purify := rfl

/-- The physical marginal is exactly the embedded density matrix. -/
theorem embeddedPurification_physical (V : Matrix e d ℂ)
    (hV : V.conjTranspose * V = 1) (ρ : MState d) :
    (MState.pure (embeddedPurification V hV ρ)).traceRight = embedState V hV ρ := by
  apply MState.ext_m
  rw [pure_traceRight_matrix,embeddedPurification_matrix,Matrix.conjTranspose_mul,
    embedState_matrix]
  have hp : ketMatrix ρ.purify * (ketMatrix ρ.purify).conjTranspose = ρ.m := by
    rw [← pure_traceRight_matrix,MState.purify_spec]
  calc
    _ = V * (ketMatrix ρ.purify * (ketMatrix ρ.purify).conjTranspose) *
        V.conjTranspose := by simp only [Matrix.mul_assoc]
    _ = _ := by rw [hp]

/-- Isometry leaves the opposite marginal exactly unchanged, including its zero eigenvalues. -/
theorem embeddedPurification_opposite (V : Matrix e d ℂ)
    (hV : V.conjTranspose * V = 1) (ρ : MState d) :
    (MState.pure (embeddedPurification V hV ρ)).traceLeft =
      (MState.pure ρ.purify).traceLeft := by
  apply MState.ext_m
  rw [pure_traceLeft_matrix,pure_traceLeft_matrix,embeddedPurification_matrix,
    Matrix.conjTranspose_mul]
  congr 1
  calc
    _ = (ketMatrix ρ.purify).conjTranspose * (V.conjTranspose * V) *
        ketMatrix ρ.purify := by simp only [Matrix.mul_assoc]
    _ = _ := by rw [hV,Matrix.mul_one]

/-- Rectangular isometry preserves entropy by the two actual purification marginals. -/
theorem embedState_entropy (V : Matrix e d ℂ) (hV : V.conjTranspose * V = 1)
    (ρ : MState d) : Sᵥₙ (embedState V hV ρ) = Sᵥₙ ρ := by
  rw [← embeddedPurification_physical V hV ρ,← Sᵥₙ_of_partial_eq,
    embeddedPurification_opposite,Sᵥₙ_of_partial_eq,MState.purify_spec]

/-- The embedding acts linearly on the actual weighted mean. -/
theorem ensembleMean_embed (p : ProbDistribution ι) (ρ : ι → MState d)
    (V : Matrix e d ℂ) (hV : V.conjTranspose * V = 1) :
    ensembleMean p (fun i => embedState V hV (ρ i)) = embedState V hV (ensembleMean p ρ) := by
  apply MState.ext_m
  ext a b
  rw [ensembleMean_apply,embedState_matrix]
  simp only [embedState_matrix,Matrix.mul_apply,ensembleMean_apply,Finset.mul_sum,
    Finset.sum_mul]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro x _
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro y _
  apply Finset.sum_congr rfl
  intro i _
  ring

/-- Actual Holevo information is unchanged by the proved isometric ensemble embedding. -/
theorem holevoInformation_embed (p : ProbDistribution ι) (ρ : ι → MState d)
    (V : Matrix e d ℂ) (hV : V.conjTranspose * V = 1) :
    holevoInformation p (fun i => embedState V hV (ρ i)) = holevoInformation p ρ := by
  simp only [holevoInformation,ensembleMean_embed,embedState_entropy]

/-- The actual square root of a POVM effect. -/
def effectRoot (Λ : POVM X d) (x : X) : Matrix d d ℂ :=
  (Λ.mats x ^ (1/2 : ℝ)).mat

omit [DecidableEq X] in
theorem effectRoot_selfadjoint (Λ : POVM X d) (x : X) :
    (effectRoot Λ x).conjTranspose = effectRoot Λ x :=
  HermitianMat.conjTranspose_mat _

omit [DecidableEq X] in
theorem effectRoot_square (Λ : POVM X d) (x : X) :
    (effectRoot Λ x).conjTranspose * effectRoot Λ x = (Λ.mats x).mat := by
  rw [effectRoot_selfadjoint]
  exact HermitianMat.pow_half_mul (Λ.nonneg x)

/-- Keep one outcome and copy it into the discarded register to remove outcome coherence. -/
def povmDilation (Λ : POVM X d) : Matrix (X × (d × X)) d ℂ :=
  fun z a => if z.2.2 = z.1 then effectRoot Λ z.1 z.2.1 a else 0

theorem povmDilation_isometry (Λ : POVM X d) :
    (povmDilation Λ).conjTranspose * povmDilation Λ = 1 := by
  have h : (povmDilation Λ).conjTranspose * povmDilation Λ =
      ∑ x, (effectRoot Λ x).conjTranspose * effectRoot Λ x := by
    ext a b
    simp [Matrix.mul_apply,Matrix.conjTranspose_apply,povmDilation,
      Fintype.sum_prod_type,Matrix.sum_apply]
  rw [h]
  simp_rw [effectRoot_square]
  rw [← HermitianMat.mat_finset_sum,Λ.normalized]
  rfl

/-- The real probability of a label and actual POVM outcome, with zero priors permitted. -/
def bornJoint (p : ProbDistribution ι) (ρ : ι → MState d) (Λ : POVM X d) :
    ProbDistribution (ι × X) :=
  .mk' (fun z => (p z.1 : ℝ) * (Λ.measure (ρ z.1) z.2 : ℝ))
    (fun z => mul_nonneg (p z.1).2.1 (Λ.measure (ρ z.1) z.2).2.1)
    (by
      rw [Fintype.sum_prod_type]
      simp_rw [← Finset.mul_sum,(Λ.measure _).normalized,mul_one]
      exact p.normalized)

omit [DecidableEq ι] [DecidableEq X] in
theorem bornJoint_apply (p : ProbDistribution ι) (ρ : ι → MState d) (Λ : POVM X d)
    (i : ι) (x : X) : (bornJoint p ρ Λ (i,x) : ℝ) =
      (p i : ℝ) * (Λ.measure (ρ i) x : ℝ) := rfl

/-- The actual outcome state of the ensemble, retaining the initial classical label. -/
def readoutState (p : ProbDistribution ι) (ρ : ι → MState d) (Λ : POVM X d) :
    MState (ι × X) := cqState p (fun i => MState.ofClassical (Λ.measure (ρ i)))

theorem readoutState_classical (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) : readoutState p ρ Λ = MState.ofClassical (bornJoint p ρ Λ) := by
  apply MState.ext_m
  ext ⟨i,x⟩ ⟨j,y⟩
  rw [readoutState,quantum_cq_blocks]
  simp only [SpectrumBroadcastIndependenceBoundary.classical_apply]
  by_cases hij : i=j
  · subst j
    by_cases hxy : x=y
    · subst y
      simp only [ite_true]
      change (p i : ℂ) * (Λ.measure (ρ i) x : ℂ) =
        ((p i : ℝ) * (Λ.measure (ρ i) x : ℝ) : ℝ)
      norm_cast
    · simp [hxy]
  · simp [hij]

/-- Information actually present in the Born joint law; natural logarithms. -/
def measuredInformation (p : ProbDistribution ι) (ρ : ι → MState d) (Λ : POVM X d) : ℝ :=
  qMutualInfo (readoutState p ρ Λ)

/-- The actual isometric quantum extension of a finite POVM. -/
def povmEmbedded (Λ : POVM X d) (ρ : MState d) : MState (X × (d × X)) :=
  embedState (povmDilation Λ) (povmDilation_isometry Λ) ρ

theorem povmEmbedded_apply (Λ : POVM X d) (ρ : MState d)
    (x y z w : X) (b c : d) :
    (povmEmbedded Λ ρ).m (x,b,z) (y,c,w) =
      if z=x ∧ w=y then
        (effectRoot Λ x * ρ.m * (effectRoot Λ y).conjTranspose) b c else 0 := by
  change (embedState _ _ ρ).m _ _ = _
  rw [embedState_matrix]
  simp only [Matrix.mul_apply,Matrix.conjTranspose_apply,povmDilation]
  by_cases hz : z=x <;> by_cases hw : w=y <;>
    simp [hz,hw,Finset.sum_mul]

omit [DecidableEq X] in
theorem effectRoot_born_trace (Λ : POVM X d) (ρ : MState d) (x : X) :
    (effectRoot Λ x * ρ.m * (effectRoot Λ x).conjTranspose).trace =
      (Λ.measure ρ x : ℂ) := by
  rw [Matrix.trace_mul_cycle,effectRoot_square]
  exact (HermitianMat.inner_eq_trace_rc (Λ.mats x) ρ.M).symm

/-- Discarding the quantum remnant and copied outcome gives the actual diagonal Born state. -/
theorem povmEmbedded_retained (Λ : POVM X d) (ρ : MState d) :
    (povmEmbedded Λ ρ).traceRight = MState.ofClassical (Λ.measure ρ) := by
  apply MState.ext_m
  ext x y
  change (∑ q : d × X, (povmEmbedded Λ ρ).m (x,q) (y,q)) = _
  rw [Fintype.sum_prod_type]
  simp_rw [povmEmbedded_apply]
  rw [SpectrumBroadcastIndependenceBoundary.classical_apply]
  by_cases hxy : x=y
  · subst y
    simp only [and_self,Finset.sum_ite_eq',Finset.mem_univ,ite_true]
    exact effectRoot_born_trace Λ ρ x
  · have hz (z : X) : ¬ (z=x ∧ z=y) := by rintro ⟨rfl,rfl⟩; exact hxy rfl
    simp [hxy,hz]

/-- The finite POVM Holevo bound, earned from an explicit dilation and proved SSA. -/
theorem measuredInformation_le_holevo (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) : measuredInformation p ρ Λ ≤ holevoInformation p ρ := by
  have h := qMutualInfo_strong_subadditivity (cqState p (fun i => povmEmbedded Λ (ρ i)))
  rw [cq_first_fragment] at h
  simp_rw [povmEmbedded_retained] at h
  rw [cq_mutualInfo_eq_holevo] at h
  change measuredInformation p ρ Λ ≤ holevoInformation p (fun i =>
    embedState (povmDilation Λ) (povmDilation_isometry Λ) (ρ i)) at h
  rwa [holevoInformation_embed] at h

theorem measuredInformation_bounds (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) :
    0 ≤ measuredInformation p ρ Λ ∧ measuredInformation p ρ Λ ≤ holevoInformation p ρ ∧
      holevoInformation p ρ ≤ Hₛ p := by
  refine ⟨mutualInfo_nonneg _,measuredInformation_le_holevo p ρ Λ,?_⟩
  rw [← cq_mutualInfo_eq_holevo]
  exact cq_mutualInfo_le_pointerEntropy p ρ

omit [DecidableEq X] in
theorem bornJoint_first_marginal (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) : SpectrumBroadcastIndependenceBoundary.push (bornJoint p ρ Λ) Prod.fst = p := by
  classical
  apply SpectrumBroadcastDiagonalCriterion.classical_injective
  rw [← SpectrumBroadcastIndependenceBoundary.classical_traceRight,← readoutState_classical]
  exact cq_pointer_marginal p _

omit [DecidableEq X] in
theorem measure_apply_trace (Λ : POVM X d) (ρ : MState d) (x : X) :
    (Λ.measure ρ x : ℂ) = ((Λ.mats x).mat * ρ.m).trace :=
  HermitianMat.inner_eq_trace_rc (Λ.mats x) ρ.M

theorem ensembleMean_matrix (p : ProbDistribution ι) (ρ : ι → MState d) :
    (ensembleMean p ρ).m = ∑ i, (p i : ℂ) • (ρ i).m := by
  ext a b
  simp only [ensembleMean_apply,Matrix.sum_apply,Matrix.smul_apply,smul_eq_mul]

omit [DecidableEq X] in
theorem measure_mean_apply (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) (x : X) :
    (Λ.measure (ensembleMean p ρ) x : ℝ) = ∑ i, (p i : ℝ)*(Λ.measure (ρ i) x : ℝ) := by
  apply Complex.ofReal_injective
  simp only [Complex.ofReal_sum,Complex.ofReal_mul,measure_apply_trace,
    ensembleMean_matrix,Matrix.mul_sum,Matrix.mul_smul,Matrix.trace_sum,Matrix.trace_smul,
    smul_eq_mul]

theorem bornJoint_second_marginal (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) : SpectrumBroadcastIndependenceBoundary.push (bornJoint p ρ Λ) Prod.snd =
      Λ.measure (ensembleMean p ρ) := by
  apply ProbDistribution.ext
  intro x
  apply Subtype.ext
  rw [measure_mean_apply]
  simp [SpectrumBroadcastIndependenceBoundary.push_apply,Fintype.sum_prod_type,bornJoint_apply]

/-- The quantum readout information is exactly the Shannon information of the Born joint law. -/
theorem measuredInformation_shannon (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM X d) : measuredInformation p ρ Λ =
      Hₛ p + Hₛ (Λ.measure (ensembleMean p ρ)) - Hₛ (bornJoint p ρ Λ) := by
  rw [measuredInformation,readoutState_classical,qMutualInfo,
    SpectrumBroadcastIndependenceBoundary.classical_traceLeft,
    SpectrumBroadcastIndependenceBoundary.classical_traceRight,
    bornJoint_first_marginal,bornJoint_second_marginal]
  simp only [Sᵥₙ_ofClassical]
  ring

/-- Full-prior information from any specified finite POVM forces active support orthogonality. -/
theorem measuredInformation_saturation_orthogonal (p : ProbDistribution ι)
    (ρ : ι → MState d) (Λ : POVM X d) (h : measuredInformation p ρ Λ = Hₛ p) :
    ∀ i j, i ≠ j → p i ≠ 0 → p j ≠ 0 → (ρ i).m * (ρ j).m = 0 := by
  apply (cq_mutualInfo_eq_pointerEntropy_iff p ρ).mp
  rw [cq_mutualInfo_eq_holevo]
  have hb := measuredInformation_bounds p ρ Λ
  exact le_antisymm hb.2.2 (h ▸ hb.2.1)

/-- The generic coordinate density, allowing any finite label type. -/
def coordinateRecord (i : ι) : MState ι :=
  MState.ofClassical (ProbDistribution.constant i)

theorem coordinateRecord_orthogonal (i j : ι) (hij : i ≠ j) :
    (coordinateRecord i).m * (coordinateRecord j).m = 0 := by
  ext a b
  simp only [Matrix.mul_apply, Matrix.zero_apply, coordinateRecord,
    SpectrumBroadcastIndependenceBoundary.classical_apply]
  apply Finset.sum_eq_zero
  intro k _
  by_cases hak : a = k
  · subst k
    by_cases hab : a = b
    · subst b
      by_cases hia : i = a
      · subst a
        simp [ProbDistribution.constant,Ne.symm hij]
      · simp [ProbDistribution.constant,hia]
    · simp [hab]
  · simp [hak]

/-- An actual perfect record POVM has deterministic Born law on every active label. -/
theorem perfect_readout_state (p : ProbDistribution ι) (ρ : ι → MState d)
    (Λ : POVM ι d) (h : weightedSuccess p ρ Λ = 1) :
    readoutState p ρ Λ = cqState p coordinateRecord := by
  apply MState.ext_m
  ext ⟨i,x⟩ ⟨j,y⟩
  rw [readoutState,quantum_cq_blocks,quantum_cq_blocks]
  by_cases hij : i=j
  · subst j
    simp only [ite_true]
    by_cases hi : p i = 0
    · simp [hi]
    · have hone : Λ.measure (ρ i) i = 1 :=
        Subtype.ext ((weightedSuccess_eq_one_iff p ρ Λ).mp h i hi)
      rw [ProbDistribution.constant_of_exists_one hone]
      rfl
  · simp [hij]

/-- Existence, rather than an arbitrary fixed measurement, is the perfect-information criterion. -/
theorem exists_saturating_povm_iff (p : ProbDistribution ι) (ρ : ι → MState d) :
    (∃ Λ : POVM ι d, measuredInformation p ρ Λ = Hₛ p) ↔
      ∀ i j, i ≠ j → p i ≠ 0 → p j ≠ 0 → (ρ i).m * (ρ j).m = 0 := by
  constructor
  · rintro ⟨Λ,hΛ⟩
    exact measuredInformation_saturation_orthogonal p ρ Λ hΛ
  · intro ho
    obtain ⟨Λ,hΛ⟩ := (weighted_perfect_readout_iff p ρ).mpr ho
    refine ⟨Λ,?_⟩
    rw [measuredInformation,perfect_readout_state p ρ Λ hΛ]
    apply (cq_mutualInfo_eq_pointerEntropy_iff p coordinateRecord).mpr
    intro i j hij _ _
    exact coordinateRecord_orthogonal i j hij

@[simp]
private theorem coordinateRecord_apply (i a b : d) :
    (coordinateRecord i).m a b = if a = b then if i = a then 1 else 0 else 0 := by
  rw [coordinateRecord, SpectrumBroadcastIndependenceBoundary.classical_apply]
  split_ifs <;> simp_all [ProbDistribution.constant]

/-- The ordinary coordinate measurement on any finite-dimensional space. -/
def coordinatePOVM : POVM d d where
  mats i := (coordinateRecord i).M
  nonneg i := (coordinateRecord i).nonneg
  normalized := by
    apply HermitianMat.ext
    rw [HermitianMat.mat_finset_sum]
    ext a b
    simp [Matrix.sum_apply,Matrix.one_apply,apply_ite,eq_comm]

theorem coordinatePOVM_measure (p : ProbDistribution d) :
    coordinatePOVM.measure (MState.ofClassical p) = p := by
  apply ProbDistribution.ext
  intro i
  apply Subtype.ext
  apply Complex.ofReal_injective
  rw [measure_apply_trace]
  simp [coordinatePOVM,Matrix.trace,Matrix.mul_apply,
    SpectrumBroadcastIndependenceBoundary.classical_apply,
    apply_ite,eq_comm]

/-- A one-outcome measurement carries no label information, even for perfect records. -/
def uninformativePOVM : POVM (Fin 1) d where
  mats _ := 1
  nonneg _ := zero_le_one
  normalized := by simp

theorem uninformative_information (p : ProbDistribution ι) (ρ : ι → MState d) :
    measuredInformation p ρ uninformativePOVM = 0 := by
  have he : ∀ i, uninformativePOVM.measure (ρ i) =
      ProbDistribution.constant (0 : Fin 1) := by
    intro i
    apply ProbDistribution.constant_of_exists_one
    apply Subtype.ext
    simpa using (uninformativePOVM.measure (ρ i)).normalized
  unfold measuredInformation readoutState
  simp_rw [he]
  exact identical_records_information _ _

/-- The actual three-label mixed records admit a measurement attaining log three. -/
theorem three_mixed_measurement_control :
    (∃ Λ : POVM (Fin 3) (Fin 3 × Fin 2),
      measuredInformation ProbDistribution.uniform blockRecord Λ = Real.log 3) ∧
    (∀ i, (blockRecord i).m * (blockRecord i).m ≠ (blockRecord i).m) := by
  refine ⟨?_,blockRecord_mixed⟩
  have h := (exists_saturating_povm_iff ProbDistribution.uniform blockRecord).mpr
    (fun i j hij _ _ => blockRecord_orthogonal i j hij)
  simpa only [Hₛ_uniform,Finset.card_univ,Fintype.card_fin,Nat.cast_ofNat] using h

/-- Orthogonality guarantees existence, but does not make every measurement informative. -/
theorem uninformative_orthogonal_control :
    measuredInformation (ProbDistribution.uniform : ProbDistribution (Fin 3))
      blockRecord uninformativePOVM = 0 ∧
    0 < Hₛ (ProbDistribution.uniform : ProbDistribution (Fin 3)) := by
  refine ⟨uninformative_information _ _,?_⟩
  simp only [Hₛ_uniform,Finset.card_univ,Fintype.card_fin]
  exact Real.log_pos (by norm_num)

/-- Local POVMs characterize actual cq SBS, with full correlation retained. -/
theorem quantum_sbs_iff_local_povm
    {a b c : Type*} [Fintype a] [DecidableEq a] [Fintype b] [DecidableEq b]
    [Fintype c] [DecidableEq c] (p : ProbDistribution ι) (τ : ι → MState (a × (b × c))) :
    FixedPointerSBS3 p (cqState p τ) ↔
      ((∃ Λ : POVM ι a, measuredInformation p (fun i => (τ i).traceRight) Λ = Hₛ p) ∧
       (∃ Λ : POVM ι b, measuredInformation p (fun i => (τ i).traceLeft.traceRight) Λ = Hₛ p) ∧
       (∃ Λ : POVM ι c, measuredInformation p (fun i => (τ i).traceLeft.traceLeft) Λ = Hₛ p)) ∧
      quantumConditionalCorrelation p τ = 0 := by
  rw [quantum_sbs_iff_local_saturation]
  simp only [LocalInformationSaturation,cq_mutualInfo_eq_pointerEntropy_iff,
    exists_saturating_povm_iff]

/-- Randomly choose the Z or X coordinate readout, retaining both setting and outcome. -/
def halfZX : POVM (Fin 2 × Fin 2) (Fin 2) where
  mats q := (1/2 : ℝ) • (if q.1 = 0 then (coordinateRecord q.2).M
    else ((coordinateRecord q.2).U_conj Qubit.H).M)
  nonneg q := by
    apply smul_nonneg (by norm_num)
    split_ifs
    · exact (coordinateRecord q.2).nonneg
    · exact ((coordinateRecord q.2).U_conj Qubit.H).nonneg
  normalized := by
    have hz : ∑ i : Fin 2, (coordinateRecord i).M = 1 := coordinatePOVM.normalized
    have hx : ∑ i : Fin 2, ((coordinateRecord i).U_conj Qubit.H).M = 1 := by
      change (∑ i, HermitianMat.conj Qubit.H.val (coordinateRecord i).M) = 1
      rw [← map_sum,hz,HermitianMat.conj_one_unitary]
    rw [Fintype.sum_prod_type]
    simp only [Fin.sum_univ_two,Fin.isValue,ite_true,show (1:Fin 2)≠0 by decide,ite_false]
    rw [← smul_add,← smul_add]
    rw [show (coordinateRecord (0:Fin 2)).M+(coordinateRecord (1:Fin 2)).M=1 by
      simpa only [Fin.sum_univ_two] using hz]
    rw [show ((coordinateRecord (0:Fin 2)).U_conj Qubit.H).M+
      ((coordinateRecord (1:Fin 2)).U_conj Qubit.H).M=1 by
      simpa only [Fin.sum_univ_two] using hx]
    rw [← add_smul]
    norm_num

theorem coordinateRecord_pauli (i : Fin 2) :
    (coordinateRecord i).m = (1/2 : ℂ) •
      (1 + (if i = 0 then 1 else -1 : ℂ) • Qubit.Z.val) := by
  ext a b
  fin_cases i <;> fin_cases a <;> fin_cases b <;>
    norm_num [Matrix.smul_apply,Matrix.add_apply,Matrix.one_apply,Qubit.Z]

theorem rotated_coordinateRecord_pauli (i : Fin 2) :
    ((coordinateRecord i).U_conj Qubit.H).m = (1/2 : ℂ) •
      (1 + (if i = 0 then 1 else -1 : ℂ) • Qubit.X.val) := by
  change Unitary.conjStarAlgAut ℂ (Matrix (Fin 2) (Fin 2) ℂ) Qubit.H
    (coordinateRecord i).m = _
  rw [coordinateRecord_pauli,map_smul,map_add,map_one,map_smul]
  congr 3
  exact SpectrumBroadcastPointerAlgebra.hadamard_pauli.1

theorem halfZX_effect (a i : Fin 2) :
    (halfZX.mats (a,i)).mat = (1/4 : ℂ) •
      (1 + (if i = 0 then 1 else -1 : ℂ) •
        (if a = 0 then Qubit.Z.val else Qubit.X.val)) := by
  change ((1/2 : ℝ) • (if a=0 then (coordinateRecord i).M
    else ((coordinateRecord i).U_conj Qubit.H).M)).mat = _
  by_cases ha : a=0
  · simp only [ha,ite_true]
    change (1/2 : ℝ) • (coordinateRecord i).m = _
    rw [coordinateRecord_pauli]
    ext x y
    simp only [Matrix.smul_apply,smul_eq_mul,Complex.real_smul]
    push_cast
    ring
  · simp only [ha,ite_false]
    change (1/2 : ℝ) • ((coordinateRecord i).U_conj Qubit.H).m = _
    rw [rotated_coordinateRecord_pauli]
    ext x y
    simp only [Matrix.smul_apply,smul_eq_mul,Complex.real_smul]
    push_cast
    ring

theorem halfZX_born (s a i : Fin 2) :
    (halfZX.measure (coordinateRecord s) (a,i) : ℝ) =
      if a=0 then (if i=s then 1/2 else 0) else 1/4 := by
  apply Complex.ofReal_injective
  rw [measure_apply_trace,halfZX_effect,coordinateRecord_pauli]
  fin_cases s <;> fin_cases a <;> fin_cases i <;>
    norm_num [Matrix.trace,Matrix.mul_apply,Fin.sum_univ_two,Matrix.smul_apply,
      Matrix.add_apply,Matrix.one_apply,Qubit.Z,Qubit.X]

/-- This POVM is neither projective nor pairwise commuting. -/
theorem halfZX_operator_control :
    (halfZX.mats (0,0)).mat * (halfZX.mats (0,0)).mat ≠ (halfZX.mats (0,0)).mat ∧
    (halfZX.mats (0,0)).mat * (halfZX.mats (1,0)).mat ≠
      (halfZX.mats (1,0)).mat * (halfZX.mats (0,0)).mat := by
  constructor
  · intro h
    simp only [halfZX_effect] at h
    have he := congrArg (fun M : Matrix (Fin 2) (Fin 2) ℂ => M 0 0) h
    norm_num [Matrix.mul_apply,Fin.sum_univ_two,Matrix.smul_apply,
      Matrix.add_apply,Matrix.one_apply,Qubit.Z] at he
  · intro h
    have he := congrArg (fun M : Matrix (Fin 2) (Fin 2) ℂ => M 0 1) h
    norm_num [halfZX_effect,Matrix.mul_apply,Fin.sum_univ_two,Matrix.smul_apply,
      Matrix.add_apply,Matrix.one_apply,Qubit.Z,Qubit.X] at he

theorem halfZX_outcome_apply (a i : Fin 2) :
    (halfZX.measure (ensembleMean fairWeights coordinateRecord) (a,i) : ℝ) = 1/4 := by
  rw [measure_mean_apply]
  simp only [Fin.sum_univ_two,fairWeights_apply,halfZX_born]
  fin_cases a <;> fin_cases i <;> norm_num

/-- Exact natural-log information of the nonprojective four-outcome measurement. -/
theorem halfZX_information_control :
    measuredInformation fairWeights coordinateRecord halfZX = Real.log 2 / 2 ∧
    holevoInformation fairWeights coordinateRecord = Real.log 2 ∧
    Hₛ fairWeights = Real.log 2 := by
  have hH : Hₛ fairWeights = Real.log 2 := by simp [fairWeights,Hₛ_uniform]
  have hχ : holevoInformation fairWeights coordinateRecord = Real.log 2 := by
    rw [← cq_mutualInfo_eq_holevo,← hH]
    apply (cq_mutualInfo_eq_pointerEntropy_iff _ _).mpr
    intro i j hij _ _
    exact coordinateRecord_orthogonal i j hij
  refine ⟨?_,hχ,hH⟩
  rw [measuredInformation_shannon,hH]
  have l4 : Real.log (1/4) = -2*Real.log 2 := by
    rw [show (1/4:ℝ)=(2^2)⁻¹ by norm_num,Real.log_inv,Real.log_pow]
    ring
  have l8 : Real.log (1/8) = -3*Real.log 2 := by
    rw [show (1/8:ℝ)=(2^3)⁻¹ by norm_num,Real.log_inv,Real.log_pow]
    ring
  simp only [Hₛ,H₁,ProbDistribution.prob,Real.negMulLog,Fintype.sum_prod_type,
    Fin.sum_univ_two,halfZX_outcome_apply,bornJoint_apply,fairWeights_apply,halfZX_born]
  norm_num [l4,l8]
  ring

/-- A genuinely overlapping classical record family. -/
def noisyRecords (i : Fin 2) : MState (Fin 2) :=
  MState.ofClassical (ProbDistribution.coin
    (if i=0 then ⟨3/4,by constructor <;> norm_num⟩ else ⟨1/4,by constructor <;> norm_num⟩))

@[simp]
private theorem noisyRecords_apply (i a b : Fin 2) :
    (noisyRecords i).m a b =
      if a = b then (if a = 0 then (if i = 0 then 3/4 else 1/4)
        else 1 - (if i = 0 then 3/4 else 1/4)) else 0 := by
  rw [noisyRecords, SpectrumBroadcastIndependenceBoundary.classical_apply]
  fin_cases i <;> fin_cases a <;> fin_cases b <;> norm_num [ProbDistribution.coin]

theorem noisy_readout_identity :
    readoutState fairWeights noisyRecords coordinatePOVM = cqState fairWeights noisyRecords := by
  unfold readoutState noisyRecords
  simp_rw [coordinatePOVM_measure]

/-- Attaining the Holevo value need not recover the full prior information. -/
theorem noisy_information_control :
    measuredInformation fairWeights noisyRecords coordinatePOVM =
      holevoInformation fairWeights noisyRecords ∧
    holevoInformation fairWeights noisyRecords < Hₛ fairWeights ∧
    (noisyRecords 0).m * (noisyRecords 1).m ≠ 0 := by
  have hn : (noisyRecords 0).m * (noisyRecords 1).m ≠ 0 := by
    intro h
    have he := congrArg (fun M : Matrix (Fin 2) (Fin 2) ℂ => M 0 0) h
    norm_num [Matrix.mul_apply,Fin.sum_univ_two] at he
  refine ⟨?_,?_,hn⟩
  · rw [measuredInformation,noisy_readout_identity,cq_mutualInfo_eq_holevo]
  · rw [← cq_mutualInfo_eq_holevo]
    apply lt_of_le_of_ne (cq_mutualInfo_le_pointerEntropy _ _)
    intro he
    have ho := (cq_mutualInfo_eq_pointerEntropy_iff _ _).mp he
    apply hn (ho 0 1 (by decide) ?_ ?_)
    · intro hz
      have hh := fairWeights_apply 0
      rw [hz] at hh
      norm_num at hh
    · intro hz
      have hh := fairWeights_apply 1
      rw [hz] at hh
      norm_num at hh

/-- The noisy records commute, but still carry positive information. -/
theorem noisy_positive_commuting_control :
    0 < measuredInformation fairWeights noisyRecords coordinatePOVM ∧
    (noisyRecords 0).m * (noisyRecords 1).m =
      (noisyRecords 1).m * (noisyRecords 0).m := by
  constructor
  · rw [measuredInformation,noisy_readout_identity]
    apply lt_of_le_of_ne (mutualInfo_nonneg _)
    intro hz
    have hp (i : Fin 2) : fairWeights i ≠ 0 := by
      intro he
      have hh := fairWeights_apply i
      rw [he] at hh
      norm_num at hh
    have he : noisyRecords 0 = noisyRecords 1 :=
      (cq_mutualInfo_zero_active fairWeights noisyRecords hz.symm 0 (hp 0)).trans
        (cq_mutualInfo_zero_active fairWeights noisyRecords hz.symm 1 (hp 1)).symm
    have hentry := congrArg (fun ρ : MState (Fin 2) => ρ.m 0 0) he
    norm_num at hentry
  · ext a b
    fin_cases a <;> fin_cases b <;>
      norm_num [Matrix.mul_apply,Fin.sum_univ_two]

/-- Every finite POVM has strictly incomplete information on this noncommuting mixed pair. -/
theorem noncommuting_povm_control (Λ : POVM X (Fin 2)) :
    let r : Prob := ⟨1/2,by constructor <;> norm_num⟩
    let ρ := ![FiniteQuantumRecordDiscrimination.zState r,
      FiniteQuantumRecordDiscrimination.xState r]
    measuredInformation fairWeights ρ Λ < Real.log 2 := by
  dsimp only
  apply lt_of_le_of_lt (measuredInformation_le_holevo _ _ Λ)
  rw [← cq_mutualInfo_eq_holevo]
  exact noncommuting_information_control.2.1

/-- Inactive overlapping states remain unrestricted by perfect information. -/
theorem inactive_povm_control :
    (∃ Λ : POVM (Fin 3) (Fin 2),
      measuredInformation inactivePrior inactiveRecords Λ = Hₛ inactivePrior) ∧
    inactivePrior 2 = 0 ∧ (inactiveRecords 0).m * (inactiveRecords 2).m ≠ 0 := by
  refine ⟨?_,inactive_saturation_control.2⟩
  apply (exists_saturating_povm_iff _ _).mpr
  exact (cq_mutualInfo_eq_pointerEntropy_iff _ _).mp inactive_saturation_control.1

/-- A deterministic prior carries zero information for every actual measurement. -/
theorem deterministic_prior_control (i : ι) (ρ : ι → MState d) (Λ : POVM X d) :
    measuredInformation (ProbDistribution.constant i) ρ Λ = 0 := by
  have h := measuredInformation_bounds (ProbDistribution.constant i) ρ Λ
  have hz : Hₛ (ProbDistribution.constant i) = 0 := Hₛ_constant_eq_zero
  exact le_antisymm (hz ▸ h.2.1.trans h.2.2) h.1

open SpectrumBroadcastIndependenceBoundary in
/-- Even actual perfect local POVMs do not replace full conditional independence. -/
theorem parity_local_povm_control :
    ((∃ Λ : POVM (Fin 2) (Fin 3),
      measuredInformation fairWeights (fun i => (conditionalState i).traceRight) Λ =
        Hₛ fairWeights) ∧
     (∃ Λ : POVM (Fin 2) (Fin 3),
      measuredInformation fairWeights (fun i => (conditionalState i).traceLeft.traceRight) Λ =
        Hₛ fairWeights) ∧
     (∃ Λ : POVM (Fin 2) (Fin 3),
      measuredInformation fairWeights (fun i => (conditionalState i).traceLeft.traceLeft) Λ =
        Hₛ fairWeights)) ∧
    0 < quantumConditionalCorrelation fairWeights conditionalState ∧
    ¬ FixedPointerSBS3 fairWeights (cqState fairWeights conditionalState) := by
  refine ⟨?_,parity_saturation_without_sbs.2.2.1,
    parity_saturation_without_sbs.2.2.2.2⟩
  have hs := parity_saturation_without_sbs.1
  simpa only [LocalInformationSaturation,cq_mutualInfo_eq_pointerEntropy_iff,
    exists_saturating_povm_iff] using hs

#check embedState_entropy
#check measuredInformation_le_holevo
#check quantum_sbs_iff_local_povm
assert_pure_kernel embedState
assert_pure_kernel embedState_matrix
assert_pure_kernel ketMatrix
assert_pure_kernel pure_traceRight_matrix
assert_pure_kernel pure_traceLeft_matrix
assert_pure_kernel embeddedPurification
assert_pure_kernel embeddedPurification_matrix
assert_pure_kernel embeddedPurification_physical
assert_pure_kernel embeddedPurification_opposite
assert_pure_kernel embedState_entropy
assert_pure_kernel ensembleMean_embed
assert_pure_kernel holevoInformation_embed
assert_pure_kernel effectRoot
assert_pure_kernel effectRoot_selfadjoint
assert_pure_kernel effectRoot_square
assert_pure_kernel povmDilation
assert_pure_kernel povmDilation_isometry
assert_pure_kernel bornJoint
assert_pure_kernel bornJoint_apply
assert_pure_kernel readoutState
assert_pure_kernel readoutState_classical
assert_pure_kernel measuredInformation
assert_pure_kernel povmEmbedded
assert_pure_kernel povmEmbedded_apply
assert_pure_kernel effectRoot_born_trace
assert_pure_kernel povmEmbedded_retained
assert_pure_kernel measuredInformation_le_holevo
assert_pure_kernel measuredInformation_bounds
assert_pure_kernel bornJoint_first_marginal
assert_pure_kernel measure_apply_trace
assert_pure_kernel ensembleMean_matrix
assert_pure_kernel measure_mean_apply
assert_pure_kernel bornJoint_second_marginal
assert_pure_kernel measuredInformation_shannon
assert_pure_kernel measuredInformation_saturation_orthogonal
assert_pure_kernel coordinateRecord
assert_pure_kernel coordinateRecord_orthogonal
assert_pure_kernel perfect_readout_state
assert_pure_kernel exists_saturating_povm_iff
assert_pure_kernel coordinatePOVM
assert_pure_kernel coordinatePOVM_measure
assert_pure_kernel uninformativePOVM
assert_pure_kernel uninformative_information
assert_pure_kernel three_mixed_measurement_control
assert_pure_kernel uninformative_orthogonal_control
assert_pure_kernel quantum_sbs_iff_local_povm
assert_pure_kernel halfZX
assert_pure_kernel coordinateRecord_pauli
assert_pure_kernel rotated_coordinateRecord_pauli
assert_pure_kernel halfZX_effect
assert_pure_kernel halfZX_born
assert_pure_kernel halfZX_operator_control
assert_pure_kernel halfZX_outcome_apply
assert_pure_kernel halfZX_information_control
assert_pure_kernel noisyRecords
assert_pure_kernel noisy_readout_identity
assert_pure_kernel noisy_information_control
assert_pure_kernel noisy_positive_commuting_control
assert_pure_kernel noncommuting_povm_control
assert_pure_kernel inactive_povm_control
assert_pure_kernel deterministic_prior_control
assert_pure_kernel parity_local_povm_control
#print axioms embedState_entropy
#print axioms povmDilation_isometry
#print axioms povmEmbedded_retained
#print axioms measuredInformation_le_holevo
#print axioms measuredInformation_shannon
#print axioms exists_saturating_povm_iff
#print axioms quantum_sbs_iff_local_povm
#print axioms halfZX_information_control
#print axioms halfZX_operator_control
#print axioms noisy_information_control
#print axioms noncommuting_povm_control
#print axioms inactive_povm_control
#print axioms deterministic_prior_control
#print axioms parity_local_povm_control

end PhysProof.QuantumDarwinism.FiniteQuantumPOVMInformation
