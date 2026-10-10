/- @dashboard
id: unified_validation
label: Unified Validation — comparisons and derived model tests
phase: 10
difficulty: easy
blocks:
blockedBy: validation_omnibus, chsh_corpus_test, chsh_prediction_certificate, mermin_corpus_test, antibunching_source_test, superdense_capacity_test, hydrogen_2026_test, hydrogen_recoil_test
witness_level: stub
domain: other
desc: The expanded single theorem preserves all three registries and the CHSH prediction certificate, then adds a quantified hydrogen correction budget, a displayed finite-mass model with a signed correction and omitted-term requirement, and two Mermin observations, quantum-dot antibunching, fitted superdense-coding capacity and a 2026 hydrogen test that excludes the leading inverse-square approximation. The intended witness, a derivation of every benchmark prediction from physical principles and explicit measured inputs, remains open.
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
end PhysProof
