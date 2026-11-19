import PhysProof.Physics.QFT.Axioms.CPTTheorem
import Mathlib.Analysis.SpecialFunctions.Complex.Circle
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

/-!
# A circle of operators meets the operator-level CPT conclusion (generic part)

Session 1062 META evidence (task `claude-cpt-conclusion-field-silence-2026-11-16`) for the
open decision `s919-degenerate-restatement-queue` (the CPT chain that RQ-5 feeds). It changes
no in-tree statement. The free-field instance is the separate module
`FreeFieldPhaseFlip.lean` in this directory.

`jost_cpt_theorem` and `cpt_theorem_unconditional` conclude, for a Wightman theory `qft`, that
some `Θ : CPTOperator H` satisfies three conjuncts: `Θ Ω = Ω`, `Θ D ⊆ D`, and
`Θ U(a,1) v = U(-a,1) Θ v` on `D`. The conclusion of `wightman_reconstruction_antiunitary_axiom`
(`WightmanReconstructionAntiunitaryProperty qft`) is `JostPointReflectionProperty qft` together
with the same existential, and `cpt_implies_equal_masses_unconditional` keeps the third
conjunct only. This file names the three-conjunct predicate `CPTConclusion qft Θ` and checks
by `rfl` that these are literally those conclusions. No field operator occurs in it.
`cpt_theorem`'s docstring (`CPTTheorem.lean:347-349`) already says the field law is not part
of the statement, and the s919 sweep (`META/s919-scope/axiom-sweep/DIGEST.md:605`) says so by
inspection; the results below, with the free-field witness of `FreeFieldPhaseFlip.lean`,
show that the conclusion does not entail the scalar field law either (non-entailment is
exhibited at `freeScalarField`; generically it is conditional on such a witness).

## Proved here (all pure kernel)

* `twist Θ Ω u`: for a unit complex number `u` (`u : Circle`) and the vacuum-relative phase
  `V_u = P_Ω + u (1 - P_Ω)`, `P_Ω v = ⟪Ω, v⟫ Ω`, the map `Θ ∘ V_u` is again a `CPTOperator`
  (antilinear, antiunitary, involutive), given only `⟪Ω, Ω⟫ = 1` and `Θ Ω = Ω`. The involution
  rests on `Θ V_u Θ = V_{ū}`.
* `twist_conclusion`: if `Θ` meets `CPTConclusion qft Θ`, so does `Θ ∘ V_u`, for every `u`.
  `V_u` fixes `Ω`, keeps `D` (a submodule containing `Ω`) and commutes with every `U(g)`
  (unitarity and vacuum invariance).
* `twist_injective`, `qftTwist_injective`, `qftTwist_exp_injOn`: the operators are pairwise
  distinct as maps, `u ↦ Θ ∘ V_u` is injective on the circle (and `α ↦ Θ ∘ V_{e^{iα}}` on
  `[0, 2π)`), as soon as some nonzero vector is orthogonal to `Ω`; `qft.isNontrivial` gives one.
* `property_circle_injective`: from any witness of `WightmanReconstructionAntiunitaryProperty qft`
  (assumed, not derived), a nontrivial theory gets an injective circle of `CPTConclusion`
  witnesses through the witness's own operator. The assumed witness exists at
  `freeScalarField` (`FreeField.free_property_circle_injective` in `FreeFieldPhaseFlip.lean`).
* `twist_fieldLaw_iff`: if `Θ` meets the conclusion AND the field law
  `Θ φ_α(f) x = φ_α(θ f) Θ x` on `D` for a test-function map `θ`, and some `φ_α(θ f) Ω` is not a
  multiple of `Ω`, then `Θ ∘ V_u` meets that same field law iff `u = 1`.
* `conclusion_not_entails_fieldLaw_of_witness`: so in a nontrivial theory where SOME operator
  meets the conclusion and the field law for an involutive `θ`, the conclusion does not entail
  that law. (The free scalar field supplies such a witness: `FreeFieldPhaseFlip.lean`.)

## Controls (kernel-checked)

* `line_twist_not_injective`: on `H = ℂ` with `Ω = 1` and `Θ` = complex conjugation every
  `V_u` is the identity, so the twists coincide. The hypothesis of `twist_injective` (a nonzero
  vector orthogonal to `Ω`) cannot be dropped.
* `no_cpt_with_nonunit_phase`: for `‖u‖ ≠ 1` no `CPTOperator` has the map `Θ ∘ V_u`. The family
  is a circle, not the punctured plane.

## Not proved here

* Nothing about the truth of `wightman_reconstruction_antiunitary_axiom` (s919: UNDETERMINED).
  The axiom is never used; its statement appears only inside `type_of%` shape checks.
* No claim that the circle exhausts the operators meeting the conclusion.
* No claim about which operator the axiom's `∃` picks: `property_circle_injective` starts from
  an assumed witness and only shows that the conclusion cannot tell the circle apart.
* `FieldLaw` is the scalar reading `Θ φ(f) Θ⁻¹ = φ(θ f)` with one map `θ` for every component;
  multi-component fields would need a spin matrix, which is not modelled.
-/

noncomputable section

namespace PhysProof.S1062CPT

open scoped ComplexConjugate InnerProductSpace

section Phase

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]

/-- The vacuum-relative phase `V_u = P_Ω + u (1 - P_Ω)`, where `P_Ω v = ⟪Ω, v⟫ Ω`. For `‖Ω‖ = 1`
and `‖u‖ = 1` it is unitary; it multiplies the orthogonal complement of `Ω` by `u`. -/
def vacPhase (Ω : H) (u : ℂ) : H →L[ℂ] H :=
  (innerSL ℂ Ω).smulRight Ω + u • (ContinuousLinearMap.id ℂ H - (innerSL ℂ Ω).smulRight Ω)

theorem vacPhase_apply (Ω : H) (u : ℂ) (v : H) :
    vacPhase Ω u v = ⟪Ω, v⟫_ℂ • Ω + u • (v - ⟪Ω, v⟫_ℂ • Ω) := by
  simp [vacPhase]

/-- With `u = e^{iα}` this is the target's `V_α = P_Ω + e^{iα}(1 - P_Ω)`. -/
theorem vacPhase_exp (Ω : H) (α : ℝ) (v : H) :
    vacPhase Ω (Circle.exp α) v =
      ⟪Ω, v⟫_ℂ • Ω + Complex.exp (α * Complex.I) • (v - ⟪Ω, v⟫_ℂ • Ω) := by
  rw [vacPhase_apply, Circle.coe_exp]

variable {Ω : H}

theorem inner_vacPhase (hΩ : ⟪Ω, Ω⟫_ℂ = 1) (u : ℂ) (v : H) :
    ⟪Ω, vacPhase Ω u v⟫_ℂ = ⟪Ω, v⟫_ℂ := by
  rw [vacPhase_apply, inner_add_right, inner_smul_right, inner_smul_right, inner_sub_right,
    inner_smul_right, hΩ]
  ring

theorem vacPhase_vacuum (hΩ : ⟪Ω, Ω⟫_ℂ = 1) (u : ℂ) : vacPhase Ω u Ω = Ω := by
  rw [vacPhase_apply, hΩ, one_smul, sub_self, smul_zero, add_zero]

theorem vacPhase_comp (hΩ : ⟪Ω, Ω⟫_ℂ = 1) (u w : ℂ) (v : H) :
    vacPhase Ω u (vacPhase Ω w v) = vacPhase Ω (u * w) v := by
  rw [vacPhase_apply Ω u, inner_vacPhase hΩ, vacPhase_apply Ω w, vacPhase_apply Ω (u * w),
    add_sub_cancel_left, smul_smul]

theorem vacPhase_one (v : H) : vacPhase Ω 1 v = v := by
  rw [vacPhase_apply, one_smul, add_sub_cancel]

/-- `V_u` preserves inner products when `ū u = 1`. -/
theorem vacPhase_unitary (hΩ : ⟪Ω, Ω⟫_ℂ = 1) {u : ℂ} (hu : conj u * u = 1) (x y : H) :
    ⟪vacPhase Ω u x, vacPhase Ω u y⟫_ℂ = ⟪x, y⟫_ℂ := by
  set a := ⟪Ω, x⟫_ℂ with ha
  set b := ⟪Ω, y⟫_ℂ with hb
  set x' := x - a • Ω with hx'
  set y' := y - b • Ω with hy'
  have hx0 : ⟪Ω, x'⟫_ℂ = 0 := by rw [hx', inner_sub_right, inner_smul_right, hΩ, mul_one, sub_self]
  have hy0 : ⟪Ω, y'⟫_ℂ = 0 := by rw [hy', inner_sub_right, inner_smul_right, hΩ, mul_one, sub_self]
  have hx0' : ⟪x', Ω⟫_ℂ = 0 := by rw [← inner_conj_symm, hx0, map_zero]
  have hxe : x = a • Ω + x' := by rw [hx', add_sub_cancel]
  have hye : y = b • Ω + y' := by rw [hy', add_sub_cancel]
  rw [vacPhase_apply, vacPhase_apply, ← ha, ← hb, ← hx', ← hy']
  conv_rhs => rw [hxe, hye]
  simp only [inner_add_left, inner_add_right, inner_smul_left, inner_smul_right, hΩ, hy0, hx0']
  linear_combination ⟪x', y'⟫_ℂ * hu

/-- `V_u` commutes with every inner-product-preserving linear map that fixes `Ω`. -/
theorem vacPhase_comm (u : ℂ) (T : H →L[ℂ] H) (hT : ∀ x y, ⟪T x, T y⟫_ℂ = ⟪x, y⟫_ℂ)
    (hTΩ : T Ω = Ω) (v : H) : vacPhase Ω u (T v) = T (vacPhase Ω u v) := by
  have hc : ⟪Ω, T v⟫_ℂ = ⟪Ω, v⟫_ℂ := by
    calc ⟪Ω, T v⟫_ℂ = ⟪T Ω, T v⟫_ℂ := by rw [hTΩ]
      _ = ⟪Ω, v⟫_ℂ := hT Ω v
  rw [vacPhase_apply, vacPhase_apply, hc, map_add, map_smul, map_smul, map_sub, map_smul, hTΩ]

end Phase

section Twist

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]

theorem cpt_map_add (Θ : CPTOperator H) (x y : H) :
    Θ.toFun (x + y) = Θ.toFun x + Θ.toFun y :=
  Θ.toAntiunitaryInvolution.map_add x y

theorem cpt_map_smul (Θ : CPTOperator H) (c : ℂ) (x : H) :
    Θ.toFun (c • x) = conj c • Θ.toFun x :=
  Θ.toAntiunitaryInvolution.map_smulc c x

theorem cpt_map_sub (Θ : CPTOperator H) (x y : H) :
    Θ.toFun (x - y) = Θ.toFun x - Θ.toFun y :=
  Θ.toAntiunitaryInvolution.map_sub x y

variable {Ω : H}

/-- `Θ V_u Θ = V_{ū}` for an antiunitary `Θ` fixing `Ω`. -/
theorem cpt_conj_vacPhase (Θ : CPTOperator H) (hΘΩ : Θ.toFun Ω = Ω) (u : ℂ) (v : H) :
    Θ.toFun (vacPhase Ω u (Θ.toFun v)) = vacPhase Ω (conj u) v := by
  have hc : conj ⟪Ω, Θ.toFun v⟫_ℂ = ⟪Ω, v⟫_ℂ := by
    rw [inner_conj_symm]
    calc ⟪Θ.toFun v, Ω⟫_ℂ = ⟪Θ.toFun v, Θ.toFun Ω⟫_ℂ := by rw [hΘΩ]
      _ = ⟪Ω, v⟫_ℂ := Θ.antiunitary v Ω
  rw [vacPhase_apply, cpt_map_add, cpt_map_smul, cpt_map_smul, cpt_map_sub, cpt_map_smul, hΘΩ,
    Θ.involution, hc, vacPhase_apply]

theorem circle_conj_mul (u : Circle) : conj (u : ℂ) * u = 1 := by
  rw [Complex.conj_mul', Circle.norm_coe]
  norm_num

/-- **The twisted operator `Θ ∘ V_u`.** For `u` on the unit circle it is a `CPTOperator`:
antilinear (`V_u` is linear), antiunitary (`V_u` is unitary) and involutive
(`Θ V_u Θ V_u = V_{ū} V_u = V_{|u|²} = 1`). -/
def twist (Θ : CPTOperator H) (Ω : H) (hΩ : ⟪Ω, Ω⟫_ℂ = 1) (hΘΩ : Θ.toFun Ω = Ω)
    (u : Circle) : CPTOperator H where
  toFun v := Θ.toFun (vacPhase Ω u v)
  antilinear α β x y := by
    rw [map_add, map_smul, map_smul]
    exact Θ.antilinear α β _ _
  antiunitary x y := by
    rw [Θ.antiunitary, vacPhase_unitary hΩ (circle_conj_mul u)]
  involution x := by
    rw [cpt_conj_vacPhase Θ hΘΩ, vacPhase_comp hΩ, circle_conj_mul, vacPhase_one]

theorem twist_apply (Θ : CPTOperator H) (hΩ : ⟪Ω, Ω⟫_ℂ = 1) (hΘΩ : Θ.toFun Ω = Ω)
    (u : Circle) (v : H) :
    (twist Θ Ω hΩ hΘΩ u).toFun v = Θ.toFun (vacPhase Ω u v) := rfl

theorem twist_one_apply (Θ : CPTOperator H) (hΩ : ⟪Ω, Ω⟫_ℂ = 1) (hΘΩ : Θ.toFun Ω = Ω)
    (v : H) : (twist Θ Ω hΩ hΘΩ 1).toFun v = Θ.toFun v := by
  rw [twist_apply, Circle.coe_one, vacPhase_one]

/-- **Pairwise distinctness.** If some nonzero `e` is orthogonal to `Ω`, the maps `Θ ∘ V_u`
are pairwise distinct: `Θ V_u e = Θ V_w e` gives `u e = w e`. -/
theorem twist_injective (Θ : CPTOperator H) (hΩ : ⟪Ω, Ω⟫_ℂ = 1) (hΘΩ : Θ.toFun Ω = Ω)
    (hne : ∃ e : H, e ≠ 0 ∧ ⟪Ω, e⟫_ℂ = 0) :
    Function.Injective (fun u : Circle => (twist Θ Ω hΩ hΘΩ u).toFun) := by
  intro u w h
  obtain ⟨e, he, he0⟩ := hne
  have h1 := congrFun h e
  simp only [twist_apply] at h1
  have h2 := Θ.injective h1
  rw [vacPhase_apply, vacPhase_apply, he0, zero_smul, sub_zero, zero_add, zero_add] at h2
  have h3 : ((u : ℂ) - w) • e = 0 := by rw [sub_smul, h2, sub_self]
  rcases smul_eq_zero.mp h3 with h4 | h4
  · exact Circle.ext (sub_eq_zero.mp h4)
  · exact absurd h4 he

/-- **Control: the phase must be unimodular.** If some nonzero `e` is orthogonal to `Ω` and
`‖u‖ ≠ 1`, no `CPTOperator` has the map `Θ ∘ V_u` (it would stretch `e` by `‖u‖`). -/
theorem no_cpt_with_nonunit_phase (Θ : CPTOperator H) (hne : ∃ e : H, e ≠ 0 ∧ ⟪Ω, e⟫_ℂ = 0)
    (u : ℂ) (hu : ‖u‖ ≠ 1) :
    ¬ ∃ Θ' : CPTOperator H, ∀ v, Θ'.toFun v = Θ.toFun (vacPhase Ω u v) := by
  rintro ⟨Θ', hΘ'⟩
  obtain ⟨e, he, he0⟩ := hne
  have h1 := Θ'.preserves_norm e
  rw [hΘ', Θ.preserves_norm, vacPhase_apply, he0, zero_smul, sub_zero, zero_add,
    norm_smul] at h1
  have hpos : 0 < ‖e‖ := norm_pos_iff.mpr he
  exact hu (mul_right_cancel₀ hpos.ne' (h1.trans (one_mul _).symm))

end Twist

section Line

/-- Complex conjugation on `ℂ`, as a `CPTOperator`. -/
def conjCPT : CPTOperator ℂ where
  toFun z := conj z
  antilinear α β x y := by simp [smul_eq_mul, map_add, map_mul]
  antiunitary x y := by simp [mul_comm]
  involution x := by simp

theorem line_inner_one : ⟪(1 : ℂ), (1 : ℂ)⟫_ℂ = 1 := by simp

theorem conjCPT_one : conjCPT.toFun 1 = 1 := by simp [conjCPT]

/-- On the line `ℂ` with `Ω = 1` there is no nonzero vector orthogonal to `Ω`, and `V_u = id`. -/
theorem vacPhase_line (u : ℂ) (v : ℂ) : vacPhase (1 : ℂ) u v = v := by
  rw [vacPhase_apply]
  simp

theorem line_twists_coincide (u w : Circle) :
    (twist conjCPT 1 line_inner_one conjCPT_one u).toFun =
      (twist conjCPT 1 line_inner_one conjCPT_one w).toFun :=
  funext fun v => by rw [twist_apply, twist_apply, vacPhase_line, vacPhase_line]

/-- **Control: the orthogonal-vector hypothesis of `twist_injective` is load-bearing.** On the
line, `-1 ≠ 1` on the circle but the two twists are the same map. -/
theorem line_twist_not_injective :
    ¬ Function.Injective (fun u : Circle => (twist conjCPT 1 line_inner_one conjCPT_one u).toFun) :=
  fun hinj => Circle.neg_ne_self 1 (hinj (line_twists_coincide (-1) 1))

end Line

section Wightman

variable {FieldIndex : Type*} [Fintype FieldIndex] [DecidableEq FieldIndex]
  {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- **The operator-level CPT conclusion**, verbatim: the three conjuncts under the `∃ Θ` of
`WightmanReconstructionAntiunitaryProperty`, `jost_cpt_theorem` and
`cpt_theorem_unconditional` (checked by `rfl` below). No field operator occurs. -/
def CPTConclusion (qft : WightmanTheory FieldIndex H) (Θ : CPTOperator H) : Prop :=
  Θ.toFun qft.vacuum = qft.vacuum ∧
  (∀ (v : H), v ∈ qft.commonDomain → Θ.toFun v ∈ qft.commonDomain) ∧
  (∀ (a : MinkowskiSpace) (v : H), v ∈ qft.commonDomain →
    Θ.toFun (qft.poincareRep (a, 1) v) =
    qft.poincareRep ((-a : MinkowskiSpace), 1) (Θ.toFun v))

theorem property_iff (qft : WightmanTheory FieldIndex H) :
    WightmanReconstructionAntiunitaryProperty qft ↔
      JostPointReflectionProperty qft ∧ ∃ Θ : CPTOperator H, CPTConclusion qft Θ := Iff.rfl

/-- Shape check (no use of the axiom-backed proof): `jost_cpt_theorem`'s conclusion. -/
theorem jost_cpt_theorem_shape (qft : WightmanTheory FieldIndex H) :
    type_of% (jost_cpt_theorem qft) = ∃ Θ : CPTOperator H, CPTConclusion qft Θ := rfl

/-- Shape check: `cpt_theorem_unconditional`'s conclusion. -/
theorem cpt_theorem_unconditional_shape (qft : WightmanTheory FieldIndex H) :
    type_of% (cpt_theorem_unconditional qft) = ∃ Θ : CPTOperator H, CPTConclusion qft Θ := rfl

/-- Shape check: `cpt_implies_equal_masses_unconditional` keeps only the third conjunct. -/
theorem cpt_implies_equal_masses_unconditional_shape (qft : WightmanTheory FieldIndex H) :
    type_of% (cpt_implies_equal_masses_unconditional qft) =
      ∃ Θ : CPTOperator H, (∀ (a : MinkowskiSpace) (v : H), v ∈ qft.commonDomain →
        Θ.toFun (qft.poincareRep (a, 1) v) =
        qft.poincareRep ((-a : MinkowskiSpace), 1) (Θ.toFun v)) := rfl

/-- Shape check: the antiunitary axiom's statement at `qft`. -/
theorem antiunitary_axiom_shape (qft : WightmanTheory FieldIndex H) :
    type_of% (@wightman_reconstruction_antiunitary_axiom FieldIndex _ _ H _ _ _ qft) =
      (JostPointReflectionProperty qft → WightmanReconstructionAntiunitaryProperty qft) := rfl

theorem vacuum_inner_self (qft : WightmanTheory FieldIndex H) :
    ⟪qft.vacuum, qft.vacuum⟫_ℂ = 1 := by
  rw [inner_self_eq_norm_sq_to_K, qft.vacuum_norm]
  norm_num

/-- `Θ ∘ V_u` with `Ω` the theory's vacuum. -/
def qftTwist (qft : WightmanTheory FieldIndex H) (Θ : CPTOperator H)
    (hΘ : Θ.toFun qft.vacuum = qft.vacuum) (u : Circle) : CPTOperator H :=
  twist Θ qft.vacuum (vacuum_inner_self qft) hΘ u

theorem qftTwist_apply (qft : WightmanTheory FieldIndex H) (Θ : CPTOperator H)
    (hΘ : Θ.toFun qft.vacuum = qft.vacuum) (u : Circle) (v : H) :
    (qftTwist qft Θ hΘ u).toFun v = Θ.toFun (vacPhase qft.vacuum u v) := rfl

theorem qftTwist_one_apply (qft : WightmanTheory FieldIndex H) (Θ : CPTOperator H)
    (hΘ : Θ.toFun qft.vacuum = qft.vacuum) (v : H) :
    (qftTwist qft Θ hΘ 1).toFun v = Θ.toFun v :=
  twist_one_apply Θ (vacuum_inner_self qft) hΘ v

theorem vacPhase_mem_domain (qft : WightmanTheory FieldIndex H) (u : ℂ) {v : H}
    (hv : v ∈ qft.commonDomain) : vacPhase qft.vacuum u v ∈ qft.commonDomain := by
  rw [vacPhase_apply]
  exact qft.commonDomain.add_mem (qft.commonDomain.smul_mem _ qft.vacuum_in_domain)
    (qft.commonDomain.smul_mem _
      (qft.commonDomain.sub_mem hv (qft.commonDomain.smul_mem _ qft.vacuum_in_domain)))

/-- **Target 1 (generic).** For every Wightman theory and every `Θ` meeting the three conjuncts,
every `Θ ∘ V_u` (`u` on the unit circle) is a `CPTOperator` meeting them too. -/
theorem twist_conclusion (qft : WightmanTheory FieldIndex H) (Θ : CPTOperator H)
    (hΘ : CPTConclusion qft Θ) (u : Circle) :
    CPTConclusion qft (qftTwist qft Θ hΘ.1 u) := by
  have hΩ := vacuum_inner_self qft
  refine ⟨?_, ?_, ?_⟩
  · rw [qftTwist_apply, vacPhase_vacuum hΩ, hΘ.1]
  · intro v hv
    exact hΘ.2.1 _ (vacPhase_mem_domain qft u hv)
  · intro a v hv
    rw [qftTwist_apply, qftTwist_apply,
      vacPhase_comm (u : ℂ) (qft.poincareRep (a, 1)) (qft.poincareRep_unitary (a, 1))
        (qft.vacuum_invariant (a, 1)),
      hΘ.2.2 a _ (vacPhase_mem_domain qft u hv)]

/-- A nontrivial theory has a nonzero vector orthogonal to the vacuum: the part of some
`φ_α(f) Ω` orthogonal to `Ω`. -/
theorem exists_orthogonal_of_isNontrivial (qft : WightmanTheory FieldIndex H)
    (h : qft.isNontrivial) : ∃ e : H, e ≠ 0 ∧ ⟪qft.vacuum, e⟫_ℂ = 0 := by
  obtain ⟨α, f, hf⟩ := h
  set v : H := (qft.fieldMap α f ⟨qft.vacuum, qft.vacuum_in_domain⟩ : H) with hv
  refine ⟨v - ⟪qft.vacuum, v⟫_ℂ • qft.vacuum, ?_, ?_⟩
  · intro h0
    apply hf
    exact ⟨⟪qft.vacuum, v⟫_ℂ, Subtype.ext (sub_eq_zero.mp h0)⟩
  · rw [inner_sub_right, inner_smul_right, vacuum_inner_self, mul_one, sub_self]

/-- **Target 2 (generic).** In a nontrivial theory the twists are pairwise distinct. -/
theorem qftTwist_injective (qft : WightmanTheory FieldIndex H) (Θ : CPTOperator H)
    (hΘ : Θ.toFun qft.vacuum = qft.vacuum) (hnt : qft.isNontrivial) :
    Function.Injective (fun u : Circle => (qftTwist qft Θ hΘ u).toFun) :=
  twist_injective Θ (vacuum_inner_self qft) hΘ (exists_orthogonal_of_isNontrivial qft hnt)

/-- The same in the angle parametrisation: `α ↦ Θ ∘ V_{e^{iα}}` is injective on `[0, 2π)`. -/
theorem qftTwist_exp_injOn (qft : WightmanTheory FieldIndex H) (Θ : CPTOperator H)
    (hΘ : Θ.toFun qft.vacuum = qft.vacuum) (hnt : qft.isNontrivial) :
    Set.InjOn (fun α : ℝ => (qftTwist qft Θ hΘ (Circle.exp α)).toFun)
      (Set.Ico 0 (2 * Real.pi)) :=
  (qftTwist_injective qft Θ hΘ hnt).comp_injOn (Circle.exp_injOn_Ico (by simp))

/-- From any witness of the axiom's conclusion (assumed here, not derived), every unit phase
gives another witness, built from the witness's own operator. -/
theorem property_circle (qft : WightmanTheory FieldIndex H)
    (h : WightmanReconstructionAntiunitaryProperty qft) (u : Circle) :
    ∃ Θ' : CPTOperator H, CPTConclusion qft Θ' ∧
      ∀ v, Θ'.toFun v = h.cptOperator.toFun (vacPhase qft.vacuum u v) :=
  ⟨qftTwist qft h.cptOperator h.2.choose_spec.1 u,
    twist_conclusion qft h.cptOperator h.2.choose_spec u, fun _ => rfl⟩

/-- For a nontrivial theory, a witness of the axiom's conclusion (assumed) yields an injective
circle of witnesses whose value at `1` is the given operator. -/
theorem property_circle_injective (qft : WightmanTheory FieldIndex H)
    (h : WightmanReconstructionAntiunitaryProperty qft) (hnt : qft.isNontrivial) :
    ∃ F : Circle → CPTOperator H, Function.Injective (fun u => (F u).toFun) ∧
      (∀ u, CPTConclusion qft (F u)) ∧ (F 1).toFun = h.cptOperator.toFun :=
  ⟨qftTwist qft h.cptOperator h.2.choose_spec.1,
    qftTwist_injective qft h.cptOperator h.2.choose_spec.1 hnt,
    twist_conclusion qft h.cptOperator h.2.choose_spec,
    funext (qftTwist_one_apply qft h.cptOperator h.2.choose_spec.1)⟩

/-- **The field law** `Θ φ_α(f) x = φ_α(θ f) Θ x` on the common domain, i.e. the reading
`Θ φ_α(f) Θ⁻¹ = φ_α(θ f)` (`Θ⁻¹ = Θ`), for a test-function map `θ`. For a hermitian scalar field
the Streater–Wightman CPT law is the case `θ f = f ∘ (-·)` (real test functions). The `hdom`
argument only builds the domain vector `Θ x`; by proof irrelevance its choice does not matter. -/
def FieldLaw (qft : WightmanTheory FieldIndex H) (Θ : CPTOperator H)
    (hdom : ∀ v, v ∈ qft.commonDomain → Θ.toFun v ∈ qft.commonDomain)
    (θ : SchwartzSpace4 → SchwartzSpace4) : Prop :=
  ∀ (α : FieldIndex) (f : SchwartzSpace4) (x : qft.commonDomain),
    Θ.toFun (qft.fieldMap α f x : H) = (qft.fieldMap α (θ f) ⟨Θ.toFun x, hdom x x.2⟩ : H)

theorem fieldMap_at_fixed_vacuum (qft : WightmanTheory FieldIndex H) (Θ : CPTOperator H)
    (hvac : Θ.toFun qft.vacuum = qft.vacuum) (α : FieldIndex) (g : SchwartzSpace4)
    (p : Θ.toFun qft.vacuum ∈ qft.commonDomain) :
    (qft.fieldMap α g ⟨Θ.toFun qft.vacuum, p⟩ : H) =
      (qft.fieldMap α g ⟨qft.vacuum, qft.vacuum_in_domain⟩ : H) := by
  have : (⟨Θ.toFun qft.vacuum, p⟩ : qft.commonDomain) = ⟨qft.vacuum, qft.vacuum_in_domain⟩ :=
    Subtype.ext hvac
  rw [this]

/-- **The field law pins the phase.** If `Θ` meets the conclusion and the field law for `θ`,
and some `φ_α(θ f) Ω` is not a multiple of `Ω`, then the twist `Θ ∘ V_u` (which meets the
conclusion for every `u`, `twist_conclusion`) meets the field law for `θ` exactly when `u = 1`.
Mechanism: at `x = Ω`, `Θ V_u φ(f) Ω = c̄ Ω + ū (φ(θf) Ω - c̄ Ω)` with `c = ⟪Ω, φ(f) Ω⟫`, while
the law demands `φ(θf) Ω`. -/
theorem twist_fieldLaw_iff (qft : WightmanTheory FieldIndex H) (Θ : CPTOperator H)
    (hΘ : CPTConclusion qft Θ) (θ : SchwartzSpace4 → SchwartzSpace4)
    (hlaw : FieldLaw qft Θ hΘ.2.1 θ)
    (hθ : ∃ (α : FieldIndex) (f : SchwartzSpace4), ¬ ∃ c : ℂ,
      (qft.fieldMap α (θ f) ⟨qft.vacuum, qft.vacuum_in_domain⟩ : H) = c • qft.vacuum)
    (u : Circle) :
    FieldLaw qft (qftTwist qft Θ hΘ.1 u) (twist_conclusion qft Θ hΘ u).2.1 θ ↔ u = 1 := by
  constructor
  · intro hL
    obtain ⟨α, f, hf⟩ := hθ
    set Ω := qft.vacuum with hΩdef
    set vacD : qft.commonDomain := ⟨qft.vacuum, qft.vacuum_in_domain⟩ with hvacD
    set w : H := (qft.fieldMap α f vacD : H) with hw
    set z : H := (qft.fieldMap α (θ f) vacD : H) with hz
    set c := ⟪Ω, w⟫_ℂ with hc
    have hΘw : Θ.toFun w = z := by
      rw [hw, hlaw α f vacD]
      exact fieldMap_at_fixed_vacuum qft Θ hΘ.1 α (θ f) _
    have hE := hL α f vacD
    rw [fieldMap_at_fixed_vacuum qft _ (twist_conclusion qft Θ hΘ u).1 α (θ f) _] at hE
    rw [qftTwist_apply, ← hw, vacPhase_apply, cpt_map_add, cpt_map_smul, cpt_map_smul,
      cpt_map_sub, cpt_map_smul, hΘ.1, hΘw, ← hz] at hE
    have hE' := eq_sub_of_add_eq' hE
    have h0 : (conj (u : ℂ) - 1) • (z - conj c • Ω) = 0 := by
      rw [sub_smul, one_smul, hE', sub_self]
    rcases smul_eq_zero.mp h0 with h1 | h1
    · have h2 : conj (u : ℂ) = 1 := sub_eq_zero.mp h1
      apply Circle.ext
      have h3 := congrArg (starRingEnd ℂ) h2
      simpa using h3
    · exact absurd ⟨conj c, sub_eq_zero.mp h1⟩ hf
  · rintro rfl α f x
    simp only [qftTwist_one_apply]
    exact hlaw α f x

/-- For an involutive (hence surjective) `θ`, the side condition of `twist_fieldLaw_iff` is
`qft.isNontrivial`. -/
theorem exists_not_vacuum_multiple_of_involutive (qft : WightmanTheory FieldIndex H)
    (θ : SchwartzSpace4 → SchwartzSpace4) (hθ : Function.Involutive θ)
    (hnt : qft.isNontrivial) :
    ∃ (α : FieldIndex) (f : SchwartzSpace4), ¬ ∃ c : ℂ,
      (qft.fieldMap α (θ f) ⟨qft.vacuum, qft.vacuum_in_domain⟩ : H) = c • qft.vacuum := by
  obtain ⟨α, g, hg⟩ := hnt
  refine ⟨α, θ g, ?_⟩
  rw [hθ g]
  rintro ⟨c, hc⟩
  exact hg ⟨c, Subtype.ext hc⟩

/-- **Generic non-entailment.** In a nontrivial theory, if SOME operator meets the conclusion
and the field law for an involutive `θ`, then the conclusion does not entail that law: not every
`CPTOperator` meeting the conclusion meets it (the twist at `u = e^{iπ}` does not). -/
theorem conclusion_not_entails_fieldLaw_of_witness (qft : WightmanTheory FieldIndex H)
    (θ : SchwartzSpace4 → SchwartzSpace4) (hθ : Function.Involutive θ)
    (hnt : qft.isNontrivial) (Θ : CPTOperator H) (hΘ : CPTConclusion qft Θ)
    (hlaw : FieldLaw qft Θ hΘ.2.1 θ) :
    ¬ ∀ (Θ' : CPTOperator H) (h : CPTConclusion qft Θ'), FieldLaw qft Θ' h.2.1 θ :=
  fun hall => Circle.exp_pi_ne_one
    ((twist_fieldLaw_iff qft Θ hΘ θ hlaw (exists_not_vacuum_multiple_of_involutive qft θ hθ hnt)
      _).mp (hall _ (twist_conclusion qft Θ hΘ _)))

end Wightman

/-! ## Concrete instances and checks -/

example : vacPhase (1 : ℂ) (Circle.exp Real.pi) 5 = 5 := vacPhase_line _ 5

example (u : Circle) : (twist conjCPT 1 line_inner_one conjCPT_one u).toFun Complex.I = -Complex.I := by
  rw [twist_apply, vacPhase_line]
  simp [conjCPT]

#check @twist
#check @twist_conclusion
#check @qftTwist_injective
#check @qftTwist_exp_injOn
#check @property_circle_injective
#check @twist_fieldLaw_iff
#check @conclusion_not_entails_fieldLaw_of_witness
#check @no_cpt_with_nonunit_phase
#check @line_twist_not_injective

assert_pure_kernel vacPhase_apply
assert_pure_kernel vacPhase_exp
assert_pure_kernel inner_vacPhase
assert_pure_kernel vacPhase_vacuum
assert_pure_kernel vacPhase_comp
assert_pure_kernel vacPhase_one
assert_pure_kernel vacPhase_unitary
assert_pure_kernel vacPhase_comm
assert_pure_kernel cpt_conj_vacPhase
assert_pure_kernel circle_conj_mul
assert_pure_kernel twist
assert_pure_kernel twist_apply
assert_pure_kernel twist_one_apply
assert_pure_kernel twist_injective
assert_pure_kernel no_cpt_with_nonunit_phase
assert_pure_kernel conjCPT
assert_pure_kernel line_twists_coincide
assert_pure_kernel line_twist_not_injective
assert_pure_kernel property_iff
assert_pure_kernel jost_cpt_theorem_shape
assert_pure_kernel cpt_theorem_unconditional_shape
assert_pure_kernel cpt_implies_equal_masses_unconditional_shape
assert_pure_kernel antiunitary_axiom_shape
assert_pure_kernel vacuum_inner_self
assert_pure_kernel qftTwist
assert_pure_kernel twist_conclusion
assert_pure_kernel exists_orthogonal_of_isNontrivial
assert_pure_kernel qftTwist_injective
assert_pure_kernel qftTwist_exp_injOn
assert_pure_kernel property_circle
assert_pure_kernel property_circle_injective
assert_pure_kernel fieldMap_at_fixed_vacuum
assert_pure_kernel twist_fieldLaw_iff
assert_pure_kernel exists_not_vacuum_multiple_of_involutive
assert_pure_kernel conclusion_not_entails_fieldLaw_of_witness
assert_pure_kernel vacPhase
assert_pure_kernel cpt_map_add
assert_pure_kernel cpt_map_smul
assert_pure_kernel cpt_map_sub
assert_pure_kernel line_inner_one
assert_pure_kernel conjCPT_one
assert_pure_kernel vacPhase_line
assert_pure_kernel CPTConclusion
assert_pure_kernel qftTwist_apply
assert_pure_kernel qftTwist_one_apply
assert_pure_kernel vacPhase_mem_domain
assert_pure_kernel FieldLaw

#print axioms twist
#print axioms twist_conclusion
#print axioms twist_injective
#print axioms qftTwist_injective
#print axioms qftTwist_exp_injOn
#print axioms property_circle
#print axioms property_circle_injective
#print axioms twist_fieldLaw_iff
#print axioms exists_not_vacuum_multiple_of_involutive
#print axioms conclusion_not_entails_fieldLaw_of_witness
#print axioms no_cpt_with_nonunit_phase
#print axioms line_twist_not_injective
#print axioms jost_cpt_theorem_shape
#print axioms cpt_theorem_unconditional_shape
#print axioms cpt_implies_equal_masses_unconditional_shape
#print axioms antiunitary_axiom_shape
#print axioms vacPhase
#print axioms vacPhase_apply
#print axioms vacPhase_exp
#print axioms inner_vacPhase
#print axioms vacPhase_vacuum
#print axioms vacPhase_comp
#print axioms vacPhase_one
#print axioms vacPhase_unitary
#print axioms vacPhase_comm
#print axioms cpt_map_add
#print axioms cpt_map_smul
#print axioms cpt_map_sub
#print axioms cpt_conj_vacPhase
#print axioms circle_conj_mul
#print axioms twist_apply
#print axioms twist_one_apply
#print axioms conjCPT
#print axioms line_inner_one
#print axioms conjCPT_one
#print axioms vacPhase_line
#print axioms line_twists_coincide
#print axioms CPTConclusion
#print axioms property_iff
#print axioms vacuum_inner_self
#print axioms qftTwist
#print axioms qftTwist_apply
#print axioms qftTwist_one_apply
#print axioms vacPhase_mem_domain
#print axioms exists_orthogonal_of_isNontrivial
#print axioms FieldLaw
#print axioms fieldMap_at_fixed_vacuum
-- For comparison: the in-tree carriers of the conclusion name the project axioms.
#print axioms jost_cpt_theorem

end PhysProof.S1062CPT
