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

#print axioms norm_offDiagOpB_sub_unbOpB_sq
#print axioms stoneGroupB
#print axioms stoneGroupB_U_toClm_eq_offDiagOpB
#print axioms stoneGroupB_U_toClm_eq_offDiagOpB'
#print axioms norm_stoneGroupB_apply_sub_unbOpB_sq
#print axioms norm_stoneOpB_sub_sq
#print axioms stoneOpB_strong_continuity
#print axioms generator_stoneGroupB
#print axioms generator_stoneGroupB_domain
#print axioms generator_stoneGroupB_isSelfAdjoint
#print axioms stoneGroupB_diffQuot_eq_offDiagOpB
#print axioms tendsto_stoneGroupB_diffQuot
#print axioms mem_unbDomainB_idℂ_of_mem_generator_domain

end BorelPVM
end PhysProof


/-!
# Group-from-generator uniqueness for strongly continuous unitary groups (s913, unit "uniq")

Charter Layer 1 brick for retiring `stones_theorem_bijection_nontrivial_axiom`
(`StonesTheorem.lean`): two strongly continuous one-parameter unitary groups with the same
generator are equal (`StronglyContUnitaryGroup.eq_of_generator_eq`), with the pointwise form
`toClm_apply_eq_of_generator_eq` and the injectivity form `generator_injective`.

The proof is elementary: no functional calculus, no Hille–Yosida.

* `hasDerivAt_orbit` — for `x ∈ D(A)` the orbit `s ↦ U(s)x` has derivative `i·U(t)(Ax)` at
  every `t`, obtained from the generator's limit at `0` and the group law
  (`orbit_slope_eq`: `h⁻¹(U(t+h)x − U(t)x) = i·U(t)((ih)⁻¹(U(h)x − x))`).
* For a common generator `A` and `y ∈ D(A)`, `w(s) = U₁(s)y − U₂(s)y` stays in `D(A)`
  (`generator_domain_invariant`) with `A w = U₁(Ay) − U₂(Ay)` (`generator_commutes_value`), so
  `w' = i·Aw`; the complex-valued `φ(s) = ⟪w(s), w(s)⟫` has derivative
  `⟪w, i·Aw⟫ + ⟪i·Aw, w⟫ = i⟪w,Aw⟫ − i⟪Aw,w⟫ = 0` by symmetry of `A`
  (`generator_isSymmetric`), hence `φ ≡ φ(0) = 0` and `w ≡ 0`.
* `D(A)` is dense (`UnboundedOperator.domain_dense`), so the continuous linear maps `U₁(t)`,
  `U₂(t)` agree everywhere (`ContinuousLinearMap.ext_on`).

A non-degeneracy witness (`exists_ne`: the trivial group and the phase group `e^{it}` on `ℂ`
are distinct) shows the uniqueness statement is not vacuous.

Everything here is sorry-free and pure kernel (`[propext, Classical.choice, Quot.sound]`).
-/

open scoped InnerProductSpace ComplexConjugate
open Filter Topology

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

namespace StronglyContUnitaryGroup

/-- Two strongly continuous unitary groups with the same family `U` are equal. -/
theorem ext_of_U {G₁ G₂ : StronglyContUnitaryGroup H} (h : G₁.U = G₂.U) : G₁ = G₂ := by
  cases G₁; cases G₂; simp only at h; subst h; rfl

/-- The real difference quotient of the orbit `s ↦ U(s)x` at `t` factors through
`U(t)` applied to the complex generator quotient at `0`:
`h⁻¹ (U(t+h)x − U(t)x) = i · U(t) ((ih)⁻¹ (U(h)x − x))`. -/
theorem orbit_slope_eq (G : StronglyContUnitaryGroup H) (x : H) (t h : ℝ) :
    h⁻¹ • ((G.U (t + h)).toClm x - (G.U t).toClm x) =
      Complex.I • (G.U t).toClm (((h : ℂ) * Complex.I)⁻¹ • ((G.U h).toClm x - x)) := by
  rw [G.map_add t h, ContinuousLinearMap.comp_apply, ← map_sub, map_smul, smul_smul,
    ← Complex.coe_smul, Complex.ofReal_inv, mul_inv, Complex.inv_I]
  congr 1
  linear_combination (h : ℂ)⁻¹ * Complex.I_sq

/-- The orbit `s ↦ U(s)x` of a vector `x ∈ D(A)` is differentiable at every `t`, with
derivative `i · U(t)(Ax)`. -/
theorem hasDerivAt_orbit (G : StronglyContUnitaryGroup H) (x : G.generator.domain) (t : ℝ) :
    HasDerivAt (fun s : ℝ => (G.U s).toClm (x : H))
      (Complex.I • (G.U t).toClm (G.generator.toFun x)) t := by
  rw [hasDerivAt_iff_tendsto_slope_zero]
  have hx_spec := x.property.choose_spec
  have hlim : Tendsto
      (fun h : ℝ => Complex.I • (G.U t).toClm (((h : ℂ) * Complex.I)⁻¹ • ((G.U h).toClm x - x)))
      (𝓝[≠] 0) (𝓝 (Complex.I • (G.U t).toClm (G.generator.toFun x))) :=
    (((G.U t).toClm.continuous.tendsto _).comp hx_spec).const_smul Complex.I
  refine hlim.congr ?_
  intro h
  exact (G.orbit_slope_eq x t h).symm

/-! ### Transport along `G.generator = A`

The three lemmas below restate `generator_domain_invariant`, `generator_commutes_value` and
`hasDerivAt_orbit` for an operator `A` equal to the generator, so that two groups sharing one
generator can be handled with a single `A` and no dependent rewriting. -/

/-- `U(t)x ∈ D(A)` when `A` is the generator and `x ∈ D(A)`. -/
theorem orbit_mem_domain (G : StronglyContUnitaryGroup H) (A : UnboundedOperator H)
    (hA : G.generator = A) (x : A.domain) (t : ℝ) : (G.U t).toClm x ∈ A.domain := by
  subst hA; exact G.generator_domain_invariant t x x.property

/-- `A (U(t)x) = U(t) (Ax)` when `A` is the generator and `x ∈ D(A)`. -/
theorem toFun_orbit (G : StronglyContUnitaryGroup H) (A : UnboundedOperator H)
    (hA : G.generator = A) (x : A.domain) (t : ℝ) :
    A.toFun ⟨(G.U t).toClm x, G.orbit_mem_domain A hA x t⟩ = (G.U t).toClm (A.toFun x) := by
  subst hA; exact G.generator_commutes_value t x

/-- `hasDerivAt_orbit` transported along `G.generator = A`. -/
theorem hasDerivAt_orbit_of_generator_eq (G : StronglyContUnitaryGroup H)
    (A : UnboundedOperator H) (hA : G.generator = A) (x : A.domain) (t : ℝ) :
    HasDerivAt (fun s : ℝ => (G.U s).toClm (x : H)) (Complex.I • (G.U t).toClm (A.toFun x)) t := by
  subst hA; exact G.hasDerivAt_orbit x t

/-- **Group-from-generator uniqueness, pointwise form.** Two strongly continuous unitary
groups with the same generator agree on every vector.

Proof. Let `A` be the common generator. For `y ∈ D(A)`, `w(s) = U₁(s)y − U₂(s)y` stays in
`D(A)`, satisfies `w' = i·A w`, and `φ(s) = ⟪w(s), w(s)⟫` has derivative
`⟪w, i·Aw⟫ + ⟪i·Aw, w⟫ = i⟪w, Aw⟫ − i⟪Aw, w⟫ = 0` because `A` is symmetric. So `φ` is
constant, `φ(0) = 0`, hence `w ≡ 0`. Both `U₁(t)`, `U₂(t)` are continuous linear and agree on
the dense `D(A)`, hence everywhere. No functional calculus, no Hille–Yosida. -/
theorem toClm_apply_eq_of_generator_eq (G₁ G₂ : StronglyContUnitaryGroup H)
    (h : G₁.generator = G₂.generator) (t : ℝ) (x : H) :
    (G₁.U t).toClm x = (G₂.U t).toClm x := by
  set A := G₁.generator with hA_def
  have hA₁ : G₁.generator = A := rfl
  have hA₂ : G₂.generator = A := h.symm
  have hsymA : A.IsSymmetric := G₁.generator_isSymmetric
  -- Step 1: agreement on D(A)
  have hdom : ∀ (y : A.domain) (s : ℝ), (G₁.U s).toClm y = (G₂.U s).toClm y := by
    intro y
    let w : ℝ → H := fun s => (G₁.U s).toClm y - (G₂.U s).toClm y
    have hw_mem : ∀ s, w s ∈ A.domain := fun s =>
      A.domain.sub_mem (G₁.orbit_mem_domain A hA₁ y s) (G₂.orbit_mem_domain A hA₂ y s)
    have hAw : ∀ s, A.toFun ⟨w s, hw_mem s⟩ =
        (G₁.U s).toClm (A.toFun y) - (G₂.U s).toClm (A.toFun y) := by
      intro s
      have hsplit : (⟨w s, hw_mem s⟩ : A.domain) =
          ⟨(G₁.U s).toClm y, G₁.orbit_mem_domain A hA₁ y s⟩ -
            ⟨(G₂.U s).toClm y, G₂.orbit_mem_domain A hA₂ y s⟩ := rfl
      rw [hsplit, map_sub, G₁.toFun_orbit A hA₁ y s, G₂.toFun_orbit A hA₂ y s]
    have hw_deriv : ∀ s, HasDerivAt w (Complex.I • A.toFun ⟨w s, hw_mem s⟩) s := by
      intro s
      rw [hAw s, smul_sub]
      exact (G₁.hasDerivAt_orbit_of_generator_eq A hA₁ y s).sub
        (G₂.hasDerivAt_orbit_of_generator_eq A hA₂ y s)
    have hφ_deriv : ∀ s, HasDerivAt (fun s => @inner ℂ H _ (w s) (w s)) 0 s := by
      intro s
      refine ((hw_deriv s).inner ℂ (hw_deriv s)).congr_deriv ?_
      rw [inner_smul_right, inner_smul_left, Complex.conj_I]
      have hsym : @inner ℂ H _ (A.toFun ⟨w s, hw_mem s⟩) (w s) =
          @inner ℂ H _ (w s) (A.toFun ⟨w s, hw_mem s⟩) :=
        hsymA ⟨w s, hw_mem s⟩ ⟨w s, hw_mem s⟩
      rw [hsym]; ring
    have hφ_const : ∀ s, @inner ℂ H _ (w s) (w s) = @inner ℂ H _ (w 0) (w 0) := fun s =>
      is_const_of_deriv_eq_zero (fun s => (hφ_deriv s).differentiableAt)
        (fun s => (hφ_deriv s).deriv) s 0
    have hw0 : w 0 = 0 := by
      show (G₁.U 0).toClm y - (G₂.U 0).toClm y = 0
      rw [G₁.map_zero, G₂.map_zero, sub_self]
    intro s
    have hφs : @inner ℂ H _ (w s) (w s) = 0 := by rw [hφ_const s, hw0, inner_zero_left]
    have hws : (G₁.U s).toClm y - (G₂.U s).toClm y = 0 := inner_self_eq_zero.mp hφs
    exact sub_eq_zero.mp hws
  -- Step 2: density
  have hclm : (G₁.U t).toClm = (G₂.U t).toClm := by
    apply ContinuousLinearMap.ext_on (s := (A.domain : Set H))
    · rw [Submodule.span_eq]; exact A.domain_dense
    · intro y hy; exact hdom ⟨y, hy⟩ t
  rw [hclm]

/-- **Group-from-generator uniqueness.** Two strongly continuous unitary groups with the same
generator are equal. -/
theorem eq_of_generator_eq (G₁ G₂ : StronglyContUnitaryGroup H)
    (h : G₁.generator = G₂.generator) : G₁ = G₂ := by
  apply ext_of_U
  funext t
  apply UnitaryOp.ext'
  exact ContinuousLinearMap.ext (fun x => toClm_apply_eq_of_generator_eq G₁ G₂ h t x)

/-- The generator map `G ↦ G.generator` is injective. -/
theorem generator_injective :
    Function.Injective (StronglyContUnitaryGroup.generator : StronglyContUnitaryGroup H → _) :=
  fun G₁ G₂ h => eq_of_generator_eq G₁ G₂ h

/-! ### Non-degeneracy witness

Two distinct strongly continuous unitary groups on `ℂ`, so the uniqueness theorem above is a
statement about a type with at least two inhabitants. -/

/-- The trivial unitary group on `ℂ`: `U(t) = 1` for every `t`. -/
def trivialGroup : StronglyContUnitaryGroup ℂ where
  U _ := UnitaryOp.one
  map_zero := rfl
  map_add _ _ := by ext; simp [UnitaryOp.one]
  strong_continuity _ := continuous_const

/-- The phase `e^{it}` as a unitary operator on `ℂ`. -/
noncomputable def phaseUnitary (t : ℝ) : UnitaryOp ℂ where
  toClm := Complex.exp ((t : ℂ) * Complex.I) • ContinuousLinearMap.id ℂ ℂ
  inner_preserving x y := by
    have hn : ‖Complex.exp ((t : ℂ) * Complex.I)‖ = 1 := Complex.norm_exp_ofReal_mul_I t
    have hz : Complex.exp ((t : ℂ) * Complex.I) *
        (starRingEnd ℂ) (Complex.exp ((t : ℂ) * Complex.I)) = 1 := by
      rw [Complex.mul_conj, Complex.normSq_eq_norm_sq, hn]; norm_num
    simp only [ContinuousLinearMap.smul_apply, ContinuousLinearMap.id_apply,
      inner_smul_left, inner_smul_right, ← mul_assoc, hz, one_mul]
  surjective y := ⟨Complex.exp (-(t : ℂ) * Complex.I) • y, by
    simp only [ContinuousLinearMap.smul_apply, ContinuousLinearMap.id_apply, smul_smul,
      ← Complex.exp_add]
    rw [show (t : ℂ) * Complex.I + -(t : ℂ) * Complex.I = 0 by ring, Complex.exp_zero, one_smul]⟩

/-- The phase group `U(t) = e^{it}` on `ℂ`. -/
noncomputable def phaseGroup : StronglyContUnitaryGroup ℂ where
  U := phaseUnitary
  map_zero := by
    apply UnitaryOp.ext'
    simp [phaseUnitary, UnitaryOp.one]
  map_add s t := by
    ext
    simp only [phaseUnitary, ContinuousLinearMap.comp_apply, ContinuousLinearMap.smul_apply,
      ContinuousLinearMap.id_apply, smul_smul, ← Complex.exp_add]
    congr 2
    push_cast
    ring
  strong_continuity x := by
    simp only [phaseUnitary, ContinuousLinearMap.smul_apply, ContinuousLinearMap.id_apply]
    exact (Complex.continuous_exp.comp (Complex.continuous_ofReal.mul continuous_const)).smul
      continuous_const

/-- The phase group and the trivial group differ: at `t = π` they send `1` to `-1` and `1`. -/
theorem phaseGroup_ne_trivialGroup : phaseGroup ≠ trivialGroup := by
  intro heq
  have h := congrArg (fun G : StronglyContUnitaryGroup ℂ => (G.U Real.pi).toClm 1) heq
  norm_num [phaseGroup, phaseUnitary, trivialGroup, UnitaryOp.one, Complex.exp_pi_mul_I] at h

/-- Non-degeneracy witness for the uniqueness theorem: the type of groups has two distinct
inhabitants, so `eq_of_generator_eq` is not vacuous. -/
theorem exists_ne : ∃ G₁ G₂ : StronglyContUnitaryGroup ℂ, G₁ ≠ G₂ :=
  ⟨phaseGroup, trivialGroup, phaseGroup_ne_trivialGroup⟩

end StronglyContUnitaryGroup

end PhysProof

#print axioms PhysProof.StronglyContUnitaryGroup.eq_of_generator_eq
#print axioms PhysProof.StronglyContUnitaryGroup.toClm_apply_eq_of_generator_eq
#print axioms PhysProof.StronglyContUnitaryGroup.generator_injective
#print axioms PhysProof.StronglyContUnitaryGroup.hasDerivAt_orbit
#print axioms PhysProof.StronglyContUnitaryGroup.exists_ne

/-! ## (g) The Stone bijection at Borel grade (unit "bijection")

Assembly of the three s913 units into the retirement target of
`stones_theorem_bijection_nontrivial_axiom`:

* forward map: `A ↦ stoneGroupB (spectralBorelPVMUnbounded A hsa)`, the Borel-grade Stone
  group of THE Borel PVM of `A` (`BoundedTransformLift.representsBW_lift`);
* backward map: `G ↦ ⟨G.generator, stones_theorem_reverse G⟩`;
* `left_inv`: `generator (stoneGroupB E_A) = unbOperatorB E_A idℂ = A`
  (`generator_stoneGroupB` + `eq_unbOperatorB_of_representsBW`);
* `right_inv`: the group `stoneGroupB E_{gen G}` has generator `gen G`, so it IS `G`
  by group-from-generator uniqueness (`StronglyContUnitaryGroup.eq_of_generator_eq`).

`stonesBijectionNontrivialProperty_proved` packages the equivalence as
`StonesBijectionNontrivialProperty H hH`; `stones_theorem_bijection_nontrivial_proved`
restates the axiom's binders and conclusion verbatim. Both are pure kernel — no
`stones_theorem_bijection_nontrivial_axiom` in their axiom lists. -/

namespace PhysProof

section StoneBijectionB

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- The Borel PVM of a self-adjoint operator, as produced by the bounded-transform lift. -/
noncomputable abbrev stoneSpectralPVMB [Nontrivial H]
    (A : { A : UnboundedOperator H // A.IsSelfAdjoint }) : BorelPVM H :=
  BoundedTransformLift.spectralBorelPVMUnbounded A.val A.property

/-- **`A = ∫ λ dE_A`** for the lifted Borel PVM of a self-adjoint `A`. -/
theorem val_eq_unbOperatorB_stoneSpectralPVMB [Nontrivial H]
    (A : { A : UnboundedOperator H // A.IsSelfAdjoint }) :
    A.val = BorelPVM.unbOperatorB (stoneSpectralPVMB A) idℂ idℂ_measurable :=
  BorelPVM.eq_unbOperatorB_of_representsBW A.val A.property _
    (BoundedTransformLift.representsBW_lift A.val A.property)

/-- **The generator of the Borel-grade Stone group of `E_A` is `A`.** -/
theorem generator_stoneGroupB_stoneSpectralPVMB [Nontrivial H]
    (A : { A : UnboundedOperator H // A.IsSelfAdjoint }) :
    (BorelPVM.stoneGroupB (stoneSpectralPVMB A)).generator = A.val := by
  rw [BorelPVM.generator_stoneGroupB]
  exact (val_eq_unbOperatorB_stoneSpectralPVMB A).symm

/-- **The Stone bijection at Borel grade**: self-adjoint operators `≃` strongly continuous
one-parameter unitary groups, `A ↦ e^{itA} := ∫ e^{itλ} dE_A(λ)`, inverse `G ↦ generator G`. -/
noncomputable def stonesEquivB [Nontrivial H] :
    { A : UnboundedOperator H // A.IsSelfAdjoint } ≃ StronglyContUnitaryGroup H where
  toFun A := BorelPVM.stoneGroupB (stoneSpectralPVMB A)
  invFun G := ⟨G.generator, stones_theorem_reverse G⟩
  left_inv A := Subtype.ext (generator_stoneGroupB_stoneSpectralPVMB A)
  right_inv G := StronglyContUnitaryGroup.eq_of_generator_eq _ G
    (generator_stoneGroupB_stoneSpectralPVMB ⟨G.generator, stones_theorem_reverse G⟩)

theorem stonesEquivB_apply [Nontrivial H] (A : { A : UnboundedOperator H // A.IsSelfAdjoint }) :
    stonesEquivB A = BorelPVM.stoneGroupB (stoneSpectralPVMB A) := rfl

theorem stonesEquivB_symm_apply [Nontrivial H] (G : StronglyContUnitaryGroup H) :
    (stonesEquivB.symm G).val = G.generator := rfl

/-- The generator of `stonesEquivB A` is `A`. -/
theorem stonesEquivB_generator [Nontrivial H]
    (A : { A : UnboundedOperator H // A.IsSelfAdjoint }) :
    (stonesEquivB A).generator = A.val :=
  generator_stoneGroupB_stoneSpectralPVMB A

/-- **Stone's theorem, bijection form, proved** (the retirement target of
`stones_theorem_bijection_nontrivial_axiom`): on a non-subsingleton Hilbert space there is
an equivalence `Φ` between self-adjoint operators and strongly continuous unitary groups
whose inverse lands in self-adjoint operators and whose forward image of `A` has generator
`A`. -/
theorem stonesBijectionNontrivialProperty_proved (hH : ¬ Subsingleton H) :
    StonesBijectionNontrivialProperty H hH := by
  haveI : Nontrivial H := not_subsingleton_iff_nontrivial.mp hH
  exact ⟨stonesEquivB, fun G => (stonesEquivB.symm G).property, fun A => stonesEquivB_generator A⟩

end StoneBijectionB

/-- **Literal retirement check**: the statement of `stones_theorem_bijection_nontrivial_axiom`
(binders and conclusion copied verbatim from `StonesTheorem.lean`), proved. -/
theorem stones_theorem_bijection_nontrivial_proved
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (_hH : ¬ Subsingleton H) :
    StonesBijectionNontrivialProperty H _hH :=
  stonesBijectionNontrivialProperty_proved _hH

/-! ### Inline checks for (g) -/

section Checks

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- The proved statement has the axiom's type, definitionally. -/
example (hH : ¬ Subsingleton H) : StonesBijectionNontrivialProperty H hH :=
  stones_theorem_bijection_nontrivial_proved hH

/-- The round trip on the group side is the identity. -/
example [Nontrivial H] (G : StronglyContUnitaryGroup H) :
    stonesEquivB (stonesEquivB.symm G) = G := stonesEquivB.apply_symm_apply G

/-- The round trip on the operator side is the identity. -/
example [Nontrivial H] (A : { A : UnboundedOperator H // A.IsSelfAdjoint }) :
    stonesEquivB.symm (stonesEquivB A) = A := stonesEquivB.symm_apply_apply A

/-- Non-degeneracy on `ℂ`: the two distinct groups of the "uniq" unit have distinct
generators, so the operator side of the bijection has at least two inhabitants. -/
example : StronglyContUnitaryGroup.phaseGroup.generator ≠
    StronglyContUnitaryGroup.trivialGroup.generator := fun h =>
  StronglyContUnitaryGroup.phaseGroup_ne_trivialGroup
    (StronglyContUnitaryGroup.eq_of_generator_eq _ _ h)

end Checks

end PhysProof

#print axioms PhysProof.stonesEquivB
#print axioms PhysProof.stonesEquivB_generator
#print axioms PhysProof.stonesBijectionNontrivialProperty_proved
#print axioms PhysProof.stones_theorem_bijection_nontrivial_proved

/-! ## SKEPTIC S2 / S3 — Dirac sign convention and non-degeneracy -/

namespace PhysProof
namespace BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- S2: at the Dirac PVM `δ_a` the Stone operator is multiplication by `e^{ita}`. -/
theorem stoneOpB_dirac_apply (a t : ℝ) (x : H) :
    stoneOpB (dirac a) t x = expFun t a • x := by
  refine ext_inner_left ℂ fun y => ?_
  rw [stoneOpB, offDiagOpB_inner, offDiagIntegralB_dirac, inner_smul_right]

/-- The difference quotient of the Dirac group at `x` is `q_t(a) • x`, which tends to `a • x`. -/
theorem tendsto_diffQuot_dirac (a : ℝ) (x : H) :
    Filter.Tendsto
      (fun t : ℝ => ((t : ℂ) * Complex.I)⁻¹ • (((stoneGroupB (dirac a)).U t).toClm x - x))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds ((a : ℂ) • x)) := by
  have h : ∀ t : ℝ, ((t : ℂ) * Complex.I)⁻¹ • (((stoneGroupB (dirac a)).U t).toClm x - x)
      = stoneQuotFun t a • x := by
    intro t
    rw [stoneGroupB_U_toClm, stoneOpB_dirac_apply]
    simp only [stoneQuotFun, ← smul_smul, sub_smul, one_smul]
  simp only [h]
  exact (stoneQuotFun_tendsto a).smul_const x

theorem mem_generator_domain_dirac (a : ℝ) (x : H) :
    x ∈ (stoneGroupB (dirac a)).generator.domain :=
  ⟨(a : ℂ) • x, tendsto_diffQuot_dirac a x⟩

/-- **S2 headline**: the generator of the Dirac Stone group `t ↦ e^{ita}` is `a · id`
(sign: `+a`, matching `U(t) = e^{itA}`). -/
theorem generator_stoneGroupB_dirac_apply (a : ℝ) (x : H) :
    (stoneGroupB (dirac a)).generator.toFun ⟨x, mem_generator_domain_dirac a x⟩ = (a : ℂ) • x :=
  tendsto_nhds_unique (mem_generator_domain_dirac a x).choose_spec (tendsto_diffQuot_dirac a x)

/-- Cross-check between the two calculi: the Borel unbounded calculus at `idℂ` on `δ_a`
is `a · id` too (through the deliverable's identification). -/
theorem unbOpB_dirac_idℂ_apply (a : ℝ) (x : H) :
    unbOpB (dirac a) idℂ idℂ_measurable x = (a : ℂ) • x := by
  have hx : x ∈ unbDomainB (dirac a) idℂ :=
    mem_unbDomainB_idℂ_of_mem_generator_domain _ (mem_generator_domain_dirac a x)
  rw [← generator_stoneGroupB_apply (dirac a) (mem_generator_domain_dirac a x) hx,
    generator_stoneGroupB_dirac_apply]

/-- Concrete instance on `H = ℂ`, `a = 1`, `x = 1`: the group is `e^{it}` and the generator
sends `1 ↦ 1` (NOT `-1`). -/
example (t : ℝ) : stoneOpB (dirac 1 : BorelPVM ℂ) t 1 = Complex.exp (Complex.I * t) := by
  rw [stoneOpB_dirac_apply]; simp [expFun]

example : (stoneGroupB (dirac 1 : BorelPVM ℂ)).generator.toFun ⟨1, mem_generator_domain_dirac 1 1⟩
    = 1 := by
  rw [generator_stoneGroupB_dirac_apply]; simp

/-- Sign discrimination, kernel-checked: the generator value at `a = 1` is not `-1`. -/
theorem generator_dirac_one_ne_neg :
    (stoneGroupB (dirac 1 : BorelPVM ℂ)).generator.toFun ⟨1, mem_generator_domain_dirac 1 1⟩
      ≠ -1 := by
  rw [generator_stoneGroupB_dirac_apply]; norm_num

/-- S3: the Dirac Stone groups at `1` and `2` differ on `ℂ`: at `t = π` they send `1` to
`-1` and to `1`. -/
theorem stoneGroupB_dirac_one_ne_two :
    stoneGroupB (dirac 1 : BorelPVM ℂ) ≠ stoneGroupB (dirac 2) := by
  intro h
  have hπ := congrArg (fun G : StronglyContUnitaryGroup ℂ => (G.U Real.pi).toClm 1) h
  simp only [stoneGroupB_U_toClm, stoneOpB_dirac_apply, expFun] at hπ
  have h1 : Complex.exp (Complex.I * (Real.pi : ℂ) * ((1 : ℝ) : ℂ)) = -1 := by
    rw [Complex.ofReal_one, mul_one, mul_comm, Complex.exp_pi_mul_I]
  have h2 : Complex.exp (Complex.I * (Real.pi : ℂ) * ((2 : ℝ) : ℂ)) = 1 := by
    rw [show Complex.I * (Real.pi : ℂ) * ((2 : ℝ) : ℂ) = 2 * Real.pi * Complex.I by
      push_cast; ring, Complex.exp_two_pi_mul_I]
  rw [h1, h2] at hπ
  norm_num at hπ

/-- The self-adjoint operator `∫ λ dδ_a(λ)` (`= a · id`), as an element of the domain of `Φ`. -/
noncomputable def diracOpB (a : ℝ) : { A : UnboundedOperator H // A.IsSelfAdjoint } :=
  ⟨unbOperatorB (dirac a) idℂ idℂ_measurable, unbOperatorB_isSelfAdjoint _ _ _ idℂ_real⟩

/-- `Φ (∫ λ dδ_a) = (t ↦ e^{ita})`: the forward map at a Dirac operator is the Dirac Stone
group, by group-from-generator uniqueness. -/
theorem stonesEquivB_diracOpB [Nontrivial H] (a : ℝ) :
    stonesEquivB (diracOpB (H := H) a) = stoneGroupB (dirac a) :=
  StronglyContUnitaryGroup.eq_of_generator_eq _ _ (by
    rw [stonesEquivB_generator, generator_stoneGroupB]; rfl)

/-- **S3 headline**: `Φ` is not constant on `ℂ` — the Dirac operators at `1` and `2` (i.e.
`id` and `2·id`) have different groups. -/
theorem stonesEquivB_diracOpB_one_ne_two :
    stonesEquivB (diracOpB (H := ℂ) 1) ≠ stonesEquivB (diracOpB 2) := by
  rw [stonesEquivB_diracOpB, stonesEquivB_diracOpB]
  exact stoneGroupB_dirac_one_ne_two

theorem diracOpB_one_ne_two : diracOpB (H := ℂ) 1 ≠ diracOpB 2 :=
  fun h => stonesEquivB_diracOpB_one_ne_two (congrArg _ h)

/-- `diracOpB 1` is the identity operator (tree lemma), so the pair really is `id` vs `2·id`. -/
example : (diracOpB (H := H) 1).val = UnboundedOperator.idOp :=
  idOp_eq_unbOperatorB_dirac_one.symm

theorem stonesEquivB_not_constant :
    ∃ A B : { A : UnboundedOperator ℂ // A.IsSelfAdjoint }, stonesEquivB A ≠ stonesEquivB B :=
  ⟨_, _, stonesEquivB_diracOpB_one_ne_two⟩

/-- Any `Φ` satisfying the property's third clause is THE Stone map (uniqueness of `Φ`). -/
theorem stone_map_unique (Φ Φ' : { A : UnboundedOperator H // A.IsSelfAdjoint } ≃
      StronglyContUnitaryGroup H)
    (h : ∀ A, (Φ A).generator = A.val) (h' : ∀ A, (Φ' A).generator = A.val) : Φ = Φ' :=
  Equiv.ext fun A => StronglyContUnitaryGroup.generator_injective (by rw [h, h'])

end BorelPVM
end PhysProof

#print axioms PhysProof.BorelPVM.stoneOpB_dirac_apply
#print axioms PhysProof.BorelPVM.generator_stoneGroupB_dirac_apply
#print axioms PhysProof.BorelPVM.unbOpB_dirac_idℂ_apply
#print axioms PhysProof.BorelPVM.generator_dirac_one_ne_neg
#print axioms PhysProof.BorelPVM.stoneGroupB_dirac_one_ne_two
#print axioms PhysProof.BorelPVM.stonesEquivB_diracOpB
#print axioms PhysProof.BorelPVM.stonesEquivB_diracOpB_one_ne_two
#print axioms PhysProof.BorelPVM.stonesEquivB_not_constant
#print axioms PhysProof.BorelPVM.stone_map_unique

/-! ## SKEPTIC S4 / S6 — statement identity with the axiom, binders, shadowing -/

set_option pp.universes true in
#check @PhysProof.stones_theorem_bijection_nontrivial_axiom
set_option pp.universes true in
#check @PhysProof.stones_theorem_bijection_nontrivial_proved

universe u

namespace PhysProof

/-- The proved theorem inhabits the axiom's exact type (defeq, same universe). -/
theorem proved_has_axiom_type : type_of% @stones_theorem_bijection_nontrivial_axiom.{u} :=
  @stones_theorem_bijection_nontrivial_proved.{u}

/-- The two constants are equal (proof irrelevance requires their types to agree). -/
example : @stones_theorem_bijection_nontrivial_axiom.{u}
    = @stones_theorem_bijection_nontrivial_proved.{u} := rfl

/-- Axiom's binders copied verbatim, body the proved theorem. -/
theorem axiom_statement_from_proved
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (_hH : ¬ Subsingleton H) :
    StonesBijectionNontrivialProperty H _hH :=
  stones_theorem_bijection_nontrivial_proved _hH

/-- The tree's downstream API on the property accepts the proved witness. -/
noncomputable def consumer_equiv_check {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (hH : ¬ Subsingleton H) :
    { A : UnboundedOperator H // A.IsSelfAdjoint } ≃ StronglyContUnitaryGroup H :=
  (stonesBijectionNontrivialProperty_proved hH).equiv

end PhysProof

#print axioms PhysProof.proved_has_axiom_type

/-! ### S6 — binders of the load-bearing declarations -/
#check @PhysProof.stonesEquivB
#check @PhysProof.stoneSpectralPVMB
#check @PhysProof.BorelPVM.stoneGroupB
#check @PhysProof.BorelPVM.generator_stoneGroupB
#check @PhysProof.StronglyContUnitaryGroup.eq_of_generator_eq
#check @PhysProof.BoundedTransformLift.spectralBorelPVMUnbounded
#check @PhysProof.BoundedTransformLift.representsBW_lift
#check @PhysProof.stones_theorem_reverse
#print axioms PhysProof.stones_theorem_reverse
#print axioms PhysProof.BoundedTransformLift.representsBW_lift
#print axioms PhysProof.BorelPVM.eq_unbOperatorB_of_representsBW
#print axioms PhysProof.StronglyContUnitaryGroup.generator_isSymmetric


/-! ## SKEPTIC S5 — kernel refutation of the generator-identity mutant -/

namespace PhysProof
namespace BorelPVM

theorem negℂ_measurable : Measurable fun t : ℝ => -(t : ℂ) := Complex.measurable_ofReal.neg

/-- The mutated generator identity (symbol `-λ` instead of `λ`) is FALSE: refuted on `H = ℂ`
at `E = δ₁`, where the generator sends `1 ↦ 1` but `∫ (−λ) dδ₁` sends `1 ↦ −1`. -/
theorem generator_stoneGroupB_MUT_refuted :
    ¬ (∀ E : BorelPVM ℂ, (stoneGroupB E).generator
        = unbOperatorB E (fun t : ℝ => -(t : ℂ)) negℂ_measurable) := by
  intro hmut
  have h := hmut (dirac 1)
  rw [generator_stoneGroupB] at h
  have hx : (1 : ℂ) ∈ unbDomainB (dirac 1) idℂ :=
    mem_unbDomainB_idℂ_of_mem_generator_domain _ (mem_generator_domain_dirac 1 1)
  have hg : ((1 : ℂ), unbOpB (dirac 1) idℂ idℂ_measurable 1)
      ∈ (unbOperatorB (dirac 1) idℂ idℂ_measurable).graph := ⟨⟨1, hx⟩, rfl⟩
  rw [h] at hg
  obtain ⟨⟨z, hz⟩, hzx⟩ := hg
  have hz1 : z = 1 := congrArg Prod.fst hzx
  have hval : unbOpB (dirac 1) (fun t : ℝ => -(t : ℂ)) negℂ_measurable z
      = unbOpB (dirac 1) idℂ idℂ_measurable 1 := congrArg Prod.snd hzx
  rw [unbOpB_dirac_idℂ_apply] at hval
  have hin := inner_unbOpB (dirac 1) (fun t : ℝ => -(t : ℂ)) negℂ_measurable hz hz
  rw [hval, offDiagIntegralB_dirac, hz1, inner_smul_right] at hin
  have h0 : @inner ℂ ℂ _ (1 : ℂ) 1 = 0 := by
    simp only [Complex.ofReal_one, one_mul, neg_one_mul] at hin
    linear_combination hin / 2
  exact one_ne_zero (inner_self_eq_zero.mp h0)

end BorelPVM
end PhysProof

#print axioms PhysProof.BorelPVM.generator_stoneGroupB_MUT_refuted

/-! ## SKEPTIC S5 — kernel refutations of the uniqueness mutants -/

namespace PhysProof.StronglyContUnitaryGroup

/-- MUTANT A refuted: not all groups on `ℂ` are equal. -/
theorem eq_of_generator_eq_MUT_refuted : ¬ (∀ G₁ G₂ : StronglyContUnitaryGroup ℂ, G₁ = G₂) :=
  fun h => phaseGroup_ne_trivialGroup (h _ _)

/-- The trivial group's generator has full domain (the quotient is identically `0`). -/
theorem trivialGroup_generator_domain_eq_top : trivialGroup.generator.domain = ⊤ := by
  ext x
  simp only [Submodule.mem_top, iff_true]
  refine ⟨0, ?_⟩
  have h : ∀ t : ℝ, ((t : ℂ) * Complex.I)⁻¹ • ((trivialGroup.U t).toClm x - x) = 0 := by
    intro t; simp [trivialGroup, UnitaryOp.one]
  simp only [h]
  exact tendsto_const_nhds

/-- The phase group's generator has full domain (the quotient is `q_t(1) • x → x`). -/
theorem phaseGroup_generator_domain_eq_top : phaseGroup.generator.domain = ⊤ := by
  ext x
  simp only [Submodule.mem_top, iff_true]
  refine ⟨((1 : ℝ) : ℂ) • x, ?_⟩
  have h : ∀ t : ℝ, ((t : ℂ) * Complex.I)⁻¹ • ((phaseGroup.U t).toClm x - x)
      = stoneQuotFun t 1 • x := by
    intro t
    have he : Complex.exp ((t : ℂ) * Complex.I) = expFun t 1 := by
      unfold expFun; push_cast; ring_nf
    simp only [phaseGroup, phaseUnitary, ContinuousLinearMap.smul_apply,
      ContinuousLinearMap.id_apply, he, stoneQuotFun, ← smul_smul, sub_smul, one_smul]
  simp only [h]
  exact (stoneQuotFun_tendsto 1).smul_const x

/-- MUTANT B refuted: domain agreement of the generators does NOT force group equality —
the phase group and the trivial group on `ℂ` both have generator domain `⊤` and differ. -/
theorem eq_of_generator_domain_eq_MUT_refuted :
    ¬ (∀ G₁ G₂ : StronglyContUnitaryGroup ℂ,
        G₁.generator.domain = G₂.generator.domain → G₁ = G₂) :=
  fun h => phaseGroup_ne_trivialGroup (h _ _ (by
    rw [phaseGroup_generator_domain_eq_top, trivialGroup_generator_domain_eq_top]))

end PhysProof.StronglyContUnitaryGroup

#print axioms PhysProof.StronglyContUnitaryGroup.eq_of_generator_eq_MUT_refuted
#print axioms PhysProof.StronglyContUnitaryGroup.eq_of_generator_domain_eq_MUT_refuted

/-! ## Rule-6 mutation control: the sign-flipped skeptic headline is kernel-refuted -/

namespace PhysProof
namespace BorelPVM

/-- The mutant `generator (e^{itδ_a}) = (−a)·id` is FALSE: at `a = 1`, `x = 1` on `ℂ` it
would give `1 = -1`. -/
theorem generator_stoneGroupB_dirac_apply_MUT_refuted :
    ¬ (∀ (a : ℝ) (x : ℂ),
        (stoneGroupB (dirac a)).generator.toFun ⟨x, mem_generator_domain_dirac a x⟩
          = ((-a : ℝ) : ℂ) • x) := by
  intro hmut
  have h := hmut 1 1
  rw [generator_stoneGroupB_dirac_apply] at h
  norm_num at h

end BorelPVM
end PhysProof

/-! ## Skeptic headline axioms -/
#print axioms PhysProof.BorelPVM.generator_stoneGroupB_dirac_apply
#print axioms PhysProof.BorelPVM.stonesEquivB_diracOpB
#print axioms PhysProof.BorelPVM.stonesEquivB_diracOpB_one_ne_two
#print axioms PhysProof.BorelPVM.stone_map_unique
#print axioms PhysProof.proved_has_axiom_type
#print axioms PhysProof.axiom_statement_from_proved
#print axioms PhysProof.BorelPVM.generator_stoneGroupB_MUT_refuted
#print axioms PhysProof.StronglyContUnitaryGroup.eq_of_generator_eq_MUT_refuted
#print axioms PhysProof.StronglyContUnitaryGroup.eq_of_generator_domain_eq_MUT_refuted
#print axioms PhysProof.BorelPVM.generator_stoneGroupB_dirac_apply_MUT_refuted
