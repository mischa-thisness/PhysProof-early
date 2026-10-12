# Actual four-dimensional M2 example and uniform family

Task: `m2-strong-coupling-example-2026-10-12`.
Owner: `Codex strong-coupling-example proof worker`.
Assigned session: **943**, explicitly assigned before this task began.
Branch: `codex/m2-strong-coupling-example`.
Worktree: `/home/mischa/.codex/worktrees/m2-strong-coupling-example/PhysProof`.

The parent approved the reviewed dependency base
`8fb3a5bb632cffe4dc3e4a1660ae5312b106cbbd`, then exact submitted dependencies
`6cad1ac393291bd444177f3e2cf6f6c101fd82e8` (nondegeneracy) and
`39ad79b79c8bb533acbc2813890c1b0ccf2fb27a` (strong-coupling decay).
Their signatures were verified, and normal merges produced the signed claim base
`a1532e3e2e1ac74887e71f8f9e92c3aec03a9824`. The consumer needs both the actual
four-dimensional positive-variance witnesses and the volume-uniform covariance
bound. These related dependencies are recorded by the atomic task claim.

Only `PhysProof/Physics/QFT/Constructive/WilsonStrongCouplingExample.lean` and
this metadata directory are owned. Existing statements, imported modules, the
root import file, canonical reports, and lifecycle state are unchanged.

## Proved result and scope

`four_m2_witness` packages one actual pair of normalized SU(2) plaquette traces
on the four-dimensional periodic lattice of side four: the plane-01 plaquettes
based at `(0,0,0,0)` and `(2,1,0,0)`. Both full supports have four links. The
supports and their incident-plaquette sets are disjoint. `four_separated_one`
derives the actual extended plaquette-graph cutoff `SeparatedAt S T 1`.

The same pair is continuous, local to those actual supports, pointwise bounded
in absolute value by one, and invariant under the actual site gauge action.
Under the same actual Wilson law at the positive coupling `beta = 1/320`, both
individual variances are strictly positive and the absolute cross covariance
is at most **1/5**. Positive variance comes from the reviewed continuous
nonconstant-observable theorem under the positive Gibbs density; no singleton
is assigned positive Haar mass.

The covariance arithmetic consumes the proved incidence bound `|touching S| <=
6|S|` and degree bound 20. With `q = 1-exp(-4 beta) <= 1/80`, the resulting
`960 q^2/(1-20q)` is at most `1/5`, with a strictly positive denominator. No
exact touching-cardinality assumption is inserted.

`m2_four_uniform K` chooses constants before quantifying over gauge rank `N`,
torus side length `L` with `NeZero L`, observables, and supports. Its constants
are `C = 3K/5 >= 0`, `a = log 2 > 0`, and `beta0 = 1/160 > 0`. For disjoint
supports `S,T` with `S.card <= K`, actual `SeparatedAt S T m`, and
`0 <= beta <= beta0`, bounded measurable real observables local to those
supports satisfy

```text
|covariance F G (wilsonGibbs (torusPlaquettes 4 L) beta)|
  <= MF * MG * C * exp(-a*m).
```

There is no rank, side-length, volume, or target-support-cardinality factor in
these constants. At `K = 0`, the theorem honestly permits `C = 0`; strict
positivity is asserted only for `a` and `beta0`. The generic theorem applies to
all such local observables, including the gauge-invariant class. Separation is
actual extended plaquette-graph distance, not a physical-distance conversion.

`four_zero_coupling_control` proves that this same separated pair retains
positive individual variances at zero coupling while its cross covariance is
zero. `four_overlap_control` proves positive self covariance at zero coupling.
These distinguish fluctuation nondegeneracy from nonzero cross covariance and
show why support disjointness matters. No nonzero separated cross covariance,
infinite-volume construction, continuum limit, or mass gap is claimed.

## Exact-source validation

Final source SHA256:
`6205e2e03f6d5485d644f4a76de5d137153383f64692cbd36545308993c28cec`.
Signed source commit: `61c57e8687ea604b99eb2b9543b6a8cb83b9d7fc`.
Normal hooks passed, including secret and bound-widening checks. The expected
canonical sorry-catalogue warning is retained in `source-commit.log`; no hook
was bypassed and no canonical catalogue was edited.

`source.sha256`, `validation.json`, source snapshots, command JSON, compressed
full logs, and wrapper exit/target receipts bind both compilation attempts.
The final snapshot is byte-identical to the source.

The parent transferred the exclusive compiler/cache slot before the worker
copied the stable private covariance-integration `.lake` cache with
`cp -a --reflink=auto` and ran `bash scripts/setup-worktree.sh`. The resulting
private cache is a real directory. No cache or compiler operation ran before
that clearance; the slot was explicitly released after the final build.

Every build in this task used the explicit assigned session **943**, unset
`SESSION_ID`, and `LAKE_NO_EMIT=1`. This differs from the precursor tasks, whose
earlier null-session build records remain unchanged. No session number was
borrowed from `.session-number`.

The following is the equivalent command from this worktree; the actual
invocation used the corresponding absolute path for `LAKE_BUILD_LOG`:

```sh
env -u SESSION_ID PHYSPROOF_AGENT='Codex strong-coupling-example proof worker' PHYSPROOF_INVESTIGATION_ID=m2-strong-coupling-example-2026-10-12 PHYSPROOF_SESSION_ID=943 LAKE_NO_EMIT=1 LAKE_BUILD_LOG=META/m2-strong-coupling-example-2026-10-12/build-02.log bash scripts/lake-build.sh PhysProof.Physics.QFT.Constructive.WilsonStrongCouplingExample
```

Attempt 01 failed at the concrete touching-set consumption's default recursion
limit and at the missing `LatticeRectangle` namespace for `Edge`. Attempt 02
only opened that namespace and raised `maxRecDepth` locally to 16384 for
`four_separated_one`. No premise, conclusion, constant, or mathematical proof
strategy changed. The failed source and complete failed log are preserved.

Attempt 02 exited **0**, built the actual new module in **1.8 seconds**, and
ended `Build completed successfully (3375 jobs).` The decompressed log SHA256 is
`5e62e73def5b95a96111147ee000665be9f2ef1c7670aaa9828c540337bf92dd`;
the deterministic gzip SHA256 is
`df42ec20ae7f5fb50971ce682e7f3a0757009d59d4041759610b3f8d2882a2d7`.
There are zero warnings or errors from the new module. All **3 no-sorry** and
**6 pure-kernel** guards pass; the three printed principal closures contain
only `[propext, Classical.choice, Quot.sound]`. `git diff --check` passed.

Independent reviewer `/root/joint_measure` has passed the complete final source,
its mathematical content, statement preservation, exact source/snapshot identity,
raw log and exit evidence, guards, standard axiom closures, and session chronology.
The deterministic compressed crossreferences are recorded in `validation.json`.
The parent and `/root/startup_review` independently passed the draft mathematics.
Reviewers performed no compiler/cache operations or source edits.

## Integrator handoff

After normal signed commits and branch push, the registry submission records
the fixed final tip. The named integrator should add this root import alongside
imports for both submitted dependencies:

```lean
import PhysProof.Physics.QFT.Constructive.WilsonStrongCouplingExample
```

A full integrated build, canonical source census and scans, roadmap disposition,
main integration, and publication remain the integrator's responsibility. This
receipt records targeted worker validation and submission only. Preserve the
worker branch and worktree until the owner-reviewed handoff is complete.
