# Wilson block averaging on the actual L2 space

Task `wilson-block-operator-2026-10-16`, authored by Codex GPT-6 as an unassigned worker.
Source commit: `8b4d47c89edeb44542027b5aaee63f9cb17f7698` (valid normal signature).
Base: `09ba3f42d462c26f9fa892b0b7081db919c942f0`.
Branch: `codex/wilson-block-operator-2026-10-16`.
The final evidence-only commit is pinned by the coordination registry on submission.

## Result

`WilsonBlockOperator.lean` defines a continuous linear endomorphism of real
`Lp ℝ 2 (wilsonGibbs P β)` by conditional expectation onto outside-block
information followed by inclusion. `blockOperator_ae_eq_heatBath` and
`blockOperator_toLp` tie it to the previously constructed normalized Wilson
heat bath on every bounded measurable observable. The construction applies
to every finite edge type, plaquette family, gauge rank, block and real β.
It requires no external projection, positivity or gap assumption.

The file proves idempotence, self-adjointness, operator positivity, contraction,
range/kernel and fixed-subspace characterizations, residual orthogonality,
projection uniqueness, Pythagoras, equality in the contraction bound, and
preservation of the actual Wilson mean. Constants are fixed and have the
usual norm, so the operator norm is exactly 1. Empty-block averaging is the
identity; whole-block averaging yields the Wilson mean on bounded observables.

The nonvacuity control is stronger than constants: on the full
four-dimensional side-four SU(2) torus, the known nonempty proper displaced block fixes the centered origin
plaquette state. Existing strictly positive variance proves this state is
nonzero. Its Wilson mean is zero. `proper_block_meanZero_fixed` packages all
these facts and `proper_block_not_strict_contraction` excludes every uniform
bound with factor r < 1 on mean-zero L2 for this block, for **every real β**.
This scope is separate from nonnegative-β transfer-operator positivity.

## Validation and evidence

The final exact source SHA-256 is
`9eaac3be5ffff458d31476d28405e82cd3131d805ff006462a71eb18d1a1116e`.
It is unchanged between successful build-03 and the signed source commit.
The JSON receipt records the Git source blob, toolchain and manifest hashes,
log hashes, complete build command, author and worktree. The independent
writable `.lake` directory was copied through the supported setup script;
it is not a shared symlink. No session number was borrowed and all builds
used `LAKE_NO_EMIT=1` and worker identity.

`build-01.log` retains the initial elaboration failure. `build-02.log` passes
with local formatting warnings. `build-03.log` passes (3478 jobs), including
all inline examples and assertion commands, with no warning from this module.
All new theorem axiom closures are checked by `assert_pure_kernel`; the five
printed headline closures use only `propext`, `Classical.choice`, and
`Quot.sound`. The source has no proof placeholder or added axiom. Normal Git
hooks and signing ran. The source hook warned about the global sorry catalogue
and restored it; the worker left that integrator-owned store unchanged.

A targeted build is local elaboration evidence. It is not a full aggregate
build, independent kernel replay, hosted CI, integration or publication.
No strict contraction, mixing, spectral gap, continuum limit or Yang-Mills
mass gap is claimed. No existing signature was altered.

## Review and integration

Only the new source and this receipt directory are owned. The source depends
on existing WilsonBlockL2 and Mathlib Positive; it has no dependency on the
concurrent WilsonTransferL2 worker. The designated integrator should review
the exact submitted SHA, add the aggregate import under its own scope, run
its full integration checks and record the registry disposition. Canonical
stores, root imports, lifecycle and publishing were not changed here.

A useful follow-up is a finite convex mixture of these block projections:
self-adjoint positive contraction, mean preservation, Dirichlet energy as a
weighted sum of squared residuals, and zero energy exactly when all
positive-weight block projections fix the state. Such a mixture alone would
still not prove a spectral gap.
