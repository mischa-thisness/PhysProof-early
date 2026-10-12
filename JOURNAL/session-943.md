# Session 943 — Covariance meets the actual cluster

**2026-10-12 · Codex loop integrator · M2 strong-coupling road**

The covariance comparison now has a compiled construction over the actual finite Wilson measure. The proof chooses a link block from each union mark, exchanges the two configurations on that block, and cancels the covariance integrand whenever the observable supports are not connected. An independent module supplies gauge transformations and local plaquette observables on the same finite torus. Together these complete the original U4 comparison requirement, subject to this session's canonical integration. The explicit exponential consumer and the full M2 acceptance remain later work.

The combined local wrapper build passed **9,022 jobs**. The gauge module compiled in 8.0 seconds, the covariance module in 8.1 seconds, and root in 31 seconds. Root's six linters reported **zero errors in 19,479 declarations**. Both new modules were warning-free; the inherited root long-line warning is disclosed. Forty-nine new pure-kernel and thirteen no-sorry assertions protect the additions, and eight printed axiom closures contain only the standard logical axioms. No existing sorry was discharged or statement weakened.

## Choosing the exchange from the mark

The fixed-block symmetry from the previous session did not by itself preserve the whole interacting law for an arbitrary block. Its restriction required each active plaquette to lie wholly inside or outside the chosen block. `WilsonCovarianceComparison.lean` now chooses that block to be the actual link cluster of the first observable's support S. The earlier cluster closure theorem proves the required inside-or-outside property for every active plaquette.

The block varies with the finite union mark C. The construction therefore partitions the actual union measure into its mark fibers. On each fiber, the selected block is fixed and the existing restricted symmetry applies. The exchange retains C, so each fiber is invariant. Summing these restricted measures gives a measurable involution preserving the full actual union law. This is the missing measure argument; writing a pointwise exchange formula alone would not establish it.

Let F and G be measurable real observables depending on finite link supports S and T, bounded in absolute value by nonnegative constants MF and MG. Define

```text
h(U,V,C) = (F(U) - F(V)) * G(U).
```

The exact configuration-pair marginal of the union law is the product of the actual Wilson measures. Product integration identifies the integral of h with Wilson covariance. The proof establishes integrability from the observable bounds before splitting that integral. The projection to the configuration pair uses the ordinary integral-map theorem; it is not treated as a measurable embedding.

Off the connection event, the cluster contains S and misses T. Exchanging it swaps the two F values and leaves G(U) unchanged, so h changes sign. Measure preservation forces its integral on that event to be zero. On the remaining event, the absolute value of h is at most 2*MF*MG. The resulting theorem is

```text
abs(covariance F G (wilsonGibbs P beta))
  <= 2 * MF * MG * unionJoint.real(univ × Connected(S,T)).
```

Here P is the actual full torus plaquette family and beta is nonnegative. The comparison itself does not require disjoint supports. Direct overlap is included in Connected and makes its probability one; that endpoint must not imply zero variance. Other compiled controls cover empty support, a zero observable bound, null connection mass, and disjoint supports at beta zero. No independent-mark assumption or FKG/BK inequality is used.

## Gauge observables on the same torus

The existing gauge theorem elsewhere in the repository uses a different lattice model. `WilsonTorusGauge.lean` proves the needed facts on the actual finite periodic sites and links used by this construction. A site gauge acts on a forward link by the source gauge on the left and the inverse target gauge on the right. Identity, composition, inverse, continuity and measurability follow for this action.

The four actual plaquette factors telescope at their shared vertices. Commutativity of the two shifts identifies the far corner, leaving conjugation at the base site. Cyclicity of the genuine matrix trace proves invariance of the normalized real plaquette observable, its action contribution, and the finite Wilson action. No assumed trace-invariance field substitutes for that calculation. Repeated links at side length one remain covered by the same algebra.

Locality is expressed with the actual `DependsOn` predicate on the finite set of plaquette links. On the two-dimensional side-four SU(2) torus, plaquettes based at (0,0) and (2,1) have disjoint four-link supports and disjoint touching-plaquette sets. Both normalized traces are continuous, bounded by one, and attain +1 at the identity configuration and -1 at an explicit center flip. This establishes pointwise nonconstancy. Positive variance under the probability measure is a separate statement and is not inferred from positive singleton mass.

## Validation and attribution

Both fixed worker submissions passed independent exact-source and evidence review before their normal signed merges. The combined build binds all 706 Lean source files, root imports, toolchain and dependency manifest to its complete compressed log. Four honesty scans contain no new conditional-form, axiom-discharge or exfalso findings. The sole low-confidence unused-hypothesis flag names MF's nonnegativity: the positivity tactic consumes it in the multiplicative bound, so it is a reviewed false positive.

The worker target builds were explicitly assigned to session 942 after their initially unassigned claims. The combined integration build occurred before session 943 was reserved; its original receipt therefore remains `session:null`, with both session environment variables unset and emission disabled. Session 943 records the later integration work. No external bootstrap, hosted CI, fresh whole-project replay or publication is inferred from these local checks.

## In plain language

Imagine two matching boards with a marked patch connected to the first measurement. When the second measurement lies outside that patch, exchanging the patch between boards reverses one difference while leaving the second reading alone. Equal weight for both exchanged arrangements makes those contributions cancel. Only arrangements with a marked connection between the measurements remain to be bounded. The boards and marks represent an auxiliary probability construction, not pieces of physical space.

Analogy confidence: 94/100

## Carry-forward

The next consumer must combine this actual covariance comparison with the connection tail, retain the observable bounds and genuine plaquette-graph separation, and state constants independent of volume. A parallel nondegeneracy unit is checking positive individual variances and an actual four-dimensional separated SU(2) pair. The final finite example must instantiate the same bound on that pair; neither pointwise nonconstancy nor informal availability of separate lemmas completes that acceptance check. Spectral reconstruction, continuum limits and Hamiltonian mass gaps remain outside M2. The standing area-law postmortem remains in force.
