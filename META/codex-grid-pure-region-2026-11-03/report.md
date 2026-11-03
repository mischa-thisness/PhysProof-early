# Actual cut factorization from a pure grid region

The new leaf proves that a normalized grid vector with a pure actual marginal on a region `E` has a product marginal on every cut `A`, after identifying its coordinates with `A ∩ E` and `A \ E`. Consequently its actual von Neumann entropy satisfies

`S(Ω,A) = S(Ω,A ∩ E) + S(Ω,A \ E)`.

The only decoupling premise is that `reducedMState Ω hΩ E` equals an actual pure ket density. The desired product marginal and entropy identity are conclusions. The global input is an actual normalized pure grid vector, and no Bell counting, Hamiltonian, gap or area-law result is claimed.

## Exact scope and provenance

- Task: `codex-grid-pure-region-2026-11-03`; worker: Codex grid pure region worker; no assigned session and `LAKE_NO_EMIT=1`.
- Worktree: `/home/mischa/projects/PhysProof-worktrees/codex-grid-pure-region-2026-11-03`.
- Branch: `codex/grid-pure-region-2026-11-03`.
- Exact base: `5352f251154e4e2d595e89b127e433dd8b715499`, the parent-verified, signed, pushed and submitted `PureMarginal` dependency. This reviewed predecessor was explicitly assigned instead of unrelated fresh main.
- Source commit: `15d3383f6d5561d7c670dbeccef99b99a975a571` (signature G; normal hooks completed).
- Owned source: `PhysProof/Physics/Quantum/GridPureRegion.lean`.
- Final source SHA-256: `cc7944b1665c9c1f81ea15eec809c4b73cf093675d0d37146fae44250e879498`.
- Only the new source and this task's metadata are changed. Dependency modules and root imports are unchanged.

## Six guarded exports

1. `regionPartitionEquiv` explicitly glues configurations on disjoint `S,T` with union `U` and restricts them back.
2. `reducedMState_partition_traceRight` identifies the partial trace with the actual reduction on `S`, using a bijection from `T × Uᶜ` configurations to `Sᶜ` configurations.
3. `reducedMState_partition_traceLeft` obtains the actual reduction on `T` with the explicitly instantiated swapped partition.
4. `cutRegionEquiv` is the concrete coordinate equivalence for `A ∩ E` and `A \ E`.
5. `reducedMState_eq_prod_of_pure_region` first factors the actual pure state across `E/Eᶜ`, then uses the four-region coordinate square and genuine crossed partial trace to recover the two actual cut marginals.
6. `vonNeumannEntropy_eq_add_of_pure_region` applies entropy invariance under relabeling and the existing product entropy theorem to that density identity.

The four named regions are `A ∩ E`, `E \ A`, `A \ E`, and `(A ∪ E)ᶜ`. The crossed relabel points from new coordinates to old coordinates. Membership proof irrelevance is used only for subtype membership, not to identify unrelated region coordinates.

The entropy step reuses `PhysProof.QuantumDarwinism.SpectrumBroadcastInformationLoss.entropy_product`; the matrix normalization also reuses `SpectrumBroadcastIndependenceBoundary.prod_apply`. These are existing general finite quantum identities, not Darwinism assumptions. `imports-and-reading.json` records the exact project import closure and file hashes. It has 28 modules including this leaf, with no Targets import or dependency cycle into this new module. The routed manuals match the versions fully read earlier in this continuous worker session; architecture paragraphs and actual dependency source were checked again for this scope.

## Controls and validation

Actual `regionProductState` factors instantiate the purity premise for arbitrary regions and cuts. Empty and full partition parts remain valid configuration equivalences. An actual embedded Bell pair plus a spectator has entropy `log 2` on the mixed cut; its spectator marginal is transported to the known product-ground reduction. A negative control proves that the single entangled Bell endpoint cannot satisfy the purity premise.

Final targeted wrapper attempt 3 passed: **18,340 jobs, leaf 8.6 seconds**, zero own warnings or errors. All six named exports passed `assert_pure_kernel`; the partition trace and both headline theorems print only `propext`, `Classical.choice`, and `Quot.sound`. The command, toolchain, pinned dependencies and final source commit are recorded in `validation.json`.

All three exact source snapshots and full logs are retained. Logs are compressed losslessly with both original and stored SHA-256 digests in `attempts.json`; round-trip equality was checked. The final raw-log digest is `3c5b0ece84102a313e0697d96c365506023589e2f5bd411853dcabd9a273e489`. `build-final-target.log` is a convenient final excerpt; it does not replace the full log.

Attempt 1 failed on local rewriting/elaboration and control details; the first actual partition trace already passed. Attempt 2 passed both partial traces but retained a product-entry/tuple normalization issue and a redundant closed-goal tactic. Attempt 3 fixed these without changing theorem statements and added the actual Bell-endpoint negative control. Failed elaboration diagnostics, including temporary generated `sorryAx` reports, remain explicitly separate from the completed attempt.

Normal source commit hooks passed. The catalogue-drift advisory did not modify `.sorry-db`; the worker did not bypass hooks or refresh canonical reports. Final source-bound independent reviews are retained in `reviews.json`.

## Evidence boundary and handoff

This is an author targeted incremental build with independent source review and observed author logs. It is not an independent clean replay, external kernel replay, full integration build, integration or publication. The private cache reused predecessor artifacts; full logs preserve dependency diagnostics and inherited paths.

Parent verifies and submits the exact worker tip. The named Gemini integrator owns root imports, integration checks, canonical reports and publication. A general disjoint Bell-layer crossing-count formula remains a later composition, not a theorem of this package.
