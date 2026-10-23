/-
Copyright (c) 2026 PhysProof Contributors.
Released under CC0 1.0 Universal as described in the file LICENSE.
-/
import PhysProof.Analysis.SpectralTheory.BorelSpectralMeasure
import Mathlib.Analysis.InnerProductSpace.l2Space
import Mathlib.Analysis.Normed.Group.Tannery
import PhysProof.Util.AssertPureKernel

/-!
# Direct sums of Borel spectral measures

Coordinate orthogonal projections act on the actual Hilbert direct sum `lp H 2`.
Strong countable additivity uses dominated convergence of the squared norms
of the coordinate errors; pointwise convergence alone is not enough.
-/

noncomputable section
open MeasureTheory Filter Topology Function
open scoped ENNReal

namespace PhysProof.DirectSumBorelPVM

variable {ι : Type*} {H : ι → Type*} [∀ i, NormedAddCommGroup (H i)]
  [∀ i, InnerProductSpace ℂ (H i)] [∀ i, CompleteSpace (H i)]

/-- Coordinatewise action of a family of orthogonal projections. -/
def projectionLinear (P : ∀ i, OrthogonalProjection (H i)) : lp H 2 →ₗ[ℂ] lp H 2 where
  toFun x := ⟨fun i => (P i).toClm (x i),
    (lp.memℓp x).mono' (fun i => (P i).norm_apply_le (x i))⟩
  map_add' x y := by ext i; exact map_add (P i).toClm _ _
  map_smul' c x := by ext i; exact map_smul (P i).toClm _ _

/-- Uniform coordinate contractions give a bounded operator on the full sum. -/
def projectionOp (P : ∀ i, OrthogonalProjection (H i)) : lp H 2 →L[ℂ] lp H 2 :=
  (projectionLinear P).mkContinuous 1 (fun x => by
    simpa only [one_mul] using
      lp.norm_mono (by norm_num : (2 : ℝ≥0∞) ≠ 0) (fun i => (P i).norm_apply_le (x i)))

@[simp] theorem projectionOp_apply (P : ∀ i, OrthogonalProjection (H i))
    (x : lp H 2) (i : ι) : projectionOp P x i = (P i).toClm (x i) := rfl

/-- The direct-sum operator is an actual orthogonal projection. -/
def projection (P : ∀ i, OrthogonalProjection (H i)) : OrthogonalProjection (lp H 2) where
  toClm := projectionOp P
  idempotent := by
    ext x i
    exact congrArg (fun T : H i →L[ℂ] H i => T (x i)) (P i).idempotent
  self_adjoint x y := by
    rw [lp.inner_eq_tsum, lp.inner_eq_tsum]
    apply tsum_congr
    intro i
    exact (P i).self_adjoint (x i) (y i)

@[simp] theorem projection_apply (P : ∀ i, OrthogonalProjection (H i))
    (x : lp H 2) (i : ι) : (projection P).toClm x i = (P i).toClm (x i) := rfl

omit [∀ i, InnerProductSpace ℂ (H i)] [∀ i, CompleteSpace (H i)] in
/-- The squared norm is the sum of squared coordinate norms. -/
theorem norm_sq_eq_tsum (x : lp H 2) : ‖x‖ ^ 2 = ∑' i, ‖x i‖ ^ 2 := by
  simpa using lp.norm_rpow_eq_tsum (by norm_num : 0 < (2 : ℝ≥0∞).toReal) x

omit [∀ i, InnerProductSpace ℂ (H i)] [∀ i, CompleteSpace (H i)] in
/-- Coordinate convergence upgrades to Hilbert-sum convergence under a genuine
square-summable dominating vector. -/
theorem tendsto_of_coordinate_of_dominated (F : ℕ → lp H 2) (g b : lp H 2)
    (hlim : ∀ i, Tendsto (fun n => F n i) atTop (𝓝 (g i)))
    (hbound : ∀ n i, ‖F n i - g i‖ ≤ 2 * ‖b i‖) :
    Tendsto F atTop (𝓝 g) := by
  rw [tendsto_iff_norm_sub_tendsto_zero]
  have hsum : Summable (fun i => ‖b i‖ ^ 2) := by
    simpa using (lp.memℓp b).summable (by norm_num : 0 < (2 : ℝ≥0∞).toReal)
  have hlimsq : Tendsto (fun n => ∑' i, ‖F n i - g i‖ ^ 2) atTop (𝓝 (0 : ℝ)) := by
    have h := tendsto_tsum_of_dominated_convergence (hsum.mul_left 4)
      (g := fun _ : ι => (0 : ℝ))
      (fun i => by simpa using ((hlim i).sub_const (g i)).norm.pow 2)
      (Eventually.of_forall (fun n i => by
        rw [Real.norm_of_nonneg (sq_nonneg _)]
        have hb := hbound n i
        nlinarith [norm_nonneg (F n i - g i), norm_nonneg (b i)]))
    simpa using h
  have heq (n : ℕ) : (∑' i, ‖F n i - g i‖ ^ 2) = ‖F n - g‖ ^ 2 := by
    simpa only [lp.coeFn_sub, Pi.sub_apply] using (norm_sq_eq_tsum (F n - g)).symm
  have hsqrt := Real.continuous_sqrt.continuousAt.tendsto.comp hlimsq
  simpa only [Function.comp_def, heq, Real.sqrt_sq_eq_abs,
    abs_norm, Real.sqrt_zero] using hsqrt

section FourMomentum
variable {K : Type*} [NormedAddCommGroup K] [InnerProductSpace ℂ K] [CompleteSpace K]

/-- Extensionality through the bounded operator; the remaining fields are proofs. -/
theorem projection_ext {P Q : OrthogonalProjection K} (h : P.toClm = Q.toClm) : P = Q := by
  cases P
  cases Q
  cases h
  rfl

/-- A disjoint family with an empty tail has its finite sum as its full projection. -/
theorem finite_sum (E : BorelPVM4 K) (N : ℕ) (f : ℕ → Set (Fin 4 → ℝ))
    (hf : ∀ i, MeasurableSet (f i)) (hd : Pairwise (Disjoint on f))
    (htail : ∀ k, N ≤ k → f k = ∅) (x : K) :
    (∑ i ∈ Finset.range N, (E.proj (f i) (hf i)).toClm x) =
      (E.proj (⋃ i, f i) (MeasurableSet.iUnion hf)).toClm x := by
  have htend := E.proj_iUnion_disjoint f hf hd x
  have hstab : ∀ n, N ≤ n →
      (∑ i ∈ Finset.range n, (E.proj (f i) (hf i)).toClm x) =
      ∑ i ∈ Finset.range N, (E.proj (f i) (hf i)).toClm x := by
    intro n hn
    rw [← Finset.sum_range_add_sum_Ico (h := hn)]
    suffices (∑ i ∈ Finset.Ico N n, (E.proj (f i) (hf i)).toClm x) = 0 by
      rw [this, add_zero]
    apply Finset.sum_eq_zero
    intro k hk
    rw [(E.proj_congr (htail k (Finset.mem_Ico.mp hk).1) _ _).trans E.proj_empty]
    rfl
  exact tendsto_nhds_unique (tendsto_atTop_of_eventually_const hstab) htend

/-- Every disjoint partial spectral sum is a contraction. -/
theorem partial_sum_norm_le (E : BorelPVM4 K) (N : ℕ)
    (f : ℕ → Set (Fin 4 → ℝ)) (hf : ∀ i, MeasurableSet (f i))
    (hd : Pairwise (Disjoint on f)) (x : K) :
    ‖∑ i ∈ Finset.range N, (E.proj (f i) (hf i)).toClm x‖ ≤ ‖x‖ := by
  classical
  let g : ℕ → Set (Fin 4 → ℝ) := fun k => if k < N then f k else ∅
  have hg (k : ℕ) : MeasurableSet (g k) := by
    dsimp [g]
    split_ifs
    · exact hf k
    · exact MeasurableSet.empty
  have hgd : Pairwise (Disjoint on g) := by
    intro i j hij
    change Disjoint (if i < N then f i else ∅) (if j < N then f j else ∅)
    split_ifs
    · exact hd hij
    · exact Set.disjoint_empty _
    · exact Set.empty_disjoint _
    · exact Set.empty_disjoint _
  have htail (k : ℕ) (hk : N ≤ k) : g k = ∅ := if_neg (by omega)
  have heq : (∑ i ∈ Finset.range N, (E.proj (f i) (hf i)).toClm x) =
      ∑ i ∈ Finset.range N, (E.proj (g i) (hg i)).toClm x := by
    apply Finset.sum_congr rfl
    intro i hi
    rw [E.proj_congr (show g i = f i from if_pos (Finset.mem_range.mp hi))]
  rw [heq, finite_sum E N g hg hgd htail x]
  exact (E.proj _ _).norm_apply_le x

end FourMomentum

/-- The Borel joint spectral measure on the complete Hilbert direct sum. -/
def directSum (E : ∀ i, BorelPVM4 (H i)) : BorelPVM4 (lp H 2) where
  proj S hS := projection (fun i => (E i).proj S hS)
  proj_empty := by
    apply projection_ext
    ext x i
    change ((E i).proj ∅ MeasurableSet.empty).toClm (x i) = 0
    rw [(E i).proj_empty]
    rfl
  proj_univ := by
    apply projection_ext
    ext x i
    change ((E i).proj Set.univ MeasurableSet.univ).toClm (x i) = x i
    rw [(E i).proj_univ]
    rfl
  proj_inter S T hS hT := by
    ext x i
    exact congrArg (fun L : H i →L[ℂ] H i => L (x i)) ((E i).proj_inter S T hS hT)
  proj_iUnion_disjoint f hf hd x := by
    apply tendsto_of_coordinate_of_dominated _ _ x
    · intro i
      simpa only [lp.coeFn_sum, Finset.sum_apply, projection_apply] using
        (E i).proj_iUnion_disjoint f hf hd (x i)
    · intro n i
      have hpartial := partial_sum_norm_le (E i) n f hf hd (x i)
      have hunion := ((E i).proj (⋃ k, f k) (MeasurableSet.iUnion hf)).norm_apply_le (x i)
      simp only [lp.coeFn_sum, Finset.sum_apply, projection_apply]
      exact (norm_sub_le _ _).trans (by linarith)

/-- Direct-sum projections act coordinatewise on arbitrary square-summable states. -/
@[simp] theorem directSum_proj_apply (E : ∀ i, BorelPVM4 (H i))
    (S : Set (Fin 4 → ℝ)) (hS : MeasurableSet S) (x : lp H 2) (i : ι) :
    ((directSum E).proj S hS).toClm x i = ((E i).proj S hS).toClm (x i) := rfl

/-- A measurable region absent in every sector is absent in the whole sum. -/
theorem directSum_proj_eq_zero (E : ∀ i, BorelPVM4 (H i))
    (S : Set (Fin 4 → ℝ)) (hS : MeasurableSet S)
    (hzero : ∀ i, (E i).proj S hS = OrthogonalProjection.zero) :
    (directSum E).proj S hS = OrthogonalProjection.zero := by
  apply projection_ext
  ext x i
  simp only [directSum_proj_apply, hzero]
  rfl

/-- Each coordinate marginal also acts by the sector's exact marginal. -/
@[simp] theorem marginal_apply (E : ∀ i, BorelPVM4 (H i)) (μ : Fin 4)
    (S : Set ℝ) (hS : MeasurableSet S) (x : lp H 2) (i : ι) :
    (((directSum E).marginalPVMB μ).proj S hS).toClm x i =
      (((E i).marginalPVMB μ).proj S hS).toClm (x i) := rfl

/-- The scalar marginal measure is the sum of the sector measures, including
states with infinitely many nonzero particle-sector components. -/
theorem scalar_marginal_apply (E : ∀ i, BorelPVM4 (H i)) (μ : Fin 4)
    (S : Set ℝ) (hS : MeasurableSet S) (x : lp H 2) :
    BorelPVM.scalarPVMMeasureB ((directSum E).marginalPVMB μ) x S =
      ∑' i, BorelPVM.scalarPVMMeasureB ((E i).marginalPVMB μ) (x i) S := by
  let y := (((directSum E).marginalPVMB μ).proj S hS).toClm x
  have hsum : Summable (fun i => ‖y i‖ ^ 2) := by
    simpa using (lp.memℓp y).summable (by norm_num : 0 < (2 : ℝ≥0∞).toReal)
  rw [BorelPVM.scalarPVMMeasureB_apply _ _ _ hS, ← pow_two, norm_sq_eq_tsum]
  rw [ENNReal.ofReal_tsum_of_nonneg (fun i => sq_nonneg ‖y i‖) hsum]
  apply tsum_congr
  intro i
  rw [BorelPVM.scalarPVMMeasureB_apply _ _ _ hS, ← pow_two]
  rfl

/-- A one-sector vector stays in that sector with exactly its original projection. -/
theorem directSum_single [DecidableEq ι] (E : ∀ i, BorelPVM4 (H i))
    (S : Set (Fin 4 → ℝ)) (hS : MeasurableSet S) (i : ι) (x : H i) :
    ((directSum E).proj S hS).toClm (lp.single 2 i x) =
      lp.single 2 i (((E i).proj S hS).toClm x) := by
  classical
  ext j
  by_cases hji : j = i
  · subst j
    simp only [directSum_proj_apply, lp.single_apply_self]
  · simp only [directSum_proj_apply, lp.single_apply_ne _ _ _ hji, map_zero]

/-- Nonzero projection in a single sector remains observable in the complete sum. -/
theorem directSum_single_ne_zero [DecidableEq ι] (E : ∀ i, BorelPVM4 (H i))
    (S : Set (Fin 4 → ℝ)) (hS : MeasurableSet S) (i : ι) (x : H i)
    (hx : ((E i).proj S hS).toClm x ≠ 0) :
    ((directSum E).proj S hS).toClm (lp.single 2 i x) ≠ 0 := by
  intro heq
  apply hx
  simpa only [directSum_proj_apply, lp.single_apply_self, lp.coeFn_zero, Pi.zero_apply]
    using congrArg (fun y : lp H 2 => y i) heq

/-- The full projection retains a concrete one-sector state. -/
example [DecidableEq ι] (E : ∀ i, BorelPVM4 (H i)) (i : ι) (x : H i) :
    ((directSum E).proj Set.univ MeasurableSet.univ).toClm (lp.single 2 i x) =
      lp.single 2 i x := by
  rw [(directSum E).proj_univ]
  rfl

#check @projection
#check @tendsto_of_coordinate_of_dominated
#check @directSum
assert_pure_kernel projection
assert_pure_kernel tendsto_of_coordinate_of_dominated
assert_pure_kernel partial_sum_norm_le
assert_pure_kernel directSum
assert_pure_kernel directSum_proj_eq_zero
assert_pure_kernel marginal_apply
assert_pure_kernel scalar_marginal_apply
assert_pure_kernel directSum_single
assert_pure_kernel directSum_single_ne_zero

end PhysProof.DirectSumBorelPVM
