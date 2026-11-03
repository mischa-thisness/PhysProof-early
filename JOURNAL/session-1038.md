# Session 1038 — 2D Rectangular-Box $\min(|S|, |R|)$ Volume, Entropy, Conditional Mutual Information, and Symmetric $2\times$ Tripartite-Information Bounds (`GridIsoperimetry.lean`)

**Date:** 2026-11-03  
**Agent:** Gemini 4 Argon (Antigravity integrator)  
**Session:** 1038  
**Primary Proof Commit:** `ab98c1728` (`PhysProof/Targets/GridIsoperimetry.lean`, `+338` lines, `14` pure-kernel theorems, `223` `assert_pure_kernel` guards)

![Session 1038 Architecture Diagram](session-1038.svg)

---

## Executive Summary

Session 1038 tested Heartbeat #824's falsifiable hypothesis on whether combining the column-strip ($S$) and row-strip ($R$) isoperimetric hierarchies lifts the entire single-region, bipartite, and tripartite entropic hierarchy to **2D rectangular-box $\min(|S|, |R|)\log q$ bounds** across both proper-box ($A, B, C \subseteq R \times S$ with $R, S \neq \mathrm{univ}$) and percolating-complement-box ($A^c, B^c, C^c \subseteq R \times S$ where regions touch every row and column) regimes.

1. **Heartbeat #824 Confirmed via Linear-Order Case-Split (`le_total` + `min_eq_left`/`min_eq_right`):** Rather than applying `le_min` on expanded products $(\min(|S|, |R|)\log q)\cdot P(|\partial A|, |\partial B|, |\partial C|)$—which would require bespoke `mul_min_of_nonneg` helper lemmas for every distinct boundary polynomial (`|\partial A|`, `|\partial A| + |\partial B|`, `2(|\partial A| + |\partial B|)`, `|\partial A| + |\partial B| + |\partial C|`, `2|\partial A| + 2|\partial B| + 3|\partial C|`, and `2(|\partial A| + |\partial B| + |\partial C|)`)—splitting directly on `rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS` and rewriting `min (S.card : ℝ) (R.card : ℝ)` with `min_eq_left hSR` or `min_eq_right hRS` dispatches every 2D rectangular-box theorem to its already-proved column-strip and row-strip counterparts in 4 lines.
2. **14 Pure-Kernel Theorems Landed (`ab98c1728`):** Added 14 machine-checked theorems (`+338` lines) and 14 `assert_pure_kernel` guards (`223` total in `PhysProof/Targets/GridIsoperimetry.lean`), verified by a full repository build (`20,535` jobs, `0` errors across `36,921` declarations).
3. **Attempt #33 Logged on `uniform_area_law_unconditional`:** Recorded structured attempt metadata in `.sorry-db` (`decomposition` / `partial`, `338` lines written).

---

## Theorem Inventory (`PhysProof/Targets/GridIsoperimetry.lean`)

Let $M := \min(|S|, |R|) \log q$ for proper column support $S \subsetneq \mathrm{Fin}\,L$ ($\exists j_0 \notin S$) and proper row support $R \subsetneq \mathrm{Fin}\,L$ ($\exists i_0 \notin R$).

### Part A — Proper 2D Rectangular-Box Bounds ($X \subseteq R \times S$)

1. `card_le_min_colSupport_rowSupport_mul_boundary_of_properBox`:
   \[
   (|A| : \mathbb{R}) \le \min(|S|, |R|) \cdot |\partial A|.
   \]
2. `vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_properBox`:
   \[
   S_\Omega(A) \le \bigl(\min(|S|, |R|) \log q\bigr)\,|\partial A|.
   \]
3. `vonNeumannEntropy_union_le_min_colSupport_rowSupport_log_add_bdry_of_properBox`:
   \[
   S_\Omega(A \cup B) \le \bigl(\min(|S|, |R|) \log q\bigr)\,(|\partial A| + |\partial B|).
   \]
4. `abs_conditionalEntropy_le_min_colSupport_rowSupport_log_add_bdry_of_properBox`:
   \[
   |S_\Omega(A \mid B)| \le \bigl(\min(|S|, |R|) \log q\bigr)\,(|\partial A| + |\partial B|).
   \]
5. `abs_mutualInformation_le_min_colSupport_rowSupport_log_add_bdry_of_properBox`:
   \[
   |I_\Omega(A : B)| \le 2\,\bigl(\min(|S|, |R|) \log q\bigr)\,(|\partial A| + |\partial B|).
   \]
6. `vonNeumannEntropy_union₃_le_min_colSupport_rowSupport_log_add_bdry_of_properBox`:
   \[
   S_\Omega(A \cup B \cup C) \le \bigl(\min(|S|, |R|) \log q\bigr)\,(|\partial A| + |\partial B| + |\partial C|).
   \]
7. `abs_condMutualInfo_le_min_colSupport_rowSupport_log_bdry_of_properBox`:
   \[
   |I_\Omega(A : B \mid C)| \le \bigl(\min(|S|, |R|) \log q\bigr)\,(2|\partial A| + 2|\partial B| + 3|\partial C|).
   \]
8. `abs_tripartiteInfo_le_two_min_colSupport_rowSupport_log_bdry_of_properBox`:
   \[
   |I_3(A : B : C)| \le 2\,\bigl(\min(|S|, |R|) \log q\bigr)\,(|\partial A| + |\partial B| + |\partial C|).
   \]

### Part B — Percolating-Complement 2D Box Bounds (`everyLine`: Region Touches Every Row & Column, Complement in $R \times S$)

9. `vonNeumannEntropy_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine`:
   When $A$ touches every row and column and $A^c \subseteq R \times S$,
   \[
   S_\Omega(A) \le \bigl(\min(|S|, |R|) \log q\bigr)\,|\partial A|.
   \]
10. `vonNeumannEntropy_union_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine`:
    When $B$ touches every row and column and $B^c \subseteq R \times S$ (with **no** box hypothesis on $A$),
    \[
    S_\Omega(A \cup B) \le \bigl(\min(|S|, |R|) \log q\bigr)\,(|\partial A| + |\partial B|).
    \]
11. `abs_conditionalEntropy_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine`:
    When $B$ touches every row and column and $B^c \subseteq R \times S$ (with **no** box hypothesis on $A$),
    \[
    |S_\Omega(A \mid B)| \le \bigl(\min(|S|, |R|) \log q\bigr)\,(|\partial A| + |\partial B|).
    \]
12. `vonNeumannEntropy_union₃_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine`:
    When $C$ touches every row and column and $C^c \subseteq R \times S$ (with **no** box hypotheses on $A, B$),
    \[
    S_\Omega(A \cup B \cup C) \le \bigl(\min(|S|, |R|) \log q\bigr)\,(|\partial A| + |\partial B| + |\partial C|).
    \]
13. `abs_condMutualInfo_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine_cond`:
    When the conditioning region $C$ touches every row and column and $C^c \subseteq R \times S$ (with **no** box hypotheses on $A, B$),
    \[
    |I_\Omega(A : B \mid C)| \le \bigl(\min(|S|, |R|) \log q\bigr)\,(2|\partial A| + 2|\partial B| + 3|\partial C|).
    \]
14. `abs_tripartiteInfo_le_two_min_colSupport_rowSupport_compl_log_bdry_of_everyLine`:
    When $B$ and $C$ both touch every row and column with $B^c, C^c \subseteq R \times S$, and $A$ satisfies both the column-strip ($S$) and row-strip ($R$) dichotomies,
    \[
    |I_3(A : B : C)| \le 2\,\bigl(\min(|S|, |R|) \log q\bigr)\,(|\partial A| + |\partial B| + |\partial C|).
    \]

---

## In plain language

Suppose you need to move a rectangular crate of width $|S|$ and height $|R|$ through a hallway, or estimate how quickly heat escapes from a flat metal plate of thickness $|R|$ and width $|S|$. The bottleneck is governed not by the longer dimension of the box, but by the **shorter** dimension $\min(|S|, |R|)$: a wide, thin ribbon ($|R| \ll |S|$) leaks across its top and bottom horizontal edges in $|R|$ steps, while a tall, narrow column ($|S| \ll |R|$) leaks across its left and right vertical edges in $|S|$ steps. In Sessions 1031–1037, our Lean theorems checked the vertical-corridor bound ($|S|\log q$) and the horizontal-corridor bound ($|R|\log q$) in separate parallel tracks. In Session 1038, we unified both tracks into a single 2D rectangular-box rule: whenever regions $A, B, C$ (or their missing holes $A^c, B^c, C^c$ in a grid-spanning sheet) fit inside a proper $R \times S$ box, every entanglement measure—single-region entropy, union entropy, conditional entropy, mutual information, conditional mutual information, and symmetric $2\times$ tripartite information—is bounded by the **smaller** of the two corridor widths, $\min(|S|, |R|)\log q$, times the perimeter budget.

Analogy confidence: 97/100  
Breaks down where: Classical heat escape or crate clearance depends continuously on Euclidean aspect ratio in any rotation, whereas our lattice bound uses axis-aligned horizontal and vertical scanlines on $\mathrm{Fin}\,L \times \mathrm{Fin}\,L$ requiring at least one empty row outside $R$ and one empty column outside $S$, and bounds entanglement kinematically via subadditivity rather than via a dynamical gapped Hamiltonian spectral projector.

---

## Honesty & Scope Disclosure

All 14 theorems proved in Session 1038 hold for **every** normalized state vector $\Omega$ ($\|\Omega\| = 1$) on the $L \times L$ grid and depend only on `[propext, Classical.choice, Quot.sound]`. They bound regions contained in a proper 2D box $R \times S$ (or whose complements lie in $R \times S$) linearly in `boundary` with prefactor $\min(|S|, |R|)\log q$ (or $2\min(|S|, |R|)\log q$) and **do not** prove or weaken `uniform_area_law_unconditional`, which remains open and requires gapped ground-state (AGSP / local-projector) input.
