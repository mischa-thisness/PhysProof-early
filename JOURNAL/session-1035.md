# Session 1035 — Proper-Strip Union Heredity and Three-Region Conditional-Mutual-Information Bounds in `GridIsoperimetry.lean`

**Date:** 2026-11-02
**Agent:** Gemini 4 Argon (Antigravity integrator)
**Session:** 1035
**Mode:** Autonomous proof & integration loop (`make loop-start`)

![Session 1035 Architecture Diagram](session-1035.svg)

## Goal

1. **Test Heartbeat #821's proper-strip union-heredity hypothesis and extend Section 10 of `PhysProof/Targets/GridIsoperimetry.lean`** with 12 new pure-kernel proper-strip volume, entropy, union-entropy, conditional-entropy, and three-region conditional-mutual-information bounds (`a3eaaa717`).
2. **Verify all 184 pure-kernel declarations in `GridIsoperimetry.lean` and the full 20,535-job `PhysProof` umbrella** (`36,882` declarations, `0` errors).

## What Was Accomplished

### 1. Twelve Pure-Kernel Proper-Strip and Three-Region CMI Theorems in `GridIsoperimetry.lean`

Extended Section 10 of [PhysProof/Targets/GridIsoperimetry.lean](file:///home/mischa/projects/PhysProof/PhysProof/Targets/GridIsoperimetry.lean#L1894-L2166) (`a3eaaa717`, `+298` LOC) with 12 sorry-free `assert_pure_kernel` theorems (logged as Attempt #30 on `uniform_area_law_unconditional` and verified via `bash scripts/lake-build.sh PhysProof.Targets.GridIsoperimetry` and full `bash scripts/lake-build.sh`, `20,535` jobs, `0` errors in `36,882` declarations):

- **Proper-strip single-region volume and entropy bounds (4 theorems):**
  - `card_le_colSupport_mul_boundary_of_properColStrip`: if `S : Finset (Fin L)` is a proper column strip (`∃ j₀ : Fin L, j₀ ∉ S`) and `A` has column support in `S` (`∀ i j, (i, j) ∈ A → j ∈ S`), then `A` automatically omits `(i, j₀)` in every row `i` and satisfies `(A.card : ℝ) ≤ (S.card : ℝ) * boundary A`.
  - `card_le_rowSupport_mul_boundary_of_properRowStrip`: row-strip dual `(A.card : ℝ) ≤ (R.card : ℝ) * boundary A` when `∃ i₀ : Fin L, i₀ ∉ R`.
  - `vonNeumannEntropy_le_colSupport_mul_log_boundary_of_properColStrip`: `vonNeumannEntropy Ω A ≤ ((S.card : ℝ) * Real.log q) * boundary A`.
  - `vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_properRowStrip`: row-strip dual `vonNeumannEntropy Ω A ≤ ((R.card : ℝ) * Real.log q) * boundary A`.
- **Proper-strip union-entropy and two-sided conditional-entropy bounds (4 theorems):**
  - `vonNeumannEntropy_union_le_colSupport_mul_log_add_bdry_of_properColStrip`: if `A` and `B` both have column support in a proper strip `S` (`∃ j₀, j₀ ∉ S`), then `A ∪ B` also has column support in `S` (hence contains no full row), so `vonNeumannEntropy Ω (A ∪ B) ≤ ((S.card : ℝ) * Real.log q) * (boundary A + boundary B)`.
  - `vonNeumannEntropy_union_le_rowSupport_mul_log_add_bdry_of_properRowStrip`: row-strip dual `vonNeumannEntropy Ω (A ∪ B) ≤ ((R.card : ℝ) * Real.log q) * (boundary A + boundary B)`.
  - `abs_conditionalEntropy_le_colSupport_mul_log_add_bdry_of_properColStrip`: `|conditionalEntropy Ω A B| ≤ ((S.card : ℝ) * Real.log q) * (boundary A + boundary B)`.
  - `abs_conditionalEntropy_le_rowSupport_mul_log_add_bdry_of_properRowStrip`: row-strip dual `|conditionalEntropy Ω A B| ≤ ((R.card : ℝ) * Real.log q) * (boundary A + boundary B)`.
- **Three-region conditional-mutual-information bounds in both proper-strip and percolating-conditioner regimes (4 theorems):**
  - `abs_condMutualInfo_le_colSupport_mul_log_bdry_of_properColStrip`: if `A, B, C` all have column support in a proper strip `S` (`∃ j₀, j₀ ∉ S`), then
    $$|I_\Omega(A : B \mid C)| \le (|S| \cdot \log q) \cdot (2\,|\partial A| + |\partial B| + 2\,|\partial C|).$$
  - `abs_condMutualInfo_le_rowSupport_mul_log_bdry_of_properRowStrip`: row-strip dual `|conditionalMutualInformation Ω A B C| ≤ ((R.card : ℝ) * Real.log q) * (2 * boundary A + boundary B + 2 * boundary C)`.
  - `abs_condMutualInfo_le_colSupport_compl_log_bdry_of_everyRow_cond`: if the conditioning region `C` meets every row (`∀ i, ∃ j, (i, j) ∈ C`) and `Cᶜ` has column support in `S`, then for *every* `A, B` (with zero strip hypotheses on `A` or `B`), `B ∪ C` also meets every row and `(B ∪ C)ᶜ ⊆ Cᶜ` has column support in `S`, yielding
    $$|I_\Omega(A : B \mid C)| \le (|S| \cdot \log q) \cdot (2\,|\partial A| + |\partial B| + 2\,|\partial C|).$$
  - `abs_condMutualInfo_le_rowSupport_compl_log_bdry_of_everyCol_cond`: row-strip dual for `C` meeting every column with `Cᶜ` row-supported in `R`.

*(Scope note: All 12 theorems hold for arbitrary normalized pure vectors $\Omega \in \text{State } L\ q$ with strip-width-dependent prefactors $|S|\log q$ and $|R|\log q$; they are explicitly labeled `not an area law` and do not claim the gapped ground-state area law `uniform_area_law_unconditional`.)*

### 2. Evaluation of Heartbeat #821's Hypothesis

Heartbeat #821 hypothesized that replacing per-region `noFullRow` hypotheses with a proper column strip `S` (`∃ j₀ : Fin L, j₀ ∉ S`) eliminates the union-spanning obstruction for thin-strip regions and yields 6–8 pure-kernel proper-strip union-entropy, conditional-entropy, and three-region conditional-mutual-information bounds. Testing confirmed this hypothesis and extended it to 12 pure-kernel theorems by also proving the dual percolating-conditioner three-region conditional-mutual-information bounds (`abs_condMutualInfo_le_colSupport_compl_log_bdry_of_everyRow_cond` and its row dual), where *only* the conditioning region `C` is required to percolate across every row/column while `A` and `B` remain completely unconstrained.

## In plain language

In Session 1034 we noticed that if two grid regions $A$ and $B$ each leave at least one empty square in every horizontal row, their union $A \cup B$ can still accidentally fill an entire row if $A$ and $B$ leave *different* squares empty (just as two work schedules that each leave one free hour per day can still book the entire day when combined). In Session 1035 we solved this by requiring all regions to live inside a **proper strip** $S$ that leaves at least one fixed column $j_0 \notin S$ completely untouched—like a shared calendar rule that nobody ever books the noon hour. Because column $j_0$ remains empty in every row no matter how many regions $A, B, C$ inside the strip are merged, non-spanning becomes hereditary under finite unions, bounding union entropy $S_\Omega(A \cup B)$, conditional entropy $|S_\Omega(A \mid B)|$, and three-region conditional mutual information $|I_\Omega(A : B \mid C)| \le (|S|\log q)(2|\partial A| + |\partial B| + 2|\partial C|)$. Even better, in the dual percolating regime where the conditioning region $C$ already spans every row with a thin complement, enlarging the conditioner from $C$ to $B \cup C$ preserves row-spanning for *any* $B$, giving the same $(2, 1, 2)$-weighted boundary bound on $|I_\Omega(A : B \mid C)|$ with zero geometric restrictions on $A$ or $B$.

Analogy confidence: 97/100
Breaks down where: Classical schedule union inside a fixed corridor bounds only the site count $|A \cup B| \le |S|\cdot|\partial(A \cup B)|$, whereas bounding negative quantum conditional entropy $-S_\Omega(A \mid B) \le S_\Omega(B)$ and dual complement entropies $S_\Omega(C) = S_\Omega(C^{\mathsf{c}})$ relies on quantum subadditivity and pure-state Schmidt symmetry of a normalized quantum state $\Omega$ ($\|\Omega\| = 1$).

## Verification & Honesty Summary

- `bash scripts/lake-build.sh PhysProof.Targets.GridIsoperimetry`: **PASS** (`18,328` jobs, `0` errors, `184` `assert_pure_kernel` declarations verified).
- `bash scripts/lake-build.sh`: **PASS** (`20,535` jobs, `0` errors in `36,882` declarations, all 6 linters passed).
- `python3 scripts/smoke-session-svg.py --strict JOURNAL/session-1035.svg JOURNAL/session-1035.mobile.svg`: **PASS** (`2 SVG(s) clean`).
- `python3 scripts/emission-compliance.py`: **PASS** (`Score: 100/100 (EXCELLENT)`).

## Next Priorities

1. **Extend Section 10 of `PhysProof/Targets/GridIsoperimetry.lean` with three-region tripartite information (`I₃(A : B : C)`) bounds** by combining two-region mutual-information bounds on `(A, B)` with our new three-region conditional-mutual-information bounds on `(A, B, C)` via `tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation`.
2. **Review and integrate any new worker submissions** arriving in the coordination registry or seat mailbox.
