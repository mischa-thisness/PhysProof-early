/- @dashboard
id: hom_measurement_bridge
label: HOM — density states and quantum measurements
domain: quantum_info
phase: 10
difficulty: medium
blocks: unified_validation
blockedBy: hong_ou_mandel
desc: Connects normalized HOM wavefunctions to density matrices, unitary quantum channels and a two-outcome coincidence measurement in the finite quantum-information framework.
relevance: Makes the wavefunction and density-matrix accounts agree on an actual observable. The bridge shares state, channel and measurement types with quantum-information protocols; finite model agreement is not experimental source authentication.
ref: Branczyk, Hong-Ou-Mandel Interference, arXiv:1711.00080, sections 2-3
url: https://arxiv.org/abs/1711.00080
-/

/- PLAIN
The wavefunction and density matrix are two ledgers for the same experiment.
This bridge checks that converting the ledger before applying the beam splitter
and reading the coincidence detector gives exactly the same probability as the
original amplitude calculation. The detector is built as a genuine quantum
measurement, with positive outcomes that sum to the identity.
confidence: 90
breaks: The ledger analogy does not explain quantum interference. This proves a finite lossless model identity, not the apparatus calibration or source of recorded observations.
-/

import PhysProof.Physics.Quantum.HongOuMandel
import QuantumInfo.Finite.POVM

/-! # Operational HOM bridge

A normalized amplitude vector becomes `Ket`, then `MState.pure`. The beam
splitter becomes `CPTPMap.ofUnitary`, and coincidence becomes a binary `POVM`.
The proofs below establish equality of these operational Born probabilities
with the existing amplitude-based calculation. No unfinished upstream fidelity
or measurement lemmas are used; pure-kernel guards check the transitive closure.
-/

namespace PhysProof.Quantum.HOMMeasurementBridge

noncomputable section
open Matrix ComplexConjugate
open scoped BigOperators Kronecker ComplexOrder RealInnerProductSpace
open HongOuMandel
set_option autoImplicit false
set_option linter.style.longLine false

/-- Embed an already normalized vector without altering any amplitude. -/
def normalizedKet {d : Type*} [Fintype d] (ψ : d → ℂ)
    (hψ : ∑ i, Complex.normSq (ψ i) = 1) : Ket d where
  vec := ψ
  normalized' := by simpa only [Complex.normSq_eq_norm_sq] using hψ

/-- The corresponding rank-one positive trace-one density matrix. -/
def density {d : Type*} [Fintype d] [DecidableEq d] (ψ : d → ℂ)
    (hψ : ∑ i, Complex.normSq (ψ i) = 1) : MState d :=
  MState.pure (normalizedKet ψ hψ)

/-- Binary projective measurement for any event in a finite preferred basis. -/
def eventMeasurement {d : Type*} [Fintype d] [DecidableEq d]
    (event : d → Bool) : POVM Bool d where
  mats outcome := HermitianMat.diagonal ℂ (fun i => if event i = outcome then 1 else 0)
  nonneg outcome := by
    apply HermitianMat.zero_le_iff.mpr
    apply Matrix.PosSemidef.diagonal
    intro i
    dsimp
    split_ifs <;> norm_num
  normalized := by
    ext i j
    simp only [Fintype.sum_bool, HermitianMat.mat_add, HermitianMat.diagonal_mat,
      HermitianMat.mat_one, Matrix.add_apply, Matrix.diagonal_apply, Matrix.one_apply]
    by_cases hij : i = j
    · subst j; cases event i <;> simp
    · simp [hij]

#check normalizedKet
#check density
#check eventMeasurement

/-- The POVM Born rule on a pure state equals the sum of event amplitudes squared. -/
theorem event_measure_density {d : Type*} [Fintype d] [DecidableEq d]
    (event : d → Bool) (ψ : d → ℂ) (hψ : ∑ i, Complex.normSq (ψ i) = 1) :
    ((eventMeasurement event).measure (density ψ hψ) true : ℝ) =
      ∑ i, if event i then Complex.normSq (ψ i) else 0 := by
  change ⟪HermitianMat.diagonal ℂ (fun i => if event i = true then 1 else 0),
    (density ψ hψ).M⟫ = _
  rw [HermitianMat.inner_eq_re_trace]
  simp only [HermitianMat.diagonal_mat, Matrix.trace, Matrix.diag_apply,
    Matrix.diagonal_mul, MState.mat_M, density, MState.pure_apply]
  simp [normalizedKet, Ket.apply, map_sum, apply_ite, Complex.mul_conj]

/-- Unitary conjugation of the density matrix agrees with evolution of amplitudes. -/
theorem unitary_density {d : Type*} [Fintype d] [DecidableEq d]
    (U : Matrix.unitaryGroup d ℂ) (ψ : d → ℂ)
    (hψ : ∑ i, Complex.normSq (ψ i) = 1)
    (hUψ : ∑ i, Complex.normSq ((U.val *ᵥ ψ) i) = 1) :
    CPTPMap.ofUnitary U (density ψ hψ) = density (U.val *ᵥ ψ) hUψ := by
  ext i j
  change (U.val * Matrix.vecMulVec ψ (star ψ) * U.valᴴ) i j =
    Matrix.vecMulVec (U.val *ᵥ ψ) (star (U.val *ᵥ ψ)) i j
  rw [Matrix.mul_vecMulVec, Matrix.vecMulVec_mul, Matrix.star_mulVec]

/-- Bundle the already proved physical transformation as a unitary operator. -/
def splitterUnitary (t r : ℝ) (h : t ^ 2 + r ^ 2 = 1) :
    Matrix.unitaryGroup (Mode × Mode) ℂ :=
  ⟨twoPhotonUnitary t r, Matrix.mem_unitaryGroup_iff'.mpr (twoPhotonUnitary_unitary t r h)⟩

/-- The lossless beam splitter is a completely positive trace-preserving channel. -/
def splitterChannel (t r : ℝ) (h : t ^ 2 + r ^ 2 = 1) :
    CPTPMap (Mode × Mode) (Mode × Mode) := CPTPMap.ofUnitary (splitterUnitary t r h)

/-- True records photons in different ports; false records the complementary event. -/
def coincidenceMeasurement : POVM Bool (Mode × Mode) :=
  eventMeasurement (fun ij => decide (ij.1 ≠ ij.2))

/-- Conversion to a density matrix commutes with the physical splitter action. -/
theorem splitterChannel_density (t r : ℝ) (h : t ^ 2 + r ^ 2 = 1)
    (ψ : State) (hψ : totalProbability ψ = 1) :
    splitterChannel t r h (density ψ hψ) =
      density (evolve t r ψ) (by exact (evolve_totalProbability t r h ψ).trans hψ) :=
  unitary_density (splitterUnitary t r h) ψ hψ _

/-- The operational binary POVM reads the same coincidence event as the wavefunction. -/
theorem coincidence_measure_density (ψ : State) (hψ : totalProbability ψ = 1) :
    (coincidenceMeasurement.measure (density ψ hψ) true : ℝ) = coincidence ψ := by
  change ∑ i, Complex.normSq (ψ i) = 1 at hψ
  unfold coincidenceMeasurement
  rw [event_measure_density]
  simp [coincidence, Fintype.sum_prod_type, Fin.sum_univ_two]

/-- Shared finite-quantum bridge: channel plus POVM equals the derived HOM Born event. -/
theorem coincidence_after_channel (t r : ℝ) (h : t ^ 2 + r ^ 2 = 1)
    (ψ : State) (hψ : totalProbability ψ = 1) :
    (coincidenceMeasurement.measure (splitterChannel t r h (density ψ hψ)) true : ℝ) =
      coincidence (evolve t r ψ) := by
  rw [splitterChannel_density, coincidence_measure_density]

/-- The state-derived bosonic polynomial is the channel/POVM probability. -/
theorem boson_probability (t r s : ℝ) (h : t ^ 2 + r ^ 2 = 1)
    (hs : 2 * s ^ 2 = 1) :
    (coincidenceMeasurement.measure
      (splitterChannel t r h (density (bosonInput s) (bosonInput_normalized s hs))) true : ℝ) =
      (r ^ 2 - t ^ 2) ^ 2 := by
  rw [coincidence_after_channel, boson_coincidence t r s hs]

/-- The orthogonally labeled product input yields the distinguishable baseline. -/
theorem distinguishable_probability (t r : ℝ) (h : t ^ 2 + r ^ 2 = 1) :
    (coincidenceMeasurement.measure
      (splitterChannel t r h (density distinguishableInput distinguishableInput_normalized)) true : ℝ) =
      t ^ 4 + r ^ 4 := by
  rw [coincidence_after_channel, distinguishable_coincidence]

/-- For mixed states, coincidence is the sum of the two coincidence diagonal entries. -/
theorem coincidence_measure_state (ρ : MState (Mode × Mode)) :
    (coincidenceMeasurement.measure ρ true : ℝ) =
      (ρ.m (0, 1) (0, 1)).re + (ρ.m (1, 0) (1, 0)).re := by
  change ⟪HermitianMat.diagonal ℂ (fun ij => if decide (ij.1 ≠ ij.2) = true then 1 else 0), ρ.M⟫ = _
  rw [HermitianMat.inner_eq_re_trace]
  simp [HermitianMat.diagonal_mat, Matrix.trace, Matrix.diagonal_mul,
    Fintype.sum_prod_type, Fin.sum_univ_two]

/-- Density matrix on internal-polarization × spatial coordinates, in that order. -/
def polarizedJointDensity (ψ : PolarizedState) (hψ : polarizedTotalProbability ψ = 1) :
    MState ((Mode × Mode) × (Mode × Mode)) :=
  density (Function.uncurry ψ) (by
    simpa only [polarizedTotalProbability, totalProbability, Fintype.sum_prod_type, Function.uncurry] using hψ)

/-- Detectors ignore polarization: trace out the left (internal) factor. -/
def polarizedDensity (ψ : PolarizedState) (hψ : polarizedTotalProbability ψ = 1) :
    MState (Mode × Mode) := (polarizedJointDensity ψ hψ).traceLeft

/-- Partial trace implements the original sum over unobserved polarizations. -/
theorem polarized_measure_density (ψ : PolarizedState)
    (hψ : polarizedTotalProbability ψ = 1) :
    (coincidenceMeasurement.measure (polarizedDensity ψ hψ) true : ℝ) =
      polarizedCoincidence ψ := by
  rw [coincidence_measure_state]
  change (∑ pq, ψ pq (0, 1) * conj (ψ pq (0, 1))).re +
    (∑ pq, ψ pq (1, 0) * conj (ψ pq (1, 0))).re = _
  simp [polarizedCoincidence, coincidence, Complex.mul_conj,
    Finset.sum_add_distrib]

/-- Identity on internal labels and the physical splitter on spatial coordinates. -/
def polarizedUnitary (t r : ℝ) (h : t ^ 2 + r ^ 2 = 1) :
    Matrix.unitaryGroup ((Mode × Mode) × (Mode × Mode)) ℂ :=
  ⟨(1 : Matrix (Mode × Mode) (Mode × Mode) ℂ) ⊗ₖ twoPhotonUnitary t r,
    Matrix.mem_unitaryGroup_iff'.mpr (by
      simp only [Matrix.star_eq_conjTranspose, Matrix.conjTranspose_kronecker,
        Matrix.conjTranspose_one, ← Matrix.mul_kronecker_mul,
        one_mul, twoPhotonUnitary_unitary t r h, Matrix.one_kronecker_one])⟩

/-- The polarization-preserving splitter is a channel on the full joint state. -/
def polarizedChannel (t r : ℝ) (h : t ^ 2 + r ^ 2 = 1) :
    CPTPMap ((Mode × Mode) × (Mode × Mode)) ((Mode × Mode) × (Mode × Mode)) :=
  CPTPMap.ofUnitary (polarizedUnitary t r h)

/-- The bundled joint unitary has exactly the existing blockwise amplitude action. -/
theorem polarizedUnitary_mulVec (t r : ℝ) (h : t ^ 2 + r ^ 2 = 1)
    (ψ : PolarizedState) :
    (polarizedUnitary t r h).val *ᵥ Function.uncurry ψ =
      Function.uncurry (evolvePolarized t r ψ) := by
  ext pqij
  rcases pqij with ⟨pq, ij⟩
  simp [polarizedUnitary, Matrix.mulVec, dotProduct, Fintype.sum_prod_type,
    Matrix.one_apply, evolvePolarized, evolve]

/-- The joint channel maps the pure density to the computed polarized output density. -/
theorem polarizedChannel_density (t r : ℝ) (h : t ^ 2 + r ^ 2 = 1)
    (ψ : PolarizedState) (hψ : polarizedTotalProbability ψ = 1) :
    polarizedChannel t r h (polarizedJointDensity ψ hψ) =
      polarizedJointDensity (evolvePolarized t r ψ)
        ((evolvePolarized_totalProbability t r h ψ).trans hψ) := by
  unfold polarizedChannel polarizedJointDensity
  have hn : ∑ i, Complex.normSq (((polarizedUnitary t r h).val *ᵥ Function.uncurry ψ) i) = 1 := by
    rw [polarizedUnitary_mulVec]
    simpa only [polarizedTotalProbability, totalProbability, Fintype.sum_prod_type, Function.uncurry] using
      (evolvePolarized_totalProbability t r h ψ).trans hψ
  rw [unitary_density _ _ _ hn]
  simp only [polarizedUnitary_mulVec]

/-- Operational joint channel, discarded polarization, and POVM match the Born sum. -/
theorem polarized_coincidence_after_channel (t r : ℝ) (h : t ^ 2 + r ^ 2 = 1)
    (ψ : PolarizedState) (hψ : polarizedTotalProbability ψ = 1) :
    (coincidenceMeasurement.measure
      (polarizedChannel t r h (polarizedJointDensity ψ hψ)).traceLeft true : ℝ) =
      polarizedCoincidence (evolvePolarized t r ψ) := by
  rw [polarizedChannel_density]
  exact polarized_measure_density _ _

/-- The same overlap law holds for the joint channel and polarization-blind POVM. -/
theorem polarized_probability (t r s : ℝ) (h : t ^ 2 + r ^ 2 = 1)
    (a b : ℂ) (hs : 2 * s ^ 2 = 1) (hab : Complex.normSq a + Complex.normSq b = 1) :
    (coincidenceMeasurement.measure
      (polarizedChannel t r h (polarizedJointDensity (polarizedInput s a b)
        (polarizedInput_normalized s a b hs hab))).traceLeft true : ℝ) =
      Complex.normSq a * (r ^ 2 - t ^ 2) ^ 2 + Complex.normSq b * (t ^ 4 + r ^ 4) := by
  rw [polarized_coincidence_after_channel, polarized_coincidence t r s a b hs]

/-- Balanced detector visibility in the common density/channel/POVM framework. -/
theorem operational_visibility (t r s : ℝ) (a b : ℂ)
    (ht : t ^ 2 = 1 / 2) (hr : r ^ 2 = 1 / 2) (hs : 2 * s ^ 2 = 1)
    (hab : Complex.normSq a + Complex.normSq b = 1) :
    1 - (coincidenceMeasurement.measure
      (polarizedChannel t r (by linarith) (polarizedJointDensity (polarizedInput s a b)
        (polarizedInput_normalized s a b hs hab))).traceLeft true : ℝ) /
      (coincidenceMeasurement.measure (splitterChannel t r (by linarith)
        (density distinguishableInput distinguishableInput_normalized)) true : ℝ) =
      Complex.normSq a := by
  rw [polarized_coincidence_after_channel, coincidence_after_channel]
  exact polarized_visibility t r s a b ht hr hs hab

/-- Explicit lossless splitter parameters inhabit the channel's constraint. -/
theorem balanced_lossless : balancedAmplitude ^ 2 + balancedAmplitude ^ 2 = 1 := by
  rw [balancedAmplitude_sq]; norm_num

/-- Explicit bosonic normalization, including the symmetrization factor. -/
theorem balanced_input_normalized : 2 * balancedAmplitude ^ 2 = 1 := by
  rw [balancedAmplitude_sq]; norm_num

/-- The concrete balanced bosonic output as a genuine density state. -/
def balancedBosonOutput : MState (Mode × Mode) :=
  splitterChannel balancedAmplitude balancedAmplitude balanced_lossless
    (density (bosonInput balancedAmplitude)
      (bosonInput_normalized balancedAmplitude balanced_input_normalized))

/-- The concrete balanced distinguishable output in the same state space. -/
def balancedDistinguishableOutput : MState (Mode × Mode) :=
  splitterChannel balancedAmplitude balancedAmplitude balanced_lossless
    (density distinguishableInput distinguishableInput_normalized)

/-- Both detector outcomes are exercised: bosons bunch with probability one;
orthogonally labeled photons give the nonzero one-half coincidence baseline. -/
theorem balanced_detector_outputs :
    (coincidenceMeasurement.measure balancedBosonOutput true : ℝ) = 0 ∧
    (coincidenceMeasurement.measure balancedDistinguishableOutput true : ℝ) = 1 / 2 ∧
    (coincidenceMeasurement.measure balancedBosonOutput false : ℝ) = 1 := by
  have hb : (coincidenceMeasurement.measure balancedBosonOutput true : ℝ) = 0 := by
    rw [balancedBosonOutput, coincidence_after_channel]
    exact (balanced_coincidence _ _ _ balancedAmplitude_sq balancedAmplitude_sq
      balanced_input_normalized).1
  have hd : (coincidenceMeasurement.measure balancedDistinguishableOutput true : ℝ) = 1 / 2 := by
    rw [balancedDistinguishableOutput, coincidence_after_channel]
    exact (balanced_coincidence _ _ _ balancedAmplitude_sq balancedAmplitude_sq
      balanced_input_normalized).2
  have hn := (coincidenceMeasurement.measure balancedBosonOutput).normalized
  simp only [Fintype.sum_bool] at hn
  exact ⟨hb, hd, by linarith⟩

/-- A fully transmitting splitter falsifies a claim of universal bosonic zero coincidence. -/
theorem transmitting_detector_control :
    (coincidenceMeasurement.measure
      (splitterChannel 1 0 (by norm_num) (density (bosonInput balancedAmplitude)
        (bosonInput_normalized _ balanced_input_normalized))) true : ℝ) = 1 := by
  rw [coincidence_after_channel, fully_transmitting_control]

/-- A normalized wrong exchange sign also gives certainty of coincidence at balance. -/
theorem antisymmetric_detector_control :
    (coincidenceMeasurement.measure
      (splitterChannel balancedAmplitude balancedAmplitude balanced_lossless
        (density (antisymmetricInput balancedAmplitude)
          (antisymmetric_control _ _ _ balanced_lossless balanced_input_normalized).1)) true : ℝ) = 1 := by
  rw [coincidence_after_channel]
  exact (antisymmetric_control _ _ _ balanced_lossless balanced_input_normalized).2

/-- A genuinely complex polarization witness with one-quarter squared overlap. -/
theorem complex_polarization_normalized :
    Complex.normSq (Complex.I / 2) + Complex.normSq (Real.sqrt (3 / 4) : ℂ) = 1 := by
  have hs : Complex.normSq (Real.sqrt (3 / 4) : ℂ) = 3 / 4 := by
    rw [Complex.normSq_ofReal, ← pow_two, Real.sq_sqrt (by norm_num)]
  rw [hs]
  norm_num [Complex.normSq_div]

/-- Partial distinguishability survives the conversion: a complex input gives
coincidence 3/8, strictly between the identical and orthogonal endpoints. -/
theorem complex_partial_detector_witness :
    (coincidenceMeasurement.measure
      (polarizedChannel balancedAmplitude balancedAmplitude balanced_lossless
        (polarizedJointDensity (polarizedInput balancedAmplitude (Complex.I / 2)
          (Real.sqrt (3 / 4) : ℂ))
          (polarizedInput_normalized _ _ _ balanced_input_normalized
            complex_polarization_normalized))).traceLeft true : ℝ) = 3 / 8 := by
  rw [polarized_coincidence_after_channel]
  rw [polarized_balanced_coincidence _ _ _ _ _ balancedAmplitude_sq balancedAmplitude_sq
    balanced_input_normalized complex_polarization_normalized]
  norm_num [Complex.normSq_div]

/-- The balanced bosonic detector differs from both falsifying controls. -/
example : (coincidenceMeasurement.measure balancedBosonOutput true : ℝ) ≠ 1 := by
  rw [balanced_detector_outputs.1]; norm_num

/-- Normalization is substantive: the zero amplitude vector cannot form an input state. -/
example : ¬ totalProbability (0 : State) = 1 := by
  norm_num [totalProbability]

#check coincidence_after_channel
#check polarized_coincidence_after_channel
#check operational_visibility
#check balanced_detector_outputs
#check complex_partial_detector_witness

end
end PhysProof.Quantum.HOMMeasurementBridge

assert_pure_kernel PhysProof.Quantum.HOMMeasurementBridge.eventMeasurement
assert_pure_kernel PhysProof.Quantum.HOMMeasurementBridge.event_measure_density
assert_pure_kernel PhysProof.Quantum.HOMMeasurementBridge.unitary_density
assert_pure_kernel PhysProof.Quantum.HOMMeasurementBridge.splitterChannel
assert_pure_kernel PhysProof.Quantum.HOMMeasurementBridge.coincidence_after_channel
assert_pure_kernel PhysProof.Quantum.HOMMeasurementBridge.boson_probability
assert_pure_kernel PhysProof.Quantum.HOMMeasurementBridge.distinguishable_probability

assert_pure_kernel PhysProof.Quantum.HOMMeasurementBridge.coincidence_measure_state

assert_pure_kernel PhysProof.Quantum.HOMMeasurementBridge.polarized_measure_density

assert_pure_kernel PhysProof.Quantum.HOMMeasurementBridge.polarizedChannel

assert_pure_kernel PhysProof.Quantum.HOMMeasurementBridge.polarizedChannel_density

assert_pure_kernel PhysProof.Quantum.HOMMeasurementBridge.polarized_coincidence_after_channel

assert_pure_kernel PhysProof.Quantum.HOMMeasurementBridge.polarized_probability

assert_pure_kernel PhysProof.Quantum.HOMMeasurementBridge.operational_visibility

assert_pure_kernel PhysProof.Quantum.HOMMeasurementBridge.balanced_detector_outputs

assert_pure_kernel PhysProof.Quantum.HOMMeasurementBridge.transmitting_detector_control

assert_pure_kernel PhysProof.Quantum.HOMMeasurementBridge.antisymmetric_detector_control

assert_pure_kernel PhysProof.Quantum.HOMMeasurementBridge.complex_partial_detector_witness
