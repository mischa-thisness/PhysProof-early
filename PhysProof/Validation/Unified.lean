/- @dashboard
id: unified_validation
label: Unified Validation — one theorem, explicit scope
phase: 10
difficulty: easy
blocks:
blockedBy: validation_omnibus, chsh_corpus
witness_level: stub
domain: other
desc: One closed theorem combines the three generated validation registries and the Bell/CHSH corpus with its mathematically derived classical and quantum bounds. This is an assembly of existing results. The intended witness, a derivation of every benchmark prediction from physical principles and explicit measured inputs, remains open.
relevance: Makes the scope of the single-proof project inspectable: registered comparisons and refutations are collected, and a concrete derived-bound example is included without treating all remaining bands as derived laws.
diffRationale: Conjunction introduction from existing proofs. The scientific content remains in the constituents; no new physical law or experimental observation is proved.
links:
  - Unified Validation | /validation | tool
  - Trace experiments in the Atlas | /atlas?validation=all | tool
-/

import PhysProof.Validation.Omnibus
import PhysProof.Validation.QuantumInfo.CHSHCorpusTest

/-! # A single, explicitly scoped validation theorem

The first three conjuncts collect the generated registries. Their records already
contain proofs: these conjuncts are aggregation, not new derivations. The final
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

end PhysProof
