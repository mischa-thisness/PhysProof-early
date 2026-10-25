# Bounded successor proposal: actual Segal strong commutation

This is a read-only proposal for `SegalFieldStrongCommutation.lean`, not an implemented result or a new claim. The present leaf supplies the previously missing local Stone-orbit series identity.

## Exact target

For arbitrary one-particle vectors `f g` with `Im(inner f g) = 0`, prove on **all** Fock vectors and for **all** real times:

```lean
((segalUnitaryGroup f).U s).toClm (((segalUnitaryGroup g).U t).toClm Ψ) =
  ((segalUnitaryGroup g).U t).toClm (((segalUnitaryGroup f).U s).toClm Ψ)
```

An intermediate theorem may use the equivalent actual hypothesis `inner f g = inner g f`, matching `segalField_comm_of_inner_eq`. The final corollary should expose the imaginary-inner-product form needed by the earned spacelike-support theorem. No bounded-group commutation or spectral commutation premise is permitted.

## Concrete route

1. Use the proved finite-particle preservation and `segalField_comm_of_inner_eq` to commute actual finite iterates. Symmetry gives the coefficient identity
   `inner (iteratedSegalField f Φ m) (iteratedSegalField g Ψ n) = inner (iteratedSegalField g Φ n) (iteratedSegalField f Ψ m)`
   for actual finite-particle `Φ, Ψ`. This is a finite algebraic induction with all intermediate vectors in the original domain.
2. For `|s| < r_f/2` and `|t| < r_g/2`, expand
   `inner (U_f(-s) Φ) (U_g(t) Ψ)` and `inner (U_g(-t) Φ) (U_f(s) Ψ)`
   using the present exact `HasSum`. Conjugation of the negative-time coefficients gives the same positive factors on both sides. The finite coefficient identity equates terms after interchanging the two indices.
3. Earn joint absolute summability before swapping sums. `AnalyticOrbit.summable_norm_unitary_smul` provides each separate norm series; `Summable.mul_of_nonneg` makes their outer product summable, and `norm_inner_le_norm` bounds the double inner-product series. The existing `AnalyticOrbit.summable_inner_orbit_prod` demonstrates the same argument for equal families; the needed two-family form is small and mathematical.
4. Unitarity moves the negative-time group factors across inner products. Equality against every vector in the dense finite-particle core gives equality of the two bounded compositions on that core, then continuity gives equality on the full Fock space.
5. The radius depends only on the smearing vector, not the particle cutoff. Subdivide each arbitrary real time into finitely many small increments, use the actual group law, and iterate the earned local commutation. This needs only Archimedean subdivision and algebra of bounded maps; it does not assert finite-particle preservation by the group.

## Controls and boundaries

A meaningful positive control can use the two distinct unit vectors `EuclideanSpace.single 0 1` and `EuclideanSpace.single 1 1` in `EuclideanSpace ℂ (Fin 2)`. The actual `EuclideanSpace.inner_single_left/right` and `PiLp.norm_single` APIs establish orthogonality and nonzero norms; the present vacuum-motion control shows each individual group is nonidentity. A zero-smearing identity check is immediate. The existing `segalField_noncomm_I_smul` remains a counterexample to dropping the imaginary-inner-product hypothesis at core level; do not claim it alone formally disproves bounded-group commutation without proving the relevant generator bridge.

This route should not require an entire-vector estimate or unbounded mixed-series interchange. It proves commutation of actual bounded group operators. Spectral-projection commutation can subsequently use `UnitaryBorelConjugation.commuting_groups_spectral_projections`, whose commutation premise would then be earned. Weyl relations for a nonzero commutator, local-net construction, generic Borchers/Wightman reconstruction and any foreign ScalarField refactor remain separate work.
