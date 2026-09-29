import PhysProof.Analysis.UnboundedOperator.StonesTheorem
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

/-!
# The Borel-grade Stone group `t ↦ ∫ e^{itλ} dE` (s913, unit "group")

For an arbitrary Borel PVM `E : BorelPVM H` this file builds the strongly continuous
one-parameter unitary group `U_E(t) = ∫ e^{itλ} dE(λ)` through the Borel-grade bounded
calculus `offDiagOpB`, and proves the symbol-level norm identity that the generator
identification (the next unit) consumes.

* **(a)** `norm_offDiagOpB_sub_unbOpB_sq`: for `f` measurable, `x ∈ D_f`, `g` bounded
  measurable, `‖T_g x − T_f x‖² = ∫ ‖g − f‖² dμ_x`.
* **(b)** `stoneOpB E t := offDiagOpB E (expFun t) …`, with `stoneOpB_zero`, `stoneOpB_comp`,
  `stoneOpB_adjoint`, inner-preservation and surjectivity; packaged as `stoneUnitaryB`.
* **(c)** the group laws are `stoneOpB_zero` and `stoneOpB_comp`.
* **(d)** `stoneOpB_strong_continuity`: dominated convergence (dominator `4`) in
  `norm_stoneOpB_sub_sq`, then a square root.
* **(e)** `stoneGroupB E : StronglyContUnitaryGroup H` with the identification lemmas
  `stoneGroupB_U_toClm_eq_offDiagOpB` / `…'`.

Everything is pure kernel (`[propext, Classical.choice, Quot.sound]`); see the
`#print axioms` lines at the end. The all-sets template is `spectralUnitaryGroup` in
`StonesTheorem.lean` (over a legacy `SpectralMeasure`); this port takes a `BorelPVM`.
Charter Layer 1 (in-house spectral theory).
-/

open MeasureTheory Filter

namespace PhysProof
namespace BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

open ProjectionValuedMeasure (symTrunc symTrunc_measurable symTrunc_norm_le symTrunc_tendsto
  norm_symTrunc_le)

/-! ## (a) The symbol-level norm identity -/

/-- `‖a − b‖² ≤ 2‖a‖² + 2‖b‖²` in any normed group. -/
theorem norm_sub_sq_le_two_mul {V : Type*} [NormedAddCommGroup V] (a b : V) :
    ‖a - b‖ ^ 2 ≤ 2 * ‖a‖ ^ 2 + 2 * ‖b‖ ^ 2 := by
  have h1 : ‖a - b‖ ≤ ‖a‖ + ‖b‖ := norm_sub_le a b
  have h0 : 0 ≤ ‖a - b‖ := norm_nonneg _
  nlinarith [sq_nonneg (‖a‖ - ‖b‖), norm_nonneg a, norm_nonneg b]

/-- **The symbol-level norm identity.** For a measurable `f`, a state `x ∈ D_f`, and a
bounded measurable `g`, the distance between the bounded calculus at `g` and the
unbounded calculus at `f` is the `L²(μ_x)` distance of the symbols:
`‖T_g x − T_f x‖² = ∫ ‖g − f‖² dμ_x`.

Proof: `T_g x − T_{f_n} x = T_{g − f_n} x` where `f_n = symTrunc f n`, whose norm² is
`∫ ‖g − f_n‖² dμ_x` (`norm_offDiagOpB_apply_sq`); let `n → ∞` with `tendsto_unbOpB` on
the left and dominated convergence on the right, with dominator `2C² + 2‖f‖²`
(integrable because `x ∈ D_f` and `‖g‖ ≤ C`). -/
theorem norm_offDiagOpB_sub_unbOpB_sq (E : BorelPVM H) (f g : ℝ → ℂ)
    (hf : Measurable f) {C : ℝ} (hg : Measurable g) (hgb : ∀ t, ‖g t‖ ≤ C)
    {x : H} (hx : x ∈ unbDomainB E f) :
    ‖offDiagOpB E g hg hgb x - unbOpB E f hf x‖ ^ 2
      = ∫ t, ‖g t - f t‖ ^ 2 ∂(scalarPVMMeasureB E x) := by
  -- the left-hand limit
  have hL : Tendsto (fun n : ℕ => ‖offDiagOpB E g hg hgb x
      - (offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n)) x‖ ^ 2)
      atTop (nhds (‖offDiagOpB E g hg hgb x - unbOpB E f hf x‖ ^ 2)) :=
    (tendsto_const_nhds.sub (tendsto_unbOpB E f hf hx)).norm.pow 2
  refine tendsto_nhds_unique hL ?_
  -- each term is the isometry identity at `g − f_n`
  have hterm : ∀ n : ℕ, ‖offDiagOpB E g hg hgb x
      - (offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n)) x‖ ^ 2
      = ∫ t, ‖g t - symTrunc f n t‖ ^ 2 ∂(scalarPVMMeasureB E x) := by
    intro n
    have hms : Measurable fun t => g t - symTrunc f n t := hg.sub (symTrunc_measurable hf n)
    have hbs : ∀ t, ‖g t - symTrunc f n t‖ ≤ C + n := fun t =>
      (norm_sub_le _ _).trans (add_le_add (hgb t) (symTrunc_norm_le f n t))
    rw [← ContinuousLinearMap.sub_apply,
      ← offDiagOpB_sub E g (symTrunc f n) hg hgb (symTrunc_measurable hf n)
        (symTrunc_norm_le f n) hms hbs,
      norm_offDiagOpB_apply_sq]
  simp only [hterm]
  -- dominated convergence on the right
  have hsq : Integrable (fun t => ‖f t‖ ^ 2) (scalarPVMMeasureB E x) := hx
  have hdom : Integrable (fun t => 2 * C ^ 2 + 2 * ‖f t‖ ^ 2) (scalarPVMMeasureB E x) :=
    (integrable_const (2 * C ^ 2)).add (hsq.const_mul 2)
  refine tendsto_integral_of_dominated_convergence (fun t => 2 * C ^ 2 + 2 * ‖f t‖ ^ 2)
    (fun n => ((hg.sub (symTrunc_measurable hf n)).norm.pow_const 2).aestronglyMeasurable)
    hdom (fun n => Eventually.of_forall fun t => ?_)
    (Eventually.of_forall fun t => ?_)
  · rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
    have h1 := norm_sub_sq_le_two_mul (g t) (symTrunc f n t)
    have h2 : ‖g t‖ ^ 2 ≤ C ^ 2 := pow_le_pow_left₀ (norm_nonneg _) (hgb t) 2
    have h3 : ‖symTrunc f n t‖ ^ 2 ≤ ‖f t‖ ^ 2 :=
      pow_le_pow_left₀ (norm_nonneg _) (norm_symTrunc_le f n t) 2
    linarith
  · exact (tendsto_const_nhds.sub (symTrunc_tendsto f t)).norm.pow 2

/-! ## Symbol facts about `expFun` -/

/-- `|e^{itλ}| = 1`. -/
theorem expFun_norm_one (t s : ℝ) : ‖expFun t s‖ = 1 := by
  simp only [expFun, Complex.norm_exp]
  rw [Complex.mul_re, Complex.mul_re, Complex.I_re, Complex.I_im,
      Complex.ofReal_re, Complex.ofReal_im, Complex.ofReal_re, Complex.ofReal_im]
  simp

/-- The concrete bound `1` for the symbol `e^{itλ}` (the tree's `expFun_bdd` is existential). -/
theorem expFun_bdd_one (t : ℝ) : ∀ s, ‖expFun t s‖ ≤ 1 := fun s => (expFun_norm_one t s).le

/-- Pointwise product of the symbols, in the argument order `offDiagOpB_mul` produces. -/
theorem expFun_mul_apply (s t u : ℝ) : expFun t u * expFun s u = expFun (s + t) u := by
  have h := congrFun (expFun_mul t s) u
  simp only [Pi.mul_apply] at h
  rw [h, add_comm]

/-- Continuity of `t ↦ e^{itλ}` in the group parameter, at fixed `λ`. -/
theorem tendsto_expFun_param (u s : ℝ) :
    Tendsto (fun t : ℝ => expFun t u) (nhds s) (nhds (expFun s u)) := by
  have hc : Continuous fun t : ℝ => expFun t u := by
    unfold expFun
    exact Complex.continuous_exp.comp
      ((continuous_const.mul Complex.continuous_ofReal).mul continuous_const)
  exact hc.tendsto s

/-! ## (b) The operator `U_E(t) = ∫ e^{itλ} dE`, its algebra, and the unitary -/

/-- `U_E(t) := ∫ e^{itλ} dE(λ)` through the Borel-grade bounded calculus. -/
noncomputable def stoneOpB (E : BorelPVM H) (t : ℝ) : H →L[ℂ] H :=
  offDiagOpB E (expFun t) (expFun_measurable t) (expFun_bdd_one t)

theorem stoneOpB_def (E : BorelPVM H) (t : ℝ) :
    stoneOpB E t = offDiagOpB E (expFun t) (expFun_measurable t) (expFun_bdd_one t) := rfl

/-- `U_E(t)` is `offDiagOpB` of `e^{itλ}` for any measurability/bound witnesses. -/
theorem stoneOpB_eq_offDiagOpB (E : BorelPVM H) (t : ℝ) {C : ℝ}
    (hm : Measurable (expFun t)) (hb : ∀ s, ‖expFun t s‖ ≤ C) :
    stoneOpB E t = offDiagOpB E (expFun t) hm hb :=
  offDiagOpB_bound_irrel E (expFun t) (expFun_measurable t) hm (expFun_bdd_one t) hb

/-- `U_E(0) = 1`, from `e^{i0λ} = 1` and `∫ 1 dE = 1`. -/
theorem stoneOpB_zero (E : BorelPVM H) : stoneOpB E 0 = 1 := by
  rw [stoneOpB, offDiagOpB_congr E expFun_zero (expFun_measurable 0) (expFun_bdd_one 0)
    measurable_const (C₂ := 1) (fun _ => by simp), offDiagOpB_one]

/-- The group law at the operator level: `U_E(s) ∘ U_E(t) = U_E(s + t)`, from
multiplicativity `T_f ∘ T_g = T_{g·f}` and `e^{itλ} e^{isλ} = e^{i(s+t)λ}`. -/
theorem stoneOpB_comp (E : BorelPVM H) (s t : ℝ) :
    (stoneOpB E s).comp (stoneOpB E t) = stoneOpB E (s + t) := by
  have hmp : Measurable fun u => expFun t u * expFun s u :=
    (expFun_measurable t).mul (expFun_measurable s)
  have hbp : ∀ u, ‖expFun t u * expFun s u‖ ≤ 1 := fun u => by
    rw [norm_mul, expFun_norm_one, expFun_norm_one, mul_one]
  rw [stoneOpB, stoneOpB, offDiagOpB_mul E (expFun s) (expFun t) (expFun_measurable s)
    (expFun_bdd_one s) (expFun_measurable t) (expFun_bdd_one t) hmp hbp, stoneOpB]
  exact offDiagOpB_congr E (funext fun u => expFun_mul_apply s t u) _ _ _ _

/-- The adjoint is the operator at `−t`: `U_E(t)† = U_E(−t)`, from the adjoint law
`T_f† = T_{conj f}` and `conj e^{itλ} = e^{−itλ}`. -/
theorem stoneOpB_adjoint (E : BorelPVM H) (t : ℝ) :
    ContinuousLinearMap.adjoint (stoneOpB E t) = stoneOpB E (-t) := by
  rw [stoneOpB, offDiagOpB_adjoint, stoneOpB]
  exact offDiagOpB_congr E (funext fun u => congrFun (expFun_conj t) u) _ _ _ _

/-- `U_E(t)` preserves inner products: `⟪U x, U y⟫ = ⟪x, U† U y⟫ = ⟪x, U(−t)U(t) y⟫ = ⟪x, y⟫`. -/
theorem stoneOpB_inner_preserving (E : BorelPVM H) (t : ℝ) (x y : H) :
    @inner ℂ H _ (stoneOpB E t x) (stoneOpB E t y) = @inner ℂ H _ x y := by
  rw [← ContinuousLinearMap.adjoint_inner_right, stoneOpB_adjoint]
  change @inner ℂ H _ x (((stoneOpB E (-t)).comp (stoneOpB E t)) y) = _
  rw [stoneOpB_comp, neg_add_cancel, stoneOpB_zero, ContinuousLinearMap.one_apply]

/-- `U_E(t)` is surjective: `y = U_E(t) (U_E(−t) y)`. -/
theorem stoneOpB_surjective (E : BorelPVM H) (t : ℝ) : Function.Surjective (stoneOpB E t) := by
  intro y
  refine ⟨stoneOpB E (-t) y, ?_⟩
  change ((stoneOpB E t).comp (stoneOpB E (-t))) y = y
  rw [stoneOpB_comp, add_neg_cancel, stoneOpB_zero, ContinuousLinearMap.one_apply]

/-- `U_E(t)` packaged as a `UnitaryOp`. -/
noncomputable def stoneUnitaryB (E : BorelPVM H) (t : ℝ) : UnitaryOp H where
  toClm := stoneOpB E t
  inner_preserving := stoneOpB_inner_preserving E t
  surjective := stoneOpB_surjective E t

theorem stoneUnitaryB_toClm (E : BorelPVM H) (t : ℝ) :
    (stoneUnitaryB E t).toClm = stoneOpB E t := rfl

/-! ## (d) Strong continuity -/

/-- `‖U_E(t)x − U_E(s)x‖² = ∫ ‖e^{itλ} − e^{isλ}‖² dμ_x`. -/
theorem norm_stoneOpB_sub_sq (E : BorelPVM H) (s t : ℝ) (x : H) :
    ‖stoneOpB E t x - stoneOpB E s x‖ ^ 2
      = ∫ u, ‖expFun t u - expFun s u‖ ^ 2 ∂(scalarPVMMeasureB E x) := by
  have hms : Measurable fun u => expFun t u - expFun s u :=
    (expFun_measurable t).sub (expFun_measurable s)
  have hbs : ∀ u, ‖expFun t u - expFun s u‖ ≤ 2 := fun u => by
    calc ‖expFun t u - expFun s u‖ ≤ ‖expFun t u‖ + ‖expFun s u‖ := norm_sub_le _ _
      _ = 2 := by rw [expFun_norm_one, expFun_norm_one]; norm_num
  rw [stoneOpB, stoneOpB, ← ContinuousLinearMap.sub_apply,
    ← offDiagOpB_sub E (expFun t) (expFun s) (expFun_measurable t) (expFun_bdd_one t)
      (expFun_measurable s) (expFun_bdd_one s) hms hbs,
    norm_offDiagOpB_apply_sq]

/-- Strong continuity of `t ↦ U_E(t)x`: dominated convergence (dominator `4`, `μ_x` finite)
in the norm identity, then a square root. -/
theorem stoneOpB_strong_continuity (E : BorelPVM H) (x : H) :
    Continuous (fun t => stoneOpB E t x) := by
  rw [continuous_iff_continuousAt]
  intro s
  rw [ContinuousAt, tendsto_iff_norm_sub_tendsto_zero]
  -- the squared norm tends to 0
  have hsq : Tendsto (fun t => ‖stoneOpB E t x - stoneOpB E s x‖ ^ 2) (nhds s) (nhds 0) := by
    simp only [norm_stoneOpB_sub_sq]
    have h0 : (0 : ℝ) = ∫ u, ‖expFun s u - expFun s u‖ ^ 2 ∂(scalarPVMMeasureB E x) := by
      simp
    rw [h0]
    refine tendsto_integral_filter_of_dominated_convergence (fun _ => (4 : ℝ))
      (Eventually.of_forall fun t =>
        (((expFun_measurable t).sub (expFun_measurable s)).norm.pow_const 2).aestronglyMeasurable)
      (Eventually.of_forall fun t => Eventually.of_forall fun u => ?_)
      (integrable_const 4)
      (Eventually.of_forall fun u => ?_)
    · rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
      have hle : ‖expFun t u - expFun s u‖ ≤ 2 := by
        calc ‖expFun t u - expFun s u‖ ≤ ‖expFun t u‖ + ‖expFun s u‖ := norm_sub_le _ _
          _ = 2 := by rw [expFun_norm_one, expFun_norm_one]; norm_num
      nlinarith [norm_nonneg (expFun t u - expFun s u)]
    · exact ((tendsto_expFun_param u s).sub tendsto_const_nhds).norm.pow 2
  -- take the square root
  have hsqrt := hsq.sqrt
  rw [Real.sqrt_zero] at hsqrt
  refine hsqrt.congr fun t => ?_
  exact Real.sqrt_sq (norm_nonneg _)

/-! ## (e) The packaged group -/

/-- **The Borel-grade Stone group** `t ↦ ∫ e^{itλ} dE(λ)` as a strongly continuous
one-parameter unitary group, for an arbitrary Borel PVM `E`. The group laws are
`stoneOpB_zero` (`e^{i0λ} = 1`) and `stoneOpB_comp` (`offDiagOpB_mul` + `expFun_mul`);
strong continuity is `stoneOpB_strong_continuity`. -/
noncomputable def stoneGroupB (E : BorelPVM H) : StronglyContUnitaryGroup H where
  U := stoneUnitaryB E
  map_zero := UnitaryOp.ext' (by
    change stoneOpB E 0 = ContinuousLinearMap.id ℂ H
    rw [stoneOpB_zero]
    rfl)
  map_add := fun s t => (stoneOpB_comp E s t).symm
  strong_continuity := stoneOpB_strong_continuity E

theorem stoneGroupB_U (E : BorelPVM H) (t : ℝ) : (stoneGroupB E).U t = stoneUnitaryB E t := rfl

theorem stoneGroupB_U_toClm (E : BorelPVM H) (t : ℝ) :
    ((stoneGroupB E).U t).toClm = stoneOpB E t := rfl

/-- The group's operator IS the Borel-grade bounded calculus at `e^{itλ}`, with the
canonical witnesses. -/
theorem stoneGroupB_U_toClm_eq_offDiagOpB (E : BorelPVM H) (t : ℝ) :
    ((stoneGroupB E).U t).toClm
      = offDiagOpB E (expFun t) (expFun_measurable t) (expFun_bdd_one t) := rfl

/-- Same, with arbitrary measurability/bound witnesses. -/
theorem stoneGroupB_U_toClm_eq_offDiagOpB' (E : BorelPVM H) (t : ℝ) {C : ℝ}
    (hm : Measurable (expFun t)) (hb : ∀ s, ‖expFun t s‖ ≤ C) :
    ((stoneGroupB E).U t).toClm = offDiagOpB E (expFun t) hm hb :=
  stoneOpB_eq_offDiagOpB E t hm hb

/-- (a) instantiated at the group: `‖U_E(t)x − T_f x‖² = ∫ ‖e^{itλ} − f λ‖² dμ_x` on `D_f`.
This is the shape the generator identification (next unit) consumes, at
`g := stoneQuotFun t` after dividing by `it`. -/
theorem norm_stoneGroupB_apply_sub_unbOpB_sq (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) (t : ℝ) {x : H} (hx : x ∈ unbDomainB E f) :
    ‖((stoneGroupB E).U t).toClm x - unbOpB E f hf x‖ ^ 2
      = ∫ u, ‖expFun t u - f u‖ ^ 2 ∂(scalarPVMMeasureB E x) :=
  norm_offDiagOpB_sub_unbOpB_sq E f (expFun t) hf (expFun_measurable t) (expFun_bdd_one t) hx

/-! ## Inline checks -/

example (E : BorelPVM H) : (stoneGroupB E).U 0 = UnitaryOp.one := (stoneGroupB E).map_zero

example (E : BorelPVM H) (s t : ℝ) :
    ((stoneGroupB E).U (s + t)).toClm
      = ((stoneGroupB E).U s).toClm.comp ((stoneGroupB E).U t).toClm :=
  (stoneGroupB E).map_add s t

example (E : BorelPVM H) (t : ℝ) (x : H) : ‖((stoneGroupB E).U t).toClm x‖ = ‖x‖ :=
  ((stoneGroupB E).U t).norm_apply x

/-- The unitary-group norm identity at the bounded symbol `f = e^{isλ}` recovers
`norm_stoneOpB_sub_sq`: the two routes to `‖U(t)x − U(s)x‖²` agree. -/
example (E : BorelPVM H) (s t : ℝ) (x : H) :
    ‖((stoneGroupB E).U t).toClm x - ((stoneGroupB E).U s).toClm x‖ ^ 2
      = ∫ u, ‖expFun t u - expFun s u‖ ^ 2 ∂(scalarPVMMeasureB E x) := by
  have h := norm_stoneGroupB_apply_sub_unbOpB_sq E (expFun s) (expFun_measurable s) t
    (mem_unbDomainB_of_bounded E (expFun_measurable s) (expFun_bdd_one s) x)
  rwa [unbOpB_eq_offDiagOpB E (expFun s) (expFun_measurable s) (expFun_bdd_one s) x] at h

/-! ## (f) The generator of the Borel-grade Stone group (unit "generator")

The generator of `stoneGroupB E` is the Borel unbounded calculus at the identity symbol:
`(stoneGroupB E).generator = unbOperatorB E idℂ`. Route:

* the difference quotient `(it)⁻¹ (U(t)x − x)` IS the bounded calculus at the Stone
  quotient symbol `q_t = (it)⁻¹ (e^{itλ} − 1)` (`stoneGroupB_diffQuot_eq_offDiagOpB`,
  pure symbol linearity);
* **(⊇)** on `D_id = {x | ∫ λ² dμ_x < ∞}` the quotient converges to `T_id x`, because
  `‖T_{q_t} x − T_id x‖² = ∫ ‖q_t − λ‖² dμ_x` (unit "group", (a)) and the right side
  `→ 0` by dominated convergence with dominator `4λ²` (`stoneQuotFun_L2_tendsto`);
* **(⊆)** if the quotient converges at `x`, its norms are eventually bounded along
  `t_n = 1/(n+1)`, so `∫ ‖q_{t_n}‖² dμ_x` is bounded while `‖q_{t_n}(λ)‖² → λ²`
  pointwise; Fatou (`integrable_of_tendsto`) puts `λ²` in `L¹(μ_x)`;
* values agree by uniqueness of limits; graph equality via `UnboundedOperator.ext`.
-/

/-- The Stone quotient symbol in the `smul` form that `offDiagOpB_const_smul` produces. -/
theorem stoneQuotFun_eq_smul_sub (t s : ℝ) :
    stoneQuotFun t s = ((t : ℂ) * Complex.I)⁻¹ • (expFun t s - 1) := by
  simp only [stoneQuotFun, smul_eq_mul]

theorem stoneQuotFun_measurable (t : ℝ) : Measurable (stoneQuotFun t) :=
  (stoneQuotFun_continuous t).measurable

/-- A concrete (`t`-dependent) bound for the quotient symbol: `‖q_t(s)‖ ≤ 2‖(it)⁻¹‖`
(the tree's `stoneQuotFun_bdd` is existential). -/
theorem stoneQuotFun_norm_le_two_mul (t s : ℝ) :
    ‖stoneQuotFun t s‖ ≤ 2 * ‖((t : ℂ) * Complex.I)⁻¹‖ := by
  unfold stoneQuotFun
  rw [norm_mul, mul_comm]
  refine mul_le_mul_of_nonneg_right ?_ (norm_nonneg _)
  calc ‖expFun t s - 1‖ ≤ ‖expFun t s‖ + ‖(1 : ℂ)‖ := norm_sub_le _ _
    _ = 2 := by rw [expFun_norm_one, norm_one]; norm_num

/-- `‖e^{itλ} − 1‖ ≤ 2`. -/
theorem expFun_sub_one_norm_le (t s : ℝ) : ‖expFun t s - 1‖ ≤ 2 := by
  calc ‖expFun t s - 1‖ ≤ ‖expFun t s‖ + ‖(1 : ℂ)‖ := norm_sub_le _ _
    _ = 2 := by rw [expFun_norm_one, norm_one]; norm_num

/-- **The difference quotient of the group is the bounded calculus at the quotient
symbol**: `(it)⁻¹ (U_E(t) x − x) = (∫ q_t dE) x`. Symbol linearity only
(`offDiagOpB_sub`, `offDiagOpB_one`, `offDiagOpB_const_smul`). -/
theorem stoneGroupB_diffQuot_eq_offDiagOpB (E : BorelPVM H) (t : ℝ) (x : H) :
    ((t : ℂ) * Complex.I)⁻¹ • (((stoneGroupB E).U t).toClm x - x)
      = offDiagOpB E (stoneQuotFun t) (stoneQuotFun_measurable t)
          (stoneQuotFun_norm_le_two_mul t) x := by
  have hms : Measurable fun s => expFun t s - 1 := (expFun_measurable t).sub measurable_const
  have hbs : ∀ s, ‖expFun t s - 1‖ ≤ 2 := expFun_sub_one_norm_le t
  have hmc : Measurable fun s => ((t : ℂ) * Complex.I)⁻¹ • (expFun t s - 1) := by
    simpa only [smul_eq_mul] using measurable_const.mul hms
  have hbc : ∀ s, ‖((t : ℂ) * Complex.I)⁻¹ • (expFun t s - 1)‖
      ≤ 2 * ‖((t : ℂ) * Complex.I)⁻¹‖ := fun s => by
    rw [norm_smul, mul_comm]
    exact mul_le_mul_of_nonneg_right (hbs s) (norm_nonneg _)
  have h1 : ((stoneGroupB E).U t).toClm x - x = offDiagOpB E (fun s => expFun t s - 1) hms hbs x := by
    rw [stoneGroupB_U_toClm_eq_offDiagOpB,
      offDiagOpB_sub E (expFun t) (fun _ => (1 : ℂ)) (expFun_measurable t) (expFun_bdd_one t)
        measurable_const (Cg := 1) (fun _ => norm_one.le) hms hbs,
      offDiagOpB_one, ContinuousLinearMap.sub_apply, ContinuousLinearMap.one_apply]
  rw [h1, ← ContinuousLinearMap.smul_apply,
    ← offDiagOpB_const_smul E (((t : ℂ) * Complex.I)⁻¹) (fun s => expFun t s - 1) hms hbs hmc hbc]
  exact congrArg (fun T : H →L[ℂ] H => T x)
    (offDiagOpB_congr E (funext fun s => (stoneQuotFun_eq_smul_sub t s).symm) hmc hbc
      (stoneQuotFun_measurable t) (stoneQuotFun_norm_le_two_mul t))

/-- **`L²(μ)` convergence of the quotient symbol, for any measure with finite second
moment**: `∫ ‖q_t − λ‖² dμ → 0` as `t → 0` through nonzero times. Dominated convergence
along the countably generated punctured filter; dominator `(2|λ|)² = 4λ²`, from
`stoneQuotFun_norm_le_abs`; pointwise limit `stoneQuotFun_tendsto`. This is the
measure-generic form of the tree's `stone_quotient_L2_convergence`. -/
theorem stoneQuotFun_L2_tendsto (μ : Measure ℝ)
    (hint : Integrable (fun s : ℝ => s ^ 2) μ) :
    Tendsto (fun t : ℝ => ∫ s, ‖stoneQuotFun t s - idℂ s‖ ^ 2 ∂μ)
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds 0) := by
  have hb : ∀ (t s : ℝ), ‖stoneQuotFun t s - idℂ s‖ ≤ 2 * |s| := by
    intro t s
    calc ‖stoneQuotFun t s - idℂ s‖
        ≤ ‖stoneQuotFun t s‖ + ‖idℂ s‖ := norm_sub_le _ _
      _ ≤ |s| + |s| := by
          refine add_le_add (stoneQuotFun_norm_le_abs t s) ?_
          simp only [idℂ, Complex.norm_real, Real.norm_eq_abs, le_refl]
      _ = 2 * |s| := by ring
  have h := MeasureTheory.tendsto_integral_filter_of_dominated_convergence
    (μ := μ) (l := nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ)
    (F := fun (t : ℝ) (s : ℝ) => ‖stoneQuotFun t s - idℂ s‖ ^ 2)
    (f := fun _ : ℝ => (0 : ℝ))
    (bound := fun s : ℝ => (2 * |s|) ^ 2)
    (Eventually.of_forall fun t =>
      ((((stoneQuotFun_measurable t).sub idℂ_measurable).norm.pow_const 2).aestronglyMeasurable))
    (Eventually.of_forall fun t => Eventually.of_forall fun s => by
      show ‖‖stoneQuotFun t s - idℂ s‖ ^ 2‖ ≤ (2 * |s|) ^ 2
      rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
      exact pow_le_pow_left₀ (norm_nonneg _) (hb t s) 2)
    (by
      have heq : (fun s : ℝ => (2 * |s|) ^ 2) = fun s : ℝ => 4 * s ^ 2 := by
        funext s
        rw [mul_pow, sq_abs]
        norm_num
      rw [heq]
      exact hint.const_mul 4)
    (Eventually.of_forall fun s => by
      have hg : Continuous (fun z : ℂ => ‖z - idℂ s‖ ^ 2) :=
        ((continuous_id.sub continuous_const).norm.pow 2)
      have h3 := (hg.tendsto (idℂ s)).comp (stoneQuotFun_tendsto s)
      simpa [idℂ] using h3)
  simpa using h

/-- The second moment of `μ_x` is finite exactly on `D_id`. -/
theorem mem_unbDomainB_idℂ_iff (E : BorelPVM H) (x : H) :
    x ∈ unbDomainB E idℂ ↔ Integrable (fun s : ℝ => s ^ 2) (scalarPVMMeasureB E x) := by
  rw [mem_unbDomainB]
  simp only [norm_idℂ_sq]

/-- **The quotient converges on `D_id`** to `T_id x = (∫ λ dE) x`. -/
theorem tendsto_stoneGroupB_diffQuot (E : BorelPVM H) {x : H} (hx : x ∈ unbDomainB E idℂ) :
    Tendsto (fun t : ℝ => ((t : ℂ) * Complex.I)⁻¹ • (((stoneGroupB E).U t).toClm x - x))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds (unbOpB E idℂ idℂ_measurable x)) := by
  rw [tendsto_iff_norm_sub_tendsto_zero]
  have hsq : Tendsto (fun t : ℝ =>
      ‖((t : ℂ) * Complex.I)⁻¹ • (((stoneGroupB E).U t).toClm x - x)
        - unbOpB E idℂ idℂ_measurable x‖ ^ 2)
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds 0) := by
    have heq : ∀ t : ℝ, ‖((t : ℂ) * Complex.I)⁻¹ • (((stoneGroupB E).U t).toClm x - x)
        - unbOpB E idℂ idℂ_measurable x‖ ^ 2
        = ∫ s, ‖stoneQuotFun t s - idℂ s‖ ^ 2 ∂(scalarPVMMeasureB E x) := fun t => by
      rw [stoneGroupB_diffQuot_eq_offDiagOpB,
        norm_offDiagOpB_sub_unbOpB_sq E idℂ (stoneQuotFun t) idℂ_measurable
          (stoneQuotFun_measurable t) (stoneQuotFun_norm_le_two_mul t) hx]
    simp only [heq]
    exact stoneQuotFun_L2_tendsto _ ((mem_unbDomainB_idℂ_iff E x).mp hx)
  have hsqrt := hsq.sqrt
  rw [Real.sqrt_zero] at hsqrt
  refine hsqrt.congr fun t => ?_
  exact Real.sqrt_sq (norm_nonneg _)

/-- **(⊇)** `D_id ⊆ D(A)`. -/
theorem mem_generator_domain_of_mem_unbDomainB (E : BorelPVM H) {x : H}
    (hx : x ∈ unbDomainB E idℂ) : x ∈ (stoneGroupB E).generator.domain :=
  ⟨unbOpB E idℂ idℂ_measurable x, tendsto_stoneGroupB_diffQuot E hx⟩

/-- On `D_id` the generator's value is the calculus value (uniqueness of limits). -/
theorem generator_stoneGroupB_apply (E : BorelPVM H) {x : H}
    (hx : x ∈ (stoneGroupB E).generator.domain) (hx' : x ∈ unbDomainB E idℂ) :
    (stoneGroupB E).generator.toFun ⟨x, hx⟩ = unbOpB E idℂ idℂ_measurable x :=
  tendsto_nhds_unique hx.choose_spec (tendsto_stoneGroupB_diffQuot E hx')

/-- The sequence `t_n = 1/(n+1)` tends to `0` through nonzero times. -/
theorem tendsto_one_div_add_one_nhdsWithin :
    Tendsto (fun n : ℕ => (1 : ℝ) / ((n : ℝ) + 1)) atTop (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) :=
  tendsto_nhdsWithin_iff.mpr ⟨tendsto_one_div_add_atTop_nhds_zero_nat,
    Eventually.of_forall fun n => by
      simp only [Set.mem_compl_iff, Set.mem_singleton_iff]
      positivity⟩

/-- **(⊆)** `D(A) ⊆ D_id`: Fatou along `t_n = 1/(n+1)`. If the quotient converges to
`y`, then `‖q_{t_n} x‖² = ∫ ‖q_{t_n}‖² dμ_x → ‖y‖²`, so these integrals are eventually
`≤ ‖y‖² + 1`, while `‖q_{t_n}(λ)‖² → λ²` pointwise; `integrable_of_tendsto` gives
`λ² ∈ L¹(μ_x)`. -/
theorem mem_unbDomainB_idℂ_of_mem_generator_domain (E : BorelPVM H) {x : H}
    (hx : x ∈ (stoneGroupB E).generator.domain) : x ∈ unbDomainB E idℂ := by
  obtain ⟨y, hy⟩ := hx
  set tn : ℕ → ℝ := fun n => (1 : ℝ) / ((n : ℝ) + 1) with htn_def
  have htn : Tendsto tn atTop (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) :=
    tendsto_one_div_add_one_nhdsWithin
  -- the quotient along the sequence converges to `y`, so its squared norms converge
  have hyn : Tendsto (fun n : ℕ =>
      ‖((tn n : ℂ) * Complex.I)⁻¹ • (((stoneGroupB E).U (tn n)).toClm x - x)‖ ^ 2)
      atTop (nhds (‖y‖ ^ 2)) :=
    ((hy.comp htn).norm).pow 2
  -- the squared norms are the integrals of the squared symbols
  have hnorm : ∀ n : ℕ,
      ‖((tn n : ℂ) * Complex.I)⁻¹ • (((stoneGroupB E).U (tn n)).toClm x - x)‖ ^ 2
        = ∫ s, ‖stoneQuotFun (tn n) s‖ ^ 2 ∂(scalarPVMMeasureB E x) := fun n => by
    rw [stoneGroupB_diffQuot_eq_offDiagOpB, norm_offDiagOpB_apply_sq]
  simp only [hnorm] at hyn
  -- integrability of each squared symbol (bounded symbol, finite measure)
  have hGint : ∀ n : ℕ,
      Integrable (fun s => ‖stoneQuotFun (tn n) s‖ ^ 2) (scalarPVMMeasureB E x) :=
    fun n => mem_unbDomainB_of_bounded E (stoneQuotFun_measurable (tn n))
      (stoneQuotFun_norm_le_two_mul (tn n)) x
  -- eventually bounded by `‖y‖² + 1`
  have hev : ∀ᶠ n : ℕ in atTop,
      ∫ s, ‖stoneQuotFun (tn n) s‖ ^ 2 ∂(scalarPVMMeasureB E x) ≤ ‖y‖ ^ 2 + 1 :=
    hyn.eventually (eventually_le_nhds (lt_add_one _))
  rw [mem_unbDomainB_idℂ_iff]
  refine integrable_of_tendsto (G := fun n s => ‖stoneQuotFun (tn n) s‖ ^ 2) ?_
    (fun n => (hGint n).aestronglyMeasurable) ?_
  · exact Eventually.of_forall fun s => by
      have h := ((stoneQuotFun_tendsto s).comp htn).norm.pow 2
      simpa [Complex.norm_real, Real.norm_eq_abs, sq_abs] using h
  · have hle : ∀ᶠ n : ℕ in atTop,
        ∫⁻ s, ‖‖stoneQuotFun (tn n) s‖ ^ 2‖ₑ ∂(scalarPVMMeasureB E x)
          ≤ ENNReal.ofReal (‖y‖ ^ 2 + 1) := by
      filter_upwards [hev] with n hn
      rw [← ofReal_integral_norm_eq_lintegral_enorm (hGint n)]
      refine ENNReal.ofReal_le_ofReal ?_
      have : (fun s => ‖‖stoneQuotFun (tn n) s‖ ^ 2‖)
          = fun s => ‖stoneQuotFun (tn n) s‖ ^ 2 := by
        funext s; rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
      rw [this]
      exact hn
    exact ne_top_of_le_ne_top ENNReal.ofReal_ne_top
      (Filter.liminf_le_of_frequently_le' hle.frequently)

/-- **The generator of the Borel-grade Stone group is the Borel unbounded calculus at
the identity symbol**: `(stoneGroupB E).generator = ∫ λ dE(λ)`, as unbounded operators
(graph equality). Domains: `mem_generator_domain_of_mem_unbDomainB` (⊇, dominated
convergence) and `mem_unbDomainB_idℂ_of_mem_generator_domain` (⊆, Fatou); values:
`generator_stoneGroupB_apply` (uniqueness of limits). -/
theorem generator_stoneGroupB (E : BorelPVM H) :
    (stoneGroupB E).generator = unbOperatorB E idℂ idℂ_measurable := by
  apply UnboundedOperator.ext
  ext ⟨a, b⟩
  constructor
  · rintro ⟨⟨x, hx⟩, hxy⟩
    refine ⟨⟨x, mem_unbDomainB_idℂ_of_mem_generator_domain E hx⟩, ?_⟩
    rw [← hxy]
    show (x, unbOpB E idℂ idℂ_measurable x) = (x, (stoneGroupB E).generator.toFun ⟨x, hx⟩)
    rw [generator_stoneGroupB_apply E hx (mem_unbDomainB_idℂ_of_mem_generator_domain E hx)]
  · rintro ⟨⟨x, hx⟩, hxy⟩
    refine ⟨⟨x, mem_generator_domain_of_mem_unbDomainB E hx⟩, ?_⟩
    rw [← hxy]
    show (x, (stoneGroupB E).generator.toFun ⟨x, mem_generator_domain_of_mem_unbDomainB E hx⟩)
      = (x, unbOpB E idℂ idℂ_measurable x)
    rw [generator_stoneGroupB_apply E _ hx]

/-- The generator's domain is exactly the finite-second-moment states. -/
theorem generator_stoneGroupB_domain (E : BorelPVM H) (x : H) :
    x ∈ (stoneGroupB E).generator.domain ↔
      Integrable (fun s : ℝ => s ^ 2) (scalarPVMMeasureB E x) :=
  ⟨fun hx => (mem_unbDomainB_idℂ_iff E x).mp (mem_unbDomainB_idℂ_of_mem_generator_domain E hx),
   fun hx => mem_generator_domain_of_mem_unbDomainB E ((mem_unbDomainB_idℂ_iff E x).mpr hx)⟩

/-- The generator of the Borel-grade Stone group is self-adjoint (via the identification
and `unbOperatorB_isSelfAdjoint` at the real symbol `idℂ`). -/
theorem generator_stoneGroupB_isSelfAdjoint (E : BorelPVM H) :
    (stoneGroupB E).generator.IsSelfAdjoint := by
  rw [generator_stoneGroupB]
  exact unbOperatorB_isSelfAdjoint E idℂ idℂ_measurable idℂ_real

/-! ## Inline checks for (f) -/

/-- The domains coincide as submodules, read off the identification. -/
example (E : BorelPVM H) : (stoneGroupB E).generator.domain = unbDomainB E idℂ := by
  rw [generator_stoneGroupB]; rfl

/-- The generator commutes with the group (tree lemma) — consistent with the
identification: at the group's own generator the tree's intertwining law applies. -/
example (E : BorelPVM H) (s : ℝ) (x : (stoneGroupB E).generator.domain) :
    (stoneGroupB E).generator.toFun
        ⟨((stoneGroupB E).U s).toClm ↑x, (stoneGroupB E).generator_domain_invariant s ↑x x.property⟩
      = ((stoneGroupB E).U s).toClm ((stoneGroupB E).generator.toFun x) :=
  (stoneGroupB E).generator_commutes_value s x

/-! ## MUTATION CONTROL (unit "generator")

Mutant: the headline with the symbol `idℂ` (λ) replaced by `iIdℂ` (i·λ) — the claim that
the generator is `∫ iλ dE` (the `e^{tA}` rather than `e^{itA}` convention). Same proof
script; expected to FAIL. Below it, a kernel refutation of the mutated statement. -/

theorem generator_stoneGroupB_mutant (E : BorelPVM H) :
    (stoneGroupB E).generator = unbOperatorB E iIdℂ iIdℂ_measurable := by
  apply UnboundedOperator.ext
  ext ⟨a, b⟩
  constructor
  · rintro ⟨⟨x, hx⟩, hxy⟩
    refine ⟨⟨x, mem_unbDomainB_idℂ_of_mem_generator_domain E hx⟩, ?_⟩
    rw [← hxy]
    show (x, unbOpB E idℂ idℂ_measurable x) = (x, (stoneGroupB E).generator.toFun ⟨x, hx⟩)
    rw [generator_stoneGroupB_apply E hx (mem_unbDomainB_idℂ_of_mem_generator_domain E hx)]
  · rintro ⟨⟨x, hx⟩, hxy⟩
    refine ⟨⟨x, mem_generator_domain_of_mem_unbDomainB E hx⟩, ?_⟩
    rw [← hxy]
    show (x, (stoneGroupB E).generator.toFun ⟨x, mem_generator_domain_of_mem_unbDomainB E hx⟩)
      = (x, unbOpB E idℂ idℂ_measurable x)
    rw [generator_stoneGroupB_apply E _ hx]

/-- KERNEL REFUTATION of the mutated statement on any nontrivial `H`: at `E = δ₁` the
generator is self-adjoint (`generator_stoneGroupB_isSelfAdjoint`), but the `iIdℂ`
calculus at `δ₁` is not (`unbOperatorB_dirac_iIdℂ_not_selfAdjoint`). -/
theorem generator_stoneGroupB_mutant_refuted [Nontrivial H] :
    ¬ ∀ E : BorelPVM H, (stoneGroupB E).generator = unbOperatorB E iIdℂ iIdℂ_measurable := by
  intro h
  have h1 := generator_stoneGroupB_isSelfAdjoint (dirac (H := H) 1)
  rw [h] at h1
  exact unbOperatorB_dirac_iIdℂ_not_selfAdjoint h1

#print axioms generator_stoneGroupB_mutant_refuted

end BorelPVM
end PhysProof
