/- @dashboard
id: aharonov_bohm_phase_channel
label: Finite phase channels and accessible records
domain: quantum_info
phase: 10
difficulty: medium
blocks: aharonov_bohm_phase_channel_bridge
blockedBy: aharonov_bohm_visibility
desc: Constructs a finite random-phase CPTP channel and its coherent record dilation.
relevance: Equal reduced path densities imply equality for every path-only measurement.
ref: Schwindt, Kwiat and Englert, Quantitative wave-particle duality (1999)
url: https://arxiv.org/abs/quant-ph/9908072
-/
/- PLAIN
A washed-out fringe does not identify what happened to the record of the paths.
A finite mixture of phase shifts and a coherent path-record construction give
the same reduced path state. Access to joint path-record correlations can tell
specified joint constructions apart, even when their separate readings agree.
confidence: 90
breaks: A channel does not uniquely specify its environment or calibrate an apparatus.
-/
import PhysProof.Physics.Quantum.AharonovBohmVisibility
import PhysProof.Physics.Quantum.HOMMeasurementBridge

/-! # A finite random-phase channel and its record dilation

The phase law is specified, finite, nonnegative and normalized. Kraus operators
construct an actual completely positive trace-preserving map. A coherent record
isometry and a partial trace give the same map on every input density matrix.
This identifies all path-only readouts, not the environment or its dynamics.
The bridge compares explicitly constructed extensions under specified joint
record access. No detector losses, continuum dynamics or experimental error
bars are inferred from this ideal model.
-/

namespace PhysProof.AharonovBohmPhaseChannel

noncomputable section
open Matrix ComplexConjugate
open scoped BigOperators ComplexOrder RealInnerProductSpace
open AharonovBohmInterference AharonovBohmVisibility
set_option autoImplicit false

/-- A specified finite phase law; no law is inferred from a measured fringe. -/
structure PhaseLaw (κ : Type*) [Fintype κ] where
  weight : κ → ℝ
  angle : κ → ℝ
  nonneg : ∀ k, 0 ≤ weight k
  normalized : ∑ k, weight k = 1

variable {κ : Type*} [Fintype κ]

/-- The random phase multiplies the second path only. -/
def pathPhase (δ : ℝ) (i : Fin 2) : ℂ := if i = 0 then 1 else phase δ

@[simp] theorem pathPhase_normSq (δ : ℝ) (i : Fin 2) :
    Complex.normSq (pathPhase δ i) = 1 := by
  simp only [pathPhase]
  split_ifs <;> simp

/-- Explicit Kraus operators, rather than an assumed channel existence result. -/
def kraus (R : PhaseLaw κ) (k : κ) : Matrix (Fin 2) (Fin 2) ℂ :=
  Matrix.diagonal (fun i => (Real.sqrt (R.weight k) : ℂ) * pathPhase (R.angle k) i)

lemma sqrt_weight_sq (R : PhaseLaw κ) (k : κ) :
    (Real.sqrt (R.weight k) : ℂ)^2 = (R.weight k : ℂ) := by
  exact_mod_cast Real.sq_sqrt (R.nonneg k)

/-- Each Kraus square is its probability times the identity. -/
theorem kraus_square (R : PhaseLaw κ) (k : κ) :
    (kraus R k)ᴴ * kraus R k = (R.weight k : ℂ) • (1 : Matrix (Fin 2) (Fin 2) ℂ) := by
  ext i j
  simp only [kraus, Matrix.diagonal_conjTranspose, Matrix.diagonal_mul_diagonal,
    Matrix.diagonal_apply, Matrix.smul_apply, Matrix.one_apply]
  by_cases h : i = j
  · subst j
    simp only [ite_true, smul_eq_mul, mul_one]
    change conj ((Real.sqrt (R.weight k) : ℂ) * pathPhase (R.angle k) i) *
      ((Real.sqrt (R.weight k) : ℂ) * pathPhase (R.angle k) i) = (R.weight k : ℂ)
    rw [← Complex.normSq_eq_conj_mul_self]
    simp only [Complex.normSq_mul, pathPhase_normSq, mul_one, Complex.normSq_ofReal]
    exact_mod_cast (show Real.sqrt (R.weight k) * Real.sqrt (R.weight k) = R.weight k by
      nlinarith [Real.sq_sqrt (R.nonneg k)])
  · simp [h]

theorem kraus_complete (R : PhaseLaw κ) : ∑ k, (kraus R k)ᴴ * kraus R k = 1 := by
  simp_rw [kraus_square]
  rw [← Finset.sum_smul]
  have hw : (∑ k, (R.weight k : ℂ)) = 1 := by exact_mod_cast R.normalized
  rw [hw, one_smul]

/-- The finite random-phase operation is a genuine CPTP channel. -/
def phaseChannel (R : PhaseLaw κ) : CPTPMap (Fin 2) (Fin 2) :=
  CPTPMap.of_kraus_CPTPMap (kraus R) (kraus_complete R)

/-- Retain the phase-law index coherently in a record register. -/
def recordIsometry (R : PhaseLaw κ) : Matrix (Fin 2 × κ) (Fin 2) ℂ :=
  fun ik j => kraus R ik.2 ik.1 j

/-- The record construction preserves every input norm, not only the balanced state. -/
theorem record_isometry (R : PhaseLaw κ) : (recordIsometry R)ᴴ * recordIsometry R = 1 := by
  ext i j
  have h := congrArg (fun M : Matrix (Fin 2) (Fin 2) ℂ => M i j) (kraus_complete R)
  simpa [recordIsometry, Matrix.mul_apply, Matrix.conjTranspose_apply,
    Fintype.sum_prod_type, Matrix.sum_apply, Finset.sum_comm] using h

/-- The coherent extension before the record is discarded. -/
def recordChannel (R : PhaseLaw κ) : CPTPMap (Fin 2) (Fin 2 × κ) :=
  CPTPMap.of_kraus_CPTPMap (fun _ : Unit => recordIsometry R)
    (by simpa using record_isometry R)

theorem phaseChannel_matrix (R : PhaseLaw κ) (ρ : MState (Fin 2)) :
    (phaseChannel R ρ).M.mat = ∑ k, kraus R k * ρ.M.mat * (kraus R k)ᴴ := by
  change (MatrixMap.of_kraus (kraus R) (kraus R)) ρ.M.mat = _
  simp [MatrixMap.of_kraus, LinearMap.sum_apply]

theorem recordChannel_matrix [DecidableEq κ] (R : PhaseLaw κ) (ρ : MState (Fin 2)) :
    (recordChannel R ρ).M.mat = recordIsometry R * ρ.M.mat * (recordIsometry R)ᴴ := by
  change (MatrixMap.of_kraus (fun _ : Unit => recordIsometry R)
    (fun _ : Unit => recordIsometry R)) ρ.M.mat = _
  simp [MatrixMap.of_kraus]

/-- Partial tracing the specified coherent record gives the random-phase output. -/
theorem reduced_record_eq_phase [DecidableEq κ] (R : PhaseLaw κ) (ρ : MState (Fin 2)) :
    (recordChannel R ρ).traceRight = phaseChannel R ρ := by
  apply MState.ext_m
  change (recordChannel R ρ).M.mat.traceRight = (phaseChannel R ρ).M.mat
  rw [recordChannel_matrix, phaseChannel_matrix]
  ext i j
  simp [Matrix.traceRight, recordIsometry, Matrix.mul_apply, Matrix.conjTranspose_apply,
    Matrix.sum_apply]

/-- All finite path-only POVMs agree, not merely the two chosen fringe settings. -/
theorem every_path_readout [DecidableEq κ] {X : Type*} [Fintype X]
    (R : PhaseLaw κ) (ρ : MState (Fin 2)) (M : POVM X (Fin 2)) :
    M.measure (recordChannel R ρ).traceRight = M.measure (phaseChannel R ρ) := by
  rw [reduced_record_eq_phase]

/-- The complex first phase moment is the path-record overlap. -/
def coherence (R : PhaseLaw κ) : ℂ := ∑ k, (R.weight k : ℂ) * phase (R.angle k)

def recordA (R : PhaseLaw κ) : EuclideanSpace ℂ κ :=
  WithLp.toLp 2 (fun k => (Real.sqrt (R.weight k) : ℂ))

def recordB (R : PhaseLaw κ) : EuclideanSpace ℂ κ :=
  WithLp.toLp 2 (fun k => (Real.sqrt (R.weight k) : ℂ) * phase (R.angle k))

theorem recordA_normalized (R : PhaseLaw κ) : ‖recordA R‖ = 1 := by
  have h : ‖recordA R‖^2 = 1 := by
    simp only [EuclideanSpace.norm_sq_eq, recordA,
      Complex.norm_real, Real.norm_eq_abs, sq_abs]
    simpa only [Real.sq_sqrt (R.nonneg _)] using R.normalized
  nlinarith [norm_nonneg (recordA R)]

theorem recordB_normalized (R : PhaseLaw κ) : ‖recordB R‖ = 1 := by
  have h : ‖recordB R‖^2 = 1 := by
    simp only [EuclideanSpace.norm_sq_eq, recordB,
      norm_mul, norm_phase, mul_one, Complex.norm_real, Real.norm_eq_abs, sq_abs]
    simpa only [Real.sq_sqrt (R.nonneg _)] using R.normalized
  nlinarith [norm_nonneg (recordB R)]

theorem record_overlap (R : PhaseLaw κ) : inner ℂ (recordA R) (recordB R) = coherence R := by
  simp only [PiLp.inner_apply, recordA, recordB, RCLike.inner_apply,
    coherence, Complex.conj_ofReal]
  apply Finset.sum_congr rfl
  intro k _
  calc
    ((Real.sqrt (R.weight k) : ℂ) * phase (R.angle k)) * (Real.sqrt (R.weight k) : ℂ) =
      (Real.sqrt (R.weight k) : ℂ)^2 * phase (R.angle k) := by ring
    _ = _ := by rw [sqrt_weight_sq]

/-- The phase moment fixes the Born fringe through the actual record amplitudes. -/
theorem record_fringe (R : PhaseLaw κ) (α β : ℝ) :
    born (recordA R) (recordB R) α β =
      (1 + (phase (β - α) * coherence R).re) / 2 := by
  rw [born_overlap _ _ (recordA_normalized R) (recordB_normalized R), record_overlap]

/-- Explicit identification with the predecessor's normalized path-record amplitudes. -/
theorem record_amplitudes (R : PhaseLaw κ) (α β : ℝ) (ik : Fin 2 × κ) :
    (recordIsometry R *ᵥ (pathState (1 : ℂ) 1 α β)) ik =
      pathState (recordA R) (recordB R) α β ik.1 ik.2 := by
  rcases ik with ⟨i,k⟩
  fin_cases i
  · simp [Matrix.mulVec, dotProduct, Fin.sum_univ_two, recordIsometry, kraus,
      pathPhase, pathState, recordA, recordB]
    change (Real.sqrt (R.weight k) : ℂ) *
      ((((Real.sqrt 2)⁻¹ : ℝ) : ℂ) * phase α) =
      (((Real.sqrt 2)⁻¹ : ℝ) : ℂ) * (phase α * (Real.sqrt (R.weight k) : ℂ))
    ring
  · simp [Matrix.mulVec, dotProduct, Fin.sum_univ_two, recordIsometry, kraus,
      pathPhase, pathState, recordA, recordB]
    change ((Real.sqrt (R.weight k) : ℂ) * phase (R.angle k)) *
      ((((Real.sqrt 2)⁻¹ : ℝ) : ℂ) * phase β) =
      (((Real.sqrt 2)⁻¹ : ℝ) : ℂ) *
        (phase β * ((Real.sqrt (R.weight k) : ℂ) * phase (R.angle k)))
    ring

/-- An explicit classical flag: different phase indices are separate Kraus outcomes. -/
def recordFlag (R : PhaseLaw κ) (k : κ) : Matrix (Fin 2 × κ) (Fin 2) ℂ := by
  classical
  exact fun il j => if il.2 = k then kraus R k il.1 j else 0

lemma recordFlag_square (R : PhaseLaw κ) (k : κ) :
    (recordFlag R k)ᴴ * recordFlag R k = (kraus R k)ᴴ * kraus R k := by
  classical
  ext i j
  simp [recordFlag, Matrix.mul_apply, Matrix.conjTranspose_apply, Fintype.sum_prod_type]

/-- The explicitly classically flagged phase implementation. -/
def flaggedChannel (R : PhaseLaw κ) : CPTPMap (Fin 2) (Fin 2 × κ) :=
  CPTPMap.of_kraus_CPTPMap (recordFlag R)
    (by simpa only [recordFlag_square] using kraus_complete R)

theorem flaggedChannel_matrix [DecidableEq κ] (R : PhaseLaw κ) (ρ : MState (Fin 2)) :
    (flaggedChannel R ρ).M.mat = ∑ k, recordFlag R k * ρ.M.mat * (recordFlag R k)ᴴ := by
  change (MatrixMap.of_kraus (recordFlag R) (recordFlag R)) ρ.M.mat = _
  simp [MatrixMap.of_kraus, LinearMap.sum_apply]

lemma flag_trace (R : PhaseLaw κ) (k : κ) (X : Matrix (Fin 2) (Fin 2) ℂ) :
    (recordFlag R k * X * (recordFlag R k)ᴴ).traceRight = kraus R k * X * (kraus R k)ᴴ := by
  classical
  ext i j
  simp [Matrix.traceRight, recordFlag, Matrix.mul_apply, Matrix.conjTranspose_apply]

theorem reduced_flagged_eq_phase [DecidableEq κ] (R : PhaseLaw κ) (ρ : MState (Fin 2)) :
    (flaggedChannel R ρ).traceRight = phaseChannel R ρ := by
  apply MState.ext_m
  change (flaggedChannel R ρ).M.mat.traceRight = (phaseChannel R ρ).M.mat
  rw [flaggedChannel_matrix, phaseChannel_matrix]
  have h : (∑ k, recordFlag R k * ρ.M.mat * (recordFlag R k)ᴴ).traceRight =
      ∑ k, (recordFlag R k * ρ.M.mat * (recordFlag R k)ᴴ).traceRight := by
    ext i j
    simp only [Matrix.traceRight, Matrix.sum_apply, Matrix.of_apply]
    exact Finset.sum_comm
  rw [h]
  simp_rw [flag_trace]

/-- The two specified extensions cannot be separated by any path-only POVM. -/
theorem coherent_flagged_path_readouts [DecidableEq κ] {X : Type*} [Fintype X]
    (R : PhaseLaw κ) (ρ : MState (Fin 2)) (M : POVM X (Fin 2)) :
    M.measure (recordChannel R ρ).traceRight = M.measure (flaggedChannel R ρ).traceRight := by
  rw [reduced_record_eq_phase, reduced_flagged_eq_phase]

assert_pure_kernel recordFlag_square
assert_pure_kernel flaggedChannel
assert_pure_kernel flaggedChannel_matrix
assert_pure_kernel flag_trace
assert_pure_kernel reduced_flagged_eq_phase
assert_pure_kernel coherent_flagged_path_readouts

#check phaseChannel
#check recordChannel
#check every_path_readout

assert_pure_kernel kraus_square
assert_pure_kernel kraus_complete
assert_pure_kernel phaseChannel
assert_pure_kernel record_isometry
assert_pure_kernel recordChannel
assert_pure_kernel phaseChannel_matrix
assert_pure_kernel recordChannel_matrix
assert_pure_kernel reduced_record_eq_phase
assert_pure_kernel every_path_readout
assert_pure_kernel recordA_normalized
assert_pure_kernel recordB_normalized
assert_pure_kernel record_overlap
assert_pure_kernel record_fringe
assert_pure_kernel record_amplitudes

end
end PhysProof.AharonovBohmPhaseChannel
