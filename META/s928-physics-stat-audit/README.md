# Physics statistics audit — 2026-10-09

Author: Codex. Investigation: `physics-stats-audit`, assigned session 928.
The audit snapshot uses source revision `8ff58d04ac1a` and the locally measured
478-node curated map. Counts below describe that snapshot, not a permanent floor.

The five old Physics headlines mixed graph mathematics, file compression and an
assumed electricity budget. Several computations were reproducible but their
labels or interpretations promised more than the observations established. The
replacement group is **Structure & resources**. Physics remains in the explanatory
connections where the correspondence is precise.

| Old headline | Finding | Replacement |
| --- | --- | --- |
| λ₂ = 0.017924 | The implementation skipped **every** zero. The graph has 32 components, so the second eigenvalue is exactly zero. | **32 components**, with whole-map λ₂, first-positive mode and largest-component gap explicitly distinguished. |
| 7.991 Sᵥₙ bits | The entropy calculation is valid for the constructed matrix, but it is not decentralization, idea diversity, quantum coherence or proof reliability. `log₂(N)` was an unattainable ceiling. | **254 effective modes**, with entropy, spectrum and the correct rank bound available inside. |
| 694 kJ energy / proof | This assumed 45 W × 3 h × the session index, divided by tracked closures. No electrical meter supported the headline. Proof length was incorrectly treated as an erased-bit count. | **Unmetered**, opening an explicitly hypothetical energy calculator. The Landauer-per-proof floor and ratio are withdrawn. |
| 38 / 478 classical | This means 38 nodes have at least five recorded direct dependents. Five is arbitrary; dependents need not be independent observations or compiler uses. | **38 with 5+ dependents**, with a threshold slider and literal count definition. |
| 657.9 B K / decl | This is an unweighted mean of per-file gzip/declaration ratios, including comments. It is not irreducible information, proof elegance or Kolmogorov complexity. | **3.5× gzip compression**, with source size, scanner limits and both weighting conventions explained. |

## The mathematical correction

For an undirected simple graph, `L = D − A` is positive semidefinite. Its zero
eigenvalue has one copy per connected component; λ₂ is the second eigenvalue
including multiplicity. This map has component sizes `436, 11, 2, 1, …, 1`:
32 components, including 29 isolated vertices, and 989 undirected edges. Its
whole-map λ₂ is zero. Its first positive eigenvalue is approximately 0.017924;
in this snapshot the largest component's λ₂ happens to equal that value.

This is the distinction in [Fiedler's algebraic connectivity
definition](https://dml.cz/handle/10338.dmlcz/101168). It establishes no physical
Yang–Mills mass gap: the finite graph operator has no physical energy units.
The old popup also used a normalized-Laplacian Cheeger formula for this
combinatorial Laplacian. That interpretation has been removed.

For nonempty edge sets, normalizing by `tr(L)` produces a trace-one matrix. Its
von Neumann entropy is 7.991 bits here. The rank is `478 − 32 = 446`, so the
rank-based entropy bound is `log₂(446) ≈ 8.801` bits. The entropy-equivalent
number of uniform modes is `2^S ≈ 254.37`. See the primary treatment by
[Braunstein, Ghosh and Severini](https://arxiv.org/abs/quant-ph/0406165).
This is a mathematical density matrix, without a claim that the repository is
a physical quantum system. An edgeless graph cannot be normalized this way.

The report includes exact six-node examples. Two disconnected triangles have
2 bits of entropy. Connecting them with one bridge gives λ₂ ≈ 0.438447.
The six-node star and ring both have λ₂ = 1, while deleting the star's hub
creates five isolates and deleting any one ring vertex leaves a connected path.
These counterexamples prevent an appealing scalar from standing in for a
different structural property.

Degree does not identify articulation points. Direct deletion-and-traversal
finds 56 cut vertices in the audit map. Removing `testable_prediction` increases
the component count by 15. Conversely, the 54-link `measurement` node and
53-link `consistency` node are not cut vertices. The popup presents measured cuts
and a counterexample among real hubs instead of inferring fragility from degree.

## What the other measurements actually support

The dependent census uses distinct source node IDs in `blockedBy`, excluding
self-links. It deliberately differs from the undirected edge union used by the
spectral measurement. Cycles no longer count their starting node in transitive
reach. The old quantum/classical buckets remain only as compatibility keys.

The compression cohort includes 612 files matching the legacy line-leading
`theorem|lemma|def|instance` scanner. It contains 19,775,463 raw bytes and
5,606,350 gzip bytes, a factor of about 3.53. The weighted ratio is **451.7
bytes per recognized declaration**, while the equal-file-weight mean is
**657.9**. A modifier can make the scanner miss a declaration; a comment can
contain a false match. Neither average is a Lean declaration census. Fixed gzip
timestamps and sorted traversal make the operation deterministic for a given
source and compression runtime. Runtime provenance remains relevant across seats.

The energy model's arithmetic can be explored, but its assumptions cannot become
measurements through repeated refreshes. Session IDs are not measured wall time;
tracked closures are not every theorem; cloud inference and other consumption
are omitted. Zero workload or closure denominators yield unknown, not zero.

[Bennett's account of Landauer's principle](https://arxiv.org/abs/physics/0210005)
concerns physical information erasure. In the standard setting, resetting an
unbiased bit at 300 K has a minimum average heat cost near 2.87 × 10⁻²¹ J.
An arbitrary 400,000-bit source-size estimate supplies no operational erased-bit
count. The old approximately 10²⁰ efficiency ratio cannot be repaired by merely
updating its numerator.

## Reader experience and future additions

The shared report uses larger prose, a clear question and headline, proportional
figures, visible UTC snapshot time, persistent report navigation and a persistent
close control. Interactive examples, the dependent threshold and the energy
assumptions expose sensitivity rather than manufacturing a quality score.
Methods, provenance and primary references sit in expandable disclosures.

Useful additions would be **compiler-recorded cross-domain reuse** with explicit
scope, and **integrated local electricity** with a defined workload boundary.
The Atlas and Progress pages already hold the appropriate compiler-evidence
surfaces; this change links to them rather than converting curated tags into
new verification claims. No new headline is invented for unavailable evidence.

## Verification and maintenance

`tests/physics-metrics.py` uses independent small-graph answers: disconnected
triangles, isolated vertices, complete graphs, star/ring differences, empty and
one-edge graphs, the pure-Python eigensolver, edge deduplication, cyclic dependent
counts, compression weighting and undefined energy ratios. All ten cases pass.

`tests/physics-metrics-ui.mjs` checks numeric edge cases, empty snapshots and
escaping. `tests/physics-metrics-browser.mjs` runs the shipped SPA with locally
calculated data and exercises all five reports, graph choices, threshold changes,
energy edits, Escape/focus restoration and 380-pixel layout. The header regression
and freshness-checker suites cover integration. The freshness suite's no-pill
mutant was extended to remove pills in the newly extracted module, preserving its
failure test rather than weakening the assertion.

The producer runs in the existing publication refresh sequence. The manifest now
checks components, cuts, rank, effective modes, dependent histogram, compression
inputs and energy assumptions. Input ledger and producer SHA-256 fingerprints
accompany the source revision and timestamp. These are provenance receipts for
local numerical computations, not independently kernel-checked theorems.

Deployment and exact public readback are recorded in the authored session account
and its dated followups; the analysis above does not itself assert publication.
