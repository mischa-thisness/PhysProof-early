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

#print axioms norm_offDiagOpB_sub_unbOpB_sq
#print axioms stoneGroupB
#print axioms stoneGroupB_U_toClm_eq_offDiagOpB
#print axioms stoneGroupB_U_toClm_eq_offDiagOpB'
#print axioms norm_stoneGroupB_apply_sub_unbOpB_sq
#print axioms norm_stoneOpB_sub_sq
#print axioms stoneOpB_strong_continuity

end BorelPVM
end PhysProof
