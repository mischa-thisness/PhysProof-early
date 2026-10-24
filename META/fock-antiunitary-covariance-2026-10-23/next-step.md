# Read-only successor audit: actual translations

The constructed free-field reflection law now has actual domain preservation.
A bounded next leaf could prove reversal of arbitrary spacetime translations
by the same antiunitary, without assuming a reconstruction or changing any
Wightman specification. No next claim or implementation is made here.

At the one-particle level the target is

  C (scalarOneParticlePoincare m hm (a, 1) u) =
    scalarOneParticlePoincare m hm (-a, 1) (C u)

for every a and every u. The already checked mass-shell leaf proves the
coordinate phase version with the existing positive 2*pi convention. A direct
arbitrary-a route uses scalarOneParticlePoincare_restriction, the earned
conjugate_restriction identity and the actual elementary test identity

  PauliJordan.reflect (poincareActTestFn (a, 1) f) =
    poincareActTestFn (-a, 1) (PauliJordan.reflect f).

The existing poincareActTestFn_translation_apply evaluates the original action,
and massShellRestriction_dense_span supplies the actual dense complex span of
real-test restrictions. Continuous semilinear extensionality extends the
identity from those tests to the completed one-particle Hilbert space. No
arbitrary test-density assumption is needed.

On Fock space, prove the general lift/secondQuantization intertwining from its
pure-tensor action and dense complex span, then specialize to these actual
one-particle translations. The explicit operator is

  BoseFockSpace.secondQuantization (OneParticleSpace m hm)
    (scalarOneParticlePoincare m hm (a, 1)).

This is exactly the construction used by ScalarField's private historical
freeScalarField_poincareRep_axiom definition at lines 1431–1435; that file is
foreign-owned and must remain unchanged. A standard-only theorem should state
its explicit constructed operator, not silently conceal the still-declared
locality axiom in a freeScalarField structure projection. Relating a final
packaged Wightman theorem to the constructor remains an owner-coordinated step.

The concrete nonzero compact one-particle vector and imaginary controls should
remain available. A stronger translation control can reuse the existing actual
scalarOneParticle_spatial_nonidentity theorem plus the isometric one-particle
Fock embedding, if it stays bounded. No generic CPT reconstruction, Jost
analyticity, Borchers net, or paused generic Schwartz OS claim follows.
