# Validation and integration handoff

The actual massive Pauli–Jordan classical solution has finite propagation at
unit speed for arbitrary real spatial Schwartz data, every real time and the
exact closed-cone radius. The approved target is proved unchanged:

```lean
theorem classicalSolution_eq_zero_of_initial_closedBall
    (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz) (t : ℝ) (x₀ : Momentum)
    (hzero : ∀ y ∈ Metric.closedBall x₀ |t|, h y = 0) :
    classicalSolution m hm h t x₀ = 0
```

## Mathematical scope and proof

The initial spatial jet is computed by differentiating the identically zero
initial displacement through the existing spatial-slice derivative bridge.
The actual initial time derivative is `2*pi*h(x)`, giving exactly
`localEnergy(0,x) = (2*pi*h(x))^2/2`. No zero-gradient premise is inserted.

For a positive radius margin, the actual initial weighted energy vanishes:
inside the initial ball the data vanish, and outside it the earned initial
weight-support bound makes the weight zero. The cone-energy monotonicity then
bounds the final weighted energy above by zero. A nonzero field at the cone
tip would give positive local energy because mass is positive. The actual
positive tip weight and continuity give a strictly positive spatial integral,
contradicting that bound. Product integrability is supplied by the predecessor's
proved compact-weight theorem; no global unweighted total-energy bound is used.

For the exact radius `T>0`, every `0<=s<T` admits margin `(T-s)/2>0` and a
smaller initial ball. The already earned time continuity and
`closure [0,T) = [0,T]` give vanishing at `T`; time zero follows from the
actual initial displacement. Thus no density or tail approximation is assumed.

Negative times use an independently earned Fourier identity. The mass-shell
density is even in momentum, the real test has conjugate inverse Fourier
values at opposite momenta, and reversing time and momentum conjugates the
positive-exponent phase. Reflection of Lebesgue measure and conjugation of the
integral prove `timeKernel(-t)h = -timeKernel(t)h`. Its actual reflected-translate
representation transfers this to the classical solution. These integral
identities are valid Bochner identities; actual phase-integral convergence is
already supplied by `timePhase_mul_integrable` in the imported construction.

A concrete compact bump is one at the origin, zero on the closed radius-one
ball around `(4,0,0)`, and has actual solution zero there at time one. The same
bump has initial time derivative `2*pi` at the origin. This both instantiates
the vanishing-data hypothesis with nonzero data and rules out a collapsed
solution as the reason the theorem holds.

## Ownership and checks

Author: Codex Pauli-Jordan worker. Assigned session: **1014**.
Task/branch: `pauli-jordan-finite-propagation-2026-10-23` /
`codex/pauli-jordan-finite-propagation-2026-10-23`.
Reviewed dependency and exact base: `pauli-jordan-cone-weight-2026-10-23`,
`dbf82e9c000f5e95e807d6edcb7e047cd6db6fcf`.

Only the new source leaf and matching META directory changed. Every predecessor,
original theorem, original axiom, real scalar scope, Fourier sign and mass
normalization is preserved. The original locality axiom remains visible.

Source SHA-256:
`ce14b6021ab75ec1fc33a2594ae3cca1259302db3288cf5e68c3310434d0716b`.
The JSON receipt binds the final source, predecessor/configuration hashes,
command, raw log and resulting olean.

| Check | Result | Evidence |
|---|---|---|
| Targeted wrapper | Exit 0; 8352 jobs; new leaf 6.0 s | `validation.json`, `build-success.log` |
| Eleven pure-kernel guards | Passed | Checked source |
| Four printed closures | Only `propext`, `Classical.choice`, `Quot.sound` | `build-success.log` |
| Four honesty detectors | Zero findings in this leaf | `honesty-checks.json` |
| Attempt preservation | Two failed source-bound attempts retained | `attempts.json`, `attempt-01.log`, `attempt-02.log` |
| Original source preservation | New leaf only | Exact-base diff |

The final leaf has no warnings. Six directory-wide low-confidence unused-
hypothesis findings are preexisting in other files. The private writable cache
was reflinked from the validated predecessor, dependencies replayed unchanged,
and only this leaf compiled. All checks used two threads and `LAKE_NO_EMIT=1`.
No elaboration options or heartbeat-limit increases were needed. Raw verbose
logs and failed source snapshots remain locally with hashes in the receipt.

## Integration boundary

Requested root import:
`import PhysProof.Physics.QFT.FreeField.PauliJordanFinitePropagation`, after
`PauliJordanConeWeight`. Canonical integration, full combined build, reports,
lifecycle, main and publication belong to the named integrator.

This is targeted incremental evidence, not a full-project build, independent
kernel replay, integration receipt or public readback. No original axiom has
been retired. Next is the testwise causal-support and spacelike-correlation
application described in `next-step.md`. The foreign-owned ScalarField module
and its eventual import-cycle refactor remain separate coordinated work.
