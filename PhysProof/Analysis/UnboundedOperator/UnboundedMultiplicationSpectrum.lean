/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# Spectrum of the maximal multiplication operator: `σ(M_φ) = essRange φ` (s635)

The capstone of charter Layer 1's spectral programme over an *unbounded* symbol. The previous
chapters built the maximal multiplication operator `M_φ` as a densely-defined `LinearPMap`
(`UnboundedMultiplicationOnL2.lean`), proved it symmetric, characterised its adjoint
`M_φ† = M_{φ̄}`, and hence proved it self-adjoint for a real symbol
(`UnboundedMultiplicationSelfAdjoint.lean`). This module computes its **spectrum**.

The spectrum is taken in the in-house unbounded-operator framework
(`PhysProof.UnboundedOperator.spectrum`, defined via the resolvent set in `Spectrum.lean`),
since Mathlib has no spectrum theory for unbounded `LinearPMap`s. The bridge
`UnboundedOperator.ofLinearPMap` (from `Closure.lean`) turns the dense-domain `LinearPMap`
`M_φ` into a `PhysProof.UnboundedOperator (Lp ℂ 2 μ)`; `unbdMulDomain_dense` supplies the
density hypothesis it needs.

The headline `unbdMulUO_spectrum`:

    σ(M_φ) = essRange φ μ          (the essential range of the symbol)

is the *unbounded* counterpart of the bounded `mulL2_spectrum` (in `ContinuousMultiplicationOnL2`),
with the symbol no longer assumed essentially bounded. Two inclusions:

* **Resolvent direction** `σ(M_φ) ⊆ essRange φ` — for `z ∉ essRange φ` there is `δ > 0` with
  `δ ≤ ‖φ x − z‖` a.e.; the resolvent symbol `(φ − z)⁻¹` is a.e. bounded by `δ⁻¹`, so the bounded
  operator `R₀ = mulL2 (φ − z)⁻¹` is a two-sided inverse of `(M_φ − z)` with bounded inverse, hence
  `z ∈ ρ(M_φ)`. The image stays in `D_φ` by the algebraic identity `φ·(φ − z)⁻¹ = 1 + z·(φ − z)⁻¹`
  (a.e. bounded), the key fact distinguishing the *unbounded* resolvent from the bounded one.
  No finiteness assumption.

* **Approximate-eigenvector direction** `essRange φ ⊆ σ(M_φ)` — for `z ∈ essRange φ` and
  any `ε > 0`, the near-level-set `{‖φ − z‖ < ε}` has positive measure; under σ-finiteness it has a
  positive-*finite* measure subset `S`, whose indicator `1_S ∈ D_φ` (the symbol is bounded by
  `‖z‖ + ε` on `S`) is an approximate eigenvector: `‖(M_φ − z) 1_S‖ ≤ ε‖1_S‖`. So `(M_φ − z)` is not
  bounded below, hence has no bounded inverse, hence `z ∈ σ(M_φ)`. There is no exact eigenvector
  under a non-atomic measure (the point spectrum is empty); membership is witnessed by approximate
  eigenvectors, exactly as in the bounded continuum case. Needs `[SigmaFinite μ]`.

Charter Layer 1 — the unbounded-operator spectral theorem (spectrum of the maximal multiplication
operator, Reed-Simon I, VIII.3). No axiom, target no sorry.

## References
* Reed-Simon, *Methods of Modern Mathematical Physics I*, VIII.3 (the maximal multiplication
  operator; its spectrum is the essential range of the symbol).
-/

/- @dashboard
id: unbounded_multiplication_spectrum
label: Unbounded multiplication spectrum: σ(M_φ) = essRange φ (UnboundedMultiplicationSpectrum)
phase: 1
difficulty: hard
blocks:
blockedBy: continuous_multiplication_l2, operator_closure, spectrum, unbounded_multiplication_selfadjoint
desc: Bridges the maximal multiplication operator into the in-house UnboundedOperator framework (unbdMulUO, via ofLinearPMap) and proves its spectrum equals the essential range of the symbol — σ(M_φ) = essRange φ μ — over a possibly UNBOUNDED symbol, with [SigmaFinite μ] required for the essRange-into-spectrum inclusion only.
relevance: The capstone of the charter Layer 1 multiplication chapter (s635): the resolvent direction inverts M_φ − z by the bounded mulL2 of the resolvent symbol, and the approximate-eigenvector direction trims a positive-measure near-level-set to finite measure by σ-finiteness. Also proves M_φ is closed for ANY measurable symbol (unbdMulUO_isClosed_of_measurable, by the classical a.e.-subsequence closed-graph argument) and self-adjoint in the in-house sense for a real symbol (unbdMulUO_isSelfAdjoint), feeding the Spectrum.lean decomposition theorems and the position and momentum operator spectra downstream.
ref: PhysProof/Analysis/UnboundedOperator/Spectrum.lean, PhysProof/Analysis/UnboundedOperator/PositionOperatorSpectrum.lean, PhysProof/Analysis/UnboundedOperator/MassGapToyModel.lean, docs/YANG-MILLS-CONSTRUCTION.md
integrity: 100
findings: 0
contagion: 0
links:
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Ch. VII-VIII | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Spectrum — functional analysis (Wikipedia) | https://en.wikipedia.org/wiki/Spectrum_(functional_analysis) | wiki
  - Self-adjoint operator (Wikipedia) | https://en.wikipedia.org/wiki/Self-adjoint_operator | wiki
---
# The unbounded spectral theorem for multiplication

`unbdMulUO_spectrum`: the spectrum of the maximal multiplication operator, taken
in the in-house unbounded-operator resolvent framework, is exactly the essential
range of its (unbounded) symbol — Reed-Simon I, VIII.3, formalised. Companion
results: closedness for every measurable symbol and in-house self-adjointness
for a real one. Sorry-free and axiom-clean (standard logical axioms only);
all eight declarations are guarded by `assert_no_sorry`.
-/
/- PLAIN
Picture a mixing desk with one volume knob for every point of space, the knob at x set to the value φ(x); the operator simply plays each signal through those knobs. This file proves the machine's set of critical values — its spectrum, the numbers whose subtraction makes the machine impossible to safely invert — is exactly the set of levels the knobs **essentially** reach: a level counts when knobs arbitrarily close to it occupy a region of genuine nonzero size, and freak settings confined to negligible regions are ignored.
confidence: 85
breaks: critical values compresses the resolvent-set definition (no bounded two-sided inverse), and the knob picture hides that some signals fall outside the machine's domain entirely because the knobs are unbounded.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <path d="M10 34 C 22 18, 34 46, 46 30 S 66 22, 70 30" stroke="var(--text2)"/>
  <text x="12" y="14" font-size="7" fill="var(--text3)" stroke="none">values phi actually takes</text>
  <rect x="14" y="50" width="52" height="10" fill="var(--green)" opacity="0.25" stroke="none"/>
  <line x1="14" y1="50" x2="66" y2="50" stroke="var(--green)"/>
  <line x1="14" y1="60" x2="66" y2="60" stroke="var(--green)"/>
  <text x="8" y="72" font-size="7" fill="var(--green)" stroke="none">spectrum = essential range: values</text>
  <text x="8" y="79" font-size="6" fill="var(--green)" stroke="none">with real measure behind them</text></svg>
-/


import PhysProof.Analysis.UnboundedOperator.UnboundedMultiplicationSelfAdjoint
import PhysProof.Analysis.UnboundedOperator.ContinuousMultiplicationOnL2
import PhysProof.Analysis.UnboundedOperator.Closure
import PhysProof.Analysis.UnboundedOperator.Spectrum
import Mathlib.MeasureTheory.Function.ConvergenceInMeasure
import Mathlib.Topology.Sequences

open MeasureTheory
open scoped ENNReal InnerProductSpace

namespace PhysProof

namespace UnboundedOperator

variable {α : Type*} [MeasurableSpace α] {μ : Measure α}

/-! ### The bridge: `M_φ` as a `PhysProof.UnboundedOperator` -/

/-- **`M_φ` as an in-house `UnboundedOperator`.** The maximal multiplication operator `unbdMulOp φ`
(a densely-defined `LinearPMap`) packaged through `ofLinearPMap` into the
`PhysProof.UnboundedOperator (Lp ℂ 2 μ)` framework where the resolvent set and spectrum live.
Density of the domain `D_φ` is `unbdMulDomain_dense`. -/
noncomputable def unbdMulUO {φ : α → ℂ} (hφ : Measurable φ) : UnboundedOperator (Lp ℂ 2 μ) :=
  ofLinearPMap (unbdMulOp φ) (unbdMulDomain_dense hφ)

@[simp] lemma unbdMulUO_domain {φ : α → ℂ} (hφ : Measurable φ) :
    (unbdMulUO (μ := μ) hφ).domain = unbdMulDomain φ := rfl

/-- **The shift `(M_φ − z)` acts a.e. as multiplication by `φ − z`.** The shared unfolding lemma for
both spectral inclusions — the unbounded analogue of `sub_mulL2_coeFn`. -/
lemma unbdMulUO_shiftByScalar_coeFn {φ : α → ℂ} (hφ : Measurable φ) (z : ℂ)
    (g : (unbdMulUO (μ := μ) hφ).domain) :
    ⇑((unbdMulUO (μ := μ) hφ).shiftByScalar z g) =ᵐ[μ]
      fun x => (φ x - z) * ((g : Lp ℂ 2 μ) : α → ℂ) x := by
  -- `shiftByScalar z g = (unbdMulUO hφ).toFun g - z • ↑g = (unbdMulOp φ) g - z • ↑g`
  -- (`ofLinearPMap_toFun` + `LinearPMap.toFun_eq_coe` are definitional here).
  have e : (unbdMulUO (μ := μ) hφ).shiftByScalar z g
      = (unbdMulOp φ) g - z • (g : Lp ℂ 2 μ) := rfl
  rw [e]
  filter_upwards [Lp.coeFn_sub ((unbdMulOp φ) g) (z • (g : Lp ℂ 2 μ)),
    Lp.coeFn_smul z (g : Lp ℂ 2 μ), unbdMulOp_coeFn g] with x h1 h2 h3
  simp only [h1, Pi.sub_apply, h2, Pi.smul_apply, smul_eq_mul, h3]
  ring

/-! ### A σ-finiteness helper -/

/-- **A σ-finite measure is semifinite.** Any measurable set of positive measure contains a
measurable subset of positive *finite* measure. Proof: intersect with the spanning sets; the union
of the intersections is the whole set, so if all were null the set would be null
(`measure_iUnion_null`); the witnessing intersection has finite measure
(`measure_spanningSets_lt_top`). -/
lemma exists_measurableSet_subset_pos_lt_top [SigmaFinite μ] {A : Set α}
    (hA : MeasurableSet A) (hpos : μ A ≠ 0) :
    ∃ S, MeasurableSet S ∧ S ⊆ A ∧ 0 < μ S ∧ μ S < ∞ := by
  -- `A = ⋃ n, A ∩ spanningSets μ n`; by `measure_iUnion_null` some `A ∩ spanningSets μ n`
  -- has nonzero measure; it is `⊆ A`, measurable, and `≤ μ (spanningSets μ n) < ∞`.
  have hne : ∃ n, μ (A ∩ spanningSets μ n) ≠ 0 := by
    by_contra h
    apply hpos
    have hcov : A = ⋃ n, A ∩ spanningSets μ n := by
      rw [← Set.inter_iUnion, iUnion_spanningSets, Set.inter_univ]
    rw [hcov]
    refine measure_iUnion_null (fun n => ?_)
    by_contra hn2
    exact h ⟨n, hn2⟩
  obtain ⟨n, hn⟩ := hne
  refine ⟨A ∩ spanningSets μ n, hA.inter (measurableSet_spanningSets μ n),
    Set.inter_subset_left, pos_iff_ne_zero.mpr hn, ?_⟩
  exact lt_of_le_of_lt (measure_mono Set.inter_subset_right) (measure_spanningSets_lt_top μ n)

/-! ### Inclusion 1 — the resolvent direction `σ(M_φ) ⊆ essRange φ` -/

/-- **`σ(M_φ) ⊆ essRange φ`.** For `z ∉ essRange φ`, an a.e. lower bound `δ ≤ ‖φ − z‖` makes the
resolvent symbol `(φ − z)⁻¹` a.e. bounded by `δ⁻¹`; the bounded operator `R₀ = mulL2 (φ − z)⁻¹` is a
two-sided inverse of `(M_φ − z)` (bijective with bounded inverse), so `z ∈ ρ(M_φ)`, i.e.
`z ∉ σ(M_φ)`. No finiteness assumption. -/
theorem unbdMulUO_spectrum_subset {φ : α → ℂ} (hφ : Measurable φ) :
    (unbdMulUO (μ := μ) hφ).spectrum ⊆ essRange φ μ := by
  intro z hz
  by_contra hznot
  apply hz
  -- Goal: `z ∈ resolventSet`. An a.e. lower bound on `‖φ − z‖`.
  obtain ⟨δ, hδ0, hδle⟩ := exists_ae_le_of_notMem_essRange hznot
  have hne : ∀ᵐ x ∂μ, φ x - z ≠ 0 := by
    filter_upwards [hδle] with x hx h
    rw [h, norm_zero] at hx; linarith
  have hρmeas : Measurable (fun x => (φ x - z)⁻¹) := (hφ.sub measurable_const).inv
  have hρbound : ∀ᵐ x ∂μ, ‖(φ x - z)⁻¹‖ ≤ δ⁻¹ := by
    filter_upwards [hδle] with x hx
    rw [norm_inv, ← one_div, ← one_div]
    exact one_div_le_one_div_of_le hδ0 hx
  have hρ0 : (0 : ℝ) ≤ δ⁻¹ := by positivity
  -- The bounded resolvent operator `R₀ = mulL2 (φ − z)⁻¹`.
  set R₀ : Lp ℂ 2 μ →L[ℂ] Lp ℂ 2 μ := mulL2 hρmeas hρbound hρ0 with hR₀
  have hR₀coe : ∀ y : Lp ℂ 2 μ,
      (R₀ y : α → ℂ) =ᵐ[μ] fun x => (φ x - z)⁻¹ * (y : α → ℂ) x :=
    fun y => mulL2_coeFn hρmeas hρbound hρ0 y
  -- `R₀ y ∈ D_φ`: `φ·(R₀ y) =ᵐ (1 + z·(φ−z)⁻¹)·y`, a.e. bounded by `1 + ‖z‖·δ⁻¹`.
  have hmem : ∀ y : Lp ℂ 2 μ, R₀ y ∈ unbdMulDomain (μ := μ) φ := by
    intro y
    rw [mem_unbdMulDomain]
    have hbound : MemLp (fun x => (1 + z * (φ x - z)⁻¹) * (y : α → ℂ) x) 2 μ := by
      refine MemLp.of_le_mul (c := 1 + ‖z‖ * δ⁻¹) (Lp.memLp y)
        (((measurable_const.add (measurable_const.mul hρmeas)).aestronglyMeasurable).mul
          (Lp.aestronglyMeasurable y)) ?_
      filter_upwards [hρbound] with x hx
      rw [norm_mul]
      refine mul_le_mul_of_nonneg_right ?_ (norm_nonneg _)
      calc ‖1 + z * (φ x - z)⁻¹‖
          ≤ ‖(1 : ℂ)‖ + ‖z * (φ x - z)⁻¹‖ := norm_add_le _ _
        _ = 1 + ‖z‖ * ‖(φ x - z)⁻¹‖ := by rw [norm_one, norm_mul]
        _ ≤ 1 + ‖z‖ * δ⁻¹ := by
            have := mul_le_mul_of_nonneg_left hx (norm_nonneg z); linarith
    refine (memLp_congr_ae ?_).mpr hbound
    filter_upwards [hR₀coe y, hne] with x hcx hnx
    rw [hcx]
    field_simp
    ring
  -- `(M_φ − z) (R₀ y) = y` (the inverse property).
  have hpre : ∀ y : Lp ℂ 2 μ,
      (unbdMulUO (μ := μ) hφ).shiftByScalar z ⟨R₀ y, hmem y⟩ = y := by
    intro y
    apply Lp.ext
    filter_upwards [unbdMulUO_shiftByScalar_coeFn hφ z ⟨R₀ y, hmem y⟩, hR₀coe y, hne]
      with x hsx hrx hnx
    rw [hsx]
    change (φ x - z) * (R₀ y : α → ℂ) x = (y : α → ℂ) x
    rw [hrx]
    field_simp
  -- Assemble: bijective (injective + surjective) with bounded inverse `R₀`.
  refine ⟨⟨?_, fun y => ⟨⟨R₀ y, hmem y⟩, hpre y⟩⟩, R₀, fun y => ⟨⟨R₀ y, hmem y⟩, hpre y, rfl⟩⟩
  -- injective
  rw [injective_iff_map_eq_zero]
  intro g hg
  have hg0 : (g : Lp ℂ 2 μ) = 0 := by
    rw [Lp.eq_zero_iff_ae_eq_zero]
    have h1 := unbdMulUO_shiftByScalar_coeFn hφ z g
    rw [hg] at h1
    filter_upwards [h1, Lp.coeFn_zero ℂ 2 μ, hne] with x hx h0 hnx
    rw [h0] at hx
    rcases mul_eq_zero.mp hx.symm with h | h
    · exact absurd h hnx
    · simpa using h
  exact Subtype.ext hg0

/-! ### Inclusion 2 — the approximate-eigenvector direction `essRange φ ⊆ σ(M_φ)` -/

/-- **`essRange φ ⊆ σ(M_φ)`.** For `z ∈ essRange φ` and any `ε > 0`, the near-level-set
`{‖φ − z‖ < ε}` has positive measure; σ-finiteness trims it to `S` with `0 < μ S < ∞`. The indicator
`1_S` lies in `D_φ` (symbol `≤ ‖z‖ + ε` on `S`) and is an approximate eigenvector
`‖(M_φ − z) 1_S‖ ≤ ε‖1_S‖`. So `(M_φ − z)` is not bounded below, has no bounded inverse, and
`z ∈ σ(M_φ)`. Needs `[SigmaFinite μ]`. -/
theorem unbdMulUO_essRange_subset_spectrum [SigmaFinite μ] {φ : α → ℂ} (hφ : Measurable φ) :
    essRange φ μ ⊆ (unbdMulUO (μ := μ) hφ).spectrum := by
  intro z hz
  -- Suppose `z ∈ resolventSet` and derive a contradiction.
  simp only [UnboundedOperator.spectrum, Set.mem_compl_iff]
  intro hres
  obtain ⟨hbij, R, hRspec⟩ := hres
  -- From the bounded inverse, `(M_φ − z)` is bounded below: `‖↑g‖ ≤ ‖R‖·‖shift g‖`.
  have hRg : ∀ g : (unbdMulUO (μ := μ) hφ).domain,
      (g : Lp ℂ 2 μ) = R ((unbdMulUO (μ := μ) hφ).shiftByScalar z g) := by
    intro g
    obtain ⟨x', hx'eq, hRx'⟩ := hRspec ((unbdMulUO (μ := μ) hφ).shiftByScalar z g)
    have hxg : x' = g := hbij.injective hx'eq
    rw [hRx', hxg]
  have hbnd : ∀ g : (unbdMulUO (μ := μ) hφ).domain,
      ‖(g : Lp ℂ 2 μ)‖ ≤ ‖R‖ * ‖(unbdMulUO (μ := μ) hφ).shiftByScalar z g‖ := by
    intro g
    calc ‖(g : Lp ℂ 2 μ)‖
        = ‖R ((unbdMulUO (μ := μ) hφ).shiftByScalar z g)‖ := by rw [← hRg g]
      _ ≤ ‖R‖ * ‖(unbdMulUO (μ := μ) hφ).shiftByScalar z g‖ := R.le_opNorm _
  -- The contradiction radius `ε` with `‖R‖·ε < 1`.
  set ε : ℝ := 1 / (‖R‖ + 1) with hεdef
  have hε0 : 0 < ε := by positivity
  have hRε : ‖R‖ * ε < 1 := by
    rw [hεdef, mul_one_div, div_lt_one (by positivity)]; linarith [norm_nonneg R]
  -- A positive-finite-measure near-level-set `S ⊆ {dist (φ ·) z < ε}`.
  have hSne : μ {x | dist (φ x) z < ε} ≠ 0 := hz ε hε0
  have hSmeas0 : MeasurableSet {x | dist (φ x) z < ε} :=
    measurableSet_lt (hφ.dist measurable_const) measurable_const
  obtain ⟨S, hSmeas, hSsub, hSpos, hSlt⟩ :=
    exists_measurableSet_subset_pos_lt_top hSmeas0 hSne
  -- The normalised indicator `ψ = 1_S` — an approximate eigenvector in `D_φ`.
  set ψ : Lp ℂ 2 μ := indicatorConstLp 2 hSmeas hSlt.ne (1 : ℂ) with hψdef
  have hψcoe : (ψ : α → ℂ) =ᵐ[μ] S.indicator (fun _ => (1 : ℂ)) := indicatorConstLp_coeFn
  have hμSpos : 0 < μ.real S := by
    rw [measureReal_def]; exact ENNReal.toReal_pos hSpos.ne' hSlt.ne
  have hψpos : 0 < ‖ψ‖ := by
    rw [hψdef, norm_indicatorConstLp (by norm_num) (by norm_num), norm_one, one_mul]
    exact Real.rpow_pos_of_pos hμSpos _
  have hψdom : ψ ∈ unbdMulDomain (μ := μ) φ := by
    refine mem_unbdMulDomain_of_ae_le_mul (C := ‖z‖ + ε) hφ ψ ?_
    filter_upwards [hψcoe] with x hx
    rw [hx]
    by_cases hxS : x ∈ S
    · rw [Set.indicator_of_mem hxS, norm_mul, norm_one, mul_one, mul_one]
      have hxA : ‖φ x - z‖ < ε := by rw [← dist_eq_norm]; exact hSsub hxS
      calc ‖φ x‖ = ‖(φ x - z) + z‖ := by rw [sub_add_cancel]
        _ ≤ ‖φ x - z‖ + ‖z‖ := norm_add_le _ _
        _ ≤ ‖z‖ + ε := by linarith
    · rw [Set.indicator_of_notMem hxS]; simp
  -- `‖(M_φ − z) ψ‖ ≤ ε‖ψ‖`.
  have hshiftbnd : ‖(unbdMulUO (μ := μ) hφ).shiftByScalar z ⟨ψ, hψdom⟩‖ ≤ ε * ‖ψ‖ := by
    have hae : ∀ᵐ x ∂μ,
        ‖(⇑((unbdMulUO (μ := μ) hφ).shiftByScalar z ⟨ψ, hψdom⟩)) x‖ ≤ ε * ‖(ψ : α → ℂ) x‖ := by
      filter_upwards [unbdMulUO_shiftByScalar_coeFn hφ z ⟨ψ, hψdom⟩, hψcoe] with x hsx hψx
      rw [hsx, hψx]
      by_cases hxS : x ∈ S
      · rw [Set.indicator_of_mem hxS, norm_mul, norm_one, mul_one, mul_one]
        have hxA : ‖φ x - z‖ < ε := by rw [← dist_eq_norm]; exact hSsub hxS
        linarith
      · rw [Set.indicator_of_notMem hxS]; simp
    rw [Lp.norm_def, Lp.norm_def]
    refine le_trans (ENNReal.toReal_mono ?_ (eLpNorm_le_mul_eLpNorm_of_ae_le_mul (Lp.aestronglyMeasurable _) hae 2)) ?_
    · exact ENNReal.mul_ne_top ENNReal.ofReal_ne_top (Lp.memLp ψ).eLpNorm_ne_top
    · rw [ENNReal.toReal_mul, ENNReal.toReal_ofReal hε0.le]
  -- `0 < ‖ψ‖ ≤ ‖R‖·‖shift ψ‖ ≤ ‖R‖·ε·‖ψ‖ < ‖ψ‖`.
  have hcontra : ‖(ψ : Lp ℂ 2 μ)‖ < ‖(ψ : Lp ℂ 2 μ)‖ :=
    calc ‖(ψ : Lp ℂ 2 μ)‖
        ≤ ‖R‖ * ‖(unbdMulUO (μ := μ) hφ).shiftByScalar z ⟨ψ, hψdom⟩‖ := hbnd ⟨ψ, hψdom⟩
      _ ≤ ‖R‖ * (ε * ‖ψ‖) := mul_le_mul_of_nonneg_left hshiftbnd (norm_nonneg R)
      _ = ‖R‖ * ε * ‖ψ‖ := by ring
      _ < 1 * ‖ψ‖ := mul_lt_mul_of_pos_right hRε hψpos
      _ = ‖ψ‖ := one_mul _
  exact absurd hcontra (lt_irrefl _)

/-! ### The capstone -/

/-- **The spectrum of the maximal multiplication operator is the essential range of its symbol** —
`σ(M_φ) = essRange φ μ`, over an *unbounded* symbol. The capstone of charter Layer 1's spectral
programme: the `LinearPMap` `M_φ`, bridged into the in-house unbounded-operator spectrum framework,
has spectrum exactly the essential range of `φ`. The unbounded counterpart of the bounded
`mulL2_spectrum`; Reed-Simon I, VIII.3. -/
theorem unbdMulUO_spectrum [SigmaFinite μ] {φ : α → ℂ} (hφ : Measurable φ) :
    (unbdMulUO (μ := μ) hφ).spectrum = essRange φ μ :=
  Set.Subset.antisymm (unbdMulUO_spectrum_subset hφ) (unbdMulUO_essRange_subset_spectrum hφ)

/-! ### Closedness (real symbol) -/

/-- **`M_φ` is a closed operator (real symbol).** For a real-valued symbol `M_φ` is self-adjoint
(`unbdMulOp_isSelfAdjoint`), and every self-adjoint `LinearPMap` has a closed graph
(`IsSelfAdjoint.isClosed`); the in-house `UnboundedOperator.IsClosed` is the same graph-closedness,
transported through `ofLinearPMap_graph`. Closedness is the hypothesis the spectral decomposition
(`spectrum_eq_union`) and the empty-residual-spectrum result need. -/
theorem unbdMulUO_isClosed {φ : α → ℂ} (hφ : Measurable φ)
    (hreal : ∀ᵐ x ∂μ, (starRingEnd ℂ) (φ x) = φ x) :
    (unbdMulUO (μ := μ) hφ).IsClosed := by
  have hcl : (unbdMulOp (μ := μ) φ).IsClosed := (unbdMulOp_isSelfAdjoint hφ hreal).isClosed
  have hd : Dense ((unbdMulOp (μ := μ) φ).domain : Set (Lp ℂ 2 μ)) :=
    unbdMulDomain_dense hφ
  change _root_.IsClosed ((ofLinearPMap (unbdMulOp φ) hd).graph : Set (Lp ℂ 2 μ × Lp ℂ 2 μ))
  rw [ofLinearPMap_graph]
  exact hcl

/-! ### Self-adjointness in the in-house `UnboundedOperator` sense (real symbol) -/

/-- **`M_φ` is self-adjoint in the in-house `PhysProof.UnboundedOperator.IsSelfAdjoint` sense (real
symbol).** The reusable bridge: `unbdMulOp_isSelfAdjoint` proves self-adjointness of the maximal
multiplication operator *as a Mathlib `LinearPMap`* (`M_φ† = M_φ`); the generic
`ofLinearPMap_isSelfAdjoint` (Closure.lean) transports it across the convention gap to the in-house
predicate — domain set-equality between the Riesz-witness `adjointDomain` and Mathlib's
continuity-based `f†.domain`, plus adjoint-action agreement, neither of which is `rfl`. This is the
in-house self-adjointness `σ`-theory wants: it feeds `residualSpectrum_empty_of_isSelfAdjoint`,
`spectrum_real`, and `spectrum_eq_union` (all of `Spectrum.lean`). The canonical unbounded
self-adjoint operator, now packaged where the in-house spectral decomposition can consume it. -/
theorem unbdMulUO_isSelfAdjoint {φ : α → ℂ} (hφ : Measurable φ)
    (hreal : ∀ᵐ x ∂μ, (starRingEnd ℂ) (φ x) = φ x) :
    (unbdMulUO (μ := μ) hφ).IsSelfAdjoint := by
  have h := ofLinearPMap_isSelfAdjoint (f := unbdMulOp (μ := μ) φ)
    (unbdMulDomain_dense hφ) (unbdMulOp_isSelfAdjoint hφ hreal)
  exact h

/-- **`M_φ` is a closed operator for ANY measurable symbol `φ` — no reality hypothesis.**

For a general complex measurable symbol, the maximal multiplication operator `M_φ` is *not*
self-adjoint (only normal: `M_φ† = M_{φ̄}`), so the `unbdMulUO_isClosed` route through
`IsSelfAdjoint.isClosed` is unavailable. Closedness holds regardless, by the classical
closed-graph argument: if `(fₙ, M_φ fₙ) → (f, g)` in `L² × L²`, pass to a common subsequence on
which `fₙ → f` and `M_φ fₙ → g` *almost everywhere* (`L²`-convergence ⇒ convergence in measure ⇒
an a.e.-convergent subsequence); then `φ · fₙ → φ · f` a.e. (multiplication by the fixed value
`φ x` is continuous) while `M_φ fₙ =ᵐ φ · fₙ → g`, so `g =ᵐ φ · f` by uniqueness of limits; hence
`φ · f ∈ L²` (i.e. `f ∈ D_φ`) and `M_φ f = g`. This is Reed-Simon I, VIII.3: the maximal
multiplication operator is closed for *every* measurable symbol. It strengthens
`unbdMulUO_isClosed` (which assumed `φ` real and routed through self-adjointness): the
real-symbol closedness also follows from this theorem, the reality hypothesis dropped. -/
theorem unbdMulUO_isClosed_of_measurable {φ : α → ℂ} (hφ : Measurable φ) :
    (unbdMulUO (μ := μ) hφ).IsClosed := by
  have hd : Dense ((unbdMulOp (μ := μ) φ).domain : Set (Lp ℂ 2 μ)) :=
    unbdMulDomain_dense hφ
  change _root_.IsClosed ((ofLinearPMap (unbdMulOp φ) hd).graph : Set (Lp ℂ 2 μ × Lp ℂ 2 μ))
  rw [ofLinearPMap_graph]
  apply IsSeqClosed.isClosed
  intro p q hmem hpq
  -- componentwise `L²` limits
  have hfL : Filter.Tendsto (fun n => (p n).1) Filter.atTop (nhds q.1) :=
    (continuous_fst.tendsto q).comp hpq
  have hgL : Filter.Tendsto (fun n => (p n).2) Filter.atTop (nhds q.2) :=
    (continuous_snd.tendsto q).comp hpq
  -- each graph point gives `(p n).2 =ᵐ φ · (p n).1`
  have hrel : ∀ n, (⇑((p n).2) : α → ℂ) =ᵐ[μ] (fun x => φ x * ((p n).1 : α → ℂ) x) := by
    intro n
    obtain ⟨y, hy1, hy2⟩ := (LinearPMap.mem_graph_iff _).1 (hmem n)
    rw [← hy2, ← hy1]
    exact unbdMulOp_coeFn y
  -- an a.e.-convergent subsequence for `f`
  have hfm := MeasureTheory.tendstoInMeasure_of_tendsto_Lp hfL
  obtain ⟨a, ha_mono, ha_ae⟩ := hfm.exists_seq_tendsto_ae
  -- a further a.e.-convergent subsequence for `g`, taken along `a`
  have hgL_a : Filter.Tendsto (fun k => (p (a k)).2) Filter.atTop (nhds q.2) :=
    hgL.comp ha_mono.tendsto_atTop
  have hgm := MeasureTheory.tendstoInMeasure_of_tendsto_Lp hgL_a
  obtain ⟨b, hb_mono, hb_ae⟩ := hgm.exists_seq_tendsto_ae
  -- the common subsequence `c = a ∘ b`, on which both `f` and `g` converge a.e.
  set c : ℕ → ℕ := fun k => a (b k) with hc
  have hf_ae : ∀ᵐ x ∂μ, Filter.Tendsto (fun k => (⇑((p (c k)).1) : α → ℂ) x) Filter.atTop
      (nhds ((⇑q.1 : α → ℂ) x)) := by
    filter_upwards [ha_ae] with x hx
    exact hx.comp hb_mono.tendsto_atTop
  have hg_ae : ∀ᵐ x ∂μ, Filter.Tendsto (fun k => (⇑((p (c k)).2) : α → ℂ) x) Filter.atTop
      (nhds ((⇑q.2 : α → ℂ) x)) := hb_ae
  -- the relation holds simultaneously a.e. along `c`
  have hrel_c : ∀ᵐ x ∂μ, ∀ k,
      (⇑((p (c k)).2) : α → ℂ) x = φ x * (⇑((p (c k)).1) : α → ℂ) x := by
    rw [MeasureTheory.ae_all_iff]; intro k; exact hrel (c k)
  -- conclude `g =ᵐ φ · f` by uniqueness of limits at each good point
  have hgf : (⇑q.2 : α → ℂ) =ᵐ[μ] (fun x => φ x * (⇑q.1 : α → ℂ) x) := by
    filter_upwards [hf_ae, hg_ae, hrel_c] with x hxf hxg hxrel
    have hmul : Filter.Tendsto (fun k => φ x * (⇑((p (c k)).1) : α → ℂ) x) Filter.atTop
        (nhds (φ x * (⇑q.1 : α → ℂ) x)) := hxf.const_mul (φ x)
    have hxg' : Filter.Tendsto (fun k => φ x * (⇑((p (c k)).1) : α → ℂ) x) Filter.atTop
        (nhds ((⇑q.2 : α → ℂ) x)) := hxg.congr (fun k => hxrel k)
    exact tendsto_nhds_unique hxg' hmul
  -- `f ∈ D_φ` and `M_φ f = g`, i.e. `q` is in the graph
  have hmemf : q.1 ∈ unbdMulDomain (μ := μ) φ := by
    rw [mem_unbdMulDomain]
    exact (MeasureTheory.memLp_congr_ae hgf).1 (Lp.memLp q.2)
  exact (LinearPMap.mem_graph_iff _).2
    ⟨⟨q.1, hmemf⟩, rfl, Lp.ext ((unbdMulOp_coeFn ⟨q.1, hmemf⟩).trans hgf.symm)⟩

#check @unbdMulUO_isClosed_of_measurable
#check @unbdMulUO_isSelfAdjoint
#check @unbdMulUO
#check @unbdMulUO_shiftByScalar_coeFn
#check @exists_measurableSet_subset_pos_lt_top
#check @unbdMulUO_spectrum_subset
#check @unbdMulUO_essRange_subset_spectrum
#check @unbdMulUO_spectrum
#check @unbdMulUO_isClosed

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards (s635): the unbounded spectral theorem `σ(M_φ) = essRange φ` is FULLY
-- sorry-free. Both inclusions (the resolvent direction `unbdMulUO_spectrum_subset` and the
-- approximate-eigenvector direction `unbdMulUO_essRange_subset_spectrum`), the shared unfolding
-- `unbdMulUO_shiftByScalar_coeFn`, and the σ-finiteness helper are closed, so the assembled
-- `unbdMulUO_spectrum` is unconditional. Axiom-clean (`[propext, Classical.choice, Quot.sound]`,
-- verified by `#print axioms`).
namespace PhysProof
assert_no_sorry UnboundedOperator.unbdMulUO_shiftByScalar_coeFn
assert_no_sorry UnboundedOperator.exists_measurableSet_subset_pos_lt_top
assert_no_sorry UnboundedOperator.unbdMulUO_spectrum_subset
assert_no_sorry UnboundedOperator.unbdMulUO_essRange_subset_spectrum
assert_no_sorry UnboundedOperator.unbdMulUO_spectrum
assert_no_sorry UnboundedOperator.unbdMulUO_isClosed
assert_no_sorry UnboundedOperator.unbdMulUO_isClosed_of_measurable
assert_no_sorry UnboundedOperator.unbdMulUO_isSelfAdjoint
end PhysProof
-- ============================================================
