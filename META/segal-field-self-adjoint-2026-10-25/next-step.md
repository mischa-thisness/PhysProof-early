# Read-only successor proposal: the actual Segal unitary group

This is a proposal, not a new claim or implementation. A bounded successor could be `PhysProof/Physics/QFT/FreeField/SegalFieldUnitaryGroup.lean`, depending on the present fixed leaf and the public Stone theorem API.

`PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean` supplies `stonesEquivB : {A // A.IsSelfAdjoint} ≃ StronglyContUnitaryGroup H`. Its forward direction constructs the actual Borel spectral group of a self-adjoint operator. `stonesEquivB_generator` identifies the generator exactly. The required `Nontrivial` Fock instance can be earned from the actual norm-one vacuum even when the one-particle space is trivial. This avoids any existential group or generator hypothesis.

The proposed construction would apply this equivalence to `UnboundedOperator.closure (segalOperator f)` with `segalOperator_closure_selfAdjoint f`. It would expose the actual unitary/group/strong-continuity laws and generator equality. `StronglyContUnitaryGroup.hasDerivAt_orbit_of_generator_eq`, together with `segalOperator_closure_extends`, should give the actual finite-core orbit derivative. At zero time the derivative on a finite-particle vector is `I • segalField f Ψ` with the repository's `exp(itλ)` convention.

A meaningful nonidentity control is available: for `f ≠ 0`, the derivative at zero of the vacuum orbit is nonzero by the present vacuum excitation theorem. Therefore some actual group element moves the vacuum. Include concrete `f = 1` and complex `f = I` controls. This is distinct from the present no-uniform-bound theorem, which concerns the generator.

## Boundary to the next genuine gap

The proposed leaf should not assert finite-particle preservation by exponentials. Nonzero Segal exponentials generally produce infinitely many particle components. Finite-core commutation therefore does not alone justify bounded group commutation. `UnitaryBorelConjugation.lean` has `commuting_groups_spectral_projections`, but it requires already commuting groups; using it to establish that premise would be circular. The read-only search found no ready generic analytic-core-to-strong-commutation theorem.

Strong commutation and Weyl relations remain subsequent analytic work, potentially through a stronger entire-vector estimate or a convergent mixed-word construction with justified series interchange and dense extension. No such result is claimed here. Antiunitary/CPT covariance of the completed group would also deserve a separately scoped exact generator-conjugation argument. Protected ScalarField, HaagKastler, generic reconstruction and the paused Schwartz OS specifications remain outside this proposal.
