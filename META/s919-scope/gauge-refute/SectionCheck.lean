import PhysProof.Geometry.FiberBundle.GaugeTransformation
set_option autoImplicit false
open private gaugeElement_inv_continuous_axiom from PhysProof.Geometry.FiberBundle.GaugeTransformation
namespace PhysProof

/-!
### `gaugeElement_inv_continuous_axiom` is false as stated (session 919)

`PrincipalBundle` asks for a continuous projection, a continuous action, freeness
and transitivity on fibres. It does not ask for the division map — the `g` with
`g • p = q` for `p, q` in one fibre — to depend continuously on `(p, q)`, and it has
no local triviality. Without that, a continuous gauge transformation can have a
discontinuous gauge element and a discontinuous inverse, and the axiom above,
which quantifies over every such bundle, derives `False`.

The counter-model is a bundle over a point.
* Structure group `CexG = Perm ℚ` with the discrete topology.
* Total space `CexP = Perm ℚ`, acted on by left multiplication. A set is open iff
  it is closed under right multiplication by the integer translations `x ↦ x + n`.
  Left translations preserve that, so the action is continuous.
* `σ x = 2 x`. Conjugating an integer translation by `σ` gives an integer
  translation (`x + n ↦ x + 2n`); conjugating by `σ⁻¹` does not (`x + 1 ↦ x + 1/2`).
* `cexGauge p = p σ⁻¹` is a gauge transformation (continuous by the first
  conjugation fact). Its gauge element at `p` is `p σ⁻¹ p⁻¹`, so the map the
  axiom calls continuous is `p ↦ p σ`, and that map is not continuous: the open set
  of integer translations pulls back to a set containing `σ⁻¹` but not `σ⁻¹ τ`.

`gaugeElement_inv_continuous_hypothesis_yields_false` takes the axiom's statement
as a hypothesis (at `Type`), so it stays checkable if the axiom is deleted;
`gaugeElement_inv_continuous_axiom_yields_false` is the live form. Textbook
statements of the axiom's content assume a locally trivial bundle (Kobayashi–Nomizu
I §I.5; Husemoller, *Fibre Bundles*, Ch. 4 §2), where the division map is continuous.
-/

namespace GaugeInvRefutation

/-- Counter-model structure group: permutations of `ℚ`, discrete topology. -/
def CexG : Type := Equiv.Perm ℚ
instance : Group CexG := inferInstanceAs (Group (Equiv.Perm ℚ))
instance : TopologicalSpace CexG := ⊥
instance : DiscreteTopology CexG := ⟨rfl⟩

/-- Counter-model total space: a second copy of `Perm ℚ`. -/
def CexP : Type := Equiv.Perm ℚ

/-- The integer translations `x ↦ x + n`. -/
def intTranslations : Set (Equiv.Perm ℚ) := {h | ∃ n : ℤ, ∀ x, h x = x + n}

/-- Right multiplication of a point of `CexP` by a permutation. -/
def rmul (p : CexP) (h : Equiv.Perm ℚ) : CexP := (show Equiv.Perm ℚ from p) * h

instance : MulAction CexG CexP where
  smul g p := (show Equiv.Perm ℚ from g) * (show Equiv.Perm ℚ from p)
  one_smul p := one_mul (show Equiv.Perm ℚ from p)
  mul_smul g h p := mul_assoc (show Equiv.Perm ℚ from g) h p

/-- A set is open iff it is closed under right multiplication by `intTranslations`. -/
instance : TopologicalSpace CexP where
  IsOpen U := ∀ x ∈ U, ∀ h ∈ intTranslations, rmul x h ∈ U
  isOpen_univ := fun _ _ _ _ => Set.mem_univ _
  isOpen_inter := fun _ _ hU hV x hx h hh => ⟨hU x hx.1 h hh, hV x hx.2 h hh⟩
  isOpen_sUnion := fun S hS x hx h hh => by
    obtain ⟨U, hUS, hxU⟩ := hx
    exact ⟨U, hUS, hS U hUS x hxU h hh⟩

theorem isOpen_cexP {U : Set CexP} :
    IsOpen U ↔ ∀ x ∈ U, ∀ h ∈ intTranslations, rmul x h ∈ U := Iff.rfl

/-- Doubling, as a permutation of `ℚ`. -/
def doubling : Equiv.Perm ℚ where
  toFun x := 2 * x
  invFun x := x / 2
  left_inv x := by simp
  right_inv x := by simp only; ring

/-- The unit translation. -/
def unitShift : Equiv.Perm ℚ := Equiv.addRight 1

theorem doubling_apply (x : ℚ) : doubling x = 2 * x := rfl
theorem doubling_inv_apply (x : ℚ) : doubling⁻¹ x = x / 2 := rfl
theorem unitShift_apply (x : ℚ) : unitShift x = x + 1 := rfl

theorem unitShift_mem : unitShift ∈ intTranslations := ⟨1, fun x => by simp [unitShift_apply]⟩
theorem one_mem_intTranslations : (1 : Equiv.Perm ℚ) ∈ intTranslations :=
  ⟨0, fun x => by simp⟩

/-- Conjugation by `doubling` keeps integer translations: `x + n ↦ x + 2n`. -/
theorem doubling_conj_mem {h : Equiv.Perm ℚ} (hh : h ∈ intTranslations) :
    doubling * h * doubling⁻¹ ∈ intTranslations := by
  obtain ⟨n, hn⟩ := hh
  refine ⟨2 * n, fun x => ?_⟩
  simp only [Equiv.Perm.mul_apply, doubling_inv_apply, hn, doubling_apply]
  push_cast; ring

/-- Conjugation by `doubling⁻¹` does not: `doubling⁻¹ * unitShift * doubling` is `x ↦ x + 1/2`. -/
theorem doubling_inv_conj_not_mem : doubling⁻¹ * unitShift * doubling ∉ intTranslations := by
  rintro ⟨n, hn⟩
  have h0 := hn 0
  simp only [Equiv.Perm.mul_apply, doubling_apply, unitShift_apply, doubling_inv_apply] at h0
  norm_num at h0
  have h2 : ((2 * n : ℤ) : ℚ) = 1 := by push_cast; linarith
  have : 2 * n = 1 := by exact_mod_cast h2
  omega

/-- The counter-model bundle, over a point. -/
noncomputable def cexBundle : PrincipalBundle CexG CexP Unit where
  proj := fun _ => ()
  proj_continuous := continuous_const
  proj_surjective := fun _ => ⟨(1 : Equiv.Perm ℚ), rfl⟩
  action_continuous := by
    refine continuous_prod_of_discrete_left.mpr fun g => ?_
    refine continuous_def.mpr fun U hU => ?_
    rw [isOpen_cexP] at hU ⊢
    intro x hx h hh
    have := hU _ hx h hh
    simp only [Set.mem_preimage] at hx ⊢
    change (show Equiv.Perm ℚ from g) * ((show Equiv.Perm ℚ from x) * h) ∈ U
    change (show Equiv.Perm ℚ from g) * (show Equiv.Perm ℚ from x) * h ∈ U at this
    rwa [mul_assoc] at this
  action_preserves_fiber := fun _ _ => rfl
  action_free := fun p g hg => by
    change (show Equiv.Perm ℚ from g) * (show Equiv.Perm ℚ from p) = p at hg
    exact mul_eq_right.mp hg
  action_transitive := fun p q _ =>
    ⟨(show Equiv.Perm ℚ from q) * (show Equiv.Perm ℚ from p)⁻¹, by
      change (show Equiv.Perm ℚ from q) * (show Equiv.Perm ℚ from p)⁻¹ *
        (show Equiv.Perm ℚ from p) = q
      group⟩

/-- `p ↦ p σ⁻¹`: a continuous, fibre-preserving, equivariant automorphism. -/
noncomputable def cexGauge : GaugeTransformation cexBundle where
  toFun p := rmul p doubling⁻¹
  continuous_toFun := by
    refine continuous_def.mpr fun U hU => ?_
    rw [isOpen_cexP] at hU ⊢
    intro x hx h hh
    simp only [Set.mem_preimage] at hx ⊢
    have := hU _ hx _ (doubling_conj_mem hh)
    change (show Equiv.Perm ℚ from x) * doubling⁻¹ * (doubling * h * doubling⁻¹) ∈ U at this
    change (show Equiv.Perm ℚ from x) * h * doubling⁻¹ ∈ U
    convert this using 1
    group
  covers_id := fun _ => rfl
  equivariant := fun p g => by
    change (show Equiv.Perm ℚ from g) * (show Equiv.Perm ℚ from p) * doubling⁻¹ =
      (show Equiv.Perm ℚ from g) * ((show Equiv.Perm ℚ from p) * doubling⁻¹)
    exact mul_assoc _ _ _

/-- The gauge element of `cexGauge` at `p` is `p σ⁻¹ p⁻¹`. -/
theorem cexGauge_gaugeElement (p : CexP) :
    cexGauge.gaugeElement p =
      (show Equiv.Perm ℚ from p) * doubling⁻¹ * (show Equiv.Perm ℚ from p)⁻¹ := by
  symm
  apply GaugeTransformation.gaugeElement_unique
  change (show Equiv.Perm ℚ from p) * doubling⁻¹ * (show Equiv.Perm ℚ from p)⁻¹ *
    (show Equiv.Perm ℚ from p) = (show Equiv.Perm ℚ from p) * doubling⁻¹
  group

/-- The map the axiom calls continuous is `p ↦ p σ` on the counter-model. -/
theorem cexGauge_inv_map :
    (fun p : CexP => (cexGauge.gaugeElement p)⁻¹ • p) = fun p => rmul p doubling := by
  funext p
  rw [cexGauge_gaugeElement]
  change ((show Equiv.Perm ℚ from p) * doubling⁻¹ * (show Equiv.Perm ℚ from p)⁻¹)⁻¹ *
    (show Equiv.Perm ℚ from p) = (show Equiv.Perm ℚ from p) * doubling
  group

/-- `p ↦ p σ` is not continuous on the counter-model. -/
theorem rmul_doubling_not_continuous : ¬ Continuous (fun p : CexP => rmul p doubling) := by
  intro hc
  have hopen : IsOpen (show Set CexP from intTranslations) := by
    rw [isOpen_cexP]
    rintro x ⟨m, hm⟩ h ⟨n, hn⟩
    refine ⟨m + n, fun y => ?_⟩
    change (show Equiv.Perm ℚ from x) (h y) = y + ((m + n : ℤ) : ℚ)
    rw [hn, hm]; push_cast; ring
  have hpre := hc.isOpen_preimage _ hopen
  rw [isOpen_cexP] at hpre
  have hmem : (show CexP from (doubling⁻¹ : Equiv.Perm ℚ)) ∈
      (fun p : CexP => rmul p doubling) ⁻¹' (show Set CexP from intTranslations) := by
    simp only [Set.mem_preimage]
    change doubling⁻¹ * doubling ∈ intTranslations
    rw [inv_mul_cancel]; exact one_mem_intTranslations
  have := hpre _ hmem unitShift unitShift_mem
  simp only [Set.mem_preimage] at this
  exact doubling_inv_conj_not_mem this

end GaugeInvRefutation

/-- **The statement of `gaugeElement_inv_continuous_axiom` is false** (session 919).
    Taken as a hypothesis at `Type`, it derives `False` on the counter-model of
    `GaugeInvRefutation`. Pure kernel, and independent of the axiom, so it remains
    valid if the axiom is deleted. -/
theorem gaugeElement_inv_continuous_hypothesis_yields_false
    (h : ∀ (G : Type) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
      (P M : Type) [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
      (PB : PrincipalBundle G P M) (f : GaugeTransformation PB),
      Continuous (fun p : P => (f.gaugeElement p)⁻¹ • p)) : False := by
  have hc := h GaugeInvRefutation.CexG GaugeInvRefutation.CexP Unit
    GaugeInvRefutation.cexBundle GaugeInvRefutation.cexGauge
  rw [GaugeInvRefutation.cexGauge_inv_map] at hc
  exact GaugeInvRefutation.rmul_doubling_not_continuous hc

/-- **`gaugeElement_inv_continuous_axiom` derives `False`** (session 919): the
    live form. Its closure is the kernel three plus that axiom. -/
theorem gaugeElement_inv_continuous_axiom_yields_false : False :=
  gaugeElement_inv_continuous_hypothesis_yields_false
    (fun _ _ _ _ _ _ _ _ _ _ f => gaugeElement_inv_continuous_axiom f)

end PhysProof
#print axioms PhysProof.gaugeElement_inv_continuous_hypothesis_yields_false
#print axioms PhysProof.gaugeElement_inv_continuous_axiom_yields_false
#print axioms PhysProof.GaugeInvRefutation.cexGauge
