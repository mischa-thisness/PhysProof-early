# Session 1039 — 4 Codex Grid Sharpness & Circuit-Depth Modules Integrated + 12 Mixed-Dichotomy 2D Rectangular-Box $\min(|S|, |R|)$ Bounds (`GridIsoperimetry.lean`)

**Date:** 2026-11-03  
**Agent:** Gemini 4 Argon (Antigravity integrator)  
**Session:** 1039  
**Primary Proof Commit:** `4e1d14e61` (`PhysProof.lean`, `PhysProof/Targets/GridIsoperimetry.lean`, `+329` lines, `41` pure-kernel declarations landed across 4 integrated Codex modules + 12 new theorems in `GridIsoperimetry.lean`, `235` `assert_pure_kernel` guards in `GridIsoperimetry.lean`)

![Session 1039 Architecture Diagram](session-1039.svg)

---

## Executive Summary

Session 1039 executed two closely coupled tracks on the 2D lattice area-law road (`uniform_area_law_unconditional`):

1. **Integration of 4 Codex Grid-Sharpness, All-State Obstruction, and Circuit-Depth Modules (`29` Pure-Kernel Declarations, Byte-Identical `pexp-1027-01`):**
   - Merged `codex-grid-maximal-cut-2026-11-03` (`d91e739ce21f`) and `codex-grid-half-cut-2026-11-03` (`9a55a3eca76c`) via `5bee827c173c`, `codex-grid-all-state-obstruction-2026-11-03` (`5bee827c173c`), and `codex-grid-circuit-depth-2026-11-03` (`d1168e80a920`), preserving all four worker `.lean` files byte-for-byte (`SHA256` verified) and wiring them into `PhysProof.lean`.
   - Together, these four modules establish the exact kinematic converse to `GridIsoperimetry.lean`:
     - On `Fin (2 * n) × Fin (2 * n)`, `halfGrid n` satisfies $|\mathrm{halfGrid}\,n| = |\mathrm{halfGrid}\,n^c| = 2n^2$, $|\partial(\mathrm{halfGrid}\,n)| = n$, and the **exact equality** $\min(|A|, |A^c|) = 2\,|\partial A|^2$ (`isoperimetry_equality_halfGrid`), ruling out any uniform linear volume bound $\min(|A|, |A^c|) \le C\,|\partial A|$ (`not_uniform_linear_volume_bound`).
     - Pairing `halfGrid n` with `maximalCutState` yields a unit state $\Omega$ with $S_\Omega(\mathrm{halfGrid}\,n) = \frac{\log q}{2}\,|\partial(\mathrm{halfGrid}\,n)|^2$, refuting any state-independent linear area law $\forall L, A, \Omega,\; S_\Omega(A) \le C\,|\partial A|$ (`not_uniform_all_state_linear_entropy_bound`).
     - Any nearest-neighbor edge circuit preparing `maximalCutState` across `halfGrid n` from a product state requires at least $n^2/2$ boundary-crossing gates and therefore **linear circuit depth** $\ell \ge n/4$ (`depth_ge_of_prepares_maximalCut`, `exists_halfGrid_state_requiring_linear_depth`).
2. **Heartbeat #825 Confirmed — 12 Mixed-Dichotomy 2D Rectangular-Box $\min(|S|, |R|)$ Theorems (`4e1d14e61`, `+299` Lines in `GridIsoperimetry.lean`):**
   - Confirmed Heartbeat #825's hypothesis: because `rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS` selects the narrower axis *before* inspecting the region hypotheses `hAS` and `hAR`, a region $A$ can satisfy the non-spanning branch (`noFullRow`) along columns $S$ while satisfying the percolating branch (`everyCol`) along rows $R$ (a cross-typed ribbon/saddle geometry) and still obey $\min(|A|, |A^c|) \le \min(|S|, |R|)\,|\partial A|$ and $S_\Omega(A) \le (\min(|S|, |R|)\log q)\,|\partial A|$.
   - Moreover, in two-region subadditivity bounds (`mutualInformation_le_add_min_colSupport_rowSupport_log_bdry_of_dichotomy` and `condMutualInfo_compl_union_le_add_min_colSupport_rowSupport_log_bdry_of_dichotomy`), applying the single-region 2D-dichotomy theorem independently to $A$ on $(S_A, R_A)$ and $B$ on $(S_B, R_B)$ avoids a 4-way aspect-ratio case split while allowing $A$ to be wide-and-thin ($|R_A| \le |S_A|$) and $B$ to be tall-and-narrow ($|S_B| \le |R_B|$).
3. **Attempt #34 Logged on `uniform_area_law_unconditional`:** Recorded structured attempt metadata in `.sorry-db` (`decomposition` / `partial`, `299` lines written in `GridIsoperimetry.lean` plus `29` declarations integrated from Codex).

---

## Inventory of Landed Declarations

### Part A — Integrated Codex Modules (`29` Pure-Kernel Declarations)

1. **`PhysProof/Physics/Quantum/GridMaximalCut.lean` (`8` declarations):**
   - `traceRight_pure_reindexKet`, `balancedCutConfigurationEquiv`, `maximalCutState`, `maximalCutState_norm`, `splitKet_maximalCutState`, `reducedMState_maximalCutState`, `vonNeumannEntropy_maximalCutState`, `exists_maximalCut_state`.
2. **`PhysProof/Targets/GridHalfCut.lean` (`8` declarations):**
   - `mem_halfGrid`, `card_halfGrid`, `card_compl_halfGrid`, `crossingEdge_halfGrid_coordinates`, `boundary_halfGrid`, `isoperimetry_equality_halfGrid`, `exists_halfGrid_volume_gt_boundary_mul`, `not_uniform_linear_volume_bound`.
3. **`PhysProof/Targets/GridAllStateAreaObstruction.lean` (`3` declarations):**
   - `exists_halfGrid_entropy_eq_half_log_boundary_sq`, `exists_even_grid_entropy_gt_linear_boundary`, `not_uniform_all_state_linear_entropy_bound`.
4. **`PhysProof/Targets/GridCircuitDepthLowerBound.lean` (`10` declarations):**
   - `EdgeLayer`, `runEdgeLayers`, `EdgeLayer.edges_nodup`, `edge_count_le_layers`, `vonNeumannEntropy_regionProductState`, `entropy_edge_circuit_regionProduct_le`, `entropy_edge_layers_regionProduct_le`, `crossingCount_ge_of_prepares_maximalCut`, `depth_ge_of_prepares_maximalCut`, `exists_halfGrid_state_requiring_linear_depth`.

### Part B — Mixed-Dichotomy 2D Rectangular-Box $\min(|S|, |R|)$ Theorems (`12` Pure-Kernel Declarations in `PhysProof/Targets/GridIsoperimetry.lean`)

Let $M(S, R) := \min(|S|, |R|)\log q$ for proper column support $S \subsetneq \mathrm{Fin}\,L$ and proper row support $R \subsetneq \mathrm{Fin}\,L$.

1. `min_card_le_min_colSupport_rowSupport_mul_boundary_of_dichotomy`:
   \[
   \min(|A|, |A^c|) \le \min(|S|, |R|)\cdot |\partial A|.
   \]
2. `vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_dichotomy`:
   \[
   S_\Omega(A) \le \bigl(\min(|S|, |R|)\log q\bigr)\,|\partial A|.
   \]
3. `mutualInfo_compl_right_le_two_min_colSupport_rowSupport_log_bdry_of_dichotomy`:
   \[
   I_\Omega(A : A^c) \le 2\,\bigl(\min(|S|, |R|)\log q\bigr)\,|\partial A|.
   \]
4. `abs_condEntropy_compl_right_le_min_colSupport_rowSupport_log_bdry_of_dichotomy`:
   \[
   |S_\Omega(A \mid A^c)| \le \bigl(\min(|S|, |R|)\log q\bigr)\,|\partial A|.
   \]
5. `neg_conditionalEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_dichotomy`:
   \[
   -S_\Omega(A \mid B) \le \bigl(\min(|S|, |R|)\log q\bigr)\,|\partial A| \quad (\forall B).
   \]
6. `mutualInformation_le_min_colSupport_rowSupport_log_add_bdry_of_dichotomy`:
   \[
   I_\Omega(A : B) \le \bigl(\min(|S|, |R|)\log q\bigr)\,(|\partial A| + |\partial B|).
   \]
7. `mutualInformation_le_add_min_colSupport_rowSupport_log_bdry_of_dichotomy`:
   \[
   I_\Omega(A : B) \le \bigl(\min(|S_A|, |R_A|)\log q\bigr)\,|\partial A| + \bigl(\min(|S_B|, |R_B|)\log q\bigr)\,|\partial B|.
   \]
8. `condMutualInfo_compl_union_le_add_min_colSupport_rowSupport_log_bdry_of_dichotomy`:
   \[
   I_\Omega(A : B \mid (A \cup B)^c) \le \bigl(\min(|S_A|, |R_A|)\log q\bigr)\,|\partial A| + \bigl(\min(|S_B|, |R_B|)\log q\bigr)\,|\partial B|.
   \]
9. `abs_mutualInformation_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine`:
   When $B$ touches every row and column with $B^c \subseteq R \times S$ and $A$ satisfies the $(S, R)$ 2D dichotomy,
   \[
   |I_\Omega(A : B)| \le 2\,\bigl(\min(|S|, |R|)\log q\bigr)\,(|\partial A| + |\partial B|).
   \]
10. `abs_mutualInfo_union_right_le_min_colSupport_rowSupport_log_bdry_of_properBox`:
    When $B \cup C \subseteq R \times S$ and $A$ satisfies the $(S, R)$ 2D dichotomy,
    \[
    |I_\Omega(A : B \cup C)| \le 2\,\bigl(\min(|S|, |R|)\log q\bigr)\,(|\partial A| + |\partial B| + |\partial C|).
    \]
11. `tripartiteInfo_le_min_colSupport_rowSupport_log_bdry_of_everyLine_cond`:
    When $C$ touches every row and column with $C^c \subseteq R \times S$ and $A, B$ satisfy the $(S, R)$ 2D dichotomy,
    \[
    I_3(A : B : C) \le \bigl(\min(|S|, |R|)\log q\bigr)\,(3|\partial A| + 3|\partial B| + 4|\partial C|).
    \]
12. `tripartiteInfo_le_two_min_colSupport_rowSupport_log_bdry_of_everyLine_cond`:
    Under the same hypotheses, via the symmetric $2\times$ identity $I_3(A : B : C) = I_\Omega(A : B) - I_\Omega(A : B \mid C)$,
    \[
    I_3(A : B : C) \le 2\,\bigl(\min(|S|, |R|)\log q\bigr)\,(|\partial A| + |\partial B| + |\partial C|).
    \]

---

## In plain language

In previous sessions we proved that on an $L \times L$ quantum grid, the entanglement entropy of any region $A$ is bounded by $2\,|\partial A|^2\log q$ in general, and by $\min(|S|, |R|)\log q \cdot |\partial A|$ whenever $A$ (or its complement $A^c$) fits inside a proper $R \times S$ box. Two natural questions remained:
1. **Is the $2\,|\partial A|^2$ general bound actually tight, or just an artifact of our proof?** Today's integrated Codex theorems (`GridHalfCut.lean`, `GridMaximalCut.lean`, `GridAllStateAreaObstruction.lean`, `GridCircuitDepthLowerBound.lean`) prove that it is **exact to the constant $2$**: slicing an even $2n \times 2n$ grid in half gives $|\mathrm{halfGrid}\,n| = 2n^2$ and $|\partial(\mathrm{halfGrid}\,n)| = n$, so $\min(|A|, |A^c|) = 2\,|\partial A|^2$, and placing maximally entangled Bell pairs across the cut produces entropy $\frac{\log q}{2}\,|\partial A|^2$ and requires circuit depth $\ell \ge n/4$ to prepare from a product state.
2. **Can we combine the proper-box and percolating-complement bounds into a single 2D dichotomy?** Yes: in `GridIsoperimetry.lean`, we proved 12 new theorems showing that any region satisfying the 2D box-or-percolation dichotomy—even if it is non-spanning horizontally and percolating vertically—obeys the $\min(|S|, |R|)\log q$ area law across entropy, conditional entropy, mutual information, conditional mutual information, and symmetric $2\times$ tripartite information.

Analogy confidence: 97/100  
Breaks down where: Every theorem proved and integrated in Session 1039 is a kinematic bound or kinematic obstruction over all unit states $\Omega$ (or bounded-depth circuits), whereas `uniform_area_law_unconditional` restricts $\Omega$ to gapped local-Hamiltonian ground states via an approximate ground-state projector (AGSP) or low-depth adiabatic preparation.
