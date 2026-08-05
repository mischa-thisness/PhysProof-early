/- @dashboard
id: gauge_quotient
label: Gauge Quotient Space
phase: 2
difficulty: hard
blocks:
blockedBy: gauge_transform
desc: Configuration space A/G as quotient of connections by gauge transformations.
relevance: The physical configuration space of Yang-Mills theory is A/G — connections
  modulo gauge transformations. Observables defined on this quotient are gauge-invariant
  by construction. This file lifts the gauge equivalence relation from GaugeTransformation.lean
  into a Lean Quotient type, enabling type-safe gauge-invariant definitions.
links:
  - Mitter & Viallet 1981: On the bundle of connections and the gauge orbit manifold in Yang-Mills theory | https://doi.org/10.1007/BF01209307 | paper
  - Singer 1978: Some remarks on the Gribov ambiguity | https://doi.org/10.1007/BF01609119 | paper
  - Rudolph-Schmidt-Volobuev 2002: On a certain stratification of the gauge orbit space | https://arxiv.org/abs/math-ph/0104026 | paper
ref: Singer 1978, Some remarks on the Gribov ambiguity (Comm. Math. Phys. 60(1) 7-12); Kobayashi & Nomizu, Vol. I, Ch. II
---
# Gauge Quotient Space

This module constructs the true physical configuration space of Yang-Mills theory
as a quotient type `A / G` (connections modulo gauge transformations).

## Main definitions

- `GaugeQuotientSpace` : the quotient `ConnectionForm / GaugeEquivalent`
- `gaugeSetoid` : the gauge equivalence as a `Setoid`

## Physics context

Any physical observable (Hamiltonian, Wilson loops, etc.) defined on `GaugeQuotientSpace`
is automatically gauge-invariant — the Lean type system enforces this. An observable
that accidentally depends on the gauge choice simply won't typecheck as a function
on the quotient.

## Design decisions

This file builds on the existing gauge infrastructure in `GaugeTransformation.lean`,
which already defines `GaugeEquivalent`, `GaugeOrbit`, and proves the equivalence
relation properties (`gaugeEquivalent_equiv`). We use `Quotient` to construct the
type-theoretic quotient.

-- FUTURE WORK: The quotient type is well-defined but downstream usage (lifting
-- the Yang-Mills action to the quotient, showing the quotient is a smooth manifold)
-- requires significant work on infinite-dimensional manifold theory.
-- DIFFICULTY: Very hard (the moduli space A/G has singularities at reducible connections)
-- REFERENCE: Donaldson & Kronheimer, "The Geometry of 4-Manifolds", Ch. 4
-/

/- NARRATIVE
The gauge quotient space A/G is the true physical configuration space of Yang-Mills
theory -- the space of connections modulo gauge transformations. Two connections
related by a gauge transformation describe identical physics, so physical observables
must be functions on A/G, not on the space of connections A itself. This file
constructs A/G as a Lean Quotient type using the gauge equivalence relation from
GaugeTransformation.lean. The type-theoretic quotient enforces gauge invariance at
the type level: any function defined on GaugeQuotientSpace is automatically gauge-
invariant, and a function that accidentally depends on gauge choice will fail to
typecheck. The moduli space A/G has rich geometric structure (singularities at
reducible connections, Donaldson invariants) but this file focuses on the algebraic
quotient construction.
-/

/- PLAIN
Imagine a filing system where, instead of keeping every handwritten copy of a memo, you staple together all the copies that say the same thing in different handwriting and file the whole bundle as one folder; from then on every rule you write can only point at the folder, never at an individual copy. This file builds that filing system for physics: it collapses all the field descriptions that mean the same thing (related by a **gauge transformation**) into single folders, so any observable you later define can only see the folder and can never accidentally depend on which copy you happened to grab.
confidence: 80
breaks: The folder image shows only the algebraic collapse into equivalence classes; it hides what 'same description' means physically (a gauge transformation) and the hard, singular, infinite-dimensional moduli geometry the file leaves as future work (amber mark).
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <ellipse cx="22" cy="30" rx="15" ry="12" stroke="var(--text2)"/>
  <circle cx="15" cy="25" r="2" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="27" cy="23" r="2" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="20" cy="37" r="2" fill="var(--text2)" stroke="var(--text2)"/>
  <path d="M15 25 Q21 19 27 23" stroke="var(--text2)"/>
  <path d="M27 23 Q30 32 20 37" stroke="var(--text2)"/>
  <path d="M20 37 Q12 31 15 25" stroke="var(--text2)"/>
  <polygon points="10,38 13,41 10,44 7,41" stroke="var(--amber)"/>
  <line x1="38" y1="31" x2="47" y2="41" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="43,40 48,42 46,37" stroke="var(--green)"/>
  <circle cx="53" cy="45" r="5" fill="var(--green)" stroke="var(--green)"/>
  <rect x="60" y="13" width="15" height="11" rx="1.5" stroke="var(--text2)"/>
  <line x1="62" y1="24" x2="56" y2="41" stroke="var(--green)"/>
  <polyline points="56,36 56,41 61,40" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
PAPER: Donaldson & Kronheimer, The Geometry of 4-Manifolds, Ch. 4
  url: https://doi.org/10.1093/oso/9780198535539.001.0001
  doi: 10.1093/oso/9780198535539.001.0001
  cited_by: 1800
  "Moduli space of anti-self-dual connections, singularities at reducible connections"

PAPER: Atiyah & Singer, "The Index of Elliptic Operators IV", Ann. Math. 93 (1971)
  url: https://doi.org/10.2307/1970756
  doi: 10.2307/1970756
  cited_by: 1200
  "Index theory for gauge-theoretic moduli spaces"

PAPER: Freed & Uhlenbeck, Instantons and Four-Manifolds, Springer 1991
  url: https://doi.org/10.1007/978-1-4613-9703-8
  doi: 10.1007/978-1-4613-9703-8
  cited_by: 800
  "Rigorous construction of the moduli space A/G for Yang-Mills instantons"
-/

import PhysProof.Geometry.FiberBundle.GaugeTransformation

set_option autoImplicit false
set_option relaxedAutoImplicit false

namespace PhysProof

variable {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
variable {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
variable {PB : PrincipalBundle G P M}

/-- The gauge equivalence as a `Setoid` on connections.

This wraps the `GaugeEquivalent` relation from `GaugeTransformation.lean` as a
`Setoid`, enabling Lean's `Quotient` type. The equivalence properties (reflexivity,
symmetry, transitivity) are proved in `gaugeEquivalent_equiv`. -/
noncomputable def gaugeSetoid (PB : PrincipalBundle G P M) :
    Setoid (ConnectionForm G P M PB) :=
  ⟨GaugeEquivalent, gaugeEquivalent_equiv⟩

/-- The gauge quotient space: connections modulo gauge transformations.

This is the true physical configuration space `A/G` of Yang-Mills theory.
Any function `GaugeQuotientSpace → X` is automatically gauge-invariant
by the universal property of quotient types. -/
noncomputable def GaugeQuotientSpace (PB : PrincipalBundle G P M) :=
  @Quotient (ConnectionForm G P M PB) (gaugeSetoid PB)

-- Smoke tests (CLAUDE.md principle 6): pin the two def signatures.
#check (gaugeSetoid PB : Setoid (ConnectionForm G P M PB))
#check (GaugeQuotientSpace PB : Type _)
#check (Quotient.mk (gaugeSetoid PB) : ConnectionForm G P M PB → GaugeQuotientSpace PB)

end PhysProof
