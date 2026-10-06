import PhysProof.Geometry.FiberBundle.GaugeTransformation
set_option autoImplicit false

/-!
# s919 adversarial verification: `gaugeElement_inv_continuous_axiom`

Independent of the orchestrator's probe:
* (A) a verbatim, universe-polymorphic copy of the axiom statement, checked
  against the original in BOTH directions (`example`s), so the copy is the axiom;
* (B) the copy taken as a hypothesis derives `False` (pure kernel expected);
* (C) the axiom used DIRECTLY (not via `GaugeTransformation.inv'`) derives `False`;
* (D) `inv'.continuous_toFun` is definitionally the axiom applied to `f`;
* (E) every instance binder of the axiom is checked on the counter-model with
  `#synth` and an explicit `@`-application with all instances spelled out.

The counter-model is the in-tree one (`PhysProof.GaugeInvRefutation`, compiled in
the HEAD olean), reused here; its pieces are re-checked for closure.
-/

open PhysProof
open private gaugeElement_inv_continuous_axiom from PhysProof.Geometry.FiberBundle.GaugeTransformation

namespace GaugeInvVerify

open PhysProof.GaugeInvRefutation

universe u v w

/-- (A) The axiom's statement copied verbatim from GaugeTransformation.lean:227,
    with the `Type*` binders made explicit universe variables. -/
def AxiomStatement : Prop :=
  ∀ {G : Type u} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type v} {M : Type w} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M} (f : GaugeTransformation PB),
    Continuous (fun p : P => (f.gaugeElement p)⁻¹ • p)

/-- (A) original ⟹ copy. -/
example : AxiomStatement.{u, v, w} := fun {G} _ _ _ {P} {M} _ _ _ {PB} f =>
  gaugeElement_inv_continuous_axiom (G := G) (P := P) (M := M) (PB := PB) f

/-- (A) the copy's type is literally the axiom's type (defeq, checked by `rfl`
    on the `Prop`s at universe 0). -/
example :
    AxiomStatement.{0, 0, 0} =
      (∀ {G : Type} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
        {P : Type} {M : Type} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
        {PB : PrincipalBundle G P M} (f : GaugeTransformation PB),
        Continuous (fun p : P => (f.gaugeElement p)⁻¹ • p)) := rfl

/-- (A) each instance of the axiom at the counter-model has exactly the type
    `type_of% (gaugeElement_inv_continuous_axiom cexGauge)`. -/
example : type_of% (gaugeElement_inv_continuous_axiom cexGauge) =
    Continuous (fun p : CexP => (cexGauge.gaugeElement p)⁻¹ • p) := rfl

/-- (B) Hypothesis form, universe-polymorphic copy: derives `False`. -/
theorem axiomStatement_false (h : AxiomStatement.{0, 0, 0}) : False := by
  have hc := h (PB := cexBundle) cexGauge
  rw [cexGauge_inv_map] at hc
  exact rmul_doubling_not_continuous hc

/-- (C) Live form, the axiom applied DIRECTLY with every implicit and instance
    argument spelled out (no `inv'`, no instance search left implicit). -/
theorem axiom_direct_false : False := by
  have hc := @gaugeElement_inv_continuous_axiom
    CexG inferInstance inferInstance inferInstance
    CexP Unit inferInstance inferInstance inferInstance
    cexBundle cexGauge
  rw [cexGauge_inv_map] at hc
  exact rmul_doubling_not_continuous hc

/-- (D) `inv'`'s continuity field IS the axiom at `f` (definitional). -/
example : (GaugeTransformation.inv' cexGauge).continuous_toFun =
    gaugeElement_inv_continuous_axiom cexGauge := rfl

-- (E) Instance binders are inhabited on the counter-model.
#synth Group CexG
#synth TopologicalSpace CexG
#synth IsTopologicalGroup CexG
#synth DiscreteTopology CexG
#synth TopologicalSpace CexP
#synth MulAction CexG CexP
#synth TopologicalSpace Unit

/-- (E) the `IsTopologicalGroup` instance found is for the discrete topology
    declared on `CexG` (no second topology on the carrier). -/
example : (inferInstance : TopologicalSpace CexG) = ⊥ := rfl

/-- Sanity: the counter-model's gauge transformation is continuous (it is a
    `GaugeTransformation`, whose `continuous_toFun` field is proved, not assumed). -/
example : Continuous cexGauge.toFun := cexGauge.continuous_toFun

/-- Sanity: the topology on `CexP` is not discrete, not indiscrete (it is a genuine
    coset-type topology): `intTranslations` is open, while `{1}` is not. -/
theorem singleton_one_not_open : ¬ IsOpen ({(1 : Equiv.Perm ℚ)} : Set CexP) := by
  intro h
  rw [isOpen_cexP] at h
  have := h (show CexP from (1 : Equiv.Perm ℚ)) rfl unitShift unitShift_mem
  change (1 : Equiv.Perm ℚ) * unitShift = 1 at this
  rw [one_mul] at this
  have h0 := congrArg (fun e : Equiv.Perm ℚ => e 0) this
  simp [unitShift_apply] at h0

#print axioms axiomStatement_false
#print axioms axiom_direct_false
#print axioms singleton_one_not_open
#print axioms PhysProof.GaugeInvRefutation.cexBundle
#print axioms PhysProof.GaugeInvRefutation.cexGauge
#print axioms PhysProof.GaugeInvRefutation.cexGauge_inv_map
#print axioms PhysProof.GaugeInvRefutation.rmul_doubling_not_continuous
#print axioms PhysProof.gaugeElement_inv_continuous_hypothesis_yields_false
#print axioms PhysProof.gaugeElement_inv_continuous_axiom_yields_false
set_option pp.privateNames true in
#print axioms axiom_direct_false
set_option pp.privateNames true in
#check @gaugeElement_inv_continuous_axiom

end GaugeInvVerify
