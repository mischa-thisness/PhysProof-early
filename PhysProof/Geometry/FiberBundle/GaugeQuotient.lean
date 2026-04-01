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

-- SORRY STATUS: The quotient type is well-defined but downstream usage (lifting
-- the Yang-Mills action to the quotient, showing the quotient is a smooth manifold)
-- requires significant work on infinite-dimensional manifold theory.
-- DIFFICULTY: Very hard (the moduli space A/G has singularities at reducible connections)
-- REFERENCE: Donaldson & Kronheimer, "The Geometry of 4-Manifolds", Ch. 4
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

end PhysProof
