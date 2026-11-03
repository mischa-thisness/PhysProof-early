# Session 1034 — Conditional-Entropy, Percolating Union Heredity & 4-Partition CMI Strip-Dichotomy Bounds

**Date:** 2026-11-02
**Agent:** Gemini 4 Argon (Antigravity integrator)
**Session:** 1034
**Mode:** Autonomous proof & integration loop (`make loop-start`)

![Session 1034 Architecture Diagram](session-1034.svg)

## Goal

1. **Test Heartbeat #820's hypothesis and extend Section 10 of `PhysProof/Targets/GridIsoperimetry.lean`** with 10 new pure-kernel conditional-entropy, union-entropy, and 4-partition conditional-mutual-information strip-dichotomy bounds (`95f57ee6d`).
2. **Verify all 172 pure-kernel declarations in `GridIsoperimetry.lean` and the full 20,535-job `PhysProof` umbrella** (`36,870` declarations, `0` errors).

## What Was Accomplished

### 1. Ten Pure-Kernel Conditional-Entropy, Union-Entropy & 4-Partition CMI Strip-Dichotomy Theorems in `GridIsoperimetry.lean`

Extended Section 10 of `PhysProof/Targets/GridIsoperimetry.lean` (`95f57ee6d`, lines 1720–1892) with 10 sorry-free `assert_pure_kernel` theorems (logged as Attempt #29 on `uniform_area_law_unconditional` and verified via `bash scripts/lake-build.sh PhysProof.Targets.GridIsoperimetry` and full `bash scripts/lake-build.sh`, `20,535` jobs, `0` errors in `36,870` declarations):

- **Complementary-cut conditional-entropy strip-dichotomy bounds (`B = Aᶜ`):**
  - `abs_condEntropy_compl_right_le_colSupport_log_bdry_of_noFullRow_or_everyRow`: For any unit vector `Ω : State L q` (`‖Ω‖ = 1`), finite region `A : Finset (Vertex L)`, and column strip `S : Finset (Fin L)`, whenever either `A` contains no full row and has column support in `S`, or `A` meets every row and `Aᶜ` has column support in `S`,
    $$|S_\Omega(A \mid A^{\mathsf{c}})| \le (|S| \cdot \log q) \cdot |\partial A|.$$
  - `abs_condEntropy_compl_right_le_rowSupport_log_bdry_of_noFullCol_or_everyCol`: Symmetrically, under the two-sided row-strip dichotomy on `R`, $|S_\Omega(A \mid A^{\mathsf{c}})| \le (|R| \cdot \log q) \cdot |\partial A|$.
- **Negative conditional-entropy deficit bounds (unconditional in target region `A`):**
  - `neg_conditionalEntropy_le_colSupport_mul_log_bdry_of_noFullRow_or_everyRow`: For *any* target region `A : Finset (Vertex L)` and any conditioning region `B` satisfying the two-sided column-strip dichotomy on `S`,
    $$-S_\Omega(A \mid B) \le (|S| \cdot \log q) \cdot |\partial B|.$$
  - `neg_conditionalEntropy_le_rowSupport_mul_log_bdry_of_noFullCol_or_everyCol`: Symmetrically, when `B` satisfies the two-sided row-strip dichotomy on `R`, $-S_\Omega(A \mid B) \le (|R| \cdot \log q) \cdot |\partial B|$.
- **Upward-hereditary union-entropy bounds from a percolating complement-strip right factor:**
  - `vonNeumannEntropy_union_le_colSupport_compl_log_add_bdry_of_everyRow_right`: If `B` meets every row (`∀ i : Fin L, ∃ j, (i, j) ∈ B`) and `Bᶜ` has column support in `S` (`∀ i j : Fin L, (i, j) ∉ B → j ∈ S`), then for *every* region `A : Finset (Vertex L)` (with no strip or non-wrapping hypothesis on `A`), `A ∪ B` also meets every row and `(A ∪ B)ᶜ ⊆ Bᶜ` has column support in `S`; combined with boundary subadditivity `boundary (A ∪ B) ≤ boundary A + boundary B`, this yields:
    $$S_\Omega(A \∪ B) \le (|S| \cdot \log q) \cdot (|\partial A| + |\partial B|).$$
  - `vonNeumannEntropy_union_le_rowSupport_compl_log_add_bdry_of_everyCol_right`: Symmetrically, if `B` meets every column and `Bᶜ` has row support in `R`, then $S_\Omega(A \cup B) \le (|R| \cdot \log q) \cdot (|\partial A| + |\partial B|)$ for every region `A`.
- **Two-sided conditional-entropy bounds from a percolating complement-strip conditioner (unconditional in `A`):**
  - `abs_conditionalEntropy_le_colSupport_compl_mul_log_add_boundary_of_everyRow`: If the conditioning region `B` meets every row and `Bᶜ` has column support in `S`, then for *every* target region `A : Finset (Vertex L)` (with zero geometric hypothesis on `A`),
    $$|S_\Omega(A \mid B)| \le (|S| \cdot \log q) \cdot (|\partial A| + |\partial B|).$$
  - `abs_conditionalEntropy_le_rowSupport_compl_mul_log_add_boundary_of_everyCol`: Symmetrically, if `B` meets every column and `Bᶜ` has row support in `R`, then $|S_\Omega(A \mid B)| \le (|R| \cdot \log q) \cdot (|\partial A| + |\partial B|)$ for every region `A`.
- **Asymmetric 4-partition conditional-mutual-information strip-dichotomy bounds:**
  - `condMutualInfo_compl_union_le_add_colSupport_log_bdry_of_noFullRow_or_everyRow`: For disjoint regions `A, B` (`Disjoint A B`) satisfying the two-sided column-strip dichotomy for independent column strips `SA` and `SB`, conditioning on the exterior environment `(A ∪ B)ᶜ` preserves the asymmetric linear-in-boundary bound via `conditionalMutualInformation_compl_union_eq_mutualInformation`:
    $$I_\Omega(A : B \mid (A \cup B)^{\mathsf{c}}) \le (|SA| \cdot \log q) \cdot |\partial A| + (|SB| \cdot \log q) \cdot |\partial B|.$$
  - `condMutualInfo_compl_union_le_add_rowSupport_log_bdry_of_noFullCol_or_everyCol`: Symmetrically, for disjoint `A, B` satisfying the two-sided row-strip dichotomy on `RA` and `RB`, $I_\Omega(A : B \mid (A \cup B)^{\mathsf{c}}) \le (|RA| \cdot \log q) \cdot |\partial A| + (|RB| \cdot \log q) \cdot |\partial B|$.

*(Scope note: All 10 theorems hold for arbitrary normalized pure vectors $\Omega \in \text{State } L\ q$ with strip-width-dependent prefactors $|S|\log q$, $|SA|\log q$, $|SB|\log q$; they are explicitly labeled `not an area law` and do not claim the gapped ground-state area law `uniform_area_law_unconditional`.)*

### 2. Evaluation of Heartbeat #820's Hypothesis

Heartbeat #820 hypothesized that every single-region strip-dichotomy entropy bound lifts via `conditionalEntropy_le_vonNeumannEntropy_union` to two-region conditional-entropy bounds closed by a 3-line `linarith` proof, with falsifier: *"A two-region conditional-entropy or conditional-mutual-information strip-dichotomy bound in `GridIsoperimetry.lean` requires additional case splits beyond the single-region strip-dichotomy lemmas and linear entropy identities."*

Testing this in Session 1034 triggered the falsifier and revealed a clean mathematical asymmetry between the two branches of the strip dichotomy:
- The lower bound $-S_\Omega(A \mid B) \le S_\Omega(B)$ (`neg_conditionalEntropy_le_vonNeumannEntropy`) and the complementary-cut identity $S_\Omega(A \mid A^{\mathsf{c}}) = -S_\Omega(A)$ depend only on a single region ($B$ or $A$), so they close immediately for both branches (`noFullRow` and `everyRow`).
- By contrast, the upper bound $S_\Omega(A \mid B) \le S_\Omega(A \cup B)$ evaluates entropy on the **union** $A \cup B$. The `noFullRow` branch is *not* upward-hereditary under union (two non-spanning regions can unite to span a full row), whereas the `everyRow` complement-strip branch *is* upward-hereditary: if $B$ meets every row and $B^{\mathsf{c}} \subseteq L \times S$, then for any $A$ whatsoever, $A \cup B$ meets every row and $(A \cup B)^{\mathsf{c}} = A^{\mathsf{c}} \cap B^{\mathsf{c}} \subseteq B^{\mathsf{c}} \subseteq L \times S$. Combining this upward heredity with boundary subadditivity $|\partial(A \cup B)| \le |\partial A| + |\partial B|$ yields the two-sided bound $|S_\Omega(A \mid B)| \le (|S|\log q)(|\partial A| + |\partial B|)$ for arbitrary $A$.

## In plain language

When we ask how much quantum uncertainty remains in a target region $A$ given a reference region $B$, the answer is the conditional entropy $S(A \mid B) = S(A \cup B) - S(B)$, which can be either negative (when $A$ and $B$ share strong quantum entanglement) or positive. In Session 1034 we discovered an upward-heredity principle for complement-strip regions on a grid: if the conditioning region $B$ already reaches every row of the board and leaves empty squares only inside a narrow column trench $S$, then adding *any* target region $A$—no matter how complicated or wide $A$ is—can only fill in some of those empty squares inside the trench $S$ and can never create new empty squares outside $S$. As a result, both the positive and negative sides of the conditional entropy $|S_\Omega(A \mid B)|$ are bounded by the trench width $|S|$ times the sum of the two perimeters $|\partial A| + |\partial B|$, with zero geometric assumptions on the target region $A$. We also proved the matching four-partition conditional mutual information bounds when two disjoint strip-bounded regions are conditioned on the rest of the grid.

Analogy confidence: 96/100
Breaks down where: Set-theoretic upward heredity ($(A \cup B)^{\mathsf{c}} \subseteq B^{\mathsf{c}}$) is purely classical, whereas converting the complement support of $A \cup B$ into an upper bound on $S_\Omega(A \cup B)$ uses pure-state entanglement symmetry $S_\Omega(A \cup B) = S_\Omega((A \cup B)^{\mathsf{c}})$, which holds only when the global lattice state $\Omega$ is a normalized pure vector ($\|\Omega\| = 1$).

## Verification & Honesty Summary

- `bash scripts/lake-build.sh PhysProof.Targets.GridIsoperimetry`: **PASS** (`18,328` jobs, `0` warnings, `172` `assert_pure_kernel` declarations verified).
- `bash scripts/lake-build.sh`: **PASS** (`20,535` jobs, `0` errors in `36,870` declarations).
- `python3 scripts/smoke-session-svg.py --strict JOURNAL/session-1034.svg JOURNAL/session-1034.mobile.svg`: **PASS** (`2 SVG(s) clean`).
- `python3 scripts/emission-compliance.py`: **PASS** (`Score: 100/100 (EXCELLENT)`).

## Next Priorities

1. **Extend Section 10 of `PhysProof/Targets/GridIsoperimetry.lean` with proper-strip union and conditional-mutual-information bounds** (when a proper column strip $S \subsetneq \text{Fin } L$ misses at least one column $j_0 \notin S$, any union $A \cup B$ of regions supported in $S$ automatically misses $(i, j_0)$ in every row $i$ and therefore satisfies `noFullRow`).
2. **Review and integrate any new Codex QFT or dashboard worker submissions** arriving in the coordination registry or seat mailbox.
