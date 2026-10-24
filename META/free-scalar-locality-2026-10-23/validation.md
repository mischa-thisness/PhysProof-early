# Exact free-scalar locality: validation and handoff

`PhysProof.freeScalarField_locality_constructed` proves the complete original
private locality-axiom statement for every positive mass, both Unit labels,
real Schwartz tests with the original all-pairs spacelike predicate, and every
vector in the actual finite-particle domain. It composes the pure finite-particle
CCR criterion with the constructed Pauli–Jordan causal-support pairing theorem.
The full type is also textually identical to the old axiom after whitespace
normalization (`statement-anchor.json`).

The original axiom is still declared in ScalarField.lean, which remains
foreign-owned and unchanged. This submission proves its exact statement;
retirement requires the separately reviewed acyclic extraction in
`extraction-plan.md`. It does not claim that the existing freeScalarField
constructor is already free of that assumption.

## Concrete nonvacuity

`freeScalarField_locality_compact_control` constructs two real compact smooth
bumps, with inner radius 1/2 and outer radius 1, centered at zero and
(0,4,0,0). Both have value one at their centers. For every pair of nonzero
points, the absolute time separation is less than two while the absolute
first spatial separation is greater than two. Their Lorentz square is therefore
strictly positive. The theorem instantiates exact locality on the actual
finite-particle vacuum, and proves that vacuum is nonzero from its norm-one
identity. The tests and vector are actual witnesses, not additional premises.

## Source-bound checks

Author: Codex Pauli-Jordan worker. Assigned session: **1014**, explicitly retained
for this dependency even though the canonical loop advanced to 1015.
Task: `free-scalar-locality-2026-10-23`.
Branch: `codex/free-scalar-locality-2026-10-23`.
Worktree: `/home/mischa/projects/PhysProof-worktrees/free-scalar-locality-2026-10-23`.
Reviewed base: `0198ef822e4d342eac2392f60fd96636f5d8dc6b`.
Dependency: `pauli-jordan-causal-support-2026-10-23`.

Source: `PhysProof/Physics/QFT/FreeField/FreeScalarLocality.lean` (121 lines).
SHA-256: `2942538faa324b788a27dc09223cb11b4680b10ace6f1d75d3957353ad660915`.
Only that new leaf and this META directory are owned or changed.

| Check | Result | Evidence |
|---|---|---|
| Final targeted wrapper | Exit 0, 8354 jobs, new module 25 s | validation.json, build-success.log |
| Pure-kernel guards | Both passed | Checked source |
| Printed closures | Both exactly propext, Classical.choice, Quot.sound | build-success.log |
| Original statement comparison | Full binders and proposition identical | statement-anchor.json |
| Four honesty detectors | Zero findings in this leaf | honesty-checks.json |
| Attempts | Initial corollary passed; three control-repair failures; final passed | attempts.json and compact diagnostics |

No new warning, elaboration option or heartbeat increase was introduced. The
six directory-wide unused-hypothesis findings are preexisting elsewhere. Failed
attempts are retained honestly: two numeral-normalization failures and one
indentation error; the guards correctly rejected error-generated sorryAx.
Final source contains no admissions or new axioms.

The worker used a private writable reflink cache from the validated causal-support
worktree, two threads and LAKE_NO_EMIT=1. Dependencies replayed unchanged and
only this new leaf compiled. Logs and exact source snapshots remain outside Git
with hashes; relevant diagnostics are committed. This is targeted incremental
Lean checking, not a full-project build or independent kernel replay.

## Integration and successor boundary

Requested root import: `import PhysProof.Physics.QFT.FreeField.FreeScalarLocality`,
after PauliJordanCausalSupport. Root imports, combined build, canonical reports,
lifecycle, main integration and publication remain the named integrator's work.
No canonical data or predecessor source was changed.

`extraction-plan.md` specifies the one-particle cut and exact private-theorem
assembly without moving the Fock constructor. `next-road.md` records the actual
CPT/Borchers statement blockers and proposes a concrete mass-shell conjugation
leaf for review; no new task was claimed. `current-physics-axioms.json` is a fresh
29-declaration source inventory at origin/main 14d68d617d65292b80419f59101f86fe93489347,
not a report that all declarations are genuine unresolved theorems. The generic
Schwartz OS pause remains respected.
