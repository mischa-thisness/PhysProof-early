import Mathlib.Analysis.Calculus.ParametricIntegral
import Mathlib.Analysis.Complex.CauchyIntegral
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Exponential
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.MeasureTheory.Integral.Prod
import PhysProof.Util.AssertPureKernel

/-!
# Fourier–Laplace transforms of finite measures on the closed forward cone

For a finite positive measure `μ` on `ℝ⁴` carried by the closed forward cone
`closedForwardCone = {q | 0 ≤ q₀ ∧ -q₀² + q₁² + q₂² + q₃² ≤ 0}`, this module studies
`coneLaplace μ z = ∫ exp (i ∑ᵢ qᵢ zᵢ) dμ(q)` for `z ∈ ℂ⁴` and proves:

* `coneLaplace_hasFDerivAt`: complex Fréchet differentiability at every point of the open
  forward tube `{z | 0 < Im z₀ ∧ -(Im z₀)² + |Im z⃗|² < 0}`, with the derivative
  `∫ exp (i q·z) • (i q·) dμ`; consequently `DifferentiableOn ℂ` there;
* `hasFPowerSeriesOnBall_coneLaplace`: at every tube point `z` the integrated exponential
  series `pₙ = ∫ (n!)⁻¹ exp (i q·z) (i q·)^{⊗n} dμ` converges to the transform on the ball of
  radius `(Im z₀ - |Im z⃗|)/8`, so the transform is analytic in all four complex variables
  (`analyticOnNhd_coneLaplace`, `analyticOn_coneLaplace`). The series is built by hand
  because Mathlib has no Hartogs/Osgood theorem;
* `continuousOn_coneLaplace_closedTube`: continuity on the closed tube `{z | Im z ∈ V̄⁺}`,
  real points included;
* `norm_coneLaplace_le` (`‖F z‖ ≤ μ(ℝ⁴)`) and `norm_coneLaplace_le_margin`
  (`‖F z‖ ≤ ∫ exp (-q₀ (Im z₀ - |Im z⃗|)) dμ`) on the closed tube;
* `tendsto_coneLaplace_smeared`: for every direction `η` in the closed cone, every measure `ν`
  and every `g ∈ L¹(ν)`, `∫ F(x + iεη) g(x) dν(x) → ∫ F(x) g(x) dν(x)` as `ε → 0⁺`;
* `smeared_approach_eq_spectral` and `smeared_boundary_eq_spectral`: Fubini rewrites the
  smeared values as `∫ exp (-ε q·η) ĝ(q) dμ(q)` with `ĝ(q) = ∫ exp (i q·x) g(x) dν(x)`.

**Classical content.** Mathematically this is the standard, easy direction of the
correspondence between support in a closed cone and holomorphy in the matching tube
(Streater–Wightman, *PCT, Spin and Statistics, and All That*, ch. 2–3; Reed–Simon II,
ch. IX), here for finite measures. What is new is its formalization in this project. Not
provided: the tempered-distribution version (Fourier–Laplace transforms of tempered
distributions supported in `V̄⁺`, with boundary values in `S'`), which is the multi-variable
Paley–Wiener statement named in the retirement referent of
`wightman_forward_tube_analyticity_axiom`; and the converse direction (tube holomorphy with
tempered growth implies cone support).

**Layering and the W3 cone.** This is a layer-1 (`Analysis`) module: it imports Mathlib and
`PhysProof.Util.AssertPureKernel` only. The cone and the tubes are therefore written in
coordinates (`minkowskiSq`, `minkowskiPair`) rather than through `PhysProof.lorentzInner`
(`Foundations`, layer 2) and `PhysProof.forwardLightCone` (`Physics`, layer 3), which would be
upward imports. With `lorentzInner` unfolded, `closedForwardCone` is literally the W3 spectral
set `forwardLightCone` of `WightmanAxioms`, and `forwardTube` is literally the tube written in
`CPTTheorem.WightmanForwardTubeProperty`. Neither identification is proved in this module.
A Physics-side bridge that proves both and restates the headline theorems under the W3
hypothesis `∀ᵐ q ∂μ, q ∈ forwardLightCone` was checked against this module and is proposed
in the task's META directory; it is not part of the build.

**Convention.** The phase pairs momentum and position with all plus signs, `exp (i ∑ qᵢ zᵢ)`,
the same convention as `FreeScalarMassiveJointSupport.tubeSymbol`. The transform
`∫ exp (i (q₀ z₀ - q⃗·z⃗)) dμ` in the Lorentz convention, which at real points `x` is
`∫ exp (-i minkowskiPair q x) dμ`, is `coneLaplace` of the image of `μ` under the spatial
reflection `q ↦ (q₀, -q⃗)`, and that image is again carried by the cone (`spatialReflect_mem`,
`ae_map_spatialReflect`, `coneLaplace_map_spatialReflect`, `phase_spatialReflect_realPoint`).

**What is not claimed.**
* Only finite positive measures are treated. The spectral measure `⟨ψ, E(·) ψ⟩` of a vector
  in a representation with joint spectrum in `V̄⁺` is of this kind (mass `‖ψ‖²`), and
  polarization reduces `⟨φ, E(·) ψ⟩` to four of them (not formalized here). The unsmeared
  Källén–Lehmann measure of a Wightman two-point function is in general only tempered
  (infinite mass) and is not covered.
* One complex 4-vector variable only (the two-point function in its difference variable).
* Boundary values are taken against `L¹` test functions, not as tempered distributions on
  Schwartz space.
* The power-series radius `(Im z₀ - |Im z⃗|)/8` is a convenient lower bound, not the
  optimal one.
* Nothing here retires `wightman_forward_tube_analyticity_axiom` or discharges FOLLOWUPS RQ-5:
  that axiom concerns the Wightman functions of an arbitrary `WightmanTheory`, and identifying
  those with the transform of a spectral measure carried by `V̄⁺` is not done here. The
  analytic conjunct of `WightmanForwardTubeProperty` is an existential that a constant
  already inhabits; this module supplies analytic functions on the same tube set, not the
  theory's Wightman function.
* No mass gap is assumed; null (massless) spectrum is allowed. The derivative and
  power-series estimates are uniform only where the margin `Im z₀ - |Im z⃗|` is bounded
  below; the bound `‖F z‖ ≤ μ(ℝ⁴)` holds on the whole closed tube.

**Controls.** `support_hypothesis_load_bearing` and `naive_norm_bound_false` show that the
cone-support hypothesis cannot be dropped from the norm bound, and
`closed_tube_hypothesis_load_bearing` that the closed-tube hypothesis cannot. For the
heavy-tailed cone measure `heavyTail = ∑ₙ 2⁻ⁿ δ_(n², 0, 0, 0)` (mass 2, no exponential
moment of the energy), `past_side_limit_false` refutes the boundary limit from the past side
`ε → 0⁻`, and `closed_tube_derivative_false` refutes complex differentiability on the closed
tube. Both use that for this measure the defining integral diverges below the real boundary,
where Lean's Bochner integral is `0`: they refute the statements as written; they do not
formalize that the real boundary is a natural boundary of this transform.

**Relation to the massive template.**
`FreeScalarFutureTubeCorrelation.hasFDerivAt_integral_cutSymbol` proves the derivative for a
finite measure cut to `massiveBand m` and is stated with `0 < m`. Its derivative bound
`derivativeSymbol_bound` carries no hypothesis on `m`, and `massiveBand 0` is the closed cone;
`0 < m` enters through the integrability bound `cutSymbol_le_one`. So the derivative step
never needed the mass gap; the template's stated hypothesis is what excludes null spectrum.
This module states the result for cone-carried measures with no mass parameter, adds
continuity to the boundary, boundary values and the power series, and imports none of the
Fock-space modules.
-/

noncomputable section
open MeasureTheory Set Filter
open scoped Topology NNReal ENNReal

namespace PhysProof.ForwardConeLaplace

/-! ### Cone geometry, in coordinates -/

/-- Coordinate Minkowski square in signature `(-,+,+,+)`: `-y₀² + y₁² + y₂² + y₃²`. It is the
coordinate form of the project's `lorentzInner y y` (`Foundations.Convention`), which this
layer-1 module does not import. -/
def minkowskiSq (y : Fin 4 → ℝ) : ℝ := -(y 0) ^ 2 + (y 1) ^ 2 + (y 2) ^ 2 + (y 3) ^ 2

/-- Coordinate Minkowski pairing in signature `(-,+,+,+)`, `-q₀x₀ + q₁x₁ + q₂x₂ + q₃x₃`: the
coordinate form of the project's `lorentzInner q x`. -/
def minkowskiPair (q x : Fin 4 → ℝ) : ℝ := -(q 0 * x 0) + q 1 * x 1 + q 2 * x 2 + q 3 * x 3

theorem minkowskiPair_self (y : Fin 4 → ℝ) : minkowskiPair y y = minkowskiSq y := by
  rw [minkowskiPair, minkowskiSq]
  ring

/-- The closed forward cone `V̄⁺ = {q | 0 ≤ q₀ ∧ -q₀² + q₁² + q₂² + q₃² ≤ 0}`. With
`lorentzInner q q` unfolded to coordinates this is literally the project's W3 spectral set
`forwardLightCone` (`WightmanAxioms`); that identification is not proved in this module. -/
def closedForwardCone : Set (Fin 4 → ℝ) := {q | 0 ≤ q 0 ∧ minkowskiSq q ≤ 0}

/-- Euclidean length of the spatial part, `√(y₁² + y₂² + y₃²)`. -/
def spatialNorm (y : Fin 4 → ℝ) : ℝ := Real.sqrt ((y 1) ^ 2 + (y 2) ^ 2 + (y 3) ^ 2)

/-- Depth of a direction inside the cone, `y₀ - |y⃗|`. For `y` in the closed cone it is `√2`
times the Euclidean distance from `y` to the boundary of the cone. -/
def margin (y : Fin 4 → ℝ) : ℝ := y 0 - spatialNorm y

theorem spatialNorm_nonneg (y : Fin 4 → ℝ) : 0 ≤ spatialNorm y := Real.sqrt_nonneg _

theorem spatialNorm_sq (y : Fin 4 → ℝ) :
    spatialNorm y ^ 2 = (y 1) ^ 2 + (y 2) ^ 2 + (y 3) ^ 2 :=
  Real.sq_sqrt (by positivity)

theorem continuous_margin : Continuous margin := by
  unfold margin spatialNorm
  fun_prop

/-- The closed forward cone is exactly the set of nonnegative margin. -/
theorem mem_closedForwardCone_iff (q : Fin 4 → ℝ) :
    q ∈ closedForwardCone ↔ 0 ≤ margin q := by
  rw [closedForwardCone, mem_ofPred_eq, minkowskiSq, margin, sub_nonneg, spatialNorm,
    Real.sqrt_le_iff]
  constructor
  · rintro ⟨h0, h⟩
    exact ⟨h0, by linarith⟩
  · rintro ⟨h0, h⟩
    exact ⟨h0, by linarith⟩

/-- The open cone is exactly the set of positive margin. -/
theorem open_cone_iff (y : Fin 4 → ℝ) :
    (0 < y 0 ∧ minkowskiSq y < 0) ↔ 0 < margin y := by
  rw [minkowskiSq, margin, sub_pos]
  constructor
  · rintro ⟨h0, h⟩
    rw [spatialNorm, Real.sqrt_lt' h0]
    linarith
  · intro h
    have hn := spatialNorm_nonneg y
    have hs := spatialNorm_sq y
    refine ⟨hn.trans_lt h, ?_⟩
    nlinarith

theorem isClosed_closedForwardCone : IsClosed closedForwardCone := by
  have h : closedForwardCone = {q | 0 ≤ margin q} := by
    ext q
    exact mem_closedForwardCone_iff q
  rw [h]
  exact isClosed_le continuous_const continuous_margin

/-- The key real inequality: on the closed cone the all-plus pairing is bounded below by
the energy times the margin of the other vector (spatial Cauchy–Schwarz). -/
theorem pairing_lower {q : Fin 4 → ℝ} (hq : q ∈ closedForwardCone) (y : Fin 4 → ℝ) :
    q 0 * margin y ≤ ∑ i, q i * y i := by
  rw [Fin.sum_univ_four, margin]
  have hq' := (mem_closedForwardCone_iff q).1 hq
  have hsq := spatialNorm_sq q
  have hsy := spatialNorm_sq y
  have hnq := spatialNorm_nonneg q
  have hq0 : 0 ≤ q 0 := hq.1
  have hS : (q 1) ^ 2 + (q 2) ^ 2 + (q 3) ^ 2 ≤ (q 0) ^ 2 := by
    rw [margin] at hq'
    nlinarith
  have hL : (q 1 * y 1 + q 2 * y 2 + q 3 * y 3) ^ 2 ≤
      ((q 1) ^ 2 + (q 2) ^ 2 + (q 3) ^ 2) * ((y 1) ^ 2 + (y 2) ^ 2 + (y 3) ^ 2) := by
    nlinarith [sq_nonneg (q 1 * y 2 - q 2 * y 1), sq_nonneg (q 1 * y 3 - q 3 * y 1),
      sq_nonneg (q 2 * y 3 - q 3 * y 2)]
  have hcs : (q 1 * y 1 + q 2 * y 2 + q 3 * y 3) ^ 2 ≤ (q 0 * spatialNorm y) ^ 2 := by
    rw [mul_pow, hsy]
    exact hL.trans (mul_le_mul_of_nonneg_right hS (by positivity))
  have h := (abs_le_of_sq_le_sq' hcs (mul_nonneg hq0 (spatialNorm_nonneg y))).1
  have he : q 0 * (y 0 - spatialNorm y) = q 0 * y 0 - q 0 * spatialNorm y := by ring
  rw [he]
  linarith

/-- Every coordinate of a cone vector is bounded by its energy. -/
theorem abs_coord_le {q : Fin 4 → ℝ} (hq : q ∈ closedForwardCone) (i : Fin 4) :
    |q i| ≤ q 0 := by
  have hq' := (mem_closedForwardCone_iff q).1 hq
  have hsq := spatialNorm_sq q
  have hnq := spatialNorm_nonneg q
  have hq0 : 0 ≤ q 0 := hq.1
  have hS : (q 1) ^ 2 + (q 2) ^ 2 + (q 3) ^ 2 ≤ (q 0) ^ 2 := by
    rw [margin] at hq'
    nlinarith
  apply abs_le_of_sq_le_sq _ hq0
  fin_cases i
  · exact le_rfl
  · show (q 1) ^ 2 ≤ (q 0) ^ 2
    nlinarith [sq_nonneg (q 2), sq_nonneg (q 3)]
  · show (q 2) ^ 2 ≤ (q 0) ^ 2
    nlinarith [sq_nonneg (q 1), sq_nonneg (q 3)]
  · show (q 3) ^ 2 ≤ (q 0) ^ 2
    nlinarith [sq_nonneg (q 1), sq_nonneg (q 2)]

/-- The spatial reflection `q ↦ (q₀, -q⃗)` that converts between pairing conventions. -/
def spatialReflect (q : Fin 4 → ℝ) : Fin 4 → ℝ := ![q 0, -q 1, -q 2, -q 3]

theorem spatialReflect_mem {q : Fin 4 → ℝ} (hq : q ∈ closedForwardCone) :
    spatialReflect q ∈ closedForwardCone := by
  have h := hq.2
  rw [minkowskiSq] at h
  rw [closedForwardCone, mem_ofPred_eq, minkowskiSq]
  refine ⟨by simpa [spatialReflect] using hq.1, ?_⟩
  simp only [spatialReflect, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val, neg_sq]
  linarith

theorem continuous_spatialReflect : Continuous spatialReflect := by
  unfold spatialReflect
  fun_prop

/-! ### Tubes -/

/-- Imaginary part of a complex spacetime point. -/
def imPart (z : Fin 4 → ℂ) : Fin 4 → ℝ := fun i => (z i).im

theorem continuous_imPart : Continuous imPart := by
  unfold imPart
  fun_prop

/-- The open forward tube `{z | 0 < Im z₀ ∧ minkowskiSq (Im z) < 0}`. With `lorentzInner`
unfolded this is literally the tube written in `CPTTheorem.WightmanForwardTubeProperty`;
that identification is not proved in this module. -/
def forwardTube : Set (Fin 4 → ℂ) :=
  {z | 0 < (z 0).im ∧ minkowskiSq (imPart z) < 0}

/-- The closed forward tube: imaginary part in the closed cone. -/
def closedForwardTube : Set (Fin 4 → ℂ) := {z | imPart z ∈ closedForwardCone}

theorem mem_forwardTube_iff (z : Fin 4 → ℂ) : z ∈ forwardTube ↔ 0 < margin (imPart z) :=
  open_cone_iff (imPart z)

theorem mem_closedForwardTube_iff (z : Fin 4 → ℂ) :
    z ∈ closedForwardTube ↔ 0 ≤ margin (imPart z) :=
  mem_closedForwardCone_iff (imPart z)

theorem isOpen_forwardTube : IsOpen forwardTube := by
  have h : forwardTube = {z | 0 < margin (imPart z)} := by
    ext z
    exact mem_forwardTube_iff z
  rw [h]
  exact isOpen_lt continuous_const (continuous_margin.comp continuous_imPart)

theorem isClosed_closedForwardTube : IsClosed closedForwardTube :=
  isClosed_closedForwardCone.preimage continuous_imPart

theorem forwardTube_subset_closed : forwardTube ⊆ closedForwardTube := fun z hz =>
  (mem_closedForwardTube_iff z).2 ((mem_forwardTube_iff z).1 hz).le

/-! ### The phase and its derivative -/

/-- The plane-wave phase `exp (i ∑ qᵢ zᵢ)`. -/
def phase (q : Fin 4 → ℝ) (z : Fin 4 → ℂ) : ℂ :=
  Complex.exp (Complex.I * ∑ i, (q i : ℂ) * z i)

theorem norm_phase (q : Fin 4 → ℝ) (z : Fin 4 → ℂ) :
    ‖phase q z‖ = Real.exp (-∑ i, q i * imPart z i) := by
  simp [phase, Complex.norm_exp, Complex.mul_re, Complex.mul_im, imPart]

theorem continuous_phase_left (z : Fin 4 → ℂ) : Continuous (fun q => phase q z) := by
  unfold phase
  fun_prop

theorem continuous_phase_right (q : Fin 4 → ℝ) : Continuous (phase q) := by
  unfold phase
  fun_prop

theorem norm_phase_le_exp_margin {q : Fin 4 → ℝ} (hq : q ∈ closedForwardCone)
    (z : Fin 4 → ℂ) : ‖phase q z‖ ≤ Real.exp (-(q 0 * margin (imPart z))) := by
  rw [norm_phase]
  exact Real.exp_le_exp.mpr (neg_le_neg (pairing_lower hq _))

theorem norm_phase_le_one {q : Fin 4 → ℝ} (hq : q ∈ closedForwardCone) {z : Fin 4 → ℂ}
    (hz : z ∈ closedForwardTube) : ‖phase q z‖ ≤ 1 := by
  refine (norm_phase_le_exp_margin hq z).trans (Real.exp_le_one_iff.mpr ?_)
  exact neg_nonpos.mpr (mul_nonneg hq.1 ((mem_closedForwardTube_iff z).1 hz))

/-- The complex-linear differential `h ↦ i ∑ qᵢ hᵢ` of the phase exponent. -/
def phaseForm (q : Fin 4 → ℝ) : (Fin 4 → ℂ) →L[ℂ] ℂ :=
  Complex.I • ∑ i : Fin 4, (q i : ℂ) •
    ContinuousLinearMap.proj (R := ℂ) (φ := fun _ : Fin 4 => ℂ) i

theorem phaseForm_apply (q : Fin 4 → ℝ) (h : Fin 4 → ℂ) :
    phaseForm q h = Complex.I * ∑ i, (q i : ℂ) * h i := by
  simp only [phaseForm, smul_apply, sum_apply,
    ContinuousLinearMap.proj_apply, smul_eq_mul]

theorem continuous_phaseForm : Continuous phaseForm := by
  unfold phaseForm
  fun_prop

theorem norm_phaseForm_le {q : Fin 4 → ℝ} (hq : q ∈ closedForwardCone) :
    ‖phaseForm q‖ ≤ 4 * q 0 := by
  apply ContinuousLinearMap.opNorm_le_bound _ (by positivity [hq.1])
  intro h
  rw [phaseForm_apply, norm_mul, Complex.norm_I, one_mul]
  calc
    ‖∑ i, (q i : ℂ) * h i‖ ≤ ∑ i, ‖(q i : ℂ) * h i‖ := norm_sum_le _ _
    _ ≤ ∑ _i : Fin 4, q 0 * ‖h‖ := by
      apply Finset.sum_le_sum
      intro i _
      rw [norm_mul, Complex.norm_real, Real.norm_eq_abs]
      exact mul_le_mul (abs_coord_le hq i) (norm_le_pi_norm h i) (norm_nonneg _) hq.1
    _ = (4 * q 0) * ‖h‖ := by simp; ring

theorem hasFDerivAt_phase (q : Fin 4 → ℝ) (z : Fin 4 → ℂ) :
    HasFDerivAt (phase q) (phase q z • phaseForm q) z := by
  have h := ((phaseForm q).hasFDerivAt (x := z)).cexp
  simp only [phaseForm_apply] at h
  exact h

/-- Domination of the derivative where the margin is at least `a > 0`, with no mass gap:
`exp (-a q₀) · 4 q₀ ≤ 4 / a`. -/
theorem norm_derivative_le {a : ℝ} (ha : 0 < a) {q : Fin 4 → ℝ}
    (hq : q ∈ closedForwardCone) {w : Fin 4 → ℂ} (hw : a ≤ margin (imPart w)) :
    ‖phase q w • phaseForm q‖ ≤ 4 / a := by
  have hq0 : 0 ≤ q 0 := hq.1
  rw [norm_smul]
  have he : ‖phase q w‖ ≤ Real.exp (-(a * q 0)) := by
    refine (norm_phase_le_exp_margin hq w).trans (Real.exp_le_exp.mpr ?_)
    nlinarith
  have hx : (a * q 0) * Real.exp (-(a * q 0)) ≤ 1 :=
    (Real.mul_exp_neg_le_exp_neg_one _).trans (Real.exp_le_one_iff.mpr (by norm_num))
  apply (mul_le_mul he (norm_phaseForm_le hq) (norm_nonneg _) (Real.exp_pos _).le).trans
  apply (le_div_iff₀ ha).mpr
  nlinarith [Real.exp_pos (-(a * q 0))]

/-! ### The transform -/

/-- The Fourier–Laplace transform `z ↦ ∫ exp (i ∑ qᵢ zᵢ) dμ(q)`. It is a Bochner integral, so
it is `0` wherever the integrand fails to be integrable; the theorems below only use it on
the closed tube and under the cone-support hypothesis. -/
def coneLaplace (μ : Measure (Fin 4 → ℝ)) (z : Fin 4 → ℂ) : ℂ := ∫ q, phase q z ∂μ

/-- The candidate derivative `∫ exp (i q·z) • (i q·) dμ(q)`. -/
def coneLaplaceDeriv (μ : Measure (Fin 4 → ℝ)) (z : Fin 4 → ℂ) : (Fin 4 → ℂ) →L[ℂ] ℂ :=
  ∫ q, phase q z • phaseForm q ∂μ

section Finite

variable (μ : Measure (Fin 4 → ℝ)) [IsFiniteMeasure μ]

theorem integrable_phase (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone) {z : Fin 4 → ℂ}
    (hz : z ∈ closedForwardTube) : Integrable (fun q => phase q z) μ :=
  (integrable_const (1 : ℝ)).mono' (continuous_phase_left z).aestronglyMeasurable
    (hμ.mono fun _ hq => norm_phase_le_one hq hz)

/-- **Holomorphy on the open forward tube.** For a finite measure carried by the closed
forward cone, the transform has the complex Fréchet derivative `coneLaplaceDeriv μ z` at
every point of the open tube. -/
theorem coneLaplace_hasFDerivAt (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone) {z : Fin 4 → ℂ}
    (hz : z ∈ forwardTube) : HasFDerivAt (coneLaplace μ) (coneLaplaceDeriv μ z) z := by
  have hz0 : 0 < margin (imPart z) := (mem_forwardTube_iff z).1 hz
  set a := margin (imPart z) / 2 with ha_def
  have ha : 0 < a := half_pos hz0
  have hs : {w : Fin 4 → ℂ | a < margin (imPart w)} ∈ 𝓝 z :=
    (isOpen_lt continuous_const (continuous_margin.comp continuous_imPart)).mem_nhds
      (show a < margin (imPart z) by linarith)
  exact hasFDerivAt_integral_of_dominated_of_fderiv_le
    (F := fun w q => phase q w) (F' := fun w q => phase q w • phaseForm q)
    (bound := fun _ => 4 / a) hs
    (Eventually.of_forall fun w => (continuous_phase_left w).aestronglyMeasurable)
    (integrable_phase μ hμ (forwardTube_subset_closed hz))
    ((continuous_phase_left z).smul continuous_phaseForm).aestronglyMeasurable
    (hμ.mono fun q hq w hw => norm_derivative_le ha hq (le_of_lt hw))
    (integrable_const (4 / a))
    (ae_of_all _ fun q w _ => hasFDerivAt_phase q w)

theorem differentiableOn_coneLaplace (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone) :
    DifferentiableOn ℂ (coneLaplace μ) forwardTube := fun _ hz =>
  (coneLaplace_hasFDerivAt μ hμ hz).differentiableAt.differentiableWithinAt

/-- Analyticity of the restriction to every complex line, on its (open) tube domain. -/
theorem analyticOnNhd_coneLaplace_line (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone)
    (z h : Fin 4 → ℂ) :
    AnalyticOnNhd ℂ (fun w : ℂ => coneLaplace μ (z + w • h))
      {w | z + w • h ∈ forwardTube} := by
  apply DifferentiableOn.analyticOnNhd
  · intro w hw
    exact ((coneLaplace_hasFDerivAt μ hμ hw).differentiableAt.comp w
      (by fun_prop : DifferentiableAt ℂ (fun w : ℂ => z + w • h) w)).differentiableWithinAt
  · exact isOpen_forwardTube.preimage (by fun_prop)

/-- **Continuity up to the boundary**, on the whole closed tube including real points. -/
theorem continuousOn_coneLaplace_closedTube (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone) :
    ContinuousOn (coneLaplace μ) closedForwardTube :=
  continuousOn_of_dominated (bound := fun _ => (1 : ℝ))
    (fun z _ => (continuous_phase_left z).aestronglyMeasurable)
    (fun _ hz => hμ.mono fun _ hq => norm_phase_le_one hq hz) (integrable_const 1)
    (ae_of_all _ fun q => (continuous_phase_right q).continuousOn)

/-- Uniform bound on the closed tube by the total mass. -/
theorem norm_coneLaplace_le (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone) {z : Fin 4 → ℂ}
    (hz : z ∈ closedForwardTube) : ‖coneLaplace μ z‖ ≤ μ.real univ := by
  rw [coneLaplace]
  simpa using norm_integral_le_of_norm_le_const (μ := μ) (f := fun q => phase q z)
    (hμ.mono fun _ hq => norm_phase_le_one hq hz)

/-- Decay bound on the closed tube in terms of the margin of `Im z`. -/
theorem norm_coneLaplace_le_margin (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone) {z : Fin 4 → ℂ}
    (hz : z ∈ closedForwardTube) :
    ‖coneLaplace μ z‖ ≤ ∫ q, Real.exp (-(q 0 * margin (imPart z))) ∂μ := by
  have hm := (mem_closedForwardTube_iff z).1 hz
  have hint : Integrable (fun q : Fin 4 → ℝ => Real.exp (-(q 0 * margin (imPart z)))) μ := by
    refine (integrable_const (1 : ℝ)).mono' ?_ (hμ.mono fun q hq => ?_)
    · exact (by fun_prop : Continuous fun q : Fin 4 → ℝ =>
        Real.exp (-(q 0 * margin (imPart z)))).aestronglyMeasurable
    · rw [Real.norm_eq_abs, abs_of_pos (Real.exp_pos _)]
      exact Real.exp_le_one_iff.mpr (neg_nonpos.mpr (mul_nonneg hq.1 hm))
  exact norm_integral_le_of_norm_le hint (hμ.mono fun q hq => norm_phase_le_exp_margin hq z)

end Finite

/-- The transform of the spatially reflected measure is `∫ exp (i (q₀ z₀ - q⃗·z⃗)) dμ`, the
Lorentz-convention transform of `μ` (compare `phase_spatialReflect_realPoint`). -/
theorem coneLaplace_map_spatialReflect (μ : Measure (Fin 4 → ℝ)) (z : Fin 4 → ℂ) :
    coneLaplace (μ.map spatialReflect) z = ∫ q, phase (spatialReflect q) z ∂μ :=
  integral_map continuous_spatialReflect.aemeasurable
    (continuous_phase_left z).aestronglyMeasurable

theorem ae_map_spatialReflect (μ : Measure (Fin 4 → ℝ)) (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone) :
    ∀ᵐ q ∂(μ.map spatialReflect), q ∈ closedForwardCone :=
  (ae_map_iff continuous_spatialReflect.aemeasurable
    isClosed_closedForwardCone.measurableSet).2 (hμ.mono fun _ hq => spatialReflect_mem hq)

/-! ### Boundary values -/

/-- A real point of spacetime, viewed in `ℂ⁴`. -/
def realPoint (x : Fin 4 → ℝ) : Fin 4 → ℂ := fun i => (x i : ℂ)

/-- The approach path `x + i ε η` to the real point `x`. -/
def approach (η : Fin 4 → ℝ) (ε : ℝ) (x : Fin 4 → ℝ) : Fin 4 → ℂ :=
  fun i => (x i : ℂ) + ((ε * η i : ℝ) : ℂ) * Complex.I

/-- At real points the reflected phase is the Lorentz plane wave
`exp (-i minkowskiPair q x)`, the Lorentz-convention plane wave (`minkowskiPair` is the
coordinate form of the project's `lorentzInner`). -/
theorem phase_spatialReflect_realPoint (q x : Fin 4 → ℝ) :
    phase (spatialReflect q) (realPoint x) =
      Complex.exp (-(Complex.I * (minkowskiPair q x : ℂ))) := by
  rw [phase, minkowskiPair]
  congr 1
  simp only [spatialReflect, realPoint, Fin.sum_univ_four, Matrix.cons_val_zero,
    Matrix.cons_val_one, Matrix.cons_val]
  push_cast
  ring

theorem imPart_approach (η : Fin 4 → ℝ) (ε : ℝ) (x : Fin 4 → ℝ) :
    imPart (approach η ε x) = fun i => ε * η i := by
  ext i
  simp [imPart, approach]

theorem approach_zero (η x : Fin 4 → ℝ) : approach η 0 x = realPoint x := by
  ext i
  simp [approach, realPoint]

theorem smul_mem_closedForwardCone {η : Fin 4 → ℝ} (hη : η ∈ closedForwardCone) {ε : ℝ}
    (hε : 0 ≤ ε) : (fun i => ε * η i) ∈ closedForwardCone := by
  have h := hη.2
  rw [minkowskiSq] at h
  rw [closedForwardCone, mem_ofPred_eq, minkowskiSq]
  refine ⟨mul_nonneg hε hη.1, ?_⟩
  show -(ε * η 0) ^ 2 + (ε * η 1) ^ 2 + (ε * η 2) ^ 2 + (ε * η 3) ^ 2 ≤ 0
  have he : -(ε * η 0) ^ 2 + (ε * η 1) ^ 2 + (ε * η 2) ^ 2 + (ε * η 3) ^ 2 =
      ε ^ 2 * (-(η 0) ^ 2 + (η 1) ^ 2 + (η 2) ^ 2 + (η 3) ^ 2) := by ring
  rw [he]
  exact mul_nonpos_of_nonneg_of_nonpos (sq_nonneg ε) h

theorem approach_mem {η : Fin 4 → ℝ} (hη : η ∈ closedForwardCone) {ε : ℝ} (hε : 0 ≤ ε)
    (x : Fin 4 → ℝ) : approach η ε x ∈ closedForwardTube := by
  show imPart (approach η ε x) ∈ closedForwardCone
  rw [imPart_approach]
  exact smul_mem_closedForwardCone hη hε

theorem realPoint_mem (x : Fin 4 → ℝ) : realPoint x ∈ closedForwardTube := by
  rw [← approach_zero 0 x]
  exact approach_mem ⟨le_rfl, by simp [minkowskiSq]⟩ le_rfl x

theorem continuous_approach_eps (η x : Fin 4 → ℝ) : Continuous (fun ε => approach η ε x) := by
  unfold approach
  fun_prop

theorem continuous_approach (η : Fin 4 → ℝ) (ε : ℝ) : Continuous (approach η ε) := by
  unfold approach
  fun_prop

theorem continuous_realPoint : Continuous realPoint := by
  unfold realPoint
  fun_prop

theorem norm_phase_realPoint (q x : Fin 4 → ℝ) : ‖phase q (realPoint x)‖ = 1 := by
  rw [norm_phase]
  simp [imPart, realPoint]

/-- `phase q (x + iεη) = phase q x · exp (-ε q·η)`. -/
theorem phase_approach (q η : Fin 4 → ℝ) (ε : ℝ) (x : Fin 4 → ℝ) :
    phase q (approach η ε x) =
      phase q (realPoint x) * (Real.exp (-(ε * ∑ i, q i * η i)) : ℂ) := by
  rw [phase, phase, Complex.ofReal_exp, ← Complex.exp_add]
  congr 1
  simp only [approach, realPoint, Fin.sum_univ_four]
  push_cast
  linear_combination (ε * ((q 0 : ℂ) * η 0 + q 1 * η 1 + q 2 * η 2 + q 3 * η 3)) * Complex.I_sq

section Boundary

variable (μ : Measure (Fin 4 → ℝ)) [IsFiniteMeasure μ]

/-- The real boundary function `x ↦ ∫ exp (i q·x) dμ(q)` is continuous; it is bounded by
`μ(ℝ⁴)` by `norm_coneLaplace_le` and `realPoint_mem`. -/
theorem continuous_coneLaplace_realPoint (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone) :
    Continuous (fun x => coneLaplace μ (realPoint x)) :=
  (continuousOn_coneLaplace_closedTube μ hμ).comp_continuous continuous_realPoint realPoint_mem

/-- Pointwise boundary value along `x + iεη`, `ε → 0⁺` taken within `[0, ∞)`. -/
theorem tendsto_coneLaplace_approach (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone)
    {η : Fin 4 → ℝ} (hη : η ∈ closedForwardCone) (x : Fin 4 → ℝ) :
    Tendsto (fun ε => coneLaplace μ (approach η ε x)) (𝓝[≥] 0)
      (𝓝 (coneLaplace μ (realPoint x))) := by
  have hc := continuousOn_coneLaplace_closedTube μ hμ (realPoint x) (realPoint_mem x)
  have hp : Tendsto (fun ε => approach η ε x) (𝓝[≥] 0)
      (𝓝[closedForwardTube] (realPoint x)) := by
    refine tendsto_nhdsWithin_iff.2 ⟨?_, ?_⟩
    · have h := (continuous_approach_eps η x).tendsto 0
      rw [approach_zero] at h
      exact h.mono_left nhdsWithin_le_nhds
    · exact eventually_nhdsWithin_of_forall fun ε hε => approach_mem hη hε x
  exact hc.tendsto.comp hp

theorem tendsto_coneLaplace_smeared_Ici (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone)
    {η : Fin 4 → ℝ} (hη : η ∈ closedForwardCone) {ν : Measure (Fin 4 → ℝ)}
    {g : (Fin 4 → ℝ) → ℂ} (hg : Integrable g ν) :
    Tendsto (fun ε => ∫ x, coneLaplace μ (approach η ε x) * g x ∂ν) (𝓝[≥] 0)
      (𝓝 (∫ x, coneLaplace μ (realPoint x) * g x ∂ν)) := by
  refine tendsto_integral_filter_of_dominated_convergence (fun x => μ.real univ * ‖g x‖) ?_ ?_
    (hg.norm.const_mul _)
    (ae_of_all _ fun x => (tendsto_coneLaplace_approach μ hμ hη x).mul_const (g x))
  · refine eventually_nhdsWithin_of_forall fun ε hε => ?_
    exact ((continuousOn_coneLaplace_closedTube μ hμ).comp_continuous (continuous_approach η ε)
      (fun x => approach_mem hη hε x)).aestronglyMeasurable.mul hg.aestronglyMeasurable
  · refine eventually_nhdsWithin_of_forall fun ε hε => ae_of_all _ fun x => ?_
    rw [norm_mul]
    exact mul_le_mul_of_nonneg_right (norm_coneLaplace_le μ hμ (approach_mem hη hε x))
      (norm_nonneg _)

/-- **Smeared boundary values.** For any direction `η` in the closed cone, any measure `ν` on
`ℝ⁴` and any `g ∈ L¹(ν)`, `∫ F(x + iεη) g(x) dν(x) → ∫ F(x) g(x) dν(x)` as `ε → 0⁺`. -/
theorem tendsto_coneLaplace_smeared (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone)
    {η : Fin 4 → ℝ} (hη : η ∈ closedForwardCone) {ν : Measure (Fin 4 → ℝ)}
    {g : (Fin 4 → ℝ) → ℂ} (hg : Integrable g ν) :
    Tendsto (fun ε => ∫ x, coneLaplace μ (approach η ε x) * g x ∂ν) (𝓝[>] 0)
      (𝓝 (∫ x, coneLaplace μ (realPoint x) * g x ∂ν)) :=
  (tendsto_coneLaplace_smeared_Ici μ hμ hη hg).mono_left
    (nhdsWithin_mono _ Ioi_subset_Ici_self)

/-- Spectral form of the smeared boundary value: `∫ F(x) g(x) dν = ∫ ĝ(q) dμ(q)` with
`ĝ(q) = ∫ exp (i q·x) g(x) dν(x)`. No cone hypothesis is needed at real points. -/
theorem smeared_boundary_eq_spectral {ν : Measure (Fin 4 → ℝ)} [SFinite ν]
    {g : (Fin 4 → ℝ) → ℂ} (hg : Integrable g ν) :
    ∫ x, coneLaplace μ (realPoint x) * g x ∂ν =
      ∫ q, (∫ x, phase q (realPoint x) * g x ∂ν) ∂μ := by
  have hint : Integrable (Function.uncurry fun x q => phase q (realPoint x) * g x)
      (ν.prod μ) := by
    refine (hg.norm.comp_fst μ).mono' ?_ (ae_of_all _ fun p => ?_)
    · refine AEStronglyMeasurable.mul ?_ hg.aestronglyMeasurable.comp_fst
      exact (by unfold phase realPoint; fun_prop :
        Continuous fun p : (Fin 4 → ℝ) × (Fin 4 → ℝ) =>
          phase p.2 (realPoint p.1)).aestronglyMeasurable
    · show ‖phase p.2 (realPoint p.1) * g p.1‖ ≤ ‖g p.1‖
      rw [norm_mul, norm_phase_realPoint, one_mul]
  calc ∫ x, coneLaplace μ (realPoint x) * g x ∂ν
      = ∫ x, ∫ q, phase q (realPoint x) * g x ∂μ ∂ν := by
        refine integral_congr_ae (ae_of_all _ fun x => ?_)
        simp only [coneLaplace]
        exact (integral_mul_const (g x) _).symm
    _ = ∫ q, (∫ x, phase q (realPoint x) * g x ∂ν) ∂μ := integral_integral_swap hint

/-- Spectral form before the limit: approaching along `η` damps each spectral component by
`exp (-ε q·η) ≤ 1`. -/
theorem smeared_approach_eq_spectral (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone)
    {η : Fin 4 → ℝ} (hη : η ∈ closedForwardCone) {ε : ℝ} (hε : 0 ≤ ε)
    {ν : Measure (Fin 4 → ℝ)} [SFinite ν] {g : (Fin 4 → ℝ) → ℂ} (hg : Integrable g ν) :
    ∫ x, coneLaplace μ (approach η ε x) * g x ∂ν =
      ∫ q, (Real.exp (-(ε * ∑ i, q i * η i)) : ℂ) *
        (∫ x, phase q (realPoint x) * g x ∂ν) ∂μ := by
  have hint : Integrable (Function.uncurry fun x q => phase q (approach η ε x) * g x)
      (ν.prod μ) := by
    refine (hg.norm.comp_fst μ).mono' ?_ ?_
    · refine AEStronglyMeasurable.mul ?_ hg.aestronglyMeasurable.comp_fst
      exact (by unfold phase approach; fun_prop :
        Continuous fun p : (Fin 4 → ℝ) × (Fin 4 → ℝ) =>
          phase p.2 (approach η ε p.1)).aestronglyMeasurable
    · filter_upwards [Measure.quasiMeasurePreserving_snd.ae hμ] with p hp
      show ‖phase p.2 (approach η ε p.1) * g p.1‖ ≤ ‖g p.1‖
      rw [norm_mul]
      exact mul_le_of_le_one_left (norm_nonneg _)
        (norm_phase_le_one hp (approach_mem hη hε p.1))
  calc ∫ x, coneLaplace μ (approach η ε x) * g x ∂ν
      = ∫ x, ∫ q, phase q (approach η ε x) * g x ∂μ ∂ν := by
        refine integral_congr_ae (ae_of_all _ fun x => ?_)
        simp only [coneLaplace]
        exact (integral_mul_const (g x) _).symm
    _ = ∫ q, (∫ x, phase q (approach η ε x) * g x ∂ν) ∂μ := integral_integral_swap hint
    _ = ∫ q, (Real.exp (-(ε * ∑ i, q i * η i)) : ℂ) *
          (∫ x, phase q (realPoint x) * g x ∂ν) ∂μ := by
        refine integral_congr_ae (ae_of_all _ fun q => ?_)
        simp only
        rw [← integral_const_mul]
        refine integral_congr_ae (ae_of_all _ fun x => ?_)
        simp only
        rw [phase_approach]
        ring

end Boundary

/-! ### Several-variable analyticity by the exponential series -/

/-- The `n`-fold product `(h₁, …, hₙ) ↦ ∏ (i q·hⱼ)` of the phase form. -/
def phasePower (n : ℕ) (q : Fin 4 → ℝ) :
    ContinuousMultilinearMap ℂ (fun _ : Fin n => Fin 4 → ℂ) ℂ :=
  (ContinuousMultilinearMap.mkPiAlgebra ℂ (Fin n) ℂ).compContinuousLinearMap
    (fun _ => phaseForm q)

theorem phasePower_apply_const (n : ℕ) (q : Fin 4 → ℝ) (h : Fin 4 → ℂ) :
    phasePower n q (fun _ => h) = (phaseForm q h) ^ n := by
  simp [phasePower, ContinuousMultilinearMap.mkPiAlgebra_apply, Finset.prod_const]

theorem norm_phasePower_le {q : Fin 4 → ℝ} (hq : q ∈ closedForwardCone) (n : ℕ) :
    ‖phasePower n q‖ ≤ (4 * q 0) ^ n := by
  refine (ContinuousMultilinearMap.norm_compContinuousLinearMap_le _ _).trans ?_
  rw [ContinuousMultilinearMap.norm_mkPiAlgebra, one_mul, Finset.prod_const, Finset.card_univ,
    Fintype.card_fin]
  exact pow_le_pow_left₀ (norm_nonneg _) (norm_phaseForm_le hq) n

theorem continuous_phasePower (n : ℕ) : Continuous (phasePower n) := by
  have h1 : Continuous fun q : Fin 4 → ℝ =>
      ContinuousMultilinearMap.compContinuousLinearMapContinuousMultilinear ℂ
        (fun _ : Fin n => Fin 4 → ℂ) (fun _ : Fin n => ℂ) ℂ (fun _ => phaseForm q) :=
    (ContinuousMultilinearMap.compContinuousLinearMapContinuousMultilinear ℂ
        (fun _ : Fin n => Fin 4 → ℂ) (fun _ : Fin n => ℂ) ℂ).cont.comp
      (continuous_pi fun _ => continuous_phaseForm)
  have h2 := h1.clm_apply
    (continuous_const (y := ContinuousMultilinearMap.mkPiAlgebra ℂ (Fin n) ℂ))
  exact h2.congr fun q => by simp [phasePower]

/-- The `n`-th Taylor integrand at `z`. -/
def seriesTerm (z : Fin 4 → ℂ) (n : ℕ) (q : Fin 4 → ℝ) :
    ContinuousMultilinearMap ℂ (fun _ : Fin n => Fin 4 → ℂ) ℂ :=
  ((n.factorial : ℂ)⁻¹ * phase q z) • phasePower n q

theorem continuous_seriesTerm (z : Fin 4 → ℂ) (n : ℕ) : Continuous (seriesTerm z n) :=
  (continuous_const.mul (continuous_phase_left z)).smul (continuous_phasePower n)

theorem seriesTerm_apply_const (z : Fin 4 → ℂ) (n : ℕ) (q : Fin 4 → ℝ) (h : Fin 4 → ℂ) :
    seriesTerm z n q (fun _ => h) = (n.factorial : ℂ)⁻¹ * phase q z * (phaseForm q h) ^ n := by
  rw [seriesTerm, smul_apply, phasePower_apply_const, smul_eq_mul]

theorem norm_seriesTerm_le {q : Fin 4 → ℝ} (hq : q ∈ closedForwardCone) (z : Fin 4 → ℂ)
    (n : ℕ) : ‖seriesTerm z n q‖ ≤
      (n.factorial : ℝ)⁻¹ * Real.exp (-(q 0 * margin (imPart z))) * (4 * q 0) ^ n := by
  rw [seriesTerm, norm_smul, norm_mul, norm_inv, Complex.norm_natCast]
  have h1 := norm_phase_le_exp_margin hq z
  have h2 := norm_phasePower_le hq n
  gcongr

/-- Scalar estimate behind the radius: `(4t s)ⁿ/n! · e^{-tm} ≤ e^{-tm/2}` when `8s ≤ m`. -/
theorem scalar_bound {t m s : ℝ} (ht : 0 ≤ t) (hs : 0 ≤ s) (hsm : 8 * s ≤ m) (n : ℕ) :
    (n.factorial : ℝ)⁻¹ * Real.exp (-(t * m)) * (4 * t * s) ^ n ≤ Real.exp (-(t * m) / 2) := by
  have hx : 0 ≤ 4 * t * s := by positivity
  have h1 : (4 * t * s) ^ n / n.factorial ≤ Real.exp (4 * t * s) :=
    Real.pow_div_factorial_le_exp _ hx n
  have h2 : Real.exp (4 * t * s) * Real.exp (-(t * m)) ≤ Real.exp (-(t * m) / 2) := by
    rw [← Real.exp_add]
    apply Real.exp_le_exp.mpr
    nlinarith
  calc (n.factorial : ℝ)⁻¹ * Real.exp (-(t * m)) * (4 * t * s) ^ n
      = ((4 * t * s) ^ n / n.factorial) * Real.exp (-(t * m)) := by ring
    _ ≤ Real.exp (4 * t * s) * Real.exp (-(t * m)) :=
        mul_le_mul_of_nonneg_right h1 (Real.exp_pos _).le
    _ ≤ _ := h2

/-- Scalar estimate behind integrability: `(4t)ⁿ/n! · e^{-tm} ≤ (8/m)ⁿ`. -/
theorem scalar_bound_const {t m : ℝ} (ht : 0 ≤ t) (hm : 0 < m) (n : ℕ) :
    (n.factorial : ℝ)⁻¹ * Real.exp (-(t * m)) * (4 * t) ^ n ≤ (8 / m) ^ n := by
  have h := scalar_bound ht (le_of_lt (div_pos hm (by norm_num : (0 : ℝ) < 8)))
    (show 8 * (m / 8) ≤ m by linarith) n
  have he : Real.exp (-(t * m) / 2) ≤ 1 :=
    Real.exp_le_one_iff.mpr (by nlinarith)
  have hk : (4 * t * (m / 8)) ^ n = (4 * t) ^ n * (m / 8) ^ n := by rw [mul_pow]
  have hpos : 0 < (m / 8) ^ n := by positivity
  have h' : (n.factorial : ℝ)⁻¹ * Real.exp (-(t * m)) * (4 * t) ^ n * (m / 8) ^ n ≤ 1 := by
    calc _ = (n.factorial : ℝ)⁻¹ * Real.exp (-(t * m)) * (4 * t * (m / 8)) ^ n := by rw [hk]; ring
      _ ≤ 1 := h.trans he
  have h8 : (8 / m) ^ n * (m / 8) ^ n = 1 := by
    rw [← mul_pow]
    field_simp
    simp
  nlinarith

/-- `∑ₙ (n!)⁻¹ c xⁿ = c eˣ`. -/
theorem tsum_bound (c x : ℝ) : ∑' n : ℕ, (n.factorial : ℝ)⁻¹ * c * x ^ n = c * Real.exp x := by
  rw [Real.exp_eq_exp_ℝ, NormedSpace.exp_eq_tsum_div]
  dsimp only
  rw [← tsum_mul_left]
  congr 1
  funext n
  rw [div_eq_mul_inv]
  ring

section Analytic

variable (μ : Measure (Fin 4 → ℝ)) [IsFiniteMeasure μ]

/-- Taylor series of `coneLaplace μ` at `z`: `pₙ = ∫ (n!)⁻¹ e^{iq·z} (iq·)^{⊗n} dμ`. -/
def coneLaplaceSeries (z : Fin 4 → ℂ) : FormalMultilinearSeries ℂ (Fin 4 → ℂ) ℂ :=
  fun n => ∫ q, seriesTerm z n q ∂μ

theorem integrable_seriesTerm (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone) {z : Fin 4 → ℂ}
    (hz : z ∈ forwardTube) (n : ℕ) : Integrable (seriesTerm z n) μ := by
  have hm := (mem_forwardTube_iff z).1 hz
  refine (integrable_const ((8 / margin (imPart z)) ^ n)).mono'
    (continuous_seriesTerm z n).aestronglyMeasurable (hμ.mono fun q hq => ?_)
  exact (norm_seriesTerm_le hq z n).trans (scalar_bound_const hq.1 hm n)

theorem coneLaplaceSeries_apply_const (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone) {z : Fin 4 → ℂ}
    (hz : z ∈ forwardTube) (n : ℕ) (h : Fin 4 → ℂ) :
    coneLaplaceSeries μ z n (fun _ => h) =
      ∫ q, (n.factorial : ℂ)⁻¹ * phase q z * (phaseForm q h) ^ n ∂μ := by
  have hc := ContinuousLinearMap.integral_comp_comm
    (ContinuousMultilinearMap.apply ℂ (fun _ : Fin n => Fin 4 → ℂ) ℂ (fun _ => h))
    (integrable_seriesTerm μ hμ hz n)
  simp only [ContinuousMultilinearMap.apply_apply, seriesTerm_apply_const] at hc
  rw [coneLaplaceSeries, ← hc]

theorem phase_add (q : Fin 4 → ℝ) (z h : Fin 4 → ℂ) :
    phase q (z + h) = phase q z * Complex.exp (phaseForm q h) := by
  rw [phase, phase, phaseForm_apply, ← Complex.exp_add]
  congr 1
  simp only [Pi.add_apply, mul_add, Finset.sum_add_distrib]

theorem hasSum_seriesTerm (q : Fin 4 → ℝ) (z h : Fin 4 → ℂ) :
    HasSum (fun n => (n.factorial : ℂ)⁻¹ * phase q z * (phaseForm q h) ^ n) (phase q (z + h)) := by
  have h1 := (NormedSpace.expSeries_div_hasSum_exp (phaseForm q h)).mul_left (phase q z)
  rw [← Complex.exp_eq_exp_ℂ, ← phase_add] at h1
  convert h1 using 1
  funext n
  rw [div_eq_mul_inv]
  ring

theorem hasFPowerSeriesOnBall_coneLaplace (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone)
    {z : Fin 4 → ℂ} (hz : z ∈ forwardTube) :
    HasFPowerSeriesOnBall (coneLaplace μ) (coneLaplaceSeries μ z) z
      (ENNReal.ofReal (margin (imPart z) / 8)) := by
  have hm := (mem_forwardTube_iff z).1 hz
  set m := margin (imPart z) with hm_def
  have hr : 0 < m / 8 := by positivity
  refine ⟨?_, ENNReal.ofReal_pos.2 hr, ?_⟩
  · -- radius
    have hrr : ENNReal.ofReal (m / 8) = (((m / 8).toNNReal : ℝ≥0) : ℝ≥0∞) := rfl
    rw [hrr]
    refine FormalMultilinearSeries.le_radius_of_bound _ (μ.real univ) fun n => ?_
    rw [Real.coe_toNNReal _ hr.le]
    show ‖∫ q, seriesTerm z n q ∂μ‖ * (m / 8) ^ n ≤ μ.real univ
    have hb : ‖∫ q, ((m / 8 : ℝ) : ℂ) ^ n • seriesTerm z n q ∂μ‖ ≤ 1 * μ.real univ := by
      refine norm_integral_le_of_norm_le_const (hμ.mono fun q hq => ?_)
      rw [norm_smul, norm_pow, Complex.norm_real, Real.norm_of_nonneg hr.le]
      have h1 := norm_seriesTerm_le hq z n
      have h2 := scalar_bound hq.1 hr.le (show 8 * (m / 8) ≤ m by linarith) n
      have h3 : Real.exp (-(q 0 * m) / 2) ≤ 1 :=
        Real.exp_le_one_iff.mpr (by nlinarith [hq.1])
      calc (m / 8) ^ n * ‖seriesTerm z n q‖
          ≤ (m / 8) ^ n * ((n.factorial : ℝ)⁻¹ * Real.exp (-(q 0 * m)) * (4 * q 0) ^ n) :=
            mul_le_mul_of_nonneg_left h1 (by positivity)
        _ = (n.factorial : ℝ)⁻¹ * Real.exp (-(q 0 * m)) * (4 * q 0 * (m / 8)) ^ n := by
            rw [mul_pow (4 * q 0) (m / 8) n]; ring
        _ ≤ 1 := h2.trans h3
    rw [integral_smul, norm_smul, norm_pow, Complex.norm_real, Real.norm_of_nonneg hr.le] at hb
    rw [mul_comm]
    simpa using hb
  · -- convergence
    intro h hh
    have hh' : ‖h‖ < m / 8 := by
      rw [Metric.mem_eball, edist_zero_right, ENNReal.ofReal] at hh
      have := ENNReal.coe_lt_coe.1 (by simpa using hh)
      exact (Real.lt_toNNReal_iff_coe_lt).1 this
    simp only [coneLaplaceSeries_apply_const μ hμ hz]
    refine hasSum_integral_of_dominated_convergence
      (fun n q => (n.factorial : ℝ)⁻¹ * Real.exp (-(q 0 * m)) * (4 * q 0 * ‖h‖) ^ n)
      (fun n => ?_) (fun n => hμ.mono fun q hq => ?_) ?_ ?_
      (ae_of_all _ fun q => hasSum_seriesTerm q z h)
    · exact ((continuous_const.mul (continuous_phase_left z)).mul
        (((continuous_phaseForm.clm_apply continuous_const)).pow n)).aestronglyMeasurable
    · rw [norm_mul, norm_mul, norm_inv, Complex.norm_natCast, norm_pow, mul_pow]
      have hL : ‖phaseForm q h‖ ≤ 4 * q 0 * ‖h‖ :=
        ((phaseForm q).le_opNorm h).trans
          (mul_le_mul_of_nonneg_right (norm_phaseForm_le hq) (norm_nonneg _))
      rw [← mul_pow]
      exact mul_le_mul (mul_le_mul_of_nonneg_left (norm_phase_le_exp_margin hq z)
        (by positivity)) (pow_le_pow_left₀ (norm_nonneg _) hL n) (by positivity)
        (by positivity)
    · exact ae_of_all _ fun q => by
        have := (Real.summable_pow_div_factorial (4 * q 0 * ‖h‖)).mul_left
          (Real.exp (-(q 0 * m)))
        convert this using 1
        funext n
        rw [div_eq_mul_inv]
        ring
    · have htsum : (fun q : Fin 4 → ℝ => ∑' n : ℕ,
          (n.factorial : ℝ)⁻¹ * Real.exp (-(q 0 * m)) * (4 * q 0 * ‖h‖) ^ n) =
            fun q => Real.exp (-(q 0 * m)) * Real.exp (4 * q 0 * ‖h‖) :=
        funext fun q => tsum_bound _ _
      rw [htsum]
      refine (integrable_const (1 : ℝ)).mono' ?_ (hμ.mono fun q hq => ?_)
      · exact (by fun_prop : Continuous fun q : Fin 4 → ℝ =>
          Real.exp (-(q 0 * m)) * Real.exp (4 * q 0 * ‖h‖)).aestronglyMeasurable
      · rw [Real.norm_eq_abs, abs_of_pos (by positivity), ← Real.exp_add]
        apply Real.exp_le_one_iff.mpr
        have hq0 : 0 ≤ q 0 := hq.1
        nlinarith [norm_nonneg h]

/-- **Several-variable analyticity on the open forward tube.** -/
theorem analyticAt_coneLaplace (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone) {z : Fin 4 → ℂ}
    (hz : z ∈ forwardTube) : AnalyticAt ℂ (coneLaplace μ) z :=
  ⟨_, _, hasFPowerSeriesOnBall_coneLaplace μ hμ hz⟩

theorem analyticOnNhd_coneLaplace (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone) :
    AnalyticOnNhd ℂ (coneLaplace μ) forwardTube := fun _ hz =>
  analyticAt_coneLaplace μ hμ hz

theorem analyticOn_coneLaplace (hμ : ∀ᵐ q ∂μ, q ∈ closedForwardCone) :
    AnalyticOn ℂ (coneLaplace μ) forwardTube :=
  (analyticOnNhd_coneLaplace μ hμ).analyticOn

end Analytic

/-! ### Concrete instances and controls -/

theorem coneLaplace_dirac (p : Fin 4 → ℝ) (z : Fin 4 → ℂ) :
    coneLaplace (Measure.dirac p) z = phase p z := by
  simp [coneLaplace, integral_dirac]

theorem ae_dirac_mem {p : Fin 4 → ℝ} (hp : p ∈ closedForwardCone) :
    ∀ᵐ q ∂(Measure.dirac p), q ∈ closedForwardCone := by
  rw [ae_dirac_eq]
  exact Filter.eventually_pure.2 hp

/-- The point `(i, 0, 0, 0)`. -/
def timeI : Fin 4 → ℂ := ![Complex.I, 0, 0, 0]

theorem timeI_mem_forwardTube : timeI ∈ forwardTube := by
  rw [mem_forwardTube_iff, margin, spatialNorm]
  simp [imPart, timeI]

/-- The unit time direction `(1, 0, 0, 0)`. -/
def timeDir : Fin 4 → ℝ := ![1, 0, 0, 0]

theorem timeDir_mem : timeDir ∈ closedForwardCone :=
  ⟨by simp [timeDir], by simp [timeDir, minkowskiSq]⟩

/-- **Control: the cone-support hypothesis is load-bearing.** A unit mass at the
negative-energy vector `(-1, 0, 0, 0)` has `‖F(i, 0, 0, 0)‖ = e > 1 = μ(ℝ⁴)`, so
`norm_coneLaplace_le` fails without the support hypothesis. -/
theorem support_hypothesis_load_bearing :
    timeI ∈ forwardTube ∧
      (Measure.dirac (![-1, 0, 0, 0] : Fin 4 → ℝ)).real univ <
        ‖coneLaplace (Measure.dirac (![-1, 0, 0, 0] : Fin 4 → ℝ)) timeI‖ := by
  refine ⟨timeI_mem_forwardTube, ?_⟩
  rw [coneLaplace_dirac, norm_phase]
  simp [imPart, timeI, Fin.sum_univ_four]

/-- **Control: the naive bound without the support hypothesis is false.** -/
theorem naive_norm_bound_false :
    ¬ ∀ (μ : Measure (Fin 4 → ℝ)) [IsFiniteMeasure μ] (z : Fin 4 → ℂ),
      z ∈ closedForwardTube → ‖coneLaplace μ z‖ ≤ μ.real univ := by
  intro h
  have hb := h (Measure.dirac (![-1, 0, 0, 0] : Fin 4 → ℝ)) timeI
    (forwardTube_subset_closed timeI_mem_forwardTube)
  exact absurd hb (not_le.2 support_hypothesis_load_bearing.2)

/-- **Control: the closed-tube hypothesis is load-bearing.** A unit mass at `(1, 0, 0, 0)`,
inside the cone, has `‖F(-i, 0, 0, 0)‖ = e > 1` at a point outside the closed tube. -/
theorem closed_tube_hypothesis_load_bearing :
    timeDir ∈ closedForwardCone ∧ -timeI ∉ closedForwardTube ∧
      (Measure.dirac timeDir).real univ < ‖coneLaplace (Measure.dirac timeDir) (-timeI)‖ := by
  refine ⟨timeDir_mem, ?_, ?_⟩
  · rw [mem_closedForwardTube_iff, margin, spatialNorm]
    simp [imPart, timeI]
  · rw [coneLaplace_dirac, norm_phase]
    simp [imPart, timeI, timeDir, Fin.sum_univ_four]

/-! #### A heavy-tailed cone measure: the real boundary is an edge -/

/-- The cone point `(n², 0, 0, 0)`. -/
def heavyPoint (n : ℕ) : Fin 4 → ℝ := ![(n : ℝ) ^ 2, 0, 0, 0]

theorem heavyPoint_mem (n : ℕ) : heavyPoint n ∈ closedForwardCone := by
  refine ⟨?_, ?_⟩ <;> simp [heavyPoint, minkowskiSq]

/-- `heavyTail = ∑ₙ 2⁻ⁿ δ_(n², 0, 0, 0)`: a finite measure (mass 2) carried by the cone whose
energy has no exponential moment. -/
def heavyTail : Measure (Fin 4 → ℝ) :=
  Measure.sum fun n : ℕ => ((2 : ℝ≥0∞)⁻¹ ^ n) • Measure.dirac (heavyPoint n)

theorem heavyTail_univ : heavyTail univ = 2 := by
  rw [heavyTail, Measure.sum_apply _ MeasurableSet.univ]
  simp only [Measure.smul_apply, measure_univ, smul_eq_mul, mul_one]
  rw [ENNReal.tsum_geometric, ENNReal.one_sub_inv_two, inv_inv]

instance isFiniteMeasure_heavyTail : IsFiniteMeasure heavyTail :=
  ⟨by rw [heavyTail_univ]; exact ENNReal.ofNat_lt_top⟩

theorem heavyTail_real_univ : heavyTail.real univ = 2 := by
  simp [measureReal_def, heavyTail_univ]

theorem ae_heavyTail : ∀ᵐ q ∂heavyTail, q ∈ closedForwardCone := by
  rw [heavyTail, Measure.ae_sum_iff]
  intro n
  exact Measure.ae_smul_measure (ae_dirac_mem (heavyPoint_mem n)) _

/-- At the real point `0` the transform is the total mass `2`. -/
theorem coneLaplace_heavyTail_realPoint_zero : coneLaplace heavyTail (realPoint 0) = 2 := by
  have h1 : ∀ q : Fin 4 → ℝ, phase q (realPoint 0) = 1 := fun q => by
    simp [phase, realPoint]
  simp only [coneLaplace, h1, integral_const, heavyTail_real_univ]
  simp

theorem norm_phase_heavyPoint_approach (n : ℕ) (ε : ℝ) :
    ‖phase (heavyPoint n) (approach timeDir ε 0)‖ = Real.exp (-ε * (n : ℝ) ^ 2) := by
  rw [norm_phase, imPart_approach]
  congr 1
  simp [heavyPoint, timeDir, Fin.sum_univ_four]
  ring

/-- `2ⁿ ≤ exp (s n²)` once `s n ≥ 1`. -/
theorem two_pow_le_exp {s : ℝ} {n : ℕ} (hn : 1 ≤ s * n) :
    (2 : ℝ) ^ n ≤ Real.exp (s * (n : ℝ) ^ 2) := by
  have h1 : (2 : ℝ) ≤ Real.exp (s * n) := by
    have := Real.add_one_le_exp (s * n)
    linarith
  have h2 : Real.exp (s * (n : ℝ) ^ 2) = Real.exp (s * n) ^ n := by
    rw [← Real.exp_nat_mul]
    congr 1
    ring
  rw [h2]
  exact pow_le_pow_left₀ (by norm_num) h1 n

/-- Below the real boundary (`Im z = (ε, 0, 0, 0)` with `ε < 0`) the defining integral of the
heavy-tailed transform diverges: `∑ₙ 2⁻ⁿ exp (|ε| n²) = ∞`. -/
theorem not_integrable_heavyTail_past {ε : ℝ} (hε : ε < 0) :
    ¬ Integrable (fun q => phase q (approach timeDir ε 0)) heavyTail := by
  intro hi
  have hfin : ∫⁻ q, ‖phase q (approach timeDir ε 0)‖ₑ ∂heavyTail < ⊤ := hi.2
  rw [heavyTail, lintegral_sum_measure] at hfin
  simp only [lintegral_smul_measure, lintegral_dirac, smul_eq_mul] at hfin
  have ht := ENNReal.tendsto_atTop_zero_of_tsum_ne_top hfin.ne
  obtain ⟨n, hlt, hn⟩ := ((ht.eventually (eventually_lt_nhds zero_lt_one)).and
    (eventually_ge_atTop ⌈(-ε)⁻¹⌉₊)).exists
  have hpos : 0 < -ε := neg_pos.2 hε
  have hs : 1 ≤ (-ε) * n := by
    have h1 : (-ε)⁻¹ ≤ (n : ℝ) := (Nat.le_ceil _).trans (by exact_mod_cast hn)
    calc (1 : ℝ) = (-ε) * (-ε)⁻¹ := (mul_inv_cancel₀ hpos.ne').symm
      _ ≤ (-ε) * n := mul_le_mul_of_nonneg_left h1 hpos.le
  have hb := two_pow_le_exp hs
  have he : ‖phase (heavyPoint n) (approach timeDir ε 0)‖ₑ =
      ENNReal.ofReal (Real.exp ((-ε) * (n : ℝ) ^ 2)) := by
    rw [← ofReal_norm, norm_phase_heavyPoint_approach]
  have hge : (1 : ℝ≥0∞) ≤ (2 : ℝ≥0∞)⁻¹ ^ n * ‖phase (heavyPoint n) (approach timeDir ε 0)‖ₑ := by
    rw [he]
    calc (1 : ℝ≥0∞) = (2 : ℝ≥0∞)⁻¹ ^ n * 2 ^ n := by
          rw [← mul_pow, ENNReal.inv_mul_cancel two_ne_zero ENNReal.ofNat_ne_top, one_pow]
      _ ≤ (2 : ℝ≥0∞)⁻¹ ^ n * ENNReal.ofReal (Real.exp ((-ε) * (n : ℝ) ^ 2)) := by
          gcongr
          calc (2 : ℝ≥0∞) ^ n = ENNReal.ofReal ((2 : ℝ) ^ n) := by
                rw [ENNReal.ofReal_pow (by norm_num)]
                simp
            _ ≤ _ := ENNReal.ofReal_le_ofReal hb
  exact absurd (hge.trans_lt hlt) (lt_irrefl _)

/-- Hence (Bochner convention) the transform is `0` below the real boundary. -/
theorem coneLaplace_heavyTail_past {ε : ℝ} (hε : ε < 0) :
    coneLaplace heavyTail (approach timeDir ε 0) = 0 :=
  integral_undef (not_integrable_heavyTail_past hε)

theorem tendsto_heavyTail_past :
    Tendsto (fun ε => coneLaplace heavyTail (approach timeDir ε 0)) (𝓝[<] 0) (𝓝 0) :=
  tendsto_const_nhds.congr' (eventually_nhdsWithin_of_forall fun _ hε =>
    (coneLaplace_heavyTail_past hε).symm)

/-- Positive control: from the future side the same transform does tend to its boundary
value `2`, as `tendsto_coneLaplace_approach` says. -/
example : Tendsto (fun ε => coneLaplace heavyTail (approach timeDir ε 0)) (𝓝[≥] 0) (𝓝 2) := by
  have h := tendsto_coneLaplace_approach heavyTail ae_heavyTail timeDir_mem 0
  rwa [coneLaplace_heavyTail_realPoint_zero] at h

/-- **Control: the boundary limit from the past side is false.** The smeared statement of
`tendsto_coneLaplace_smeared` with `ε → 0⁻` in place of `ε → 0⁺` fails for `heavyTail`,
`η = (1, 0, 0, 0)`, `ν = δ₀` and `g = 1`: the left limit is `0`, the boundary value `2`. -/
theorem past_side_limit_false :
    ¬ ∀ (μ : Measure (Fin 4 → ℝ)) [IsFiniteMeasure μ], (∀ᵐ q ∂μ, q ∈ closedForwardCone) →
      ∀ η ∈ closedForwardCone, ∀ (ν : Measure (Fin 4 → ℝ)) (g : (Fin 4 → ℝ) → ℂ),
        Integrable g ν →
        Tendsto (fun ε => ∫ x, coneLaplace μ (approach η ε x) * g x ∂ν) (𝓝[<] 0)
          (𝓝 (∫ x, coneLaplace μ (realPoint x) * g x ∂ν)) := by
  intro h
  have h1 := h heavyTail ae_heavyTail timeDir timeDir_mem (Measure.dirac 0) (fun _ => 1)
    (integrable_const _)
  simp only [integral_dirac, mul_one, coneLaplace_heavyTail_realPoint_zero] at h1
  have h2 := tendsto_nhds_unique h1 tendsto_heavyTail_past
  norm_num at h2

/-- **Control: complex differentiability fails on the closed tube.** For `heavyTail` the
transform is not even continuous at the real point `0` as a function on `ℂ⁴`, so
`coneLaplace_hasFDerivAt` cannot be extended from the open tube to the closed one. -/
theorem closed_tube_derivative_false :
    ¬ ∀ (μ : Measure (Fin 4 → ℝ)) [IsFiniteMeasure μ], (∀ᵐ q ∂μ, q ∈ closedForwardCone) →
      ∀ z ∈ closedForwardTube, DifferentiableAt ℂ (coneLaplace μ) z := by
  intro h
  have hd := h heavyTail ae_heavyTail (realPoint 0) (realPoint_mem 0)
  have hp := (continuous_approach_eps timeDir 0).tendsto 0
  rw [approach_zero] at hp
  have hc := (hd.continuousAt.tendsto.comp hp).mono_left
    (nhdsWithin_le_nhds (s := Iio (0 : ℝ)))
  rw [coneLaplace_heavyTail_realPoint_zero] at hc
  have h2 := tendsto_nhds_unique hc tendsto_heavyTail_past
  norm_num at h2

/-! #### Massless instance -/

/-- A null (massless) momentum, on the boundary of the cone. -/
def nullMomentum : Fin 4 → ℝ := ![1, 1, 0, 0]

theorem nullMomentum_mem : nullMomentum ∈ closedForwardCone ∧
    minkowskiSq nullMomentum = 0 := by
  refine ⟨⟨by simp [nullMomentum], ?_⟩, ?_⟩ <;> simp [minkowskiSq, nullMomentum]

/-- Non-degenerate massless instance: the transform of a unit null mass is the nonconstant
entire function `exp (i (z₀ + z₁))`, and the theorems of this module apply to it. -/
theorem coneLaplace_null (z : Fin 4 → ℂ) :
    coneLaplace (Measure.dirac nullMomentum) z = Complex.exp (Complex.I * (z 0 + z 1)) := by
  rw [coneLaplace_dirac, phase]
  simp [nullMomentum, Fin.sum_univ_four]

example : HasFDerivAt (coneLaplace (Measure.dirac nullMomentum))
    (coneLaplaceDeriv (Measure.dirac nullMomentum) timeI) timeI :=
  coneLaplace_hasFDerivAt _ (ae_dirac_mem nullMomentum_mem.1) timeI_mem_forwardTube

example : ContinuousOn (coneLaplace (Measure.dirac nullMomentum)) closedForwardTube :=
  continuousOn_coneLaplace_closedTube _ (ae_dirac_mem nullMomentum_mem.1)

example (g : (Fin 4 → ℝ) → ℂ) (hg : Integrable g) :
    Tendsto (fun ε => ∫ x, coneLaplace (Measure.dirac nullMomentum)
        (approach timeDir ε x) * g x) (𝓝[>] 0)
      (𝓝 (∫ x, coneLaplace (Measure.dirac nullMomentum) (realPoint x) * g x)) :=
  tendsto_coneLaplace_smeared _ (ae_dirac_mem nullMomentum_mem.1) timeDir_mem hg

example : AnalyticOn ℂ (coneLaplace (Measure.dirac nullMomentum)) forwardTube :=
  analyticOn_coneLaplace _ (ae_dirac_mem nullMomentum_mem.1)

#check @coneLaplace_hasFDerivAt
#check @hasFPowerSeriesOnBall_coneLaplace
#check @continuousOn_coneLaplace_closedTube
#check @norm_coneLaplace_le
#check @tendsto_coneLaplace_smeared
#check @past_side_limit_false
#check @closed_tube_derivative_false

assert_pure_kernel minkowskiPair_self
assert_pure_kernel mem_closedForwardCone_iff
assert_pure_kernel open_cone_iff
assert_pure_kernel isClosed_closedForwardCone
assert_pure_kernel pairing_lower
assert_pure_kernel abs_coord_le
assert_pure_kernel spatialReflect_mem
assert_pure_kernel isOpen_forwardTube
assert_pure_kernel isClosed_closedForwardTube
assert_pure_kernel norm_phase
assert_pure_kernel norm_phase_le_one
assert_pure_kernel norm_phaseForm_le
assert_pure_kernel hasFDerivAt_phase
assert_pure_kernel norm_derivative_le
assert_pure_kernel integrable_phase
assert_pure_kernel coneLaplace_hasFDerivAt
assert_pure_kernel differentiableOn_coneLaplace
assert_pure_kernel analyticOnNhd_coneLaplace_line
assert_pure_kernel continuousOn_coneLaplace_closedTube
assert_pure_kernel norm_coneLaplace_le
assert_pure_kernel norm_coneLaplace_le_margin
assert_pure_kernel coneLaplace_map_spatialReflect
assert_pure_kernel ae_map_spatialReflect
assert_pure_kernel phase_spatialReflect_realPoint
assert_pure_kernel approach_mem
assert_pure_kernel phase_approach
assert_pure_kernel continuous_coneLaplace_realPoint
assert_pure_kernel tendsto_coneLaplace_approach
assert_pure_kernel tendsto_coneLaplace_smeared_Ici
assert_pure_kernel tendsto_coneLaplace_smeared
assert_pure_kernel smeared_boundary_eq_spectral
assert_pure_kernel smeared_approach_eq_spectral
assert_pure_kernel phasePower_apply_const
assert_pure_kernel norm_phasePower_le
assert_pure_kernel continuous_phasePower
assert_pure_kernel norm_seriesTerm_le
assert_pure_kernel scalar_bound
assert_pure_kernel scalar_bound_const
assert_pure_kernel tsum_bound
assert_pure_kernel integrable_seriesTerm
assert_pure_kernel coneLaplaceSeries_apply_const
assert_pure_kernel phase_add
assert_pure_kernel hasSum_seriesTerm
assert_pure_kernel hasFPowerSeriesOnBall_coneLaplace
assert_pure_kernel analyticAt_coneLaplace
assert_pure_kernel analyticOnNhd_coneLaplace
assert_pure_kernel analyticOn_coneLaplace
assert_pure_kernel naive_norm_bound_false
assert_pure_kernel spatialNorm_nonneg
assert_pure_kernel spatialNorm_sq
assert_pure_kernel continuous_margin
assert_pure_kernel continuous_spatialReflect
assert_pure_kernel continuous_imPart
assert_pure_kernel mem_forwardTube_iff
assert_pure_kernel mem_closedForwardTube_iff
assert_pure_kernel forwardTube_subset_closed
assert_pure_kernel continuous_phase_left
assert_pure_kernel continuous_phase_right
assert_pure_kernel norm_phase_le_exp_margin
assert_pure_kernel phaseForm_apply
assert_pure_kernel continuous_phaseForm
assert_pure_kernel imPart_approach
assert_pure_kernel approach_zero
assert_pure_kernel smul_mem_closedForwardCone
assert_pure_kernel realPoint_mem
assert_pure_kernel continuous_approach_eps
assert_pure_kernel continuous_approach
assert_pure_kernel continuous_realPoint
assert_pure_kernel norm_phase_realPoint
assert_pure_kernel continuous_seriesTerm
assert_pure_kernel seriesTerm_apply_const
assert_pure_kernel coneLaplace_dirac
assert_pure_kernel ae_dirac_mem
assert_pure_kernel timeI_mem_forwardTube
assert_pure_kernel timeDir_mem
assert_pure_kernel support_hypothesis_load_bearing
assert_pure_kernel closed_tube_hypothesis_load_bearing
assert_pure_kernel heavyPoint_mem
assert_pure_kernel heavyTail_univ
assert_pure_kernel heavyTail_real_univ
assert_pure_kernel ae_heavyTail
assert_pure_kernel coneLaplace_heavyTail_realPoint_zero
assert_pure_kernel norm_phase_heavyPoint_approach
assert_pure_kernel two_pow_le_exp
assert_pure_kernel not_integrable_heavyTail_past
assert_pure_kernel coneLaplace_heavyTail_past
assert_pure_kernel tendsto_heavyTail_past
assert_pure_kernel past_side_limit_false
assert_pure_kernel closed_tube_derivative_false
assert_pure_kernel nullMomentum_mem
assert_pure_kernel coneLaplace_null

#print axioms coneLaplace_hasFDerivAt
#print axioms hasFPowerSeriesOnBall_coneLaplace
#print axioms analyticOnNhd_coneLaplace
#print axioms naive_norm_bound_false
#print axioms analyticOnNhd_coneLaplace_line
#print axioms continuousOn_coneLaplace_closedTube
#print axioms norm_coneLaplace_le
#print axioms norm_coneLaplace_le_margin
#print axioms tendsto_coneLaplace_smeared
#print axioms smeared_boundary_eq_spectral
#print axioms smeared_approach_eq_spectral
#print axioms coneLaplace_map_spatialReflect
#print axioms support_hypothesis_load_bearing
#print axioms closed_tube_hypothesis_load_bearing
#print axioms past_side_limit_false
#print axioms closed_tube_derivative_false

end PhysProof.ForwardConeLaplace
