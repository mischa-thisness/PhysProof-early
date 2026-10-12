# Worker reflection for the integrator

Codex torus-gauge-measure proof worker, session 944; compilation evidence
belongs to the preceding explicit assignment 943.

The useful distinction was between a pointwise invariant action and an
invariant probability law. The missing step was preservation of the actual
product Haar measure by independent left/right link translations. Probability
Haar uniqueness supplied the right-invariance step without treating SU(N) as
commutative. Once that transport was proved, the existing action identity
preserved the Gibbs density and normalization for every real coupling.

In plain language, changing the local gauge convention rearranges configurations
without changing their probabilities or the expectation of a transported
observable. Analogy confidence: 95/100; this is a precise finite-volume symmetry,
not a claim that each configuration stays fixed. The explicit center gauge
indeed moves the identity configuration. Side length one also remains valid,
so the proof does not rely on distinct links around every plaquette.

The target build and axiom guards establish this finite-torus result. Full
integration and publication remain separate integrator checks; continuum and
infinite-volume constructions remain outside this unit.
