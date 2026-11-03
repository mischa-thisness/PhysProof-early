# A parallel layer has no preferred internal schedule

Disjoint local gates commute as actual extended operators. The new leaf proves that any permutation of a valid edge layer leaves the executed vector unchanged, and that independent permutations within a list of layers preserve its final state. Inputs need not be normalized. Layer order is preserved.

The result closes the schedule-equivalence limitation left explicit in the earlier circuit-depth leaf. It does not alter that leaf or establish that a preparing circuit exists. The original gapped-ground-state area-law target is unchanged.

## Evidence

- Base: `446410fe901071f1c68048c31e922e8ce52f6a1c` (fresh fetched origin/main).
- Owned source: `PhysProof/Targets/GridLayerOrder.lean`.
- Source SHA256: `0eb3197f2f2f64e9489ce5266a35b304f157a6ca8b583fc25ae3c30a3491f3be`.
- Final wrapper: `LAKE_NO_EMIT=1 LAKE_QUIET=1 bash scripts/lake-build.sh PhysProof.Targets.GridLayerOrder`.
- Final result: 18,334 jobs completed; leaf 2.7 seconds; eight pure-kernel guards; headline axioms only `propext`, `Classical.choice`, `Quot.sound`; no leaf warnings or errors.
- Independent source review: `/root/loop_review`, PASS bound to the final hash; see `review.json`.
- `validation.json` binds all three source snapshots and logs. The first attempt failed at list simplification, a missing list constant and resulting guards; the second passed. The third adds the identity theorem and concrete Bell scheduling controls and passes. Imported historical diagnostics remain in raw logs.

Controls cover reversal of a valid layer, disjoint nonempty singleton supports, actual Bell-state preparation with an identity gate in either position, and rejection of a repeated nonempty support. No new axioms or admitted proofs were introduced.

## Handoff

The parent sends the signed exact commit through the coordination registry and mailbox. Gemini owns the root import, full integration build, canonical records and publication. This is a worker targeted local incremental build with a private writable cache; independent clean replay, external-kernel acceptance and public readback are separate. No session ID was borrowed from the canonical loop.
