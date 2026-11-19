import PhysProof.Geometry.FiberBundle.HorizontalLiftGap

set_option autoImplicit false

/-!
# Skeptic 1: independent re-derivation of the horizontalLift_unique verdict

Everything here is rebuilt from scratch, without the original probe's definitions (no `V0`,
`Vstar`, `jumpLift`, `canonicalConnection`, `unitBundle` or `idBundle`), so that a defect in
the original probe's constructions would show up as a disagreement.

* `LiveStmt` is transcribed by hand from Connection.lean:1599-1609 and checked `rfl`-equal to
  `type_of% @horizontalLift_unique` (so `type_of%` is not hiding a different statement).
* `HorizV` is a variant of `HorizontalPath` whose velocity is an explicit parameter `W`.
  `live_iff_atV` shows that the live statement is that variant at the chosen velocity.
* The zero velocity refutes it with a CONTINUOUS counterexample (`Multiplicative ℝ`, lift
  `t ↦ ofAdd t`), so the refutation does not rest on the discontinuous jump lift.
* A second, different nonzero witness `Wpos σ t := if σ t = σ 0 then 0 else 1` (not `Vstar`)
  makes it true.
* Pair: for EVERY witness that vanishes identically only on constant paths, existence is false.
-/

open PhysProof

namespace S920HLUSkeptic

universe u v w

/-- Hand transcription of the live statement. -/
def LiveStmt : Prop :=
  ∀ {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} {M : Type w} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M} (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M) (hp₁ hp₂ : HorizontalPath ω γ),
    hp₁.lift ⟨0, by norm_num⟩ = hp₂.lift ⟨0, by norm_num⟩ → ∀ t, hp₁.lift t = hp₂.lift t

/-- `type_of%` agrees with the hand transcription, definitionally. -/
theorem liveStmt_eq : (type_of% @horizontalLift_unique.{u, v, w}) = LiveStmt.{u, v, w} := rfl

/-- A velocity family (one assignment per topological space in universe `v`). -/
abbrev VF : Type (v + 1) :=
  ∀ (P : Type v) [TopologicalSpace P], (Set.Icc (0 : ℝ) 1 → P) → Set.Icc (0 : ℝ) 1 → ℕ → ℝ

/-- The clause `PathVelocityCoordsProperty` imposes. -/
def IsW (W : VF.{v}) : Prop :=
  ∀ (P : Type v) [TopologicalSpace P], PathVelocityCoordsProperty P ∧
    ∀ (p : P) (t : Set.Icc (0 : ℝ) 1), W P (fun _ => p) t = fun _ => 0

/-- `HorizontalPath` with the velocity an explicit parameter `W`. -/
structure HorizV (W : VF.{v})
    {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} {M : Type w} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M} (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M) where
  lift : Set.Icc (0 : ℝ) 1 → P
  covers : ∀ t, PB.proj (lift t) = γ t
  is_horizontal : ∀ t, ω.form.apply (lift t) ⟨lift t, W P lift t⟩ = LieAlgebraOf.zero G

/-- The live statement with velocity `W`. -/
def AtV (W : VF.{v}) : Prop :=
  ∀ {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} {M : Type w} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M} (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M) (h₁ h₂ : HorizV.{u, v, w} W ω γ),
    h₁.lift ⟨0, by norm_num⟩ = h₂.lift ⟨0, by norm_num⟩ → ∀ t, h₁.lift t = h₂.lift t

/-- The live velocity family. -/
noncomputable def Wlive : VF.{v} := fun P _ => @pathVelocity_coords P _

theorem Wlive_isW : IsW Wlive.{v} :=
  fun P _ => ⟨pathVelocity_coords_property P, fun p t => pathVelocity_const_coords p t⟩

/-- `HorizontalPath ω γ` and `HorizV Wlive ω γ` are the same data. -/
def toV {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} {M : Type w} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M} {ω : ConnectionForm G P M PB}
    {γ : Set.Icc (0 : ℝ) 1 → M} (h : HorizontalPath ω γ) : HorizV.{u, v, w} Wlive ω γ :=
  ⟨h.lift, h.covers, h.is_horizontal⟩

def ofV {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} {M : Type w} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M} {ω : ConnectionForm G P M PB}
    {γ : Set.Icc (0 : ℝ) 1 → M} (h : HorizV.{u, v, w} Wlive ω γ) : HorizontalPath ω γ :=
  ⟨h.lift, h.covers, h.is_horizontal⟩

/-- **The live statement is `AtV` at the chosen velocity.** -/
theorem live_iff_atV : (type_of% @horizontalLift_unique.{u, v, w}) ↔ AtV.{u, v, w} Wlive.{v} := by
  constructor
  · intro h G _ _ _ P M _ _ _ PB ω γ h₁ h₂ h0 t
    exact h ω γ (ofV h₁) (ofV h₂) h0 t
  · intro h G _ _ _ P M _ _ _ PB ω γ h₁ h₂ h0 t
    exact h ω γ (toV h₁) (toV h₂) h0 t

/-- Horizontality is vanishing of the coordinates, for every connection form. -/
theorem horiz_iff {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} {M : Type w} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M} (ω : ConnectionForm G P M PB) (q : P) (c : ℕ → ℝ) :
    ω.form.apply q ⟨q, c⟩ = LieAlgebraOf.zero G ↔ c = fun _ => 0 := by
  have hr : ω.form.apply q ⟨q, c⟩ = ⟨c⟩ := ω.reproduces_fundamental ⟨c⟩ q
  rw [hr]
  exact ⟨fun h => congrArg LieAlgebraOf.coords h, fun h => by rw [h]; rfl⟩

/-! ## The zero velocity: false, with a continuous counterexample -/

def Wzero : VF.{v} := fun _ _ _ _ _ => 0

theorem Wzero_isW : IsW Wzero.{v} :=
  fun P _ => ⟨⟨Wzero P, fun _ _ => rfl⟩, fun _ _ => rfl⟩

abbrev Rm : Type := Multiplicative ℝ

/-- My own bundle: `Multiplicative ℝ → Unit`, the group acting on itself. -/
def ptBundle : PrincipalBundle Rm Rm Unit where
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

/-- My own connection form on any bundle (identity on coordinates). -/
noncomputable def myConn {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} {M : Type w} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M) : ConnectionForm G P M PB where
  form := { apply := fun _ v => ⟨v.coords⟩, linear_in_coords := fun _ _ _ => rfl }
  reproduces_fundamental := fun _ _ => rfl
  equivariant := fun _ _ _ => rfl

/-- The continuous non-constant lift `t ↦ ofAdd t`. -/
def ramp : Set.Icc (0 : ℝ) 1 → Rm := fun t => Multiplicative.ofAdd (t : ℝ)

theorem ramp_continuous : Continuous ramp := continuous_ofAdd.comp continuous_subtype_val

def flat : Set.Icc (0 : ℝ) 1 → Rm := fun _ => 1

theorem flat_continuous : Continuous flat := continuous_const

theorem ramp_zero : ramp ⟨0, by norm_num⟩ = 1 := by
  show Multiplicative.ofAdd (0 : ℝ) = 1
  exact ofAdd_zero

theorem ramp_one_ne : ramp ⟨1, by norm_num⟩ ≠ flat ⟨1, by norm_num⟩ := by
  intro h
  have h2 : (1 : ℝ) = 0 := by simpa [ramp, flat] using congrArg Multiplicative.toAdd h
  norm_num at h2

def hRamp : HorizV.{0, 0, 0} Wzero (myConn ptBundle) (fun _ => ()) :=
  ⟨ramp, fun _ => rfl, fun _ => (horiz_iff _ _ _).2 rfl⟩

def hFlat : HorizV.{0, 0, 0} Wzero (myConn ptBundle) (fun _ => ()) :=
  ⟨flat, fun _ => rfl, fun _ => (horiz_iff _ _ _).2 rfl⟩

/-- **False at the zero velocity**, refuted by two CONTINUOUS horizontal lifts. -/
theorem atV_zero_false : ¬ AtV.{0, 0, 0} Wzero.{0} := fun h =>
  ramp_one_ne (h (myConn ptBundle) (fun _ => ()) hRamp hFlat ramp_zero ⟨1, by norm_num⟩)

/-! ## A second nonzero witness (different from `Vstar`): true -/

open Classical in
/-- `0` at `t` if `σ t = σ 0`, otherwise `1`. -/
noncomputable def Wpos : VF.{v} := fun _ _ σ t _ => if σ t = σ ⟨0, by norm_num⟩ then 0 else 1

theorem Wpos_isW : IsW Wpos.{v} := fun P _ =>
  ⟨⟨Wpos P, fun p t => by funext n; simp [Wpos]⟩, fun p t => by funext n; simp [Wpos]⟩

/-- `Wpos`-null paths are constant (equal to their start). -/
theorem Wpos_null_const (P : Type v) [TopologicalSpace P] (σ : Set.Icc (0 : ℝ) 1 → P)
    (hσ : ∀ t, Wpos P σ t = fun _ => 0) (t : Set.Icc (0 : ℝ) 1) :
    σ t = σ ⟨0, by norm_num⟩ := by
  by_contra hne
  have h1 := congrFun (hσ t) 0
  have h2 : Wpos P σ t 0 = 1 := by
    dsimp only [Wpos]
    exact if_neg hne
  rw [h2] at h1
  exact one_ne_zero h1

/-- **True at `Wpos`**, in every universe. -/
theorem atV_Wpos_true : AtV.{u, v, w} Wpos.{v} := by
  intro G _ _ _ P M _ _ _ PB ω γ h₁ h₂ h0 t
  exact (Wpos_null_const P h₁.lift (fun t => (horiz_iff ω _ _).1 (h₁.is_horizontal t)) t).trans
    (h0.trans (Wpos_null_const P h₂.lift
      (fun t => (horiz_iff ω _ _).1 (h₂.is_horizontal t)) t).symm)

/-- Non-vacuity at `Wpos`: its hypothesis class is inhabited (a constant horizontal lift). -/
def hFlatPos : HorizV.{0, 0, 0} Wpos (myConn ptBundle) (fun _ => ()) :=
  ⟨flat, fun _ => rfl, fun t => (horiz_iff _ _ _).2 ((Wpos_isW Rm).2 1 t)⟩

/-- Control: `ramp` is NOT horizontal at `Wpos`. -/
theorem ramp_not_horiz_Wpos :
    ¬ ∀ t, (myConn ptBundle).form.apply (ramp t) ⟨ramp t, Wpos Rm ramp t⟩ = LieAlgebraOf.zero Rm :=
  fun h => by
    have := Wpos_null_const Rm ramp (fun t => (horiz_iff _ _ _).1 (h t)) ⟨1, by norm_num⟩
    exact ramp_one_ne (this.trans ramp_zero)

/-! ## The constant-path clause decides nothing -/

theorem clause_does_not_prove : ¬ ∀ W : VF.{0}, IsW W → AtV.{0, 0, 0} W :=
  fun h => atV_zero_false (h Wzero Wzero_isW)

theorem clause_does_not_refute : ¬ ∀ W : VF.{0}, IsW W → ¬ AtV.{0, 0, 0} W :=
  fun h => h Wpos Wpos_isW atV_Wpos_true

/-! ## Pair: existence with an explicit velocity -/

def ExV (W : VF.{v}) : Prop :=
  ∀ {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} {M : Type w} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M} (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M) (p₀ : P), PB.proj p₀ = γ ⟨0, by norm_num⟩ →
    ∃ h : HorizV.{u, v, w} W ω γ, h.lift ⟨0, by norm_num⟩ = p₀

/-- Existence at the live velocity is the live sibling wall. -/
theorem live_exists_iff :
    (type_of% @horizontalLift_exists_unconditional.{u, v, w}) ↔ ExV.{u, v, w} Wlive.{v} := by
  constructor
  · intro h G _ _ _ P M _ _ _ PB ω γ p₀ hp₀
    obtain ⟨hp, hs⟩ := h ω γ p₀ hp₀
    exact ⟨toV hp, hs⟩
  · intro h G _ _ _ P M _ _ _ PB ω γ p₀ hp₀
    obtain ⟨hp, hs⟩ := h ω γ p₀ hp₀
    exact ⟨ofV hp, hs⟩

/-- The trivial group `Unit` acting trivially on `Rm`. -/
instance trivAct : MulAction Unit Rm where
  smul _ p := p
  one_smul _ := rfl
  mul_smul _ _ _ := rfl

/-- The identity bundle `Rm → Rm` with trivial structure group. -/
def idB : PrincipalBundle Unit Rm Rm where
  proj := id
  proj_continuous := continuous_id
  proj_surjective := Function.surjective_id
  action_continuous := continuous_snd
  action_preserves_fiber := fun _ _ => rfl
  action_free := fun _ g _ => Subsingleton.elim g 1
  action_transitive := fun _ _ h => ⟨(), h⟩
  division_continuous := ⟨fun _ => (), continuousOn_const, fun _ _ h => h⟩

/-- **Existence is false for EVERY velocity whose null paths are constant.** Base path `ramp`
    on the identity bundle: the only lift is `ramp`, which is not null. -/
theorem exV_false_of_nullConst (W : VF.{0})
    (hW : ∀ (σ : Set.Icc (0 : ℝ) 1 → Rm), (∀ t, W Rm σ t = fun _ => 0) →
      ∀ t, σ t = σ ⟨0, by norm_num⟩) :
    ¬ ExV.{0, 0, 0} W := by
  intro h
  obtain ⟨hp, -⟩ := h (myConn idB) ramp (ramp ⟨0, by norm_num⟩) rfl
  have hl : hp.lift = ramp := funext hp.covers
  have hz : ∀ t, W Rm ramp t = fun _ => 0 := by
    intro t; rw [← hl]; exact (horiz_iff _ _ _).1 (hp.is_horizontal t)
  exact ramp_one_ne ((hW ramp hz ⟨1, by norm_num⟩).trans ramp_zero)

/-- Existence is true at the zero velocity (pointwise fibre choice). -/
theorem exV_zero_true : ExV.{u, v, w} Wzero.{v} := by
  classical
  intro G _ _ _ P M _ _ _ PB ω γ p₀ hp₀
  refine ⟨⟨fun t => if (t : ℝ) = 0 then p₀ else (PB.proj_surjective (γ t)).choose,
    fun t => ?_, fun _ => (horiz_iff ω _ _).2 rfl⟩, by simp⟩
  by_cases ht : (t : ℝ) = 0
  · have : t = ⟨0, by norm_num⟩ := Subtype.ext ht
    simp only [ht, if_true]; rw [hp₀, this]
  · simp only [ht, if_false]; exact (PB.proj_surjective (γ t)).choose_spec

/-- Uniqueness at `W` (universes 0) makes `W`-null paths of `Rm` constant: compare with the
    constant path over the one-point base. -/
theorem nullConst_of_atV (W : VF.{0}) (hW : IsW W) (h : AtV.{0, 0, 0} W)
    (σ : Set.Icc (0 : ℝ) 1 → Rm) (hσ : ∀ t, W Rm σ t = fun _ => 0) (t : Set.Icc (0 : ℝ) 1) :
    σ t = σ ⟨0, by norm_num⟩ :=
  h (myConn ptBundle) (fun _ => ())
    ⟨σ, fun _ => rfl, fun t => (horiz_iff _ _ _).2 (hσ t)⟩
    ⟨fun _ => σ ⟨0, by norm_num⟩, fun _ => rfl,
      fun t => (horiz_iff _ _ _).2 ((hW Rm).2 _ t)⟩ rfl t

/-- **The pair is jointly unsatisfiable at every witness** (re-derived independently). -/
theorem pair_false (W : VF.{0}) (hW : IsW W) (hex : ExV.{0, 0, 0} W) (huq : AtV.{0, 0, 0} W) :
    False :=
  exV_false_of_nullConst W (nullConst_of_atV W hW huq) hex

theorem live_pair_false
    (hex : type_of% @horizontalLift_exists_unconditional.{0, 0, 0})
    (huq : type_of% @horizontalLift_unique.{0, 0, 0}) : False :=
  pair_false Wlive Wlive_isW (live_exists_iff.1 hex) (live_iff_atV.1 huq)

/-! ## The chosen witness does not reduce -/

example : True := by
  fail_if_success
    have : pathVelocity_coords (P := Rm) ramp = fun _ _ => (0 : ℝ) := rfl
  trivial

end S920HLUSkeptic

#print axioms PhysProof.horizontalLift_unique
#print axioms S920HLUSkeptic.liveStmt_eq
#print axioms S920HLUSkeptic.Wlive_isW
#print axioms S920HLUSkeptic.live_iff_atV
#print axioms S920HLUSkeptic.horiz_iff
#print axioms S920HLUSkeptic.Wzero_isW
#print axioms S920HLUSkeptic.ptBundle
#print axioms S920HLUSkeptic.myConn
#print axioms S920HLUSkeptic.ramp_continuous
#print axioms S920HLUSkeptic.ramp_one_ne
#print axioms S920HLUSkeptic.atV_zero_false
#print axioms S920HLUSkeptic.Wpos_isW
#print axioms S920HLUSkeptic.Wpos_null_const
#print axioms S920HLUSkeptic.atV_Wpos_true
#print axioms S920HLUSkeptic.hFlatPos
#print axioms S920HLUSkeptic.ramp_not_horiz_Wpos
#print axioms S920HLUSkeptic.clause_does_not_prove
#print axioms S920HLUSkeptic.clause_does_not_refute
#print axioms S920HLUSkeptic.live_exists_iff
#print axioms S920HLUSkeptic.idB
#print axioms S920HLUSkeptic.exV_false_of_nullConst
#print axioms S920HLUSkeptic.exV_zero_true
#print axioms S920HLUSkeptic.nullConst_of_atV
#print axioms S920HLUSkeptic.pair_false
#print axioms S920HLUSkeptic.live_pair_false
