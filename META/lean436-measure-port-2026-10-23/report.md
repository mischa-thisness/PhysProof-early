# Measure compatibility port

Four existing modules compile with the root worker's Lean 4.36.0-rc1 pins:
`SignedRiesz`, `CylindricalBasic`, `Kolmogorov` and `GaussianMeasure`.
The targeted wrapper build completed successfully with 7,657 jobs. Existing
inline examples, no-sorry guards and pure-kernel guards remain in place and pass.
Textual declaration headers, including instances, match the predecessor.

The port closes three definitional equalities in the compact-support/continuous
map equivalence with `rfl`, imports the real-cardinality instance directly, and
uses Mathlib's new probability-map API. `ProbabilityMeasure.map` now takes the
function directly, while probability preservation is a typeclass instance.
The existing map consistency proofs still use their actual measurability
hypotheses; no scientific hypotheses or conclusions were weakened.

This isolated worker task depends on submitted Picard/tooling tip
`fae5aed3e2728d23c1c35e5cbf571f5071f35f75`. It reuses the private copied 4.36
dependency/artifact tree. Tested pins and source hashes are recorded alongside
the build log. Temporary root pin changes were restored before commit because
the authoritative migration pins belong to the upgrade coordinator.

This is a targeted compatibility build, not a whole-project build or a new
independent multi-kernel replay. Full integration and any final selected-closure
certificates remain the coordinator's work. No lifecycle or publication ran.
