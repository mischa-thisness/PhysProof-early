# s919 uat — independent check: follow-ups

The preparer's follow-up list is `META/s919-scope/landing/uat/FOLLOWUPS.md`. It was spot-checked
against the tree. Its content is accurate except for one correction.

## Correction to the preparer's list

- **The `PhysProof.lean` pin location is stale.** The preparer cites `:1029` for the end of the
  s919 gauge block and `:1031` for the linter comment. In the tracked file (last commit 5ae63f88b)
  `assert_no_sorry PhysProof.gaugeElement_inv_continuous_axiom_yields_false` is at **:1047**, and
  `-- Run PhysProof linters across all imported modules.` is at **:1049**. Line :1029 is
  `assert_pure_kernel PhysProof.BorelPVM.unitaryGroup_eq_stoneGroupB`. The anchor text is correct,
  so place the block by anchor text, not by line number.

## Root pins (PhysProof.lean, after :1047, before :1049)

```lean
assert_axiom_retired "PhysProof.multivariate_continuous_to_shallow_relu_uat_axiom"
assert_no_sorry PhysProof.multivariate_continuous_to_shallow_relu_uat_axiom
assert_pure_kernel PhysProof.multivariate_continuous_to_shallow_relu_uat_axiom
assert_pure_kernel PhysProof.ShallowRelu.approx_of_continuous
assert_pure_kernel PhysProof.coordPolynomialFunction_uniform_relu_approximable
assert_pure_kernel PhysProof.multivariate_UAT_relu_mlp_certified
assert_pure_kernel PhysProof.universal_approximation_certified_unconditional
```

`assert_axiom_retired` matches `axiomInfo` only (`PhysProof/Util/AxiomCarriers.lean:601`), so a
theorem with the same name passes it.

## Ledger (verified verbatim)

`PhysProof/Axioms/MathLibDebt.lean:222` is the entry `"multivariate_continuous_to_shallow_relu_uat_axiom",`.
Its comment block is :223-246. The lead-in at :220-221 says "It now composes Hahn-Banach (in
Mathlib) with the new principled sub-axiom below." That claim is false: the s348 proof stacks the
scalar statement with `mlpConcat*`.

## Stale prose outside the target (verified lines)

- NeuralGapDetection.lean:184-186 and :1748-1750
- NeuralVerification.lean:1131-1134 and :1296-1299
- CybenkoLemma1.lean:15 and :62
- SignedRiesz.lean:15 and :73
- dashboard/src/html/glossary.js:1514
- the papers' axiom-use tables (owner decision)

## Closures measured here (current oleans, then the patched copy through probe.sh)

| declaration | before (olean) | after (patched) |
|---|---|---|
| multivariate_continuous_to_shallow_relu_uat_axiom | axiom (itself) | kernel 3 (theorem) |
| coordPolynomialFunction_uniform_relu_approximable | kernel 3 + UAT axiom | kernel 3 |
| multivariate_UAT_relu_mlp_certified | kernel 3 + UAT axiom | kernel 3 |
| universal_approximation_certified_unconditional | kernel 3 + UAT axiom | kernel 3 |
| ..._unconditional.universal_approximation_certified_unconditional_general | kernel 3 + UAT axiom | kernel 3 |
| neural_extends_bf_gap_detection_unconditional | kernel 3 + hermitian_eigenvalues₀_continuous + UAT axiom | kernel 3 + hermitian_eigenvalues₀_continuous |
