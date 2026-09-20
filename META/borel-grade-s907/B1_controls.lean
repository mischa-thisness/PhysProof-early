import PhysProof.Analysis.UnboundedOperator.OffDiagOperator
import PhysProof.Analysis.SpectralTheory.BoundedBorelIntegration
import PhysProof.Analysis.SpectralTheory.SpectralUniqueness

open Finset Matrix MeasureTheory

namespace PhysProof
namespace BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-! # Sesquilinearity in the states, and the norm bound, at Borel grade

Port of the all-sets chain (`SpectralMeasure.lean` 1849-2355, 2356-2500) to
`BorelPVM`.  Every step below evaluates `E.proj S hS` on a set `S` that arrives
already carrying its `MeasurableSet` witness from `Measure.ext` — no projection
on a non-measurable set is ever formed. -/

/-! ## Measure-level bricks -/

/-- `μ_{−v} = μ_v` at Borel grade. -/
theorem scalarPVMMeasureB_neg (E : BorelPVM H) (v : H) :
    scalarPVMMeasureB E (-v) = scalarPVMMeasureB E v := by
  ext S hS
  simp only [scalarPVMMeasureB_apply E _ S hS, map_neg, norm_neg]

/-- `μ_{i v} = μ_v` at Borel grade. -/
theorem scalarPVMMeasureB_I_smul (E : BorelPVM H) (v : H) :
    scalarPVMMeasureB E (Complex.I • v) = scalarPVMMeasureB E v := by
  ext S hS
  simp only [scalarPVMMeasureB_apply E _ S hS, map_smul, norm_smul,
    Complex.norm_I, one_mul]

/-- **The hexagon identity for the Borel diagonal scalar spectral measures.**

  `μ_{a+b+c} + μ_{a−c} + μ_{b−c} = μ_{a+b−c} + μ_{a+c} + μ_{b+c}`,

an equality of **positive** measures.  Proved by `Measure.ext` from the
all-sets-grade-free Hilbert-space identity
`ProjectionValuedMeasure.norm_sq_polarization_add` applied to
`E(S)a, E(S)b, E(S)c` — the set `S` is supplied by `Measure.ext` together with
its measurability witness. -/
theorem scalarPVMMeasureB_hexagon (E : BorelPVM H) (a b c : H) :
    scalarPVMMeasureB E (a + b + c) + scalarPVMMeasureB E (a - c)
        + scalarPVMMeasureB E (b - c)
      = scalarPVMMeasureB E (a + b - c) + scalarPVMMeasureB E (a + c)
        + scalarPVMMeasureB E (b + c) := by
  ext S hS
  simp only [Measure.add_apply, scalarPVMMeasureB_apply E _ S hS]
  have hsq : ∀ z : H, ‖(E.proj S hS).toClm z‖ * ‖(E.proj S hS).toClm z‖
      = ‖(E.proj S hS).toClm z‖ ^ 2 := fun z => (sq _).symm
  simp only [hsq]
  rw [← ENNReal.ofReal_add (by positivity) (by positivity),
      ← ENNReal.ofReal_add (by positivity) (by positivity),
      ← ENNReal.ofReal_add (by positivity) (by positivity),
      ← ENNReal.ofReal_add (by positivity) (by positivity)]
  congr 1
  simp only [map_add, map_sub]
  exact ProjectionValuedMeasure.norm_sq_polarization_add
    ((E.proj S hS).toClm a) ((E.proj S hS).toClm b) ((E.proj S hS).toClm c)

/-- The hexagon identity in the shifted-state form the *right* slot needs:

  `μ_{x+u+v} + μ_{x−u} + μ_{x−v} = μ_{x−u−v} + μ_{x+u} + μ_{x+v}`. -/
theorem scalarPVMMeasureB_shift_add (E : BorelPVM H) (x u v : H) :
    scalarPVMMeasureB E (x + u + v) + scalarPVMMeasureB E (x - u)
        + scalarPVMMeasureB E (x - v)
      = scalarPVMMeasureB E (x - u - v) + scalarPVMMeasureB E (x + u)
        + scalarPVMMeasureB E (x + v) := by
  have h := scalarPVMMeasureB_hexagon E u v x
  have e1 : u + v + x = x + u + v := by abel
  have e2 : u - x = -(x - u) := by abel
  have e3 : v - x = -(x - v) := by abel
  have e4 : u + v - x = -(x - u - v) := by abel
  have e5 : u + x = x + u := by abel
  have e6 : v + x = x + v := by abel
  rw [e1, e2, e3, e4, e5, e6, scalarPVMMeasureB_neg, scalarPVMMeasureB_neg,
      scalarPVMMeasureB_neg] at h
  exact h

/-- Integrate a positive-measure triple identity at Borel grade. -/
private theorem integral_tripleB_of_measure_eq {f : ℝ → ℂ} {C : ℝ}
    (E : BorelPVM H) (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C)
    {p q r p' q' r' : H}
    (hm : scalarPVMMeasureB E p + scalarPVMMeasureB E q + scalarPVMMeasureB E r
        = scalarPVMMeasureB E p' + scalarPVMMeasureB E q'
          + scalarPVMMeasureB E r') :
    (∫ t, f t ∂(scalarPVMMeasureB E p)) + (∫ t, f t ∂(scalarPVMMeasureB E q))
        + (∫ t, f t ∂(scalarPVMMeasureB E r))
      = (∫ t, f t ∂(scalarPVMMeasureB E p'))
        + (∫ t, f t ∂(scalarPVMMeasureB E q'))
        + (∫ t, f t ∂(scalarPVMMeasureB E r')) := by
  have I : ∀ v : H, Integrable f (scalarPVMMeasureB E v) := fun v =>
    scalarPVMMeasureB_integrable_of_bounded E v hf_meas.aestronglyMeasurable hf_bdd
  have three : ∀ μ ν ρ : Measure ℝ, Integrable f μ → Integrable f ν →
      Integrable f ρ →
      (∫ t, f t ∂μ) + (∫ t, f t ∂ν) + (∫ t, f t ∂ρ) = ∫ t, f t ∂(μ + ν + ρ) := by
    intro μ ν ρ h1 h2 h3
    rw [integral_add_measure (h1.add_measure h2) h3, integral_add_measure h1 h2]
  rw [three _ _ _ (I p) (I q) (I r), three _ _ _ (I p') (I q') (I r'), hm]

/-! ## Additivity in each state slot, general bounded measurable symbol -/

/-- **Additivity in the right state** at Borel grade, general bounded
measurable symbol. -/
theorem offDiagIntegralB_add_right_of_bounded (E : BorelPVM H)
    (x y₁ y₂ : H) {f : ℝ → ℂ} {C : ℝ}
    (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    offDiagIntegralB E f x (y₁ + y₂)
      = offDiagIntegralB E f x y₁ + offDiagIntegralB E f x y₂ := by
  have hre := integral_tripleB_of_measure_eq E hf_meas hf_bdd
    (scalarPVMMeasureB_shift_add E x y₁ y₂)
  have him := integral_tripleB_of_measure_eq E hf_meas hf_bdd
    (scalarPVMMeasureB_shift_add E x (-(Complex.I • y₁)) (-(Complex.I • y₂)))
  have a1 : x + y₁ + y₂ = x + (y₁ + y₂) := by abel
  have a2 : x - y₁ - y₂ = x - (y₁ + y₂) := by abel
  have b1 : x + -(Complex.I • y₁) + -(Complex.I • y₂)
      = x - Complex.I • (y₁ + y₂) := by rw [smul_add]; abel
  have b2 : x - -(Complex.I • y₁) = x + Complex.I • y₁ := by abel
  have b3 : x - -(Complex.I • y₂) = x + Complex.I • y₂ := by abel
  have b4 : x - -(Complex.I • y₁) - -(Complex.I • y₂)
      = x + Complex.I • (y₁ + y₂) := by rw [smul_add]; abel
  have b5 : x + -(Complex.I • y₁) = x - Complex.I • y₁ := by abel
  have b6 : x + -(Complex.I • y₂) = x - Complex.I • y₂ := by abel
  rw [a1, a2] at hre
  rw [b1, b4, b2, b3, b5, b6] at him
  simp only [offDiagIntegralB]
  linear_combination hre / 4 + Complex.I * him / 4

/-- **(1) Additivity in the left state** at Borel grade, general bounded
measurable symbol. -/
theorem offDiagIntegralB_add_left_of_bounded (E : BorelPVM H)
    (x₁ x₂ y : H) {f : ℝ → ℂ} {C : ℝ}
    (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    offDiagIntegralB E f (x₁ + x₂) y
      = offDiagIntegralB E f x₁ y + offDiagIntegralB E f x₂ y := by
  have hre := integral_tripleB_of_measure_eq E hf_meas hf_bdd
    (scalarPVMMeasureB_hexagon E x₁ x₂ y)
  have him := integral_tripleB_of_measure_eq E hf_meas hf_bdd
    (scalarPVMMeasureB_hexagon E x₁ x₂ (-(Complex.I • y)))
  have c1 : x₁ + x₂ + -(Complex.I • y) = x₁ + x₂ - Complex.I • y := by abel
  have c4 : x₁ + x₂ - -(Complex.I • y) = x₁ + x₂ + Complex.I • y := by abel
  have c2 : x₁ - -(Complex.I • y) = x₁ + Complex.I • y := by abel
  have c3 : x₂ - -(Complex.I • y) = x₂ + Complex.I • y := by abel
  have c5 : x₁ + -(Complex.I • y) = x₁ - Complex.I • y := by abel
  have c6 : x₂ + -(Complex.I • y) = x₂ - Complex.I • y := by abel
  rw [c1, c4, c2, c3, c5, c6] at him
  simp only [offDiagIntegralB]
  linear_combination hre / 4 + Complex.I * him / 4

/-! ## Vanishing, oddness, `i`-homogeneity (hypothesis-free) -/

/-- The Borel off-diagonal integral vanishes when the right state is `0`. -/
theorem offDiagIntegralB_zero_right (E : BorelPVM H) (f : ℝ → ℂ) (x : H) :
    offDiagIntegralB E f x 0 = 0 := by
  simp only [offDiagIntegralB, add_zero, sub_zero, smul_zero]
  ring

/-- The Borel off-diagonal integral vanishes when the left state is `0`. -/
theorem offDiagIntegralB_zero_left (E : BorelPVM H) (f : ℝ → ℂ) (y : H) :
    offDiagIntegralB E f 0 y = 0 := by
  simp only [offDiagIntegralB, zero_add, zero_sub, scalarPVMMeasureB_neg]
  ring

/-- Oddness in the right state, for any symbol. -/
theorem offDiagIntegralB_neg_right (E : BorelPVM H) (f : ℝ → ℂ) (x y : H) :
    offDiagIntegralB E f x (-y) = -offDiagIntegralB E f x y := by
  have h1 : x + -y = x - y := by abel
  have h2 : x - -y = x + y := by abel
  have h3 : x - Complex.I • -y = x + Complex.I • y := by rw [smul_neg]; abel
  have h4 : x + Complex.I • -y = x - Complex.I • y := by rw [smul_neg]; abel
  simp only [offDiagIntegralB, h1, h2, h3, h4]
  ring

/-- Oddness in the left state, for any symbol. -/
theorem offDiagIntegralB_neg_left (E : BorelPVM H) (f : ℝ → ℂ) (x y : H) :
    offDiagIntegralB E f (-x) y = -offDiagIntegralB E f x y := by
  have h1 : -x + y = -(x - y) := by abel
  have h2 : -x - y = -(x + y) := by abel
  have h3 : -x - Complex.I • y = -(x + Complex.I • y) := by abel
  have h4 : -x + Complex.I • y = -(x - Complex.I • y) := by abel
  simp only [offDiagIntegralB, h1, h2, h3, h4, scalarPVMMeasureB_neg]
  ring

/-- `i`-homogeneity in the right state, for any symbol. -/
theorem offDiagIntegralB_I_smul_right (E : BorelPVM H) (f : ℝ → ℂ) (x y : H) :
    offDiagIntegralB E f x (Complex.I • y)
      = Complex.I * offDiagIntegralB E f x y := by
  have h1 : x - Complex.I • (Complex.I • y) = x + y := by
    rw [smul_smul, Complex.I_mul_I, neg_one_smul]; abel
  have h2 : x + Complex.I • (Complex.I • y) = x - y := by
    rw [smul_smul, Complex.I_mul_I, neg_one_smul]; abel
  simp only [offDiagIntegralB, h1, h2]
  linear_combination (((∫ t, f t ∂(scalarPVMMeasureB E (x + Complex.I • y)))
      - (∫ t, f t ∂(scalarPVMMeasureB E (x - Complex.I • y)))) / 4)
    * Complex.I_sq

/-- `i`-homogeneity in the left state, *conjugated*, for any symbol. -/
theorem offDiagIntegralB_I_smul_left (E : BorelPVM H) (f : ℝ → ℂ) (x y : H) :
    offDiagIntegralB E f (Complex.I • x) y
      = -Complex.I * offDiagIntegralB E f x y := by
  have e1 : Complex.I • x + y = Complex.I • (x - Complex.I • y) := by
    rw [smul_sub, smul_smul, Complex.I_mul_I, neg_one_smul]; abel
  have e2 : Complex.I • x - y = Complex.I • (x + Complex.I • y) := by
    rw [smul_add, smul_smul, Complex.I_mul_I, neg_one_smul]; abel
  have e3 : Complex.I • x - Complex.I • y = Complex.I • (x - y) :=
    (smul_sub _ _ _).symm
  have e4 : Complex.I • x + Complex.I • y = Complex.I • (x + y) :=
    (smul_add _ _ _).symm
  simp only [offDiagIntegralB, e1, e2, e3, e4, scalarPVMMeasureB_I_smul]
  linear_combination (((∫ t, f t ∂(scalarPVMMeasureB E (x - Complex.I • y)))
      - (∫ t, f t ∂(scalarPVMMeasureB E (x + Complex.I • y)))) / 4)
    * Complex.I_sq

/-! ## The quadratic bound -/

/-- Total mass of `μ_v` as a real number: `μ_v(ℝ) = ‖v‖²`. -/
theorem scalarPVMMeasureB_real_univ (E : BorelPVM H) (v : H) :
    (scalarPVMMeasureB E v).real Set.univ = ‖v‖ ^ 2 := by
  rw [MeasureTheory.measureReal_def, scalarPVMMeasureB_univ,
      ENNReal.toReal_ofReal (mul_self_nonneg _)]
  ring

/-- Each diagonal integral is bounded by `C‖v‖²`. -/
theorem norm_integral_scalarPVMMeasureB_le (E : BorelPVM H) (v : H)
    {f : ℝ → ℂ} {C : ℝ} (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    ‖∫ t, f t ∂(scalarPVMMeasureB E v)‖ ≤ C * ‖v‖ ^ 2 := by
  have := MeasureTheory.norm_integral_le_of_norm_le_const
    (μ := scalarPVMMeasureB E v) (f := f) (C := C)
    (Filter.Eventually.of_forall hf_bdd)
  rwa [scalarPVMMeasureB_real_univ] at this

/-- **The quadratic bound** at Borel grade:
`‖∫ f dμ_{x,y}‖ ≤ C (‖x‖² + ‖y‖²)`. -/
theorem norm_offDiagIntegralB_le (E : BorelPVM H) (x y : H)
    {f : ℝ → ℂ} {C : ℝ} (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    ‖offDiagIntegralB E f x y‖ ≤ C * (‖x‖ ^ 2 + ‖y‖ ^ 2) := by
  have hIy : ‖Complex.I • y‖ = ‖y‖ := by
    rw [norm_smul, Complex.norm_I, one_mul]
  have hb := fun v : H => norm_integral_scalarPVMMeasureB_le E v hf_bdd
  have hpar1 := parallelogram_law_with_norm ℂ x y
  have hpar2 := parallelogram_law_with_norm ℂ x (Complex.I • y)
  rw [hIy] at hpar2
  set A := ∫ t, f t ∂(scalarPVMMeasureB E (x + y))
  set B := ∫ t, f t ∂(scalarPVMMeasureB E (x - y))
  set D := ∫ t, f t ∂(scalarPVMMeasureB E (x - Complex.I • y))
  set F := ∫ t, f t ∂(scalarPVMMeasureB E (x + Complex.I • y))
  have hstep : ‖(A - B + (D - F) * Complex.I) / 4‖
      ≤ (‖A‖ + ‖B‖ + ‖D‖ + ‖F‖) / 4 := by
    rw [norm_div]
    have h4 : ‖(4 : ℂ)‖ = 4 := by norm_num
    rw [h4]
    gcongr
    calc ‖A - B + (D - F) * Complex.I‖
        ≤ ‖A - B‖ + ‖(D - F) * Complex.I‖ := norm_add_le _ _
      _ ≤ (‖A‖ + ‖B‖) + (‖D‖ + ‖F‖) := by
          gcongr
          · exact norm_sub_le _ _
          · rw [norm_mul, Complex.norm_I, mul_one]; exact norm_sub_le _ _
      _ = ‖A‖ + ‖B‖ + ‖D‖ + ‖F‖ := by ring
  refine le_trans (le_trans (le_of_eq (by rw [offDiagIntegralB])) hstep) ?_
  have e1 : C * ‖x + y‖ ^ 2 + C * ‖x - y‖ ^ 2
      = C * (2 * (‖x‖ ^ 2 + ‖y‖ ^ 2)) := by rw [← mul_add, hpar1]
  have e2 : C * ‖x + Complex.I • y‖ ^ 2 + C * ‖x - Complex.I • y‖ ^ 2
      = C * (2 * (‖x‖ ^ 2 + ‖y‖ ^ 2)) := by rw [← mul_add, hpar2]
  linarith [hb (x + y), hb (x - y), hb (x - Complex.I • y),
    hb (x + Complex.I • y)]

/-! ## Homogeneity in the right state -/

/-- The right slot of the Borel off-diagonal integral as an additive
homomorphism. -/
noncomputable def offDiagRightHomB (E : BorelPVM H) (x : H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) : H →+ ℂ :=
  AddMonoidHom.mk' (fun y => offDiagIntegralB E f x y)
    (fun y₁ y₂ => offDiagIntegralB_add_right_of_bounded E x y₁ y₂ hf_meas hf_bdd)

/-- `offDiagRightHomB` is the off-diagonal integral, definitionally. -/
theorem offDiagRightHomB_apply (E : BorelPVM H) (x y : H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    offDiagRightHomB E x f hf_meas hf_bdd y = offDiagIntegralB E f x y := rfl

/-- `ℕ`-homogeneity in the right state. -/
theorem offDiagIntegralB_nsmul_right (E : BorelPVM H) (x y : H) (n : ℕ)
    {f : ℝ → ℂ} {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    offDiagIntegralB E f x (n • y) = n • offDiagIntegralB E f x y :=
  map_nsmul (offDiagRightHomB E x f hf_meas hf_bdd) n y

/-- The estimate that converts the quadratic bound into continuity. -/
theorem norm_offDiagIntegralB_le_of_norm_le_inv (E : BorelPVM H) (x : H)
    {f : ℝ → ℂ} {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C)
    (n : ℕ) (hn : 0 < n) (w : H) (hw : ‖w‖ ≤ 1 / n) :
    ‖offDiagIntegralB E f x w‖ ≤ C * (‖x‖ ^ 2 + 1) / n := by
  have hC : 0 ≤ C := le_trans (norm_nonneg (f 0)) (hf_bdd 0)
  have hnR : (0 : ℝ) < n := by exact_mod_cast hn
  have hnorm_nsmul : ‖(n : ℕ) • w‖ = n * ‖w‖ := by
    rw [← Nat.cast_smul_eq_nsmul ℝ, norm_smul]; simp
  have hnw : ‖(n : ℕ) • w‖ ≤ 1 := by
    rw [hnorm_nsmul]
    calc (n : ℝ) * ‖w‖ ≤ (n : ℝ) * (1 / n) := by gcongr
      _ = 1 := by field_simp
  have hbig := norm_offDiagIntegralB_le E x ((n : ℕ) • w) hf_bdd
  rw [offDiagIntegralB_nsmul_right E x w n hf_meas hf_bdd] at hbig
  have hns : ‖(n : ℕ) • offDiagIntegralB E f x w‖
      = n * ‖offDiagIntegralB E f x w‖ := by
    rw [nsmul_eq_mul, norm_mul]; simp
  rw [hns] at hbig
  have hsq : C * (‖x‖ ^ 2 + ‖(n : ℕ) • w‖ ^ 2) ≤ C * (‖x‖ ^ 2 + 1) := by
    have h1 : ‖(n : ℕ) • w‖ ^ 2 ≤ 1 := by
      nlinarith [norm_nonneg ((n : ℕ) • w)]
    nlinarith
  rw [le_div_iff₀ hnR]
  linarith

/-- Continuity in the right state. -/
theorem continuous_offDiagIntegralB_right (E : BorelPVM H) (x : H)
    {f : ℝ → ℂ} {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    Continuous (fun y => offDiagIntegralB E f x y) := by
  have hC : 0 ≤ C := le_trans (norm_nonneg (f 0)) (hf_bdd 0)
  refine continuous_of_continuousAt_zero (offDiagRightHomB E x f hf_meas hf_bdd) ?_
  show ContinuousAt (fun y => offDiagIntegralB E f x y) 0
  rw [ContinuousAt, offDiagIntegralB_zero_right, NormedAddGroup.tendsto_nhds_zero]
  intro ε hε
  obtain ⟨n, hn⟩ := exists_nat_gt (C * (‖x‖ ^ 2 + 1) / ε)
  have hnn : (0 : ℝ) ≤ C * (‖x‖ ^ 2 + 1) / ε := by positivity
  have hnR : (0 : ℝ) < n := lt_of_le_of_lt hnn hn
  have hnpos : 0 < n := by exact_mod_cast hnR
  filter_upwards [Metric.ball_mem_nhds (0 : H)
    (show (0 : ℝ) < 1 / n by positivity)] with w hw
  have hwle : ‖w‖ ≤ 1 / n := by
    have hd : dist w (0 : H) < 1 / n := hw
    rw [dist_eq_norm, sub_zero] at hd
    exact hd.le
  calc ‖offDiagIntegralB E f x w‖
      ≤ C * (‖x‖ ^ 2 + 1) / n :=
        norm_offDiagIntegralB_le_of_norm_le_inv E x hf_meas hf_bdd n hnpos w hwle
    _ < ε := by
        rw [div_lt_iff₀ hnR]
        rw [div_lt_iff₀ hε] at hn
        linarith

/-- `ℝ`-homogeneity in the right state. -/
theorem offDiagIntegralB_real_smul_right (E : BorelPVM H) (r : ℝ) (x y : H)
    {f : ℝ → ℂ} {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    offDiagIntegralB E f x (r • y) = (r : ℂ) * offDiagIntegralB E f x y := by
  have hcont : Continuous ⇑(offDiagRightHomB E x f hf_meas hf_bdd) :=
    continuous_offDiagIntegralB_right E x hf_meas hf_bdd
  have hmap :=
    ((offDiagRightHomB E x f hf_meas hf_bdd).toRealLinearMap hcont).map_smul r y
  have hco : ∀ z : H,
      ((offDiagRightHomB E x f hf_meas hf_bdd).toRealLinearMap hcont) z
        = offDiagIntegralB E f x z := fun _ => rfl
  rw [← hco (r • y), hmap, hco y]
  rw [← Complex.coe_smul, smul_eq_mul]

/-- **(3) ℂ-homogeneity in the right state**:
`∫ f dμ_{x, c y} = c ∫ f dμ_{x,y}`. -/
theorem offDiagIntegralB_smul_right_of_bounded (E : BorelPVM H) (c : ℂ)
    (x y : H) {f : ℝ → ℂ} {C : ℝ} (hf_meas : Measurable f)
    (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    offDiagIntegralB E f x (c • y) = c * offDiagIntegralB E f x y := by
  have hdec : c • y = (c.re : ℝ) • y + (c.im : ℝ) • (Complex.I • y) := by
    rw [← Complex.coe_smul, ← Complex.coe_smul, smul_smul, ← add_smul,
      Complex.re_add_im]
  rw [hdec, offDiagIntegralB_add_right_of_bounded E _ _ _ hf_meas hf_bdd,
      offDiagIntegralB_real_smul_right E _ _ _ hf_meas hf_bdd,
      offDiagIntegralB_real_smul_right E _ _ _ hf_meas hf_bdd,
      offDiagIntegralB_I_smul_right]
  linear_combination (offDiagIntegralB E f x y) * Complex.re_add_im c

/-! ## (4) The sesquilinear bound -/

/-- **(4) The sesquilinear bound at Borel grade**:
`‖∫ f dμ_{x,y}‖ ≤ 2C‖x‖‖y‖`.

Obtained from the quadratic `norm_offDiagIntegralB_le` by the rescaling
`y ↦ t y` with `t = ‖x‖/‖y‖`, after `x = 0` and `y = 0` are handled
separately.  The constant `2C` is not sharp; it is what this route yields and
what the Riesz representation needs. -/
theorem norm_offDiagIntegralB_le_mul (E : BorelPVM H) (x y : H)
    {f : ℝ → ℂ} {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    ‖offDiagIntegralB E f x y‖ ≤ 2 * C * (‖x‖ * ‖y‖) := by
  have hC : 0 ≤ C := le_trans (norm_nonneg (f 0)) (hf_bdd 0)
  rcases eq_or_ne y 0 with rfl | hy
  · rw [offDiagIntegralB_zero_right]; simp
  rcases eq_or_ne x 0 with rfl | hx
  · rw [offDiagIntegralB_zero_left]; simp
  have hy0 : 0 < ‖y‖ := norm_pos_iff.mpr hy
  have hx0 : 0 < ‖x‖ := norm_pos_iff.mpr hx
  set t : ℝ := ‖x‖ / ‖y‖ with ht_def
  have ht : 0 < t := div_pos hx0 hy0
  have hbd := norm_offDiagIntegralB_le E x (t • y) hf_bdd
  rw [offDiagIntegralB_real_smul_right E t x y hf_meas hf_bdd, norm_mul,
      Complex.norm_real, Real.norm_eq_abs, abs_of_pos ht] at hbd
  have hty : ‖t • y‖ = ‖x‖ := by
    rw [norm_smul, Real.norm_eq_abs, abs_of_pos ht, ht_def]; field_simp
  rw [hty] at hbd
  have key : t * ‖offDiagIntegralB E f x y‖ ≤ t * (2 * C * (‖x‖ * ‖y‖)) := by
    have ht_eq : t * (2 * C * (‖x‖ * ‖y‖)) = C * (‖x‖ ^ 2 + ‖x‖ ^ 2) := by
      rw [ht_def]; field_simp; ring
    rw [ht_eq]; exact hbd
  exact le_of_mul_le_mul_left key ht

/-! ## Homogeneity in the left state -/

/-- The left slot as an additive homomorphism. -/
noncomputable def offDiagLeftHomB (E : BorelPVM H) (y : H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) : H →+ ℂ :=
  AddMonoidHom.mk' (fun x => offDiagIntegralB E f x y)
    (fun x₁ x₂ => offDiagIntegralB_add_left_of_bounded E x₁ x₂ y hf_meas hf_bdd)

/-- The shrinking estimate in the left state. -/
theorem norm_offDiagIntegralB_left_le_of_norm_le_inv (E : BorelPVM H) (y : H)
    {f : ℝ → ℂ} {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C)
    (n : ℕ) (hn : 0 < n) (w : H) (hw : ‖w‖ ≤ 1 / n) :
    ‖offDiagIntegralB E f w y‖ ≤ C * (‖y‖ ^ 2 + 1) / n := by
  have hC : 0 ≤ C := le_trans (norm_nonneg (f 0)) (hf_bdd 0)
  have hnR : (0 : ℝ) < n := by exact_mod_cast hn
  have hnorm_nsmul : ‖(n : ℕ) • w‖ = n * ‖w‖ := by
    rw [← Nat.cast_smul_eq_nsmul ℝ, norm_smul]; simp
  have hnw : ‖(n : ℕ) • w‖ ≤ 1 := by
    rw [hnorm_nsmul]
    calc (n : ℝ) * ‖w‖ ≤ (n : ℝ) * (1 / n) := by gcongr
      _ = 1 := by field_simp
  have hbig := norm_offDiagIntegralB_le E ((n : ℕ) • w) y hf_bdd
  have hns0 : offDiagIntegralB E f ((n : ℕ) • w) y
      = n • offDiagIntegralB E f w y :=
    map_nsmul (offDiagLeftHomB E y f hf_meas hf_bdd) n w
  rw [hns0] at hbig
  have hns : ‖(n : ℕ) • offDiagIntegralB E f w y‖
      = n * ‖offDiagIntegralB E f w y‖ := by
    rw [nsmul_eq_mul, norm_mul]; simp
  rw [hns] at hbig
  have hsq : C * (‖(n : ℕ) • w‖ ^ 2 + ‖y‖ ^ 2) ≤ C * (‖y‖ ^ 2 + 1) := by
    have h1 : ‖(n : ℕ) • w‖ ^ 2 ≤ 1 := by
      nlinarith [norm_nonneg ((n : ℕ) • w)]
    nlinarith
  rw [le_div_iff₀ hnR]
  linarith

/-- Continuity in the left state. -/
theorem continuous_offDiagIntegralB_left (E : BorelPVM H) (y : H)
    {f : ℝ → ℂ} {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    Continuous (fun x => offDiagIntegralB E f x y) := by
  have hC : 0 ≤ C := le_trans (norm_nonneg (f 0)) (hf_bdd 0)
  refine continuous_of_continuousAt_zero (offDiagLeftHomB E y f hf_meas hf_bdd) ?_
  show ContinuousAt (fun x => offDiagIntegralB E f x y) 0
  rw [ContinuousAt, offDiagIntegralB_zero_left, NormedAddGroup.tendsto_nhds_zero]
  intro ε hε
  obtain ⟨n, hn⟩ := exists_nat_gt (C * (‖y‖ ^ 2 + 1) / ε)
  have hnn : (0 : ℝ) ≤ C * (‖y‖ ^ 2 + 1) / ε := by positivity
  have hnR : (0 : ℝ) < n := lt_of_le_of_lt hnn hn
  have hnpos : 0 < n := by exact_mod_cast hnR
  filter_upwards [Metric.ball_mem_nhds (0 : H)
    (show (0 : ℝ) < 1 / n by positivity)] with w hw
  have hwle : ‖w‖ ≤ 1 / n := by
    have hd : dist w (0 : H) < 1 / n := hw
    rw [dist_eq_norm, sub_zero] at hd
    exact hd.le
  calc ‖offDiagIntegralB E f w y‖
      ≤ C * (‖y‖ ^ 2 + 1) / n :=
        norm_offDiagIntegralB_left_le_of_norm_le_inv E y hf_meas hf_bdd n hnpos
          w hwle
    _ < ε := by
        rw [div_lt_iff₀ hnR]
        rw [div_lt_iff₀ hε] at hn
        linarith

/-- `ℝ`-homogeneity in the left state. -/
theorem offDiagIntegralB_real_smul_left (E : BorelPVM H) (r : ℝ) (x y : H)
    {f : ℝ → ℂ} {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    offDiagIntegralB E f (r • x) y = (r : ℂ) * offDiagIntegralB E f x y := by
  have hcont : Continuous ⇑(offDiagLeftHomB E y f hf_meas hf_bdd) :=
    continuous_offDiagIntegralB_left E y hf_meas hf_bdd
  have hmap :=
    ((offDiagLeftHomB E y f hf_meas hf_bdd).toRealLinearMap hcont).map_smul r x
  have hco : ∀ z : H,
      ((offDiagLeftHomB E y f hf_meas hf_bdd).toRealLinearMap hcont) z
        = offDiagIntegralB E f z y := fun _ => rfl
  rw [← hco (r • x), hmap, hco x]
  rw [← Complex.coe_smul, smul_eq_mul]

/-- **(2) Conjugate-homogeneity in the left state** at Borel grade:
`∫ f dμ_{c x, y} = conj(c) ∫ f dμ_{x,y}`. -/
theorem offDiagIntegralB_conj_smul_left (E : BorelPVM H) (c : ℂ) (x y : H)
    {f : ℝ → ℂ} {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    offDiagIntegralB E f (c • x) y
      = (starRingEnd ℂ) c * offDiagIntegralB E f x y := by
  have hdec : c • x = (c.re : ℝ) • x + (c.im : ℝ) • (Complex.I • x) := by
    rw [← Complex.coe_smul, ← Complex.coe_smul, smul_smul, ← add_smul,
      Complex.re_add_im]
  rw [hdec, offDiagIntegralB_add_left_of_bounded E _ _ _ hf_meas hf_bdd,
      offDiagIntegralB_real_smul_left E _ _ _ hf_meas hf_bdd,
      offDiagIntegralB_real_smul_left E _ _ _ hf_meas hf_bdd,
      offDiagIntegralB_I_smul_left]
  have hconj : (starRingEnd ℂ) c = (c.re : ℂ) - (c.im : ℂ) * Complex.I := by
    simp [Complex.ext_iff]
  rw [hconj]; ring


/-! # NEGATIVE / POSITIVE CONTROLS (session 907)

Run against the concrete `BorelPVM.dirac` instance at `H = ℂ`, where the
symbol `1_univ` makes the off-diagonal integral literally the inner product.
These are STATEMENT-level controls: each mutated statement is refuted, not
merely left unproved by the script. -/

noncomputable def one_univ : ℝ → ℂ := fun t => Set.univ.indicator (fun _ => (1 : ℂ)) t

theorem one_univ_meas : Measurable one_univ :=
  measurable_const.indicator MeasurableSet.univ

theorem one_univ_bdd : ∀ t, ‖one_univ t‖ ≤ 1 := by
  intro t; simp [one_univ]

/-- At the Dirac PVM with symbol `1_univ`, the off-diagonal integral IS the
inner product.  Semantic anchor for the controls below. -/
theorem dirac_offDiag_one (a : ℝ) (x y : H) :
    offDiagIntegralB (dirac a) one_univ x y = @inner ℂ H _ x y := by
  have h := offDiagIntegralB_indicator (dirac (H := H) a) x y
    (S := Set.univ) MeasurableSet.univ
  rw [show one_univ = (fun t => Set.univ.indicator (fun _ => (1 : ℂ)) t) from rfl, h,
    (dirac (H := H) a).proj_univ]
  simp [OrthogonalProjection.id]

/-! ### CONTROL A (positive, semantic): the conjugation side is the right one. -/
example (c x y : ℂ) :
    @inner ℂ ℂ _ (c • x) y = (starRingEnd ℂ) c * @inner ℂ ℂ _ x y := by
  have h := offDiagIntegralB_conj_smul_left (dirac (H := ℂ) 0) c x y
    (C := 1) one_univ_meas one_univ_bdd
  rwa [dirac_offDiag_one, dirac_offDiag_one] at h

-- and that is literally Mathlib's convention:
example (c x y : ℂ) :
    @inner ℂ ℂ _ (c • x) y = (starRingEnd ℂ) c * @inner ℂ ℂ _ x y :=
  inner_smul_left _ _ _

/-! ### CONTROL B (negative, STATEMENT-FALSE): conjugation dropped ⟹ `-i = i`. -/
theorem conj_smul_left_flipped_is_false :
    ¬ (∀ (E : BorelPVM ℂ) (f : ℝ → ℂ) (C : ℝ) (_ : Measurable f)
        (_ : ∀ t, ‖f t‖ ≤ C) (c x y : ℂ),
        offDiagIntegralB E f (c • x) y = c * offDiagIntegralB E f x y) := by
  intro hbad
  have h := hbad (dirac (H := ℂ) 0) one_univ 1 one_univ_meas one_univ_bdd
    Complex.I 1 1
  rw [dirac_offDiag_one, dirac_offDiag_one, inner_smul_left] at h
  simp only [RCLike.inner_apply, map_one, mul_one, Complex.conj_I] at h
  have him := congrArg Complex.im h
  simp only [Complex.neg_im, Complex.I_im] at him
  norm_num at him

/-! ### CONTROL C (negative, STATEMENT-FALSE): `+` ↦ `−` in the left slot ⟹ `1 = -1`. -/
theorem add_left_with_sub_is_false :
    ¬ (∀ (E : BorelPVM ℂ) (f : ℝ → ℂ) (C : ℝ) (_ : Measurable f)
        (_ : ∀ t, ‖f t‖ ≤ C) (x₁ x₂ y : ℂ),
        offDiagIntegralB E f (x₁ + x₂) y
          = offDiagIntegralB E f x₁ y - offDiagIntegralB E f x₂ y) := by
  intro hbad
  have h := hbad (dirac (H := ℂ) 0) one_univ 1 one_univ_meas one_univ_bdd 0 1 1
  rw [dirac_offDiag_one, dirac_offDiag_one, dirac_offDiag_one] at h
  simp only [zero_add, RCLike.inner_apply, map_one, map_zero, one_mul,
    zero_sub] at h
  exact absurd h (by norm_num)

/-! ### CONTROL D (negative, STATEMENT-FALSE): `hf_bdd` is load-bearing in the
STATEMENT of the norm bound, not only in its proof. -/
theorem norm_le_mul_without_hf_bdd_is_false :
    ¬ (∀ (E : BorelPVM ℂ) (f : ℝ → ℂ) (C : ℝ) (_ : Measurable f) (x y : ℂ),
        ‖offDiagIntegralB E f x y‖ ≤ 2 * C * (‖x‖ * ‖y‖)) := by
  intro hbad
  have h := hbad (dirac (H := ℂ) 0) (fun _ => 0) (-1) measurable_const 1 1
  rw [offDiagIntegralB_zero] at h
  simp only [norm_zero, norm_one, mul_one] at h
  norm_num at h

/-! ### CONTROL E (calibration of the constant `2 * C`).

`2 * C` is NOT sharp.  At the Dirac instance with `f = 1_univ` (so `C = 1`) the
off-diagonal integral is the inner product and Cauchy–Schwarz gives the sharp
`1 * (‖x‖ * ‖y‖)`.  So the factor 2 is an artifact of the rescaling route
(`norm_offDiagIntegralB_le` is quadratic and is optimised at `t = ‖x‖/‖y‖`),
not a mathematical necessity — exactly as the all-sets docstring says.  The
mutation `2 * C ↦ C` therefore FAILS TO PROVE rather than being refutable: it
is a route limit, not a false statement. -/
theorem dirac_sharp_bound (a : ℝ) (x y : H) :
    ‖offDiagIntegralB (dirac a) one_univ x y‖ ≤ 1 * (‖x‖ * ‖y‖) := by
  rw [dirac_offDiag_one, one_mul]
  exact norm_inner_le_norm (𝕜 := ℂ) x y

end BorelPVM
end PhysProof
