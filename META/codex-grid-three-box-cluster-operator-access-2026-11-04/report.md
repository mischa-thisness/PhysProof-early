# Exact regional access to the coherent cluster's logical matrices

This package classifies which complex two-by-two matrices have a physical
operator supported on a specified region that acts exactly on both coherent
code columns. It also proves necessary compression constraints for arbitrary
supported operators. The distinction is substantive: an actual one-site
physical Z_H has zero code compression, but its square compresses to identity.

The author is Codex, task
`codex-grid-three-box-cluster-operator-access-2026-11-04`, in its claimed
worktree and branch of that name. The exact dependency base is
`fad88645fce9975582692c5077587f84c3ff2274`, the reviewed signed integration
of the existing X- and Z-support packages. Parent handles registry submission and mailbox handoff; Gemini owns integration
and publication. This worker has no assigned session and uses
`LAKE_NO_EMIT=1`, explicit Codex/worker identity and an unset session variable.

The only source addition is
`PhysProof/Targets/GridThreeBoxClusterOperatorAccess.lean`. The matching META
directory contains the scoped evidence. Root imports, existing sources,
catalogues and lifecycle state are unchanged. In particular, this does not
close or weaken the original general grid area-law target.

## Mathematical result and scope

Write p and m for the existing normalized orthogonal coherent cluster columns.
The four occupied sites are F=(1,2), G=(1,1), H=(0,1), K=(0,0), in the actual
3-by-3, two-level grid state. Define the two finite-region criteria in prose:

- E(A): F and G belong to A, and H or K belongs to A.
- C(A): F or G belongs to A, or both H and K belong to A.

E implies C. The public Lean statements spell out these memberships and add no
new public eligibility definitions.

There are exactly three public exports, one definition and two theorems:

1. `threeBoxClusterCodeCompression` is the actual matrix with entries
   `inner code_i (T code_j)`. It takes every complex physical operator, without
   assuming that the code is invariant under it.
2. `threeBoxCluster_supported_compression_constraints` says every operator
   supported on A has both off-diagonal compression entries zero when E fails,
   and equal diagonal entries when C fails. The proof uses both ordered cross
   coefficient matrices and the actual reduced-density classification. There
   is no Hermitian or real-expectation premise.
3. `threeBoxCluster_supported_code_action_iff` characterizes the matrices M for
   which there exists a supported operator T satisfying both full vector
   equations: T p = M00 p + M10 m and T m = M01 p + M11 m. Its right side is
   exactly the preceding matrix constraints. This is an existence theorem for
   exact action, not merely an equality after projection back into the code.

Consequently the exact attainable actions are scalar matrices on regions
failing C, diagonal matrices on C-but-not-E regions, and arbitrary complex
matrices on E regions. This is a classification for the specified finite code,
not a generic quantum-code theorem, a support-minimum certificate for every
chosen physical representative, or a circuit-depth claim.

The constructive direction obtains actual full X and Z gates from the reviewed
support theorems, extends their support into A, and combines identity, Z, X and
Z*X. The coefficients are (M00+M11)/2, (M00-M11)/2, (M01+M10)/2 and
(M01-M10)/2. The multiplication order Z*X applies X first; its actual action
is p to -m and m to p. All sums, complex multiples and products retain the
same physical support by the existing local-operator algebra. No global
anticommutation premise is assumed.

The polarized trace helper is an attributed adaptation of the proved private
GridLocalExpectations coefficient argument. The small basis calculation for
Z_H adapts CoherentRegionClassification. Neither helper assumes a vanishing
expectation or a desired matrix action as an unearned physical premise.

## Four inline control blocks

The source and statement-preservation receipt contain exact complete goals and
line anchors. The four controls establish:

- The empty region admits every complex scalar action, while it excludes the
  distinct diagonal action p to p and m to -m.
- The singleton F admits that distinct diagonal action, but excludes E01's
  exact action p to zero and m to p.
- Both minimal eligible triples FGH and FGK admit an actual physical E01
  representative. The control additionally proves that this representative
  is not Hermitian, using the actual norm-one column and Hermitian symmetry
  to contradict 0=1. Non-Hermiticity is earned, not inferred solely from a
  label on the logical matrix.
- The concrete diagonal physical Z_H is supported on H, has zero compression,
  and has square compression equal to identity. Its local signs are +1/-1,
  so the square is the full physical identity. This directly refutes
  unrestricted multiplicativity of code compression. It is not a sparse
  matrix substituted for the physical Z_H.

No statement asserts that every supported operator preserves the code, that
compression preserves arbitrary products, or that every exact representative
is unitary or Hermitian.

## Validation and attempt boundaries

The sole validation command was the targeted wrapper, run once per retained
attempt with default source and runner limits:

```text
bash scripts/lake-build.sh PhysProof.Targets.GridThreeBoxClusterOperatorAccess
```

The private nonsymlink cache was copied with reflinks from the completed
LogicalZSupport worker while holding its shared build lock. A sampled olean had
independent inodes in seed and destination, and setup-worktree succeeded. The
first wrapper rebuilt affected dependencies. Historical paths in replayed
cache traces are retained in the raw stream; the new leaf's own compiler
invocation is bound to this exact worktree and source.

| Attempt | Exact source SHA256 | Actual result | Own diagnostics |
| --- | --- | --- | --- |
| 1 | `ecaad73083c1200f7224492bfe44d0019b262a296f5c42290ad8e0170bcded90` | FAILED, both exit records 1 | Three root helper/control goals, one propagated sorryAx guard error, eight unused-simp warnings |
| 2 | `8f993a8fdd9a6ab9a82be0d8f22ebf1f0ba5166c7963b79c7ac3bdf2c3145e3a` | PASS, both exit records 0 | Zero own warnings or errors |

Attempt 1 remains a whole-package failure despite the accepted definition and
compression-constraint guards. Its inner-self simplification needed the actual
norm-one facts, and its Z_H calculation needed explicit values of the public
configuration at H rather than unfolding a private dependency bit name. The
final fixes are proof normalization only. All three complete public
declarations, including their bodies, are byte-identical between attempts;
all four control headers are byte-identical. Only the last control proof and
private helpers changed. The full diff and both exact sources are retained.

The successful attempt completed 18,434 jobs. The own leaf reported 4.1 seconds;
the wrapper receipt reports 8.350 seconds. It has three exact-name checks,
three pure-kernel guards and three complete explicit axiom reports. Each
actual report lists `propext`, `Classical.choice`, and `Quot.sound`; the
packaging script records each report separately rather than presuming that
all declarations have the same axiom set. All four controls elaborated in the
same successful invocation.

Final source: 292 lines, SHA256
`8f993a8fdd9a6ab9a82be0d8f22ebf1f0ba5166c7963b79c7ac3bdf2c3145e3a`.

Final raw log: 2,467,419 bytes, SHA256
`e33f706f0d67ee8d9bd1ffb5e2aee24a6e718df6d85281148fd8c3c65e463781`.

Initial failed raw log: 2,472,212 bytes, SHA256
`511e85188bfca5c01d27fde5bb4ba3aa68d05719d3aacc8151f2c2dd88df27b1`.

This is author targeted incremental wrapper compilation with a private seeded
cache, together with independent source and evidence review. It is not an
independent clean replay, external-kernel check, canonical full build,
integration or publication. Dependency warnings and replayed diagnostic text
remain losslessly in the raw logs; zero own diagnostics does not mean that the
whole dependency stream has no warnings.

## Provenance and integration handoff

The twelve routed manuals were previously fully read in this continuous
collaboration and revalidated against their exact current hashes. The receipt
honestly records that basis, rather than claiming a new complete reading from
a summary. Twenty-three source/API/toolchain files are pinned, for thirty-five
manual/dependency pins total. Six protected inputs match the exact base bytes:
original GridAreaLaw, GridIsoperimetry, the root module, .sorry-db, lakefile and
the build wrapper. All four private preflight notes are preserved with their
source-bound proposal status.

The target imports the two reviewed support leaves. Their existing transitive
closure reaches Geometry through the established cluster/GHZ/Bell target
chain, so integration should add this leaf at the root only. Importing it back
into Geometry would invert that dependency. No root import was added by this
worker.

The package preserves exact source snapshots, raw and wrapper logs, dual exit
records, source delta, full header bindings, separate observed axiom reports,
cache/setup provenance, all three final reviews and reproducible packaging
scripts. Gzip records are deterministic and checked by lossless round trips.
The final artifact manifest covers every owned source and META file except
itself. The source commit identity is recorded before the manifest is generated;
the evidence commit then fixes the complete package. Parent will independently
verify and submit the exact fixed tip, and Gemini retains integration and
publication ownership.
