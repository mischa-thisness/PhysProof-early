/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# Antiunitary conjugation of projections and PVMs: `Θ P Θ` and the CPT commutation bridge (s714)

The antiunitary sibling of `UnitaryConjugation.lean` (s646), built as the
functional-calculus-independent half of the Stone-bridge plan
(`META/stone-bridge-plan-2026-06-14.md`, Gap 2). The consumer is the CPT
mass-gap wall: `cpt_preserves_mass_gap` (CPTTheorem.lean) needs the CPT
operator `Θ` to commute with the Hamiltonian's spectral projections, and
session 711 landed the reduction from that commutation
(`cpt_preserves_mass_gap_of_pvm_commutes`). This module builds everything on
the antiunitary side of the remaining gap — all proved, no axiom, no sorry:

* `AntiunitaryInvolution`         — the generic math core of a CPT operator
  (antilinear, antiunitary, involutive), field-for-field compatible with
  `CPTOperator` so physics-layer conversion is definitional;
* basic calculus                  — `map_zero/add/smulc/neg/sub/sum`,
  `norm_map`, `isometry`, `continuous`, `injective`;
* `conjCLM`                       — conjugation `Θ ∘ A ∘ Θ` of a bounded
  operator is again a bounded operator (antilinear ∘ linear ∘ antilinear
  is linear; the norm bound transports along the isometry);
* `conjProj`                      — conjugation of an `OrthogonalProjection`
  is an `OrthogonalProjection` (idempotence by involution; self-adjointness
  by a four-step antiunitary/adjoint chain), with `conjProj_conjProj = id`
  and `conjProj_eq_zero_iff`;
* `conjPVM`                       — conjugation of a `ProjectionValuedMeasure`
  is a `ProjectionValuedMeasure`; σ-additivity transports along the
  isometry's continuity plus additivity of `Θ` under finite sums;
* `conjPVM_fixed_iff_commutes`    — the bridge: the conjugated PVM is fixed
  (pointwise on Borel sets) **iff** `Θ` commutes with every spectral
  projection — the right-hand side is verbatim the `hcomm` hypothesis the
  s711 CPT reduction consumes;
* `conjPVM_proj_eq_zero_iff` and the mass-gap conjunct transports — an
  antiunitary involution preserves the mass-gap *shape* of a PVM (empty
  window `(0,Δ)` and non-vacuous mass `[Δ,∞)` both transport).

What this module deliberately does NOT do (honesty scope): it does not
derive PVM fixity from the translation-intertwining hypothesis. That step —
`Θ P₀ Θ = P₀` ⟹ `Θ E(S) Θ = E(S)` — is the spectral functional calculus
(`E(S) = 1_S(P₀)`, real indicators fixed by antilinear conjugation), which
is the plan's named multi-session build. It also does not touch
`WightmanTheory`: connecting `poincareRep` to `spectralMeasureH` is the
open decision `prop-2026-06-15-002` (options A/B/C), which belongs to the
project owner, not to a loop iteration.

Physics: an antiunitary involution is the Wigner form of a CPT symmetry.
That conjugating by it preserves every projection-lattice fact and the
mass-gap shape of a spectral measure is the operator-theoretic skeleton of
"the lightest glueball is its own CPT conjugate" (Streater & Wightman,
Thm 4-4) — the physical content the CPT wall is waiting to inherit.

Charter Layer 1 — unbounded-operator spectral theory (bounded/PVM stratum).

## References
* Streater & Wightman, *PCT, Spin and Statistics*, Thm 4-4.
* Reed & Simon, *Methods of Modern Mathematical Physics I*, VIII.4 —
  Stone's theorem; antiunitary symmetries (Wigner's theorem context).
-/

/- @dashboard
id: antiunitary_conjugation
label: Antiunitary conjugation of PVMs (AntiunitaryConjugation)
phase: 1
difficulty: medium
blocks:
blockedBy:
desc: Defines AntiunitaryInvolution (antilinear, antiunitary, involutive — the generic math core of a CPT operator) and proves conjugation Θ A Θ preserves bounded operators (conjCLM), orthogonal projections (conjProj), and projection-valued measures (conjPVM), with the bridge conjPVM_fixed_iff_commutes and mass-gap window/mass-presence transports.
relevance: The functional-calculus-independent half of the Stone-bridge plan (Gap 2), built for the CPT mass-gap wall: cpt_preserves_mass_gap_of_pvm_commutes (s711, CPTTheorem.lean) consumes exactly the commutation hypothesis this module's bridge trades with PVM fixity. The transports conjPVM_gap_window_iff and conjPVM_mass_present_iff say an antiunitary involution cannot open or close a mass gap — the operator-theoretic skeleton of Streater-Wightman Thm 4-4. Deliberately does NOT derive PVM fixity from translation intertwining; that is the named spectral-calculus build.
ref: PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean, PhysProof/Analysis/UnboundedOperator/AntiunitaryFunctionalCalculus.lean, PhysProof/Physics/QFT/Axioms/CPTTheorem.lean, META/stone-bridge-plan-2026-06-14.md
integrity: 100
findings: 0
contagion: 0
links:
  - Streater & Wightman, PCT Spin and Statistics | https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that | book
  - Projection-valued measure (Wikipedia) | https://en.wikipedia.org/wiki/Projection-valued_measure | wiki
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Ch. VII-VIII | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
---
# Antiunitary conjugation of projections and PVMs

The antiunitary sibling of `UnitaryConjugation.lean` (s714): a Wigner-form CPT operator
`Θ` conjugates bounded operators, orthogonal projections, and PVMs into the same kind of
object, and the conjugated PVM is fixed iff `Θ` commutes with every spectral projection —
verbatim the hypothesis the s711 CPT mass-gap reduction consumes. Both mass-gap conjuncts
(empty window, mass present) transport. Sorry-free, zero axioms.
-/
/- PLAIN
Imagine a strange mirror that flips a picture and also swaps the sense of clockwise and counterclockwise; this file proves that viewing any measuring apparatus through such a **mirror** yields another legitimate apparatus of exactly the same kind, and that the mirrored apparatus is indistinguishable from the original precisely when the mirror commutes with every one of its yes/no filters. In particular, no such mirror can create or destroy an energy gap.
confidence: 72
breaks: an optical mirror is linear, while the whole point of antiunitarity is complex-conjugation of amplitudes, which no picture-flip captures
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="40" y1="10" x2="40" y2="70" stroke="var(--text3)" stroke-dasharray="3 3"/>
  <path d="M14 40 L32 26" stroke="var(--text2)" stroke-width="2"/>
  <path d="M29 25 L33 25 L32 29" stroke="var(--text2)"/>
  <path d="M66 40 L48 26" stroke="var(--green)" stroke-width="2"/>
  <path d="M51 25 L47 25 L48 29" stroke="var(--green)"/>
  <path d="M18 56 a8 8 0 1 1 2 6" stroke="var(--amber)"/>
  <path d="M60 62 a8 8 0 1 0 -2 -6" stroke="var(--amber)"/>
  <text x="14" y="76" font-size="6" fill="var(--amber)" stroke="none">cw</text><text x="60" y="76" font-size="6" fill="var(--amber)" stroke="none">ccw</text>
  <text x="34" y="16" font-size="7" fill="var(--text3)" stroke="none">mirror</text></svg>
-/


import PhysProof.Analysis.UnboundedOperator.SpectralMeasure

namespace PhysProof

open scoped ComplexConjugate

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]

/-! ### The antiunitary involution -/

/-- **Antiunitary involution** — the generic mathematical core of a CPT
    operator: an antilinear, antiunitary, involutive self-map of a complex
    inner-product space. The fields mirror `CPTOperator`
    (PhysProof/Physics/QFT/Axioms/CPTTheorem.lean) exactly, so the
    physics-layer conversion is field-for-field. Kept in the Analysis
    layer because none of the mathematics below is specific to QFT. -/
structure AntiunitaryInvolution (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] where
  /-- The underlying map on H. -/
  toFun : H → H
  /-- Antilinearity: `Θ(αx + βy) = ᾱΘx + β̄Θy`. -/
  antilinear : ∀ (α β : ℂ) (x y : H),
    toFun (α • x + β • y) = starRingEnd ℂ α • toFun x + starRingEnd ℂ β • toFun y
  /-- Antiunitarity: `⟨Θx, Θy⟩ = ⟨y, x⟩`. -/
  antiunitary : ∀ (x y : H), @inner ℂ H _ (toFun x) (toFun y) = @inner ℂ H _ y x
  /-- Involutivity: `Θ² = id`. -/
  involution : ∀ (x : H), toFun (toFun x) = x

namespace AntiunitaryInvolution

variable (Θ : AntiunitaryInvolution H)

@[simp] theorem map_zero : Θ.toFun 0 = 0 := by
  have h := Θ.antilinear 0 0 0 0
  simpa using h

theorem map_add (x y : H) : Θ.toFun (x + y) = Θ.toFun x + Θ.toFun y := by
  have h := Θ.antilinear 1 1 x y
  simpa using h

/-- Conjugate-homogeneity: `Θ(c • x) = c̄ • Θx`. -/
theorem map_smulc (c : ℂ) (x : H) :
    Θ.toFun (c • x) = starRingEnd ℂ c • Θ.toFun x := by
  have h := Θ.antilinear c 0 x 0
  simpa using h

theorem map_neg (x : H) : Θ.toFun (-x) = -Θ.toFun x := by
  have h := Θ.map_smulc (-1) x
  simpa using h

theorem map_sub (x y : H) : Θ.toFun (x - y) = Θ.toFun x - Θ.toFun y := by
  rw [sub_eq_add_neg, Θ.map_add, Θ.map_neg, sub_eq_add_neg]

/-- The additive-monoid-hom packaging of `Θ` (for `map_sum` and friends). -/
def addHom : H →+ H := AddMonoidHom.mk' Θ.toFun Θ.map_add

@[simp] theorem addHom_apply (x : H) : Θ.addHom x = Θ.toFun x := rfl

theorem map_sum {ι : Type*} (s : Finset ι) (v : ι → H) :
    Θ.toFun (∑ i ∈ s, v i) = ∑ i ∈ s, Θ.toFun (v i) := by
  classical
  refine Finset.cons_induction_on s (by simp) (fun a t hat ih => ?_)
  rw [Finset.sum_cons, Finset.sum_cons, Θ.map_add, ih]

theorem norm_map (x : H) : ‖Θ.toFun x‖ = ‖x‖ := by
  have h := Θ.antiunitary x x
  rw [@inner_self_eq_norm_sq_to_K ℂ H, @inner_self_eq_norm_sq_to_K ℂ H] at h
  have h2 : ‖Θ.toFun x‖ ^ 2 = ‖x‖ ^ 2 := by exact_mod_cast h
  exact (pow_left_inj₀ (norm_nonneg _) (norm_nonneg _) two_ne_zero).mp h2

theorem isometry : Isometry Θ.toFun :=
  Isometry.of_dist_eq fun x y => by
    rw [dist_eq_norm, dist_eq_norm, ← Θ.map_sub, Θ.norm_map]

theorem continuous : Continuous Θ.toFun := Θ.isometry.continuous

theorem involutive : Function.Involutive Θ.toFun := Θ.involution

theorem injective : Function.Injective Θ.toFun := Θ.involutive.injective

theorem surjective : Function.Surjective Θ.toFun := Θ.involutive.surjective

end AntiunitaryInvolution

/-! ### Conjugation of bounded operators and orthogonal projections -/

section Conjugation

variable [CompleteSpace H] (Θ : AntiunitaryInvolution H)

namespace AntiunitaryInvolution

/-- **Conjugation `Θ A Θ` of a bounded operator.** Antilinear ∘ linear ∘
    antilinear is linear (the two conjugations cancel on scalars), and the
    operator norm transports along the isometry. -/
noncomputable def conjCLM (A : H →L[ℂ] H) : H →L[ℂ] H :=
  LinearMap.mkContinuous
    { toFun := fun x => Θ.toFun (A (Θ.toFun x))
      map_add' := fun x y => by
        rw [Θ.map_add, _root_.map_add, Θ.map_add]
      map_smul' := fun c x => by
        simp only [RingHom.id_apply, Θ.map_smulc, map_smul,
          starRingEnd_self_apply] }
    ‖A‖ (fun x => by
      simp only [LinearMap.coe_mk, AddHom.coe_mk]
      rw [Θ.norm_map]
      calc ‖A (Θ.toFun x)‖ ≤ ‖A‖ * ‖Θ.toFun x‖ := A.le_opNorm _
        _ = ‖A‖ * ‖x‖ := by rw [Θ.norm_map])

@[simp] theorem conjCLM_apply (A : H →L[ℂ] H) (x : H) :
    Θ.conjCLM A x = Θ.toFun (A (Θ.toFun x)) := rfl

/-- **Conjugation of an orthogonal projection is an orthogonal
    projection.** Idempotence is the involution collapsing the middle
    `ΘΘ`; self-adjointness is a four-step chain alternating the
    antiunitary identity and the projection's self-adjointness. -/
noncomputable def conjProj (P : OrthogonalProjection H) : OrthogonalProjection H where
  toClm := Θ.conjCLM P.toClm
  idempotent := by
    ext x
    simp only [ContinuousLinearMap.comp_apply, conjCLM_apply, Θ.involution,
      P.apply_apply]
  self_adjoint := by
    intro x y
    show @inner ℂ H _ (Θ.toFun (P.toClm (Θ.toFun x))) y
        = @inner ℂ H _ x (Θ.toFun (P.toClm (Θ.toFun y)))
    -- ⟨ΘPΘx, y⟩ = ⟨ΘPΘx, ΘΘy⟩ = ⟨Θy, PΘx⟩ = ⟨PΘy, Θx⟩ = ⟨ΘΘx, ΘPΘy⟩ = ⟨x, ΘPΘy⟩
    calc @inner ℂ H _ (Θ.toFun (P.toClm (Θ.toFun x))) y
        = @inner ℂ H _ (Θ.toFun (P.toClm (Θ.toFun x))) (Θ.toFun (Θ.toFun y)) := by
          rw [Θ.involution]
      _ = @inner ℂ H _ (Θ.toFun y) (P.toClm (Θ.toFun x)) :=
          Θ.antiunitary _ _
      _ = @inner ℂ H _ (P.toClm (Θ.toFun y)) (Θ.toFun x) :=
          (P.self_adjoint _ _).symm
      _ = @inner ℂ H _ (Θ.toFun (Θ.toFun x)) (Θ.toFun (P.toClm (Θ.toFun y))) :=
          (Θ.antiunitary (Θ.toFun x) (P.toClm (Θ.toFun y))).symm
      _ = @inner ℂ H _ x (Θ.toFun (P.toClm (Θ.toFun y))) := by
          rw [Θ.involution]

@[simp] theorem conjProj_apply (P : OrthogonalProjection H) (x : H) :
    (Θ.conjProj P).toClm x = Θ.toFun (P.toClm (Θ.toFun x)) := rfl

/-- Two orthogonal projections with the same underlying CLM are equal. -/
theorem _root_.PhysProof.OrthogonalProjection.ext
    {P Q : OrthogonalProjection H} (h : P.toClm = Q.toClm) : P = Q := by
  cases P; cases Q
  simpa using h

theorem conjProj_zero : Θ.conjProj OrthogonalProjection.zero =
    OrthogonalProjection.zero := by
  refine OrthogonalProjection.ext ?_
  ext x
  simp only [conjProj_apply, OrthogonalProjection.zero,
    ContinuousLinearMap.zero_apply, Θ.map_zero]

theorem conjProj_id : Θ.conjProj OrthogonalProjection.id =
    OrthogonalProjection.id := by
  refine OrthogonalProjection.ext ?_
  ext x
  simp only [conjProj_apply, OrthogonalProjection.id,
    ContinuousLinearMap.id_apply, Θ.involution]

/-- Conjugation is an involution on projections. -/
theorem conjProj_conjProj (P : OrthogonalProjection H) :
    Θ.conjProj (Θ.conjProj P) = P := by
  refine OrthogonalProjection.ext ?_
  ext x
  simp only [conjProj_apply, Θ.involution]

/-- A conjugated projection vanishes iff the original does — the lever the
    mass-gap conjunct transports ride on. -/
theorem conjProj_eq_zero_iff (P : OrthogonalProjection H) :
    Θ.conjProj P = OrthogonalProjection.zero ↔
    P = OrthogonalProjection.zero := by
  constructor
  · intro h
    have := congrArg Θ.conjProj h
    rwa [Θ.conjProj_conjProj, Θ.conjProj_zero] at this
  · intro h
    rw [h, Θ.conjProj_zero]

/-! ### Conjugation of projection-valued measures -/

/-- **Conjugation of a PVM is a PVM.** The set-algebra laws transport by
    the involution; σ-additivity transports by continuity of the isometry
    `Θ` plus additivity under finite sums. -/
noncomputable def conjPVM (E : ProjectionValuedMeasure H) : ProjectionValuedMeasure H where
  proj := fun S => Θ.conjProj (E.proj S)
  proj_empty := by rw [E.proj_empty, Θ.conjProj_zero]
  proj_univ := by rw [E.proj_univ, Θ.conjProj_id]
  proj_inter := by
    intro S T
    ext x
    simp only [conjProj_apply, ContinuousLinearMap.comp_apply, Θ.involution]
    rw [E.proj_inter]
    rfl
  proj_iUnion_disjoint := by
    intro f hf x
    have h := E.proj_iUnion_disjoint f hf (Θ.toFun x)
    have hcont := (Θ.continuous.tendsto _).comp h
    simp only [Function.comp_def] at hcont
    convert hcont using 1 <;> try rfl
    funext n
    rw [Θ.map_sum]
    rfl

@[simp] theorem conjPVM_proj (E : ProjectionValuedMeasure H) (S : Set ℝ) :
    (Θ.conjPVM E).proj S = Θ.conjProj (E.proj S) := rfl

/-- **The commutation bridge.** The conjugated PVM is fixed (pointwise on
    Borel sets) **iff** `Θ` commutes with every spectral projection. The
    right-hand side is verbatim the `hcomm` hypothesis that the s711 CPT
    reduction `cpt_preserves_mass_gap_of_pvm_commutes` consumes (there it
    is additionally restricted to the common domain — a weakening, so this
    global form suffices). -/
theorem conjPVM_fixed_iff_commutes (E : ProjectionValuedMeasure H) :
    (∀ S : Set ℝ, Θ.conjProj (E.proj S) = E.proj S) ↔
    (∀ (S : Set ℝ) (x : H),
      Θ.toFun ((E.proj S).toClm x) = (E.proj S).toClm (Θ.toFun x)) := by
  constructor
  · intro hfix S x
    have h := congrArg (fun P : OrthogonalProjection H => P.toClm (Θ.toFun x))
      (hfix S)
    simp only [conjProj_apply, Θ.involution] at h
    -- h : Θ (E(S) x) = E(S) (Θ x)
    exact h
  · intro hcomm S
    refine OrthogonalProjection.ext ?_
    ext x
    simp only [conjProj_apply]
    rw [hcomm S (Θ.toFun x), Θ.involution]

/-- A conjugated PVM's projection vanishes iff the original's does. -/
theorem conjPVM_proj_eq_zero_iff (E : ProjectionValuedMeasure H) (S : Set ℝ) :
    (Θ.conjPVM E).proj S = OrthogonalProjection.zero ↔
    E.proj S = OrthogonalProjection.zero :=
  Θ.conjProj_eq_zero_iff (E.proj S)

/-- **Mass-gap window transport.** The conjugated PVM has an empty spectral
    window strictly inside `(0, Δ)` iff the original does — antiunitary
    conjugation cannot open or close a mass gap. -/
theorem conjPVM_gap_window_iff (E : ProjectionValuedMeasure H) (Δ : ℝ) :
    (∀ S : Set ℝ, S ⊆ Set.Ioo 0 Δ →
      (Θ.conjPVM E).proj S = OrthogonalProjection.zero) ↔
    (∀ S : Set ℝ, S ⊆ Set.Ioo 0 Δ →
      E.proj S = OrthogonalProjection.zero) := by
  constructor <;> intro h S hS
  · exact (Θ.conjPVM_proj_eq_zero_iff E S).mp (h S hS)
  · exact (Θ.conjPVM_proj_eq_zero_iff E S).mpr (h S hS)

/-- **Mass-presence transport.** The conjugated PVM carries spectral mass
    at or above `Δ` iff the original does — the non-vacuity conjunct of the
    mass-gap predicate also transports. -/
theorem conjPVM_mass_present_iff (E : ProjectionValuedMeasure H) (Δ : ℝ) :
    (Θ.conjPVM E).proj (Set.Ici Δ) ≠ OrthogonalProjection.zero ↔
    E.proj (Set.Ici Δ) ≠ OrthogonalProjection.zero :=
  not_congr (Θ.conjPVM_proj_eq_zero_iff E (Set.Ici Δ))

end AntiunitaryInvolution

end Conjugation

/-! ### Inline regression checks -/

section Checks

variable [CompleteSpace H]

#check @AntiunitaryInvolution.conjProj
#check @AntiunitaryInvolution.conjPVM
#check @AntiunitaryInvolution.conjPVM_fixed_iff_commutes
#check @AntiunitaryInvolution.conjPVM_gap_window_iff

-- The identity is an antiunitary involution on ℂ (conjugation).
noncomputable example : AntiunitaryInvolution ℂ where
  toFun := starRingEnd ℂ
  antilinear := by intro α β x y; simp [mul_comm]
  antiunitary := by
    intro x y
    simp [RCLike.inner_apply, mul_comm]
  involution := by intro x; simp

end Checks

end PhysProof
