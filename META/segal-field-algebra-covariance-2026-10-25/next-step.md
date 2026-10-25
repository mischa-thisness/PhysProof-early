# Read-only successor audit: actual vacuum net witness

This is a proposal only. No new leaf, claim or implementation has begun. The completed covariance result supplies the missing action on the actual generated local algebras.

## Bounded next construction

A separately reviewed `FreeScalarHaagKastlerWitness.lean` could package the existing concrete algebra family and actual vacuum state into the **current stored fields** of `LocalAlgebraNet` and `HKTheory`. This would be a concrete free-field witness, not a proof of generic `borchers_wightman_hk_net`. The exact base should be the reviewed fixed covariance submission.

Use the actual local algebra for the Euclidean conversion of each Minkowski region. Use the actual full-spacetime generated algebra as the global algebra, rather than silently replacing every local algebra by all bounded operators. The closedness instance gives the C-star structures. Mathlib's `StarSubalgebra.inclusion`, its injectivity theorem, and `subtype_comp_inclusion` provide the actual inclusions and embeddings from earned isotony. The existing locality theorem supplies elementwise commutation; reverse the order of the causal-complement predicate using the explicit symmetry of the squared Lorentz difference.

The new covariance theorem gives invariance of the full-spacetime algebra and restriction of the actual unitary conjugation to that algebra. Earn the action's identity and composition laws from the explicit public Poincare group laws, even though the current `HKTheory` does not store those laws as fields. Prove compatibility with the original `poincareActOnRegion` by the actual Euclidean/Minkowski conversion, not by substituting a different region action.

`vacuumFunctional` in `HaagKastler.lean` is already the continuous linear functional `A ↦ inner Ω (A Ω)`. Restrict it to the actual generated global algebra using its continuous inclusion. Positivity is the exact identity `ω(A* A) = inner (A Ω) (A Ω)`; normalization uses the actual vacuum norm one. Vacuum invariance follows from the earned second-quantization vacuum identity and unitary inner-product preservation. The existing invariance helper is parameterized by an arbitrary WightmanTheory, so the direct proof from this explicit representation is preferable to introducing a private-representation bridge.

The resulting stored `spectralCondition` field follows from this actual vacuum invariance, but **must remain explicitly labelled as the structure's current weaker time-invariance field**, not a proof of positive energy. Preserve and expose the actual nonscalar global-algebra member. A nonzero off-diagonal vacuum coefficient in that algebra is a useful control beyond merely inhabiting the HK structure.

## Remaining physical and original-statement obligations

The actual generic axiom returns bare HK data without an input-field generation tie, and its separate gap-transfer axiom refers to that opaque chosen witness. The proposed concrete witness does not discharge either original statement and must not be substituted for arbitrary Wightman reconstruction.

The existing `LocalAlgebraNet` has no inductive-limit universal property, and `HKTheory` stores no full joint spectrum condition. Do not infer either property from successful structure construction. The actual global choice above is the full-region generated algebra; equality with a norm closure of the union over bounded regions would be a further theorem. Complete positive-energy/GNS identification, local cyclicity, bounded-region nontriviality and exponential clustering remain distinct analytic work. The historical ScalarField representation and its remaining axiom stay protected, with no new equality claim.

This route appears bounded from the inspected definitions and public APIs. These proposed packaging declarations have not been elaborated. Review the complete stored fields and the intended scientific label before approving the new leaf.
