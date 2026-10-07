import PhysProof.Geometry.FiberBundle.HorizontalLiftGap

set_option autoImplicit false

/-!
# s920 wall re-verify: `horizontalLift_unique` is CHOICE-DEPENDENT

Plan (each step a kernel-checked declaration below):

1. `UniqSchema V` — the live statement with the velocity coordinates replaced by an
   arbitrary family `V`; `live_iff_schema` shows the live statement IS the schema at
   `V := pathVelocity_coords` (= `Classical.choose (pathVelocity_coords_property P)`).
2. `horizontal_iff` — for EVERY connection form, horizontality of `l` at `t` is exactly
   `V P l t = 0`.
3. `schema_iff_zuniq` / `live_iff_zuniq` — the exact characterisation: ω and γ drop out.
4. `schema_false_at_zero` — the schema is FALSE at the zero assignment (the very term
   `pathVelocity_coords_property` is proved by), on a concrete bundle, with every
   hypothesis instantiated (non-vacuity).
5. `schema_true_at_Vstar` — the schema is TRUE at `Vstar` (zero on constant paths,
   one elsewhere), which also satisfies `PathVelocityCoordsProperty`.
6. `live_choice_dependent` — both candidates are legitimate values of the choice.
-/

open PhysProof

namespace S920HLU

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
  fun P _ p t => pathVelocity_const_coords p t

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
    show (1 : Z2) ≠ HorizontalLiftGap.jumpLift x2 ⟨1, by norm_num⟩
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

end S920HLU

#print axioms S920HLU.liveV_isWitness
#print axioms S920HLU.live_iff_schema
#print axioms S920HLU.form_apply_self
#print axioms S920HLU.horizontal_iff
#print axioms S920HLU.schema_iff_zuniq
#print axioms S920HLU.live_iff_zuniq
#print axioms S920HLU.schema_of_kernel_const
#print axioms S920HLU.unitBundle
#print axioms S920HLU.kernel_const_of_schema
#print axioms S920HLU.live_forces_nonzero_velocity
#print axioms S920HLU.live_of_kernel_const
#print axioms S920HLU.V0_mem_property
#print axioms S920HLU.zero_counterexample_data
#print axioms S920HLU.schema_false_at_zero_of
#print axioms S920HLU.ω₀
#print axioms S920HLU.schema_false_at_zero
#print axioms S920HLU.Vstar_mem_property
#print axioms S920HLU.Vstar_kernel_const
#print axioms S920HLU.schema_true_at_Vstar
#print axioms S920HLU.live_choice_dependent
