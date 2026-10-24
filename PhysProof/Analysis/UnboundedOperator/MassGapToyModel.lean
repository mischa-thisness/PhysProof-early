/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# A multiplication operator with an exact mass gap: `σ = {0} ∪ [Δ, ∞)` (s637)

The thematic crown of the spectral arc. s635 proved the unbounded spectral theorem
`σ(M_φ) = essRange φ`; s636 instantiated it at the coordinate symbol to get the *gapless* position
operator `σ(Q) = ℝ`. This module instantiates it at a symbol engineered to have a **spectral gap**:

    g(x) = if x ≤ 0 then 0 else x + Δ,     φ = (g : ℝ → ℂ),     Δ > 0.

The symbol takes the value `0` (on `{x ≤ 0}`) and every value `≥ Δ` (on `{x > 0}`), but **nothing in
the open interval `(0, Δ)`**. Its essential range is therefore `{0} ∪ [Δ, ∞)`, and so:

    σ(M_φ) = essRange φ = {0} ∪ [Δ, ∞)  —  a multiplication operator with an *exact mass gap* `Δ`.

`gappedOperator_has_gap` states the gap: `0 ∈ σ`, and no real `z` with `0 < z < Δ` lies in `σ`.

**What this is and is not.** This is the cleanest formal statement of "a spectral gap": a
self-adjoint operator whose spectrum omits an interval `(0, Δ)` above its bottom. It is *not*
progress on the Yang–Mills mass gap — the YM Hamiltonian is **not** a multiplication operator, and
its spectrum cannot be read off a symbol; that is exactly what makes the Clay problem hard. The toy
model *clarifies* what "gap" means spectrally (it is a property of the symbol's essential range,
i.e. of one set) and gives a machine-checked witness that the in-house framework can express a gap.

The whole result reuses s635 (`unbdMulUO_spectrum`) plus one essential-range computation, whose
non-membership half collapses — via `infDist` to the closed set `{0} ∪ [Δ, ∞)` — to a single
argument: every value of `φ` lies in that set, so a point off it is bounded away from the range.

Charter Layer 1 — the unbounded spectral theorem, made concrete on a gapped observable.
No axiom, target no sorry.

## References
* Reed-Simon, *Methods of Modern Mathematical Physics I*, VIII.3 (multiplication operators; spectrum
  = essential range of the symbol).
-/

/- @dashboard
id: mass_gap_toy_model
label: Mass-gap toy model (MassGapToyModel)
phase: 1
difficulty: medium
blocks:
blockedBy: unbounded_multiplication_spectrum, position_operator_spectrum
desc: A multiplication operator on L²(ℝ) with an exact spectral gap: for the symbol g(x) = 0 on x ≤ 0 and x + Δ on x > 0, proves σ = {0} ∪ [Δ, ∞), pointSpectrum = {0} (an explicit indicator-function ground state), and continuousSpectrum = [Δ, ∞).
relevance: The thematic crown of the diagonal-multiplication spectral arc (s635–s637): a machine-checked witness that the in-house unbounded-operator framework can express "mass gap" — gappedOperator_has_gap states 0 ∈ σ and nothing in (0, Δ) is. Explicitly NOT progress on Yang–Mills: the YM Hamiltonian is not a multiplication operator, so its spectrum cannot be read off a symbol; the toy model clarifies what a gap means spectrally. The full decomposition (gappedOperator_pointSpectrum, gappedOperator_continuousSpectrum) includes a genuine dense-range argument via window-indicator orthogonality testing.
ref: PhysProof/Analysis/UnboundedOperator/UnboundedMultiplicationSpectrum.lean, PhysProof/Analysis/UnboundedOperator/PositionOperatorSpectrum.lean, docs/YANG-MILLS-CONSTRUCTION.md
integrity: 100
findings: 0
contagion: 0
links:
  - Spectral gap (Wikipedia) | https://en.wikipedia.org/wiki/Spectral_gap | wiki
  - Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Unbounded operator (Wikipedia) | https://en.wikipedia.org/wiki/Unbounded_operator | wiki
---
# A multiplication operator with an exact mass gap

Instantiates the s635 unbounded spectral theorem σ(M_φ) = essRange φ at a symbol
engineered to skip the interval (0, Δ): the resulting self-adjoint operator has spectrum
{0} ∪ [Δ, ∞) — a point eigenvalue at the bottom (ground state 1_{(-1,0)}) and purely
continuous spectrum above the gap. Sorry-free and axiom-clean (propext, Classical.choice,
Quot.sound only). A toy model by design: it exhibits what "spectral gap" means formally,
and is not a step toward the Yang–Mills Hamiltonian, which is no multiplication operator.
-/
/- PLAIN
Imagine a building where you can rest in the lobby at height 0 or stand anywhere on a ramp that begins Delta meters up — and there is provably nowhere to be in between. This file machine-checks that energy landscape for a concrete operator: a genuine resting state at exactly 0, an empty band up to Delta, and a continuum above — the cleanest formal picture of a **mass gap**, offered explicitly as a toy and not as progress on Yang-Mills.
confidence: 85
breaks: on the ramp only approximate states exist at each height (continuous spectrum), which the standing image softens
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="20" y1="60" x2="60" y2="60" stroke="var(--green)" stroke-width="2.6"/>
  <line x1="20" y1="28" x2="60" y2="28" stroke="var(--text2)" stroke-width="2"/>
  <path d="M40 56 L40 32" stroke="var(--amber)" stroke-width="2"/>
  <path d="M37 36 L40 31 L43 36" stroke="var(--amber)"/>
  <path d="M37 52 L40 57 L43 52" stroke="var(--amber)"/>
  <text x="46" y="46" font-size="8" fill="var(--amber)" stroke="none">Delta = 1</text>
  <text x="24" y="70" font-size="7" fill="var(--green)" stroke="none">ground</text><text x="24" y="22" font-size="7" fill="var(--text3)" stroke="none">first excited</text>
  <text x="6" y="78" font-size="7" fill="var(--text3)" stroke="none">the whole mass-gap story, pocket size</text></svg>
-/


import PhysProof.Analysis.UnboundedOperator.UnboundedMultiplicationSpectrum
import PhysProof.Analysis.UnboundedOperator.PositionOperatorSpectrum
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.MeasureTheory.Function.AEEqOfIntegral
import Mathlib.MeasureTheory.Function.L2Space

open MeasureTheory Complex Set Metric
open scoped ENNReal InnerProductSpace ComplexConjugate

namespace PhysProof

namespace UnboundedOperator

/-! ### The gapped symbol and its value set -/

/-- The real gapped symbol `g(x) = 0` for `x ≤ 0`, `= x + Δ` for `x > 0`. Takes `0` and every value
`> Δ`, but nothing in `(0, Δ)`. -/
noncomputable def gapSymbolReal (Δ : ℝ) : ℝ → ℝ := fun x => if x ≤ 0 then 0 else x + Δ

/-- The gapped symbol `φ = (g : ℝ → ℂ)` as a complex-valued (real) multiplication symbol. -/
noncomputable def gapSymbol (Δ : ℝ) : ℝ → ℂ := fun x => ((gapSymbolReal Δ x : ℝ) : ℂ)

/-- The target spectrum/essential range `{0} ∪ [Δ, ∞)` as a subset of `ℂ` (on the real axis). -/
def gapSet (Δ : ℝ) : Set ℂ := {(0 : ℂ)} ∪ {z : ℂ | z.im = 0 ∧ Δ ≤ z.re}

theorem gapSymbolReal_measurable (Δ : ℝ) : Measurable (gapSymbolReal Δ) := by
  unfold gapSymbolReal
  exact Measurable.ite (measurableSet_le measurable_id measurable_const) measurable_const
    (measurable_id.add_const Δ)

theorem gapSymbol_measurable (Δ : ℝ) : Measurable (gapSymbol Δ) :=
  Complex.measurable_ofReal.comp (gapSymbolReal_measurable Δ)

/-- Every value of the gapped symbol lies in `{0} ∪ [Δ, ∞)`. -/
theorem gapSymbol_mem (Δ : ℝ) (x : ℝ) : gapSymbol Δ x ∈ gapSet Δ := by
  unfold gapSet
  simp only [Set.mem_union, Set.mem_singleton_iff, Set.mem_setOf_eq]
  by_cases hx : x ≤ 0
  · left; simp [gapSymbol, gapSymbolReal, if_pos hx]
  · right
    simp only [gapSymbol, gapSymbolReal, if_neg hx, Complex.ofReal_im, Complex.ofReal_re, true_and]
    linarith [not_le.mp hx]

/-- `{0} ∪ [Δ, ∞)` is closed. (`_root_.IsClosed` — within `namespace UnboundedOperator`, the bare
`IsClosed` is the in-house unbounded-operator predicate.) -/
theorem isClosed_gapSet (Δ : ℝ) : _root_.IsClosed (gapSet Δ) := by
  refine _root_.IsClosed.union isClosed_singleton ?_
  rw [Set.setOf_and]
  exact _root_.IsClosed.inter (isClosed_eq Complex.continuous_im continuous_const)
    (isClosed_le continuous_const Complex.continuous_re)

/-! ### The essential range is the gap set -/

/-- **`essRange (gapped symbol) = {0} ∪ [Δ, ∞)`.** Two directions:
* **off the set** — a `z ∉ {0} ∪ [Δ, ∞)` has positive `infDist` to that closed set; since *every*
  value of `φ` lies in the set, `dist (φ x) z ≥ infDist z (gapSet)` for all `x`, so the
  near-level-set at that radius is empty (measure `0`);
* **on the set** — `0` is attained on `(-1, 0)` (length `1`) and each `λ ≥ Δ` is `ε`-approached on
  `(λ − Δ, λ − Δ + ε)` (length `ε > 0`), both positive-measure intervals. -/
theorem essRange_gapSymbol (Δ : ℝ) (_hΔ : 0 < Δ) :
    essRange (gapSymbol Δ) (volume : Measure ℝ) = gapSet Δ := by
  ext z
  constructor
  · -- `z ∈ essRange ⟹ z ∈ gapSet`, contrapositive via `infDist` to the closed value set.
    intro hz
    by_contra hznot
    have hne : (gapSet Δ).Nonempty := ⟨0, Or.inl rfl⟩
    have hd : 0 < Metric.infDist z (gapSet Δ) :=
      (Metric.infDist_pos_iff_notMem_closure hne).mp
        (by rw [(isClosed_gapSet Δ).closure_eq]; exact hznot)
    have hempty : {x : ℝ | dist (gapSymbol Δ x) z < Metric.infDist z (gapSet Δ)} = ∅ := by
      ext x
      simp only [Set.mem_setOf_eq, Set.mem_empty_iff_false, iff_false, not_lt]
      rw [dist_comm]
      exact Metric.infDist_le_dist_of_mem (gapSymbol_mem Δ x)
    exact hz _ hd (by rw [hempty, measure_empty])
  · -- `z ∈ gapSet ⟹ z ∈ essRange`: exhibit a positive-measure near-level-set interval.
    intro hz ε hε
    simp only [gapSet, Set.mem_union, Set.mem_singleton_iff, Set.mem_setOf_eq] at hz
    rcases hz with hz0 | ⟨hzim, hzre⟩
    · -- `z = 0`: `φ = 0` on `(-1, 0)`.
      subst hz0
      apply ne_of_gt
      calc (0 : ℝ≥0∞) < volume (Set.Ioo (-1 : ℝ) 0) := by
            rw [Real.volume_Ioo]; simp
        _ ≤ volume {x : ℝ | dist (gapSymbol Δ x) 0 < ε} := by
            apply measure_mono
            intro x hx
            simp only [Set.mem_Ioo] at hx
            simp only [Set.mem_setOf_eq]
            have hx0 : x ≤ 0 := le_of_lt hx.2
            have hval : gapSymbol Δ x = 0 := by
              simp [gapSymbol, gapSymbolReal, if_pos hx0]
            rw [hval]; simpa using hε
    · -- `z` real with `Δ ≤ z.re`: `φ` is `ε`-close to `z` on `(z.re − Δ, z.re − Δ + ε)`.
      apply ne_of_gt
      calc (0 : ℝ≥0∞) < volume (Set.Ioo (z.re - Δ) (z.re - Δ + ε)) := by
            rw [Real.volume_Ioo]; simp [hε]
        _ ≤ volume {x : ℝ | dist (gapSymbol Δ x) z < ε} := by
            apply measure_mono
            intro x hx
            simp only [Set.mem_Ioo] at hx
            simp only [Set.mem_setOf_eq]
            have hx0 : (0 : ℝ) < x := lt_of_le_of_lt (by linarith) hx.1
            have hxnotle : ¬ x ≤ 0 := not_le.mpr hx0
            have hval : gapSymbol Δ x = Complex.ofReal (x + Δ) := by
              simp [gapSymbol, gapSymbolReal, if_neg hxnotle]
            have hsub : (Complex.ofReal (x + Δ)) - z = Complex.ofReal (x + Δ - z.re) := by
              apply Complex.ext <;> simp [hzim]
            rw [hval, Complex.dist_eq, hsub, Complex.norm_real, Real.norm_eq_abs, abs_lt]
            constructor <;> linarith [hx.1, hx.2]

/-! ### The gapped operator and its spectrum -/

/-- **A multiplication operator with a mass gap `Δ`** — `M_φ` for the gapped symbol on `L²(ℝ)`. -/
noncomputable def gappedOperator (Δ : ℝ) : UnboundedOperator (Lp ℂ 2 (volume : Measure ℝ)) :=
  unbdMulUO (μ := (volume : Measure ℝ)) (gapSymbol_measurable Δ)

/-- **`σ(M_φ) = {0} ∪ [Δ, ∞)`** — the gapped operator's spectrum, by `unbdMulUO_spectrum` +
`essRange_gapSymbol`. -/
theorem gappedOperator_spectrum (Δ : ℝ) (hΔ : 0 < Δ) :
    (gappedOperator Δ).spectrum = gapSet Δ := by
  rw [gappedOperator, unbdMulUO_spectrum, essRange_gapSymbol Δ hΔ]

/-- **The gapped operator has an exact mass gap `Δ`** — `0 ∈ σ`, and no real `z` with `0 < z < Δ`
lies in `σ`. The spectrum omits the open interval `(0, Δ)` above its bottom: a machine-checked
self-adjoint operator with a spectral gap, the cleanest formal statement of "mass gap". -/
theorem gappedOperator_has_gap (Δ : ℝ) (hΔ : 0 < Δ) :
    (0 : ℂ) ∈ (gappedOperator Δ).spectrum ∧
      ∀ z : ℂ, z.im = 0 → 0 < z.re → z.re < Δ → z ∉ (gappedOperator Δ).spectrum := by
  rw [gappedOperator_spectrum Δ hΔ]
  refine ⟨Or.inl rfl, ?_⟩
  intro z _ hzpos hzlt hmem
  rcases hmem with h0 | ⟨_, hre⟩
  · rw [Set.mem_singleton_iff] at h0; subst h0; simp at hzpos
  · linarith

/-! ### The point spectrum — a ground state at `0` -/

/-- **`0` is an eigenvalue of the gapped operator** — `1_{(-1,0)}` is an `L²` eigenvector (the symbol
vanishes on `(-1, 0)`), so the bottom of the gap is genuine point spectrum: a **ground state**.
Corrects the s637 speculation that `0` might be continuous — a finite sub-piece of `{x ≤ 0}` is in
`L²` even though the whole half-line is not. -/
theorem gappedOperator_zero_mem_pointSpectrum (Δ : ℝ) :
    (0 : ℂ) ∈ (gappedOperator Δ).pointSpectrum := by
  change (0 : ℂ) ∈ (unbdMulUO (μ := (volume : Measure ℝ)) (gapSymbol_measurable Δ)).pointSpectrum
  set S : Set ℝ := Set.Ioo (-1 : ℝ) 0 with hSdef
  have hSmeas : MeasurableSet S := measurableSet_Ioo
  have hSlt : volume S ≠ ∞ := by rw [hSdef, Real.volume_Ioo]; exact ENNReal.ofReal_ne_top
  set xLp : Lp ℂ 2 volume := indicatorConstLp 2 hSmeas hSlt (1 : ℂ) with hxdef
  have hxcoe : (xLp : ℝ → ℂ) =ᵐ[volume] S.indicator (fun _ => (1 : ℂ)) := indicatorConstLp_coeFn
  have hφx : (fun a => gapSymbol Δ a * (xLp : ℝ → ℂ) a) =ᵐ[volume] (0 : ℝ → ℂ) := by
    filter_upwards [hxcoe] with a ha
    rw [ha]
    by_cases haS : a ∈ S
    · rw [Set.indicator_of_mem haS]
      have ha0 : a ≤ 0 := le_of_lt haS.2
      simp [gapSymbol, gapSymbolReal, if_pos ha0]
    · rw [Set.indicator_of_notMem haS]; simp
  have hmem : xLp ∈ unbdMulDomain (gapSymbol Δ) := by
    rw [mem_unbdMulDomain]; exact (memLp_congr_ae hφx).mpr MemLp.zero
  have hμSpos : (0 : ℝ) < (volume S).toReal := by
    rw [hSdef, Real.volume_Ioo, ENNReal.toReal_ofReal (by norm_num)]; norm_num
  have hxne : xLp ≠ 0 := by
    have hnpos : 0 < ‖xLp‖ := by
      rw [hxdef, norm_indicatorConstLp (by norm_num) (by norm_num), norm_one, one_mul]
      exact Real.rpow_pos_of_pos hμSpos _
    exact fun h => by rw [h, norm_zero] at hnpos; exact lt_irrefl 0 hnpos
  refine ⟨⟨xLp, hmem⟩, fun h => hxne (Subtype.ext_iff.mp h), ?_⟩
  apply Lp.ext
  filter_upwards [unbdMulUO_shiftByScalar_coeFn (gapSymbol_measurable Δ) 0 ⟨xLp, hmem⟩, hφx,
    Lp.coeFn_zero ℂ 2 volume] with a hsa hφa h0a
  rw [hsa, sub_zero, h0a]
  simpa using hφa

/-- **No nonzero eigenvalues** — `pointSpectrum (gapped) ⊆ {0}`: for `z ≠ 0` the level set
`{x | g(x) = z}` is null (empty for non-real `z`; `⊆ {z.re − Δ}`, a point, for real `z ≠ 0`). -/
theorem gappedOperator_pointSpectrum_subset_zero (Δ : ℝ) :
    (gappedOperator Δ).pointSpectrum ⊆ {(0 : ℂ)} := by
  intro z hz
  have hmem := unbdMulUO_pointSpectrum_subset (gapSymbol_measurable Δ) hz
  simp only [Set.mem_setOf_eq] at hmem
  rw [Set.mem_singleton_iff]
  by_contra hz0
  apply hmem
  by_cases hzim : z.im = 0
  · have hsub : {x : ℝ | gapSymbol Δ x = z} ⊆ {z.re - Δ} := by
      intro x hx
      simp only [Set.mem_setOf_eq] at hx
      have hxre : gapSymbolReal Δ x = z.re := by
        have := congrArg Complex.re hx
        simpa [gapSymbol, Complex.ofReal_re] using this
      rw [Set.mem_singleton_iff]
      by_cases hx0 : x ≤ 0
      · rw [gapSymbolReal, if_pos hx0] at hxre
        exact absurd (show z = 0 by apply Complex.ext <;> simp [hzim, ← hxre]) hz0
      · rw [gapSymbolReal, if_neg hx0] at hxre; linarith
    exact measure_mono_null hsub Real.volume_singleton
  · have hempty : {x : ℝ | gapSymbol Δ x = z} = (∅ : Set ℝ) := by
      ext x
      simp only [Set.mem_setOf_eq, Set.mem_empty_iff_false, iff_false]
      intro h; apply hzim
      have := congrArg Complex.im h
      simpa [gapSymbol, Complex.ofReal_im] using this.symm
    rw [hempty, measure_empty]

/-- **`pointSpectrum (gapped) = {0}`** — the gapped operator has exactly one eigenvalue, a ground
state at `0`; the rest of the spectrum `[Δ, ∞)` is continuous (no atoms). -/
theorem gappedOperator_pointSpectrum (Δ : ℝ) :
    (gappedOperator Δ).pointSpectrum = {(0 : ℂ)} :=
  Set.Subset.antisymm (gappedOperator_pointSpectrum_subset_zero Δ)
    (Set.singleton_subset_iff.mpr (gappedOperator_zero_mem_pointSpectrum Δ))

/-! ### Toward the continuous spectrum -/

/-- **The continuous spectrum sits in `[Δ, ∞)`** — `continuousSpectrum ⊆ {z | z.im = 0 ∧ Δ ≤ z.re}`.
The structural half of the decomposition, pure set algebra over proven facts: a continuous-spectrum
point is in the spectrum (it is not surjective, hence not in the resolvent set) but not in the point
spectrum, and `spectrum \ pointSpectrum = ({0} ∪ [Δ,∞)) \ {0} = [Δ, ∞)`. (The reverse inclusion —
that *every* `z ≥ Δ` is continuous spectrum — needs the dense-range argument, carried forward.) -/
theorem gappedOperator_continuousSpectrum_subset (Δ : ℝ) (hΔ : 0 < Δ) :
    (gappedOperator Δ).continuousSpectrum ⊆ {z : ℂ | z.im = 0 ∧ Δ ≤ z.re} := by
  intro z hz
  obtain ⟨hnotpoint, _, hnotsurj⟩ := hz
  have hspec : z ∈ (gappedOperator Δ).spectrum := fun hres => hnotsurj hres.1.2
  rw [gappedOperator_spectrum Δ hΔ] at hspec
  simp only [gapSet, Set.mem_union, Set.mem_singleton_iff, Set.mem_setOf_eq] at hspec
  rcases hspec with h0 | h1
  · subst h0; exact absurd (gappedOperator_zero_mem_pointSpectrum Δ) hnotpoint
  · exact h1

/-- **The gapped operator is closed.** Its symbol is real (`ofReal ∘ g`), so it is self-adjoint,
hence closed (`unbdMulUO_isClosed`) — the hypothesis the spectral decomposition needs. -/
theorem gappedOperator_isClosed (Δ : ℝ) : (gappedOperator Δ).IsClosed :=
  unbdMulUO_isClosed (gapSymbol_measurable Δ)
    (Filter.Eventually.of_forall (fun x => by simp [gapSymbol]))

/-! ### The continuous spectrum is exactly `[Δ, ∞)` -/

/-- On the window `Icc (-n) n`, the gapped symbol is bounded by `n + Δ`: it is `0` for `x ≤ 0`
and `x + Δ ≤ n + Δ` for `0 < x ≤ n`. The truncation bound that puts each window indicator into the
operator's domain. -/
private lemma norm_gapSymbol_le_on_Icc (Δ : ℝ) (hΔ : 0 < Δ) (n : ℕ) {x : ℝ}
    (hx : x ∈ Set.Icc (-(n : ℝ)) n) : ‖gapSymbol Δ x‖ ≤ (n : ℝ) + Δ := by
  simp only [gapSymbol, gapSymbolReal, Complex.norm_real, Real.norm_eq_abs]
  by_cases hx0 : x ≤ 0
  · rw [if_pos hx0]; simp only [abs_zero]; positivity
  · rw [if_neg hx0]
    have hxpos : 0 < x := not_le.mp hx0
    rw [abs_of_pos (by linarith)]
    have hxn : x ≤ (n : ℝ) := hx.2
    linarith

/-- **The orthogonal complement of the shifted range is trivial (real `z`).** If `y ⊥ Ran(M_φ − z)`
for the gapped operator and `z` is real, then `y = 0`. This is the multiplication-specific input to
the dense-range half of the continuous-spectrum computation: testing the orthogonality against
window indicators `1_{S}` (with `S ⊆ Icc (-n) n` of finite measure, where the symbol is bounded so
`1_S ∈ D_φ`) shows `∫_S conj(φ − z)·y = 0` for every such `S`; by
`ae_eq_zero` the function `conj(φ − z)·y` vanishes a.e. on each window, hence a.e. (the windows
exhaust `ℝ`); since `z` is real and `φ` is real-valued the level set `{φ = z}` is null, so `y = 0`
a.e. -/
private lemma gappedOperator_range_orthogonal_eq_zero (Δ : ℝ) (hΔ : 0 < Δ) (z : ℂ) (hzim : z.im = 0)
    (hzne : z ≠ 0) (y : Lp ℂ 2 (volume : Measure ℝ))
    (hy : ∀ v : (gappedOperator Δ).domain,
      ⟪(gappedOperator Δ).shiftByScalar z v, y⟫_ℂ = (0 : ℂ)) :
    y = 0 := by
  -- The integrand `h x = conj(φ x − z) · y x`.
  set h : ℝ → ℂ := fun x => (starRingEnd ℂ) (gapSymbol Δ x - z) * (y : ℝ → ℂ) x with hhdef
  have hconj_meas : Measurable (fun x => (starRingEnd ℂ) (gapSymbol Δ x - z)) :=
    RCLike.continuous_conj.measurable.comp ((gapSymbol_measurable Δ).sub measurable_const)
  have hh_meas : AEMeasurable h (volume : Measure ℝ) :=
    (hconj_meas.aemeasurable).mul (Lp.aestronglyMeasurable y).aemeasurable
  -- Step A: for each window `Wₙ = Icc (-n) n`, the windowed `hₙ = Wₙ.indicator h` is `=ᵐ 0`.
  have hwindow : ∀ n : ℕ,
      (Set.Icc (-(n : ℝ)) n).indicator h =ᵐ[(volume : Measure ℝ)] 0 := by
    intro n
    set W : Set ℝ := Set.Icc (-(n : ℝ)) n with hWdef
    have hWmeas : MeasurableSet W := measurableSet_Icc
    have hWfin : (volume : Measure ℝ) W ≠ ∞ := by
      rw [hWdef, Real.volume_Icc]; exact ENNReal.ofReal_ne_top
    -- `hₙ` is integrable: bounded symbol `≤ n+Δ+‖z‖` on `W` times `y ∈ L²(W) ⊆ L¹(W)`.
    have hyOnW : IntegrableOn (y : ℝ → ℂ) W (volume : Measure ℝ) :=
      integrableOn_Lp_of_measure_ne_top y (by norm_num) hWfin
    have hbddOnW : ∀ᵐ x ∂(volume.restrict W),
        ‖(starRingEnd ℂ) (gapSymbol Δ x - z)‖ ≤ (n : ℝ) + Δ + ‖z‖ := by
      rw [ae_restrict_iff' hWmeas]
      filter_upwards with x hxW
      rw [RCLike.norm_conj]
      calc ‖gapSymbol Δ x - z‖ ≤ ‖gapSymbol Δ x‖ + ‖z‖ := norm_sub_le _ _
        _ ≤ ((n : ℝ) + Δ) + ‖z‖ := by linarith [norm_gapSymbol_le_on_Icc Δ hΔ n hxW]
    have hhIntW : IntegrableOn h W (volume : Measure ℝ) := by
      rw [hhdef, IntegrableOn]
      exact hyOnW.bdd_mul (hconj_meas.aestronglyMeasurable.restrict) hbddOnW
    -- `hₙ` integrable globally (supported on `W`).
    have hhInt : Integrable ((Set.Icc (-(n : ℝ)) n).indicator h) (volume : Measure ℝ) :=
      hhIntW.integrable_indicator hWmeas
    -- The per-subset integral is `0`: test against the window indicator.
    have hzero : ∀ s : Set ℝ, MeasurableSet s → (volume : Measure ℝ) s < ∞ →
        ∫ x in s, (Set.Icc (-(n : ℝ)) n).indicator h x ∂(volume : Measure ℝ) = 0 := by
      intro s hs _
      rw [setIntegral_indicator hWmeas]
      set S : Set ℝ := s ∩ W with hSdef
      have hSmeas : MeasurableSet S := hs.inter hWmeas
      have hSfin : (volume : Measure ℝ) S ≠ ∞ :=
        ne_top_of_le_ne_top hWfin (measure_mono Set.inter_subset_right)
      -- `1_S ∈ D_φ` (symbol bounded by `n + Δ` on `S ⊆ W`).
      set xS : Lp ℂ 2 (volume : Measure ℝ) := indicatorConstLp 2 hSmeas hSfin (1 : ℂ) with hxSdef
      have hxScoe : (xS : ℝ → ℂ) =ᵐ[(volume : Measure ℝ)] S.indicator (fun _ => (1 : ℂ)) :=
        indicatorConstLp_coeFn
      have hxSdom : xS ∈ unbdMulDomain (gapSymbol Δ) := by
        refine mem_unbdMulDomain_of_ae_le_mul (C := (n : ℝ) + Δ) (gapSymbol_measurable Δ) xS ?_
        filter_upwards [hxScoe] with x hx
        rw [hx]
        by_cases hxS : x ∈ S
        · rw [Set.indicator_of_mem hxS, norm_mul, norm_one, mul_one, mul_one]
          exact norm_gapSymbol_le_on_Icc Δ hΔ n (Set.inter_subset_right hxS)
        · rw [Set.indicator_of_notMem hxS]; simp
      -- `∫_S h = ⟪shift z ⟨1_S,_⟩, y⟫ = 0`.
      have hinner :
          ⟪(unbdMulUO (μ := (volume : Measure ℝ)) (gapSymbol_measurable Δ)).shiftByScalar z
              ⟨xS, hxSdom⟩, y⟫_ℂ = ∫ a, S.indicator h a ∂(volume : Measure ℝ) := by
        rw [L2.inner_def]
        refine integral_congr_ae ?_
        filter_upwards [unbdMulUO_shiftByScalar_coeFn (gapSymbol_measurable Δ) z ⟨xS, hxSdom⟩,
          hxScoe] with a hsa hxa
        rw [hsa, RCLike.inner_apply']
        by_cases haS : a ∈ S
        · rw [Set.indicator_of_mem haS]
          rw [show (xS : ℝ → ℂ) a = (1 : ℂ) by rw [hxa, Set.indicator_of_mem haS]]
          rw [hhdef]; simp [map_sub]
        · rw [Set.indicator_of_notMem haS]
          rw [show (xS : ℝ → ℂ) a = (0 : ℂ) by rw [hxa, Set.indicator_of_notMem haS]]
          simp
      rw [integral_indicator hSmeas] at hinner
      rw [← hinner]
      exact hy ⟨xS, hxSdom⟩
    -- Apply: `hₙ =ᵐ 0`.
    exact Integrable.ae_eq_zero_of_forall_setIntegral_eq_zero hhInt hzero
  -- Step B: union the windows. `⋃ n, Icc (-n) n = univ` ⇒ `h =ᵐ 0`.
  have hcover : ⋃ n : ℕ, Set.Icc (-(n : ℝ)) (n : ℝ) = Set.univ := by
    ext x
    simp only [Set.mem_iUnion, Set.mem_Icc, Set.mem_univ, iff_true]
    obtain ⟨n, hn⟩ := exists_nat_ge |x|
    exact ⟨n, ⟨by linarith [neg_abs_le x], by linarith [le_abs_self x]⟩⟩
  have hae : h =ᵐ[(volume : Measure ℝ)] 0 := by
    have hrestrict : ∀ n : ℕ, h =ᵐ[volume.restrict (Set.Icc (-(n : ℝ)) n)] 0 := by
      intro n
      have h1 : (Set.Icc (-(n : ℝ)) n).indicator h
          =ᵐ[volume.restrict (Set.Icc (-(n : ℝ)) n)] h :=
        indicator_ae_eq_restrict measurableSet_Icc.nullMeasurableSet
      have h2 : (Set.Icc (-(n : ℝ)) n).indicator h
          =ᵐ[volume.restrict (Set.Icc (-(n : ℝ)) n)] 0 :=
        ae_restrict_of_ae (hwindow n)
      exact h1.symm.trans h2
    have := (ae_eq_restrict_iUnion_iff (fun n : ℕ => Set.Icc (-(n : ℝ)) (n : ℝ)) h 0).mpr hrestrict
    rwa [hcover, Measure.restrict_univ] at this
  -- Step C: conclude `y = 0`. Off the null level set `{φ = z}`, `conj(φ−z) ≠ 0` forces `y = 0`.
  rw [Lp.eq_zero_iff_ae_eq_zero]
  -- The level set `{x | gapSymbol Δ x = z}` is null (real `z` ⇒ ⊆ a single point).
  have hnull : (volume : Measure ℝ) {x : ℝ | gapSymbol Δ x = z} = 0 := by
    have hsub : {x : ℝ | gapSymbol Δ x = z} ⊆ {z.re - Δ} := by
      intro x hx
      simp only [Set.mem_setOf_eq] at hx
      have hxre : gapSymbolReal Δ x = z.re := by
        have := congrArg Complex.re hx
        simpa [gapSymbol, Complex.ofReal_re] using this
      rw [Set.mem_singleton_iff]
      by_cases hx0 : x ≤ 0
      · -- `x ≤ 0` forces `z = 0` (symbol vanishes there), excluded by `hzne`. (Reuses the exact
        -- argument of `gappedOperator_pointSpectrum_subset_zero`.)
        rw [gapSymbolReal, if_pos hx0] at hxre
        exact absurd (show z = 0 by apply Complex.ext <;> simp [hzim, ← hxre]) hzne
      · rw [gapSymbolReal, if_neg hx0] at hxre; linarith
    exact measure_mono_null hsub Real.volume_singleton
  filter_upwards [hae, Lp.coeFn_zero ℂ 2 (volume : Measure ℝ),
    (measure_eq_zero_iff_ae_notMem.mp hnull)] with x hx _hx0 hxnotlevel
  -- `hx : h x = 0 x`; `hxnotlevel : φ x ≠ z` ⇒ `conj(φ x − z) ≠ 0` ⇒ `y x = 0`.
  rw [hhdef] at hx
  have hxz : (starRingEnd ℂ) (gapSymbol Δ x - z) * (y : ℝ → ℂ) x = 0 := hx
  rw [Pi.zero_apply]
  by_contra hyne
  apply hxnotlevel
  show gapSymbol Δ x = z
  have hconj0 : (starRingEnd ℂ) (gapSymbol Δ x - z) = 0 := by
    rcases mul_eq_zero.mp hxz with hc | hc
    · exact hc
    · exact absurd hc hyne
  have hsub0 : gapSymbol Δ x - z = 0 := by
    have := congrArg (starRingEnd ℂ) hconj0
    simpa using this
  exact sub_eq_zero.mp hsub0

/-- **`continuousSpectrum (gapped) = [Δ, ∞)`** — the gapped operator's continuous spectrum is
*exactly* the band above the gap. The structural inclusion `⊆` is
`gappedOperator_continuousSpectrum_subset`; the reverse `⊇` is the substance: every real `z ≥ Δ` is
in the continuous spectrum. Its three conjuncts: (1) `z ∉ pointSpectrum = {0}` since `z.re ≥ Δ > 0`
so `z ≠ 0`; (2) the shifted range is dense — `Ran(M_φ − z)ᗮ = ⊥`
(`gappedOperator_range_orthogonal_eq_zero`), via the orthogonal-complement scaffold of
`residualSpectrum_empty_of_isSelfAdjoint`; (3) `(M_φ − z)` is not surjective —
`z ∈ σ` (`gappedOperator_spectrum`), and a surjective injective closed operator would be in the
resolvent set (`closed_bijective_boundedInverse` + `gappedOperator_isClosed`), a contradiction.
Together with `gappedOperator_pointSpectrum = {0}` this completes the spectral decomposition
`σ = {0} ⊔ [Δ, ∞)`: a point eigenvalue at the bottom, continuous spectrum above the gap. -/
theorem gappedOperator_continuousSpectrum (Δ : ℝ) (hΔ : 0 < Δ) :
    (gappedOperator Δ).continuousSpectrum = {z : ℂ | z.im = 0 ∧ Δ ≤ z.re} := by
  refine Set.Subset.antisymm (gappedOperator_continuousSpectrum_subset Δ hΔ) ?_
  rintro z ⟨hzim, hzre⟩
  -- `z ≠ 0`: `z.re ≥ Δ > 0`.
  have hzne : z ≠ 0 := by
    intro h; rw [h] at hzre; simp at hzre; linarith
  refine ⟨?_, ?_, ?_⟩
  · -- Conjunct 1: `z ∉ pointSpectrum = {0}`.
    rw [gappedOperator_pointSpectrum]
    simp only [Set.mem_singleton_iff]
    exact hzne
  · -- Conjunct 2: dense range. Orthogonal complement is trivial.
    rw [dense_iff_closure_eq]
    set K := LinearMap.range ((gappedOperator Δ).shiftByScalar z)
    have hK_orth : Kᗮ = ⊥ := by
      rw [Submodule.eq_bot_iff]
      intro yv hyv
      refine gappedOperator_range_orthogonal_eq_zero Δ hΔ z hzim hzne yv (fun v => ?_)
      exact (K.mem_orthogonal yv).mp hyv _ (LinearMap.mem_range.mpr ⟨v, rfl⟩)
    have hcl_orth : K.topologicalClosureᗮ = ⊥ := by
      rw [Submodule.orthogonal_closure]; exact hK_orth
    haveI : CompleteSpace K.topologicalClosure := isClosed_closure.completeSpace_coe
    have hcl_top : K.topologicalClosure = ⊤ := Submodule.orthogonal_eq_bot_iff.mp hcl_orth
    have h := SetLike.ext'_iff.mp hcl_top
    simp only [Submodule.topologicalClosure_coe, Submodule.top_coe] at h
    exact h
  · -- Conjunct 3: not surjective. `z ∈ σ`, but injective + surjective + closed ⇒ resolvent.
    intro hsurj
    -- Injectivity from `z ∉ pointSpectrum`.
    have hinj : Function.Injective ((gappedOperator Δ).shiftByScalar z) := by
      rw [injective_iff_map_eq_zero]
      intro v hv
      by_contra hvne
      have : z ∈ (gappedOperator Δ).pointSpectrum := ⟨v, hvne, hv⟩
      rw [gappedOperator_pointSpectrum, Set.mem_singleton_iff] at this
      exact hzne this
    -- `z ∈ resolventSet` from closed + bijective.
    have hres : z ∈ (gappedOperator Δ).resolventSet :=
      ⟨⟨hinj, hsurj⟩,
        closed_bijective_boundedInverse (gappedOperator Δ) z (gappedOperator_isClosed Δ) hinj hsurj⟩
    -- But `z ∈ σ = resolventSetᶜ`.
    have hspec : z ∈ (gappedOperator Δ).spectrum := by
      rw [gappedOperator_spectrum Δ hΔ]
      exact Or.inr ⟨hzim, hzre⟩
    exact hspec hres

#check @essRange_gapSymbol
#check @gappedOperator
#check @gappedOperator_spectrum
#check @gappedOperator_has_gap
#check @gappedOperator_zero_mem_pointSpectrum
#check @gappedOperator_pointSpectrum
#check @gappedOperator_continuousSpectrum_subset
#check @gappedOperator_isClosed
#check @gappedOperator_continuousSpectrum
#print axioms gappedOperator_continuousSpectrum

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards (s637): a multiplication operator with an exact mass gap `Δ`,
-- `σ = {0} ∪ [Δ, ∞)`, sorry-free, a concrete instantiation of the s635 spectral theorem.
-- Axiom-clean (`[propext, Classical.choice, Quot.sound]`, verified by `#print axioms`).
namespace PhysProof
assert_no_sorry UnboundedOperator.essRange_gapSymbol
assert_no_sorry UnboundedOperator.gappedOperator_spectrum
assert_no_sorry UnboundedOperator.gappedOperator_has_gap
assert_no_sorry UnboundedOperator.gappedOperator_zero_mem_pointSpectrum
assert_no_sorry UnboundedOperator.gappedOperator_pointSpectrum
assert_no_sorry UnboundedOperator.gappedOperator_continuousSpectrum_subset
assert_no_sorry UnboundedOperator.gappedOperator_isClosed
assert_no_sorry UnboundedOperator.gappedOperator_continuousSpectrum
end PhysProof
-- ============================================================
