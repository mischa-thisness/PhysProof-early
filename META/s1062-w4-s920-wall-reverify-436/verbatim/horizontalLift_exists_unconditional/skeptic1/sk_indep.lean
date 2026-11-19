import PhysProof.Geometry.FiberBundle.Connection
import PhysProof.Geometry.FiberBundle.LocalTriviality

set_option autoImplicit false

/-! SKEPTIC 1 independent probe for the CHOICE_DEPENDENT verdict on
`horizontalLift_exists_unconditional`.

Differences from the verdict's probes (on purpose):
* every claim is stated against `type_of%` of the LIVE constants, not a hand transcription;
* the horizontality <-> zero-velocity step is re-derived inline from `reproduces_fundamental`
  (no `horizontality_iff_velocity_zero`, no `body_iff`);
* own connection form, own trivial-group bundle (projection `Multiplicative.toAdd`, NOT `id`,
  on the refutation instance), own jumping lift; `HorizontalLiftGap` is not imported. -/

namespace PhysProof.S920.Skeptic1

open PhysProof

universe u v w

/-- The live statement, read off the live constant (no transcription). -/
def LiveExists : Prop := type_of% @horizontalLift_exists_unconditional.{u, v, w}
/-- The live uniqueness statement, read off the live constant. -/
def LiveUnique : Prop := type_of% @horizontalLift_unique.{u, v, w}

/-- Fidelity of the verdict's transcription: its `WallExists` (copied verbatim) is
DEFINITIONALLY the live statement, in both directions. -/
def VerdictWallExists : Prop :=
  ∀ {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} [TopologicalSpace P] [MulAction G P] {M : Type w} [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M) (p₀ : P)
    (_hp₀ : PB.proj p₀ = γ ⟨0, by norm_num⟩),
    ∃ (hp : HorizontalPath ω γ), hp.lift ⟨0, by norm_num⟩ = p₀

def VerdictWallUnique : Prop :=
  ∀ {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} [TopologicalSpace P] [MulAction G P] {M : Type w} [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M)
    (hp₁ hp₂ : HorizontalPath ω γ)
    (_h_start : hp₁.lift ⟨0, by norm_num⟩ = hp₂.lift ⟨0, by norm_num⟩),
    ∀ t, hp₁.lift t = hp₂.lift t

-- NOTE: `Iff.rfl` FAILS here (first run, sk_indep.out.run1): the live constants bind
-- `{P} {M} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]` (source `{P M : Type*}`),
-- the verdict's transcription binds `{P} [..P..] {M} [..M..]`. Same statement up to reordering
-- independent binders, proved both ways by re-application:
theorem fidelity_exists : VerdictWallExists.{u, v, w} ↔ LiveExists.{u, v, w} :=
  ⟨fun h => fun ω γ p₀ hp₀ => h ω γ p₀ hp₀, fun h => fun ω γ p₀ hp₀ => h ω γ p₀ hp₀⟩
theorem fidelity_unique : VerdictWallUnique.{u, v, w} ↔ LiveUnique.{u, v, w} :=
  ⟨fun h => fun ω γ hp₁ hp₂ hs => h ω γ hp₁ hp₂ hs,
   fun h => fun ω γ hp₁ hp₂ hs => h ω γ hp₁ hp₂ hs⟩

/-- Own re-derivation of the omega-freeness: horizontality at `t` iff the chosen velocity
coordinates vanish, straight from `reproduces_fundamental`. -/
theorem horiz_iff {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} [TopologicalSpace P] [MulAction G P] {M : Type w} [TopologicalSpace M]
    {PB : PrincipalBundle G P M} (ω : ConnectionForm G P M PB)
    (σ : Set.Icc (0 : ℝ) 1 → P) (t : Set.Icc (0 : ℝ) 1) :
    ω.form.apply (σ t) (pathVelocity σ t) = LieAlgebraOf.zero G ↔
      pathVelocity_coords σ t = fun _ => 0 := by
  have h : ω.form.apply (σ t) (pathVelocity σ t) =
      (⟨pathVelocity_coords σ t⟩ : LieAlgebraOf G) :=
    ω.reproduces_fundamental ⟨pathVelocity_coords σ t⟩ (σ t)
  rw [h]
  constructor
  · intro h'
    exact congrArg LieAlgebraOf.coords h'
  · intro h'
    exact congrArg (LieAlgebraOf.mk (G := G)) h'

/-- Own connection form: identity on coordinates (the only shape `reproduces_fundamental`
allows). The `smooth` field takes the library default (placeholder axiom). -/
def myConn {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} [TopologicalSpace P] [MulAction G P] {M : Type w} [TopologicalSpace M]
    (PB : PrincipalBundle G P M) : ConnectionForm G P M PB where
  form := { apply := fun _ v => ⟨v.coords⟩, linear_in_coords := fun _ _ _ => rfl }
  reproduces_fundamental := fun _ _ => rfl
  equivariant := fun _ _ _ => rfl

/-- Own trivial action of `PUnit` on any type. -/
abbrev unitAct.{a, b} (P : Type a) : MulAction PUnit.{b + 1} P where
  smul := fun _ p => p
  one_smul := fun _ => rfl
  mul_smul := fun _ _ _ => rfl

/-- Own bundle with trivial structure group over a homeomorphic copy of the total space,
given by an arbitrary bijective continuous map `f` (here: not necessarily `id`). -/
def bijBundle.{a, c, b} (P : Type a) [TopologicalSpace P] (M : Type c) [TopologicalSpace M]
    (f : P → M) (hf : Continuous f) (hinj : Function.Injective f) (hsurj : Function.Surjective f) :
    @PrincipalBundle PUnit.{b + 1} _ _ _ P _ (unitAct.{a, b} P) M _ :=
  letI := unitAct.{a, b} P
  { proj := f
    proj_continuous := hf
    proj_surjective := hsurj
    action_continuous := by
      show Continuous (fun gp : PUnit.{b + 1} × P => gp.2)
      exact continuous_snd
    action_preserves_fiber := fun _ _ => rfl
    action_free := fun _ _ _ => Subsingleton.elim _ _
    action_transitive := fun p q h => ⟨1, hinj h⟩
    division_continuous := ⟨fun _ => 1, continuousOn_const, fun p q h => hinj h⟩ }

/-! ### (A) live existence at (u, v, v) forces the zero reading on every `P : Type v` -/

theorem live_forces_zero (h : LiveExists.{u, v, v}) (P : Type v) [TopologicalSpace P] :
    ∀ (σ : Set.Icc (0 : ℝ) 1 → P) (t : Set.Icc (0 : ℝ) 1),
      pathVelocity_coords σ t = fun _ => 0 := by
  letI := unitAct.{v, u} P
  intro σ t
  obtain ⟨hp, _⟩ := h (myConn (bijBundle.{v, v, u} P P id continuous_id Function.injective_id
    Function.surjective_id)) σ (σ ⟨0, by norm_num⟩) rfl
  have hl : hp.lift = σ := funext hp.covers
  have hv := (horiz_iff _ hp.lift t).mp (hp.is_horizontal t)
  rw [hl] at hv
  exact hv

/-! ### (B) the zero reading proves live existence at EVERY universe (degenerate lift) -/

open Classical in
/-- Own pointwise (discontinuous) covering path through `p₀`, via `Classical.choose`. -/
noncomputable def myLift {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} [TopologicalSpace P] [MulAction G P] {M : Type w} [TopologicalSpace M]
    (PB : PrincipalBundle G P M) (γ : Set.Icc (0 : ℝ) 1 → M) (p₀ : P) :
    Set.Icc (0 : ℝ) 1 → P :=
  fun t => if (t : ℝ) = 0 then p₀ else Classical.choose (PB.proj_surjective (γ t))

theorem myLift_covers {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} [TopologicalSpace P] [MulAction G P] {M : Type w} [TopologicalSpace M]
    (PB : PrincipalBundle G P M) (γ : Set.Icc (0 : ℝ) 1 → M) (p₀ : P)
    (hp₀ : PB.proj p₀ = γ ⟨0, by norm_num⟩) (t : Set.Icc (0 : ℝ) 1) :
    PB.proj (myLift PB γ p₀ t) = γ t := by
  unfold myLift
  split_ifs with ht
  · have e : t = ⟨0, by norm_num⟩ := Subtype.ext ht
    rw [e]; exact hp₀
  · exact Classical.choose_spec (PB.proj_surjective (γ t))

theorem myLift_zero {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} [TopologicalSpace P] [MulAction G P] {M : Type w} [TopologicalSpace M]
    (PB : PrincipalBundle G P M) (γ : Set.Icc (0 : ℝ) 1 → M) (p₀ : P) :
    myLift PB γ p₀ ⟨0, by norm_num⟩ = p₀ := by
  unfold myLift; simp

theorem live_of_zero
    (hz : ∀ (P : Type v) [TopologicalSpace P] (σ : Set.Icc (0 : ℝ) 1 → P)
      (t : Set.Icc (0 : ℝ) 1), pathVelocity_coords σ t = fun _ => 0) :
    LiveExists.{u, v, w} := by
  intro G _ _ _ P _ _ M _ PB ω γ p₀ hp₀
  exact ⟨⟨myLift PB γ p₀, myLift_covers PB γ p₀ hp₀,
    fun t => (horiz_iff ω _ t).mpr (hz P _ t)⟩, myLift_zero PB γ p₀⟩

/-- The exact characterisation, stated on the LIVE type. -/
theorem live_iff_zero :
    LiveExists.{u, v, v} ↔
      ∀ (P : Type v) [TopologicalSpace P] (σ : Set.Icc (0 : ℝ) 1 → P)
        (t : Set.Icc (0 : ℝ) 1), pathVelocity_coords σ t = fun _ => 0 :=
  ⟨fun h P _ => live_forces_zero h P, live_of_zero⟩

/-! ### (C) joint refutation on the LIVE types, own witnesses -/

abbrev G2 := Multiplicative (ZMod 2)

/-- Own group-over-a-point bundle on `G2` (G2 acting on itself by left multiplication). -/
def ptBundle : PrincipalBundle G2 G2 Unit where
  proj := fun _ => ()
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

def g1 : G2 := Multiplicative.ofAdd 1

theorem g1_ne_one : g1 ≠ 1 := by
  intro h
  have : (1 : ZMod 2) = 0 := by simpa [g1] using congrArg Multiplicative.toAdd h
  exact absurd this (by decide)

open Classical in
noncomputable def myJump : Set.Icc (0 : ℝ) 1 → G2 := fun t => if (t : ℝ) = 0 then 1 else g1

theorem myJump_zero : myJump ⟨0, by norm_num⟩ = 1 := by simp [myJump]
theorem myJump_one : myJump ⟨1, by norm_num⟩ = g1 := by simp [myJump]

theorem live_pair_refuted : ¬ (LiveExists.{0, 0, 0} ∧ LiveUnique.{0, 0, 0}) := by
  rintro ⟨hE, hU⟩
  have hz := live_forces_zero.{0, 0} hE G2
  let ω := myConn ptBundle
  let hp₁ : HorizontalPath ω (fun _ => ()) :=
    ⟨fun _ => 1, fun _ => rfl, fun t => (horiz_iff ω _ t).mpr (hz _ t)⟩
  let hp₂ : HorizontalPath ω (fun _ => ()) :=
    ⟨myJump, fun _ => rfl, fun t => (horiz_iff ω _ t).mpr (hz _ t)⟩
  have hs : hp₁.lift ⟨0, by norm_num⟩ = hp₂.lift ⟨0, by norm_num⟩ := myJump_zero.symm
  have h1 := hU ω (fun _ => ()) hp₁ hp₂ hs ⟨1, by norm_num⟩
  have h2 : hp₂.lift ⟨1, by norm_num⟩ = g1 := myJump_one
  exact g1_ne_one (h2.symm.trans h1.symm)

/-- Variant: the SAME refutation with existence used on a bundle whose projection is NOT
`id` (`Multiplicative.toAdd : G2 → ZMod 2`), to check the mechanism is "injective
projection", not an artefact of the identity bundle. -/
theorem live_forces_zero_toAdd (h : LiveExists.{0, 0, 0}) :
    ∀ (σ : Set.Icc (0 : ℝ) 1 → G2) (t : Set.Icc (0 : ℝ) 1),
      pathVelocity_coords σ t = fun _ => 0 := by
  letI := unitAct.{0, 0} G2
  intro σ t
  obtain ⟨hp, _⟩ := h (myConn (bijBundle.{0, 0, 0} G2 (ZMod 2) Multiplicative.toAdd
    continuous_toAdd Multiplicative.toAdd.injective Multiplicative.toAdd.surjective))
    (fun s => Multiplicative.toAdd (σ s)) (σ ⟨0, by norm_num⟩) rfl
  have hl : hp.lift = σ := funext fun s => Multiplicative.toAdd.injective (hp.covers s)
  have hv := (horiz_iff _ hp.lift t).mp (hp.is_horizontal t)
  rw [hl] at hv
  exact hv

/-- "Pinning the velocity to zero makes horizontalLift_unique false" (verdict's restatement
section), on the live type. -/
theorem zero_pin_breaks_unique
    (hz : ∀ (P : Type) [TopologicalSpace P] (σ : Set.Icc (0 : ℝ) 1 → P)
      (t : Set.Icc (0 : ℝ) 1), pathVelocity_coords σ t = fun _ => 0) :
    ¬ LiveUnique.{0, 0, 0} :=
  fun hU => live_pair_refuted ⟨live_of_zero.{0, 0, 0} hz, hU⟩

/-! ### (D) choice-dependence: the spec does not determine the chosen witness -/

open Classical in
noncomputable def Vind (P : Type v) : (Set.Icc (0 : ℝ) 1 → P) → Set.Icc (0 : ℝ) 1 → ℕ → ℝ :=
  fun σ _ _ => if ∃ p, σ = fun _ => p then 0 else 1

/-- A non-constant Bool path. -/
noncomputable def jumpB : Set.Icc (0 : ℝ) 1 → Bool := fun t => decide ((t : ℝ) = 1)

/-- Two DISTINCT assignments both satisfy the body of `PathVelocityCoordsProperty Bool`;
the zero one (the one the existential is proved with) and `Vind`. -/
theorem two_witnesses :
    (∀ (p : Bool) (t : Set.Icc (0 : ℝ) 1),
      (fun (_ : Set.Icc (0 : ℝ) 1 → Bool) (_ : Set.Icc (0 : ℝ) 1) (_ : ℕ) => (0 : ℝ))
        (fun _ => p) t = fun _ => 0) ∧
    (∀ (p : Bool) (t : Set.Icc (0 : ℝ) 1), Vind Bool (fun _ => p) t = fun _ => 0) ∧
    Vind Bool ≠ (fun _ _ _ => (0 : ℝ)) := by
  refine ⟨fun _ _ => rfl, fun p t => ?_, ?_⟩
  · funext n; simp only [Vind]; rw [if_pos ⟨p, rfl⟩]
  · intro h
    have hj := congrFun (congrFun (congrFun h jumpB) ⟨0, by norm_num⟩) 0
    simp only [Vind] at hj
    split_ifs at hj with hc
    · obtain ⟨p, hp⟩ := hc
      have a := congrFun hp ⟨0, by norm_num⟩
      have b := congrFun hp ⟨1, by norm_num⟩
      simp [jumpB] at a b
      subst a
      exact Bool.false_ne_true b
    · exact one_ne_zero hj

/-- Under the `Vind` reading, uniqueness's body holds (horizontal = constant), confirming the
verdict's "each wall alone has a consistent reading" at the level of the alternative witness:
any path whose `Vind`-velocity vanishes everywhere is constant. -/
theorem Vind_zero_const (P : Type v) (σ : Set.Icc (0 : ℝ) 1 → P)
    (h : ∀ t, Vind P σ t = fun _ => 0) : ∀ t, σ t = σ ⟨0, by norm_num⟩ := by
  intro t
  have h0 := congrFun (h t) 0
  simp only [Vind] at h0
  split_ifs at h0 with hc
  · obtain ⟨p, hp⟩ := hc
    rw [hp]
  · exact absurd h0 one_ne_zero

#print axioms fidelity_exists
#print axioms fidelity_unique
#print axioms horiz_iff
#print axioms live_forces_zero
#print axioms myLift_covers
#print axioms live_of_zero
#print axioms live_iff_zero
#print axioms live_pair_refuted
#print axioms live_forces_zero_toAdd
#print axioms zero_pin_breaks_unique
#print axioms two_witnesses
#print axioms Vind_zero_const

end PhysProof.S920.Skeptic1
