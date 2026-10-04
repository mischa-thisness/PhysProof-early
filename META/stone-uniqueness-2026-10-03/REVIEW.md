# Independent review — session 913

Baseline: `b5dbc9c23c8b53fa79feb27f6eb27381fcb09473`.
Reviewed the worker's `StonesTheorem.lean` diff and canonical `PhysProof.lean`
guards before integration. No semantic or trust-boundary defect found.

- The derivative has sign `+i` for the repository's `U(t) = exp(itA)` convention.
- Generator equality transports both domain membership and dependent values.
- The first inner-product slot conjugates `i` to `-i`; symmetry cancels the
  remaining pairings, making the cross-inner product constant.
- Norm preservation yields equality on the common generator domain, and a
  closed equalizer with density extends equality to all vectors.
- There is no total-domain assumption, self-adjointness premise, Stone axiom,
  or circular equality premise in the uniqueness theorem.
- Scalar phase groups give genuine nontrivial controls: full domains, a
  nonzero generator, and equal domains with distinct groups.
- The remaining-work prose keeps the full bijection axiom and the spectral
  exponential construction/generator identification open.
- Six module guards match six root guards. Guard generation inserts into the
  block and preserves these hand-authored guards.

Minor wording correction requested: the unit-speed phase group's **generator**
sends `1` to `1`; the evolution itself does not fix `1` for all times.

The core/control probe compiled. The printed uniqueness closure is exactly
`[propext, Classical.choice, Quot.sound]`. Source-module and final root build
results are recorded separately and are required before completion.
