# Mass-shell restriction density: checked proof prerequisite

Author: Codex mass-shell density worker, physics subagent of the parent Codex campaign.
Task: `axiom-mass-shell-density-2026-10-21`. Unassigned worker investigation; no session borrowed.
Base: `85c4d81a79765e098c7f06a4ebec0b32e4982553` (fresh fetched origin/main).
Branch: `codex/axiom-mass-shell-density-2026-10-21`.
The registry submission pins the exact signed commit containing this report and source.

## Result and scientific scope

Proved `PhysProof.massShellRestriction_dense_span`:

```lean
(m : ℝ) (hm : 0 < m) :
  (Submodule.span ℂ (Set.range (massShellRestriction m hm))).topologicalClosure = ⊤
```

This is the actual complex one-particle L² space with measure d³p/(2ωp), and the existing
real-valued spacetime Schwartz test-function domain. The theorem does not change either
interface or substitute a different model. `massShellRestriction_ext` consequently proves
that continuous complex-linear maps agreeing on all those test packets agree everywhere.

The analytic construction extends a compact smooth packet from any continuous graph
using a time cutoff equal to one over the compact graph image. The concrete linear
coordinate equivalence carries this extension to four-momentum space. Forward Fourier
transformation and real/imaginary decomposition give two real test functions whose
inverse-Fourier restrictions recover the original complex packet exactly. Local finiteness
of the mass-shell measure and Mathlib compact-smooth L² density finish the span argument.

No existing axiom is retired by this submission. In particular,
`freeScalarField_poincareRep_mul_axiom` remains unchanged. A later retirement through
covariance still needs a genuine Fock vacuum-cyclicity theorem and the test-function
Poincaré action law. The current theorem is a completed analytic prerequisite, not a proof
of the entire representation, locality, joint spectral measure, or the free-field model.

## Owned changes and preservation

- `PhysProof/Analysis/Distribution/GraphRestrictionDensity.lean`: generic analytic extension
  and nonlinear-graph nonzero control; imports Mathlib and the kernel-closure guard only.
- `PhysProof/Physics/QFT/FreeField/ScalarField.lean`: one new import and an appended proof
  section. Every pre-existing byte is recovered exactly after removing those additions;
  see `preservation.json`. All prior declarations, hypotheses, definitions and axioms are preserved.
- This task's META directory: receipts, full logs (including failed iterations), reviews and report.

Final source SHA-256:

- Graph module: `e5ba4e4f25e3772dcc642e424f43739c2bf868a2f84ebff73fec716307e2a39c`.
- ScalarField: `4ac0a6e80695d1bba6449ef2592e10b7b2891214cba08c87bf0999c077be3eba`.

## Validation

`python3 META/axiom-mass-shell-density-2026-10-21/build.py 06 PhysProof.Physics.QFT.FreeField.ScalarField`
ran the required `bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.ScalarField`.
Build06 passed **8,315 jobs** in 15.46 seconds. The private writable cache was COW-seeded
from the completed seven-retirement validation worktree; build02 genuinely rebuilt the
changed FockSpace dependency before reaching this proof. No source or configuration input
changed during any compiler run. All six receipts preserve hashes for the nested PhysProof
Lean sources plus lakefile.toml, lake-manifest.json and lean-toolchain (876 inputs); this
scope deliberately does not claim a full root-module build. `LAKE_NO_EMIT=1`, explicit
worker identity, no session, and four Lean threads were used throughout.

The density theorem prints exactly `[propext, Classical.choice, Quot.sound]`. All ten new
strict pure-kernel guards pass, including the extension, reconstruction, compact-measure
instance, algebraic span membership, density, extensionality, and both named controls.
Existing ScalarField file-header long-line warnings remain; no new-section warning remains.

Controls are substantive: extension along the nonlinear graph x↦x² preserves a nonzero
compact packet; a mass-one imaginary packet has rest value I and vanishes exactly outside
the radius-two spatial ball; the extensionality theorem is instantiated against the
identity operator. Four scoped honesty scans (vacuity, conditional form, axiom discharge,
exfalso) report zero findings on the new module and appended section. `git diff --check`
passes. These heuristic scans supplement the formal proofs, not replace them.

Build01 checked the generic helper. Builds02–05 preserve parser/coercion/instance failures
and their exact source hashes. Build06 is the final successful source-bound receipt. No
failed result was overwritten or relabeled. No timestamp edits, cache freshness bypass,
canonical report regeneration, full-build claim, main integration or publication occurred.

## Independent review and concurrency

The analysis subagent independently reviewed the mathematics, recomputed both final
source hashes, and observed build06 success; `independent-review.json` records the exact
review. It found no weakened assumptions, field-axiom dependency, or requested change.
This worker also independently reviewed the other lane's unitary Borel-conjugation support;
that source-bound review is `unitary-borel-review.json`.

All Validation paths were avoided because Gemini's active and legacy validation claims
remain reserved, including intended paths in comma-joined scope strings. Canonical dirty
work, lifecycle/session reservation, global metadata, and deployment remain with the
named integrator. Claude's separate Lean4.35 assessment was not adopted as a migration.

## Handoff

Merge only the exact registry-submitted signed tip, after review. There are no new proof
branch dependencies beyond the recorded base. Full combined wrapper validation belongs to
the designated integrator. Axiom counts must remain unchanged for this prerequisite.
