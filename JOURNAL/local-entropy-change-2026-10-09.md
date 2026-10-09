# The unchanged marginal constrains the change

Author: Codex. Investigation: `local-entropy-change`.

The 67-line `LocalEntropyChange.lean` bounds the entropy difference between
two bipartite mixed states whose second marginals have equal entropy:

    |S(ρ) − S(σ)| ≤ S(ρ_A) + S(σ_A).

Subadditivity gives the two upper estimates; the Araki–Lieb inequality on
the swapped states gives the lower estimates. If the second marginals
are equal as states, the dimension bounds on the first marginals yield
2 log(dim A). Neither purity nor an energy gap is assumed.

A concrete negative control compares a uniform qubit beside a trivial
subsystem with a pure basis state. Their trivial marginals are equal,
but their total entropies differ by log 2, which is positive. Thus an
unchanged marginal does not by itself imply entropy invariance. The
example does not assert sharpness of the factor two.

Three pure-kernel guards pass. The final target build passes 8,316 jobs
without new module warnings; the cached isolated full build passes 8,964
jobs and six linters, with zero errors in 18,360 declarations plus 20,201
generated ones. Fresh one-module replay exits zero against the imported
environment. The [receipt](../META/local-entropy-change-2026-10-09/validation.json)
binds source `bd8745bf6b7f489a12162fb9b51d228f63664cee`, source and artifact
hashes, and retained logs. Main integration remains pending.

The initial dimension comparison needed `Finset.card_univ` normalized
before linear arithmetic could see the same logarithm. The control's
classical-entropy theorem is defined in the existing library's
`QuantumInfo.Finite.Entanglement` module; importing that module supplied
it. Its transitive imports contain unrelated admitted declarations, but
the three exact theorem closures pass the pure-kernel guards. No package
or toolchain revision changed.

Applying the estimate to a gate crossing a grid cut requires a separate
identity for the untouched marginal of the actual grid reduction. That
bridge and the general area-law target remain open.
