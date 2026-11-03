# Exact finite row-profile inequality

Author: Codex profile worker. Task: `codex-grid-cheeger-profile-2026-11-03`.

The new arithmetic leaf proves the frozen `profile_cheeger` statement for every
positive natural `L`, every profile `a : Fin L → ℕ`, and actual attained extrema
`m, M` satisfying `m ≤ a i ≤ M ≤ L`:

```
min (∑ i, a i) (L^2 - ∑ i, a i)
  ≤ (L / 2) * (profileMixedCount L a + (M - m)).
```

Here `profileMixedCount` counts precisely `0 < a i ∧ a i < L`, and `L / 2`
is natural-number division. No theorem signature was weakened. There are no
new admissions or project axioms. Both public declarations carry
`assert_pure_kernel` guards; `#print axioms profile_cheeger` reports exactly
`[propext, Classical.choice, Quot.sound]`.

This is the arithmetic component of the finite-grid Cheeger argument. It does
not identify a profile expression with the grid edge boundary. That geometry
is separately owned work. In particular this leaf does not claim a
size-independent area law, a Hamiltonian result, or a ground-state result.

## Proof and controls

The proof divides into the four endpoint cases for the attained extrema.
An empty row with no full row bounds the total by `mixedCount * M`, with
both factors at most `2 * (L / 2)`. The complementary case uses the actual
bounded natural subtraction `L - a i`; its sum and mixed count are proved.
When the range is nonzero and every row is mixed, or when both endpoint rows
exist and at least one row is mixed, the half-square cap suffices. The
constant-profile and entirely full/empty cases instead use the fact that
the total is an integer multiple of `L`, retaining the odd-size correction.

Inline controls cover empty/full counts, an explicit empty-profile theorem
instantiation, a positive constant mixed profile at `L = 5` (including a
headline-theorem instantiation), full/empty rows with no mixed rows,
complementary `L = 3` sharp profiles, a sharp full/empty/mixed `L = 5`
profile, and an all-mixed nonconstant profile. The equality controls witness
that the coefficient cannot simply be decreased for those profiles.

`audit_profiles.py` independently checks all 250,953 unordered profiles for
`L = 0,…,10` and 25,000 seeded random ordered profiles for `L = 1,…,200`.
All pass. Exhausting unordered profiles suffices for the finite empirical
check because the expression is permutation invariant. This is an empirical
statement audit, not a formal proof. Exact script and JSON results are retained.
The repository duplicate-name search found no existing declaration of this
API; the attempt log had no prior `profile_cheeger` entry.

## Source and validation

Base: freshly fetched `origin/main` at
`446410fe901071f1c68048c31e922e8ce52f6a1c`. No dependency merge was needed.
Owned source: `PhysProof/Targets/GridCheegerProfile.lean`.
Final source SHA-256:
`45bd14d87a83c75d90c2d6d834f2c62ee0be41127c72b4c4b8a85a9bf7b65413`.
`validation.json` binds the source, all attempt snapshots/logs, routed manual
hashes, toolchain and package manifest. The routed manual hashes matched the
same manuals already read during this collaboration.

The final command was run in this claimed worktree, with worker identity,
no assigned session and `LAKE_NO_EMIT=1`:

```sh
bash scripts/lake-build.sh PhysProof.Targets.GridCheegerProfile
```

`build-attempt-4.log`: exit 0; 6,311 jobs completed; own leaf 1.0 seconds;
both guards accepted and headline standard-trio axiom output. The exact
compiled source is also retained as `source-attempt-4.lean`.

There are three distinct own-file compatibility warnings: direct imports of
`Mathlib.Algebra.BigOperators.Group.Finset.Basic`, `Mathlib.Data.Fintype.Fin`,
and `Mathlib.Tactic` into a legacy non-module file. Each is repeated once for
`irArts` (six warning lines). There are no proof/tactic warnings or errors.
The warnings were not suppressed. The attempted module-mode alternative
cannot import the existing non-module `PhysProof.Util.AssertPureKernel`;
that unrelated file remains unchanged.

The cache was privately copied by the parent from the completed first-depth
worker and then configured with `setup-worktree`. `.lake` and `.lake/build`
are not symlinks; sampled source/destination `AssertPureKernel.olean` inodes
differ. Historical dependency traces in the wrapper log describe replayed
cache artifacts, not fresh commands in those older paths. The own-target
trace names this exact claimed worktree.

Evidence grade: targeted incremental local build and transitive standard-axiom
guards. This is not an independent clean replay, external-kernel check,
full integration build, or publication receipt.

## Preserved attempts

1. `source-attempt-1.lean` / `build-attempt-1.log`: failed on an omitted
   explicit finset argument to `sum_tsub_distrib`, a beta reduction before
   `omega`, missing `sum_ite` simplification, and an underconstrained `min`
   argument. No mathematical obstruction was found.
2. `source-attempt-2.lean` / `build-attempt-2.log`: module-style migration
   failed because `AssertPureKernel` is still non-module. Restored the
   compatible legacy style; no unrelated source was changed.
3. `source-attempt-3.lean` / `build-attempt-3.log`: complete proof passed.
4. `source-attempt-4.lean` / `build-attempt-4.log`: final source passed after
   clarifying prose precedence and adding two positive/boundary controls.

Failed source bytes and diagnostics are retained as failed attempts; a later
success is not attributed to those earlier exact sources.

## Independent review

`/root/half_cut` independently reviewed the final source hash above and the
exact final author log: PASS, no actionable findings. The review checked
attained extrema, all four cases, bounded natural complements, the separate
integer-multiple cases needed for parity, and the concrete controls. Its
evidence grade is independent source review plus observation of the author's
local build, not independent compiler replay, integration, or publication.

The parent independently reviewed the complete arithmetic draft: PASS on
case completeness, actual extrema, parity and scope. It specifically accepted
the recorded legacy/module compatibility warnings without suppressing them
or changing unrelated files. A final second-worker review is recorded in the
follow-up below before handoff.

Final review follow-up: `/root/loop_review` independently re-read the full
final source at the frozen hash and observed `build-attempt-4.log`: PASS,
no mathematical or scope findings. It confirmed the four attained-extrema
cases, natural-floor parity, complement conversion and degenerate profiles.
The parent then also bound its final PASS to that same hash and final log,
including the historical cache-replay provenance and three distinct warnings.
These reviews do not claim an independent compiler replay.
