/- @dashboard
id: bounded_borel_integration
label: Bounded-Borel Integration (BorelPVM)
phase: 1
difficulty: hard
blocks: spectral_measure_uniqueness
blockedBy: borel_pvm
desc: The bounded-symbol integration layer at Borel grade — the missing pipe the s776 uniqueness recon identified (the first pre-registered bank risk to survive contact in three stages). Target shape R1-R5 per the program bank §12: port the norm_stepApprox_le family, build the Cauchy limit CLM integralBoundedB for bounded uniformly continuous symbols (the resolvent symbol (t-z)^{-1} is the consumer), matrix elements = offDiagIntegralB, then the resolvent left-inverse over RepresentsBW. Opened s777 with the projection-algebra twins; the Pythagoras/Bessel ports are the s778 brick.
relevance: spectral_uniqueBW (route (ii)) consumes this layer at every step; the legacy all-sets integralBounded rides the weighted_stepFun_L2_convergence axiom (once ledgered as Mathlib debt; kernel-refuted s800/s801 per .refuted-axioms.json, so its carriers are warrant-empty) precisely because this Cauchy leg was never completed — building it at Borel grade for the continuous-bounded class retires the REASON that axiom was introduced, on the grade where the spectral theorem is true.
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
import Mathlib.MeasureTheory.Integral.Bochner.ContinuousLinearMap
import Mathlib.MeasureTheory.Integral.DominatedConvergence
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

/-! ## R2 — the Cauchy limit and `integralBoundedB` (s779)

The heart of the bounded functional calculus at Borel grade: for a bounded
uniformly continuous symbol `f`, the dyadic step approximations
`stepApprox E f n x` form a Cauchy sequence for every state `x`, and the
limits assemble into a continuous linear map `integralBoundedB` with the
contraction bound `‖(∫ f dE) x‖ ≤ C·‖x‖`. This leg is genuinely new at
every grade of the repository — the legacy all-sets route *axiomatized*
exactly this convergence for the measurable class
(`weighted_stepFun_L2_convergence`, once named as debt, kernel-refuted s800/s801).
Building the limit honestly for the uniformly continuous bounded class —
which contains the resolvent symbol `t ↦ (t − z)⁻¹` for `Im z ≠ 0`, with
modulus bound `1/|Im z|`, the consumer of record for `spectral_uniqueBW`
route (ii) — retires the reason that debt existed, on the grade where the
spectral theorem is true.

The Cauchy argument has two jaws from R1 and a hinge built here:
- **refinement re-expansion** — each level-`n` dyadic cell is the disjoint
  union of its `2^(m−n)` level-`m` subcells, so `stepApprox E f n` and
  `stepApprox E f m` both expand over the *same* fine grid on the window
  `[−n, n)` (cells outside the window annihilate windowed states);
- **oscillation estimate** — on a common fine cell the two expansions
  sample `f` at gridpoints at distance `≤ 1/2ⁿ`, so Pythagoras over the
  orthogonal fine components plus the Bessel bound turn uniform continuity
  into `‖S_m y − S_n y‖ ≤ ε·‖x‖` on windowed states `y`;
- **window exhaustion** — `tendsto_proj_Ico_to_id` (R1) makes the windowed
  state as close to `x` as needed, while `norm_stepApprox_le` (R1) controls
  the two off-window corrections uniformly in the resolution. -/

/-- **Interval splitting into consecutive translates**: `[c, c + K·h)` is
the union of the `K` width-`h` cells `[c + i·h, c + (i+1)·h)`. At
`h = 1/2^m`, `K = 2^(m−n)` this is the refinement re-expansion of a coarse
dyadic cell at set level. Induction on `K` over
`Set.Ico_union_Ico_eq_Ico`; no floor arithmetic needed. -/
private theorem Ico_eq_biUnion_Ico_step (c h : ℝ) (hh : 0 ≤ h) (K : ℕ) :
    Ico c (c + K * h) =
      ⋃ i ∈ Finset.range K, Ico (c + i * h) (c + (i + 1) * h) := by
  induction K with
  | zero => simp
  | succ K ih =>
    rw [Finset.range_add_one, Finset.set_biUnion_insert, ← ih, Set.union_comm,
      Set.Ico_union_Ico_eq_Ico
        (le_add_of_nonneg_right (by positivity))
        (by linarith [hh])]
    congr 1
    push_cast
    ring

/-- **A coarse dyadic cell is the union of its fine subcells** (set level):
for `n ≤ m`, `[a/2ⁿ, (a+1)/2ⁿ)` is the union over `i < 2^(m−n)` of
`[jᵢ/2^m, (jᵢ+1)/2^m)` with `jᵢ = a·2^(m−n) + i`. The cast-arithmetic core
of the R2 refinement step (the s778 covering-family idiom one level down). -/
private theorem dyadic_coarse_eq_biUnion_fine {n m : ℕ} (hnm : n ≤ m) (a : ℤ) :
    Ico ((a : ℝ) / (2 : ℝ)^n) (((a : ℝ) + 1) / (2 : ℝ)^n) =
      ⋃ i ∈ Finset.range (2^(m-n)),
        Ico (((a * (2 : ℤ)^(m-n) + (i : ℤ) : ℤ) : ℝ) / (2 : ℝ)^m)
          ((((a * (2 : ℤ)^(m-n) + (i : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^m) := by
  have h2n : (0 : ℝ) < (2 : ℝ)^n := by positivity
  have h2m : (0 : ℝ) < (2 : ℝ)^m := by positivity
  have hpowR : (2 : ℝ)^n * (2 : ℝ)^(m-n) = (2 : ℝ)^m := by
    rw [← pow_add]; congr 1; omega
  have key := Ico_eq_biUnion_Ico_step ((a : ℝ) / (2 : ℝ)^n) (1 / (2 : ℝ)^m)
    (by positivity) (2^(m-n))
  have hend : (a : ℝ) / (2 : ℝ)^n + ((2^(m-n) : ℕ) : ℝ) * (1 / (2 : ℝ)^m) =
      ((a : ℝ) + 1) / (2 : ℝ)^n := by
    push_cast
    field_simp
    linear_combination hpowR
  rw [hend] at key
  rw [key]
  apply Set.iUnion₂_congr
  intro i _
  congr 1
  · push_cast
    field_simp
    linear_combination (-(a : ℝ)) * hpowR
  · push_cast
    field_simp
    linear_combination (-(a : ℝ)) * hpowR

/-- **Refinement re-expansion at operator level**: the window projection of
a coarse dyadic cell applied to any state is the finite sum of its fine
subcell projections — `proj_finite_sum` (finite additivity) over the
set-level split `dyadic_coarse_eq_biUnion_fine`. -/
private theorem proj_dyadic_coarse_apply (E : BorelPVM H) {n m : ℕ}
    (hnm : n ≤ m) (a : ℤ) (z : H) :
    (E.proj (Ico ((a : ℝ) / (2 : ℝ)^n) (((a : ℝ) + 1) / (2 : ℝ)^n))
      measurableSet_Ico).toClm z =
    Finset.sum (Finset.range (2^(m-n))) (fun i =>
      (E.proj (Ico (((a * (2 : ℤ)^(m-n) + (i : ℤ) : ℤ) : ℝ) / (2 : ℝ)^m)
          ((((a * (2 : ℤ)^(m-n) + (i : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^m))
        measurableSet_Ico).toClm z) := by
  classical
  set M := 2^(m-n) with hM_def
  set g : ℕ → Set ℝ := fun i =>
    if i < M
    then Ico (((a * (2 : ℤ)^(m-n) + (i : ℤ) : ℤ) : ℝ) / (2 : ℝ)^m)
      ((((a * (2 : ℤ)^(m-n) + (i : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^m)
    else ∅ with hg_def
  have hgm : ∀ i, MeasurableSet (g i) := by
    intro i
    simp only [hg_def]
    split_ifs
    · exact measurableSet_Ico
    · exact MeasurableSet.empty
  have hg_disj : Pairwise (Disjoint on g) := by
    intro i j hij
    simp only [Function.onFun, hg_def]
    split_ifs with hi hj hj
    · apply ProjectionValuedMeasure.ico_dyadic_disjoint m
      intro hcon
      exact hij (by exact_mod_cast add_left_cancel hcon)
    · exact disjoint_empty _
    · exact Set.empty_disjoint _
    · exact disjoint_empty _
  have hg_tail : ∀ k, M ≤ k → g k = ∅ := by
    intro k hk; simp [hg_def, not_lt.mpr hk]
  have hfin := E.proj_finite_sum M g hgm hg_disj hg_tail z
  have hg_union : ⋃ k, g k =
      Ico ((a : ℝ) / (2 : ℝ)^n) (((a : ℝ) + 1) / (2 : ℝ)^n) := by
    rw [show ⋃ k, g k = ⋃ i ∈ Finset.range M,
        Ico (((a * (2 : ℤ)^(m-n) + (i : ℤ) : ℤ) : ℝ) / (2 : ℝ)^m)
          ((((a * (2 : ℤ)^(m-n) + (i : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^m) from by
      ext t
      simp only [Set.mem_iUnion, hg_def, Finset.mem_range]
      constructor
      · rintro ⟨k, hk_mem⟩
        split_ifs at hk_mem with hk
        · exact ⟨k, hk, hk_mem⟩
        · simp at hk_mem
      · rintro ⟨k, hk, hk_mem⟩; exact ⟨k, by rw [if_pos hk]; exact hk_mem⟩]
    exact (dyadic_coarse_eq_biUnion_fine hnm a).symm
  rw [E.proj_congr hg_union (MeasurableSet.iUnion hgm) measurableSet_Ico]
    at hfin
  rw [← hfin]
  apply Finset.sum_congr rfl
  intro i hi
  rw [Finset.mem_range] at hi
  rw [E.proj_congr (show g i =
      Ico (((a * (2 : ℤ)^(m-n) + (i : ℤ) : ℤ) : ℝ) / (2 : ℝ)^m)
        ((((a * (2 : ℤ)^(m-n) + (i : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^m) from by
    simp only [hg_def]; rw [if_pos hi]) (hgm i) measurableSet_Ico]

/-- The R1 dyadic-endpoint `happly` restatement, extracted as a reusable
lemma: `stepApprox` applied to a state, with every cell spelled through its
integer endpoint `ik = −n·2ⁿ + k` over `2ⁿ` (the spelling
`ico_dyadic_disjoint` and the refinement lemmas consume). -/
private theorem stepApprox_apply_eq (E : BorelPVM H) (f : ℝ → ℂ) (n : ℕ)
    (x : H) :
    (stepApprox E f n) x =
      Finset.sum (Finset.range (2 * n * 2^n)) (fun k =>
        f (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n) •
          (E.proj (Ico (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
              ((((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n))
            measurableSet_Ico).toClm x) := by
  simp only [stepApprox, ContinuousLinearMap.sum_apply,
    ContinuousLinearMap.smul_apply]
  congr 1
  ext k
  push_cast
  ring_nf

/-- **Coarse expansion over the fine grid** (Lemma B of the oscillation
estimate): `stepApprox E f n` applied to any state re-expands as a sum over
the level-`m` fine grid of the window `[−n, n)`, each fine cell carrying the
symbol sampled at its *coarse* gridpoint. Pure finite additivity inside
each coarse cell — no window hypothesis needed. -/
private theorem stepApprox_coarse_apply_eq (E : BorelPVM H) (f : ℝ → ℂ)
    {n m : ℕ} (hnm : n ≤ m) (z : H) :
    (stepApprox E f n) z =
      Finset.sum (Finset.range (2 * n * 2^n) ×ˢ Finset.range (2^(m-n)))
        (fun p =>
          f (((-(n : ℤ) * (2 : ℤ)^n + (p.1 : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n) •
            (E.proj (Ico
                ((((-(n : ℤ) * (2 : ℤ)^n + (p.1 : ℤ)) * (2 : ℤ)^(m-n)
                    + (p.2 : ℤ) : ℤ) : ℝ) / (2 : ℝ)^m)
                (((((-(n : ℤ) * (2 : ℤ)^n + (p.1 : ℤ)) * (2 : ℤ)^(m-n)
                    + (p.2 : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^m))
              measurableSet_Ico).toClm z) := by
  rw [stepApprox_apply_eq E f n z, Finset.sum_product]
  apply Finset.sum_congr rfl
  intro k hk
  rw [proj_dyadic_coarse_apply E hnm (-(n : ℤ) * (2 : ℤ)^n + (k : ℤ)) z,
    Finset.smul_sum]

/-- **General Bessel bound**: for any finite pairwise-disjoint measurable
family, the projected components of a state are pairwise orthogonal and
their total energy is at most `‖x‖²`. Index-type-general upgrade of the R1
dyadic Bessel bound `sum_norm_sq_proj_le`, consumed by the R2 oscillation
estimate over the pair-indexed fine grid.

s821: made public. It is the Borel twin of the all-sets
`ProjectionValuedMeasure.sum_norm_sq_proj_disjoint_le`, and the Borel-grade
port of the Wick-rotation spectral-Laplace brick
(`Physics/QFT/Constructive/WickRotation.lean`) consumes it over the
gap-restricted dyadic cells. Per PROTOCOLS.md § Private Lemma Convention —
default to public for lemmas that may serve other files. -/
theorem sum_norm_sq_proj_le_of_disjoint (E : BorelPVM H) {ι : Type*}
    (S : Finset ι) (g : ι → Set ℝ) (hg : ∀ i, MeasurableSet (g i))
    (hdisj : ∀ i ∈ S, ∀ j ∈ S, i ≠ j → Disjoint (g i) (g j)) (x : H) :
    Finset.sum S (fun i => ‖(E.proj (g i) (hg i)).toClm x‖ *
      ‖(E.proj (g i) (hg i)).toClm x‖) ≤ ‖x‖ * ‖x‖ := by
  set v : ι → H := fun i => (E.proj (g i) (hg i)).toClm x with hv_def
  have hortho : ∀ i ∈ S, ∀ j ∈ S, i ≠ j →
      @inner ℂ H _ (v i) (v j) = 0 := by
    intro i hi j hj hij
    simp only [v]
    exact E.inner_proj_disjoint (hg i) (hg j) (hdisj i hi j hj hij) x x
  have hpyth := ProjectionValuedMeasure.norm_sq_sum_orthogonal S v hortho
  set w := Finset.sum S v with hw_def
  have hinner_eq : ∀ k, @inner ℂ H _ (v k) (v k) = @inner ℂ H _ x (v k) := by
    intro k
    simp only [v]
    set P := E.proj (g k) (hg k)
    calc @inner ℂ H _ (P.toClm x) (P.toClm x)
        = @inner ℂ H _ x (P.toClm (P.toClm x)) := by rw [P.self_adjoint]
      _ = @inner ℂ H _ x (P.toClm x) := by rw [P.apply_apply]
  have hwnorm_eq : ‖w‖ * ‖w‖ = RCLike.re (@inner ℂ H _ x w) := by
    rw [hpyth]
    have hre : Finset.sum S (fun k => ‖v k‖ * ‖v k‖) =
        Finset.sum S (fun k => RCLike.re (@inner ℂ H _ x (v k))) := by
      congr 1; ext k
      rw [show ‖v k‖ * ‖v k‖ = RCLike.re (@inner ℂ H _ (v k) (v k)) from
        (inner_self_eq_norm_mul_norm (𝕜 := ℂ) (v k)).symm, hinner_eq]
    rw [hre, ← map_sum, inner_sum]
  have hCS : RCLike.re (@inner ℂ H _ x w) ≤ ‖x‖ * ‖w‖ :=
    le_trans (RCLike.re_le_norm _) (norm_inner_le_norm x w)
  have hw_le : ‖w‖ ≤ ‖x‖ := by
    by_cases hw : ‖w‖ = 0
    · rw [hw]; exact norm_nonneg x
    · have hwpos : 0 < ‖w‖ := lt_of_le_of_ne (norm_nonneg w) (Ne.symm hw)
      nlinarith
  calc Finset.sum S (fun i => ‖v i‖ * ‖v i‖)
      = ‖w‖ * ‖w‖ := hpyth.symm
    _ ≤ ‖x‖ * ‖x‖ := mul_le_mul hw_le hw_le (norm_nonneg w) (norm_nonneg x)

/-- **Uniform bound for disjointly-supported combinations**: coefficients
bounded by `B` on pairwise-disjoint cells give `‖Σ cᵢ • E(gᵢ)x‖ ≤ B·‖x‖` —
Pythagoras over the orthogonal components plus the general Bessel bound.
This converts the per-cell oscillation `‖f(s) − f(t)‖ ≤ ε` of a uniformly
continuous symbol into the operator estimate of
`norm_stepApprox_window_diff_le`. -/
private theorem norm_sum_smul_proj_le (E : BorelPVM H) {ι : Type*}
    (S : Finset ι) (c : ι → ℂ) (g : ι → Set ℝ) (hg : ∀ i, MeasurableSet (g i))
    (hdisj : ∀ i ∈ S, ∀ j ∈ S, i ≠ j → Disjoint (g i) (g j))
    {B : ℝ} (hB : 0 ≤ B) (hc : ∀ i ∈ S, ‖c i‖ ≤ B) (x : H) :
    ‖Finset.sum S (fun i => c i • (E.proj (g i) (hg i)).toClm x)‖ ≤
      B * ‖x‖ := by
  set pv : ι → H := fun i => (E.proj (g i) (hg i)).toClm x with hpv_def
  set w : ι → H := fun i => c i • pv i with hw_def
  have hortho_pv : ∀ i ∈ S, ∀ j ∈ S, i ≠ j →
      @inner ℂ H _ (pv i) (pv j) = 0 := by
    intro i hi j hj hij
    simp only [pv]
    exact E.inner_proj_disjoint (hg i) (hg j) (hdisj i hi j hj hij) x x
  have hortho : ∀ i ∈ S, ∀ j ∈ S, i ≠ j →
      @inner ℂ H _ (w i) (w j) = 0 := by
    intro i hi j hj hij
    simp only [w, inner_smul_left, inner_smul_right]
    rw [hortho_pv i hi j hj hij]
    ring
  have hpyth := ProjectionValuedMeasure.norm_sq_sum_orthogonal S w hortho
  suffices hsq : ‖Finset.sum S w‖ * ‖Finset.sum S w‖ ≤
      B * B * (‖x‖ * ‖x‖) by
    have h1 := norm_nonneg (Finset.sum S w)
    have h2 := mul_nonneg hB (norm_nonneg x)
    by_contra hcon
    have hlt : B * ‖x‖ < ‖Finset.sum S w‖ := not_le.mp hcon
    have hsq_lt : B * B * (‖x‖ * ‖x‖) <
        ‖Finset.sum S w‖ * ‖Finset.sum S w‖ := by nlinarith
    linarith
  rw [hpyth]
  have key : ∀ a b : ℝ, 0 ≤ a → a ≤ B → 0 ≤ b →
      a * b * (a * b) ≤ B * B * (b * b) := by
    intro a b ha0 haB hb0
    have hab : a * b * (a * b) = a * a * (b * b) := by ring
    rw [hab]
    exact mul_le_mul (mul_le_mul haB haB ha0 hB) le_rfl (mul_self_nonneg _)
      (mul_self_nonneg _)
  have hbound : ∀ i ∈ S, ‖w i‖ * ‖w i‖ ≤ B * B * (‖pv i‖ * ‖pv i‖) := by
    intro i hi
    simp only [w, norm_smul]
    exact key _ _ (norm_nonneg _) (hc i hi) (norm_nonneg _)
  have hsum : Finset.sum S (fun i => ‖w i‖ * ‖w i‖) ≤
      B * B * Finset.sum S (fun i => ‖pv i‖ * ‖pv i‖) := by
    calc Finset.sum S (fun i => ‖w i‖ * ‖w i‖)
        ≤ Finset.sum S (fun i => B * B * (‖pv i‖ * ‖pv i‖)) :=
          Finset.sum_le_sum hbound
      _ = B * B * Finset.sum S (fun i => ‖pv i‖ * ‖pv i‖) := by
          rw [← Finset.mul_sum]
  have hbessel : Finset.sum S (fun i => ‖pv i‖ * ‖pv i‖) ≤ ‖x‖ * ‖x‖ :=
    sum_norm_sq_proj_le_of_disjoint E S g hg hdisj x
  linarith [mul_le_mul_of_nonneg_left hbessel (mul_self_nonneg (a := B))]

/-- Projections onto sets with empty intersection annihilate in
composition, in applied form: `E(S)(E(T)x) = 0` when `S ∩ T = ∅`.
`proj_inter` + `proj_congr` + `proj_empty` — the mechanism by which fine
cells outside the window `[−n, n)` kill windowed states in the R2
oscillation estimate. -/
private theorem proj_apply_proj_eq_zero_of_inter_empty (E : BorelPVM H)
    {S T : Set ℝ} (hS : MeasurableSet S) (hT : MeasurableSet T)
    (h : S ∩ T = ∅) (x : H) :
    (E.proj S hS).toClm ((E.proj T hT).toClm x) = 0 := by
  have h1 : (E.proj (S ∩ T) (hS.inter hT)).toClm x =
      (E.proj S hS).toClm ((E.proj T hT).toClm x) := by
    rw [E.proj_inter S T hS hT]; rfl
  rw [← h1, E.proj_congr h (hS.inter hT) MeasurableSet.empty, E.proj_empty]
  simp [OrthogonalProjection.zero]

/-- **Window expansion over the fine grid** (Lemma A of the oscillation
estimate): on a windowed state `y = E([−n,n))x`, the level-`m` step
approximation collapses to the fine cells inside the window — level-`m`
cells outside `[−n, n)` annihilate `y` by the projection algebra, and the
survivors reindex as (coarse cell k, subcell i) pairs. The symbol is
sampled at the *fine* gridpoints, in contrast to
`stepApprox_coarse_apply_eq`; the difference of the two expansions is the
oscillation sum. -/
private theorem stepApprox_window_apply_eq (E : BorelPVM H) (f : ℝ → ℂ)
    {n m : ℕ} (hnm : n ≤ m) (x : H) :
    (stepApprox E f m)
        ((E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm x) =
      Finset.sum (Finset.range (2 * n * 2^n) ×ˢ Finset.range (2^(m-n)))
        (fun p =>
          f ((((-(n : ℤ) * (2 : ℤ)^n + (p.1 : ℤ)) * (2 : ℤ)^(m-n)
              + (p.2 : ℤ) : ℤ) : ℝ) / (2 : ℝ)^m) •
            (E.proj (Ico
                ((((-(n : ℤ) * (2 : ℤ)^n + (p.1 : ℤ)) * (2 : ℤ)^(m-n)
                    + (p.2 : ℤ) : ℤ) : ℝ) / (2 : ℝ)^m)
                (((((-(n : ℤ) * (2 : ℤ)^n + (p.1 : ℤ)) * (2 : ℤ)^(m-n)
                    + (p.2 : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^m))
              measurableSet_Ico).toClm
              ((E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm x)) := by
  have hpowN : (2 : ℕ)^n * 2^(m-n) = 2^m := by rw [← pow_add]; congr 1; omega
  have hpowZ : (2 : ℤ)^n * (2 : ℤ)^(m-n) = (2 : ℤ)^m := by
    rw [← pow_add]; congr 1; omega
  have h2m : (0 : ℝ) < (2 : ℝ)^m := by positivity
  rw [stepApprox_apply_eq E f m
    ((E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm x)]
  calc Finset.sum (Finset.range (2 * m * 2^m)) (fun k =>
        f (((-(m : ℤ) * (2 : ℤ)^m + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^m) •
          (E.proj (Ico
              (((-(m : ℤ) * (2 : ℤ)^m + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^m)
              ((((-(m : ℤ) * (2 : ℤ)^m + (k : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^m))
            measurableSet_Ico).toClm
            ((E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm x))
      = Finset.sum (Finset.Ico ((m - n) * 2^m) ((m + n) * 2^m)) (fun k =>
        f (((-(m : ℤ) * (2 : ℤ)^m + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^m) •
          (E.proj (Ico
              (((-(m : ℤ) * (2 : ℤ)^m + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^m)
              ((((-(m : ℤ) * (2 : ℤ)^m + (k : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^m))
            measurableSet_Ico).toClm
            ((E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm x)) := by
        refine (Finset.sum_subset ?_ ?_).symm
        · intro k' hk'
          rw [Finset.mem_Ico] at hk'
          rw [Finset.mem_range]
          calc k' < (m + n) * 2^m := hk'.2
            _ ≤ 2 * m * 2^m := Nat.mul_le_mul_right _ (by omega)
        · intro k' _ hk''
          have hcell : Ico
              (((-(m : ℤ) * (2 : ℤ)^m + (k' : ℤ) : ℤ) : ℝ) / (2 : ℝ)^m)
              ((((-(m : ℤ) * (2 : ℤ)^m + (k' : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^m)
              ∩ Ico (-(n : ℝ)) (n : ℝ) = ∅ := by
            apply Set.eq_empty_iff_forall_notMem.mpr
            rintro t ⟨⟨ht1, ht2⟩, ht3, ht4⟩
            rcases Nat.lt_or_ge k' ((m + n) * 2^m) with hlt2 | hge
            · have hlt : k' < (m - n) * 2^m := by
                rcases Nat.lt_or_ge k' ((m - n) * 2^m) with h | h
                · exact h
                · exact absurd (Finset.mem_Ico.mpr ⟨h, hlt2⟩) hk''
              have hkZ : (k' : ℤ) < ((m : ℤ) - n) * (2 : ℤ)^m := by
                have hc1 : ((m - n : ℕ) : ℤ) = (m : ℤ) - n := by omega
                calc (k' : ℤ) < (((m - n) * 2^m : ℕ) : ℤ) := by
                      exact_mod_cast hlt
                  _ = ((m : ℤ) - n) * (2 : ℤ)^m := by push_cast [hc1]; ring
              have hz : ((((-(m : ℤ) * (2 : ℤ)^m + (k' : ℤ) : ℤ) : ℝ) + 1) /
                  (2 : ℝ)^m) ≤ -(n : ℝ) := by
                rw [div_le_iff₀ h2m]
                have hZ : -(m : ℤ) * (2 : ℤ)^m + (k' : ℤ) + 1 ≤
                    -(n : ℤ) * (2 : ℤ)^m := by linarith
                calc (((-(m : ℤ) * (2 : ℤ)^m + (k' : ℤ) : ℤ) : ℝ) + 1)
                    = ((-(m : ℤ) * (2 : ℤ)^m + (k' : ℤ) + 1 : ℤ) : ℝ) := by
                      push_cast; ring
                  _ ≤ ((-(n : ℤ) * (2 : ℤ)^m : ℤ) : ℝ) := by
                      exact_mod_cast hZ
                  _ = -(n : ℝ) * (2 : ℝ)^m := by push_cast; ring
              linarith
            · have hkZ : ((m : ℤ) + n) * (2 : ℤ)^m ≤ (k' : ℤ) := by
                calc ((m : ℤ) + n) * (2 : ℤ)^m
                    = (((m + n) * 2^m : ℕ) : ℤ) := by push_cast; ring
                  _ ≤ (k' : ℤ) := by exact_mod_cast hge
              have hz : (n : ℝ) ≤
                  ((-(m : ℤ) * (2 : ℤ)^m + (k' : ℤ) : ℤ) : ℝ) / (2 : ℝ)^m := by
                rw [le_div_iff₀ h2m]
                have hZ : (n : ℤ) * (2 : ℤ)^m ≤
                    -(m : ℤ) * (2 : ℤ)^m + (k' : ℤ) := by linarith
                calc (n : ℝ) * (2 : ℝ)^m
                    = (((n : ℤ) * (2 : ℤ)^m : ℤ) : ℝ) := by push_cast; ring
                  _ ≤ ((-(m : ℤ) * (2 : ℤ)^m + (k' : ℤ) : ℤ) : ℝ) := by
                      exact_mod_cast hZ
              linarith
          rw [proj_apply_proj_eq_zero_of_inter_empty E measurableSet_Ico
            measurableSet_Ico hcell x, smul_zero]
    _ = Finset.sum (Finset.range ((m + n) * 2^m - (m - n) * 2^m)) (fun r =>
        f (((-(m : ℤ) * (2 : ℤ)^m + ((m - n) * 2^m + r : ℕ) : ℤ) : ℝ) /
            (2 : ℝ)^m) •
          (E.proj (Ico
              (((-(m : ℤ) * (2 : ℤ)^m + ((m - n) * 2^m + r : ℕ) : ℤ) : ℝ) /
                (2 : ℝ)^m)
              ((((-(m : ℤ) * (2 : ℤ)^m + ((m - n) * 2^m + r : ℕ) : ℤ) : ℝ) + 1) /
                (2 : ℝ)^m))
            measurableSet_Ico).toClm
            ((E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm x)) :=
      Finset.sum_Ico_eq_sum_range _ _ _
    _ = Finset.sum (Finset.range (2 * n * 2^n * 2^(m-n))) (fun r =>
        f (((-(m : ℤ) * (2 : ℤ)^m + ((m - n) * 2^m + r : ℕ) : ℤ) : ℝ) /
            (2 : ℝ)^m) •
          (E.proj (Ico
              (((-(m : ℤ) * (2 : ℤ)^m + ((m - n) * 2^m + r : ℕ) : ℤ) : ℝ) /
                (2 : ℝ)^m)
              ((((-(m : ℤ) * (2 : ℤ)^m + ((m - n) * 2^m + r : ℕ) : ℤ) : ℝ) + 1) /
                (2 : ℝ)^m))
            measurableSet_Ico).toClm
            ((E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm x)) := by
      rw [show (m + n) * 2^m - (m - n) * 2^m = 2 * n * 2^n * 2^(m-n) from by
        rw [← Nat.sub_mul, mul_assoc, hpowN]
        congr 1
        omega]
    _ = Finset.sum (Finset.range (2 * n * 2^n) ×ˢ Finset.range (2^(m-n)))
        (fun p =>
          f ((((-(n : ℤ) * (2 : ℤ)^n + (p.1 : ℤ)) * (2 : ℤ)^(m-n)
              + (p.2 : ℤ) : ℤ) : ℝ) / (2 : ℝ)^m) •
            (E.proj (Ico
                ((((-(n : ℤ) * (2 : ℤ)^n + (p.1 : ℤ)) * (2 : ℤ)^(m-n)
                    + (p.2 : ℤ) : ℤ) : ℝ) / (2 : ℝ)^m)
                (((((-(n : ℤ) * (2 : ℤ)^n + (p.1 : ℤ)) * (2 : ℤ)^(m-n)
                    + (p.2 : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^m))
              measurableSet_Ico).toClm
              ((E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm x)) := by
      refine (Finset.sum_nbij'
        (i := fun p : ℕ × ℕ => p.1 * 2^(m-n) + p.2)
        (j := fun r => (r / 2^(m-n), r % 2^(m-n))) ?_ ?_ ?_ ?_ ?_).symm
      · rintro ⟨p1, p2⟩ hp
        rw [Finset.mem_product] at hp
        obtain ⟨hp1, hp2⟩ := hp
        rw [Finset.mem_range] at hp1 hp2 ⊢
        have h5 : p1 + 1 ≤ 2 * n * 2^n := hp1
        calc p1 * 2^(m-n) + p2 < p1 * 2^(m-n) + 2^(m-n) :=
              Nat.add_lt_add_left hp2 _
          _ = (p1 + 1) * 2^(m-n) := by ring
          _ ≤ 2 * n * 2^n * 2^(m-n) := Nat.mul_le_mul_right _ h5
      · intro r hr
        rw [Finset.mem_range] at hr
        rw [Finset.mem_product]
        constructor
        · rw [Finset.mem_range]
          exact (Nat.div_lt_iff_lt_mul (by positivity)).mpr hr
        · rw [Finset.mem_range]
          exact Nat.mod_lt _ (by positivity)
      · rintro ⟨p1, p2⟩ hp
        rw [Finset.mem_product] at hp
        obtain ⟨hp1, hp2⟩ := hp
        rw [Finset.mem_range] at hp2
        dsimp only
        rw [Prod.mk.injEq]
        constructor
        · rw [mul_comm, Nat.mul_add_div (by positivity),
            Nat.div_eq_of_lt hp2, add_zero]
        · rw [mul_comm, Nat.mul_add_mod, Nat.mod_eq_of_lt hp2]
      · intro r _
        dsimp only
        rw [mul_comm]
        exact Nat.div_add_mod r (2^(m-n))
      · rintro ⟨p1, p2⟩ _
        have hik : (-(m : ℤ) * (2 : ℤ)^m +
            (((m - n) * 2^m + (p1 * 2^(m-n) + p2) : ℕ) : ℤ) : ℤ) =
            (-(n : ℤ) * (2 : ℤ)^n + (p1 : ℤ)) * (2 : ℤ)^(m-n) + (p2 : ℤ) := by
          have hc1 : ((m - n : ℕ) : ℤ) = (m : ℤ) - n := by omega
          push_cast [hc1]
          linear_combination (n : ℤ) * hpowZ
        exact congrArg (fun j : ℤ =>
          f ((j : ℝ) / (2 : ℝ)^m) •
            (E.proj (Ico ((j : ℝ) / (2 : ℝ)^m) (((j : ℝ) + 1) / (2 : ℝ)^m))
              measurableSet_Ico).toClm
              ((E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm x))
          hik.symm

/-- **The oscillation estimate** (the heart of R2). On a windowed state
`y = E([−n,n))x`, two step approximations at resolutions `n ≤ m` differ by
at most `ε·‖x‖` whenever the symbol oscillates by at most `ε` over
distances `≤ 1/2ⁿ`. Both operators expand over the same level-`m` fine grid
(`stepApprox_window_apply_eq` / `stepApprox_coarse_apply_eq`); on each fine
cell the sampled gridpoints lie in one coarse cell, so every coefficient of
the difference has norm `≤ ε`; Pythagoras + Bessel
(`norm_sum_smul_proj_le`) finish. Physically: refining the energy
resolution of a spectral Riemann sum moves the operator by no more than the
symbol's modulus of continuity — uniform in the state. -/
theorem norm_stepApprox_window_diff_le (E : BorelPVM H) (f : ℝ → ℂ)
    {n m : ℕ} (hnm : n ≤ m) (x : H) {ε : ℝ}
    (hosc : ∀ s t : ℝ, |s - t| ≤ 1 / 2^n → ‖f s - f t‖ ≤ ε) :
    ‖(stepApprox E f m)
        ((E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm x) -
      (stepApprox E f n)
        ((E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm x)‖ ≤
      ε * ‖x‖ := by
  have h2n : (0 : ℝ) < (2 : ℝ)^n := by positivity
  have h2m : (0 : ℝ) < (2 : ℝ)^m := by positivity
  have hpowR : (2 : ℝ)^n * (2 : ℝ)^(m-n) = (2 : ℝ)^m := by
    rw [← pow_add]; congr 1; omega
  have hε : 0 ≤ ε := by
    have h0 := hosc 0 0 (by simp only [sub_self, abs_zero]; positivity)
    simpa using h0
  rw [stepApprox_window_apply_eq E f hnm x,
    stepApprox_coarse_apply_eq E f hnm
      ((E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm x),
    ← Finset.sum_sub_distrib]
  simp only [← sub_smul]
  have hyx : ‖(E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm x‖ ≤ ‖x‖ :=
    OrthogonalProjection.norm_apply_le _ x
  refine le_trans (norm_sum_smul_proj_le E
    (Finset.range (2 * n * 2^n) ×ˢ Finset.range (2^(m-n)))
    (fun p =>
      f ((((-(n : ℤ) * (2 : ℤ)^n + (p.1 : ℤ)) * (2 : ℤ)^(m-n)
          + (p.2 : ℤ) : ℤ) : ℝ) / (2 : ℝ)^m) -
        f (((-(n : ℤ) * (2 : ℤ)^n + (p.1 : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n))
    (fun p => Ico
        ((((-(n : ℤ) * (2 : ℤ)^n + (p.1 : ℤ)) * (2 : ℤ)^(m-n)
            + (p.2 : ℤ) : ℤ) : ℝ) / (2 : ℝ)^m)
        (((((-(n : ℤ) * (2 : ℤ)^n + (p.1 : ℤ)) * (2 : ℤ)^(m-n)
            + (p.2 : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^m))
    (fun _ => measurableSet_Ico) ?_ hε ?_
    ((E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm x))
    (mul_le_mul_of_nonneg_left hyx hε)
  · -- Pairwise disjointness of the fine cells: the pair index is read off
    -- the ℤ endpoint by Euclidean uniqueness.
    rintro ⟨p1, p2⟩ hp ⟨q1, q2⟩ hq hpq
    simp only [Finset.mem_product, Finset.mem_range] at hp hq
    have hpowZ : (2 : ℤ)^n * (2 : ℤ)^(m-n) = (2 : ℤ)^m := by
      rw [← pow_add]; congr 1; omega
    apply ProjectionValuedMeasure.ico_dyadic_disjoint m
    intro hcon
    apply hpq
    have hM0 : (0 : ℤ) < (2 : ℤ)^(m-n) := by positivity
    have hp2 : (p2 : ℤ) < (2 : ℤ)^(m-n) := by
      calc (p2 : ℤ) < ((2^(m-n) : ℕ) : ℤ) := by exact_mod_cast hp.2
        _ = (2 : ℤ)^(m-n) := by push_cast; ring
    have hq2 : (q2 : ℤ) < (2 : ℤ)^(m-n) := by
      calc (q2 : ℤ) < ((2^(m-n) : ℕ) : ℤ) := by exact_mod_cast hq.2
        _ = (2 : ℤ)^(m-n) := by push_cast; ring
    have hp2' : (0 : ℤ) ≤ (p2 : ℤ) := Int.natCast_nonneg _
    have hq2' : (0 : ℤ) ≤ (q2 : ℤ) := Int.natCast_nonneg _
    have h1 : (p1 : ℤ) * (2 : ℤ)^(m-n) + p2 =
        (q1 : ℤ) * (2 : ℤ)^(m-n) + q2 := by linarith [hcon]
    have h11 : (p1 : ℤ) = (q1 : ℤ) := by
      rcases lt_trichotomy (p1 : ℤ) (q1 : ℤ) with hlt | heq | hgt
      · exfalso
        have hle : (p1 : ℤ) + 1 ≤ q1 := Int.add_one_le_iff.mpr hlt
        have h2 : ((p1 : ℤ) + 1) * (2 : ℤ)^(m-n) ≤
            (q1 : ℤ) * (2 : ℤ)^(m-n) :=
          mul_le_mul_of_nonneg_right hle (le_of_lt hM0)
        linarith [h1, h2, hp2, hq2']
      · exact heq
      · exfalso
        have hle : (q1 : ℤ) + 1 ≤ p1 := Int.add_one_le_iff.mpr hgt
        have h2 : ((q1 : ℤ) + 1) * (2 : ℤ)^(m-n) ≤
            (p1 : ℤ) * (2 : ℤ)^(m-n) :=
          mul_le_mul_of_nonneg_right hle (le_of_lt hM0)
        linarith [h1, h2, hq2, hp2']
    have h22 : (p2 : ℤ) = (q2 : ℤ) := by
      rw [h11] at h1
      linarith
    rw [Prod.mk.injEq]
    exact ⟨by exact_mod_cast h11, by exact_mod_cast h22⟩
  · -- Every coefficient is an oscillation of `f` over distance `≤ 1/2ⁿ`:
    -- fine and coarse gridpoints of the same cell differ by `p₂/2^m < 1/2ⁿ`.
    rintro ⟨p1, p2⟩ hp
    simp only [Finset.mem_product, Finset.mem_range] at hp
    apply hosc
    have hsplit : ((((-(n : ℤ) * (2 : ℤ)^n + (p1 : ℤ)) * (2 : ℤ)^(m-n)
        + (p2 : ℤ) : ℤ) : ℝ) / (2 : ℝ)^m) =
        (((-(n : ℤ) * (2 : ℤ)^n + (p1 : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n) +
          (p2 : ℝ) / (2 : ℝ)^m := by
      push_cast
      field_simp
      linear_combination (-(n : ℝ) * 2^n + p1) * hpowR
    rw [hsplit, add_sub_cancel_left, abs_of_nonneg (by positivity),
      div_le_iff₀ h2m]
    have hkey : (1 : ℝ) / 2^n * 2^m = (2 : ℝ)^(m-n) := by
      field_simp
      linear_combination -hpowR
    have hp2R : (p2 : ℝ) ≤ (2 : ℝ)^(m-n) := by
      have h := hp.2
      have hlt : (p2 : ℝ) < ((2^(m-n) : ℕ) : ℝ) := by exact_mod_cast h
      calc (p2 : ℝ) ≤ ((2^(m-n) : ℕ) : ℝ) := le_of_lt hlt
        _ = (2 : ℝ)^(m-n) := by push_cast; ring
    calc (p2 : ℝ) ≤ (2 : ℝ)^(m-n) := hp2R
      _ = 1 / 2^n * 2^m := hkey.symm

/-- **The Cauchy theorem** (R2's central new result — never previously
proved at any grade in this repository; the legacy measurable-class route
rode the `weighted_stepFun_L2_convergence` axiom instead). For a bounded
uniformly continuous symbol, the dyadic step approximations converge on
every state: given `ε`, uniform continuity chooses the resolution beyond
which the inner (windowed) oscillation is small, window exhaustion
(`tendsto_proj_Ico_to_id`) chooses the window beyond which the outer
corrections are small, and the uniform bound `norm_stepApprox_le` prices
both outer legs of the three-term split
`S_m x − S_N x = S_m(x−y) + (S_m y − S_N y) − S_N(x−y)`. -/
theorem cauchySeq_stepApprox (E : BorelPVM H) (f : ℝ → ℂ) (C : ℝ)
    (hC : 0 ≤ C) (hf : ∀ t, ‖f t‖ ≤ C) (huc : UniformContinuous f) (x : H) :
    CauchySeq (fun n => (stepApprox E f n) x) := by
  rw [Metric.cauchySeq_iff']
  intro ε hε
  set ε₁ := ε / 2 / (‖x‖ + 1) with hε₁_def
  have hε₁ : 0 < ε₁ := by positivity
  obtain ⟨δ, hδ, hδf⟩ := Metric.uniformContinuous_iff.mp huc ε₁ hε₁
  obtain ⟨N₁, hN₁⟩ : ∃ N₁ : ℕ, (1 : ℝ) / 2^N₁ < δ := by
    obtain ⟨N₁, hN₁⟩ := exists_pow_lt_of_lt_one hδ
      (by norm_num : (1 : ℝ) / 2 < 1)
    exact ⟨N₁, by rwa [div_pow, one_pow] at hN₁⟩
  set η := ε / (4 * (C + 1)) with hη_def
  have hη : 0 < η := by positivity
  obtain ⟨N₂, hN₂⟩ := Metric.tendsto_atTop.mp (E.tendsto_proj_Ico_to_id x) η hη
  set N := max N₁ N₂ with hN_def
  refine ⟨N, fun m' hm' => ?_⟩
  have hosc : ∀ s t : ℝ, |s - t| ≤ 1 / 2^N → ‖f s - f t‖ ≤ ε₁ := by
    intro s t hst
    have hmono : (1 : ℝ) / 2^N ≤ 1 / 2^N₁ := by
      apply one_div_le_one_div_of_le (by positivity)
      exact pow_le_pow_right₀ one_le_two (le_max_left _ _)
    have hlt : dist s t < δ := by
      rw [Real.dist_eq]
      linarith
    have hd := hδf hlt
    rw [dist_eq_norm] at hd
    exact hd.le
  rw [dist_eq_norm]
  set y := (E.proj (Ico (-(N : ℝ)) N) measurableSet_Ico).toClm x with hy_def
  have hsplit : (stepApprox E f m') x - (stepApprox E f N) x =
      ((stepApprox E f m') x - (stepApprox E f m') y) +
        ((stepApprox E f m') y - (stepApprox E f N) y) +
        ((stepApprox E f N) y - (stepApprox E f N) x) := by
    abel
  have h1 : ‖(stepApprox E f m') x - (stepApprox E f m') y‖ ≤
      C * ‖x - y‖ := by
    rw [← map_sub]
    exact E.norm_stepApprox_le f C hC hf m' _
  have h3 : ‖(stepApprox E f N) y - (stepApprox E f N) x‖ ≤
      C * ‖x - y‖ := by
    rw [← map_sub, show y - x = -(x - y) from by abel, map_neg, norm_neg]
    exact E.norm_stepApprox_le f C hC hf N _
  have h2 : ‖(stepApprox E f m') y - (stepApprox E f N) y‖ ≤ ε₁ * ‖x‖ :=
    E.norm_stepApprox_window_diff_le f hm' x hosc
  have hxy : ‖x - y‖ < η := by
    have hd := hN₂ N (le_max_right _ _)
    rw [dist_eq_norm] at hd
    rw [show x - y = -(y - x) from by abel, norm_neg]
    exact hd
  have hb1 : C * ‖x - y‖ ≤ C * η := mul_le_mul_of_nonneg_left hxy.le hC
  have hb2 : C * η ≤ ε / 4 := by
    have hηval : η * (4 * (C + 1)) = ε := by
      rw [hη_def]; field_simp
    nlinarith [hηval, hη.le, hC]
  have hb3 : ε₁ * ‖x‖ < ε / 2 := by
    have hlt : ‖x‖ / (‖x‖ + 1) < 1 :=
      (div_lt_one (by positivity)).mpr (by linarith [norm_nonneg x])
    have heq : ε₁ * ‖x‖ = (ε / 2) * (‖x‖ / (‖x‖ + 1)) := by
      rw [hε₁_def]; ring
    rw [heq]
    calc (ε / 2) * (‖x‖ / (‖x‖ + 1)) < (ε / 2) * 1 :=
          mul_lt_mul_of_pos_left hlt (by positivity)
      _ = ε / 2 := mul_one _
  calc ‖(stepApprox E f m') x - (stepApprox E f N) x‖
      = ‖((stepApprox E f m') x - (stepApprox E f m') y) +
          ((stepApprox E f m') y - (stepApprox E f N) y) +
          ((stepApprox E f N) y - (stepApprox E f N) x)‖ := by rw [hsplit]
    _ ≤ ‖(stepApprox E f m') x - (stepApprox E f m') y‖ +
          ‖(stepApprox E f m') y - (stepApprox E f N) y‖ +
          ‖(stepApprox E f N) y - (stepApprox E f N) x‖ := norm_add₃_le
    _ < ε := by linarith [h1, h2, h3, hb1, hb2, hb3]

/-- Existence of the strong limit of the step approximations — the Cauchy
sequence converges in the complete space `H`. Private plumbing for
`integralBoundedB`; the public defining property is
`integralBoundedB_tendsto`. -/
private theorem exists_stepApprox_limit (E : BorelPVM H) (f : ℝ → ℂ)
    (C : ℝ) (hC : 0 ≤ C) (hf : ∀ t, ‖f t‖ ≤ C) (huc : UniformContinuous f)
    (x : H) :
    ∃ y : H, Filter.Tendsto (fun n => (stepApprox E f n) x)
      Filter.atTop (nhds y) :=
  cauchySeq_tendsto_of_complete (cauchySeq_stepApprox E f C hC hf huc x)

/-- **The bounded Borel integral** `∫ f dE` for a bounded uniformly
continuous symbol: the strong limit of the dyadic step approximations,
packaged as a continuous linear map with operator bound `C`. This is the
existence half of the bounded functional calculus at Borel grade — the
Cauchy leg the legacy `weighted_stepFun_L2_convergence` axiom (kernel-refuted s800) asserted
for the measurable class, built honestly here for the class the uniqueness
argument needs (the resolvent symbol `(t − z)⁻¹`, `Im z ≠ 0`, is bounded by
`1/|Im z|` and uniformly continuous). Linearity passes through the limit;
continuity comes from `norm_stepApprox_le` + `le_of_tendsto`. -/
noncomputable def integralBoundedB (E : BorelPVM H) (f : ℝ → ℂ) (C : ℝ)
    (hC : 0 ≤ C) (hf : ∀ t, ‖f t‖ ≤ C) (huc : UniformContinuous f) :
    H →L[ℂ] H :=
  LinearMap.mkContinuous
    { toFun := fun x => (exists_stepApprox_limit E f C hC hf huc x).choose
      map_add' := fun x y => by
        have hx := (exists_stepApprox_limit E f C hC hf huc x).choose_spec
        have hy := (exists_stepApprox_limit E f C hC hf huc y).choose_spec
        have hxy :=
          (exists_stepApprox_limit E f C hC hf huc (x + y)).choose_spec
        exact tendsto_nhds_unique hxy
          ((hx.add hy).congr fun k => (map_add (stepApprox E f k) x y).symm)
      map_smul' := fun c x => by
        simp only [RingHom.id_apply]
        have hx := (exists_stepApprox_limit E f C hC hf huc x).choose_spec
        have hcx :=
          (exists_stepApprox_limit E f C hC hf huc (c • x)).choose_spec
        exact tendsto_nhds_unique hcx
          ((hx.const_smul c).congr fun k =>
            (map_smul (stepApprox E f k) c x).symm) }
    C
    (fun x => by
      have hx := (exists_stepApprox_limit E f C hC hf huc x).choose_spec
      exact le_of_tendsto hx.norm
        (Filter.Eventually.of_forall fun k =>
          E.norm_stepApprox_le f C hC hf k x))

/-- **The defining property of `integralBoundedB`**: the step
approximations converge strongly to it. This is the statement shape the
Stage-1 tie theorem and the R4/R5 resolvent legs consume. -/
theorem integralBoundedB_tendsto (E : BorelPVM H) (f : ℝ → ℂ) (C : ℝ)
    (hC : 0 ≤ C) (hf : ∀ t, ‖f t‖ ≤ C) (huc : UniformContinuous f) (x : H) :
    Filter.Tendsto (fun n => (stepApprox E f n) x) Filter.atTop
      (nhds (integralBoundedB E f C hC hf huc x)) :=
  (exists_stepApprox_limit E f C hC hf huc x).choose_spec

/-- **The contraction bound** `‖(∫ f dE) x‖ ≤ C·‖x‖`: the sup-norm bound of
the symbol is an operator bound for the integral — norms pass to strong
limits. For the resolvent symbol this is the classical
`‖R_E(z)‖ ≤ 1/|Im z|`. -/
theorem norm_integralBoundedB_le (E : BorelPVM H) (f : ℝ → ℂ) (C : ℝ)
    (hC : 0 ≤ C) (hf : ∀ t, ‖f t‖ ≤ C) (huc : UniformContinuous f) (x : H) :
    ‖integralBoundedB E f C hC hf huc x‖ ≤ C * ‖x‖ :=
  le_of_tendsto (integralBoundedB_tendsto E f C hC hf huc x).norm
    (Filter.Eventually.of_forall fun k => E.norm_stepApprox_le f C hC hf k x)

/-! ## R3 — matrix elements (s780)

Matrix elements of the bounded Borel integral, in the sampled-sum
vocabulary the R4 resolvent leg and the R5 agreement leg consume:
`pvmSumB E f n x y` is the level-`n` dyadic Riemann sum of the symbol
against the off-diagonal complex spectral measure `μ_{x,y} = ⟪x, E(·)y⟫`.
R3a identifies it with the matrix element of `stepApprox`; R3b passes to
the limit — the matrix elements of `integralBoundedB` are limits of
sampled complex-measure sums; R3c is the band-restriction law of the
complex measure (projecting a state restricts the measure), the mechanism
by which R4 localizes the first-moment tie to bounded bands. -/

/-- **The sampled complex-measure sum**: the level-`n` dyadic Riemann sum
of the symbol `f` against the off-diagonal complex spectral measure
`μ_{x,y} = ⟪x, E(·)y⟫`. This is the common vocabulary of the R3–R5 legs
of route (ii): by `inner_stepApprox_eq_pvmSumB` it IS the matrix element
of the step approximation, and by `inner_integralBoundedB_eq_lim` its
limit is the matrix element of the bounded Borel integral. Physically:
the transition amplitude for `x → (∫ f dE) y`, sampled at energy
resolution `2⁻ⁿ` over the window `[−n, n)`. -/
noncomputable def pvmSumB (E : BorelPVM H) (f : ℝ → ℂ) (n : ℕ)
    (x y : H) : ℂ :=
  Finset.sum (Finset.range (2 * n * 2^n)) (fun k =>
    f (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n) *
      offDiagComplexMeasureB E x y
        (Ico (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
          ((((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n)))

/-- **R3a — the matrix element of the step approximation is the sampled
sum**: `⟪x, S_n(f) y⟫ = Σ_k f(λ_k)·μ_{x,y}(cell_k)`. The symbol
coefficients sit in the second (ℂ-linear) slot of the inner product, so
they exit WITHOUT conjugation, and each band term is literally the
off-diagonal complex measure of the cell. -/
theorem inner_stepApprox_eq_pvmSumB (E : BorelPVM H) (f : ℝ → ℂ) (n : ℕ)
    (x y : H) :
    @inner ℂ H _ x ((stepApprox E f n) y) = pvmSumB E f n x y := by
  rw [stepApprox_apply_eq E f n y, inner_sum]
  simp only [pvmSumB]
  apply Finset.sum_congr rfl
  intro k _
  rw [inner_smul_right, offDiagComplexMeasureB_apply E x y measurableSet_Ico]

/-- **R3b — the matrix elements of the bounded Borel integral are limits
of sampled sums**: `pvmSumB E f n x y → ⟪x, (∫ f dE) y⟫`. Continuity of
`⟪x, ·⟫` composed with the defining strong convergence
`integralBoundedB_tendsto`, re-expressed through R3a. This is the bridge
the R5 agreement leg walks: two PVMs whose complex measures agree have
equal sampled sums, hence equal integrals in every matrix element. -/
theorem inner_integralBoundedB_eq_lim (E : BorelPVM H) (f : ℝ → ℂ)
    (C : ℝ) (hC : 0 ≤ C) (hf : ∀ t, ‖f t‖ ≤ C) (huc : UniformContinuous f)
    (x y : H) :
    Filter.Tendsto (fun n => pvmSumB E f n x y) Filter.atTop
      (nhds (@inner ℂ H _ x (integralBoundedB E f C hC hf huc y))) := by
  have h : Filter.Tendsto (fun n => @inner ℂ H _ x ((stepApprox E f n) y))
      Filter.atTop
      (nhds (@inner ℂ H _ x (integralBoundedB E f C hC hf huc y))) :=
    Filter.Tendsto.inner tendsto_const_nhds
      (integralBoundedB_tendsto E f C hC hf huc y)
  exact h.congr (fun n => inner_stepApprox_eq_pvmSumB E f n x y)

/-- **R3c — band-restriction law of the off-diagonal complex measure**:
projecting the right state onto a band `S` restricts the measure to `S`,
`μ_{x, E(S)y}(U) = μ_{x,y}(U ∩ S)`. Pure projection algebra
(`proj_inter`). R4 uses this to read band-localized moments off the
weak-operator clause of `RepresentsBW`. -/
theorem offDiagComplexMeasureB_proj_right (E : BorelPVM H) (x y : H)
    {S U : Set ℝ} (hS : MeasurableSet S) (hU : MeasurableSet U) :
    offDiagComplexMeasureB E x ((E.proj S hS).toClm y) U =
      offDiagComplexMeasureB E x y (U ∩ S) := by
  rw [offDiagComplexMeasureB_apply E x _ hU,
    offDiagComplexMeasureB_apply E x y (hU.inter hS),
    E.proj_inter U S hU hS]
  rfl

/-- **Diagonal band restriction**: projecting the state onto a band `S`
restricts the diagonal scalar spectral measure to `S`,
`μ_{E(S)w} = μ_w|_S`. The diagonal companion of
`offDiagComplexMeasureB_proj_right`, and the lemma that puts band states
`E(S)w` into the operator domain in R4a (their second moment is a
restricted — hence better — integral). -/
theorem scalarPVMMeasureB_proj (E : BorelPVM H) (w : H) {S : Set ℝ}
    (hS : MeasurableSet S) :
    scalarPVMMeasureB E ((E.proj S hS).toClm w) =
      (scalarPVMMeasureB E w).restrict S := by
  refine Measure.ext (fun U hU => ?_)
  rw [scalarPVMMeasureB_apply E _ U hU, Measure.restrict_apply hU,
    scalarPVMMeasureB_apply E w (U ∩ S) (hU.inter hS)]
  have hcomp : (E.proj U hU).toClm ((E.proj S hS).toClm w)
      = (E.proj (U ∩ S) (hU.inter hS)).toClm w := by
    rw [E.proj_inter U S hU hS]; rfl
  rw [hcomp]

/-! ### R3′ — band plumbing for the R4 resolvent leg (s780)

Everything here is pure `BorelPVM` vocabulary consumed across the file
boundary by R4 (`SpectralUniqueness.lean`): the level-`n` dyadic
partition of the window as sets and as projections, the level-`n`
multiplicativity of `stepApprox` (cells are orthogonal idempotents), the
orthogonal-split law for diagonal measures of band-decomposed states, and
its payoff — the diagonal band first moment of `offDiagIntegralB`. -/

/-- Every level-`n` dyadic cell lies inside the closed window `[−n, n]`:
the cells tile `[−n, n)`, so in particular each is a bounded band — the
hypothesis shape under which R4a puts band states into the operator
domain. -/
theorem dyadic_cell_subset_Icc (n : ℕ) {k : ℕ} (hk : k < 2 * n * 2^n) :
    Ico (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
        ((((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n)
      ⊆ Set.Icc (-(n : ℝ)) n := by
  have h2n : (0 : ℝ) < (2 : ℝ)^n := by positivity
  intro t ht
  obtain ⟨ht1, ht2⟩ := ht
  have hlo : -(n : ℝ) ≤ ((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n := by
    rw [le_div_iff₀ h2n]
    have hZ : (-(n : ℤ) * (2 : ℤ)^n : ℤ) ≤ -(n : ℤ) * (2 : ℤ)^n + (k : ℤ) :=
      le_add_of_nonneg_right (Int.natCast_nonneg k)
    calc -(n : ℝ) * (2 : ℝ)^n = ((-(n : ℤ) * (2 : ℤ)^n : ℤ) : ℝ) := by
          push_cast; ring
      _ ≤ ((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) := by exact_mod_cast hZ
  have hhi : ((((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n)
      ≤ (n : ℝ) := by
    rw [div_le_iff₀ h2n]
    have hkZ : (k : ℤ) < ((2 * n * 2^n : ℕ) : ℤ) := by exact_mod_cast hk
    have h2 : ((2 * n * 2^n : ℕ) : ℤ) = 2 * (n : ℤ) * (2 : ℤ)^n := by
      push_cast; ring
    rw [h2] at hkZ
    have hZ : -(n : ℤ) * (2 : ℤ)^n + (k : ℤ) + 1 ≤ (n : ℤ) * (2 : ℤ)^n := by
      linarith
    calc (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) + 1)
        = ((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) + 1 : ℤ) : ℝ) := by push_cast; ring
      _ ≤ (((n : ℤ) * (2 : ℤ)^n : ℤ) : ℝ) := by exact_mod_cast hZ
      _ = (n : ℝ) * (2 : ℝ)^n := by push_cast; ring
  exact ⟨le_trans hlo ht1, le_trans (le_of_lt ht2) hhi⟩

/-- **The level-`n` dyadic cells tile the window** (set level):
`⋃_{k < 2n·2ⁿ} [ik/2ⁿ, (ik+1)/2ⁿ) = [−n, n)` with `ik = −n·2ⁿ + k`.
The R2 splitting lemma `Ico_eq_biUnion_Ico_step` at `c = −n`,
`h = 1/2ⁿ`, `K = 2n·2ⁿ`, with the endpoints re-cast into the canonical
integer-endpoint spelling. -/
theorem dyadic_biUnion_eq_Ico (n : ℕ) :
    (⋃ k ∈ Finset.range (2 * n * 2^n),
      Ico (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
        ((((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n))
      = Ico (-(n : ℝ)) n := by
  have h2n : (0 : ℝ) < (2 : ℝ)^n := by positivity
  have key := Ico_eq_biUnion_Ico_step (-(n : ℝ)) (1 / (2 : ℝ)^n)
    (by positivity) (2 * n * 2^n)
  have hend : -(n : ℝ) + ((2 * n * 2^n : ℕ) : ℝ) * (1 / (2 : ℝ)^n)
      = (n : ℝ) := by
    push_cast
    field_simp
    ring
  rw [hend] at key
  rw [key]
  apply Set.iUnion₂_congr
  intro i _
  congr 1
  · push_cast
    field_simp
  · push_cast
    field_simp
    ring

/-- **The level-`n` dyadic cells tile the window** (operator level, applied
form): `E([−n,n))v = Σ_{k<2n·2ⁿ} E(cell_k)v` — finite additivity
(`proj_finite_sum`) over the set-level tiling. -/
theorem proj_window_apply_eq_sum (E : BorelPVM H) (n : ℕ) (v : H) :
    (E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm v =
      Finset.sum (Finset.range (2 * n * 2^n)) (fun k =>
        (E.proj (Ico (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
            ((((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n))
          measurableSet_Ico).toClm v) := by
  classical
  set K := 2 * n * 2^n with hK_def
  set g : ℕ → Set ℝ := fun k =>
    if k < K
    then Ico (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
      ((((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n)
    else ∅ with hg_def
  have hgm : ∀ i, MeasurableSet (g i) := by
    intro i
    simp only [hg_def]
    split_ifs
    · exact measurableSet_Ico
    · exact MeasurableSet.empty
  have hg_disj : Pairwise (Disjoint on g) := by
    intro i j hij
    simp only [Function.onFun, hg_def]
    split_ifs with hi hj hj
    · apply ProjectionValuedMeasure.ico_dyadic_disjoint n
      intro hcon
      exact hij (by exact_mod_cast add_left_cancel hcon)
    · exact disjoint_empty _
    · exact Set.empty_disjoint _
    · exact disjoint_empty _
  have hg_tail : ∀ k, K ≤ k → g k = ∅ := by
    intro k hk; simp [hg_def, not_lt.mpr hk]
  have hfin := E.proj_finite_sum K g hgm hg_disj hg_tail v
  have hg_union : ⋃ k, g k = Ico (-(n : ℝ)) n := by
    rw [show ⋃ k, g k = ⋃ k ∈ Finset.range K,
        Ico (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
          ((((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n) from by
      ext t
      simp only [Set.mem_iUnion, hg_def, Finset.mem_range]
      constructor
      · rintro ⟨k, hk_mem⟩
        split_ifs at hk_mem with hk
        · exact ⟨k, hk, hk_mem⟩
        · simp at hk_mem
      · rintro ⟨k, hk, hk_mem⟩; exact ⟨k, by rw [if_pos hk]; exact hk_mem⟩]
    exact dyadic_biUnion_eq_Ico n
  rw [E.proj_congr hg_union (MeasurableSet.iUnion hgm) measurableSet_Ico]
    at hfin
  rw [← hfin]
  apply Finset.sum_congr rfl
  intro k hk
  rw [Finset.mem_range] at hk
  rw [E.proj_congr (show g k =
      Ico (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
        ((((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n) from by
    simp only [hg_def]; rw [if_pos hk]) (hgm k) measurableSet_Ico]

/-- Public restatement of the R2 spelling lemma `stepApprox_apply_eq`
(private there by construction-order accident): `stepApprox` applied to a
state, every cell spelled through its integer endpoint `ik = −n·2ⁿ + k`
over `2ⁿ`. R4's strong-tie argument consumes this across the file
boundary. -/
theorem stepApprox_apply_dyadic (E : BorelPVM H) (f : ℝ → ℂ) (n : ℕ)
    (x : H) :
    (stepApprox E f n) x =
      Finset.sum (Finset.range (2 * n * 2^n)) (fun k =>
        f (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n) •
          (E.proj (Ico (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
              ((((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n))
            measurableSet_Ico).toClm x) :=
  stepApprox_apply_eq E f n x

/-- The constant-one step approximation IS the window projection:
`S_n(1) = E([−n,n))` in applied form. The `f·g = 1` endgame of the R4
resolvent identity lands here. -/
theorem stepApprox_one_apply (E : BorelPVM H) (n : ℕ) (v : H) :
    (stepApprox E (fun _ => (1 : ℂ)) n) v =
      (E.proj (Ico (-(n : ℝ)) n) measurableSet_Ico).toClm v := by
  rw [stepApprox_apply_eq, proj_window_apply_eq_sum E n v]
  simp only [one_smul]

/-- **Level-`n` multiplicativity of the step approximation**:
`S_n(f)(S_n(g)v) = S_n(f·g)v`. The level-`n` cells are orthogonal
idempotents (`proj_inter` + dyadic disjointness), so the double sum
collapses to its diagonal. With `f = (t−z)⁻¹`, `g = t−z` this is the
algebraic heart of the R4 resolvent left-inverse. -/
theorem stepApprox_mul_apply (E : BorelPVM H) (f g : ℝ → ℂ) (n : ℕ)
    (v : H) :
    (stepApprox E f n) ((stepApprox E g n) v) =
      (stepApprox E (fun t => f t * g t) n) v := by
  rw [stepApprox_apply_eq E g n v, map_sum,
    stepApprox_apply_eq E (fun t => f t * g t) n v]
  apply Finset.sum_congr rfl
  intro k hk
  rw [map_smul, stepApprox_apply_eq E f n]
  rw [Finset.sum_eq_single k]
  · rw [(E.proj _ measurableSet_Ico).apply_apply, smul_smul, mul_comm]
  · intro j _ hjk
    rw [proj_apply_proj_eq_zero_of_inter_empty E measurableSet_Ico
      measurableSet_Ico
      (Set.disjoint_iff_inter_eq_empty.mp
        (ProjectionValuedMeasure.ico_dyadic_disjoint n _ _
          (fun hcon => hjk (by exact_mod_cast add_left_cancel hcon)))) v,
      smul_zero]
  · intro hkn
    exact absurd hk hkn

/-- **Orthogonal-split law for diagonal measures of band-decomposed
states**: the state `β·E(S)w + E(Sᶜ)w` has diagonal spectral measure
`‖β‖²·μ_w|_S + μ_w|_{Sᶜ}` — inside every band `U` the two components
live on the disjoint sub-bands `U ∩ S` and `U ∩ Sᶜ`, so the cross term
vanishes and Pythagoras splits the mass. This is what makes the four
polarization states of `offDiagIntegralB` at a projected second state
computable: all four measures are weighted restrictions of ONE measure. -/
theorem scalarPVMMeasureB_smul_proj_add_proj_compl (E : BorelPVM H)
    (β : ℂ) (w : H) {S : Set ℝ} (hS : MeasurableSet S) :
    scalarPVMMeasureB E
        (β • (E.proj S hS).toClm w + (E.proj Sᶜ hS.compl).toClm w) =
      ENNReal.ofReal (‖β‖ * ‖β‖) • (scalarPVMMeasureB E w).restrict S
        + (scalarPVMMeasureB E w).restrict Sᶜ := by
  refine Measure.ext (fun U hU => ?_)
  rw [Measure.add_apply, Measure.smul_apply, Measure.restrict_apply hU,
    Measure.restrict_apply hU, smul_eq_mul,
    scalarPVMMeasureB_apply E _ U hU,
    scalarPVMMeasureB_apply E w (U ∩ S) (hU.inter hS),
    scalarPVMMeasureB_apply E w (U ∩ Sᶜ) (hU.inter hS.compl)]
  have happly : (E.proj U hU).toClm
      (β • (E.proj S hS).toClm w + (E.proj Sᶜ hS.compl).toClm w)
      = β • (E.proj (U ∩ S) (hU.inter hS)).toClm w
        + (E.proj (U ∩ Sᶜ) (hU.inter hS.compl)).toClm w := by
    rw [map_add, map_smul]
    have h1 : (E.proj U hU).toClm ((E.proj S hS).toClm w)
        = (E.proj (U ∩ S) (hU.inter hS)).toClm w := by
      rw [E.proj_inter U S hU hS]; rfl
    have h2 : (E.proj U hU).toClm ((E.proj Sᶜ hS.compl).toClm w)
        = (E.proj (U ∩ Sᶜ) (hU.inter hS.compl)).toClm w := by
      rw [E.proj_inter U Sᶜ hU hS.compl]; rfl
    rw [h1, h2]
  rw [happly]
  set a := (E.proj (U ∩ S) (hU.inter hS)).toClm w with ha_def
  set b := (E.proj (U ∩ Sᶜ) (hU.inter hS.compl)).toClm w with hb_def
  have horth : @inner ℂ H _ (β • a) b = 0 := by
    rw [inner_smul_left, ha_def, hb_def,
      E.inner_proj_disjoint (hU.inter hS) (hU.inter hS.compl)
        (Set.disjoint_left.mpr (fun t ht ht' => ht'.2 ht.2)) w w,
      mul_zero]
  have hexp := norm_add_sq (𝕜 := ℂ) (β • a) b
  rw [horth, map_zero, mul_zero, add_zero, norm_smul] at hexp
  have hpyth : ‖β • a + b‖ * ‖β • a + b‖
      = ‖β‖ * ‖β‖ * (‖a‖ * ‖a‖) + ‖b‖ * ‖b‖ := by
    have h1 := hexp
    rw [pow_two, pow_two, pow_two] at h1
    linear_combination h1
  rw [← ENNReal.ofReal_mul (mul_nonneg (norm_nonneg β) (norm_nonneg β)),
    ← ENNReal.ofReal_add (by positivity) (mul_self_nonneg _)]
  exact congrArg ENNReal.ofReal hpyth

/-- **The diagonal band first moment** (the Borel-grade localization
engine): `offDiagIntegralB E id w (E(S)w) = ∫_S t dμ_w` — real, and
supported exactly on the band. The four polarization states `w ± E(S)w`,
`w ∓ i·E(S)w` all have the form `β·E(S)w + E(Sᶜ)w`, so by the
orthogonal-split law their measures are weighted restrictions of `μ_w`,
and the four-diagonal combination telescopes with weight `(4 − 0)/4 = 1`
on the band and `(1 − 1) + (2 − 2)·i = 0` off it. R4's per-band weak tie
is this lemma composed with the `RepresentsBW` first-moment clause. -/
theorem offDiagIntegralB_id_proj_self (E : BorelPVM H) (w : H) {S : Set ℝ}
    (hS : MeasurableSet S)
    (hint : Integrable (fun t : ℝ => t) (scalarPVMMeasureB E w)) :
    offDiagIntegralB E (fun t => (t : ℂ)) w ((E.proj S hS).toClm w) =
      ((∫ t in S, t ∂(scalarPVMMeasureB E w) : ℝ) : ℂ) := by
  have hintC : Integrable (fun t : ℝ => ((t : ℝ) : ℂ)) (scalarPVMMeasureB E w) :=
    hint.abs.mono' Complex.continuous_ofReal.aestronglyMeasurable
      (Filter.Eventually.of_forall fun t => by
        simp [Complex.norm_real])
  set u := (E.proj S hS).toClm w with hu_def
  have hcompl : (E.proj Sᶜ hS.compl).toClm w = w - u := E.proj_compl hS w
  have hstate : ∀ β : ℂ,
      (∫ t, ((t : ℝ) : ℂ) ∂(scalarPVMMeasureB E (β • u + (w - u))))
        = (‖β‖ * ‖β‖) •
            (∫ t in S, ((t : ℝ) : ℂ) ∂(scalarPVMMeasureB E w))
          + ∫ t in Sᶜ, ((t : ℝ) : ℂ) ∂(scalarPVMMeasureB E w) := by
    intro β
    rw [← hcompl, hu_def,
      scalarPVMMeasureB_smul_proj_add_proj_compl E β w hS,
      integral_add_measure
        ((hintC.restrict (s := S)).smul_measure ENNReal.ofReal_ne_top)
        (hintC.restrict (s := Sᶜ)),
      integral_smul_measure, ENNReal.toReal_ofReal (mul_self_nonneg _)]
    -- +- the two sides differ only in the `SMul ℝ ℂ` instance path
    -- +- (NormedSpace-derived vs elaborator default); definitionally equal
    with_unfolding_all rfl
  have hn2 : ‖(2 : ℂ)‖ * ‖(2 : ℂ)‖ = (4 : ℝ) := by norm_num
  have hn0 : ‖(0 : ℂ)‖ * ‖(0 : ℂ)‖ = (0 : ℝ) := by norm_num
  have hn3 : ‖(1 - Complex.I)‖ * ‖(1 - Complex.I)‖ = (2 : ℝ) := by
    rw [Complex.norm_mul_self_eq_normSq]
    simp only [Complex.normSq_apply, Complex.sub_re, Complex.sub_im,
      Complex.one_re, Complex.one_im, Complex.I_re, Complex.I_im]
    norm_num
  have hn4 : ‖(1 + Complex.I)‖ * ‖(1 + Complex.I)‖ = (2 : ℝ) := by
    rw [Complex.norm_mul_self_eq_normSq]
    simp only [Complex.normSq_apply, Complex.add_re, Complex.add_im,
      Complex.one_re, Complex.one_im, Complex.I_re, Complex.I_im]
    norm_num
  have hI1 : (∫ t, ((t : ℝ) : ℂ) ∂(scalarPVMMeasureB E (w + u)))
      = (4 : ℝ) • (∫ t in S, ((t : ℝ) : ℂ) ∂(scalarPVMMeasureB E w))
        + ∫ t in Sᶜ, ((t : ℝ) : ℂ) ∂(scalarPVMMeasureB E w) := by
    rw [show w + u = (2 : ℂ) • u + (w - u) from by module, hstate 2, hn2]
  have hI2 : (∫ t, ((t : ℝ) : ℂ) ∂(scalarPVMMeasureB E (w - u)))
      = (0 : ℝ) • (∫ t in S, ((t : ℝ) : ℂ) ∂(scalarPVMMeasureB E w))
        + ∫ t in Sᶜ, ((t : ℝ) : ℂ) ∂(scalarPVMMeasureB E w) := by
    rw [show w - u = (0 : ℂ) • u + (w - u) from by module, hstate 0, hn0]
  have hI3 : (∫ t, ((t : ℝ) : ℂ) ∂(scalarPVMMeasureB E (w - Complex.I • u)))
      = (2 : ℝ) • (∫ t in S, ((t : ℝ) : ℂ) ∂(scalarPVMMeasureB E w))
        + ∫ t in Sᶜ, ((t : ℝ) : ℂ) ∂(scalarPVMMeasureB E w) := by
    rw [show w - Complex.I • u = (1 - Complex.I) • u + (w - u) from by module,
      hstate (1 - Complex.I), hn3]
  have hI4 : (∫ t, ((t : ℝ) : ℂ) ∂(scalarPVMMeasureB E (w + Complex.I • u)))
      = (2 : ℝ) • (∫ t in S, ((t : ℝ) : ℂ) ∂(scalarPVMMeasureB E w))
        + ∫ t in Sᶜ, ((t : ℝ) : ℂ) ∂(scalarPVMMeasureB E w) := by
    rw [show w + Complex.I • u = (1 + Complex.I) • u + (w - u) from by module,
      hstate (1 + Complex.I), hn4]
  simp only [offDiagIntegralB]
  rw [hI1, hI2, hI3, hI4,
    ← integral_complex_ofReal (μ := (scalarPVMMeasureB E w).restrict S)
      (f := fun t : ℝ => t)]
  simp only [Complex.real_smul]
  push_cast
  ring

/-! ## R5-support — sampled diagonal sums are genuine integrals (s781)

The bridge the R5 agreement argument walks from operator language to
measure language: on the diagonal `(x, x)` the sampled complex-measure
sum `pvmSumB` is a Riemann–Stieltjes sum of the symbol against the
scalar spectral measure `μ_x`, and for bounded uniformly continuous
symbols it converges to the genuine Bochner integral `∫ f dμ_x`.
Combined with R3b (`inner_integralBoundedB_eq_lim`) this identifies
`⟪x, (∫ f dE) x⟫ = ∫ f dμ_x` — so agreement of two integrals at
operator grade transfers to agreement of the two diagonal measures'
integrals, which is what the R5 measure-uniqueness leg consumes. -/

/-- **Diagonal collapse of the off-diagonal complex measure**:
`μ_{x,x}(S) = μ_x(S)` — the transition amplitude of a state with itself
is the Born-rule probability mass, real and nonnegative. Optional in R3;
derived here because the R5 diagonal sampled sums run through it. -/
theorem offDiagComplexMeasureB_self (E : BorelPVM H) (x : H) {S : Set ℝ}
    (hS : MeasurableSet S) :
    offDiagComplexMeasureB E x x S = ((scalarPVMMeasureB E x S).toReal : ℂ) := by
  rw [offDiagComplexMeasureB_apply E x x hS, E.inner_proj_collapse x x hS,
    scalarPVMMeasureB_apply E x S hS,
    ENNReal.toReal_ofReal (mul_self_nonneg _)]
  apply Complex.ext
  · rw [Complex.ofReal_re]
    have h := inner_self_eq_norm_mul_norm (𝕜 := ℂ) ((E.proj S hS).toClm x)
    simpa using h
  · rw [Complex.ofReal_im]
    have h := inner_self_im (𝕜 := ℂ) ((E.proj S hS).toClm x)
    simpa using h

/-- **Extensionality for Borel PVMs**: two projection-valued measures with
the same band projections are equal. The four law fields are propositions
over the `proj` data, so the data field decides — the last plumbing brick
of the R5 uniqueness chain (`spectral_uniqueBW` ends here). -/
theorem ext {E₁ E₂ : BorelPVM H}
    (h : ∀ (S : Set ℝ) (hS : MeasurableSet S), E₁.proj S hS = E₂.proj S hS) :
    E₁ = E₂ := by
  cases E₁
  cases E₂
  simp only [mk.injEq]
  funext S hS
  exact h S hS

/-- The Bochner integral of a constant-value indicator against any measure,
in mul form: `∫ χ_S·c dμ = μ(S)·c`. The `change` re-elaborates the ℝ-smul
of `integral_indicator_const` at the default instance path (the two paths
are definitionally but not syntactically equal — the s780
`offDiagIntegralB_id_proj_self` instance-path lesson). -/
private theorem integral_indicator_const_complex (μ : MeasureTheory.Measure ℝ)
    (c : ℂ) {S : Set ℝ} (hS : MeasurableSet S) :
    ∫ t, S.indicator (fun _ => c) t ∂μ = ((μ S).toReal : ℂ) * c := by
  rw [MeasureTheory.integral_indicator_const c hS, MeasureTheory.measureReal_def]
  change ((μ S).toReal : ℝ) • c = ((μ S).toReal : ℂ) * c
  rw [RCLike.real_smul_eq_coe_mul]
  -- +- the two coercions ℝ → ℂ differ only in the instance path
  with_unfolding_all rfl

/-- **The diagonal sampled sums converge to the genuine integral, at
plain-continuity grade** (s797, the Stone-quotient bridge): for a bounded
CONTINUOUS symbol, `pvmSumB E f n x x → ∫ f dμ_x`. Generalizes the s781
uniformly-continuous statement below (which now delegates here): the only
place the modulus entered was the pointwise convergence of the sampled
step functions, and for a FIXED evaluation point `t` continuity AT `t` is
all the shrinking dyadic cell needs — the sample gridpoint of the cell
containing `t` is within `2⁻ⁿ` of `t`. The Stone-quotient layer
(`StonesTheorem.lean`) consumes this grade for product symbols
`conj f · f`, whose uniform continuity is not free even when `f`'s is. -/
theorem tendsto_pvmSumB_self_integral_of_continuous (E : BorelPVM H)
    (f : ℝ → ℂ) (C : ℝ)
    (hC : 0 ≤ C) (hf : ∀ t, ‖f t‖ ≤ C) (hfc : Continuous f) (x : H) :
    Filter.Tendsto (fun n => pvmSumB E f n x x) Filter.atTop
      (nhds (∫ t, f t ∂(scalarPVMMeasureB E x))) := by
  set μ := scalarPVMMeasureB E x with hμ_def
  -- +- the piecewise-sampled step functions
  set g : ℕ → ℝ → ℂ := fun n t =>
    Finset.sum (Finset.range (2 * n * 2^n)) (fun k =>
      (Ico (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
          ((((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n)).indicator
        (fun _ => f (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)) t)
    with hg_def
  -- +- the sampled sum IS the integral of the step function
  have hsum_eq : ∀ n, pvmSumB E f n x x = ∫ t, g n t ∂μ := by
    intro n
    simp only [hg_def]
    rw [MeasureTheory.integral_finset_sum _ (fun k _ =>
      (MeasureTheory.integrable_const _).indicator measurableSet_Ico)]
    simp only [pvmSumB]
    apply Finset.sum_congr rfl
    intro k _
    rw [integral_indicator_const_complex μ _ measurableSet_Ico,
      offDiagComplexMeasureB_self E x measurableSet_Ico, ← hμ_def, mul_comm]
  -- +- every cell sits inside the window
  have hsub : ∀ n : ℕ, ∀ k ∈ Finset.range (2 * n * 2^n),
      Ico (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
          ((((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n)
        ⊆ Ico (-(n : ℝ)) n := by
    intro n k hk
    rw [← dyadic_biUnion_eq_Ico n]
    exact fun t' ht' => Set.mem_iUnion₂.mpr ⟨k, hk, ht'⟩
  -- +- evaluation on the cell containing t
  have heval : ∀ n : ℕ, ∀ j ∈ Finset.range (2 * n * 2^n),
      ∀ t ∈ Ico (((-(n : ℤ) * (2 : ℤ)^n + (j : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
          ((((-(n : ℤ) * (2 : ℤ)^n + (j : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n),
      g n t = f (((-(n : ℤ) * (2 : ℤ)^n + (j : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n) := by
    intro n j hj t ht
    simp only [hg_def]
    rw [Finset.sum_eq_single j]
    · rw [Set.indicator_of_mem ht]
    · intro k _ hkj
      rw [Set.indicator_of_notMem]
      intro htk
      exact Set.disjoint_left.mp
        (ProjectionValuedMeasure.ico_dyadic_disjoint n _ _
          (fun hcon => hkj (by exact_mod_cast add_left_cancel hcon))) htk ht
    · intro hj'
      exact absurd hj hj'
  -- +- zero off the window
  have hzero : ∀ n : ℕ, ∀ t : ℝ, t ∉ Ico (-(n : ℝ)) n → g n t = 0 := by
    intro n t ht
    simp only [hg_def]
    apply Finset.sum_eq_zero
    intro k hk
    rw [Set.indicator_of_notMem]
    exact fun htk => ht (hsub n k hk htk)
  -- +- window membership yields a cell
  have hcell : ∀ n : ℕ, ∀ t ∈ Ico (-(n : ℝ)) n,
      ∃ j ∈ Finset.range (2 * n * 2^n),
        t ∈ Ico (((-(n : ℤ) * (2 : ℤ)^n + (j : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
          ((((-(n : ℤ) * (2 : ℤ)^n + (j : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n) := by
    intro n t ht
    have hmem : t ∈ ⋃ k ∈ Finset.range (2 * n * 2^n),
        Ico (((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n)
          ((((-(n : ℤ) * (2 : ℤ)^n + (k : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n) := by
      rw [dyadic_biUnion_eq_Ico n]
      exact ht
    obtain ⟨j, hj, htj⟩ := Set.mem_iUnion₂.mp hmem
    exact ⟨j, hj, htj⟩
  -- +- uniform bound
  have hbound : ∀ n : ℕ, ∀ t : ℝ, ‖g n t‖ ≤ C := by
    intro n t
    by_cases htw : t ∈ Ico (-(n : ℝ)) n
    · obtain ⟨j, hj, htj⟩ := hcell n t htw
      rw [heval n j hj t htj]
      exact hf _
    · rw [hzero n t htw, norm_zero]
      exact hC
  -- +- pointwise convergence
  have hlim : ∀ t : ℝ, Filter.Tendsto (fun n => g n t) Filter.atTop
      (nhds (f t)) := by
    intro t
    rw [Metric.tendsto_atTop]
    intro ε hε
    -- +- continuity AT the fixed point `t` supplies the modulus the s781
    -- +- proof drew from uniform continuity
    obtain ⟨δ, hδ0, hδ⟩ := Metric.continuousAt_iff.mp (hfc.continuousAt) ε hε
    obtain ⟨N₁, hN₁⟩ : ∃ N₁ : ℕ, (1 : ℝ) / 2^N₁ < δ := by
      obtain ⟨N₁, hN₁⟩ := exists_pow_lt_of_lt_one hδ0
        (by norm_num : (1 : ℝ) / 2 < 1)
      exact ⟨N₁, by rwa [div_pow, one_pow] at hN₁⟩
    obtain ⟨N₂, hN₂⟩ := exists_nat_gt |t|
    refine ⟨max N₁ N₂, fun n hn => ?_⟩
    have hN₁n : N₁ ≤ n := le_trans (le_max_left _ _) hn
    have hN₂n : N₂ ≤ n := le_trans (le_max_right _ _) hn
    have htw : t ∈ Ico (-(n : ℝ)) n := by
      have habs : |t| < (n : ℝ) :=
        lt_of_lt_of_le hN₂ (by exact_mod_cast hN₂n)
      obtain ⟨h1, h2⟩ := abs_lt.mp habs
      exact ⟨h1.le, h2⟩
    obtain ⟨j, hj, htj⟩ := hcell n t htw
    rw [heval n j hj t htj]
    apply hδ
    obtain ⟨ht1, ht2⟩ := htj
    have h2n : (0 : ℝ) < (2 : ℝ)^n := by positivity
    have hup : t < ((-(n : ℤ) * (2 : ℤ)^n + (j : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n
        + 1 / 2^n := by
      rw [add_div] at ht2
      exact ht2
    have hd : dist (((-(n : ℤ) * (2 : ℤ)^n + (j : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n) t
        < 1 / 2^n := by
      rw [Real.dist_eq]
      rw [abs_lt]
      constructor <;> [linarith; linarith [(by positivity : (0:ℝ) < 1 / 2^n)]]
    have hmono : (1 : ℝ) / 2^n ≤ 1 / 2^N₁ :=
      one_div_le_one_div_of_le (by positivity)
        (pow_le_pow_right₀ one_le_two hN₁n)
    calc dist (((-(n : ℤ) * (2 : ℤ)^n + (j : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n) t
        < 1 / 2^n := hd
      _ ≤ 1 / 2^N₁ := hmono
      _ < δ := hN₁
  -- +- dominated convergence
  have hdct := MeasureTheory.tendsto_integral_of_dominated_convergence
    (F := g) (f := f) (μ := μ) (bound := fun _ => C)
    (fun n => by
      apply Measurable.aestronglyMeasurable
      apply Finset.measurable_sum
      intro k _
      exact measurable_const.indicator measurableSet_Ico)
    (MeasureTheory.integrable_const C)
    (fun n => Filter.Eventually.of_forall (hbound n))
    (Filter.Eventually.of_forall hlim)
  exact hdct.congr (fun n => (hsum_eq n).symm)

/-- **The diagonal sampled sums converge to the genuine integral**
(R5-support, s781): for a bounded uniformly continuous symbol,
`pvmSumB E f n x x → ∫ f dμ_x`. The sampled sum is the integral of the
piecewise-sampled step function `f(gridpoint of the cell containing t)`
(zero outside the window `[−n, n)`); the step functions converge to `f`
pointwise (shrinking cells + eventual window membership) under the
constant dominator `C` against the finite measure `μ_x`, and dominated
convergence closes. Physically: refining the energy resolution of the
Born-rule Riemann sum recovers the exact spectral expectation of the
symbol. Since s797 this delegates to the plain-continuity grade above —
the uniform modulus was never load-bearing. -/
theorem tendsto_pvmSumB_self_integral (E : BorelPVM H) (f : ℝ → ℂ) (C : ℝ)
    (hC : 0 ≤ C) (hf : ∀ t, ‖f t‖ ≤ C) (huc : UniformContinuous f) (x : H) :
    Filter.Tendsto (fun n => pvmSumB E f n x x) Filter.atTop
      (nhds (∫ t, f t ∂(scalarPVMMeasureB E x))) :=
  tendsto_pvmSumB_self_integral_of_continuous E f C hC hf huc.continuous x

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

-- R2: for a bounded uniformly continuous symbol the step approximations
-- form a Cauchy sequence on every state (constant symbol shown).
example (E : BorelPVM H) (x : H) :
    CauchySeq (fun n => (BorelPVM.stepApprox E (fun _ => (1 : ℂ)) n) x) :=
  E.cauchySeq_stepApprox _ 1 zero_le_one (fun _ => norm_one.le)
    uniformContinuous_const x

-- R2: the limit CLM obeys the contraction bound ‖(∫ f dE) x‖ ≤ C·‖x‖.
example (E : BorelPVM H) (x : H) :
    ‖BorelPVM.integralBoundedB E (fun _ => (1 : ℂ)) 1 zero_le_one
        (fun _ => norm_one.le) uniformContinuous_const x‖ ≤ 1 * ‖x‖ :=
  BorelPVM.norm_integralBoundedB_le E _ 1 zero_le_one (fun _ => norm_one.le)
    uniformContinuous_const x

-- R2: the defining property — the step approximations converge strongly
-- to the bounded Borel integral.
example (E : BorelPVM H) (x : H) :
    Filter.Tendsto
      (fun n => (BorelPVM.stepApprox E (fun _ => (1 : ℂ)) n) x)
      Filter.atTop
      (nhds (BorelPVM.integralBoundedB E (fun _ => (1 : ℂ)) 1 zero_le_one
        (fun _ => norm_one.le) uniformContinuous_const x)) :=
  BorelPVM.integralBoundedB_tendsto E _ 1 zero_le_one (fun _ => norm_one.le)
    uniformContinuous_const x

-- R3: matrix elements of the step approximation are sampled
-- complex-measure sums (constant symbol shown).
example (E : BorelPVM H) (x y : H) (n : ℕ) :
    @inner ℂ H _ x ((BorelPVM.stepApprox E (fun _ => (1 : ℂ)) n) y)
      = BorelPVM.pvmSumB E (fun _ => (1 : ℂ)) n x y :=
  BorelPVM.inner_stepApprox_eq_pvmSumB E _ n x y

-- R3: the sampled sums converge to the matrix element of the integral.
example (E : BorelPVM H) (x y : H) :
    Filter.Tendsto (fun n => BorelPVM.pvmSumB E (fun _ => (1 : ℂ)) n x y)
      Filter.atTop
      (nhds (@inner ℂ H _ x (BorelPVM.integralBoundedB E (fun _ => (1 : ℂ))
        1 zero_le_one (fun _ => norm_one.le) uniformContinuous_const y))) :=
  BorelPVM.inner_integralBoundedB_eq_lim E _ 1 zero_le_one
    (fun _ => norm_one.le) uniformContinuous_const x y

-- R3′: the constant-one step approximation is the window projection.
example (E : BorelPVM H) (v : H) :
    (BorelPVM.stepApprox E (fun _ => (1 : ℂ)) 3) v
      = (E.proj (Ico (-(3 : ℝ)) 3) measurableSet_Ico).toClm v := by
  have h := BorelPVM.stepApprox_one_apply E 3 v
  norm_num at h ⊢
  exact h

-- R3′: level-n multiplicativity on a concrete symbol pair.
example (E : BorelPVM H) (v : H) (n : ℕ) :
    (BorelPVM.stepApprox E (fun t => (t : ℂ)) n)
        ((BorelPVM.stepApprox E (fun t => (t : ℂ)) n) v)
      = (BorelPVM.stepApprox E (fun t => (t : ℂ) * (t : ℂ)) n) v :=
  BorelPVM.stepApprox_mul_apply E _ _ n v

-- R5-support: Borel PVMs are determined by their band projections.
example (E₁ E₂ : BorelPVM H)
    (h : ∀ (S : Set ℝ) (hS : MeasurableSet S), E₁.proj S hS = E₂.proj S hS) :
    E₁ = E₂ :=
  BorelPVM.ext h

-- R5-support: the diagonal complex measure is the scalar measure.
example (E : BorelPVM H) (x : H) :
    BorelPVM.offDiagComplexMeasureB E x x univ
      = ((BorelPVM.scalarPVMMeasureB E x univ).toReal : ℂ) :=
  BorelPVM.offDiagComplexMeasureB_self E x MeasurableSet.univ

-- R5-support: for the constant-one symbol the sampled diagonal sums
-- converge to the total mass ∫ 1 dμ_x.
example (E : BorelPVM H) (x : H) :
    Filter.Tendsto (fun n => BorelPVM.pvmSumB E (fun _ => (1 : ℂ)) n x x)
      Filter.atTop
      (nhds (∫ _, (1 : ℂ) ∂(BorelPVM.scalarPVMMeasureB E x))) :=
  BorelPVM.tendsto_pvmSumB_self_integral E _ 1 zero_le_one
    (fun _ => norm_one.le) uniformContinuous_const x

end Probes

end PhysProof
