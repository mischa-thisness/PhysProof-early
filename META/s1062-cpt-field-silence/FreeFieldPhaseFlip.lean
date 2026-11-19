import «META».«s1062-cpt-field-silence».CPTPhaseFamily
import PhysProof.Physics.QFT.FreeField.FreeScalarCPTWightman
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

/-!
# The free scalar field: a CPT-conclusion operator that breaks the field law

Session 1062 META evidence (task `claude-cpt-conclusion-field-silence-2026-11-16`) for the
open decision `s919-degenerate-restatement-queue`. It changes no in-tree statement. The generic
layer (`twist`, `CPTConclusion`, `FieldLaw`) is `CPTPhaseFamily.lean` in this directory.

The theory is the repo's own `freeScalarField m hm` (`m > 0`), with the in-tree constructed
mass-shell Fock antiunitary `Θ = FreeScalarCPT.operator m hm`. In-tree,
`FreeScalarCPTWightman` proves that `Θ` meets the three conjuncts of the CPT conclusion and the
scalar field law `Θ φ(f) x = φ(reflect f) Θ x` on the finite-particle domain, where
`reflect f = f ∘ (-·)` and test functions are real (`SchwartzSpace4`). This file applies the
generic twist `Θ_u = Θ ∘ V_u`, `V_u = P_Ω + u (1 - P_Ω)`, to that operator.

## Proved here (all pure kernel)

* `freeTwist_conclusion`, `freeTwist_injective`: every `Θ_u`, `u` on the unit circle, meets the
  CPT conclusion of `cpt_theorem_unconditional` / `jost_cpt_theorem` at `freeScalarField`, and
  the `Θ_u` are pairwise distinct maps.
* `freeTwist_poincare`: each `Θ_u` also meets the full reversal law `Θ U(a, A) = U(-a, A) Θ` on
  all of `H`, for every element of the Poincaré cover (the in-tree `Θ` does; `V_u` commutes
  with `U`). So even this stronger covariance does not pin `u`.
* `freeTwist_onePt`: for EVERY real test function `f` and every `u`,
  `Θ_u (φ(f) Ω) = ū φ(reflect f) Ω`; `φ(f) Ω = a†(f̂|shell) Ω` is a one-particle vector
  orthogonal to `Ω`.
* `flip_onePt`: for every `f`, `Θ_π (φ(f) Ω) = -φ(reflect f) Ω`, where `Θ_π = Θ ∘ V_{e^{iπ}}`.
  `flip_ne_of_ne_zero`: whenever `φ(reflect f) Ω ≠ 0` this differs from `φ(reflect f) Ω`.
  `flip_reverses_field`: SOME `f` has `φ(f) Ω` nonzero and orthogonal to `Ω`, with
  `φ(reflect f) Ω ≠ 0`, `Θ (φ(f) Ω) = φ(reflect f) Ω` and `Θ_π (φ(f) Ω) = -φ(reflect f) Ω`.
* `freeTwist_fieldLaw_iff`: `Θ_u` meets the field law for `reflect` iff `u = 1`;
  `conclusion_not_entails_fieldLaw`: the CPT conclusion at `freeScalarField` does not entail
  the field law for `reflect`.
* `freeTwist_no_fieldLaw`: for `u ≠ 1` there is NO map `θ' : SchwartzSpace4 → SchwartzSpace4`
  at all with `Θ_u φ(f) x = φ(θ' f) Θ_u x` on the domain. So `Θ_π` is not a CPT operator with a
  different sign or test-function convention (e.g. `θ' f = -reflect f`): the law at `Ω` forces
  `θ' f` to restrict to `ū · (reflect f)^` on the shell, and the law at the one-particle vector
  `φ(f) Ω`, projected on the two-particle vector `a†(F) a†(F) Ω`, then forces `ū = ū²`.
  `conclusion_not_entails_any_fieldLaw` packages this: the conclusion does not even entail that
  `Θ` implements some test-function map.
* Positive control `free_antiunitaryProperty`, `free_property_circle_injective`:
  `WightmanReconstructionAntiunitaryProperty (freeScalarField m hm)` holds without the
  antiunitary axiom (Jost conjunct from the s919 degenerate forward-tube witness through two
  in-tree theorems; existential from the in-tree operator), so the assumed hypothesis of the
  generic `property_circle_injective` is satisfiable, and the lemma applies here.

## Not proved here

* Nothing about the truth of `wightman_reconstruction_antiunitary_axiom` (s919: UNDETERMINED);
  the axiom is not used.
* Only the scalar field law is modelled: one test-function map `θ'` for the single component,
  acting on real test functions. Laws that mix `φ` with other operators (for instance with a
  spin matrix or a charge conjugation onto a different field) are not ruled out by this file.
* No claim that every operator meeting the conclusion has the form `Θ ∘ V_u`.
* `free_antiunitaryProperty` is one theory. It does not show that the antiunitary axiom (a
  statement about every `WightmanTheory`) is true, and its Jost conjunct carries no
  information about the Wightman functions (s919: the forward-tube property is degenerate).
-/

noncomputable section

namespace PhysProof.S1062CPT.FreeField

open BoseFockSpace
open scoped ComplexConjugate InnerProductSpace

variable (m : ℝ) (hm : 0 < m)

/-! ## The in-tree operator meets the conclusion and the field law -/

/-- The in-tree free-field CPT operator meets the three-conjunct conclusion. -/
theorem free_conclusion :
    CPTConclusion (freeScalarField m hm) (FreeScalarCPT.operator m hm) :=
  ⟨FreeScalarCPTWightman.cpt_vacuum m hm, FreeScalarCPTWightman.cpt_domain m hm,
    FreeScalarCPTWightman.cpt_intertwine m hm⟩

/-- The in-tree free-field CPT operator meets the scalar field law for `reflect`
(`FreeScalarCPTWightman.cpt_field`). So `FieldLaw` is satisfiable on this theory. -/
theorem free_fieldLaw :
    FieldLaw (freeScalarField m hm) (FreeScalarCPT.operator m hm) (free_conclusion m hm).2.1
      PauliJordan.reflect :=
  fun _ f x => FreeScalarCPTWightman.cpt_field m hm f x

/-! ## The twisted operators -/

/-- `Θ_u = Θ ∘ V_u` for the in-tree free-field operator `Θ`. -/
def freeTwist (u : Circle) : CPTOperator (ScalarFockSpace m hm) :=
  qftTwist (freeScalarField m hm) (FreeScalarCPT.operator m hm) (free_conclusion m hm).1 u

theorem freeTwist_apply (u : Circle) (v : ScalarFockSpace m hm) :
    (freeTwist m hm u).toFun v =
      (FreeScalarCPT.operator m hm).toFun (vacPhase (freeScalarField m hm).vacuum u v) := rfl

/-- **Target 1 at the free field.** Every `Θ_u` meets the CPT conclusion. -/
theorem freeTwist_conclusion (u : Circle) :
    CPTConclusion (freeScalarField m hm) (freeTwist m hm u) :=
  twist_conclusion _ _ (free_conclusion m hm) u

/-- **Target 2 at the free field.** The `Θ_u` are pairwise distinct. -/
theorem freeTwist_injective :
    Function.Injective (fun u : Circle => (freeTwist m hm u).toFun) :=
  qftTwist_injective _ _ _ (WightmanTie.freeWightman_isNontrivial m hm)

/-- Each `Θ_u` meets the full Poincaré reversal law on all of `H`, as the in-tree `Θ` does
(`FreeScalarCPTWightman.cpt_poincare`): `V_u` commutes with every `U(g)`. -/
theorem freeTwist_poincare (u : Circle) (g : PoincareCover) (v : ScalarFockSpace m hm) :
    (freeTwist m hm u).toFun ((freeScalarField m hm).poincareRep g v) =
      (freeScalarField m hm).poincareRep (-g.1, g.2) ((freeTwist m hm u).toFun v) := by
  rw [freeTwist_apply, freeTwist_apply,
    vacPhase_comm (u : ℂ) ((freeScalarField m hm).poincareRep g)
      ((freeScalarField m hm).poincareRep_unitary g) ((freeScalarField m hm).vacuum_invariant g),
    FreeScalarCPTWightman.cpt_poincare]

/-! ## One-particle vectors -/

/-- `φ(f) Ω` for the theory's own field. -/
def onePt (f : SchwartzSpace4) : ScalarFockSpace m hm :=
  ((freeScalarField m hm).fieldMap () f
    ⟨(freeScalarField m hm).vacuum, (freeScalarField m hm).vacuum_in_domain⟩ :
      ScalarFockSpace m hm)

/-- `φ(f) Ω = a†(f̂|shell) Ω`: a one-particle vector. -/
theorem onePt_eq_creation (f : SchwartzSpace4) :
    onePt m hm f = creation (OneParticleSpace m hm) (massShellRestriction m hm f)
      (vacuum (OneParticleSpace m hm)) :=
  segalFieldFn_vacuum m hm f

theorem inner_vacuum_onePt (f : SchwartzSpace4) :
    ⟪(freeScalarField m hm).vacuum, onePt m hm f⟫_ℂ = 0 :=
  segalFieldFn_vacuum_vev_zero m hm f

theorem norm_onePt (f : SchwartzSpace4) : ‖onePt m hm f‖ = ‖massShellRestriction m hm f‖ :=
  segalFieldFn_vacuum_norm m hm f

theorem operator_onePt (f : SchwartzSpace4) :
    (FreeScalarCPT.operator m hm).toFun (onePt m hm f) = onePt m hm (PauliJordan.reflect f) :=
  (free_fieldLaw m hm () f _).trans
    (fieldMap_at_fixed_vacuum _ _ (free_conclusion m hm).1 () _ _)

/-- For EVERY `f` and `u`: `Θ_u (φ(f) Ω) = ū φ(reflect f) Ω`. -/
theorem freeTwist_onePt (u : Circle) (f : SchwartzSpace4) :
    (freeTwist m hm u).toFun (onePt m hm f) =
      conj (u : ℂ) • onePt m hm (PauliJordan.reflect f) := by
  rw [freeTwist_apply, vacPhase_apply, inner_vacuum_onePt, zero_smul, zero_add,
    sub_zero, cpt_map_smul, operator_onePt]

theorem exists_onePt_reflect_ne_zero :
    ∃ f : SchwartzSpace4, onePt m hm (PauliJordan.reflect f) ≠ 0 := by
  obtain ⟨g, hg⟩ := massShellRestriction_nonzero m hm
  refine ⟨PauliJordan.reflect g, ?_⟩
  rw [PauliJordan.reflect_reflect]
  intro h0
  apply hg
  have := norm_onePt m hm g
  rw [h0, norm_zero] at this
  exact norm_eq_zero.mp this.symm

theorem circle_exp_pi : Circle.exp Real.pi = -1 := by
  apply Circle.ext
  rw [Circle.coe_exp, Circle.coe_neg, Circle.coe_one, Complex.exp_pi_mul_I]

/-! ## The phase flip `Θ_π` -/

/-- **Target 3 (the reversal), for every `f`.** `Θ_π (φ(f) Ω) = -φ(reflect f) Ω`. -/
theorem flip_onePt (f : SchwartzSpace4) :
    (freeTwist m hm (Circle.exp Real.pi)).toFun (onePt m hm f) =
      -onePt m hm (PauliJordan.reflect f) := by
  rw [freeTwist_onePt, circle_exp_pi, Circle.coe_neg, Circle.coe_one, map_neg, map_one,
    neg_one_smul]

/-- For every `f` with `φ(reflect f) Ω ≠ 0`, `Θ_π (φ(f) Ω) ≠ φ(reflect f) Ω`. -/
theorem flip_ne_of_ne_zero (f : SchwartzSpace4) (hf : onePt m hm (PauliJordan.reflect f) ≠ 0) :
    (freeTwist m hm (Circle.exp Real.pi)).toFun (onePt m hm f) ≠
      onePt m hm (PauliJordan.reflect f) := by
  rw [flip_onePt]
  intro h
  apply hf
  have h2 : (2 : ℂ) • onePt m hm (PauliJordan.reflect f) = 0 := by
    rw [two_smul]
    nth_rewrite 1 [← h]
    exact neg_add_cancel _
  exact (smul_eq_zero.mp h2).resolve_left two_ne_zero

/-- **Target 3 (existence of the witness vector).** Some real test function `f` has `φ(f) Ω`
nonzero and orthogonal to `Ω` (a one-particle vector), `φ(reflect f) Ω ≠ 0`, the in-tree `Θ`
sending `φ(f) Ω` to `φ(reflect f) Ω`, and `Θ_π` sending it to `-φ(reflect f) Ω`, which is a
different vector. -/
theorem flip_reverses_field :
    ∃ f : SchwartzSpace4,
      onePt m hm f ≠ 0 ∧ ⟪(freeScalarField m hm).vacuum, onePt m hm f⟫_ℂ = 0 ∧
      onePt m hm (PauliJordan.reflect f) ≠ 0 ∧
      (FreeScalarCPT.operator m hm).toFun (onePt m hm f) = onePt m hm (PauliJordan.reflect f) ∧
      (freeTwist m hm (Circle.exp Real.pi)).toFun (onePt m hm f) =
        -onePt m hm (PauliJordan.reflect f) ∧
      (freeTwist m hm (Circle.exp Real.pi)).toFun (onePt m hm f) ≠
        onePt m hm (PauliJordan.reflect f) := by
  obtain ⟨f, hf⟩ := exists_onePt_reflect_ne_zero m hm
  refine ⟨f, ?_, inner_vacuum_onePt m hm f, hf, operator_onePt m hm f, flip_onePt m hm f,
    flip_ne_of_ne_zero m hm f hf⟩
  intro h0
  apply hf
  rw [← operator_onePt, h0]
  exact (FreeScalarCPT.operator m hm).toAntiunitaryInvolution.map_zero

/-! ## The field law for `reflect` holds only at `u = 1` -/

/-- `Θ_u` meets the scalar field law for `reflect` exactly when `u = 1`. -/
theorem freeTwist_fieldLaw_iff (u : Circle) :
    FieldLaw (freeScalarField m hm) (freeTwist m hm u) (freeTwist_conclusion m hm u).2.1
      PauliJordan.reflect ↔ u = 1 :=
  twist_fieldLaw_iff _ _ (free_conclusion m hm) _ (free_fieldLaw m hm)
    (exists_not_vacuum_multiple_of_involutive _ _ PauliJordan.reflect_reflect
      (WightmanTie.freeWightman_isNontrivial m hm)) u

/-- **The conclusion does not entail the field law.** Not every `CPTOperator` meeting the CPT
conclusion at `freeScalarField` meets the field law for `reflect` (`Θ_π` does not). -/
theorem conclusion_not_entails_fieldLaw :
    ¬ ∀ (Θ : CPTOperator (ScalarFockSpace m hm)) (h : CPTConclusion (freeScalarField m hm) Θ),
      FieldLaw (freeScalarField m hm) Θ h.2.1 PauliJordan.reflect := fun hall =>
  Circle.exp_pi_ne_one
    ((freeTwist_fieldLaw_iff m hm _).mp (hall _ (freeTwist_conclusion m hm _)))

/-! ## No field law at all for `u ≠ 1` -/

section Fock

variable {h : Type*} [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]

/-- `a(F) a†(F) a†(F) Ω = 2 ⟪F, F⟫ a†(F) Ω` (from the CCR). -/
theorem annihilation_creation_creation_vacuum (F : h) :
    annihilation h F (creation h F (creation h F (vacuum h))) =
      (2 * ⟪F, F⟫_ℂ) • creation h F (vacuum h) := by
  have hfin := creation_preserve_finiteParticles F (vacuum_hasFiniteParticles (h := h))
  have hccr := ccr h F F (creation h F (vacuum h)) hfin
  rw [annihilation_creation_vacuum, creation_smul_of_finite F _ vacuum_hasFiniteParticles] at hccr
  rw [sub_eq_iff_eq_add] at hccr
  rw [hccr, two_mul, add_smul]

/-- `F ↦ a†(F) Ω` is injective. -/
theorem creation_vacuum_inj (G K : h)
    (hGK : creation h G (vacuum h) = creation h K (vacuum h)) : G = K := by
  have h0 : creation h (G - K) (vacuum h) = 0 := by
    rw [sub_eq_add_neg, creation_add_left _ _ vacuum_hasFiniteParticles,
      creation_neg_left _ vacuum_hasFiniteParticles, hGK, add_neg_cancel]
  have := segalField_vacuum_norm (G - K)
  rw [segalField_vacuum, h0, norm_zero] at this
  exact sub_eq_zero.mp (norm_eq_zero.mp this.symm)

/-- For `F ≠ 0`, the two-particle vector `a†(F) a†(F) Ω` is nonzero. -/
theorem creation_creation_vacuum_ne_zero (F : h) (hF : F ≠ 0) :
    creation h F (creation h F (vacuum h)) ≠ 0 := by
  intro h0
  have h1 := annihilation_creation_creation_vacuum F
  rw [h0, annihilation_zero] at h1
  have hFF : (2 * ⟪F, F⟫_ℂ) ≠ 0 := mul_ne_zero two_ne_zero (inner_self_ne_zero.mpr hF)
  have hcr : creation h F (vacuum h) ≠ 0 := by
    intro h2
    apply hF
    have := segalField_vacuum_norm F
    rw [segalField_vacuum, h2, norm_zero] at this
    exact norm_eq_zero.mp this.symm
  exact hcr ((smul_eq_zero.mp h1.symm).resolve_left hFF)

/-- `φ(F) φ(F) Ω = ⟪F, F⟫ Ω + a†(F) a†(F) Ω` for the Segal field. -/
theorem segalField_sq_vacuum (F : h) :
    segalField F (segalField F (vacuum h)) =
      ⟪F, F⟫_ℂ • vacuum h + creation h F (creation h F (vacuum h)) := by
  rw [segalField_vacuum]
  unfold segalField
  rw [annihilation_creation_vacuum]

end Fock

/-- The projection step of `freeTwist_no_fieldLaw`, on an abstract inner product space: if
`⟪W, Ω⟫ = 0` and `⟪W, a Ω + v (p Ω + W - a Ω)⟫ = ⟪W, v (q p Ω + v W)⟫`, then
`v (1 - v) ⟪W, W⟫ = 0`. -/
theorem two_particle_projection {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    (Ω W : H) (hWΩ : ⟪W, Ω⟫_ℂ = 0) (a v p q : ℂ)
    (h : ⟪W, a • Ω + v • (p • Ω + W - a • Ω)⟫_ℂ = ⟪W, v • (q • p • Ω + v • W)⟫_ℂ) :
    v * (1 - v) * ⟪W, W⟫_ℂ = 0 := by
  simp only [inner_add_right, inner_smul_right, inner_sub_right, hWΩ] at h
  linear_combination h

theorem fieldMap_mk_congr {FieldIndex : Type*} [Fintype FieldIndex] [DecidableEq FieldIndex]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FieldIndex H) (α : FieldIndex) (g : SchwartzSpace4) {a b : H}
    (p : a ∈ qft.commonDomain) (q : b ∈ qft.commonDomain) (hab : a = b) :
    (qft.fieldMap α g ⟨a, p⟩ : H) = (qft.fieldMap α g ⟨b, q⟩ : H) := by
  subst hab; rfl

theorem free_fieldMap_apply (g : SchwartzSpace4) (x : (freeScalarField m hm).commonDomain) :
    ((freeScalarField m hm).fieldMap () g x : ScalarFockSpace m hm) =
      segalField (massShellRestriction m hm g) (x : ScalarFockSpace m hm) := rfl

/-- **No field law of any test-function map for `u ≠ 1`.** If `Θ_u φ(f) x = φ(θ' f) Θ_u x` on
the domain for some `θ'`, then `u = 1`. Mechanism: at `x = Ω` the law gives
`(θ' f)^|shell = ū F` with `F = (reflect f)^|shell`; at `x = φ(f) Ω` the right side is
`ū (u ⟪F, F⟫ Ω + ū W)` with `W = a†(F) a†(F) Ω`, the left side is
`(conj c) Ω + ū (⟪F, F⟫ Ω + W - (conj c) Ω)`; their inner products with `W ⊥ Ω` give
`ū ⟪W, W⟫ = ū² ⟪W, W⟫`, so `ū = 1` once `F ≠ 0`. -/
theorem freeTwist_no_fieldLaw (u : Circle) (hu : u ≠ 1) :
    ¬ ∃ θ' : SchwartzSpace4 → SchwartzSpace4,
      FieldLaw (freeScalarField m hm) (freeTwist m hm u) (freeTwist_conclusion m hm u).2.1 θ' := by
  rintro ⟨θ', hL⟩
  obtain ⟨f, hf⟩ := exists_onePt_reflect_ne_zero m hm
  set F := massShellRestriction m hm (PauliJordan.reflect f) with hFdef
  set G := massShellRestriction m hm (θ' f) with hGdef
  set Ω : ScalarFockSpace m hm := vacuum (OneParticleSpace m hm) with hΩ
  have hvacfin : hasFiniteParticles Ω := vacuum_hasFiniteParticles
  have hF0 : F ≠ 0 := by
    intro h0; apply hf
    rw [← norm_eq_zero, norm_onePt, ← hFdef, h0, norm_zero]
  set vacD : (freeScalarField m hm).commonDomain :=
    ⟨(freeScalarField m hm).vacuum, (freeScalarField m hm).vacuum_in_domain⟩ with hvacD
  -- Step 1: the law at the vacuum forces `G = ū F`.
  have h1 := hL () f vacD
  rw [fieldMap_at_fixed_vacuum _ _ (freeTwist_conclusion m hm u).1] at h1
  change (freeTwist m hm u).toFun (onePt m hm f) = onePt m hm (θ' f) at h1
  rw [freeTwist_onePt] at h1
  have hG : G = conj (u : ℂ) • F := by
    apply creation_vacuum_inj
    rw [creation_smul_left _ _ hvacfin, ← segalField_vacuum, ← segalField_vacuum]
    exact h1.symm
  -- Step 2: the law at the one-particle vector `ψ = φ(f)Ω`.
  set ψD := (freeScalarField m hm).fieldMap () f vacD with hψD
  set W : ScalarFockSpace m hm := creation (OneParticleSpace m hm) F
    (creation (OneParticleSpace m hm) F Ω) with hWdef
  set Y : ScalarFockSpace m hm := segalField F (segalField F Ω) with hYdef
  set y : ScalarFockSpace m hm := ((freeScalarField m hm).fieldMap () f ψD :
    ScalarFockSpace m hm) with hydef
  have hΘy : (FreeScalarCPT.operator m hm).toFun y = Y := by
    rw [hydef, free_fieldLaw m hm () f ψD]
    rw [fieldMap_mk_congr _ () _
      (a := (FreeScalarCPT.operator m hm).toFun (ψD : ScalarFockSpace m hm))
      _ ((freeScalarField m hm).fieldMap () (PauliJordan.reflect f) vacD).2
      (operator_onePt m hm f)]
    rfl
  have hE := hL () f ψD
  rw [fieldMap_mk_congr _ () _
    (a := (freeTwist m hm u).toFun (ψD : ScalarFockSpace m hm)) _
    (Submodule.smul_mem _ _
      ((freeScalarField m hm).fieldMap () (PauliJordan.reflect f) vacD).2)
    (freeTwist_onePt m hm u f)] at hE
  have hR : ((freeScalarField m hm).fieldMap () (θ' f)
      ⟨conj (u : ℂ) • onePt m hm (PauliJordan.reflect f),
        Submodule.smul_mem _ _ ((freeScalarField m hm).fieldMap () (PauliJordan.reflect f)
          vacD).2⟩ : ScalarFockSpace m hm) =
      conj (u : ℂ) • (conj (conj (u : ℂ)) • ⟪F, F⟫_ℂ • Ω + conj (u : ℂ) • W) := by
    rw [free_fieldMap_apply, ← hGdef, hG]
    change segalField (conj (u : ℂ) • F) (conj (u : ℂ) • segalField F Ω) = _
    rw [segalField_map_smul _ _ (segalField_preserve_finiteParticles F hvacfin),
      segalField_vacuum]
    have hcfin := creation_preserve_finiteParticles F hvacfin
    unfold segalField
    rw [annihilation_smul_left _ _ hcfin, creation_smul_left _ _ hcfin,
      annihilation_creation_vacuum]
    rfl
  replace hE : (freeTwist m hm u).toFun y = _ := hE.trans hR
  rw [freeTwist_apply, vacPhase_apply, cpt_map_add, cpt_map_smul, cpt_map_smul,
    cpt_map_sub, cpt_map_smul, (free_conclusion m hm).1, hΘy] at hE
  -- Project both sides on the two-particle vector `W`, which is orthogonal to `Ω`.
  have hWΩ : ⟪W, Ω⟫_ℂ = 0 :=
    inner_eq_zero_symm.mp (vacuum_inner_creation F (creation_preserve_finiteParticles F hvacfin))
  have hW0 : ⟪W, W⟫_ℂ ≠ 0 := inner_self_ne_zero.mpr (creation_creation_vacuum_ne_zero F hF0)
  have hY : Y = ⟪F, F⟫_ℂ • Ω + W := segalField_sq_vacuum F
  have hP := congrArg (fun z => ⟪W, z⟫_ℂ) hE
  rw [hY] at hP
  have hu0 : conj (u : ℂ) ≠ 0 := by
    rw [map_ne_zero]; exact Circle.coe_ne_zero u
  have hu1 : conj (u : ℂ) = 1 := by
    have h7 : conj (u : ℂ) * (1 - conj (u : ℂ)) * ⟪W, W⟫_ℂ = 0 :=
      two_particle_projection Ω W hWΩ _ _ _ _ hP
    rcases mul_eq_zero.mp h7 with h8 | h8
    · rcases mul_eq_zero.mp h8 with h9 | h9
      · exact absurd h9 hu0
      · exact (sub_eq_zero.mp h9).symm
    · exact absurd h8 hW0
  apply hu
  apply Circle.ext
  have h8 := congrArg (starRingEnd ℂ) hu1
  simpa using h8

/-- `Θ_u` meets the field law of SOME test-function map iff `u = 1`. -/
theorem freeTwist_has_fieldLaw_iff (u : Circle) :
    (∃ θ' : SchwartzSpace4 → SchwartzSpace4,
      FieldLaw (freeScalarField m hm) (freeTwist m hm u) (freeTwist_conclusion m hm u).2.1 θ') ↔
      u = 1 := by
  constructor
  · intro h
    by_contra hu
    exact freeTwist_no_fieldLaw m hm u hu h
  · intro hu
    exact ⟨PauliJordan.reflect, (freeTwist_fieldLaw_iff m hm u).mpr hu⟩

/-- `Θ_π` meets no field law of any test-function map (in particular not `θ' f = -reflect f`). -/
theorem flip_no_fieldLaw :
    ¬ ∃ θ' : SchwartzSpace4 → SchwartzSpace4,
      FieldLaw (freeScalarField m hm) (freeTwist m hm (Circle.exp Real.pi))
        (freeTwist_conclusion m hm _).2.1 θ' :=
  freeTwist_no_fieldLaw m hm _ Circle.exp_pi_ne_one

/-- **The conclusion does not even entail that `Θ` implements some test-function map.** -/
theorem conclusion_not_entails_any_fieldLaw :
    ¬ ∀ (Θ : CPTOperator (ScalarFockSpace m hm)) (h : CPTConclusion (freeScalarField m hm) Θ),
      ∃ θ' : SchwartzSpace4 → SchwartzSpace4, FieldLaw (freeScalarField m hm) Θ h.2.1 θ' :=
  fun hall => flip_no_fieldLaw m hm (hall _ (freeTwist_conclusion m hm _))

/-! ## Concrete instances and checks (`m = 1`) -/

example : CPTConclusion (freeScalarField 1 one_pos) (freeTwist 1 one_pos (Circle.exp Real.pi)) :=
  freeTwist_conclusion 1 one_pos _

example : freeTwist 1 one_pos (Circle.exp Real.pi) ≠ freeTwist 1 one_pos 1 := fun h =>
  Circle.exp_pi_ne_one (freeTwist_injective 1 one_pos (congrArg CPTOperator.toFun h))

example (f : SchwartzSpace4) :
    (freeTwist 1 one_pos 1).toFun (onePt 1 one_pos f) = onePt 1 one_pos (PauliJordan.reflect f) := by
  rw [freeTwist_onePt, Circle.coe_one, map_one, one_smul]

example : ∃ f : SchwartzSpace4,
    (freeTwist 1 one_pos (Circle.exp Real.pi)).toFun (onePt 1 one_pos f) ≠
      onePt 1 one_pos (PauliJordan.reflect f) := by
  obtain ⟨f, -, -, -, -, -, hne⟩ := flip_reverses_field 1 one_pos
  exact ⟨f, hne⟩

/-- The generic non-entailment theorem of `CPTPhaseFamily.lean`, instantiated with the in-tree
witness: its hypotheses (nontriviality, an involutive `θ`, an operator meeting the conclusion and
the law) are all met here. -/
example : ¬ ∀ (Θ : CPTOperator (ScalarFockSpace 1 one_pos))
    (h : CPTConclusion (freeScalarField 1 one_pos) Θ),
    FieldLaw (freeScalarField 1 one_pos) Θ h.2.1 PauliJordan.reflect :=
  conclusion_not_entails_fieldLaw_of_witness _ _ PauliJordan.reflect_reflect
    (WightmanTie.freeWightman_isNontrivial 1 one_pos) _ (free_conclusion 1 one_pos)
    (free_fieldLaw 1 one_pos)

/-! ## Positive control: the hypothesis of `property_circle_injective` is met here

`property_circle_injective` (in `CPTPhaseFamily.lean`) takes an assumed witness of
`WightmanReconstructionAntiunitaryProperty qft`. The three declarations below build such a
witness at `freeScalarField` without `wightman_reconstruction_antiunitary_axiom` or
`wightman_forward_tube_analyticity_axiom`, so that hypothesis is satisfiable.

The Jost conjunct comes from the s919 degenerate forward-tube witness (`ζ₀ = (i, 0, 0, 0)` and
the constant `F = ‖Ω‖²`; s919 `S919QFT.wightman_forward_tube_analyticity_provable`, restated
here because META modules are not in the build) through the in-tree theorems
`bargmann_hall_wightman_extension_axiom` and `jost_point_total_reflection_axiom` (theorems
despite their names). It says nothing about the smeared Wightman functions, which
`WightmanForwardTubeProperty` never mentions. The existential conjunct is the in-tree operator
(`free_conclusion`). This is one theory. It does not show that the antiunitary axiom, which
quantifies over every `WightmanTheory`, is true. -/

/-- The point `(i, 0, 0, 0)` meets the first conjunct of `WightmanForwardTubeProperty`:
positive imaginary time part, and timelike imaginary part. -/
theorem forwardTube_point :
    0 < ((fun μ : Fin 4 => if μ = 0 then Complex.I else 0) 0).im ∧
    lorentzInner (fun μ => ((fun μ : Fin 4 => if μ = 0 then Complex.I else 0) μ).im)
                 (fun μ => ((fun μ : Fin 4 => if μ = 0 then Complex.I else 0) μ).im) < 0 := by
  constructor
  · simp
  · simp [lorentzInner, minkowskiMetric, Matrix.mulVec, dotProduct, Fin.sum_univ_four,
      Matrix.diagonal]

/-- `WightmanForwardTubeProperty` at `freeScalarField`, by the s919 degenerate witness (a
constant `F`). No project axiom; no statement about the Wightman functions. -/
theorem free_forwardTube : WightmanForwardTubeProperty (freeScalarField m hm) :=
  ⟨⟨fun μ : Fin 4 => if μ = 0 then Complex.I else 0, forwardTube_point⟩,
   ⟨fun _ => (‖(freeScalarField m hm).vacuum‖ : ℂ) ^ 2, analyticOn_const, rfl⟩⟩

/-- The antiunitary axiom's conclusion `WightmanReconstructionAntiunitaryProperty` holds at
`freeScalarField` without the axiom: the Jost conjunct through the in-tree theorems from
`free_forwardTube`, the existential from the in-tree operator. One theory only. -/
theorem free_antiunitaryProperty :
    WightmanReconstructionAntiunitaryProperty (freeScalarField m hm) :=
  ⟨jost_point_total_reflection_axiom _
      (bargmann_hall_wightman_extension_axiom _ (free_forwardTube m hm)),
    FreeScalarCPT.operator m hm, free_conclusion m hm⟩

/-- `property_circle_injective` instantiated at `freeScalarField` with the witness
`free_antiunitaryProperty`: an injective circle of operators meeting `CPTConclusion`, whose
value at `1` is the witness's operator. -/
theorem free_property_circle_injective :
    ∃ F : Circle → CPTOperator (ScalarFockSpace m hm),
      Function.Injective (fun u => (F u).toFun) ∧
      (∀ u, CPTConclusion (freeScalarField m hm) (F u)) ∧
      (F 1).toFun = (free_antiunitaryProperty m hm).cptOperator.toFun :=
  property_circle_injective _ (free_antiunitaryProperty m hm)
    (WightmanTie.freeWightman_isNontrivial m hm)

#check @freeTwist_conclusion
#check @freeTwist_injective
#check @freeTwist_poincare
#check @freeTwist_onePt
#check @flip_onePt
#check @flip_reverses_field
#check @freeTwist_fieldLaw_iff
#check @conclusion_not_entails_fieldLaw
#check @freeTwist_no_fieldLaw
#check @conclusion_not_entails_any_fieldLaw
#check @free_antiunitaryProperty
#check @free_property_circle_injective

assert_pure_kernel free_conclusion
assert_pure_kernel free_fieldLaw
assert_pure_kernel freeTwist
assert_pure_kernel freeTwist_apply
assert_pure_kernel freeTwist_conclusion
assert_pure_kernel freeTwist_injective
assert_pure_kernel freeTwist_poincare
assert_pure_kernel onePt
assert_pure_kernel onePt_eq_creation
assert_pure_kernel inner_vacuum_onePt
assert_pure_kernel norm_onePt
assert_pure_kernel operator_onePt
assert_pure_kernel freeTwist_onePt
assert_pure_kernel exists_onePt_reflect_ne_zero
assert_pure_kernel circle_exp_pi
assert_pure_kernel flip_onePt
assert_pure_kernel flip_ne_of_ne_zero
assert_pure_kernel flip_reverses_field
assert_pure_kernel freeTwist_fieldLaw_iff
assert_pure_kernel conclusion_not_entails_fieldLaw
assert_pure_kernel annihilation_creation_creation_vacuum
assert_pure_kernel creation_vacuum_inj
assert_pure_kernel creation_creation_vacuum_ne_zero
assert_pure_kernel segalField_sq_vacuum
assert_pure_kernel two_particle_projection
assert_pure_kernel fieldMap_mk_congr
assert_pure_kernel free_fieldMap_apply
assert_pure_kernel freeTwist_no_fieldLaw
assert_pure_kernel freeTwist_has_fieldLaw_iff
assert_pure_kernel flip_no_fieldLaw
assert_pure_kernel conclusion_not_entails_any_fieldLaw
assert_pure_kernel forwardTube_point
assert_pure_kernel free_forwardTube
assert_pure_kernel free_antiunitaryProperty
assert_pure_kernel free_property_circle_injective

#print axioms free_conclusion
#print axioms free_fieldLaw
#print axioms freeTwist_conclusion
#print axioms freeTwist_injective
#print axioms freeTwist_poincare
#print axioms freeTwist_onePt
#print axioms flip_onePt
#print axioms flip_ne_of_ne_zero
#print axioms flip_reverses_field
#print axioms freeTwist_fieldLaw_iff
#print axioms conclusion_not_entails_fieldLaw
#print axioms freeTwist_no_fieldLaw
#print axioms freeTwist_has_fieldLaw_iff
#print axioms flip_no_fieldLaw
#print axioms conclusion_not_entails_any_fieldLaw
#print axioms freeTwist
#print axioms freeTwist_apply
#print axioms onePt
#print axioms onePt_eq_creation
#print axioms inner_vacuum_onePt
#print axioms norm_onePt
#print axioms operator_onePt
#print axioms exists_onePt_reflect_ne_zero
#print axioms circle_exp_pi
#print axioms annihilation_creation_creation_vacuum
#print axioms creation_vacuum_inj
#print axioms creation_creation_vacuum_ne_zero
#print axioms segalField_sq_vacuum
#print axioms two_particle_projection
#print axioms fieldMap_mk_congr
#print axioms free_fieldMap_apply
#print axioms forwardTube_point
#print axioms free_forwardTube
#print axioms free_antiunitaryProperty
#print axioms free_property_circle_injective

end PhysProof.S1062CPT.FreeField
