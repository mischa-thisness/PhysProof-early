/-
Copyright (c) 2026 PhysProof Contributors.
Released under CC0 1.0 Universal as described in LICENSE.
-/
import PhysProof.Analysis.SpectralTheory.DirectSumBorelPVM
import PhysProof.Analysis.UnboundedOperator.StonesTheorem
import Mathlib.MeasureTheory.Integral.Bochner.SumMeasure

/-!
# Spectral functional calculus on Hilbert direct sums

The scalar measure of a direct-sum state is the sum of its sector measures.
Bochner integration over that measure sum and diagonal polarization identify
the full bounded Borel calculus with the actual coordinatewise sector operator.
In particular its Stone exponential is precisely the sector time evolution.
-/

noncomputable section
open MeasureTheory
open scoped ENNReal

namespace PhysProof.DirectSumBorelCalculus
open DirectSumBorelPVM BorelPVM

variable {ι : Type*} {H : ι → Type*} [∀ i, NormedAddCommGroup (H i)]
  [∀ i, InnerProductSpace ℂ (H i)] [∀ i, CompleteSpace (H i)]

/-- Uniformly bounded coordinate operators act on the full Hilbert sum. -/
def familyLinear (T : ∀ i, H i →L[ℂ] H i) (C : ℝ) (hC : 0 ≤ C)
    (hT : ∀ i x, ‖T i x‖ ≤ C * ‖x‖) : lp H 2 →ₗ[ℂ] lp H 2 where
  toFun x := ⟨fun i => T i (x i),
    (lp.memℓp ((C : ℂ) • x)).mono' (fun i => by
      simpa only [lp.coeFn_smul, Pi.smul_apply, norm_smul, Complex.norm_real,
        Real.norm_eq_abs, abs_of_nonneg hC] using hT i (x i))⟩
  map_add' x y := by ext i; exact map_add (T i) _ _
  map_smul' c x := by ext i; exact map_smul (T i) _ _

/-- The coordinatewise operator has the same uniform bound on the complete sum. -/
def familyOp (T : ∀ i, H i →L[ℂ] H i) (C : ℝ) (hC : 0 ≤ C)
    (hT : ∀ i x, ‖T i x‖ ≤ C * ‖x‖) : lp H 2 →L[ℂ] lp H 2 :=
  (familyLinear T C hC hT).mkContinuous C (fun x => by
    calc
      ‖familyLinear T C hC hT x‖ ≤ ‖(C : ℂ) • x‖ :=
        lp.norm_mono (by norm_num : (2 : ℝ≥0∞) ≠ 0) (fun i => by
          change ‖T i (x i)‖ ≤ ‖((C : ℂ) • x) i‖
          simpa only [lp.coeFn_smul, Pi.smul_apply, norm_smul, Complex.norm_real,
            Real.norm_eq_abs, abs_of_nonneg hC] using hT i (x i))
      _ = C * ‖x‖ := by
        rw [norm_smul, Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg hC])

omit [∀ i, CompleteSpace (H i)] in
@[simp] theorem familyOp_apply (T : ∀ i, H i →L[ℂ] H i) (C : ℝ) (hC : 0 ≤ C)
    (hT : ∀ i x, ‖T i x‖ ≤ C * ‖x‖) (x : lp H 2) (i : ι) :
    familyOp T C hC hT x i = T i (x i) := rfl

/-- Equality of finite scalar measures, with no countability restriction on sectors. -/
theorem scalar_marginal_eq_sum (E : ∀ i, BorelPVM4 (H i)) (μ : Fin 4) (x : lp H 2) :
    scalarPVMMeasureB ((directSum E).marginalPVMB μ) x =
      Measure.sum (fun i => scalarPVMMeasureB ((E i).marginalPVMB μ) (x i)) := by
  ext S hS
  rw [Measure.sum_apply _ hS, scalar_marginal_apply E μ S hS x]

/-- The explicit operator obtained by applying the bounded calculus in each sector. -/
def sectorCalculus (E : ∀ i, BorelPVM4 (H i)) (μ : Fin 4) (f : ℝ → ℂ)
    {C : ℝ} (hf : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) : lp H 2 →L[ℂ] lp H 2 :=
  familyOp (fun i => offDiagOpB ((E i).marginalPVMB μ) f hf hb) C
    ((norm_nonneg (f 0)).trans (hb 0))
    (fun i x => norm_offDiagOpB_apply_le_sharp ((E i).marginalPVMB μ) f hf hb x)

/-- Every diagonal matrix element is the integral against the full scalar measure. -/
theorem inner_sectorCalculus_self (E : ∀ i, BorelPVM4 (H i)) (μ : Fin 4)
    (f : ℝ → ℂ) {C : ℝ} (hf : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) (x : lp H 2) :
    @inner ℂ (lp H 2) _ x (sectorCalculus E μ f hf hb x) =
      ∫ t, f t ∂(scalarPVMMeasureB ((directSum E).marginalPVMB μ) x) := by
  have hi := scalarPVMMeasureB_integrable_of_bounded ((directSum E).marginalPVMB μ)
    x hf.aestronglyMeasurable hb
  rw [scalar_marginal_eq_sum] at hi ⊢
  rw [integral_sum_measure hi, lp.inner_eq_tsum]
  apply tsum_congr
  intro i
  exact inner_offDiagOpB_self ((E i).marginalPVMB μ) f hf hb (x i)

/-- The existing Borel calculus agrees with the explicit sectorwise operator. -/
theorem sectorCalculus_eq (E : ∀ i, BorelPVM4 (H i)) (μ : Fin 4)
    (f : ℝ → ℂ) {C : ℝ} (hf : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) :
    sectorCalculus E μ f hf hb =
      offDiagOpB ((directSum E).marginalPVMB μ) f hf hb :=
  eq_offDiagOpB_of_inner _ f hf hb _
    (inner_eq_offDiagIntegralB_of_diag _ f _ (inner_sectorCalculus_self E μ f hf hb))

/-- Arbitrary bounded Borel functions of a marginal act exactly coordinatewise. -/
theorem offDiagOpB_apply (E : ∀ i, BorelPVM4 (H i)) (μ : Fin 4)
    (f : ℝ → ℂ) {C : ℝ} (hf : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C)
    (x : lp H 2) (i : ι) :
    offDiagOpB ((directSum E).marginalPVMB μ) f hf hb x i =
      offDiagOpB ((E i).marginalPVMB μ) f hf hb (x i) := by
  rw [← sectorCalculus_eq]
  rfl

/-- The Stone exponential of the complete sum is the exact sector evolution. -/
theorem expOp_apply (E : ∀ i, BorelPVM4 (H i)) (μ : Fin 4)
    (t : ℝ) (x : lp H 2) (i : ι) :
    (((directSum E).marginalPVMB μ).expOp t) x i =
      (((E i).marginalPVMB μ).expOp t) (x i) :=
  offDiagOpB_apply E μ _ _ _ x i

/-- A one-sector state evolves by that sector's exact dynamics at every time. -/
theorem expOp_single [DecidableEq ι] (E : ∀ i, BorelPVM4 (H i)) (μ : Fin 4)
    (t : ℝ) (i : ι) (x : H i) :
    (((directSum E).marginalPVMB μ).expOp t) (lp.single 2 i x) =
      lp.single 2 i ((((E i).marginalPVMB μ).expOp t) x) := by
  ext j
  by_cases hji : j = i
  · subst j
    simp only [expOp_apply, lp.single_apply_self]
  · simp only [expOp_apply, lp.single_apply_ne _ _ _ hji, map_zero]

/-- At zero time a concrete one-sector state is retained unchanged. -/
example [DecidableEq ι] (E : ∀ i, BorelPVM4 (H i)) (μ : Fin 4) (i : ι) (x : H i) :
    (((directSum E).marginalPVMB μ).expOp 0) (lp.single 2 i x) = lp.single 2 i x := by
  rw [BorelPVM.expOp_zero]
  rfl

#check @sectorCalculus_eq
#check @expOp_apply
assert_pure_kernel familyOp
assert_pure_kernel scalar_marginal_eq_sum
assert_pure_kernel inner_sectorCalculus_self
assert_pure_kernel sectorCalculus_eq
assert_pure_kernel offDiagOpB_apply
assert_pure_kernel expOp_apply
assert_pure_kernel expOp_single

end PhysProof.DirectSumBorelCalculus
