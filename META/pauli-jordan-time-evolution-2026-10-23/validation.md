# Validation and integration handoff

The new leaf proves all-time testwise evolution of the actual Pauli–Jordan
kernel, preserving real spatial tests, the original mass-shell measure, and
the positive `2π` time-phase convention. For every `m > 0`, real spatial
Schwartz test `h`, and real time `t`:

```lean
HasDerivAt (fun s => timeKernel m hm s h) (timeVelocity m hm t h) t
HasDerivAt (fun s => timeVelocity m hm s h)
  (timeKernel m hm t (spatialGenerator m h)) t
deriv (deriv (fun s => timeKernel m hm s h)) t =
  timeKernel m hm t (spatialGenerator m h)
```

Here the generator is the actual Mathlib spatial Schwartz Laplacian minus
`(2πm)²` times the identity. Its pointwise Laplacian identity is also proved.
No PDE or support hypothesis is assumed. Multiplication by the actual shell
energy preserves Schwartz space. The resulting majorant
`2π ω(p) ‖g(p)‖` is integrable against the original mass-shell measure and
uniform in time, so differentiation under the integral is justified before
identifying the second multiplier by the actual shell dispersion.

The first- and second-derivative values are continuous real-linear functionals.
These are scalar derivatives after testing; no strong distribution-space
derivative or joint classical regularity is claimed. Independently proved
initial data identify `timeVelocity m hm 0 h = 2π h(0)`. A concrete compact
smooth bump with value one at the origin detects `2π`, proving that the
velocity functional is not zero.

Author/task: Codex Pauli-Jordan worker /
`pauli-jordan-time-evolution-2026-10-23`. Assigned session: **1014**.
Branch: `codex/pauli-jordan-time-evolution-2026-10-23`.
Exact reviewed dependency/base: `ea2d7a8e1ca639421caa136d865b08b27a2df34f`.
Registry dependency: `pauli-jordan-time-slicing-2026-10-23`.
Only the new leaf and this META directory changed. All predecessor sources,
physical conventions, theorem statements, and axioms remain unchanged.

Final source SHA-256:
`533dd74f37a34b6f380dc8e037d0686ba48d021f36021e4fdb6d5660481c5953`.
`validation.json` records the exact command, dependency/configuration hashes,
raw-log hash, resulting olean hash, and cache-reuse boundary.

| Check | Result | Evidence |
|---|---|---|
| Targeted wrapper build | Exit 0; 8347 jobs; new leaf 10 s; Lean 4.30.0-rc1 | `validation.json`, `build-success.log` |
| Thirteen pure-kernel guards | Passed | Checked source |
| Three printed headline closures | Only `propext`, `Classical.choice`, `Quot.sound` | `build-success.log` |
| Four honesty detectors | Zero findings in this leaf | `honesty-checks.json` |
| Failed proof iterations | Two, retained with source/log hashes | `attempts.json`, `attempt-01.log`, `attempt-02.log` |
| Source preservation | New leaf only; all predecessor sources unchanged | Fixed dependency base and Git diff |

There are no warnings in the new leaf. Existing dependency warnings replayed
unchanged. The six directory-wide unused-hypothesis findings occur elsewhere.
The local scalar-action elaboration option on the dispersion proof only changes
elaboration transparency; it does not relax kernel checking or add trust.
The build used a private writable reflink cache from the validated time-slicing
worktree, with dependency jobs replayed and only this leaf compiled.
`LEAN_NUM_THREADS=2` and `LAKE_NO_EMIT=1` were set throughout. Raw verbose logs
remain at their hashed local paths; compact relevant diagnostics are tracked.

## Integration request

Review the fixed submitted SHA and add
`import PhysProof.Physics.QFT.FreeField.PauliJordanTimeEvolution` to the
integrator-owned root import file after `PauliJordanTimeSlicing`.
The canonical integrator owns combined validation, reports, lifecycle,
main integration, and publication.

This is a targeted incremental build, not a full-project build, independent
exact-commit kernel replay, integration receipt, or public readback.
No original axiom is retired. The remaining locality route needs an actual
jointly regular classical solution for reflected translations, finite
propagation/causal support, and the precise causal-boundary and noncompact
Schwartz-test argument. The intended reflected translation is
`h_x(y) = h(x-y)`, giving initial velocity `2π h(x)`.
