import Mathlib.Analysis.Analytic.Uniqueness
import Mathlib.Analysis.Convex.PathConnected
import PhysProof.Analysis.ComplexAnalysis.ForwardConeLaplace
import PhysProof.Analysis.ComplexAnalysis.ForwardConeLaplaceUniqueness
import PhysProof.Util.AssertPureKernel

/-!
# Euclidean Laplace data on an open set of directions determine the measure

`ForwardConeLaplaceUniqueness` proves that, for finite positive measures `μ`, `ν` on `ℝ⁴`
carried by the closed forward cone `V̄⁺`, agreement of the transforms
`coneLaplace μ (i·y) = ∫ exp (-∑ᵢ qᵢ yᵢ) dμ(q)` for **every** `y` in the open forward cone
`V⁺` forces `μ = ν` (`measure_eq_of_euclideanLaplace_eq`). Its header records, as standard and
not formalized there, that agreement on any nonempty open subset of `V⁺` already suffices.
This module proves that statement. Throughout, `μ` and `ν` are finite positive measures on
`ℝ⁴` carried by `V̄⁺`; every theorem below about `coneLaplace μ`, `coneLaplace ν` carries both
the finiteness and the support hypothesis.

* `starConvex_forwardTube`, `isPreconnected_forwardTube`: the open forward tube is star-convex
  about `i·(1, 0, 0, 0)` (`timeI`), hence path-connected and preconnected. The computation is
  `margin (a·e₀ + b·y) = a + b · margin y` for `b ≥ 0` (`margin_smul_add_timeDir`): the
  spatial part of `a·e₀ + b·y` is `b·y⃗`, and the spatial norm is positively homogeneous.
  Full convexity of the tube is not formalized here.
* `coneLaplace_eqOn_imPart_preimage`: if `U` is open, `U ⊆ V⁺`, and the transforms agree at
  `euclideanPoint y = i·y` for every `y ∈ U`, they agree on the open set `{z | Im z ∈ U}` of
  `ℂ⁴`. Proof: the strip argument of `coneLaplace_eqOn_forwardTube_of_euclidean`. Through
  `z = x + i·y` runs the complex line `w ↦ i·y + w·x`; its imaginary axis `w = is` consists of
  the Euclidean points `i·(y + s·x)`, which lie over `U` for `s` near `0` because `U` is open.
  `eqOn_of_eventually_eq_along` needs agreement only for `s` near `0`, so the radius taken
  inside `U` serves the identity theorem, and the cone radius serves the strip
  `|Im w| < δ` on which the line stays in the tube.
* `coneLaplace_eqOn_forwardTube_of_euclidean_open`: for `U` open, **nonempty** and `U ⊆ V⁺`,
  that agreement spreads to the whole open tube: the several-variable identity theorem
  (`AnalyticOnNhd.eqOn_of_preconnected_of_eventuallyEq`) applied to `analyticOnNhd_coneLaplace`
  on the preconnected tube, starting from the neighbourhood `{z | Im z ∈ U}` of `i·y₀`.
* `measure_eq_of_euclideanLaplace_eqOn_open` and, in real form,
  `measure_eq_of_realLaplace_eqOn_open`: `∫ exp (-q·y) dμ = ∫ exp (-q·y) dν` for every `y` in
  a nonempty open `U ⊆ V⁺` implies `μ = ν` (here `q·y = ∑ᵢ qᵢ yᵢ`, the all-plus pairing of
  `ForwardConeLaplace`). The finish is `measure_eq_of_coneLaplace_eqOn_forwardTube`.

**Scope.** Every hypothesis of the parent theorems is kept: finite positive measures, both
carried by the closed cone; the all-plus pairing `exp (i ∑ qᵢ zᵢ)`; one complex 4-vector
variable. Uniqueness only: no inversion formula, no stability estimate. No tempered
distributions, no Osterwalder–Schrader axiom, no identification with the Schwinger functions of
a `WightmanTheory` or `OSTheory`. The module retires no axiom (in particular not
`wightman_forward_tube_analyticity_axiom`), discharges no sorry and does not touch the W3
restatement. The open set `U` must lie inside the open cone; for `y` outside `V⁺` the defining
integral can diverge and the hypothesis would then be about Lean's Bochner value `0`
(`open_set_uniqueness_outside_cone_false`).

**Controls.**
* `open_set_uniqueness_empty_false`: the variant with the nonemptiness hypothesis dropped is
  false. With `U = ∅` the agreement hypothesis is vacuous, and the unit masses at
  `(1, 0, 0, 0)` and `(1, 1/2, 0, 0)` differ (`dirac_timeDir_ne_dirac_tiltedMomentum`).
* `open_set_uniqueness_nonopen_false`: the variant with the openness hypothesis dropped (a
  nonempty set `S ⊆ V⁺`) is false. The witness is the open time ray
  `timeRay = {τ·(1, 0, 0, 0) | τ > 0}`, on which the same two unit masses agree
  (`coneLaplace_timeAxis_eq`), and `interior_timeRay` proves that this ray has empty interior.
  So a set with empty interior can fail; this control does not say which sets with empty
  interior do suffice, and that question is not explored.
* `open_set_uniqueness_outside_cone_false`: the variant with `U ⊆ V⁺` dropped (any nonempty
  open `U`) is false as written. On the half-space `{y | y₀ < 0}` the zero measure and the
  parent module's `heavyTail = ∑ₙ 2⁻ⁿ δ_(n², 0, 0, 0)` both have transform `0`, the latter
  because its defining integral diverges there and Lean's Bochner integral of a non-integrable
  function is `0`. This refutes the statement in that convention only; it says nothing about
  open sets outside the cone on which the defining integrals converge.
* `exists_separating_near_timeDir`: the main theorem in use. For every `r > 0` some `y ∈ V⁺`
  with `dist y (1, 0, 0, 0) < r` (sup-norm distance) separates those two masses, although no
  point of the time ray does (`coneLaplace_timeAxis_eq`). So every open neighbourhood of the
  time direction, however small, contains a separating direction.
-/

noncomputable section
open MeasureTheory Set Filter
open scoped Topology

namespace PhysProof.ForwardConeLaplaceOpenSet

open PhysProof.ForwardConeLaplace PhysProof.ForwardConeLaplaceUniqueness

/-! ### The open cone -/

/-- The open forward cone `V⁺ = {y | 0 < y₀ ∧ -y₀² + y₁² + y₂² + y₃² < 0}`, the set of `y`
with `i·y` in the open tube (`euclideanPoint_mem_forwardTube_iff`). -/
def openForwardCone : Set (Fin 4 → ℝ) := {y | 0 < y 0 ∧ minkowskiSq y < 0}

theorem mem_openForwardCone_iff (y : Fin 4 → ℝ) : y ∈ openForwardCone ↔ 0 < margin y :=
  open_cone_iff y

theorem isOpen_openForwardCone : IsOpen openForwardCone := by
  have h : openForwardCone = {y | 0 < margin y} := by
    ext y
    exact mem_openForwardCone_iff y
  rw [h]
  exact isOpen_lt continuous_const continuous_margin

theorem euclideanPoint_mem_forwardTube {y : Fin 4 → ℝ} (hy : y ∈ openForwardCone) :
    euclideanPoint y ∈ forwardTube :=
  (euclideanPoint_mem_forwardTube_iff y).2 hy

theorem timeDir_mem_openForwardCone : timeDir ∈ openForwardCone :=
  ⟨by simp [timeDir], by simp [timeDir, minkowskiSq]⟩

/-! ### The tube is star-convex, hence preconnected -/

/-- The spatial norm is positively homogeneous. -/
theorem spatialNorm_smul {b : ℝ} (hb : 0 ≤ b) (y : Fin 4 → ℝ) :
    spatialNorm (b • y) = b * spatialNorm y := by
  simp only [spatialNorm, Pi.smul_apply, smul_eq_mul]
  rw [show (b * y 1) ^ 2 + (b * y 2) ^ 2 + (b * y 3) ^ 2 =
      b ^ 2 * ((y 1) ^ 2 + (y 2) ^ 2 + (y 3) ^ 2) by ring,
    Real.sqrt_mul (sq_nonneg b), Real.sqrt_sq hb]

/-- Along a segment from the time direction: `margin (a·e₀ + b·y) = a + b · margin y` for
`b ≥ 0` (no hypothesis on `a`). -/
theorem margin_smul_add_timeDir (a : ℝ) {b : ℝ} (hb : 0 ≤ b) (y : Fin 4 → ℝ) :
    margin (a • timeDir + b • y) = a + b * margin y := by
  have hsp : spatialNorm (a • timeDir + b • y) = spatialNorm (b • y) := by
    simp [spatialNorm, timeDir]
  rw [margin, hsp, spatialNorm_smul hb, margin]
  simp [timeDir]
  ring

/-- **The open forward tube is star-convex about `i·(1, 0, 0, 0)`.** -/
theorem starConvex_forwardTube : StarConvex ℝ timeI forwardTube := by
  intro z hz a b ha hb hab
  rw [mem_forwardTube_iff] at hz ⊢
  have him : imPart (a • timeI + b • z) = a • timeDir + b • imPart z := by
    ext i
    fin_cases i <;> simp [imPart, timeI, timeDir]
  rw [him, margin_smul_add_timeDir a hb]
  rcases eq_or_lt_of_le hb with hb0 | hb0
  · subst hb0
    simp only [add_zero] at hab
    simp [hab]
  · nlinarith [mul_pos hb0 hz]

theorem isPathConnected_forwardTube : IsPathConnected forwardTube :=
  starConvex_forwardTube.isPathConnected timeI_mem_forwardTube

/-- **The open forward tube is preconnected.** -/
theorem isPreconnected_forwardTube : IsPreconnected forwardTube :=
  isPathConnected_forwardTube.isConnected.isPreconnected

/-! ### From an open set of Euclidean directions to an open set of the tube -/

/-- **Agreement over `U` spreads to `{z | Im z ∈ U}`.** If `U` is open and inside the open
cone, and the transforms of two finite measures carried by the closed cone agree at `i·y` for
every `y ∈ U`, they agree at every `z ∈ ℂ⁴` with `Im z ∈ U`. -/
theorem coneLaplace_eqOn_imPart_preimage {μ ν : Measure (Fin 4 → ℝ)}
    [IsFiniteMeasure μ] [IsFiniteMeasure ν]
    (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone) (hν : ∀ᵐ q ∂ν, q ∈ closedForwardCone)
    {U : Set (Fin 4 → ℝ)} (hUo : IsOpen U) (hUc : U ⊆ openForwardCone)
    (h : ∀ y ∈ U, coneLaplace μ (euclideanPoint y) = coneLaplace ν (euclideanPoint y)) :
    EqOn (coneLaplace μ) (coneLaplace ν) {z | imPart z ∈ U} := by
  intro z hz
  have hzU : imPart z ∈ U := hz
  set y := imPart z with hy_def
  set x : Fin 4 → ℝ := fun i => (z i).re with hx_def
  -- `z` is the point `w = 1` of the line `w ↦ i·y + w·x`.
  have hz_eq : euclideanPoint y + (1 : ℂ) • realPoint x = z := by
    ext i
    simp only [euclideanPoint, realPoint, Pi.add_apply, Pi.smul_apply, smul_eq_mul, one_mul,
      hy_def, hx_def, imPart]
    rw [add_comm]
    exact Complex.re_add_im (z i)
  -- Cone radius: `|s| < δ` keeps `y + s·x` in the open cone (this sizes the strip).
  have hy : 0 < margin y := (mem_openForwardCone_iff y).1 (hUc hzU)
  have hopen : IsOpen {s : ℝ | 0 < margin (y + s • x)} :=
    isOpen_lt continuous_const (continuous_margin.comp (by fun_prop))
  obtain ⟨δ, hδ, hball⟩ := Metric.isOpen_iff.1 hopen 0 (by simpa using hy)
  -- `U` radius: `|s| < ρ` keeps `y + s·x` in `U` (this supplies the agreement near `s = 0`).
  have hopenU : IsOpen {s : ℝ | y + s • x ∈ U} := hUo.preimage (by fun_prop)
  obtain ⟨ρ, hρ, hballU⟩ := Metric.isOpen_iff.1 hopenU 0 (by simpa using hzU)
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
  · -- On the imaginary axis `w = is`, `|s| < ρ`, the line meets the Euclidean points
    -- `i·(y + s·x)` with `y + s·x ∈ U`.
    filter_upwards [Metric.ball_mem_nhds (0 : ℝ) hρ] with s hs
    have hpt : euclideanPoint y + ((0 : ℂ) + (s : ℂ) * Complex.I) • realPoint x =
        euclideanPoint (y + s • x) := by
      ext i
      simp only [euclideanPoint, realPoint, Pi.add_apply, Pi.smul_apply, smul_eq_mul, zero_add]
      push_cast
      ring
    rw [hpt]
    exact h _ (hballU hs)

/-! ### From an open set of the tube to the whole tube -/

/-- **Euclidean data on a nonempty open set of directions determine the tube values.** If `U`
is open, nonempty and inside the open cone, and the transforms of two finite measures carried
by the closed cone agree at `i·y` for every `y ∈ U`, they agree on the whole open forward
tube. Nonemptiness cannot be dropped (`open_set_uniqueness_empty_false`), and neither can
openness (`open_set_uniqueness_nonopen_false`). -/
theorem coneLaplace_eqOn_forwardTube_of_euclidean_open {μ ν : Measure (Fin 4 → ℝ)}
    [IsFiniteMeasure μ] [IsFiniteMeasure ν]
    (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone) (hν : ∀ᵐ q ∂ν, q ∈ closedForwardCone)
    {U : Set (Fin 4 → ℝ)} (hUo : IsOpen U) (hUne : U.Nonempty) (hUc : U ⊆ openForwardCone)
    (h : ∀ y ∈ U, coneLaplace μ (euclideanPoint y) = coneLaplace ν (euclideanPoint y)) :
    EqOn (coneLaplace μ) (coneLaplace ν) forwardTube := by
  obtain ⟨y₀, hy₀⟩ := hUne
  have hW : {z : Fin 4 → ℂ | imPart z ∈ U} ∈ 𝓝 (euclideanPoint y₀) :=
    (hUo.preimage continuous_imPart).mem_nhds (by simpa [imPart_euclideanPoint] using hy₀)
  have hloc : coneLaplace μ =ᶠ[𝓝 (euclideanPoint y₀)] coneLaplace ν :=
    Filter.eventuallyEq_of_mem hW (coneLaplace_eqOn_imPart_preimage hμ hν hUo hUc h)
  exact (analyticOnNhd_coneLaplace μ hμ).eqOn_of_preconnected_of_eventuallyEq
    (analyticOnNhd_coneLaplace ν hν) isPreconnected_forwardTube
    (euclideanPoint_mem_forwardTube (hUc hy₀)) hloc

/-- **Euclidean data on a nonempty open set of directions determine the measure.** Two finite
measures carried by the closed forward cone whose transforms agree at `i·y` for every `y` in a
nonempty open subset `U` of the open forward cone are equal. -/
theorem measure_eq_of_euclideanLaplace_eqOn_open {μ ν : Measure (Fin 4 → ℝ)}
    [IsFiniteMeasure μ] [IsFiniteMeasure ν]
    (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone) (hν : ∀ᵐ q ∂ν, q ∈ closedForwardCone)
    {U : Set (Fin 4 → ℝ)} (hUo : IsOpen U) (hUne : U.Nonempty) (hUc : U ⊆ openForwardCone)
    (h : ∀ y ∈ U, coneLaplace μ (euclideanPoint y) = coneLaplace ν (euclideanPoint y)) :
    μ = ν :=
  measure_eq_of_coneLaplace_eqOn_forwardTube hμ hν
    (coneLaplace_eqOn_forwardTube_of_euclidean_open hμ hν hUo hUne hUc h)

/-- **Real form: the multivariate Laplace transform on a nonempty open set of directions
determines the measure.** For finite measures carried by the closed forward cone, equal
integrals of `exp (-∑ᵢ qᵢ yᵢ)` for every `y` in a nonempty open subset `U` of the open forward
cone imply `μ = ν`. -/
theorem measure_eq_of_realLaplace_eqOn_open {μ ν : Measure (Fin 4 → ℝ)}
    [IsFiniteMeasure μ] [IsFiniteMeasure ν]
    (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone) (hν : ∀ᵐ q ∂ν, q ∈ closedForwardCone)
    {U : Set (Fin 4 → ℝ)} (hUo : IsOpen U) (hUne : U.Nonempty) (hUc : U ⊆ openForwardCone)
    (h : ∀ y ∈ U,
      ∫ q, Real.exp (-∑ i, q i * y i) ∂μ = ∫ q, Real.exp (-∑ i, q i * y i) ∂ν) :
    μ = ν :=
  measure_eq_of_euclideanLaplace_eqOn_open hμ hν hUo hUne hUc fun y hy => by
    rw [coneLaplace_euclideanPoint, coneLaplace_euclideanPoint, h y hy]

/-! ### Controls -/

/-- **Control: nonemptiness is load-bearing.** The variant of
`measure_eq_of_euclideanLaplace_eqOn_open` without `U.Nonempty` is false: for `U = ∅` the
agreement hypothesis is vacuous, and the unit masses at `(1, 0, 0, 0)` and `(1, 1/2, 0, 0)`
differ. -/
theorem open_set_uniqueness_empty_false :
    ¬ ∀ (U : Set (Fin 4 → ℝ)) (μ ν : Measure (Fin 4 → ℝ)) [IsFiniteMeasure μ]
      [IsFiniteMeasure ν],
      (∀ᵐ q ∂μ, q ∈ closedForwardCone) → (∀ᵐ q ∂ν, q ∈ closedForwardCone) →
      IsOpen U → U ⊆ openForwardCone →
      (∀ y ∈ U, coneLaplace μ (euclideanPoint y) = coneLaplace ν (euclideanPoint y)) →
      μ = ν := by
  intro h
  exact dirac_timeDir_ne_dirac_tiltedMomentum
    (h ∅ _ _ (ae_dirac_mem timeDir_mem) (ae_dirac_mem tiltedMomentum_mem) isOpen_empty
      (empty_subset _) fun _ hy => hy.elim)

/-- The open time ray `{τ·(1, 0, 0, 0) | τ > 0}`. -/
def timeRay : Set (Fin 4 → ℝ) := {y | ∃ τ : ℝ, 0 < τ ∧ y = τ • timeDir}

theorem timeRay_nonempty : timeRay.Nonempty :=
  ⟨timeDir, 1, one_pos, by simp⟩

theorem timeRay_subset_openForwardCone : timeRay ⊆ openForwardCone := by
  rintro y ⟨τ, hτ, rfl⟩
  refine ⟨by simpa [timeDir] using hτ, ?_⟩
  simp [timeDir, minkowskiSq]
  positivity

/-- **The time ray has empty interior**: every ball around a point of the ray contains a point
with nonzero first spatial coordinate. -/
theorem interior_timeRay : interior timeRay = ∅ := by
  refine eq_empty_iff_forall_notMem.2 fun y hy => ?_
  obtain ⟨ε, hε, hball⟩ := Metric.mem_nhds_iff.1 (mem_interior_iff_mem_nhds.1 hy)
  obtain ⟨τ, -, hτ⟩ := interior_subset hy
  have hmem : y + Pi.single 1 (ε / 2) ∈ Metric.ball y ε := by
    rw [Metric.mem_ball, dist_self_add_left, Pi.norm_single, Real.norm_eq_abs,
      abs_of_pos (by positivity)]
    linarith
  obtain ⟨σ, -, hσ⟩ := hball hmem
  have h1 := congrFun hσ 1
  rw [hτ] at h1
  simp [timeDir] at h1
  linarith

/-- **Control: openness is load-bearing.** The variant of
`measure_eq_of_euclideanLaplace_eqOn_open` with `IsOpen U` dropped (keeping a nonempty set
inside the open cone) is false: on the time ray, a set with empty interior (`interior_timeRay`),
the unit masses at `(1, 0, 0, 0)` and `(1, 1/2, 0, 0)` have equal transforms and differ. -/
theorem open_set_uniqueness_nonopen_false :
    ¬ ∀ (S : Set (Fin 4 → ℝ)) (μ ν : Measure (Fin 4 → ℝ)) [IsFiniteMeasure μ]
      [IsFiniteMeasure ν],
      (∀ᵐ q ∂μ, q ∈ closedForwardCone) → (∀ᵐ q ∂ν, q ∈ closedForwardCone) →
      S.Nonempty → S ⊆ openForwardCone →
      (∀ y ∈ S, coneLaplace μ (euclideanPoint y) = coneLaplace ν (euclideanPoint y)) →
      μ = ν := by
  intro h
  refine dirac_timeDir_ne_dirac_tiltedMomentum
    (h timeRay _ _ (ae_dirac_mem timeDir_mem) (ae_dirac_mem tiltedMomentum_mem)
      timeRay_nonempty timeRay_subset_openForwardCone ?_)
  rintro y ⟨τ, -, rfl⟩
  exact coneLaplace_timeAxis_eq τ

/-- Below the time-zero hyperplane (`y₀ < 0`) the defining integral of `coneLaplace heavyTail`
at `i·y` diverges (its atoms `(n², 0, 0, 0)` give `∑ₙ 2⁻ⁿ exp (-n² y₀) = ∞`), so in the Bochner
convention the transform there is `0`. -/
theorem coneLaplace_heavyTail_euclidean_eq_zero {y : Fin 4 → ℝ} (hy : y 0 < 0) :
    coneLaplace heavyTail (euclideanPoint y) = 0 := by
  have h := not_integrable_phase_neg_heavyTail (z := -euclideanPoint y)
    (by simpa [euclideanPoint] using hy)
  rw [neg_neg] at h
  exact integral_undef h

/-- **Control: the inclusion `U ⊆ V⁺` is load-bearing as written.** The variant of
`measure_eq_of_euclideanLaplace_eqOn_open` with `U ⊆ openForwardCone` dropped is false in
Lean's Bochner convention: on the open half-space `{y | y₀ < 0}` both the zero measure and
`heavyTail = ∑ₙ 2⁻ⁿ δ_(n², 0, 0, 0)` (mass 2, carried by the cone) have transform `0`, the
latter because its defining integral diverges there. This refutes the statement as written; it
says nothing about open sets outside the cone on which the defining integrals converge. -/
theorem open_set_uniqueness_outside_cone_false :
    ¬ ∀ (U : Set (Fin 4 → ℝ)) (μ ν : Measure (Fin 4 → ℝ)) [IsFiniteMeasure μ]
      [IsFiniteMeasure ν],
      (∀ᵐ q ∂μ, q ∈ closedForwardCone) → (∀ᵐ q ∂ν, q ∈ closedForwardCone) →
      IsOpen U → U.Nonempty →
      (∀ y ∈ U, coneLaplace μ (euclideanPoint y) = coneLaplace ν (euclideanPoint y)) →
      μ = ν := by
  intro h
  have hU : IsOpen {y : Fin 4 → ℝ | y 0 < 0} := isOpen_lt (continuous_apply 0) continuous_const
  have hne : ({y : Fin 4 → ℝ | y 0 < 0}).Nonempty := ⟨-timeDir, by simp [timeDir]⟩
  have h0 := h _ 0 heavyTail (by simp) ae_heavyTail hU hne fun y hy => by
    rw [coneLaplace_heavyTail_euclidean_eq_zero hy]
    simp [coneLaplace]
  have := congrArg (fun m : Measure (Fin 4 → ℝ) => m univ) h0
  simp [heavyTail_univ] at this

/-- **The main theorem in use.** For every `r > 0`, some `y` in the open cone within distance
`r` of the time direction separates the unit masses at `(1, 0, 0, 0)` and `(1, 1/2, 0, 0)`,
which no point of the time ray separates. Proof: otherwise they agree on the nonempty open set
`ball (1, 0, 0, 0) r ∩ V⁺`. -/
theorem exists_separating_near_timeDir {r : ℝ} (hr : 0 < r) :
    ∃ y ∈ openForwardCone, dist y timeDir < r ∧
      coneLaplace (Measure.dirac timeDir) (euclideanPoint y) ≠
        coneLaplace (Measure.dirac tiltedMomentum) (euclideanPoint y) := by
  by_contra hc
  push Not at hc
  exact dirac_timeDir_ne_dirac_tiltedMomentum
    (measure_eq_of_euclideanLaplace_eqOn_open (ae_dirac_mem timeDir_mem)
      (ae_dirac_mem tiltedMomentum_mem) (U := Metric.ball timeDir r ∩ openForwardCone)
      (Metric.isOpen_ball.inter isOpen_openForwardCone)
      ⟨timeDir, Metric.mem_ball_self hr, timeDir_mem_openForwardCone⟩ inter_subset_right
      fun y hy => hc y hy.2 hy.1)

/-! ### Instances -/

/-- The sup-norm ball of radius `1/4` about the time direction lies in the open cone:
there `y₀ > 3/4` and `y₁² + y₂² + y₃² < 3/16`. -/
theorem ball_timeDir_quarter_subset : Metric.ball timeDir (1 / 4) ⊆ openForwardCone := by
  intro y hy
  rw [Metric.mem_ball, dist_pi_lt_iff (by norm_num)] at hy
  have h0 := abs_lt.1 (by simpa [Real.dist_eq, timeDir] using hy 0)
  have h1 := abs_lt.1 (by simpa [Real.dist_eq, timeDir] using hy 1)
  have h2 := abs_lt.1 (by simpa [Real.dist_eq, timeDir] using hy 2)
  have h3 := abs_lt.1 (by simpa [Real.dist_eq, timeDir] using hy 3)
  refine ⟨by linarith [h0.1], ?_⟩
  simp only [minkowskiSq]
  nlinarith [h0.1, h0.2, h1.1, h1.2, h2.1, h2.2, h3.1, h3.2]

/-- A massless instance on a small ball: a finite measure carried by the closed cone whose real
Laplace transform equals `exp (-(y₀ + y₁))` on the sup-norm ball of radius `1/4` about
`(1, 0, 0, 0)` is the unit mass at the null vector `(1, 1, 0, 0)`. -/
example (ν : Measure (Fin 4 → ℝ)) [IsFiniteMeasure ν] (hν : ∀ᵐ q ∂ν, q ∈ closedForwardCone)
    (h : ∀ y ∈ Metric.ball timeDir (1 / 4),
      ∫ q, Real.exp (-∑ i, q i * y i) ∂ν = Real.exp (-(y 0 + y 1))) :
    ν = Measure.dirac nullMomentum := by
  refine measure_eq_of_realLaplace_eqOn_open hν (ae_dirac_mem nullMomentum_mem.1)
    Metric.isOpen_ball ⟨timeDir, Metric.mem_ball_self (by norm_num)⟩
    ball_timeDir_quarter_subset fun y hy => ?_
  rw [h y hy, integral_dirac]
  simp [nullMomentum, Fin.sum_univ_four]

example : timeI = euclideanPoint timeDir := by
  ext i
  fin_cases i <;> simp [timeI, euclideanPoint, timeDir]

#check @starConvex_forwardTube
#check @isPreconnected_forwardTube
#check @coneLaplace_eqOn_imPart_preimage
#check @coneLaplace_eqOn_forwardTube_of_euclidean_open
#check @measure_eq_of_euclideanLaplace_eqOn_open
#check @measure_eq_of_realLaplace_eqOn_open
#check @open_set_uniqueness_empty_false
#check @open_set_uniqueness_nonopen_false
#check @interior_timeRay
#check @open_set_uniqueness_outside_cone_false
#check @exists_separating_near_timeDir

assert_pure_kernel mem_openForwardCone_iff
assert_pure_kernel isOpen_openForwardCone
assert_pure_kernel euclideanPoint_mem_forwardTube
assert_pure_kernel timeDir_mem_openForwardCone
assert_pure_kernel spatialNorm_smul
assert_pure_kernel margin_smul_add_timeDir
assert_pure_kernel starConvex_forwardTube
assert_pure_kernel isPathConnected_forwardTube
assert_pure_kernel isPreconnected_forwardTube
assert_pure_kernel coneLaplace_eqOn_imPart_preimage
assert_pure_kernel coneLaplace_eqOn_forwardTube_of_euclidean_open
assert_pure_kernel measure_eq_of_euclideanLaplace_eqOn_open
assert_pure_kernel measure_eq_of_realLaplace_eqOn_open
assert_pure_kernel open_set_uniqueness_empty_false
assert_pure_kernel timeRay_nonempty
assert_pure_kernel timeRay_subset_openForwardCone
assert_pure_kernel interior_timeRay
assert_pure_kernel open_set_uniqueness_nonopen_false
assert_pure_kernel coneLaplace_heavyTail_euclidean_eq_zero
assert_pure_kernel open_set_uniqueness_outside_cone_false
assert_pure_kernel exists_separating_near_timeDir
assert_pure_kernel ball_timeDir_quarter_subset

#print axioms starConvex_forwardTube
#print axioms isPreconnected_forwardTube
#print axioms coneLaplace_eqOn_imPart_preimage
#print axioms coneLaplace_eqOn_forwardTube_of_euclidean_open
#print axioms measure_eq_of_euclideanLaplace_eqOn_open
#print axioms measure_eq_of_realLaplace_eqOn_open
#print axioms open_set_uniqueness_empty_false
#print axioms open_set_uniqueness_nonopen_false
#print axioms interior_timeRay
#print axioms open_set_uniqueness_outside_cone_false
#print axioms exists_separating_near_timeDir
#print axioms ball_timeDir_quarter_subset

end PhysProof.ForwardConeLaplaceOpenSet
