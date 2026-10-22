# Constructed free-scalar Poincaré action

This branch retires three original private axioms by constructing the actual
Poincaré action on the existing massive free-scalar Fock space. Their names and
exact types are preserved:

- `freeScalarField_poincareRep_axiom` is a constructed continuous-linear-map
  family, obtained by second quantization of a concrete one-particle isometry.
- `freeScalarField_vacuum_invariant_axiom` is a theorem that this construction
  fixes the actual Fock vacuum.
- `freeScalarField_covariance_axiom` is a theorem on the original, completed
  finite-particle domain with the original real test-function action.

The whole free-field constructor still depends on exactly three model axioms:
`freeScalarField_jointSpectralMeasure_axiom`,
`freeScalarField_spectralCondition_axiom`, and `freeScalarField_locality_axiom`.
It is not claimed to be an unconditional Wightman construction.

## Construction and preserved interfaces

The one-particle map pulls back along the positive mass-shell map induced by
**the Lorentz transpose**, then multiplies by the positive inverse-Fourier
translation phase `exp(2πi ⟪a, shell(p)⟫)`. The transpose is dictated by the
Euclidean Fourier pairing; substituting the Lorentz inverse would not give the
existing test-function action. The independent Lorentz theorem preserves the
actual measure `dp/(2ω_p)`, so pullback is an L² isometry. The Fourier identity is
first pointwise on Schwartz functions, then transported to their actual L²
representatives using almost-everywhere equality under a measure-preserving map.

The reviewed second-quantization construction extends the genuine symmetric
tensor action to completed Fock space. Its finite-particle Segal covariance
applies directly after the one-particle restriction identity. No field is
assumed continuous on the full Fock space, and no old representation, covariance
or vacuum-invariance assumption enters these constructions.

Every earlier proof body remains unchanged. In particular, the prior unitarity,
multiplication, identity, domain invariance, strong continuity, generator/Stone
tie, self-adjointness and vacuum-uniqueness results now pass pure-kernel guards.
The entire `freeScalarField` constructor literal is byte-identical to the base.
`preservation.py` reverses the explicit edit ledgers to recover the complete
original Scalar file exactly, and separately verifies each original type and
the exact module census **6 → 3**, with zero added axioms. Current-status comments
were updated; historical fixtures and shared catalogues were not modified.

## Base, ownership and fixed dependencies

Fresh fetched base: `cd9f673ae089ff001c0457acfecdafbd165461af`.
Branch: `codex/scalar-poincare-construction-2026-10-22`.
Owner: Codex Scalar Poincare construction worker, no session assigned.
The atomic claim owns only `ScalarField.lean` and this META directory. The old
Scalar claim had been explicitly integrated/released before this claim. Live
seat/registry inspection found Gemini session 1000 Validation work; all those
scopes remain untouched. Attempt-log lookups found no sorry-db entries for these
three named axioms; their earlier support and sign-repair history remain in the
existing source and submitted predecessor evidence.

Three reviewed, signed dependencies were merged normally at exact fixed tips:

- `2211bc73b064a1c6c7f70fb67b3ef0b626d92464`: completed-Fock second quantization,
  vacuum preservation and finite-particle covariance.
- `5f3b405507156e74f2d2cbf264e198d59d7549ed`: positive-shell Lorentz geometry and
  weighted measure preservation, including a genuine nonorthogonal boost.
- `ac5e8e77d63cc0a40c5c86ec49e4fde8d676fc48`: exact inverse-Fourier affine
  intertwining for the existing Poincaré test-function action.

No dependency source was edited. The worker uses a private writable COW `.lake`
seeded from the completed Gamma worktree, explicit identity, an unset session,
`LAKE_NO_EMIT=1`, and two Lean threads. It performs no lifecycle or publication.

## Validation and controls

Command: `bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.ScalarField`.
Final build04 passed **8328 jobs**, exit 0, with **892 unchanged input hashes**:
root `PhysProof.lean`, 888 nested Lean files, and the three package/toolchain
configuration files. Build03 compiled the same final source; build04 replayed
its matching artifacts after expanding the receipt manifest to include the root.
The earlier build01–03 manifests deliberately count 891 inputs without the root;
all attempts, including the initial failed elaboration, are preserved.

Source SHA256: `233e55e76e39123748a9c910134b5aa727250f1efed538a2a38cf1298216ff86`.
Final log SHA256:
`6eef82ba3a937271abf21041dc34b44d2f61337e892c7f35429e31030e56f591`.
There are 20 added strict pure-kernel guards. Each of the three retired names
prints only `propext`, `Classical.choice`, and `Quot.sound`; the whole constructor
prints those plus exactly the three remaining model assumptions. The existing
warnings are preserved; no newly authored line exceeds 100 characters.

The controls identify the constructed coordinate-translation map on the entire
completed one-particle space with the established phase operator. A second
control proves that actual spatial translations cannot all be identity, using
a nonzero real-test restriction and its weakly decaying coefficient; it is also
instantiated at mass one. These supplement the dependencies' concrete boost,
positive-phase and nonzero one-/two-particle controls.

All five scoped honesty scanners return zero findings; the degeneracy scan is
an owned-source corpus scan without the global registry. `git diff --check`
passes. The independent foundations and analysis reviewers verified the complete mathematics,
exact reversal/signatures, all 892 final source hashes, and final log/receipt.
See `independent-review.json` and `validation.json`.

This is a targeted worker build and submission. The parent integrator owns the
combined full build, canonical catalogue/report refresh, main push and deploy.

## Signed source binding

Source checkpoint `1d906fb7d1b83458dae4f41c9347ac977da941f9` is signed and
pushed. Its exact Git archive matches all 892 build04 inputs, as recorded in
`commit-binding.json`. Normal hooks ran; the catalogue-drift hook warned and
left `.sorry-db` unchanged for the integrator's canonical regeneration. This
followup changes evidence only. Both independent reviews remain bound to the
same frozen source and compiler log.
