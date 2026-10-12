# Actual finite-torus gauge-law invariance

Task: `wilson-torus-gauge-measure-2026-10-12`.
Owner: Codex torus-gauge-measure proof worker.
Worktree: `/home/mischa/.codex/worktrees/wilson-torus-gauge-measure/PhysProof`.
Branch: `codex/wilson-torus-gauge-measure`.
Fresh fetched origin/main base: `22549f07ded01abd4e0f393649f27897a908adbb`.
Source commit: `5a653953cd29fb2945b960ad5222eb2303d7c44e`.
Only the new `WilsonTorusGaugeMeasure.lean` and this META directory are owned.

The existing `siteGauge` now preserves the constructed finite product Haar
measure and the actual full-torus Wilson probability measure. The theorem
holds for every rank and dimension, nonzero torus side length, fixed site
gauge, and **every real beta**. It assumes no measure-invariance field.

Right invariance of normalized SU(N) Haar follows from uniqueness of probability
Haar, with the right-translation pushforward again a Haar probability measure.
This does not assume SU(N) commutes. Coordinatewise left/right multiplication
then preserves product Haar. The already-proved full-torus action invariance
preserves its exponential density; equality on measurable sets and the unchanged
positive partition normalization yield exact Wilson-law pushforward equality.

`siteGaugeEquiv` uses the existing inverse site gauge as its inverse.
`integral_siteGauge` gives exact real integral transport, and
`integrable_siteGauge_iff` transports integrability in both directions.
`bounded_integral_siteGauge` proves integrability on both sides for bounded
measurable real observables together with integral equality, so the symmetry
has a genuine-integral consumer and is not based on a default-zero integral.

The concrete controls cover identity, composition, inverse, side length one
with repeated plaquette links, negative beta and zero beta. A nonconstant
SU(2) center gauge on the actual two-dimensional side-four torus sends an
explicit link of the identity configuration to minus the identity, proving
that law invariance does not assert pointwise fixation of configurations.

No existing public type, statement or root import is changed. No continuum
limit, infinite-volume construction, mass gap or additional M2 closure is
claimed. The assumption `NeZero L` specifies the finite torus: `ZMod 0` is
infinite, and the coordinate product measure here requires finitely many edges.

## Validation and chronology

Final source SHA256:
`779ba55730ab4b4378c412c21273d2d154c9b39e4cc6ee7a7e0269b3065c985f`.
It is byte-identical to `build-03.source.lean.txt` and the signed source commit.
Each attempt retains its exact source, command environment, wrapper exit and
complete losslessly compressed log. `validation.json` binds their hashes.

All three builds were explicitly assigned **session 943**, with `SESSION_ID`
unset and `LAKE_NO_EMIT=1`. The parent subsequently reserved and assigned
**session 944**, only for future evidence, commit, push and submission actions.
The original claim and all completed build receipts retain 943; no session was
borrowed from `.session-number` or retrospectively relabeled. The source commit
and this evidence commit belong to the later assignment 944.

The parent transferred the exclusive compiler/cache slot after its full M2
integration passed. The worker copied the stable private covariance-integration
cache with `cp -a --reflink=auto` and ran `scripts/setup-worktree.sh`. The local
`.lake` is a private directory, not a symlink. The slot was released immediately
after the final successful build.

The command below ran from this worktree for final validation:

```sh
env -u SESSION_ID PHYSPROOF_AGENT='Codex torus-gauge-measure proof worker' \
  PHYSPROOF_INVESTIGATION_ID=wilson-torus-gauge-measure-2026-10-12 \
  PHYSPROOF_SESSION_ID=943 LAKE_NO_EMIT=1 \
  LAKE_BUILD_LOG=/home/mischa/.codex/worktrees/wilson-torus-gauge-measure/PhysProof/META/wilson-torus-gauge-measure-2026-10-12/build-03.log \
  bash scripts/lake-build.sh PhysProof.Physics.QFT.Constructive.WilsonTorusGaugeMeasure
```

Attempt 01 failed on finite-edge instance inference, ENNReal notation and the
bounded-integral probability instance. Attempt 02 fixed those and exposed a
coordinate-map elaboration timeout and the density lemma's namespace.
Attempt 03 supplied the explicit coordinate map and correct namespace; it
exited **0**, freshly built the new module in **2.7 seconds**, and ended
`Build completed successfully (3325 jobs).` The main Wilson-law conclusion and
all-real-beta scope were unchanged throughout. No failed attempt is claimed
as a proof.

The final full decompressed log SHA256 is
`6fadd82af05cb00fd591487c683eee75228e5940020b5df531e9de5031cb13e6`;
its deterministic gzip SHA256 is
`05f98dd61014c084d7641de7b8294dbba47812045f3909519db2f99c80f46b6d`.
The module has zero warnings/errors. All **4 no-sorry** and **11 pure-kernel**
guards pass; the three printed principal closures contain only
`propext`, `Classical.choice`, and `Quot.sound`.

Normal source commit hooks passed, including secrets and bound-widening checks.
The expected sorry-db guard warning left the canonical catalogue unchanged;
catalogue regeneration belongs to the integrator. Git author and committer are
`mischa <github+mischa@thisness.us>`; the source commit's signature was verified
with key `BF1D15B97643FB92777EABF40603BC876BB7E4B0`.

Independent final source/evidence review is recorded in `validation.json`.
The registry submission will bind the fixed signed evidence tip. Requested
integrator root import:

```lean
import PhysProof.Physics.QFT.Constructive.WilsonTorusGaugeMeasure
```

Full integration build, canonical scans, root import, lifecycle and publication
remain the named integrator's work. Preserve this branch/worktree until the
owner-reviewed handoff is complete.
