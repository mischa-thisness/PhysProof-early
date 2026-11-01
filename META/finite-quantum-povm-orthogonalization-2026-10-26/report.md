# Actual finite POVM orthogonalization

The new leaf constructs, in one common enlarged Hilbert space, a family of actual normalized density matrices with pairwise orthogonal supports. Their weighted trace distance from the actual isometrically embedded input ensemble is at most the square root of the original finite measurement's missing Shannon information. The same bound holds for the full fixed-pointer cq state, with unchanged prior and pointer basis.

For a prior `p`, conditional states `ρᵢ`, and actual finite POVM `Λ`, let `Γ` be its MAP-label coarse graining. The shared rectangular isometry is the existing proved `povmDilation Γ`, with `V†V = 1`; its matrix action is `VρᵢV†` for every label. The output space is `ι × (d × ι)`, of dimension `card ι ^ 2 * card d`. The isometry can depend on the whole ensemble, prior and chosen measurement through the MAP decoder, but does not change with the input label.

The reference `Rᵢ` is the coordinate density for label `i` tensored with the actual normalized conditional state of the embedded input. At positive Born weight `qᵢ`, it satisfies the concrete matrix identity `qᵢ Rᵢ = Pᵢ(VρᵢV†)Pᵢ`. At zero Born weight, the conditional constructor uses the actual remaining marginal. This gives a normalized reference in the correct coordinate sector without dividing by zero. All distinct labels have orthogonal supports, including zero-prior or zero-Born labels.

The sharp normalized projection bound is proved directly: `T(ρ,σ) ≤ sqrt(1-q)` whenever the actual normalized branch satisfies `qσ=PρP` with positive `q` and Hermitian idempotent `P`. The proof uses actual square-root matrix factors, the proved Helstrom sign and Hilbert–Schmidt Cauchy–Schwarz. A scalar overlap calculation gives `T² ≤ 1-(Re Tr A†B)²`; the normalized branch factors have overlap `sqrt(q)`. There is no full-rank assumption. The zero branch uses the independently proved local bound `T≤1`.

Weighted Cauchy–Schwarz then gives `Σ pᵢ T(VρᵢV†,Rᵢ) ≤ sqrt(MAP error)`. The landed decoding theorem bounds that error by `H(p)-I(measured Born joint law)`, in natural-log units. The existing proved cq compression estimate supplies the full cq-state trace-distance bound. Trace distance is the existing half trace norm. The weighted deficit estimate is not claimed sharp, and this construction does not use the admitted generic trace-norm triangle, fidelity bounds, or generic DPI.

## Concrete controls

- A coherent pure qubit with amplitudes `3/5,4/5` has coordinate Born probability `9/25`, the stated actual normalized projection branch, and exact trace distance `4/5 = sqrt(1-9/25)`. Its trace norm is calculated directly using the matrix square root.
- The existing four-outcome half-Z/half-X POVM has actual MAP error `1/4`; the constructed ensemble's weighted distance is at most `1/2`, and its two output records are orthogonal. The pinned predecessor's `halfZX_operator_control` separately proves that this measurement is nonprojective and has noncommuting effects.
- Exact coordinate readout has zero distortion of the full enlarged cq state.
- A nonempty zero-Born branch has an explicit normalized supported fallback, at actual trace distance one from the input.
- An inactive input state overlaps an active input state. An actual perfect weighted readout still produces an identical cq state and orthogonal references for every output label.
- No two density states on `Fin 1` are orthogonal. The actual deficit for identical such states tends to zero as the binary prior becomes deterministic. Thus the enlargement cannot be silently removed on the basis of small deficit alone.

## Source and validation scope

Fresh fetched base: `1d6d342646a9b8c829c40eb39190b1b4d040ea76`. The completed decoding source is the landed Claude continuation, not the preserved interrupted Codex draft. The new writing task owns only its leaf and META directory. This investigation is unassigned: no session number is borrowed, `PHYSPROOF_SESSION_ID` is unset, and all wrapper builds use `LAKE_NO_EMIT=1` with inherited CPU affinity `18,19` and `LEAN_NUM_THREADS=2`. Affinity, not the environment variable alone, limits CPU eligibility.

Final attempt14 passes 8337 wrapper jobs; the new leaf takes24 seconds, has28 named strict guards covering every public declaration and nine complete standard-only printed closures. The private scalar helper is included in those transitive closures. All fourteen complete source snapshots, raw logs and per-attempt receipts are retained as deterministic gzip with exact roundtrip hashes. Attempts01–08 and10–13 failed; attempt09 passed the foundational milestone. Temporary instrumentation and a temporary heartbeat increase in failed attempt05 are retained; the final leaf has neither.

The proof slowdown was resolved by avoiding a costly decidable-equality conversion in the upstream namespace's `TrDistance.ge_zero` application. Direct trace-norm nonnegativity, as already used by the predecessor, gives the same actual nonnegativity result. The final proof uses no resource-limit override.

The private cache was reflinked from the fixed landed decoding worktree after source/config comparison; mismatching or absent source artifacts were removed and distinct inodes verified. This is an incremental cached wrapper check, not an independent clean replay or external-kernel acceptance. The final raw log contains99 inherited warnings,19 admitted-declaration diagnostics and five inherited native compiler PANIC replays in `QuantumInfo.Finite.CPTPMap.CPTP`. The new leaf has no warning, error or PANIC. These inherited limitations remain explicit despite all named exports having only `propext`, `Classical.choice`, and `Quot.sound` in their printed/guarded closures.

## Original-axiom boundary

No original axiom is removed or restated. `SpectrumBroadcast.lean:481` still declares the opaque `StrongQDImpliesApproxSBS`, and line505 still states its axiom. The original state/carrier and entropy-oracle interfaces remain unchanged. The present result supplies actual normalized finite records and a quantitative estimate, but only in the common enlarged environment. It does not assert SBS in the original fragment dimensions, assemble three local isometries into one full joint-state map, transport the full conditional-correlation estimate, preserve fragment mutual information under arbitrary dephasing, or replace common-pointer/full-correlation premises. It is construction toward the intended content, not an exact proof of the opaque original assertion.

Independent source/evidence review is pending. Signed worker submission, canonical integration, full-project replay and publication are separate later steps owned by the coordinator.
