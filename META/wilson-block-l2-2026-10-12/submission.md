# Actual Wilson block averaging as L2 projection

Task: `wilson-block-l2-2026-10-12`.
Owner: Codex block-L2 proof worker.
Branch: `codex/wilson-block-l2`.

For every real beta, every finite action family P and block B, and every
bounded measurable real observable F, the actual normalized heat bath agrees
almost everywhere with Mathlib's `condExpL2` projection onto the actual outside
sigma algebra. The source proves genuine square integrability of F, its block
average KF, and the residual F - KF.

The principal scalar result is the exact decomposition

```text
Var(F) = Var(KF) + integral (F - KF)^2
```

under the existing Wilson probability. Detailed balance with KF and F,
together with same-block idempotence, gives the mixed second moment
`integral (F * KF) = integral ((KF)^2)`. Stationarity identifies the means. The
variance formula then yields the decomposition, variance contraction, and
its exact equality criterion: `Var(KF) = Var(F)` if and only if F and KF agree
almost everywhere. The nonnegative residual-square integral is genuinely
integrable before the zero-integral characterization is used.

The empty block preserves variance. Whole-block averaging is constant and
has zero variance. On the actual full-action four-dimensional side-four
torus, a nonempty proper displaced block retains the full origin-plaquette
observable and its strictly positive variance at every real beta, including
explicit zero and negative-coupling instances. The concrete repeated open
path at beta 1/320 has positive original variance while its whole-block
average is identically zero, with zero averaged variance.

These statements concern the averaged observable KF. They do not assert a
variance reduction for F evaluated on a randomly updated stationary sample;
stationarity retains that sample law. The proper-block example excludes
strict contraction for every nonconstant observable under that block. No
uniform strict factor, mixing rate, spectral gap, continuum or infinite-volume
result is claimed.

The reviewed predecessor is `da408f291b17a92da6903c0099620ad981e1ba83`, explicitly
approved to supply the actual conditional-expectation theorem, block operator
and genuine variance controls. The registry records dependency
`wilson-block-conditional-2026-10-12`. Only WilsonBlockL2.lean and this META
folder were authored; existing signatures, root imports, road records and
canonical lifecycle files were preserved. The integrator should add:

```lean
import PhysProof.Physics.QFT.Constructive.WilsonBlockL2
```

Signed source commit: `879525d1eeec75db2bc50067e03b261a951a370e`.
Source SHA256:
`474aabcede5def2161c7eef79ab1fd2cecf160000367010ebb49956c0a031ab9`.
The source is unchanged from the independently reviewed draft and is
byte-identical to the build snapshot and signed source blob. No repair pass
or statement change was needed. Normal hooks and signing passed; the
catalogue hook warned without changing .sorry-db. Canonical catalogue
regeneration remains integrator-owned.

Claim creation, draft, independent source reviews, authorized private cache
copy, sole target build and source commit were explicitly assigned session
946. The build records `PHYSPROOF_SESSION_ID=946`, `SESSION_ID` unset and
`LAKE_NO_EMIT=1`. The stable private cache came from the exact submitted
conditional tree, with matching toolchain, manifest, Lake configuration and
wrapper. The compiler was held during canonical replay and started only after
the integrator explicitly released the slot.

Validation command:

```sh
bash scripts/lake-build.sh PhysProof.Physics.QFT.Constructive.WilsonBlockL2
```

The sole attempt passed: exit 0, 3383 jobs, actual new module 6.6 seconds,
no own warnings or errors. Six no-sorry and twelve pure-kernel guards pass.
Four printed closures use only `propext`, `Classical.choice`, and `Quot.sound`.
Complete output, including existing dependency output, is retained in the
lossless compressed log and console files. validation.json binds exact
source snapshot, command/environment, target, exit and log hashes.

Full raw log SHA256:
`0da76c7a5c71a36cc4b5ad3dde1a85f412e29e0feae3f1c3d2371baa5ed4285b`.
Full gzip log SHA256:
`7c9acf4fe299437f939c77bd9cdb94195273a5d975ec287bda954e175ecd7283`.
The compiler/cache slot was released after the pass. Target validation, signed
worker push, registry submission, combined integration and publication are
separate stages; the integrator owns the latter two.

Reflection: the conditional mean is an orthogonal projection, so the loss
is an exact squared residual rather than an unspecified inequality. Genuine
retained and killed observables test both endpoints. These controls keep the
projection result distinct from a claim that equilibrium fluctuations decay
under a stationary random update.

Independent final review by Codex /root/startup_review: PASS for the complete
source mathematics, signed source identity, all 19 source/draft/blob/command/
environment/target/exit/input/full-log/gzip/console/guard checks and submission
scope/chronology. The requested explicit parentheses in the prose mixed-moment
formula were applied. Raw copies are preserved in the private Git worktree
administration directory; complete logs and console output remain in committed
lossless gzip after verified exact decompression. No reviewer edits, compiler
or cache action occurred.
