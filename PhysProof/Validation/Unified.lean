/- @dashboard
id: unified_validation
label: Unified Validation — comparisons and derived model tests
phase: 10
difficulty: easy
blocks:
blockedBy: validation_omnibus, chsh_corpus_test, chsh_prediction_certificate, mermin_corpus_test, antibunching_source_test, superdense_capacity_test, hydrogen_2026_test, hydrogen_recoil_test, teleportation_test, superdense_coding_test, hom_dip_test, hom_measurement_bridge
witness_level: stub
domain: other
desc: Preserves the registered comparisons, refutations and all hydrogen/CHSH/Mermin certificates, then explicitly adds the sharp classical teleportation ceiling, operational superdense-coding limit, HOM interference law and a density/channel/POVM bridge for the same coincidence observable. Deriving every benchmark prediction from physical principles and measured inputs remains open.
relevance: Makes the scope of the single-proof project inspectable: registered comparisons and refutations are collected, and a concrete derived-bound example is included without treating all remaining bands as derived laws.
diffRationale: Conjunction introduction from existing proofs. The scientific content remains in the constituents; no new physical law or experimental observation is proved.
links:
  - Unified Validation | /validation | tool
  - Trace experiments in the Atlas | /atlas?validation=all | tool
-/

import PhysProof.Validation.Omnibus
import PhysProof.Validation.QuantumInfo.CHSHCorpusTest
import PhysProof.Validation.QuantumInfo.CHSHPrediction
import PhysProof.Validation.QuantumInfo.MerminCorpusTest
import PhysProof.Validation.QuantumInfo.AntibunchingSourceTest
import PhysProof.Validation.QuantumInfo.SuperdenseCapacityTest
import PhysProof.Validation.ParticlePhysics.HydrogenRecoilTest
import PhysProof.Validation.QuantumInfo.TeleportationTest
import PhysProof.Validation.QuantumInfo.SuperDenseCodingTest
import PhysProof.Validation.QuantumInfo.HOMDipTest
import PhysProof.Physics.Quantum.HOMMeasurementBridge

/-! # A single, explicitly scoped validation theorem

The first three conjuncts collect the generated registries. Their records already
contain proofs: these conjuncts are aggregation, not new derivations. The original final
conjuncts connect the CHSH corpus to the classical correlation bound and a concrete
Pauli operator norm. Observation records are external inputs, not consequences of
the operator algebra. No claim here quantifies over all possible experiments.

The public catalogue at `/validation` joins benchmark measurements to these
registries by source file AND declaration. It separately records reviewed trails;
an absent trail means unreviewed, not an unproved mathematical statement.
-/

namespace PhysProof

open scoped Matrix.Norms.L2Operator in
/-- The established scope of the single-proof project. This proposition keeps
registered comparisons, rival-band refutations, and a derived-bound example
distinct. It does not assert that every registered band has been derived. -/
def UnifiedValidation : Prop :=
  (∀ v ∈ validationRegistry, @TestablePrediction.isConsistent v.Experiment v.inst) ∧
  (∀ r ∈ refutationRegistry, ¬ r.datum.consistentWith r.rivalBand) ∧
  (∀ b ∈ bandRegistry, b.datum.consistentWith b.band) ∧
  (∀ model : LocalHiddenVariableModel,
    model.correlation 0 0 + model.correlation 0 1 +
    model.correlation 1 0 - model.correlation 1 1 ≤ 2) ∧
  ‖Quantum.PauliCHSH.chshOp‖ = 2 * Real.sqrt 2 ∧
  ∀ m ∈ chshCorpus,
    m.consistentWith (Set.Ioc 2 ‖Quantum.PauliCHSH.chshOp‖)

#check UnifiedValidation

/-- A single proof of the currently registered validation statements and the
derived CHSH window. Completeness of registration is a separate generator check. -/
theorem unified_validation : UnifiedValidation :=
  ⟨validation_omnibus, refutation_omnibus, band_omnibus,
    chshCorpus_window_matches_derived⟩

#check unified_validation

-- A concrete projection exercises the datum, membership and operator norm.
open scoped Matrix.Norms.L2Operator in
example : ansmann2009_chsh.consistentWith
    (Set.Ioc 2 ‖Quantum.PauliCHSH.chshOp‖) :=
  unified_validation.2.2.2.2.2 _ (by simp [chshCorpus])

assert_no_sorry unified_validation
assert_pure_kernel unified_validation

/-- The stronger single proof retains every previous conjunct and adds the
state-prediction and sharp uncertainty certificate. Recorded data stay inputs. -/
theorem unified_validation_with_predictions :
    UnifiedValidation ∧ CHSHPredictionCertificate :=
  ⟨unified_validation, chsh_prediction_certificate⟩

#check unified_validation_with_predictions

example : UnifiedValidation := unified_validation_with_predictions.1

assert_no_sorry unified_validation_with_predictions
assert_pure_kernel unified_validation_with_predictions

/-- The expanded single proof retains the established statements and adds model
exclusions and an explicit failed approximation test. Each certificate states
its mathematical model. Measurements, statistical interpretation and physical
applicability remain external inputs; this is not all of known physics. -/
theorem unified_validation_expanded :
    (UnifiedValidation ∧ CHSHPredictionCertificate) ∧
    MerminExpansionCertificate ∧ AntibunchingSourceCertificate ∧
    SuperdenseCapacityCertificate ∧ Hydrogen2026Certificate :=
  ⟨unified_validation_with_predictions, mermin_expansion_certificate,
    antibunching_source_certificate, superdense_capacity_certificate,
    hydrogen2026_certificate⟩

#check unified_validation_expanded

example : Hydrogen2026Certificate := unified_validation_expanded.2.2.2.2

assert_no_sorry unified_validation_expanded
assert_pure_kernel unified_validation_expanded

/-- The stronger aggregate retains every previous claim and adds the correction
budget, the all-orders numerical enclosure, and exclusion derived from actual
radial equations. It does not assert a complete physical theory or all known physics. -/
theorem unified_validation_with_hydrogen_corrections :
    ((UnifiedValidation ∧ CHSHPredictionCertificate) ∧
      MerminExpansionCertificate ∧ AntibunchingSourceCertificate ∧
      SuperdenseCapacityCertificate ∧ Hydrogen2026Certificate) ∧
    HydrogenCorrectionCertificate :=
  ⟨unified_validation_expanded, hydrogen_correction_certificate⟩

#check unified_validation_with_hydrogen_corrections
example : HydrogenCorrectionCertificate := unified_validation_with_hydrogen_corrections.2
assert_no_sorry unified_validation_with_hydrogen_corrections
assert_pure_kernel unified_validation_with_hydrogen_corrections
/-- Retains every prior certificate and adds the explicitly truncated finite-mass
model, its signed effect, its measured-input bridge and its required omitted terms. -/
theorem unified_validation_with_finite_mass :
    (((UnifiedValidation ∧ CHSHPredictionCertificate) ∧
      MerminExpansionCertificate ∧ AntibunchingSourceCertificate ∧
      SuperdenseCapacityCertificate ∧ Hydrogen2026Certificate) ∧
      HydrogenCorrectionCertificate) ∧ HydrogenFiniteMassCertificate :=
  ⟨unified_validation_with_hydrogen_corrections, hydrogen_finite_mass_certificate⟩

#check unified_validation_with_finite_mass
example : HydrogenFiniteMassCertificate := unified_validation_with_finite_mass.2
assert_no_sorry unified_validation_with_finite_mass
assert_pure_kernel unified_validation_with_finite_mass

/-! ## Explicit finite-quantum protocol certificates

These propositions expose the existing sharp model results instead of treating
an omnibus registration as their derivation. The measurement bridge additionally
proves that the HOM wavefunction model has the same observable in the finite
state/channel/POVM framework. This shared semantics is not a derivation of all
physical domains from one theory. Recorded measurements remain external inputs.
-/

/-- The classical six-state teleportation ceiling, an attaining channel on every
pure input, and the stored measurement interval above every such classical mean. -/
def TeleportationChannelCertificate : Prop :=
  ((∀ (ι : Type) [Fintype ι] (C : Quantum.ClassicalTeleportation.Channel ι),
      Quantum.ClassicalTeleportation.sixStateFidelity C ≤ 2 / 3) ∧
    (∀ P : Quantum.UniversalCloning.QMatrix, Quantum.UniversalCloning.IsPureInput P →
      Quantum.ClassicalTeleportation.fidelity Quantum.ClassicalTeleportation.pauliChannel P = 2 / 3)) ∧
  (∀ (ι : Type) [Fintype ι] (C : Quantum.ClassicalTeleportation.Channel ι),
    Quantum.ClassicalTeleportation.sixStateFidelity C <
      (teleportation_fidelity.value : ℝ) - teleportation_fidelity.uncertainty)

theorem teleportation_channel_certificate : TeleportationChannelCertificate :=
  ⟨teleportation_classical_ceiling_matches_derived,
    fun _ _ C => teleportation_interval_above_classical_channel C⟩

open scoped BigOperators ComplexOrder in
/-- Sharp four-message Bell coding with the arbitrary finite shared-state,
local-CPTP encoding and normalized positive decoding converse. This is a
single-use zero-error result, not an asymptotic noisy-channel capacity theorem. -/
def SuperdenseOperationalCertificate : Prop :=
  ((sdc_quantum_theoretical_maximum.value : ℝ) =
      Real.logb 2 (Quantum.SuperdenseCoding.bellCode.messages : ℝ) ∧
    (∀ a, (Quantum.SuperdenseCoding.bellCode.decoding a *
      Quantum.SuperdenseCoding.bellCode.encoding a).trace.re = 1) ∧
    (∀ (B : Type) [Fintype B] [DecidableEq B] (C : Quantum.SuperdenseCoding.Code B),
      (∀ a, (C.decoding a * C.encoding a).trace.re = 1) → C.messages ≤ 4)) ∧
  (∀ (A B : Type) [Fintype A] [DecidableEq A] [Fintype B] [DecidableEq B]
    (ρ : Matrix (A × B) (A × B) ℂ), Quantum.IdentityChannel.IsState ρ →
    ∀ (messages : ℕ) (encoders : Fin messages → CPTPMap A (Fin 2))
      (decoder : Fin messages → Matrix (Fin 2 × B) (Fin 2 × B) ℂ),
      (∀ a, (decoder a).PosSemidef) → (∑ a, decoder a = 1) →
      (∀ a, (decoder a *
        ((encoders a).prod (CPTPMap.id (dIn := B))).map ρ).trace.re = 1) →
      messages ≤ 4)

theorem superdense_operational_certificate : SuperdenseOperationalCertificate :=
  ⟨sdc_quantum_max_operational_matches_derived,
    fun _ _ _ _ _ _ ρ hρ messages encoders decoder hpos hsum hperfect =>
      Quantum.SuperdenseCoding.local_channels_perfect_bound ρ hρ messages encoders decoder
        hpos hsum hperfect⟩

open Quantum.HongOuMandel in
/-- The normalized two-photon state law: ideal coincidence cancellation and
arbitrary complex polarization-overlap visibility. The recorded .83 and .99
values are not predictions of these normalization premises. -/
def HOMInterferenceCertificate : Prop :=
  (∀ (t r s : ℝ), t ^ 2 = 1 / 2 → r ^ 2 = 1 / 2 → 2 * s ^ 2 = 1 →
    coincidence (evolve t r (bosonInput s)) = 0 ∧
    coincidence (evolve t r distinguishableInput) = 1 / 2) ∧
  (∀ (t r s : ℝ) (a b : ℂ), t ^ 2 = 1 / 2 → r ^ 2 = 1 / 2 →
    2 * s ^ 2 = 1 → Complex.normSq a + Complex.normSq b = 1 →
    1 - polarizedCoincidence (evolvePolarized t r (polarizedInput s a b)) /
      coincidence (evolve t r distinguishableInput) = Complex.normSq a)

theorem hom_interference_certificate : HOMInterferenceCertificate :=
  ⟨Quantum.HongOuMandel.balanced_coincidence, Quantum.HongOuMandel.polarized_visibility⟩

open Quantum.HongOuMandel Quantum.HOMMeasurementBridge in
/-- Operational equality for all normalized spatial and joint polarized inputs,
the full overlap visibility law, and explicit nondegenerate detector outcomes. -/
def HOMMeasurementCertificate : Prop :=
  (∀ (t r : ℝ) (h : t ^ 2 + r ^ 2 = 1) (ψ : State) (hψ : totalProbability ψ = 1),
    (coincidenceMeasurement.measure (splitterChannel t r h (density ψ hψ)) true : ℝ) =
      coincidence (evolve t r ψ)) ∧
  (∀ (t r : ℝ) (h : t ^ 2 + r ^ 2 = 1) (ψ : PolarizedState)
      (hψ : polarizedTotalProbability ψ = 1),
    (coincidenceMeasurement.measure
      (polarizedChannel t r h (polarizedJointDensity ψ hψ)).traceLeft true : ℝ) =
      polarizedCoincidence (evolvePolarized t r ψ)) ∧
  (∀ (t r s : ℝ) (a b : ℂ) (ht : t ^ 2 = 1 / 2) (hr : r ^ 2 = 1 / 2)
      (hs : 2 * s ^ 2 = 1) (hab : Complex.normSq a + Complex.normSq b = 1),
    1 - (coincidenceMeasurement.measure
      (polarizedChannel t r (by linarith) (polarizedJointDensity (polarizedInput s a b)
        (polarizedInput_normalized s a b hs hab))).traceLeft true : ℝ) /
      (coincidenceMeasurement.measure (splitterChannel t r (by linarith)
        (density distinguishableInput distinguishableInput_normalized)) true : ℝ) =
      Complex.normSq a) ∧
  ((coincidenceMeasurement.measure balancedBosonOutput true : ℝ) = 0 ∧
    (coincidenceMeasurement.measure balancedDistinguishableOutput true : ℝ) = 1 / 2 ∧
    (coincidenceMeasurement.measure balancedBosonOutput false : ℝ) = 1)

open Quantum.HOMMeasurementBridge in
theorem hom_measurement_certificate : HOMMeasurementCertificate :=
  ⟨coincidence_after_channel, polarized_coincidence_after_channel,
    operational_visibility, balanced_detector_outputs⟩

/-- The single proof retains every previous statement and now explicitly carries
three finite-quantum protocol certificates plus their operational HOM bridge.
The aggregation adds no observations or physical laws beyond its constituents. -/
theorem unified_validation_with_quantum_protocols :
    ((((UnifiedValidation ∧ CHSHPredictionCertificate) ∧
      MerminExpansionCertificate ∧ AntibunchingSourceCertificate ∧
      SuperdenseCapacityCertificate ∧ Hydrogen2026Certificate) ∧
      HydrogenCorrectionCertificate) ∧ HydrogenFiniteMassCertificate) ∧
    TeleportationChannelCertificate ∧ SuperdenseOperationalCertificate ∧
    HOMInterferenceCertificate ∧ HOMMeasurementCertificate :=
  ⟨unified_validation_with_finite_mass, teleportation_channel_certificate,
    superdense_operational_certificate, hom_interference_certificate, hom_measurement_certificate⟩

#check unified_validation_with_quantum_protocols

-- The prior strongest certificate is still directly available.
example : HydrogenFiniteMassCertificate := unified_validation_with_quantum_protocols.1.2
example : HOMMeasurementCertificate := unified_validation_with_quantum_protocols.2.2.2.2

assert_pure_kernel teleportation_channel_certificate
assert_pure_kernel superdense_operational_certificate
assert_pure_kernel hom_interference_certificate
assert_pure_kernel hom_measurement_certificate
assert_no_sorry unified_validation_with_quantum_protocols
assert_pure_kernel unified_validation_with_quantum_protocols

end PhysProof
