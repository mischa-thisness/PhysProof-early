# Completed Fock antiunitary: validation and handoff

FockAntiunitary.lift is an actual continuous conjugate-linear map of the
completed BoseFockSpace H, built from an AntiunitaryInvolution H. Its formal
source consists of finite linear combinations of completed pure tensors. The
formal target conjugates every coefficient and applies the one-particle map
to every tensor factor. An earned pure-tensor conjugate inner-product identity
gives the target/source norm equality. The source has dense range by the
existing density theorem, so Mathlib's semilinear extendOfNorm yields the
actual continuous extension.

Density then proves inner-product swap and involution on every completed Fock
vector. The pure-tensor and vacuum actions are proved for the constructed map.
The massShell specialization uses the actual MassShellConjugation.involution
on OneParticleSpace m hm, for every positive mass. All imports are acyclic;
no predecessor or root import file was edited.

## Concrete nonzero control

The actual Fock vacuum has norm one, hence is nonzero. Its imaginary multiple
I*vacuum is nonzero and is sent to -I*vacuum, which is proved different from
I*vacuum. The construction therefore cannot be the zero map or the identity.
An inline example specializes this control to mass one, alongside the actual
mass-one vacuum fixation example. The all-particle pure-tensor theorem and
dense extension give the full Hilbert-space content beyond this control.

No continuity of the full unbounded creation, annihilation or Segal fields is
assumed. Their proved finite-particle recursion is used only for the pure-tensor
inner-product identity. Preservation of completed particle sectors and the
unbounded-field domain is not asserted in this leaf.

## Source-bound checks

Author: Codex Pauli-Jordan worker. Assigned session: **1015**.
Task: fock-antiunitary-2026-10-23.
Branch: codex/fock-antiunitary-2026-10-23.
Worktree: /home/mischa/projects/PhysProof-worktrees/fock-antiunitary-2026-10-23.
Reviewed exact base: **d2e4963d185ab8d7cce9e86dddb7a9af57879a9e**.
Registry dependency: mass-shell-conjugation-2026-10-23.
The base supplies the constructed one-particle antiunitary for specialization;
its fixed submission and every older source remain unchanged.

Source: PhysProof/Physics/QFT/FreeField/FockAntiunitary.lean, 230 lines.
SHA-256: d51b043c1039aeebba97fc686192e1c78867d71f9f7e96229fcc606933e2032f.
Only that new leaf and this META directory are owned or changed.

| Check | Result | Evidence |
|---|---|---|
| First targeted wrapper | Exit 0, 8345 jobs, new leaf 29 s | validation.json, build-success.log |
| Pure-kernel guards | All 12 passed | Checked source |
| Printed closures | All three exactly propext, Classical.choice, Quot.sound | build-success.log |
| Four honesty detectors | Zero findings in this leaf | honesty-checks.json |
| Attempts | First check passed; no failed attempts | attempts.json |

There are no admissions, new axioms, elaboration options, heartbeat increases
or new-leaf warnings. Six directory-wide unused-hypothesis findings are
preexisting elsewhere. The exact source snapshot and verbose raw log remain
locally with their hashes; compact relevant output is committed here.

The build used a private writable reflink cache of the validated predecessor,
two threads and LAKE_NO_EMIT=1. Unchanged dependencies replayed; only this leaf
compiled. This is targeted incremental Lean validation, not a full-project
build or independent kernel replay. Worktree creation used the authorized
normal Git route at a confirmed-absent path after the read-only app attachment
inventory did not respond; no duplicate app worktree creation was attempted.

## Integration and successor boundary

Requested root import: import PhysProof.Physics.QFT.FreeField.FockAntiunitary.
Root imports, combined checks, canonical stores, lifecycle, integration, main
push and publication remain the named integrator's work. This new construction
is separate from the frozen session-closeout module batch.

next-step.md identifies a bounded semilinear counterpart of the existing
sector/covariance proof, culminating in the actual real-test free-field
reflection law. No new claim or successor implementation is made here. No
generic CPT reconstruction, Borchers net or OS result is claimed, and no
existing axiom declaration is retired. ScalarField and all foreign-owned
sources remain unchanged.
