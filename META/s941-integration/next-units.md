# Next M2 units after the actual union law

Session 941, Codex loop integrator. These are accepted next-unit specifications from independent read-only review, not new compiled results. Both workspaces begin source preparation unassigned and wait for an explicit later session and compiler slot.

## Actual restricted block-swap law

The new `WilsonActivatedSwap.lean` should use the fixed two-copy worker tip `7c5cf13f25ccf96212a595ebcea113bc3964a057`. Define coordinatewise exchange of U(e) and V(e) on a finite link block B, retain the union mark C, and prove involution, measurability and product configuration-Haar preservation. For every active tuple p in C require that all its actual links lie inside B or all lie outside B. Prove each actual plaquette action is exchanged or unchanged accordingly, and hence the exact union density is invariant. Lift this to the actual measure `unionJoint` restricted to that closure event. An arbitrary block need not preserve the unrestricted interacting law.

Useful inspected APIs are `measurePreserving_arrowProdEquivProdArrow`, `measurePreserving_pi`, and per-edge `measurePreserving_swap`/identity. The closure event is unchanged because C is fixed. The exact rectangle/fiber law from the previous unit supplies the density; it must not be replaced by a chosen surrogate measure.

Controls: empty and whole block, empty mark/family, beta zero, and actual SU(2) closed-block examples. Cutting one active plaquette must remain a negative control. The proposed pair of different single-link center flips has action pair (2,2); swapping one selected link produces (0,0), changing the active density from zero to a positive number for beta positive. This is a pointwise density comparison, not a singleton-probability assertion. No covariance result belongs to this unit.

## Actual conditional connection probability

The new `WilsonActivatedConnectionBound.lean` should use reviewed signed merge `5bab42e55b589771a3484391b51afef91f7ee400`, containing both session941 worker submissions. Let kappa be the actual two-copy union law on the existing torus, q = activationBound(2*beta), and D = 4*(2*(d-1)-1). For disjoint finite link supports S,T, a measurable configuration-pair event H, and a natural cutoff m satisfying

```
forall p in touching S, forall r in touching T,
  (m : ENat) <= (plaqGraph d L).edist p r,
```

prove the undivided inequality

```
kappa(H x Connected(S,T))
  <= ofReal(|touching S| * q * (D*q)^m / (1-D*q)) * kappa(H x univ)
```

under beta nonnegative and D*q < 1. Then use the actual incidence bound `|touching S| <= |S|*2*(d-1)` and specialize dimension four with beta < 1/80. The existing path enumeration already sums all endpoints, so no extra |T| factor is required.

First cover connection by active simple-path events from plaquettes touching S. Each path prescribes exactly length+1 distinct tuples; apply the actual `unionJoint_prescribed_links`, retaining H. One finite route enumerates lengths from m up to the vertex-cardinality cutoff and then compares to the established summable tail. An infinite union is also valid if all ENNReal conversions explicitly supply summability. `Walk.edist_le`, `ENat.coe_le_coe`, `measure_biUnion_finset_le`, and `ENNReal.ofReal_tsum_of_nonneg` are inspected APIs.

Do not use natural graph `dist`: it assigns zero to disconnected vertices. Controls must cover empty support, beta-zero disjoint supports, direct overlap giving the full H mass, one-plaquette stationary paths charging one mark, unreachable endpoints, cutoff beyond possible simple-path length, and zero-mass H. Concrete positive-separation graph instances are useful but must be compiled before they become evidence.

## Later acceptance boundary

These two units can be proved independently. Afterwards the cluster-dependent swap still has to connect the actual Wilson covariance to the connection event for bounded measurable local observables, with support and norm hypotheses explicit. The M2 endpoint also needs a nontrivial finite SU(2) observable instance and constants uniform in the declared volume family. No spectral reconstruction, continuum limit or mass gap follows from the current units alone.
