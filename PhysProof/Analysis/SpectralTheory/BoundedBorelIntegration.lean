/- @dashboard
id: bounded_borel_integration
label: Bounded-Borel Integration (BorelPVM)
phase: 1
difficulty: hard
blocks: spectral_measure_uniqueness
blockedBy: borel_pvm
desc: The bounded-symbol integration layer at Borel grade — the missing pipe the s776 uniqueness recon identified (the first pre-registered bank risk to survive contact in three stages). Target shape R1-R5 per the program bank §12: port the norm_stepApprox_le family, build the Cauchy limit CLM integralBoundedB for bounded uniformly continuous symbols (the resolvent symbol (t-z)^{-1} is the consumer), matrix elements = offDiagIntegralB, then the resolvent left-inverse over RepresentsBW. Opened s777 with the projection-algebra twins; the Pythagoras/Bessel ports are the s778 brick.
relevance: spectral_uniqueBW (route (ii)) consumes this layer at every step; the legacy all-sets integralBounded rides the weighted_stepFun_L2_convergence debt axiom precisely because this Cauchy leg was never completed — building it at Borel grade for the continuous-bounded class retires the REASON the debt existed, on the grade where the spectral theorem is true.
ref: META/spectral-general-case-program-2026-07-23.md §12, BorelPVM.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Thm VIII.5-VIII.6 | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Schmüdgen, Unbounded Self-adjoint Operators on Hilbert Space, Ch. 4-5 | https://doi.org/10.1007/978-94-007-4753-1 | source
---
# Bounded-Borel integration at Borel grade (Stage 4, R-road)

The integration layer `spectral_uniqueBW`'s resolvent route consumes.
Opened s777; the norm-bound ports and the Cauchy limit are the next bricks.
-/

/- NARRATIVE
The s776 recon found the first genuinely empty drawer of the spectral
general-case program: `BorelPVM.stepApprox` carries only linearity lemmas —
no norm bound, no Cauchy machinery, no limit operator. Route (ii) for
uniqueness needs all three (the resolvent `R_E(z) = ∫ (t − z)⁻¹ dE` is a
limit of step approximations, and the agreement argument runs through its
matrix elements). This file is that layer's home, built brick by brick per
the bank's R1–R5 decomposition. The all-sets file supplies port sources for
the norm bounds (self-contained Pythagoras arguments whose ingredients all
have Borel twins); the Cauchy leg is genuinely new at every grade — the
legacy measurable-symbol route axiomatized it (`weighted_stepFun_L2_convergence`),
and the continuous-bounded class built here dodges that debt honestly.

s777 opens with the projection-algebra twins (`proj_subset`, `proj_commute`,
`proj_subset_zero`): three lines each over `proj_inter`, and the exact
shape the outer-bound port (R1) and the band-localization step (R4) consume.
-/

import PhysProof.Analysis.UnboundedOperator.BorelPVM
import Mathlib.Util.AssertNoSorry

open MeasureTheory Set Function
open scoped ENNReal

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
  [CompleteSpace H]

namespace BorelPVM

/-! ## R0 — the projection algebra twins (s777)

Borel-grade ports of the all-sets `proj_subset` / `proj_commute` /
`proj_subset_zero` (SpectralMeasure.lean §"projection algebra"): pure
`proj_inter` consequences, quantified over measurable sets. R1's outer
bound factors `stepApprox` summands through the window projection with
exactly `proj_subset`; R4's band localization uses `proj_subset_zero`'s
monotonicity shape. -/

/-- **Nesting law**: for measurable `S ⊆ T`, `E(S) ∘ E(T) = E(S)`.
`proj_inter` at `S ∩ T = S`. -/
theorem proj_subset (E : BorelPVM H) {S T : Set ℝ}
    (hS : MeasurableSet S) (hT : MeasurableSet T) (h : S ⊆ T) :
    (E.proj S hS).toClm.comp (E.proj T hT).toClm = (E.proj S hS).toClm := by
  have hinter := E.proj_inter S T hS hT
  rw [E.proj_congr (Set.inter_eq_left.mpr h) (hS.inter hT) hS] at hinter
  exact hinter.symm

/-- **Spectral projections commute** at Borel grade: `proj_inter` plus
`S ∩ T = T ∩ S`. -/
theorem proj_commute (E : BorelPVM H) {S T : Set ℝ}
    (hS : MeasurableSet S) (hT : MeasurableSet T) :
    (E.proj S hS).toClm.comp (E.proj T hT).toClm =
      (E.proj T hT).toClm.comp (E.proj S hS).toClm := by
  rw [← E.proj_inter S T hS hT, ← E.proj_inter T S hT hS,
    E.proj_congr (Set.inter_comm S T) (hS.inter hT) (hT.inter hS)]

/-- **Monotonicity for zero projections**: measurable `S ⊆ T` with
`E(T) = 0` forces `E(S) = 0`. -/
theorem proj_subset_zero (E : BorelPVM H) {S T : Set ℝ}
    (hS : MeasurableSet S) (hT : MeasurableSet T) (h : S ⊆ T)
    (hzero : E.proj T hT = OrthogonalProjection.zero) :
    E.proj S hS = OrthogonalProjection.zero := by
  have hcomp := E.proj_subset hS hT h
  rw [hzero] at hcomp
  simp only [OrthogonalProjection.zero, ContinuousLinearMap.comp_zero] at hcomp
  have hclm_zero : (E.proj S hS).toClm = 0 := hcomp.symm
  cases h_eq : E.proj S hS
  simp only [OrthogonalProjection.zero, OrthogonalProjection.mk.injEq]
  rw [h_eq] at hclm_zero
  exact hclm_zero

/-! ## R1 — the norm-bound family (s778)

Borel-grade ports of the five all-sets results the R2 Cauchy argument
consumes: the dyadic Bessel bound, the uniform operator bound on
`stepApprox`, the outer (annular) estimate, the two-scale decomposition,
and the window-exhaustion limit `E([−n,n))x → x`. Port sources:
`SpectralMeasure.lean` (`sum_norm_sq_proj_le`, `norm_stepApprox_le`,
`norm_stepApprox_outer_le`, `norm_stepApprox_diff_le`) and
`PVMIntegration.lean` (`tendsto_proj_Ico_to_id` plus the private covering
family, liberated below). Every set in sight is an `Ico`, `∅`, or `univ`,
so the measurability witnesses are `measurableSet_Ico`,
`MeasurableSet.empty`, `MeasurableSet.univ` throughout. -/

/-! ### The covering family, liberated

The ℕ-indexed family of unit intervals `g(2k) = [k, k+1)`,
`g(2k+1) = [−(k+1), −k)` exhausting ℝ, with its disjointness, union,
partial-union, and partial-sum lemmas. These are `private` in the
all-sets file, hence unimportable — they are copied here and re-graded
(the partial sum now runs through `BorelPVM.proj_finite_sum` with
explicit measurability witnesses). -/

-- +- liberated from PVMIntegration.lean §covering (s778, s749 sub-drawer pattern)
private def coveringFamily : ℕ → Set ℝ :=
  fun k =>
    let half : ℝ := ↑(k / 2 : ℕ)
    if k % 2 = 0
    then Ico half (half + 1)
    else Ico (-half - 1) (-half)

/-- Every covering cell is an `Ico` (or the degenerate `Ico`), hence Borel. -/
private theorem coveringFamily_measurable (k : ℕ) :
    MeasurableSet (coveringFamily k) := by
  simp only [coveringFamily]
  split_ifs <;> exact measurableSet_Ico

-- +- liberated from PVMIntegration.lean §covering (s778, s749 sub-drawer pattern)
private theorem unit_Ico_disjoint {a b : ℝ} (h : a + 1 ≤ b ∨ b + 1 ≤ a) :
    Disjoint (Ico a (a + 1)) (Ico b (b + 1)) := by
  rw [Set.Ico_disjoint_Ico]
  rcases h with h | h
  · calc min (a + 1) (b + 1) ≤ a + 1 := min_le_left _ _
      _ ≤ b := h
      _ ≤ max a b := le_max_right _ _
  · calc min (a + 1) (b + 1) ≤ b + 1 := min_le_right _ _
      _ ≤ a := h
      _ ≤ max a b := le_max_left _ _

-- +- liberated from PVMIntegration.lean §covering (s778, s749 sub-drawer pattern)
private def coveringLeftR (k : ℕ) : ℝ :=
  if k % 2 = 0 then ↑(k / 2 : ℕ) else -(↑(k / 2 : ℕ) : ℝ) - 1

private theorem coveringFamily_eq (k : ℕ) :
    coveringFamily k = Ico (coveringLeftR k) (coveringLeftR k + 1) := by
  simp only [coveringFamily, coveringLeftR]
  split_ifs with hk
  · rfl
  · congr 1; ring

private theorem coveringLeftR_injective : Function.Injective coveringLeftR := by
  intro i j hij
  simp only [coveringLeftR] at hij
  split_ifs at hij with hi hj hj
  · -- Both even: ↑(i/2) = ↑(j/2), hence i/2 = j/2
    have h12 : (i / 2 : ℕ) = j / 2 := by
      have := hij; push_cast at this; exact_mod_cast this
    omega
  · -- i even, j odd: LHS ≥ 0, RHS < 0, contradiction
    have h1 : (0 : ℝ) ≤ (↑(i / 2 : ℕ) : ℝ) := Nat.cast_nonneg _
    have h2 : (0 : ℝ) ≤ (↑(j / 2 : ℕ) : ℝ) := Nat.cast_nonneg _
    linarith
  · -- i odd, j even: symmetric contradiction
    have h1 : (0 : ℝ) ≤ (↑(j / 2 : ℕ) : ℝ) := Nat.cast_nonneg _
    have h2 : (0 : ℝ) ≤ (↑(i / 2 : ℕ) : ℝ) := Nat.cast_nonneg _
    linarith
  · -- Both odd: -(↑(i/2)) - 1 = -(↑(j/2)) - 1, hence i/2 = j/2
    have h12 : (↑(i / 2 : ℕ) : ℝ) = ↑(j / 2 : ℕ) := by linarith
    have : (i / 2 : ℕ) = j / 2 := by exact_mod_cast h12
    omega

private theorem coveringFamily_disjoint :
    Pairwise (Disjoint on coveringFamily) := by
  intro i j hij
  simp only [Function.onFun, coveringFamily_eq]
  apply unit_Ico_disjoint
  have hne : coveringLeftR i ≠ coveringLeftR j :=
    fun h => hij (coveringLeftR_injective h)
  -- coveringLeftR k is an integer; two distinct integers differ by ≥ 1
  simp only [coveringLeftR] at hne ⊢
  split_ifs at hne ⊢ with hi hj hj
  · -- Both even: distinct naturals cast to ℝ
    have hne' : i / 2 ≠ j / 2 := fun h => hne (congrArg (Nat.cast (R := ℝ)) h)
    rcases Nat.lt_or_gt_of_ne hne' with h | h
    · left
      have : (↑(i / 2 : ℕ) : ℝ) + 1 ≤ ↑(j / 2 : ℕ) := by exact_mod_cast h
      linarith
    · right
      have : (↑(j / 2 : ℕ) : ℝ) + 1 ≤ ↑(i / 2 : ℕ) := by exact_mod_cast h
      linarith
  · -- i even, j odd: ↑(i/2) ≥ 0 and -(↑(j/2)) - 1 ≤ -1
    right
    have h1 : (0 : ℝ) ≤ (↑(i / 2 : ℕ) : ℝ) := Nat.cast_nonneg _
    have h2 : (0 : ℝ) ≤ (↑(j / 2 : ℕ) : ℝ) := Nat.cast_nonneg _
    linarith
  · -- i odd, j even
    left
    have h1 : (0 : ℝ) ≤ (↑(i / 2 : ℕ) : ℝ) := Nat.cast_nonneg _
    have h2 : (0 : ℝ) ≤ (↑(j / 2 : ℕ) : ℝ) := Nat.cast_nonneg _
    linarith
  · -- Both odd: distinct negatives
    have hne' : i / 2 ≠ j / 2 := fun h => hne (by rw [h])
    rcases Nat.lt_or_gt_of_ne hne' with h | h
    · right
      have : (↑(i / 2 : ℕ) : ℝ) + 1 ≤ ↑(j / 2 : ℕ) := by exact_mod_cast h
      linarith
    · left
      have : (↑(j / 2 : ℕ) : ℝ) + 1 ≤ ↑(i / 2 : ℕ) := by exact_mod_cast h
      linarith

private theorem coveringFamily_iUnion_eq :
    ⋃ k, coveringFamily k = Set.univ := by
  ext t
  simp only [Set.mem_iUnion, Set.mem_univ, iff_true]
  by_cases ht : 0 ≤ t
  · -- t ≥ 0: t ∈ [⌊t⌋, ⌊t⌋+1) = coveringFamily (2*⌊t⌋.toNat)
    set n := ⌊t⌋.toNat
    have hn : (n : ℤ) = ⌊t⌋ := Int.toNat_of_nonneg (Int.floor_nonneg.mpr ht)
    have hn_R : (↑n : ℝ) = (↑⌊t⌋ : ℝ) := by
      have : (↑n : ℝ) = (↑(n : ℤ) : ℝ) := by push_cast; ring
      rw [this, hn]
    have hn_lo : (↑n : ℝ) ≤ t := by rw [hn_R]; exact Int.floor_le t
    have hn_hi : t < (↑n : ℝ) + 1 := by
      rw [hn_R]; exact_mod_cast Int.lt_floor_add_one t
    refine ⟨2 * n, ?_⟩
    simp only [coveringFamily, Nat.mul_mod_right, ↓reduceIte,
      Nat.mul_div_cancel_left _ two_pos]
    exact ⟨hn_lo, hn_hi⟩
  · -- t < 0: use ⌊t⌋ to find the right odd-indexed interval
    push_neg at ht
    set a := ⌊t⌋ with ha_def
    have ha_neg : a < 0 := by
      rw [ha_def]
      exact Int.floor_lt.mpr (show t < (0 : ℤ) by exact_mod_cast ht)
    have ha_lo : (↑a : ℝ) ≤ t := Int.floor_le t
    have ha_hi : t < (↑a : ℝ) + 1 := Int.lt_floor_add_one t
    set n := (-a - 1).toNat
    have hn : (n : ℤ) = -a - 1 := Int.toNat_of_nonneg (by omega)
    refine ⟨2 * n + 1, ?_⟩
    simp only [coveringFamily]
    have hmod : (2 * n + 1) % 2 ≠ 0 := by omega
    simp only [hmod, ↓reduceIte]
    have hdiv : (2 * n + 1) / 2 = n := by omega
    rw [hdiv]
    have hn_R : (↑n : ℝ) = -(↑a : ℝ) - 1 := by
      have : (↑n : ℝ) = (↑(n : ℤ) : ℝ) := by push_cast; ring
      rw [this, hn]; push_cast; ring
    constructor
    · linarith
    · linarith

/-- The union of the first 2n covering cells is `[−n, n)`. -/
private theorem coveringFamily_partial_union (n : ℕ) :
    ⋃ k ∈ Finset.range (2 * n), coveringFamily k = Ico (-(n : ℝ)) n := by
  ext t
  simp only [Set.mem_iUnion, Finset.mem_range, Set.mem_Ico]
  constructor
  · -- t in some coveringFamily k with k < 2n → t ∈ [-n, n)
    rintro ⟨k, hk, ht_mem⟩
    rw [coveringFamily_eq] at ht_mem
    simp only [Set.mem_Ico] at ht_mem
    simp only [coveringLeftR] at ht_mem
    split_ifs at ht_mem with hk_even
    · -- Even k: t ∈ [k/2, k/2+1) and k < 2n → k/2 < n
      have hnn : (0 : ℝ) ≤ (↑(k / 2 : ℕ) : ℝ) := Nat.cast_nonneg _
      constructor
      · linarith
      · have h1 : k / 2 < n := Nat.div_lt_of_lt_mul (by omega)
        have : (↑(k / 2 : ℕ) : ℝ) + 1 ≤ (↑n : ℝ) := by exact_mod_cast h1
        linarith
    · -- Odd k: t ∈ [-(k/2)-1, -(k/2)) and k < 2n → -(k/2)-1 ≥ -n
      have h1 : k / 2 < n := Nat.div_lt_of_lt_mul (by omega)
      have hnn : (0 : ℝ) ≤ (↑(k / 2 : ℕ) : ℝ) := Nat.cast_nonneg _
      have hle : (↑(k / 2 : ℕ) : ℝ) + 1 ≤ (↑n : ℝ) := by exact_mod_cast h1
      constructor
      · linarith
      · linarith
  · -- t ∈ [-n, n) → t in some coveringFamily k with k < 2n
    rintro ⟨ht_lo, ht_hi⟩
    by_cases ht0 : 0 ≤ t
    · -- t ∈ [0, n): use k = 2*⌊t⌋.toNat (even)
      set m := ⌊t⌋.toNat
      have hm : (m : ℤ) = ⌊t⌋ := Int.toNat_of_nonneg (Int.floor_nonneg.mpr ht0)
      have hm_R : (↑m : ℝ) = (↑⌊t⌋ : ℝ) := by
        have : (↑m : ℝ) = (↑(m : ℤ) : ℝ) := by push_cast; ring
        rw [this, hm]
      have hm_lt : m < n := by
        have h1 : ⌊t⌋ < (n : ℤ) := Int.floor_lt.mpr (by exact_mod_cast ht_hi)
        have : (m : ℤ) < n := by rw [hm]; exact h1
        exact_mod_cast this
      refine ⟨2 * m, by omega, ?_⟩
      simp only [coveringFamily, Nat.mul_mod_right, ↓reduceIte,
        Nat.mul_div_cancel_left _ two_pos]
      constructor
      · rw [hm_R]; exact Int.floor_le t
      · rw [hm_R]; exact_mod_cast Int.lt_floor_add_one t
    · -- t ∈ [-n, 0): use k = 2*(-⌊t⌋-1).toNat + 1 (odd)
      push_neg at ht0
      set a := ⌊t⌋
      have ha_neg : a < 0 :=
        Int.floor_lt.mpr (show t < (0 : ℤ) by exact_mod_cast ht0)
      set m := (-a - 1).toNat
      have hm : (m : ℤ) = -a - 1 := Int.toNat_of_nonneg (by omega)
      have hm_lt : m < n := by
        have h1 : -(n : ℤ) ≤ a := Int.le_floor.mpr (by exact_mod_cast ht_lo)
        have : (m : ℤ) < n := by rw [hm]; omega
        exact_mod_cast this
      refine ⟨2 * m + 1, by omega, ?_⟩
      simp only [coveringFamily]
      have hmod : (2 * m + 1) % 2 ≠ 0 := by omega
      simp only [hmod, ↓reduceIte]
      have hdiv : (2 * m + 1) / 2 = m := by omega
      rw [hdiv]
      have hm_R : (↑m : ℝ) = -(↑a : ℝ) - 1 := by
        have : (↑m : ℝ) = (↑(m : ℤ) : ℝ) := by push_cast; ring
        rw [this, hm]; push_cast; ring
      constructor
      · have : (↑a : ℝ) ≤ t := Int.floor_le t
        linarith
      · have : t < (↑a : ℝ) + 1 := Int.lt_floor_add_one t
        linarith

/-- Partial sum of the covering family = the window projection `E([−n,n))`,
at Borel grade: the all-sets proof re-graded through
`BorelPVM.proj_finite_sum` / `BorelPVM.proj_congr`. -/
private theorem coveringFamily_partial_sum (E : BorelPVM H) (n : ℕ) (x : H) :
    Finset.sum (Finset.range (2 * n))
      (fun k => (E.proj (coveringFamily k)
        (coveringFamily_measurable k)).toClm x) =
    (E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm x := by
  classical
  set g : ℕ → Set ℝ := fun k => if k < 2 * n then coveringFamily k else ∅
    with hg_def
  have hgm : ∀ i, MeasurableSet (g i) := by
    intro i
    simp only [hg_def]
    split_ifs
    · exact coveringFamily_measurable i
    · exact MeasurableSet.empty
  have hg_disj : Pairwise (Disjoint on g) := by
    intro i j hij
    simp only [Function.onFun, hg_def]
    split_ifs with hi hj hj
    · exact coveringFamily_disjoint hij
    · exact disjoint_empty _
    · exact Set.empty_disjoint _
    · exact disjoint_empty _
  have hg_tail : ∀ k, 2 * n ≤ k → g k = ∅ := by
    intro k hk; simp [hg_def, not_lt.mpr hk]
  have hg_union : ⋃ k, g k = Ico (-(n : ℝ)) n := by
    rw [show ⋃ k, g k = ⋃ k ∈ Finset.range (2 * n), coveringFamily k from by
      ext t
      simp only [Set.mem_iUnion, hg_def, Finset.mem_range]
      constructor
      · rintro ⟨k, hk_mem⟩
        split_ifs at hk_mem with hk
        · exact ⟨k, hk, hk_mem⟩
        · simp at hk_mem
      · rintro ⟨k, hk, hk_mem⟩; exact ⟨k, by simp [hk, hk_mem]⟩]
    exact coveringFamily_partial_union n
  have hfin := E.proj_finite_sum (2 * n) g hgm hg_disj hg_tail x
  rw [E.proj_congr hg_union (MeasurableSet.iUnion hgm) measurableSet_Ico]
    at hfin
  rw [← hfin]
  apply Finset.sum_congr rfl
  intro k hk
  rw [Finset.mem_range] at hk
  rw [E.proj_congr (show coveringFamily k = g k by simp [hg_def, hk])
    (coveringFamily_measurable k) (hgm k)]

/-! ### The five R1 theorems -/

/-- **Dyadic Bessel bound at Borel grade** (port of the all-sets
`ProjectionValuedMeasure.sum_norm_sq_proj_le`, s778). The level-`n` dyadic
cells are pairwise disjoint, so the projected components `E(I_k)x` are
pairwise orthogonal and their total energy `Σ ‖E(I_k)x‖²` cannot exceed
`‖x‖²` — Bessel's inequality for the spectral resolution. Physically: the
Born-rule probability mass a state assigns to disjoint energy bands can
never total more than the state's own norm². This is the summability
input of the uniform bound `norm_stepApprox_le` below. -/
theorem sum_norm_sq_proj_le (E : BorelPVM H) (n : ℕ) (x : H) :
    Finset.sum (Finset.range (2 * n * 2^n))
      (fun k => let ik := (-(n : ℤ) * 2^n + k : ℤ)
        ‖(E.proj (Ico ((ik : ℝ) / 2^n) ((ik + 1 : ℝ) / 2^n))
            measurableSet_Ico).toClm x‖ *
        ‖(E.proj (Ico ((ik : ℝ) / 2^n) ((ik + 1 : ℝ) / 2^n))
            measurableSet_Ico).toClm x‖)
      ≤ ‖x‖ * ‖x‖ := by
  set S := Finset.range (2 * n * 2^n) with hS_def
  set v : ℕ → H := fun k =>
    let ik := (-(n : ℤ) * 2^n + k : ℤ)
    (E.proj (Ico ((ik : ℝ) / 2^n) ((ik + 1 : ℝ) / 2^n))
      measurableSet_Ico).toClm x with hv_def
  have hortho : ∀ i ∈ S, ∀ j ∈ S, i ≠ j →
      @inner ℂ H _ (v i) (v j) = 0 := by
    intro i _ j _ hij
    simp only [v]
    apply E.inner_proj_disjoint
    apply ProjectionValuedMeasure.ico_dyadic_disjoint n
    omega
  have hpyth := ProjectionValuedMeasure.norm_sq_sum_orthogonal S v hortho
  set w := Finset.sum S v with hw_def
  -- ⟨v_k, v_k⟩ = ⟨x, v_k⟩ (self-adjoint + idempotent collapse)
  have hinner_eq : ∀ k, @inner ℂ H _ (v k) (v k) = @inner ℂ H _ x (v k) := by
    intro k
    simp only [v]
    set ik := (-(n : ℤ) * 2^n + k : ℤ)
    set P := E.proj (Ico ((ik : ℝ) / 2^n) ((ik + 1 : ℝ) / 2^n))
      measurableSet_Ico
    calc @inner ℂ H _ (P.toClm x) (P.toClm x)
        = @inner ℂ H _ x (P.toClm (P.toClm x)) := by rw [P.self_adjoint]
      _ = @inner ℂ H _ x (P.toClm x) := by rw [P.apply_apply]
  -- ‖w‖² = Σ ‖v_k‖² = Σ re⟨x, v_k⟩ = re⟨x, w⟩
  have hwnorm_eq : ‖w‖ * ‖w‖ = RCLike.re (@inner ℂ H _ x w) := by
    rw [hpyth]
    have hre : Finset.sum S (fun k => ‖v k‖ * ‖v k‖) =
        Finset.sum S (fun k => RCLike.re (@inner ℂ H _ x (v k))) := by
      congr 1; ext k
      rw [show ‖v k‖ * ‖v k‖ = RCLike.re (@inner ℂ H _ (v k) (v k)) from
        (inner_self_eq_norm_mul_norm (𝕜 := ℂ) (v k)).symm, hinner_eq]
    rw [hre, ← map_sum, inner_sum]
  -- Cauchy–Schwarz: re⟨x, w⟩ ≤ ‖x‖ ‖w‖, hence ‖w‖ ≤ ‖x‖
  have hCS : RCLike.re (@inner ℂ H _ x w) ≤ ‖x‖ * ‖w‖ :=
    le_trans (RCLike.re_le_norm _) (norm_inner_le_norm x w)
  have hw_le : ‖w‖ ≤ ‖x‖ := by
    by_cases hw : ‖w‖ = 0
    · rw [hw]; exact norm_nonneg x
    · have hwpos : 0 < ‖w‖ := lt_of_le_of_ne (norm_nonneg w) (Ne.symm hw)
      nlinarith
  calc Finset.sum S (fun k => ‖v k‖ * ‖v k‖)
      = ‖w‖ * ‖w‖ := hpyth.symm
    _ ≤ ‖x‖ * ‖x‖ := mul_le_mul hw_le hw_le (norm_nonneg w) (norm_nonneg x)

/-- **Uniform operator bound on the dyadic step approximation** (port of
the all-sets `ProjectionValuedMeasure.norm_stepApprox_le`, s778). For a
symbol with `‖f‖∞ ≤ C`, every `stepApprox E f n` is bounded by `C` on
every state — the family is a `‖f‖∞`-scaled contraction family,
uniformly in the resolution `n`. Proof: Pythagoras over the orthogonal
dyadic components, the per-cell bound `‖f(val_k)‖ ≤ C`, and the Bessel
step `sum_norm_sq_proj_le`. This equicontinuity is what lets the R2
Cauchy argument pass from a dense set to all of `H`. -/
theorem norm_stepApprox_le (E : BorelPVM H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C)
    (hf : ∀ t, ‖f t‖ ≤ C) (n : ℕ) (x : H) :
    ‖(stepApprox E f n) x‖ ≤ C * ‖x‖ := by
  -- Rewrite the applied sum into the dyadic-endpoint spelling
  have happly : (stepApprox E f n) x =
      Finset.sum (Finset.range (2 * n * 2^n)) (fun k =>
        let ik := (-(n : ℤ) * (2 : ℤ)^n + k : ℤ)
        f ((ik : ℝ) / (2 : ℝ)^n) •
          (E.proj (Ico ((ik : ℝ) / 2^n) ((ik + 1 : ℝ) / 2^n))
            measurableSet_Ico).toClm x) := by
    simp only [stepApprox, ContinuousLinearMap.sum_apply,
      ContinuousLinearMap.smul_apply]
    congr 1; ext k; push_cast; ring_nf
  rw [happly]
  set S := Finset.range (2 * n * 2^n) with hS_def
  set pv : ℕ → H := fun k =>
    let ik := (-(n : ℤ) * (2 : ℤ)^n + k : ℤ)
    (E.proj (Ico ((ik : ℝ) / 2^n) ((ik + 1 : ℝ) / 2^n))
      measurableSet_Ico).toClm x with hpv_def
  set w : ℕ → H := fun k =>
    let ik := (-(n : ℤ) * (2 : ℤ)^n + k : ℤ)
    f ((ik : ℝ) / (2 : ℝ)^n) • pv k with hw_def
  have hortho_pv : ∀ i ∈ S, ∀ j ∈ S, i ≠ j →
      @inner ℂ H _ (pv i) (pv j) = 0 := by
    intro i _ j _ hij
    simp only [pv]
    apply E.inner_proj_disjoint
    apply ProjectionValuedMeasure.ico_dyadic_disjoint n
    omega
  have hortho : ∀ i ∈ S, ∀ j ∈ S, i ≠ j →
      @inner ℂ H _ (w i) (w j) = 0 := by
    intro i hi j hj hij
    simp only [w, inner_smul_left, inner_smul_right]
    rw [hortho_pv i hi j hj hij]
    ring
  have hpyth := ProjectionValuedMeasure.norm_sq_sum_orthogonal S w hortho
  suffices hsq : ‖Finset.sum S w‖ * ‖Finset.sum S w‖ ≤
      C * C * (‖x‖ * ‖x‖) by
    have h1 := norm_nonneg (Finset.sum S w)
    have h2 := mul_nonneg hC (norm_nonneg x)
    by_contra hcon
    push_neg at hcon
    have hlt : C * ‖x‖ < ‖Finset.sum S w‖ := hcon
    have hsq_lt : C * C * (‖x‖ * ‖x‖) <
        ‖Finset.sum S w‖ * ‖Finset.sum S w‖ := by nlinarith
    linarith
  rw [hpyth]
  -- Per-cell bound ‖w_k‖² ≤ C² ‖pv_k‖², spelling-independent
  have key : ∀ a b : ℝ, 0 ≤ a → a ≤ C → 0 ≤ b →
      a * b * (a * b) ≤ C * C * (b * b) := by
    intro a b ha0 haC hb0
    have hab : a * b * (a * b) = a * a * (b * b) := by ring
    rw [hab]
    exact mul_le_mul (mul_le_mul haC haC ha0 hC) le_rfl (mul_self_nonneg _)
      (mul_self_nonneg _)
  have hbound : ∀ k, ‖w k‖ * ‖w k‖ ≤ C * C * (‖pv k‖ * ‖pv k‖) := by
    intro k
    simp only [w, norm_smul]
    exact key _ _ (norm_nonneg _) (hf _) (norm_nonneg _)
  have hsum : Finset.sum S (fun i => ‖w i‖ * ‖w i‖) ≤
      C * C * Finset.sum S (fun i => ‖pv i‖ * ‖pv i‖) := by
    calc Finset.sum S (fun i => ‖w i‖ * ‖w i‖)
        ≤ Finset.sum S (fun i => C * C * (‖pv i‖ * ‖pv i‖)) :=
          Finset.sum_le_sum (fun k _ => hbound k)
      _ = C * C * Finset.sum S (fun i => ‖pv i‖ * ‖pv i‖) := by
          rw [← Finset.mul_sum]
  have hbessel : Finset.sum S (fun i => ‖pv i‖ * ‖pv i‖) ≤ ‖x‖ * ‖x‖ :=
    E.sum_norm_sq_proj_le n x
  linarith [mul_le_mul_of_nonneg_left hbessel (mul_self_nonneg (a := C))]

/-- **Outer (annular) estimate** (port of the all-sets
`ProjectionValuedMeasure.norm_stepApprox_outer_le`, s778). The part of
`stepApprox E f m · x` not captured through the window `E([−n,n))` is
controlled by `C · ‖x − E([−n,n))x‖` — the symbol can amplify the
spectral tail of the state by at most its sup-norm. One line: linearity
folds the difference into a single argument, then the uniform bound
applies. This is the tail term of the R2 oscillation estimate. -/
theorem norm_stepApprox_outer_le (E : BorelPVM H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C) (hf : ∀ t, ‖f t‖ ≤ C)
    (n m : ℕ) (x : H) :
    ‖(stepApprox E f m) x -
        (stepApprox E f m)
          ((E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm x)‖ ≤
      C * ‖x - (E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm x‖ := by
  rw [← map_sub]
  exact E.norm_stepApprox_le f C hC hf m _

/-- **Two-scale decomposition of the step-approximation difference**
(port of the all-sets `ProjectionValuedMeasure.norm_stepApprox_diff_le`,
s778). `T_m x − T_n x` splits into an outer part (spectral mass outside
`[−n,n)`, bounded by `C‖x − E([−n,n))x‖` via `norm_stepApprox_outer_le`)
plus an inner refinement part (how much the symbol's dyadic sampling
moves between resolutions `n` and `m` inside the window). For uniformly
continuous symbols the inner part is killed by uniform continuity and the
outer part by `tendsto_proj_Ico_to_id` — the two jaws of the R2 Cauchy
argument for `integralBoundedB`. -/
theorem norm_stepApprox_diff_le (E : BorelPVM H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C)
    (hf : ∀ t, ‖f t‖ ≤ C) (n m : ℕ) (x : H) :
    ‖(stepApprox E f m) x - (stepApprox E f n) x‖ ≤
    C * ‖x - (E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm x‖ +
    ‖(stepApprox E f m)
        ((E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm x) -
      (stepApprox E f n) x‖ := by
  have hdecomp : (stepApprox E f m) x - (stepApprox E f n) x =
      ((stepApprox E f m) x -
        (stepApprox E f m)
          ((E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm x)) +
      ((stepApprox E f m)
          ((E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm x) -
        (stepApprox E f n) x) := by
    abel
  rw [hdecomp]
  calc ‖_ + _‖
      ≤ ‖(stepApprox E f m) x -
            (stepApprox E f m)
              ((E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm x)‖ +
          ‖(stepApprox E f m)
              ((E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm x) -
            (stepApprox E f n) x‖ := norm_add_le _ _
    _ ≤ C * ‖x - (E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm x‖ +
          ‖(stepApprox E f m)
              ((E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm x) -
            (stepApprox E f n) x‖ := by
        gcongr
        exact E.norm_stepApprox_outer_le f C hC hf n m x

/-- **Window exhaustion at Borel grade** (port of the all-sets
`tendsto_proj_Ico_to_id`, PVMIntegration.lean, s778). The spectral
windows `E([−n,n))x` converge to `x`: σ-additivity along the liberated
covering family gives `Σ_{k<N} E(g_k)x → E(ℝ)x = x`, and `E([−n,n))x`
is exactly the partial sum at `N = 2n`. Physically: every state is
recovered in the limit of ever-wider energy windows — no probability
mass hides at spectral infinity. Supplies the density leg of the R2
Cauchy argument (convergence on ⋃ ran E([−n,n)) extends to `H`). -/
theorem tendsto_proj_Ico_to_id (E : BorelPVM H) (x : H) :
    Filter.Tendsto
      (fun (n : ℕ) => (E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm x)
      Filter.atTop (nhds x) := by
  have htend := E.proj_iUnion_disjoint coveringFamily
    coveringFamily_measurable coveringFamily_disjoint x
  rw [E.proj_congr coveringFamily_iUnion_eq
    (MeasurableSet.iUnion coveringFamily_measurable) MeasurableSet.univ,
    E.proj_univ] at htend
  simp only [OrthogonalProjection.id, ContinuousLinearMap.id_apply] at htend
  have hsubseq :
      (fun (n : ℕ) =>
        (E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm x) =
      (fun (n : ℕ) => Finset.sum (Finset.range (2 * n))
        (fun k => (E.proj (coveringFamily k)
          (coveringFamily_measurable k)).toClm x)) := by
    ext n; exact (coveringFamily_partial_sum E n x).symm
  rw [hsubseq]
  exact htend.comp (Filter.tendsto_atTop_atTop_of_monotone
    (fun a b h => by omega) (fun b => ⟨b, by omega⟩))

end BorelPVM

/-! ## Inline probes (CLAUDE.md core principle 6) -/

section Probes

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
  [CompleteSpace H]

-- The nesting law at a concrete pair of nested bands.
example (E : BorelPVM H) :
    (E.proj (Ico (0:ℝ) 1) measurableSet_Ico).toClm.comp
      (E.proj (Ico (-1:ℝ) 2) measurableSet_Ico).toClm
    = (E.proj (Ico (0:ℝ) 1) measurableSet_Ico).toClm :=
  E.proj_subset _ _ (fun t ht => ⟨by linarith [ht.1], by linarith [ht.2]⟩)

-- Commutation is symmetric in the two bands.
example (E : BorelPVM H) (S T : Set ℝ) (hS : MeasurableSet S)
    (hT : MeasurableSet T) :
    (E.proj S hS).toClm.comp (E.proj T hT).toClm =
      (E.proj T hT).toClm.comp (E.proj S hS).toClm :=
  E.proj_commute hS hT

-- R1: the constant-one symbol yields a uniformly-bounded (contraction) family.
example (E : BorelPVM H) (n : ℕ) (x : H) :
    ‖(BorelPVM.stepApprox E (fun _ => (1 : ℂ)) n) x‖ ≤ 1 * ‖x‖ :=
  E.norm_stepApprox_le _ 1 zero_le_one (fun _ => by norm_num) n x

-- R1: the Bessel bound at a concrete resolution level.
example (E : BorelPVM H) (x : H) :
    Finset.sum (Finset.range (2 * 2 * 2^2))
      (fun k => let ik := (-(2 : ℤ) * 2^2 + k : ℤ)
        ‖(E.proj (Ico ((ik : ℝ) / 2^2) ((ik + 1 : ℝ) / 2^2))
            measurableSet_Ico).toClm x‖ *
        ‖(E.proj (Ico ((ik : ℝ) / 2^2) ((ik + 1 : ℝ) / 2^2))
            measurableSet_Ico).toClm x‖)
      ≤ ‖x‖ * ‖x‖ :=
  E.sum_norm_sq_proj_le 2 x

-- R1: the spectral windows reconstruct every state in the limit.
example (E : BorelPVM H) (x : H) :
    Filter.Tendsto
      (fun (n : ℕ) => (E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm x)
      Filter.atTop (nhds x) :=
  E.tendsto_proj_Ico_to_id x

end Probes

end PhysProof
