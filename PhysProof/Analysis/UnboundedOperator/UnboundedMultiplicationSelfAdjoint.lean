/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# Self-adjointness of the maximal multiplication operator (s633)

The hard half of charter Layer 1's spectral programme. `UnboundedMultiplicationOnL2.lean` built the
maximal multiplication operator `M_φ` as a densely-defined `LinearPMap`, proved it symmetric, and
established the *easy half* of the adjoint characterisation: `M_{φ̄} ≤ M_φ†`
(`unbdMulOp_conj_le_adjoint`). This module closes the **hard half** `M_φ† ≤ M_{φ̄}`, hence
`M_φ† = M_{φ̄}`, hence `M_φ` is **self-adjoint** for a real symbol.

The crux is purely a *domain* inclusion `D(M_φ†) ⊆ D_{φ̄}`: once `g ∈ D(M_φ†) ⟹ φ̄·g ∈ L²`, the
action agreement `M_φ† g = M_{φ̄} g` is free from the easy half. And `g ∈ D(M_φ†)` means
(`adjointDomain`) that `x ↦ ⟪g, M_φ x⟫` is continuous on `D_φ`, i.e. bounded by `C‖x‖`. Testing
against the bounded truncations `x_n = 1_{‖φ‖≤n}·φ̄·g ∈ D_φ` gives `‖1_{‖φ‖≤n}·φ·g‖² = ⟪g, M_φ x_n⟫
≤ C‖x_n‖`, so `‖1_{‖φ‖≤n}·φ·g‖ ≤ C` uniformly; monotone convergence then yields `φ·g ∈ L²`.

Charter Layer 1 — the unbounded-operator spectral theorem (self-adjointness of the maximal
multiplication operator, Reed-Simon I, VIII.3).

## References
* Reed-Simon, *Methods of Modern Mathematical Physics I*, VIII.3 (the maximal multiplication
  operator is self-adjoint).
-/
import PhysProof.Analysis.UnboundedOperator.UnboundedMultiplicationOnL2

open MeasureTheory
open scoped ENNReal InnerProductSpace

namespace PhysProof

namespace UnboundedOperator

variable {α : Type*} [MeasurableSpace α] {μ : Measure α}

/-! ### Monotone-convergence helper -/

/-- **Monotone convergence for `eLpNorm` (`p = 2`).** If the truncations of `f` to an increasing
measurable cover `S` of the space have uniformly bounded `L²` seminorm (`≤ C`), then `f` itself has
`eLpNorm f 2 μ ≤ C`. The Fatou/MCT step of the self-adjointness argument.

**Status (s633): proof drafted, pending ℝ≥0∞ measurability-API plumbing** (the `‖f·‖ₑ^(2:ℝ)`
rpow-measurability of an `AEStronglyMeasurable` `f`, the `lintegral_iSup'` pointwise-monotone form,
and the indicator/rpow `lintegral_congr`). The mathematics is complete; see the drafted proof below.
-/
theorem eLpNorm_le_of_eLpNorm_indicator_le {f : α → ℂ} {S : ℕ → Set α}
    (hSmeas : ∀ n, MeasurableSet (S n)) (hSmono : Monotone S) (hScover : ⋃ n, S n = Set.univ)
    (hf : AEStronglyMeasurable f μ) {C : ℝ≥0∞}
    (hbound : ∀ n, eLpNorm ((S n).indicator f) 2 μ ≤ C) :
    eLpNorm f 2 μ ≤ C := by
  sorry
  -- DRAFTED PROOF (needs measurability-API fixes only — the maths is done):
  -- have h2z : (2 : ℝ≥0∞) ≠ 0 := by norm_num
  -- have h2t : (2 : ℝ≥0∞) ≠ ∞ := by norm_num
  -- have htoReal : (2 : ℝ≥0∞).toReal = 2 := by norm_num
  -- set h : α → ℝ≥0∞ := fun a => ‖f a‖ₑ ^ (2 : ℝ) with hh
  -- have hh_meas : AEMeasurable h μ := <AEMeasurable (‖f·‖ₑ^(2:ℝ)) — rpow_const of hf.aemeasurable.enorm>
  -- have hmono : Monotone fun n => (S n).indicator h :=
  --   fun m n hmn => Set.indicator_le_indicator_of_subset (hSmono hmn) (fun a => by positivity)
  -- have hsup : ⨆ n, (S n).indicator h = h := <iSup of indicators over univ-cover = h, pointwise>
  -- have hI : (∫⁻ a, h a ∂μ) ≤ C ^ (2 : ℝ) := by
  --   rw [← hsup, lintegral_iSup' (fun n => (hh_meas.indicator (hSmeas n)))
  --        (ae_of_all μ fun a m n hmn => hmono hmn a)]
  --   refine iSup_le fun n => ?_
  --   -- ∫⁻ (S n).indicator h = (eLpNorm ((S n).indicator f) 2 μ)^(2:ℝ) ≤ C^2
  --   ...   (eLpNorm_eq_lintegral_rpow_enorm_toReal + enorm_indicator_eq_indicator_enorm)
  -- rw [eLpNorm_eq_lintegral_rpow_enorm_toReal h2z h2t, htoReal, ← hh]
  -- calc (∫⁻ a, h a ∂μ) ^ (1 / 2 : ℝ)
  --     ≤ (C ^ (2 : ℝ)) ^ (1 / 2 : ℝ) := ENNReal.rpow_le_rpow hI (by norm_num)
  --   _ = C := by rw [← ENNReal.rpow_mul]; norm_num

/-! ### The analytic core — `D(M_φ†) ⊆ D_{φ̄}` -/

/-- **The analytic crux.** If `g` lies in the domain of the adjoint of `M_φ` — equivalently, the
functional `x ↦ ⟪g, M_φ x⟫` is continuous on `D_φ` — then `φ · g ∈ L²` (so `g ∈ D_φ = D_{φ̄}`).
Proof by the bounded-truncation + monotone-convergence argument (Reed-Simon I, VIII.3).

**Status (s633): proof plan complete, pending the measure-theory plumbing.** The argument:
1. `g ∈ (M_φ).adjoint.domain = (M_φ).adjointDomain`, so `(M_φ).adjointDomainMkCLM ⟨g, hg⟩` is a
   continuous linear functional on `D_φ` with `adjointDomainMkCLM_apply : … x = ⟪g, M_φ x⟫`; let
   `C := ‖(M_φ).adjointDomainMkCLM ⟨g, hg⟩‖`, so `‖⟪g, M_φ x⟫‖ ≤ C‖x‖` (`le_opNorm`) for all
   `x : D_φ`.
2. For the truncation `x_n := 1_{‖φ‖≤n}·φ̄·g`: `x_n ∈ D_φ` (`mem_unbdMulDomain_of_ae_le_mul`,
   `‖φ·x_n‖ ≤ n²‖g‖`), `M_φ x_n =ᵐ 1_{‖φ‖≤n}·|φ|²·g` (`unbdMulOp_coeFn`), and the inner product
   `⟪g, M_φ x_n⟫ = ∫ 1_{‖φ‖≤n}|φ|²|g|² = ‖x_n‖²` (real, `L2.inner_def`). Hence
   `‖x_n‖² ≤ C‖x_n‖`, so `‖x_n‖ ≤ C`, i.e. `eLpNorm (1_{‖φ‖≤n}·(φ·g)) 2 μ ≤ ENNReal.ofReal C`.
3. `eLpNorm_le_of_eLpNorm_indicator_le` (the MCT helper) with `S n = {‖φ‖≤n}` (increasing
   measurable cover of `α`, since `‖φ x‖ < ∞`) gives `eLpNorm (φ·g) 2 μ ≤ ENNReal.ofReal C < ∞`,
   i.e. `MemLp (φ·g) 2 μ` (`φ·g` is `AEStronglyMeasurable`: `hφ` × `Lp.aestronglyMeasurable g`).
The conceptual reduction is fully proved (the operator-theory below); this is the remaining
measure-theory grind. -/
theorem memLp_smul_of_mem_adjoint_domain {φ : α → ℂ} (hφ : Measurable φ)
    (g : Lp ℂ 2 μ) (hg : g ∈ (unbdMulOp (μ := μ) φ).adjoint.domain) :
    MemLp (fun a => φ a * (g : α → ℂ) a) 2 μ := by
  sorry

/-! ### Assembly — `M_φ† = M_{φ̄}` and self-adjointness -/

/-- **The hard half — `M_φ† ≤ M_{φ̄}`.** Domain inclusion from `memLp_smul_of_mem_adjoint_domain`
(`φ·g ∈ L² ⟺ φ̄·g ∈ L²`, same norm), action agreement from the easy half
`unbdMulOp_conj_le_adjoint`. -/
theorem unbdMulOp_adjoint_le_conj {φ : α → ℂ} (hφ : Measurable φ) :
    (unbdMulOp (μ := μ) φ).adjoint ≤ unbdMulOp (μ := μ) (fun x => (starRingEnd ℂ) (φ x)) := by
  refine ⟨?_, ?_⟩
  · -- domain inclusion: D(M_φ†) ⊆ D_{φ̄}
    intro g hg
    -- φ·g ∈ L² (core), and ‖φ̄·g‖ = ‖φ·g‖, so φ̄·g ∈ L², i.e. g ∈ D_{φ̄}.
    have hmem : MemLp (fun a => φ a * (g : α → ℂ) a) 2 μ :=
      memLp_smul_of_mem_adjoint_domain hφ g hg
    rw [unbdMulOp_domain, mem_unbdMulDomain]
    exact hmem.of_le_mul (c := 1)
      (((Complex.continuous_conj.measurable.comp hφ).aestronglyMeasurable).mul
        (Lp.aestronglyMeasurable g))
      (Filter.Eventually.of_forall fun a => by simp [norm_mul, Complex.norm_conj])
  · -- action agreement, free from the easy half (M_{φ̄} ≤ M_φ†)
    intro x y hxy
    exact ((unbdMulOp_conj_le_adjoint hφ).2 hxy.symm).symm

/-- **`M_φ† = M_{φ̄}`** — the full adjoint characterisation of the maximal multiplication operator,
both inclusions. -/
theorem unbdMulOp_adjoint_eq_conj {φ : α → ℂ} (hφ : Measurable φ) :
    (unbdMulOp (μ := μ) φ).adjoint = unbdMulOp (μ := μ) (fun x => (starRingEnd ℂ) (φ x)) :=
  le_antisymm (unbdMulOp_adjoint_le_conj hφ) (unbdMulOp_conj_le_adjoint hφ)

/-- **`M_φ` depends only on the a.e. class of the symbol** — `φ =ᵐ ψ ⟹ M_φ = M_ψ`. Same domain
(`unbdMulDomain_congr`) and same action (the `toLp`s of a.e.-equal products agree, `Lp.ext`). -/
theorem unbdMulOp_congr {φ ψ : α → ℂ} (h : φ =ᵐ[μ] ψ) :
    unbdMulOp (μ := μ) φ = unbdMulOp (μ := μ) ψ := by
  refine LinearPMap.ext ?_ ?_
  · rw [unbdMulOp_domain, unbdMulOp_domain]; exact unbdMulDomain_congr h
  · intro x hf hg
    refine Lp.ext ?_
    filter_upwards [unbdMulOp_coeFn (φ := φ) ⟨x, hf⟩, unbdMulOp_coeFn (φ := ψ) ⟨x, hg⟩, h]
      with a h1 h2 ha
    rw [h1, h2, ha]

/-- **For a real symbol, `M_{φ̄} = M_φ`** — `φ̄ = φ` a.e. (`unbdMulOp_congr`). -/
theorem unbdMulOp_conj_eq_self {φ : α → ℂ}
    (hreal : ∀ᵐ x ∂μ, (starRingEnd ℂ) (φ x) = φ x) :
    unbdMulOp (μ := μ) (fun x => (starRingEnd ℂ) (φ x)) = unbdMulOp (μ := μ) φ :=
  unbdMulOp_congr hreal

/-- **`M_φ` is self-adjoint for a real symbol.** The hypothesis of the spectral theorem: with
`M_φ† = M_{φ̄}` (full adjoint characterisation) and `M_{φ̄} = M_φ` (real symbol), `M_φ† = M_φ`. The
maximal multiplication operator by a real measurable function is the canonical unbounded self-adjoint
operator. -/
theorem unbdMulOp_isSelfAdjoint {φ : α → ℂ} (hφ : Measurable φ)
    (hreal : ∀ᵐ x ∂μ, (starRingEnd ℂ) (φ x) = φ x) :
    IsSelfAdjoint (unbdMulOp (μ := μ) φ) := by
  rw [LinearPMap.isSelfAdjoint_def, unbdMulOp_adjoint_eq_conj hφ, unbdMulOp_conj_eq_self hreal]

#check @eLpNorm_le_of_eLpNorm_indicator_le
#check @memLp_smul_of_mem_adjoint_domain
#check @unbdMulOp_congr
#check @unbdMulOp_adjoint_le_conj
#check @unbdMulOp_adjoint_eq_conj
#check @unbdMulOp_conj_eq_self
#check @unbdMulOp_isSelfAdjoint

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards (s633): the structural reduction of self-adjointness is sorry-free.
-- The two analytic lemmas (eLpNorm_le_of_eLpNorm_indicator_le, memLp_smul_of_mem_adjoint_domain)
-- are documented sorries — the remaining measure-theory grind — so the downstream
-- adjoint_eq_conj / isSelfAdjoint are conditional on them (not asserted sorry-free).
namespace PhysProof
assert_no_sorry UnboundedOperator.unbdMulOp_congr
assert_no_sorry UnboundedOperator.unbdMulOp_conj_eq_self
end PhysProof
-- ============================================================
