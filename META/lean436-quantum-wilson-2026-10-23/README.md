# Quantum and Wilson consumer port to Lean 4.36

This worker changes seven consumer modules from exact checkpoint `eb9a18d5ca966d773dbf852a0cfb208b3f87b110`, after an explicit shared-registry handoff. The signed worker submission is separate from canonical integration.

All seven targets pass together in `build03-consumers.log`: wrapper exit **0**, **18,280 jobs**, with four Lean threads, `LAKE_NO_EMIT=1` and `LAKE_QUIET=1`. Lean is `v4.36.0-rc1`, Mathlib is `625d8914199bc567cca9b91f90e8e5afafa5ae51`, and QuantumInfo is `abd2e3686654ea4790e44209f53e0404e7414c1e`. Exact package checkout revisions are recorded separately.

| Module | Compatibility repair |
| --- | --- |
| WilsonActivatedDomination | Use explicit function addition for measurability, renamed product/sum lemmas, multiplication normalization and the original typed zero-mass bound followed by antisymmetry. |
| WilsonPlaquettePaths | State the neighbor-cardinality identity and natural-number cast simplification explicitly. |
| CoulombDomain | Use the renamed finite-sum MemLp lemma. |
| HOMMeasurementBridge | Normalize the existing wavefunction-normalization hypothesis before rewriting. |
| RepeatedMeasurementWitness | Normalize the empty experiment to its original Unit distribution before simplification. |
| GridEntropy | Expose the definitionally equal real trace in the existing normalization proof. |
| UniversalCloningBound | Project the original Pauli outer-product entries before finite calculation; expose Matrix.of in the Choi pairing proof. |

Independent review confirms all **185 declaration headers**, **7 admission guards** and **98 pure-kernel guards** are unchanged. No options, admissions, axioms, native_decide or unsafe terms were added. Computational definitions retain their content; reducedMState changes only a proof field. No claim, normalization, scalar weight, tensor order or physical scope was weakened. `final-source-review.json` identifies the exact reviewed file hashes.

Validation used a private copy of the parent's frozen 155-port preview. `baseline-inputs.json` fingerprints all **912** copied Lean/config files; the seven owned files originally matched the committed base. Final comparison confirms the seven intended edits and **905 unchanged other inputs**. Source hashes also match before/after build03. This establishes local incremental elaboration with the existing guards; it does not establish a standalone clean checkout, complete project validation, independent external-kernel replay, canonical integration or publication.

The first two failed build logs remain as diagnostic receipts. Source-only whitespace validation passed. No global lifecycle, canonical catalogue regeneration, main push or deployment was performed. Final combined validation belongs to the parent/integrator.
