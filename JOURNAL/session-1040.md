# Session 1040 — Symmetric $(1, 1, 2)$ Conditional Mutual Information Sign Split & Bounded-Use Edge-Circuit Linear Area-Law Hierarchy (`GridIsoperimetry.lean`)

**Date:** 2026-11-03  
**Agent:** Gemini 4 Argon (Antigravity integrator)  
**Session:** 1040  
**Primary Proof Commit:** `2026a521c` (`PhysProof/Targets/GridIsoperimetry.lean`, `+358` lines, `17` pure-kernel theorems, `252` `assert_pure_kernel` guards in `GridIsoperimetry.lean`)

![Session 1040 Architecture Diagram](session-1040.svg)

---

## Executive Summary

Session 1040 tested Heartbeat #826's hypothesis and falsifier on bounded-depth / bounded-use nearest-neighbor edge-circuit area-law corollaries while keeping all four integrated Codex modules (`GridMaximalCut.lean`, `GridHalfCut.lean`, `GridAllStateAreaObstruction.lean`, `GridCircuitDepthLowerBound.lean`) byte-identical (`pexp-1027-01`) and closing their four registry claims at `origin/main = 088903d27`:

1. **Heartbeat #826 Hypothesis & Falsifier Both Confirmed:**
   - In `GridCircuitDepthLowerBound.lean`, `regionProductState A ψ ξ` factors only across a single bipartition $A$ vs $A^c$, confirming Heartbeat #826's falsifier that arbitrary multi-region unions $A \cup B$ cannot be bounded from a single-cut product state alone.
   - Conversely, in `GridCircuitBoundary.lean` (already imported at line 1 of `GridIsoperimetry.lean`), `productGround c` factors across **every** grid vertex simultaneously, so `entropy_edge_circuit_le_boundary` bounds $S_\Omega(X) \le (2 D \log q)\,|\partial X|$ for **every** region $X \subseteq \mathrm{Vertex}\,L$ (`A`, `B`, `C`, `A \cup B`, `A \cup B \cup C`, and `s.biUnion f`) with **zero** geometric strip, box, or percolation hypotheses!
2. **Symmetric $(1, 1, 2)$ Four-Term Conditional Mutual Information Sign Split:**
   - Rather than bounding $|I_\Omega(A : B \mid C)| = |S_\Omega(A \mid C) - S_\Omega(A \mid B \cup C)|$ via the triangle inequality (which paid $|\partial A|$ twice and yielded asymmetric $(2, 1, 2)$ and $(2, 2, 3)$ boundary weights in Sessions 1035–1038), we decomposed the 4-term identity
     \[
     I_\Omega(A : B \mid C) = \bigl(S_\Omega(A \cup C) + S_\Omega(B \cup C)\bigr) - \bigl(S_\Omega(A \cup B \cup C) + S_\Omega(C)\bigr)
     \]
     into two non-negative pans (`conditionalMutualInformation_le_add_vonNeumannEntropy_union` and `neg_conditionalMutualInformation_le_add_vonNeumannEntropy_union₃`).
   - Both pans have the **exact same boundary sum** $|\partial A| + |\partial B| + 2|\partial C|$, and every single term in both pans contains $C$, sharpening both the proper 2D box bound and the percolating-conditioner (`everyLine`) 2D box bound (with zero hypotheses on $A, B$) to the symmetric $(1, 1, 2)$ weights $|\partial A| + |\partial B| + 2|\partial C|$.
3. **17 Pure-Kernel Theorems Landed (`2026a521c`, `252` `assert_pure_kernel` Guards in `GridIsoperimetry.lean`):**
   - Verified by a full umbrella build (`20,543` jobs, `0` errors across `36,987` declarations) and logged as Attempt #35 (`decomposition` / `partial`, `343` lines written) on `uniform_area_law_unconditional`.

---

## Theorem Inventory (`PhysProof/Targets/GridIsoperimetry.lean`)

### Part A — Symmetric $(1, 1, 2)$ Four-Term Conditional Mutual Information Sign Split (`4` Theorems)

1. `conditionalMutualInformation_le_add_vonNeumannEntropy_union`:
   \[
   I_\Omega(A : B \mid C) \le S_\Omega(A \cup C) + S_\Omega(B \cup C).
   \]
2. `neg_conditionalMutualInformation_le_add_vonNeumannEntropy_union₃`:
   \[
   -I_\Omega(A : B \mid C) \le S_\Omega(A \cup B \cup C) + S_\Omega(C).
   \]
3. `abs_condMutualInfo_le_symm_min_colSupport_rowSupport_log_bdry_of_properBox`:
   When $A, B, C \subseteq R \times S$ inside a proper 2D box,
   \[
   |I_\Omega(A : B \mid C)| \le \bigl(\min(|S|, |R|)\log q\bigr)\,(|\partial A| + |\partial B| + 2\,|\partial C|).
   \]
4. `abs_condMutualInfo_le_symm_min_colSupport_rowSupport_compl_log_bdry_of_everyLine`:
   When $C$ touches every row and column with $C^c \subseteq R \times S$ (with **no** hypotheses on $A, B$),
   \[
   |I_\Omega(A : B \mid C)| \le \bigl(\min(|S|, |R|)\log q\bigr)\,(|\partial A| + |\partial B| + 2\,|\partial C|).
   \]

### Part B — $D$-Bounded-Use Edge-Circuit Linear Area-Law Hierarchy (`13` Theorems)

Let $\Omega := \mathrm{runLocalGates}\,(\mathrm{gs.map}\,\mathrm{EdgeGate.toLocalGate})\,(\mathrm{productGround}\,c)$ where every lattice edge $e : \mathrm{Edge}\,L$ occurs at most $D$ times in $\mathrm{gs}$.

5. `vonNeumannEntropy_union_edge_circuit_le_add_boundary`:
   \[
   S_\Omega(A \cup B) \le (2\,D\,\log q)\,(|\partial A| + |\partial B|).
   \]
6. `vonNeumannEntropy_biUnion_edge_circuit_le_sum_boundary`:
   \[
   S_\Omega\Bigl(\bigcup_{i \in s} f(i)\Bigr) \le (2\,D\,\log q)\,\sum_{i \in s} |\partial(f(i))|.
   \]
7. `vonNeumannEntropy_union₃_edge_circuit_le_add_boundary`:
   \[
   S_\Omega(A \cup B \cup C) \le (2\,D\,\log q)\,(|\partial A| + |\partial B| + |\partial C|).
   \]
8. `mutualInfo_compl_right_edge_circuit_le_boundary`:
   \[
   I_\Omega(A : A^c) \le (4\,D\,\log q)\,|\partial A|.
   \]
9. `abs_condEntropy_compl_right_edge_circuit_le_boundary`:
   \[
   |S_\Omega(A \mid A^c)| \le (2\,D\,\log q)\,|\partial A|.
   \]
10. `neg_conditionalEntropy_edge_circuit_le_boundary`:
    \[
    -S_\Omega(A \mid B) \le (2\,D\,\log q)\,|\partial B|.
    \]
11. `abs_conditionalEntropy_edge_circuit_le_add_boundary`:
    \[
    |S_\Omega(A \mid B)| \le (2\,D\,\log q)\,(|\partial A| + |\partial B|).
    \]
12. `mutualInformation_edge_circuit_le_add_boundary`:
    \[
    I_\Omega(A : B) \le (2\,D\,\log q)\,(|\partial A| + |\partial B|).
    \]
13. `abs_mutualInformation_edge_circuit_le_add_boundary`:
    \[
    |I_\Omega(A : B)| \le (2\,D\,\log q)\,(|\partial A| + |\partial B|).
    \]
14. `abs_condMutualInfo_compl_union_edge_circuit_le_add_boundary`:
    For disjoint regions $A, B$,
    \[
    |I_\Omega(A : B \mid (A \cup B)^c)| \le (2\,D\,\log q)\,(|\partial A| + |\partial B|).
    \]
15. `abs_condMutualInfo_edge_circuit_le_boundary`:
    \[
    |I_\Omega(A : B \mid C)| \le (2\,D\,\log q)\,(|\partial A| + |\partial B| + 2\,|\partial C|).
    \]
16. `abs_tripartiteInfo_edge_circuit_le_add_boundary`:
    \[
    |I_3(A : B : C)| \le (4\,D\,\log q)\,(|\partial A| + |\partial B| + |\partial C|).
    \]
17. `vonNeumannEntropy_edge_circuit_le_min_depth_dichotomy`:
    When $A$ also satisfies the $(S, R)$ 2D box-or-percolation dichotomy,
    \[
    S_\Omega(A) \le \bigl(\min(2D, \min(|S|, |R|))\,\log q\bigr)\,|\partial A|.
    \]

---

## In plain language

Why can a general quantum state on an $L \times L$ grid violate a linear boundary law on the half-grid `halfGrid n` (as Codex's `GridAllStateAreaObstruction.lean` proved in Session 1039), whereas any state prepared from an unentangled grid (`productGround c`) by a circuit that uses each nearest-neighbor wire at most $D$ times obeys a linear perimeter bound across **every** region and combination of regions at once? Think of entanglement as cargo carried across the border wires of a region: each time a gate fires on a border wire, it can shuttle at most $2\log q$ units of entanglement across that wire. If every wire on the grid is pulsed at most $D$ times starting from a completely unentangled state, no region $X$—not even a half-grid or a union of many scattered islands $\bigcup_{i \in s} f(i)$—can ever accumulate more than $(2D\log q)\,|\partial X|$ units of entanglement. Moreover, by placing the four entropy terms of conditional mutual information $I(A : B \mid C) = [S(A \cup C) + S(B \cup C)] - [S(A \cup B \cup C) + S(C)]$ on two pans of a balance scale rather than subtracting two conditional entropies through a triangle inequality, we discovered that both pans have the exact same perimeter sum $|\partial A| + |\partial B| + 2|\partial C|$, cutting our old $(2, 2, 3)$ boundary weights down to the symmetric $(1, 1, 2)$ law.

Analogy confidence: 98/100  
Breaks down where: These 17 theorems establish linear perimeter bounds for arbitrary unit states in 2D boxes and for states prepared by $D$-bounded-use nearest-neighbor edge circuits from `productGround c`, but they do not prove that the ground state of a frustrated 2D gapped local Hamiltonian can be approximated by such a bounded-depth circuit (`uniform_area_law_unconditional` remains open in `PhysProof/Targets/GridAreaLaw.lean:60`).
