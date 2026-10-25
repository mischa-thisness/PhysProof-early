# Read-only successor audit: genuine positive energy for the public evolution

The bounded proposed successor is `FreeScalarTranslationSpectrum.lean` with its own claim and evidence, dependent on this fixed cyclicity submission. No successor source has been edited or compiled here. The aim is an actual operator identity tying the existing constructed joint PVM to the explicit public Fock translations already used by the algebra net, followed by its existing genuine forward-cone support and energy-gap projection conclusions.

## Exact comparison to earn

For every positive mass, coordinate `i : Fin 4` and real `t`, identify

```lean
((ScalarJointSpectralConstruction.pvm m).marginalPVMB i).expOp t
```

with the continuous-linear map of

```lean
FockAntiunitary.poincare m hm ((Pi.single i t : MinkowskiSpace), (1 : SL2C))
```

and hence with the corresponding `poincareFockEquiv` used by the vacuum algebra net. The Fock and one-particle types use the same actual measure and energy definition; the comparison must expose these equalities and the exact positive `2π` phase, rather than transport through the private historical representation.

## Public ingredients inspected

- `ScalarJointSpectralConstruction.expOp_eq_secondQuantization` identifies the actual marginal exponential with second quantization of `SymmetricL2Realization.phaseIsometry` at frequency `2 * Real.pi * MassShellLorentz.shell m p i`.
- `phaseIsometry` is bundled directly from `UnboundedOperator.phaseL2` and its norm theorem.
- `FockAntiunitary.oneParticleTranslation_coordinate` identifies the explicit public coordinate translation with `MassShellConjugation.coordinateTranslation`, also the actual `phaseL2`, using `massShellCoordinateFrequency`.
- `massShellCoordinateFrequency` is `2 * Real.pi * massShellEmbed m hm p i`. The independent `MassShellLorentz.energy` and `onShellEnergy` are the same `sqrt(‖p‖² + m²)`; their measures are the same density `1/(2 energy)` times volume. Their shell coordinates agree by `Fin.cases` with each branch definitional. The original ScalarField proof of the whole shell equality is private, so the new owned leaf should earn this small identity explicitly from the definitions.
- `poincareOneParticle_restriction` and `oneParticleTranslation_restriction` agree on every actual real test for a pure translation. `massShellRestriction_ext` identifies their complex-linear maps without any assumed density. This is a short public route that avoids unfolding the Lorentz pullback at identity. Second quantization then gives the full Fock equality.
- `poincare` is defined by the actual `secondQuantization`. `FreeScalarLocalAlgebras.poincareFockEquiv` is its earned equivalence, with `poincareFockEquiv_apply` stating the exact coercion bridge to the operator used by the algebra net.

## Genuine spectral endpoints and controls

The existing `ScalarJointSpectralConstruction.pvm_support` states zero joint projection for every measurable set outside `forwardLightCone`. Its `pvm_energy_gap m hm` states that the marginal energy projection on `(0, 2πm)` is zero. Its `pvm_univ_ne_zero` proves the full PVM is nonzero by the normalized vacuum. Once the operator comparison is earned, these belong to the same actual evolution, rather than an unrelated PVM.

The additional public `ScalarJointSpectralGap` leaf already proves `sector_above_threshold_apply`, `above_threshold_ne_zero`, and `hasGap_of_oneParticle_ne_zero`. Instantiate these with an actual nonzero real-test restriction (or the earned compact L² bump), rather than leaving a nonzero-mode premise in the concrete free-field endpoint. Its `above_threshold_vacuum` proves that the same above-gap projection kills the normalized vacuum. Thus the bounded successor can retain both a nonzero above-threshold state and a nonzero vacuum outside that subspace, and earn the actual `HasGap (2πm)` predicate.

Keep explicit controls: the vacuum is fixed, the full projection is nonzero, and an actual nonzero one-particle mode is moved at some time. A time-translation nonidentity proof can use the actual positive shell frequency `ω≥2πm>0`, the phase multiplier and its actual spectral representation; do not infer nonidentity from a spatial-translation control alone. If the time control requires a longer spectral support lemma, state and scope it separately rather than assuming it.

This is a spectral support and evolution-identification result. It should not be called a proof of the current generic Borchers reconstruction or gap-transfer axiom, a local Reeh–Schlieder theorem, or an equality with the historical private ScalarField representation. The weak stored HK `spectralCondition` remains only vacuum time invariance. No changes to that record, old sources, or paused generic Schwartz OS specifications are proposed.
