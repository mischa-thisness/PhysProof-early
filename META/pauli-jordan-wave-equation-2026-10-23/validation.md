# Klein–Gordon validation and integration handoff

Task: `pauli-jordan-wave-equation-2026-10-23`; author: Codex Pauli-Jordan worker;
assigned session: 1013. Branch: `codex/pauli-jordan-wave-equation-2026-10-23`.

The new `PhysProof.Physics.QFT.FreeField.PauliJordanWaveEquation` module proves
the homogeneous Klein–Gordon equation for the actual positive-frequency
mass-shell functional and its real Pauli–Jordan distribution. For every real
Schwartz test function `f` and positive mass `m`, it proves

```lean
distribution m hm (kleinGordon m f) = 0
```

Here `kleinGordon m` is the actual continuous real-linear differential operator
`∂₀² - ∑ i : Fin 3, ∂ᵢ₊₁² + (2 * Real.pi * m)^2`. It is constructed from
Mathlib's Schwartz directional derivatives. The result follows by proving
the inverse Fourier derivative multipliers and cancelling them on the actual
mass shell using `ω(p)^2 = ‖p‖^2 + m^2`. No differential-equation premise,
support premise, replacement distribution, or weakened test space is used.

The exact dependency base is
`ffbd9c3dd63081b4631876527950aad0b6329282`, the fixed submitted tip of
`pauli-jordan-locality-2026-10-23`. This reviewed dependency is necessary because
it defines the distribution being studied. The predecessor's source and
evidence remain unchanged. Only the new leaf and this task's META directory
are changed.

The final source SHA-256 is
`249ebd4561342c3c1d9fda50268b6216b797b4cb0b2156db151b2b2309e740d1`.
`validation.json` binds the command, source, dependency source, toolchain,
Lake configuration, raw log, and resulting `.olean` hashes. The source and
receipt are committed together; the coordination submission pins that tree.

| Check | Result | Evidence |
|---|---|---|
| Targeted `bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.PauliJordanWaveEquation` | Exit 0; 8344 jobs; new module 7.7 s; Lean `v4.30.0-rc1` | `validation.json`, `build-success.log` |
| Ten `assert_pure_kernel` guards | Passed | Source and successful wrapper build |
| Three `#print axioms` reports | Only `propext`, `Classical.choice`, `Quot.sound` | `build-success.log` |
| Conditional-form / axiom-discharge / exfalso / unused-hypothesis detectors | Zero findings in the new module | `honesty-checks.json` |
| Inline concrete examples | Distribution equation and shell identity at `m = 1` | Same checked source |
| Existing axiom and theorem statements | Unchanged | New-module-only source diff |

The honesty scans used `--root PhysProof/Physics/QFT/FreeField --json` to avoid
writing canonical reports. Six preexisting low-confidence unused-hypothesis
findings elsewhere in that directory are retained as aggregate statistics;
none belongs to this module. The full 29-declaration Physics axiom inventory
is already preserved in the predecessor's `axioms.json` and `report.md`.

Six failed iterations are retained as compact diagnostics plus source hashes.
They exposed coordinate-scalar inference, a broad simplification timeout,
and the distinction between the real action induced by the complex normed
space and the ordinary complex scalar-action simp lemmas. The final proof
normalizes that induced action definitionally. The verbose diagnostic trace
from attempt 6 remains in the hashed local raw log, not in the tracked receipt.

## Integration request

Review the fixed submitted tip after the predecessor and add
`import PhysProof.Physics.QFT.FreeField.PauliJordanWaveEquation` to the
integrator-owned `PhysProof.lean`. Run the combined validation and regenerate
canonical reports in the integration checkout. This worker used its private
writable `.lake`, assigned identity, and `LAKE_NO_EMIT=1`; no canonical records
or aggregator were edited.

This is a targeted incremental build receipt, not a full-project build,
independent exact-commit kernel replay, integration, deployment, or public
readback. The original `freeScalarField_locality_axiom` remains present.

## Remaining construction

The equation supplies a necessary step toward finite propagation. Cauchy data
and a suitable uniqueness/finite-propagation theorem are still needed to derive
causal support. To apply that support result to the predecessor's correlation,
the proof must also handle light-cone boundary flatness and the tails of real
Schwartz tests. The known pointwise spacelike condition does not by itself
give closed-support separation from the cone. No claim of causal support or
axiom retirement follows from this submission alone.
