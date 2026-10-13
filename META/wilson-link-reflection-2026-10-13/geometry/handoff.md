# Link-reflection geometry handoff

Session 954, worker Codex link geometry worker. The reviewed source preserves the existing `rectangleLoop`, `loopObservable`, and `wilsonW` definitions. No root imports changed.

The map core is commit `d1ec5e609849e607269d26f60ef15bdcdf3dc1f0`. The final geometry consumes reviewed Haar commit `fa4344067bedbed1a4e6099c6595cf54c842f39b` by fast-forward. The exact source fingerprints, build command, guards, review and scope are in `validation.json`; the successful full wrapper output is retained losslessly in `rectangle-build.log.gz`.

## Interface

Namespace `PhysProof.WilsonLinkRectangle` exposes `connector_pair_holonomy`, `connector_pair_observable`, `integrable_connector_pair`, `integral_connector_pair_torus`, and exact internal-link locality `stapleHolonomy_eq_of_internal`. The raw geometry is generic in rank, dimension, side and natural extents.

On side four, `extendedStaple x μ ν hμ hx I a` is a group-valued function of `HalfConfig N ν`; `hx` is `x ν = 1`. `continuous_extendedStaple` and `measurable_extendedStaple` hold for all heights. `extendedStaple_pair_observable`, `integrable_extendedStaple_pair` and `integral_extendedStaple_pair` use `a,b ≤ 1` and identify height `a+b+1`, arbitrary tangent width `I`, with the original Wilson observable and full-law expectation. The expectation identity holds for every real coupling.

This module proves geometry, regularity and exact expectation identification. Positivity inequalities and strictness are the coordinator's next assembly, using the separately proved positive kernel. The supplied height-two locality counterexample prevents silently extending the one-half dependence claim.
