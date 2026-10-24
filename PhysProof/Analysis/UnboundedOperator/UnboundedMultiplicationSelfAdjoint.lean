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

/- @dashboard
id: unbounded_multiplication_selfadjoint
label: Self-adjointness of the maximal multiplication operator (UnboundedMultiplicationSelfAdjoint)
phase: 1
difficulty: hard
blocks:
blockedBy: unbounded_multiplication_l2
desc: Closes the hard half M_φ† ≤ M_conj(φ) of the adjoint characterisation, giving the full M_φ† = M_conj(φ) (unbdMulOp_adjoint_eq_conj) and hence self-adjointness of the maximal multiplication operator for a real measurable symbol (unbdMulOp_isSelfAdjoint).
relevance: Delivers the hypothesis of the spectral theorem for the canonical unbounded self-adjoint observable (Reed-Simon I, VIII.3). The analytic crux memLp_smul_of_mem_adjoint_domain tests the adjoint-domain continuity bound against the bounded truncations 1_{‖φ‖≤n}·conj(φ)·g, extracts a uniform L² bound, and passes to the limit via the monotone-convergence helper eLpNorm_le_of_eLpNorm_indicator_le. Directly consumed by UnboundedMultiplicationSpectrum.lean (σ(M_φ) = essRange φ) and, through the ofLinearPMap bridge, by the in-house spectral decomposition.
ref: PhysProof/Analysis/UnboundedOperator/UnboundedMultiplicationOnL2.lean, PhysProof/Analysis/UnboundedOperator/UnboundedMultiplicationSpectrum.lean, docs/YANG-MILLS-CONSTRUCTION.md
integrity: 100
findings: 0
contagion: 0
links:
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Ch. VII-VIII | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space* | https://doi.org/10.1007/978-94-007-4753-1 | source
  - Self-adjoint operator (Wikipedia) | https://en.wikipedia.org/wiki/Self-adjoint_operator | wiki
---
# Self-adjointness of M_φ

The hard half of the adjoint characterisation: any `g` in the adjoint domain
already satisfies `φ·g ∈ L²`, by a bounded-truncation + monotone-convergence
argument. Combined with the easy half this yields `M_φ† = M_conj(φ)` and, for a
real symbol, `IsSelfAdjoint (unbdMulOp φ)`. Fully sorry-free and axiom-clean
(s633 closing note + `assert_no_sorry` guards). The two mid-file status lines
that read "pending plumbing" after the proofs had already landed were
corrected in s764 — a docstring is a proposition, and these two were false.
-/
/- PLAIN
A quantum observable must be perfectly balanced — the operator must equal its own **mirror image** (its adjoint), which above all means the mirror contains nothing extra. This file closes that hard direction for the multiply-by-a-function operator: every candidate the mirror admits is tested against ever-larger truncated trial loads, each trial is forced under one fixed ceiling, and passing at every scale proves the candidate legitimately belonged all along.
confidence: 72
breaks: the mirror is the Hilbert-space adjoint defined by an inner-product pairing, and balance elides that equality must hold for domains as well as actions — the entire difficulty is the domain half, which has no everyday counterpart.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="40" y1="10" x2="40" y2="58" stroke="var(--text3)" stroke-dasharray="3 3"/>
  <path d="M14 50 C 22 30, 30 22, 36 18" stroke="var(--green)" stroke-width="2.2"/>
  <path d="M66 50 C 58 30, 50 22, 44 18" stroke="var(--green)" stroke-width="2.2"/>
  <text x="20" y="64" font-size="8" fill="var(--green)" stroke="none">T</text><text x="52" y="64" font-size="8" fill="var(--green)" stroke="none">T adjoint</text>
  <text x="30" y="74" font-size="8" fill="var(--green)" stroke="none">equal</text>
  <text x="4" y="78" font-size="6" fill="var(--text3)" stroke="none">same fence, same rule: self-adjoint for real phi</text></svg>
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

**Status: proved (landed s633; stale "pending plumbing" line corrected s764).** The ℝ≥0∞
measurability plumbing this docstring once waited on (rpow-measurability, `lintegral_iSup'`,
indicator/rpow `lintegral_congr`) is in the proof below, which is complete and sorry-free.
-/
theorem eLpNorm_le_of_eLpNorm_indicator_le {f : α → ℂ} {S : ℕ → Set α}
    (hSmeas : ∀ n, MeasurableSet (S n)) (hSmono : Monotone S) (hScover : ⋃ n, S n = Set.univ)
    (hf : AEStronglyMeasurable f μ) {C : ℝ≥0∞}
    (hbound : ∀ n, eLpNorm ((S n).indicator f) 2 μ ≤ C) :
    eLpNorm f 2 μ ≤ C := by
  have h2z : (2 : ℝ≥0∞) ≠ 0 := by norm_num
  have h2t : (2 : ℝ≥0∞) ≠ ∞ := by norm_num
  have htoReal : (2 : ℝ≥0∞).toReal = 2 := by norm_num
  set h : α → ℝ≥0∞ := fun a => ‖f a‖ₑ ^ (2 : ℝ) with hh
  have hh_meas : AEMeasurable h μ := hf.enorm.pow_const (2 : ℝ)
  -- The truncated integrand `(S n).indicator h a` equals `‖(S n).indicator f a‖ₑ ^ 2` pointwise,
  -- so its lintegral is `(eLpNorm ((S n).indicator f) 2 μ) ^ 2`.
  have hindic : ∀ n, (∫⁻ a, (S n).indicator h a ∂μ)
      = (eLpNorm ((S n).indicator f) 2 μ) ^ (2 : ℝ) := by
    intro n
    -- First identify the two integrands pointwise: `(S n).indicator h = ‖(S n).indicator f·‖ₑ^2`.
    have hpt : (∫⁻ a, (S n).indicator h a ∂μ)
        = ∫⁻ a, ‖(S n).indicator f a‖ₑ ^ (2 : ℝ) ∂μ := by
      refine lintegral_congr (fun a => ?_)
      by_cases ha : a ∈ S n
      · rw [Set.indicator_of_mem ha, Set.indicator_of_mem ha, hh]
      · rw [Set.indicator_of_notMem ha, Set.indicator_of_notMem ha, enorm_zero,
          ENNReal.zero_rpow_of_pos (by norm_num : (0 : ℝ) < 2)]
    rw [hpt, eLpNorm_eq_lintegral_rpow_enorm_toReal h2z h2t (hf.indicator (hSmeas n)), htoReal]
    rw [← ENNReal.rpow_mul]
    norm_num
  -- Bound each truncation integral by `C ^ 2`.
  have hkey : ∀ n, (∫⁻ a, (S n).indicator h a ∂μ) ≤ C ^ (2 : ℝ) := fun n => by
    rw [hindic n]; exact ENNReal.rpow_le_rpow (hbound n) (by norm_num)
  -- The truncations increase monotonically and converge pointwise to `h`.
  have hmono : ∀ a, Monotone fun n => (S n).indicator h a := fun a m n hmn =>
    Set.indicator_le_indicator_of_subset (hSmono hmn) (fun _ => zero_le) a
  have hsup : ∀ a, ⨆ n, (S n).indicator h a = h a := by
    intro a
    refine le_antisymm (iSup_le fun k => ?_) ?_
    · by_cases hk : a ∈ S k
      · rw [Set.indicator_of_mem hk]
      · rw [Set.indicator_of_notMem hk]; exact zero_le
    · obtain ⟨n, hn⟩ := Set.mem_iUnion.1 (hScover ▸ Set.mem_univ a)
      exact le_iSup_of_le n (by rw [Set.indicator_of_mem hn])
  -- Monotone convergence: `∫⁻ h ≤ C ^ 2`.
  have hI : (∫⁻ a, h a ∂μ) ≤ C ^ (2 : ℝ) := by
    have e1 : (∫⁻ a, h a ∂μ) = ∫⁻ a, ⨆ n, (S n).indicator h a ∂μ :=
      lintegral_congr fun a => (hsup a).symm
    rw [e1, lintegral_iSup' (fun n => hh_meas.indicator (hSmeas n))
      (ae_of_all μ fun a => hmono a)]
    exact iSup_le hkey
  rw [eLpNorm_eq_lintegral_rpow_enorm_toReal h2z h2t hf, htoReal, ← hh]
  calc (∫⁻ a, h a ∂μ) ^ (1 / (2 : ℝ))
      ≤ (C ^ (2 : ℝ)) ^ (1 / (2 : ℝ)) := ENNReal.rpow_le_rpow hI (by norm_num)
    _ = C := by rw [← ENNReal.rpow_mul]; norm_num

/-! ### The analytic core — `D(M_φ†) ⊆ D_{φ̄}` -/

/-- **The analytic crux.** If `g` lies in the domain of the adjoint of `M_φ` — equivalently, the
functional `x ↦ ⟪g, M_φ x⟫` is continuous on `D_φ` — then `φ · g ∈ L²` (so `g ∈ D_φ = D_{φ̄}`).
Proof by the bounded-truncation + monotone-convergence argument (Reed-Simon I, VIII.3).

**Status: proved (landed s633; stale "pending plumbing" line corrected s764).** The argument,
now fully executed below:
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
  -- Step 1: from `g ∈ D(M_φ†)` the functional `x ↦ ⟪g, M_φ x⟫` is continuous on `D_φ`, so it is
  -- bounded: `‖⟪g, M_φ x⟫‖ ≤ C‖x‖` for some `C > 0` (a continuous linear functional is bounded).
  rw [LinearPMap.mem_adjoint_domain_iff] at hg
  obtain ⟨C, hC0, hCbound⟩ := SemilinearMapClass.bound_of_continuous
    ((innerₛₗ ℂ (g : Lp ℂ 2 μ)).comp (unbdMulOp (μ := μ) φ).toFun) hg
  set f : α → ℂ := fun a => φ a * (g : α → ℂ) a with hf
  -- The increasing measurable cover `S n = {‖φ‖ ≤ n}` of `α`.
  set S : ℕ → Set α := fun n => {a | ‖φ a‖ ≤ (n : ℝ)} with hSdef
  have hSmeas : ∀ n, MeasurableSet (S n) := fun n => measurableSet_normLe hφ (n : ℝ)
  have hSmono : Monotone S := by
    intro m n hmn a ha
    simp only [hSdef, Set.mem_setOf_eq] at ha ⊢
    exact le_trans ha (by exact_mod_cast hmn)
  have hScover : ⋃ n, S n = Set.univ := by
    rw [Set.eq_univ_iff_forall]
    intro a
    obtain ⟨n, hn⟩ := exists_nat_ge ‖φ a‖
    exact Set.mem_iUnion.2 ⟨n, hn⟩
  have hfmeas : AEStronglyMeasurable f μ :=
    hφ.aestronglyMeasurable.mul (Lp.aestronglyMeasurable g)
  -- Step 2: the per-truncation eLpNorm bound `eLpNorm (1_{S n}·(φ·g)) 2 μ ≤ ENNReal.ofReal C`.
  have hbound : ∀ n, eLpNorm ((S n).indicator f) 2 μ ≤ ENNReal.ofReal C := by
    intro n
    have hSnmeas : MeasurableSet (S n) := hSmeas n
    -- The truncation `ψ = 1_{S n}·(φ̄·g)`, square-integrable since dominated by `n·|g|`.
    set ψ : α → ℂ := (S n).indicator (fun a => (starRingEnd ℂ) (φ a) * (g : α → ℂ) a) with hψ
    have hgmem : MemLp (fun a => (g : α → ℂ) a) 2 μ := Lp.memLp g
    have hψmeas : AEStronglyMeasurable ψ μ :=
      (AEStronglyMeasurable.indicator
        (((Complex.continuous_conj.measurable.comp hφ).aestronglyMeasurable).mul
          (Lp.aestronglyMeasurable g)) hSnmeas)
    have hψmem : MemLp ψ 2 μ := by
      refine MemLp.of_le_mul (c := (n : ℝ)) hgmem hψmeas ?_
      filter_upwards with a
      by_cases ha : a ∈ S n
      · rw [hψ, Set.indicator_of_mem ha, norm_mul, Complex.norm_conj]
        exact mul_le_mul_of_nonneg_right ha (norm_nonneg _)
      · rw [hψ, Set.indicator_of_notMem ha, norm_zero]; positivity
    -- Its `L²` class `x_n`.
    set xn : Lp ℂ 2 μ := hψmem.toLp ψ with hxn
    have hxn_coe : (xn : α → ℂ) =ᵐ[μ] ψ := hψmem.coeFn_toLp
    have hn_le : (n : ℝ) ≤ (n : ℝ) ^ 2 := by
      rcases Nat.eq_zero_or_pos n with h0 | h1
      · simp [h0]
      · have h1' : (1 : ℝ) ≤ (n : ℝ) := by exact_mod_cast h1
        nlinarith [h1']
    -- `x_n ∈ D_φ`: `‖φ·x_n‖ ≤ n²‖x_n‖` (on `S n`, `‖φ‖ ≤ n ≤ n²`; off it `x_n` vanishes).
    have hxn_dom : xn ∈ unbdMulDomain (μ := μ) φ := by
      refine mem_unbdMulDomain_of_ae_le_mul (C := (n : ℝ) ^ 2) hφ xn ?_
      filter_upwards [hxn_coe] with a hca
      rw [hca]
      by_cases ha : a ∈ S n
      · rw [hψ, Set.indicator_of_mem ha, norm_mul, norm_mul, Complex.norm_conj]
        exact mul_le_mul_of_nonneg_right (le_trans ha hn_le) (by positivity)
      · rw [hψ, Set.indicator_of_notMem ha, mul_zero, norm_zero, mul_zero]
    -- The key identity: `⟪g, M_φ x_n⟫ = ⟪x_n, x_n⟫` (a.e. `conj(g)·φ·x_n = conj(x_n)·x_n`).
    have hinner : ⟪(g : Lp ℂ 2 μ), ((unbdMulOp (μ := μ) φ) ⟨xn, hxn_dom⟩ : Lp ℂ 2 μ)⟫_ℂ
        = ⟪xn, xn⟫_ℂ := by
      rw [L2.inner_def, L2.inner_def]
      refine integral_congr_ae ?_
      filter_upwards [unbdMulOp_coeFn (φ := φ) ⟨xn, hxn_dom⟩, hxn_coe] with a hax hca
      simp only [RCLike.inner_apply']
      rw [hax, hca, hψ]
      by_cases ha : a ∈ S n
      · rw [Set.indicator_of_mem ha, map_mul, Complex.conj_conj]; ring
      · rw [Set.indicator_of_notMem ha]; simp
    -- The bound at `x_n`: `((innerₛₗ g).comp M_φ.toFun) x_n = ⟪g, M_φ x_n⟫`.
    have hfun : ((innerₛₗ ℂ (g : Lp ℂ 2 μ)).comp (unbdMulOp (μ := μ) φ).toFun) ⟨xn, hxn_dom⟩
        = ⟪(g : Lp ℂ 2 μ), ((unbdMulOp (μ := μ) φ) ⟨xn, hxn_dom⟩ : Lp ℂ 2 μ)⟫_ℂ := by
      simp only [LinearMap.comp_apply, innerₛₗ_apply_apply, LinearPMap.toFun_eq_coe]
    -- `‖x_n‖² = ‖⟪g, M_φ x_n⟫‖ ≤ C‖x_n‖`, so `‖x_n‖ ≤ C`.
    have hnorm_le : ‖xn‖ ≤ C := by
      have hb := hCbound ⟨xn, hxn_dom⟩
      rw [hfun, hinner, inner_self_eq_norm_sq_to_K] at hb
      rw [norm_pow, RCLike.norm_of_nonneg (norm_nonneg xn)] at hb
      rw [Submodule.coe_norm] at hb
      nlinarith [norm_nonneg xn, hC0.le, hb]
    -- `eLpNorm (1_{S n}·(φ·g)) = eLpNorm x_n` (equal a.e. norms: `|φ·g| = |φ̄·g|`).
    have heLp_eq : eLpNorm ((S n).indicator f) 2 μ = eLpNorm xn 2 μ := by
      refine eLpNorm_congr_enorm_ae (hfmeas.indicator (hSmeas n)) (Lp.aestronglyMeasurable xn) ?_
      filter_upwards [hxn_coe] with a hca
      rw [hca, hf, hψ]
      by_cases ha : a ∈ S n
      · rw [Set.indicator_of_mem ha, Set.indicator_of_mem ha,
          enorm_mul, enorm_mul, RCLike.enorm_conj]
      · rw [Set.indicator_of_notMem ha, Set.indicator_of_notMem ha]
    have hxn_lt_top : eLpNorm xn 2 μ ≠ ∞ := (Lp.memLp xn).eLpNorm_lt_top.ne
    rw [heLp_eq, ENNReal.le_ofReal_iff_toReal_le hxn_lt_top hC0.le, ← Lp.norm_def]
    exact hnorm_le
  -- Step 3: monotone convergence (`eLpNorm_le_of_eLpNorm_indicator_le`) gives `φ·g ∈ L²`.
  exact lt_of_le_of_lt
    (eLpNorm_le_of_eLpNorm_indicator_le hSmeas hSmono hScover hfmeas hbound)
    ENNReal.ofReal_lt_top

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
-- Sorry regression guards (s633): self-adjointness of the maximal multiplication operator is now
-- FULLY sorry-free. The two analytic lemmas (the monotone-convergence helper
-- `eLpNorm_le_of_eLpNorm_indicator_le` and the bound-extraction crux
-- `memLp_smul_of_mem_adjoint_domain`) are closed, so the downstream `adjoint_le_conj`,
-- `adjoint_eq_conj`, and `isSelfAdjoint` are now unconditional. All axiom-clean
-- (`[propext, Classical.choice, Quot.sound]`).
namespace PhysProof
assert_no_sorry UnboundedOperator.eLpNorm_le_of_eLpNorm_indicator_le
assert_no_sorry UnboundedOperator.memLp_smul_of_mem_adjoint_domain
assert_no_sorry UnboundedOperator.unbdMulOp_adjoint_le_conj
assert_no_sorry UnboundedOperator.unbdMulOp_adjoint_eq_conj
assert_no_sorry UnboundedOperator.unbdMulOp_isSelfAdjoint
assert_no_sorry UnboundedOperator.unbdMulOp_congr
assert_no_sorry UnboundedOperator.unbdMulOp_conj_eq_self
end PhysProof
-- ============================================================
