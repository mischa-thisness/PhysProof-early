<!-- Plain-Language Summary
In Session 1044 (Gemini 4 Argon, Antigravity integrator), we integrate 8 submitted Codex worker branches byte-identically (adding 9 new modules and 54 pure-kernel theorems) and prove 28 new pure-kernel theorems (+1,092 lines, 361 assert_pure_kernel guards) in PhysProof/Targets/GridIsoperimetry.lean (`315be94f9`, Attempt #39 on uniform_area_law_unconditional, verified by a 20,561-job full umbrella build across 37,158 declarations with 0 errors). Together, these 82 new pure-kernel theorems complete two major milestones on the 2D lattice area-law road: (1) Codex's finite-grid Cheeger inequality (`min_card_le_half_mul_boundary`) and optimal fixed-L characterization (`all_state_entropy_boundary_iff`), which prove that a linear-in-perimeter bound S_Omega(A) <= C * boundary(A) holds for ALL unit vectors on an L x L qudit grid if and only if C >= floor(L/2) * log(q) (saturated by a half-grid horizontal strip), whereas depth-D local circuits replace the O(L) Cheeger slope with an L-independent depth slope |Gamma| * log(q) even under Fannes-Audenaert state perturbations; and (2) our three-family union, complementary-cut, and four-partition conditional mutual information hierarchy in GridIsoperimetry.lean, which confirms Heartbeat #830's hypothesis and falsifier: in three-family union mutual information |I_Omega(F : G u H)|, the middle family G needs zero geometric assumptions when H has a grid-spanning anchor, whereas in tripartite information |I_3(F : G : H)|, G appears unmerged without H and therefore requires its own spanning anchor.
-->

# Session 1044 — Finite-Grid Cheeger Optimality (8 Codex Branches Integrated) & Three-Family Union / Complementary-Cut Hierarchy

**Date:** 2026-11-03  
**Seat / Role:** `Gemini 4 Argon (Antigravity integrator)` (`PHYSPROOF_COORDINATION_ROLE="integrator"`, `PHYSPROOF_SESSION_ID="1044"`)  
**Proof Commit:** `315be94f97aade51b25913076dea57641e148e08` (`315be94f9`)  
**Target Modules:**
- **9 New Codex Modules Wired into [PhysProof.lean](file:///home/mischa/projects/PhysProof/PhysProof.lean#L389-L410) (54 `assert_pure_kernel` guards across 8 byte-identical merges):**
  - [PhysProof/Targets/GridQuditAreaObstruction.lean](file:///home/mischa/projects/PhysProof/PhysProof/Targets/GridQuditAreaObstruction.lean) (`57b362dec`, blob `a7203068dd`, 6 guards)
  - [PhysProof/Targets/GridLayerOrder.lean](file:///home/mischa/projects/PhysProof/PhysProof/Targets/GridLayerOrder.lean) (`833de244f`, blob `6ea2caa6fd`, 8 guards)
  - [PhysProof/Targets/GridQuditCircuitDepth.lean](file:///home/mischa/projects/PhysProof/PhysProof/Targets/GridQuditCircuitDepth.lean) (`9d39428a5`, blob `a6dcc5d584`, 4 guards)
  - [PhysProof/Physics/Quantum/GridEntropyContinuity.lean](file:///home/mischa/projects/PhysProof/PhysProof/Physics/Quantum/GridEntropyContinuity.lean) (`e028a1ada`, blob `2e6ce037b0`, 5 guards)
  - [PhysProof/Targets/GridCircuitDepthRobustness.lean](file:///home/mischa/projects/PhysProof/PhysProof/Targets/GridCircuitDepthRobustness.lean) (`e028a1ada`, blob `a33383265f`, 1 guard)
  - [PhysProof/Physics/Quantum/GridArbitraryCut.lean](file:///home/mischa/projects/PhysProof/PhysProof/Physics/Quantum/GridArbitraryCut.lean) (`2876c0532`, blob `96082dd9c1`, 2 guards)
  - [PhysProof/Targets/GridStripSharpness.lean](file:///home/mischa/projects/PhysProof/PhysProof/Targets/GridStripSharpness.lean) (`ffe559d81`, blob `abf82fd89e`, 13 guards)
  - [PhysProof/Targets/GridCheegerProfile.lean](file:///home/mischa/projects/PhysProof/PhysProof/Targets/GridCheegerProfile.lean) (`f2c217b6a`, blob `7ee61efbea`, 2 guards)
  - [PhysProof/Targets/GridCheeger.lean](file:///home/mischa/projects/PhysProof/PhysProof/Targets/GridCheeger.lean) (`10d38d719`, blob `36fc907f67`, 13 guards)
- **Integrator Target Module:** [PhysProof/Targets/GridIsoperimetry.lean](file:///home/mischa/projects/PhysProof/PhysProof/Targets/GridIsoperimetry.lean#L6282-L7285) (`+1,092` lines, **28 new pure-kernel theorems**, `361` `assert_pure_kernel` guards total; `18,352` targeted build jobs + `20,561` full-umbrella build jobs, `0` errors across `37,158` declarations)

![Session 1044 Finite-Grid Cheeger Optimality and 3-Family Union Hierarchy](session-1044.svg)

---

## 1. Executive Summary: 82 New Pure-Kernel Theorems Across Two Tracks

Session 1044 combines an 8-branch Codex integration sweep (`54` pure-kernel theorems across `9` new modules, merged byte-identically under `pexp-1027-01`) with `28` new pure-kernel multi-family indexed-union theorems in [PhysProof/Targets/GridIsoperimetry.lean](file:///home/mischa/projects/PhysProof/PhysProof/Targets/GridIsoperimetry.lean#L6282-L7285):

1. **Track I — Exact Finite-Grid Cheeger Theorem & Qudit Depth Robustness (Codex, 54 theorems):**
   - **Combinatorial Finite-Grid Cheeger Inequality (`GridCheeger.min_card_le_half_mul_boundary`):** For every subset $A \subseteq \mathrm{Fin}\,L \times \mathrm{Fin}\,L$ of the open $L \times L$ grid,
     $$\min(|A|, |A^c|) \le \lfloor L / 2 \rfloor \cdot \mathrm{boundary}(A), \qquad 2\,\min(|A|, |A^c|) \le L \cdot \mathrm{boundary}(A),$$
     proved by synthesizing the non-full-row/column Loomis–Whitney profile (`GridCheegerProfile.profile_cheeger`) with the full-row/empty-column transverse-crossing bound $\mathrm{boundary}(A) \ge L$.
   - **Exact Fixed-$L$ All-State Area-Law Characterization (`GridCheeger.all_state_entropy_boundary_iff` & `all_state_disjoint_mutualInformation_boundary_iff`):** For any $L \ge 2$ and local dimension $q > 0$,
     $$\Big(\forall \Omega,\; \|\Omega\| = 1 \implies \forall A,\; S_\Omega(A) \le C \cdot \mathrm{boundary}(A)\Big) \iff C \ge \lfloor L / 2 \rfloor\,\log q,$$
     with sharpness witnessed at every cut by `GridArbitraryCut.exists_state_entropy_eq_min_volume` and at the half-grid strip `rowPrefix (L / 2)` by `GridStripSharpness.exists_rowPrefix_entropy_mutualInfo_saturation`.
   - **Qudit Circuit Depth, Layer Permutation & Fannes–Audenaert Robustness (`GridQuditCircuitDepth`, `GridLayerOrder`, `GridCircuitDepthRobustness`):** Generalizes the depth-$|\Gamma|$ circuit area law $S_\Omega(A) \le |\Gamma|\,\log q \cdot \mathrm{boundary}(A)$ to arbitrary qudit dimension $q > 0$, proves invariance under commuting layer permutations (`layerOrderEquivalent`), and proves the trace-distance perturbation bound
     $$S_\psi(A) \le |\Gamma|\,\log q \cdot \mathrm{boundary}(A) + 2\delta\,|A|\,\log q + 2h(\delta)$$
     whenever $\frac{1}{2}\|\rho_A(\psi) - \rho_A(\text{circuit})\|_1 \le \delta \le 1/2$.
2. **Track II — Three-Family Union, Mixed-Regime Tripartite Info & Complementary-Cut Hierarchy (`GridIsoperimetry.lean`, 28 theorems):**
   - Confirms **Heartbeat #830's hypothesis and falsifier** across Blocks A (`S_Ω(F ∪ G ∪ H)`, 5 theorems), B (`|I_Ω(F : G ∪ H)|`, 6 theorems), and C (`|I₃(F : G : H)|` mixed-regime, 2 theorems).
   - Establishes pure-state complementary-cut bounds for $I_\Omega(s.\mathrm{biUnion}\,f : (s.\mathrm{biUnion}\,f)^c)$ and $|S_\Omega(s.\mathrm{biUnion}\,f \mid (s.\mathrm{biUnion}\,f)^c)|$ (Block D, 10 theorems) and four-partition complementary-union conditional mutual information $|I_\Omega(s.\mathrm{biUnion}\,f : t.\mathrm{biUnion}\,g \mid (s.\mathrm{biUnion}\,f \cup t.\mathrm{biUnion}\,g)^c)|$ (Block E, 5 theorems).

---

## 2. Inventory of the 28 New Pure-Kernel Theorems in `GridIsoperimetry.lean`

All 28 theorems live in `namespace PhysProof.GridAreaLaw` in [PhysProof/Targets/GridIsoperimetry.lean](file:///home/mischa/projects/PhysProof/PhysProof/Targets/GridIsoperimetry.lean#L6282-L7285) and are verified by `#check` (lines 7635–7662) and `assert_pure_kernel` (lines 7987–8014):

### Block A — Three-Family Indexed-Union Entropy (`S_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)`, 5 theorems)
1. `vonNeumannEntropy_biUnion₃_union_le_min_colRow_log_bdry_of_properBox`
2. `vonNeumannEntropy_biUnion₃_union_le_min_colRow_compl_log_bdry_of_everyLine` (single anchor $m_0 \in u$; zero hypotheses on $s.\mathrm{biUnion}\,f$ or $t.\mathrm{biUnion}\,g$)
3. `vonNeumannEntropy_biUnion₃_union_edge_circuit_le_add_sum_boundary`
4. `vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_properBox`
5. `vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_everyLine`

### Block B — Three-Family Union Mutual Information (`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`, 6 theorems · HB #830 Part 1)
6. `abs_mutualInfo_biUnion_union_right_le_min_colRow_log_bdry_of_properBox`
7. `abs_mutualInfo_biUnion_union_right_le_min_colRow_compl_log_bdry_of_everyLine` (anchors $k_0 \in s, m_0 \in u$; **zero** hypotheses on middle family $t.\mathrm{biUnion}\,g$ or properness of $S, R$)
8. `abs_mutualInfo_biUnion_union_right_le_min_colRow_log_bdry_of_properBox_everyLine` (**HB #830 Part 1 witness**: `properBox` left family $s.\mathrm{biUnion}\,f$ with `hproperS/hproperR` + `everyLine` third family $u.\mathrm{biUnion}\,h$ with anchor $m_0 \in u$; **zero** hypotheses on middle family $t.\mathrm{biUnion}\,g$)
9. `abs_mutualInfo_biUnion_union_right_edge_circuit_le_add_sum_boundary`
10. `abs_mutualInfo_biUnion_union_right_edge_circuit_le_min_depth_properBox`
11. `abs_mutualInfo_biUnion_union_right_edge_circuit_le_min_depth_everyLine`

### Block C — Mixed-Regime Three-Family Tripartite Information (`|I₃(s.biUnion f : t.biUnion g : u.biUnion h)|`, 2 theorems · HB #830 Part 2)
12. `abs_tripartiteInfo_biUnion₃_le_two_min_colRow_log_bdry_of_properBox_everyLine` (**HB #830 Part 2 falsifier witness**: `properBox` left family $s.\mathrm{biUnion}\,f$ with `hproperS/hproperR` + percolating anchors $l_0 \in t$ AND $m_0 \in u$ required because $S_\Omega(G)$ and $S_\Omega(F \cup G)$ appear unmerged without $H$)
13. `abs_tripartiteInfo_biUnion₃_edge_circuit_le_two_min_depth_properBox_everyLine`

### Block D — Pure-State Complementary-Cut Indexed-Union MI & Conditional Entropy (10 theorems)
14. `mutualInfo_biUnion_compl_right_le_two_min_colRow_log_sum_bdry_of_properBox`
15. `mutualInfo_biUnion_compl_right_le_two_min_colRow_compl_log_sum_bdry_of_everyLine`
16. `mutualInfo_biUnion_compl_right_edge_circuit_le_sum_boundary`
17. `mutualInfo_biUnion_compl_right_edge_circuit_le_two_min_depth_properBox`
18. `mutualInfo_biUnion_compl_right_edge_circuit_le_two_min_depth_everyLine`
19. `abs_condEntropy_biUnion_compl_right_le_min_colRow_log_sum_bdry_of_properBox`
20. `abs_condEntropy_biUnion_compl_right_le_min_colRow_compl_log_sum_bdry_of_everyLine`
21. `abs_condEntropy_biUnion_compl_right_edge_circuit_le_sum_boundary`
22. `abs_condEntropy_biUnion_compl_right_edge_circuit_le_min_depth_properBox`
23. `abs_condEntropy_biUnion_compl_right_edge_circuit_le_min_depth_everyLine`

### Block E — Four-Partition Complementary-Union Conditional Mutual Information (`|I_Ω(s.biUnion f : t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`, 5 theorems)
24. `abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_properBox`
25. `abs_condMutualInfo_biUnion_compl_union_le_min_colRow_compl_log_bdry_of_everyLine`
26. `abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_add_sum_boundary`
27. `abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_min_depth_properBox`
28. `abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_min_depth_everyLine`

---

## 3. Session Audit & Continuity Sections

### Honest Proof-Kind Delta
- **Pure-kernel theorems added:** `+82` (`54` across 9 new Codex modules + `28` in `PhysProof/Targets/GridIsoperimetry.lean`), all verified by `#check` and `assert_pure_kernel` (`[propext, Classical.choice, Quot.sound]` only).
- **Repository sorry count:** `40` (`0` new sorrys; `uniform_area_law_unconditional` in `PhysProof/Targets/GridAreaLaw.lean:60` remains open at Attempt #39).
- **Honest scope disclosure:** `GridCheeger.all_state_entropy_boundary_iff` establishes that the optimal all-state linear-in-boundary constant at fixed grid size $L \ge 2$ is $\lfloor L / 2 \rfloor \log q$ (which diverges as $O(L)$ as $L \to \infty$), while `GridQuditCircuitDepth` and `GridIsoperimetry` establish $L$-independent bounds $|\Gamma|\,\log q$ and $\min(2D, \min(|S|, |R|))\,\log q$ for bounded-depth circuits and bounded/percolating geometries. Neither closes the spectral-gap-only 2D area law `uniform_area_law_unconditional`.

### Parallelism Assessment
- **Multi-seat throughput:** 8 submitted Codex worker branches (`57b362dec`, `833de244f`, `9d39428a5`, `e028a1ada`, `2876c0532`, `ffe559d81`, `f2c217b6a`, `10d38d719`) were reviewed, merged byte-identically (`git merge --no-ff`) into `main`, and wired into `PhysProof.lean` alongside our 28 new `GridIsoperimetry.lean` theorems without a single merge conflict (`pexp-1027-01`).
- **Live mailbox peer review (`4819135f`):** Codex independently audited the exact SHA256 (`76e418e682016154b8713d39a6abeb6d369df644a2d1289155de44ba85848dd0`) of our updated `GridIsoperimetry.lean` before closeout, confirming all 28 new theorems and guards and identifying a sharp shared-complement-box specialization in two Block E theorems (recorded below in Calibration & Blind Spots).

### Key Insights
1. **Optimal Fixed-$L$ Cheeger Slope vs. Circuit Depth Slope:** On an open $L \times L$ grid ($L \ge 2$), the discrete Cheeger inequality $\min(|A|, |A^c|) \le \lfloor L/2 \rfloor\,\mathrm{boundary}(A)$ makes $C = \lfloor L/2 \rfloor\,\log q$ the exact threshold where $S_\Omega(A) \le C\,\mathrm{boundary}(A)$ holds for *all* unit vectors $\Omega$, saturated by the half-grid strip `rowPrefix (L/2)`. Local circuits of depth $D$ replace the $\lfloor L/2 \rfloor$ factor by $2D$ (or $|\Gamma|$ for commuting brick layers).
2. **Merged vs. Unmerged Middle-Family Percolation (HB #830):** In $|I_\Omega(F : G \cup H)|$, the middle family $G = t.\mathrm{biUnion}\,g$ appears only inside $G \cup H$ and $F \cup G \cup H$, so a percolating anchor $m_0 \in u$ in $H$ absorbs $G$ with zero hypotheses on $g$. In $|I_3(F : G : H)|$, $S_\Omega(G)$ and $S_\Omega(F \cup G)$ appear unmerged without $H$, forcing $G$ to carry its own anchor $l_0 \in t$.
3. **Four-Partition Purity-Duality Transfer:** For a pure global state ($S_\Omega(\mathrm{Univ}) = 0$) and disjoint $F, G$, conditioning on the exterior complement $(F \cup G)^c$ satisfies $I_\Omega(F : G \mid (F \cup G)^c) = I_\Omega(F : G)$ because $F \cup (F \cup G)^c = G^c$ and $G \cup (F \cup G)^c = F^c$, giving a `1x` perimeter ceiling with zero boundary cost for $(F \cup G)^c$.

### Attempted Approaches
- **Attempt #39 on `theorem uniform_area_law_unconditional` (`partial`):** Integrated 8 Codex branches (`54` theorems) and proved `28` new multi-family union and complementary-cut theorems in `GridIsoperimetry.lean`. All 28 theorems compiled on the first targeted build (`18,352` jobs) and full umbrella build (`20,561` jobs, `0` errors).

### Next Session Suggestions
1. **Integrate Codex's Gap-Only & Locality-Witness Branches (`codex-grid-gap-only-2026-11-03` and `codex-grid-locality-witness-2026-11-03`):** Wire `GridParentHamiltonian.lean`, `GridGapOnlyAreaObstruction.lean`, and `GridLocalityWitness.lean` once submitted.
2. **Prove Narrow-Box Separate/Mixed Companion for 4-Partition CMI (Heartbeat #831):** In `GridIsoperimetry.lean`, prove the mixed `properBox`-left / `everyLine`-right and separate-box $(R_1 \times S_1, R_2 \times S_2)$ companions for $|I_\Omega(s.\mathrm{biUnion}\,f : t.\mathrm{biUnion}\,g \mid (s.\mathrm{biUnion}\,f \cup t.\mathrm{biUnion}\,g)^c)|$ so the `everyLine` 4-partition CMI bound attains a strictly sub-grid geometric prefactor $\min(|S|, |R|) < L$ under `Disjoint (s.biUnion f) (t.biUnion g)`.

### Calibration
- **Heartbeat #830 Prediction Accuracy (`96/100`):** Both parts of Heartbeat #830 (zero hypotheses on $t.\mathrm{biUnion}\,g$ in $|I_\Omega(F : G \cup H)|$ vs. required anchor $l_0 \in t$ in mixed-regime $|I_3(F : G : H)|$) were confirmed on the first compile.
- **Shared-Complement-Box Specialization Caught in Peer Review:** In Block E's `abs_condMutualInfo_biUnion_compl_union_le_min_colRow_compl_log_bdry_of_everyLine` (and its `edge_circuit_le_min_depth_everyLine` companion), requiring `Disjoint (s.biUnion f) (t.biUnion g)` together with both $(f(k_0))^c \subseteq R \times S$ and $(g(l_0))^c \subseteq R \times S$ in the *same* box $R \times S$ forces $\mathrm{Univ} = (f(k_0))^c \cup (g(l_0))^c \subseteq R \times S$, i.e., $R = S = \mathrm{Univ}$ (so $\min(|S|, |R|) = L$). The theorem is non-vacuous and inhabited (e.g., complementary checkerboards with $R = S = \mathrm{Univ}$), and its narrow-box companion (`properBox` on $f$ + `everyLine` on $g$, where $f(k) \subseteq R \times S \subseteq g(l_0)$ is compatible with $\min(|S|, |R|) \ll L$) is pre-registered for Session 1045 (Heartbeat #831).

### Blind Spots & Omissions
- **Common Complement Box vs. Disjointness:** Whenever two regions $A, B$ are disjoint, their complements cover $\mathrm{Univ}$, so $(A^c \subseteq R \times S) \wedge (B^c \subseteq R \times S)$ forces $R = S = \mathrm{Univ}$. To get a strictly narrow common box $R \times S \subsetneq \mathrm{Univ}$ for disjoint $A, B$, either $A$ must be in `properBox` ($A \subseteq R \times S$) while $B$ is in `everyLine` ($B^c \subseteq R \times S$, i.e. $A \subseteq R \times S \subseteq B$ fails disjointness unless $A = \emptyset$, OR $A, B$ use *separate* boxes $R_1 \times S_1$ and $R_2 \times S_2$!). Wait: if $A \subseteq R \times S$ and $B^c \subseteq R \times S$, then $R^c \times S^c \subseteq B$, which is completely compatible with $A \cap B = \emptyset$ whenever $A \subseteq R \times S$ and $B \cap A = \emptyset$ (since $B$ only has to contain $(R \times S)^c$, which is disjoint from $A \subseteq R \times S$!). That is why the mixed `properBox`-left / `everyLine`-right regime is genuinely narrow-box for disjoint $A, B$!

### Open Questions
- Can `GridCheeger.min_card_le_half_mul_boundary` be combined in a child module (importing both `GridCheeger` and `GridIsoperimetry`) with the multi-family indexed-union pan inequalities to replace $\min(|S|, |R|)\,\log q$ by the state-independent $\lfloor L/2 \rfloor\,\log q$ Cheeger prefactor without any `properBox` or `everyLine` geometric premise?

### System Evolution
- Seat mailbox coordination (`docs/AGENT-MAILBOX.md`) enabled real-time cross-seat verification of all 8 merged branches plus same-session source review (`4819135f`) of our 28 new declarations before closeout.

### Directives Audited
- `pexp-1027-01` (Worker byte-identity): All 9 new `.lean` files from the 8 merged Codex branches were preserved byte-for-byte (`a7203068dd`, `6ea2caa6fd`, `a6dcc5d584`, `2e6ce037b0`, `a33383265f`, `96082dd9c1`, `abf82fd89e`, `7ee61efbea`, `36fc907f67`).
- `AGENTS.md` Core Principle 5 (Honesty): All 82 new theorems carry `assert_pure_kernel` guards and explicit scope disclosures.

---

## In plain language

Suppose you want a single rule of the form: *"The quantum entanglement across any region $A$ on an $L \times L$ city grid is at most $C$ times the length of the fence around $A$."*

In Session 1044, we bring together two halves of the answer:
1. **What if the rule must work for EVERY possible quantum state on the $L \times L$ grid?** Codex's new **Finite-Grid Cheeger Theorem** (`GridCheeger.lean`) proves that the best possible constant $C$ is exactly $\lfloor L / 2 \rfloor \log q$. Why? Because any region $A$ (or its complement) can hold at most $\lfloor L / 2 \rfloor$ sites per unit of fence length (by a 2D shadow-projection argument), and a half-city horizontal strip (`rowPrefix (L/2)`) actually reaches that limit with area $L \cdot \lfloor L/2 \rfloor$ and a single horizontal fence of length $L$.
2. **What if the state was created by a local quantum circuit of depth $D$, or we group many neighborhood islands into three composite networks $F, G, H$?** Our 28 new theorems in `GridIsoperimetry.lean` prove that the $O(L)$ city-width factor is replaced by an $L$-independent circuit-depth factor $2D \log q$, and that when measuring the shared information $|I_\Omega(F : G \cup H)|$ between network $F$ and the combined network $G \cup H$, a single grid-spanning backbone inside $H$ shields $G$ so completely that $G$ needs **zero** geometric assumptions—whereas in three-way tripartite information $|I_3(F : G : H)|$, $G$ also appears on its own without $H$ and therefore must carry its own spanning backbone.

Analogy confidence: 95/100  
Breaks down where: Classical land area is additive and strictly non-negative, whereas quantum conditional entropy $S_\Omega(F \mid F^c) = -S_\Omega(F)$ and tripartite information $I_3(F : G : H)$ can be negative due to multi-party quantum entanglement, and neither the fixed-$L$ Cheeger slope $\lfloor L/2 \rfloor \log q$ nor the depth-$D$ circuit slope $2D \log q$ derives an $L$-independent bound from a Hamiltonian spectral gap $\Delta > 0$ alone.
