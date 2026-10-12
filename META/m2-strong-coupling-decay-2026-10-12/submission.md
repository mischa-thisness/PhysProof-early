# Actual finite-volume Wilson strong-coupling decay

Task/investigation: `m2-strong-coupling-decay-2026-10-12`.
Owner: Codex strong-coupling-decay proof worker.
Branch: `codex/m2-strong-coupling-decay`.
Worktree: `/home/mischa/.codex/worktrees/m2-strong-coupling-decay/PhysProof`.
Reviewed signed dependency base: `8fb3a5bb632cffe4dc3e4a1660ae5312b106cbbd`,
explicitly approved by the parent because it combines actual covariance
comparison, torus gauge observables, and the actual connection tail.
Dependencies: `m2-covariance-comparison-2026-10-12`,
`m2-connection-bound-2026-10-12`, and `m2-torus-gauge-2026-10-12`.

Source: `PhysProof/Physics/QFT/Constructive/WilsonStrongCouplingDecay.lean`.
Source SHA256: `28a7f72bc1b93946dc63f676bfc27e5e162531beb5212cc1d5c7276585612a8e`.
Signed source commit: `29835bd8705466164c06ca1a71eacf36f2c2952b`.
The fixed subsequent evidence commit is recorded by the coordination registry. Existing statements
and the root import file remain unchanged.

## Result and mathematical boundary

Let `q = activationBound (2 * β) = 1 - exp(-4β)` and
`r = degreeBound d * q`. For `β ≥ 0`, `r < 1`, disjoint finite supports `S,T`,
and the actual extended plaquette-graph cutoff `SeparatedAt S T m`,
`abs_covariance_geometric` proves

```text
|covariance F G (wilsonGibbs (torusPlaquettes d L) β)|
  ≤ 2 * MF * MG * |touching S| * q * r^m / (1-r).
```

The observable hypotheses are measurable real `F,G`, locality `DependsOn F ↑S`
and `DependsOn G ↑T`, nonnegative `MF,MG`, and uniform absolute bounds by those
constants. The proof combines the existing actual-law covariance comparison
with the existing actual union connection probability estimate. The conversion
from ENNReal to real probability explicitly proves the nonnegative tail and uses
`ENNReal.toReal_le_of_le_ofReal`; no finite-mass fact is silently assumed.

In dimension four, `degreeBound 4 = 20` and source incidence is at most `6|S|`.
For `|S| ≤ K` and `0 ≤ β < 1/80`, `abs_covariance_four_geometric` gives

```text
|covariance F G μ| ≤ MF * MG * (12 K q / (1-20q)) * (20q)^m.
```

The constants have no gauge-rank, side-length, or volume factor. The cutoff is
the actual `SeparatedAt` relation; no conversion to Euclidean or physical
distance is asserted.

For `0 < β < 1/80`, `decayRate β = -log(20q)` is proved strictly positive,
and `geometric_eq_exp_rate` identifies `(20q)^m` exactly with
`exp(-decayRate β * m)`. `abs_covariance_four_exponential` exports that form.
The logarithmic rate is not claimed positive at `β = 0`.

On the fixed interval `0 ≤ β ≤ 1/160`, `q ≤ 1/40`, `20q ≤ 1/2`, and the
prefactor is at most `3K/5`. `abs_covariance_four_uniform` therefore proves

```text
|covariance F G μ| ≤ MF * MG * (3K/5) * exp(-log(2) * m).
```

`log_two_pos` proves the fixed rate is positive. The zero-coupling branch uses
the proved zero-covariance theorem for disjoint supports. This avoids treating
`log(0)` as the positive rate. Empty support bounds and cutoff zero remain
legitimate endpoints of the statements.

These are actual finite-volume covariance upper bounds. This module proves no
positive cross-covariance, positive variance, infinite-volume limit, continuum
limit, or mass gap. The independent nondegeneracy unit is not a dependency.

## Concrete full-plaquette controls

The module uses the actual normalized SU(2) plaquette observables
`originObservable` and `displacedObservable` from `WilsonTorusGauge`, on the
two-dimensional torus of side four. Their full four-link supports are disjoint;
their touching sets are disjoint and each contains five plaquettes.
`square_separated_one` derives an actual positive cutoff `m = 1` from that
disjointness using extended graph distance.

At `β = 1/160`, the degree bound is four, so the actual connection tail is
at most `5 * (1/40) * (4/40) / (1-4/40) = 1/72`.
`square_connection_le_one_over_72` proves that actual event bound.
The observable bounds are both one, and
`square_covariance_le_one_over_36` proves the actual covariance bound `1/36`.
These constants use the full plaquette supports; the earlier single-link
`1/180` example is not reused. `square_covariance_zero` supplies the actual
zero-coupling control for the same observable pair.

Inline examples also instantiate the positive rate and exact exponential at
`β = 1/160`, a cutoff-zero exponential identity, and the actual touching count.

## Validation and chronology

This investigation was explicitly **unassigned** throughout source preparation,
all three builds, and the signed source commit. Both `PHYSPROOF_SESSION_ID` and
`SESSION_ID` were unset, and `LAKE_NO_EMIT=1`. After the actual canonical
reservation, the parent explicitly assigned **session 943** for future submission
actions. The evidence commit, branch push, and registry submission use that
assignment; the source commit and all build receipts retain their null-session
chronology. No session value was borrowed from `.session-number`.

After the parent explicitly transferred the compiler/cache slot, the worker
copied the stable reviewed integration cache with `cp -a --reflink=auto` from
`/home/mischa/.codex/worktrees/m2-covariance-integration/PhysProof/.lake`, then ran
`bash scripts/setup-worktree.sh`. The resulting private `.lake` is not a symlink.
Source inputs remained fixed throughout each compiler invocation.

Successful command (the actual log variable used the equivalent absolute path):

```sh
env -u PHYSPROOF_SESSION_ID -u SESSION_ID PHYSPROOF_AGENT='Codex strong-coupling-decay proof worker' PHYSPROOF_INVESTIGATION_ID=m2-strong-coupling-decay-2026-10-12 LAKE_NO_EMIT=1 LAKE_BUILD_LOG=META/m2-strong-coupling-decay-2026-10-12/build-03.log bash scripts/lake-build.sh PhysProof.Physics.QFT.Constructive.WilsonStrongCouplingDecay
```

`build-03.log.exit` is `0`; the actual new-module build took **2.2 seconds**.
The log ends `Build completed successfully (3366 jobs).` Its SHA256 is
`bc936823d663c7d91d344d10dbb07eeaa832ec15094cea4e91d7864f2d1f1eed`.
The successful source snapshot is byte-identical to the final source.

All **6** no-sorry and **15** pure-kernel guards pass. Three printed principal
closures (`abs_covariance_four_exponential`, `abs_covariance_four_uniform`,
`square_covariance_le_one_over_36`) contain only
`[propext, Classical.choice, Quot.sound]`. There are no warnings or errors in
the final new-module build. `git diff --check` passed.

Attempt 01 already compiled every principal theorem, but failed at the final
cutoff-zero example because natural-number cast zero did not match literal real
zero. Attempt 02 repaired that example and passed, with style warnings. Attempt
03 only shortens two lines and uses `norm_num` for the same zero endpoint. All
three exact source snapshots, full logs, exits, and environment receipts are
preserved. No hypothesis or conclusion was weakened during iteration.

Independent read-only reviewer `/root/next_unit_scout` passed the entire final
source, mathematical constants, and evidence at the exact source hash above.
The reviewer independently verified all three source/log hashes and exit/environment
receipts, byte identity with the successful snapshot and signed source-commit
blob, the source signature, guard results, standard axiom closures, and the
null-build versus future-session-943 chronology. No blocker was found; the
reviewer ran no compiler and made no source or cache changes.

The compiler slot was explicitly released after the successful final build.
Normal signed Git commits and normal hooks are used; the actual author and
committer identity is `mischa <github+mischa@thisness.us>`. The source hook's
expected canonical catalogue warning is retained in `source-commit.log`; the
worker did not modify `.sorry-db` or bypass checks.

## Integration handoff

The named integrator should add:

```lean
import PhysProof.Physics.QFT.Constructive.WilsonStrongCouplingDecay
```

The integrator owns the full integration build, canonical report regeneration,
session assignment and records, main integration, and publication. This receipt
establishes targeted local validation and worker submission only. Preserve the
submitted branch and worktree.
