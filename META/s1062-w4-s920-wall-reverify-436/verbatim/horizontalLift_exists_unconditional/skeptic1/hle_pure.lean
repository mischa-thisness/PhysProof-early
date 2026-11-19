import PhysProof.Geometry.FiberBundle.Connection
import PhysProof.Geometry.FiberBundle.BundleHorizontalLift
import PhysProof.Geometry.FiberBundle.HorizontalLiftGap

set_option autoImplicit false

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

#print axioms zeroReading_of_wall_of_form
#print axioms walls_jointly_refuted_of_forms
#print axioms forms_exist
#print axioms library_sorry_pair_proves_False

end PhysProof.S920.HLExistsPure
