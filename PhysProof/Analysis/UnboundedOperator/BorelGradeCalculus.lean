/-
# The bounded Borel functional calculus, at BorelPVM grade

**What this is.** For a `BorelPVM` `E` and a bounded measurable symbol `f`, the operator

  `offDiagOpB E f _ _ : H →L[ℂ] H`,   characterised by   `⟪x, (∫ f dE) y⟫ = ∫ f dμ_{x,y}`

together with the uniqueness companion `eq_offDiagOpB_of_inner` that makes "the unique
bounded operator with that property" a theorem rather than a description.

**Why a second grade at all.** PhysProof carries two grades of projection-valued measure.
The all-sets `ProjectionValuedMeasure` demands `proj : Set ℝ → …` for EVERY subset, and is
over-quantified: a representing all-sets PVM for a continuous-spectrum operator would
extend Lebesgue measure to all subsets, which is impossible (Banach–Kuratowski 1929;
RVM-cardinal strength, Ulam 1930). `BorelPVM` asks only for measurable sets, and is the
grade at which `spectral_theoremB` is **proved** rather than axiomatised. All-sets PVMs
restrict along `toBorelPVM`; no map goes back. The calculus existed only at the
over-quantified grade until now — road-2026-08-26-001 unit `U3a-iv-borel-grade`.

**The finding worth keeping.** *The bounded Borel calculus was never using the
over-quantification it was stated over.* The sesquilinear construction evaluates
`E.proj` only when a measurability witness arrives from `Measure.ext` or the caller's
`hS`. The sharp-bound extension below uses the measurable fibres of simple functions.
The remaining steps are Bochner integration against the positive measures
`scalarPVMMeasureB E v`, plus Hilbert-space norm algebra; the Riesz layer is
grade-blind by construction.

The Banach–Kuratowski obstruction lives in the EXISTENCE of a representing all-sets PVM,
not in any step of this argument.

**What is here.** The sesquilinear layer (additivity and homogeneity in BOTH state slots
for a GENERAL bounded measurable symbol — the pre-existing B-grade lemmas covered only
indicator symbols), the sharp bound `‖∫ f dμ_{x,y}‖ ≤ C‖x‖‖y‖`, Hermitian symmetry
for a general symbol (`offDiagIntegralB_conj_symm`, which the B grade lacked), the form,
the operator, its characterisation and uniqueness, the indicator value `∫ 1_S dE = E(S)`,
the adjoint law `(T_f)* = T_{conj f}`, self-adjointness for real symbols, and
complex linearity in the symbol, for both the integral and the existing operator.

`offDiagOpB_bound_irrel` is worth singling out: the operator depends on `f` alone, not on
the bound `C` nor on the proof terms. It is proved THROUGH uniqueness, and it is the kind
of corollary only a uniqueness statement can supply.

**Sharp constants at Borel grade.** `norm_offDiagIntegralB_le_sharp` proves
`‖∫ f dμ_{x,y}‖ ≤ C‖x‖‖y‖`, and `norm_offDiagOpB_le_sharp` proves `‖∫ f dE‖ ≤ C`.
The simple-function fibre sums → Bessel → dominated-convergence chain evaluates
`E` only on measurable fibres `s ⁻¹' {c}`, with `s.measurableSet_fiber c` carried
explicitly into every projection. The earlier factor-`2C` bounds remain as
compatible APIs; the new sharp bounds apply to the same existing operator.

**Symbol linearity.** `offDiagOpB_add` and `offDiagOpB_const_smul` carry independent
bounds and proof terms for every symbol involved. The bounds need not be related:
linearity of the diagonal integrals, followed by operator uniqueness, identifies
the resulting operators. Zero, negation, and subtraction are included. No division
by a bound or scalar is used, so zero bounds, zero scalars, and the trivial Hilbert
space are all admitted. Multiplicativity remains a later unit.

Charter Layer 1. Zero sorrys; every declaration's closure uses only `propext`,
`Classical.choice`, `Quot.sound`.
-/
import PhysProof.Analysis.UnboundedOperator.BorelPVM
import PhysProof.Util.AssertPureKernel
import Mathlib.Util.AssertNoSorry

open Finset MeasureTheory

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


/-! # The operator at Borel grade

Port of the all-sets chain (`SpectralMeasure.lean` 2500-2620, `OffDiagOperator.lean`
396-730) to `BorelPVM`.  Nothing below forms a projection on a non-measurable set:
each projection carries a measurability witness, supplied either by
`Measure.ext`, the indicator's hypothesis, or `SimpleFunc.measurableSet_fiber`. -/

/-! ## (1) The right slot as a continuous linear functional -/

/-- The form at a fixed left state, bundled as a continuous linear functional
`y ↦ ∫ f dμ_{x,y}`, with operator norm at most `2C‖x‖`.  Linearity is
`offDiagIntegralB_add_right_of_bounded` + `offDiagIntegralB_smul_right_of_bounded`;
continuity is `norm_offDiagIntegralB_le_mul`.  Port of
`ProjectionValuedMeasure.offDiagRightCLM`. -/
noncomputable def offDiagRightCLMB (E : BorelPVM H) (x : H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) : H →L[ℂ] ℂ :=
  LinearMap.mkContinuous
    { toFun := fun y => offDiagIntegralB E f x y
      map_add' := fun y₁ y₂ =>
        offDiagIntegralB_add_right_of_bounded E x y₁ y₂ hf_meas hf_bdd
      map_smul' := fun c y => by
        simpa [smul_eq_mul] using
          offDiagIntegralB_smul_right_of_bounded E c x y hf_meas hf_bdd }
    (2 * C * ‖x‖)
    (fun y => by
      have h := norm_offDiagIntegralB_le_mul E x y hf_meas hf_bdd
      calc ‖offDiagIntegralB E f x y‖ ≤ 2 * C * (‖x‖ * ‖y‖) := h
        _ = 2 * C * ‖x‖ * ‖y‖ := by ring)

/-- `offDiagRightCLMB` is the off-diagonal integral, definitionally. -/
@[simp] theorem offDiagRightCLMB_apply (E : BorelPVM H) (x y : H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    offDiagRightCLMB E x f hf_meas hf_bdd y = offDiagIntegralB E f x y := rfl

/-- `‖offDiagRightCLMB E x f‖ ≤ 2C‖x‖`. -/
theorem norm_offDiagRightCLMB_le (E : BorelPVM H) (x : H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    ‖offDiagRightCLMB E x f hf_meas hf_bdd‖ ≤ 2 * C * ‖x‖ := by
  have hC : 0 ≤ C := le_trans (norm_nonneg (f 0)) (hf_bdd 0)
  exact LinearMap.mkContinuous_norm_le _ (by positivity) _

/-! ## (2) The bounded sesquilinear form -/

/-- **The bounded sesquilinear form `(x, y) ↦ ∫ f dμ_{x,y}` at Borel grade, bundled.**

`H →L⋆[ℂ] H →L[ℂ] ℂ` — conjugate-linear and continuous in `x`, linear and continuous
in `y`, with norm at most `2C`.  Every field is one of the B1 lemmas; nothing new is
required.  This is the object Riesz representation consumes.  Port of
`ProjectionValuedMeasure.offDiagSesq` (`SpectralMeasure.lean`:2528). -/
noncomputable def offDiagSesqB (E : BorelPVM H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    H →L⋆[ℂ] H →L[ℂ] ℂ :=
  LinearMap.mkContinuous
    { toFun := fun x => offDiagRightCLMB E x f hf_meas hf_bdd
      map_add' := fun x₁ x₂ => by
        ext y
        exact offDiagIntegralB_add_left_of_bounded E x₁ x₂ y hf_meas hf_bdd
      map_smul' := fun c x => by
        ext y
        simpa [smul_eq_mul] using
          offDiagIntegralB_conj_smul_left E c x y hf_meas hf_bdd }
    (2 * C)
    (fun x => by
      have hC : 0 ≤ C := le_trans (norm_nonneg (f 0)) (hf_bdd 0)
      refine ContinuousLinearMap.opNorm_le_bound _ (by positivity) (fun y => ?_)
      calc ‖offDiagRightCLMB E x f hf_meas hf_bdd y‖
          = ‖offDiagIntegralB E f x y‖ := rfl
        _ ≤ 2 * C * (‖x‖ * ‖y‖) := norm_offDiagIntegralB_le_mul E x y hf_meas hf_bdd
        _ = 2 * C * ‖x‖ * ‖y‖ := by ring)

/-- The bundled form evaluates to the off-diagonal integral, definitionally. -/
@[simp] theorem offDiagSesqB_apply (E : BorelPVM H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) (x y : H) :
    offDiagSesqB E f hf_meas hf_bdd x y = offDiagIntegralB E f x y := rfl

/-- `‖offDiagSesqB E f‖ ≤ 2C`. -/
theorem norm_offDiagSesqB_le (E : BorelPVM H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    ‖offDiagSesqB E f hf_meas hf_bdd‖ ≤ 2 * C := by
  have hC : 0 ≤ C := le_trans (norm_nonneg (f 0)) (hf_bdd 0)
  exact LinearMap.mkContinuous_norm_le _ (by positivity) _

/-! ## (3) The operator -/

/-- **The bounded Borel functional calculus at Borel grade, constructed.**
`∫ f dE : H →L[ℂ] H` for every bounded measurable `f`, defined by Riesz-representing
the bounded sesquilinear form `offDiagSesqB` and taking the adjoint so that the
*right* slot carries the operator:

  `⟪x, (∫ f dE) y⟫ = ∫ f dμ_{x,y}`   (`offDiagOpB_inner`).

**Route chosen: `pvmBorelOp`'s, not `offDiagOp`'s.**  The two all-sets constructions
are equal (s906 `pvmBorelOp_eq_offDiagOp`), but they are not equally cheap to port.
`offDiagOp` Riesz-represents the form of the *conjugate* symbol and then needs the
general-symbol Hermitian symmetry `offDiagIntegral_conj_symm` to turn the Riesz
convention `⟪T x, y⟫` into the textbook `⟪x, T y⟫`.  `pvmBorelOp` represents the form
of the symbol itself and takes an adjoint, so the characterisation falls out of
`adjoint_inner_right` + `continuousLinearMapOfBilin_apply` + `rfl` with *no*
symmetry lemma at all.  (The B-grade Hermitian symmetry is proved below anyway, as
`offDiagIntegralB_conj_symm`, because the adjoint theorem needs it; but the
*characterisation* — the point of the unit — does not depend on it.)

Charter Layer 1 (in-house spectral theory). -/
noncomputable def offDiagOpB (E : BorelPVM H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) : H →L[ℂ] H :=
  ContinuousLinearMap.adjoint
    (InnerProductSpace.continuousLinearMapOfBilin (offDiagSesqB E f hf_meas hf_bdd))

/-! ## (4) The characterisation, and uniqueness -/

/-- **The defining property at Borel grade**: `⟪x, (∫ f dE) y⟫ = ∫ f dμ_{x,y}`.
Everything the calculus is asked to do follows from this identity and the B1
lemmas about `offDiagIntegralB`. -/
theorem offDiagOpB_inner (E : BorelPVM H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) (x y : H) :
    @inner ℂ H _ x (offDiagOpB E f hf_meas hf_bdd y) = offDiagIntegralB E f x y := by
  rw [offDiagOpB, ContinuousLinearMap.adjoint_inner_right,
      InnerProductSpace.continuousLinearMapOfBilin_apply]
  rfl

/-- **Uniqueness:** any bounded operator whose inner products are the Borel-grade
off-diagonal integrals of `f` *is* `offDiagOpB E f`.  Inner-product extensionality
in both slots.  This is what makes "the unique bounded operator" a theorem rather
than a claim — and it is what lets two independently built calculi be identified in
one line, as s906 did at all-sets grade. -/
theorem eq_offDiagOpB_of_inner (E : BorelPVM H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) (T : H →L[ℂ] H)
    (hT : ∀ x y, @inner ℂ H _ x (T y) = offDiagIntegralB E f x y) :
    T = offDiagOpB E f hf_meas hf_bdd := by
  ext y
  refine ext_inner_left ℂ fun x => ?_
  rw [hT, offDiagOpB_inner]

/-- **The operator does not depend on the bound.**  A corollary of uniqueness that
uniqueness alone can supply: the term `offDiagOpB E f hf_meas hf_bdd` mentions `C`
and the two proofs, but the operator it denotes depends on `f` alone.  (At all-sets
grade `offDiagOp` buys this syntactically by packaging the bound existentially; here
it is a theorem.) -/
theorem offDiagOpB_bound_irrel (E : BorelPVM H) (f : ℝ → ℂ)
    {C C' : ℝ} (hf_meas hf_meas' : Measurable f)
    (hf_bdd : ∀ t, ‖f t‖ ≤ C) (hf_bdd' : ∀ t, ‖f t‖ ≤ C') :
    offDiagOpB E f hf_meas hf_bdd = offDiagOpB E f hf_meas' hf_bdd' :=
  eq_offDiagOpB_of_inner E f hf_meas' hf_bdd' _
    (fun x y => offDiagOpB_inner E f hf_meas hf_bdd x y)

/-! ## Complex linearity in the symbol

The imported `BorelPVM.lean` already proves symbol additivity, subtraction, scalar
multiplication, and zero for `offDiagIntegralB`. Addition and subtraction use
bounded measurability to supply integrability against the four positive finite
diagonal measures. Scalar multiplication and negation commute with the totalised
Bochner integral even without those hypotheses. Operator uniqueness lifts these
existing scalar identities to `offDiagOpB`, with independent bounds on every
symbol. No new integral construction is needed. -/

/-- Negating any symbol negates its off-diagonal integral. -/
theorem offDiagIntegralB_neg (E : BorelPVM H) (f : ℝ → ℂ) (x y : H) :
    offDiagIntegralB E (fun t => -f t) x y = -offDiagIntegralB E f x y := by
  simpa only [neg_one_smul] using offDiagIntegralB_smul E (-1) f x y

/-- **The zero-symbol operator is zero**, for any valid bound and proof terms. -/
theorem offDiagOpB_zero (E : BorelPVM H) {C : ℝ}
    (hm : Measurable fun _ : ℝ => (0 : ℂ)) (hb : ∀ _t : ℝ, ‖(0 : ℂ)‖ ≤ C) :
    offDiagOpB E (fun _ : ℝ => (0 : ℂ)) hm hb = 0 := by
  symm
  apply eq_offDiagOpB_of_inner
  intro x y
  simp only [ContinuousLinearMap.zero_apply, inner_zero_right, offDiagIntegralB_zero]

/-- **Additivity of the existing Borel calculus:** `T_(f+g) = T_f + T_g`.
`Cf`, `Cg`, and `Cs` are independent valid bounds. In particular, `Cs` need not
equal `Cf + Cg`; uniqueness removes dependence on this construction data. -/
theorem offDiagOpB_add (E : BorelPVM H) (f g : ℝ → ℂ) {Cf Cg Cs : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg)
    (hms : Measurable fun t => f t + g t) (hbs : ∀ t, ‖f t + g t‖ ≤ Cs) :
    offDiagOpB E (fun t => f t + g t) hms hbs =
      offDiagOpB E f hmf hbf + offDiagOpB E g hmg hbg := by
  symm
  apply eq_offDiagOpB_of_inner
  intro x y
  rw [ContinuousLinearMap.add_apply, inner_add_right, offDiagOpB_inner,
    offDiagOpB_inner, offDiagIntegralB_add_of_bounded E f g x y hmf hmg hbf hbg]

/-- **Complex homogeneity of the existing Borel calculus:** `T_(c f) = c T_f`.
The input and output bounds are independent, and no nonzero-scalar hypothesis
is needed. The inner product is linear in its right slot. -/
theorem offDiagOpB_const_smul (E : BorelPVM H) (c : ℂ) (f : ℝ → ℂ) {C Cs : ℝ}
    (hm : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C)
    (hms : Measurable fun t => c • f t) (hbs : ∀ t, ‖c • f t‖ ≤ Cs) :
    offDiagOpB E (fun t => c • f t) hms hbs = c • offDiagOpB E f hm hb := by
  symm
  apply eq_offDiagOpB_of_inner
  intro x y
  rw [ContinuousLinearMap.smul_apply, inner_smul_right, offDiagOpB_inner,
    offDiagIntegralB_smul, smul_eq_mul]

/-- Negation in the symbol, with independent bounds and proof terms. -/
theorem offDiagOpB_neg (E : BorelPVM H) (f : ℝ → ℂ) {C Cn : ℝ}
    (hm : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C)
    (hmn : Measurable fun t => -f t) (hbn : ∀ t, ‖-f t‖ ≤ Cn) :
    offDiagOpB E (fun t => -f t) hmn hbn = -offDiagOpB E f hm hb := by
  symm
  apply eq_offDiagOpB_of_inner
  intro x y
  rw [ContinuousLinearMap.neg_apply, inner_neg_right, offDiagOpB_inner,
    offDiagIntegralB_neg]

/-- Subtraction in the symbol, with independent bounds on both inputs and
their difference. Cancellation may give the difference a much smaller bound. -/
theorem offDiagOpB_sub (E : BorelPVM H) (f g : ℝ → ℂ) {Cf Cg Cs : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg)
    (hms : Measurable fun t => f t - g t) (hbs : ∀ t, ‖f t - g t‖ ≤ Cs) :
    offDiagOpB E (fun t => f t - g t) hms hbs =
      offDiagOpB E f hmf hbf - offDiagOpB E g hmg hbg := by
  symm
  apply eq_offDiagOpB_of_inner
  intro x y
  rw [ContinuousLinearMap.sub_apply, inner_sub_right, offDiagOpB_inner,
    offDiagOpB_inner, offDiagIntegralB_sub_of_bounded E f g x y hmf hmg hbf hbg]

/-! ## (5) Norm bound, and the value on an indicator -/

/-- `‖(∫ f dE) y‖ ≤ 2C‖y‖`, by testing the defining identity at `x = (∫ f dE) y`:
`‖Ty‖² = ⟪Ty, Ty⟫ = ∫ f dμ_{Ty, y}`, which the sesquilinear bound caps at
`2C‖Ty‖‖y‖`. -/
theorem norm_offDiagOpB_apply_le (E : BorelPVM H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) (y : H) :
    ‖offDiagOpB E f hf_meas hf_bdd y‖ ≤ 2 * C * ‖y‖ := by
  have hC : 0 ≤ C := le_trans (norm_nonneg (f 0)) (hf_bdd 0)
  set T := offDiagOpB E f hf_meas hf_bdd with hT
  rcases eq_or_ne (T y) 0 with h | h
  · rw [h, norm_zero]; positivity
  · have hnz : 0 < ‖T y‖ := norm_pos_iff.mpr h
    have h1 : @inner ℂ H _ (T y) (T y) = offDiagIntegralB E f (T y) y :=
      offDiagOpB_inner E f hf_meas hf_bdd (T y) y
    have h2 : ‖offDiagIntegralB E f (T y) y‖ ≤ 2 * C * (‖T y‖ * ‖y‖) :=
      norm_offDiagIntegralB_le_mul E (T y) y hf_meas hf_bdd
    have h3 : ‖(@inner ℂ H _ (T y) (T y))‖ = ‖T y‖ ^ 2 := by
      rw [inner_self_eq_norm_sq_to_K]
      simp
    rw [h1] at h3
    nlinarith

/-- **Operator-norm bound:** `‖∫ f dE‖ ≤ 2C`.

The polarisation estimate is preserved for compatibility. The stronger
`norm_offDiagOpB_le_sharp` below gives the constant `C` by simple-function
fibre sums and dominated convergence. -/
theorem norm_offDiagOpB_le (E : BorelPVM H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    ‖offDiagOpB E f hf_meas hf_bdd‖ ≤ 2 * C := by
  have hC : 0 ≤ C := le_trans (norm_nonneg (f 0)) (hf_bdd 0)
  exact ContinuousLinearMap.opNorm_le_bound _ (by positivity)
    (fun y => norm_offDiagOpB_apply_le E f hf_meas hf_bdd y)

/-- **The indicator law, proved at Borel grade**: `∫ 1_S dE = E(S)` for every
measurable band `S`.  Immediate from `offDiagOpB_inner` and the keystone
`offDiagIntegralB_indicator`, by `ext_inner_left`.  `S` carries its measurability
witness `hS` into `E.proj S hS` — there is no indicator of a non-measurable set to
integrate in the first place. -/
theorem offDiagOpB_indicator (E : BorelPVM H) {S : Set ℝ} (hS : MeasurableSet S)
    {C : ℝ} (hm : Measurable fun t => S.indicator (fun _ => (1 : ℂ)) t)
    (hb : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t‖ ≤ C) :
    offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t) hm hb
      = (E.proj S hS).toClm := by
  ext y
  refine ext_inner_left ℂ fun x => ?_
  rw [offDiagOpB_inner]
  exact offDiagIntegralB_indicator E x y hS

/-- The indicator symbol `1_S` of a measurable band is measurable. -/
theorem indicatorB_one_measurable {S : Set ℝ} (hS : MeasurableSet S) :
    Measurable fun t => S.indicator (fun _ => (1 : ℂ)) t :=
  measurable_const.indicator hS

/-- The indicator symbol `1_S` is bounded by `1`. -/
theorem indicatorB_one_bdd (S : Set ℝ) :
    ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t‖ ≤ 1 := fun t => by
  calc ‖S.indicator (fun _ => (1 : ℂ)) t‖ ≤ ‖(1 : ℂ)‖ :=
        norm_indicator_le_norm_self (fun _ => (1 : ℂ)) t
    _ = 1 := norm_one

/-- **The operator of the constant symbol `1` is the identity:** `∫ 1 dE = 1`.
The indicator case at `S = univ` together with `E(ℝ) = 1`. -/
theorem offDiagOpB_one (E : BorelPVM H)
    {C : ℝ} (hm : Measurable fun _ : ℝ => (1 : ℂ))
    (hb : ∀ _t : ℝ, ‖(1 : ℂ)‖ ≤ C) :
    offDiagOpB E (fun _ : ℝ => (1 : ℂ)) hm hb = 1 := by
  ext y
  refine ext_inner_left ℂ fun x => ?_
  rw [offDiagOpB_inner]
  have h := offDiagIntegralB_indicator E x y (S := Set.univ) MeasurableSet.univ
  simp only [Set.indicator_univ] at h
  rw [h, E.proj_univ]
  rfl

/-! ## Hermitian symmetry and the adjoint -/

/-- The Borel scalar spectral measure is invariant under unit-modulus rescaling of
the state: `μ_{c•x} = μ_x` when `‖c‖ = 1`.  Port of
`ProjectionValuedMeasure.scalarPVMMeasure_unit_smul`. -/
theorem scalarPVMMeasureB_unit_smul (E : BorelPVM H) {c : ℂ} (hc : ‖c‖ = 1) (x : H) :
    scalarPVMMeasureB E (c • x) = scalarPVMMeasureB E x := by
  rw [scalarPVMMeasureB_smul_measure, hc, mul_one, ENNReal.ofReal_one, one_smul]

/-- **Hermitian symmetry of the Borel off-diagonal integral**, every symbol (no
boundedness or measurability needed): `∫ f dμ_{y,x} = conj (∫ conj f dμ_{x,y})`.
Port of `ProjectionValuedMeasure.offDiagIntegral_conj_symm`; the B-grade general
statement that the existing `offDiagIntegralB_indicator_conj_symm` only had for
indicators. -/
theorem offDiagIntegralB_conj_symm (E : BorelPVM H) (f : ℝ → ℂ) (x y : H) :
    offDiagIntegralB E f y x =
      (starRingEnd ℂ) (offDiagIntegralB E (fun t => (starRingEnd ℂ) (f t)) x y) := by
  have h1 : scalarPVMMeasureB E (y - x) = scalarPVMMeasureB E (x - y) := by
    rw [show y - x = (-1 : ℂ) • (x - y) by rw [neg_one_smul, neg_sub]]
    exact scalarPVMMeasureB_unit_smul E (by simp) _
  have h2 : scalarPVMMeasureB E (y - Complex.I • x) =
      scalarPVMMeasureB E (x + Complex.I • y) := by
    rw [show y - Complex.I • x = (-Complex.I) • (x + Complex.I • y) by
      rw [smul_add, smul_smul, neg_mul, Complex.I_mul_I, neg_neg, one_smul, neg_smul]
      abel]
    exact scalarPVMMeasureB_unit_smul E (by simp) _
  have h3 : scalarPVMMeasureB E (y + Complex.I • x) =
      scalarPVMMeasureB E (x - Complex.I • y) := by
    rw [show y + Complex.I • x = Complex.I • (x - Complex.I • y) by
      rw [smul_sub, smul_smul, Complex.I_mul_I, neg_one_smul, sub_neg_eq_add]; abel]
    exact scalarPVMMeasureB_unit_smul E (by simp) _
  have hc : ∀ v : H, ∫ t, (starRingEnd ℂ) (f t) ∂(scalarPVMMeasureB E v) =
      (starRingEnd ℂ) (∫ t, f t ∂(scalarPVMMeasureB E v)) := fun v => integral_conj
  unfold offDiagIntegralB
  rw [add_comm y x, h1, h2, h3, hc, hc, hc, hc]
  simp only [map_div₀, map_add, map_sub, map_mul, Complex.conj_conj, Complex.conj_I,
    map_ofNat]
  ring

/-- The Riesz convention, verbatim: `⟪(∫ f dE) x, y⟫ = ∫ conj f dμ_{x,y}`. -/
theorem offDiagOpB_inner_left (E : BorelPVM H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) (x y : H) :
    @inner ℂ H _ (offDiagOpB E f hf_meas hf_bdd x) y =
      offDiagIntegralB E (fun t => (starRingEnd ℂ) (f t)) x y := by
  rw [← inner_conj_symm, offDiagOpB_inner, offDiagIntegralB_conj_symm E f x y,
    Complex.conj_conj]

/-- Boundedness of a symbol passes to its complex conjugate. -/
theorem bddB_conj {f : ℝ → ℂ} {C : ℝ} (hf : ∀ t, ‖f t‖ ≤ C) :
    ∀ t, ‖(starRingEnd ℂ) (f t)‖ ≤ C := fun t => by
  rw [Complex.norm_conj]; exact hf t

/-- Measurability of a symbol passes to its complex conjugate. -/
theorem measurableB_conj_comp {f : ℝ → ℂ} (hf : Measurable f) :
    Measurable fun t => (starRingEnd ℂ) (f t) :=
  Complex.continuous_conj.measurable.comp hf

/-- **The adjoint is the operator of the conjugate symbol:** `(∫ f dE)† = ∫ conj f dE`.
By `ContinuousLinearMap.eq_adjoint_iff` from `offDiagOpB_inner_left` and
`offDiagOpB_inner`. -/
theorem offDiagOpB_adjoint (E : BorelPVM H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    ContinuousLinearMap.adjoint (offDiagOpB E f hf_meas hf_bdd) =
      offDiagOpB E (fun t => (starRingEnd ℂ) (f t)) (measurableB_conj_comp hf_meas)
        (bddB_conj hf_bdd) := by
  symm
  rw [ContinuousLinearMap.eq_adjoint_iff]
  intro x y
  rw [offDiagOpB_inner_left, offDiagOpB_inner]
  simp only [Complex.conj_conj]

/-- **Real symbols give self-adjoint operators.** -/
theorem offDiagOpB_isSelfAdjoint (E : BorelPVM H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C)
    (hf_real : ∀ t, (starRingEnd ℂ) (f t) = f t) :
    IsSelfAdjoint (offDiagOpB E f hf_meas hf_bdd) := by
  rw [ContinuousLinearMap.isSelfAdjoint_iff', offDiagOpB_adjoint]
  ext y
  refine ext_inner_left ℂ fun x => ?_
  rw [offDiagOpB_inner, offDiagOpB_inner]
  simp only [hf_real]

/-! ## Sharp bounds from measurable simple-function fibres -/

open Set Filter

/-- **Diagonal integral of a simple symbol as a fibre sum.**
`∫ s dμ_v = ∑_{c ∈ range s} μ_v(s⁻¹{c}) · c`. Each `scalarPVMMeasureB E v` is finite, so
every simple function is integrable against it (`SimpleFunc.integrable_of_isFiniteMeasure`),
and `SimpleFunc.integral_eq_sum` gives the sum; the real scalar action on `ℂ` is
unfolded by `Complex.real_smul` (up to the s665 instance diamond, which `exact` sees
through and `rw` does not). Charter Layer 1 (in-house spectral theory). -/
theorem integral_scalarPVMMeasureB_simpleFunc (E : BorelPVM H) (v : H)
    (s : SimpleFunc ℝ ℂ) :
    ∫ t, s t ∂(scalarPVMMeasureB E v) =
      ∑ c ∈ s.range, ((scalarPVMMeasureB E v (s ⁻¹' {c})).toReal : ℂ) * c := by
  rw [SimpleFunc.integral_eq_sum s (SimpleFunc.integrable_of_isFiniteMeasure s)]
  refine Finset.sum_congr rfl fun c _ => ?_
  rw [MeasureTheory.measureReal_def]
  exact Complex.real_smul

/-- **Fibre-sum formula for the off-diagonal integral of a simple symbol.**
  `∫ s dμ_{x,y} = ∑_{c ∈ range s} c · ⟪x, E(s⁻¹{c}) y⟫`.
The four diagonal integrals are fibre sums (`integral_scalarPVMMeasureB_simpleFunc`), and
on each fibre the polarised combination of the four diagonal measures is exactly the
off-diagonal projection form (`scalarPVMMeasureB_polarization`). This is the identity
that makes sesquilinearity and the sharp bound finite-dimensional bookkeeping.
Charter Layer 1 (in-house spectral theory). -/
theorem offDiagIntegralB_simpleFunc (E : BorelPVM H) (s : SimpleFunc ℝ ℂ)
    (x y : H) :
    offDiagIntegralB E s x y =
      ∑ c ∈ s.range,
        c * @inner ℂ H _ x ((E.proj (s ⁻¹' {c}) (s.measurableSet_fiber c)).toClm y) := by
  simp only [offDiagIntegralB, integral_scalarPVMMeasureB_simpleFunc]
  have h : ∀ c ∈ s.range,
      c * @inner ℂ H _ x ((E.proj (s ⁻¹' {c}) (s.measurableSet_fiber c)).toClm y) =
      c * ((((scalarPVMMeasureB E (x + y) (s ⁻¹' {c})).toReal : ℂ) -
        ((scalarPVMMeasureB E (x - y) (s ⁻¹' {c})).toReal : ℂ) +
      (((scalarPVMMeasureB E (x - Complex.I • y) (s ⁻¹' {c})).toReal : ℂ) -
        ((scalarPVMMeasureB E (x + Complex.I • y) (s ⁻¹' {c})).toReal : ℂ)) * Complex.I) / 4) := by
    intro c _
    rw [scalarPVMMeasureB_polarization E x y (s.measurableSet_fiber c)]
  rw [Finset.sum_congr rfl h]
  rw [← Finset.sum_sub_distrib, ← Finset.sum_sub_distrib, Finset.sum_mul,
    ← Finset.sum_add_distrib, Finset.sum_div]
  refine Finset.sum_congr rfl fun c _ => ?_
  ring

/-- **Bessel-type inequality over the fibres of a simple symbol.**
  `∑_{c ∈ range s} ‖E(s⁻¹{c}) x‖² ≤ ‖x‖²`.
The fibres are pairwise disjoint measurable sets, so the left side is
`μ_x(⋃_c s⁻¹{c})` by finite additivity of the scalar spectral measure
(`measure_biUnion_finset`), which is at most `μ_x(ℝ) = ‖x‖²` (`scalarPVMMeasureB_univ`).
No projection algebra is needed: the diagonal measure carries it. This is the input the
Cauchy-Schwarz step of the sharp bound consumes. Charter Layer 1. -/
theorem sum_norm_sq_proj_fiber_le (E : BorelPVM H) (s : SimpleFunc ℝ ℂ)
    (x : H) :
    ∑ c ∈ s.range, ‖(E.proj (s ⁻¹' {c}) (s.measurableSet_fiber c)).toClm x‖ ^ 2 ≤ ‖x‖ ^ 2 := by
  have hμ : ∀ c, ‖(E.proj (s ⁻¹' {c}) (s.measurableSet_fiber c)).toClm x‖ ^ 2 =
      (scalarPVMMeasureB E x (s ⁻¹' {c})).toReal := by
    intro c
    rw [scalarPVMMeasureB_apply E x _ (s.measurableSet_fiber c),
      ENNReal.toReal_ofReal (mul_self_nonneg _), sq]
  simp_rw [hμ]
  rw [← ENNReal.toReal_sum (fun c _ => measure_ne_top _ _)]
  have hdisj : PairwiseDisjoint (↑s.range : Set ℂ) (fun c => s ⁻¹' {c}) := by
    intro c _ d _ hcd
    refine Set.disjoint_left.2 fun t ht ht' => hcd ?_
    have h1 : s t = c := ht
    have h2 : s t = d := ht'
    exact h1.symm.trans h2
  rw [← measure_biUnion_finset hdisj (fun c _ => s.measurableSet_fiber c)]
  calc (scalarPVMMeasureB E x (⋃ c ∈ s.range, s ⁻¹' {c})).toReal
      ≤ (scalarPVMMeasureB E x univ).toReal :=
        ENNReal.toReal_mono (measure_ne_top _ _) (measure_mono (subset_univ _))
    _ = ‖x‖ ^ 2 := by
        rw [scalarPVMMeasureB_univ, ENNReal.toReal_ofReal (mul_self_nonneg _), sq]

/-- **Sharp bound for a simple symbol.** If `‖s t‖ ≤ C` for all `t` then
  `‖∫ s dμ_{x,y}‖ ≤ C ‖x‖ ‖y‖`.
From the fibre-sum formula: each term is bounded by `C ‖E(A_c) x‖ ‖E(A_c) y‖`
(`inner_proj_collapse` moves the projection to both slots, then Cauchy-Schwarz in `H`),
the finite Cauchy-Schwarz `Real.sum_mul_le_sqrt_mul_sqrt` bounds the sum by
`C √(∑ ‖E(A_c) x‖²) √(∑ ‖E(A_c) y‖²)`, and `sum_norm_sq_proj_fiber_le` finishes. This
is the step that lands Reed-Simon's constant `‖f‖∞` rather than the `2 ‖f‖∞` the scaling
argument extracts from the quadratic bound. Charter Layer 1. -/
theorem norm_offDiagIntegralB_simpleFunc_le (E : BorelPVM H)
    (s : SimpleFunc ℝ ℂ) {C : ℝ} (hs : ∀ t, ‖s t‖ ≤ C) (x y : H) :
    ‖offDiagIntegralB E s x y‖ ≤ C * ‖x‖ * ‖y‖ := by
  have hC : 0 ≤ C := (norm_nonneg _).trans (hs 0)
  rw [offDiagIntegralB_simpleFunc]
  calc ‖∑ c ∈ s.range, c * @inner ℂ H _ x ((E.proj (s ⁻¹' {c}) (s.measurableSet_fiber c)).toClm y)‖
      ≤ ∑ c ∈ s.range,
          ‖c * @inner ℂ H _ x ((E.proj (s ⁻¹' {c}) (s.measurableSet_fiber c)).toClm y)‖ :=
        norm_sum_le _ _
    _ ≤ ∑ c ∈ s.range,
          C * (‖(E.proj (s ⁻¹' {c}) (s.measurableSet_fiber c)).toClm x‖ *
            ‖(E.proj (s ⁻¹' {c}) (s.measurableSet_fiber c)).toClm y‖) := by
        refine Finset.sum_le_sum fun c hc => ?_
        rw [norm_mul, inner_proj_collapse]
        obtain ⟨t, ht⟩ := Set.mem_range.mp (SimpleFunc.mem_range.mp hc)
        have hc' : ‖c‖ ≤ C := by rw [← ht]; exact hs t
        exact mul_le_mul hc' (norm_inner_le_norm _ _) (norm_nonneg _) hC
    _ = C * ∑ c ∈ s.range,
          ‖(E.proj (s ⁻¹' {c}) (s.measurableSet_fiber c)).toClm x‖ *
            ‖(E.proj (s ⁻¹' {c}) (s.measurableSet_fiber c)).toClm y‖ := by
        rw [Finset.mul_sum]
    _ ≤ C * (Real.sqrt (∑ c ∈ s.range,
          ‖(E.proj (s ⁻¹' {c}) (s.measurableSet_fiber c)).toClm x‖ ^ 2) *
        Real.sqrt (∑ c ∈ s.range,
          ‖(E.proj (s ⁻¹' {c}) (s.measurableSet_fiber c)).toClm y‖ ^ 2)) := by
        refine mul_le_mul_of_nonneg_left ?_ hC
        exact Real.sum_mul_le_sqrt_mul_sqrt _ _ _
    _ ≤ C * (‖x‖ * ‖y‖) := by
        refine mul_le_mul_of_nonneg_left ?_ hC
        have hx : Real.sqrt (∑ c ∈ s.range,
            ‖(E.proj (s ⁻¹' {c}) (s.measurableSet_fiber c)).toClm x‖ ^ 2) ≤ ‖x‖ := by
          calc Real.sqrt (∑ c ∈ s.range,
                ‖(E.proj (s ⁻¹' {c}) (s.measurableSet_fiber c)).toClm x‖ ^ 2)
              ≤ Real.sqrt (‖x‖ ^ 2) := Real.sqrt_le_sqrt (sum_norm_sq_proj_fiber_le E s x)
            _ = ‖x‖ := Real.sqrt_sq (norm_nonneg _)
        have hy : Real.sqrt (∑ c ∈ s.range,
            ‖(E.proj (s ⁻¹' {c}) (s.measurableSet_fiber c)).toClm y‖ ^ 2) ≤ ‖y‖ := by
          calc Real.sqrt (∑ c ∈ s.range,
                ‖(E.proj (s ⁻¹' {c}) (s.measurableSet_fiber c)).toClm y‖ ^ 2)
              ≤ Real.sqrt (‖y‖ ^ 2) := Real.sqrt_le_sqrt (sum_norm_sq_proj_fiber_le E s y)
            _ = ‖y‖ := Real.sqrt_sq (norm_nonneg _)
        exact mul_le_mul hx hy (Real.sqrt_nonneg _) (norm_nonneg _)
    _ = C * ‖x‖ * ‖y‖ := by ring

/-! ### Bounded measurable symbols: the dominated-convergence transfer

A bounded measurable `f` with `‖f‖ ≤ C` is the pointwise limit of the simple functions
`hf.approxBounded C n`, each bounded by the same `C` (`norm_approxBounded_le`,
`tendsto_approxBounded_of_norm_le`). Against a finite measure the constant `C` is an
integrable dominant, so each of the four diagonal integrals converges, hence so does
the off-diagonal integral; uniqueness of limits then transfers every identity and every
inequality from the simple functions to `f`. -/

/-- **Dominated convergence for the diagonal integrals of the bounded approximants.**
`∫ (approxBounded C n) dμ_v → ∫ f dμ_v`. Charter Layer 1. -/
theorem tendsto_integral_scalarPVMMeasureB_approxBounded (E : BorelPVM H) (v : H)
    {f : ℝ → ℂ} {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    Tendsto (fun n => ∫ t, (hf_meas.stronglyMeasurable.approxBounded C n) t
        ∂(scalarPVMMeasureB E v)) atTop
      (nhds (∫ t, f t ∂(scalarPVMMeasureB E v))) := by
  have hC : 0 ≤ C := (norm_nonneg _).trans (hf_bdd 0)
  refine tendsto_integral_of_dominated_convergence (fun _ => C)
    (fun n => (SimpleFunc.stronglyMeasurable _).aestronglyMeasurable) (integrable_const C)
    (fun n => Filter.Eventually.of_forall fun t =>
      hf_meas.stronglyMeasurable.norm_approxBounded_le hC n t)
    (Filter.Eventually.of_forall fun t =>
      hf_meas.stronglyMeasurable.tendsto_approxBounded_of_norm_le (hf_bdd t))

/-- **The off-diagonal integrals of the bounded approximants converge.**
`∫ (approxBounded C n) dμ_{x,y} → ∫ f dμ_{x,y}`: the polarised combination of the four
diagonal limits (`Tendsto.sub/.add/.mul_const/.div_const`). Charter Layer 1. -/
theorem tendsto_offDiagIntegralB_approxBounded (E : BorelPVM H)
    {f : ℝ → ℂ} {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) (x y : H) :
    Tendsto (fun n => offDiagIntegralB E (hf_meas.stronglyMeasurable.approxBounded C n) x y)
      atTop (nhds (offDiagIntegralB E f x y)) := by
  unfold offDiagIntegralB
  exact ((((tendsto_integral_scalarPVMMeasureB_approxBounded E (x + y) hf_meas hf_bdd).sub
    (tendsto_integral_scalarPVMMeasureB_approxBounded E (x - y) hf_meas hf_bdd)).add
    (((tendsto_integral_scalarPVMMeasureB_approxBounded E (x - Complex.I • y) hf_meas hf_bdd).sub
      (tendsto_integral_scalarPVMMeasureB_approxBounded E (x + Complex.I • y)
        hf_meas hf_bdd)).mul_const
        Complex.I)).div_const 4)

/-- **Sharp form bound at Borel grade:** `‖∫ f dμ_{x,y}‖ ≤ C ‖x‖ ‖y‖`.
Each bounded simple approximant obeys the same bound by finite Cauchy–Schwarz
over its measurable fibres; dominated convergence passes it to every bounded
measurable symbol. No all-sets extension of the PVM is used. -/
theorem norm_offDiagIntegralB_le_sharp (E : BorelPVM H) {f : ℝ → ℂ} {C : ℝ}
    (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) (x y : H) :
    ‖offDiagIntegralB E f x y‖ ≤ C * ‖x‖ * ‖y‖ := by
  have hC : 0 ≤ C := (norm_nonneg _).trans (hf_bdd 0)
  refine le_of_tendsto' (tendsto_offDiagIntegralB_approxBounded E hf_meas hf_bdd x y).norm
    fun n => ?_
  exact norm_offDiagIntegralB_simpleFunc_le E _
    (fun t => hf_meas.stronglyMeasurable.norm_approxBounded_le hC n t) x y

/-- The right-slot functional has the sharp norm bound `C ‖x‖`.
The existing functional is unchanged; only its norm estimate is sharpened. -/
theorem norm_offDiagRightCLMB_le_sharp (E : BorelPVM H) (x : H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    ‖offDiagRightCLMB E x f hf_meas hf_bdd‖ ≤ C * ‖x‖ := by
  have hC : 0 ≤ C := (norm_nonneg _).trans (hf_bdd 0)
  exact ContinuousLinearMap.opNorm_le_bound _ (by positivity)
    (fun y => norm_offDiagIntegralB_le_sharp E hf_meas hf_bdd x y)

/-- The existing Borel sesquilinear form has norm at most the symbol bound `C`. -/
theorem norm_offDiagSesqB_le_sharp (E : BorelPVM H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    ‖offDiagSesqB E f hf_meas hf_bdd‖ ≤ C := by
  have hC : 0 ≤ C := (norm_nonneg _).trans (hf_bdd 0)
  exact ContinuousLinearMap.opNorm_le_bound _ hC
    (fun x => norm_offDiagRightCLMB_le_sharp E x f hf_meas hf_bdd)

/-- **Sharp vector bound:** `‖(∫ f dE)y‖ ≤ C ‖y‖`.
Test the defining inner-product identity at `x = (∫ f dE)y` and use the sharp
form bound, cancelling `‖(∫ f dE)y‖` when it is positive. -/
theorem norm_offDiagOpB_apply_le_sharp (E : BorelPVM H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) (y : H) :
    ‖offDiagOpB E f hf_meas hf_bdd y‖ ≤ C * ‖y‖ := by
  have hC : 0 ≤ C := (norm_nonneg _).trans (hf_bdd 0)
  set T := offDiagOpB E f hf_meas hf_bdd
  rcases eq_or_ne (T y) 0 with h | h
  · rw [h, norm_zero]; positivity
  · have hnz : 0 < ‖T y‖ := norm_pos_iff.mpr h
    have h1 : @inner ℂ H _ (T y) (T y) = offDiagIntegralB E f (T y) y :=
      offDiagOpB_inner E f hf_meas hf_bdd (T y) y
    have h2 : ‖offDiagIntegralB E f (T y) y‖ ≤ C * ‖T y‖ * ‖y‖ :=
      norm_offDiagIntegralB_le_sharp E hf_meas hf_bdd (T y) y
    have h3 : ‖(@inner ℂ H _ (T y) (T y))‖ = ‖T y‖ ^ 2 := by
      rw [inner_self_eq_norm_sq_to_K]
      simp
    rw [h1] at h3
    nlinarith

/-- **Sharp operator bound at Borel grade:** `‖∫ f dE‖ ≤ C` whenever `‖f t‖ ≤ C`.
This strengthens `norm_offDiagOpB_le` while preserving the existing operator
and every earlier API. The constant is attained by the unit symbol on any
nontrivial Hilbert space. -/
theorem norm_offDiagOpB_le_sharp (E : BorelPVM H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    ‖offDiagOpB E f hf_meas hf_bdd‖ ≤ C := by
  have hC : 0 ≤ C := (norm_nonneg _).trans (hf_bdd 0)
  exact ContinuousLinearMap.opNorm_le_bound _ hC
    (fun y => norm_offDiagOpB_apply_le_sharp E f hf_meas hf_bdd y)

/-- The sharp estimate certifies contraction of every measurable spectral band. -/
example (E : BorelPVM H) {S : Set ℝ} (hS : MeasurableSet S) :
    ‖offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t)
      (indicatorB_one_measurable hS) (indicatorB_one_bdd S)‖ ≤ 1 :=
  norm_offDiagOpB_le_sharp E _ _ _

/-- The zero bound is admitted and forces the zero-symbol operator to vanish. -/
example (E : BorelPVM H) :
    offDiagOpB E (fun _ : ℝ => (0 : ℂ)) measurable_const
      (fun _ => by simp : ∀ _ : ℝ, ‖(0 : ℂ)‖ ≤ (0 : ℝ)) = 0 := by
  apply norm_eq_zero.mp
  apply le_antisymm _ (norm_nonneg _)
  exact norm_offDiagOpB_le_sharp E _ _ _

/-- The coefficient `1` is attained by the unit symbol on the concrete space `ℂ`. -/
example (E : BorelPVM ℂ) :
    ‖offDiagOpB E (fun _ : ℝ => (1 : ℂ)) measurable_const
      (fun _ => by simp : ∀ _ : ℝ, ‖(1 : ℂ)‖ ≤ (1 : ℝ))‖ = 1 := by
  rw [offDiagOpB_one]
  exact norm_one

/-! ## Symbol-linearity controls -/

/-- The two unit symbols may use different bounds (`1` and `3`), while their
sum uses the sharp bound `2`. The operator is the sum of two identities. -/
example (E : BorelPVM H) :
    offDiagOpB E (fun _ : ℝ => (1 : ℂ) + 1) measurable_const
      (C := 2) (fun _ => by norm_num) = (1 : H →L[ℂ] H) + 1 := by
  rw [offDiagOpB_add E (fun _ => (1 : ℂ)) (fun _ => (1 : ℂ))
    (Cf := 1) (Cg := 3) measurable_const (fun _ => by norm_num)
    measurable_const (fun _ => by norm_num), offDiagOpB_one, offDiagOpB_one]

/-- A genuinely complex scalar is preserved rather than conjugated: the symbol
`i · 1` gives `i` times the identity. The input bound may be larger than needed. -/
example (E : BorelPVM ℂ) :
    offDiagOpB E (fun _ : ℝ => Complex.I • (1 : ℂ)) measurable_const
      (C := 1) (fun _ => by simp) = Complex.I • (1 : ℂ →L[ℂ] ℂ) := by
  rw [offDiagOpB_const_smul E Complex.I (fun _ => (1 : ℂ))
    (C := 4) measurable_const (fun _ => by norm_num), offDiagOpB_one]

/-- Zero scalar and zero output bound are both legal, even when the original
symbol is nonzero and uses an arbitrary valid bound. -/
example (E : BorelPVM H) (f : ℝ → ℂ) {C : ℝ}
    (hm : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) :
    offDiagOpB E (fun t => (0 : ℂ) • f t) (measurable_const.smul hm)
      (C := 0) (fun _ => by simp) = 0 := by
  rw [offDiagOpB_const_smul E 0 f hm hb, zero_smul]

/-- Cancellation needs no bound-addition rule: two independently bounded copies
of one symbol have a difference bounded by zero. -/
example (E : BorelPVM H) (f : ℝ → ℂ) {C C' : ℝ} (hm : Measurable f)
    (hb : ∀ t, ‖f t‖ ≤ C) (hb' : ∀ t, ‖f t‖ ≤ C') :
    offDiagOpB E (fun t => f t - f t) (hm.sub hm)
      (C := 0) (fun _ => by simp) = 0 := by
  rw [offDiagOpB_sub E f f hm hb hm hb', offDiagOpB_bound_irrel E f hm hm hb hb',
    sub_self]

/-- The zero-dimensional Hilbert space is admitted. Its unit-symbol operator
vanishes, so this edge case does not assume `Nontrivial H`. -/
example (E : BorelPVM (⊥ : Submodule ℂ ℂ)) :
    offDiagOpB E (fun _ : ℝ => (1 : ℂ)) measurable_const
      (C := 1) (fun _ => by simp) = 0 := by
  rw [offDiagOpB_one]
  ext x

/-! ## NON-VACUITY -/

/-- **Non-vacuity, arbitrary `E`, concrete symbol.**  The characterisation's
hypotheses are satisfiable: for *any* `BorelPVM H` and *any* measurable band `S`
the indicator symbol is measurable and bounded, and the identity extracted from
`offDiagOpB_inner` is the nondegenerate `⟪x, E(S) y⟫` — not `0 = 0`. -/
example (E : BorelPVM H) {S : Set ℝ} (hS : MeasurableSet S) (x y : H) :
    @inner ℂ H _ x
        (offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t)
          (indicatorB_one_measurable hS) (indicatorB_one_bdd S) y)
      = @inner ℂ H _ x ((E.proj S hS).toClm y) := by
  rw [offDiagOpB_inner]
  exact offDiagIntegralB_indicator E x y hS

/-- **Non-vacuity at the operator level**: the operator *is* the projection, so the
whole construction returns a nonzero answer whenever `E(S) ≠ 0`. -/
example (E : BorelPVM H) {S : Set ℝ} (hS : MeasurableSet S) :
    offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t)
      (indicatorB_one_measurable hS) (indicatorB_one_bdd S) = (E.proj S hS).toClm :=
  offDiagOpB_indicator E hS _ _

/-- **Uniqueness is load-bearing, not decorative**: `eq_offDiagOpB_of_inner` turns
the independently-known operator `E(S)` into the calculus value, in one line — the
same move s906 used to identify two all-sets calculi. -/
example (E : BorelPVM H) {S : Set ℝ} (hS : MeasurableSet S) :
    (E.proj S hS).toClm
      = offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t)
          (indicatorB_one_measurable hS) (indicatorB_one_bdd S) :=
  eq_offDiagOpB_of_inner E _ _ _ _ (fun x y => (offDiagIntegralB_indicator E x y hS).symm)

/-! ## Inline probes -/

#check @offDiagIntegralB_zero
#check @offDiagIntegralB_smul
#check @offDiagIntegralB_neg
#check @offDiagIntegralB_add_of_bounded
#check @offDiagIntegralB_sub_of_bounded
#check @offDiagOpB_zero
#check @offDiagOpB_add
#check @offDiagOpB_const_smul
#check @offDiagOpB_neg
#check @offDiagOpB_sub

#check @integral_scalarPVMMeasureB_simpleFunc
#check @offDiagIntegralB_simpleFunc
#check @sum_norm_sq_proj_fiber_le
#check @norm_offDiagIntegralB_simpleFunc_le
#check @tendsto_integral_scalarPVMMeasureB_approxBounded
#check @tendsto_offDiagIntegralB_approxBounded
#check @norm_offDiagIntegralB_le_sharp
#check @norm_offDiagRightCLMB_le_sharp
#check @norm_offDiagSesqB_le_sharp
#check @norm_offDiagOpB_apply_le_sharp
#check @norm_offDiagOpB_le_sharp

#check @offDiagRightCLMB
#check @offDiagSesqB
#check @offDiagOpB
#check @offDiagOpB_inner
#check @eq_offDiagOpB_of_inner
#check @norm_offDiagOpB_le
#check @offDiagOpB_indicator

end BorelPVM

end PhysProof

-- ============================================================
-- Honesty gates. The operator, its characterisation, the uniqueness that makes
-- the characterisation a definition-in-disguise, the bound, the algebraic laws,
-- and the general-symbol Hermitian symmetry the B grade previously lacked.
-- All sorry-free and pure kernel.
assert_no_sorry PhysProof.BorelPVM.offDiagOpB_inner
assert_no_sorry PhysProof.BorelPVM.eq_offDiagOpB_of_inner
assert_no_sorry PhysProof.BorelPVM.offDiagOpB_indicator
assert_no_sorry PhysProof.BorelPVM.offDiagOpB_adjoint
assert_no_sorry PhysProof.BorelPVM.offDiagOpB_isSelfAdjoint
assert_no_sorry PhysProof.BorelPVM.offDiagOpB_bound_irrel
assert_no_sorry PhysProof.BorelPVM.norm_offDiagIntegralB_le_mul
assert_no_sorry PhysProof.BorelPVM.offDiagIntegralB_conj_symm
assert_no_sorry PhysProof.BorelPVM.offDiagIntegralB_add_left_of_bounded
assert_no_sorry PhysProof.BorelPVM.offDiagIntegralB_conj_smul_left

assert_pure_kernel PhysProof.BorelPVM.offDiagOpB
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_inner
assert_pure_kernel PhysProof.BorelPVM.eq_offDiagOpB_of_inner
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_indicator
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_adjoint
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_isSelfAdjoint
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_bound_irrel
assert_pure_kernel PhysProof.BorelPVM.norm_offDiagIntegralB_le_mul
assert_pure_kernel PhysProof.BorelPVM.offDiagIntegralB_conj_symm
-- ============================================================

-- Sharp-bound chain: every helper and headline theorem is kernel-only.
assert_pure_kernel PhysProof.BorelPVM.integral_scalarPVMMeasureB_simpleFunc
assert_pure_kernel PhysProof.BorelPVM.offDiagIntegralB_simpleFunc
assert_pure_kernel PhysProof.BorelPVM.sum_norm_sq_proj_fiber_le
assert_pure_kernel PhysProof.BorelPVM.norm_offDiagIntegralB_simpleFunc_le
assert_pure_kernel PhysProof.BorelPVM.tendsto_integral_scalarPVMMeasureB_approxBounded
assert_pure_kernel PhysProof.BorelPVM.tendsto_offDiagIntegralB_approxBounded
assert_pure_kernel PhysProof.BorelPVM.norm_offDiagIntegralB_le_sharp
assert_pure_kernel PhysProof.BorelPVM.norm_offDiagRightCLMB_le_sharp
assert_pure_kernel PhysProof.BorelPVM.norm_offDiagSesqB_le_sharp
assert_pure_kernel PhysProof.BorelPVM.norm_offDiagOpB_apply_le_sharp
assert_pure_kernel PhysProof.BorelPVM.norm_offDiagOpB_le_sharp

-- Symbol linearity: gate both the reused integral laws and the new operator API.
assert_pure_kernel PhysProof.BorelPVM.offDiagIntegralB_zero
assert_pure_kernel PhysProof.BorelPVM.offDiagIntegralB_smul
assert_pure_kernel PhysProof.BorelPVM.offDiagIntegralB_neg
assert_pure_kernel PhysProof.BorelPVM.offDiagIntegralB_add_of_bounded
assert_pure_kernel PhysProof.BorelPVM.offDiagIntegralB_sub_of_bounded
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_zero
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_add
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_const_smul
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_neg
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_sub

/- @dashboard
id: borel_grade_calculus
label: Bounded Borel spectral calculus
phase: 1
difficulty: hard
blocks:
blockedBy: borel_pvm
desc: Constructs the bounded operator for a measurable symbol on a Borel PVM, with the sharp norm bound, adjoint law and complex symbol linearity.
relevance: The operator norm is at most any uniform symbol bound. Addition, scaling and subtraction preserve the existing operator construction with independent valid bounds; multiplicativity at this Borel grade remains separate work.
-/

/- PLAIN
A spectral filter assigns a gain to each energy channel. A uniform gain limit
bounds the whole operator, and combining gains before applying the filter
agrees with combining the resulting outputs for the same spectral measure.
confidence: 93
-/
