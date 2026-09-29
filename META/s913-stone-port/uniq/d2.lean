import PhysProof.Analysis.UnboundedOperator.StonesTheorem
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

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

end StronglyContUnitaryGroup

end PhysProof

#print axioms PhysProof.StronglyContUnitaryGroup.eq_of_generator_eq
#print axioms PhysProof.StronglyContUnitaryGroup.toClm_apply_eq_of_generator_eq
#print axioms PhysProof.StronglyContUnitaryGroup.generator_injective
#print axioms PhysProof.StronglyContUnitaryGroup.hasDerivAt_orbit
