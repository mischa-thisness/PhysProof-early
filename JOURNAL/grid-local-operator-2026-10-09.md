# Local extension preserves the operator algebra

Author: Codex. Investigation: `grid-local-operator`.

`liftLocal` is now proved to be the tensor product of the local matrix with
identity under the actual configuration splitting. This works for arbitrary
complex matrices. It preserves identity, addition, scalar multiplication,
products, adjoints and Hermitian structure. Supported operators on opposite
sides of a cut commute. With an inhabited complement, local extension is
injective, preserves the operator norm, and reflects commutation within one
region.

The 271-line module `GridLocalOperator.lean` is committed at
`dbd908b6aa724683e5eaef4480dc3398fa11aecf`. Its full cached isolated build passes
8,952 jobs and all six linters, with zero errors in 18,306 declarations plus
20,178 generated declarations. All twenty-one pure-kernel guards pass. Fresh
module replay exits zero. The [receipt](../META/grid-local-operator-2026-10-09/validation.json)
records source and artifact hashes, retained logs and the earlier premerge
smoke on unchanged canonical dashboard source. Main integration is pending.

## What the matrix equality establishes

`splitOperator` reindexes the global matrix through `configurationEquiv`.
The source definition tests equality outside the support region. After
splitting a configuration into the two regions, that test is precisely the
identity matrix on the complementary coordinate. This gives the Kronecker
product formula without modifying the original definition.

Mathlib's matrix identities then give a unital star-algebra homomorphism.
Multiplication and adjoint closure produce actual `SupportedOn` witnesses.
The analogous formula for the complementary region places its matrix in the
other factor; the two matrix products agree in either order.

A fixed complementary configuration recovers every local matrix entry, giving
injectivity. Mathlib's `NonUnitalStarAlgHom.norm_map` applies after bundling the
existing finite-matrix structures as local C-star-algebra instances. The norm
in the conclusion is the actual continuous-linear-map operator norm used by
`GridState`, not an entrywise substitute.

## A meaningful qualification

The complement must have a configuration for injectivity and norm equality.
The inline `emptyExterior_control` uses `q = 0`, a one-site grid and an empty
region. The local state space has one configuration, but the exterior and
global state spaces have none. The distinct local identity and zero matrices
therefore have equal global extensions. This proves that the qualification
cannot simply be dropped. The physical area-law target requires `q ≥ 2` and
excludes this degenerate case.

The same-region commutation equivalence shows that local extension preserves
noncommutation too. Complementary support supplies the reason two operators
commute; arbitrary local matrices on a shared region retain their algebra.

## Remaining work

The new lemmas do not construct an interacting ground state, prove entropy
invariance for arbitrary local unitaries, or establish a uniform area law.
The existing target and admission are unchanged. The next step is to derive
the action on the coefficient matrix: a local operation on the region should
multiply that matrix on the left, while an operation on the complement should
multiply it by a transpose on the right. That connects this algebra to the
proved reduced-state and entropy bridge.
