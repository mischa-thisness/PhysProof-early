import PhysProof.Geometry.FiberBundle.HorizontalLiftGap
import PhysProof.Geometry.FiberBundle.BundleHorizontalLift

set_option autoImplicit false

/-!
# s920 SKEPTIC 2 — independent checks on the `horizontalLift_unique` CHOICE_DEPENDENT verdict

Written without reusing the first agent's `UniqSchema` / `horizontal_iff` machinery: every
statement below is about the LIVE `horizontalLift_unique` type and the LIVE
`pathVelocity_coords`, and the horizontality bridge used is the in-tree s787 lemma
`horizontality_iff_velocity_zero` (BundleHorizontalLift.lean) or `connectionForm_apply_zero`.

C1  the choice does not reduce to the zero witness (no definitional route) — controls.
C2  direct: choice identically zero on `Z2` ⇒ live wall FALSE.
C3  direct: choice vanishing identically only on constant paths ⇒ live wall TRUE.
C4  a second, independent legitimate witness `Vsharp` (pointwise displacement indicator,
    not the agent's `Vstar`) satisfies the C3 hypothesis: choice = Vsharp ⇒ live TRUE.
C5  direct: live EXISTENCE sibling ⇒ choice identically zero on `Z2` (identity bundle) ⇒
    with C2, the two live sorry statements are jointly unsatisfiable (hypothesis form).
-/

open PhysProof

namespace S920HLUSkeptic2

abbrev Z2 : Type := Multiplicative (ZMod 2)

def x2 : Z2 := Multiplicative.ofAdd 1

theorem x2_ne_one : x2 ≠ 1 := by
  intro h
  have : (1 : ZMod 2) = 0 := by simpa [x2] using congrArg Multiplicative.toAdd h
  exact absurd this (by decide)

/-! ## C1. Controls: the choice is not definitionally (or by unfolding-simp) the zero witness -/

-- NOTE: an earlier draft wrapped `exact (rfl : X)` against goal `True`; that is INERT (it fails
-- on the `True` mismatch whatever `X` is) and the positive control below caught it. Each test
-- now goes through `have`, which leaves the goal alone.
example : True := by
  fail_if_success (have _h : @pathVelocity_coords Z2 _ = fun _ _ _ => (0 : ℝ) := rfl)
  trivial

example : True := by
  fail_if_success
    (have _h : @pathVelocity_coords Z2 _ = fun _ _ _ => (0 : ℝ) := by
      first
        | rfl
        | (funext σ t n; rfl)
        | (funext σ t n; simp [pathVelocity_coords, PathVelocityCoordsProperty.assignment]; done)
        | decide)
  trivial

/-- Positive control for C1: the same wrapper shape DOES see a closable goal (so the two
    examples above are not passing because the wrapper is inert). -/
example : True := by
  fail_if_success (fail_if_success (have _h : (fun _ : ℕ => (0 : ℝ)) = fun _ => 0 := rfl))
  trivial

/-- Positive control 2 (wrapper-liveness only): two proofs of the same `Prop` are rfl-equal by
    proof irrelevance. That is exactly WHY `Classical.choose` cannot recover the zero witness
    written in `pathVelocity_coords_property`'s proof; it does not, by itself, show which term
    that proof is (that is read off the source, Connection.lean). -/
example : True := by
  fail_if_success (fail_if_success
    (have _h : (⟨fun _ _ _ => (0 : ℝ), fun _ _ => rfl⟩ : PathVelocityCoordsProperty Z2) =
      pathVelocity_coords_property Z2 := rfl))
  trivial

/-! ## C2. Choice identically zero on `Z2` ⇒ the live wall is false -/

theorem live_false_of_choice_zero
    (hz : ∀ (σ : Set.Icc (0 : ℝ) 1 → Z2) (t : Set.Icc (0 : ℝ) 1),
      pathVelocity_coords σ t = fun _ => 0)
    (hlive : type_of% @horizontalLift_unique.{0, 0, 0}) : False := by
  let ω : ConnectionForm Z2 Z2 Unit probeUnitBundle :=
    HorizontalLiftGap.canonicalConnection probeUnitBundle
  let hp₁ : HorizontalPath ω (fun _ => ()) :=
    { lift := fun _ => 1
      covers := fun _ => rfl
      is_horizontal := fun t => by
        show ω.form.apply _ ⟨_, pathVelocity_coords _ t⟩ = _
        rw [hz]
        exact ConnectionForm.connectionForm_apply_zero ω _ }
  let hp₂ : HorizontalPath ω (fun _ => ()) :=
    { lift := HorizontalLiftGap.jumpLift x2
      covers := fun _ => rfl
      is_horizontal := fun t => by
        show ω.form.apply _ ⟨_, pathVelocity_coords _ t⟩ = _
        rw [hz]
        exact ConnectionForm.connectionForm_apply_zero ω _ }
  have h0 : hp₁.lift ⟨0, by norm_num⟩ = hp₂.lift ⟨0, by norm_num⟩ := by
    show (1 : Z2) = HorizontalLiftGap.jumpLift x2 HorizontalLiftGap.zeroPt
    rw [HorizontalLiftGap.jumpLift_zero]
  have h1 : (1 : Z2) = HorizontalLiftGap.jumpLift x2 HorizontalLiftGap.onePt :=
    hlive ω (fun _ => ()) hp₁ hp₂ h0 HorizontalLiftGap.onePt
  rw [HorizontalLiftGap.jumpLift_one] at h1
  exact x2_ne_one h1.symm

/-- Non-vacuity of C2's hypothesis as a hypothesis about a LEGITIMATE choice: the zero
    assignment is a witness of the property the choice is drawn from. -/
theorem zero_is_legit (P : Type) [TopologicalSpace P] : PathVelocityCoordsProperty P :=
  ⟨fun _ _ _ => 0, fun _ _ => rfl⟩

/-! ## C3. Choice vanishing identically only on constant paths ⇒ the live wall is true -/

theorem live_of_choice_separates
    (hV : ∀ (P : Type) [TopologicalSpace P] (σ : Set.Icc (0 : ℝ) 1 → P),
      (∀ t, pathVelocity_coords σ t = fun _ => 0) → ∃ p, σ = fun _ => p) :
    type_of% @horizontalLift_unique.{0, 0, 0} := by
  intro G _ _ _ P M _ _ _ PB ω γ hp₁ hp₂ h0 t
  obtain ⟨p₁, e₁⟩ := hV P hp₁.lift
    (fun s => (horizontality_iff_velocity_zero ω hp₁.lift s).1 (hp₁.is_horizontal s))
  obtain ⟨p₂, e₂⟩ := hV P hp₂.lift
    (fun s => (horizontality_iff_velocity_zero ω hp₂.lift s).1 (hp₂.is_horizontal s))
  have a₁ : ∀ s, hp₁.lift s = p₁ := fun s => congrFun e₁ s
  have a₂ : ∀ s, hp₂.lift s = p₂ := fun s => congrFun e₂ s
  rw [a₁, a₂] at h0 ⊢
  exact h0

/-! ## C4. A second legitimate witness, `Vsharp`, under which the wall is true -/

open Classical in
/-- Pointwise displacement indicator: `0` where the path sits at its starting point, `1`
    elsewhere. Distinct from the first agent's `Vstar` (which is constant in `t`). -/
noncomputable def Vsharp (P : Type) (σ : Set.Icc (0 : ℝ) 1 → P) (t : Set.Icc (0 : ℝ) 1) :
    ℕ → ℝ :=
  fun _ => if σ t = σ ⟨0, by norm_num⟩ then 0 else 1

theorem Vsharp_legit (P : Type) [TopologicalSpace P] : PathVelocityCoordsProperty P :=
  ⟨Vsharp P, fun p t => by funext n; simp [Vsharp]⟩

theorem Vsharp_separates (P : Type) (σ : Set.Icc (0 : ℝ) 1 → P)
    (h : ∀ t, Vsharp P σ t = fun _ => 0) : ∃ p, σ = fun _ => p := by
  refine ⟨σ ⟨0, by norm_num⟩, funext fun t => ?_⟩
  show σ t = σ ⟨0, by norm_num⟩
  have h' := congrFun (h t) 0
  simp only [Vsharp] at h'
  by_contra hne
  rw [if_neg hne] at h'
  norm_num at h'

/-- If the choice selected `Vsharp` (a legitimate witness, `Vsharp_legit`), the live wall
    would hold. -/
theorem live_of_choice_eq_Vsharp
    (hc : ∀ (P : Type) [TopologicalSpace P], @pathVelocity_coords P _ = Vsharp P) :
    type_of% @horizontalLift_unique.{0, 0, 0} :=
  live_of_choice_separates fun P _ σ hσ =>
    Vsharp_separates P σ fun t => by rw [← hc P]; exact hσ t

/-- Non-vacuity of C4 on the separating side: `Vsharp` really separates — on `Z2` the
    jumping path is not `Vsharp`-null. -/
theorem Vsharp_nonzero_on_jump :
    ¬ ∀ t, Vsharp Z2 (HorizontalLiftGap.jumpLift x2) t = fun _ => 0 := by
  intro h
  obtain ⟨p, hp⟩ := Vsharp_separates Z2 _ h
  have e0 := congrFun hp HorizontalLiftGap.zeroPt
  have e1 := congrFun hp HorizontalLiftGap.onePt
  rw [HorizontalLiftGap.jumpLift_zero] at e0
  rw [HorizontalLiftGap.jumpLift_one] at e1
  exact x2_ne_one (e1.trans e0.symm)

/-! ## C5. The existence sibling forces the zero reading on `Z2` ⇒ pair unsatisfiable -/

/-- Trivial action of `PUnit` (the identity bundle's structure group). -/
instance punitAct : MulAction PUnit.{1} Z2 where
  smul _ p := p
  one_smul _ := rfl
  mul_smul _ _ _ := rfl

/-- The identity bundle `Z2 → Z2`, built for the CURRENT `PrincipalBundle` (with the s919
    `division_continuous` field). -/
def idBundleZ2 : PrincipalBundle PUnit.{1} Z2 Z2 where
  proj := id
  proj_continuous := continuous_id
  proj_surjective := Function.surjective_id
  action_continuous := continuous_snd
  action_preserves_fiber := fun _ _ => rfl
  action_free := fun _ g _ => Subsingleton.elim g 1
  action_transitive := fun _ _ h => ⟨1, h⟩
  division_continuous := ⟨fun _ => 1, continuousOn_const, fun _ _ h => h⟩

theorem live_exists_forces_zero
    (hex : type_of% @horizontalLift_exists_unconditional.{0, 0, 0})
    (σ : Set.Icc (0 : ℝ) 1 → Z2) (t : Set.Icc (0 : ℝ) 1) :
    pathVelocity_coords σ t = fun _ => 0 := by
  let ω : ConnectionForm PUnit.{1} Z2 Z2 idBundleZ2 :=
    HorizontalLiftGap.canonicalConnection idBundleZ2
  obtain ⟨hp, -⟩ := hex ω σ (σ ⟨0, by norm_num⟩) rfl
  have hσ : hp.lift = σ := funext hp.covers
  have h := (horizontality_iff_velocity_zero ω hp.lift t).1 (hp.is_horizontal t)
  rw [hσ] at h
  exact h

/-- **Independent re-derivation of `live_pair_unsat`** (hypothesis form; the environment
    gains no `False`). -/
theorem live_pair_unsat'
    (hex : type_of% @horizontalLift_exists_unconditional.{0, 0, 0})
    (huq : type_of% @horizontalLift_unique.{0, 0, 0}) : False :=
  live_false_of_choice_zero (live_exists_forces_zero hex) huq

/-! ## C6. Restatement check: Option A (explicit velocity parameter) cannot repair EXISTENCE

For ANY velocity family `V` whatever (a genuine derivative included), the existence schema at
`V` forces `V ≡ 0` on every topological space: over the identity bundle `PUnit`-bundle
`P → P`, the only lift of `σ` is `σ`, and every connection form is the identity on
coordinates (`connectionForm_apply_coords`, forced by `reproduces_fundamental` because
`LieAlgebraOf G` is `ℕ → ℝ` even for `G = PUnit`). So existence as typed is false for every
`V` that is nonzero anywhere. The defect on the existence side is the placeholder
`LieAlgebraOf`/`reproduces_fundamental` coupling, not only the `Classical.choose`. -/

/-- The existence schema with velocity family `V` (universe 0). -/
def ExistsSchemaV (V : ∀ (P : Type) [TopologicalSpace P],
    (Set.Icc (0 : ℝ) 1 → P) → Set.Icc (0 : ℝ) 1 → ℕ → ℝ) : Prop :=
  ∀ {G : Type} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M} (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M) (p₀ : P), PB.proj p₀ = γ ⟨0, by norm_num⟩ →
    ∃ l : Set.Icc (0 : ℝ) 1 → P, (∀ t, PB.proj (l t) = γ t)
      ∧ (∀ t, ω.form.apply (l t) ⟨l t, V P l t⟩ = LieAlgebraOf.zero G)
      ∧ l ⟨0, by norm_num⟩ = p₀

/-- The live existence wall IS the schema at the live choice (bridge, so C6 speaks about it). -/
theorem live_exists_iff :
    (type_of% @horizontalLift_exists_unconditional.{0, 0, 0}) ↔
      ExistsSchemaV (fun P _ => @pathVelocity_coords P _) := by
  constructor
  · intro h G _ _ _ P M _ _ _ PB ω γ p₀ hp₀
    obtain ⟨hp, hs⟩ := h ω γ p₀ hp₀
    exact ⟨hp.lift, hp.covers, hp.is_horizontal, hs⟩
  · intro h G _ _ _ P M _ _ _ PB ω γ p₀ hp₀
    obtain ⟨l, hc, hh, hs⟩ := h ω γ p₀ hp₀
    exact ⟨⟨l, hc, hh⟩, hs⟩

/-- Trivial `PUnit` action on any type (local to C6). -/
def punitActOn (P : Type) : MulAction PUnit.{1} P where
  smul _ p := p
  one_smul _ := rfl
  mul_smul _ _ _ := rfl

/-- The identity bundle on an arbitrary topological space. -/
def idBundleOn (P : Type) [TopologicalSpace P] :
    @PrincipalBundle PUnit.{1} _ _ _ P _ (punitActOn P) P _ :=
  @PrincipalBundle.mk PUnit.{1} _ _ _ P _ (punitActOn P) P _ id continuous_id
    Function.surjective_id continuous_snd (fun _ _ => rfl)
    (fun _ g _ => Subsingleton.elim g 1) (fun _ _ h => ⟨1, h⟩)
    ⟨fun _ => 1, continuousOn_const, fun _ _ h => h⟩

/-- **Existence at ANY `V` forces `V ≡ 0` on every space.** -/
theorem exists_schema_forces_zero
    (V : ∀ (P : Type) [TopologicalSpace P], (Set.Icc (0 : ℝ) 1 → P) → Set.Icc (0 : ℝ) 1 → ℕ → ℝ)
    (h : ExistsSchemaV V) (P : Type) [TopologicalSpace P]
    (σ : Set.Icc (0 : ℝ) 1 → P) (t : Set.Icc (0 : ℝ) 1) : V P σ t = fun _ => 0 := by
  letI := punitActOn P
  let ω := HorizontalLiftGap.canonicalConnection (idBundleOn P)
  obtain ⟨l, hc, hh, -⟩ := h ω σ (σ ⟨0, by norm_num⟩) rfl
  have hl : l = σ := funext hc
  have e := hh t
  rw [connectionForm_apply_coords] at e
  have e' := congrArg LieAlgebraOf.coords e
  rw [hl] at e'
  exact e'

/-- Non-vacuity / sharpness: the existence schema is FALSE at `Vsharp` (a legitimate witness
    that is nonzero on the jumping path), so C6 is not about an empty class. -/
theorem exists_schema_false_at_Vsharp : ¬ ExistsSchemaV (fun P _ => Vsharp P) := by
  intro h
  exact Vsharp_nonzero_on_jump fun t =>
    exists_schema_forces_zero (fun P _ => Vsharp P) h Z2 _ t

/-- And TRUE at the zero family (pointwise fibre choice; no continuity on lifts), so the
    schema is satisfiable at all: existence-as-typed holds iff `V ≡ 0`. -/
theorem exists_schema_true_at_zero : ExistsSchemaV (fun _ _ _ _ _ => 0) := by
  classical
  intro G _ _ _ P M _ _ _ PB ω γ p₀ hp₀
  refine ⟨fun t => if (t : ℝ) = 0 then p₀ else (PB.proj_surjective (γ t)).choose, ?_,
    fun t => ConnectionForm.connectionForm_apply_zero ω _, ?_⟩
  · intro t
    by_cases ht : (t : ℝ) = 0
    · have : t = ⟨0, by norm_num⟩ := Subtype.ext ht
      simp only [ht, if_true]
      rw [hp₀, this]
    · simp only [ht, if_false]
      exact (PB.proj_surjective (γ t)).choose_spec
  · simp

/-- **Exact characterisation of the existence half, for every `V`:**
    `ExistsSchemaV V ↔ ∀ P σ t, V P σ t = 0`. -/
theorem exists_schema_iff_zero
    (V : ∀ (P : Type) [TopologicalSpace P], (Set.Icc (0 : ℝ) 1 → P) → Set.Icc (0 : ℝ) 1 → ℕ → ℝ) :
    ExistsSchemaV V ↔ ∀ (P : Type) [TopologicalSpace P] (σ : Set.Icc (0 : ℝ) 1 → P) t,
      V P σ t = fun _ => 0 := by
  constructor
  · intro h P _ σ t; exact exists_schema_forces_zero V h P σ t
  · intro hz G _ _ _ P M _ _ _ PB ω γ p₀ hp₀
    obtain ⟨l, hc, -, hs⟩ := exists_schema_true_at_zero ω γ p₀ hp₀
    exact ⟨l, hc, fun t => by rw [hz]; exact ConnectionForm.connectionForm_apply_zero ω _, hs⟩

end S920HLUSkeptic2

#print axioms S920HLUSkeptic2.live_false_of_choice_zero
#print axioms S920HLUSkeptic2.zero_is_legit
#print axioms S920HLUSkeptic2.live_of_choice_separates
#print axioms S920HLUSkeptic2.Vsharp_legit
#print axioms S920HLUSkeptic2.Vsharp_separates
#print axioms S920HLUSkeptic2.live_of_choice_eq_Vsharp
#print axioms S920HLUSkeptic2.Vsharp_nonzero_on_jump
#print axioms S920HLUSkeptic2.idBundleZ2
#print axioms S920HLUSkeptic2.live_exists_forces_zero
#print axioms S920HLUSkeptic2.live_pair_unsat'
#print axioms S920HLUSkeptic2.live_exists_iff
#print axioms S920HLUSkeptic2.idBundleOn
#print axioms S920HLUSkeptic2.exists_schema_forces_zero
#print axioms S920HLUSkeptic2.exists_schema_false_at_Vsharp
#print axioms S920HLUSkeptic2.exists_schema_true_at_zero
#print axioms S920HLUSkeptic2.exists_schema_iff_zero
