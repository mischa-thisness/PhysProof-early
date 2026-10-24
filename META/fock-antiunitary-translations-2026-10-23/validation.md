# Actual Fock translation reversal: validation and handoff

The constructed mass-shell antiunitary reverses arbitrary real spacetime
translations on every Fock vector. This leaf constructs the actual one-particle
phase isometry explicitly, using frequency

  2 * pi * inner_R (WithLp.toLp 2 a) (massShellEmbed m hm p)

and the existing unit-norm phase multiplier at parameter 1. The public positive
inverse-Fourier translation identity proves its action on the original real
Schwartz restrictions. It agrees formally with the public coordinate phase
family. Reflection of the real test action, the earned dense restriction span,
and semilinear continuity prove reversal on the completed one-particle space.
The general lift_secondQuantization theorem then uses actual pure tensors and
their dense span to prove reversal on all Fock vectors.

The principal theorem, with no finite-particle restriction, is

  (massShell m hm).toFun (translation m hm a x) =
    translation m hm (-a) ((massShell m hm).toFun x).

The scalar type, real test space, mass-shell measure, positive 2*pi phase and
second-quantization construction are preserved. All predecessor sources and the
foreign-owned ScalarField source remain unchanged.

## Nonidentity control

The public massShellRestriction_nonzero theorem provides a real Schwartz test
with nonzero actual mass-shell L2 restriction u. Its isometric one-particle
embedding x has the same norm, is nonzero, and belongs to the original
scalarFPDomain. If every translation on one spatial axis fixed u, its nonzero
self-inner-product would be constant under translation. The existing actual
restriction weak-mixing limit is zero, a contradiction. Thus an actual spatial
translation moves x. This excludes both a zero Hilbert space and an identity
translation family. A mass-one inline example also checks the reversal law.

## Source-bound checks

Author: Codex Pauli-Jordan worker. Assigned session: **1015**.
Task: fock-antiunitary-translations-2026-10-23.
Branch: codex/fock-antiunitary-translations-2026-10-23.
Worktree: /home/mischa/projects/PhysProof-worktrees/fock-antiunitary-translations-2026-10-23.
Reviewed exact base: **923ec5698060235f5b7c64826e684ae2f50024e9**.
Registry dependency: fock-antiunitary-covariance-2026-10-23.
This exact base supplies the reviewed completed antiunitary, sector/domain
preservation and reflected Segal law. Only the new leaf and this META directory
are owned or changed. Session 1015 remains the explicit coordinator assignment;
the later canonical loop session is not borrowed.

Source: PhysProof/Physics/QFT/FreeField/FockAntiunitaryTranslations.lean, 224 lines.
SHA-256: 2804cb66ba5a199f942906d54a0ce2417e4243ef09edff1f474cf1640c448844.

| Check | Result | Evidence |
|---|---|---|
| Final targeted wrapper | Exit 0, 8347 jobs, leaf 19 s | validation.json, build-success.log |
| Pure-kernel guards | All 11 passed | Checked source |
| Printed closures | All three exactly propext, Classical.choice, Quot.sound | build-success.log |
| Four honesty detectors | Zero findings in owned leaf | honesty-checks.json |
| Attempt history | First API/algebra failure; second passed; final documentation check passed | attempts.json and compact diagnostics |

The first draft incorrectly treated ScalarField's private Poincare constructor
and restriction theorem as public. It also had one remaining elementary
reflection algebra goal. Its error-generated sorryAx was rejected by the
guards. The repair uses the public Fourier identity and an explicit phase
isometry, with the corrected target approved by the coordinator. Attempt 2
proved the complete corrected leaf; attempt 3 checked the final source after
clarifying its documentation. Exact source snapshots and full logs are preserved
locally with hashes; only relevant diagnostics are committed.

The final source has no admissions, new axioms, elaboration options, heartbeat
increases or new-leaf warnings. Six directory-wide low-confidence unused-binder
findings are preexisting elsewhere. A private writable reflink of the validated
covariance cache supplied unchanged dependencies. Checks used two threads and
LAKE_NO_EMIT=1. This is targeted incremental Lean validation, not a full-project
build or independent kernel replay.

## Formal boundary and integration

The explicit operator formula agrees with the private historical construction
by source inspection only: ScalarField's scalarOneParticlePoincare is the same
positive phase composed with the Lorentz pullback, and its Fock representation
is the same secondQuantization. The pure-translation Lorentz pullback must still
be identified formally with the identity, or both operators must be compared on
the dense real-test restrictions, in an owner-approved public bridge. No theorem
here claims equality with that private representation or with the freeScalarField
structure projection. Private generated names were not used to bypass the API.

Requested root import:
  import PhysProof.Physics.QFT.FreeField.FockAntiunitaryTranslations

Root imports, combined checks, canonical records, main integration and publication
remain the named integrator's work. This leaf proves the explicit free-field
translation law; it does not retire the generic Wightman reconstruction axiom,
prove a Borchers net, or change any paused generic Schwartz OS statement. No
existing axiom declaration is removed. next-step.md records the remaining API
bridge and the separately assigned read-only Lorentz/Poincare successor audit.
