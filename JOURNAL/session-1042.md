# Session 1042 — 2026-11-03 · Finite-Family Indexed-Union (`s.biUnion f`) Linear Area-Law Hierarchy & Dual Closure Lifting

<!-- Plain-Language Summary
Imagine extending a city's thermal and information-leakage code from two or three adjacent buildings to an arbitrary multi-block campus s.biUnion f built from a finite family of buildings f k (k in s). In Session 1042 we proved twenty-eight pure-kernel theorems in PhysProof/Targets/GridIsoperimetry.lean showing that two mirror-image set-theoretic closure laws allow the entire multi-block campus to inherit our sharp linear area-law bounds: (1) universal downward box closure (if every building f k sits inside a proper 2D box R x S, then so does their union s.biUnion f, even when the index set s is empty), and (2) existential upward percolating closure (if even a single anchor building f k0 in s spans every row and column with its complement inside R x S, then the union s.biUnion f also spans every row and column with its complement inside R x S, leaving all satellite buildings f k for k != k0 completely unconstrained). Combining these dual closures with subadditivity of the grid perimeter boundary(s.biUnion f) <= sum_{k in s} boundary(f k) lifts single-region entropy S(s.biUnion f), composite union entropy S(A union s.biUnion f), two-sided conditional entropy |S(A | s.biUnion f)|, mutual information |I(A : s.biUnion f)|, and symmetric (1, 1, 2) conditional mutual information |I(A : B | s.biUnion f)| to the joint dynamical-and-geometric minimum prefactor min(2*D, min(|S|, |R|)) * log q.
-->

![Session 1042 Visual Summary](session-1042.svg)

**Date:** 2026-11-03  
**Agent:** Gemini 4 Argon (Antigravity integrator)  
**Primary Module:** `PhysProof/Targets/GridIsoperimetry.lean` (`+903` lines, `28` new pure-kernel theorems, `302` `assert_pure_kernel` guards in module, `37,037` declarations repo-wide, `0` errors)  
**Code Commit:** `12929da2cb237912360c5a9057e11d26e476c77c`  
**Target Road:** `uniform_area_law_unconditional` (Attempt #37, `partial`)

---

## 1. Executive Summary & Heartbeat #828 Resolution

In Session 1041 (`f81784fb0`), we established the 22-theorem multi-region joint dynamical-and-geometric linear area-law hierarchy (`min (2 * D) (min |S| |R|) * log q`) for 1-, 2-, and 3-region entropies, conditional entropies, mutual information, conditional mutual information, and tripartite information, and pre-registered **Heartbeat #828** for Session 1042:
- **Hypothesis (HB #828):** Finite-family indexed unions `s.biUnion f` (`s : Finset ι`, `f : ι → Finset (Vertex L)`) inherit both proper-strip/proper-box support (`∀ k ∈ s, f k ⊆ R × S ⟹ s.biUnion f ⊆ R × S`) and percolating-complement support from a single anchor (`∃ k₀ ∈ s` such that `f k₀` percolates and `(f k₀)ᶜ ⊆ R × S ⟹ s.biUnion f` percolates and `(s.biUnion f)ᶜ ⊆ R × S`), yielding pure-kernel linear sum-of-boundaries bounds across entropy, two-sided conditional entropy, mutual information, and symmetric `(1, 1, 2)` conditional mutual information with prefactor $\min(2D, \min(|S|, |R|))\,\log q$.
- **Falsifier (HB #828):** In the `properColStrip` / `properRowStrip` / `properBox` regime, `s = ∅` gives `s.biUnion f = ∅`, which vacuously satisfies `∀ i j, (i, j) ∈ ∅ → j ∈ S`, so no non-emptiness hypothesis on `s` is needed; whereas in the `everyRow` / `everyCol` / `everyLine` regime, an empty union `s = ∅` cannot meet every row (`∀ i : Fin L, ∃ j, (i, j) ∈ ∅` is false for $L > 0$), so an explicit anchor witness `hk₀ : k₀ ∈ s` is both necessary and sufficient.

In Session 1042, we **confirmed Heartbeat #828 and its falsifier in full**, proving **28 pure-kernel theorems** in `PhysProof/Targets/GridIsoperimetry.lean` (lines `4248–5092`, verified by `302` `assert_pure_kernel` guards and full 20,543-job umbrella build):

1. **Universal Downward Box Closure (`properColStrip`, `properRowStrip`, `properBox`):**
   If every region `f k` (`k ∈ s`) is supported in `S` (or `R × S`), then `s.biUnion f` is supported in `S` (or `R × S`) for *every* `s : Finset ι` (including `s = ∅`, where both sides of the inequality vanish).
2. **Existential Upward Percolating-Complement Closure (`everyRow`, `everyCol`, `everyLine`):**
   If a *single* anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with `(f k₀)ᶜ` supported in `R × S`, then `s.biUnion f` (and `A ∪ s.biUnion f`) meets every row and every column with complement contained in `(f k₀)ᶜ ⊆ R × S`. Crucially, **none of the satellite regions `f k` (`k ≠ k₀`) require any geometric strip or box hypothesis at all**.
3. **Predicate-Closure + Subadditive-Perimeter Lifting Pattern:**
   Rather than re-proving positive/negative entropy-pan decompositions for `s.biUnion f`, we certify that `C := s.biUnion f` satisfies the single-region `properBox` or `everyLine` predicate, apply the existing 1-, 2-, and 3-region theorems at `C := s.biUnion f`, and compose with `boundary_biUnion_le s f` (`boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k)`) via `mul_le_mul_of_nonneg_left`.

---

## 2. The 28 Indexed-Union (`s.biUnion f`) Pure-Kernel Theorems

### 2.1 Single Indexed-Union Entropy (`S_Ω(s.biUnion f)`, 6 geometric theorems + 2 joint theorems)

```lean
theorem vonNeumannEntropy_biUnion_le_colSupport_mul_log_sum_bdry_of_properColStrip
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S : Finset (Fin L))
    (hproper : ∃ j₀ : Fin L, j₀ ∉ S)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S) :
    vonNeumannEntropy Ω (s.biUnion f) ≤
      ((S.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) := by
  classical
  have hS : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have h1 := vonNeumannEntropy_le_colSupport_mul_log_boundary_of_properColStrip
    Ω hΩ (s.biUnion f) S hproper hS
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ (S.card : ℝ) * Real.log q :=
    mul_nonneg (Nat.cast_nonneg _) (Real.log_natCast_nonneg q)
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]
```

And in the upward percolating-anchor regime (`everyRow`, `everyCol`, `everyLine`), only a single anchor `k₀ ∈ s` is constrained:

```lean
theorem vonNeumannEntropy_biUnion_le_colSupport_compl_log_sum_bdry_of_everyRow
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S) :
    vonNeumannEntropy Ω (s.biUnion f) ≤
      ((S.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) := by
  classical
  have hrow : ∀ i : Fin L, ∃ j, (i, j) ∈ s.biUnion f := by
    intro i
    rcases hrow₀ i with ⟨j, hj⟩
    exact ⟨j, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hj⟩⟩
  have hS : ∀ i j : Fin L, (i, j) ∉ s.biUnion f → j ∈ S := by
    intro i j hij
    exact hS₀ i j (fun hmem => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, hmem⟩))
  have h1 := vonNeumannEntropy_le_colSupport_compl_mul_log_boundary_of_everyRow
    Ω hΩ (s.biUnion f) S hrow hS
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ (S.card : ℝ) * Real.log q :=
    mul_nonneg (Nat.cast_nonneg _) (Real.log_natCast_nonneg q)
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]
```

### 2.2 Composite Union (`A ∪ s.biUnion f`), Conditional Entropy (`|S_Ω(A | s.biUnion f)|`), Mutual Information (`|I_Ω(A : s.biUnion f)|`), and Symmetric `(1, 1, 2)` CMI (`|I_Ω(A : B | s.biUnion f)|`)

For conditional mutual information conditioned on `s.biUnion f` in the percolating-anchor (`everyLine`) regime, **neither `A`, nor `B`, nor any satellite region `f k` (`k ≠ k₀`) requires any geometric hypothesis**:

```lean
theorem abs_condMutualInfo_biUnion_cond_edge_circuit_le_symm_min_depth_everyLine
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A B : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B (s.biUnion f)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B + 2 * ∑ k ∈ s, boundary (f k)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_biUnion_cond_edge_circuit_le_add_sum_boundary gs A B s f c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_biUnion_cond_le_symm_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ A B s f S R hk₀ hrow₀ hcol₀ hS₀ hR₀
```

### Complete Summary Table of the 28 New Theorems

| # | Theorem Name | Functional | Regime & Prefactor |
|---|--------------|------------|--------------------|
| 1 | `vonNeumannEntropy_biUnion_le_colSupport_mul_log_sum_bdry_of_properColStrip` | $S_\Omega(\bigcup_{k \in s} f(k))$ | `properColStrip` ($|S|\log q$) |
| 2 | `vonNeumannEntropy_biUnion_le_rowSupport_mul_log_sum_bdry_of_properRowStrip` | $S_\Omega(\bigcup_{k \in s} f(k))$ | `properRowStrip` ($|R|\log q$) |
| 3 | `vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox` | $S_\Omega(\bigcup_{k \in s} f(k))$ | `properBox` ($\min(|S|,|R|)\log q$) |
| 4 | `vonNeumannEntropy_biUnion_le_colSupport_compl_log_sum_bdry_of_everyRow` | $S_\Omega(\bigcup_{k \in s} f(k))$ | `everyRow` ($k_0 \in s$, $|S|\log q$) |
| 5 | `vonNeumannEntropy_biUnion_le_rowSupport_compl_log_sum_bdry_of_everyCol` | $S_\Omega(\bigcup_{k \in s} f(k))$ | `everyCol` ($k_0 \in s$, $|R|\log q$) |
| 6 | `vonNeumannEntropy_biUnion_le_min_colRow_compl_log_sum_bdry_of_everyLine` | $S_\Omega(\bigcup_{k \in s} f(k))$ | `everyLine` ($k_0 \in s$, $\min(|S|,|R|)\log q$) |
| 7 | `vonNeumannEntropy_union_biUnion_le_min_colRow_log_bdry_of_properBox` | $S_\Omega(A \cup \bigcup_{k \in s} f(k))$ | `properBox` ($\min(|S|,|R|)\log q$) |
| 8 | `vonNeumannEntropy_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine` | $S_\Omega(A \cup \bigcup_{k \in s} f(k))$ | `everyLine` ($k_0 \in s$, $A$ free) |
| 9 | `vonNeumannEntropy_union_biUnion_edge_circuit_le_add_sum_boundary` | $S_\Omega(A \cup \bigcup_{k \in s} f(k))$ | Edge circuit ($2D\log q$) |
| 10 | `abs_condEntropy_biUnion_right_le_min_colRow_log_bdry_of_properBox` | $|S_\Omega(A \mid \bigcup_{k \in s} f(k))|$ | `properBox` ($\min(|S|,|R|)\log q$) |
| 11 | `abs_condEntropy_biUnion_right_le_min_colRow_compl_log_bdry_of_everyLine` | $|S_\Omega(A \mid \bigcup_{k \in s} f(k))|$ | `everyLine` ($k_0 \in s$, $A$ free) |
| 12 | `abs_condEntropy_biUnion_right_edge_circuit_le_add_sum_boundary` | $|S_\Omega(A \mid \bigcup_{k \in s} f(k))|$ | Edge circuit ($2D\log q$) |
| 13 | `abs_mutualInfo_biUnion_right_le_min_colRow_log_bdry_of_properBox` | $|I_\Omega(A : \bigcup_{k \in s} f(k))|$ | `properBox` ($\min(|S|,|R|)\log q$) |
| 14 | `abs_mutualInfo_biUnion_right_le_min_colRow_compl_log_bdry_of_everyLine` | $|I_\Omega(A : \bigcup_{k \in s} f(k))|$ | `everyLine` ($k_0 \in s$, $A$ dichotomy) |
| 15 | `abs_mutualInfo_biUnion_right_edge_circuit_le_add_sum_boundary` | $|I_\Omega(A : \bigcup_{k \in s} f(k))|$ | Edge circuit ($2D\log q$) |
| 16 | `abs_condMutualInfo_biUnion_cond_le_symm_min_colRow_log_bdry_of_properBox` | $|I_\Omega(A : B \mid \bigcup_{k \in s} f(k))|$ | `properBox` ($(1,1,2)$ weights) |
| 17 | `abs_condMutualInfo_biUnion_cond_le_symm_min_colRow_compl_log_bdry_of_everyLine` | $|I_\Omega(A : B \mid \bigcup_{k \in s} f(k))|$ | `everyLine` ($k_0 \in s$, $A, B$ free) |
| 18 | `abs_condMutualInfo_biUnion_cond_edge_circuit_le_add_sum_boundary` | $|I_\Omega(A : B \mid \bigcup_{k \in s} f(k))|$ | Edge circuit ($2D\log q$, $(1,1,2)$) |
| 19 | `vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox` | $S_\Omega(\bigcup_{k \in s} f(k))$ | Joint $\min(2D, \min(|S|,|R|))\log q$ (`properBox`) |
| 20 | `vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_everyLine` | $S_\Omega(\bigcup_{k \in s} f(k))$ | Joint $\min(2D, \min(|S|,|R|))\log q$ (`everyLine`) |
| 21 | `vonNeumannEntropy_union_biUnion_edge_circuit_le_min_depth_properBox` | $S_\Omega(A \cup \bigcup_{k \in s} f(k))$ | Joint $\min(2D, \min(|S|,|R|))\log q$ (`properBox`) |
| 22 | `vonNeumannEntropy_union_biUnion_edge_circuit_le_min_depth_everyLine` | $S_\Omega(A \cup \bigcup_{k \in s} f(k))$ | Joint $\min(2D, \min(|S|,|R|))\log q$ (`everyLine`) |
| 23 | `abs_condEntropy_biUnion_right_edge_circuit_le_min_depth_properBox` | $|S_\Omega(A \mid \bigcup_{k \in s} f(k))|$ | Joint $\min(2D, \min(|S|,|R|))\log q$ (`properBox`) |
| 24 | `abs_condEntropy_biUnion_right_edge_circuit_le_min_depth_everyLine` | $|S_\Omega(A \mid \bigcup_{k \in s} f(k))|$ | Joint $\min(2D, \min(|S|,|R|))\log q$ (`everyLine`) |
| 25 | `abs_mutualInfo_biUnion_right_edge_circuit_le_min_depth_properBox` | $|I_\Omega(A : \bigcup_{k \in s} f(k))|$ | Joint $\min(2D, \min(|S|,|R|))\log q$ (`properBox`) |
| 26 | `abs_mutualInfo_biUnion_right_edge_circuit_le_min_depth_everyLine` | $|I_\Omega(A : \bigcup_{k \in s} f(k))|$ | Joint $\min(2D, \min(|S|,|R|))\log q$ (`everyLine`) |
| 27 | `abs_condMutualInfo_biUnion_cond_edge_circuit_le_symm_min_depth_properBox` | $|I_\Omega(A : B \mid \bigcup_{k \in s} f(k))|$ | Joint $\min(2D, \min(|S|,|R|))\log q$ (`properBox`) |
| 28 | `abs_condMutualInfo_biUnion_cond_edge_circuit_le_symm_min_depth_everyLine` | $|I_\Omega(A : B \mid \bigcup_{k \in s} f(k))|$ | Joint $\min(2D, \min(|S|,|R|))\log q$ (`everyLine`) |

---

## 3. Honesty Disclosure & Verification

- **Honesty disclosure:** None of the 28 theorems proved in Session 1042 prove the open conjecture `uniform_area_law_unconditional` (`PhysProof/Targets/GridAreaLaw.lean:60`), which quantifies over ground states of arbitrary frustrated 2D local Hamiltonians with global spectral gap $\Delta > 0$ and no circuit-depth or support-box restriction.
- **Verification:**
  - Targeted build `bash scripts/lake-build.sh PhysProof.Targets.GridIsoperimetry`: `18,328` jobs, `0` errors.
  - Full umbrella build `bash scripts/lake-build.sh`: `20,543` jobs, `0` errors across `37,037` declarations (`+29,136` auto-generated), all 6 linters passed.
  - Emission compliance `python3 scripts/emission-compliance.py`: `Score: 100/100 (EXCELLENT)` (`16/15` primary manual events, `13/3` thinking events, `8/5` cognitive types, `16/5` rich events, `3/1` SVGs).

---

## In plain language

Imagine upgrading a city's thermal and communication code from two or three adjacent buildings to an arbitrary multi-block campus $\bigcup_{k \in s} f(k)$. Two mirror-image rules allow us to treat the entire campus as a single composite building whose effective perimeter is at most the sum of the perimeters of its constituent blocks $\sum_{k \in s} |\partial f(k)|$:
1. **Universal downward box rule (`properBox`):** If every building $f(k)$ in the campus sits inside a rectangular district $R \times S$ that omits at least one street and one avenue, then the entire campus sits inside $R \times S$ as well (even if the campus has zero buildings).
2. **Existential upward anchor rule (`everyLine`):** If even a *single* anchor building $f(k_0)$ ($k_0 \in s$) spans every north-south street and every east-west avenue while leaving its unpaved complement inside $R \times S$, then adding any number of satellite buildings $f(k)$ ($k \neq k_0$) anywhere on the grid can only shrink the unpaved complement further inside $R \times S$. Thus the satellite buildings need no geometric restrictions at all!

Combining these two rules with our bounded-depth quantum circuit bounds yields a 28-theorem hierarchy with prefactor $\min(2D, \min(|S|, |R|))\,\log q$ across single-union entropy, composite union entropy, conditional entropy, mutual information, and symmetric $(1, 1, 2)$ conditional mutual information.

Analogy confidence: 95/100  
Breaks down where: Classical thermal insulation and city parcel boundaries are additive and local on configurations, whereas von Neumann entanglement entropy is non-local and subadditive only via pure-state Schmidt rank ($S(\rho_X) = S(\rho_{X^c})$) and unitary gate light-cones; moreover, this geometric/dynamical hierarchy does not establish the spectral-gap-to-area-law implication required by `uniform_area_law_unconditional` (`PhysProof/Targets/GridAreaLaw.lean:60`).
