# Strong continuity of the actual Poincare family

For every positive mass and every completed scalar Fock vector x, the actual
public operator family now has a continuous orbit:

    Continuous (fun g : PoincareCover => FockAntiunitary.poincare m hm g x).

The corresponding one-particle statement holds for every mass-shell L2 class,
including classes without a continuous representative. No continuity, PDE,
causal support, reconstruction or boundedness premise is added to either result.

## Construction and topology

The named RestrictedLorentzGroup and PoincareCover types previously had no
registered topology instances. This leaf supplies exactly the inherited real
matrix-subtype topology and the product of ordinary spacetime with SL(2,C)'s
matrix-subtype topology. No discrete topology, change of underlying type, or
new group law is introduced. Finite coordinate formulas prove joint continuity
of the actual transpose shell map and continuity of sl2c_to_lorentz.

The existing bound proving the actual mass-shell measure finite on compact
sets supplies local finiteness in Euclidean momentum space. Borel regularity
supplies inner regularity on finite-measure sets. Mathlib's continuous
measure-preserving Lp composition theorem then proves Lorentz orbit continuity.
The actual measure is still d^3p/(2 sqrt(|p|^2+m^2)); its total mass is not assumed
finite. The phase-frequency hypotheses are proved directly from the public
continuous shell embedding and Euclidean pairing. The existing dominated phase
family theorem gives arbitrary-translation L2 orbit continuity with the original
positive 2*pi sign. The uniform isometry estimate gives joint phase-action
continuity and hence continuity of the composed T(a)L(A) family.

The completed Fock step uses FockStrongContinuity's indexed covariance theorem
with the actual massShellRestriction labels, their earned dense complex span,
secondQuantization_vacuum and secondQuantization_segalField on finiteParticle.
No continuity of an unbounded field is assumed. The theorem also supplies the
pure restricted-Lorentz Fock orbit independently of the spin-cover parameter.

## Nonzero controls

continuous_vacuum_control instantiates continuity on the actual normalized
vacuum and proves its entire orbit is constant. continuous_moved_vector_control
uses the previously proved compact smooth momentum bump at mass eight, its
nonzero L2 class u and isometric one-particle Fock vector x. It proves x is in
the original scalarFPDomain, its full Poincare orbit is continuous, and the
explicit SL(2,C) matrix diag(2,1/2) at zero translation moves x. The earlier exact
shell calculation sends rest momentum to (0,0,15), so this is a genuine boost
control, not continuity checked only on fixed or zero vectors. A mass-one inline
example restricts the full family to arbitrary actual spacetime translations.

## Source-bound validation

Author: Codex Pauli-Jordan worker. Assigned session: **1015**.
Task: fock-poincare-strong-continuity-2026-10-23.
Branch: codex/fock-poincare-strong-continuity-2026-10-23.
Worktree: /home/mischa/projects/PhysProof-worktrees/fock-poincare-strong-continuity-2026-10-23.
Reviewed exact base: **48562cdca6731656a387d843a68b9c77c78e9522**.
Registry dependency: fock-antiunitary-poincare-2026-10-23.
The base supplies the explicit operators and controls reviewed by the integrator.
Only this new leaf and its META directory are owned or changed; all predecessors,
foreign ScalarField and the Wightman definitions remain unchanged. Session 1015
is the explicit retained assignment, not the later canonical loop number.

Source: PhysProof/Physics/QFT/FreeField/FockPoincareStrongContinuity.lean, 233 lines.
SHA-256: 8fa5f312a84a4550d47d0fa3b2feec4dd8bca895a6fc6a151aff1b57cf6efa31.

| Check | Result | Evidence |
|---|---|---|
| Final targeted wrapper | Exit 0, 8349 jobs, new leaf 25 s | validation.json, build-success.log |
| Pure-kernel guards | All 14 passed | Checked source |
| Printed closures | All three exactly propext, Classical.choice, Quot.sound | build-success.log |
| Four honesty detectors | Zero owned-leaf findings | honesty-checks.json |
| Attempts | Three failed checks, fourth full module check passed | attempts.json and compact diagnostics |

Attempt 1 exposed absent topology instances and phase inference errors. Attempt
2 proved the shell/Lorentz layers but needed explicit phaseSymbol reduction;
the composition also exceeded the existing elaboration heartbeat limit. Attempt
3 checked the phase and substantive controls but still hit that composition
limit. A typed intermediate pair map and explicit composition simplification
resolved it in attempt 4. No limit was raised and no statement was weakened.
Failed guards and diagnostics are retained as failures, not successful evidence.

The private writable reflink cache came from the fixed validated Poincare
worktree. Unchanged dependencies were replayed; only this leaf was compiled.
Checks used two threads and LAKE_NO_EMIT=1. This is targeted incremental Lean
validation, not a full-project build or independent kernel replay. There are no
new-leaf warnings, admissions, axioms or elaboration options. Six low-confidence
unused-binder findings elsewhere in the scanned directory are preexisting.

## Scope boundaries and next decision

The WightmanTheory prose describes a strongly continuous Poincare representation,
but its actual stored fields contain group/identity/unitarity laws and coordinate
translation generator ties, not a joint all-Poincare continuity field. This leaf
proves that missing fact for the explicit constructed family; it does not edit or
claim to strengthen the foreign record. Nor does it formally identify the public
family with ScalarField's private historical representation. Their agreement is
still source-inspection only until an owner-approved bridge is proved.

No existing axiom is removed here. CPT witness packaging is deliberately a
separate proposed leaf; its exact fields and remaining generic reconstruction
boundary are recorded in next-step.md. The generic CPT, Jost, Borchers and paused
generic Schwartz OS obligations remain separate.

Requested root import:

    import PhysProof.Physics.QFT.FreeField.FockPoincareStrongContinuity

The integrator owns root imports, combined verification, canonical records,
main integration and publication. This submission belongs to the next batch
after the already frozen 951-module candidate.
