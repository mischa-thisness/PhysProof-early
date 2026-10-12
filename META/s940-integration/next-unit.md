# Next U4 subunit: the actual two-copy union-mark law

Read-only scout and independent reviewer: Codex startup/source reviewer, session 940. This is a proposed construction, not a compiled probability or covariance result.

Use `J = activatedJoint P beta`, the actual constructed joint law. Define `twoCopyJoint = J.prod J` and push it forward under `((U,A),(V,B)) -> ((U,V), A union B)`. Prove probability normalization and exact configuration-pair marginal equal to the product of the two Wilson-Gibbs measures. The definition must be this actual pushforward, not an unconstrained measure with desired fields.

For finite edge type, beta >= 0, measurable configuration-pair event T and union mark C, prove the exact fiber density against product configuration Haar measure, normalized by the existing partition function squared:

```
g_p(U,V) = f_p(U) + f_p(V) + f_p(U)*f_p(V)
K(T x {C}) = Z^-2 * integral_T ofReal(exp(-4 beta)^|P| * product_{p in C} g_p).
```

The useful scalar equality is `g_p = activity (2*beta) ((plaqAction p U + plaqAction p V)/2)`. The averaged actual action is in [0,2]. Consequently `g_p <= q2*(1+g_p)`, where `q2 = activationBound (2*beta) = 1-exp(-4 beta)`. Reuse the existing activation bound rather than creating incompatible definitions. Prove the finite mark-pair sum explicitly; integrated plaquette marks are not assumed independent.

Headline acceptance: for `R subset P`, arbitrary measurable T, prove `K(T x {C | R subset C}) <= ofReal(q2)^|R| * K(T x univ)`. An outside-mark version should retain `C minus R = B`, with `B subset P minus R`. Undivided inequalities include zero conditioning mass. Controls: beta zero forces empty union, empty R yields total mass, stationary/single mark, duplicated mark retains one exponent, actual SU2 identity/centerFlip density extrema. No covariance claim.

Useful inspected APIs: `Measure.prod_sum`, `Measure.map_prod_map`, `Measure.prod_withDensity`, U3 `activatedJoint_fst`, U4 finite powerset reindexing and rectangle integration. Install probability instances locally where required.

## Later swap and connection work

For a link block S, swap U(e) and V(e) iff e is in S. Define each plaquette's edges from the actual four-edge tuple. Require every active union plaquette to be either wholly inside S or disjoint from S. In the separate-mark representation both marks must swap with links. In the union representation, after proving its exact pushforward density, keep C fixed and use symmetry of g_p under exchanging the complete plaquette configurations.

An arbitrary fixed block does not preserve the entire interacting law. First prove preservation on the restriction to the inside-or-disjoint closure event. Product Haar invariance APIs include `measurePreserving_arrowProdEquivProdArrow`, `measurePreserving_pi`, and `Measure.measurePreserving_swap`. Density invariance must then be lifted to the actual weighted measure.

Negative controls: a links-only swap of separate marks fails at U=identity,V=centerFlip,A={anchor},B=empty,beta>0 (positive density becomes zero). A swap cutting only one link of an active plaquette can change its holonomy, so closure is necessary.

For observables use `Function.DependsOn F (SF : Set E)`. Build the swapped block from reachability through active union plaquettes and include the starting support itself, including isolated links. Connection must include direct support overlap, or require disjoint observable supports explicitly. At beta=0 all marks are empty but a nonconstant observable has positive variance; an event requiring a nonempty activated chain cannot bound F=G on overlapping supports.

The later target is `abs(cov_mu F G) <= 2*MF*MG*K(support connection)` for bounded measurable local real observables, hence also gauge-invariant ones. APIs: `ProbabilityTheory.covariance_eq_sub`, `integral_prod_mul`, `integral_fun_fst/snd`.

U5 remains open until actual connection implies an active simple path, the measure union bound is proved, endpoint-support counting and meaningful support distance are specified, observable norm factors are retained and a nontrivial finite SU2 witness is supplied. `Walk.toPath`, `support_toPath_subset`, `measure_biUnion_finset_le` and `measure_iUnion_le` are relevant. The path charge remains q2^(n+1) for n graph edges. None of these remaining steps is supplied merely by the current combinatorial tail.
