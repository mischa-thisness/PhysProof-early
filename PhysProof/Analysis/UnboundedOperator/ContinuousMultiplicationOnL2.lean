/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# The continuous-symbol multiplication operator on `L²(μ)` (s612)

The s588→s607 arc built the *discrete* diagonal operator: multiplication of an
`ℓ²(ι, ℂ)` vector by a bounded scalar sequence (`mulLp` in
`BoundedMultiplication.lean`), with spectrum `closure (Set.range c)` — the
*essential range under counting measure*, where every index carries positive
mass so the essential range collapses to the topological closure of the range
(`DiagonalSpectrumOnHilbertBasis.lean`, s606).

This module builds the **continuum sibling**: for a measure `μ` and an
essentially-bounded symbol `φ : α → ℂ`, the multiplication operator

    (mulL2 φ ψ) x = φ x * ψ x                       (‖φ x‖ ≤ M  a.e.)

on `L²(μ) = MeasureTheory.Lp ℂ 2 μ` is a `ContinuousLinearMap` of operator
norm `≤ M`, and its spectrum is the **essential range** of the symbol,

    σ(mulL2 φ) = essRange φ μ.

For a *non-atomic* measure this is a genuine **continuum**: a real continuous
symbol on an interval has `essRange = φ([a,b])`, a closed interval, and the
point spectrum is empty (no eigenvectors — level sets are null). Choosing `φ`
valued a.e. in `{0} ∪ [Δ, ∞)` gives `σ = {0} ∪ [Δ, M]` — the literal
`{0} ∪ [Δ, ∞)` mass-gap *band* that the discrete diagonal operator, whose
spectrum is a discrete set plus limit points, structurally cannot reach.

## The open question this resolves (carried s606→s609)

*Does the `essRange = closure (Set.range)` identity that collapses cleanly under
counting measure survive the move to Lebesgue / non-atomic measure?* **No, in
general — and the correct invariant is the essential range.** Under counting
measure every singleton has positive mass, so `essRange φ = closure (range c)`
exactly (and `mulLp` could use a *per-index* `infDist` and an *exact*
eigenvector `lp.single`). Under a non-atomic measure a value attained on a null
set is invisible, so `essRange φ` (the support of the pushforward `φ_*μ`) can be
strictly smaller than `closure (range φ)`. The spectrum tracks `essRange`. The
proof technique sharpens accordingly: the per-index `infDist` becomes an
**a.e. lower bound** (the resolvent direction), and the exact eigenvector
becomes an **approximate eigenvector** — a normalised indicator of a
positive-measure near-level-set (the symbol-in-spectrum direction).

Charter Layer 1 (the unbounded-operator spectral theorem — bounded multiplication
layer, continuum spectrum). No axiom, target no sorry.

## References
* Reed-Simon, *Methods of Modern Mathematical Physics I*, VII.3 (multiplication
  operators: `‖M_f‖ = ‖f‖_∞`, `σ(M_f) = essRange f`).
* Conway, *A Course in Functional Analysis*, IX.2 (the multiplication operator as
  the model self-adjoint operator with absolutely continuous spectrum).
-/

/- @dashboard
id: continuous_multiplication_l2
label: Continuum multiplication spectrum (ContinuousMultiplicationOnL2)
phase: 1
difficulty: medium
blocks:
blockedBy: diagonal_spectrum_hb
desc: Builds the bounded multiplication operator mulL2 (f ↦ φ·f on L²(μ), for a measurable symbol a.e. bounded by M) and proves σ(mulL2 φ) = essRange φ μ — the essential range of the symbol — plus the adjoint pair, real spectrum, sharp operator norm ‖M_φ‖ = M, empty point spectrum, and compactness of the spectrum.
relevance: The continuum sibling of the discrete diagonal arc (s588–s607), resolving the s606→s609 open question: under a non-atomic measure the spectral invariant sharpens from closure of the range to the essential range, and exact eigenvectors become approximate ones (normalised indicators of positive-measure near-level-sets). The payoff mulL2_spectral_gap realises the literal {0} ∪ [Δ, M] mass-gap band as a spectrum — a shape the discrete diagonal operator structurally cannot reach. Key theorems: mulL2_spectrum, mulL2_spectral_gap, mulL2_isSelfAdjoint, mulL2_opNorm_eq, mulL2_no_eigenvector.
ref: PhysProof/Analysis/UnboundedOperator/BoundedMultiplication.lean, PhysProof/Analysis/UnboundedOperator/DiagonalSpectrumOnHilbertBasis.lean, PhysProof/Analysis/UnboundedOperator/UnboundedMultiplicationOnL2.lean, docs/YANG-MILLS-CONSTRUCTION.md
integrity: 100
findings: 0
contagion: 0
links:
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Ch. VII | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Spectrum — functional analysis (Wikipedia) | https://en.wikipedia.org/wiki/Spectrum_(functional_analysis) | wiki
  - Spectral gap (Wikipedia) | https://en.wikipedia.org/wiki/Spectral_gap | wiki
---
# The continuum multiplication operator and its spectrum

`mulL2 φ` multiplies an `L²(μ)` function by an a.e.-bounded measurable symbol;
its spectrum is exactly the essential range of the symbol (`mulL2_spectrum`,
stated under `[IsFiniteMeasure μ]` for the approximate-eigenvector inclusion).
The corollary `mulL2_spectral_gap` produces the continuum `{0} ∪ [Δ, M]`
mass-gap band. Sorry-free and axiom-clean; all 21 declarations carry
`assert_no_sorry` guards. Built in s612 on the bounded model; the unbounded
maximal operator follows in `UnboundedMultiplicationOnL2.lean`.
-/
/- PLAIN
Picture a mixing desk with a continuous strip of volume sliders, one for every point of a signal: this file builds the operator that plays any signal through those sliders, scaling each point by its slider setting. It proves the operator's spectrum — the full catalogue of its scaling behaviour — is exactly the **essential range**: the set of slider levels used over some genuinely non-negligible stretch, where a level touched only on an infinitely thin sliver counts for nothing. Setting every slider to either zero or at least Delta leaves a guaranteed silent band in between — the mass-gap shape.
confidence: 75
breaks: slider settings are complex numbers and 'non-negligible stretch' stands in for positive measure; the approximate-eigenvector mechanism behind the spectrum identity has no desk counterpart
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <path d="M8 40 q6 -14 14 0 t14 0 t14 0 t14 0" stroke="var(--text2)"/>
  <path d="M8 30 C 28 18, 52 18, 72 30" stroke="var(--amber)" stroke-dasharray="4 3"/>
  <path d="M8 50 C 28 62, 52 62, 72 50" stroke="var(--amber)" stroke-dasharray="4 3"/>
  <text x="26" y="14" font-size="7" fill="var(--amber)" stroke="none">envelope f(x)</text>
  <text x="8" y="74" font-size="7" fill="var(--text3)" stroke="none">multiply pointwise, stay square-summable</text></svg>
-/


import PhysProof.Analysis.UnboundedOperator.DiagonalSpectrumOnHilbertBasis
import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.MeasureTheory.Function.LpSpace.Indicator
import Mathlib.MeasureTheory.Function.LpSeminorm.Monotonicity
import Mathlib.MeasureTheory.Function.EssSup
import Mathlib.Analysis.Normed.Algebra.Spectrum
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Util.AssertNoSorry

open MeasureTheory
open scoped ENNReal ComplexConjugate

namespace PhysProof

namespace UnboundedOperator

variable {α : Type*} [MeasurableSpace α] {μ : Measure α} {φ : α → ℂ} {M : ℝ}

/-! ### Stage 1–2 — the operator `mulL2` -/

/-- **The pointwise product `φ · f` stays in `L²`.** With `f ∈ L²` and `φ` bounded
by `M` a.e., `‖φ x · f x‖ ≤ M · ‖f x‖` a.e., so `φ · f ∈ L²` by `MemLp.of_le_mul`.
The continuum analogue of `mulLp_memℓp`. -/
lemma mulL2_memLp (hφ : Measurable φ) (hM : ∀ᵐ x ∂μ, ‖φ x‖ ≤ M)
    (f : Lp ℂ 2 μ) : MemLp (fun x => φ x * f x) 2 μ := by
  refine MemLp.of_le_mul (c := M) (Lp.memLp f)
    (hφ.aestronglyMeasurable.mul (Lp.aestronglyMeasurable f)) ?_
  filter_upwards [hM] with x hx
  rw [norm_mul]
  exact mul_le_mul_of_nonneg_right hx (norm_nonneg _)

/-- **Multiplication by a bounded measurable symbol is a bounded operator on `L²(μ)`.**
For `φ : α → ℂ` with `‖φ x‖ ≤ M` a.e., the map `f ↦ φ · f` is a
`ContinuousLinearMap` on `L²(μ)` of operator norm `≤ M`. The continuum sibling of
`mulLp` (s605); built by the same `LinearMap.mkContinuous` recipe, with the discrete
`lp.ext`/`funext` linearity replaced by `MemLp.toLp` a.e.-congruence. -/
noncomputable def mulL2 (hφ : Measurable φ) (hM : ∀ᵐ x ∂μ, ‖φ x‖ ≤ M)
    (hM0 : 0 ≤ M) : Lp ℂ 2 μ →L[ℂ] Lp ℂ 2 μ :=
  LinearMap.mkContinuous
    { toFun := fun f => (mulL2_memLp hφ hM f).toLp (fun x => φ x * f x)
      map_add' := fun f g => by
        rw [← MemLp.toLp_add]
        refine MemLp.toLp_congr _ _ ?_
        filter_upwards [Lp.coeFn_add f g] with x hx
        simp only [Pi.add_apply, hx]
        ring
      map_smul' := fun a f => by
        rw [RingHom.id_apply, ← MemLp.toLp_const_smul]
        refine MemLp.toLp_congr _ _ ?_
        filter_upwards [Lp.coeFn_smul a f] with x hx
        simp only [Pi.smul_apply, hx, smul_eq_mul]
        ring }
    M (by
      intro f
      simp only [LinearMap.coe_mk, AddHom.coe_mk]
      rw [Lp.norm_def, Lp.norm_def,
        eLpNorm_congr_ae (MemLp.coeFn_toLp (mulL2_memLp hφ hM f))]
      have hbound : eLpNorm (fun x => φ x * f x) 2 μ ≤ ENNReal.ofReal M * eLpNorm f 2 μ := by
        refine eLpNorm_le_mul_eLpNorm_of_ae_le_mul
          (mulL2_memLp hφ hM f).aestronglyMeasurable ?_ 2
        filter_upwards [hM] with x hx
        rw [norm_mul]
        exact mul_le_mul_of_nonneg_right hx (norm_nonneg _)
      calc (eLpNorm (fun x => φ x * f x) 2 μ).toReal
          ≤ (ENNReal.ofReal M * eLpNorm f 2 μ).toReal :=
            ENNReal.toReal_mono (by
              exact ENNReal.mul_ne_top ENNReal.ofReal_ne_top (Lp.memLp f).eLpNorm_ne_top) hbound
        _ = M * (eLpNorm f 2 μ).toReal := by
            rw [ENNReal.toReal_mul, ENNReal.toReal_ofReal hM0])

@[simp] lemma mulL2_coeFn (hφ : Measurable φ) (hM : ∀ᵐ x ∂μ, ‖φ x‖ ≤ M)
    (hM0 : 0 ≤ M) (f : Lp ℂ 2 μ) :
    mulL2 hφ hM hM0 f =ᵐ[μ] fun x => φ x * f x :=
  MemLp.coeFn_toLp (mulL2_memLp hφ hM f)

/-- **The operator norm is bounded by the symbol bound** — `‖mulL2 φ‖ ≤ M`.
Direct from the `LinearMap.mkContinuous` packaging (the same bound that witnesses
continuity caps the operator norm). The continuum `mulLp_norm_le`. -/
lemma mulL2_norm_le (hφ : Measurable φ) (hM : ∀ᵐ x ∂μ, ‖φ x‖ ≤ M)
    (hM0 : 0 ≤ M) : ‖mulL2 hφ hM hM0‖ ≤ M :=
  LinearMap.mkContinuous_norm_le _ hM0 _

/-! ### Stage 4 — the essential range -/

/-- **The essential range** of `φ : α → ℂ` w.r.t. `μ`: the values every
neighbourhood of which is approached on a set of positive measure — the support of
the pushforward measure `φ_*μ`. This is the continuum replacement for
`closure (Set.range c)`: under counting measure the two coincide (every value is an
atom carrying positive mass), but under a non-atomic measure a value attained only
on a null set is *not* in the essential range. The spectrum of `mulL2 φ` is exactly
this set. -/
def essRange (φ : α → ℂ) (μ : Measure α) : Set ℂ :=
  {z : ℂ | ∀ ε : ℝ, 0 < ε → μ {x | dist (φ x) z < ε} ≠ 0}

lemma mem_essRange_iff {z : ℂ} :
    z ∈ essRange φ μ ↔ ∀ ε : ℝ, 0 < ε → μ {x | dist (φ x) z < ε} ≠ 0 := Iff.rfl

/-- `z ∉ essRange φ` unpacks to a positive radius whose near-level-set is null,
equivalently an a.e. lower bound `ε ≤ ‖φ x − z‖`. The contrapositive of membership;
the continuum replacement for `infDist z (range c) > 0`. -/
lemma exists_ae_le_of_notMem_essRange {z : ℂ} (hz : z ∉ essRange φ μ) :
    ∃ ε : ℝ, 0 < ε ∧ ∀ᵐ x ∂μ, ε ≤ ‖φ x - z‖ := by
  rw [mem_essRange_iff, not_forall] at hz
  obtain ⟨ε, hε⟩ := hz
  rw [Classical.not_imp, not_not] at hε
  obtain ⟨hε0, hμ⟩ := hε
  refine ⟨ε, hε0, ?_⟩
  rw [ae_iff]
  have hset : {x | ¬ ε ≤ ‖φ x - z‖} = {x | dist (φ x) z < ε} := by
    ext x
    simp only [Set.mem_setOf_eq, not_le, dist_eq_norm]
  rw [hset]
  exact hμ

/-! ### Stage 5 — the spectrum is the essential range

The headline. Two inclusions, mirroring the discrete `mulLp_spectrum` skeleton but with
the *invariant* sharpened from `closure (range c)` to `essRange φ`, and the *technique*
from exact eigenvectors + topological `infDist` to **approximate** eigenvectors + an
**a.e.** lower bound. -/

/-- Two `L²` elements with a.e.-equal representatives are equal. The continuum analogue of
`lp.ext`; here equality is decided a.e., not coordinatewise. -/
private lemma lp2_ext {g₁ g₂ : Lp ℂ 2 μ} (h : ⇑g₁ =ᵐ[μ] ⇑g₂) : g₁ = g₂ := by
  rw [← sub_eq_zero, Lp.eq_zero_iff_ae_eq_zero]
  filter_upwards [Lp.coeFn_sub g₁ g₂, h] with x h1 h2
  simp only [h1, Pi.sub_apply, h2, sub_self, Pi.zero_apply]

/-- **An operator that is not bounded below is not a unit.** If, for every `k > 0`, some
unit vector `ψ` has `‖A ψ‖ < k‖ψ‖`, then `A` cannot be invertible in `N →L[ℂ] N`: a unit
`w` would force `‖ψ‖ ≤ ‖w⁻¹‖·‖A ψ‖`, contradicting the approximate kernel.

This is the **continuum sibling** of `notIsUnit_of_apply_eq_zero` (which needs an *exact*
kernel vector `A x = 0`): for a non-atomic measure the multiplication operator has no
eigenvectors, so the spectrum membership must be witnessed by *approximate* eigenvectors. -/
lemma not_isUnit_of_not_bddBelow {N : Type*} [NormedAddCommGroup N] [NormedSpace ℂ N]
    {A : N →L[ℂ] N} (h : ∀ k : ℝ, 0 < k → ∃ ψ : N, ψ ≠ 0 ∧ ‖A ψ‖ < k * ‖ψ‖) :
    ¬ IsUnit A := by
  rintro ⟨w, rfl⟩
  obtain ⟨ψ, hψ, hbound⟩ :=
    h (1 / (‖((w⁻¹ : (N →L[ℂ] N)ˣ) : N →L[ℂ] N)‖ + 1)) (by positivity)
  set C : ℝ := ‖((w⁻¹ : (N →L[ℂ] N)ˣ) : N →L[ℂ] N)‖ with hCdef
  have hC0 : 0 ≤ C := norm_nonneg _
  have hψpos : 0 < ‖ψ‖ := norm_pos_iff.mpr hψ
  have hkey : ‖ψ‖ ≤ C * ‖((w : (N →L[ℂ] N)ˣ) : N →L[ℂ] N) ψ‖ := by
    have heq : ((w⁻¹ : (N →L[ℂ] N)ˣ) : N →L[ℂ] N)
        (((w : (N →L[ℂ] N)ˣ) : N →L[ℂ] N) ψ) = ψ := by
      rw [← ContinuousLinearMap.mul_apply, ← Units.val_mul, inv_mul_cancel,
        Units.val_one, ContinuousLinearMap.one_apply]
    calc ‖ψ‖ = ‖((w⁻¹ : (N →L[ℂ] N)ˣ) : N →L[ℂ] N)
              (((w : (N →L[ℂ] N)ˣ) : N →L[ℂ] N) ψ)‖ := by rw [heq]
      _ ≤ C * ‖((w : (N →L[ℂ] N)ˣ) : N →L[ℂ] N) ψ‖ := ContinuousLinearMap.le_opNorm _ _
  have hCk : C * (1 / (C + 1)) < 1 := by
    rw [mul_one_div, div_lt_one (by positivity)]; linarith
  have hlt : ‖ψ‖ < ‖ψ‖ :=
    calc ‖ψ‖ ≤ C * ‖((w : (N →L[ℂ] N)ˣ) : N →L[ℂ] N) ψ‖ := hkey
      _ ≤ C * (1 / (C + 1) * ‖ψ‖) := mul_le_mul_of_nonneg_left (le_of_lt hbound) hC0
      _ = C * (1 / (C + 1)) * ‖ψ‖ := by ring
      _ < 1 * ‖ψ‖ := mul_lt_mul_of_pos_right hCk hψpos
      _ = ‖ψ‖ := one_mul _
  exact absurd hlt (lt_irrefl _)

/-- The action of `z·1 − mulL2 φ` on a representative: a.e. it is multiplication by the
symbol `z − φ`. The shared unfolding lemma for both spectral inclusions. -/
lemma sub_mulL2_coeFn (hφ : Measurable φ) (hM : ∀ᵐ x ∂μ, ‖φ x‖ ≤ M) (hM0 : 0 ≤ M)
    (z : ℂ) (g : Lp ℂ 2 μ) :
    ⇑((algebraMap ℂ (Lp ℂ 2 μ →L[ℂ] Lp ℂ 2 μ) z - mulL2 hφ hM hM0) g) =ᵐ[μ]
      fun x => (z - φ x) * g x := by
  have e1 : (algebraMap ℂ (Lp ℂ 2 μ →L[ℂ] Lp ℂ 2 μ) z - mulL2 hφ hM hM0) g
      = z • g - mulL2 hφ hM hM0 g := by
    rw [ContinuousLinearMap.sub_apply, ContinuousLinearMap.algebraMap_apply]
  rw [e1]
  filter_upwards [Lp.coeFn_sub (z • g) (mulL2 hφ hM hM0 g), Lp.coeFn_smul z g,
    mulL2_coeFn hφ hM hM0 g] with x h1 h2 h3
  simp only [h1, Pi.sub_apply, h2, Pi.smul_apply, smul_eq_mul, h3]
  ring

/-- **`σ(mulL2 φ) ⊆ essRange φ`** — the resolvent direction. For `z ∉ essRange φ` there is
`δ > 0` with `δ ≤ ‖φ x − z‖` a.e., so the resolvent symbol `(z − φ)⁻¹` is a.e. bounded by
`δ⁻¹`, and `mulL2 (z − φ)⁻¹` is a two-sided inverse of `z·1 − mulL2 φ`. The a.e. lower bound
is the continuum replacement for the discrete per-index `infDist`; the two-sided-inverse
algebra is the `field_simp` shape of `mulLp_spectrum_subset`. No finiteness assumption. -/
theorem mulL2_spectrum_subset (hφ : Measurable φ) (hM : ∀ᵐ x ∂μ, ‖φ x‖ ≤ M) (hM0 : 0 ≤ M) :
    spectrum ℂ (mulL2 hφ hM hM0) ⊆ essRange φ μ := by
  intro z hz
  by_contra hznot
  obtain ⟨δ, hδ0, hδle⟩ := exists_ae_le_of_notMem_essRange hznot
  have hne : ∀ᵐ x ∂μ, z - φ x ≠ 0 := by
    filter_upwards [hδle] with x hx h
    rw [sub_eq_zero] at h
    rw [← h, sub_self, norm_zero] at hx
    linarith
  have hρmeas : Measurable (fun x => (z - φ x)⁻¹) := (measurable_const.sub hφ).inv
  have hρbound : ∀ᵐ x ∂μ, ‖(z - φ x)⁻¹‖ ≤ δ⁻¹ := by
    filter_upwards [hδle] with x hx
    rw [norm_inv, norm_sub_rev, ← one_div, ← one_div]
    exact one_div_le_one_div_of_le hδ0 hx
  have hρ0 : (0 : ℝ) ≤ δ⁻¹ := by positivity
  refine (spectrum.notMem_iff.mpr ?_) hz
  refine ⟨⟨algebraMap ℂ (Lp ℂ 2 μ →L[ℂ] Lp ℂ 2 μ) z - mulL2 hφ hM hM0,
    mulL2 hρmeas hρbound hρ0, ?_, ?_⟩, rfl⟩
  · apply ContinuousLinearMap.ext; intro f
    rw [ContinuousLinearMap.mul_apply, ContinuousLinearMap.one_apply]
    apply lp2_ext
    filter_upwards [sub_mulL2_coeFn hφ hM hM0 z (mulL2 hρmeas hρbound hρ0 f),
      mulL2_coeFn hρmeas hρbound hρ0 f, hne] with x hx1 hx2 hx3
    rw [hx1, hx2]
    field_simp
  · apply ContinuousLinearMap.ext; intro f
    rw [ContinuousLinearMap.mul_apply, ContinuousLinearMap.one_apply]
    apply lp2_ext
    filter_upwards [mulL2_coeFn hρmeas hρbound hρ0
        ((algebraMap ℂ (Lp ℂ 2 μ →L[ℂ] Lp ℂ 2 μ) z - mulL2 hφ hM hM0) f),
      sub_mulL2_coeFn hφ hM hM0 z f, hne] with x hx1 hx2 hx3
    rw [hx1, hx2]
    field_simp

/-- **`essRange φ ⊆ σ(mulL2 φ)`** — the approximate-eigenvector direction. For `z ∈ essRange φ`
and any `k > 0`, the level set `S = {x | dist (φ x) z < k/2}` has positive (and, by finiteness,
finite) measure; the normalised indicator `1_S` is an approximate eigenvector with
`‖(z·1 − mulL2 φ) 1_S‖ ≤ (k/2)‖1_S‖ < k‖1_S‖`, so `z·1 − mulL2 φ` is not bounded below, hence
not a unit. There is no exact eigenvector — under a non-atomic measure the point spectrum is
empty; the indicator replaces the discrete `lp.single`. -/
theorem mulL2_essRange_subset_spectrum [IsFiniteMeasure μ] (hφ : Measurable φ)
    (hM : ∀ᵐ x ∂μ, ‖φ x‖ ≤ M) (hM0 : 0 ≤ M) :
    essRange φ μ ⊆ spectrum ℂ (mulL2 hφ hM hM0) := by
  intro z hz
  rw [spectrum.mem_iff]
  apply not_isUnit_of_not_bddBelow
  intro k hk
  have hε0 : (0 : ℝ) < k / 2 := by linarith
  have hSmeas : MeasurableSet {x | dist (φ x) z < k / 2} :=
    measurableSet_lt (hφ.dist measurable_const) measurable_const
  have hSne : μ {x | dist (φ x) z < k / 2} ≠ 0 := hz (k / 2) hε0
  have hSlt : μ {x | dist (φ x) z < k / 2} ≠ ∞ := (measure_lt_top μ _).ne
  have hμSpos : 0 < μ.real {x | dist (φ x) z < k / 2} := by
    rw [measureReal_def]; exact ENNReal.toReal_pos hSne hSlt
  set ψ := indicatorConstLp 2 hSmeas hSlt (1 : ℂ) with hψdef
  have hψpos : 0 < ‖ψ‖ := by
    rw [hψdef, norm_indicatorConstLp (by norm_num) (by norm_num), norm_one, one_mul]
    exact Real.rpow_pos_of_pos hμSpos _
  refine ⟨ψ, norm_pos_iff.mp hψpos, ?_⟩
  have hae : ∀ᵐ x ∂μ,
      ‖((algebraMap ℂ (Lp ℂ 2 μ →L[ℂ] Lp ℂ 2 μ) z - mulL2 hφ hM hM0) ψ) x‖
        ≤ (k / 2) * ‖ψ x‖ := by
    filter_upwards [sub_mulL2_coeFn hφ hM hM0 z ψ,
      indicatorConstLp_coeFn_notMem (hs := hSmeas) (hμs := hSlt) (c := (1 : ℂ))]
      with x hx hnotmem
    rw [hx]
    show ‖(z - φ x) * ψ x‖ ≤ (k / 2) * ‖ψ x‖
    by_cases hxS : x ∈ {x | dist (φ x) z < k / 2}
    · rw [norm_mul]
      refine mul_le_mul_of_nonneg_right ?_ (norm_nonneg _)
      have hzφ : ‖z - φ x‖ = dist (φ x) z := by rw [dist_eq_norm, norm_sub_rev]
      rw [hzφ]
      exact le_of_lt hxS
    · have hz0 : ψ x = 0 := hnotmem hxS
      simp [hz0]
  have hbnd : ‖(algebraMap ℂ (Lp ℂ 2 μ →L[ℂ] Lp ℂ 2 μ) z - mulL2 hφ hM hM0) ψ‖
      ≤ (k / 2) * ‖ψ‖ := by
    rw [Lp.norm_def, Lp.norm_def]
    refine le_trans (ENNReal.toReal_mono ?_
      (eLpNorm_le_mul_eLpNorm_of_ae_le_mul (Lp.aestronglyMeasurable _) hae 2)) ?_
    · exact ENNReal.mul_ne_top ENNReal.ofReal_ne_top (Lp.memLp ψ).eLpNorm_ne_top
    · rw [ENNReal.toReal_mul, ENNReal.toReal_ofReal (by positivity)]
  calc ‖(algebraMap ℂ (Lp ℂ 2 μ →L[ℂ] Lp ℂ 2 μ) z - mulL2 hφ hM hM0) ψ‖
      ≤ (k / 2) * ‖ψ‖ := hbnd
    _ < k * ‖ψ‖ := by apply mul_lt_mul_of_pos_right _ hψpos; linarith

/-- **The spectrum of the continuous-symbol multiplication operator is the essential range of
its symbol** — `σ(mulL2 φ) = essRange φ`. The axiom-free continuum spectral theorem: the exact
counterpart of `mulLp_spectrum` (`= closure (range c)`) with the essential range as the correct
invariant. For a non-atomic `μ` this is a genuine continuum (the discrete operator's spectrum is
always a discrete set plus limits). Stated under `[IsFiniteMeasure μ]` — which covers the
mass-gap witness `L²([Δ, M])`. -/
theorem mulL2_spectrum [IsFiniteMeasure μ] (hφ : Measurable φ)
    (hM : ∀ᵐ x ∂μ, ‖φ x‖ ≤ M) (hM0 : 0 ≤ M) :
    spectrum ℂ (mulL2 hφ hM hM0) = essRange φ μ :=
  Set.Subset.antisymm (mulL2_spectrum_subset hφ hM hM0)
    (mulL2_essRange_subset_spectrum hφ hM hM0)

#check @mulL2_spectrum

/-! ### Stage 7 — the mass-gap-shape corollary -/

/-- **Spectral gap from a symbol gap (the headline payoff).** If the essential range of the
symbol avoids the punctured ball `0 < ‖z‖ < Δ` — i.e. `φ` is essentially valued in
`{0} ∪ {‖z‖ ≥ Δ}` — then the spectrum of `mulL2 φ` has a gap of width `Δ` around `0`: every
spectral value is either `0` (the ground state) or at distance `≥ Δ` from it. Choosing a real
symbol whose essential range is `{0} ∪ [Δ, M]` makes the spectrum the literal `{0} ∪ [Δ, M]`
*band* — the continuum `{0} ∪ [Δ, ∞)` mass-gap shape, which the discrete diagonal operator
(`mulLp`, spectrum a discrete set plus limit points) structurally cannot realise as an
interval. -/
theorem mulL2_spectral_gap [IsFiniteMeasure μ] (hφ : Measurable φ)
    (hM : ∀ᵐ x ∂μ, ‖φ x‖ ≤ M) (hM0 : 0 ≤ M) {Δ : ℝ}
    (hgap : ∀ z ∈ essRange φ μ, z = 0 ∨ Δ ≤ ‖z‖) :
    ∀ z ∈ spectrum ℂ (mulL2 hφ hM hM0), z = 0 ∨ Δ ≤ ‖z‖ := by
  rw [mulL2_spectrum hφ hM hM0]
  exact hgap

/-! ### Stage 6 — adjoint, self-adjointness, and real spectrum

The continuum siblings of `DiagonalAdjointOnHilbertBasis.lean` (s607). The Hilbert-space
adjoint of a multiplication operator multiplies by the **conjugate** symbol; a real symbol
gives a self-adjoint operator with real spectrum — the multiplication operator as *the* model
self-adjoint observable (Conway IX.2). The coordinatewise `inner_smul_left/right` collapse of
the discrete `mulLp_adjoint` proof becomes an a.e. collapse under the integral `L2.inner_def`. -/

/-- **The adjoint of `mulL2 φ` multiplies by the conjugate symbol** — `(mulL2 φ)† = mulL2 φ̄`.
Via `eq_adjoint_iff`, both `⟪mulL2 φ̄ f, g⟫` and `⟪f, mulL2 φ g⟫` reduce a.e. to
`φ · conj f · g` under `L2.inner_def`; the continuum analogue of `mulLp_adjoint`, with the
basis `tsum_congr` replaced by an `integral_congr_ae`. -/
theorem mulL2_adjoint (hφ : Measurable φ) (hM : ∀ᵐ x ∂μ, ‖φ x‖ ≤ M) (hM0 : 0 ≤ M) :
    (mulL2 hφ hM hM0).adjoint
      = mulL2 (φ := fun x => (starRingEnd ℂ) (φ x))
          (Complex.continuous_conj.measurable.comp hφ)
          (by filter_upwards [hM] with x hx; rwa [starRingEnd_apply, norm_star]) hM0 := by
  symm
  rw [ContinuousLinearMap.eq_adjoint_iff]
  intro f g
  rw [L2.inner_def, L2.inner_def]
  refine integral_congr_ae ?_
  filter_upwards
    [mulL2_coeFn (φ := fun x => (starRingEnd ℂ) (φ x))
        (Complex.continuous_conj.measurable.comp hφ)
        (by filter_upwards [hM] with x hx; rwa [starRingEnd_apply, norm_star]) hM0 f,
     mulL2_coeFn hφ hM hM0 g] with a h1 h2
  rw [h1, h2]
  simp only [← smul_eq_mul, inner_smul_left, inner_smul_right, starRingEnd_apply, star_star]

/-- **A real-symbol multiplication operator is self-adjoint.** When `star (φ x) = φ x` a.e.
(the symbol is real-valued), `(mulL2 φ)† = mulL2 φ`. Proved directly from `eq_adjoint_iff` and
the a.e. reality, dodging the proof-irrelevance friction of rewriting `mulL2_adjoint`. The
continuum `mulLp_isSelfAdjoint`. -/
theorem mulL2_isSelfAdjoint (hφ : Measurable φ) (hM : ∀ᵐ x ∂μ, ‖φ x‖ ≤ M) (hM0 : 0 ≤ M)
    (hreal : ∀ᵐ x ∂μ, star (φ x) = φ x) : IsSelfAdjoint (mulL2 hφ hM hM0) := by
  rw [ContinuousLinearMap.isSelfAdjoint_iff']
  symm
  rw [ContinuousLinearMap.eq_adjoint_iff]
  intro f g
  rw [L2.inner_def, L2.inner_def]
  refine integral_congr_ae ?_
  filter_upwards [mulL2_coeFn hφ hM hM0 f, mulL2_coeFn hφ hM hM0 g, hreal] with a h1 h2 hr
  rw [h1, h2]
  simp only [← smul_eq_mul, inner_smul_left, inner_smul_right, starRingEnd_apply]
  rw [hr]

/-- **A real-symbol multiplication operator has real spectrum** — `σ(mulL2 φ) ⊆ ℝ ⊂ ℂ`.
If `φ` is essentially real (`(φ x).im = 0` a.e.) then no `z` with `z.im ≠ 0` is in the
essential range: the near-level-set `{x | dist (φ x) z < |z.im|}` meets `{x | (φ x).im = 0}`
nowhere (a real point is at distance `≥ |z.im|` from `z`), so it sits inside the null set where
`φ` is non-real. The spectral signature of self-adjointness, read off `mulL2_spectrum`; the
continuum `diagOnBasis_spectrum_real`. -/
theorem mulL2_spectrum_real [IsFiniteMeasure μ] (hφ : Measurable φ)
    (hM : ∀ᵐ x ∂μ, ‖φ x‖ ≤ M) (hM0 : 0 ≤ M) (hreal : ∀ᵐ x ∂μ, (φ x).im = 0) :
    spectrum ℂ (mulL2 hφ hM hM0) ⊆ {z : ℂ | z.im = 0} := by
  rw [mulL2_spectrum hφ hM hM0]
  intro z hz
  rw [mem_essRange_iff] at hz
  rw [Set.mem_setOf_eq]
  by_contra hzim
  have hε0 : 0 < |z.im| := abs_pos.mpr hzim
  have hball : μ {x | dist (φ x) z < |z.im|} ≠ 0 := hz |z.im| hε0
  have hsub : {x | dist (φ x) z < |z.im|} ⊆ {x | (φ x).im ≠ 0} := by
    intro x hx
    simp only [Set.mem_setOf_eq] at hx ⊢
    intro himx
    have hge : |z.im| ≤ dist (φ x) z := by
      rw [dist_eq_norm]
      calc |z.im| = |(φ x - z).im| := by rw [Complex.sub_im, himx, zero_sub, abs_neg]
        _ ≤ ‖φ x - z‖ := Complex.abs_im_le_norm _
    linarith
  have hnull : μ {x | (φ x).im ≠ 0} = 0 := by rw [ae_iff] at hreal; exact hreal
  exact hball (measure_mono_null hsub hnull)

/-! ### Stage 7 — the sharp operator norm (reverse bound) -/

/-- **The operator norm sees every essentially-attained magnitude** — if `a ≥ 0` and the symbol
exceeds `a` on a set of positive measure, then `a ≤ ‖mulL2 φ‖`. This is the **reverse half** of
the sharp norm `‖M_φ‖ = ‖φ‖_∞`; the file's `mulL2_norm_le` is the `≤` half. Witnessed by the
normalised indicator of `{x | a < ‖φ x‖}` as an approximate eigenvector — the same
positive-measure-level-set technique as `mulL2_essRange_subset_spectrum`, here measuring the
operator norm rather than the spectrum. Requires `[IsFiniteMeasure μ]` (the indicator must be
`L²`). -/
theorem mulL2_le_opNorm_of_lt [IsFiniteMeasure μ] (hφ : Measurable φ)
    (hM : ∀ᵐ x ∂μ, ‖φ x‖ ≤ M) (hM0 : 0 ≤ M) {a : ℝ} (ha : 0 ≤ a)
    (hpos : μ {x | a < ‖φ x‖} ≠ 0) : a ≤ ‖mulL2 hφ hM hM0‖ := by
  rcases ha.eq_or_lt with rfl | ha0
  · exact norm_nonneg _
  have hSmeas : MeasurableSet {x | a < ‖φ x‖} := measurableSet_lt measurable_const hφ.norm
  have hSlt : μ {x | a < ‖φ x‖} ≠ ∞ := (measure_lt_top μ _).ne
  have hμSpos : 0 < μ.real {x | a < ‖φ x‖} := by
    rw [measureReal_def]; exact ENNReal.toReal_pos hpos hSlt
  set ψ := indicatorConstLp 2 hSmeas hSlt (1 : ℂ) with hψdef
  have hψpos : 0 < ‖ψ‖ := by
    rw [hψdef, norm_indicatorConstLp (by norm_num) (by norm_num), norm_one, one_mul]
    exact Real.rpow_pos_of_pos hμSpos _
  -- a.e. `‖ψ x‖ ≤ a⁻¹ · ‖(M_φ ψ) x‖`: on the level set ψ = 1 and ‖φ‖ > a; off it ψ = 0.
  have hae : ∀ᵐ x ∂μ, ‖(⇑ψ) x‖ ≤ a⁻¹ * ‖(⇑(mulL2 hφ hM hM0 ψ)) x‖ := by
    filter_upwards [indicatorConstLp_coeFn (p := 2) (hs := hSmeas) (hμs := hSlt) (c := (1 : ℂ)),
      mulL2_coeFn hφ hM hM0 ψ] with x hx hmx
    rw [hmx, hx]
    by_cases hxS : x ∈ {x | a < ‖φ x‖}
    · have hax : a < ‖φ x‖ := hxS
      simp only [Set.indicator_of_mem hxS, norm_one, mul_one]
      calc (1 : ℝ) = a⁻¹ * a := by rw [inv_mul_cancel₀ (ne_of_gt ha0)]
        _ ≤ a⁻¹ * ‖φ x‖ := mul_le_mul_of_nonneg_left hax.le (by positivity)
    · simp [Set.indicator_of_notMem hxS]
  have he : eLpNorm (⇑ψ) 2 μ ≤ ENNReal.ofReal a⁻¹ * eLpNorm (⇑(mulL2 hφ hM hM0 ψ)) 2 μ :=
    eLpNorm_le_mul_eLpNorm_of_ae_le_mul (Lp.aestronglyMeasurable _) hae 2
  have hfin : eLpNorm (⇑(mulL2 hφ hM hM0 ψ)) 2 μ ≠ ∞ := (Lp.memLp _).eLpNorm_ne_top
  have hnorm : ‖ψ‖ ≤ a⁻¹ * ‖mulL2 hφ hM hM0 ψ‖ := by
    rw [Lp.norm_def, Lp.norm_def]
    calc (eLpNorm (⇑ψ) 2 μ).toReal
        ≤ (ENNReal.ofReal a⁻¹ * eLpNorm (⇑(mulL2 hφ hM hM0 ψ)) 2 μ).toReal :=
          ENNReal.toReal_mono (ENNReal.mul_ne_top ENNReal.ofReal_ne_top hfin) he
      _ = a⁻¹ * (eLpNorm (⇑(mulL2 hφ hM hM0 ψ)) 2 μ).toReal := by
          rw [ENNReal.toReal_mul, ENNReal.toReal_ofReal (by positivity)]
  have hkey : a * ‖ψ‖ ≤ ‖mulL2 hφ hM hM0 ψ‖ := by
    have h := mul_le_mul_of_nonneg_left hnorm ha0.le
    rwa [← mul_assoc, mul_inv_cancel₀ (ne_of_gt ha0), one_mul] at h
  have hle : ‖mulL2 hφ hM hM0 ψ‖ ≤ ‖mulL2 hφ hM hM0‖ * ‖ψ‖ := ContinuousLinearMap.le_opNorm _ _
  exact le_of_mul_le_mul_right (le_trans hkey hle) hψpos

/-- **The sharp operator norm** — `‖mulL2 φ‖ = M` when `M` is both an a.e. upper bound for `‖φ‖`
*and* essentially attained (every `M - ε` is exceeded on a positive-measure set). This is the
multiplication-operator identity `‖M_φ‖ = ‖φ‖_∞` with `M = ‖φ‖_∞` pinned by the two hypotheses,
assembled from `mulL2_norm_le` (the `≤` half) and `mulL2_le_opNorm_of_lt` (the `≥` half) via an
`ε → 0` squeeze — no `essSup` API required. -/
theorem mulL2_opNorm_eq [IsFiniteMeasure μ] (hφ : Measurable φ)
    (hM : ∀ᵐ x ∂μ, ‖φ x‖ ≤ M) (hM0 : 0 ≤ M)
    (hattain : ∀ ε : ℝ, 0 < ε → μ {x | M - ε < ‖φ x‖} ≠ 0) :
    ‖mulL2 hφ hM hM0‖ = M := by
  refine le_antisymm (mulL2_norm_le hφ hM hM0) (le_of_forall_pos_le_add (fun ε hε => ?_))
  by_cases h : 0 ≤ M - ε
  · have := mulL2_le_opNorm_of_lt hφ hM hM0 h (hattain ε hε)
    linarith
  · rw [not_le] at h
    linarith [norm_nonneg (mulL2 hφ hM hM0)]

/-! ### Stage 8 — empty point spectrum (no exact eigenvectors) -/

/-- **No eigenvector at a value the symbol attains only on a null set.** If `μ {x | φ x = z} = 0`
then `z` is not an eigenvalue of `mulL2 φ`: no nonzero `ψ` satisfies `M_φ ψ = z • ψ`. The
eigenvalue equation forces `(φ x − z) · ψ x = 0` a.e.; since `φ x ≠ z` a.e., `ψ = 0`. This is why
the continuum multiplication operator has **empty point spectrum** under a non-atomic measure
(where every level set is null) even though its full spectrum is the entire essential range — each
spectral value is realised by *approximate* eigenvectors (`mulL2_essRange_subset_spectrum`), never
an exact one. The companion to `mulL2_spectrum`: same operator, no point spectrum. -/
theorem mulL2_no_eigenvector (hφ : Measurable φ) (hM : ∀ᵐ x ∂μ, ‖φ x‖ ≤ M) (hM0 : 0 ≤ M)
    {z : ℂ} (hz : μ {x | φ x = z} = 0) {ψ : Lp ℂ 2 μ} (hψ : ψ ≠ 0) :
    mulL2 hφ hM hM0 ψ ≠ z • ψ := by
  intro heq
  refine hψ (Lp.eq_zero_iff_ae_eq_zero.mpr ?_)
  have hne : ∀ᵐ x ∂μ, φ x ≠ z := by
    have h0 : μ {x | ¬ (φ x ≠ z)} = 0 := by simpa [not_ne_iff] using hz
    rwa [ae_iff]
  filter_upwards [mulL2_coeFn hφ hM hM0 ψ, Lp.coeFn_smul z ψ, Lp.ext_iff.mp heq, hne]
    with x hmx hsx heqx hnex
  rw [hmx] at heqx
  rw [hsx, Pi.smul_apply, smul_eq_mul] at heqx
  have hfac : (φ x - z) * (ψ : Lp ℂ 2 μ) x = 0 := by rw [sub_mul, heqx, sub_self]
  rcases mul_eq_zero.mp hfac with h | h
  · exact absurd (sub_eq_zero.mp h) hnex
  · simpa using h

/-! ### Stage 9 — the spectrum is closed -/

/-- **The essential range is closed.** A value `z` outside `essRange φ` has a positive radius
`ε` whose near-level-set is null; by the triangle inequality every `z'` within `ε/2` of `z`
inherits a null near-level-set (radius `ε/2`), so the complement is open. This is the intrinsic
topological fact behind "the spectrum is closed": it holds for *any* `φ` and *any* `μ`, with no
operator or finiteness assumption. -/
theorem essRange_isClosed : IsClosed (essRange φ μ) := by
  rw [← isOpen_compl_iff, Metric.isOpen_iff]
  intro z hz
  rw [Set.mem_compl_iff, mem_essRange_iff, not_forall] at hz
  obtain ⟨ε, hε⟩ := hz
  rw [Classical.not_imp, not_not] at hε
  obtain ⟨hε0, hμ⟩ := hε
  refine ⟨ε / 2, by positivity, ?_⟩
  intro z' hz'
  rw [Metric.mem_ball] at hz'
  rw [Set.mem_compl_iff, mem_essRange_iff, not_forall]
  refine ⟨ε / 2, ?_⟩
  rw [Classical.not_imp, not_not]
  refine ⟨by positivity, ?_⟩
  have hsub : {x | dist (φ x) z' < ε / 2} ⊆ {x | dist (φ x) z < ε} := by
    intro x hx
    simp only [Set.mem_setOf_eq] at hx ⊢
    calc dist (φ x) z ≤ dist (φ x) z' + dist z' z := dist_triangle _ _ _
      _ < ε / 2 + ε / 2 := by linarith
      _ = ε := by ring
  exact measure_mono_null hsub hμ

/-- **The spectrum of `mulL2 φ` is closed** — read off `mulL2_spectrum` and `essRange_isClosed`.
The standard property of a bounded operator's spectrum, here for the continuum multiplication
operator. (The general `spectrum.isClosed` agrees; this routes through the essential range.) -/
theorem mulL2_spectrum_isClosed [IsFiniteMeasure μ] (hφ : Measurable φ)
    (hM : ∀ᵐ x ∂μ, ‖φ x‖ ≤ M) (hM0 : 0 ≤ M) :
    IsClosed (spectrum ℂ (mulL2 hφ hM hM0)) := by
  rw [mulL2_spectrum hφ hM hM0]; exact essRange_isClosed

/-- **The essential range is bounded by the symbol bound** — if `‖φ x‖ ≤ M` a.e. then
`essRange φ μ ⊆ closedBall 0 M`. A value `z` with `‖z‖ > M` has a positive radius `ε = ‖z‖ − M`
whose near-level-set lies in the a.e.-null `{‖φ‖ > M}` (since `‖z‖ − ‖φ x‖ ≤ ‖φ x − z‖`), so `z`
is not in the essential range. Answers the s620 open question. -/
theorem essRange_subset_closedBall (hM : ∀ᵐ x ∂μ, ‖φ x‖ ≤ M) :
    essRange φ μ ⊆ Metric.closedBall (0 : ℂ) M := by
  intro z hz
  rw [Metric.mem_closedBall, dist_zero_right]
  by_contra hzM
  rw [not_le] at hzM
  rw [mem_essRange_iff] at hz
  have hε0 : 0 < ‖z‖ - M := by linarith
  have hball := hz (‖z‖ - M) hε0
  have hsub : {x | dist (φ x) z < ‖z‖ - M} ⊆ {x | ¬ ‖φ x‖ ≤ M} := by
    intro x hx
    simp only [Set.mem_setOf_eq] at hx ⊢
    rw [not_le]
    have hzφ : ‖z‖ - ‖φ x‖ ≤ dist (φ x) z := by
      rw [dist_eq_norm, norm_sub_rev]; exact norm_sub_norm_le z (φ x)
    linarith
  have hnull : μ {x | ¬ ‖φ x‖ ≤ M} = 0 := by rw [← ae_iff]; exact hM
  exact hball (measure_mono_null hsub hnull)

/-- **The essential range is compact** in the bounded case — closed (`essRange_isClosed`) and
bounded (`essRange_subset_closedBall`), in the proper space `ℂ`. Hence the spectrum of the
bounded multiplication operator is compact, the standard spectral fact. -/
theorem essRange_isCompact (hM : ∀ᵐ x ∂μ, ‖φ x‖ ≤ M) : IsCompact (essRange φ μ) :=
  (isCompact_closedBall (0 : ℂ) M).of_isClosed_subset essRange_isClosed
    (essRange_subset_closedBall hM)

/-- **The spectrum of the bounded multiplication operator is compact** — `σ(mulL2 φ)` is closed
and bounded, the textbook property of a bounded operator's spectrum, here for the continuum
multiplication operator (read off `mulL2_spectrum` + `essRange_isCompact`). -/
theorem mulL2_spectrum_isCompact [IsFiniteMeasure μ] (hφ : Measurable φ)
    (hM : ∀ᵐ x ∂μ, ‖φ x‖ ≤ M) (hM0 : 0 ≤ M) :
    IsCompact (spectrum ℂ (mulL2 hφ hM hM0)) := by
  rw [mulL2_spectrum hφ hM hM0]; exact essRange_isCompact hM

#check @mulL2_adjoint
#check @mulL2_isSelfAdjoint
#check @mulL2_le_opNorm_of_lt
#check @mulL2_opNorm_eq
#check @mulL2_no_eigenvector
#check @essRange_isClosed
#check @mulL2_spectrum_isClosed
#check @essRange_subset_closedBall
#check @essRange_isCompact
#check @mulL2_spectrum_isCompact

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards (s612): the continuous-symbol multiplication operator and its
-- continuum spectrum are entirely sorry-free and axiom-clean.
namespace PhysProof
assert_no_sorry UnboundedOperator.mulL2_memLp
assert_no_sorry UnboundedOperator.mulL2
assert_no_sorry UnboundedOperator.mulL2_norm_le
assert_no_sorry UnboundedOperator.exists_ae_le_of_notMem_essRange
assert_no_sorry UnboundedOperator.not_isUnit_of_not_bddBelow
assert_no_sorry UnboundedOperator.sub_mulL2_coeFn
assert_no_sorry UnboundedOperator.mulL2_spectrum_subset
assert_no_sorry UnboundedOperator.mulL2_essRange_subset_spectrum
assert_no_sorry UnboundedOperator.mulL2_spectrum
assert_no_sorry UnboundedOperator.mulL2_spectral_gap
assert_no_sorry UnboundedOperator.mulL2_adjoint
assert_no_sorry UnboundedOperator.mulL2_isSelfAdjoint
assert_no_sorry UnboundedOperator.mulL2_spectrum_real
assert_no_sorry UnboundedOperator.mulL2_le_opNorm_of_lt
assert_no_sorry UnboundedOperator.mulL2_opNorm_eq
assert_no_sorry UnboundedOperator.mulL2_no_eigenvector
assert_no_sorry UnboundedOperator.essRange_isClosed
assert_no_sorry UnboundedOperator.mulL2_spectrum_isClosed
assert_no_sorry UnboundedOperator.essRange_subset_closedBall
assert_no_sorry UnboundedOperator.essRange_isCompact
assert_no_sorry UnboundedOperator.mulL2_spectrum_isCompact
end PhysProof
-- ============================================================
