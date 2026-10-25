# Read-only successor audit: actual global vacuum cyclicity

The bounded next construction should be `FreeScalarVacuumCyclicity.lean`, dependent on this fixed submission, with its own claim and evidence. No successor source has been written or compiled in this investigation.

## Exact useful target

For every positive mass, prove dense range of the actual evaluation map

```lean
fun A : FreeScalarVacuumAlgebraNet.globalAlgebra m hm =>
  (A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
    (BoseFockSpace.vacuum (OneParticleSpace m hm))
```

This is density of actual bounded-algebra vacuum vectors in the constructed Fock space. It does not assume cyclicity, identify a private historical representation, or claim cyclicity for each bounded region.

A reusable intermediate may prove the same result for `BoseFockSpace.segalLocalAlgebra S` when the complex linear span of `S` is dense in the one-particle Hilbert space. The actual free-scalar specialization uses `Set.range (massShellRestriction m hm)` and proves that this set equals `localizedOneParticle m hm Set.univ`.

## Concrete route and public APIs checked

1. Evaluation `A ↦ AΩ` is a continuous complex-linear map on the actual algebra subtype. Its range is already a complex submodule; its closed range means its topological closure, not a claim that the original range is closed.
2. Every algebra element preserves the evaluation range: `B(AΩ) = (BA)Ω`. Actual boundedness then preserves its closure. Mathlib `Submodule.topologicalClosure_mem_invtSubmodule`, or `Submodule.topologicalClosure_map`, supplies precisely this extension.
3. If an actual finite-particle vector Ψ belongs to that closed subspace, then the entire actual orbit `U_f(t)Ψ` remains in it for `f ∈ S`, because each `U_f(t)` is a generator in the algebra. Difference quotients remain in the same complex submodule.
4. `segalUnitaryGroup_hasDerivAt_zero` gives the derivative `I • segalField f Ψ` at zero with the repository's positive `exp(itλ)` sign. Mathlib `HasDerivAt.tendsto_slope`/`tendsto_slope_zero` and closed-set `mem_of_tendsto` put this derivative in the closed subspace. Multiplying by `-I` puts `segalField f Ψ` there. This applies the derivative only at the earned finite-particle core; it never applies an unbounded field to an arbitrary limit and never assumes exponentials preserve that core.
5. `segalWord_mem_finiteParticle` and induction put every allowed finite Segal word in the subspace, beginning with `1Ω`. The public `dense_segalWordSpan` then forces the subspace to equal the full Fock space.
6. The actual real-test density premise is provided by `massShellRestriction_dense_span`: density of the **complex span** of real-test restrictions. Density of the real-test restriction range itself is neither needed nor silently asserted.

Include a meaningful approximation control: for an actual nonzero one-particle vector orthogonal to the vacuum and every positive tolerance, an actual bounded generated observable sends the vacuum within that tolerance. This rules out confusing cyclicity with the scalar vacuum line. Preserve the existing nonzero off-diagonal observable as a separate control.

This route is analytically substantive and takes priority over further packaging of the weak stored HK spectralCondition. The read-only source audit finds no missing mathematical hypothesis; precise elaboration remains unverified until a separately authorized leaf is implemented.

## Subsequent actual positive-energy bridge

The public `ScalarJointSpectralConstruction.pvm` already has genuine forward-cone support, an energy-gap projection theorem for `(0, 2πm)`, and `expOp_eq_secondQuantization` for coordinate phase isometries. The new task needed is to identify these marginal exponentials with the **explicit public** Fock translation family used by this net.

`FockAntiunitaryTranslations.oneParticleTranslation_coordinate` already identifies the public coordinate translations with `MassShellConjugation.coordinateTranslation`. The remaining bounded comparison is between its actual `phaseL2` and `SymmetricL2Realization.phaseIsometry` with frequency `2π * shell(m,p)[μ]`, preserving the exact measure and positive phase. The pure-translation specialization of `poincareOneParticle` must also be identified with `oneParticleTranslation` through the actual identity Lorentz action. Then second quantization transports the equality and the existing forward-cone projection theorem becomes a spectral statement for this actual evolution.

No such new comparison was compiled here. In particular, vacuum time invariance in this leaf is not used as evidence for spectral positivity or for the generic Borchers gap-transfer axiom.

## Requested negative control: scalar algebra is not vacuum cyclic

Also prove failure of dense vacuum evaluation for `⊥ : StarSubalgebra ℂ (ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)` at every positive mass. This bottom algebra consists of scalar multiples of identity. The existing `massShellRestriction_nonzero` supplies a genuine nonzero one-particle mode; its vacuum field excitation is nonzero and orthogonal to Ω by `segalField_vacuum_norm` and `segalField_vacuum_inner_zero`. The continuous functional given by inner product against that excitation vanishes on every scalar-algebra vacuum vector, but does not vanish on the excitation itself. Dense range would force it to vanish everywhere, a contradiction.

The scalar control needs a nonzero one-particle sector, not just the typeclass `Nontrivial` on Fock space: the Fock space over the zero one-particle space is a one-dimensional vacuum line, where the scalar algebra is cyclic. The actual positive-mass model has the required nonzero mode already proved. This distinction preserves a correct, nonvacuous negative-control statement.
