# Actual Lorentz/Poincare compatibility: validation and handoff

The constructed Fock antiunitary now commutes with the actual Lorentz pullback
and reverses the translation part of the explicit Poincare action:

  (massShell m hm).toFun (poincare m hm g x) =
    poincare m hm (-g.1, g.2) ((massShell m hm).toFun x).

This holds for every positive mass, every actual PoincareCover element, and every
completed Fock vector. No domain, reconstruction or symmetry premise is added.

lorentzPullback is Mathlib's actual L2 composition isometry for
MassShellLorentz.shellMap m (transposeLorentz Lambda), whose preservation of the
original massive measure was already proved. The new proof transports the
conjugation representative identity through this measure-preserving map before
comparing representatives almost everywhere. The public shell embedding and
Fourier transformation identities earn the action on the actual real Schwartz
restrictions. Composition with the previously constructed positive translation
phase yields T(a)L(A), with the existing positive 2*pi convention unchanged.

The short optional group and identity laws are also earned: the actual test
multiplication law and dense real-test restriction span determine the completed
one-particle isometries, and secondQuantization_comp/id lift those equalities to
Fock space. No group law is assumed. All definitions use public APIs; no generated
private name bypass is used.

## Concrete nonidentity control

rationalBoost_shell_rest proves exactly that the public rational boost sends
mass-eight rest momentum to (0,0,15) under the required transpose shell map.
A compact smooth momentum bump with inner radius 1 and outer radius 2 is one at
rest and zero at that transformed point. The actual mass-shell measure charges
nonempty open sets. Thus an assumed equality of the L2 classes would imply an
equality of their continuous representatives everywhere, contradicting these
two values. Point evaluation is never applied directly to an arbitrary L2 class.

lorentz_nonidentity_control supplies the compact Schwartz bump, its actual
nonzero L2 class u and the isometric one-particle Fock vector x. It proves x is
nonzero, norm(x)=norm(u), x lies in the original scalarFPDomain, and both u and
x are moved by the actual Lorentz operators. This excludes an identity action
or a vacuous zero-space control. A mass-one inline example instantiates pure
Lorentz commutation on arbitrary Fock vectors.

## Source-bound checks

Author: Codex Pauli-Jordan worker. Assigned session: **1015**.
Task: fock-antiunitary-poincare-2026-10-23.
Branch: codex/fock-antiunitary-poincare-2026-10-23.
Worktree: /home/mischa/projects/PhysProof-worktrees/fock-antiunitary-poincare-2026-10-23.
Reviewed exact base: **4a7594be9b6e717db9ca939d10947c444ff4eb37**.
Registry dependency: fock-antiunitary-translations-2026-10-23.
Only the new leaf and this META directory are owned or changed. Every predecessor
and the foreign-owned ScalarField source remain unchanged. Session 1015 is the
explicit retained coordinator assignment, not the later canonical loop number.

Source: PhysProof/Physics/QFT/FreeField/FockAntiunitaryPoincare.lean, 319 lines.
SHA-256: c0dfde9171f8b8e918585bf0f86cfecf35218cc1d68a6b6da2dc82470ed62165.

| Check | Result | Evidence |
|---|---|---|
| Final targeted wrapper | Exit 0, 8348 jobs, leaf 26 s | validation.json, build-success.log |
| Pure-kernel guards | All 17 passed | Checked source |
| Printed closures | All three exactly propext, Classical.choice, Quot.sound | build-success.log |
| Four honesty detectors | Zero owned-leaf findings | honesty-checks.json |
| Attempt history | Three failed checks, fourth complete check passed | attempts.json and compact diagnostics |

Attempt 1 exposed representative coercion, hidden function composition,
semidirect-product elaboration and numeric-vector simplification issues; the
control also reached the existing heartbeat limit. Explicit representatives,
the actual PoincareCover multiplication type, numeric coordinate simplification
and one named positive-mass proof resolved these without changing a statement or
raising any limit. Attempt 2 failed solely on a nonexistent unnecessary simp
lemma name. Attempt 3 checked all compatibility/control results but the newly
added Fock group laws needed pointwise extensionality through the named-space
aliases. Attempt 4 checked the entire final source successfully. No failed module
check is presented as successful validation; all raw source/log hashes are kept.

The final source contains no admissions, new axioms, elaboration options,
heartbeat increases or new-leaf warnings. Six low-confidence unused-binder
findings are preexisting elsewhere in the scanned directory. A private writable
reflink of the validated translations cache supplied unchanged dependencies.
Checks used two threads and LAKE_NO_EMIT=1. This is targeted incremental Lean
validation, not a full-project build or independent kernel replay.

## Remaining boundary and integration

The explicit phase/Lorentz formula agrees with the private historical
scalarOneParticlePoincare construction by source inspection only. Its formal
identification with that private map, and with the freeScalarField representation
projection, still requires an owner-approved public bridge. This leaf proves no
such equality and does not package a generic Wightman reconstruction claim.

Requested root import:
  import PhysProof.Physics.QFT.FreeField.FockAntiunitaryPoincare

The named integrator owns root imports, combined verification, canonical records,
main integration and publication. No existing axiom declaration has been removed.
The generic CPT, Jost, Borchers and paused generic Schwartz OS obligations remain
separate. No successor leaf is claimed or implemented in this submission.
