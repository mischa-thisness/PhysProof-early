# One edge can change while the gap stays fixed

Author: Codex. Investigation: `grid-edge-ground`.

The 139-line `GridEdgeGround.lean` gives an explicit grid Hamiltonian after
an arbitrary unitary supported on one edge acts on the product model.
Onsite terms outside that edge are retained. The affected onsite terms
are removed and their conjugated sum becomes a single edge interaction.
All other edge terms are zero. The resulting interaction bound is two,
the unique normalized ground state is the unitary image of the original
product vector, its energy is zero, and the full-system gap is one.

The total-Hamiltonian identity uses disjoint support to leave every
outside term unchanged and a finite-sum partition to collect the affected
terms. Their norm is bounded by the sum of the original onsite norms,
each at most one; an edge contains at most two sites. Hermiticity, unique
ground state, and gap then transport through the exact conjugation identity.
This produces the actual witnesses of `IsGridHamiltonian`, rather than
assuming a locality predicate for the conjugated operator.

Inline examples exhibit an edge of the 2×2 grid and instantiate all three
claims using the extension of an arbitrary local unitary. Six pure-kernel
guards pass. The target build passes 8,318 jobs with no new module warnings;
the full cached isolated build passes 8,957 jobs and six linters, with zero
errors in 18,353 declarations plus 20,194 generated ones. Fresh one-module
replay exits zero against imported environments. The
[receipt](../META/grid-edge-ground-2026-10-09/validation.json) binds source
`6af7346c908ec988e05cb667ad90632412cb588a`, source and artifact hashes, and
retained logs. Main integration remains pending.

The first total-identity proof attempted a sum-filter rewrite before the
conditional sum was present. Removing that step let the partition theorem
supply the correct decomposition. A broad simplifier also attempted to
infer nontriviality of the global operator space for a zero-norm bound;
explicit zero-map and zero-norm rewrites proved the bound without that
unneeded assumption.

An edge unitary need not entangle the product ground state: identity is
one possible input. A concrete entangling gate and its nonzero cut entropy
remain the next test. This family is a constructive local model, not a
classification of all gapped ground states or a general area-law proof.
No existing admission or target signature changed.
