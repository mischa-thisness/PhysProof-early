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
import PhysProof.Physics.Quantum.CloningOptimality
import PhysProof.Validation.QuantumCloningTest
import PhysProof.Validation.QuantumSpeedLimitTest
import PhysProof.Physics.GUT.ElectroweakHiggs
import PhysProof.Physics.Quantum.CasimirModeSum
import PhysProof.Validation.CondensedMatter.CasimirQHETest
import PhysProof.Physics.Gravity.PhotonSphere
import PhysProof.Validation.CosmologyGravity.BlackHoleShadowTest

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

set_option linter.style.longLine false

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

/-! ## Explicit universal cloning, speed-limit, electroweak, Casimir & photon-sphere certificates -/

/-- Dimension $d_{\text{sym}}(2, N) = \binom{N+1}{N} = N + 1$ of the completely symmetric
    $N$-qubit subspace $\operatorname{Sym}^N(\mathbb{C}^2)$ entering Werner's 1998 optimal
    $1 \to N$ universal cloner. -/
def qubitSymmetricSubspaceDim (N : ℕ) : ℚ :=
  (N : ℚ) + 1

/-- **Werner Symmetric-Subspace Dimension Formula & Universal Arbitrary-Step Degradation Bridge
    (`werner_symmetric_subspace_dimension_and_universal_step_matches_derived`):**
    1. At $N = 2$, the symmetric subspace dimension `(qubitSymmetricSubspaceDim 2 : ℂ) = 3`
       equals the trace of the two-qubit symmetric projector `Quantum.CloningOptimality.symProj.trace = 3`
       (with `Quantum.CloningOptimality.antiProj.trace = 1`), and for every $N \neq 0$,
       Werner's symmetric-projector average formula
       $\frac{1}{2} + \frac{d_{\text{sym}}(2, N) + 1}{6 N}$ equals `wernerUniversalFidelity N`;
    2. Consolidates the $k = 1$ (Wave 24) and $k = 2$ (Wave 28) step-degradation theorems into a
       single universally-quantified arbitrary-step law for all $N \neq 0$ and $k \in \mathbb{N}$:
       $$\text{wernerUniversalFidelity } N - \text{wernerUniversalFidelity } (N + k) = \frac{k}{3 N (N + k)},$$
       $$\text{phaseCovariantFidelityOdd } N - \text{phaseCovariantFidelityOdd } (N + k) = \frac{k}{4 N (N + k)};$$
    3. Both `BuzekHilleryCeilingTest` and `CumminsNMRCloningTest` satisfy `TestablePrediction.isConsistent`. -/
theorem werner_symmetric_subspace_dimension_and_universal_step_matches_derived :
    Quantum.CloningOptimality.symProj.trace = (qubitSymmetricSubspaceDim 2 : ℂ) ∧
    Quantum.CloningOptimality.antiProj.trace = 1 ∧
    (∀ N : ℕ, N ≠ 0 →
      wernerUniversalFidelity N = 1 / 2 + (qubitSymmetricSubspaceDim N + 1) / (6 * N)) ∧
    (∀ N k : ℕ, N ≠ 0 →
      wernerUniversalFidelity N - wernerUniversalFidelity (N + k) =
        (k : ℚ) / (3 * N * (N + k)) ∧
      phaseCovariantFidelityOdd N - phaseCovariantFidelityOdd (N + k) =
        (k : ℚ) / (4 * N * (N + k))) ∧
    TestablePrediction.isConsistent (alpha := BuzekHilleryCeilingTest) ∧
    TestablePrediction.isConsistent (alpha := CumminsNMRCloningTest) := by
  refine ⟨by rw [Quantum.CloningOptimality.symProj_trace]; unfold qubitSymmetricSubspaceDim; norm_num,
    Quantum.CloningOptimality.antiProj_trace,
    fun N hN => ?_,
    fun N k hN => ?_,
    buzekHilleryCeilingTest_consistent,
    cumminsNMRCloningTest_consistent⟩
  · have hNq : (N : ℚ) ≠ 0 := Nat.cast_ne_zero.mpr hN
    unfold wernerUniversalFidelity qubitSymmetricSubspaceDim
    field_simp [hNq]
    ring
  · have hNq : (N : ℚ) ≠ 0 := Nat.cast_ne_zero.mpr hN
    have hNk : (N + k : ℕ) ≠ 0 := Nat.add_pos_left (Nat.pos_of_ne_zero hN) k |>.ne'
    have hNkq : ((N + k : ℕ) : ℚ) ≠ 0 := Nat.cast_ne_zero.mpr hNk
    unfold wernerUniversalFidelity phaseCovariantFidelityOdd
    push_cast at hNkq ⊢
    constructor
    · field_simp [hNq, hNkq]
      ring
    · field_simp [hNq, hNkq]
      ring

/-- Sharp CPTP 1→2 universal cloning ceiling `5/6`, explicit Bužek–Hillery channel
attainability, symmetric-subspace trace `Tr(P_sym) = 3 = d_sym(2, 2)`, and the
universal arbitrary-step degradation law for `1 → N` cloning. -/
def UniversalCloningCertificate : Prop :=
  ((∀ C : Quantum.UniversalCloning.Channel,
      Quantum.UniversalCloning.sixStateFidelity C ≤ ((wernerUniversalFidelity 2 : ℚ) : ℝ)) ∧
    Quantum.UniversalCloning.sixStateFidelity Quantum.UniversalCloning.bhChannel =
      ((wernerUniversalFidelity 2 : ℚ) : ℝ) ∧
    ((wernerUniversalFidelity 2 : ℚ) : ℝ) ∈
      buzek_hillery_universal_1to2_ceiling.interval ∧
    ((wernerUniversalFidelity 2 : ℚ) : ℝ) ∈
      cummins_nmr_cloning_fidelity.interval ∧
    (lamas_linares_photon_cloning_fidelity.value : ℝ) +
      lamas_linares_photon_cloning_fidelity.uncertainty <
      Quantum.UniversalCloning.sixStateFidelity Quantum.UniversalCloning.bhChannel) ∧
  (Quantum.CloningOptimality.symProj.trace = (qubitSymmetricSubspaceDim 2 : ℂ) ∧
    Quantum.CloningOptimality.antiProj.trace = 1 ∧
    (∀ N : ℕ, N ≠ 0 →
      wernerUniversalFidelity N = 1 / 2 + (qubitSymmetricSubspaceDim N + 1) / (6 * N)) ∧
    (∀ N k : ℕ, N ≠ 0 →
      wernerUniversalFidelity N - wernerUniversalFidelity (N + k) =
        (k : ℚ) / (3 * N * (N + k)) ∧
      phaseCovariantFidelityOdd N - phaseCovariantFidelityOdd (N + k) =
        (k : ℚ) / (4 * N * (N + k))) ∧
    TestablePrediction.isConsistent (alpha := BuzekHilleryCeilingTest) ∧
    TestablePrediction.isConsistent (alpha := CumminsNMRCloningTest))

theorem universal_cloning_certificate : UniversalCloningCertificate :=
  ⟨cloning_cptp_six_state_and_experiments_matches_derived,
    werner_symmetric_subspace_dimension_and_universal_step_matches_derived⟩

/-- **Continuous-Time Cosine Survival-Amplitude Orthogonality & Universal Power-Sum Recurrence Bridge
    (`mandelstam_tamm_cosine_orthogonality_and_universal_power_reciprocity_matches_derived`):**
    1. **Cosine survival-amplitude orthogonality threshold:** For any dimensionless action
       $x = \Delta E \cdot \tau / \hbar \in [0, \text{mtSaturationCoefficient}]$ that achieves
       orthogonality $\cos x \le 0$, strict positivity of $\cos$ on $(-\pi/2, \pi/2)$ forces
       $x = \text{mtSaturationCoefficient} = \pi/2$;
    2. **Universal arbitrary-exponent reciprocity & Chebyshev/Lucas recurrence (consolidating Waves 20–32):**
       For every $n \in \mathbb{N}$, $\text{mtSaturationCoefficient}^n \cdot \text{lloydCeilingCoefficient}^n = 1$
       and $S_{n+2} = (c_{\text{MT}} + c_{\text{Lloyd}})\,S_{n+1} - S_n$;
    3. All three `TestablePrediction` instances satisfy `TestablePrediction.isConsistent`. -/
theorem mandelstam_tamm_cosine_orthogonality_and_universal_power_reciprocity_matches_derived :
    Real.cos mtSaturationCoefficient = 0 ∧
    (∀ x : ℝ, 0 ≤ x → x ≤ mtSaturationCoefficient → Real.cos x ≤ 0 →
      x = mtSaturationCoefficient) ∧
    (∀ n : ℕ,
      mtSaturationCoefficient ^ n * lloydCeilingCoefficient ^ n = 1 ∧
      mtSaturationCoefficient ^ (n + 2) + lloydCeilingCoefficient ^ (n + 2) =
        (mtSaturationCoefficient + lloydCeilingCoefficient) *
          (mtSaturationCoefficient ^ (n + 1) + lloydCeilingCoefficient ^ (n + 1)) -
        (mtSaturationCoefficient ^ n + lloydCeilingCoefficient ^ n)) ∧
    TestablePrediction.isConsistent (alpha := MandelstamTammCoefficientTest) ∧
    TestablePrediction.isConsistent (alpha := MargolusLevitinCoefficientTest) ∧
    TestablePrediction.isConsistent (alpha := LloydComputationCoefficientTest) := by
  refine ⟨by unfold mtSaturationCoefficient; exact Real.cos_pi_div_two,
    fun x _ hle hcos => ?_,
    fun n => ?_,
    mandelstamTammCoefficientTest_consistent,
    margolusLevitinCoefficientTest_consistent,
    lloydComputationCoefficientTest_consistent⟩
  · by_contra hne
    have hlt : x < mtSaturationCoefficient := lt_of_le_of_ne hle hne
    have hpi : -(Real.pi / 2) < x := by
      have hp : 0 < Real.pi / 2 := div_pos Real.pi_pos (by norm_num)
      linarith
    have hlt' : x < Real.pi / 2 := by
      simpa [mtSaturationCoefficient] using hlt
    have hpos : 0 < Real.cos x := Real.cos_pos_of_mem_Ioo ⟨hpi, hlt'⟩
    linarith
  · have hprod := mt_lloyd_product_eq_one
    have hpow : mtSaturationCoefficient ^ n * lloydCeilingCoefficient ^ n = 1 := by
      rw [← mul_pow, hprod, one_pow]
    refine ⟨hpow, ?_⟩
    calc
      mtSaturationCoefficient ^ (n + 2) + lloydCeilingCoefficient ^ (n + 2)
        = (mtSaturationCoefficient + lloydCeilingCoefficient) *
            (mtSaturationCoefficient ^ (n + 1) + lloydCeilingCoefficient ^ (n + 1)) -
          (mtSaturationCoefficient * lloydCeilingCoefficient) *
            (mtSaturationCoefficient ^ n + lloydCeilingCoefficient ^ n) := by ring
      _ = (mtSaturationCoefficient + lloydCeilingCoefficient) *
            (mtSaturationCoefficient ^ (n + 1) + lloydCeilingCoefficient ^ (n + 1)) -
          (mtSaturationCoefficient ^ n + lloydCeilingCoefficient ^ n) := by
            rw [hprod, one_mul]

/-- Finite-spectrum balanced-qubit saturation of the `π/2` Mandelstam–Tamm and
Margolus–Levitin bounds, continuous-time cosine survival-amplitude orthogonality
threshold, and universal arbitrary-exponent reciprocity with the `2/π` Lloyd ceiling. -/
def QuantumSpeedLimitCertificate : Prop :=
  (‖Quantum.MargolusLevitinFinite.balancedState‖ = 1 ∧
    inner ℂ Quantum.MargolusLevitinFinite.balancedState
      (Quantum.MargolusLevitinFinite.evolve (fun i : Fin 2 => (i.val : ℝ)) 1 Real.pi
        Quantum.MargolusLevitinFinite.balancedState) = 0 ∧
    Quantum.MargolusLevitinFinite.meanEnergy
      (Quantum.MargolusLevitinFinite.populations Quantum.MargolusLevitinFinite.balancedState)
      (fun i : Fin 2 => (i.val : ℝ)) * Real.pi = mtSaturationCoefficient ∧
    mtSaturationCoefficient ∈ mandelstam_tamm_saturation_coefficient.interval ∧
    mtSaturationCoefficient ∈ margolus_levitin_saturation_coefficient.interval ∧
    TestablePrediction.isConsistent (alpha := MandelstamTammCoefficientTest) ∧
    TestablePrediction.isConsistent (alpha := MargolusLevitinCoefficientTest)) ∧
  (Real.cos mtSaturationCoefficient = 0 ∧
    (∀ x : ℝ, 0 ≤ x → x ≤ mtSaturationCoefficient → Real.cos x ≤ 0 →
      x = mtSaturationCoefficient) ∧
    (∀ n : ℕ,
      mtSaturationCoefficient ^ n * lloydCeilingCoefficient ^ n = 1 ∧
      mtSaturationCoefficient ^ (n + 2) + lloydCeilingCoefficient ^ (n + 2) =
        (mtSaturationCoefficient + lloydCeilingCoefficient) *
          (mtSaturationCoefficient ^ (n + 1) + lloydCeilingCoefficient ^ (n + 1)) -
        (mtSaturationCoefficient ^ n + lloydCeilingCoefficient ^ n)) ∧
    TestablePrediction.isConsistent (alpha := MandelstamTammCoefficientTest) ∧
    TestablePrediction.isConsistent (alpha := MargolusLevitinCoefficientTest) ∧
    TestablePrediction.isConsistent (alpha := LloydComputationCoefficientTest))

theorem quantum_speed_limit_certificate : QuantumSpeedLimitCertificate :=
  ⟨qsl_balanced_qubit_saturation_matches_derived,
    mandelstam_tamm_cosine_orthogonality_and_universal_power_reciprocity_matches_derived⟩

open ElectroweakHiggs in
/-- First-principles `SU(2)_L × U(1)_Y → U(1)_EM` complex doublet Higgs mechanism:
unbroken electric charge `Q = T³ + Y`, `4×4` gauge boson mass-squared matrix
diagonalization via the orthogonal Weinberg rotation, custodial `ρ = 1`, and
empirical bridge to `WBosonMassTest`, `ZBosonMassTest`, `HiggsMassTest`, and `HiggsVEVTest`. -/
def ElectroweakHiggsCertificate : Prop :=
  electricChargeGen.mulVec (unitaryGaugeVEV (higgs_vev.value : ℝ)) = 0 ∧
  (weinbergRotation empiricalWeakCoupling_g empiricalHyperchargeCoupling_g').transpose *
    gaugeMassSqMatrix empiricalWeakCoupling_g empiricalHyperchargeCoupling_g'
      (higgs_vev.value : ℝ) *
    weinbergRotation empiricalWeakCoupling_g empiricalHyperchargeCoupling_g' =
      physicalGaugeMassSqMatrix empiricalWeakCoupling_g empiricalHyperchargeCoupling_g'
        (higgs_vev.value : ℝ) ∧
  rhoParameter empiricalWeakCoupling_g empiricalHyperchargeCoupling_g'
    (higgs_vev.value : ℝ) = 1 ∧
  sinWeinberg empiricalWeakCoupling_g empiricalHyperchargeCoupling_g' ^ 2 ∈
    Set.Icc (22337 / 100000 : ℝ) (22339 / 100000) ∧
  empiricalWeakCoupling_g ∈ Set.Icc (652 / 1000 : ℝ) (653 / 1000) ∧
  empiricalHyperchargeCoupling_g' ∈ Set.Icc (350 / 1000 : ℝ) (351 / 1000) ∧
  empiricalQuarticCoupling_lambda ∈ Set.Icc (129 / 1000 : ℝ) (130 / 1000) ∧
  TestablePrediction.isConsistent (alpha := WBosonMassTest) ∧
  TestablePrediction.isConsistent (alpha := ZBosonMassTest) ∧
  TestablePrediction.isConsistent (alpha := HiggsMassTest) ∧
  TestablePrediction.isConsistent (alpha := HiggsVEVTest)

theorem electroweak_higgs_certificate : ElectroweakHiggsCertificate :=
  ElectroweakHiggs.electroweak_keystone_master_bridge

/-- **Universal Casimir Plate-Dilation & Reversible Areal Work Lemma:**
    Consolidates the $d \mapsto k \cdot d$ ($k = 2, 3, 4, 5, 6, \dots$) wave-sweep instances into
    a single universally quantified theorem for every nonzero scale factor $k \neq 0$. -/
theorem casimir_qft_universal_dilation_and_areal_work (ℏ c d k : ℝ) (hd : d ≠ 0) (hk : k ≠ 0) :
    cas_qhe_w5_casimirEnergyPerAreaQFT ℏ c (k * d) =
      cas_qhe_w5_casimirEnergyPerAreaQFT ℏ c d / k ^ 3 ∧
    casimirPressureQFT ℏ c (k * d) = casimirPressureQFT ℏ c d / k ^ 4 ∧
    cas_qhe_w5_casimirEnergyPerAreaQFT ℏ c (k * d) -
      cas_qhe_w5_casimirEnergyPerAreaQFT ℏ c d =
      ((k ^ 3 - 1) / (3 * k ^ 3)) * d * casimirPressureQFT ℏ c d := by
  have hd3 : d ^ 3 ≠ 0 := pow_ne_zero 3 hd
  have hd4 : d ^ 4 ≠ 0 := pow_ne_zero 4 hd
  have hk3 : k ^ 3 ≠ 0 := pow_ne_zero 3 hk
  have hk4 : k ^ 4 ≠ 0 := pow_ne_zero 4 hk
  refine ⟨?_, ?_, ?_⟩
  · unfold cas_qhe_w5_casimirEnergyPerAreaQFT
    field_simp [hd3, hk3]
  · unfold casimirPressureQFT
    field_simp [hd4, hk4]
  · unfold cas_qhe_w5_casimirEnergyPerAreaQFT casimirPressureQFT
    field_simp [hd, hd3, hd4, hk3]
    ring

/-- **First-Principles Casimir Zeta Mode-Sum, Calculus Derivative & Universal Dilation Bridge
    (`casimir_zeta_mode_sum_and_universal_dilation_matches_derived`):**
    Connects `CasimirQHETest.lean` directly to `PhysProof.Physics.Quantum.CasimirModeSum`:
    1. Mathlib's Riemann zeta analytic continuation gives $\operatorname{Re}\zeta(-3) = 1/120$
       and $\operatorname{Re}\zeta(-1) = -1/12$, and the 1D Dirichlet modes $k_n(d) = n\pi/d$
       vanish at $x = d$ with uniform spacing $\pi/d$;
    2. Multiplying the transverse two-polarization prefactor $-\frac{\pi^2 \hbar c}{6\,d^3}$
       by $\operatorname{Re}\zeta(-3) = 1/120$ reproduces `cas_qhe_w5_casimirEnergyPerAreaQFT ℏ c d`
       ($-\frac{\pi^2 \hbar c}{720\,d^3}$), and its exact calculus derivative (`HasDerivAt`)
       with respect to $d$ equals `casimirPressureQFT ℏ c d` ($+\frac{\pi^2 \hbar c}{240\,d^4}$);
    3. For every nonzero scale factor $k \neq 0$ and separation $d \neq 0$, the universal dilation
       and reversible areal-work laws hold simultaneously, alongside `CasimirEffectTest` and
       `CasimirLamoreauxTest` consistency. -/
theorem casimir_zeta_mode_sum_and_universal_dilation_matches_derived :
    (riemannZeta (-3 : ℂ)).re = 1 / 120 ∧
    (riemannZeta (-1 : ℂ)).re = -1 / 12 ∧
    (∀ d : ℝ, d ≠ 0 → ∀ n : ℕ,
      Physics.Quantum.CasimirModeSum.dirichletStandingWave d n d = 0 ∧
      Physics.Quantum.CasimirModeSum.dirichletModeWavenumber d (n + 1) -
        Physics.Quantum.CasimirModeSum.dirichletModeWavenumber d n = Real.pi / d) ∧
    (∀ ℏ c d : ℝ,
      Physics.Quantum.CasimirModeSum.casimirEnergyPerAreaFromZeta ℏ c d =
        cas_qhe_w5_casimirEnergyPerAreaQFT ℏ c d ∧
      Physics.Quantum.CasimirModeSum.casimirAttractivePressureMagnitude ℏ c d =
        casimirPressureQFT ℏ c d) ∧
    (∀ ℏ c d : ℝ, d ≠ 0 →
      HasDerivAt (cas_qhe_w5_casimirEnergyPerAreaQFT ℏ c) (casimirPressureQFT ℏ c d) d) ∧
    (∀ ℏ c d k : ℝ, d ≠ 0 → k ≠ 0 →
      cas_qhe_w5_casimirEnergyPerAreaQFT ℏ c (k * d) =
        cas_qhe_w5_casimirEnergyPerAreaQFT ℏ c d / k ^ 3 ∧
      casimirPressureQFT ℏ c (k * d) = casimirPressureQFT ℏ c d / k ^ 4 ∧
      cas_qhe_w5_casimirEnergyPerAreaQFT ℏ c (k * d) -
        cas_qhe_w5_casimirEnergyPerAreaQFT ℏ c d =
        ((k ^ 3 - 1) / (3 * k ^ 3)) * d * casimirPressureQFT ℏ c d) ∧
    TestablePrediction.isConsistent (alpha := CasimirEffectTest) ∧
    TestablePrediction.isConsistent (alpha := CasimirLamoreauxTest) := by
  refine ⟨Physics.Quantum.CasimirModeSum.riemannZeta_neg_three_re,
    Physics.Quantum.CasimirModeSum.riemannZeta_neg_one_re,
    fun d hd n =>
      ⟨Physics.Quantum.CasimirModeSum.dirichletStandingWave_zero_right d hd n,
       Physics.Quantum.CasimirModeSum.dirichletModeWavenumber_spacing d n⟩,
    fun ℏ c d => ?_,
    fun ℏ c d hd => ?_,
    casimir_qft_universal_dilation_and_areal_work,
    casimirEffectTest_consistent,
    casimirLamoreauxTest_consistent⟩
  · constructor
    · rw [Physics.Quantum.CasimirModeSum.casimirEnergyPerAreaFromZeta_eq]
      unfold cas_qhe_w5_casimirEnergyPerAreaQFT
      ring
    · rw [Physics.Quantum.CasimirModeSum.casimirAttractivePressureMagnitude_eq]
      rfl
  · have hfun : cas_qhe_w5_casimirEnergyPerAreaQFT ℏ c =
        Physics.Quantum.CasimirModeSum.casimirEnergyPerAreaFromZeta ℏ c := by
      ext x
      rw [Physics.Quantum.CasimirModeSum.casimirEnergyPerAreaFromZeta_eq]
      unfold cas_qhe_w5_casimirEnergyPerAreaQFT
      ring
    have hval : casimirPressureQFT ℏ c d =
        -Physics.Quantum.CasimirModeSum.casimirPressureFromZeta ℏ c d := by
      unfold casimirPressureQFT Physics.Quantum.CasimirModeSum.casimirPressureFromZeta
      ring
    rw [hfun, hval]
    exact Physics.Quantum.CasimirModeSum.hasDerivAt_casimirEnergyPerAreaFromZeta ℏ c d hd

/-- First-principles 1D Dirichlet mode quantization, Mathlib Riemann zeta analytic
continuation `Re ζ(-3) = 1/120`, Casimir energy `-π²ℏc/(720 d³)` and `HasDerivAt`
pressure `+π²ℏc/(240 d⁴)` derivative bridge, and universal arbitrary-scale dilation. -/
def CasimirModeSumCertificate : Prop :=
  (riemannZeta (-3 : ℂ)).re = 1 / 120 ∧
  (riemannZeta (-1 : ℂ)).re = -1 / 12 ∧
  (∀ d : ℝ, d ≠ 0 → ∀ n : ℕ,
    Physics.Quantum.CasimirModeSum.dirichletStandingWave d n d = 0 ∧
    Physics.Quantum.CasimirModeSum.dirichletModeWavenumber d (n + 1) -
      Physics.Quantum.CasimirModeSum.dirichletModeWavenumber d n = Real.pi / d) ∧
  (∀ ℏ c d : ℝ,
    Physics.Quantum.CasimirModeSum.casimirEnergyPerAreaFromZeta ℏ c d =
      cas_qhe_w5_casimirEnergyPerAreaQFT ℏ c d ∧
    Physics.Quantum.CasimirModeSum.casimirAttractivePressureMagnitude ℏ c d =
      casimirPressureQFT ℏ c d) ∧
  (∀ ℏ c d : ℝ, d ≠ 0 →
    HasDerivAt (cas_qhe_w5_casimirEnergyPerAreaQFT ℏ c) (casimirPressureQFT ℏ c d) d) ∧
  (∀ ℏ c d k : ℝ, d ≠ 0 → k ≠ 0 →
    cas_qhe_w5_casimirEnergyPerAreaQFT ℏ c (k * d) =
      cas_qhe_w5_casimirEnergyPerAreaQFT ℏ c d / k ^ 3 ∧
    casimirPressureQFT ℏ c (k * d) = casimirPressureQFT ℏ c d / k ^ 4 ∧
    cas_qhe_w5_casimirEnergyPerAreaQFT ℏ c (k * d) -
      cas_qhe_w5_casimirEnergyPerAreaQFT ℏ c d =
      ((k ^ 3 - 1) / (3 * k ^ 3)) * d * casimirPressureQFT ℏ c d) ∧
  TestablePrediction.isConsistent (alpha := CasimirEffectTest) ∧
  TestablePrediction.isConsistent (alpha := CasimirLamoreauxTest)

theorem casimir_mode_sum_certificate : CasimirModeSumCertificate :=
  casimir_zeta_mode_sum_and_universal_dilation_matches_derived

/-- **First-Principles Schwarzschild Null-Geodesic Photon Sphere, Global Barrier Maximum &
    Critical Impact Parameter Bridge (`schwarzschild_geodesic_photon_sphere_extremum_matches_derived`):**
    Closes the null-geodesic derivation gap noted in `kerr_shadow_coefficient_matches_derived` by
    connecting `BlackHoleShadowTest.lean` directly to `PhysProof.Physics.Gravity.PhotonSphere`:
    1. For every $M \in \mathbb{R}$ and $r \neq 0$, the Schwarzschild null effective potential
       $V_{\text{eff}}(M, r) = (1 - 2M/r)/r^2$ has exact calculus derivative
       `HasDerivAt` equal to $\frac{2(3M - r)}{r^4}$, which vanishes if and only if $r = 3M$
       (`photonSphereRadius M`);
    2. For every $M > 0$ and $r > 0$, $V_{\text{eff}}(M, r) \le V_{\text{eff}}(M, 3M) = \frac{1}{27 M^2}$,
       and the squared critical impact parameter $b_{\text{crit}}(M)^2 = (\sqrt{27}\,M)^2$ equals the
       reciprocal $1 / V_{\text{eff}}(M, 3M) = 27 M^2$;
    3. At unit gravitational radius ($M = 1$), `criticalImpactParameter 1 = Real.sqrt 27 = 3 * Real.sqrt 3`
       lies inside `kerr_shadow_radius_coefficient.interval` (`[5.191, 5.201]`), and the shadow angular
       diameter $\theta_{\text{sh}}(M, D) = 2 b_{\text{crit}}(M) / D$ obeys the universal mass-distance
       scaling law $\theta_{\text{sh}}(\alpha M, \beta D) = (\alpha / \beta)\,\theta_{\text{sh}}(M, D)$
       for all $\beta \neq 0$, alongside `EHTM872019Test`, `EHTSgrA2022Test`, and
       `KerrShadowCoefficientTest` consistency. -/
theorem schwarzschild_geodesic_photon_sphere_extremum_matches_derived :
    (∀ M r : ℝ, r ≠ 0 →
      HasDerivAt (Physics.Gravity.PhotonSphere.schwarzschildNullPotential M)
        (Physics.Gravity.PhotonSphere.schwarzschildNullPotentialDeriv M r) r ∧
      (Physics.Gravity.PhotonSphere.schwarzschildNullPotentialDeriv M r = 0 ↔
        r = Physics.Gravity.PhotonSphere.photonSphereRadius M)) ∧
    (∀ M r : ℝ, 0 < M → 0 < r →
      Physics.Gravity.PhotonSphere.schwarzschildNullPotential M r ≤
        Physics.Gravity.PhotonSphere.schwarzschildNullPotential M
          (Physics.Gravity.PhotonSphere.photonSphereRadius M) ∧
      Physics.Gravity.PhotonSphere.schwarzschildNullPotential M
        (Physics.Gravity.PhotonSphere.photonSphereRadius M) = 1 / (27 * M ^ 2) ∧
      (Physics.Gravity.PhotonSphere.criticalImpactParameter M) ^ 2 =
        Physics.Gravity.PhotonSphere.criticalImpactParameterSq M) ∧
    Physics.Gravity.PhotonSphere.criticalImpactParameter 1 = 3 * Real.sqrt 3 ∧
    Physics.Gravity.PhotonSphere.criticalImpactParameter 1 ∈
      kerr_shadow_radius_coefficient.interval ∧
    (∀ M D α β : ℝ, β ≠ 0 →
      Physics.Gravity.PhotonSphere.shadowAngularDiameter (α * M) (β * D) =
        (α / β) * Physics.Gravity.PhotonSphere.shadowAngularDiameter M D) ∧
    TestablePrediction.isConsistent (alpha := EHTM872019Test) ∧
    TestablePrediction.isConsistent (alpha := EHTSgrA2022Test) ∧
    TestablePrediction.isConsistent (alpha := KerrShadowCoefficientTest) := by
  refine ⟨fun M r hr =>
      ⟨Physics.Gravity.PhotonSphere.hasDerivAt_schwarzschildNullPotential M r hr,
       Physics.Gravity.PhotonSphere.schwarzschildNullPotentialDeriv_eq_zero_iff M r hr⟩,
    fun M r hM hr =>
      ⟨Physics.Gravity.PhotonSphere.schwarzschildNullPotential_le_peak M r hM hr,
       Physics.Gravity.PhotonSphere.schwarzschildNullPotential_at_photonSphere M (ne_of_gt hM),
       Physics.Gravity.PhotonSphere.criticalImpactParameter_sq_eq M (ne_of_gt hM)⟩,
    by simpa using Physics.Gravity.PhotonSphere.criticalImpactParameter_eq_three_sqrt_three 1,
    ?_,
    fun M D α β hβ =>
      (Physics.Gravity.PhotonSphere.shadowAngularDiameter_universal_scaling M D α β hβ).1,
    ehtM872019Test_consistent,
    ehtSgrA2022Test_consistent,
    kerrShadowCoefficientTest_consistent⟩
  have h1 : Physics.Gravity.PhotonSphere.criticalImpactParameter 1 = Real.sqrt 27 := by
    unfold Physics.Gravity.PhotonSphere.criticalImpactParameter
    ring
  rw [h1]
  have hband := kerr_shadow_coefficient_in_measured_sigma_band
  rw [Set.mem_Icc] at hband
  unfold Measurement.interval kerr_shadow_radius_coefficient
  rw [Set.mem_Icc]
  push_cast
  constructor <;> linarith [hband.1, hband.2]

/-- First-principles Schwarzschild null-geodesic effective potential
`V_eff(M, r) = (1 - 2M/r)/r²`, `HasDerivAt` critical point `r_ph = 3M`, global barrier
maximum `V_eff(M, r) ≤ 1/(27 M²)`, and critical impact parameter `b_crit = √27 M = 3√3 M`. -/
def PhotonSphereShadowCertificate : Prop :=
  (∀ M r : ℝ, r ≠ 0 →
    HasDerivAt (Physics.Gravity.PhotonSphere.schwarzschildNullPotential M)
      (Physics.Gravity.PhotonSphere.schwarzschildNullPotentialDeriv M r) r ∧
    (Physics.Gravity.PhotonSphere.schwarzschildNullPotentialDeriv M r = 0 ↔
      r = Physics.Gravity.PhotonSphere.photonSphereRadius M)) ∧
  (∀ M r : ℝ, 0 < M → 0 < r →
    Physics.Gravity.PhotonSphere.schwarzschildNullPotential M r ≤
      Physics.Gravity.PhotonSphere.schwarzschildNullPotential M
        (Physics.Gravity.PhotonSphere.photonSphereRadius M) ∧
    Physics.Gravity.PhotonSphere.schwarzschildNullPotential M
      (Physics.Gravity.PhotonSphere.photonSphereRadius M) = 1 / (27 * M ^ 2) ∧
    (Physics.Gravity.PhotonSphere.criticalImpactParameter M) ^ 2 =
      Physics.Gravity.PhotonSphere.criticalImpactParameterSq M) ∧
  Physics.Gravity.PhotonSphere.criticalImpactParameter 1 = 3 * Real.sqrt 3 ∧
  Physics.Gravity.PhotonSphere.criticalImpactParameter 1 ∈
    kerr_shadow_radius_coefficient.interval ∧
  (∀ M D α β : ℝ, β ≠ 0 →
    Physics.Gravity.PhotonSphere.shadowAngularDiameter (α * M) (β * D) =
      (α / β) * Physics.Gravity.PhotonSphere.shadowAngularDiameter M D) ∧
  TestablePrediction.isConsistent (alpha := EHTM872019Test) ∧
  TestablePrediction.isConsistent (alpha := EHTSgrA2022Test) ∧
  TestablePrediction.isConsistent (alpha := KerrShadowCoefficientTest)

theorem photon_sphere_shadow_certificate : PhotonSphereShadowCertificate :=
  schwarzschild_geodesic_photon_sphere_extremum_matches_derived

/-- Quadratic Casimir $C_2(\mathrm{Adj}(SU(N_c))) = N_c$ of the adjoint representation of $SU(N_c)$. -/
def suNAdjointCasimir (Nc : ℝ) : ℝ := Nc

/-- Fundamental Dynkin index $T(\mathrm{Fund}(SU(N_c))) = 1/2$ for Dirac fermions in the
    fundamental representation of $SU(N_c)$. -/
noncomputable def suNFundamentalDynkinIndex : ℝ := 1 / 2

/-- Gross–Wilczek–Politzer 1-loop $SU(N_c)$ beta-function coefficient with $N_f$ fundamental
    Dirac quark flavors:
    $$b_0(N_c, N_f) = \frac{11}{3} C_2(\mathrm{Adj}) - \frac{4}{3} T(\mathrm{Fund}) N_f
      = \frac{11 N_c - 2 N_f}{3}.$$ -/
noncomputable def qcdOneLoopBeta0 (Nc Nf : ℝ) : ℝ :=
  (11 / 3) * suNAdjointCasimir Nc - (4 / 3) * suNFundamentalDynkinIndex * Nf

/-- One-loop renormalization-group evolution of the inverse strong coupling $\alpha_s^{-1}(\mu)$
    from reference scale $\mu_0$ to scale $\mu$:
    $$\alpha_s^{-1}(\mu) = \alpha_s^{-1}(\mu_0) + \frac{b_0(N_c, N_f)}{2\pi} \ln(\mu / \mu_0).$$ -/
noncomputable def oneLoopAlphaInv (α0_inv Nc Nf μ0 μ : ℝ) : ℝ :=
  α0_inv + (qcdOneLoopBeta0 Nc Nf / (2 * Real.pi)) * Real.log (μ / μ0)

/-- **First-Principles QCD One-Loop Beta Function with Quark Flavors, Calculus RG Differential
    Equation & Universal Transitivity Bridge (`qcd_one_loop_rg_calculus_and_flavor_threshold_matches_derived`):**
    Closes the quark-loop derivation gap noted in `AsymptoticFreedomTest.lean`:
    1. Derives $b_0(N_c, N_f) = (11 N_c - 2 N_f)/3$ from `suNAdjointCasimir` and
       `suNFundamentalDynkinIndex` and proves the exact asymptotic-freedom flavor threshold
       $b_0(N_c, N_f) > 0 \iff 2 N_f < 11 N_c$ ($N_f \le 16$ for $N_c = 3$);
    2. Proves that the $N_f = 0$ pure-gauge limit reproduces `Constructive.betaCoefficient_SUN N`
       and evaluates $b_0(3, 0) = 11$, $b_0(3, 5) = 23/3$, and $b_0(3, 6) = 7$;
    3. Proves via calculus (`HasDerivAt`) that `oneLoopAlphaInv` satisfies the exact RG
       differential equation $\frac{d}{d\mu}\alpha_s^{-1}(\mu) = \frac{b_0(N_c, N_f)}{2\pi \mu}$
       for all $\mu_0, \mu > 0$, together with universal 1-loop RG transitivity across arbitrary
       positive energy scales $\mu_1, \mu_2, \mu_3 > 0$, and bridges the $N_c=3, N_f=5$ shift
       from $M_Z$ to $1\,\text{TeV}$ to `alpha_s_one_loop_slope_lock` and `AsymptoticFreedomTest`. -/
theorem qcd_one_loop_rg_calculus_and_flavor_threshold_matches_derived :
    (∀ Nc Nf : ℝ,
      qcdOneLoopBeta0 Nc Nf = (11 * Nc - 2 * Nf) / 3 ∧
      (0 < qcdOneLoopBeta0 Nc Nf ↔ 2 * Nf < 11 * Nc)) ∧
    (∀ N : ℕ,
      qcdOneLoopBeta0 (N : ℝ) 0 / (16 * Real.pi ^ 2) =
        Constructive.betaCoefficient_SUN N) ∧
    qcdOneLoopBeta0 3 0 = 11 ∧
    qcdOneLoopBeta0 3 5 = 23 / 3 ∧
    qcdOneLoopBeta0 3 6 = 7 ∧
    (∀ α0_inv Nc Nf μ0 μ : ℝ, 0 < μ0 → 0 < μ →
      HasDerivAt (oneLoopAlphaInv α0_inv Nc Nf μ0)
        (qcdOneLoopBeta0 Nc Nf / (2 * Real.pi * μ)) μ) ∧
    (∀ α0_inv Nc Nf μ1 μ2 μ3 : ℝ, 0 < μ1 → 0 < μ2 → 0 < μ3 →
      oneLoopAlphaInv (oneLoopAlphaInv α0_inv Nc Nf μ1 μ2) Nc Nf μ2 μ3 =
        oneLoopAlphaInv α0_inv Nc Nf μ1 μ3) ∧
    oneLoopAlphaInv 0 3 5 9119 100000 ∈ Set.Icc (27 / 10 : ℝ) (63 / 20) ∧
    ((alpha_s_1tev.value : ℝ)⁻¹ - (alpha_s_mz.value : ℝ)⁻¹) ∈
      Set.Icc (27 / 10 : ℝ) (63 / 20) ∧
    TestablePrediction.isConsistent (alpha := AsymptoticFreedomTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_,
    alpha_s_one_loop_slope_lock.1, asymptoticFreedomTest_consistent⟩
  · intro Nc Nf
    have hEq : qcdOneLoopBeta0 Nc Nf = (11 * Nc - 2 * Nf) / 3 := by
      unfold qcdOneLoopBeta0 suNAdjointCasimir suNFundamentalDynkinIndex
      ring
    refine ⟨hEq, ?_⟩
    rw [hEq]
    constructor <;> intro h <;> linarith
  · intro N
    unfold qcdOneLoopBeta0 suNAdjointCasimir suNFundamentalDynkinIndex
      Constructive.betaCoefficient_SUN
    ring
  · unfold qcdOneLoopBeta0 suNAdjointCasimir suNFundamentalDynkinIndex; norm_num
  · unfold qcdOneLoopBeta0 suNAdjointCasimir suNFundamentalDynkinIndex; norm_num
  · unfold qcdOneLoopBeta0 suNAdjointCasimir suNFundamentalDynkinIndex; norm_num
  · intro α0_inv Nc Nf μ0 μ hμ0 hμ
    have hμ0_ne : μ0 ≠ 0 := ne_of_gt hμ0
    have hμ_ne : μ ≠ 0 := ne_of_gt hμ
    have hdiv : HasDerivAt (fun x : ℝ => x / μ0) (1 / μ0) μ := by
      simpa using (hasDerivAt_id μ).div_const μ0
    have hlog : HasDerivAt (fun x : ℝ => Real.log (x / μ0)) ((μ / μ0)⁻¹ * (1 / μ0)) μ := by
      simpa [Function.comp_def] using
        (Real.hasDerivAt_log (div_ne_zero hμ_ne hμ0_ne)).comp μ hdiv
    have hmul : HasDerivAt (oneLoopAlphaInv α0_inv Nc Nf μ0)
        ((qcdOneLoopBeta0 Nc Nf / (2 * Real.pi)) * ((μ / μ0)⁻¹ * (1 / μ0))) μ := by
      unfold oneLoopAlphaInv
      simpa using (hlog.const_mul (qcdOneLoopBeta0 Nc Nf / (2 * Real.pi))).const_add α0_inv
    convert hmul using 1
    field_simp
  · intro α0_inv Nc Nf μ1 μ2 μ3 hμ1 hμ2 hμ3
    have hμ1_ne : μ1 ≠ 0 := ne_of_gt hμ1
    have hμ2_ne : μ2 ≠ 0 := ne_of_gt hμ2
    have hμ3_ne : μ3 ≠ 0 := ne_of_gt hμ3
    unfold oneLoopAlphaInv
    have hprod : (μ2 / μ1) * (μ3 / μ2) = μ3 / μ1 := by
      field_simp
    have hlog : Real.log (μ2 / μ1) + Real.log (μ3 / μ2) = Real.log (μ3 / μ1) := by
      rw [← Real.log_mul (div_ne_zero hμ2_ne hμ1_ne) (div_ne_zero hμ3_ne hμ2_ne), hprod]
    calc α0_inv + qcdOneLoopBeta0 Nc Nf / (2 * Real.pi) * Real.log (μ2 / μ1) +
          qcdOneLoopBeta0 Nc Nf / (2 * Real.pi) * Real.log (μ3 / μ2)
        = α0_inv + qcdOneLoopBeta0 Nc Nf / (2 * Real.pi) *
            (Real.log (μ2 / μ1) + Real.log (μ3 / μ2)) := by ring
      _ = α0_inv + qcdOneLoopBeta0 Nc Nf / (2 * Real.pi) * Real.log (μ3 / μ1) := by
          rw [hlog]
  · have hb : qcdOneLoopBeta0 3 5 / (2 * Real.pi) = 23 / (6 * Real.pi) := by
      unfold qcdOneLoopBeta0 suNAdjointCasimir suNFundamentalDynkinIndex
      ring
    unfold oneLoopAlphaInv
    rw [zero_add, hb]
    exact alpha_s_one_loop_slope_lock.2

/-- First-principles Gross–Wilczek–Politzer 1-loop QCD beta function with $N_f$ quark flavors,
    exact flavor threshold $2 N_f < 11 N_c$, calculus RG differential equation, and universal
    multi-scale transitivity. -/
def QCDAsymptoticFreedomCertificate : Prop :=
  (∀ Nc Nf : ℝ,
    qcdOneLoopBeta0 Nc Nf = (11 * Nc - 2 * Nf) / 3 ∧
    (0 < qcdOneLoopBeta0 Nc Nf ↔ 2 * Nf < 11 * Nc)) ∧
  (∀ N : ℕ,
    qcdOneLoopBeta0 (N : ℝ) 0 / (16 * Real.pi ^ 2) =
      Constructive.betaCoefficient_SUN N) ∧
  qcdOneLoopBeta0 3 0 = 11 ∧
  qcdOneLoopBeta0 3 5 = 23 / 3 ∧
  qcdOneLoopBeta0 3 6 = 7 ∧
  (∀ α0_inv Nc Nf μ0 μ : ℝ, 0 < μ0 → 0 < μ →
    HasDerivAt (oneLoopAlphaInv α0_inv Nc Nf μ0)
      (qcdOneLoopBeta0 Nc Nf / (2 * Real.pi * μ)) μ) ∧
  (∀ α0_inv Nc Nf μ1 μ2 μ3 : ℝ, 0 < μ1 → 0 < μ2 → 0 < μ3 →
    oneLoopAlphaInv (oneLoopAlphaInv α0_inv Nc Nf μ1 μ2) Nc Nf μ2 μ3 =
      oneLoopAlphaInv α0_inv Nc Nf μ1 μ3) ∧
  oneLoopAlphaInv 0 3 5 9119 100000 ∈ Set.Icc (27 / 10 : ℝ) (63 / 20) ∧
  ((alpha_s_1tev.value : ℝ)⁻¹ - (alpha_s_mz.value : ℝ)⁻¹) ∈
    Set.Icc (27 / 10 : ℝ) (63 / 20) ∧
  TestablePrediction.isConsistent (alpha := AsymptoticFreedomTest)

theorem qcd_asymptotic_freedom_certificate : QCDAsymptoticFreedomCertificate :=
  qcd_one_loop_rg_calculus_and_flavor_threshold_matches_derived

/-- Schwarzschild surface gravity $\kappa(M) = \frac{1}{4M} = \frac{1}{2 R_s(M)}$ in natural
    units ($G = c = \hbar = k_B = 1$). -/
noncomputable def schwarzschildSurfaceGravity (M : ℝ) : ℝ :=
  1 / (4 * M)

/-- Hawking horizon temperature $T_H(M) = \frac{\kappa(M)}{2\pi} = \frac{1}{8\pi M}$ in natural
    units. -/
noncomputable def hawkingTemperature (M : ℝ) : ℝ :=
  schwarzschildSurfaceGravity M / (2 * Real.pi)

/-- **First Law of Black Hole Thermodynamics, Smarr Horizon Identity & Universal Mass-Dilation
    Bridge (`bekenstein_hawking_first_law_and_universal_scaling_matches_derived`):**
    1. Proves via calculus (`HasDerivAt`) that the Bekenstein–Hawking entropy
       $S_{\text{BH}}(M) = 4\pi M^2 = A(M)/4$ has exact mass derivative
       $\frac{d S_{\text{BH}}}{dM} = 8\pi M$;
    2. Proves the Clausius–Hawking First Law of Black Hole Mechanics
       $\frac{d S_{\text{BH}}}{dM} = \frac{1}{T_H(M)}$ and the Smarr relation
       $2 T_H(M) S_{\text{BH}}(M) = M$ for all $M \neq 0$;
    3. Proves universal quadratic mass dilation $S_{\text{BH}}(k M) = k^2 S_{\text{BH}}(M)$ and
       $A(k M) = k^2 A(M)$ (consolidating all `_w*` mass-rescaling waves in `BekensteinTest.lean`),
       together with the Hawking merger area-theorem identity and `SgrABekensteinTest`,
       `M87BekensteinTest`, and `Holography.HawkingRadiatedEnergyTest` consistency. -/
theorem bekenstein_hawking_first_law_and_universal_scaling_matches_derived :
    (∀ M : ℝ,
      HasDerivAt bekensteinHawkingEntropy (8 * Real.pi * M) M ∧
      bekensteinHawkingEntropy M = schwarzschildHorizonArea M / 4) ∧
    (∀ M : ℝ, M ≠ 0 →
      8 * Real.pi * M = 1 / hawkingTemperature M ∧
      2 * hawkingTemperature M * bekensteinHawkingEntropy M = M) ∧
    (∀ k M : ℝ,
      bekensteinHawkingEntropy (k * M) = k ^ 2 * bekensteinHawkingEntropy M ∧
      schwarzschildHorizonArea (k * M) = k ^ 2 * schwarzschildHorizonArea M) ∧
    (∀ m₁ m₂ : ℝ,
      Holography.hawk_rad_s987_minRemnantMass m₁ m₂ +
        Holography.radiatedEnergyBound m₁ m₂ = m₁ + m₂ ∧
      schwarzschildHorizonArea (Holography.hawk_rad_s987_minRemnantMass m₁ m₂) =
        schwarzschildHorizonArea m₁ + schwarzschildHorizonArea m₂) ∧
    TestablePrediction.isConsistent (alpha := SgrABekensteinTest) ∧
    TestablePrediction.isConsistent (alpha := M87BekensteinTest) ∧
    TestablePrediction.isConsistent (alpha := Holography.HawkingRadiatedEnergyTest) := by
  refine ⟨?_, ?_, ?_,
    Holography.hawk_rad_s987_min_remnant_mass_and_horizon_area_matches_derived.1,
    sgrABekensteinTest_consistent,
    m87BekensteinTest_consistent,
    Holography.hawkingRadiatedEnergyTest_consistent⟩
  · intro M
    refine ⟨?_, bekensteinHawking_eq_area_div_four M⟩
    unfold bekensteinHawkingEntropy
    have hsq : HasDerivAt (fun x : ℝ => x ^ 2) (2 * M) M := by
      simpa using hasDerivAt_pow 2 M
    have hmul := hsq.const_mul (4 * Real.pi)
    convert hmul using 1
    ring
  · intro M hM
    have hpi : Real.pi ≠ 0 := ne_of_gt Real.pi_pos
    unfold hawkingTemperature schwarzschildSurfaceGravity bekensteinHawkingEntropy
    constructor
    · field_simp; ring
    · field_simp
  · intro k M
    unfold bekensteinHawkingEntropy schwarzschildHorizonArea schwarzschildRadius
    constructor <;> ring

/-- First Law of Black Hole Mechanics $dS_{\text{BH}}/dM = 8\pi M = 1/T_H(M)$, Smarr identity
    $2 T_H(M) S_{\text{BH}}(M) = M$, universal quadratic horizon scaling, and Hawking merger
    area saturation. -/
def BlackHoleThermodynamicsCertificate : Prop :=
  (∀ M : ℝ,
    HasDerivAt bekensteinHawkingEntropy (8 * Real.pi * M) M ∧
    bekensteinHawkingEntropy M = schwarzschildHorizonArea M / 4) ∧
  (∀ M : ℝ, M ≠ 0 →
    8 * Real.pi * M = 1 / hawkingTemperature M ∧
    2 * hawkingTemperature M * bekensteinHawkingEntropy M = M) ∧
  (∀ k M : ℝ,
    bekensteinHawkingEntropy (k * M) = k ^ 2 * bekensteinHawkingEntropy M ∧
    schwarzschildHorizonArea (k * M) = k ^ 2 * schwarzschildHorizonArea M) ∧
  (∀ m₁ m₂ : ℝ,
    Holography.hawk_rad_s987_minRemnantMass m₁ m₂ +
      Holography.radiatedEnergyBound m₁ m₂ = m₁ + m₂ ∧
    schwarzschildHorizonArea (Holography.hawk_rad_s987_minRemnantMass m₁ m₂) =
      schwarzschildHorizonArea m₁ + schwarzschildHorizonArea m₂) ∧
  TestablePrediction.isConsistent (alpha := SgrABekensteinTest) ∧
  TestablePrediction.isConsistent (alpha := M87BekensteinTest) ∧
  TestablePrediction.isConsistent (alpha := Holography.HawkingRadiatedEnergyTest)

theorem black_hole_thermodynamics_certificate : BlackHoleThermodynamicsCertificate :=
  bekenstein_hawking_first_law_and_universal_scaling_matches_derived

/-- Binary Shannon entropy in nats for a two-state system with occupation probability $p$:
    $$H_2(p) = -p \ln p - (1 - p) \ln(1 - p).$$ -/
noncomputable def binaryShannonEntropy (p : ℝ) : ℝ :=
  -p * Real.log p - (1 - p) * Real.log (1 - p)

/-- **First-Principles Landauer Binary Shannon Entropy Maximization & Universal Thermal Erasure
    Bridge (`landauer_shannon_entropy_max_and_universal_scaling_matches_derived`):**
    1. Proves via calculus (`HasDerivAt`) that for every $p \in (0, 1)$, the binary Shannon
       entropy $H_2(p) = -p \ln p - (1-p)\ln(1-p)$ has derivative $\ln(1 - p) - \ln p$ and
       satisfies the global Gibbs–Shannon bound $H_2(p) \le \ln 2$;
    2. Proves that the symmetric state $p = 1/2$ is the stationary point where
       $\ln(1 - 1/2) - \ln(1/2) = 0$ and attains the maximum $H_2(1/2) = \ln 2$;
    3. Connects $k_B T H_2(1/2)$ directly to `landauer_w5_jouleFloor kB T = kB * T * Real.log 2`,
       proves universal temperature-scaling linearity
       `landauer_w5_jouleFloor kB (c * T) = c * landauer_w5_jouleFloor kB T` (consolidating all
       `_w*` temperature-scaling waves in `LandauerTest.lean`), and bundles `jun_is_landauer_compatible`,
       `sub_landauer_claim_falsified`, `LandauerTest`, and `LandauerBerutTest`. -/
theorem landauer_shannon_entropy_max_and_universal_scaling_matches_derived :
    (∀ p : ℝ, 0 < p → p < 1 →
      HasDerivAt binaryShannonEntropy (Real.log (1 - p) - Real.log p) p ∧
      binaryShannonEntropy p ≤ Real.log 2) ∧
    binaryShannonEntropy (1 / 2) = Real.log 2 ∧
    Real.log (1 - (1 / 2 : ℝ)) - Real.log (1 / 2 : ℝ) = 0 ∧
    (∀ kB T c : ℝ,
      kB * T * binaryShannonEntropy (1 / 2) = landauer_w5_jouleFloor kB T ∧
      landauer_w5_jouleFloor kB (c * T) = c * landauer_w5_jouleFloor kB T) ∧
    landauerCompatible landauer_erasure_jun.value ∧
    ¬ sub_landauer_mutant.consistentWith
        (TestablePrediction.theoreticalBound (alpha := LandauerTest)) ∧
    TestablePrediction.isConsistent (alpha := LandauerTest) ∧
    TestablePrediction.isConsistent (alpha := LandauerBerutTest) := by
  have hhalf : binaryShannonEntropy (1 / 2) = Real.log 2 := by
    unfold binaryShannonEntropy
    have h1 : (1 - (1 / 2 : ℝ)) = (2 : ℝ)⁻¹ := by norm_num
    have h2 : (1 / 2 : ℝ) = (2 : ℝ)⁻¹ := by norm_num
    rw [h1, h2, Real.log_inv]
    ring
  refine ⟨?_, hhalf, by norm_num, ?_,
    jun_is_landauer_compatible,
    sub_landauer_claim_falsified,
    landauerTest_consistent,
    landauerBerutTest_consistent⟩
  · intro p hp0 hp1
    have h1p : 0 < 1 - p := sub_pos.mpr hp1
    have hp_ne : p ≠ 0 := ne_of_gt hp0
    have h1p_ne : 1 - p ≠ 0 := ne_of_gt h1p
    refine ⟨?_, ?_⟩
    · have hd1 : HasDerivAt (fun x : ℝ => -x * Real.log x)
          ((-1) * Real.log p + (-p) * p⁻¹) p :=
        (hasDerivAt_id p).neg.mul (Real.hasDerivAt_log hp_ne)
      have hsub : HasDerivAt (fun x : ℝ => 1 - x) (-1) p := by
        have h := (hasDerivAt_const p (1 : ℝ)).sub (hasDerivAt_id p)
        norm_num at h
        exact h
      have hd2 : HasDerivAt (fun x : ℝ => (1 - x) * Real.log (1 - x))
          ((-1) * Real.log (1 - p) + (1 - p) * ((1 - p)⁻¹ * (-1))) p :=
        hsub.mul ((Real.hasDerivAt_log h1p_ne).comp p hsub)
      have htot : HasDerivAt binaryShannonEntropy
          ((-1) * Real.log p + (-p) * p⁻¹ -
            ((-1) * Real.log (1 - p) + (1 - p) * ((1 - p)⁻¹ * (-1)))) p :=
        hd1.sub hd2
      refine htot.congr_deriv ?_
      have hcancel1 : (-p) * p⁻¹ = -1 := by
        rw [neg_mul, mul_inv_cancel₀ hp_ne]
      have hcancel2 : (1 - p) * ((1 - p)⁻¹ * (-1)) = -1 := by
        rw [← mul_assoc, mul_inv_cancel₀ h1p_ne, one_mul]
      rw [hcancel1, hcancel2]
      ring
    · have h2p_pos : 0 < 1 / (2 * p) := by positivity
      have h21p_pos : 0 < 1 / (2 * (1 - p)) := by positivity
      have hlog1 := Real.log_le_sub_one_of_pos h2p_pos
      have hlog2 := Real.log_le_sub_one_of_pos h21p_pos
      have hrew1 : Real.log (1 / (2 * p)) = -Real.log 2 - Real.log p := by
        rw [one_div, Real.log_inv, Real.log_mul (by norm_num) hp_ne]
        ring
      have hrew2 : Real.log (1 / (2 * (1 - p))) = -Real.log 2 - Real.log (1 - p) := by
        rw [one_div, Real.log_inv, Real.log_mul (by norm_num) h1p_ne]
        ring
      rw [hrew1] at hlog1
      rw [hrew2] at hlog2
      have hm1 : p * (-Real.log 2 - Real.log p) ≤ p * (1 / (2 * p) - 1) :=
        mul_le_mul_of_nonneg_left hlog1 (le_of_lt hp0)
      have hm2 : (1 - p) * (-Real.log 2 - Real.log (1 - p)) ≤
          (1 - p) * (1 / (2 * (1 - p)) - 1) :=
        mul_le_mul_of_nonneg_left hlog2 (le_of_lt h1p)
      have hr1 : p * (1 / (2 * p) - 1) = 1 / 2 - p := by
        field_simp
      have hr2 : (1 - p) * (1 / (2 * (1 - p)) - 1) = 1 / 2 - (1 - p) := by
        field_simp
      rw [hr1] at hm1
      rw [hr2] at hm2
      unfold binaryShannonEntropy
      linarith
  · intro kB T c
    rw [hhalf]
    unfold landauer_w5_jouleFloor
    constructor <;> ring

/-- First-principles binary Shannon entropy calculus derivative, Gibbs–Shannon maximum
    $H_2(p) \le H_2(1/2) = \ln 2$, Landauer thermal erasure floor $k_B T \ln 2$, and universal
    temperature-scaling linearity. -/
def LandauerThermodynamicsCertificate : Prop :=
  (∀ p : ℝ, 0 < p → p < 1 →
    HasDerivAt binaryShannonEntropy (Real.log (1 - p) - Real.log p) p ∧
    binaryShannonEntropy p ≤ Real.log 2) ∧
  binaryShannonEntropy (1 / 2) = Real.log 2 ∧
  Real.log (1 - (1 / 2 : ℝ)) - Real.log (1 / 2 : ℝ) = 0 ∧
  (∀ kB T c : ℝ,
    kB * T * binaryShannonEntropy (1 / 2) = landauer_w5_jouleFloor kB T ∧
    landauer_w5_jouleFloor kB (c * T) = c * landauer_w5_jouleFloor kB T) ∧
  landauerCompatible landauer_erasure_jun.value ∧
  ¬ sub_landauer_mutant.consistentWith
      (TestablePrediction.theoreticalBound (alpha := LandauerTest)) ∧
  TestablePrediction.isConsistent (alpha := LandauerTest) ∧
  TestablePrediction.isConsistent (alpha := LandauerBerutTest)

theorem landauer_thermodynamics_certificate : LandauerThermodynamicsCertificate :=
  landauer_shannon_entropy_max_and_universal_scaling_matches_derived

/-- **First-Principles Josephson Condensate Winding, AC Phase Derivative & Quantum-Metrology
    Triangle Bridge (`josephson_winding_and_metrology_triangle_matches_derived`):**
    1. Condensate single-valuedness `exp(i (q/ℏ) Φ) = 1 ↔ ∃ n : ℤ, (q/ℏ) Φ = 2π n`
       (`condensate_singlevalued_iff`) and AC Josephson time derivative
       `HasDerivAt (josephsonPhase φ₀ (2e/ℏ) V) ((2e/ℏ) V) t` (`josephsonPhase_hasDerivAt`);
    2. Universal AC phase-winding linearity in voltage
       `josephsonPhase φ₀ k (c * V) t - φ₀ = c * (josephsonPhase φ₀ k V t - φ₀)`;
    3. Exact quantum-metrology triangle identities `K_J * Φ_0 = 10^6`,
       `K_J^2 * R_K = 4 * 10^24 / 662607015`, and `R_K = (4 * 10^24 / 662607015) / K_J^2`,
       alongside `JosephsonCgpmTest`, `JosephsonSi2019Test`, `FluxQuantumDeaverFairbankTest`,
       and `ShapiroStep10GHzTest` consistency. -/
theorem josephson_winding_and_metrology_triangle_matches_derived :
    (∀ qOverHbar Φ : ℝ,
      Complex.exp (Complex.I * ((qOverHbar * Φ : ℝ) : ℂ)) = 1 ↔
        ∃ n : ℤ, qOverHbar * Φ = 2 * Real.pi * (n : ℝ)) ∧
    (∀ φ₀ twoEoverHbar V t : ℝ,
      HasDerivAt (josephsonPhase φ₀ twoEoverHbar V) (twoEoverHbar * V) t) ∧
    (∀ φ₀ twoEoverHbar V c t : ℝ,
      josephsonPhase φ₀ twoEoverHbar (c * V) t - φ₀ =
        c * (josephsonPhase φ₀ twoEoverHbar V t - φ₀)) ∧
    josephsonConstantGHzPerVolt * fluxQuantumFemtoWeber = 10 ^ 6 ∧
    josephsonConstantGHzPerVolt ^ 2 * vonKlitzingConstantOhm =
      4 * 10 ^ 24 / 662607015 ∧
    vonKlitzingConstantOhm =
      (4 * 10 ^ 24 / 662607015) / josephsonConstantGHzPerVolt ^ 2 ∧
    TestablePrediction.isConsistent (alpha := JosephsonCgpmTest) ∧
    TestablePrediction.isConsistent (alpha := JosephsonSi2019Test) ∧
    TestablePrediction.isConsistent (alpha := FluxQuantumDeaverFairbankTest) ∧
    TestablePrediction.isConsistent (alpha := ShapiroStep10GHzTest) := by
  refine ⟨condensate_singlevalued_iff,
    josephsonPhase_hasDerivAt,
    fun φ₀ twoEoverHbar V c t => by unfold josephsonPhase; ring,
    josephsonConstant_mul_fluxQuantum,
    josephsonConstant_sq_mul_vonKlitzing,
    vonKlitzing_determined_by_josephson,
    josephsonCgpmTest_consistent,
    josephsonSi2019Test_consistent,
    fluxQuantumDeaverFairbankTest_consistent,
    shapiroStep10GHzTest_consistent⟩

/-- First-principles superconducting condensate phase-winding quantization, AC Josephson
    derivative, universal voltage-frequency linearity, and exact `K_J`–`Φ_0`–`R_K` quantum
    metrology triangle. -/
def JosephsonMetrologyCertificate : Prop :=
  (∀ qOverHbar Φ : ℝ,
    Complex.exp (Complex.I * ((qOverHbar * Φ : ℝ) : ℂ)) = 1 ↔
      ∃ n : ℤ, qOverHbar * Φ = 2 * Real.pi * (n : ℝ)) ∧
  (∀ φ₀ twoEoverHbar V t : ℝ,
    HasDerivAt (josephsonPhase φ₀ twoEoverHbar V) (twoEoverHbar * V) t) ∧
  (∀ φ₀ twoEoverHbar V c t : ℝ,
    josephsonPhase φ₀ twoEoverHbar (c * V) t - φ₀ =
      c * (josephsonPhase φ₀ twoEoverHbar V t - φ₀)) ∧
  josephsonConstantGHzPerVolt * fluxQuantumFemtoWeber = 10 ^ 6 ∧
  josephsonConstantGHzPerVolt ^ 2 * vonKlitzingConstantOhm =
    4 * 10 ^ 24 / 662607015 ∧
  vonKlitzingConstantOhm =
    (4 * 10 ^ 24 / 662607015) / josephsonConstantGHzPerVolt ^ 2 ∧
  TestablePrediction.isConsistent (alpha := JosephsonCgpmTest) ∧
  TestablePrediction.isConsistent (alpha := JosephsonSi2019Test) ∧
  TestablePrediction.isConsistent (alpha := FluxQuantumDeaverFairbankTest) ∧
  TestablePrediction.isConsistent (alpha := ShapiroStep10GHzTest)

theorem josephson_metrology_certificate : JosephsonMetrologyCertificate :=
  josephson_winding_and_metrology_triangle_matches_derived

/-- **First-Principles Page–Wootters Relational Time Derivative & Internal-Observer Timelessness
    Bridge (`page_wootters_relational_time_calculus_and_stationarity_matches_derived`):**
    Formalizes the core duality of Page & Wootters (1983) "Evolution without evolution" and
    Moreva et al. (2014):
    1. **Conditioned on the entangled clock (`θ_C`):** the rest-subsystem Malus probability
       `pw_time_malusProb θ_R θ_C = (1 + cos(θ_R - θ_C)) / 2` evolves with exact relational
       clock derivative $\frac{\partial}{\partial \theta_C} P(\theta_R \mid \theta_C) = \frac{1}{2}\sin(\theta_R - \theta_C)$
       (`HasDerivAt`) and unit peak-to-trough visibility
       `pw_time_malusProb θ_C θ_C - pw_time_malusProb (θ_C + π) θ_C = 1`;
    2. **Unconditioned (tracing over orthogonal clock states `θ_C` and `θ_C + π`):** the
       marginal rest-subsystem probability `(pw_time_malusProb θ_R θ_C + pw_time_malusProb θ_R (θ_C + π)) / 2`
       is identically `1 / 2` with **zero derivative** (`HasDerivAt ... 0 θ_C`), proving that
       relational dynamics and global timelessness coexist on the same entangled state;
    3. Certifies `Moreva2014ExternalVisibilityTest`, `Moreva2014InternalStationarityTest`,
       `PageWoottersQMCeilingTest`, and the decoherence falsifier `sub_coherence_visibility_falsified`. -/
theorem page_wootters_relational_time_calculus_and_stationarity_matches_derived :
    (∀ θ_R θ_C : ℝ,
      HasDerivAt (fun x : ℝ => pw_time_malusProb θ_R x)
        (Real.sin (θ_R - θ_C) / 2) θ_C ∧
      pw_time_malusProb θ_C θ_C - pw_time_malusProb (θ_C + Real.pi) θ_C =
        (page_wootters_qm_ceiling.value : ℝ)) ∧
    (∀ θ_R θ_C : ℝ,
      (pw_time_malusProb θ_R θ_C + pw_time_malusProb θ_R (θ_C + Real.pi)) / 2 = 1 / 2 ∧
      HasDerivAt (fun x : ℝ =>
        (pw_time_malusProb θ_R x + pw_time_malusProb θ_R (x + Real.pi)) / 2) 0 θ_C) ∧
    ¬ moreva_2014_external_visibility.consistentWith (Set.Iic (2 / 10 : ℝ)) ∧
    TestablePrediction.isConsistent (alpha := Moreva2014ExternalVisibilityTest) ∧
    TestablePrediction.isConsistent (alpha := Moreva2014InternalStationarityTest) ∧
    TestablePrediction.isConsistent (alpha := PageWoottersQMCeilingTest) := by
  refine ⟨?_, ?_,
    sub_coherence_visibility_falsified,
    moreva2014ExternalVisibilityTest_consistent,
    moreva2014InternalStationarityTest_consistent,
    pageWoottersQMCeilingTest_consistent⟩
  · intro θ_R θ_C
    refine ⟨?_, pw_time_malus_visibility_matches_derived.1 θ_C⟩
    unfold pw_time_malusProb quantumCorrelation_singlet
    have hsub : HasDerivAt (fun x : ℝ => θ_R - x) (-1) θ_C := by
      have h := (hasDerivAt_const θ_C θ_R).sub (hasDerivAt_id θ_C)
      norm_num at h
      exact h
    have hcos : HasDerivAt (fun x : ℝ => Real.cos (θ_R - x))
        (-Real.sin (θ_R - θ_C) * (-1)) θ_C := by
      simpa [Function.comp_def] using (Real.hasDerivAt_cos (θ_R - θ_C)).comp θ_C hsub
    have hprob : HasDerivAt (fun x : ℝ => (1 - -Real.cos (θ_R - x)) / 2)
        ((0 - -(-Real.sin (θ_R - θ_C) * (-1))) / 2) θ_C :=
      ((hasDerivAt_const θ_C (1 : ℝ)).sub hcos.neg).div_const 2
    exact hprob.congr_deriv (by ring)
  · intro θ_R θ_C
    have hstat := pw_time_internal_stationarity_matches_derived.1 θ_R
    refine ⟨hstat θ_C, ?_⟩
    have hfun : (fun x : ℝ =>
        (pw_time_malusProb θ_R x + pw_time_malusProb θ_R (x + Real.pi)) / 2) =
        fun _ : ℝ => (1 / 2 : ℝ) := by
      ext x
      exact hstat x
    rw [hfun]
    exact hasDerivAt_const θ_C (1 / 2 : ℝ)

/-- First-principles Page–Wootters relational clock derivative, unconditioned internal-observer
    timelessness (`HasDerivAt ... 0`), and Moreva 2014 dual-observer validation. -/
def PageWoottersRelationalTimeCertificate : Prop :=
  (∀ θ_R θ_C : ℝ,
    HasDerivAt (fun x : ℝ => pw_time_malusProb θ_R x)
      (Real.sin (θ_R - θ_C) / 2) θ_C ∧
    pw_time_malusProb θ_C θ_C - pw_time_malusProb (θ_C + Real.pi) θ_C =
      (page_wootters_qm_ceiling.value : ℝ)) ∧
  (∀ θ_R θ_C : ℝ,
    (pw_time_malusProb θ_R θ_C + pw_time_malusProb θ_R (θ_C + Real.pi)) / 2 = 1 / 2 ∧
    HasDerivAt (fun x : ℝ =>
      (pw_time_malusProb θ_R x + pw_time_malusProb θ_R (x + Real.pi)) / 2) 0 θ_C) ∧
  ¬ moreva_2014_external_visibility.consistentWith (Set.Iic (2 / 10 : ℝ)) ∧
  TestablePrediction.isConsistent (alpha := Moreva2014ExternalVisibilityTest) ∧
  TestablePrediction.isConsistent (alpha := Moreva2014InternalStationarityTest) ∧
  TestablePrediction.isConsistent (alpha := PageWoottersQMCeilingTest)

theorem page_wootters_relational_time_certificate : PageWoottersRelationalTimeCertificate :=
  page_wootters_relational_time_calculus_and_stationarity_matches_derived

/-- Normalized Aharonov–Bohm electron interference cosine $\cos((e/\hbar)\Phi)$ as a function
    of enclosed magnetic flux $\Phi$. -/
noncomputable def abInterferenceCosine (e ℏ Φ : ℝ) : ℝ :=
  Real.cos ((e / ℏ) * Φ)

/-- **First-Principles Aharonov–Bohm Gauge Holonomy, Flux-Derivative Stationarity & Cooper-Pair
    Parity Dichotomy Bridge (`aharonov_bohm_gauge_holonomy_and_fluxon_parity_matches_derived`):**
    Unites $U(1)$ gauge holonomy (`AharonovBohmTest.lean`) with superconducting Cooper-pair
    condensate winding (`JosephsonRelation.lean`):
    1. Proves via `HasDerivAt` that the electron interference cosine
       `abInterferenceCosine e ℏ Φ = cos((e/ℏ)Φ)` has flux derivative
       `-(e / ℏ) * sin((e / ℏ) * Φ)`;
    2. Proves that at every Cooper-pair quantized flux $\Phi_n = n \cdot \Phi_0(2e)$
       (`n : ℤ`), the electron holonomy phase is $n\pi$, the flux derivative of
       `abInterferenceCosine` vanishes identically (every superconducting fluxon sits at a
       stationary extremum of the electron hologram), and the parity of the Cooper-pair winding
       number $n$ splits the electron interference into Tonomura's exact $\pm 1$ dichotomy:
       `Even n → abInterferenceCosine = 1` (in-phase) and `Odd n → abInterferenceCosine = -1`
       (half-fringe anti-phase);
    3. Certifies `(e / ℏ) * Φ₀(2e) / π = aharonov_bohm_phase_ratio.value`, `AharonovBohmTest`
       consistency, and the zero-holonomy refutation `aharonov_bohm_no_effect_falsified`. -/
theorem aharonov_bohm_gauge_holonomy_and_fluxon_parity_matches_derived :
    (∀ e ℏ Φ : ℝ,
      HasDerivAt (abInterferenceCosine e ℏ)
        (-Real.sin ((e / ℏ) * Φ) * (e / ℏ)) Φ) ∧
    (∀ (n : ℤ) (e ℏ : ℝ), e ≠ 0 → ℏ ≠ 0 →
      HasDerivAt (abInterferenceCosine e ℏ) 0
        ((n : ℝ) * fluxQuantumNatural (2 * e) ℏ) ∧
      (Even n →
        abInterferenceCosine e ℏ ((n : ℝ) * fluxQuantumNatural (2 * e) ℏ) = 1) ∧
      (Odd n →
        abInterferenceCosine e ℏ ((n : ℝ) * fluxQuantumNatural (2 * e) ℏ) = -1)) ∧
    (∀ e ℏ : ℝ, e ≠ 0 → ℏ ≠ 0 →
      ((e / ℏ) * fluxQuantumNatural (2 * e) ℏ) / Real.pi =
        (aharonov_bohm_phase_ratio.value : ℝ)) ∧
    ¬ aharonov_bohm_phase_ratio.consistentWith (Set.Icc (0 : ℝ) (1 / 2)) ∧
    TestablePrediction.isConsistent (alpha := AharonovBohmTest) := by
  have hderiv : ∀ e ℏ Φ : ℝ,
      HasDerivAt (abInterferenceCosine e ℏ)
        (-Real.sin ((e / ℏ) * Φ) * (e / ℏ)) Φ := by
    intro e ℏ Φ
    unfold abInterferenceCosine
    have hmul : HasDerivAt (fun x : ℝ => (e / ℏ) * x) (e / ℏ) Φ := by
      simpa using (hasDerivAt_id Φ).const_mul (e / ℏ)
    simpa [Function.comp_def] using
      (Real.hasDerivAt_cos ((e / ℏ) * Φ)).comp Φ hmul
  refine ⟨hderiv, ?_,
    fun e ℏ he hℏ => (ab_one_fluxon_phase_ratio_matches_derived e ℏ he hℏ).1,
    aharonov_bohm_no_effect_falsified,
    aharonovBohmTest_consistent⟩
  intro n e ℏ he hℏ
  have hnflux := ab_phase_n_fluxons n e ℏ he hℏ
  refine ⟨?_, ?_, ?_⟩
  · have hd := hderiv e ℏ ((n : ℝ) * fluxQuantumNatural (2 * e) ℏ)
    rw [hnflux, Real.sin_int_mul_pi n, neg_zero, zero_mul] at hd
    exact hd
  · intro heven
    unfold abInterferenceCosine
    rw [hnflux]
    obtain ⟨k, hk⟩ := ab_phase_even_fluxons_trivial n heven
    rw [hk]
    exact Real.cos_int_mul_two_pi k
  · intro hodd
    unfold abInterferenceCosine
    rw [hnflux]
    obtain ⟨k, hk⟩ := ab_phase_odd_fluxons_pi n hodd
    rw [hk, Real.cos_add_pi, Real.cos_int_mul_two_pi k]

/-- First-principles Aharonov–Bohm gauge-holonomy flux derivative, superconducting fluxon
    stationary-extremum theorem, and Tonomura $\pm 1$ parity dichotomy. -/
def AharonovBohmGaugeHolonomyCertificate : Prop :=
  (∀ e ℏ Φ : ℝ,
    HasDerivAt (abInterferenceCosine e ℏ)
      (-Real.sin ((e / ℏ) * Φ) * (e / ℏ)) Φ) ∧
  (∀ (n : ℤ) (e ℏ : ℝ), e ≠ 0 → ℏ ≠ 0 →
    HasDerivAt (abInterferenceCosine e ℏ) 0
      ((n : ℝ) * fluxQuantumNatural (2 * e) ℏ) ∧
    (Even n →
      abInterferenceCosine e ℏ ((n : ℝ) * fluxQuantumNatural (2 * e) ℏ) = 1) ∧
    (Odd n →
      abInterferenceCosine e ℏ ((n : ℝ) * fluxQuantumNatural (2 * e) ℏ) = -1)) ∧
  (∀ e ℏ : ℝ, e ≠ 0 → ℏ ≠ 0 →
    ((e / ℏ) * fluxQuantumNatural (2 * e) ℏ) / Real.pi =
      (aharonov_bohm_phase_ratio.value : ℝ)) ∧
  ¬ aharonov_bohm_phase_ratio.consistentWith (Set.Icc (0 : ℝ) (1 / 2)) ∧
  TestablePrediction.isConsistent (alpha := AharonovBohmTest)

theorem aharonov_bohm_gauge_holonomy_certificate : AharonovBohmGaugeHolonomyCertificate :=
  aharonov_bohm_gauge_holonomy_and_fluxon_parity_matches_derived

/-- Strengthened unified validation theorem retaining all registered comparisons,
refutations, CHSH/Mermin/Antibunching/Superdense/Hydrogen/Teleportation/HOM
certificates, and explicitly bundling the 11 derived-physics domain certificates:
universal cloning, quantum speed limit, electroweak doublet Higgs, Casimir zeta
mode sum, Schwarzschild photon sphere, 1-loop QCD asymptotic freedom with quark
flavors, Bekenstein–Hawking black-hole thermodynamics, Landauer Shannon-entropy
erasure floor, Josephson–von Klitzing quantum metrology, Page–Wootters relational
time emergence, and Aharonov–Bohm gauge holonomy. -/
theorem unified_validation_with_derived_physics :
    (((((UnifiedValidation ∧ CHSHPredictionCertificate) ∧
      MerminExpansionCertificate ∧ AntibunchingSourceCertificate ∧
      SuperdenseCapacityCertificate ∧ Hydrogen2026Certificate) ∧
      HydrogenCorrectionCertificate) ∧ HydrogenFiniteMassCertificate) ∧
      TeleportationChannelCertificate ∧ SuperdenseOperationalCertificate ∧
      HOMInterferenceCertificate ∧ HOMMeasurementCertificate) ∧
    UniversalCloningCertificate ∧ QuantumSpeedLimitCertificate ∧
    ElectroweakHiggsCertificate ∧ CasimirModeSumCertificate ∧
    PhotonSphereShadowCertificate ∧ QCDAsymptoticFreedomCertificate ∧
    BlackHoleThermodynamicsCertificate ∧ LandauerThermodynamicsCertificate ∧
    JosephsonMetrologyCertificate ∧ PageWoottersRelationalTimeCertificate ∧
    AharonovBohmGaugeHolonomyCertificate :=
  ⟨unified_validation_with_quantum_protocols, universal_cloning_certificate,
    quantum_speed_limit_certificate, electroweak_higgs_certificate,
    casimir_mode_sum_certificate, photon_sphere_shadow_certificate,
    qcd_asymptotic_freedom_certificate, black_hole_thermodynamics_certificate,
    landauer_thermodynamics_certificate, josephson_metrology_certificate,
    page_wootters_relational_time_certificate,
    aharonov_bohm_gauge_holonomy_certificate⟩

#check werner_symmetric_subspace_dimension_and_universal_step_matches_derived
#check mandelstam_tamm_cosine_orthogonality_and_universal_power_reciprocity_matches_derived
#check casimir_zeta_mode_sum_and_universal_dilation_matches_derived
#check schwarzschild_geodesic_photon_sphere_extremum_matches_derived
#check qcd_one_loop_rg_calculus_and_flavor_threshold_matches_derived
#check bekenstein_hawking_first_law_and_universal_scaling_matches_derived
#check landauer_shannon_entropy_max_and_universal_scaling_matches_derived
#check josephson_winding_and_metrology_triangle_matches_derived
#check page_wootters_relational_time_calculus_and_stationarity_matches_derived
#check aharonov_bohm_gauge_holonomy_and_fluxon_parity_matches_derived
#check unified_validation_with_derived_physics
example : AharonovBohmGaugeHolonomyCertificate :=
  unified_validation_with_derived_physics.2.2.2.2.2.2.2.2.2.2.2

assert_pure_kernel werner_symmetric_subspace_dimension_and_universal_step_matches_derived
set_option linter.style.longLine false in
assert_pure_kernel mandelstam_tamm_cosine_orthogonality_and_universal_power_reciprocity_matches_derived
assert_pure_kernel casimir_zeta_mode_sum_and_universal_dilation_matches_derived
assert_pure_kernel schwarzschild_geodesic_photon_sphere_extremum_matches_derived
assert_pure_kernel qcd_one_loop_rg_calculus_and_flavor_threshold_matches_derived
assert_pure_kernel bekenstein_hawking_first_law_and_universal_scaling_matches_derived
assert_pure_kernel landauer_shannon_entropy_max_and_universal_scaling_matches_derived
assert_pure_kernel josephson_winding_and_metrology_triangle_matches_derived
assert_pure_kernel page_wootters_relational_time_calculus_and_stationarity_matches_derived
assert_pure_kernel aharonov_bohm_gauge_holonomy_and_fluxon_parity_matches_derived
assert_pure_kernel universal_cloning_certificate
assert_pure_kernel quantum_speed_limit_certificate
assert_pure_kernel electroweak_higgs_certificate
assert_pure_kernel casimir_mode_sum_certificate
assert_pure_kernel photon_sphere_shadow_certificate
assert_pure_kernel qcd_asymptotic_freedom_certificate
assert_pure_kernel black_hole_thermodynamics_certificate
assert_pure_kernel landauer_thermodynamics_certificate
assert_pure_kernel josephson_metrology_certificate
assert_pure_kernel page_wootters_relational_time_certificate
assert_pure_kernel aharonov_bohm_gauge_holonomy_certificate
assert_no_sorry unified_validation_with_derived_physics
assert_pure_kernel unified_validation_with_derived_physics

end PhysProof
