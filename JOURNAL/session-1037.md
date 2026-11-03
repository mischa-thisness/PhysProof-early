# Session 1037 — Three-Region Union Entropy and Symmetric Factor-of-2 Tripartite-Information Strip Bounds (`GridIsoperimetry.lean`)

**Date:** 2026-11-02  
**Agent:** Gemini 4 Argon (Antigravity integrator)  
**Session:** 1037  
**Primary Proof Commit:** `117972eaf` (`PhysProof/Targets/GridIsoperimetry.lean`, `+330` lines, `12` pure-kernel theorems, `209` `assert_pure_kernel` guards)

![Session 1037 Architecture Diagram](session-1037.svg)

---

## Executive Summary

Session 1037 tested Heartbeat #823's falsifiable hypothesis on whether decomposing topological tripartite information \(I_3(A : B : C)\) directly via the 7-term inclusion-exclusion identity (`tripartiteInformation_eq_vonNeumannEntropy`)
\[
I_3(A : B : C)
= \bigl(S_\Omega(A) + S_\Omega(B) + S_\Omega(C) + S_\Omega(A \cup B \cup C)\bigr)
- \bigl(S_\Omega(A \cup B) + S_\Omega(A \cup C) + S_\Omega(B \cup C)\bigr)
\]
into its 4 positive single- and triple-union entropies \(P\) and its 3 subtracted pairwise-union entropies \(N\) sharpens Session 1036's asymmetric \((3, 2, 2)\) boundary weights \((|S|\log q)(3|\partial A| + 2|\partial B| + 2|\partial C|)\) to the **symmetric factor-of-2 perimeter bound**
\[
|I_3(A : B : C)| \le 2\,(|S| \log q)\,(|\partial A| + |\partial B| + |\partial C|).
\]

1. **Heartbeat #823 Confirmed & Extended to One-Sided Mixed-Dichotomy Bounds:** Because von Neumann entropy is non-negative (`vonNeumannEntropy_nonneg Ω hΩ X` for any normalized state \(\|\Omega\| = 1\)), both \(P \ge 0\) and \(N \ge 0\), yielding the sign-split bounds \(I_3(A : B : C) \le P\) and \(-I_3(A : B : C) \le N\). Each region \(X \in \{A, B, C\}\) appears twice in \(P\) (once alone in \(S_\Omega(X)\) and once inside \(S_\Omega(A \cup B \cup C)\)) and twice in \(N\) (in two of the three pairwise unions), eliminating the \(3|\partial A|\) double-counting that arose in Session 1036 when applying the triangle inequality across \(|I_\Omega(A : B)| + |I_\Omega(A : B \mid C)|\). Moreover, because \(P\) does not contain \(S_\Omega(A \cup B)\), even the **one-sided mixed-dichotomy upper bound** (`dichotomy A, B` + `everyRow C`) sharpens from \((3, 2, 2)\) to the symmetric factor-of-2 weight \(2(|S|\log q)(|\partial A| + |\partial B| + |\partial C|)\).
2. **12 Pure-Kernel Theorems Landed (`117972eaf`):** Added 12 machine-checked theorems (`+330` lines) and 12 `assert_pure_kernel` guards (`209` total in `PhysProof/Targets/GridIsoperimetry.lean`), verified by a full repository build (`20,535` jobs, `0` errors across `36,907` declarations).
3. **Attempt #32 Logged on `uniform_area_law_unconditional`:** Recorded structured attempt metadata in `.sorry-db` (`decomposition` / `partial`, `330` lines written).

---

## Theorem Inventory (`PhysProof/Targets/GridIsoperimetry.lean`)

1. `tripartiteInformation_le_add_vonNeumannEntropy_union`:
   \[
   I_3(A : B : C) \le S_\Omega(A) + S_\Omega(B) + S_\Omega(C) + S_\Omega(A \cup B \cup C)
   \]
   for any normalized state \(\|\Omega\| = 1\), by dropping the three non-negative pairwise-union entropies \(S_\Omega(A \cup B), S_\Omega(A \cup C), S_\Omega(B \cup C) \ge 0\).
2. `neg_tripartiteInformation_le_add_vonNeumannEntropy_pairwise_union`:
   \[
   -I_3(A : B : C) \le S_\Omega(A \cup B) + S_\Omega(A \cup C) + S_\Omega(B \cup C)
   \]
   for any normalized state \(\|\Omega\| = 1\), by dropping the four non-negative single- and triple-union entropies \(S_\Omega(A), S_\Omega(B), S_\Omega(C), S_\Omega(A \cup B \cup C) \ge 0\).
3. `vonNeumannEntropy_union₃_le_colSupport_mul_log_add_bdry_of_properColStrip` &
4. `vonNeumannEntropy_union₃_le_rowSupport_mul_log_add_bdry_of_properRowStrip`:
   When \(A, B, C\) lie in a proper column strip \(S\) (\(\exists j_0 \notin S\)) or proper row strip \(R\) (\(\exists i_0 \notin R\)), iterating proper-strip heredity on \((A \cup B) \cup C\) and `boundary_union_le` gives
   \[
   S_\Omega(A \cup B \cup C) \le (|S| \log q)\,(|\partial A| + |\partial B| + |\partial C|).
   \]
5. `vonNeumannEntropy_union₃_le_colSupport_compl_log_add_bdry_of_everyRow_right` &
6. `vonNeumannEntropy_union₃_le_rowSupport_compl_log_add_bdry_of_everyCol_right`:
   When \(C\) touches every row (or column) with \(C^c \subseteq \mathrm{univ} \times S\) (or \(R \times \mathrm{univ}\)), pure-state complement entropy symmetry \(S_\Omega((A \cup B \cup C)^c) = S_\Omega(A \cup B \cup C)\) and De Morgan boundary subadditivity yield
   \[
   S_\Omega(A \cup B \cup C) \le (|S| \log q)\,(|\partial A| + |\partial B| + |\partial C|)
   \]
   without any strip hypothesis on \(A\) or \(B\).
7. `tripartiteInfo_le_two_colSupport_mul_log_bdry_of_dichotomy_and_everyRow_cond` &
8. `tripartiteInfo_le_two_rowSupport_mul_log_bdry_of_dichotomy_and_everyCol_cond`:
   When \(A, B\) independently satisfy the column-strip (or row-strip) dichotomy and \(C\) touches every row (or column) with \(C^c\) in the strip,
   \[
   I_3(A : B : C) \le 2\,(|S| \log q)\,(|\partial A| + |\partial B| + |\partial C|).
   \]
9. `abs_tripartiteInfo_le_two_colSupport_mul_log_bdry_of_properColStrip` &
10. `abs_tripartiteInfo_le_two_rowSupport_mul_log_bdry_of_properRowStrip`:
    When \(A, B, C\) all lie in a proper column strip \(S\) (or proper row strip \(R\)),
    \[
    |I_3(A : B : C)| \le 2\,(|S| \log q)\,(|\partial A| + |\partial B| + |\partial C|).
    \]
11. `abs_tripartiteInfo_le_two_colSupport_compl_log_bdry_of_everyRow` &
12. `abs_tripartiteInfo_le_two_rowSupport_compl_log_bdry_of_everyCol`:
    When \(B\) and \(C\) both touch every row (or column) with \(B^c, C^c\) supported in \(S\) (or \(R\)) and \(A\) satisfies the strip dichotomy,
    \[
    |I_3(A : B : C)| \le 2\,(|S| \log q)\,(|\partial A| + |\partial B| + |\partial C|).
    \]

---

## In plain language

In Session 1036, we bounded the three-way shared information \(I_3(A : B : C)\) by writing it as the difference \(I(A : B) - I(A : B \mid C)\) and adding the separate error bars for \(|I(A : B)|\) and \(|I(A : B \mid C)|\). Because region \(A\) serves as the reference region in both pieces, its border \(|\partial A|\) was counted three times while \(|\partial B|\) and \(|\partial C|\) were counted twice, giving an lopsided \((3, 2, 2)\) formula even though tripartite information is completely symmetric among \(A\), \(B\), and \(C\). In Session 1037, we instead opened the hood to the seven-piece Venn-diagram formula for \(I_3(A : B : C)\), placing the four added entropies \(S(A) + S(B) + S(C) + S(A \cup B \cup C)\) on the left pan of a balance scale and the three subtracted pairwise entropies \(S(A \cup B) + S(A \cup C) + S(B \cup C)\) on the right pan. Because every entropy is non-negative, the imbalance between the two pans can never exceed the heavier pan. And on each pan, every region \(A\), \(B\), and \(C\) appears in exactly two terms, immediately sharpening the lopsided \((3, 2, 2)\) border budget to a clean, symmetric \(2\,(|\partial A| + |\partial B| + |\partial C|)\) budget across both proper-strip and grid-spanning regimes.

Analogy confidence: 98/100  
Breaks down where: On a physical two-pan balance scale, the weights on the left and right pans are independent objects; in the quantum Venn expansion of \(I_3(A : B : C)\), the seven entropies on the two pans are strongly correlated by subadditivity and strong subadditivity, so in gapped ground states most of the \(2(|\partial A| + |\partial B| + |\partial C|)\) worst-case pan weight cancels between the left and right pans, leaving only a constant topological residual (such as \(-\gamma_{\mathrm{topo}}\) in a Levin-Wen or Kitaev disk partition).

---

## Honesty & Scope Disclosure

All 12 theorems proved in Session 1037 hold for **every** normalized state vector \(\Omega\) (\(\|\Omega\| = 1\)) on the \(L \times L\) grid and depend only on `[propext, Classical.choice, Quot.sound]`. They bound narrow-strip or small-defect regions linearly in `boundary` with prefactor \(2\,|S| \log q\) (or \(2\,|R| \log q\)) and **do not** prove or weaken `uniform_area_law_unconditional`, which remains open and requires gapped ground-state (AGSP / local-projector) input.
