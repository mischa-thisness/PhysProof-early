# Fock antiunitary covariance: validation and handoff

The constructed Fock antiunitary now preserves the actual completed particle
sectors and the original finite-particle domain. Its sector map is explicitly
projection composed with the constructed lift and sector inclusion. Semilinear
extensionality proves the single-sector identity and the component formula for
all Fock vectors, including vectors with infinitely many nonzero components.
The component formula then proves finite-particle preservation; involution
makes this an equivalence for the original domain.

The bounded creationH and annihilationH maps on each completed sector
intertwine with the actual sector maps. The annihilation proof conjugates the
contraction coefficients using the one-particle antiunitary. The existing
DomainEscaper component formulas assemble these into creation, annihilation,
and Segal covariance on the genuine finite-particle domain. No full unbounded
field is assumed continuous.

The specialization massShell_segalFieldFn proves, for every positive mass,
every original real Schwartz test f, and every x in scalarFPDomain m hm,

  (massShell m hm).toFun (segalFieldFn m hm f x) =
    segalFieldFn m hm (PauliJordan.reflect f) ((massShell m hm).toFun x).

The reflection, mass-shell restriction, scalar convention and Fourier sign are
the existing ones. The actual scalar domain is preserved in both directions.
No predecessor or foreign-owned source was changed.

## Concrete controls

The nonzero imaginary-vacuum control is specialized to the actual mass-shell
antiunitary. The stronger compact_oneParticle_control obtains the previously
constructed compact momentum bump, its actual nonzero mass-shell L2 class u,
and its one-particle Fock vector x. It proves norm(x)=norm(u), x nonzero, and
membership of both x and I*x in the original scalarFPDomain. The antiunitary
fixes x and sends its nonzero imaginary multiple to -I*x, different from I*x.
This uses a genuine one-particle vector rather than only the vacuum sector.
An inline mass-one example instantiates the actual reflected test field on
the original vacuum.

## Source-bound checks

Author: Codex Pauli-Jordan worker. Assigned session: **1015**.
Task: fock-antiunitary-covariance-2026-10-23.
Branch: codex/fock-antiunitary-covariance-2026-10-23.
Worktree: /home/mischa/projects/PhysProof-worktrees/fock-antiunitary-covariance-2026-10-23.
Reviewed exact base: **cd3cafd11ec3d9a6b4134c4037de2cac7ee1ebc4**.
Registry dependency: fock-antiunitary-2026-10-23.
The base supplies the reviewed actual completed antiunitary. All prior fixed
submissions remain unchanged.

Source: PhysProof/Physics/QFT/FreeField/FockAntiunitaryCovariance.lean, 268 lines.
SHA-256: 80adfda9bcd8424a5de21db03d458d3c4c7920bfebb8a7db53787accb9f3527c.
Only that new leaf and this META directory are owned or changed.

| Check | Result | Evidence |
|---|---|---|
| Final targeted wrapper | Exit 0, 8346 jobs, new leaf 16 s | validation.json, build-success.log |
| Pure-kernel guards | All 14 passed | Checked source |
| Printed closures | All three exactly propext, Classical.choice, Quot.sound | build-success.log |
| Four honesty detectors | Zero findings in this leaf | honesty-checks.json |
| Attempts | One control elaboration failure; second check passed | attempts.json, compact diagnostics |

The first check proved the main domain and field identities but failed in the
added compact control on two rewrites through named-space aliases. The guard
rejected its error-generated sorryAx. Exact failed and final source/log hashes
are retained, with raw snapshots and verbose logs outside Git. The successful
source has no admissions, new axioms, elaboration options, heartbeat increases
or new-leaf warnings. Six directory-wide unused-hypothesis findings are
preexisting elsewhere.

The build used a private writable reflink cache from the validated predecessor,
two threads and LAKE_NO_EMIT=1. Dependencies replayed unchanged; only this new
leaf compiled. This is targeted incremental Lean validation, not a full-project
build or independent kernel replay.

## Integration and successor boundary

Requested root import: import PhysProof.Physics.QFT.FreeField.FockAntiunitaryCovariance.
Root imports, combined checks, canonical records, lifecycle, main integration
and publication remain the named integrator's work. This new leaf is separate
from the frozen session-closeout module batch.

next-step.md audits a bounded route to reversal of arbitrary spacetime
translations for the same actual constructed operators. No next claim or
implementation is made. The current result is the concrete free-field
reflection law, not a generic CPT reconstruction theorem, Borchers net or OS
result. No existing axiom declaration has been retired by this leaf; ScalarField
remains foreign-owned and unchanged.
