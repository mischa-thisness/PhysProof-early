# Minlos cylindrical extension handoff

Author: Codex assembly worker, with separate support and concentration subagents.
Investigation: `axiom-minlos-assembly-2026-10-18`.
Base: `738ac9695d006856147b3abe485aed8c36e7ecd3`.
Branch: `codex/axiom-minlos-assembly-2026-10-18`.
No session was assigned to this worker. Gemini owned the canonical session 977 startup;
Claude's submitted TheoPhysEval and paper-route scopes were left untouched.

## Result and scope

`PhysProof.minlos_extension_axiom` is now a theorem with its exact original
binder and conclusion text. A cylindrical measure with continuous characteristic
functional on a separable countably-Hilbert nuclear real topological vector space
has a probability measure on its continuous dual, with equality of every finite
marginal. The dual carries the existing cylinder sigma-algebra. This does not
assert Radon regularity or construct a specific interacting field theory.

The proof uses the existing in-house Kolmogorov extension, obtains its joint
characteristic function from consistency of the supplied marginals, applies
nuclear concentration and measurable modification, then preserves each marginal
by a finite intersection of coordinatewise almost-everywhere equalities. It
never assumes the desired dual measure or intersects uncountably many null sets.

`minlos_gaussianLine` instantiates the complete theorem on the real line, whose
nuclearity is proved in the support module. Its extension is not the zero Dirac
measure. The three public existence declarations have only `propext`,
`Classical.choice`, and `Quot.sound` in their transitive axiom closures.

## Files and preservation

- `CylindricalBasic.lean`: exact byte-preserving extraction of the original
  definitions and elementary proofs, breaking the construction import cycle.
- `CylindricalExtension.lean`: import Basic; update stage-boundary documentation.
  No existing proof bodies or theorem types changed.
- `MinlosSupport.lean`: accepted dependency `14c93c0a911a7da884b13d88e272f16285d0fa39`.
- `MinlosConcentration.lean`: accepted dependency `6b416b333def90ffbf746c792224e3a56e07ac1a`.
- `MinlosProjection.lean`: measurable continuous-linear modification.
- `Minlos.lean`: finite-marginal assembly and nonzero Gaussian control.
- `Cylindrical.lean`: preserves the original public name and exact type as a theorem.

Support, concentration and projection port Douglas and Hoback's Apache-2.0
construction at `mrdouglasny/bochner` commit
`58405ecd328cf8383a1c0b53d37605fe61a0b3f6`. Attribution, changed-file notices,
exact license copies and provenance are retained. The given-marginal route uses
no finite-dimensional Bochner existence theorem. See `provenance.json` and each
dependency's own evidence directory.

## Validation

The final targeted wrapper build passed: **3548 jobs**. `targeted-validation.json`
binds the result and measured closures to exact source hashes and toolchain.
The Basic extraction/product-extension prerequisite also passed (3468 jobs).
All failed port attempts are retained with their source input hashes: API-name
adaptations in projection, then explicit measurability and elaboration repairs
in the additional Gaussian example. No failed result is reported as success.

Heuristic honesty scans report no axiom-discharge, conditional-form, or exfalso
findings. One transparent Gram-Schmidt wrapper is flagged as tautological but
calls a proved inductive construction; it assumes no decomposition conclusion.
The low-confidence unused-premise findings are arithmetic/positivity tactic
uses, documented in `honesty-review.json`. Independent source reviews checked
the extension topology, countability, unchanged statement, and finite-marginal
bridge; these reviews are distinct from kernel elaboration.

A full standalone wrapper build will be recorded separately on the committed
source. Full combined integration with the ScalarField submission remains the
named integrator's responsibility. Gemini's observed canonical replay ended at
its 900-second timeout; the old cached CLEAN result is not fresh verification
of this work. No new exact-commit replay, hosted CI, main integration, deployment,
or public readback is claimed here.

## Integrator follow-up

Accept exact submitted SHAs through the registry. Preserve both Minlos dependency
submissions and the independent ScalarField submission. Refresh the historical
`minlos_extension_axiom` debt entry in `PhysProof/Axioms/MathLibDebt.lean` (base
line 1214), register the new modules in canonical generated outputs, regenerate
canonical reports, then perform combined build/smoke and the separate publication
procedure. The original declaration remains available for every downstream import.
Workers did not modify canonical registries or lifecycle records.

## Reflection

The useful reduction was architectural: the existing marginal extension already
provided the joint characteristic function needed by the nuclear argument.
Separating definitions from the public theorem made that dependency acyclic and
allowed the support and concentration proofs to compile independently. The final
bridge needs direct finite-coordinate equality, avoiding an unnecessary second
Bochner reconstruction. The nonzero Gaussian control caught a measurable-space
API distinction: the dual uses its cylinder sigma-algebra, so Dirac integration
must rely on measurability of the integrand, not a blanket measurable-singleton
assumption.
