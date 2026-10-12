# Actual union-law block swap: fixed-source submission

Task/investigation: `m2-activated-swap-2026-10-12`.
Owner: Codex activation-swap proof worker.
Branch: `codex/m2-activated-swap`.
Source commit: `789af3e21581e1772fb0ae5a52d83fc832f44fde` (normal GPG signature verified).
Source SHA256: `e3fe54c4ac860db1ab5d7bd3eb6eb8320f01350bb62bb023071609f037e77d10`.
Reviewed dependency: `7c5cf13f25ccf96212a595ebcea113bc3964a057`, from
`m2-two-copy-union-2026-10-12`. The submitted fixed SHA is the subsequent commit
carrying this evidence; the coordination registry records that exact tip.
No existing statement or root import file was modified.

## Result and precise boundary

`swapBlock B` exchanges the two actual link configurations exactly at links in
the fixed finite block `B`. It is measurable and involutive. Its lift
`swapUnionBlock P B` leaves the union activation mark unchanged, is also measurable
and involutive, and leaves its closure event invariant.

`BlockClosed B C` requires, for each actual plaquette tuple `p` in `C.val`, either
all four link labels `(p i).1` to belong to `B` or all four to lie outside it.
It uses the actual tuple, respecting orientations and repeated links. The empty
mark satisfies it for every block; the empty and full blocks satisfy it for every
mark. It is a measurable condition on the finite mark space.

`measurePreserving_swapBlock` proves preservation of the product configuration
Haar measure. The proof regroups the pair of configurations into one pair per
link, applies Mathlib's product of the local pair swaps/identity maps, and regroups.
There is no assumed global Haar-invariance premise.

For every real coupling, `unionWeight_swapBlock` proves pointwise equality of the
actual union weights when the mark is closed. Each active plaquette's two actions
are exchanged together or both left unchanged, preserving its symmetric union
activity. No invariance of an individual mixed plaquette is asserted.

For `0 ≤ β`, `unionJoint_swapBlock_restrict` proves the actual measure identity:

```text
((unionJoint P β).restrict (blockClosedEvent P B)).map (swapUnionBlock P B)
  = (unionJoint P β).restrict (blockClosedEvent P B).
```

The proof uses the predecessor's exact union rectangle density, product-Haar
change of variables, and finite-measure rectangle extensionality.
`measurePreserving_swapUnionBlock_closed` exports the measure-preserving form.
Restriction is not replaced by a conditional probability or divided by event
mass. The theorem remains meaningful for zero-mass restrictions.

The entire law is also preserved at zero coupling, for the empty plaquette family
at every coupling, and by the full-block exchange at nonnegative coupling.

## Concrete controls

The four-link finite SU(2) anchor block satisfies closure. An actual mixed pair
`(1, centerFlip 0)` is exchanged and its active union density is preserved.
The block `{0}` fails closure for the active anchor. For the pair
`(centerFlip 0, centerFlip 1)`, it produces `(1, centerFlip 0 * centerFlip 1)`.
The two genuine plaquette actions change from `(2,2)` to `(0,0)`, and
`anchor_cut_changes_density` proves that the active union fiber density changes
from zero to strictly positive when `β > 0`. A concrete `β = 1/32` instance
establishes unequal densities.

This negative control is pointwise. No inference of positive singleton Haar mass
or of measure noninvariance on a positive-mass set is drawn from it. No
cluster-dependent swap, covariance identity, observable comparison, connection
probability, correlation decay or mass gap is claimed here.

## Validation and chronology

This investigation remains explicitly **unassigned** throughout source preparation,
all three target builds and source commit. Both `PHYSPROOF_SESSION_ID` and
`SESSION_ID` were unset, and `LAKE_NO_EMIT=1` was set. No value was borrowed from
`.session-number`. The parent explicitly cleared private cache setup and
unassigned compilation after session 941's heavy canonical checks completed;
that clearance superseded the earlier hold through publication. Any later
session assignment must not relabel this earlier compilation as assigned work.

The private `.lake` was created using `bash scripts/setup-worktree.sh` from the
then-stable canonical cache and verified not a symlink. Each source input was
held fixed while its compiler ran. Successful exact command:

```sh
env -u PHYSPROOF_SESSION_ID -u SESSION_ID PHYSPROOF_AGENT='Codex activation-swap proof worker' PHYSPROOF_INVESTIGATION_ID=m2-activated-swap-2026-10-12 LAKE_NO_EMIT=1 LAKE_BUILD_LOG=META/m2-activated-swap-2026-10-12/build-03.log bash scripts/lake-build.sh PhysProof.Physics.QFT.Constructive.WilsonActivatedSwap
```

`build-03.log.exit` is `0`. The complete log ends
`Build completed successfully (3299 jobs).` The new module took 2.3 seconds in
that successful run. All seven no-sorry and 31 pure-kernel guards passed. Four
printed principal closures contain only `[propext, Classical.choice, Quot.sound]`.
There were no warnings or errors in the new module.

Attempts 01 and 02 remain fully recorded. They exposed one congruence timeout,
equivalent finite-condition decidability representations, and an empty-mark type
annotation; proofs were repaired without changing any statement. Duplicate
console files were removed only after byte equality with the retained wrapper
logs was verified. `validation.json` contains each log/source hash and its null
session field. The heavy-job slot was released after build 03; no later compiler
was run.

Normal Git hooks and signing were used without bypass. Actual author/committer:
`mischa <github+mischa@thisness.us>`, using the existing Git configuration. The
source hook passed with a warning about pending canonical `.sorry-db`
regeneration; it did not modify that catalogue. Canonical report regeneration
remains the integrator's job. `source-commit.log` records the hook output.

The original uncompiled draft review is preserved in `draft-review.md`; final
exact-source review is recorded separately in `review.md`. These are attributed
reviews, with successful compilation independently recorded in the logs.

Required root import:

```lean
import PhysProof.Physics.QFT.Constructive.WilsonActivatedSwap
```

Full integration build, canonical report regeneration, landing and publication
remain integrator actions. Preserve the submitted branch/worktree until review
and integration. No lifecycle, deploy, session reservation or canonical source
mutation was run by this worker.
