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
import PhysProof.Analysis.UnboundedOperator.UnboundedMultiplicationSpectrum
import PhysProof.Analysis.UnboundedOperator.PositionOperatorSpectrum
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic

open MeasureTheory Complex Set Metric
open scoped ENNReal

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

#check @essRange_gapSymbol
#check @gappedOperator
#check @gappedOperator_spectrum
#check @gappedOperator_has_gap
#check @gappedOperator_zero_mem_pointSpectrum
#check @gappedOperator_pointSpectrum
#check @gappedOperator_continuousSpectrum_subset
#check @gappedOperator_isClosed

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
end PhysProof
-- ============================================================
