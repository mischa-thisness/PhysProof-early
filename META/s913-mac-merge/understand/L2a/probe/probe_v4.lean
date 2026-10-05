import PhysProof.Analysis.UnboundedOperator.StonesTheorem
import PhysProof.Util.AxiomCarriers

/-! PROBE L2a v4 — final/Stones.append.lean, byte-for-byte, on top of OURS' compiled StonesTheorem,
followed by the Stone-related root assertions of THEIRS' PhysProof.lean (lines 868, 886-905). -/

noncomputable section

namespace PhysProof

open scoped InnerProductSpace ComplexConjugate
open MeasureTheory intervalIntegral

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

-- PROBE-ONLY: verbatim copy of OURS 1304-1362 (`exp_diff_quot_tendsto` is private in the file).

/-- The exponential difference quotient (e^{iαt} - 1)/(it) converges to α as t → 0.

This is the key pointwise convergence underlying Stone's theorem: the spectral
integrand (e^{iλt}-1)/(it) converges to λ for each λ. Combined with the
dominated bound |(e^{iλt}-1)/(it)| ≤ |λ|, this gives PVM convergence.

The proof uses the derivative of t ↦ exp(iαt) at t=0, which is iα. -/
private theorem exp_diff_quot_tendsto (α : ℝ) :
    Filter.Tendsto (fun t : ℝ => (Complex.exp (Complex.I * (t : ℂ) * (α : ℂ)) - 1) /
      (Complex.I * (t : ℂ)))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds (α : ℂ)) := by
  -- The derivative of f(t) = exp(iαt) at t=0 is iα
  -- So the slope (f(t) - f(0))/t → iα, and dividing by i gives → α
  set f : ℝ → ℂ := fun t => Complex.exp (Complex.I * (t : ℂ) * (α : ℂ))
  have hf0 : f 0 = 1 := by simp [f, Complex.exp_zero]
  -- Derivative: f'(t) = iα · exp(iαt), so f'(0) = iα · 1 = iα
  have hderiv : HasDerivAt f (Complex.I * (α : ℂ)) 0 := by
    -- g(t) = I * t * α has derivative I * α at any point
    have h1 : HasDerivAt (fun t : ℝ => Complex.I * (t : ℂ) * (α : ℂ))
        (Complex.I * 1 * (α : ℂ)) 0 := by
      apply HasDerivAt.mul_const
      exact (hasDerivAt_id (0 : ℝ)).ofReal_comp.const_mul Complex.I
    rw [mul_one] at h1
    -- exp(g(t)) has derivative exp(g(0)) * g'(0) = exp(0) * (I*α) = I*α
    have h2 := (Complex.hasDerivAt_exp (Complex.I * (0 : ℝ) * (α : ℂ))).comp 0 h1
    simp only [Complex.ofReal_zero, mul_zero, zero_mul, Complex.exp_zero, one_mul] at h2
    exact h2
  -- slope f 0 t = (f(t) - f(0))/(t - 0) = (f(t) - 1)/t → iα
  have hslope : Filter.Tendsto (fun t : ℝ => (f t - 1) / ((t : ℂ)))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds (Complex.I * (α : ℂ))) := by
    have h := hasDerivAt_iff_tendsto_slope.mp hderiv
    apply h.congr
    intro t
    simp only [slope, vsub_eq_sub, sub_zero, hf0]
    -- Goal: t⁻¹ • (f t - 1) = (f t - 1) / ↑t
    -- The LHS is ℝ-scalar action: (t⁻¹ : ℝ) • (v : ℂ)
    -- The RHS is ℂ-division: (v : ℂ) / (↑t : ℂ)
    change (t⁻¹ : ℝ) • (f t - 1) = (f t - 1) / ((t : ℝ) : ℂ)
    simp only [Complex.real_smul, div_eq_mul_inv, Complex.ofReal_inv, mul_comm]
  -- (f(t)-1)/(it) = (-I) · (f(t)-1)/t
  -- So multiply hslope by (-I) to get Tendsto of (-I)·(f(t)-1)/t,
  -- then use congr to switch to (f(t)-1)/(it).
  have hfactor : ∀ t : ℝ, t ≠ 0 →
      (f t - 1) / (Complex.I * (t : ℂ)) =
      (-Complex.I) * ((f t - 1) / ((t : ℂ))) := by
    intro t ht
    rw [div_eq_mul_inv, mul_inv_rev, ← mul_assoc, Complex.inv_I, div_eq_mul_inv]
    ring
  -- Step 1: (-I) · hslope → (-I)(I·α) = α
  have hscaled : Filter.Tendsto (fun t : ℝ => (-Complex.I) * ((f t - 1) / ((t : ℂ))))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds ((-Complex.I) * (Complex.I * (α : ℂ)))) :=
    hslope.const_mul (-Complex.I)
  -- Step 2: (-I)(I·α) = α
  rw [show (-Complex.I) * (Complex.I * (α : ℂ)) = (α : ℂ) from by
    rw [← mul_assoc]; simp [Complex.I_mul_I]] at hscaled
  -- Step 3: Use congr' to switch from (-I)·(f(t)-1)/t to (f(t)-1)/(it)
  exact hscaled.congr' (eventually_nhdsWithin_of_forall fun t ht =>
    (hfactor t ht).symm)

/-! ## The Mac line's Borel-grade Stone construction (sessions 913m, 914m)

Sessions 913m and 914m of the Mac seat (commits `68b72f3cb`, `3af4a3c40` on the sourcehut line)
retired `stones_theorem_bijection_nontrivial_axiom` independently of section `StonePortB` above.
The two lines were merged with main's declarations canonical. This section carries every
declaration of the Mac line that main lacked, under the Mac line's names and with its proofs, and
ties each object to main's.

* **The same objects.** `BorelPVM.expOp` and `BorelPVM.unitaryGroup` ARE `BorelPVM.stoneOpB` and
  `BorelPVM.stoneGroupB` (`expOp_eq_stoneOpB`, `unitaryGroup_eq_stoneGroupB`, both `rfl`), so the
  `expOp_*` lemmas, `unitaryGroup_quotient_tendsto` and `mem_unitaryGroup_generator_domain` have
  the statements of main's `stoneOpB_*`, `tendsto_stoneGroupB_diffQuot` and
  `generator_stoneGroupB_domain`. `stoneQuotFun_L2` is main's measure-generic
  `stoneQuotFun_L2_tendsto` at the scalar spectral measure; `unitaryGroup_quotient_eq` is main's
  `stoneGroupB_diffQuot_eq_offDiagOpB` with another proof of the symbol bound;
  `StronglyContUnitaryGroup.hasDerivAt_apply` has the statement of `hasDerivAt_orbit`;
  `stones_theorem_forward_nativeBorel` is the existential form of `stonesEquivB_generator`.
  Each identification is checked below.
* **Content main lacked.** `BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2` (scalar `L²` convergence of
  the symbols gives strong convergence of the bounded calculus to the unbounded one);
  `UnboundedOperator.IsSelfAdjoint.eq_of_symmetric_extension` (a self-adjoint operator has no
  proper symmetric extension), and through it a second proof of the generator identification:
  `BorelPVM.unitaryGroup_generator` obtains the inclusion of the generator's domain in the
  second-moment domain from maximality, where `BorelPVM.generator_stoneGroupB` uses Fatou;
  `StronglyContUnitaryGroup.hasDerivAt_apply_generator` (the orbit equation with derivative
  `i A (U(t) x)`).
* **Controls.** On the private scalar phase groups `scalarPhaseGroup a` (`U(t) = e^{iat}` on `ℂ`):
  `StronglyContUnitaryGroup.exists_generator_domain_eq_and_ne` (equal generator DOMAINS do not
  determine the group) and `exists_full_domain_nonzero_generator` (the generator of `e^{it}` sends
  `1` to `1`: sign convention). `scalarPhaseGroup 0` and `scalarPhaseGroup 1` are main's
  `trivialGroup` and `phaseGroup`.

Both lines declared `StronglyContUnitaryGroup.eq_of_generator_eq`, `generator_injective` and
`BorelPVM.norm_offDiagOpB_sub_unbOpB_sq` with the same statement; main's declarations stand. The
last has main's argument order, which is the one edit to the Mac text in this section (inside
`offDiagOpB_tendsto_unbOpB_of_L2`, which the Mac line kept in `BorelGradeUnbounded.lean` and which
lives here because main's `norm_offDiagOpB_sub_unbOpB_sq` does). The Mac line's proofs of
uniqueness and of the bijection are kept as kernel-checked `example`s at the end. -/

section StoneNativeBorelMac

/-! ### The orbit equation on the generator domain (Mac session 913m) -/

namespace StronglyContUnitaryGroup

/-- A state in the generator domain has a differentiable orbit, with velocity
`i U(t) A x`. The factor `i` comes from the defining quotient `(U(h)x - x)/(ih)`.
Only the group law, strong continuity, and that quotient limit are used.

This is the time-evolution equation on the domain of the Hamiltonian; no
boundedness of the generator is assumed. Reference: Reed & Simon I, VIII.8. -/
theorem hasDerivAt_apply (G : StronglyContUnitaryGroup H)
    (x : G.generator.domain) (t : ℝ) :
    HasDerivAt (fun s : ℝ => (G.U s).toClm (x : H))
      (Complex.I • (G.U t).toClm (G.generator.toFun x)) t := by
  apply hasDerivAt_iff_tendsto_slope_zero.mpr
  have hlim := ((G.U t).toClm.continuous.tendsto _).comp
    (x.property.choose_spec.const_smul Complex.I)
  have heq : ∀ s : ℝ,
      s⁻¹ • ((G.U (t + s)).toClm (x : H) - (G.U t).toClm (x : H)) =
      (G.U t).toClm (Complex.I • (((s : ℂ) * Complex.I)⁻¹ •
        ((G.U s).toClm (x : H) - (x : H)))) := by
    intro s
    rw [G.map_add, ContinuousLinearMap.comp_apply, ← map_sub]
    rw [← (G.U t).toClm.map_smul_of_tower]
    congr 1
    rw [smul_smul, mul_inv_rev, ← mul_assoc, mul_inv_cancel₀ Complex.I_ne_zero, one_mul]
    rw [← Complex.ofReal_inv, Complex.coe_smul]
  simp_rw [heq]
  simpa only [Function.comp_def, map_smul] using hlim

/-- The orbit derivative is `i A (U(t)x)`, with domain invariance providing the
domain witness. This form of the evolution equation permits comparison of
different groups with the same generator. Reference: Reed & Simon I, VIII.8. -/
theorem hasDerivAt_apply_generator (G : StronglyContUnitaryGroup H)
    (x : G.generator.domain) (t : ℝ) :
    HasDerivAt (fun s : ℝ => (G.U s).toClm (x : H))
      (Complex.I • G.generator.toFun
        ⟨(G.U t).toClm (x : H), G.generator_domain_invariant t x x.property⟩) t := by
  rw [G.generator_commutes_value]
  exact G.hasDerivAt_apply x t

#check @hasDerivAt_apply
#check @hasDerivAt_apply_generator
#check @eq_of_generator_eq
#check @generator_injective

end StronglyContUnitaryGroup

/-! ### Concrete controls for generator uniqueness

The scalar phase motions on the nontrivial Hilbert space `ℂ` certify that the
hypotheses are inhabited, check the generator sign, and refute the weakened
claim that equal domains alone determine the group. These controls are local
constructions; they do not use the full Stone bijection.
-/

private def scalarPhaseGroup (a : ℝ) : StronglyContUnitaryGroup ℂ where
  U t := {
    toClm := expFun t a • ContinuousLinearMap.id ℂ ℂ
    inner_preserving := by
      intro x y
      change inner ℂ (expFun t a • x) (expFun t a • y) = inner ℂ x y
      rw [inner_smul_left, inner_smul_right, ← mul_assoc]
      have h := congr_fun (expFun_conj_mul t) a
      change starRingEnd ℂ (expFun t a) * expFun t a = 1 at h
      rw [h, one_mul]
    surjective := by
      intro y
      refine ⟨expFun (-t) a • y, ?_⟩
      change expFun t a • (expFun (-t) a • y) = y
      rw [smul_smul]
      have h := congr_fun (expFun_mul t (-t)) a
      change expFun t a * expFun (-t) a = expFun (t + -t) a at h
      rw [h, add_neg_cancel, expFun_zero, one_smul]
  }
  map_zero := by
    apply UnitaryOp.ext'
    change expFun 0 a • ContinuousLinearMap.id ℂ ℂ = ContinuousLinearMap.id ℂ ℂ
    rw [expFun_zero, one_smul]
  map_add s t := by
    apply ContinuousLinearMap.ext
    intro z
    change expFun (s + t) a • z = expFun s a • (expFun t a • z)
    rw [smul_smul]
    have h := congr_fun (expFun_mul s t) a
    change expFun s a * expFun t a = expFun (s + t) a at h
    rw [h]
  strong_continuity := by
    intro z
    change Continuous (fun t : ℝ => Complex.exp (Complex.I * (t : ℂ) * (a : ℂ)) • z)
    exact (Complex.continuous_exp.comp
      ((continuous_const.mul Complex.continuous_ofReal).mul_const (a : ℂ))).smul continuous_const

private theorem scalarPhaseGroup_quotient (a : ℝ) (z : ℂ) :
    Filter.Tendsto
      (fun t : ℝ => ((t : ℂ) * Complex.I)⁻¹ •
        (((scalarPhaseGroup a).U t).toClm z - z))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds ((a : ℂ) * z)) := by
  apply ((exp_diff_quot_tendsto a).mul_const z).congr
  intro t
  change (Complex.exp (Complex.I * (t : ℂ) * (a : ℂ)) - 1) /
      (Complex.I * (t : ℂ)) * z =
    ((t : ℂ) * Complex.I)⁻¹ *
      (Complex.exp (Complex.I * (t : ℂ) * (a : ℂ)) * z - z)
  rw [div_eq_mul_inv, mul_comm (t : ℂ) Complex.I]
  ring

private theorem scalarPhaseGroup_mem_domain (a : ℝ) (z : ℂ) :
    z ∈ (scalarPhaseGroup a).generator.domain :=
  ⟨(a : ℂ) * z, scalarPhaseGroup_quotient a z⟩

private theorem scalarPhaseGroup_generator_apply (a : ℝ) (z : ℂ) :
    (scalarPhaseGroup a).generator.toFun ⟨z, scalarPhaseGroup_mem_domain a z⟩ =
      (a : ℂ) * z := by
  exact tendsto_nhds_unique (scalarPhaseGroup_mem_domain a z).choose_spec
    (scalarPhaseGroup_quotient a z)

private theorem scalarPhaseGroup_domain (a : ℝ) :
    (scalarPhaseGroup a).generator.domain = ⊤ := by
  apply top_unique
  intro z _
  exact scalarPhaseGroup_mem_domain a z

private theorem scalarPhaseGroup_zero_ne_one : scalarPhaseGroup 0 ≠ scalarPhaseGroup 1 := by
  intro h
  have h' := congr_arg (fun G : StronglyContUnitaryGroup ℂ => (G.U Real.pi).toClm 1) h
  have hexp : Complex.exp (Complex.I * (Real.pi : ℂ)) = -1 := by
    rw [mul_comm]
    exact Complex.exp_pi_mul_I
  norm_num [scalarPhaseGroup, expFun, hexp] at h'

/-- Equal generator domains alone do not determine the motion: the stationary
and unit-speed scalar phase groups both have domain `ℂ`, but differ at `t = π`.
This is a concrete control for the value-agreement hypothesis in uniqueness. -/
theorem StronglyContUnitaryGroup.exists_generator_domain_eq_and_ne :
    ∃ G K : StronglyContUnitaryGroup ℂ,
      G.generator.domain = K.generator.domain ∧ G ≠ K := by
  exact ⟨scalarPhaseGroup 0, scalarPhaseGroup 1,
    (scalarPhaseGroup_domain 0).trans (scalarPhaseGroup_domain 1).symm,
    scalarPhaseGroup_zero_ne_one⟩

/-- A nontrivial instance of the uniqueness hypotheses: scalar phase evolution
on `ℂ` has full generator domain, and its generator sends the vector `1` to `1`.
The generator sign convention and the nonzero carrier are checked concretely. -/
theorem StronglyContUnitaryGroup.exists_full_domain_nonzero_generator :
    ∃ (G : StronglyContUnitaryGroup ℂ) (hx : (1 : ℂ) ∈ G.generator.domain),
      G.generator.domain = ⊤ ∧ G.generator.toFun ⟨1, hx⟩ = 1 := by
  refine ⟨scalarPhaseGroup 1, scalarPhaseGroup_mem_domain 1 1, scalarPhaseGroup_domain 1, ?_⟩
  simpa using scalarPhaseGroup_generator_apply 1 1

example : (scalarPhaseGroup 1).generator.toFun ⟨(1 : ℂ), scalarPhaseGroup_mem_domain 1 1⟩ = 1 := by
  simpa using scalarPhaseGroup_generator_apply 1 1

-- Positive control: identify an arbitrary evolution from its scalar generator.
-- This invokes uniqueness on concrete operator data, rather than self-equality.
example (G : StronglyContUnitaryGroup ℂ) (a : ℝ)
    (hdom : G.generator.domain = ⊤)
    (hval : ∀ x : G.generator.domain, G.generator.toFun x = (a : ℂ) * (x : ℂ))
    (t : ℝ) (z : ℂ) :
    (G.U t).toClm z = expFun t a * z := by
  have hgen : G.generator = (scalarPhaseGroup a).generator := by
    apply UnboundedOperator.ext
    ext p
    constructor
    · rintro ⟨x, rfl⟩
      refine ⟨⟨(x : ℂ), scalarPhaseGroup_mem_domain a x⟩, ?_⟩
      simp only [hval, scalarPhaseGroup_generator_apply]
    · rintro ⟨x, rfl⟩
      have hx : (x : ℂ) ∈ G.generator.domain := by rw [hdom]; trivial
      refine ⟨⟨(x : ℂ), hx⟩, ?_⟩
      congr 1
      rw [hval]
      exact (scalarPhaseGroup_generator_apply a x).symm
  rw [G.eq_of_generator_eq (scalarPhaseGroup a) hgen]
  rfl

/-! ### Scalar `L²` convergence gives strong convergence (Mac session 914m)

In the Mac line this lemma sat in `BorelGradeUnbounded.lean`, next to its own copy of
`norm_offDiagOpB_sub_unbOpB_sq`; here it follows main's copy (section `StonePortB`). -/

namespace BorelPVM

open Filter

/-- Scalar `L²` convergence to a possibly unbounded symbol gives strong
convergence of the bounded spectral integrals on the symbol's domain. -/
theorem offDiagOpB_tendsto_unbOpB_of_L2 (E : BorelPVM H)
    {ι : Type*} {l : Filter ι} (g : ι → ℝ → ℂ) (C : ι → ℝ)
    (hg : ∀ i, Measurable (g i)) (hgb : ∀ i t, ‖g i t‖ ≤ C i)
    (f : ℝ → ℂ) (hf : Measurable f) {x : H} (hx : x ∈ unbDomainB E f)
    (hL2 : Tendsto (fun i => ∫ t, ‖g i t - f t‖ ^ 2 ∂(scalarPVMMeasureB E x))
      l (nhds 0)) :
    Tendsto (fun i => offDiagOpB E (g i) (hg i) (hgb i) x) l
      (nhds (unbOpB E f hf x)) := by
  rw [tendsto_iff_norm_sub_tendsto_zero]
  have h := (Real.continuous_sqrt.tendsto 0).comp hL2
  simp only [Real.sqrt_zero] at h
  convert h using 1
  funext i
  dsimp only [Function.comp_apply]
  rw [← norm_offDiagOpB_sub_unbOpB_sq E f (g i) hf (hg i) (hgb i) hx,
    Real.sqrt_sq (norm_nonneg _)]

#check @offDiagOpB_tendsto_unbOpB_of_L2
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2

end BorelPVM

/-! ### Stone's construction directly from a Borel PVM

Only Borel sets are used. The bounded calculus supplies the exponential group;
its scalar isometry and dominated convergence identify the generator on the
entire square-integrability domain. Symmetry and self-adjointness give the
reverse inclusion, so the result is equality of operators, including domains.
Reference: Stone's theorem, Theorem 1.1 in Linares's spectral theory notes,
https://w3.impa.br/~linares/teoria-espectral-2020/notes-2020/stone%20theorem.pdf.
-/

namespace BorelPVM

open Filter

/-- The spectral exponential has modulus one at every real spectral value. -/
theorem expFun_norm (t s : ℝ) : ‖expFun t s‖ = 1 := by
  simp [expFun, Complex.norm_exp, Complex.mul_re, Complex.mul_im]

/-- `exp(itA)` constructed from a genuine Borel PVM, with no all-sets extension. -/
noncomputable def expOp (E : BorelPVM H) (t : ℝ) : H →L[ℂ] H :=
  offDiagOpB E (expFun t) (expFun_measurable t) (fun s => (expFun_norm t s).le)

theorem expOp_zero (E : BorelPVM H) : expOp E 0 = 1 := by
  unfold expOp
  rw [offDiagOpB_congr E expFun_zero _ _ measurable_const (fun _ => le_rfl),
    offDiagOpB_one]

theorem expOp_comp (E : BorelPVM H) (s t : ℝ) :
    (expOp E s).comp (expOp E t) = expOp E (s + t) := by
  have hp : ∀ r, ‖expFun t r * expFun s r‖ ≤ 1 := fun r => by
    rw [norm_mul, expFun_norm, expFun_norm, one_mul]
  unfold expOp
  rw [offDiagOpB_mul E _ _ _ _ _ _ ((expFun_measurable t).mul (expFun_measurable s)) hp]
  apply offDiagOpB_congr
  exact (expFun_mul t s).trans (congrArg expFun (add_comm t s))

theorem expOp_adjoint (E : BorelPVM H) (t : ℝ) :
    ContinuousLinearMap.adjoint (expOp E t) = expOp E (-t) := by
  unfold expOp
  rw [offDiagOpB_adjoint]
  exact offDiagOpB_congr E (expFun_conj t) _ _ _ _

theorem expOp_inner_preserving (E : BorelPVM H) (t : ℝ) (x y : H) :
    @inner ℂ H _ (expOp E t x) (expOp E t y) = @inner ℂ H _ x y := by
  rw [← ContinuousLinearMap.adjoint_inner_right, expOp_adjoint]
  change @inner ℂ H _ x (((expOp E (-t)).comp (expOp E t)) y) = _
  rw [expOp_comp, neg_add_cancel, expOp_zero]
  rfl

theorem expOp_surjective (E : BorelPVM H) (t : ℝ) : Function.Surjective (expOp E t) := by
  intro y
  refine ⟨expOp E (-t) y, ?_⟩
  change ((expOp E t).comp (expOp E (-t))) y = y
  rw [expOp_comp, add_neg_cancel, expOp_zero]
  rfl

/-- Strong continuity follows from the scalar spectral isometry and the bound
`|exp(itλ) - exp(isλ)|² ≤ 4`, valid on every vector's finite scalar measure. -/
theorem expOp_strong_continuity (E : BorelPVM H) (x : H) :
    Continuous (fun t => expOp E t x) := by
  rw [continuous_iff_continuousAt]
  intro a
  have hL2 : Tendsto (fun t => ∫ r, ‖expFun t r - expFun a r‖ ^ 2
      ∂(scalarPVMMeasureB E x)) (nhds a) (nhds 0) := by
    have h := tendsto_integral_filter_of_dominated_convergence
      (μ := scalarPVMMeasureB E x) (l := nhds a)
      (F := fun t r => ‖expFun t r - expFun a r‖ ^ 2)
      (f := fun _ => (0 : ℝ)) (bound := fun _ => (4 : ℝ))
      (Eventually.of_forall fun t =>
        (((expFun_measurable t).sub (expFun_measurable a)).norm.pow_const 2).aestronglyMeasurable)
      (Eventually.of_forall fun t => Eventually.of_forall fun r => by
        rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
        have hb : ‖expFun t r - expFun a r‖ ≤ 2 := by
          simpa only [expFun_norm, one_add_one_eq_two] using norm_sub_le (expFun t r) (expFun a r)
        nlinarith [norm_nonneg (expFun t r - expFun a r)])
      (integrable_const 4)
      (Eventually.of_forall fun r => by
        have hc : Continuous (fun t : ℝ => expFun t r) := by unfold expFun; fun_prop
        simpa using (((hc.tendsto a).sub_const (expFun a r)).norm).pow 2)
    simpa using h
  have h := offDiagOpB_tendsto_unbOpB_of_L2 E expFun (fun _ => 1)
    expFun_measurable (fun t r => (expFun_norm t r).le)
    (expFun a) (expFun_measurable a)
    (mem_unbDomainB_of_bounded E (expFun_measurable a) (fun r => (expFun_norm a r).le) x) hL2
  rw [unbOpB_eq_offDiagOpB E (expFun a) (expFun_measurable a)
    (fun r => (expFun_norm a r).le)] at h
  exact h

/-- The strongly continuous spectral evolution of a Borel PVM. -/
noncomputable def unitaryGroup (E : BorelPVM H) : StronglyContUnitaryGroup H where
  U t := ⟨expOp E t, expOp_inner_preserving E t, expOp_surjective E t⟩
  map_zero := UnitaryOp.ext' (expOp_zero E)
  map_add s t := (expOp_comp E s t).symm
  strong_continuity := expOp_strong_continuity E

#check @unitaryGroup

/-- Scalar dominated convergence for the Stone quotient at Borel grade.
The majorant is `4λ²`; its integrability is precisely the operator domain. -/
theorem stoneQuotFun_L2 (E : BorelPVM H) {x : H} (hx : x ∈ unbDomainB E idℂ) :
    Tendsto (fun t => ∫ s, ‖stoneQuotFun t s - idℂ s‖ ^ 2 ∂(scalarPVMMeasureB E x))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds 0) := by
  have hb (t s : ℝ) : ‖stoneQuotFun t s - idℂ s‖ ≤ 2 * |s| := by
    calc ‖stoneQuotFun t s - idℂ s‖ ≤ ‖stoneQuotFun t s‖ + ‖idℂ s‖ := norm_sub_le _ _
      _ ≤ |s| + |s| := by
        simpa [idℂ, Complex.norm_real, Real.norm_eq_abs] using
          add_le_add (stoneQuotFun_norm_le_abs t s) (le_refl ‖idℂ s‖)
      _ = 2 * |s| := by ring
  have hint : Integrable (fun s : ℝ => (2 * |s|) ^ 2) (scalarPVMMeasureB E x) := by
    have hi : Integrable (fun s : ℝ => s ^ 2) (scalarPVMMeasureB E x) := by
      simpa only [mem_unbDomainB, norm_idℂ_sq] using hx
    convert hi.const_mul 4 using 1
    ext s
    rw [mul_pow, sq_abs]
    norm_num
  have h := tendsto_integral_filter_of_dominated_convergence
    (μ := scalarPVMMeasureB E x) (l := nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ)
    (F := fun t s => ‖stoneQuotFun t s - idℂ s‖ ^ 2)
    (f := fun _ => (0 : ℝ)) (bound := fun s => (2 * |s|) ^ 2)
    (Eventually.of_forall fun t =>
      ((((stoneQuotFun_continuous t).sub Complex.continuous_ofReal).norm.pow 2).aestronglyMeasurable))
    (Eventually.of_forall fun t => Eventually.of_forall fun s => by
      rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
      exact pow_le_pow_left₀ (norm_nonneg _) (hb t s) 2)
    hint (Eventually.of_forall fun s => by
      simpa [idℂ] using (((stoneQuotFun_tendsto s).sub_const (s : ℂ)).norm).pow 2)
  simpa using h

theorem unitaryGroup_quotient_eq (E : BorelPVM H) (t : ℝ) (x : H) :
    ((t : ℂ) * Complex.I)⁻¹ • (((unitaryGroup E).U t).toClm x - x) =
      offDiagOpB E (stoneQuotFun t) (stoneQuotFun_continuous t).measurable
        (stoneQuotFun_bdd t).choose_spec x := by
  have hd : ∀ s, ‖expFun t s - (1 : ℂ)‖ ≤ 2 := fun s => by
    simpa only [expFun_norm, norm_one, one_add_one_eq_two] using norm_sub_le (expFun t s) (1 : ℂ)
  have hq : offDiagOpB E (stoneQuotFun t) (stoneQuotFun_continuous t).measurable
      (stoneQuotFun_bdd t).choose_spec = ((t : ℂ) * Complex.I)⁻¹ • (expOp E t - 1) := by
    change offDiagOpB E (fun s => ((t : ℂ) * Complex.I)⁻¹ • (expFun t s - 1)) _ _ = _
    rw [offDiagOpB_const_smul E _ _ ((expFun_measurable t).sub measurable_const) hd _ _]
    rw [offDiagOpB_sub E _ _ (expFun_measurable t) (fun s => (expFun_norm t s).le)
      measurable_const (fun _ => le_rfl) _ hd, offDiagOpB_one]
    rfl
  rw [hq]
  rfl

/-- Difference quotients converge strongly on the full second-moment domain. -/
theorem unitaryGroup_quotient_tendsto (E : BorelPVM H) {x : H}
    (hx : x ∈ unbDomainB E idℂ) :
    Tendsto (fun t : ℝ => ((t : ℂ) * Complex.I)⁻¹ • (((unitaryGroup E).U t).toClm x - x))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds (unbOpB E idℂ idℂ_measurable x)) := by
  have h := offDiagOpB_tendsto_unbOpB_of_L2 E stoneQuotFun
    (fun t => (stoneQuotFun_bdd t).choose) (fun t => (stoneQuotFun_continuous t).measurable)
    (fun t => (stoneQuotFun_bdd t).choose_spec) idℂ idℂ_measurable hx (stoneQuotFun_L2 E hx)
  exact h.congr fun t => (unitaryGroup_quotient_eq E t x).symm

end BorelPVM

/-- A self-adjoint operator has no proper symmetric extension. The graph
argument preserves the entire domain, not just the action on a dense core. -/
theorem UnboundedOperator.IsSelfAdjoint.eq_of_symmetric_extension
    {A B : UnboundedOperator H} (hA : A.IsSelfAdjoint) (hB : B.IsSymmetric)
    (hext : B.IsExtensionOf A) : B = A := by
  have hv : ∀ u : A.domain, ∃ hu : (u : H) ∈ B.domain, B.toFun ⟨u, hu⟩ = A.toFun u := by
    intro u
    obtain ⟨v, h⟩ := hext ⟨u, rfl⟩
    have hfst := congrArg Prod.fst h
    have hsnd := congrArg Prod.snd h
    rcases v with ⟨v, hv⟩
    dsimp at hfst hsnd
    subst v
    exact ⟨hv, hsnd⟩
  apply UnboundedOperator.ext
  apply Set.Subset.antisymm _ hext
  rintro _ ⟨x, rfl⟩
  have hxadj : (x : H) ∈ A.adjointDomain := by
    refine ⟨B.toFun x, fun u => ?_⟩
    obtain ⟨hu, hval⟩ := hv u
    rw [← hval]
    exact (hB x ⟨u, hu⟩).symm
  have hxA : (x : H) ∈ A.domain := by
    change (x : H) ∈ (A.domain : Set H)
    rw [hA.1]
    exact hxadj
  refine ⟨⟨x, hxA⟩, Prod.ext rfl ?_⟩
  apply A.domain_dense.eq_of_inner_left ℂ
  intro v hvA
  obtain ⟨hvB, hval⟩ := hv ⟨v, hvA⟩
  rw [hA.isSymmetric ⟨x, hxA⟩ ⟨v, hvA⟩, ← hval]
  exact (hB x ⟨v, hvB⟩).symm

namespace BorelPVM

/-- The generator of `∫ exp(itλ) dE` is exactly `∫ λ dE`, including its full
square-integrability domain. The inclusion from quotient convergence and the
reverse inclusion from maximal self-adjointness are both proved. -/
theorem unitaryGroup_generator (E : BorelPVM H) :
    (unitaryGroup E).generator = unbOperatorB E idℂ idℂ_measurable := by
  apply (unbOperatorB_isSelfAdjoint E idℂ idℂ_measurable idℂ_real).eq_of_symmetric_extension
    (unitaryGroup E).generator_isSymmetric
  rintro _ ⟨x, rfl⟩
  have hlim := unitaryGroup_quotient_tendsto E x.property
  have hx : (x : H) ∈ (unitaryGroup E).generator.domain := ⟨_, hlim⟩
  refine ⟨⟨x, hx⟩, Prod.ext rfl ?_⟩
  exact tendsto_nhds_unique hx.choose_spec hlim

/-- The generator domain is the genuine finite second-moment domain. -/
theorem mem_unitaryGroup_generator_domain (E : BorelPVM H) (x : H) :
    x ∈ (unitaryGroup E).generator.domain ↔
      Integrable (fun s : ℝ => s ^ 2) (scalarPVMMeasureB E x) := by
  rw [unitaryGroup_generator]
  change x ∈ unbDomainB E idℂ ↔ _
  simp only [mem_unbDomainB, norm_idℂ_sq]

-- Positive control: the Dirac mass at 1 generates the identity operator.
example : (unitaryGroup (dirac 1 : BorelPVM ℂ)).generator = UnboundedOperator.idOp := by
  rw [unitaryGroup_generator, ← idOp_eq_unbOperatorB_dirac_one]

-- Negative control: reversing the spectral sign really changes the evolution.
example : unitaryGroup (dirac 1 : BorelPVM ℂ) ≠ unitaryGroup (dirac (-1)) := by
  intro h
  have hg := congrArg StronglyContUnitaryGroup.generator h
  rw [unitaryGroup_generator, unitaryGroup_generator, ← idOp_eq_unbOperatorB_dirac_one] at hg
  exact idOp_ne_unbOperatorB_dirac_neg hg

#check @unitaryGroup_generator
assert_pure_kernel PhysProof.BorelPVM.unitaryGroup
assert_pure_kernel PhysProof.BorelPVM.unitaryGroup_generator
assert_pure_kernel PhysProof.BorelPVM.mem_unitaryGroup_generator_domain

end BorelPVM

/-- Every self-adjoint operator on a nontrivial Hilbert space is the exact
generator of its native Borel spectral evolution. -/
theorem stones_theorem_forward_nativeBorel [Nontrivial H]
    (A : UnboundedOperator H) (hsa : A.IsSelfAdjoint) :
    ∃ G : StronglyContUnitaryGroup H, G.generator = A := by
  obtain ⟨E, ⟨_, hE⟩, _⟩ := BorelPVM.spectral_theoremB_operator A hsa
  exact ⟨BorelPVM.unitaryGroup E, (BorelPVM.unitaryGroup_generator E).trans hE.symm⟩

assert_pure_kernel PhysProof.stones_theorem_forward_nativeBorel


/-! ### The Mac line's objects are main's (identification) -/

namespace BorelPVM

/-- The Mac line's operator `expOp` IS main's `stoneOpB`: both are `offDiagOpB` at `e^{itλ}` with
bound `1`, and differ only in the proof term of the bound. -/
theorem expOp_eq_stoneOpB (E : BorelPVM H) (t : ℝ) : expOp E t = stoneOpB E t := rfl

/-- The Mac line's group `unitaryGroup` IS main's `stoneGroupB`. -/
theorem unitaryGroup_eq_stoneGroupB (E : BorelPVM H) : unitaryGroup E = stoneGroupB E := rfl

-- Each generator theorem proves the other's statement.
example (E : BorelPVM H) :
    (unitaryGroup E).generator = unbOperatorB E idℂ idℂ_measurable := generator_stoneGroupB E
example (E : BorelPVM H) :
    (stoneGroupB E).generator = unbOperatorB E idℂ idℂ_measurable := unitaryGroup_generator E
example (E : BorelPVM H) (x : H) :
    x ∈ (unitaryGroup E).generator.domain ↔
      Integrable (fun s : ℝ => s ^ 2) (scalarPVMMeasureB E x) := generator_stoneGroupB_domain E x
example (E : BorelPVM H) {x : H} (hx : x ∈ unbDomainB E idℂ) :
    Filter.Tendsto (fun t : ℝ => ((t : ℂ) * Complex.I)⁻¹ • (((unitaryGroup E).U t).toClm x - x))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds (unbOpB E idℂ idℂ_measurable x)) :=
  tendsto_stoneGroupB_diffQuot E hx
example (E : BorelPVM H) {x : H} (hx : x ∈ unbDomainB E idℂ) :
    Filter.Tendsto (fun t => ∫ s, ‖stoneQuotFun t s - idℂ s‖ ^ 2 ∂(scalarPVMMeasureB E x))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds 0) :=
  stoneQuotFun_L2_tendsto _ ((mem_unbDomainB_idℂ_iff E x).mp hx)
example (t s : ℝ) : ‖expFun t s‖ = 1 := expFun_norm_one t s
example (E : BorelPVM H) (t : ℝ) (x : H) :
    ((t : ℂ) * Complex.I)⁻¹ • (((unitaryGroup E).U t).toClm x - x) =
      offDiagOpB E (stoneQuotFun t) (stoneQuotFun_continuous t).measurable
        (stoneQuotFun_bdd t).choose_spec x := by
  rw [unitaryGroup_eq_stoneGroupB, stoneGroupB_diffQuot_eq_offDiagOpB]
  exact congrArg (fun T : H →L[ℂ] H => T x)
    (offDiagOpB_bound_irrel E (stoneQuotFun t) _ _ _ _)

#check @expOp_eq_stoneOpB
#check @unitaryGroup_eq_stoneGroupB

end BorelPVM

-- `hasDerivAt_apply` has the statement of main's `hasDerivAt_orbit`.
example (G : StronglyContUnitaryGroup H) (x : G.generator.domain) (t : ℝ) :
    HasDerivAt (fun s : ℝ => (G.U s).toClm (x : H))
      (Complex.I • (G.U t).toClm (G.generator.toFun x)) t := G.hasDerivAt_orbit x t

-- The Mac line's scalar phase controls are main's `trivialGroup` and `phaseGroup`.
example : scalarPhaseGroup 0 = StronglyContUnitaryGroup.trivialGroup := by
  apply StronglyContUnitaryGroup.ext_of_U
  funext t
  apply UnitaryOp.ext'
  ext
  simp [scalarPhaseGroup, StronglyContUnitaryGroup.trivialGroup, UnitaryOp.one, expFun]
example : scalarPhaseGroup 1 = StronglyContUnitaryGroup.phaseGroup := by
  apply StronglyContUnitaryGroup.ext_of_U
  funext t
  apply UnitaryOp.ext'
  ext
  simp [scalarPhaseGroup, StronglyContUnitaryGroup.phaseGroup,
    StronglyContUnitaryGroup.phaseUnitary, expFun, mul_comm]

-- Any group with generator `A` is the value of main's bijection at `A`; in particular the
-- witness of `stones_theorem_forward_nativeBorel` is.
example [Nontrivial H] (A : UnboundedOperator H) (hsa : A.IsSelfAdjoint)
    (G : StronglyContUnitaryGroup H) (hG : G.generator = A) : G = stonesEquivB ⟨A, hsa⟩ :=
  StronglyContUnitaryGroup.eq_of_generator_eq _ _ (hG.trans (stonesEquivB_generator ⟨A, hsa⟩).symm)

-- An equivalence with the generator-agreement clause is `stonesEquivB`: the `Φ` of
-- `StonesBijectionNontrivialProperty` is unique, so both lines' proofs build the same map.
example [Nontrivial H]
    (Φ : { A : UnboundedOperator H // A.IsSelfAdjoint } ≃ StronglyContUnitaryGroup H)
    (hΦ : ∀ A, (Φ A).generator = A.val) : Φ = stonesEquivB :=
  Equiv.ext fun A => StronglyContUnitaryGroup.eq_of_generator_eq _ _
    ((hΦ A).trans (stonesEquivB_generator A).symm)

/-! ### The Mac line's proofs of the two statements both lines proved

Kept as `example`s: main's `StronglyContUnitaryGroup.eq_of_generator_eq` and
`stones_theorem_bijection_nontrivial_axiom` are the declarations; these are the Mac line's
derivations of the same statements (uniqueness through the cross overlap `⟪G(t)x, K(t)x⟫`; the
bijection through `Equiv.ofBijective` on the generator map). -/

namespace StronglyContUnitaryGroup


example (G K : StronglyContUnitaryGroup H)
    (hgen : G.generator = K.generator) : G = K := by
  have hvalue {A B : UnboundedOperator H} (h : A = B) (z : H)
      (hzA : z ∈ A.domain) (hzB : z ∈ B.domain) :
      A.toFun ⟨z, hzA⟩ = B.toFun ⟨z, hzB⟩ := by
    subst B
    rfl
  have hdom : G.generator.domain = K.generator.domain := congrArg UnboundedOperator.domain hgen
  have hOnDomain (x : G.generator.domain) (t : ℝ) :
      (G.U t).toClm (x : H) = (K.U t).toClm (x : H) := by
    have hxK : (x : H) ∈ K.generator.domain := hdom ▸ x.property
    have hderiv : ∀ s : ℝ, HasDerivAt
        (fun r : ℝ => @inner ℂ H _ ((G.U r).toClm (x : H)) ((K.U r).toClm (x : H)))
        0 s := by
      intro s
      have hKmem := K.generator_domain_invariant s x hxK
      have hGmem : (K.U s).toClm (x : H) ∈ G.generator.domain :=
        le_of_eq hdom.symm hKmem
      have hsym := G.generator_isSymmetric
        ⟨(G.U s).toClm (x : H), G.generator_domain_invariant s x x.property⟩
        ⟨(K.U s).toClm (x : H), hGmem⟩
      have hU := G.hasDerivAt_apply_generator x s
      have hV := K.hasDerivAt_apply_generator ⟨(x : H), hxK⟩ s
      convert hU.inner ℂ hV using 1
      rw [inner_smul_right, inner_smul_left, Complex.conj_I, ← hvalue hgen _ hGmem hKmem,
        hsym]
      ring
    have hinner := is_const_of_deriv_eq_zero (fun s => (hderiv s).differentiableAt)
      (fun s => (hderiv s).deriv) t 0
    simp only [G.map_zero, K.map_zero, UnitaryOp.one, ContinuousLinearMap.id_apply] at hinner
    have hnorm : ‖(G.U t).toClm (x : H) - (K.U t).toClm (x : H)‖ ^ 2 = 0 := by
      rw [norm_sub_sq (𝕜 := ℂ), hinner, (G.U t).norm_apply, (K.U t).norm_apply,
        inner_self_eq_norm_sq]
      ring
    exact sub_eq_zero.mp (norm_eq_zero.mp (sq_eq_zero_iff.mp hnorm))
  have hU : G.U = K.U := by
    funext t
    apply UnitaryOp.ext'
    ext x
    exact G.generator.domain_dense.induction
      (fun z hz => hOnDomain ⟨z, hz⟩ t)
      (isClosed_eq (G.U t).toClm.continuous (K.U t).toClm.continuous) x
  cases G
  cases K
  cases hU
  rfl


end StronglyContUnitaryGroup

example
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (_hH : ¬ Subsingleton H) :
    StonesBijectionNontrivialProperty H _hH := by
  classical
  letI : Nontrivial H := not_subsingleton_iff_nontrivial.mp _hH
  let F : StronglyContUnitaryGroup H → {A : UnboundedOperator H // A.IsSelfAdjoint} :=
    fun G => ⟨G.generator, stones_theorem_reverse G⟩
  have hF : Function.Bijective F := by
    constructor
    · intro G K h
      exact StronglyContUnitaryGroup.generator_injective (congrArg Subtype.val h)
    · intro A
      obtain ⟨G, hG⟩ := stones_theorem_forward_nativeBorel A.val A.property
      exact ⟨G, Subtype.ext hG⟩
  let Ψ := Equiv.ofBijective F hF
  refine ⟨Ψ.symm, fun G => (Ψ G).property, ?_⟩
  intro A
  exact congrArg Subtype.val (Ψ.apply_symm_apply A)


/-! ### Guards for the Mac line's declarations -/

assert_pure_kernel PhysProof.StronglyContUnitaryGroup.hasDerivAt_apply
assert_pure_kernel PhysProof.StronglyContUnitaryGroup.hasDerivAt_apply_generator
assert_pure_kernel PhysProof.StronglyContUnitaryGroup.generator_injective
assert_pure_kernel PhysProof.StronglyContUnitaryGroup.exists_generator_domain_eq_and_ne
assert_pure_kernel PhysProof.StronglyContUnitaryGroup.exists_full_domain_nonzero_generator
#check @StronglyContUnitaryGroup.exists_generator_domain_eq_and_ne
#check @StronglyContUnitaryGroup.exists_full_domain_nonzero_generator
assert_pure_kernel PhysProof.UnboundedOperator.IsSelfAdjoint.eq_of_symmetric_extension
assert_pure_kernel PhysProof.BorelPVM.expOp_eq_stoneOpB
assert_pure_kernel PhysProof.BorelPVM.unitaryGroup_eq_stoneGroupB

end StoneNativeBorelMac

end PhysProof

-- THEIRS PhysProof.lean 868, 886-905 (root assertions touching this unit), verbatim:
assert_pure_kernel PhysProof.integrable_sq_of_bddAbove_clampIntegrals
assert_pure_kernel PhysProof.StronglyContUnitaryGroup.hasDerivAt_apply
assert_pure_kernel PhysProof.StronglyContUnitaryGroup.hasDerivAt_apply_generator
assert_pure_kernel PhysProof.StronglyContUnitaryGroup.eq_of_generator_eq
assert_pure_kernel PhysProof.StronglyContUnitaryGroup.generator_injective
assert_pure_kernel PhysProof.StronglyContUnitaryGroup.exists_generator_domain_eq_and_ne
assert_pure_kernel PhysProof.StronglyContUnitaryGroup.exists_full_domain_nonzero_generator
assert_axiom_retired "PhysProof.stones_theorem_bijection_nontrivial_axiom"
assert_not_axiom PhysProof.stones_theorem_unconditional uses
  PhysProof.stones_theorem_bijection_nontrivial_axiom
assert_pure_kernel PhysProof.BorelPVM.norm_offDiagOpB_sub_unbOpB_sq
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2
assert_pure_kernel PhysProof.BorelPVM.unitaryGroup
assert_pure_kernel PhysProof.BorelPVM.unitaryGroup_generator
assert_pure_kernel PhysProof.BorelPVM.mem_unitaryGroup_generator_domain
assert_pure_kernel PhysProof.UnboundedOperator.IsSelfAdjoint.eq_of_symmetric_extension
assert_pure_kernel PhysProof.stones_theorem_forward_nativeBorel
assert_pure_kernel PhysProof.stones_theorem_bijection_nontrivial_axiom
assert_pure_kernel PhysProof.stones_theorem_unconditional

#print axioms PhysProof.BorelPVM.unitaryGroup
#print axioms PhysProof.BorelPVM.unitaryGroup_generator
#print axioms PhysProof.BorelPVM.mem_unitaryGroup_generator_domain
#print axioms PhysProof.stones_theorem_forward_nativeBorel
#print axioms PhysProof.UnboundedOperator.IsSelfAdjoint.eq_of_symmetric_extension
#print axioms PhysProof.StronglyContUnitaryGroup.hasDerivAt_apply
#print axioms PhysProof.StronglyContUnitaryGroup.hasDerivAt_apply_generator
#print axioms PhysProof.StronglyContUnitaryGroup.exists_generator_domain_eq_and_ne
#print axioms PhysProof.StronglyContUnitaryGroup.exists_full_domain_nonzero_generator
#print axioms PhysProof.BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2
#print axioms PhysProof.BorelPVM.expOp_eq_stoneOpB
#print axioms PhysProof.BorelPVM.unitaryGroup_eq_stoneGroupB
#print axioms PhysProof.stones_theorem_bijection_nontrivial_axiom
#print axioms PhysProof.stones_theorem_unconditional
#print axioms PhysProof.StronglyContUnitaryGroup.eq_of_generator_eq
#print axioms PhysProof.StronglyContUnitaryGroup.generator_injective
