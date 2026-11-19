import PhysProof.Geometry.FiberBundle.Connection
import PhysProof.Geometry.FiberBundle.BundleHorizontalLift
import PhysProof.Geometry.FiberBundle.HorizontalLiftGap
import PhysProof.Geometry.FiberBundle.HorizontalLiftPicard
import PhysProof.Geometry.FiberBundle.HorizontalVelocity
import PhysProof.Geometry.FiberBundle.ParallelTransportAlong
-- s1062 port (Lean v4.36.0-rc2): `ULift.ext` now takes x y implicitly, so the three
-- `ULift.ext _ _ (h)` calls below became `ULift.ext (h)`. No other change.

set_option autoImplicit false

/-! SKEPTIC 2 (s920). Bodies of the original hle_char.lean and hle_pure.lean, copied verbatim
(the #print lines are dropped), followed by the skeptic's own checks in namespace
PhysProof.S920.Skeptic2. -/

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


end PhysProof.S920.HLExists


/-! s920: pure-kernel (hypothesis-form) companions to hle_char.lean, plus the demonstration
that the library's two live sorry'd statements jointly prove False. Definitions duplicated
from hle_char.lean so this file stands alone. -/

namespace PhysProof.S920.HLExistsPure

open PhysProof

universe u v w

def WallExists : Prop :=
  ∀ {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} [TopologicalSpace P] [MulAction G P] {M : Type w} [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M) (p₀ : P)
    (_hp₀ : PB.proj p₀ = γ ⟨0, by norm_num⟩),
    ∃ (hp : HorizontalPath ω γ), hp.lift ⟨0, by norm_num⟩ = p₀

def WallUnique : Prop :=
  ∀ {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} [TopologicalSpace P] [MulAction G P] {M : Type w} [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M)
    (hp₁ hp₂ : HorizontalPath ω γ)
    (_h_start : hp₁.lift ⟨0, by norm_num⟩ = hp₂.lift ⟨0, by norm_num⟩),
    ∀ t, hp₁.lift t = hp₂.lift t

theorem wallExists_live : WallExists.{u, v, w} := fun ω γ p₀ hp₀ =>
  horizontalLift_exists_unconditional ω γ p₀ hp₀
theorem wallUnique_live : WallUnique.{u, v, w} := fun ω γ hp₁ hp₂ h =>
  horizontalLift_unique ω γ hp₁ hp₂ h

def ZeroReading (P : Type v) [TopologicalSpace P] : Prop :=
  ∀ (σ : Set.Icc (0 : ℝ) 1 → P) (t : Set.Icc (0 : ℝ) 1), pathVelocity_coords σ t = fun _ => 0

abbrev trivAct.{a, b} (P : Type a) : MulAction PUnit.{b + 1} P where
  smul := fun _ p => p
  one_smul := fun _ => rfl
  mul_smul := fun _ _ _ => rfl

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

/-- Pure kernel: the wall forces the zero reading on `P`, given ANY connection form on the
identity bundle (the only use of the placeholder axiom elsewhere is to supply one). -/
theorem zeroReading_of_wall_of_form (h : WallExists.{u, v, v}) (P : Type v)
    [TopologicalSpace P]
    (ω : @ConnectionForm PUnit.{u + 1} _ _ _ P P _ (trivAct.{v, u} P) _ (idBundle.{v, u} P)) :
    ZeroReading P := by
  letI := trivAct.{v, u} P
  intro σ t
  obtain ⟨hp, _⟩ := h ω σ (σ ⟨0, by norm_num⟩) rfl
  have hτ : hp.lift = σ := funext hp.covers
  have hv := (horizontality_iff_velocity_zero ω hp.lift t).mp (hp.is_horizontal t)
  rw [hτ] at hv; exact hv

/-- Pure kernel: joint refutation given the two connection forms. -/
theorem walls_jointly_refuted_of_forms
    (ω₁ : @ConnectionForm PUnit.{1} _ _ _ (Multiplicative (ZMod 2)) (Multiplicative (ZMod 2))
      _ (trivAct.{0, 0} _) _ (idBundle.{0, 0} (Multiplicative (ZMod 2))))
    (ω₂ : ConnectionForm (Multiplicative (ZMod 2)) (Multiplicative (ZMod 2)) Unit
      probeUnitBundle) :
    ¬ (WallExists.{0, 0, 0} ∧ WallUnique.{0, 0, 0}) := by
  rintro ⟨hE, hU⟩
  obtain ⟨x, hx⟩ := HorizontalLiftGap.gap_hypothesis_inhabited
  have hz : ZeroReading (Multiplicative (ZMod 2)) := zeroReading_of_wall_of_form.{0, 0} hE _ ω₁
  let hp₁ : HorizontalPath ω₂ (fun _ => ()) :=
    ⟨fun _ => 1, fun _ => rfl,
      fun t => (horizontality_iff_velocity_zero ω₂
        (fun _ => (1 : Multiplicative (ZMod 2))) t).mpr (hz _ t)⟩
  let hp₂ : HorizontalPath ω₂ (fun _ => ()) :=
    ⟨HorizontalLiftGap.jumpLift x, fun _ => rfl,
      fun t => (horizontality_iff_velocity_zero ω₂ (HorizontalLiftGap.jumpLift x) t).mpr
        (hz _ t)⟩
  have hs : hp₁.lift ⟨0, by norm_num⟩ = hp₂.lift ⟨0, by norm_num⟩ :=
    (HorizontalLiftGap.jumpLift_zero x).symm
  have h1 := hU ω₂ (fun _ => ()) hp₁ hp₂ hs HorizontalLiftGap.onePt
  have h2 : hp₂.lift HorizontalLiftGap.onePt = x := HorizontalLiftGap.jumpLift_one x
  exact hx (h2.symm.trans h1.symm)

/-- Non-vacuity of the hypotheses of `walls_jointly_refuted_of_forms`: both connection forms
exist (via the library's canonical connection, which uses the placeholder axiom). -/
theorem forms_exist :
    Nonempty (@ConnectionForm PUnit.{1} _ _ _ (Multiplicative (ZMod 2))
      (Multiplicative (ZMod 2)) _ (trivAct.{0, 0} _) _ (idBundle.{0, 0} (Multiplicative (ZMod 2))))
    ∧ Nonempty (ConnectionForm (Multiplicative (ZMod 2)) (Multiplicative (ZMod 2)) Unit
      probeUnitBundle) :=
  ⟨⟨@HorizontalLiftGap.canonicalConnection PUnit.{1} _ _ _ _ _ _ (trivAct.{0, 0} _) _ _⟩,
   ⟨HorizontalLiftGap.canonicalConnection _⟩⟩

/-- NOT a claim -- a demonstration: the library's two live sorry'd statements prove False. -/
theorem library_sorry_pair_proves_False : False :=
  walls_jointly_refuted_of_forms (forms_exist.1.some) (forms_exist.2.some)
    ⟨wallExists_live, wallUnique_live⟩


end PhysProof.S920.HLExistsPure


/-! ## Skeptic 2: own checks -/

namespace PhysProof.S920.Skeptic2

open PhysProof
open PhysProof.S920.HLExists (WallExists ZeroReading Vind Vind_spec trivAct)

universe u v w

/-! ### (A) Choice-dependence at the LIVE level, at EVERY universe triple

The original forward direction (`zeroReading_of_wall`) needs `M` in `P`'s universe. Here the
base is `ULift.{w} Bool` and the total space is `ULift.{v} Bool`, so the wall at an ARBITRARY
universe triple `(u, v, w)` decides a non-trivial `Classical.choose`. -/

/-- The "identity" bundle `ULift.{v} Bool → ULift.{w} Bool`, structure group `PUnit`. -/
def ulBundle :
    @PrincipalBundle PUnit.{u + 1} _ _ _ (ULift.{v} Bool) _ (trivAct.{v, u} _) (ULift.{w} Bool) _ :=
  letI := trivAct.{v, u} (ULift.{v} Bool)
  { proj := fun x => ULift.up x.down
    proj_continuous := continuous_uliftUp.comp continuous_uliftDown
    proj_surjective := fun y => ⟨ULift.up y.down, rfl⟩
    action_continuous := by
      show Continuous (fun gp : PUnit.{u + 1} × ULift.{v} Bool => gp.2)
      exact continuous_snd
    action_preserves_fiber := fun _ _ => rfl
    action_free := fun _ _ _ => Subsingleton.elim _ _
    action_transitive := fun p q h => ⟨1, by
      show p = q
      exact ULift.ext (by simpa using congrArg ULift.down h)⟩
    division_continuous := ⟨fun _ => 1, continuousOn_const, fun p q h => by
      show p = q
      exact ULift.ext (by simpa using congrArg ULift.down h)⟩ }

theorem ulBundle_proj_inj (p q : ULift.{v} Bool)
    (h : (ulBundle.{u, v, w}).proj p = (ulBundle.{u, v, w}).proj q) : p = q :=
  ULift.ext (by simpa [ulBundle] using congrArg ULift.down h)

/-- **Wall at ANY universe triple ⇒ zero reading on `ULift.{v} Bool`.** -/
theorem zeroReading_ulift_of_wall (hW : WallExists.{u, v, w}) : ZeroReading (ULift.{v} Bool) := by
  letI := trivAct.{v, u} (ULift.{v} Bool)
  intro σ t
  obtain ⟨hp, _⟩ := hW (HorizontalLiftGap.canonicalConnection (ulBundle.{u, v, w}))
    (fun s => (ulBundle.{u, v, w}).proj (σ s)) (σ ⟨0, by norm_num⟩) rfl
  have hτ : hp.lift = σ := funext fun s => ulBundle_proj_inj.{u, v, w} _ _ (hp.covers s)
  have hv := (horizontality_iff_velocity_zero _ hp.lift t).mp (hp.is_horizontal t)
  rw [hτ] at hv
  exact hv

/-- If `Classical.choose` picked the (spec-satisfying, `Vind_spec`) indicator witness on `P`,
the zero reading on `P` fails for any non-constant path. -/
theorem not_zeroReading_of_choose_eq_Vind (P : Type v) [TopologicalSpace P]
    (hV : (pathVelocity_coords_property P).choose = Vind P)
    (σ : Set.Icc (0 : ℝ) 1 → P) (hσ : ¬ ∃ p, σ = fun _ => p) : ¬ ZeroReading P := by
  intro hz
  have h := congrFun (hz σ ⟨0, by norm_num⟩) 0
  have hc : pathVelocity_coords σ ⟨0, by norm_num⟩ 0 = Vind P σ ⟨0, by norm_num⟩ 0 := by
    show (pathVelocity_coords_property P).choose σ ⟨0, by norm_num⟩ 0 = _
    rw [hV]
  rw [hc] at h
  simp only [Vind] at h
  rw [if_neg hσ] at h
  exact one_ne_zero h

noncomputable def ujump : Set.Icc (0 : ℝ) 1 → ULift.{v} Bool :=
  fun t => ULift.up (decide ((t : ℝ) = 1))

theorem ujump_nonconst : ¬ ∃ b : ULift.{v} Bool, ujump.{v} = fun _ => b := by
  rintro ⟨b, hb⟩
  have h0 := congrArg ULift.down (congrFun hb ⟨0, by norm_num⟩)
  have h1 := congrArg ULift.down (congrFun hb ⟨1, by norm_num⟩)
  simp [ujump] at h0 h1
  rw [h0] at h1
  exact Bool.false_ne_true h1

/-- **LIVE-level choice dependence at every universe triple.** If `Classical.choose` picked
`Vind` on `ULift.{v} Bool` (a witness satisfying the whole spec, `Vind_spec`), the live wall
is FALSE at `(u, v, w)`. Together with `wall_of_zeroReading` (zero reading ⇒ wall at every
triple) the wall's truth value at every universe triple is fixed by the choice. -/
theorem wall_false_of_choose_eq_Vind
    (hV : (pathVelocity_coords_property (ULift.{v} Bool)).choose = Vind (ULift.{v} Bool)) :
    ¬ WallExists.{u, v, w} := fun hW =>
  not_zeroReading_of_choose_eq_Vind _ hV ujump ujump_nonconst (zeroReading_ulift_of_wall hW)

/-- The hypothesis of `wall_false_of_choose_eq_Vind` names a genuine spec witness (not an
impossible one): `Vind` satisfies `PathVelocityCoordsProperty`, and it differs from zero. -/
theorem Vind_is_spec_witness_ne_zero :
    PathVelocityCoordsProperty (ULift.{v} Bool) ∧
      (∀ (p : ULift.{v} Bool) t, Vind _ (fun _ => p) t = fun _ => 0) ∧
      Vind (ULift.{v} Bool) ≠ fun _ _ _ => 0 := by
  refine ⟨⟨Vind _, Vind_spec _⟩, Vind_spec _, fun h => ?_⟩
  have := congrFun (congrFun (congrFun h ujump) ⟨0, by norm_num⟩) 0
  simp only [Vind] at this
  rw [if_neg ujump_nonconst] at this
  exact one_ne_zero this

/-! ### (B) Uncached axiom walk (s919 Lean axiom-cache defect) -/

open Lean in
/-- Uncached transitive axiom closure: visits type and value of every constant, an
inductive's constructors, a constructor's inductive, a recursor's rules. -/
def uncachedAxioms (env : Environment) (root : Name) : Array Name := Id.run do
  let mut seen : NameSet := {}
  let mut stack : Array Name := #[root]
  let mut axs : Array Name := #[]
  while stack.size > 0 do
    let n := stack.back!
    stack := stack.pop
    if seen.contains n then continue
    seen := seen.insert n
    match env.find? n with
    | none => pure ()
    | some ci =>
      let mut cs : Array Name := ci.type.getUsedConstants
      match ci with
      | .axiomInfo _ => axs := axs.push n
      | .defnInfo d => cs := cs ++ d.value.getUsedConstants
      | .thmInfo d => cs := cs ++ d.value.getUsedConstants
      | .opaqueInfo d => cs := cs ++ d.value.getUsedConstants
      | .inductInfo d => cs := cs ++ d.ctors.toArray ++ d.all.toArray
      | .ctorInfo d => cs := cs.push d.induct
      | .recInfo d =>
          cs := cs ++ d.all.toArray
          for r in d.rules do
            cs := (cs.push r.ctor) ++ r.rhs.getUsedConstants
      | .quotInfo _ => pure ()
      for c in cs do
        unless seen.contains c do stack := stack.push c
  return axs.qsort (fun a b => a.toString < b.toString)

open Lean Elab Command in
#eval show CommandElabM Unit from do
  let env ← getEnv
  let names : List Name := [
    -- controls: MUST contain sorryAx
    ``PhysProof.S920.HLExistsPure.wallExists_live,
    ``PhysProof.S920.HLExistsPure.library_sorry_pair_proves_False,
    ``PhysProof.horizontalLift_exists_unconditional,
    -- claims
    ``PhysProof.S920.HLExists.body_iff,
    ``PhysProof.S920.HLExists.wall_of_zeroReading,
    ``PhysProof.S920.HLExists.zeroReading_of_wall,
    ``PhysProof.S920.HLExists.wall_iff_zeroReading,
    ``PhysProof.S920.HLExists.zeroReading_iff_choose_eq_zero,
    ``PhysProof.S920.HLExists.Vind_spec,
    ``PhysProof.S920.HLExists.bodyV_zero,
    ``PhysProof.S920.HLExists.bodyV_ind_fails,
    ``PhysProof.S920.HLExists.wallUnique_of_constReading,
    ``PhysProof.S920.HLExists.walls_jointly_refuted,
    ``PhysProof.S920.HLExistsPure.zeroReading_of_wall_of_form,
    ``PhysProof.S920.HLExistsPure.walls_jointly_refuted_of_forms,
    ``PhysProof.S920.HLExistsPure.forms_exist,
    ``PhysProof.S920.Skeptic2.zeroReading_ulift_of_wall,
    ``PhysProof.S920.Skeptic2.wall_false_of_choose_eq_Vind,
    ``PhysProof.S920.Skeptic2.Vind_is_spec_witness_ne_zero,
    ``PhysProof.horizontalLift_deriv_existence,
    ``PhysProof.horizontalLift_deriv_uniqueness]
  for n in names do
    let unc := uncachedAxioms env n
    let cached ← liftCoreM <| Lean.collectAxioms n
    let cachedS := cached.qsort (fun a b => a.toString < b.toString)
    let agree := unc == cachedS
    logInfo m!"{n}\n  uncached: {unc}\n  cached:   {cachedS}\n  agree: {agree}"

/-! ### (C) Environment-wide name search for the cited smooth companion -/

open Lean Elab Command in
#eval show CommandElabM Unit from do
  let env ← getEnv
  let hits := env.constants.fold (fun (acc : Array Name) n _ =>
    if (n.toString.splitOn "exists_smooth").length > 1 then acc.push n else acc) #[]
  logInfo m!"constants whose name contains 'exists_smooth': {hits}"

#print axioms zeroReading_ulift_of_wall
#print axioms not_zeroReading_of_choose_eq_Vind
#print axioms ujump_nonconst
#print axioms wall_false_of_choose_eq_Vind
#print axioms Vind_is_spec_witness_ne_zero

end PhysProof.S920.Skeptic2
