/-
Copyright (c) 2026 PhysProof contributors. All rights reserved.
Released under Apache 2.0 license.
-/

import PhysProof.Geometry.FiberBundle.HorizontalLiftGap
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# The horizontal-lift pair is choice-dependent and jointly unsatisfiable (session 920)

`HorizontalLiftGap.lean` (s889) showed that no proof of `horizontalLift_unique` can go
through the one clause the tree exposes about the velocity (it vanishes on constant
paths), and said explicitly that this was **not** a refutation: "the selected assignment
may be a genuine derivative, under which the marker holds". This module settles what that
left open, for both open markers in `Connection.lean`:

* `live_iff_schema` / `live_exists_iff_schema`: each live statement is a schema in the
  velocity family `V`, instantiated at `V := pathVelocity_coords`, which is literally
  `Classical.choose (pathVelocity_coords_property P)`.
* `horizontal_iff`: for **every** connection form, a path is horizontal at `t` exactly when
  `V` vanishes there (`ConnectionForm` reproduces the fundamental field, s919).
* `live_iff_zuniq`: exact characterisation of uniqueness; `ω` and `γ` drop out.
* `schema_false_at_zero` / `schema_true_at_Vstar`: uniqueness is FALSE at the zero
  assignment `V0` and TRUE at `Vstar` (zero on constant paths, one elsewhere). Both are
  legitimate values of the choice: each satisfies `PathVelocityCoordsProperty`
  (`V0_mem_property`, `Vstar_mem_property`). So uniqueness is choice-dependent.
* `exists_true_at_zero` / `exists_false_at_Vstar`: existence is choice-dependent the
  OPPOSITE way.
* **`pair_unsat` / `live_pair_unsat`: for every witness-valid `V`, existence and uniqueness
  cannot both hold.** In particular, whatever `Classical.choose` selected, at most one of
  the two open markers is true as typed. (Stated with the markers as hypotheses, so the
  environment never acquires `False`.) This is the s787/s788 argument against the deleted
  axiom pair (`BundleHorizontalLift.lean` §S5e): the joint inconsistency survived the s840
  deletion as a pair of `sorry`s.

**Consequences.** Charter Layer 7 cannot "close the two sorrys" as typed; the honest work
is a joint restatement over a velocity that is a real derivative (owner decision
`s920-horizontal-lift-restatement`). Every consumer of both markers
(`parallelTransport_const_loop`, `holonomyGroup_one_mem`) rests on a jointly unsatisfiable
pair, exactly as it did over the deleted axioms before s840. Neither `schema_true_at_Vstar`
nor `exists_true_at_zero` is a proof of a marker: each holds at a hand-picked velocity.

**Axiom disclosure.** Declarations that build a concrete `ConnectionForm` carry the
disclosed placeholder `LieAlgValued1FormIsSmooth.placeholder` (as in `HorizontalLiftGap`);
they are guarded by `assert_no_sorry`. The rest are guarded by `assert_pure_kernel`.

Provenance: META/s920-wall-reverify/horizontalLift_unique/ and
META/s920-wall-reverify/horizontalLift_exists_unconditional/ (two independent skeptic
re-runs each).
-/

set_option autoImplicit false

open PhysProof

namespace PhysProof.HorizontalLiftChoice

universe u v w

/-- A velocity-coordinate assignment on a topological space. -/
abbrev VelAssign (P : Type v) : Type v :=
  (Set.Icc (0 : ℝ) 1 → P) → Set.Icc (0 : ℝ) 1 → ℕ → ℝ

/-- A family of assignments, one per topological space in universe `v`. -/
abbrev VelFamily : Type (v + 1) := ∀ (P : Type v) [TopologicalSpace P], VelAssign P

/-- The clause `PathVelocityCoordsProperty` asks of a witness: vanishing on constant paths. -/
def IsVelWitness (V : VelFamily.{v}) : Prop :=
  ∀ (P : Type v) [TopologicalSpace P] (p : P) (t : Set.Icc (0 : ℝ) 1),
    V P (fun _ => p) t = fun _ => 0

/-- The family the live statement uses. -/
noncomputable def liveV : VelFamily.{v} := fun P _ => @pathVelocity_coords P _

/-- `liveV` is literally `Classical.choose` of the witness property. -/
example (P : Type v) [TopologicalSpace P] :
    liveV P = Classical.choose (pathVelocity_coords_property P) := rfl

theorem liveV_isWitness : IsVelWitness liveV.{v} :=
  fun _ _ p t => pathVelocity_const_coords p t

/-- **The schema**: `horizontalLift_unique` with the velocity coordinates abstracted to `V`.
    Unbundled: `l₁ l₂` with their covering and horizontality hypotheses are exactly the
    three fields of `HorizontalPath`, with `pathVelocity l t` written out as
    `⟨l t, V P l t⟩`. -/
def UniqSchema (V : VelFamily.{v}) : Prop :=
  ∀ {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} {M : Type w} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M} (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M) (l₁ l₂ : Set.Icc (0 : ℝ) 1 → P),
    (∀ t, PB.proj (l₁ t) = γ t) → (∀ t, PB.proj (l₂ t) = γ t) →
    (∀ t, ω.form.apply (l₁ t) ⟨l₁ t, V P l₁ t⟩ = LieAlgebraOf.zero G) →
    (∀ t, ω.form.apply (l₂ t) ⟨l₂ t, V P l₂ t⟩ = LieAlgebraOf.zero G) →
    l₁ ⟨0, by norm_num⟩ = l₂ ⟨0, by norm_num⟩ → ∀ t, l₁ t = l₂ t

/-! ## 1. The live statement is the schema at the chosen assignment -/

theorem live_iff_schema :
    (type_of% @horizontalLift_unique.{u, v, w}) ↔ UniqSchema.{u, v, w} liveV.{v} := by
  constructor
  · intro h G _ _ _ P M _ _ _ PB ω γ l₁ l₂ c₁ c₂ h₁ h₂ h0 t
    exact h ω γ ⟨l₁, c₁, h₁⟩ ⟨l₂, c₂, h₂⟩ h0 t
  · intro h G _ _ _ P M _ _ _ PB ω γ hp₁ hp₂ h0 t
    exact h ω γ hp₁.lift hp₂.lift hp₁.covers hp₂.covers hp₁.is_horizontal
      hp₂.is_horizontal h0 t

/-! ## 2. Horizontality is vanishing of the assignment, for every connection form -/

section Horiz
variable {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
variable {P : Type v} {M : Type w} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
variable {PB : PrincipalBundle G P M}

theorem form_apply_self (ω : ConnectionForm G P M PB) (q : P) (c : ℕ → ℝ) :
    ω.form.apply q ⟨q, c⟩ = ⟨c⟩ :=
  ω.reproduces_fundamental ⟨c⟩ q

theorem horizontal_iff (ω : ConnectionForm G P M PB) (q : P) (c : ℕ → ℝ) :
    ω.form.apply q ⟨q, c⟩ = LieAlgebraOf.zero G ↔ c = fun _ => 0 := by
  rw [form_apply_self]
  constructor
  · intro h; exact congrArg LieAlgebraOf.coords h
  · intro h; subst h; rfl

end Horiz

/-! ## 3. Exact characterisation: ω and γ drop out -/

/-- The schema with ω and γ eliminated: over every principal bundle, two paths on which
    `V` vanishes identically, lying over the same base path, and agreeing at `0`, are equal. -/
def ZUniq (V : VelFamily.{v}) : Prop :=
  ∀ {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} {M : Type w} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M) (l₁ l₂ : Set.Icc (0 : ℝ) 1 → P),
    (∀ t, PB.proj (l₁ t) = PB.proj (l₂ t)) →
    (∀ t, V P l₁ t = fun _ => 0) → (∀ t, V P l₂ t = fun _ => 0) →
    l₁ ⟨0, by norm_num⟩ = l₂ ⟨0, by norm_num⟩ → l₁ = l₂

/-- `Schema V ↔ ZUniq V`, for every `V`. The `→` direction needs a connection form on the
    given bundle; `HorizontalLiftGap.canonicalConnection` supplies one (it carries the
    disclosed placeholder axiom `LieAlgValued1FormIsSmooth.placeholder`). -/
theorem schema_iff_zuniq (V : VelFamily.{v}) : UniqSchema.{u, v, w} V ↔ ZUniq.{u, v, w} V := by
  constructor
  · intro h G _ _ _ P M _ _ _ PB l₁ l₂ hproj z₁ z₂ h0
    funext t
    exact h (HorizontalLiftGap.canonicalConnection PB) (fun t => PB.proj (l₁ t)) l₁ l₂
      (fun _ => rfl) (fun t => (hproj t).symm)
      (fun t => (horizontal_iff _ _ _).2 (z₁ t)) (fun t => (horizontal_iff _ _ _).2 (z₂ t))
      h0 t
  · intro h G _ _ _ P M _ _ _ PB ω γ l₁ l₂ c₁ c₂ h₁ h₂ h0 t
    have := h PB l₁ l₂ (fun t => (c₁ t).trans (c₂ t).symm)
      (fun t => (horizontal_iff ω _ _).1 (h₁ t)) (fun t => (horizontal_iff ω _ _).1 (h₂ t)) h0
    rw [this]

/-- **Exact characterisation of the live wall.** -/
theorem live_iff_zuniq :
    (type_of% @horizontalLift_unique.{u, v, w}) ↔ ZUniq.{u, v, w} liveV.{v} :=
  live_iff_schema.trans (schema_iff_zuniq _)

/-! ## 4. Sufficient and necessary conditions in terms of the assignment alone -/

/-- Sufficient: if `V` vanishes identically only on constant paths, the schema holds. -/
theorem schema_of_kernel_const (V : VelFamily.{v})
    (hV : ∀ (P : Type v) [TopologicalSpace P] (σ : Set.Icc (0 : ℝ) 1 → P),
      (∀ t, V P σ t = fun _ => 0) → ∃ p, σ = fun _ => p) :
    UniqSchema.{u, v, w} V := by
  intro G _ _ _ P M _ _ _ PB ω γ l₁ l₂ _ _ h₁ h₂ h0 t
  obtain ⟨p₁, rfl⟩ := hV P l₁ (fun t => (horizontal_iff ω _ _).1 (h₁ t))
  obtain ⟨p₂, rfl⟩ := hV P l₂ (fun t => (horizontal_iff ω _ _).1 (h₂ t))
  exact h0

/-- The one-point base, in any universe: `G → PUnit` with `G` acting on itself. -/
def unitBundle (G : Type u) [Group G] [TopologicalSpace G] [IsTopologicalGroup G] :
    PrincipalBundle G G PUnit.{w + 1} where
  proj := fun _ => PUnit.unit
  proj_continuous := continuous_const
  proj_surjective := fun _ => ⟨1, rfl⟩
  action_continuous := continuous_mul
  action_preserves_fiber := fun _ _ => rfl
  action_free := fun p g h => by
    have h' : g * p = 1 * p := by rw [one_mul]; simpa [smul_eq_mul] using h
    exact mul_right_cancel h'
  action_transitive := fun p q _ => ⟨q * p⁻¹, by simp [smul_eq_mul]⟩
  division_continuous := ⟨fun pq => pq.2 * pq.1⁻¹,
    (continuous_snd.mul continuous_fst.inv).continuousOn, fun p q _ => by simp [smul_eq_mul]⟩

/-- Necessary (on topological groups): for any witness-valid `V`, the schema forces `V` to
    vanish identically only on constant paths of every topological group (compare a path
    with the constant path at its start, over the one-point base). -/
theorem kernel_const_of_schema (V : VelFamily.{u}) (hW : IsVelWitness V)
    (h : UniqSchema.{u, u, w} V)
    (G : Type u) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    (σ : Set.Icc (0 : ℝ) 1 → G) (hσ : ∀ t, V G σ t = fun _ => 0) :
    ∃ p, σ = fun _ => p :=
  ⟨σ ⟨0, by norm_num⟩, (schema_iff_zuniq.{u, u, w} V).1 h (unitBundle.{u, w} G) σ
    (fun _ => σ ⟨0, by norm_num⟩) (fun _ => rfl) hσ
    (fun t => hW G (σ ⟨0, by norm_num⟩) t) rfl⟩

/-- Live corollary (necessary condition): the live wall forces `pathVelocity_coords` to be
    nonzero somewhere on every non-constant path of every topological group. -/
theorem live_forces_nonzero_velocity (hlive : type_of% @horizontalLift_unique.{u, u, w})
    (G : Type u) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    (σ : Set.Icc (0 : ℝ) 1 → G) (hσ : ¬ ∃ p, σ = fun _ => p) :
    ∃ t, pathVelocity_coords σ t ≠ fun _ => 0 := by
  by_contra hcon
  push Not at hcon
  exact hσ (kernel_const_of_schema.{u, w} liveV liveV_isWitness
    (live_iff_schema.{u, u, w}.1 hlive) G σ hcon)

/-- Live corollary (sufficient condition): if `pathVelocity_coords` vanishes identically
    only on constant paths, the live wall holds. -/
theorem live_of_kernel_const
    (hV : ∀ (P : Type v) [TopologicalSpace P] (σ : Set.Icc (0 : ℝ) 1 → P),
      (∀ t, pathVelocity_coords σ t = fun _ => 0) → ∃ p, σ = fun _ => p) :
    type_of% @horizontalLift_unique.{u, v, w} :=
  live_iff_schema.2 (schema_of_kernel_const liveV hV)

/-! ## 5. FALSE at the zero assignment (concrete bundle, every hypothesis instantiated) -/

/-- The zero assignment: the term `pathVelocity_coords_property` is proved by. -/
def V0 : VelFamily.{v} := fun _ _ _ _ _ => 0

theorem V0_isWitness : IsVelWitness V0.{v} := fun _ _ _ _ => rfl

/-- `V0 P` literally inhabits `PathVelocityCoordsProperty P`: it is a legitimate value of the
    `Classical.choose` that defines `pathVelocity_coords`. -/
theorem V0_mem_property (P : Type v) [TopologicalSpace P] : PathVelocityCoordsProperty P :=
  ⟨V0 P, fun p t => V0_isWitness P p t⟩

/-- The concrete structure group: `ℤ/2` (discrete), with its non-identity element. -/
abbrev Z2 : Type := Multiplicative (ZMod 2)

def x2 : Z2 := Multiplicative.ofAdd 1

theorem x2_ne_one : x2 ≠ 1 := by
  intro h
  have : (1 : ZMod 2) = 0 := by simpa [x2] using congrArg Multiplicative.toAdd h
  exact absurd this (by decide)

/-- The two lifts: the constant lift at `1`, and the jumping lift (`1` at `0`, `x2` after). -/
def lA : Set.Icc (0 : ℝ) 1 → Z2 := fun _ => 1

noncomputable def lB : Set.Icc (0 : ℝ) 1 → Z2 := HorizontalLiftGap.jumpLift x2

/-- The base path: constant at the unique point. -/
def γ₀ : Set.Icc (0 : ℝ) 1 → Unit := fun _ => ()

/-- Non-vacuity witness, part 1: the hypotheses of the schema instance are satisfiable.
    Two lifts of the constant base path over `Z2 → Unit`, both covering it, both horizontal
    under `V0` for the given connection form, agreeing at `0`, differing at `1`. -/
theorem zero_counterexample_data (ω : ConnectionForm Z2 Z2 Unit probeUnitBundle) :
    (∀ t, (probeUnitBundle (G := Z2)).proj (lA t) = γ₀ t)
    ∧ (∀ t, (probeUnitBundle (G := Z2)).proj (lB t) = γ₀ t)
    ∧ (∀ t, ω.form.apply (lA t) ⟨lA t, V0 Z2 lA t⟩ = LieAlgebraOf.zero Z2)
    ∧ (∀ t, ω.form.apply (lB t) ⟨lB t, V0 Z2 lB t⟩ = LieAlgebraOf.zero Z2)
    ∧ lA ⟨0, by norm_num⟩ = lB ⟨0, by norm_num⟩
    ∧ lA ⟨1, by norm_num⟩ ≠ lB ⟨1, by norm_num⟩ := by
  refine ⟨fun _ => rfl, fun _ => rfl,
    fun t => (horizontal_iff ω _ _).2 rfl, fun t => (horizontal_iff ω _ _).2 rfl, ?_, ?_⟩
  · exact (HorizontalLiftGap.jumpLift_zero x2).symm
  · have h1 := HorizontalLiftGap.jumpLift_one x2
    simp only [HorizontalLiftGap.onePt] at h1
    change (1 : Z2) ≠ HorizontalLiftGap.jumpLift x2 ⟨1, by norm_num⟩
    rw [h1]
    exact fun h => x2_ne_one h.symm

/-- Pure-kernel refutation, conditional only on a connection form existing on the concrete
    bundle: given ANY `ω`, the schema at `V0` (universes 0,0,0) is false. -/
theorem schema_false_at_zero_of (ω : ConnectionForm Z2 Z2 Unit probeUnitBundle) :
    ¬ UniqSchema.{0, 0, 0} V0.{0} := by
  intro h
  obtain ⟨c₁, c₂, h₁, h₂, h0, h1⟩ := zero_counterexample_data ω
  exact h1 (h ω γ₀ lA lB c₁ c₂ h₁ h₂ h0 ⟨1, by norm_num⟩)

/-- Non-vacuity witness, part 2: a connection form on the concrete bundle exists. -/
noncomputable def ω₀ : ConnectionForm Z2 Z2 Unit probeUnitBundle :=
  HorizontalLiftGap.canonicalConnection probeUnitBundle

/-- **The schema is FALSE at the zero assignment.** -/
theorem schema_false_at_zero : ¬ UniqSchema.{0, 0, 0} V0.{0} :=
  schema_false_at_zero_of ω₀

/-! ## 6. TRUE at a nonzero-off-constants assignment -/

open Classical in
/-- Zero on constant paths, all-ones elsewhere. -/
noncomputable def Vstar : VelFamily.{v} := fun P _ σ _ =>
  if ∃ p : P, σ = fun _ => p then fun _ => 0 else fun _ => 1

theorem Vstar_isWitness : IsVelWitness Vstar.{v} := by
  intro P _ p t
  simp only [Vstar]
  exact if_pos ⟨p, rfl⟩

theorem Vstar_mem_property (P : Type v) [TopologicalSpace P] : PathVelocityCoordsProperty P :=
  ⟨Vstar P, fun p t => Vstar_isWitness P p t⟩

theorem Vstar_kernel_const (P : Type v) [TopologicalSpace P] (σ : Set.Icc (0 : ℝ) 1 → P)
    (hσ : ∀ t, Vstar P σ t = fun _ => 0) : ∃ p, σ = fun _ => p := by
  by_contra hne
  have h := hσ ⟨0, by norm_num⟩
  simp only [Vstar] at h
  rw [if_neg hne] at h
  have h0 := congrFun h 0
  norm_num at h0

/-- **The schema is TRUE at `Vstar`**, in every universe. -/
theorem schema_true_at_Vstar : UniqSchema.{u, v, w} Vstar.{v} :=
  schema_of_kernel_const Vstar Vstar_kernel_const

/-! ## 7. Choice-dependence, assembled -/

/-- Both `V0` and `Vstar` are legitimate values of the choice defining
    `pathVelocity_coords` (they satisfy exactly the clause the choice is constrained by),
    the live statement is the schema at the chosen value, and the schema is false at one
    and true at the other. -/
theorem live_choice_dependent :
    ((type_of% @horizontalLift_unique.{0, 0, 0}) ↔ UniqSchema.{0, 0, 0} liveV.{0})
    ∧ IsVelWitness liveV.{0} ∧ IsVelWitness V0.{0} ∧ IsVelWitness Vstar.{0}
    ∧ ¬ UniqSchema.{0, 0, 0} V0.{0} ∧ UniqSchema.{0, 0, 0} Vstar.{0} :=
  ⟨live_iff_schema, liveV_isWitness, V0_isWitness, Vstar_isWitness,
    schema_false_at_zero, schema_true_at_Vstar⟩

/-! ## 8. The sibling wall, and the pair

`horizontalLift_exists_unconditional` is choice-dependent in the OPPOSITE direction (true at
`V0`, false at `Vstar`), and the two live sorry'd statements are JOINTLY UNSATISFIABLE for
every witness-valid `V`, in particular for the live `Classical.choose` — the s787/s788
inconsistency of the deleted axiom pair survives the s840 deletion as a pair of sorrys. -/

/-- The existence schema: `horizontalLift_exists_unconditional` with velocity `V`. -/
def ExistsSchema (V : VelFamily.{v}) : Prop :=
  ∀ {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} {M : Type w} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M} (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M) (p₀ : P), PB.proj p₀ = γ ⟨0, by norm_num⟩ →
    ∃ l : Set.Icc (0 : ℝ) 1 → P, (∀ t, PB.proj (l t) = γ t)
      ∧ (∀ t, ω.form.apply (l t) ⟨l t, V P l t⟩ = LieAlgebraOf.zero G)
      ∧ l ⟨0, by norm_num⟩ = p₀

theorem live_exists_iff_schema :
    (type_of% @horizontalLift_exists_unconditional.{u, v, w}) ↔
      ExistsSchema.{u, v, w} liveV.{v} := by
  constructor
  · intro h G _ _ _ P M _ _ _ PB ω γ p₀ hp₀
    obtain ⟨hp, hstart⟩ := h ω γ p₀ hp₀
    exact ⟨hp.lift, hp.covers, hp.is_horizontal, hstart⟩
  · intro h G _ _ _ P M _ _ _ PB ω γ p₀ hp₀
    obtain ⟨l, hc, hh, hs⟩ := h ω γ p₀ hp₀
    exact ⟨⟨l, hc, hh⟩, hs⟩

open Classical in
/-- Existence is TRUE at the zero assignment (no continuity is demanded of a lift, so any
    pointwise choice in the fibres works). -/
theorem exists_true_at_zero : ExistsSchema.{u, v, w} V0.{v} := by
  intro G _ _ _ P M _ _ _ PB ω γ p₀ hp₀
  refine ⟨fun t => if (t : ℝ) = 0 then p₀ else (PB.proj_surjective (γ t)).choose, ?_,
    fun t => (horizontal_iff ω _ _).2 rfl, ?_⟩
  · intro t
    by_cases ht : (t : ℝ) = 0
    · have : t = ⟨0, by norm_num⟩ := Subtype.ext ht
      simp only [ht, if_true]
      rw [hp₀, this]
    · simp only [ht, if_false]
      exact (PB.proj_surjective (γ t)).choose_spec
  · simp

/-- The trivial action of `PUnit` on a type (the structure group of the identity bundle).
    A local instance only, so it never competes with a canonical action elsewhere. -/
@[reducible] def punitAct {P : Type} : MulAction PUnit.{1} P where
  smul _ p := p
  one_smul _ := rfl
  mul_smul _ _ _ := rfl

attribute [local instance] punitAct

/-- The identity bundle `P → P` with trivial structure group: a genuine `PrincipalBundle`,
    built (non-vacuity of the degenerate instantiation the s787 argument uses). -/
def idBundle (P : Type) [TopologicalSpace P] : PrincipalBundle PUnit.{1} P P where
  proj := id
  proj_continuous := continuous_id
  proj_surjective := Function.surjective_id
  action_continuous := continuous_snd
  action_preserves_fiber := fun _ _ => rfl
  action_free := fun _ g _ => Subsingleton.elim g 1
  action_transitive := fun _ _ h => ⟨1, h⟩
  division_continuous := ⟨fun _ => 1, continuousOn_const, fun _ _ h => h⟩

/-- The jumping lift is not constant. -/
theorem lB_not_const : ¬ ∃ p, lB = fun _ => p := by
  rintro ⟨p, hp⟩
  have h0 : lB ⟨0, by norm_num⟩ = p := congrFun hp _
  have h1 : lB ⟨1, by norm_num⟩ = p := congrFun hp _
  have e0 : lB ⟨0, by norm_num⟩ = 1 := HorizontalLiftGap.jumpLift_zero x2
  have e1 : lB ⟨1, by norm_num⟩ = x2 := HorizontalLiftGap.jumpLift_one x2
  exact x2_ne_one (by rw [← e1, h1, ← h0, e0])

/-- Existence is FALSE at `Vstar`: on the identity bundle over `Z2`, the only lift of the
    non-constant path `lB` is `lB` itself, on which `Vstar` is not zero. -/
theorem exists_false_at_Vstar : ¬ ExistsSchema.{0, 0, 0} Vstar.{0} := by
  intro h
  obtain ⟨l, hc, hh, -⟩ := h (HorizontalLiftGap.canonicalConnection (idBundle Z2)) lB
    (lB ⟨0, by norm_num⟩) rfl
  have hl : l = lB := funext hc
  exact lB_not_const (hl ▸ Vstar_kernel_const Z2 l (fun t => (horizontal_iff _ _ _).1 (hh t)))

/-- **The pair is unsatisfiable for every witness-valid `V`.** Uniqueness (over the
    one-point base of `Z2`) forces every `V`-null path of `Z2` to be constant; existence
    (over the identity bundle) makes the non-constant `lB` `V`-null. -/
theorem pair_unsat (V : VelFamily.{0}) (hW : IsVelWitness V)
    (hex : ExistsSchema.{0, 0, 0} V) (huq : UniqSchema.{0, 0, 0} V) : False := by
  obtain ⟨l, hc, hh, -⟩ := hex (HorizontalLiftGap.canonicalConnection (idBundle Z2)) lB
    (lB ⟨0, by norm_num⟩) rfl
  have hl : l = lB := funext hc
  have hz : ∀ t, V Z2 lB t = fun _ => 0 := by
    intro t; rw [← hl]; exact (horizontal_iff _ _ _).1 (hh t)
  exact lB_not_const (kernel_const_of_schema.{0, 0} V hW huq Z2 lB hz)

/-- **The two live sorry'd walls are jointly unsatisfiable** (taken as hypotheses, so the
    environment does not acquire `False`). Proving `horizontalLift_unique` as typed would
    refute `horizontalLift_exists_unconditional` and vice versa. -/
theorem live_pair_unsat
    (hex : type_of% @horizontalLift_exists_unconditional.{0, 0, 0})
    (huq : type_of% @horizontalLift_unique.{0, 0, 0}) : False :=
  pair_unsat liveV liveV_isWitness (live_exists_iff_schema.1 hex) (live_iff_schema.1 huq)

/-- Hence, in the live tree, `horizontalLift_unique → ¬ horizontalLift_exists_unconditional`
    (at universes 0). -/
theorem live_unique_refutes_exists (huq : type_of% @horizontalLift_unique.{0, 0, 0}) :
    ¬ type_of% @horizontalLift_exists_unconditional.{0, 0, 0} :=
  fun hex => live_pair_unsat hex huq

/-! ## 9. Controls -/

/-- Non-vacuity at `Vstar`: the schema's hypotheses are satisfiable there (constant lifts),
    so `schema_true_at_Vstar` is not true by an empty hypothesis class. -/
theorem Vstar_hyps_inhabited :
    (∀ t, (probeUnitBundle (G := Z2)).proj (lA t) = γ₀ t)
    ∧ (∀ t, ω₀.form.apply (lA t) ⟨lA t, Vstar Z2 lA t⟩ = LieAlgebraOf.zero Z2)
    ∧ lA ⟨0, by norm_num⟩ = lA ⟨0, by norm_num⟩ :=
  ⟨fun _ => rfl, fun t => (horizontal_iff ω₀ _ _).2 (Vstar_isWitness Z2 1 t), rfl⟩

/-- Control: at `Vstar` the jumping lift is NOT horizontal (so `Vstar` really separates
    `lA` from `lB`; the truth of the schema there is not a coincidence of the data). -/
theorem lB_not_horizontal_at_Vstar :
    ¬ ∀ t, ω₀.form.apply (lB t) ⟨lB t, Vstar Z2 lB t⟩ = LieAlgebraOf.zero Z2 := fun h =>
  lB_not_const (Vstar_kernel_const Z2 lB fun t => (horizontal_iff ω₀ _ _).1 (h t))

end PhysProof.HorizontalLiftChoice

assert_pure_kernel PhysProof.HorizontalLiftChoice.live_iff_schema
assert_pure_kernel PhysProof.HorizontalLiftChoice.horizontal_iff
assert_pure_kernel PhysProof.HorizontalLiftChoice.schema_of_kernel_const
assert_pure_kernel PhysProof.HorizontalLiftChoice.schema_true_at_Vstar
assert_pure_kernel PhysProof.HorizontalLiftChoice.schema_false_at_zero_of
assert_pure_kernel PhysProof.HorizontalLiftChoice.live_exists_iff_schema
assert_pure_kernel PhysProof.HorizontalLiftChoice.exists_true_at_zero
assert_no_sorry PhysProof.HorizontalLiftChoice.schema_false_at_zero
assert_no_sorry PhysProof.HorizontalLiftChoice.live_iff_zuniq
assert_no_sorry PhysProof.HorizontalLiftChoice.exists_false_at_Vstar
assert_no_sorry PhysProof.HorizontalLiftChoice.pair_unsat
assert_no_sorry PhysProof.HorizontalLiftChoice.live_pair_unsat
assert_no_sorry PhysProof.HorizontalLiftChoice.live_choice_dependent
