import PhysProof.Geometry.FiberBundle.GaugeTransformation

set_option autoImplicit false

/-!
# Scratch (s919): repair option (C) — gauge transformations as homeomorphisms

Textbook definition (Husemoller, *Fibre Bundles*, Ch. 4; Kobayashi–Nomizu I §I.5):
an automorphism of a principal bundle is a `G`-equivariant HOMEOMORPHISM of the
total space covering the identity. `GaugeTransformation` (PrincipalBundle.lean:428)
asks only for a continuous map. This probe adds the inverse as data with its
continuity, shows the algebraic inverse is forced to be `p ↦ (gaugeElement p)⁻¹ • p`,
builds the group structure with no axiom, and shows the s919 counter-model's gauge
transformation is NOT an automorphism in this sense (so the refutation no longer
applies, as it should not).
-/

open PhysProof

namespace OptionC

variable {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
variable {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
variable {PB : PrincipalBundle G P M}

/-- A gauge automorphism: a gauge transformation with a continuous two-sided inverse. -/
structure GaugeAut (PB : PrincipalBundle G P M) extends GaugeTransformation PB where
  invFun : P → P
  left_inv : ∀ p, invFun (toFun p) = p
  right_inv : ∀ p, toFun (invFun p) = p
  continuous_invFun : Continuous invFun

/-- The inverse is forced: `invFun p = (gaugeElement p)⁻¹ • p`. -/
theorem GaugeAut.invFun_eq (f : GaugeAut PB) (p : P) :
    f.invFun p = (f.toGaugeTransformation.gaugeElement p)⁻¹ • p := by
  -- f (g⁻¹ • p) = g⁻¹ • f p = g⁻¹ • (g • p) = p, so g⁻¹ • p = invFun p by left_inv.
  have hspec := f.toGaugeTransformation.gaugeElement_spec p
  have h1 : f.toFun ((f.toGaugeTransformation.gaugeElement p)⁻¹ • p) =
      (f.toGaugeTransformation.gaugeElement p)⁻¹ • f.toFun p :=
    f.equivariant p _
  have h2 : f.toFun ((f.toGaugeTransformation.gaugeElement p)⁻¹ • p) = p := by
    rw [h1, ← hspec, smul_smul, inv_mul_cancel, one_smul]
  calc f.invFun p = f.invFun (f.toFun ((f.toGaugeTransformation.gaugeElement p)⁻¹ • p)) := by
        rw [h2]
    _ = (f.toGaugeTransformation.gaugeElement p)⁻¹ • p := f.left_inv _

/-- Inverse automorphism — no axiom. -/
def GaugeAut.inv (f : GaugeAut PB) : GaugeAut PB where
  toFun := f.invFun
  continuous_toFun := f.continuous_invFun
  covers_id := fun p => by
    have := f.covers_id (f.invFun p)
    rw [f.right_inv] at this
    exact this.symm
  equivariant := fun p g => by
    -- invFun (g • p) = g • invFun p: apply f to both sides.
    have hinj : Function.Injective f.toFun := fun a b hab => by
      rw [← f.left_inv a, ← f.left_inv b, hab]
    apply hinj
    rw [f.right_inv, f.equivariant, f.right_inv]
  invFun := f.toFun
  left_inv := f.right_inv
  right_inv := f.left_inv
  continuous_invFun := f.continuous_toFun

/-- Composition. -/
def GaugeAut.comp (f₁ f₂ : GaugeAut PB) : GaugeAut PB where
  toFun := f₁.toFun ∘ f₂.toFun
  continuous_toFun := f₁.continuous_toFun.comp f₂.continuous_toFun
  covers_id := fun p => by simp [Function.comp, f₁.covers_id, f₂.covers_id]
  equivariant := fun p g => by simp [Function.comp, f₁.equivariant, f₂.equivariant]
  invFun := f₂.invFun ∘ f₁.invFun
  left_inv := fun p => by simp [Function.comp, f₁.left_inv, f₂.left_inv]
  right_inv := fun p => by simp [Function.comp, f₁.right_inv, f₂.right_inv]
  continuous_invFun := f₂.continuous_invFun.comp f₁.continuous_invFun

/-- Identity. -/
def GaugeAut.id : GaugeAut PB where
  toFun := _root_.id
  continuous_toFun := continuous_id
  covers_id := fun _ => rfl
  equivariant := fun _ _ => rfl
  invFun := _root_.id
  left_inv := fun _ => rfl
  right_inv := fun _ => rfl
  continuous_invFun := continuous_id

theorem GaugeAut.ext' (f₁ f₂ : GaugeAut PB) (h : f₁.toFun = f₂.toFun) : f₁ = f₂ := by
  obtain ⟨⟨t₁, c₁, cov₁, eq₁⟩, i₁, l₁, r₁, ci₁⟩ := f₁
  obtain ⟨⟨t₂, c₂, cov₂, eq₂⟩, i₂, l₂, r₂, ci₂⟩ := f₂
  simp only at h
  subst h
  have hi : i₁ = i₂ := funext fun p => by
    have := congrArg i₁ (r₂ p)
    rw [l₁] at this
    exact this.symm
  subst hi
  rfl

/-- Gauge automorphisms form a group, with no axiom. -/
instance : Group (GaugeAut PB) where
  mul := GaugeAut.comp
  one := GaugeAut.id
  inv := GaugeAut.inv
  mul_assoc a b c := GaugeAut.ext' _ _ rfl
  one_mul a := GaugeAut.ext' _ _ rfl
  mul_one a := GaugeAut.ext' _ _ rfl
  inv_mul_cancel a := GaugeAut.ext' _ _ (funext a.left_inv)

/-- The s919 counter-model's gauge transformation has no continuous inverse, so it
    is not a `GaugeAut`: option (C) excludes exactly the defect the refutation used. -/
theorem cexGauge_not_aut :
    ¬ ∃ f : GaugeAut GaugeInvRefutation.cexBundle,
      f.toGaugeTransformation = GaugeInvRefutation.cexGauge := by
  rintro ⟨f, hf⟩
  have hc := f.continuous_invFun
  have hfun : f.invFun = fun p => GaugeInvRefutation.rmul p GaugeInvRefutation.doubling := by
    funext p
    rw [f.invFun_eq, hf]
    exact congrFun GaugeInvRefutation.cexGauge_inv_map p
  rw [hfun] at hc
  exact GaugeInvRefutation.rmul_doubling_not_continuous hc

#print axioms OptionC.instGroupGaugeAut
#print axioms OptionC.GaugeAut.invFun_eq
#print axioms OptionC.cexGauge_not_aut

end OptionC
