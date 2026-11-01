# General-state isometric spectrum broadcast approximation

Author: Codex general-state SBS worker. Investigation is unassigned; no session number is borrowed. Exact reviewed predecessor: `6fd2375ac4f9e8c05b97650605f4c7071dd350e7`, task `spectrum-broadcast-isometric-approximation-2026-10-26`.

This additive leaf treats an arbitrary actual finite density matrix, not only an already classical pointer state. For a specified pointer basis and three actual finite local POVMs, it constructs the same MAP-derived rectangular isometry for every label in each fragment, then applies their tensor product to the original full state. The reference is an actual fixed-pointer spectrum broadcast state on the enlarged fragment spaces.

Write E for the shared isometric embedding, D for pointer dephasing, C for the full conditional correlation of the dephased record state, and Δ for the sum of the three actual finite measurement information deficits. The first bound retains the sharper actual coherence cost:

`T(Eρ,R) ≤ T(ρ,Dρ) + sqrt(C) + sqrt(Δ)`.

A separate theorem earns the entropy corollary by the previously proved support-sensitive Umegaki dephasing bound:

`T(Eρ,R) ≤ sqrt(S(Dρ)−S(ρ)) + sqrt(C) + sqrt(Δ)`.

Under the explicit `LocalPointerFixed ρ` premise, the earned identity `Cq(ρ)=C+S(Dρ)−S(ρ)` gives the separate refinement:

`T(Eρ,R) ≤ sqrt(2*Cq(ρ)) + sqrt(Δ)`.

Cq is the original state's full quantum conditional total correlation. No exact local information saturation premise is used by these approximation theorems. All entropies use natural logs and T is the existing half trace norm. The constants are deliberately nonsharp; no sharp quantum Pinsker constant is claimed.

The proof first earns rectangular transport of every pointer block, the actual Born prior, the canonical conditional state, dephasing, dephasing entropy gap and trace distance. Its zero-prior branch is substantive: the actual conditional definition falls back to the opposite marginal. That branch is proved covariant, rather than replaced by an arbitrary convenient state. Reconstruction of a user-supplied cq conditional is asserted only for a positive prior; weighted identities handle inactive labels separately. The triangle inequality is the proved Helstrom-based density-matrix theorem. Its first leg is exact rectangular trace-distance invariance; its second leg is the actual cq reconstruction and the predecessor's product-of-embedded-marginals/SBS construction.

## Controls and original specification boundary

The coherent GHZ-type control has zero dephased conditional correlation and zero actual measurement deficit, but positive coherence gap and strictly positive final-state distance. Its local pointer marginals are fixed and its original Cq equals the positive binary entropy, so the LocalPointerFixed refinement retains real content. The parity control has zero coherence and actual measurement deficits but positive conditional correlation and positive final distance. The noisy full-support product family has a positive actual information deficit and actual enlarged-state distance tending to zero. Three mixed orthogonal records give exact equality of the embedded original state and the reference.

The inactive control proves that the actual canonical zero-prior conditional differs from the supplied invisible entangled conditional, then proves its exact transport and a zero-error full-state SBS result. The predecessor's original-dimensional Fin1 obstruction is strictly guarded again. These controls separate the three error sources and the fallback convention; they do not silently identify correlated postselection with a tensor product.

The output spaces are enlarged by actual local isometries. The SBS reference need not be in their image. The pointer and measurement choices are specified inputs, not inferred common bases or optimized POVMs. No original-dimensional approximation, arbitrary adaptive pointer selection, or strong-QD opaque predicate migration is claimed. `SpectrumBroadcast.strong_qd_implies_approx_sbs` and every original source remain unchanged; the new result is a concrete construction, with zero new or retired axioms.

## Validation and retained attempts

Final attempt07 passed the unchanged targeted wrapper with 8,339 jobs, 17.403 seconds wall time and 12 seconds for the new leaf. It ran with inherited CPU affinity18–19, `LAKE_NO_EMIT=1` and an unset session ID. `LEAN_NUM_THREADS=2` is recorded but is not claimed to cap the internal compiler pool by itself. All 31 named declarations are strictly guarded, plus the unchanged original-dimension control; nine complete printed closures contain only `propext`, `Classical.choice`, and `Quot.sound`. All nine scoped honesty scans have zero findings.

All seven attempted source snapshots, full raw logs and runner receipts are retained as deterministic gzip files with exact roundtrip hashes. Attempts01,03 and05 failed: initial block/coercion elaboration, identity-isometry inference and a shadowed additive-order API, then the explicit binary-entropy form of the coherent control. Attempt02 passed the generic transport checkpoint;04 passed all principal bounds;06 passed every proof and control with one line-length warning;07 only rewrapped that line and passed without own diagnostics. No failed source or compiler evidence was discarded.

The private cache was reflinked from the exact reviewed predecessor after source/config comparison; distinct inode evidence is retained. All 2,660 preexisting tracked Lean/config files are rechecked both against current bytes and the exact base Git blobs. The four configuration files and all ten dependency revisions and clean tracked trees are recorded. The primary API list is an explicit load-bearing list, not a complete transitive import graph.

The final raw log contains 99 inherited package warnings, including 19 admission diagnostics, and five native compiler PANIC messages replayed from `QuantumInfo.Finite.CPTPMap.CPTP`. These are retained and attributed separately; there are zero new-leaf diagnostics or PANIC messages. The strict named closure results remain standard-only. This targeted incremental private-cache result is not a clean replay, external kernel acceptance, full integration, canonical publication or public readback.

The source and final validation/report/outcome package will remain frozen for the root's independent source/API/evidence review before normal signed submission.
