/- @dashboard
id: unified_validation
label: Unified Validation — comparisons and CHSH predictions
phase: 10
difficulty: easy
blocks:
blockedBy: validation_omnibus, chsh_corpus_test, chsh_prediction_certificate
witness_level: stub
domain: other
desc: The stronger single theorem preserves the three validation registries and the original CHSH norm statement, then adds scalar quantum predictions, classical-model exclusion for ten records, and a sharp uniform uncertainty radius of 35/18. The intended witness, a derivation of every benchmark prediction from physical principles and explicit measured inputs, remains open.
relevance: Makes the scope of the single-proof project inspectable: registered comparisons and refutations are collected, and a concrete derived-bound example is included without treating all remaining bands as derived laws.
diffRationale: Conjunction introduction from existing proofs. The scientific content remains in the constituents; no new physical law or experimental observation is proved.
links:
  - Unified Validation | /validation | tool
  - Trace experiments in the Atlas | /atlas?validation=all | tool
-/

import PhysProof.Validation.Omnibus
import PhysProof.Validation.QuantumInfo.CHSHCorpusTest
import PhysProof.Validation.QuantumInfo.CHSHPrediction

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

end PhysProof
