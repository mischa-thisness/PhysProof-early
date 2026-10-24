# Validation and integration handoff

The leaf `PhysProof.Physics.QFT.FreeField.PauliJordanInitialData` constructs the
actual time-parametrized spatial kernel as a continuous real-linear functional
and proves its initial data in the positive-exponent inverse Fourier convention:

```lean
timeKernel m hm 0 = 0
HasDerivAt (fun t : ℝ => timeKernel m hm t h) (2 * Real.pi * h 0) 0
∃ h : SpatialSchwartz, ∃ t : ℝ, timeKernel m hm t h ≠ 0
```

The mass is strictly positive and the tests are real-valued. The definition
uses the existing `massShellMeasure`, `onShellEnergy`, and Mathlib inverse Fourier
transform. Absolute integrability and continuity are proved before the
initial-data calculation. The nonzero theorem uses a smooth radius-one/two bump
whose value at zero is one, so the nonzero derivative cannot be an artifact of
a zero or junk-integral definition.

Author/task: Codex Pauli-Jordan worker /
`pauli-jordan-initial-data-2026-10-23`.
Branch: `codex/pauli-jordan-initial-data-2026-10-23`.
Exact base: `d51a094084613af61f0ade24dea61fe793e8312c`.
Session: unassigned/null; `PHYSPROOF_SESSION_ID` unset during all checks.
Only the new leaf and this META directory changed. Every existing declaration
and prior submission is preserved.

Final source SHA-256:
`38a25bacdf56c777bce1803b6a2ef348a5c0b2f267fea7f8902c5ddd2817a387`.
The source-bound `validation.json` records the exact command, configuration,
dependency source, raw-log, and resulting `.olean` hashes.

| Check | Result | Evidence |
|---|---|---|
| Targeted wrapper build | Exit 0; 8345 jobs; new module 8.8 s; Lean 4.30.0-rc1 | `validation.json`, `build-success.log` |
| Nine pure-kernel guards | Passed | Checked source |
| Three printed headline axiom closures | Only `propext`, `Classical.choice`, `Quot.sound` | `build-success.log` |
| Four honesty detectors | Zero findings in this module | `honesty-checks.json` |
| Nonzero control | Compact smooth real test with value one at origin; derivative `2π` | `timeKernel_nonzero` |
| Failed proof iterations | Two; compact diagnostics and source/log hashes retained | `attempts.json`, `attempt-01.log`, `attempt-02.log` |

The six unused-hypothesis findings in the directory-wide scan predate this leaf
and occur elsewhere. The scans used `--root ... --json`; canonical reports were
not regenerated. Large raw logs remain at the hashed local paths. The first
build refreshed the dependency closure changed by the integrated spectral
cleanup; later iterations rebuilt only this leaf. A private writable `.lake`
was used throughout with `LEAN_NUM_THREADS=2` and `LAKE_NO_EMIT=1`.

## Integration request

Review the fixed submitted commit and add
`import PhysProof.Physics.QFT.FreeField.PauliJordanInitialData` to the
integrator-owned `PhysProof.lean`. Then run combined validation and regenerate
canonical reports in the integration checkout. This worker did not touch the
aggregator, main, lifecycle, or publication.

The receipt is a targeted incremental build. It is not a full-project build,
an independent exact-commit replay, an integration receipt, or public readback.
The original locality axiom is unchanged. The testwise initial data still need
the explicit four-dimensional time-slicing/Fubini bridge, Cauchy
uniqueness/finite propagation, and the causal-boundary/noncompact-Schwartz
approximation before they can discharge locality.
