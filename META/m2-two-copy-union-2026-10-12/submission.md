# Session 941: actual two-copy union-mark law

Task and investigation: `m2-two-copy-union-2026-10-12`.
Owner: Codex two-copy union proof worker.
Branch: `codex/m2-two-copy-union`.
Source commit: `c795e59303827790f8d0275680ffdd1b9d360aa9` (normal GPG signing verified).
Source SHA256: `a3146d01a8d84ac477ede9f6f888e6134503c118ac60518e7d580e6f82929c54`.
Reviewed dependency: `8d6c502e148086adf9e0372124b5324bfee873b6`, from
`m2-u4-domination-2026-10-12`. The submitted fixed SHA is the subsequent commit
carrying this evidence; the registry records that exact tip. No older public
statement or root import file was edited.

## Proven result

For the actual law `J = activatedJoint P β`, `twoCopyJoint P β` is definitionally
`J.prod J`, and `unionJoint P β` is its measurable pushforward retaining `(U,V)`
and the union of the two activation marks. Both are probability measures when
`0 ≤ β`. The exact configuration-pair marginal is
`(wilsonGibbs P β).prod (wilsonGibbs P β)`.

The local union activity is exactly `f(U)+f(V)+f(U)*f(V)`, where `f` is the
existing plaquette activity. It also equals the activity at coupling `2*β`
of the average of the two genuine plaquette actions. The latter stays in `[0,2]`.
The collapsed mark weight is
`exp(-4*β)^P.card * ∏ p ∈ C.val, unionActivity β p (U,V)`.
For every measurable set `S` of configuration pairs and every union mark `C`,
`unionJoint_fiber` proves the exact integral of this density against product
configuration Haar on `S`, multiplied by `(ofReal Z)⁻¹ ^ 2` using the existing
Wilson partition function. `unionJoint_rectangle_integral` extends it to every
set of union marks. The finite union convolution is proved by actual mark
reindexing and the three nonempty per-plaquette choices.

With `R ⊆ P`, `B ⊆ P \ R`, `0 ≤ β`, and arbitrary measurable `S`, the main bound is:

```text
K(S × {C | C.val \ R = B ∧ R ⊆ C.val})
  ≤ ofReal(activationBound (2*β))^R.card * K(S × {C | C.val \ R = B}).
```

`unionJoint_prescribed_links` also proves the unconditional-mark estimate
`K(S × {C | R ⊆ C.val}) ≤ ofReal(activationBound (2*β))^R.card * K(S × univ)`.
Taking `S = univ` gives `unionJoint_prescribed`. The scalar identity
`activationBound_two_mul` identifies the bound as `1-exp(-4*β)`.
All formulas remain undivided; a zero conditioning mass forces zero cylinder mass.
No independence between the integrated marks in a copy is assumed.

## Controls and limits

The source includes exact empty-family and zero-coupling pushforwards to product
Haar with the empty mark, zero mass for nonempty prescribed sets at zero coupling,
empty-prescription normalization, empty link-event mass zero, repeated-mark
exponent one and two genuinely distinct finite SU(2) anchor plaquettes with
exponent two. Actual identity, mixed identity/center-flip and double center-flip
configurations exercise the density. Strict positivity at the identity pair is
only a pointwise density statement, not a claim about the Haar mass of a singleton.

This is a finite actual union-law estimate. Full increasing-event stochastic
domination, block-swap invariance, covariance comparison, correlation decay,
infinite volume, and the Yang–Mills mass gap remain later work.

## Validation and provenance

Private `.lake` was seeded by `bash scripts/setup-worktree.sh` only after the
integrator cleared its stable cache and compiler slot; `.lake` is not a symlink.
The source was held fixed while each compiler ran. The exact successful command is:

```sh
env PHYSPROOF_AGENT='Codex two-copy union proof worker' PHYSPROOF_SESSION_ID=941 PHYSPROOF_INVESTIGATION_ID=m2-two-copy-union-2026-10-12 LAKE_NO_EMIT=1 LAKE_BUILD_LOG=META/m2-two-copy-union-2026-10-12/build-03.log bash scripts/lake-build.sh PhysProof.Physics.QFT.Constructive.WilsonActivatedTwoCopy
```

`build-03.log.exit` is `0` and the log ends `Build completed successfully (3298 jobs).`
All 14 `assert_no_sorry` and 36 `assert_pure_kernel` guards passed. The five
printed principal closures are exactly `[propext, Classical.choice, Quot.sound]`.
No new-module warnings or errors were emitted. `validation.json` binds the full
logs and each attempted source to hashes. Failed attempts 01 and 02 are retained;
they exposed elaboration and redundant-tactic errors, not a reason to weaken any
statement. Console duplicates were removed only after byte equality with the
retained full wrapper logs was verified.

The initial source preparation was explicitly unassigned, with no compilation or
emission. The integrator assigned session 941 before all three builds and source
commit. `LAKE_NO_EMIT=1` remained set during canonical publication to avoid report
refresh races. The compiler slot was released after build 03; no later compiler
was run. Full integration build, root import and publication are the integrator's
remaining actions, not claims of this worker receipt.

Actual Git author/committer: `mischa <github+mischa@thisness.us>`, from the existing
configuration. Normal hooks and signing were used without bypass. The source
commit hook warned that canonical `.sorry-db` refresh is pending; it explicitly
did not modify the catalogue and passed. Canonical catalogue regeneration remains
with the integrator. `source-commit.log` records the complete hook result.
Independent review PASS is attributed in `review.md`.

Required root import:

```lean
import PhysProof.Physics.QFT.Constructive.WilsonActivatedTwoCopy
```

Preserve this branch/worktree until integration is reviewed. No lifecycle,
deployment, global session reservation or canonical checkout mutation was run by
this worker.
