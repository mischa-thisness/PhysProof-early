# Actual regional dephasing and reference separability

Codex authored `PhysProof/Targets/GridThreeBoxClusterRegionDephasing.lean` in the
isolated claimed worktree on reviewed dependency base
`f1f9cded3722b3b630e12f61c526098ef4771133`. This base contains the exact accepted
RegionRecovery and PhaseLoss predecessors. The parent owns registry submission
and Gemini owns canonical integration and publication. This report records an
author targeted incremental build, not an independent clean replay or release.

The new channel is the actual coherent cluster encoder followed by actual
erasure to an arbitrary retained region A. Logical basis 0/1 denotes the
normalized coherent plus/minus vectors. Write F=(1,2), G=(1,1), H=(0,1), K=(0,0).
The recovery criterion is E(A): F and G belong to A and at least one of H,K does.

The four public exports are one actual CPTP definition and three theorems:

- `threeBoxClusterRegionNoise` composes the existing encoding and regional
  partial-trace channels.
- `threeBoxClusterRegionNoise_measure_prepare` proves, under not E(A), that
  every logical mixed input produces the actual normalized ensemble mean of
  its computational-basis Born weights and the two actual regional reductions.
- `threeBoxClusterRegionNoise_dephasing_iff` proves that precomposing with the
  existing basis dephaser leaves this channel unchanged exactly when not E(A).
- `threeBoxClusterRegionNoise_reference_separable` proves that every joint
  input with an arbitrary finite reference produces an `MState.IsSeparable`
  output under not E(A). No extra nonempty-reference premise is required.

The proof earns the pure encoder/erasure bridge, lifts the actual PhaseLoss
formula by spectral decomposition, computes the actual dephaser entries, and
identifies its binary product with pointer dephasing. The latter's conditional
states handle zero weights. The separability witness is a finite mixture of
two product states; equal product pairs collapse using weight normalization,
while distinct pairs use an actual finite equivalence and transported weights.
No unimplemented entanglement-breaking definition, admitted piProd, general
Kraus-existence assertion, capacity theorem, or generic recovery equivalence
is invoked. Separable output need not be a product or constant channel output.

Four inline controls check: a genuinely nonseparable MES input becomes
separable after erasure of F; singleton F still distinguishes the coherent
computational labels despite losing phase; empty versus recoverable FGH gives
opposite factorization results; and a basis-zero product input has actual
pointer weight zero at label 1 and the expected product output. The last
control was strengthened after parent review to assert that zero Born weight
explicitly, rather than only describing it in prose.

## Validation and exact boundaries

Every attempt used `bash scripts/lake-build.sh
PhysProof.Targets.GridThreeBoxClusterRegionDephasing`, explicit Codex/task/worker
identity, unset session ID, and LAKE_NO_EMIT=1. The worktree has a private
reflink-seeded cache and the repository's ordinary maxHeartbeats=500000. No
source or runner budget override, admission, axiom, or trust bypass was added.

| Attempt | Actual exit | Grade | Own diagnostics | Own leaf time |
| --- | --- | --- | --- | --- |
| 1 | 1 | FAILED whole package | 10 elaboration/control errors, 3 propagated sorryAx guard failures, 3 warnings | 4.1s |
| 2 | 0 | PASS including all controls | 1 unused-simp warning | 8.8s |
| 3 | 0 | PASS including all controls | 0 | 6.1s |

Each run reported 18,438 jobs. Attempt 1's successful definition guard does not
validate the failed package or any failed theorem guard. The final attempt has
four exact-name checks and pure guards, with all four complete axiom reports
containing only propext, Classical.choice, Quot.sound. Cached dependency output
remains in every exact raw log and is not counted as a new-leaf diagnostic.

Final source SHA-256:
`f3d6c08aea8ce2be4f232fd8764e763ec979ec922f477e256a8520965dd745d9` (320 lines).
Final raw log SHA-256:
`f0d2518e70248993dd512a334c444da5066216303548deddf495f79636508fe5`
(2,428,871 bytes). The final source exactly equals the attempt-3 snapshot.

All four public headers are preserved modulo whitespace; only the
measure-and-prepare header was wrapped. Their complete header delimiters are
parsed with balanced brackets, including the reference identity's named
`dIn := R` argument. No claim is made that all proof bodies are byte-identical:
explicit record types and elaboration repairs changed the factorization proof.
The first three control headers remain byte-identical. The fourth gained a
zero-weight conjunction while retaining its entire original conclusion.
Attempt 2 to 3 removes one unused private simp argument only.

All exact source snapshots, raw and wrapper streams, actual dual exit sidecars,
receipts and complete diffs are retained. Gzip artifacts roundtrip byte-for-byte,
including trailing whitespace; readable excerpts are explicitly secondary.
Twelve routed manual hashes match previously fully read versions in this
continuous collaboration; this is revalidation, not a claim of a new full
reading. Twenty-one dependency/toolchain pins and six protected base inputs
are unchanged, including original GridAreaLaw, Geometry, root imports and
.sorry-db. No unrelated source or catalogue was changed.

Parent and both peers independently review complete source/deltas and observed
author build evidence. Their named receipts accompany the package; no reviewer
performed an independent build. The normal signed source commit is
`5aa71f0882a422048e0bab813876633e8aecd73a` (signature G). Its normal hooks
passed with the expected unstaged-catalogue warning; .sorry-db stayed unchanged,
and no hook/signing bypass was used. The evidence commit and branch push follow
final authorization. Submission, canonical integration,
full-build validation, external verification and publication remain distinct.
