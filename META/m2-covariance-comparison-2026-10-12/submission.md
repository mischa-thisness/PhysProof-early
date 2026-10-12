# Actual cluster swap and covariance comparison

Task/investigation: `m2-covariance-comparison-2026-10-12`.
Owner: Codex covariance-comparison proof worker.
Branch: `codex/m2-covariance-comparison`.
Worktree: `/home/mischa/.codex/worktrees/m2-covariance-comparison/PhysProof`.
Reviewed dependency base: `b69844afce023d03644e355a82e889169906007d`, the parent-approved
signed merge containing the actual fixed-block swap and activated connectivity.
Dependencies: `m2-activated-swap-2026-10-12` and
`m2-activation-connectivity-2026-10-12`.

The new source is `PhysProof/Physics/QFT/Constructive/WilsonCovarianceComparison.lean`.
Source SHA256: `30d716ac7ec28438ca0e7e413414f39dc7133ccec26ac0705e4cafebd85149bf`.
Signed source commit: `f1ba3ff72f62a468eb4f2b02a93256e72d886661`.
No existing Lean statement or root import was changed. The fixed submission SHA
is the subsequent evidence commit recorded by the shared coordination registry.

## Exact result

The source constructs the actual map

```text
clusterSwap S ((U,V),C) = (swapBlock ((Cluster C S).toFinset) (U,V), C).
```

It is a measurable involution. `clusterBlock_closed` proves every active actual
plaquette tuple lies wholly inside or wholly outside the selected link cluster.
For each finite mark fiber, the existing fixed-block restricted-law symmetry
therefore applies. Restricting again to that fiber removes the outer closure
restriction. Summing the disjoint fibers proves
`measurePreserving_clusterSwap` for the actual full `unionJoint` at `0 ≤ β`.
There is no premise assuming the desired cluster-swap preservation.

The main `abs_covariance_le_connection` theorem states, for finite torus supports
`S,T`, nonnegative coupling `β`, measurable real observables `F,G`, locality
premises `DependsOn F ↑S` and `DependsOn G ↑T`, and nonnegative uniform bounds
`MF,MG` satisfying `|F U| ≤ MF` and `|G U| ≤ MG` for every configuration:

```text
|covariance F G (wilsonGibbs (torusPlaquettes d L) β)|
  ≤ 2 * MF * MG * (unionJoint (torusPlaquettes d L) β).real
      (Set.univ ×ˢ {C | Connected C S T}).
```

The asymmetric integrand `(F U - F V) * G U` has precisely the covariance
integral, using the proved configuration-pair marginal and product integration.
Bounded measurability supplies `MemLp F 2`, `MemLp G 2`, and integrability of the
expanded terms and the full integrand before any integral subtraction or event
split. The first observable is exchanged by the cluster swap; on no connection,
the second is unchanged. The integral there cancels by actual measure
preservation. The remaining integral is bounded pointwise by `2 * MF * MG`.

No independence of integrated marks is assumed. No disjointness is needed in the
main theorem. The comparison is not conditioned on an arbitrary link event;
such conditioning would require an additional symmetry of that event. No
gauge invariance of arbitrary observables, quantitative connection tail,
correlation decay, continuum limit, or mass gap is claimed in this unit.

## Controls

* `covariance_eq_zero_of_connection_null` treats zero connection mass without
  dividing by it.
* `covariance_empty_support` and the empty-support event identities give the
  constant-observable endpoint.
* `covariance_zero_bound` handles a zero uniform bound, even when supports overlap.
* `connection_mass_zero_coupling` uses the actual empty-mark pushforward at
  `β = 0`; `covariance_zero_coupling` proves zero covariance for disjoint supports.
* `connection_mass_overlap` proves connection probability one when supports
  overlap, including at `β = 0`. This does not claim zero variance.
* Concrete finite SU(2) examples use the two-dimensional torus of side two:
  equal singleton supports have connection mass one, distinct singleton
  supports have zero connection mass at zero coupling, and empty source cluster
  swap is the identity for every actual pair and activation mark.

## Validation, assignment, and review

The worktree and atomic claim were created while the investigation was explicitly
unassigned. Both session variables were unset; no compilation or event emission
occurred then. After the actual canonical reservation, the parent explicitly
assigned session **942** for future work. Both builds and both signed commits are
under that assignment. Earlier unassigned setup remains recorded as such in
`preflight.json`; it is not retrospectively relabeled.

The parent cleared the heavy-job slot after the gauge worker released it. Private
cache setup used `bash scripts/setup-worktree.sh`; `.lake` is a private directory,
not a symlink. The source was fixed during each compiler invocation.

The successful command was:

```sh
env -u SESSION_ID PHYSPROOF_AGENT='Codex covariance-comparison proof worker' PHYSPROOF_INVESTIGATION_ID=m2-covariance-comparison-2026-10-12 PHYSPROOF_SESSION_ID=942 LAKE_NO_EMIT=1 LAKE_BUILD_LOG=META/m2-covariance-comparison-2026-10-12/build-02.log bash scripts/lake-build.sh PhysProof.Physics.QFT.Constructive.WilsonCovarianceComparison
```

The actual log uses the equivalent absolute `LAKE_BUILD_LOG` path.
`build-02.log.exit` is `0`. The new module built in 3.4 seconds, and the log ends:

```text
Build completed successfully (3359 jobs).
```

Full successful log SHA256:
`0803be9f169279d236801dd74c44b12e522ccff3e4f340badabe832c0c284213`.
All **7** no-sorry and **21** pure-kernel guards passed. The four printed principal
closures (`measurePreserving_clusterSwap`, `integral_covarianceIntegrand`,
`abs_covariance_le_connection`, `covariance_zero_coupling`) contain exactly the
standard axioms `[propext, Classical.choice, Quot.sound]`. The new module has no
warning or error in the successful build. `git diff --check` passed.

Failed build 01 is retained with its exact source snapshot, environment, full log,
and exit code. Build 02 repairs only elaboration: local classical instance,
explicit pairwise lambda and integral function/type arguments, typed measurable
embedding, and an underscored unused bound binder with its premise retained.

Independent read-only reviewer `/root/next_unit_scout` re-read the final source,
all endpoint controls, failed-to-successful source diff, and successful receipt
at the exact source hash above. The reviewer reported PASS, no statement
weakening, no mathematical blocker, matching source snapshot/log/exit, all guards,
and standard axiom closures. The reviewer ran no compiler and made no edits.
An additional independent complete-source and receipt review by
`/root/startup_review` passed at the same exact source hash and confirmed the
fiber assembly, integrability, factor two, all controls, and both build receipts.

Normal signing and hooks are used. Actual author/committer identity is
`mischa <github+mischa@thisness.us>`. Source commit hooks passed secret scanning
and bound-widening checks; their expected warning identifies pending canonical
catalogue regeneration. The worker did not modify `.sorry-db` or bypass hooks.
The compiler slot was explicitly released to the parent after successful build.

## Integration handoff

Add the root import:

```lean
import PhysProof.Physics.QFT.Constructive.WilsonCovarianceComparison
```

The named integrator owns root import, full integration build, canonical report
regeneration, session records, integration, and publication. This receipt records
a targeted locally verified branch submission, not those later stages. Preserve
the submitted worktree and branch.
