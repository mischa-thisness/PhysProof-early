# Validation and integration handoff

The leaf `PhysProof.Physics.QFT.FreeField.PauliJordanTimeSlicing` proves the
arbitrary-real-test bridge between the already constructed four-dimensional
Pauli–Jordan distribution and its actual spatial time kernel:

```lean
Integrable (fun t : ℝ => timeKernel m hm t (spatialSlice f t))
distribution m hm f = ∫ t : ℝ, timeKernel m hm t (spatialSlice f t)
```

Here `m > 0` and `f : SchwartzSpace4` is any real spacetime Schwartz test.
There is no support, PDE, separability, compactness, or locality premise.
The phase remains the positive `2π` inverse-Fourier phase and the measure is
the existing `massShellMeasure`, with density `d³p/(2ω(p))`.

Convergence is explicit. Restriction along the norm-one spatial inclusion gives

```text
(1+t²) p_(k,n)(F_t) ≤ p_(k,n)(F) + p_(k+2,n)(F).
```

The continuous map from real spatial Schwartz functions to the actual Fourier
mass-shell L¹ space is bounded by finitely many Schwartz seminorms. Consequently
`∫ |Q(t,p)| dμ_m(p) ≤ C_F/(1+t²)`. Joint measurability and this integrable time
majorant establish absolute convergence before the time/momentum exchange.
The fixed-momentum time/spatial exchange separately uses transported
four-dimensional Schwartz integrability and a proved volume-preserving
coordinate split. No raw triple integral without momentum decay is exchanged.

Author/task: Codex Pauli-Jordan worker /
`pauli-jordan-time-slicing-2026-10-23`.
Assigned session: **1014**.
Branch: `codex/pauli-jordan-time-slicing-2026-10-23`.
Exact reviewed dependency/base: `54ab5693169c5868210f6b4f1359f63f7a483995`.
Registry dependency: `pauli-jordan-initial-data-2026-10-23`.
The predecessor's historical unassigned/null session remains unchanged.
Only the new source leaf and this META directory changed. Every existing
source declaration, theorem statement, and axiom is preserved.

Final source SHA-256:
`b163194c43657459395c33ea28cd8ce65c0a61417b6c16f1a70fce88e270528d`.
The source-bound `validation.json` records the exact command, configuration,
dependency source, raw-log, and resulting `.olean` hashes.

| Check | Result | Evidence |
|---|---|---|
| Targeted wrapper build | Exit 0; 8346 jobs; new module 22 s; Lean 4.30.0-rc1 | `validation.json`, `build-success.log` |
| Eight pure-kernel guards | Passed | Checked source |
| Three printed headline closures | Only `propext`, `Classical.choice`, `Quot.sound` | `build-success.log` |
| Four honesty detectors | Zero findings in this module | `honesty-checks.json` |
| Failed proof iterations | Four; compact diagnostics and source/log hashes retained | `attempts.json`, `attempt-01.log` through `attempt-04.log` |
| Scope/preservation review | Original physical conventions and existing declarations unchanged | Source and fixed dependency base |

One flexible-tactic linter warning remains in the elementary inner-product
coordinate calculation; the module has no build errors. The six directory-wide
unused-hypothesis findings predate this leaf and occur elsewhere. Scans used
`--root ... --json`; canonical reports were not regenerated. Raw verbose logs
remain at their hashed local paths. The build used a private writable reflink
cache copied from the validated initial-data worktree; dependency jobs were
replayed, and only the new module compiled. `LEAN_NUM_THREADS=2` and
`LAKE_NO_EMIT=1` were set throughout the targeted builds.

## Integration request

Review the fixed submitted commit and add
`import PhysProof.Physics.QFT.FreeField.PauliJordanTimeSlicing` to the
integrator-owned `PhysProof.lean`. Preserve the dependency order after
`PauliJordanInitialData`. The canonical integrator owns combined validation,
canonical reports, lifecycle, main, and publication.

This receipt establishes a targeted incremental build. It is not a
full-project build, independent exact-commit kernel replay, integration
receipt, or public readback. No original axiom is retired. The original locality
axiom still needs a finite-propagation/causal-support proof and the precise
light-cone boundary and noncompact-Schwartz test argument. The new theorem
closes the previously explicit arbitrary-test time-slicing/Fubini obligation.
