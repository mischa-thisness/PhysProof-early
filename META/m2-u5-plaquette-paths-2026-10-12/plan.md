# M2 U5 combinatorial subunit

Author: Codex plaquette-path proof worker.
Investigation: `m2-u5-plaquette-paths-2026-10-12`.
Initial session: unassigned; global lifecycle and publication belong to the parent integrator.

The reviewed dependency base is `0588314e7f16b6ea5715821c46eae2223cd4c31b`, the session-939 integration of the actual activated Wilson law. This task uses its U2 periodic plaquette graph and proved degree bound, independently of the concurrent U4 domination module. Existing statements and definitions remain unchanged.

## Intended statements

Count Mathlib walks of fixed length on `plaqGraph d L`, summed over endpoints. Derive the bound `D^n` by splitting the first step over the actual neighbor subtype, then instantiate `D = 4*(2*(d-1)-1)` from the proved graph bound. Count simple paths using `Walk.IsPath`; prove their distinct support has cardinality `n+1`, including after mapping vertices to actual plaquette tuples.

For nonnegative real weight `q` and `D*q < 1`, establish summability before bounding the simple-path tail by `q*(D*q)^m/(1-D*q)`. The exponent `n+1` charges distinct plaquettes along a simple path. Repeated walks provide only a counting upper bound, not independent activation factors.

The doubled scalar `q2 = 1-exp(-4*beta)` satisfies `q2 <= 4*beta`. In four dimensions the proved degree is at most 20, so `0 <= beta < 1/80` supplies the geometric smallness condition. This scalar specialization does not prove that the duplicated activated law is dominated by this weight.

## Statement checks and controls

- Length zero contains one vertex and has weight `q`.
- Zero weight annihilates every path weight.
- A finite graph has no simple path of length at least its vertex count; the corresponding tail is empty.
- A backtrack repeats the starting vertex and fails `IsPath`.
- The periodic 2-D side-three lattice gives a nonempty nine-plaquette control, and the 4-D interval has a concrete interior parameter `beta = 1/160`.
- No conditional connection, covariance, continuum or mass-gap statement is assumed or claimed. Completing this combinatorial subunit does not complete U5 or M2.

## Mathlib source search

`SimpleGraph/Walk/Counting.lean` supplies `finsetWalkLength`, its membership characterization, and the fixed-length path subtype. `SimpleGraph/Paths.lean` supplies `IsPath.support_nodup` and `IsPath.length_lt`. The bound is built from `Finset.card_biUnion_le` and the existing actual degree. The weighted series uses `Summable.of_nonneg_of_le`, `Summable.tsum_le_tsum`, and `summable_geometric_of_lt_one`; summability is a proof obligation, never inferred from a totalized `tsum` alone.

In plain language: count all routes as an upper bound on routes that never revisit a tile, then charge once for each tile on the latter routes. The geometric estimate sums these route weights; the work connecting them to correlations remains separate. Analogy confidence: 95/100.

Status at source preparation: no compiler has run; the parent owns the heavy-job schedule and will clear cache setup and targeted compilation separately.
