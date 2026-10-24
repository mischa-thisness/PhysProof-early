# Mass-shell conjugation: validation and handoff

The new leaf constructs the actual continuous conjugate-linear map on
OneParticleSpace m hm by lifting scalar conjugation to the existing L2
mass-shell measure. Its selected representatives agree almost everywhere with
pointwise conjugation. The integrated inner product is swapped, its square is
the identity, and it is packaged as an AntiunitaryInvolution with norm preservation.

The actual phase multiplier at t is intertwined with the same multiplier at
-t, then specialized to the existing mass-shell coordinate frequency
2*pi*massShellEmbed p mu. The original real test action is preserved: conjugating
the mass-shell restriction of a coordinate-translated real Schwartz test equals
the restriction of its spacetime reflection translated by the opposite amount.
No sign, shell density, mass normalization or scalar convention is changed.

## Nonzero control

compact_imaginary_control constructs a compact smooth real bump in momentum
space, embeds it in complex-valued Schwartz space, and takes its actual L2
class for every positive mass. Its value is one at zero. If its L2 class were
zero, almost-everywhere equality together with continuity and the existing
open-positive mass-shell measure would force the bump identically zero. Thus
the control does not infer an L2 fact from a singleton value alone.

Conjugation fixes this nonzero vector u, while I*u is nonzero and is sent to
-I*u, which differs from I*u. This excludes both a zero construction and an
identity map masquerading as conjugation. The local representative instance
only exposes the already existing Lp function coercion inside the new leaf.

## Source-bound checks

Author: Codex Pauli-Jordan worker. Assigned session: **1015**.
Task: mass-shell-conjugation-2026-10-23.
Branch: codex/mass-shell-conjugation-2026-10-23.
Worktree: /home/mischa/projects/PhysProof-worktrees/mass-shell-conjugation-2026-10-23.
Reviewed exact base: **18c9308b94c185cfc12c19f281cb486ba2b11313**.
Registry dependency: free-scalar-locality-2026-10-23.
The dependent base supplies the reviewed actual Fourier-reflection and control
context. The fixed predecessor and every existing source remain unchanged.

Source: PhysProof/Physics/QFT/FreeField/MassShellConjugation.lean, 228 lines.
SHA-256: 6a490e51141125ed84af3531d21bb8b18851628c2a1c09b15e9780a5dfe2a6a8.
Only that new leaf and this META directory are owned or changed.

| Check | Result | Evidence |
|---|---|---|
| Final targeted wrapper | Exit 0, 8344 jobs, new leaf 17 s | validation.json, build-success.log |
| Pure-kernel guards | All 13 passed | Checked source |
| Printed closures | All three exactly propext, Classical.choice, Quot.sound | build-success.log |
| Four honesty detectors | Zero findings in this leaf | honesty-checks.json |
| Attempts | Two elaboration failures, then success | attempts.json, compact diagnostics |

The first two failures are retained with exact source/log hashes and local
snapshot paths. The failed checks did not certify any control declaration;
error-generated sorryAx was rejected by the guards. The final source has no
admissions, new axioms, elaboration options, heartbeat increases or warnings.
The six directory-wide unused-hypothesis findings are preexisting elsewhere.

The build used a private writable reflink cache from the validated predecessor
worktree, two threads and LAKE_NO_EMIT=1. Unchanged dependencies replayed and
only this leaf compiled. Large raw logs remain locally with source-bound
hashes; compact relevant output is tracked here. This is targeted incremental
Lean validation, not a full-project build or independent kernel replay.

## Integration and mathematical boundary

Requested root import: import PhysProof.Physics.QFT.FreeField.MassShellConjugation.
Root imports, full combined checks, canonical reports, lifecycle, integration,
main push and publication remain the named integrator's work. No canonical
store or predecessor source was changed.

This concrete one-particle construction does not retire the generic CPT
reconstruction or Borchers axioms, and it does not yet construct a Fock
antiunitary or prove the free-field reflection law. next-step.md identifies the
actual semilinear completion API and a bounded pure-tensor construction for
review. Original ScalarField, CPT, Borchers and OS sources remain unchanged;
foreign ownership and the generic Schwartz OS pause remain respected.
