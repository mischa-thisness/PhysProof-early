# Read-only bounded successor proposal: the actual vacuum spectral projection

A useful next independent leaf is `FreeScalarVacuumSpectralProjection.lean`, based on this fixed submission, with its own claim and evidence. No successor source or claim has been created.

The exact target is the zero-energy projection of this same PVM:

```lean
(((FreeScalarTranslationSpectrum.momentumPVM m hm).marginalPVMB 0).proj
  ({0} : Set ℝ) (measurableSet_singleton 0)).toClm =
  InnerProductSpace.rankOne ℂ
    (BoseFockSpace.vacuum (OneParticleSpace m hm))
    (BoseFockSpace.vacuum (OneParticleSpace m hm))
```

Equivalently, its action on every Fock vector is `⟨Ω, Ψ⟩ • Ω`. This would establish the precise one-dimensional vacuum spectral subspace. The current gap and normalized-vacuum controls do not by themselves prove that assertion.

The inspected route is concrete. `MassShellSpectrum.positive_sector_energy_gap` puts every configuration in every positive-particle sector above `2πm`; therefore the zero-energy indicator is zero there. `totalMomentum_vacuum` makes the zero-sector indicator one. The existing measurable-map PVM, isometric-compression and direct-sum projection APIs already used by `ScalarJointSpectralGap` transfer those statements to completed sectors and full Fock vectors. The remaining finite-dimensional ingredient is to identify the whole completed zero-particle sector with the vacuum line. Public `BoseFockSpace.sym_zero_pure_form` proves this at the algebraic sector; completion density plus closedness of the one-dimensional span extends it. Its inclusion into the full Fock space must be compared with the rank-one map by the actual normalized vacuum inner product.

Retain concrete controls that the projection is nonzero (it fixes normalized Ω), is not the identity (it annihilates an actual nonzero one-particle excitation), and retains the original public evolution identification. A follow-on above-threshold identity with `id - rankOne Ω Ω` may be short once the actual positive-sector/zero-sector actions are available, but should not be assumed.

Uniqueness of vectors fixed by all time translations would require a further actual spectral fixed-vector argument; no such implication is silently asserted here. Likewise a PVM gap is not yet the definition of `HKTheory.hasMassGap`, which asks for uniform exponential spatial decay of connected bounded-observable correlations. That analytic clustering bridge and generic Borchers reconstruction remain distinct obligations. A GNS unitary identification is another possible later route using the preceding actual global cyclicity theorem, but neither it nor spatial clustering should be folded into this bounded zero-energy projection leaf without separate review.
