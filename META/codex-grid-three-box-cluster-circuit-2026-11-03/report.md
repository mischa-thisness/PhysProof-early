# Exact local preparation of the signed four-site cluster control

The new actual circuit prepares the existing `threeBoxClusterState` from the
all-zero grid basis vector. A first layer applies the two canonical Bell edge
blocks on G–F = (1,1)–(1,2) and K–H = (0,0)–(0,1). A second layer applies
controlled-Z on H–G = (0,1)–(1,1). All three edges are actual forward
nearest-neighbor grid edges. The first two have disjoint supports.

The proof establishes exact vector equality, including the relative phase.
The private zero-column induction from `GridTwoLayerSharpness` is adapted
locally because no public exact Bell-layer amplitude interface exists. It uses
the actual `bellPairGate_zero_column` and coefficient-matrix action, so each
untouched edge starts in its zero column and contributes positive `1/sqrt 2`.
Two Bell blocks give amplitude `1/2` on exactly the four branches with equal
F/G bits, equal H/K bits, and zero spectators. No sum over all 512 grid
configurations is evaluated: the gate-action sums range over local edge labels.

The second gate is the existing unitary `Qubit.controllize Qubit.Z`, reindexed
through the genuine edge coordinates. Its earned diagonal identity shows that
it multiplies an arbitrary grid vector by minus one exactly when H and G are
both one. The four supported branches therefore acquire signs +,+,+,-.
The public cluster state's actual matrix-vector definition is exposed as its
four-label coefficient sum, and branch injectivity/support proves the exact
executor equality. The previously proved cluster entropy result then gives
`I3(F:G:H) = -log 2 < 0` for this actual executed output.

The resource theorem states two **composite edge-block layers**, three gate
entries, a list of three distinct geometric edges, and edge-use multiplicity
at most one. Each Bell block is itself Hadamard then CNOT in the forward-edge
coordinates: H on G then CNOT G→F, and H on K then CNOT K→H. These orientations
prepare the same symmetric Bell pairs as the reversed-control convention.
The result does not claim elementary H/CNOT/CZ depth two, optimal depth, or
saturation of any entropy bound. No Hamiltonian or spectral-gap consequence is
asserted; the existing one-layer ground-state construction is not extended.

Four inline controls prove that CZ squared fixes every vector, CZ alone fixes
the zero basis state, the prepared output is normalized, and omitting CZ gives
actual I3 zero. The omitted-CZ control uses the precise FG/KH Bell pairs and the
existing counted Bell-layer entropy theorem, rather than identifying them with
the separate earlier three-box Bell example, which uses different pairings.

## Scope and evidence

Only `PhysProof/Targets/GridThreeBoxClusterCircuit.lean` and this META directory
are owned. The fixed reviewed predecessor is
`0ad37dfb557993b426a7b504f663a0f1d62bb66a`, registered dependency
`codex-grid-three-box-cluster-controls-2026-11-03`. This supplies the exact
cluster vector and earned entropy. The parent prepared the claimed branch and
private reflink cache under a shared seed lock; the sampled artifact has a
distinct inode, and setup completed. The cache is incremental evidence, not a
clean replay. All twelve routed manuals match hashes from their prior full
reading; this is hash revalidation, not a fresh full-reading claim.

Search and source review covered pinned quantumInfo controlled-Z, Mathlib
submatrix-diagonal transport, the Bell zero-column/action APIs, and the earlier
private exact Bell induction. The single import is the accepted cluster leaf.
No existing source, original area-law target, Geometry, root import, catalogue,
mailbox, registry, or lifecycle artifact was edited.

Six public exports are guarded: two definitions (CZ gate and circuit) and four
theorems (actual CZ action, exact preparation, resource counts, executed I3).
Three explicit axiom reports show only `propext`, `Classical.choice`, and
`Quot.sound`. No admissions, trust extensions, or budget overrides were added.

Both attempts used the normal wrapper target
`bash scripts/lake-build.sh PhysProof.Targets.GridThreeBoxClusterCircuit`,
explicit codex/task/worker identity, unset session ID, and `LAKE_NO_EMIT=1`.
Every exact source, raw log, actual subprocess exit and wrapper sidecar is
retained. Both sources contain the complete six-export candidate:

1. Attempt 1 failed on coordinate reduction through private implementation
   definitions, list-membership normalization, the branch support proof,
   scalar normalization, and an overly broad index rewrite. Dependent export
   guards correctly reported unresolved proof dependencies. This remains a
   failed package, regardless of the independently passing resource theorem.
2. Attempt 2 passed after explicit coordinate/projection and support arguments,
   a directed scalar rewrite, a two-direction index equivalence, and minor
   deprecated/unused-simp cleanup. All six public headers are unchanged.
   Actual exit 0; 18,394 jobs; own leaf 12 seconds; zero own diagnostics;
   all six guards, all four controls, and three standard-trio reports passed.

Final source SHA-256:
`de7e2988dee081b4ec3ee8e79658857620d9f370e03c82e73c6a6259a1ed9350`.
Final complete raw log SHA-256:
`fc013a1a894e0285918eeb192fcd692b8b0d0dbd4fc1cfd93a97b26dc84df060`.
The final source matches the attempt-2 snapshot exactly. Full logs and the
initial-to-final diff are preserved losslessly as gzip, with verified hashes
and roundtrips. The target excerpt is only a readable convenience. A complete
artifact manifest hashes all owned files except the manifest itself.

This is author targeted incremental compilation on a private seeded cache,
complemented by independent source reviews and observed author-build checks.
Replayed dependency diagnostics retain historical warnings and paths; the
actual leaf compiler command points to this worktree. This is not independent
clean replay, external-kernel acceptance, full integration, or publication.
The parent owns registry submission and mailbox handoff; the named Gemini
integrator owns canonical integration and release verification.

## Signed worker handoff

Source commit `0a058a1e267ee7e68e7200ea58c1a0bace37a338` has a verified good Git signature (`G`).
Ordinary secret and bound-widening hooks passed. The catalogue guard emitted
a warning that a fresh scan would change `.sorry-db`; it explicitly left the
working catalogue unchanged. The catalogue is outside this worker scope and
was not staged or edited. No hook or signing bypass was used.
The evidence commit contains this report and the complete owned artifact
manifest. Commit and branch transport do not establish canonical integration
or publication; the parent and named integrator retain those responsibilities.
