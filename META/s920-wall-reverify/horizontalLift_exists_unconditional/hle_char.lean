import PhysProof.Geometry.FiberBundle.Connection
import PhysProof.Geometry.FiberBundle.BundleHorizontalLift
import PhysProof.Geometry.FiberBundle.HorizontalLiftGap

set_option autoImplicit false

/-! s920 wall re-verification: `horizontalLift_exists_unconditional`.

Goal: an exact characterisation of the live statement, a demonstration that its truth is
the identity of a `Classical.choose` witness, and the joint behaviour with
`horizontalLift_unique`. -/

namespace PhysProof.S920.HLExists

open PhysProof

universe u v w

/-- The live statement of `horizontalLift_exists_unconditional`, verbatim, as a Prop. -/
def WallExists : Prop :=
  ∀ {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} [TopologicalSpace P] [MulAction G P] {M : Type w} [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M) (p₀ : P)
    (_hp₀ : PB.proj p₀ = γ ⟨0, by norm_num⟩),
    ∃ (hp : HorizontalPath ω γ), hp.lift ⟨0, by norm_num⟩ = p₀

/-- The live statement of `horizontalLift_unique`, verbatim, as a Prop. -/
def WallUnique : Prop :=
  ∀ {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} [TopologicalSpace P] [MulAction G P] {M : Type w} [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M)
    (hp₁ hp₂ : HorizontalPath ω γ)
    (_h_start : hp₁.lift ⟨0, by norm_num⟩ = hp₂.lift ⟨0, by norm_num⟩),
    ∀ t, hp₁.lift t = hp₂.lift t

/-! Fidelity: the two Props ARE the live statements (these examples go through the
sorry'd theorems, so they are NOT claimed; they only certify the transcription). -/
example : WallExists.{u, v, w} := fun ω γ p₀ hp₀ =>
  horizontalLift_exists_unconditional ω γ p₀ hp₀
example : WallUnique.{u, v, w} := fun ω γ hp₁ hp₂ h =>
  horizontalLift_unique ω γ hp₁ hp₂ h

/-- The opaque velocity does not even see the topology on `P` (definitional). -/
theorem pathVelocity_coords_topology_free (P : Type v) (i₁ i₂ : TopologicalSpace P)
    (σ : Set.Icc (0 : ℝ) 1 → P) (t : Set.Icc (0 : ℝ) 1) :
    @pathVelocity_coords P i₁ σ t = @pathVelocity_coords P i₂ σ t := rfl

/-- The zero reading of the chosen velocity on `P`: `Classical.choose` returned the
zero assignment. -/
def ZeroReading (P : Type v) [TopologicalSpace P] : Prop :=
  ∀ (σ : Set.Icc (0 : ℝ) 1 → P) (t : Set.Icc (0 : ℝ) 1), pathVelocity_coords σ t = fun _ => 0

/-- `ZeroReading` is literally the statement that the `Classical.choose` witness is `0`. -/
theorem zeroReading_iff_choose_eq_zero (P : Type v) [TopologicalSpace P] :
    ZeroReading P ↔
      (pathVelocity_coords_property P).choose = fun _ _ _ => (0 : ℝ) := by
  constructor
  · intro h
    funext σ t n
    exact congrFun (h σ t) n
  · intro h σ t
    show (pathVelocity_coords_property P).choose σ t = fun _ => 0
    rw [h]

/-! ### Reduction: the wall's body, for one bundle, is ω-free -/

/-- For every bundle, every connection, every base path: the wall's body is equivalent to
the existence of a (not necessarily continuous) covering path starting at `p₀` on which the
chosen velocity vanishes. The connection plays no role. -/
theorem body_iff
    {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} [TopologicalSpace P] [MulAction G P] {M : Type w} [TopologicalSpace M]
    {PB : PrincipalBundle G P M} (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M) (p₀ : P) :
    (∃ (hp : HorizontalPath ω γ), hp.lift ⟨0, by norm_num⟩ = p₀) ↔
      ∃ σ : Set.Icc (0 : ℝ) 1 → P, σ ⟨0, by norm_num⟩ = p₀ ∧
        (∀ t, PB.proj (σ t) = γ t) ∧ ∀ t, pathVelocity_coords σ t = fun _ => 0 := by
  constructor
  · rintro ⟨hp, h0⟩
    exact ⟨hp.lift, h0, hp.covers,
      fun t => (horizontality_iff_velocity_zero ω hp.lift t).mp (hp.is_horizontal t)⟩
  · rintro ⟨σ, h0, hcov, hv⟩
    exact ⟨⟨σ, hcov, fun t => (horizontality_iff_velocity_zero ω σ t).mpr (hv t)⟩, h0⟩

/-! ### ← : the zero reading proves the wall (degenerately) -/

open Classical in
/-- Pointwise, discontinuous covering path through `p₀`. -/
noncomputable def pointwiseLift
    {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} [TopologicalSpace P] [MulAction G P] {M : Type w} [TopologicalSpace M]
    (PB : PrincipalBundle G P M) (γ : Set.Icc (0 : ℝ) 1 → M) (p₀ : P) :
    Set.Icc (0 : ℝ) 1 → P :=
  fun t => if (t : ℝ) = 0 then p₀ else Function.surjInv PB.proj_surjective (γ t)

theorem pointwiseLift_covers
    {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} [TopologicalSpace P] [MulAction G P] {M : Type w} [TopologicalSpace M]
    (PB : PrincipalBundle G P M) (γ : Set.Icc (0 : ℝ) 1 → M) (p₀ : P)
    (hp₀ : PB.proj p₀ = γ ⟨0, by norm_num⟩) (t : Set.Icc (0 : ℝ) 1) :
    PB.proj (pointwiseLift PB γ p₀ t) = γ t := by
  unfold pointwiseLift
  split_ifs with h
  · have ht : t = ⟨0, by norm_num⟩ := Subtype.ext h
    rw [ht]; exact hp₀
  · exact Function.surjInv_eq PB.proj_surjective (γ t)

theorem pointwiseLift_zero
    {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} [TopologicalSpace P] [MulAction G P] {M : Type w} [TopologicalSpace M]
    (PB : PrincipalBundle G P M) (γ : Set.Icc (0 : ℝ) 1 → M) (p₀ : P) :
    pointwiseLift PB γ p₀ ⟨0, by norm_num⟩ = p₀ := by
  unfold pointwiseLift
  simp

/-- **← direction (all universes).** If `Classical.choose` returned zero on every total
space of universe `v`, the wall holds — by a POINTWISE, DISCONTINUOUS lift. -/
theorem wall_of_zeroReading (h : ∀ (P : Type v) [TopologicalSpace P], ZeroReading P) :
    WallExists.{u, v, w} := by
  intro G _ _ _ P _ _ M _ PB ω γ p₀ hp₀
  exact (body_iff ω γ p₀).mpr ⟨pointwiseLift PB γ p₀, pointwiseLift_zero PB γ p₀,
    pointwiseLift_covers PB γ p₀ hp₀, fun t => h P _ t⟩

/-! ### → : the wall forces the zero reading (identity bundle) -/

/-- The trivial group acting trivially. -/
abbrev trivAct.{a, b} (P : Type a) : MulAction PUnit.{b + 1} P where
  smul := fun _ p => p
  one_smul := fun _ => rfl
  mul_smul := fun _ _ _ => rfl

/-- The identity bundle `P → P` with structure group `PUnit`. -/
def idBundle.{a, b} (P : Type a) [TopologicalSpace P] :
    @PrincipalBundle PUnit.{b + 1} _ _ _ P _ (trivAct.{a, b} P) P _ :=
  letI := trivAct.{a, b} P
  { proj := id
    proj_continuous := continuous_id
    proj_surjective := Function.surjective_id
    action_continuous := by
      show Continuous (fun gp : PUnit.{b + 1} × P => gp.2)
      exact continuous_snd
    action_preserves_fiber := fun _ _ => rfl
    action_free := fun _ _ _ => Subsingleton.elim _ _
    action_transitive := fun _ _ h => ⟨1, h⟩
    division_continuous := ⟨fun _ => 1, continuousOn_const, fun _ _ h => h⟩ }

/-- **→ direction.** The wall at `(u, v, v)` forces the zero reading on every `P : Type v`. -/
theorem zeroReading_of_wall (h : WallExists.{u, v, v}) (P : Type v) [TopologicalSpace P] :
    ZeroReading P := by
  letI := trivAct.{v, u} P
  intro σ t
  have hb := (body_iff (HorizontalLiftGap.canonicalConnection (idBundle.{v, u} P)) σ
    (σ ⟨0, by norm_num⟩)).mp
    (h (HorizontalLiftGap.canonicalConnection (idBundle.{v, u} P)) σ (σ ⟨0, by norm_num⟩) rfl)
  obtain ⟨τ, _, hcov, hv⟩ := hb
  have hτ : τ = σ := funext hcov
  rw [← hτ]; exact hv t

/-- **EXACT CHARACTERISATION.** The live wall (at `M` in the universe of `P`) holds iff
`Classical.choose` picked the zero velocity assignment on every total space. -/
theorem wall_iff_zeroReading :
    WallExists.{u, v, v} ↔ ∀ (P : Type v) [TopologicalSpace P], ZeroReading P :=
  ⟨fun h P _ => zeroReading_of_wall h P, wall_of_zeroReading⟩

/-! ### Choice-dependence: the spec admits a witness under which the wall is false -/

open Classical in
/-- Indicator of non-constancy: vanishes exactly on constant paths. -/
noncomputable def Vind (P : Type v) : (Set.Icc (0 : ℝ) 1 → P) → Set.Icc (0 : ℝ) 1 → ℕ → ℝ :=
  fun σ _ _ => if ∃ p, σ = fun _ => p then 0 else 1

/-- `Vind` satisfies the ENTIRE specification `PathVelocityCoordsProperty` carries. -/
theorem Vind_spec (P : Type v) :
    ∀ (p : P) (t : Set.Icc (0 : ℝ) 1), Vind P (fun _ => p) t = fun _ => 0 := by
  intro p t
  funext n
  simp only [Vind]
  rw [if_pos ⟨p, rfl⟩]

/-- So does zero (this is the term `pathVelocity_coords_property` is proved by). -/
theorem Vzero_spec (P : Type v) :
    ∀ (p : P) (t : Set.Icc (0 : ℝ) 1),
      (fun (_ : Set.Icc (0 : ℝ) 1 → P) (_ : Set.Icc (0 : ℝ) 1) (_ : ℕ) => (0 : ℝ))
        (fun _ => p) t = fun _ => 0 := fun _ _ => rfl

/-- The wall's ω-free body (`body_iff`'s right side) with an ARBITRARY velocity `V`. -/
def BodyV {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} [TopologicalSpace P] [MulAction G P] {M : Type w} [TopologicalSpace M]
    (V : (Set.Icc (0 : ℝ) 1 → P) → Set.Icc (0 : ℝ) 1 → ℕ → ℝ)
    (PB : PrincipalBundle G P M) (γ : Set.Icc (0 : ℝ) 1 → M) (p₀ : P) : Prop :=
  ∃ σ : Set.Icc (0 : ℝ) 1 → P, σ ⟨0, by norm_num⟩ = p₀ ∧
    (∀ t, PB.proj (σ t) = γ t) ∧ ∀ t, V σ t = fun _ => 0

/-- Under the zero velocity the body holds for EVERY bundle and base path. -/
theorem bodyV_zero {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} [TopologicalSpace P] [MulAction G P] {M : Type w} [TopologicalSpace M]
    (PB : PrincipalBundle G P M) (γ : Set.Icc (0 : ℝ) 1 → M) (p₀ : P)
    (hp₀ : PB.proj p₀ = γ ⟨0, by norm_num⟩) :
    BodyV (fun _ _ _ => 0) PB γ p₀ :=
  ⟨pointwiseLift PB γ p₀, pointwiseLift_zero PB γ p₀, pointwiseLift_covers PB γ p₀ hp₀,
    fun _ => rfl⟩

/-- Under `Vind` the body FAILS for every bundle with injective projection... we use the
concrete identity bundle on `Bool` and the non-constant path `jump`. -/
noncomputable def jump : Set.Icc (0 : ℝ) 1 → Bool := fun t => decide ((t : ℝ) = 1)

theorem jump_nonconst : ¬ ∃ b : Bool, jump = fun _ => b := by
  rintro ⟨b, hb⟩
  have h0 := congrFun hb ⟨0, by norm_num⟩
  have h1 := congrFun hb ⟨1, by norm_num⟩
  simp [jump] at h0 h1
  subst h0
  exact Bool.false_ne_true h1

theorem bodyV_ind_fails :
    letI := trivAct.{0, 0} Bool
    ¬ BodyV (Vind Bool) (idBundle.{0, 0} Bool) jump (jump ⟨0, by norm_num⟩) := by
  letI := trivAct.{0, 0} Bool
  rintro ⟨σ, _, hcov, hv⟩
  have hσ : σ = jump := funext hcov
  have h := congrFun (hv ⟨0, by norm_num⟩) 0
  simp only [Vind] at h
  split_ifs at h with hc
  · rw [hσ] at hc; exact jump_nonconst hc
  · exact one_ne_zero h

/-- Non-vacuity of the refuting instance: the hypothesis `proj p₀ = γ 0` is met, so the
failure above is the wall's body failing, not an unsatisfiable antecedent. -/
theorem bodyV_ind_hyp :
    letI := trivAct.{0, 0} Bool
    (idBundle.{0, 0} Bool).proj (jump ⟨0, by norm_num⟩) = jump ⟨0, by norm_num⟩ := rfl

/-! ### Joint behaviour with `horizontalLift_unique` -/

/-- The constant-only reading: the chosen velocity vanishes along a path only if the path
is constant. -/
def ConstReading (P : Type v) [TopologicalSpace P] : Prop :=
  ∀ σ : Set.Icc (0 : ℝ) 1 → P, (∀ t, pathVelocity_coords σ t = fun _ => 0) →
    ∀ t, σ t = σ ⟨0, by norm_num⟩

/-- `horizontalLift_unique`'s live statement holds under the constant-only reading
(the reading `Vind` would give). -/
theorem wallUnique_of_constReading
    (h : ∀ (P : Type v) [TopologicalSpace P], ConstReading P) : WallUnique.{u, v, w} := by
  intro G _ _ _ P _ _ M _ PB ω γ hp₁ hp₂ hs t
  have h₁ := h P hp₁.lift
    (fun s => (horizontality_iff_velocity_zero ω hp₁.lift s).mp (hp₁.is_horizontal s)) t
  have h₂ := h P hp₂.lift
    (fun s => (horizontality_iff_velocity_zero ω hp₂.lift s).mp (hp₂.is_horizontal s)) t
  rw [h₁, h₂, hs]

/-- **JOINT REFUTATION.** The two live open statements cannot both hold (universe 0).
Existence at the identity bundle on `G₂ := Multiplicative (ZMod 2)` forces the zero reading
there; uniqueness at the group-over-a-point bundle on the SAME total space then identifies
the constant lift at `1` with the jumping lift to `x ≠ 1`. -/
theorem walls_jointly_refuted : ¬ (WallExists.{0, 0, 0} ∧ WallUnique.{0, 0, 0}) := by
  rintro ⟨hE, hU⟩
  obtain ⟨x, hx⟩ := HorizontalLiftGap.gap_hypothesis_inhabited
  have hz : ZeroReading (Multiplicative (ZMod 2)) := zeroReading_of_wall.{0, 0} hE _
  let PB := probeUnitBundle (G := Multiplicative (ZMod 2))
  let ω := HorizontalLiftGap.canonicalConnection PB
  let hp₁ : HorizontalPath ω (fun _ => ()) :=
    ⟨fun _ => 1, fun _ => rfl,
      fun t => (horizontality_iff_velocity_zero ω _ t).mpr (hz _ t)⟩
  let hp₂ : HorizontalPath ω (fun _ => ()) :=
    ⟨HorizontalLiftGap.jumpLift x, fun _ => rfl,
      fun t => (horizontality_iff_velocity_zero ω _ t).mpr (hz _ t)⟩
  have hs : hp₁.lift ⟨0, by norm_num⟩ = hp₂.lift ⟨0, by norm_num⟩ :=
    (HorizontalLiftGap.jumpLift_zero x).symm
  have h1 := hU ω (fun _ => ()) hp₁ hp₂ hs HorizontalLiftGap.onePt
  have h2 : hp₂.lift HorizontalLiftGap.onePt = x := HorizontalLiftGap.jumpLift_one x
  exact hx (h2.symm.trans h1.symm)

#print axioms pathVelocity_coords_topology_free
#print axioms zeroReading_iff_choose_eq_zero
#print axioms body_iff
#print axioms wall_of_zeroReading
#print axioms zeroReading_of_wall
#print axioms wall_iff_zeroReading
#print axioms Vind_spec
#print axioms bodyV_zero
#print axioms bodyV_ind_fails
#print axioms bodyV_ind_hyp
#print axioms wallUnique_of_constReading
#print axioms walls_jointly_refuted

end PhysProof.S920.HLExists
