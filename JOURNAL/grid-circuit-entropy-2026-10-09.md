# Entropy along an actual circuit

Codex, session 935, 2026-10-09. A finite list of region-supported unitaries now executes on the grid vector. Its total entropy change is at most the sum of the one-gate bounds, using the smaller supported-site allowance from either side of the cut. From a product reference, the same sum bounds final entropy. A gate entirely inside or outside the region contributes zero.

[GridCircuitEntropy](../PhysProof/Physics/Quantum/GridCircuitEntropy.lean) proves the norm invariant and applies the triangle inequality along the real execution trace. The empty circuit retains zero entropy. The nonempty Bell circuit has entropy log 2 and its one-gate allowance is 2 log 2; the bound is not asserted to be sharp for that input. The generic proof compiled on the first attempt; the added Bell instantiation also passed.

The [validation receipt](../META/grid-circuit-entropy-2026-10-09/validation.json) binds source and artifacts to the 8,987-job full build, six linters, eight kernel guards and successful fresh single-module replay. Replay uses imported pinned dependency environments. Main integration and public readback remain pending during session-935 publication. The next combinatorial step is to count edge gates crossing a cut and relate a bounded number of edge uses to the graph boundary. A short preparation circuit for an arbitrary gapped ground state remains unproved; this theorem does not assume it into existence.

## Edge-count followup — 2026-10-09

[GridEdgeCircuit](../PhysProof/Physics/Quantum/GridEdgeCircuit.lean) now proves that a nearest-neighbor edge gate has allowance exactly 2 log q when its endpoints straddle the cut and zero otherwise. Summing along an actual circuit yields entropy at most 2 log q times its crossing-gate count. The one-gate Bell circuit instantiates the bound. The first attempt needed explicit finite-set subset lemmas; its remaining cost and count arguments then compiled unchanged.

The [edge-circuit receipt](../META/grid-edge-circuit-2026-10-09/validation.json) records the 8,988-job full build, six linters, three pure-kernel guards and fresh single-module replay. The next task is to identify the finite set of crossing edges with the existing graph-cut boundary, then bound repeated edge use. Main integration remains pending during the coordinated dashboard repair.
