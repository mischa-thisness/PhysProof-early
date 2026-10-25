# Read-only successor audit: local series, then strong commutation

This proposes a bounded `SegalFieldLocalSeries.lean` successor. No new claim, source edit or build has been made for it.

## Exact next endpoint

For the actual `segalUnitaryGroup f`, any original finite-particle vector `Ψ`, and `|t| < segalAnalyticRadius f / 2`, prove:

```lean
HasSum (fun n : ℕ =>
  ((Complex.I * (t : ℂ)) ^ n / (n.factorial : ℂ)) •
    iteratedSegalField f Ψ n)
  (((segalUnitaryGroup f).U t).toClm Ψ)
```

The premises are only the actual finite-particle membership and the explicit local time bound. The desired series is already summable by the constructed analytic orbit; the missing content is equality with the actual Borel/Stone evolution, not existence of an arbitrary convergent series.

The existing public APIs give a concrete route:

1. Obtain an actual cutoff from finite-particle membership and construct `segalAnalyticOrbit`. `UnboundedOperator.NelsonRoute.ofExtension` transports it to the canonical closure using the proved graph extension, preserving the exact sequence and radius.
2. The closure is closed and symmetric by its earned self-adjointness. `AnalyticOrbit.expOrbit_mem_graph_shift` and `AnalyticOrbit.hasDerivAt_expOrbit_eq_T` put the local power-series orbit in its graph and give its actual evolution equation inside half the radius. Mathlib's `HasDerivAt.scomp` handles the complex-to-real restriction `t ↦ I*t` and its positive `I` derivative factor.
3. Compare this local solution with the actual Stone orbit. Both are in the same closed operator domain and solve `u' = I*A*u`; symmetry makes the derivative of the squared norm of their difference zero. An interval mean-value argument with their common value at zero yields equality. The already proved `StronglyContUnitaryGroup.toClm_apply_eq_of_generator_eq` contains the corresponding global norm-difference computation, but it cannot simply be applied to an unconstructed local group.
4. Conclude the displayed `HasSum`, with concrete zero/complex-smearing and nonzero vacuum first-order controls. No finite-particle invariance of the limiting orbit is needed or asserted.

## Why this is useful for actual locality

The radius `segalAnalyticRadius f` depends only on `f`, not on the original particle cutoff. For two smearing vectors with zero imaginary inner product, the actual finite-core commutator theorem gives commuting symmetric field actions on their invariant core. Once the displayed local series endpoint is earned, compare

`inner (U_f(-s) Φ) (U_g(t) Ψ)` and `inner (U_g(-t) Φ) (U_f(s) Ψ)`.

Expand the two **separate** analytic orbits. Absolute convergence of each double inner-product series is bounded by the product of the two already summable norm series; no unsupported interchange of an unbounded field with a limit is needed. Symmetry and core commutation reorder each finite matrix coefficient. Boundedness and core density then give local-time operator commutation on all Fock vectors, and subdivision via the actual group laws can extend it to all real times. This is a proof route, not a completed strong-commutation theorem.

This route may avoid an entire-vector or mixed-word estimate at the first commutation milestone. If such estimates are later needed, the sharp cutoff bound gives a square-root rising-factorial majorant, and Mathlib's `summable_of_ratio_norm_eventually_le` can handle its eventual ratio without dividing by a possibly zero vector norm. That is an alternative, not a premise of the local-series proposal.

`UnitaryBorelConjugation.commuting_groups_spectral_projections` requires already commuting groups and cannot discharge that missing premise. Strong commutation, Weyl relations, local-net construction and generic Wightman reconstruction remain separate obligations. Protected ScalarField/HaagKastler and paused generic Schwartz OS work stay out of scope.
