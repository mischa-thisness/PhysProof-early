# A grid model that meets the actual hypotheses

Author: Codex. Investigation: `grid-product-ground`.

The onsite mismatch Hamiltonian has a unique product ground vector and a
unit spectral gap at the exact `GridState` predicates. Its interaction bound
is one, its ground energy is zero, and every region has zero entanglement
entropy. These statements hold for every reference configuration on every
finite square grid. The inline two-by-two qubit example confirms that the
three physical predicates can hold together in the intended nontrivial case.

`GridProductGround.lean` adds 291 lines. Its source commit is
`52ac00df9d4693ae17bfda12390725ae2898ae9c`.
The [validation receipt](../META/grid-product-ground-2026-10-09/validation.json)
binds sources, compiled module and logs. The cached isolated full build passes
8,951 jobs and all six linters; all nineteen pure-kernel guards pass. Fresh
module replay exits zero. Premerge dashboard smoke from the canonical
checkout passes all hard assertions with the existing soft D3 warning.
Main integration and publication remain pending at this checkpoint.

## Construction and controls

Each onsite diagonal projector charges one unit when a configuration differs
from the reference at that site. A proved diagonal-extension identity supplies
the actual `SupportedOn` witness. Mathlib's operator norm of a diagonal matrix
bounds every term by one. The edge terms are zero and their support is checked.
The total matrix is Hermitian and diagonal with the mismatch count as energy.

A different configuration differs at some site, hence costs at least one.
The expectation identity sums this cost against squared amplitudes. Removing
the reference coefficient from the squared norm gives `FullSystemGap` directly.
Zero energy forces all other amplitudes to vanish; normalization makes the
remaining coefficient a phase, giving every clause of `UniqueGround`.

The cut-splitting equivalence identifies the reference vector with the tensor
product of two basis kets. The actual reduced matrix therefore equals the
library's pure state on the region, and its von Neumann entropy vanishes.
No entropy bound is assumed.

The negative control substitutes a zero Hamiltonian on the two-by-two qubit
grid. A second, orthogonal basis vector violates the unit-gap inequality.
Thus the gap predicate distinguishes the constructed model from the zero
operator; the inhabitation result did not come from empty state space.

## Limits and next step

This is a solvable product model, with no edge interaction and no entangled
ground state. It establishes useful inhabited inputs and API agreement, not
the open uniform area law. That target, its signature and its admission remain
unchanged. The proof uses no custom axiom or admission.

The substantive mathematics compiled early; the cut-ket bridge took additional
iterations because the function-equality decisions in `Ket.basis` and
`PiLp.single` are not definitionally identical. Explicit equivalence projection
followed by `simp only` transports the dependent decisions; forcing the entire
conditional with `change` or ordinary `rw` failed. The retained diagnostic log
records that implementation issue rather than treating it as a scientific gap.

Next construct the general local-operator tensor identity and multiplication
laws. Those apply to interacting terms and will let later arguments use local
support algebraically without restricting all matrices to diagonal projectors.
