import Mathlib.Analysis.Analytic.Uniqueness
import Mathlib.Analysis.Complex.Convex
import Mathlib.Analysis.Convex.PathConnected
import PhysProof.Analysis.ComplexAnalysis.ForwardConeLaplace
import PhysProof.Analysis.Measure.GaussianCylindrical
import PhysProof.Util.AssertPureKernel

/-!
# Forward-cone Laplace transforms determine the measure

`ForwardConeLaplace` builds, for a finite positive measure `μ` on `ℝ⁴` carried by the closed
forward cone `V̄⁺`, the transform `coneLaplace μ z = ∫ exp (i ∑ᵢ qᵢ zᵢ) dμ(q)`, holomorphic on
the open forward tube and continuous up to the real boundary. It proves no uniqueness
statement. This module proves that the transform determines `μ`, from three kinds of data:

* `coneLaplace_realPoint_eq_dotProduct`: at a real point `x` the transform is the
  characteristic function `∫ exp (i x·q) dμ(q)` (no hypothesis on `μ`).
* `measure_eq_of_coneLaplace_eqOn_forwardTube`: two finite measures carried by `V̄⁺` whose
  transforms agree on the open forward tube are equal. Proof: the boundary limit
  `tendsto_coneLaplace_approach` along `x + iε(1, 0, 0, 0)`, `ε → 0⁺`, transfers the agreement to
  every real point; there the transforms are characteristic functions, and the in-house
  `GaussianCylindrical.measure_ext_of_dotProduct` (Mathlib's `Measure.ext_of_charFun`) gives
  `μ = ν`. The intermediate `measure_eq_of_eq_on_approach` needs agreement only on the points
  `x + iε(1, 0, 0, 0)`, `x ∈ ℝ⁴`, `ε > 0`.
* `coneLaplace_eqOn_forwardTube_of_euclidean`: agreement at the Euclidean points
  `euclideanPoint y = i·y`, for every `y` in the open cone, implies agreement on the whole
  open tube. At these points the transform is the real Laplace transform
  `∫ exp (-∑ᵢ qᵢ yᵢ) dμ(q)` (`coneLaplace_euclideanPoint`). The points `i·y` form a totally real
  subset of the tube, so no neighbourhood in `ℂ⁴` is given. Through a tube point
  `z = x + i·y` runs the complex line `w ↦ i·y + w·x`: it passes through `z` at `w = 1`, its
  imaginary axis `w = is` consists of the Euclidean points `i·(y + s·x)`, and a strip
  `|Im w| < δ` stays inside the tube. The strip is convex, hence preconnected, and the
  one-variable identity theorem (`AnalyticOnNhd.eqOn_of_preconnected_of_frequently_eq`) applied
  to `analyticOnNhd_coneLaplace_line` gives agreement at `w = 1`.
* `measure_eq_of_euclideanLaplace_eq` and `measure_eq_of_realLaplace_eq`: hence Euclidean data
  alone determine `μ`; in real form, `∫ exp (-q·y) dμ = ∫ exp (-q·y) dν` for every `y` in the
  open cone implies `μ = ν` (here `q·y = ∑ᵢ qᵢ yᵢ`, the all-plus pairing of the parent module).
* `measure_eq_of_schwinger_eq`: the Schwinger slice suffices too. Agreement at the points
  `(iτ, x₁, x₂, x₃)` with `τ > 0` and `x₁, x₂, x₃` real, where the transform is
  `∫ exp (-q₀τ + i(q₁x₁ + q₂x₂ + q₃x₃)) dμ(q)`, implies `μ = ν`. Proof: the identity theorem in
  `z₀` on the upper half-plane, then the boundary limit.

**Classical content.** This is the uniqueness half of the standard finite-measure correspondence
between cone-supported measures and their tube transforms: Lévy's uniqueness theorem for
characteristic functions, plus the identity theorem on a totally real set
(Streater–Wightman, *PCT, Spin and Statistics, and All That*, ch. 2–3; Reed–Simon II, ch. IX).
For a vector `ψ` in a representation with joint energy-momentum spectrum in `V̄⁺`, the spectral
measure `⟨ψ, E(·) ψ⟩` is a finite measure of this kind and `coneLaplace` at `(iτ, x⃗)` is the
Euclidean amplitude `⟨ψ, e^{-τH + iP·x} ψ⟩`; that identification is not formalized here. In that
reading `measure_eq_of_schwinger_eq` is the finite-measure core of "Schwinger data determine
Wightman data".

**What is not claimed.**
* Only finite positive measures carried by the closed cone, in the parent module's all-plus
  pairing `exp (i ∑ qᵢ zᵢ)`. No tempered distributions, no infinite-mass Källén–Lehmann
  measures, no boundary values in `S'`.
* Uniqueness only: no inversion formula, no continuity or stability estimate for the inverse
  map, no characterization of which functions on the tube are transforms.
* The Euclidean hypotheses quantify over the whole open cone (or, for the Schwinger slice, over
  all `τ > 0` and all real `x⃗`). Data on the imaginary time axis alone do not suffice
  (`timeAxis_uniqueness_false`). That control does not show that the whole open cone is needed,
  and this is not claimed: the map `y ↦ ∫ exp (-q·y) dμ(q)` is real-analytic on the open cone,
  so agreement on any nonempty open subset of it already forces `μ = ν` (standard, not
  formalized here). Smaller sufficient data sets are not explored.
* No Osterwalder–Schrader axiom, reflection positivity or reconstruction appears. Nothing here
  identifies the Schwinger or Wightman functions of a `WightmanTheory` or `OSTheory` with the
  transform of a spectral measure. The module retires no axiom, in particular not
  `wightman_forward_tube_analyticity_axiom`, and discharges no sorry. The W3 restatement
  (`ForwardConeLaplaceW3`-style, under `∀ᵐ q ∂μ, q ∈ forwardLightCone`) belongs in a later
  Physics bridge and is not provided.
* One complex 4-vector variable only (a two-point function in its difference variable).

**Controls.**
* `timeAxis_uniqueness_false`: the unit masses at `(1, 0, 0, 0)` and `(1, 1/2, 0, 0)`, both in
  the closed cone, have equal transforms at every point `iτ(1, 0, 0, 0)`, `τ > 0` (both equal
  `e^{-τ}`), but differ; so Euclidean data on the time axis alone do not determine the
  measure. `exists_euclidean_separating` derives from the main theorem that some `i·y` with `y`
  in the open cone separates them, and `euclidean_separating_values` exhibits one:
  `y = (1, -1/2, 0, 0)` gives `e⁻¹` against `e^{-3/4}`.
* `support_hypothesis_load_bearing_uniqueness`: dropping the cone-support hypothesis on one of
  the two measures breaks `measure_eq_of_coneLaplace_eqOn_forwardTube`. The witness is the
  zero measure against `pastHeavy = ∑ₙ 2⁻ⁿ δ_(-n², 0, 0, 0)` (mass 2, carried by the backward
  cone). The defining integral of `pastHeavy` diverges at every tube point, where Lean's
  Bochner integral is `0`, so both transforms vanish on the tube. This refutes the statement as
  written in the Bochner convention; it says nothing about conventions that would assign the
  divergent integral another value.
-/

noncomputable section
open MeasureTheory Set Filter
open scoped Topology

namespace PhysProof.ForwardConeLaplaceUniqueness

open PhysProof.ForwardConeLaplace

/-! ### Real boundary values are characteristic functions -/

/-- **The real boundary value is a characteristic function.** At a real point `x` the
transform is `∫ exp (i x·q) dμ(q)`, in the dot-product form used by
`GaussianCylindrical.measure_ext_of_dotProduct`. No hypothesis on `μ`. -/
theorem coneLaplace_realPoint_eq_dotProduct (μ : Measure (Fin 4 → ℝ)) (x : Fin 4 → ℝ) :
    coneLaplace μ (realPoint x) =
      ∫ q, Complex.exp (Complex.I * ((x ⬝ᵥ q : ℝ) : ℂ)) ∂μ := by
  unfold coneLaplace
  congr 1
  funext q
  simp only [phase, realPoint, dotProduct]
  congr 2
  push_cast
  exact Finset.sum_congr rfl fun i _ => mul_comm _ _

/-- The points `x + iε(1, 0, 0, 0)` with `ε > 0` lie in the open forward tube. -/
theorem approach_timeDir_mem_forwardTube {ε : ℝ} (hε : 0 < ε) (x : Fin 4 → ℝ) :
    approach timeDir ε x ∈ forwardTube := by
  rw [mem_forwardTube_iff, imPart_approach, margin, spatialNorm]
  simp [timeDir, hε]

/-! ### Uniqueness from tube values -/

/-- **Uniqueness from values just above the real points.** Two finite measures carried by the
closed cone whose transforms agree at every `x + iε(1, 0, 0, 0)`, `x ∈ ℝ⁴`, `ε > 0`, are equal.
The boundary limit `ε → 0⁺` gives equal characteristic functions. -/
theorem measure_eq_of_eq_on_approach {μ ν : Measure (Fin 4 → ℝ)}
    [IsFiniteMeasure μ] [IsFiniteMeasure ν]
    (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone) (hν : ∀ᵐ q ∂ν, q ∈ closedForwardCone)
    (h : ∀ (x : Fin 4 → ℝ) (ε : ℝ), 0 < ε →
      coneLaplace μ (approach timeDir ε x) = coneLaplace ν (approach timeDir ε x)) :
    μ = ν := by
  refine GaussianCylindrical.measure_ext_of_dotProduct μ ν fun t => ?_
  rw [← coneLaplace_realPoint_eq_dotProduct, ← coneLaplace_realPoint_eq_dotProduct]
  have h1 := (tendsto_coneLaplace_approach μ hμ timeDir_mem t).mono_left
    (nhdsWithin_mono _ Ioi_subset_Ici_self)
  have h2 := (tendsto_coneLaplace_approach ν hν timeDir_mem t).mono_left
    (nhdsWithin_mono _ Ioi_subset_Ici_self)
  have h3 : Tendsto (fun ε => coneLaplace μ (approach timeDir ε t)) (𝓝[>] 0)
      (𝓝 (coneLaplace ν (realPoint t))) :=
    h2.congr' (eventually_nhdsWithin_of_forall fun ε hε => (h t ε hε).symm)
  exact tendsto_nhds_unique h1 h3

/-- **Tube values determine the measure.** Two finite measures carried by the closed forward
cone whose transforms agree on the open forward tube are equal. Both support hypotheses are
used (through the boundary limit); `support_hypothesis_load_bearing_uniqueness` shows that
dropping one of them makes the statement as written false in Lean's Bochner convention, where a
divergent integral is `0`. That refutation does not show the support hypothesis is needed when
the defining integrals converge. -/
theorem measure_eq_of_coneLaplace_eqOn_forwardTube {μ ν : Measure (Fin 4 → ℝ)}
    [IsFiniteMeasure μ] [IsFiniteMeasure ν]
    (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone) (hν : ∀ᵐ q ∂ν, q ∈ closedForwardCone)
    (h : EqOn (coneLaplace μ) (coneLaplace ν) forwardTube) : μ = ν :=
  measure_eq_of_eq_on_approach hμ hν fun x _ hε => h (approach_timeDir_mem_forwardTube hε x)

/-! ### The one-variable identity theorem along a real segment -/

/-- Two analytic functions on a preconnected open set `U ⊆ ℂ` that agree at the points
`w₀ + s·d` for all real `s` near `0` (with `w₀ ∈ U`, `d ≠ 0`) agree on `U`. -/
theorem eqOn_of_eventually_eq_along {f g : ℂ → ℂ} {U : Set ℂ}
    (hf : AnalyticOnNhd ℂ f U) (hg : AnalyticOnNhd ℂ g U) (hU : IsPreconnected U)
    {w₀ d : ℂ} (hw₀ : w₀ ∈ U) (hd : d ≠ 0)
    (h : ∀ᶠ s : ℝ in 𝓝 0, f (w₀ + s * d) = g (w₀ + s * d)) : EqOn f g U := by
  refine hf.eqOn_of_preconnected_of_frequently_eq hg hU hw₀ ?_
  have hmap : Tendsto (fun s : ℝ => w₀ + s * d) (𝓝[≠] 0) (𝓝[≠] w₀) := by
    refine tendsto_nhdsWithin_iff.2 ⟨?_, ?_⟩
    · have hc : Continuous (fun s : ℝ => w₀ + s * d) := by fun_prop
      simpa using (hc.tendsto 0).mono_left nhdsWithin_le_nhds
    · exact eventually_nhdsWithin_of_forall fun s hs => by simpa [hd] using hs
  exact hmap.frequently (h.filter_mono nhdsWithin_le_nhds).frequently

/-! ### Euclidean points -/

/-- The Euclidean point `i·y = (i y₀, i y₁, i y₂, i y₃)`. -/
def euclideanPoint (y : Fin 4 → ℝ) : Fin 4 → ℂ := fun i => (y i : ℂ) * Complex.I

theorem imPart_euclideanPoint (y : Fin 4 → ℝ) : imPart (euclideanPoint y) = y := by
  ext i
  simp [imPart, euclideanPoint]

/-- `i·y` lies in the open tube exactly when `y` lies in the open forward cone. -/
theorem euclideanPoint_mem_forwardTube_iff (y : Fin 4 → ℝ) :
    euclideanPoint y ∈ forwardTube ↔ 0 < y 0 ∧ minkowskiSq y < 0 := by
  rw [mem_forwardTube_iff, imPart_euclideanPoint, open_cone_iff]

/-- At a Euclidean point the transform is the real Laplace transform
`∫ exp (-∑ᵢ qᵢ yᵢ) dμ(q)`. (If that integrand is not integrable both sides are `0`.) -/
theorem coneLaplace_euclideanPoint (μ : Measure (Fin 4 → ℝ)) (y : Fin 4 → ℝ) :
    coneLaplace μ (euclideanPoint y) = ((∫ q, Real.exp (-∑ i, q i * y i) ∂μ : ℝ) : ℂ) := by
  rw [coneLaplace, ← integral_complex_ofReal]
  congr 1
  funext q
  rw [phase, Complex.ofReal_exp]
  congr 1
  simp only [euclideanPoint, Fin.sum_univ_four]
  push_cast
  linear_combination ((q 0 : ℂ) * y 0 + (q 1 : ℂ) * y 1 + (q 2 : ℂ) * y 2 + (q 3 : ℂ) * y 3) *
    Complex.I_sq

/-- Imaginary part along the line `w ↦ i·y + w·x` (`x` real): `y + (Im w)·x`. -/
theorem imPart_line (y x : Fin 4 → ℝ) (w : ℂ) :
    imPart (euclideanPoint y + w • realPoint x) = y + w.im • x := by
  ext i
  simp [imPart, euclideanPoint, realPoint]

/-! ### From Euclidean data to the whole tube -/

/-- **Euclidean data determine the tube values.** If the transforms of two finite measures
carried by the closed cone agree at `i·y` for every `y` in the open forward cone, they agree on
the whole open forward tube. The hypothesis cannot be cut down to the time axis
(`timeAxis_uniqueness_false`). -/
theorem coneLaplace_eqOn_forwardTube_of_euclidean {μ ν : Measure (Fin 4 → ℝ)}
    [IsFiniteMeasure μ] [IsFiniteMeasure ν]
    (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone) (hν : ∀ᵐ q ∂ν, q ∈ closedForwardCone)
    (h : ∀ y : Fin 4 → ℝ, 0 < y 0 → minkowskiSq y < 0 →
      coneLaplace μ (euclideanPoint y) = coneLaplace ν (euclideanPoint y)) :
    EqOn (coneLaplace μ) (coneLaplace ν) forwardTube := by
  intro z hz
  set y := imPart z with hy_def
  set x : Fin 4 → ℝ := fun i => (z i).re with hx_def
  -- `z` is the point `w = 1` of the line `w ↦ i·y + w·x`.
  have hz_eq : euclideanPoint y + (1 : ℂ) • realPoint x = z := by
    ext i
    simp only [euclideanPoint, realPoint, Pi.add_apply, Pi.smul_apply, smul_eq_mul, one_mul,
      hy_def, hx_def, imPart]
    rw [add_comm]
    exact Complex.re_add_im (z i)
  -- A real interval `(-δ, δ)` of parameters `s` keeps `y + s·x` in the open cone.
  have hy : 0 < margin y := (mem_forwardTube_iff z).1 hz
  have hopen : IsOpen {s : ℝ | 0 < margin (y + s • x)} :=
    isOpen_lt continuous_const (continuous_margin.comp (by fun_prop))
  obtain ⟨δ, hδ, hball⟩ := Metric.isOpen_iff.1 hopen 0 (by simpa using hy)
  -- The strip `|Im w| < δ` lies in the line's tube domain and is convex.
  set V : Set ℂ := Complex.imLm ⁻¹' Ioo (-δ) δ with hV_def
  have hVmem : ∀ w : ℂ, w ∈ V ↔ |w.im| < δ := by
    intro w
    simp [hV_def, abs_lt]
  have hVU : V ⊆ {w | euclideanPoint y + w • realPoint x ∈ forwardTube} := by
    intro w hw
    have hs : w.im ∈ Metric.ball (0 : ℝ) δ := by
      simpa [Real.dist_eq] using (hVmem w).1 hw
    show euclideanPoint y + w • realPoint x ∈ forwardTube
    rw [mem_forwardTube_iff, imPart_line]
    exact hball hs
  have hVc : IsPreconnected V :=
    ((convex_Ioo (-δ) δ).linear_preimage Complex.imLm).isPreconnected
  have h0 : (0 : ℂ) ∈ V := (hVmem 0).2 (by simpa using hδ)
  have h1 : (1 : ℂ) ∈ V := (hVmem 1).2 (by simpa using hδ)
  have hEq := eqOn_of_eventually_eq_along
    ((analyticOnNhd_coneLaplace_line μ hμ (euclideanPoint y) (realPoint x)).mono hVU)
    ((analyticOnNhd_coneLaplace_line ν hν (euclideanPoint y) (realPoint x)).mono hVU)
    hVc h0 Complex.I_ne_zero ?_ h1
  · rw [← hz_eq]
    exact hEq
  · -- On the imaginary axis `w = is` the line meets the Euclidean points `i·(y + s·x)`.
    filter_upwards [Metric.ball_mem_nhds (0 : ℝ) hδ] with s hs
    have hpt : euclideanPoint y + ((0 : ℂ) + (s : ℂ) * Complex.I) • realPoint x =
        euclideanPoint (y + s • x) := by
      ext i
      simp only [euclideanPoint, realPoint, Pi.add_apply, Pi.smul_apply, smul_eq_mul, zero_add]
      push_cast
      ring
    rw [hpt]
    have hm : 0 < margin (y + s • x) := hball hs
    exact h _ ((open_cone_iff _).2 hm).1 ((open_cone_iff _).2 hm).2

/-- **Euclidean data determine the measure.** Two finite measures carried by the closed forward
cone whose transforms agree at `i·y` for every `y` in the open forward cone are equal. -/
theorem measure_eq_of_euclideanLaplace_eq {μ ν : Measure (Fin 4 → ℝ)}
    [IsFiniteMeasure μ] [IsFiniteMeasure ν]
    (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone) (hν : ∀ᵐ q ∂ν, q ∈ closedForwardCone)
    (h : ∀ y : Fin 4 → ℝ, 0 < y 0 → minkowskiSq y < 0 →
      coneLaplace μ (euclideanPoint y) = coneLaplace ν (euclideanPoint y)) :
    μ = ν :=
  measure_eq_of_coneLaplace_eqOn_forwardTube hμ hν
    (coneLaplace_eqOn_forwardTube_of_euclidean hμ hν h)

/-- **Real form: the multivariate Laplace transform on the open cone determines the measure.**
For finite measures carried by the closed forward cone, equal integrals of `exp (-∑ᵢ qᵢ yᵢ)` for
every `y` in the open forward cone imply `μ = ν`. -/
theorem measure_eq_of_realLaplace_eq {μ ν : Measure (Fin 4 → ℝ)}
    [IsFiniteMeasure μ] [IsFiniteMeasure ν]
    (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone) (hν : ∀ᵐ q ∂ν, q ∈ closedForwardCone)
    (h : ∀ y : Fin 4 → ℝ, 0 < y 0 → minkowskiSq y < 0 →
      ∫ q, Real.exp (-∑ i, q i * y i) ∂μ = ∫ q, Real.exp (-∑ i, q i * y i) ∂ν) :
    μ = ν :=
  measure_eq_of_euclideanLaplace_eq hμ hν fun y h0 h1 => by
    rw [coneLaplace_euclideanPoint, coneLaplace_euclideanPoint, h y h0 h1]

/-! ### The Schwinger slice `(iτ, x⃗)` -/

/-- The complex line `w ↦ (w, x₁, x₂, x₃)` in the time variable, written through `approach`:
its point `w` is `approach timeDir (Im w) (Re w, x₁, x₂, x₃)`. -/
theorem line_timeDir_eq_approach (x : Fin 4 → ℝ) (w : ℂ) :
    realPoint (Function.update x 0 0) + w • realPoint timeDir =
      approach timeDir w.im (Function.update x 0 w.re) := by
  ext i
  fin_cases i
  · simp [approach, realPoint, timeDir, Complex.re_add_im]
  · simp [approach, realPoint, timeDir]
  · simp [approach, realPoint, timeDir]
  · simp [approach, realPoint, timeDir]

/-- **Schwinger-slice data determine the measure.** Two finite measures carried by the closed
forward cone whose transforms agree at every `(iτ, x₁, x₂, x₃)` with `τ > 0` and `x₁, x₂, x₃`
real (written `approach timeDir τ x` with `x 0 = 0`) are equal. There the transform is
`∫ exp (-q₀τ + i(q₁x₁ + q₂x₂ + q₃x₃)) dμ(q)`. Proof: the identity theorem in `z₀` on the
upper half-plane gives agreement at `(x₀ + iτ, x₁, x₂, x₃)`, then
`measure_eq_of_eq_on_approach`. -/
theorem measure_eq_of_schwinger_eq {μ ν : Measure (Fin 4 → ℝ)}
    [IsFiniteMeasure μ] [IsFiniteMeasure ν]
    (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone) (hν : ∀ᵐ q ∂ν, q ∈ closedForwardCone)
    (h : ∀ x : Fin 4 → ℝ, x 0 = 0 → ∀ τ : ℝ, 0 < τ →
      coneLaplace μ (approach timeDir τ x) = coneLaplace ν (approach timeDir τ x)) :
    μ = ν := by
  refine measure_eq_of_eq_on_approach hμ hν fun x ε hε => ?_
  set U : Set ℂ := {w | 0 < w.im} with hU_def
  have hUL : U ⊆
      {w | realPoint (Function.update x 0 0) + w • realPoint timeDir ∈ forwardTube} := by
    intro w hw
    show realPoint (Function.update x 0 0) + w • realPoint timeDir ∈ forwardTube
    rw [line_timeDir_eq_approach]
    exact approach_timeDir_mem_forwardTube hw _
  have hUc : IsPreconnected U := (convex_halfSpace_im_gt 0).isPreconnected
  have hI : Complex.I ∈ U := by simp [hU_def]
  have hEq := eqOn_of_eventually_eq_along
    ((analyticOnNhd_coneLaplace_line μ hμ (realPoint (Function.update x 0 0))
      (realPoint timeDir)).mono hUL)
    ((analyticOnNhd_coneLaplace_line ν hν (realPoint (Function.update x 0 0))
      (realPoint timeDir)).mono hUL)
    hUc hI Complex.I_ne_zero ?_
    (show ((x 0 : ℂ) + ε * Complex.I) ∈ U by simpa [hU_def] using hε)
  · have h1 := line_timeDir_eq_approach x ((x 0 : ℂ) + ε * Complex.I)
    simp only [Complex.add_re, Complex.ofReal_re, Complex.mul_re, Complex.I_re,
      Complex.ofReal_im, Complex.I_im, Complex.add_im, Complex.mul_im] at h1
    simp only [mul_zero, sub_zero, mul_one, add_zero, zero_add, Function.update_eq_self] at h1
    rw [← h1]
    exact hEq
  · -- Along `w = i(1 + s)`, `|s| < 1`, the line meets the Schwinger points.
    filter_upwards [Metric.ball_mem_nhds (0 : ℝ) one_pos] with s hs
    have hs' : 0 < 1 + s := by
      have := abs_lt.1 (by simpa [Real.dist_eq] using hs : |s| < 1)
      linarith
    have h1 := line_timeDir_eq_approach x (Complex.I + (s : ℂ) * Complex.I)
    have hre : (Complex.I + (s : ℂ) * Complex.I).re = 0 := by simp
    have him : (Complex.I + (s : ℂ) * Complex.I).im = 1 + s := by simp
    rw [hre, him] at h1
    show coneLaplace μ _ = coneLaplace ν _
    rw [h1]
    exact h _ (by simp) _ hs'

/-! ### Controls -/

/-- The tilted cone point `(1, 1/2, 0, 0)`: the same energy as `(1, 0, 0, 0)`, nonzero
spatial momentum. -/
def tiltedMomentum : Fin 4 → ℝ := ![1, 1 / 2, 0, 0]

theorem tiltedMomentum_mem : tiltedMomentum ∈ closedForwardCone := by
  refine ⟨by simp [tiltedMomentum], ?_⟩
  simp [tiltedMomentum, minkowskiSq]
  norm_num

theorem timeDir_ne_tiltedMomentum : timeDir ≠ tiltedMomentum := by
  intro h
  have := congrFun h 1
  simp [timeDir, tiltedMomentum] at this

theorem dirac_timeDir_ne_dirac_tiltedMomentum :
    Measure.dirac timeDir ≠ Measure.dirac tiltedMomentum := by
  intro h
  have := congrArg (fun m : Measure (Fin 4 → ℝ) => m {timeDir}) h
  simp [Measure.dirac_apply' _ (measurableSet_singleton _), timeDir_ne_tiltedMomentum.symm]
    at this

/-- On the imaginary time axis `iτ(1, 0, 0, 0)` the two unit masses have the same transform:
both see only the energy `q₀ = 1`. -/
theorem coneLaplace_timeAxis_eq (τ : ℝ) :
    coneLaplace (Measure.dirac timeDir) (euclideanPoint (τ • timeDir)) =
      coneLaplace (Measure.dirac tiltedMomentum) (euclideanPoint (τ • timeDir)) := by
  rw [coneLaplace_dirac, coneLaplace_dirac, phase, phase]
  simp [euclideanPoint, timeDir, tiltedMomentum, Fin.sum_univ_four]

/-- **Control: imaginary-time-axis data do not determine the measure.** The variant of
`measure_eq_of_euclideanLaplace_eq` with the Euclidean hypothesis restricted to the points
`iτ(1, 0, 0, 0)`, `τ > 0`, is false: the unit masses at `(1, 0, 0, 0)` and `(1, 1/2, 0, 0)`
agree there and differ. -/
theorem timeAxis_uniqueness_false :
    ¬ ∀ (μ ν : Measure (Fin 4 → ℝ)) [IsFiniteMeasure μ] [IsFiniteMeasure ν],
      (∀ᵐ q ∂μ, q ∈ closedForwardCone) → (∀ᵐ q ∂ν, q ∈ closedForwardCone) →
      (∀ τ : ℝ, 0 < τ → coneLaplace μ (euclideanPoint (τ • timeDir)) =
        coneLaplace ν (euclideanPoint (τ • timeDir))) → μ = ν := by
  intro h
  exact dirac_timeDir_ne_dirac_tiltedMomentum
    (h _ _ (ae_dirac_mem timeDir_mem) (ae_dirac_mem tiltedMomentum_mem)
      fun τ _ => coneLaplace_timeAxis_eq τ)

/-- The main theorem in use: some Euclidean point `i·y`, `y` in the open cone, separates the
two unit masses that the time axis cannot separate. -/
theorem exists_euclidean_separating :
    ∃ y : Fin 4 → ℝ, 0 < y 0 ∧ minkowskiSq y < 0 ∧
      coneLaplace (Measure.dirac timeDir) (euclideanPoint y) ≠
        coneLaplace (Measure.dirac tiltedMomentum) (euclideanPoint y) := by
  by_contra hc
  push Not at hc
  exact dirac_timeDir_ne_dirac_tiltedMomentum
    (measure_eq_of_euclideanLaplace_eq (ae_dirac_mem timeDir_mem)
      (ae_dirac_mem tiltedMomentum_mem) hc)

/-- The direction `(1, -1/2, 0, 0)` of the open cone. -/
def tiltedDirection : Fin 4 → ℝ := ![1, -1 / 2, 0, 0]

theorem tiltedDirection_mem : 0 < tiltedDirection 0 ∧ minkowskiSq tiltedDirection < 0 := by
  refine ⟨by simp [tiltedDirection], ?_⟩
  simp [tiltedDirection, minkowskiSq]
  norm_num

/-- An explicit separating Euclidean point: at `i(1, -1/2, 0, 0)` the transforms are `e⁻¹` and
`e^{-3/4}`. -/
theorem euclidean_separating_values :
    coneLaplace (Measure.dirac timeDir) (euclideanPoint tiltedDirection) =
        (Real.exp (-1) : ℂ) ∧
      coneLaplace (Measure.dirac tiltedMomentum) (euclideanPoint tiltedDirection) =
        (Real.exp (-(3 / 4)) : ℂ) := by
  constructor
  · rw [coneLaplace_euclideanPoint]
    simp [integral_dirac, timeDir, tiltedDirection, Fin.sum_univ_four]
  · rw [coneLaplace_euclideanPoint]
    simp [integral_dirac, tiltedMomentum, tiltedDirection, Fin.sum_univ_four]
    norm_num

example : Real.exp (-1) ≠ Real.exp (-(3 / 4)) := by
  rw [Ne, Real.exp_eq_exp]
  norm_num

/-- `pastHeavy = ∑ₙ 2⁻ⁿ δ_(-n², 0, 0, 0)`: the image of the parent module's `heavyTail` under
`q ↦ -q`, a finite measure (mass 2) carried by the backward cone. -/
def pastHeavy : Measure (Fin 4 → ℝ) := heavyTail.map (fun q => -q)

instance isFiniteMeasure_pastHeavy : IsFiniteMeasure pastHeavy := by
  unfold pastHeavy
  infer_instance

theorem pastHeavy_univ : pastHeavy univ = 2 := by
  rw [pastHeavy, Measure.map_apply measurable_neg MeasurableSet.univ, preimage_univ,
    heavyTail_univ]

theorem phase_neg (q : Fin 4 → ℝ) (z : Fin 4 → ℂ) : phase (-q) z = phase q (-z) := by
  simp [phase]

/-- For `Im z₀ > 0` the integrand `q ↦ exp (i q·(-z))` is not `heavyTail`-integrable: on the
atoms `(n², 0, 0, 0)` its modulus is `exp (n² Im z₀)`, the same as along the past-side approach
of `not_integrable_heavyTail_past`. -/
theorem not_integrable_phase_neg_heavyTail {z : Fin 4 → ℂ} (hz : 0 < (z 0).im) :
    ¬ Integrable (fun q => phase q (-z)) heavyTail := by
  intro hi
  apply not_integrable_heavyTail_past (neg_neg_of_pos hz)
  refine hi.norm.mono' (continuous_phase_left _).aestronglyMeasurable ?_
  rw [heavyTail, Measure.ae_sum_iff]
  intro n
  refine Measure.ae_smul_measure ?_ _
  rw [ae_dirac_eq]
  refine Filter.eventually_pure.2 ?_
  rw [norm_phase, norm_phase]
  simp [heavyPoint, imPart, approach, timeDir, Fin.sum_univ_four]

/-- The defining integral of `coneLaplace pastHeavy` diverges at every tube point, so in the
Bochner convention the transform is `0` on the whole open tube. -/
theorem coneLaplace_pastHeavy_eq_zero {z : Fin 4 → ℂ} (hz : z ∈ forwardTube) :
    coneLaplace pastHeavy z = 0 := by
  rw [coneLaplace, pastHeavy, integral_map measurable_neg.aemeasurable
    (continuous_phase_left z).aestronglyMeasurable]
  simp_rw [phase_neg]
  exact integral_undef (not_integrable_phase_neg_heavyTail hz.1)

/-- **Control: the cone-support hypothesis is load-bearing for uniqueness.** Keeping it for `μ`
but dropping it for `ν`, `measure_eq_of_coneLaplace_eqOn_forwardTube` is false: the zero
measure and `pastHeavy` both have transform `0` on the open tube (the latter by the Bochner
convention for its divergent integral) and differ. -/
theorem support_hypothesis_load_bearing_uniqueness :
    ¬ ∀ (μ ν : Measure (Fin 4 → ℝ)) [IsFiniteMeasure μ] [IsFiniteMeasure ν],
      (∀ᵐ q ∂μ, q ∈ closedForwardCone) →
      EqOn (coneLaplace μ) (coneLaplace ν) forwardTube → μ = ν := by
  intro h
  have hEq : EqOn (coneLaplace 0) (coneLaplace pastHeavy) forwardTube := fun z hz => by
    rw [coneLaplace_pastHeavy_eq_zero hz]
    simp [coneLaplace]
  have h0 := h 0 pastHeavy (by simp) hEq
  have := congrArg (fun m : Measure (Fin 4 → ℝ) => m univ) h0
  simp [pastHeavy_univ] at this

/-! ### Instances -/

/-- A massless instance of the Euclidean-uniqueness theorem: a unit null mass is determined
among cone measures by its Euclidean transform. -/
example (ν : Measure (Fin 4 → ℝ)) [IsFiniteMeasure ν] (hν : ∀ᵐ q ∂ν, q ∈ closedForwardCone)
    (h : ∀ y : Fin 4 → ℝ, 0 < y 0 → minkowskiSq y < 0 →
      ∫ q, Real.exp (-∑ i, q i * y i) ∂ν = Real.exp (-(y 0 + y 1))) :
    ν = Measure.dirac nullMomentum := by
  refine measure_eq_of_realLaplace_eq hν (ae_dirac_mem nullMomentum_mem.1) fun y h0 h1 => ?_
  rw [h y h0 h1, integral_dirac]
  simp [nullMomentum, Fin.sum_univ_four]

example : euclideanPoint timeDir ∈ forwardTube :=
  (euclideanPoint_mem_forwardTube_iff _).2 ⟨by simp [timeDir], by simp [timeDir, minkowskiSq]⟩

#check @coneLaplace_realPoint_eq_dotProduct
#check @measure_eq_of_coneLaplace_eqOn_forwardTube
#check @coneLaplace_eqOn_forwardTube_of_euclidean
#check @measure_eq_of_euclideanLaplace_eq
#check @measure_eq_of_realLaplace_eq
#check @measure_eq_of_schwinger_eq
#check @timeAxis_uniqueness_false
#check @support_hypothesis_load_bearing_uniqueness

assert_pure_kernel coneLaplace_realPoint_eq_dotProduct
assert_pure_kernel approach_timeDir_mem_forwardTube
assert_pure_kernel measure_eq_of_eq_on_approach
assert_pure_kernel measure_eq_of_coneLaplace_eqOn_forwardTube
assert_pure_kernel eqOn_of_eventually_eq_along
assert_pure_kernel imPart_euclideanPoint
assert_pure_kernel euclideanPoint_mem_forwardTube_iff
assert_pure_kernel coneLaplace_euclideanPoint
assert_pure_kernel imPart_line
assert_pure_kernel coneLaplace_eqOn_forwardTube_of_euclidean
assert_pure_kernel measure_eq_of_euclideanLaplace_eq
assert_pure_kernel measure_eq_of_realLaplace_eq
assert_pure_kernel line_timeDir_eq_approach
assert_pure_kernel measure_eq_of_schwinger_eq
assert_pure_kernel tiltedMomentum_mem
assert_pure_kernel timeDir_ne_tiltedMomentum
assert_pure_kernel dirac_timeDir_ne_dirac_tiltedMomentum
assert_pure_kernel coneLaplace_timeAxis_eq
assert_pure_kernel timeAxis_uniqueness_false
assert_pure_kernel exists_euclidean_separating
assert_pure_kernel tiltedDirection_mem
assert_pure_kernel euclidean_separating_values
assert_pure_kernel pastHeavy_univ
assert_pure_kernel phase_neg
assert_pure_kernel not_integrable_phase_neg_heavyTail
assert_pure_kernel coneLaplace_pastHeavy_eq_zero
assert_pure_kernel support_hypothesis_load_bearing_uniqueness

#print axioms coneLaplace_realPoint_eq_dotProduct
#print axioms measure_eq_of_coneLaplace_eqOn_forwardTube
#print axioms coneLaplace_eqOn_forwardTube_of_euclidean
#print axioms measure_eq_of_euclideanLaplace_eq
#print axioms measure_eq_of_realLaplace_eq
#print axioms measure_eq_of_schwinger_eq
#print axioms timeAxis_uniqueness_false
#print axioms exists_euclidean_separating
#print axioms euclidean_separating_values
#print axioms support_hypothesis_load_bearing_uniqueness

end PhysProof.ForwardConeLaplaceUniqueness
