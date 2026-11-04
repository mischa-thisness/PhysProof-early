# Two-layer basis-product grid sharpness

Author: Codex two layer sharpness worker
Task: `codex-grid-two-layer-sharpness-2026-11-03`
Branch: `codex/grid-two-layer-sharpness-2026-11-03`
Source commit: `872589e91e3e21178ff7eb4da1c6cda0688ec615`
Reviewed dependency/base: `0ff68b5f68964a5621206939f336eb1e3bfea1c4` (`codex-grid-swap-boundary-2026-11-03`).

This leaf constructs an actual two-layer nearest-neighbor circuit on the 4×4 qubit grid, starting from `productGround (fun _ => 0)`. Eight disjoint internal Bell gates prepare exactly the predecessor's `swapBoundaryInput`, including its positive phase. Four middle-edge SWAPs then produce exactly its specified `maximalCutState`. The output entropy across the left two columns is `8 * log 2`.

All twelve geometric edges are distinct. Maximum edge-use multiplicity is therefore one, while the actual layer list has length two. The geometric boundary and selected-crossing count are both four. The circuit attains the existing factor-two boundary bound at edge-use multiplicity `D=1`, and strictly exceeds `log 2 * boundary`. The depth-two upper bound is `16 * log 2` and is explicitly shown to have strict slack. This is not a minimum-depth theorem or depth-bound saturation claim.

## Source and scope

Owned source: `PhysProof/Targets/GridTwoLayerSharpness.lean`.
Owned evidence: this META directory. The completed predecessor, canonical imports, original `GridAreaLaw.lean` / `UniformAreaLaw` and lifecycle records were not edited.

The private amplitude induction records both pair matching and zero exterior support. Disjointness forces the next selected edge to remain in its zero input. `coefficientMatrix_liftLocal` and `bellPairGate_zero_column` then isolate the actual unitary's zero column. Reversed list execution matches the induction order. Eight Bell factors give the positive coefficient `1/16`; no enumeration of the 65,536 global configurations is used. Existing exact L4 preparation, entropy and geometry results are reused.

There are eight guarded public declarations: two definitions (`internalBellLayer`, `twoLayerCircuit`) and six theorems (`internalBellLayer_prepares`, `twoLayerCircuit_prepares`, `twoLayerCircuit_entropy`, `twoLayerCircuit_geometry`, `twoLayerCircuit_edge_use`, `twoLayerCircuit_sharp`). Every public theorem statement is unchanged from the first complete draft.

Inline controls establish actual first-layer normalization and zero cut entropy, apply `entropy_edge_circuit_le_boundary` to the actual gates with `D=1`, and prove strict slack in the depth-two bound. No Hamiltonian or spectral-gap claim is made for the two-layer output. No arbitrary-depth, all-state, or general gapped area law is inferred.

## Final validation

Source SHA-256: `3c5efa2b6d51e357c6863b016a0d7b4559c562e5d6ddb028f2a41d4a413b76d5`.
Final plain-log SHA-256: `547e68073f66a495846fa192b486b13a03a88675c2eec83ac1fcfbbd73e03bab`.
Exact final source snapshot: `source-attempt-5.lean.txt`.
Actual exit receipt: `attempt-5.json` and `build-attempt-5.log.exit` (zero).

The targeted wrapper completed **18,344 jobs**, own leaf **3.7 seconds**, with **eight pure-kernel guards**, **three explicit standard-trio axiom reports**, and **zero own warnings/errors**. `lakefile.toml` retains the normal `maxHeartbeats = 500000`; the new source has no heartbeat or recursion-depth override. The log contains the actual compiler invocation in this worktree. Three explicit reports list only `propext`, `Classical.choice`, and `Quot.sound`.

The exact build command and all source/log hashes are recorded in `validation.json`. `imports-and-reading.json` records the routed manuals and their unchanged hashes, import architecture and duplicate search. `setup.json` records the private cache seed and dependency provenance.

## Attempt boundaries

1. Exit 1: support endpoint metavariables, conjunction elaboration, missing private-condition decidability and private predecessor geometry simplification. Guards rejected compiler placeholders.
2. Exit 1: a recursively reapplied condition simplification hit the default recursion limit, and a dependent-if rewrite motive failed. Geometry/edge-use had already checked.
3. Exit 1: one coefficient `change` did not match the library's complex-coercion/coordinate presentation. The explicit coordinate identity fixed this without altering the statement.
4. Exit 0: all exports and controls passed, with one deprecated `if_true` warning.
5. Exit 0: final pass after replacing that name with `ite_true`; zero own diagnostics.

Every exact source snapshot, actual exit receipt and raw build log is retained. Earlier build logs and wrapper output are losslessly gzip-compressed; `log-hashes.json` records raw and stored hashes. The final build log remains plain. Compression was verified by byte-for-byte decompression. A warning-only run is not recorded as failed.

## Independent review and evidence grade

Parent `/root`, peer `/root/half_cut` and peer `/root/loop_review` each returned final PASS at the exact source and final-log hashes above, with no actionable findings. Each reviewed the complete original source and full final delta, checked actual state/gate semantics, positive phase, execution order, twelve distinct edges and the edge-use/depth distinction, and observed the final author build receipt. Their evidence grade is independent source review plus observed author targeted incremental build; none claims an independent compiler replay.

The private `.lake` was reflink-seeded from the completed L4 predecessor under its shared build lock, with no `.lake` symlink and a separately checked representative artifact inode. Replayed dependency logs retain historical source paths and dependency warnings. Those are historical seeded-cache evidence; the new leaf's invocation names this worktree. This is not a clean replay, full-repository integration, external-kernel verification, dashboard deployment or publication.

Normal Git hooks and signing remain enabled. The source commit passed gitleaks and widening checks; the sorry-db guard gave its expected catalogue-drift WARN and did not modify the catalogue. No bypass or global scan was performed. The coordinator handles fixed-tip registry submission, integration and any later publication.

Authored source, report, JSON and snapshots pass whitespace checking. The whole staged diff reports twelve trailing-whitespace lines inside the exact raw final compiler log; those bytes are preserved unchanged as evidence.
