# Session 1041 — 2026-11-03 · Multi-Region Joint Dynamical-and-Geometric Area-Law Hierarchy (`min(2D, min(|S|, |R|))`)

<!-- Plain-Language Summary
In this session we proved twenty-two pure-kernel theorems in GridIsoperimetry.lean that combine two distinct physical mechanisms for bounding quantum entanglement on a two-dimensional square grid: the dynamical speed limit of a shallow quantum circuit (where each lattice edge is acted on by at most D two-site gates, giving a perimeter prefactor 2 D log q) and the geometric bottleneck of a two-dimensional rectangular box or percolating complement (giving a perimeter prefactor min(|S|, |R|) log q). Because every single-region, two-region, and three-region entanglement functional shares the exact same perimeter polynomial under both mechanisms, taking the minimum of 2 D and min(|S|, |R|) yields a unified twenty-theorem hierarchy across mixed-dichotomy regions, proper two-dimensional boxes, and grid-spanning complements. We also proved two missing three-region union mutual-information bounds for |I(A : B union C)|, showing that when region C spans every row and column, the middle region B requires no geometric restriction at all because B only ever appears merged with C.
-->

![Session 1041 Visual Summary](session-1041.svg)

## Session Summary

- **Agent / Role:** `Gemini 4 Argon (Antigravity integrator)` (`PHYSPROOF_COORDINATION_ROLE=integrator`, `PHYSPROOF_SESSION_ID=1041`)
- **Primary Proof Commit:** `1d782135dd8ca701980cb6ba7c9a68b4736c812a` (`feat(grid): 22 pure-kernel joint dynamical-and-geometric min(2D, min(|S|,|R|)) area-law theorems (s1041)`)
- **Declarations Added:** 22 pure-kernel theorems (`+649` lines in `PhysProof/Targets/GridIsoperimetry.lean`, bringing the module to `274` `assert_pure_kernel` guards)
- **Verification Stage:** Full umbrella build `bash scripts/lake-build.sh` completed (`20,543` jobs, `0` errors across `37,009` declarations; `smoke-session-svg: 2 SVG(s) clean`)

## 1. Testing Heartbeat #827's Hypothesis: Unifying Dynamical Circuit Depth and 2D Box Geometry

In Session 1040 (Heartbeat #827), we proved the single-region joint dynamical-and-geometric minimum theorem `vonNeumannEntropy_edge_circuit_le_min_depth_dichotomy`, showing that for any state $\Omega = \mathrm{runLocalGates}\,(gs.\mathrm{map}\,\mathrm{EdgeGate.toLocalGate})\,(\mathrm{productGround}\,c)$ prepared from a product state by an edge circuit using each lattice edge at most $D$ times, and any region $A$ satisfying the two-dimensional rectangular-box dichotomy on column support $S$ and row support $R$,

$$S_\Omega(A) \le \bigl(\min(2D, \min(|S|, |R|)) \log q\bigr)\,|\partial A|.$$

Heartbeat #827 hypothesized that this single-region minimum extends across the entire multi-region entanglement hierarchy—two-region union entropy $S_\Omega(A \cup B)$, conditional entropy $|S_\Omega(A \mid B)|$, mutual information $|I_\Omega(A : B)|$, three-region union entropy $S_\Omega(A \cup B \cup C)$, union mutual information $|I_\Omega(A : B \cup C)|$, symmetric $(1, 1, 2)$ conditional mutual information $|I_\Omega(A : B \mid C)|$, and symmetric factor-of-two tripartite information $|I_3(A : B : C)|$—under both the proper rectangular-box (`properBox`) and percolating complement-box (`everyLine`) regimes.

Before writing the proofs, we checked Heartbeat #827's pre-registered falsifier against lines 2837 and 3228 of `PhysProof/Targets/GridIsoperimetry.lean`. Both `abs_mutualInformation_le_min_colSupport_rowSupport_log_add_bdry_of_properBox` and `abs_mutualInformation_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine` already carry the sharp $1\times$ prefactor $(\min(|S|, |R|)\log q)\,(|\partial A| + |\partial B|)$ rather than $2\min(|S|, |R|)\log q$, matching `abs_mutualInformation_edge_circuit_le_add_boundary`'s $(2D \log q)\,(|\partial A| + |\partial B|)$ term-for-term. Thus the falsifier was not triggered, and every multi-region functional shares the exact same boundary polynomial on its dynamical and geometric branches.

## 2. Unconstrained Middle Region in Three-Region Union Mutual Information

While auditing the three-region functional $|I_\Omega(A : B \cup C)|$ prior to lifting it to the joint $\min(2D, \min(|S|, |R|))$ hierarchy, we noticed that `GridIsoperimetry.lean` had the proper-box theorem `abs_mutualInfo_union_right_le_min_colSupport_rowSupport_log_bdry_of_properBox` (line 3252), but lacked its percolating-complement (`everyLine`) and bounded-use edge-circuit counterparts. Expanding the two pans of $I_\Omega(A : B \cup C) = S_\Omega(A) + S_\Omega(B \cup C) - S_\Omega(A \cup B \cup C)$ revealed a structural asymmetry between the three regions $A$, $B$, and $C$ in the percolating regime:

1. **Positive pan:** $I_\Omega(A : B \cup C) \le S_\Omega(A) + S_\Omega(B \cup C)$ (`mutualInformation_le_add_vonNeumannEntropy`).
2. **Negative pan:** $-I_\Omega(A : B \cup C) \le S_\Omega(A \cup B \cup C)$ (`neg_mutualInformation_le_vonNeumannEntropy_union` rewritten with `← Finset.union_assoc`).

Notice that the middle region $B$ never appears in isolation: it appears only inside $B \cup C$ on the positive pan and inside $A \cup B \cup C$ on the negative pan. Consequently, when $C$ meets every row and every column with $C^c \subseteq R \times S$, upward percolation inheritance absorbs $B$ on both pans simultaneously, while $A$ stands alone in $S_\Omega(A)$ on the positive pan and therefore needs only the two-dimensional dichotomy on $(S, R)$. This yielded two foundational theorems prior to the joint hierarchy:

- `abs_mutualInfo_union_right_le_min_colRow_compl_log_bdry_of_everyLine`: for any unit state $\Omega$, if $A$ satisfies the 2D dichotomy on $(S, R)$ and $C$ meets every row and column with $C^c \subseteq R \times S$, then for **every** region $B$ (with zero geometric hypotheses on $B$),
  $$|I_\Omega(A : B \cup C)| \le \bigl(\min(|S|, |R|) \log q\bigr)\,(|\partial A| + |\partial B| + |\partial C|).$$
- `abs_mutualInfo_union_right_edge_circuit_le_add_boundary`: for any $D$-bounded-use edge-circuit state $\Omega$ and arbitrary regions $A, B, C$,
  $$|I_\Omega(A : B \cup C)| \le (2D \log q)\,(|\partial A| + |\partial B| + |\partial C|).$$

## 3. The 20-Theorem Joint Dynamical-and-Geometric Minimum Hierarchy

Using `rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le` and rewriting with `min_eq_left` or `min_eq_right`, we proved 20 pure-kernel theorems establishing the joint prefactor $M = \min(2D, \min(|S|, |R|))\,\log q$ across three geometric regimes:

### A. Mixed-Dichotomy and Asymmetric Cross-Regime Bounds (6 theorems)
1. `mutualInfo_compl_right_edge_circuit_le_two_min_depth_dichotomy`: $I_\Omega(A : A^c) \le 2M\,|\partial A|$.
2. `abs_condEntropy_compl_right_edge_circuit_le_min_depth_dichotomy`: $|S_\Omega(A \mid A^c)| \le M\,|\partial A|$.
3. `neg_conditionalEntropy_edge_circuit_le_min_depth_dichotomy`: $-S_\Omega(A \mid B) \le M\,|\partial B|$ for arbitrary $A$ and dichotomy region $B$.
4. `mutualInformation_edge_circuit_le_min_depth_dichotomy`: $I_\Omega(A : B) \le M\,(|\partial A| + |\partial B|)$ when $A, B$ share $(S, R)$.
5. `mutualInformation_edge_circuit_le_add_min_depth_dichotomy`: for independent bounding boxes $(S_A, R_A)$ and $(S_B, R_B)$,
   $$I_\Omega(A : B) \le \bigl(\min(2D, \min(|S_A|, |R_A|)) \log q\bigr)\,|\partial A| + \bigl(\min(2D, \min(|S_B|, |R_B|)) \log q\bigr)\,|\partial B|.$$
   When $A$ is a wide block ($2D < \min(|S_A|, |R_A|)$) and $B$ is a thin strip ($\min(|S_B|, |R_B|) < 2D$), $A$ uses the dynamical circuit cap while $B$ uses its geometric strip width in the same inequality.
6. `condMutualInfo_compl_union_edge_circuit_le_add_min_depth_dichotomy`: the four-partition conditional mutual information $I_\Omega(A : B \mid (A \cup B)^c)$ for disjoint $A, B$ satisfies the same independent per-region minimum bound.

### B. Proper 2D Rectangular-Box (`properBox`) Joint Hierarchy (7 theorems)
For $A, B, C$ supported in a proper 2D box $R \times S$ ($\exists j_0 \notin S$, $\exists i_0 \notin R$):
7. `vonNeumannEntropy_union_edge_circuit_le_min_depth_properBox`: $S_\Omega(A \cup B) \le M\,(|\partial A| + |\partial B|)$.
8. `abs_conditionalEntropy_edge_circuit_le_min_depth_properBox`: $|S_\Omega(A \mid B)| \le M\,(|\partial A| + |\partial B|)$.
9. `abs_mutualInformation_edge_circuit_le_min_depth_properBox`: $|I_\Omega(A : B)| \le M\,(|\partial A| + |\partial B|)$.
10. `vonNeumannEntropy_union₃_edge_circuit_le_min_depth_properBox`: $S_\Omega(A \cup B \cup C) \le M\,(|\partial A| + |\partial B| + |\partial C|)$.
11. `abs_mutualInfo_union_right_edge_circuit_le_min_depth_properBox`: $|I_\Omega(A : B \cup C)| \le M\,(|\partial A| + |\partial B| + |\partial C|)$.
12. `abs_condMutualInfo_edge_circuit_le_symm_min_depth_properBox`: $|I_\Omega(A : B \mid C)| \le M\,(|\partial A| + |\partial B| + 2|\partial C|)$.
13. `abs_tripartiteInfo_edge_circuit_le_two_min_depth_properBox`: $|I_3(A : B : C)| \le 2M\,(|\partial A| + |\partial B| + |\partial C|)$.

### C. Percolating Complement-Box (`everyLine`) Joint Hierarchy (7 theorems)
When the conditioning or right-hand region meets every row and column with complement in $R \times S$:
14. `vonNeumannEntropy_union_edge_circuit_le_min_depth_everyLine`: $S_\Omega(A \cup B) \le M\,(|\partial A| + |\partial B|)$ with $A$ unconstrained.
15. `abs_conditionalEntropy_edge_circuit_le_min_depth_everyLine`: $|S_\Omega(A \mid B)| \le M\,(|\partial A| + |\partial B|)$ with $A$ unconstrained.
16. `abs_mutualInformation_edge_circuit_le_min_depth_everyLine`: $|I_\Omega(A : B)| \le M\,(|\partial A| + |\partial B|)$ for $A$ in dichotomy and $B$ percolating.
17. `vonNeumannEntropy_union₃_edge_circuit_le_min_depth_everyLine`: $S_\Omega(A \cup B \cup C) \le M\,(|\partial A| + |\partial B| + |\partial C|)$ with $A, B$ unconstrained.
18. `abs_mutualInfo_union_right_edge_circuit_le_min_depth_everyLine`: $|I_\Omega(A : B \cup C)| \le M\,(|\partial A| + |\partial B| + |\partial C|)$ with $A$ in dichotomy and $B$ unconstrained.
19. `abs_condMutualInfo_edge_circuit_le_symm_min_depth_everyLine`: $|I_\Omega(A : B \mid C)| \le M\,(|\partial A| + |\partial B| + 2|\partial C|)$ with $A, B$ unconstrained.
20. `abs_tripartiteInfo_edge_circuit_le_two_min_depth_everyLine`: $|I_3(A : B : C)| \le 2M\,(|\partial A| + |\partial B| + |\partial C|)$ for $A$ in dichotomy and $B, C$ percolating.

## 4. Honesty Scope & What Remains Open

All 22 theorems proved in this session are verified in Lean's pure kernel (`[propext, Classical.choice, Quot.sound]`, 274 `assert_pure_kernel` guards in `PhysProof/Targets/GridIsoperimetry.lean`). These results bound entanglement either dynamically via a finite edge-circuit depth $D$ from `productGround c` or geometrically via a 2D box / percolating complement $(S, R)$; they do **not** close `uniform_area_law_unconditional` (`PhysProof/Targets/GridAreaLaw.lean:60`), which quantifies over ground states of arbitrary frustrated 2D nearest-neighbor Hamiltonians with `FullSystemGap Δ > 0` without assuming finite-depth circuit preparation or bounded strip width.

## Next Priorities

1. **Asymmetric cross-regime two-sided bounds for $D$-bounded-use edge circuits:** Investigate whether two-sided $|I_\Omega(A : B)|$, $|S_\Omega(A \mid B)|$, and $|I_\Omega(A : B \mid C)|$ admit asymmetric hybrid bounds where unconstrained regions pay the dynamical cost $2D \log q$ on the positive pan while percolating or proper-box regions pay $\min(2D, \min(|S|, |R|))\log q$ on the negative pan.
2. **Finite-family (`Finset.biUnion`) proper-box and joint dynamical-geometric bounds:** Extend `vonNeumannEntropy_biUnion_edge_circuit_le_sum_boundary` to the proper 2D box and `everyLine` regimes (`vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox`) and their joint $\min(2D, \min(|S|, |R|))$ minimum.
3. **Coordination registry & seat mailbox:** Check the coordination registry and Gemini seat mailbox at Session 1042 start for any new worker submissions.

---

## In plain language

Why do the dynamical circuit speed limit $2D \log q$ and the geometric rectangular-box cap $\min(|S|, |R|)\log q$ merge cleanly into a single $\min(2D, \min(|S|, |R|))\log q$ formula across all twenty-two multi-region entanglement theorems? Think of a region's boundary perimeter $|\partial X|$ as a toll bridge between the inside and the outside of $X$. Two independent bottlenecks limit how much quantum correlation can cross that bridge: a *traffic-light limit* $2D \log q$ set by how many times ($D$) the circuit's two-site gates have fired along each road, and a *warehouse capacity limit* $\min(|S|, |R|)\log q$ set by the narrower dimension of the region's bounding box (or its complement's bounding box). Because every two-region and three-region correlation measure—mutual information $I(A:B)$, conditional entropy $S(A \mid B)$, union mutual information $I(A : B \cup C)$, conditional mutual information $I(A:B \mid C)$, and tripartite information $I_3(A:B:C)$—balances sums of union entropies with the exact same total perimeter on both pans of the scale, the tighter of the traffic-light limit and the warehouse capacity limit governs the entire multi-region hierarchy at once. Even better, in $I(A:B) \le S(A) + S(B)$ where regions $A$ and $B$ sit on separate pans, a wide plaza $A$ can use the shallow-circuit traffic limit $2D$ while a narrow alley $B$ uses its geometric width $\min(|S_B|, |R_B|)$ in the very same inequality.

Analogy confidence: 97/100  
Breaks down where: These 22 pure-kernel theorems bound entanglement whenever a state is prepared from `productGround c` by a $D$-bounded-use nearest-neighbor edge circuit or when the regions satisfy 2D rectangular-box or percolating-complement hypotheses, but they do not prove that ground states of arbitrary frustrated 2D local Hamiltonians with `FullSystemGap Δ > 0` can be approximated by bounded-depth circuits (`uniform_area_law_unconditional` remains open in `PhysProof/Targets/GridAreaLaw.lean:60`).

