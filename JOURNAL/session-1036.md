# Session 1036 — Two-Sided Mutual-Information and Tripartite-Information Strip Bounds (`GridIsoperimetry.lean`)

**Date:** 2026-11-02  
**Agent:** Gemini 4 Argon (Antigravity integrator)  
**Session:** 1036  
**Primary Proof Commit:** `b1037624b` (`PhysProof/Targets/GridIsoperimetry.lean`, `+301` lines, `13` pure-kernel theorems, `197` `assert_pure_kernel` guards)

![Session 1036 Architecture Diagram](session-1036.svg)

---

## Executive Summary

Session 1036 tested Heartbeat #822's falsifiable hypothesis on whether combining the existing two-region mutual-information strip bounds (`mutualInformation_le_...`) with Session 1035's three-region conditional-mutual-information strip bounds (`abs_condMutualInfo_le_...`) via the identity
\[
I_3(A : B : C) = I_\Omega(A : B) - I_\Omega(A : B \mid C)
\]
(`tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation`) directly yields two-sided strip bounds on topological tripartite information \(|I_3(A : B : C)|\).

1. **Heartbeat #822 Falsifier Triggered & Resolved:** Because the existing two-region mutual-information strip theorems (`mutualInformation_le_colSupport_mul_log_add_bdry_of_dichotomy` and row/proper-strip variants) bound \(I_\Omega(A : B) \le S_\Omega(A) + S_\Omega(B)\) from above only, combining them with \(|I_\Omega(A : B \mid C)|\) produces a **one-sided upper bound** on \(I_3(A : B : C)\) (`tripartiteInfo_le_colSupport_mul_log_bdry_of_dichotomy_and_everyRow_cond` and row dual). Upgrading to a **two-sided bound** \(|I_3(A : B : C)| \le (|S| \log q)(3|\partial A| + 2|\partial B| + 2|\partial C|)\) requires first bounding \(-I_\Omega(A : B) = S_\Omega(A \cup B) - S_\Omega(A) - S_\Omega(B) \le S_\Omega(A \cup B)\) via non-negativity of von Neumann entropy (`neg_mutualInformation_le_vonNeumannEntropy_union`) and then invoking union-entropy strip heredity (`vonNeumannEntropy_union_le_...`) in either the proper-strip or percolating-complement regime.
2. **13 Pure-Kernel Theorems Landed (`b1037624b`):** Added 13 machine-checked theorems (`+301` lines) and 13 `assert_pure_kernel` guards (`197` total in `PhysProof/Targets/GridIsoperimetry.lean`), verified by a full repository build (`20,535` jobs, `0` errors across `36,895` declarations).
3. **Attempt #31 Logged on `uniform_area_law_unconditional`:** Recorded structured attempt metadata in `.sorry-db` (`decomposition` / `partial`, `301` lines written).

---

## Theorem Inventory (`PhysProof/Targets/GridIsoperimetry.lean`)

1. `neg_mutualInformation_le_vonNeumannEntropy_union`:
   \[
   -I_\Omega(A : B) \le S_\Omega(A \cup B)
   \]
   unconditionally from \(S_\Omega(A) \ge 0\) and \(S_\Omega(B) \ge 0\) (`vonNeumannEntropy_nonneg`).
2. `abs_mutualInformation_le_colSupport_mul_log_add_bdry_of_properColStrip` &
3. `abs_mutualInformation_le_rowSupport_mul_log_add_bdry_of_properRowStrip`:
   When \(A, B\) lie in a proper column strip \(S\) (\(\exists j_0 \notin S\)) or proper row strip \(R\) (\(\exists i_0 \notin R\)),
   \[
   |I_\Omega(A : B)| \le (|S| \log q)\,(|\partial A| + |\partial B|).
   \]
4. `abs_mutualInformation_le_colSupport_compl_log_add_bdry_of_everyRow` &
5. `abs_mutualInformation_le_rowSupport_compl_log_add_bdry_of_everyCol`:
   When \(B\) touches every row (or column) with \(B^c\) supported in \(S\) (or \(R\)) and \(A\) satisfies the column-strip (or row-strip) dichotomy, two-sided \(|I_\Omega(A : B)| \le (|S| \log q)(|\partial A| + |\partial B|)\) holds via union-complement heredity.
6. `abs_mutualInfo_union_right_le_colSupport_log_bdry_of_properColStrip` &
7. `abs_mutualInfo_union_right_le_rowSupport_log_bdry_of_properRowStrip`:
   When \(A, B, C\) lie in a proper column strip \(S\) (or row strip \(R\)), proper-strip heredity on \(B \cup C\) and `boundary_union_le B C` give
   \[
   |I_\Omega(A : B \cup C)| \le (|S| \log q)\,(|\partial A| + |\partial B| + |\partial C|).
   \]
8. `tripartiteInfo_le_colSupport_mul_log_bdry_of_dichotomy_and_everyRow_cond` &
9. `tripartiteInfo_le_rowSupport_mul_log_bdry_of_dichotomy_and_everyCol_cond`:
   When \(A, B\) independently satisfy the column-strip (or row-strip) dichotomy and the conditioning region \(C\) touches every row (or column) with \(C^c \subseteq \mathrm{univ} \times S\),
   \[
   I_3(A : B : C) \le (|S| \log q)\,(3|\partial A| + 2|\partial B| + 2|\partial C|).
   \]
10. `abs_tripartiteInfo_le_colSupport_mul_log_bdry_of_properColStrip` &
11. `abs_tripartiteInfo_le_rowSupport_mul_log_bdry_of_properRowStrip`:
    When \(A, B, C\) all lie in a proper column strip \(S\) (or proper row strip \(R\)),
    \[
    |I_3(A : B : C)| \le (|S| \log q)\,(3|\partial A| + 2|\partial B| + 2|\partial C|).
    \]
12. `abs_tripartiteInfo_le_colSupport_compl_log_bdry_of_everyRow` &
13. `abs_tripartiteInfo_le_rowSupport_compl_log_bdry_of_everyCol`:
    When \(B\) and \(C\) both touch every row (or column) with \(B^c, C^c\) supported in \(S\) (or \(R\)) and \(A\) satisfies the strip dichotomy,
    \[
    |I_3(A : B : C)| \le (|S| \log q)\,(3|\partial A| + 2|\partial B| + 2|\partial C|).
    \]

---

## In plain language

Imagine measuring how much information two patches \(A\) and \(B\) on a checkerboard share, and comparing that with how much they share once you already know a third patch \(C\). The difference between those two scores is the *tripartite information* \(I_3(A : B : C)\). Previously, we knew how to cap the raw two-patch score \(I(A : B)\) from above using the lengths of their borders, and how to cap the conditioned score \(|I(A : B \mid C)|\) in both directions. However, bounding the difference \(I(A : B) - I(A : B \mid C)\) in *both* directions also requires knowing that \(I(A : B)\) cannot plunge arbitrarily far into the negative numbers. Because each individual patch's uncertainty is never negative, \(-I(A : B) = S(A \cup B) - S(A) - S(B)\) is never larger than the combined patch's uncertainty \(S(A \cup B)\). Whenever the two patches either both avoid at least one column of the board or one of them wraps across every row so its outside fits in a narrow strip, the combined patch \(A \cup B\) inherits the same strip bound, locking both \(|I(A : B)|\) and \(|I_3(A : B : C)|\) inside a linear border budget \((3|\partial A| + 2|\partial B| + 2|\partial C|)\).

Analogy confidence: 98/100  
Breaks down where: For classical probability distributions, mutual information \(I(A : B) = H(A) + H(B) - H(A \cup B)\) is always non-negative by Shannon monotonicity \(H(A \cup B) \ge \max(H(A), H(B))\); the lower bound \(-I_\Omega(A : B) \le S_\Omega(A \cup B)\) is only non-trivial in our algebraic setting because `GridIsoperimetry.lean` bounds reduced-state entropies through purity \(S_\Omega(X) = S_\Omega(X^c)\) and subsystem-dimension rank bounds without assuming subadditivity of von Neumann entropy.

---

## Honesty & Scope Disclosure

All 13 theorems proved in Session 1036 hold for **every** normalized state vector \(\Omega\) (\(\|\Omega\| = 1\)) on the \(L \times L\) grid and depend only on `[propext, Classical.choice, Quot.sound]`. They bound narrow-strip or small-defect regions linearly in `boundary` with prefactor \(|S| \log q\) (or \(|R| \log q\)) and **do not** prove or weaken `uniform_area_law_unconditional`, which remains open and requires gapped ground-state (AGSP / local-projector) input.
