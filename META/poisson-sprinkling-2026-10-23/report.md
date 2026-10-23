# Poisson regional counts and scoped axiom triage

Author: Codex Poisson count worker. Assigned session: 1013.
Investigation: `poisson-sprinkling-2026-10-23`.
Base: `dd3145b01284f9eedb8b447060609db2d50f29f5` (`origin/main`).
Worker branch: `codex/poisson-sprinkling-count-2026-10-23`.

## Result and exact scope

The new `PhysProof/Foundations/Pregeometry/PoissonCount.lean` constructs the
probability law of a region's natural-number count as the Poisson distribution
with intensity `density * volume`. It derives the finite first and second
moments from the Poisson mass recurrence and the summable exponential series.
The expected count and variance both equal density times volume. Explicit
integrability proofs prevent a nonintegrable Bochner integral's default value
from being mistaken for a computed mean or variance.

The construction also transfers the mean and integrability to any random
variable with that distribution, proves positive probability for every finite
count at positive intensity, excludes every deterministic Dirac law, verifies
the zero-volume boundary, and proves additivity of the mean when the volume
parameter splits. The additive identity does not assert independence.

This is a regional count law, not a continuum point process. The existing
`Sprinkling` structure is a deterministic finite point configuration. It has
neither a probability space nor a spacetime volume measure. Connecting compatible
regional count variables to actual point positions, proving independent
increments, and proving Lorentz invariance remain construction obligations.
`SprinklingExpectedCountHolds` and its axiom are unchanged. **No existing axiom is
retired by this submission.**

The worker owns only the new Lean module and this investigation directory.
It does not modify existing definitions, theorem signatures, admissions,
canonical registries, or `PhysProof.lean`. Integration should add the new module
to the root import file after review and run the combined validation gates.

## Scoped axiom coverage

`axiom-coverage.json` contains all 62 actual axiom declarations found in the
assigned top-level scope: `Targets`, `Foundations`, `Axioms`, `Computation`,
`Information`, `Computable`, `Bridge`, `CategoryTheory`, `Combinatorics`,
`Topology`, and `Util`. Each row includes the fully qualified name, file,
line, declaration signature, source hash, classification, and explicit blocker.
The census uses the repository's nested-comment/string stripper and declaration
regex. The subsequent classification is source-level semantic triage, not an
independent proof or refutation of every conjecture.

Read-only attempt-log queries are preserved in `attempt-history-queries.json`.
The sprinkling theorem has no recorded attempts in that store; the CPW and
checker axiom names have no matching sorry entry. Those results do not erase
the source's session 803 and 919 findings or its linked proposal history.

| Classification | Count | Construction or review needed |
| --- | ---: | --- |
| Opaque specifications | 45 | Replace opaque target predicates only through a reviewed, content-preserving mathematical definition and prove it. |
| Metatheory adapters | 4 | Port compatible typing judgments and prove their connection to the adapter. |
| Metatheory judgment and rules | 5 | Implement the judgment and binding/context operations, with sound side conditions. |
| Permanent paper falsifier admissions | 2 | Preserve unless the In-Verse Elephant paper is explicitly revised. |
| Deliberately retained degenerate checker theorem | 1 | Implement a checker that can succeed before claiming meaningful soundness. |
| Riemann hypothesis | 1 | An actual proof of the mathematical conjecture. |
| CPW encoding, computability, and halting reduction | 3 | Build the encoding and resolve the documented halting-direction discrepancy. |
| Constructive Yang–Mills | 1 | Complete the four-dimensional construction and its analytic obligations. |

Specific findings matter for the next dispatch:

- `finite_lattice_gap_decidable_axiom` is already a private theorem at the base
  revision; its historical name does not make it a current axiom.
- The regional Poisson law addresses an identifiable missing ingredient of
  sprinkling without giving its opaque placeholder a weakened interpretation.
- Strong Quantum Darwinism requires joint/conditional states and a genuine
  discord or trace-distance framework. The existing `low_discord` field is an
  additional mutual-information bound, and the source documents the current
  discord collapse. Numerical existential witnesses alone do not prove SBS.
- Metatheory's `IsDefEq` is uninterpreted and the adapter predicates are opaque;
  the two have no proved connection. Merely renaming a judgment is not a port.
- `typeCheck_sound` has an impossible success premise because the checker
  always returns `.outOfFuel`. Session 919 explicitly retained it pending a
  real checker. Vacuous elimination would not advance the stated purpose.
- The CPW source records that the current halting-to-gap axiom uses the opposite
  orientation to the cited theorem and tracks proposal
  `prop-2026-08-09-001`; construction needs statement review before a proof.
- Tensor-network perfectness includes arbitrary natural parameters, including
  zero. A concrete admissible network definition must precede a universal proof.

## Verification status

The targeted wrapper build passed on Lean `v4.30.0-rc1`, with 2488 dependency
jobs and 7.9 seconds compiling the new module. `validation.json` binds the result
to the exact source SHA-256; `build-02.log` contains the relevant compiler output.
All `assert_pure_kernel` commands passed. The printed axiom sets for
`expected_count`, `count_variance`, and `probability_count_pos` are each exactly
`[propext, Classical.choice, Quot.sound]`. Scoped conditional-form,
axiom-discharge, and exfalso checks found no issues in the new module.

The initial build exposed two simplifier-order issues in the second-moment
proofs. Both were repaired without changing statements. Its raw diagnostics are
preserved locally outside the tracked checkout, with hashes and paths in the
receipt. The successful build has an informational `ring_nf` suggestion; it has
no warnings or errors and all axiom checks pass.

This is a targeted incremental build using a private writable cache. No global
build, independent replay, integration, or publication is claimed by this
worker. The integrator separately reported that its startup replay reached a
900-second timeout, which is not successful independent verification.

## Reflection and next obligation

The useful reduction is from a named expectation placeholder to a real,
nondegenerate probability measure with proved moments. The proof must control
integrability and fluctuations as well as a single mean identity. The remaining
large step is compatibility across regions: a family of unrelated Poisson count
laws does not yet define a random spacetime configuration. A later construction
should supply a point process or random counting measure, independent disjoint
increments, its intensity measure, and an invariant spacetime volume model
before attempting the original sprinkling statement.
