# Validation and integration handoff

Task: `pauli-jordan-locality-2026-10-23`; author: Codex Pauli-Jordan worker;
assigned session: 1013.

The new `PhysProof.Physics.QFT.FreeField.PauliJordan` module passes its targeted
wrapper build. It constructs the actual real mass-shell distribution and the
real Schwartz correlation that connects it to the existing one-particle inner
product. It proves Lorentz invariance, oddness, and the correlation's pointwise
spacelike property. It does not prove the distribution's causal-support
annihilation theorem or retire `freeScalarField_locality_axiom`.

The final source SHA-256 is
`a3699b1d9bc11b50a1ac8f4d31b2f7791f8cfe31343cde2223e1ec73581c81d5`.
The exact base, toolchain/config hashes, command, output hash and built `.olean`
hash are in `validation.json`. The source and evidence are committed together;
the coordination submission pins that committed tree. No existing source file
was edited.

| Check | Result | Evidence |
|---|---|---|
| `bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.PauliJordan` with assigned worker identity, `LAKE_NO_EMIT=1`, private `.lake` | Exit 0, 8343 jobs, Lean `v4.30.0-rc1` | `validation.json`, `build-success.log` |
| 24 `assert_pure_kernel` guards | Passed | Guarded declarations in source, successful wrapper build |
| Seven explicit `#print axioms` reports | Only `propext`, `Classical.choice`, `Quot.sound` | `build-success.log` |
| Conditional form / axiom discharge / exfalso / unused hypothesis detectors | Zero findings for the new module | `honesty-checks.json` |
| Inline examples | Reflection oddness, actual restriction-product integrability, correlation bridge at `m = 1` | Checked within the same module |
| Original Physics axiom statements | Unchanged; exhaustive base inventory remains 29 declarations | `axioms.json`; new-module-only source change |

The honesty tools scanned the FreeField directory with `--root` to avoid
writing production reports. The saved findings are filtered to the new module.
There were six preexisting low-confidence unused-hypothesis findings elsewhere
in that directory; they are not presented as new findings or silently repaired.

Three failed build attempts are retained in compact diagnostic files and
source-hash receipts. They exposed elaboration/coercion and simplification
issues, all corrected in the passing fourth attempt. Large raw logs containing
replayed dependency output remain at the local paths recorded in those
receipts, with their hashes; the tracked logs contain only relevant output.

## Integration request

Review this exact submitted worker tip, add
`import PhysProof.Physics.QFT.FreeField.PauliJordan` to the integrator-owned
`PhysProof.lean`, and run the canonical combined validation. The worker neither
changed that aggregator nor modified canonical reports. The new module imports
only existing ScalarField/Mathlib APIs and the kernel guard; it has no dependency
on another unsubmitted worker branch.

This receipt certifies a targeted incremental build against a private cache.
It is not a full-project build, independent clean kernel replay, integration
receipt, deployment, or public readback.

## Remaining proof

The exact remaining target is `distribution_eq_zero_of_spacelike` recorded in
`report.md`. The now-checked `correlation_spacelike` and
`distribution_correlation` consume it to obtain the imaginary-inner-product
zero needed by the existing locality equivalence. The nonzero-point hypothesis
does not separate the closed support from the light cone: boundary flatness,
cutoff approximation and noncompact Schwartz tails remain part of the target.
No unrestricted complex test functions were introduced.
