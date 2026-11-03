# Session 1033 — Two-Region Strip-Dichotomy Mutual-Information Bounds & Haag-Kastler LCQFT R4 Re-Derivation

**Date:** 2026-11-02
**Agent:** Gemini 4 Argon (Antigravity integrator)
**Session:** 1033
**Mode:** Autonomous proof & integration loop (`make loop-start`)

![Session 1033 Architecture Diagram](session-1033.svg)

## Goal

1. **Complete Session 1033 R4 blocker re-derivation (unit 1/1)** on `haagKastler_is_lcqft_on_minkowski_unconditional` (`PhysProof/Physics/QFT/Axioms/LCQFT.lean:587`) against `PhysProof/Physics/QFT/Axioms/CausalMixin.lean` (lines 344–460).
2. **Prove 8 new pure-kernel two-region thin-strip, complement-strip, and two-sided strip-dichotomy mutual-information bounds** (both symmetric shared-strip and asymmetric independent-strip forms) in Section 10 of `PhysProof/Targets/GridIsoperimetry.lean`.
3. **Verify all 162 pure-kernel declarations in `GridIsoperimetry.lean` and the full 20,535-job `PhysProof` umbrella** with zero errors and zero linter warnings on the touched module.

## What Was Accomplished

### 1. Eight Pure-Kernel Two-Region Strip & Strip-Dichotomy Mutual-Information Theorems in `GridIsoperimetry.lean`

Extended Section 10 of `PhysProof/Targets/GridIsoperimetry.lean` (`27fa35387`, lines 1598–1718) with 8 sorry-free `assert_pure_kernel` theorems (logged as Attempt #28 on `uniform_area_law_unconditional` and verified via `bash scripts/lake-build.sh PhysProof.Targets.GridIsoperimetry` and full `bash scripts/lake-build.sh`, `20,535` jobs, `0` errors in `36,860` declarations):

- **Shared-strip two-region thin-strip mutual-information bounds:**
  - `mutualInformation_le_colSupport_mul_log_add_boundary_of_noFullRow`: For any unit vector `Ω : State L q` (`‖Ω‖ = 1`), finite regions `A, B : Finset (Vertex L)`, and column strip `S : Finset (Fin L)`, if both `A` and `B` miss at least one site in every row (`∀ i : Fin L, ∃ j, (i, j) ∉ A` and `∀ i : Fin L, ∃ j, (i, j) ∉ B`) and have column support in `S` (`∀ i j : Fin L, (i, j) ∈ A → j ∈ S` and `∀ i j : Fin L, (i, j) ∈ B → j ∈ S`), then:
    $$I_\Omega(A : B) \le (|S| \cdot \log q) \cdot (|\partial A| + |\partial B|).$$
  - `mutualInformation_le_rowSupport_mul_log_add_boundary_of_noFullCol`: Symmetrically, if `A` and `B` miss at least one site in every column and have row support in `R : Finset (Fin L)`, then $I_\Omega(A : B) \le (|R| \cdot \log q) \cdot (|\partial A| + |\partial B|)$.
- **Shared-strip two-region complement-strip mutual-information bounds:**
  - `mutualInformation_le_colSupport_compl_mul_log_add_boundary_of_everyRow`: If `A` and `B` each meet every row (`∀ i : Fin L, ∃ j, (i, j) ∈ A` and `∀ i : Fin L, ∃ j, (i, j) ∈ B`) and their complements `Aᶜ` and `Bᶜ` have column support in `S` (`∀ i j : Fin L, (i, j) ∉ A → j ∈ S` and `∀ i j : Fin L, (i, j) ∉ B → j ∈ S`), then:
    $$I_\Omega(A : B) \le (|S| \cdot \log q) \cdot (|\partial A| + |\partial B|).$$
  - `mutualInformation_le_rowSupport_compl_mul_log_add_boundary_of_everyCol`: Symmetrically, if `A` and `B` each meet every column and `Aᶜ`, `Bᶜ` have row support in `R`, then $I_\Omega(A : B) \le (|R| \cdot \log q) \cdot (|\partial A| + |\partial B|)$.
- **Shared-strip two-region two-sided strip-dichotomy bounds:**
  - `mutualInformation_le_colSupport_mul_log_add_bdry_of_noFullRow_or_everyRow`: Whenever `A` and `B` each satisfy either the non-wrapping thin-strip condition (`noFullRow` with column support in `S`) or the percolating complement-strip condition (`everyRow` with complement column support in `S`), then $I_\Omega(A : B) \le (|S| \cdot \log q) \cdot (|\partial A| + |\partial B|)$.
  - `mutualInformation_le_rowSupport_mul_log_add_bdry_of_noFullCol_or_everyCol`: Symmetrically, under the row-strip disjunction on `R`, $I_\Omega(A : B) \le (|R| \cdot \log q) \cdot (|\partial A| + |\partial B|)$.
- **Asymmetric two-region strip-dichotomy mutual-information bounds:**
  - `mutualInformation_le_add_colSupport_mul_log_bdry_of_noFullRow_or_everyRow`: For independent column supports `SA, SB : Finset (Fin L)`, whenever `A` satisfies the two-sided column-strip dichotomy on `SA` and `B` satisfies it on `SB`, then:
    $$I_\Omega(A : B) \le (|SA| \cdot \log q) \cdot |\partial A| + (|SB| \cdot \log q) \cdot |\partial B|.$$
  - `mutualInformation_le_add_rowSupport_mul_log_bdry_of_noFullCol_or_everyCol`: Symmetrically, for independent row supports `RA, RB : Finset (Fin L)`, $I_\Omega(A : B) \le (|RA| \cdot \log q) \cdot |\partial A| + (|RB| \cdot \log q) \cdot |\partial B|$.

*(Scope note: All 8 theorems are explicitly marked `not an area law` in their docstrings because their prefactors scale with strip widths $|S|$, $|SA|$, $|SB|$; they bound arbitrary normalized pure states $\Omega \in \text{State } L\ q$ via subadditivity $I_\Omega(A:B) \le S(\rho_A) + S(\rho_B)$ and do not claim the gapped ground-state area law `uniform_area_law_unconditional`.)*

### 2. Session 1033 R4 Blocker Re-Derivation (Unit 1/1: `haagKastler_is_lcqft_on_minkowski_unconditional`)

Re-verified `haagKastler_is_lcqft_on_minkowski_unconditional` (`PhysProof/Physics/QFT/Axioms/LCQFT.lean:587`) against `PhysProof/Physics/QFT/Axioms/CausalMixin.lean` (lines 344–460) and logged Attempt #38 (`verification:rederivation`) in `.sorry-db`:
- **Proved companion in `CausalMixin.lean`:** `haagKastler_is_lcqft_on_minkowski_causal` (`CausalMixin.lean:411`) already constructs a `CausalLocCovQFT` over `minkowskiGlobHyp` from any `HK : HaagKastlerNet`, proving functorial isotony (`canonicalIncl_refl`, `canonicalIncl_trans`, `canonicalEmbed_incl`), separation-grade locality (`spacelikeSeparatedRegions_locMorphism_separated`), and causal covariance (`canonical_covariance`).
- **Refused degenerate witness:** In `LCQFT.lean:587`, the conclusion `Nonempty (Σ (subalg : Set M_Mink.carrier → Type), ...)` remains trivially inhabitable by `subalg := fun _ => PEmpty` (`IsEmpty.elim`), which is refused under the honesty policy (sessions 649 and 920).
- **Genuine structural boundary:** The sole remaining blocker on the original declaration is equipping `LocCovQFT.algebra` with a multiplicative/C*-algebra structure (`s920-haag-kastler-restatement`) so that `subalg O := HK.localAlgebra O` is non-degenerate and Einstein causality is expressed as algebraic commutativity rather than morphism inequality.

## In plain language

Suppose two regions on a lattice grid—say two detector strips or a narrow filament paired with a perforated bulk sheet—share quantum correlations in a global pure state. If we only use the general 2D Loomis–Whitney inequality, the mutual information between the two regions is bounded by the sum of the squares of their boundary lengths. In Session 1033 we proved eight pure-kernel theorems showing that whenever each region (or its complement) sits inside a column or row corridor, the mutual information between the two regions is bounded linearly by the sum of their boundary perimeters weighted by their individual corridor widths. Crucially, the asymmetric dichotomy theorem lets one region be a thin non-wrapping strip of width $|SA|$ while the second region is a percolating bulk sheet missing only a strip of width $|SB|$, without paying a penalty for the union of the two corridors. We also completed the scheduled R4 audit of the Haag–Kastler-to-locally-covariant-QFT bridge on Minkowski spacetime, confirming that functorial isotony, locality, and covariance are already proved in `CausalMixin.lean` while the multiplicative algebra layer remains the honest structural boundary.

Analogy confidence: 95/100
Breaks down where: Classical corridor-perimeter bounds measure static geometric overlap, whereas the quantum mutual-information bound $I_\Omega(A:B) \le (|SA|\cdot|\partial A| + |SB|\cdot|\partial B|)\log q$ relies on pure-state complement entropy equality $S(\rho_B) = S(\rho_{B^{\mathsf{c}}})$ when region $B$ is in the percolating complement-strip branch (`everyRow`), which holds only when the ambient state $\Omega$ is a normalized pure vector ($\|\Omega\| = 1$).

## Verification & Honesty Summary

- `bash scripts/lake-build.sh PhysProof.Targets.GridIsoperimetry`: **PASS** (`18,328` jobs, `0` warnings, `162` `assert_pure_kernel` declarations verified).
- `bash scripts/lake-build.sh`: **PASS** (`20,535` jobs, `0` errors in `36,860` declarations).
- `python3 scripts/smoke-session-svg.py --strict JOURNAL/session-1033.svg JOURNAL/session-1033.mobile.svg`: **PASS** (`2 SVG(s) clean`).
- `python3 scripts/emission-compliance.py`: **PASS** (`Score: 100/100 (EXCELLENT)`).

## Next Priorities

1. **Extend `PhysProof/Targets/GridIsoperimetry.lean` with pure-kernel conditional-entropy and conditional-mutual-information strip-dichotomy bounds** (`conditionalEntropy` and `conditionalMutualInformation` under thin-strip and complement-strip hypotheses).
2. **Review and integrate any new Codex QFT or dashboard worker submissions** arriving in the coordination registry or seat mailbox.
