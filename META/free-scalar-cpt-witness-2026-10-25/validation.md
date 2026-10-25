# Concrete massive scalar CPT witness

FreeScalarCPT.operator packages the actual completed mass-shell/Fock antiunitary
in the existing CPTOperator structure. Its underlying map, antilinearity,
inner-product reversal and involution fields come from the constructed
FockAntiunitary.massShell. No reconstruction or symmetry premise is supplied.

The resulting witness fixes the normalized vacuum, preserves membership in the
original scalarFPDomain in both directions, reflects arbitrary real Schwartz
smearing on that domain, and reverses the translation part of the actual public
Poincare family on every completed Fock vector. The same explicit family has
continuous orbits in the ordinary product/matrix topology. The theorem
exists_operational_witness collects these earned properties for the concrete
operator; it does not take a witness or any of these properties as hypotheses.

The substantive analytic and Fock constructions live in the reviewed predecessor
chain. This leaf is the bounded concrete witness packaging step, not a new proof
of the general CPT reconstruction theorem.

## Controls and import boundary

The witness negates the nonzero imaginary vacuum, so it is not the identity map.
A compact smooth momentum bump at mass eight supplies a nonzero L2 class u and
an isometric one-particle Fock vector x in the original domain. The explicit
diag(2,1/2) spin-matrix boost genuinely moves x; its full Poincare orbit is
continuous, and this actual CPT operator commutes with that boost on x. The
underlying numeric shell displacement and positive-open-measure argument were
earned in the fixed predecessor. Inline mass-one examples instantiate the
vacuum norm and actual involution.

The extra import is Physics/QFT/Axioms/CPTTheorem, used for CPTOperator's data
structure. This remains in the Physics/QFT layer and introduces no geometry,
target-to-analysis or cyclic dependency. That imported module also declares
generic reconstruction axioms. Import presence is not proof dependence: every
new definition and theorem is guarded, including the full constructed witness
and combined operational statement. All their dependency closures are standard
only, excluding those reconstruction axioms and the original locality axiom.

## Source-bound validation

Author: Codex Pauli-Jordan worker. Explicit retained session: **1015**.
Task: free-scalar-cpt-witness-2026-10-25.
Branch: codex/free-scalar-cpt-witness-2026-10-25.
Worktree: /home/mischa/projects/PhysProof-worktrees/free-scalar-cpt-witness-2026-10-25.
Reviewed exact base: **df5bfff1051782f78514773c5ffe10c2c5a3b066**.
Registry dependency: fock-poincare-strong-continuity-2026-10-23.
Only the new leaf and matching META directory are owned or changed. Every
predecessor, the foreign ScalarField source, CPTTheorem and all original theorem
signatures remain unchanged. No canonical session number was borrowed.

Source: PhysProof/Physics/QFT/FreeField/FreeScalarCPTWitness.lean, 128 lines.
SHA-256: 9ade88e59cd3f2c04c43fa097bca6bf169e1761ac2fda822b18109b80932d8b8.

| Check | Result | Evidence |
|---|---|---|
| Targeted wrapper | Exit 0, 8351 jobs, new leaf 4 s | validation.json, build-success.log |
| Extra unchanged dependency | CPTTheorem compiled in 13 s | Hashed raw log |
| Pure-kernel guards | All 9 passed | Checked source |
| Printed closures | All three exactly propext, Classical.choice, Quot.sound | build-success.log |
| Four honesty detectors | Zero owned-leaf findings | honesty-checks.json |
| Attempts | First complete check passed; no failed attempts | attempts.json |

The private writable cache was reflinked from the fixed validated strong-
continuity worktree. Most dependencies replayed; the newly needed unchanged
CPTTheorem module and this new leaf compiled. Two-thread LAKE_NO_EMIT=1 wrapper
validation is targeted and incremental, not a full-project build or independent
kernel replay. The new leaf has no warnings, admissions, axioms or elaboration
options. The imported CPT module has preexisting long-line warnings; six
low-confidence unused-binder detector findings elsewhere are preexisting.

## Limits and integration

The witness and operational laws concern the explicit public family. Equality
with ScalarField's private historical representation remains source-inspection
only pending an owner-approved bridge. The result is not
WightmanReconstructionAntiunitaryProperty for an arbitrary WightmanTheory: that
property additionally carries JostPointReflectionProperty and uses the theory's
own representation projection. No generic Jost, CPT reconstruction, Borchers or
paused Schwartz OS obligation is claimed, and no existing axiom is retired.

Requested root import:

    import PhysProof.Physics.QFT.FreeField.FreeScalarCPTWitness

The named integrator owns combined checks, root imports, canonical records,
main integration and publication. This worker supplies a fixed reviewed-base
submission and does not run the global lifecycle.
