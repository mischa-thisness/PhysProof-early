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
(Results do flow the other way: since s913 the all-sets calculi are identified with the
Borel ones of the restriction — `pvmBorelOp_eq_offDiagOpB`, `pvmUnbOperator_eq_unbOperatorB`
in `BorelGradeUnbounded.lean` §7 — so Borel-grade theorems transfer down.)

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

It also proves multiplicativity `T_f ∘ T_g = T_{g·f}` (`offDiagOpB_mul`) and the chain
behind it. That chain is the diagonal identity `⟪x, T_f x⟫ = ∫ f dμ_x`, bounded
convergence in the weak operator topology for arbitrary uniformly bounded symbol
sequences, commutation with every measurable spectral projection
(`E(S) T_g = T_g E(S) = T_{1_S g}`), and multiplicativity for simple symbols. The
corollaries are commutativity, `T_f† T_f = T_{‖f‖²}`, the isometry identity
`‖T_f x‖² = ∫ ‖f‖² dμ_x`, and `T_{1_S} T_{1_T} = E(S ∩ T)`.

**Strong bounded convergence.** Once the isometry identity is available,
`offDiagOpB_tendsto_strong` upgrades pointwise convergence of uniformly bounded
measurable symbols to norm convergence of the output at each fixed state. The
theorem does not assert convergence in operator norm. It is the sequence form of
the dominated-convergence step behind strong continuity of the Borel-grade Stone
group; `BorelPVM.stoneOpB_strong_continuity` (`StonesTheorem.lean`) runs that
argument inline along `nhds s` and does not call this lemma.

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
space are all admitted.

**Multiplicativity at Borel grade.** `offDiagOpB_mul` proves
`(∫ f dE) ∘ (∫ g dE) = ∫ (g·f) dE` for every `BorelPVM` and every pair of bounded
measurable symbols, with independent bounds `Cf`, `Cg`, `Cp` on the two factors and the
product. It is proved at this grade, not transferred from the all-sets
`pvmBorelOp_mul`: no map takes a `BorelPVM` back to an all-sets PVM, and the PVM that
`spectral_theoremB` constructs is not known to be a restriction. The argument is the
all-sets one (sandwich, one projection removed, the base case `c·1_S`, simple-function
induction, weak bounded-convergence limit). Every projection it forms is on a
measurable set. The approximants are `approxBounded Cg n`, bounded by `Cg` itself
rather than the `2Cg` of the all-sets `approxOn` route.

Charter Layer 1. Zero sorrys; every declaration's closure uses only `propext`,
`Classical.choice`, `Quot.sound`.
-/
import PhysProof.Analysis.UnboundedOperator.BorelPVM
import PhysProof.Analysis.SpectralTheory.BoundedBorelIntegration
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
    offDiagOpB E (fun t => (0 : ℂ) • f t) (measurable_const.fun_smul hm)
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

/-! # Multiplicativity at Borel grade

`(∫ f dE) ∘ (∫ g dE) = ∫ (g · f) dE` for every `BorelPVM` and every pair of bounded
measurable symbols, with independent bounds on `f`, `g`, and the product. This is the
twin of the all-sets `ProjectionValuedMeasure.pvmBorelOp_mul` (`SpectralMeasure.lean`),
proved again at this grade rather than transferred. All-sets PVMs restrict along
`toBorelPVM`, but no map goes back, so a transfer would cover only restrictions. The PVM
that `spectral_theoremB` constructs is not known to be one. (Results do flow the other
way: since s913 the all-sets calculi are identified with the Borel ones of the
restriction, `pvmBorelOp_eq_offDiagOpB` / `pvmUnbOperator_eq_unbOperatorB` in
`BorelGradeUnbounded.lean`, so Borel-grade theorems transfer down to all-sets PVMs.)

The argument is the all-sets one, step for step. Every projection it forms is on a
measurable set.

1. **Diagonal layer.** `⟪x, T_f x⟫ = ∫ f dμ_x` (`inner_offDiagOpB_self`).
2. **Sandwich.** `E(S) T_g E(S) = T_{1_S g}`. This uses the diagonal layer and
   `μ_{E(S)x} = μ_x|_S` (`scalarPVMMeasureB_proj`, from `BoundedBorelIntegration`).
   Over `ℂ`, a diagonal identity is an operator identity.
3. **One projection removed.** `T_g E(S) = T_{1_S g} = E(S) T_g`. Split
   `g = 1_S g + 1_{Sᶜ} g` and use `E(S)E(S) = E(S)` and `E(S)E(Sᶜ) = 0`.
4. **Base case and induction.** The base case is `g = c·1_S`; `SimpleFunc.induction`
   extends it to every simple symbol.
5. **Limit.** `approxBounded Cg n → g` pointwise with the same bound `Cg`; the all-sets
   `approxOn` route needed `2Cg`. The products `s_n · f` converge as well. Bounded
   convergence in the weak operator topology (`offDiagOpB_tendsto_weak`) passes both
   sides to the limit. `T_f` is moved to the left slot by the generic
   `ContinuousLinearMap.adjoint_inner_left`, because only the right slot converges.

The earlier `tendsto_offDiagIntegralB_approxBounded` covers the approximants of a single
symbol. That handles the left factor but not the products `s_n · f`, which are not an
`approxBounded` sequence. The general bounded-convergence lemma below handles both.

Charter Layer 1 (in-house spectral theory). -/

/-! ## The diagonal layer -/

/-- **The diagonal of the off-diagonal integral is an honest integral:**
`∫ f dμ_{x,x} = ∫ f dμ_x`. At `y = x` the four polarisation states are `2x`, `0`,
`(1 − i)x` and `(1 + i)x`. By `μ_{c x} = |c|² μ_x` (`integral_scalarPVMMeasureB_smul`),
the state `0` contributes nothing, the states `(1 ∓ i)x` cancel because
`|1 − i| = |1 + i|`, and `μ_{2x} = 4 μ_x` leaves `∫ f dμ_x` after the division by `4`.
No boundedness or measurability of `f` is needed.
Twin of `ProjectionValuedMeasure.offDiagIntegral_self`. -/
theorem offDiagIntegralB_self (E : BorelPVM H) (f : ℝ → ℂ) (x : H) :
    offDiagIntegralB E f x x = ∫ t, f t ∂(scalarPVMMeasureB E x) := by
  have e2 : x + x = (2 : ℂ) • x := by rw [two_smul]
  have e0 : x - x = (0 : ℂ) • x := by rw [sub_self, zero_smul]
  have em : x - Complex.I • x = ((1 : ℂ) - Complex.I) • x := by
    rw [sub_smul, one_smul]
  have ep : x + Complex.I • x = ((1 : ℂ) + Complex.I) • x := by
    rw [add_smul, one_smul]
  simp only [offDiagIntegralB, e2, e0, em, ep, integral_scalarPVMMeasureB_smul]
  have n2 : ‖(2 : ℂ)‖ = 2 := by norm_num
  have nmp : ‖(1 : ℂ) - Complex.I‖ = ‖(1 : ℂ) + Complex.I‖ := by
    have hc : (1 : ℂ) - Complex.I = (starRingEnd ℂ) ((1 : ℂ) + Complex.I) := by
      simp [sub_eq_add_neg]
    rw [hc, RCLike.norm_conj]
  rw [n2, nmp, norm_zero]
  simp only [Complex.real_smul]
  push_cast
  ring

/-- **The diagonal read of the operator:** `⟪x, (∫ f dE) x⟫ = ∫ f dμ_x`. -/
theorem inner_offDiagOpB_self (E : BorelPVM H) (f : ℝ → ℂ) {C : ℝ}
    (hm : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) (x : H) :
    @inner ℂ H _ x (offDiagOpB E f hm hb x) = ∫ t, f t ∂(scalarPVMMeasureB E x) := by
  rw [offDiagOpB_inner, offDiagIntegralB_self]

/-! ## Bounded convergence for arbitrary symbol sequences -/

/-- **Dominated convergence against a Borel scalar spectral measure**, for any
uniformly bounded measurable sequence. The dominating function is the constant `C`,
integrable because `μ_v` is finite. Twin of
`ProjectionValuedMeasure.integral_scalarPVMMeasure_tendsto_of_dominated`. -/
theorem integral_scalarPVMMeasureB_tendsto_of_dominated (E : BorelPVM H)
    (v : H) {g : ℕ → ℝ → ℂ} {G : ℝ → ℂ} {C : ℝ}
    (hmeas : ∀ n, Measurable (g n)) (hbdd : ∀ n t, ‖g n t‖ ≤ C)
    (hlim : ∀ t, Filter.Tendsto (fun n => g n t) Filter.atTop (nhds (G t))) :
    Filter.Tendsto (fun n => ∫ t, g n t ∂(scalarPVMMeasureB E v)) Filter.atTop
      (nhds (∫ t, G t ∂(scalarPVMMeasureB E v))) :=
  tendsto_integral_of_dominated_convergence (fun _ => C)
    (fun n => (hmeas n).aestronglyMeasurable) (integrable_const C)
    (fun n => Filter.Eventually.of_forall (fun t => hbdd n t))
    (Filter.Eventually.of_forall hlim)

/-- **Bounded convergence for the Borel off-diagonal integral.** If `g n → G`
pointwise with a uniform bound, then `∫ g n dμ_{x,y} → ∫ G dμ_{x,y}`. The proof applies
dominated convergence four times and then uses continuity of the arithmetic. Unlike
`tendsto_offDiagIntegralB_approxBounded`, the sequence is arbitrary, which the product
approximants `s_n · f` of the multiplicativity limit require. Twin of
`ProjectionValuedMeasure.offDiagIntegral_tendsto_of_dominated`. -/
theorem offDiagIntegralB_tendsto_of_dominated (E : BorelPVM H)
    {g : ℕ → ℝ → ℂ} {G : ℝ → ℂ} {C : ℝ}
    (hmeas : ∀ n, Measurable (g n)) (hbdd : ∀ n t, ‖g n t‖ ≤ C)
    (hlim : ∀ t, Filter.Tendsto (fun n => g n t) Filter.atTop (nhds (G t))) (x y : H) :
    Filter.Tendsto (fun n => offDiagIntegralB E (g n) x y) Filter.atTop
      (nhds (offDiagIntegralB E G x y)) := by
  simp only [offDiagIntegralB]
  have h₁ := integral_scalarPVMMeasureB_tendsto_of_dominated E (x + y) hmeas hbdd hlim
  have h₂ := integral_scalarPVMMeasureB_tendsto_of_dominated E (x - y) hmeas hbdd hlim
  have h₃ := integral_scalarPVMMeasureB_tendsto_of_dominated E (x - Complex.I • y)
    hmeas hbdd hlim
  have h₄ := integral_scalarPVMMeasureB_tendsto_of_dominated E (x + Complex.I • y)
    hmeas hbdd hlim
  exact (((h₁.sub h₂).add (((h₃.sub h₄)).mul tendsto_const_nhds)).div_const 4)

/-- **Bounded convergence for the Borel calculus, weak form.** If `g n → G` pointwise
with `‖g n‖ ≤ C` uniformly, then `∫ g n dE → ∫ G dE` in the weak operator topology.
Only weak convergence is claimed. It is what four applications of dominated
convergence give, and it is all the multiplicativity limit uses. Twin of
`ProjectionValuedMeasure.pvmBorelOp_tendsto_weak`. -/
theorem offDiagOpB_tendsto_weak (E : BorelPVM H)
    {g : ℕ → ℝ → ℂ} {G : ℝ → ℂ} {C : ℝ}
    (hmeas : ∀ n, Measurable (g n)) (hbdd : ∀ n t, ‖g n t‖ ≤ C)
    (hmG : Measurable G) (hbG : ∀ t, ‖G t‖ ≤ C)
    (hlim : ∀ t, Filter.Tendsto (fun n => g n t) Filter.atTop (nhds (G t))) (x y : H) :
    Filter.Tendsto
      (fun n => @inner ℂ H _ x ((offDiagOpB E (g n) (hmeas n) (fun t => hbdd n t)) y))
      Filter.atTop (nhds (@inner ℂ H _ x ((offDiagOpB E G hmG hbG) y))) := by
  simp only [offDiagOpB_inner]
  exact offDiagIntegralB_tendsto_of_dominated E hmeas hbdd hlim x y

/-! ## Symbol congruence and projection algebra -/

/-- **Equal symbols give equal operators, whatever the bounds.** The measurability
and bound witnesses have types that mention the symbol, which blocks a plain `rw` of the
symbol. This lemma rewrites the symbol and its witnesses together. It generalises
`offDiagOpB_bound_irrel` (same symbol) to provably equal symbols. Twin of
`ProjectionValuedMeasure.pvmBorelOp_congr'`. -/
theorem offDiagOpB_congr (E : BorelPVM H) {f₁ f₂ : ℝ → ℂ} (h : f₁ = f₂)
    {C₁ C₂ : ℝ} (m₁ : Measurable f₁) (b₁ : ∀ t, ‖f₁ t‖ ≤ C₁)
    (m₂ : Measurable f₂) (b₂ : ∀ t, ‖f₂ t‖ ≤ C₂) :
    offDiagOpB E f₁ m₁ b₁ = offDiagOpB E f₂ m₂ b₂ := by
  subst h
  exact offDiagOpB_bound_irrel E f₁ m₁ m₂ b₁ b₂

/-- `E(S) E(S) = E(S)` at Borel grade. -/
theorem proj_idemB (E : BorelPVM H) {S : Set ℝ} (hS : MeasurableSet S) (v : H) :
    (E.proj S hS).toClm ((E.proj S hS).toClm v) = (E.proj S hS).toClm v :=
  (E.proj S hS).apply_apply v

/-- `E(S) E(Sᶜ) = 0` at Borel grade: `proj_inter` at `S ∩ Sᶜ = ∅`. -/
theorem proj_mul_complB (E : BorelPVM H) {S : Set ℝ} (hS : MeasurableSet S) (v : H) :
    (E.proj S hS).toClm ((E.proj Sᶜ hS.compl).toClm v) = 0 := by
  have h := E.proj_inter S Sᶜ hS hS.compl
  rw [E.proj_congr (Set.inter_compl_self S) _ MeasurableSet.empty, E.proj_empty] at h
  have := congrArg (fun T : H →L[ℂ] H => T v) h
  simp only [ContinuousLinearMap.coe_comp', Function.comp_apply] at this
  rw [← this]
  simp [OrthogonalProjection.zero]

/-- `E(Sᶜ) E(S) = 0` at Borel grade, the other order. -/
theorem proj_compl_mulB (E : BorelPVM H) {S : Set ℝ} (hS : MeasurableSet S) (v : H) :
    (E.proj Sᶜ hS.compl).toClm ((E.proj S hS).toClm v) = 0 := by
  have h := E.proj_inter Sᶜ S hS.compl hS
  rw [E.proj_congr (Set.compl_inter_self S) _ MeasurableSet.empty, E.proj_empty] at h
  have := congrArg (fun T : H →L[ℂ] H => T v) h
  simp only [ContinuousLinearMap.coe_comp', Function.comp_apply] at this
  rw [← this]
  simp [OrthogonalProjection.zero]

/-! ## Spectral projections pass through the calculus -/

/-- **The sandwich:** `E(S) (∫ g dE) E(S) = ∫ (1_S g) dE`.

The two sides have the same diagonal. On the left, `⟪E(S) T E(S) x, x⟫` is
`conj ∫ g dμ_{E(S)x}` by self-adjointness of `E(S)` and `inner_offDiagOpB_self`, and
`μ_{E(S)x} = μ_x|_S` (`scalarPVMMeasureB_proj`) turns this into `conj ∫ 1_S g dμ_x`, the
right side's diagonal. Over `ℂ` an operator whose diagonal vanishes is zero
(`inner_map_self_eq_zero`). Twin of `ProjectionValuedMeasure.pvmBorelOp_proj_sandwich`. -/
theorem offDiagOpB_proj_sandwich (E : BorelPVM H) (g : ℝ → ℂ) {C : ℝ}
    (hm : Measurable g) (hb : ∀ t, ‖g t‖ ≤ C) {S : Set ℝ} (hS : MeasurableSet S)
    (hms : Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t))
    (hbs : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C) :
    ((E.proj S hS).toClm).comp ((offDiagOpB E g hm hb).comp ((E.proj S hS).toClm))
      = offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs := by
  set A : H →L[ℂ] H :=
    ((E.proj S hS).toClm).comp ((offDiagOpB E g hm hb).comp ((E.proj S hS).toClm)) with hA
  set B : H →L[ℂ] H :=
    offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs with hB
  have hzero : ∀ x : H, @inner ℂ H _ ((A - B) x) x = 0 := by
    intro x
    have hAx : @inner ℂ H _ (A x) x
        = (starRingEnd ℂ) (∫ t, S.indicator g t ∂(scalarPVMMeasureB E x)) := by
      have h1 : @inner ℂ H _ (A x) x
          = @inner ℂ H _ ((offDiagOpB E g hm hb) ((E.proj S hS).toClm x))
              ((E.proj S hS).toClm x) := by
        rw [hA]
        simp only [ContinuousLinearMap.coe_comp', Function.comp_apply]
        rw [(E.proj S hS).self_adjoint]
      rw [h1, ← inner_conj_symm, inner_offDiagOpB_self,
          scalarPVMMeasureB_proj E x hS, ← integral_indicator hS]
    have hBx : @inner ℂ H _ (B x) x
        = (starRingEnd ℂ) (∫ t, S.indicator g t ∂(scalarPVMMeasureB E x)) := by
      rw [hB, ← inner_conj_symm, inner_offDiagOpB_self,
        ProjectionValuedMeasure.indicator_mul_eq]
    rw [ContinuousLinearMap.sub_apply, inner_sub_left, hAx, hBx, sub_self]
  have hlin := (inner_map_self_eq_zero ((A - B).toLinearMap)).mp hzero
  have hv : ∀ v : H, (A - B) v = 0 := fun v => LinearMap.ext_iff.mp hlin v
  ext v
  have hvv := hv v
  rw [ContinuousLinearMap.sub_apply, sub_eq_zero] at hvv
  exact hvv

/-- `‖1_S t · g t‖ ≤ C` from `‖g t‖ ≤ C` and `0 ≤ C`. -/
private theorem indicator_mul_boundB {S : Set ℝ} {g : ℝ → ℂ} {C : ℝ} (hC : 0 ≤ C)
    (hb : ∀ t, ‖g t‖ ≤ C) (t : ℝ) :
    ‖S.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C := by
  by_cases h : t ∈ S
  · rw [Set.indicator_of_mem h, one_mul]; exact hb t
  · rw [Set.indicator_of_notMem h, zero_mul, norm_zero]; exact hC

/-- `1_S · g` is measurable for measurable `S` and `g`. -/
private theorem indicator_mul_measB {S : Set ℝ} (hS : MeasurableSet S) {g : ℝ → ℂ}
    (hm : Measurable g) :
    Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) :=
  (measurable_const.indicator hS).mul hm

/-- `1_S g + 1_{Sᶜ} g = g`. -/
private theorem indicator_splitB (S : Set ℝ) (g : ℝ → ℂ) :
    (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t
      + Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t) = g := by
  funext t
  by_cases h : t ∈ S <;>
    simp [Set.indicator_of_mem, Set.indicator_of_notMem, h]

/-- **`(∫ g dE) E(S) = ∫ (1_S g) dE`**, a projection on the right removed.

Split `∫ g dE` along `g = 1_S g + 1_{Sᶜ} g` into the two sandwiches
`E(S) T E(S) + E(Sᶜ) T E(Sᶜ)`. Applied after `E(S)`, the first absorbs it by
idempotence and the second annihilates it by `E(Sᶜ)E(S) = 0`. The complement witnesses
are derived from `hm` and `hb`. The name and signature match the all-sets twin
`ProjectionValuedMeasure.pvmBorelOp_proj_right_of`. -/
theorem offDiagOpB_proj_right_of (E : BorelPVM H) (g : ℝ → ℂ) {C : ℝ}
    (hm : Measurable g) (hb : ∀ t, ‖g t‖ ≤ C) {S : Set ℝ} (hS : MeasurableSet S)
    (hms : Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t))
    (hbs : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C) :
    (offDiagOpB E g hm hb).comp ((E.proj S hS).toClm)
      = offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs := by
  have hC : 0 ≤ C := le_trans (norm_nonneg (g 0)) (hb 0)
  have hsplit := indicator_splitB S g
  have hmc : Measurable (fun t => Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t) :=
    indicator_mul_measB hS.compl hm
  have hbc : ∀ t, ‖Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C :=
    indicator_mul_boundB hC hb
  have hmsum : Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t
      + Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t) := by rw [hsplit]; exact hm
  have hbsum : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t * g t
      + Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C := by
    intro t; rw [congrFun hsplit t]; exact hb t
  have hsS := offDiagOpB_proj_sandwich E g hm hb hS hms hbs
  have hsC := offDiagOpB_proj_sandwich E g hm hb hS.compl hmc hbc
  have hTsum : offDiagOpB E g hm hb
      = offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs
        + offDiagOpB E (fun t => Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t) hmc hbc := by
    rw [offDiagOpB_congr E hsplit.symm hm hb hmsum hbsum]
    exact offDiagOpB_add E _ _ hms hbs hmc hbc hmsum hbsum
  ext x
  have hAP : offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs
        ((E.proj S hS).toClm x)
      = offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs x := by
    have h1 : ∀ v : H,
        offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs v
          = (E.proj S hS).toClm ((offDiagOpB E g hm hb) ((E.proj S hS).toClm v)) := by
      intro v
      conv_lhs => rw [← hsS]
      rfl
    rw [h1, h1 x, proj_idemB]
  have hBP : offDiagOpB E (fun t => Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t) hmc hbc
      ((E.proj S hS).toClm x) = 0 := by
    have h2 : ∀ v : H,
        offDiagOpB E (fun t => Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t) hmc hbc v
          = (E.proj Sᶜ hS.compl).toClm ((offDiagOpB E g hm hb)
              ((E.proj Sᶜ hS.compl).toClm v)) := by
      intro v
      conv_lhs => rw [← hsC]
      rfl
    rw [h2, proj_compl_mulB]
    simp
  simp only [ContinuousLinearMap.coe_comp', Function.comp_apply]
  rw [hTsum]
  simp only [ContinuousLinearMap.add_apply, hAP, hBP, add_zero]

/-- **`E(S) (∫ g dE) = ∫ (1_S g) dE`**, a projection on the left removed. This is the
same two-sandwich argument on the other side: `E(S)` absorbs the first sandwich and
annihilates the second by `E(S)E(Sᶜ) = 0`. The name and signature match the all-sets
twin `ProjectionValuedMeasure.pvmBorelOp_proj_left_of`. -/
theorem offDiagOpB_proj_left_of (E : BorelPVM H) (g : ℝ → ℂ) {C : ℝ}
    (hm : Measurable g) (hb : ∀ t, ‖g t‖ ≤ C) {S : Set ℝ} (hS : MeasurableSet S)
    (hms : Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t))
    (hbs : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C) :
    ((E.proj S hS).toClm).comp (offDiagOpB E g hm hb)
      = offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs := by
  have hC : 0 ≤ C := le_trans (norm_nonneg (g 0)) (hb 0)
  have hsplit := indicator_splitB S g
  have hmc : Measurable (fun t => Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t) :=
    indicator_mul_measB hS.compl hm
  have hbc : ∀ t, ‖Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C :=
    indicator_mul_boundB hC hb
  have hmsum : Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t
      + Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t) := by rw [hsplit]; exact hm
  have hbsum : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t * g t
      + Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C := by
    intro t; rw [congrFun hsplit t]; exact hb t
  have hsS := offDiagOpB_proj_sandwich E g hm hb hS hms hbs
  have hsC := offDiagOpB_proj_sandwich E g hm hb hS.compl hmc hbc
  have hTsum : offDiagOpB E g hm hb
      = offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs
        + offDiagOpB E (fun t => Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t) hmc hbc := by
    rw [offDiagOpB_congr E hsplit.symm hm hb hmsum hbsum]
    exact offDiagOpB_add E _ _ hms hbs hmc hbc hmsum hbsum
  ext x
  have hAx : offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs x
      = (E.proj S hS).toClm ((offDiagOpB E g hm hb) ((E.proj S hS).toClm x)) := by
    conv_lhs => rw [← hsS]
    rfl
  have hBx : offDiagOpB E (fun t => Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t) hmc hbc x
      = (E.proj Sᶜ hS.compl).toClm ((offDiagOpB E g hm hb)
          ((E.proj Sᶜ hS.compl).toClm x)) := by
    conv_lhs => rw [← hsC]
    rfl
  have hPA : (E.proj S hS).toClm
      (offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs x)
      = offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs x := by
    rw [hAx, proj_idemB]
  have hPB : (E.proj S hS).toClm
      (offDiagOpB E (fun t => Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t) hmc hbc x) = 0 := by
    rw [hBx, proj_mul_complB]
  simp only [ContinuousLinearMap.coe_comp', Function.comp_apply]
  rw [hTsum]
  simp only [ContinuousLinearMap.add_apply, map_add, hPA, hPB, add_zero]

/-- **The Borel calculus commutes with every measurable spectral projection:**
`E(S) (∫ g dE) = (∫ g dE) E(S)`. Both sides equal `∫ (1_S g) dE`, whose witnesses
are derived here. A statement such as "`E((0, Δ)) = 0` forces the operator to vanish
on that band" is a commutation statement of this kind. Twin of
`ProjectionValuedMeasure.pvmBorelOp_commutes_proj`, with no witnesses demanded. -/
theorem offDiagOpB_commutes_proj (E : BorelPVM H) (g : ℝ → ℂ) {C : ℝ}
    (hm : Measurable g) (hb : ∀ t, ‖g t‖ ≤ C) {S : Set ℝ} (hS : MeasurableSet S) :
    ((E.proj S hS).toClm).comp (offDiagOpB E g hm hb)
      = (offDiagOpB E g hm hb).comp ((E.proj S hS).toClm) := by
  have hC : 0 ≤ C := le_trans (norm_nonneg (g 0)) (hb 0)
  rw [offDiagOpB_proj_left_of E g hm hb hS (indicator_mul_measB hS hm)
      (indicator_mul_boundB hC hb),
    offDiagOpB_proj_right_of E g hm hb hS (indicator_mul_measB hS hm)
      (indicator_mul_boundB hC hb)]

/-! ## Multiplicativity: base case, simple symbols, limit -/

/-- `c · 1_S = c • 1_S`, pointwise. -/
private theorem indicator_const_eq_smulB (S : Set ℝ) (c : ℂ) :
    (fun t => S.indicator (fun _ => c) t)
      = fun t => c • (S.indicator (fun _ => (1 : ℂ)) t) := by
  funext t
  by_cases h : t ∈ S <;>
    simp [Set.indicator_of_mem, Set.indicator_of_notMem, h]

/-- Every simple symbol is bounded. -/
private theorem simpleFunc_boundedB (s : SimpleFunc ℝ ℂ) :
    ∃ C : ℝ, ∀ t : ℝ, ‖s t‖ ≤ C := by
  obtain ⟨C, hC⟩ := (s.map (fun z : ℂ => ‖z‖)).exists_forall_le
  exact ⟨C, fun t => hC t⟩

/-- `‖a t · b t‖ ≤ Ca · Cb`. -/
private theorem mul_boundB {a b : ℝ → ℂ} {Ca Cb : ℝ}
    (hCa : 0 ≤ Ca) (ha : ∀ t, ‖a t‖ ≤ Ca) (hb : ∀ t, ‖b t‖ ≤ Cb) (t : ℝ) :
    ‖a t * b t‖ ≤ Ca * Cb := by
  rw [norm_mul]
  exact mul_le_mul (ha t) (hb t) (norm_nonneg _) hCa

/-- **Multiplicativity, base case:** `T_f ∘ T_{c·1_S} = T_{c·1_S · f}`. The factor
`T_{c·1_S}` is `c • E(S)` (`offDiagOpB_const_smul` and `offDiagOpB_indicator`), the
scalar leaves the composition, and `offDiagOpB_proj_right_of` absorbs the projection.
Twin of `ProjectionValuedMeasure.pvmBorelOp_mul_const_indicator`. -/
theorem offDiagOpB_mul_const_indicator (E : BorelPVM H) (f : ℝ → ℂ)
    (c : ℂ) {S : Set ℝ} (hS : MeasurableSet S) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable (fun t => S.indicator (fun _ => c) t))
    (hbg : ∀ t, ‖S.indicator (fun _ => c) t‖ ≤ Cg)
    (hmp : Measurable (fun t => S.indicator (fun _ => c) t * f t))
    (hbp : ∀ t, ‖S.indicator (fun _ => c) t * f t‖ ≤ Cp) :
    (offDiagOpB E f hmf hbf).comp
        (offDiagOpB E (fun t => S.indicator (fun _ => c) t) hmg hbg)
      = offDiagOpB E (fun t => S.indicator (fun _ => c) t * f t) hmp hbp := by
  have hCf : 0 ≤ Cf := le_trans (norm_nonneg (f 0)) (hbf 0)
  have hm1 := indicatorB_one_measurable hS
  have hb1 := indicatorB_one_bdd S
  have hmsf : Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * f t) :=
    indicator_mul_measB hS hmf
  have hbsf : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t * f t‖ ≤ Cf :=
    indicator_mul_boundB hCf hbf
  have hmcsf : Measurable (fun t => c • (S.indicator (fun _ => (1 : ℂ)) t * f t)) :=
    hmsf.const_smul c
  have hbcsf : ∀ t, ‖c • (S.indicator (fun _ => (1 : ℂ)) t * f t)‖ ≤ ‖c‖ * Cf := by
    intro t
    rw [norm_smul]
    exact mul_le_mul_of_nonneg_left (hbsf t) (norm_nonneg c)
  have hgc : offDiagOpB E (fun t => S.indicator (fun _ => c) t) hmg hbg
      = c • ((E.proj S hS).toClm) := by
    rw [offDiagOpB_congr E (indicator_const_eq_smulB S c) hmg hbg
      (hm1.const_smul c) (fun t => by
        rw [← congrFun (indicator_const_eq_smulB S c) t]; exact hbg t)]
    rw [offDiagOpB_const_smul E c _ hm1 hb1, offDiagOpB_indicator E hS hm1 hb1]
  rw [hgc, ContinuousLinearMap.comp_smul, offDiagOpB_proj_right_of E f hmf hbf hS hmsf hbsf,
      ← offDiagOpB_const_smul E c _ hmsf hbsf hmcsf hbcsf]
  refine offDiagOpB_congr E ?_ hmcsf hbcsf hmp hbp
  funext t
  by_cases h : t ∈ S <;>
    simp [Set.indicator_of_mem, Set.indicator_of_notMem, h]

/-- The multiplicativity property for a simple symbol `s` in the right factor, for
every bounded measurable left factor `f` and every choice of bounds. -/
def MulThroughB (E : BorelPVM H) (s : SimpleFunc ℝ ℂ) : Prop :=
  ∀ (f : ℝ → ℂ) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable (⇑s)) (hbg : ∀ t, ‖s t‖ ≤ Cg)
    (hmp : Measurable (fun t => s t * f t)) (hbp : ∀ t, ‖s t * f t‖ ≤ Cp),
    (offDiagOpB E f hmf hbf).comp (offDiagOpB E (⇑s) hmg hbg)
      = offDiagOpB E (fun t => s t * f t) hmp hbp

/-- **Multiplicativity for every simple symbol**, by `SimpleFunc.induction`.
The base case is `offDiagOpB_mul_const_indicator`. The additive case uses
`offDiagOpB_add` and distributivity of composition; it does not need the disjoint
supports that the induction principle offers. Most of the length is witness
plumbing, because every decomposition of the symbol must be matched by a decomposition
of its measurability and bound witnesses. Twin of the all-sets private
`mulThrough_all`. -/
theorem mulThroughB_all (E : BorelPVM H) (s : SimpleFunc ℝ ℂ) : MulThroughB E s := by
  induction s using MeasureTheory.SimpleFunc.induction with
  | @const c S hS =>
      intro f Cf Cg Cp hmf hbf hmg hbg hmp hbp
      have hcoe : ⇑(MeasureTheory.SimpleFunc.piecewise S hS
          (MeasureTheory.SimpleFunc.const ℝ c) (MeasureTheory.SimpleFunc.const ℝ 0))
          = fun t => S.indicator (fun _ => c) t := by
        funext t
        by_cases h : t ∈ S <;>
          simp [MeasureTheory.SimpleFunc.coe_piecewise, Set.piecewise, h,
            Set.indicator_of_mem, Set.indicator_of_notMem]
      have hmg' : Measurable (fun t => S.indicator (fun _ => c) t) := hcoe ▸ hmg
      have hbg' : ∀ t, ‖S.indicator (fun _ => c) t‖ ≤ Cg := by
        intro t; rw [← congrFun hcoe t]; exact hbg t
      have hmp' : Measurable (fun t => S.indicator (fun _ => c) t * f t) := hmg'.mul hmf
      have hbp' : ∀ t, ‖S.indicator (fun _ => c) t * f t‖ ≤ Cp := by
        intro t; rw [← congrFun hcoe t]; exact hbp t
      rw [offDiagOpB_congr E hcoe hmg hbg hmg' hbg',
          offDiagOpB_congr E (by rw [hcoe] :
            (fun t => (MeasureTheory.SimpleFunc.piecewise S hS
              (MeasureTheory.SimpleFunc.const ℝ c)
              (MeasureTheory.SimpleFunc.const ℝ 0)) t * f t)
              = fun t => S.indicator (fun _ => c) t * f t) hmp hbp hmp' hbp']
      exact offDiagOpB_mul_const_indicator E f c hS hmf hbf hmg' hbg' hmp' hbp'
  | @add s₁ s₂ _hdisj ih₁ ih₂ =>
      intro f Cf Cg Cp hmf hbf hmg hbg hmp hbp
      obtain ⟨C₁, hC₁⟩ := simpleFunc_boundedB s₁
      obtain ⟨C₂, hC₂⟩ := simpleFunc_boundedB s₂
      have hC₁0 : 0 ≤ C₁ := le_trans (norm_nonneg _) (hC₁ 0)
      have hC₂0 : 0 ≤ C₂ := le_trans (norm_nonneg _) (hC₂ 0)
      have hm₁ : Measurable (⇑s₁) := s₁.measurable
      have hm₂ : Measurable (⇑s₂) := s₂.measurable
      have hmp₁ : Measurable (fun t => s₁ t * f t) := hm₁.mul hmf
      have hmp₂ : Measurable (fun t => s₂ t * f t) := hm₂.mul hmf
      have hbp₁ : ∀ t, ‖s₁ t * f t‖ ≤ C₁ * Cf := mul_boundB hC₁0 hC₁ hbf
      have hbp₂ : ∀ t, ‖s₂ t * f t‖ ≤ C₂ * Cf := mul_boundB hC₂0 hC₂ hbf
      have hcoe : ⇑(s₁ + s₂) = fun t => s₁ t + s₂ t := by
        funext t; simp [MeasureTheory.SimpleFunc.coe_add]
      have hsplit : (fun t => (s₁ + s₂) t * f t)
          = fun t => s₁ t * f t + s₂ t * f t := by
        funext t; rw [congrFun hcoe t]; ring
      have hAdd : offDiagOpB E (⇑(s₁ + s₂)) hmg hbg
          = offDiagOpB E (⇑s₁) hm₁ hC₁ + offDiagOpB E (⇑s₂) hm₂ hC₂ := by
        rw [offDiagOpB_congr E hcoe hmg hbg (hm₁.add hm₂)
          (fun t => by rw [← congrFun hcoe t]; exact hbg t)]
        exact offDiagOpB_add E _ _ hm₁ hC₁ hm₂ hC₂ _ _
      rw [hAdd, ContinuousLinearMap.comp_add,
          ih₁ f hmf hbf hm₁ hC₁ hmp₁ hbp₁, ih₂ f hmf hbf hm₂ hC₂ hmp₂ hbp₂,
          offDiagOpB_congr E hsplit hmp hbp (hmp₁.add hmp₂)
            (fun t => by rw [← congrFun hsplit t]; exact hbp t)]
      exact (offDiagOpB_add E _ _ hmp₁ hbp₁ hmp₂ hbp₂ _ _).symm

/-- **Multiplicativity of the Borel-grade bounded calculus:**

    (∫ f dE) ∘ (∫ g dE) = ∫ (g · f) dE

for every `BorelPVM` `E` and all bounded measurable `f`, `g`. The bounds `Cf`, `Cg`,
`Cp` are independent, so `Cp` need not be `Cg · Cf`, and the caller supplies the
product's measurability witness. Together with `offDiagOpB_add`,
`offDiagOpB_const_smul`, `offDiagOpB_adjoint` and `offDiagOpB_one`, this makes the
calculus a unital `*`-homomorphism from the bounded measurable symbols into
`H →L[ℂ] H`, at the grade where `spectral_theoremB` is proved.

The approximation is used once, on symbols only. The right factor `g` is the pointwise
limit of `s_n := approxBounded Cg n`, simple and bounded by `Cg` itself. For each `n`,
`mulThroughB_all` gives `⟪x, T_f T_{s_n} y⟫ = ⟪x, T_{s_n f} y⟫`. `T_f` is moved into
the left slot as its adjoint, by the generic `ContinuousLinearMap.adjoint_inner_left`.
`offDiagOpB_tendsto_weak` then passes both sides to the limit, and limits in `ℂ` are
unique.

The order on the right is `g · f`, as in the all-sets twin
`ProjectionValuedMeasure.pvmBorelOp_mul`. It equals `f · g` because `ℂ` is
commutative (`offDiagOpB_comm`). -/
theorem offDiagOpB_mul (E : BorelPVM H) (f g : ℝ → ℂ) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg)
    (hmp : Measurable (fun t => g t * f t)) (hbp : ∀ t, ‖g t * f t‖ ≤ Cp) :
    (offDiagOpB E f hmf hbf).comp (offDiagOpB E g hmg hbg)
      = offDiagOpB E (fun t => g t * f t) hmp hbp := by
  have hCg : 0 ≤ Cg := le_trans (norm_nonneg (g 0)) (hbg 0)
  -- the simple approximants: `approxBounded`, bounded by `Cg` itself
  set sq : ℕ → SimpleFunc ℝ ℂ :=
    fun n => hmg.stronglyMeasurable.approxBounded Cg n with hsq
  have hs_meas : ∀ n, Measurable (⇑(sq n)) := fun n => (sq n).measurable
  have hs_bdd : ∀ n t, ‖(sq n) t‖ ≤ Cg := fun n t =>
    hmg.stronglyMeasurable.norm_approxBounded_le hCg n t
  have hs_lim : ∀ t, Filter.Tendsto (fun n => (sq n) t) Filter.atTop (nhds (g t)) :=
    fun t => hmg.stronglyMeasurable.tendsto_approxBounded_of_norm_le (hbg t)
  -- the products, bounded by `Cg * Cf`
  have hp_meas : ∀ n, Measurable (fun t => (sq n) t * f t) := fun n => (hs_meas n).mul hmf
  have hp_bdd : ∀ n t, ‖(sq n) t * f t‖ ≤ Cg * Cf := fun n t =>
    mul_boundB hCg (hs_bdd n) hbf t
  have hp_lim : ∀ t, Filter.Tendsto (fun n => (sq n) t * f t) Filter.atTop
      (nhds (g t * f t)) := fun t => (hs_lim t).mul tendsto_const_nhds
  have hbp2 : ∀ t, ‖g t * f t‖ ≤ Cg * Cf := mul_boundB hCg hbg hbf
  set Tf := offDiagOpB E f hmf hbf with hTf
  refine ContinuousLinearMap.ext (fun y => ?_)
  refine ext_inner_left ℂ (fun x => ?_)
  have hadj : ∀ v : H, @inner ℂ H _ x (Tf v)
      = @inner ℂ H _ ((ContinuousLinearMap.adjoint Tf) x) v :=
    fun v => (ContinuousLinearMap.adjoint_inner_left Tf v x).symm
  -- the `n`-th identity, from the simple-symbol case
  have key : ∀ n : ℕ,
      @inner ℂ H _ ((ContinuousLinearMap.adjoint Tf) x)
        ((offDiagOpB E (⇑(sq n)) (hs_meas n) (hs_bdd n)) y)
      = @inner ℂ H _ x
        ((offDiagOpB E (fun t => (sq n) t * f t) (hp_meas n) (hp_bdd n)) y) := by
    intro n
    rw [← hadj]
    have := mulThroughB_all E (sq n) f hmf hbf (hs_meas n) (hs_bdd n)
      (hp_meas n) (hp_bdd n)
    rw [← this]
    rfl
  -- both sides converge weakly
  have hL := offDiagOpB_tendsto_weak E hs_meas hs_bdd hmg hbg hs_lim
    ((ContinuousLinearMap.adjoint Tf) x) y
  have hR := offDiagOpB_tendsto_weak E hp_meas hp_bdd hmp hbp2 hp_lim x y
  simp only [key] at hL
  have hlimeq := tendsto_nhds_unique hL hR
  simp only [ContinuousLinearMap.coe_comp', Function.comp_apply]
  rw [offDiagOpB_congr E rfl hmp hbp hmp hbp2, hadj, hlimeq]

/-! ## Consequences of multiplicativity -/

/-- **The Borel calculus is commutative:** `T_f ∘ T_g = T_g ∘ T_f`. Both sides are
the operator of the product symbol. The caller supplies no witness for either product. -/
theorem offDiagOpB_comm (E : BorelPVM H) (f g : ℝ → ℂ) {Cf Cg : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg) :
    (offDiagOpB E f hmf hbf).comp (offDiagOpB E g hmg hbg)
      = (offDiagOpB E g hmg hbg).comp (offDiagOpB E f hmf hbf) := by
  have hCf : 0 ≤ Cf := (norm_nonneg _).trans (hbf 0)
  have hCg : 0 ≤ Cg := (norm_nonneg _).trans (hbg 0)
  rw [offDiagOpB_mul E f g hmf hbf hmg hbg (hmg.mul hmf) (mul_boundB hCg hbg hbf),
    offDiagOpB_mul E g f hmg hbg hmf hbf (hmf.mul hmg) (mul_boundB hCf hbf hbg)]
  exact offDiagOpB_congr E (funext fun t => mul_comm (g t) (f t)) _ _ _ _

/-- **The constant symbol `c` gives `c • 1`.** This is `offDiagOpB_one` scaled by
`offDiagOpB_const_smul`. -/
theorem offDiagOpB_const (E : BorelPVM H) (c : ℂ) {C : ℝ}
    (hm : Measurable fun _ : ℝ => c) (hb : ∀ _t : ℝ, ‖c‖ ≤ C) :
    offDiagOpB E (fun _ : ℝ => c) hm hb = c • (1 : H →L[ℂ] H) := by
  have hfun : (fun _ : ℝ => c) = fun _ : ℝ => c • (1 : ℂ) := funext fun _ => by simp
  rw [offDiagOpB_congr E hfun hm hb measurable_const (C₂ := ‖c‖) (fun _ => by simp),
    offDiagOpB_const_smul E c (fun _ => (1 : ℂ)) (C := 1) measurable_const
      (fun _ => by simp), offDiagOpB_one]

/-- **`T_f† T_f = T_{‖f‖²}`**, from the adjoint law and multiplicativity at
`(conj f, f)`, since `f · conj f = ‖f‖²`. This is the input to the isometry identity
`norm_offDiagOpB_apply_sq`. -/
theorem offDiagOpB_adjoint_comp_self (E : BorelPVM H) (f : ℝ → ℂ) {C Cp : ℝ}
    (hm : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C)
    (hmp : Measurable fun t => (((‖f t‖ ^ 2 : ℝ)) : ℂ))
    (hbp : ∀ t, ‖(((‖f t‖ ^ 2 : ℝ)) : ℂ)‖ ≤ Cp) :
    (ContinuousLinearMap.adjoint (offDiagOpB E f hm hb)).comp (offDiagOpB E f hm hb)
      = offDiagOpB E (fun t => (((‖f t‖ ^ 2 : ℝ)) : ℂ)) hmp hbp := by
  have hC : 0 ≤ C := (norm_nonneg _).trans (hb 0)
  rw [offDiagOpB_adjoint, offDiagOpB_mul E _ f _ _ hm hb
    (hm.mul (measurableB_conj_comp hm)) (mul_boundB hC hb (bddB_conj hb))]
  refine offDiagOpB_congr E (funext fun t => ?_) _ _ _ _
  rw [Complex.mul_conj, Complex.normSq_eq_norm_sq]

/-- **The isometry identity at Borel grade:** `‖(∫ f dE) x‖² = ∫ ‖f‖² dμ_x`.
The chain is `⟪Tx, Tx⟫ = ⟪x, T†T x⟫ = ∫ f · conj f dμ_x = ∫ ‖f‖² dμ_x`, using the adjoint
law, multiplicativity, and the diagonal layer. The sharp bound is an inequality. This is
the equality an unbounded calculus over `BorelPVM` needs to make truncations Cauchy.
Twin of `ProjectionValuedMeasure.norm_pvmBorelOp_apply_sq`. -/
theorem norm_offDiagOpB_apply_sq (E : BorelPVM H) (f : ℝ → ℂ)
    {C : ℝ} (hm : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) (x : H) :
    ‖offDiagOpB E f hm hb x‖ ^ 2 = ∫ t, ‖f t‖ ^ 2 ∂(scalarPVMMeasureB E x) := by
  have hC : 0 ≤ C := le_trans (norm_nonneg (f 0)) (hb 0)
  have hmc := measurableB_conj_comp hm
  have hbc := bddB_conj hb
  have hmp : Measurable (fun t => f t * (starRingEnd ℂ) (f t)) := hm.mul hmc
  have hbp : ∀ t, ‖f t * (starRingEnd ℂ) (f t)‖ ≤ C * C := mul_boundB hC hb hbc
  set T := offDiagOpB E f hm hb with hT
  have hadj : ContinuousLinearMap.adjoint T
      = offDiagOpB E (fun t => (starRingEnd ℂ) (f t)) hmc hbc :=
    offDiagOpB_adjoint E f hm hb
  have hmul := offDiagOpB_mul E (fun t => (starRingEnd ℂ) (f t)) f hmc hbc hm hb hmp hbp
  have hstep : @inner ℂ H _ (T x) (T x)
      = ∫ t, f t * (starRingEnd ℂ) (f t) ∂(scalarPVMMeasureB E x) := by
    rw [← ContinuousLinearMap.adjoint_inner_right T x (T x), hadj]
    have hcomp : (offDiagOpB E (fun t => (starRingEnd ℂ) (f t)) hmc hbc) (T x)
        = (offDiagOpB E (fun t => f t * (starRingEnd ℂ) (f t)) hmp hbp) x := by
      rw [← hmul]; rfl
    rw [hcomp, inner_offDiagOpB_self]
  have hmodulus : (fun t => f t * (starRingEnd ℂ) (f t))
      = fun t => ((‖f t‖ ^ 2 : ℝ) : ℂ) := by
    funext t
    rw [Complex.mul_conj]
    norm_cast
    rw [Complex.normSq_eq_norm_sq]
  rw [hmodulus] at hstep
  have hof : (∫ t, ((‖f t‖ ^ 2 : ℝ) : ℂ) ∂(scalarPVMMeasureB E x))
      = ((∫ t, ‖f t‖ ^ 2 ∂(scalarPVMMeasureB E x) : ℝ) : ℂ) := integral_ofReal
  rw [hof] at hstep
  have hlhs : @inner ℂ H _ (T x) (T x) = ((‖T x‖ ^ 2 : ℝ) : ℂ) := by
    rw [inner_self_eq_norm_sq_to_K]
    norm_cast
  rw [hlhs] at hstep
  exact_mod_cast hstep

section StrongBoundedConvergence

open Filter

/-- Pointwise convergence of uniformly bounded measurable symbols gives strong
convergence of their Borel spectral integrals: the outputs converge in norm for
each fixed state. The squared norm of the difference is a scalar integral;
dominated convergence applies with the bound `(2 * C) ^ 2` against the finite
scalar spectral measure of that state. This does not assert convergence in
operator norm, which pointwise symbol convergence does not imply.

This is the sequence form of the bounded-convergence step behind strong
continuity of the Borel-grade exponential group in Stone's theorem;
`BorelPVM.stoneOpB_strong_continuity` (`StonesTheorem.lean`) proves that
continuity with the same argument inline and does not call this lemma. -/
theorem offDiagOpB_tendsto_strong (E : BorelPVM H)
    {g : ℕ → ℝ → ℂ} {G : ℝ → ℂ} {C : ℝ}
    (hmeas : ∀ n, Measurable (g n)) (hbdd : ∀ n t, ‖g n t‖ ≤ C)
    (hmG : Measurable G) (hbG : ∀ t, ‖G t‖ ≤ C)
    (hlim : ∀ t, Tendsto (fun n => g n t) atTop (nhds (G t))) (x : H) :
    Tendsto (fun n => offDiagOpB E (g n) (hmeas n) (hbdd n) x)
      atTop (nhds (offDiagOpB E G hmG hbG x)) := by
  have hmd : ∀ n, Measurable (fun t => g n t - G t) :=
    fun n => (hmeas n).sub hmG
  have hbd : ∀ n t, ‖g n t - G t‖ ≤ 2 * C := by
    intro n t
    calc
      ‖g n t - G t‖ ≤ ‖g n t‖ + ‖G t‖ := norm_sub_le _ _
      _ ≤ C + C := add_le_add (hbdd n t) (hbG t)
      _ = 2 * C := by ring
  have hsq (n : ℕ) :
      ‖offDiagOpB E (g n) (hmeas n) (hbdd n) x - offDiagOpB E G hmG hbG x‖ ^ 2
        = ∫ t, ‖g n t - G t‖ ^ 2 ∂(scalarPVMMeasureB E x) := by
    have h := norm_offDiagOpB_apply_sq E (fun t => g n t - G t) (hmd n) (hbd n) x
    rw [offDiagOpB_sub E (g n) G (hmeas n) (hbdd n) hmG hbG (hmd n) (hbd n)] at h
    exact h
  have hi : Tendsto
      (fun n => ∫ t, ‖g n t - G t‖ ^ 2 ∂(scalarPVMMeasureB E x)) atTop
      (nhds (∫ _t, (0 : ℝ) ∂(scalarPVMMeasureB E x))) := by
    apply tendsto_integral_of_dominated_convergence (fun _ => (2 * C) ^ 2)
    · exact fun n => ((hmd n).norm.pow_const 2).aestronglyMeasurable
    · exact integrable_const _
    · refine fun n => Eventually.of_forall (fun t => ?_)
      rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
      exact pow_le_pow_left₀ (norm_nonneg _) (hbd n t) 2
    · refine Eventually.of_forall (fun t => ?_)
      simpa using (((hlim t).sub
        (tendsto_const_nhds : Tendsto (fun _n : ℕ => G t) atTop (nhds (G t)))).norm.pow 2)
  have hnormsq : Tendsto
      (fun n => ‖offDiagOpB E (g n) (hmeas n) (hbdd n) x -
        offDiagOpB E G hmG hbG x‖ ^ 2) atTop (nhds 0) := by
    simpa only [hsq, integral_zero] using hi
  apply tendsto_iff_dist_tendsto_zero.mpr
  have hnorm := (Real.continuous_sqrt.tendsto 0).comp hnormsq
  simpa only [Function.comp_def, Real.sqrt_sq_eq_abs, abs_norm, Real.sqrt_zero,
    dist_eq_norm] using hnorm

#check @offDiagOpB_tendsto_strong

/-- A nonconstant sequence of symbols on a nonzero complex state: the gain
`2⁻ⁿ` tends to zero, and so does the filtered state. -/
example (E : BorelPVM ℂ) :
    Tendsto
      (fun n : ℕ => offDiagOpB E (fun _ : ℝ => Complex.ofReal ((1 / 2 : ℝ) ^ n))
        measurable_const (C := 1) (fun _ => by
          change ‖Complex.ofReal ((1 / 2 : ℝ) ^ n)‖ ≤ 1
          rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (by positivity)]
          exact pow_le_one₀ (by norm_num) (by norm_num)) Complex.I)
      atTop (nhds 0) := by
  have hlim : ∀ t : ℝ, Tendsto (fun n : ℕ => Complex.ofReal ((1 / 2 : ℝ) ^ n)) atTop
      (nhds (0 : ℂ)) := fun _ => by
    simpa only [Function.comp_def, Complex.ofReal_zero] using
      (Complex.continuous_ofReal.tendsto 0).comp
      (tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num : (0 : ℝ) ≤ 1 / 2)
        (by norm_num : (1 / 2 : ℝ) < 1))
  simpa only [offDiagOpB_zero, ContinuousLinearMap.zero_apply] using
    offDiagOpB_tendsto_strong E (g := fun n _ => Complex.ofReal ((1 / 2 : ℝ) ^ n))
      (G := fun _ => 0) (fun _ => measurable_const)
      (C := 1) (fun n _ => by
        change ‖Complex.ofReal ((1 / 2 : ℝ) ^ n)‖ ≤ 1
        rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (by positivity)]
        exact pow_le_one₀ (by norm_num) (by norm_num))
      measurable_const (fun _ => by simp) hlim Complex.I

/-- A nonzero complex limit fixes the sign of the conclusion. -/
example (E : BorelPVM ℂ) :
    Tendsto (fun _n : ℕ => offDiagOpB E (fun _ : ℝ => (1 : ℂ))
      measurable_const (C := 1) (fun _ => by simp) Complex.I) atTop
      (nhds Complex.I) := by
  simpa only [offDiagOpB_one, ContinuousLinearMap.one_apply] using
    offDiagOpB_tendsto_strong E (g := fun _ _ => (1 : ℂ)) (G := fun _ => 1)
      (fun _ => measurable_const)
      (C := 1) (fun _ _ => by simp) measurable_const (fun _ => by simp)
      (fun _ => tendsto_const_nhds) Complex.I


end StrongBoundedConvergence

/-- **Consistency with the PVM's own intersection law:** the indicator product
computed through the calculus is `T_{1_S} ∘ T_{1_T} = E(S ∩ T)`. It is the `proj_inter`
field of `BorelPVM`, recovered through `offDiagOpB_mul` and `offDiagOpB_indicator`. -/
theorem offDiagOpB_indicator_mul (E : BorelPVM H) {S T : Set ℝ}
    (hS : MeasurableSet S) (hT : MeasurableSet T) :
    (offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t)
        (indicatorB_one_measurable hS) (indicatorB_one_bdd S)).comp
      (offDiagOpB E (fun t => T.indicator (fun _ => (1 : ℂ)) t)
        (indicatorB_one_measurable hT) (indicatorB_one_bdd T))
      = (E.proj (S ∩ T) (hS.inter hT)).toClm := by
  have hfun : (fun t => T.indicator (fun _ => (1 : ℂ)) t * S.indicator (fun _ => (1 : ℂ)) t)
      = fun t => (S ∩ T).indicator (fun _ => (1 : ℂ)) t := by
    funext t
    by_cases hs : t ∈ S <;> by_cases ht : t ∈ T <;> simp [Set.indicator, hs, ht]
  rw [offDiagOpB_mul E _ _ _ _ _ _
      ((indicatorB_one_measurable hT).mul (indicatorB_one_measurable hS))
      (Cp := 1) (fun t => by rw [congrFun hfun t]; exact indicatorB_one_bdd _ t),
    offDiagOpB_congr E hfun _ _ (indicatorB_one_measurable (hS.inter hT))
      (indicatorB_one_bdd _),
    offDiagOpB_indicator]

/-! ## Multiplicativity controls

The controls quantify over an arbitrary `E : BorelPVM ℂ` (or `BorelPVM H`), as the
symbol-linearity controls above do. `BorelPVM ℂ` is inhabited, for example by
`(ProjectionValuedMeasure.pointPVM 0).toBorelPVM` from `DyadicAveragedSampling.lean`,
a module this file does not import. So the refuted mutants below are refuted for an
existing `E`, not vacuously. -/

/-- **A genuinely complex symbol:** `T_i ∘ T_i = -1`. A conjugation slip anywhere in
the law, such as `conj g · f` or a conjugate-linear Riesz convention leaking through,
would give `T_{conj i · i} = T_1 = +1` instead. -/
example (E : BorelPVM ℂ) :
    (offDiagOpB E (fun _ : ℝ => Complex.I) measurable_const
        (C := 1) (fun _ => by simp)).comp
      (offDiagOpB E (fun _ : ℝ => Complex.I) measurable_const
        (C := 1) (fun _ => by simp)) = -1 := by
  rw [offDiagOpB_mul E _ _ _ _ _ _ measurable_const (Cp := 1) (fun _ => by simp),
    offDiagOpB_congr E (funext fun _ => Complex.I_mul_I) measurable_const
      (fun _ => by simp) measurable_const (C₂ := 1) (fun _ => by simp),
    offDiagOpB_const, neg_one_smul]

/-- **Mutant (conjugated factor) is FALSE:** `T_f ∘ T_g = T_{conj g · f}` is refuted
at `f = g = i`. -/
example (E : BorelPVM ℂ) :
    ¬ ((offDiagOpB E (fun _ : ℝ => Complex.I) measurable_const
        (C := 1) (fun _ => by simp)).comp
      (offDiagOpB E (fun _ : ℝ => Complex.I) measurable_const
        (C := 1) (fun _ => by simp))
      = offDiagOpB E (fun _ : ℝ => (starRingEnd ℂ) Complex.I * Complex.I)
          measurable_const (C := 1) (fun _ => by simp)) := by
  intro h
  rw [offDiagOpB_mul E _ _ _ _ _ _ measurable_const (Cp := 1) (fun _ => by simp),
    offDiagOpB_const, offDiagOpB_const] at h
  have h1 := congrArg (fun T : ℂ →L[ℂ] ℂ => T 1) h
  simp [Complex.conj_I, Complex.I_mul_I] at h1
  norm_num at h1

/-- **Mutant (dropped factor) is FALSE:** `T_f ∘ T_g = T_f` is refuted at
`f = 1, g = 0`. -/
example (E : BorelPVM ℂ) :
    ¬ ((offDiagOpB E (fun _ : ℝ => (1 : ℂ)) measurable_const
        (C := 1) (fun _ => by simp)).comp
      (offDiagOpB E (fun _ : ℝ => (0 : ℂ)) measurable_const
        (C := 0) (fun _ => by simp))
      = offDiagOpB E (fun _ : ℝ => (1 : ℂ)) measurable_const
          (C := 1) (fun _ => by simp)) := by
  intro h
  rw [offDiagOpB_zero, offDiagOpB_one, ContinuousLinearMap.comp_zero] at h
  have h1 := congrArg (fun T : ℂ →L[ℂ] ℂ => T 1) h
  simp at h1

/-- **Mutant (sum for product) is FALSE:** `T_1 ∘ T_1 = T_{1+1}` is refuted. -/
example (E : BorelPVM ℂ) :
    ¬ ((offDiagOpB E (fun _ : ℝ => (1 : ℂ)) measurable_const
        (C := 1) (fun _ => by simp)).comp
      (offDiagOpB E (fun _ : ℝ => (1 : ℂ)) measurable_const
        (C := 1) (fun _ => by simp))
      = offDiagOpB E (fun _ : ℝ => (1 : ℂ) + 1) measurable_const
          (C := 2) (fun _ => by norm_num)) := by
  intro h
  rw [offDiagOpB_mul E _ _ _ _ _ _ measurable_const (Cp := 1) (fun _ => by simp),
    offDiagOpB_const, offDiagOpB_const] at h
  have h1 := congrArg (fun T : ℂ →L[ℂ] ℂ => T 1) h
  norm_num at h1

/-- **Zero output bound with cancellation, arbitrary `H`:** `E(S) E(Sᶜ) = 0` computed
through the law with `Cp = 0`, although `Cf = Cg = 1`. The law does not tie `Cp` to
`Cf · Cg`. -/
example (E : BorelPVM H) {S : Set ℝ} (hS : MeasurableSet S) :
    (offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t)
        (indicatorB_one_measurable hS) (indicatorB_one_bdd S)).comp
      (offDiagOpB E (fun t => Sᶜ.indicator (fun _ => (1 : ℂ)) t)
        (indicatorB_one_measurable hS.compl) (indicatorB_one_bdd Sᶜ)) = 0 := by
  have hfun : (fun t => Sᶜ.indicator (fun _ => (1 : ℂ)) t * S.indicator (fun _ => (1 : ℂ)) t)
      = fun _ => (0 : ℂ) := by
    funext t
    by_cases hs : t ∈ S <;> simp [Set.indicator, hs]
  rw [offDiagOpB_mul E _ _ _ _ _ _
      ((indicatorB_one_measurable hS.compl).mul (indicatorB_one_measurable hS))
      (Cp := 0) (fun t => by rw [congrFun hfun t]; simp),
    offDiagOpB_congr E hfun _ _ measurable_const (C₂ := 0) (fun _ => by simp),
    offDiagOpB_zero]

/-- **The zero-dimensional Hilbert space is admitted:** the law needs no
`Nontrivial H`. -/
example (E : BorelPVM (⊥ : Submodule ℂ ℂ)) (f g : ℝ → ℂ) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg)
    (hmp : Measurable (fun t => g t * f t)) (hbp : ∀ t, ‖g t * f t‖ ≤ Cp) :
    (offDiagOpB E f hmf hbf).comp (offDiagOpB E g hmg hbg)
      = offDiagOpB E (fun t => g t * f t) hmp hbp :=
  offDiagOpB_mul E f g hmf hbf hmg hbg hmp hbp

/-- **The order mutant is NOT a failing mutant.** `T_f ∘ T_g = T_{f·g}` is also true
(`ℂ` is commutative), so composition order cannot detect a mis-stated law. The
complex-symbol control above can: a law with `conj g · f` fails it (verified s911 by
planting that mutant). The dropped-factor example only shows the mutant statement is
false; its proof never uses `offDiagOpB_mul`, so it is not a control on the law. -/
example (E : BorelPVM H) (f g : ℝ → ℂ) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg)
    (hmp : Measurable (fun t => f t * g t)) (hbp : ∀ t, ‖f t * g t‖ ≤ Cp) :
    (offDiagOpB E f hmf hbf).comp (offDiagOpB E g hmg hbg)
      = offDiagOpB E (fun t => f t * g t) hmp hbp := by
  rw [offDiagOpB_mul E f g hmf hbf hmg hbg (hmg.mul hmf)
      (fun t => by rw [mul_comm]; exact hbp t)]
  exact offDiagOpB_congr E (funext fun t => mul_comm (g t) (f t)) _ _ _ _

/-- **Non-vacuity of the law's hypotheses** for an arbitrary `BorelPVM`: they
instantiate at `f = 1`, `g = 1_S`. This checks inhabitation only — at these symbols
the conclusion also follows from `offDiagOpB_one` without the law. (s911 verification
probed a non-simple instance separately: at a Dirac `BorelPVM` both sides equal
`(g a * f a) • 1` for arbitrary bounded measurable `f`, `g`.) -/
example (E : BorelPVM H) {S : Set ℝ} (hS : MeasurableSet S) :
    (offDiagOpB E (fun _ => (1 : ℂ)) measurable_const
        (fun _ => by simp : ∀ _ : ℝ, ‖(1 : ℂ)‖ ≤ 1)).comp
        (offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t)
          (indicatorB_one_measurable hS) (indicatorB_one_bdd S))
      = offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t * 1)
          ((indicatorB_one_measurable hS).mul measurable_const)
          (C := 1) (fun t => by simpa using indicatorB_one_bdd S t) :=
  offDiagOpB_mul E _ _ _ _ _ _ _ _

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

#check @offDiagIntegralB_self
#check @inner_offDiagOpB_self
#check @integral_scalarPVMMeasureB_tendsto_of_dominated
#check @offDiagIntegralB_tendsto_of_dominated
#check @offDiagOpB_tendsto_weak
#check @offDiagOpB_congr
#check @proj_idemB
#check @proj_mul_complB
#check @proj_compl_mulB
#check @offDiagOpB_proj_sandwich
#check @offDiagOpB_proj_right_of
#check @offDiagOpB_proj_left_of
#check @offDiagOpB_commutes_proj
#check @offDiagOpB_mul_const_indicator
#check @MulThroughB
#check @mulThroughB_all
#check @offDiagOpB_mul
#check @offDiagOpB_comm
#check @offDiagOpB_const
#check @offDiagOpB_adjoint_comp_self
#check @norm_offDiagOpB_apply_sq
#check @offDiagOpB_indicator_mul

/-! # The two bounded Borel-grade calculi are one operator (s913)

This file's `offDiagOpB` (Riesz, measurable bounded symbols) and
`BoundedBorelIntegration.lean`'s `integralBoundedB` (strong limit of `stepApprox`
sampling sums, uniformly continuous bounded symbols) were two spellings of the bounded
`∫ f dE` at the same grade, never identified. `integralBoundedB` is the one
`SpectralUniqueness` and `WickRotation` consume. On their common class they agree: the
diagonal reads of `integralBoundedB` are the Borel diagonal integrals, and polarisation
plus the uniqueness theorem `eq_offDiagOpB_of_inner` does the rest. So the
multiplicativity, adjoint law, sharp bound and isometry proved above transfer to the
operator those consumers use. The route uses the live `stepApprox` only through
`inner_integralBoundedB_eq_lim`, never the retired `weighted_stepFun_L2_convergence` or
`integralBounded_indicatorBdd_tendsto` routes. -/

/-- Polarisation: a bounded operator whose diagonal reads are the Borel diagonal
integrals of `f` has the Borel off-diagonal integrals of `f` as its matrix elements. -/
theorem inner_eq_offDiagIntegralB_of_diag (E : BorelPVM H) (f : ℝ → ℂ) (A : H →L[ℂ] H)
    (hdiag : ∀ v, @inner ℂ H _ v (A v) = ∫ t, f t ∂(scalarPVMMeasureB E v)) (x y : H) :
    @inner ℂ H _ x (A y) = offDiagIntegralB E f x y := by
  simp only [offDiagIntegralB, ← hdiag, map_add, map_sub, map_smul, inner_add_left,
    inner_add_right, inner_sub_left, inner_sub_right, inner_smul_left, inner_smul_right,
    Complex.conj_I]
  ring_nf
  rw [Complex.I_sq]
  ring

/-- The diagonal read of the `stepApprox` calculus is the Borel diagonal integral. -/
theorem inner_integralBoundedB_self (E : BorelPVM H) (f : ℝ → ℂ) (C : ℝ)
    (hC : 0 ≤ C) (hf : ∀ t, ‖f t‖ ≤ C) (huc : UniformContinuous f) (x : H) :
    @inner ℂ H _ x (integralBoundedB E f C hC hf huc x)
      = ∫ t, f t ∂(scalarPVMMeasureB E x) :=
  tendsto_nhds_unique (inner_integralBoundedB_eq_lim E f C hC hf huc x x)
    (tendsto_pvmSumB_self_integral E f C hC hf huc x)

/-- **The two Borel-grade bounded calculi are one operator** on their common class
(uniformly continuous bounded symbols). -/
theorem integralBoundedB_eq_offDiagOpB (E : BorelPVM H) (f : ℝ → ℂ) (C : ℝ)
    (hC : 0 ≤ C) (hf : ∀ t, ‖f t‖ ≤ C) (huc : UniformContinuous f) :
    integralBoundedB E f C hC hf huc = offDiagOpB E f huc.continuous.measurable hf :=
  eq_offDiagOpB_of_inner E f _ hf _
    (inner_eq_offDiagIntegralB_of_diag E f _ (inner_integralBoundedB_self E f C hC hf huc))

#check @integralBoundedB_eq_offDiagOpB

/-! ### The approximants, not only the limit

`integralBoundedB_eq_offDiagOpB` identifies the strong LIMIT of the sampling operators
`BorelPVM.stepApprox E f n` with `offDiagOpB`. The approximants themselves are live objects
too — `SpectralUniqueness.lean` consumes `stepApprox` directly at some thirty sites — and
each IS the Borel calculus at the step symbol. The all-sets grade had this
(`pvmBorelOp_stepSymbol`, `SpectralMeasure.lean`); the Borel grade did not, and a general
`BorelPVM` has no all-sets parent to transfer it from (the s913 identification sweep,
finding STEPB-01). The symbol helpers `simpleSymbol` / `stepSymbol` are reused from the
all-sets file, so no new symbol spelling is introduced. -/

open ProjectionValuedMeasure (simpleSymbol simpleSymbol_measurable simpleSymbol_norm_le
  stepSymbol) in
/-- The Borel calculus of a simple symbol `∑ c_i 1_{S_i}` is `∑ c_i E(S_i)`. -/
theorem offDiagOpB_simpleSymbol {ι : Type*} [DecidableEq ι] (E : BorelPVM H)
    (s : Finset ι) (c : ι → ℂ) (S : ι → Set ℝ) (hS : ∀ i, MeasurableSet (S i)) :
    offDiagOpB E (simpleSymbol s c S) (simpleSymbol_measurable s c S hS)
        (simpleSymbol_norm_le s c S)
      = ∑ i ∈ s, c i • (E.proj (S i) (hS i)).toClm := by
  classical
  induction s using Finset.induction with
  | empty =>
      simp only [Finset.sum_empty]
      have hz : simpleSymbol (∅ : Finset ι) c S = fun _ => (0 : ℂ) := by
        funext t; simp [simpleSymbol]
      rw [offDiagOpB_congr E hz _ _ measurable_const
        (fun t => by simp : ∀ t : ℝ, ‖(0 : ℂ)‖ ≤ (0 : ℝ))]
      exact offDiagOpB_zero E _ _
  | insert a s ha ih =>
      have hmI : Measurable (fun t => (S a).indicator (fun _ => (1 : ℂ)) t) :=
        measurable_const.indicator (hS a)
      have hbI : ∀ t, ‖(S a).indicator (fun _ => (1 : ℂ)) t‖ ≤ 1 := indicatorB_one_bdd (S a)
      have hm1 : Measurable (fun t => c a • (S a).indicator (fun _ => (1 : ℂ)) t) :=
        hmI.const_smul (c a)
      have hb1 : ∀ t : ℝ, ‖c a • (S a).indicator (fun _ => (1 : ℂ)) t‖ ≤ ‖c a‖ := fun t => by
        rw [norm_smul]
        simpa using mul_le_mul_of_nonneg_left (hbI t) (norm_nonneg (c a))
      have hms : Measurable (fun t => c a • (S a).indicator (fun _ => (1 : ℂ)) t
          + simpleSymbol s c S t) := hm1.add (simpleSymbol_measurable s c S hS)
      have hbs : ∀ t : ℝ, ‖c a • (S a).indicator (fun _ => (1 : ℂ)) t + simpleSymbol s c S t‖
          ≤ ‖c a‖ + ∑ i ∈ s, ‖c i‖ := fun t =>
        (norm_add_le _ _).trans (add_le_add (hb1 t) (simpleSymbol_norm_le s c S t))
      have hsplit : simpleSymbol (insert a s) c S
          = fun t => c a • (S a).indicator (fun _ => (1 : ℂ)) t + simpleSymbol s c S t := by
        funext t; simp [simpleSymbol, Finset.sum_insert ha]
      rw [offDiagOpB_congr E hsplit _ _ hms hbs,
        offDiagOpB_add E _ _ hm1 hb1 (simpleSymbol_measurable s c S hS)
          (simpleSymbol_norm_le s c S),
        offDiagOpB_const_smul E (c a) _ hmI hbI, offDiagOpB_indicator E (hS a), ih,
        Finset.sum_insert ha]

open ProjectionValuedMeasure (simpleSymbol simpleSymbol_measurable simpleSymbol_norm_le
  stepSymbol) in
/-- **The Borel-grade sampling operator is the Borel calculus at the step symbol**: the
Borel twin of the all-sets `pvmBorelOp_stepSymbol`. -/
theorem stepApprox_eq_offDiagOpB (E : BorelPVM H) (f : ℝ → ℂ) (n : ℕ) :
    stepApprox E f n
      = offDiagOpB E (stepSymbol f n)
          (simpleSymbol_measurable _ _ _ (fun _ => measurableSet_Ico))
          (simpleSymbol_norm_le _ _ _) := by
  unfold stepSymbol
  rw [offDiagOpB_simpleSymbol]
  rfl

end BorelPVM

end PhysProof

assert_no_sorry PhysProof.BorelPVM.offDiagOpB_simpleSymbol
assert_no_sorry PhysProof.BorelPVM.stepApprox_eq_offDiagOpB
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_simpleSymbol
assert_pure_kernel PhysProof.BorelPVM.stepApprox_eq_offDiagOpB
assert_no_sorry PhysProof.BorelPVM.inner_eq_offDiagIntegralB_of_diag
assert_no_sorry PhysProof.BorelPVM.inner_integralBoundedB_self
assert_no_sorry PhysProof.BorelPVM.integralBoundedB_eq_offDiagOpB
assert_pure_kernel PhysProof.BorelPVM.inner_eq_offDiagIntegralB_of_diag
assert_pure_kernel PhysProof.BorelPVM.inner_integralBoundedB_self
assert_pure_kernel PhysProof.BorelPVM.integralBoundedB_eq_offDiagOpB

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

-- Multiplicativity at Borel grade: the headline law, every public step of the chain
-- that proves it, and its corollaries. All sorry-free and pure kernel.
assert_no_sorry PhysProof.BorelPVM.offDiagIntegralB_self
assert_no_sorry PhysProof.BorelPVM.inner_offDiagOpB_self
assert_no_sorry PhysProof.BorelPVM.integral_scalarPVMMeasureB_tendsto_of_dominated
assert_no_sorry PhysProof.BorelPVM.offDiagIntegralB_tendsto_of_dominated
assert_no_sorry PhysProof.BorelPVM.offDiagOpB_tendsto_weak
assert_no_sorry PhysProof.BorelPVM.offDiagOpB_congr
assert_no_sorry PhysProof.BorelPVM.proj_idemB
assert_no_sorry PhysProof.BorelPVM.proj_mul_complB
assert_no_sorry PhysProof.BorelPVM.proj_compl_mulB
assert_no_sorry PhysProof.BorelPVM.offDiagOpB_proj_sandwich
assert_no_sorry PhysProof.BorelPVM.offDiagOpB_proj_right_of
assert_no_sorry PhysProof.BorelPVM.offDiagOpB_proj_left_of
assert_no_sorry PhysProof.BorelPVM.offDiagOpB_commutes_proj
assert_no_sorry PhysProof.BorelPVM.offDiagOpB_mul_const_indicator
assert_no_sorry PhysProof.BorelPVM.MulThroughB
assert_no_sorry PhysProof.BorelPVM.mulThroughB_all
assert_no_sorry PhysProof.BorelPVM.offDiagOpB_mul
assert_no_sorry PhysProof.BorelPVM.offDiagOpB_comm
assert_no_sorry PhysProof.BorelPVM.offDiagOpB_const
assert_no_sorry PhysProof.BorelPVM.offDiagOpB_adjoint_comp_self
assert_no_sorry PhysProof.BorelPVM.norm_offDiagOpB_apply_sq
assert_no_sorry PhysProof.BorelPVM.offDiagOpB_tendsto_strong
assert_no_sorry PhysProof.BorelPVM.offDiagOpB_indicator_mul

assert_pure_kernel PhysProof.BorelPVM.offDiagIntegralB_self
assert_pure_kernel PhysProof.BorelPVM.inner_offDiagOpB_self
assert_pure_kernel PhysProof.BorelPVM.integral_scalarPVMMeasureB_tendsto_of_dominated
assert_pure_kernel PhysProof.BorelPVM.offDiagIntegralB_tendsto_of_dominated
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_tendsto_weak
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_congr
assert_pure_kernel PhysProof.BorelPVM.proj_idemB
assert_pure_kernel PhysProof.BorelPVM.proj_mul_complB
assert_pure_kernel PhysProof.BorelPVM.proj_compl_mulB
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_proj_sandwich
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_proj_right_of
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_proj_left_of
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_commutes_proj
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_mul_const_indicator
assert_pure_kernel PhysProof.BorelPVM.MulThroughB
assert_pure_kernel PhysProof.BorelPVM.mulThroughB_all
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_mul
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_comm
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_const
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_adjoint_comp_self
assert_pure_kernel PhysProof.BorelPVM.norm_offDiagOpB_apply_sq
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_tendsto_strong
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_indicator_mul

/- @dashboard
id: borel_grade_calculus
label: Bounded Borel spectral calculus
phase: 1
difficulty: hard
blocks:
blockedBy: borel_pvm
desc: Constructs the bounded operator for a measurable symbol on a Borel PVM, with the sharp norm bound, adjoint law, complex symbol linearity and multiplicativity, so the bounded Borel calculus is a unital *-homomorphism at this grade.
relevance: The operator norm is at most any uniform symbol bound. Addition, scaling, subtraction and products of symbols (offDiagOpB_mul, s911) are all respected by the existing operator construction with independent valid bounds, at the grade where spectral_theoremB is proved. Uniformly bounded pointwise symbol convergence gives norm convergence of the output for each fixed state (offDiagOpB_tendsto_strong).
-/

/- PLAIN
A spectral filter assigns a gain to each energy channel. A uniform gain limit
bounds the whole operator, and combining gains before applying the filter
agrees with combining the resulting outputs for the same spectral measure.
Filtering by one gain and then another agrees with filtering once by the product
of the two gains.
If the gains stay uniformly bounded and settle at every energy, the filtered
output settles in norm for each fixed input state.
confidence: 92
-/
