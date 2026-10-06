import PhysProof.Geometry.FiberBundle.LocalTriviality
import PhysProof.Geometry.FiberBundle.GaugeTransformation

/-!
# s919 axiom sweep, group gauge-positive: the TRUE form of the refuted axiom

`gaugeElement_inv_continuous_axiom` (GaugeTransformation.lean) asserts, for EVERY
`PrincipalBundle`, that `p ↦ (f.gaugeElement p)⁻¹ • p` is continuous. That is false
(META/s919-scope/gauge-refute/GaugeInvRefute.lean). The missing hypothesis is local
triviality, or more weakly continuity of the division map. This file proves:

1. `gaugeElement_eq_chart`: on a chart, `gaugeElement p = c(f p) * c(p)⁻¹`.
2. `gaugeElement_continuous`: for a `LocallyTrivialPrincipalBundle` (the tree's local
   triviality notion, LocalTriviality.lean:504) every gauge transformation has a
   continuous gauge element.
3. `inv_continuous`: hence the axiom's exact conclusion holds for such bundles.
4. `invLT` + `groupLT`: the inverse gauge transformation and a `Group` structure on
   `GaugeTransformation LTB.toPrincipalBundle`, with no project axiom.
5. `HasContinuousDivision`, `hasContinuousDivision_of_locallyTrivial`,
   `gaugeElement_continuous_of_division`: the weaker hypothesis (division map
   continuous on the fibre product) already suffices, and local triviality gives it.
6. `Trivialization.hasContinuousDivision` and `gaugeElement_continuous_of_trivialization`:
   a global trivialization already makes the division map continuous (globally on
   `P × P`, via `(t q).2 * ((t p).2)⁻¹`), so the axiom's conclusion holds for it.
-/

set_option autoImplicit false

open PhysProof

open private gaugeElement_inv_continuous_axiom from PhysProof.Geometry.FiberBundle.GaugeTransformation

namespace GaugePositive

variable {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
variable {P : Type*} [TopologicalSpace P] [MulAction G P]
variable {M : Type*} [TopologicalSpace M]

/-! ### 0. Algebra of the gauge element (no topology) -/

/-- Conjugation law of the gauge element, proved without the axiom. -/
theorem gaugeElement_smul {PB : PrincipalBundle G P M} (f : GaugeTransformation PB)
    (g : G) (p : P) : f.gaugeElement (g • p) = g * f.gaugeElement p * g⁻¹ := by
  symm
  apply f.gaugeElement_unique
  rw [mul_smul, mul_smul, inv_smul_smul, f.gaugeElement_spec, f.equivariant]

/-! ### 1. Chart formula -/

/-- On a chart `e` over `U`, `gaugeElement p = c(f p) * c(p)⁻¹`. -/
theorem gaugeElement_eq_chart {PB : PrincipalBundle G P M} {U : Set M}
    (e : PB.LocalTrivialization U) (f : GaugeTransformation PB) {p : P}
    (hp : PB.proj p ∈ U) :
    f.gaugeElement p = e.coord (f.toFun p) * (e.coord p)⁻¹ := by
  have h := e.coord_smul (f.gaugeElement p) hp
  rw [f.gaugeElement_spec p] at h
  rw [h, mul_inv_cancel_right]

/-- The gauge element is continuous on the source of every chart. -/
theorem continuousOn_gaugeElement {PB : PrincipalBundle G P M} {U : Set M}
    (e : PB.LocalTrivialization U) (f : GaugeTransformation PB) :
    ContinuousOn f.gaugeElement (PB.proj ⁻¹' U) := by
  have hmaps : Set.MapsTo f.toFun (PB.proj ⁻¹' U) (PB.proj ⁻¹' U) := by
    intro p hp
    simp only [Set.mem_preimage, f.covers_id]
    exact hp
  have h1 : ContinuousOn (fun p => e.coord (f.toFun p)) (PB.proj ⁻¹' U) :=
    e.continuousOn_coord.comp f.continuous_toFun.continuousOn hmaps
  have h2 : ContinuousOn (fun p => (e.coord p)⁻¹) (PB.proj ⁻¹' U) :=
    e.continuousOn_coord.inv
  refine (h1.mul h2).congr ?_
  intro p hp
  exact gaugeElement_eq_chart e f hp

/-! ### 2-3. Local triviality ⇒ continuous gauge element ⇒ the axiom's conclusion -/

/-- **Positive theorem.** For a locally trivial principal bundle, the gauge element of
    every gauge transformation is continuous. -/
theorem gaugeElement_continuous {ι : Type*} (LTB : LocallyTrivialPrincipalBundle G P M ι)
    (f : GaugeTransformation LTB.toPrincipalBundle) : Continuous f.gaugeElement := by
  rw [continuous_iff_continuousAt]
  intro p
  obtain ⟨i, hi⟩ := LTB.exists_mem_baseSet (LTB.proj p)
  have hopen : IsOpen (LTB.proj ⁻¹' LTB.baseSet i) :=
    (LTB.open_baseSet i).preimage LTB.proj_continuous
  exact (continuousOn_gaugeElement (LTB.triv i) f).continuousAt (hopen.mem_nhds hi)

/-- **The refuted axiom's exact conclusion, proved under local triviality.** -/
theorem inv_continuous {ι : Type*} (LTB : LocallyTrivialPrincipalBundle G P M ι)
    (f : GaugeTransformation LTB.toPrincipalBundle) :
    Continuous (fun p : P => (f.gaugeElement p)⁻¹ • p) :=
  LTB.action_continuous.comp ((gaugeElement_continuous LTB f).inv.prodMk continuous_id)

/-! ### 4. The inverse and the group, axiom-free, for locally trivial bundles -/

/-- The inverse gauge transformation of a locally trivial bundle (same `toFun` as
    `GaugeTransformation.inv'`, continuity proved, not assumed). -/
noncomputable def invLT {ι : Type*} (LTB : LocallyTrivialPrincipalBundle G P M ι)
    (f : GaugeTransformation LTB.toPrincipalBundle) :
    GaugeTransformation LTB.toPrincipalBundle where
  toFun := fun p => (f.gaugeElement p)⁻¹ • p
  continuous_toFun := inv_continuous LTB f
  covers_id := fun p => LTB.action_preserves_fiber p _
  equivariant := by
    intro p g
    rw [gaugeElement_smul f g p, ← mul_smul, ← mul_smul]
    congr 1
    group

/-- `invLT` has exactly the `toFun` of the axiom-carrying `inv'`. -/
theorem invLT_toFun_eq_inv' {ι : Type*} (LTB : LocallyTrivialPrincipalBundle G P M ι)
    (f : GaugeTransformation LTB.toPrincipalBundle) :
    (invLT LTB f).toFun = (GaugeTransformation.inv' f).toFun := rfl

theorem invLT_comp {ι : Type*} (LTB : LocallyTrivialPrincipalBundle G P M ι)
    (f : GaugeTransformation LTB.toPrincipalBundle) :
    (invLT LTB f).toFun ∘ f.toFun = id := by
  funext p
  change (f.gaugeElement (f.toFun p))⁻¹ • (f.toFun p) = p
  rw [← f.gaugeElement_spec p]
  have hge : f.gaugeElement (f.gaugeElement p • p) = f.gaugeElement p := by
    rw [gaugeElement_smul]; group
  rw [hge, ← mul_smul, inv_mul_cancel, one_smul]

theorem comp_invLT {ι : Type*} (LTB : LocallyTrivialPrincipalBundle G P M ι)
    (f : GaugeTransformation LTB.toPrincipalBundle) :
    f.toFun ∘ (invLT LTB f).toFun = id := by
  funext p
  change f.toFun ((f.gaugeElement p)⁻¹ • p) = p
  rw [f.equivariant p (f.gaugeElement p)⁻¹, ← f.gaugeElement_spec p, ← mul_smul,
    inv_mul_cancel, one_smul]

/-- Type synonym, so that the tree's global (axiom-carrying) `Group
    (GaugeTransformation PB)` instance cannot be picked up by instance resolution. -/
def GaugeLT {ι : Type*} (LTB : LocallyTrivialPrincipalBundle G P M ι) : Type _ :=
  GaugeTransformation LTB.toPrincipalBundle

/-- The gauge group of a locally trivial bundle, with no project axiom: same `one`
    and `mul` as the tree's instance, inverse `invLT`. -/
@[reducible] noncomputable def groupLT {ι : Type*} (LTB : LocallyTrivialPrincipalBundle G P M ι) :
    Group (GaugeLT LTB) where
  one := (GaugeTransformation.one' : GaugeTransformation LTB.toPrincipalBundle)
  mul f₁ f₂ := GaugeTransformation.comp' (PB := LTB.toPrincipalBundle) f₁ f₂
  inv := invLT LTB
  mul_assoc := fun f₁ f₂ f₃ => GaugeTransformation.ext' (PB := LTB.toPrincipalBundle) _ _ rfl
  one_mul := fun f => GaugeTransformation.ext' (PB := LTB.toPrincipalBundle) _ _ rfl
  mul_one := fun f => GaugeTransformation.ext' (PB := LTB.toPrincipalBundle) _ _ rfl
  inv_mul_cancel := fun f =>
    GaugeTransformation.ext' (PB := LTB.toPrincipalBundle) _ _ (invLT_comp LTB f)

/-! ### 5. The weaker hypothesis: continuity of the division map -/

/-- The division map `(p, q) ↦ g` with `g • p = q` exists and is continuous on the
    fibre product `{(p, q) | π p = π q}`. -/
def HasContinuousDivision (PB : PrincipalBundle G P M) : Prop :=
  ∃ δ : P × P → G, ContinuousOn δ {pq | PB.proj pq.1 = PB.proj pq.2} ∧
    ∀ p q : P, PB.proj p = PB.proj q → δ (p, q) • p = q

/-- Division continuity alone gives a continuous gauge element (any `PrincipalBundle`). -/
theorem gaugeElement_continuous_of_division {PB : PrincipalBundle G P M}
    (hδ : HasContinuousDivision PB) (f : GaugeTransformation PB) :
    Continuous f.gaugeElement := by
  obtain ⟨δ, hcont, hspec⟩ := hδ
  have hpair : Continuous (fun p : P => (p, f.toFun p)) :=
    continuous_id.prodMk f.continuous_toFun
  have hmaps : ∀ p, (p, f.toFun p) ∈ {pq : P × P | PB.proj pq.1 = PB.proj pq.2} :=
    fun p => (f.covers_id p).symm
  have hc : Continuous (fun p : P => δ (p, f.toFun p)) :=
    hcont.comp_continuous hpair hmaps
  refine hc.congr ?_
  intro p
  exact f.gaugeElement_unique p _ (hspec p (f.toFun p) (f.covers_id p).symm)

/-- ... and hence the refuted axiom's exact conclusion. -/
theorem inv_continuous_of_division {PB : PrincipalBundle G P M}
    (hδ : HasContinuousDivision PB) (f : GaugeTransformation PB) :
    Continuous (fun p : P => (f.gaugeElement p)⁻¹ • p) :=
  PB.action_continuous.comp
    ((gaugeElement_continuous_of_division hδ f).inv.prodMk continuous_id)

/-- Local triviality implies division continuity. -/
theorem hasContinuousDivision_of_locallyTrivial {ι : Type*}
    (LTB : LocallyTrivialPrincipalBundle G P M ι) :
    HasContinuousDivision LTB.toPrincipalBundle := by
  classical
  let F : Set (P × P) := {pq | LTB.proj pq.1 = LTB.proj pq.2}
  let δ : P × P → G := fun pq =>
    if h : LTB.proj pq.1 = LTB.proj pq.2 then
      (LTB.toPrincipalBundle.fiber_is_torsor pq.1 pq.2 h).choose
    else 1
  have hδspec : ∀ p q : P, LTB.proj p = LTB.proj q → δ (p, q) • p = q := by
    intro p q h
    simp only [δ, dif_pos h]
    exact (LTB.toPrincipalBundle.fiber_is_torsor p q h).choose_spec.1
  refine ⟨δ, ?_, hδspec⟩
  intro pq hpq
  obtain ⟨i, hi⟩ := LTB.exists_mem_baseSet (LTB.proj pq.1)
  let e := LTB.triv i
  let W : Set (P × P) := (LTB.proj ⁻¹' LTB.baseSet i) ×ˢ (LTB.proj ⁻¹' LTB.baseSet i)
  have hWopen : IsOpen W :=
    ((LTB.open_baseSet i).preimage LTB.proj_continuous).prod
      ((LTB.open_baseSet i).preimage LTB.proj_continuous)
  have hpq' : LTB.proj pq.1 = LTB.proj pq.2 := hpq
  have hpqW : pq ∈ W := ⟨hi, show LTB.proj pq.2 ∈ LTB.baseSet i by rw [← hpq']; exact hi⟩
  -- On `W ∩ F`, δ agrees with the chart formula `c(q) * c(p)⁻¹`.
  have heq : Set.EqOn δ (fun pq : P × P => e.coord pq.2 * (e.coord pq.1)⁻¹) (W ∩ F) := by
    rintro ⟨p, q⟩ ⟨⟨hp, hq⟩, hF⟩
    have hs := hδspec p q hF
    have hc := e.coord_smul (δ (p, q)) hp
    rw [hs] at hc
    change δ (p, q) = e.coord q * (e.coord p)⁻¹
    rw [hc, mul_inv_cancel_right]
  have hform : ContinuousOn (fun pq : P × P => e.coord pq.2 * (e.coord pq.1)⁻¹) W := by
    have h2 : ContinuousOn (fun pq : P × P => e.coord pq.2) W :=
      e.continuousOn_coord.comp continuous_snd.continuousOn (fun x hx => hx.2)
    have h1 : ContinuousOn (fun pq : P × P => (e.coord pq.1)⁻¹) W :=
      (e.continuousOn_coord.comp continuous_fst.continuousOn (fun x hx => hx.1)).inv
    exact h2.mul h1
  have hon : ContinuousOn δ (W ∩ F) := (hform.mono Set.inter_subset_left).congr heq
  -- `W ∩ F` is a neighbourhood of `pq` within `F`.
  have hnhds : W ∩ F ∈ nhdsWithin pq F :=
    Filter.inter_mem (mem_nhdsWithin_of_mem_nhds (hWopen.mem_nhds hpqW)) self_mem_nhdsWithin
  exact (hon pq ⟨hpqW, hpq⟩).mono_of_mem_nhdsWithin hnhds

/-- Sanity: the route through division continuity reproduces `gaugeElement_continuous`. -/
example {ι : Type*} (LTB : LocallyTrivialPrincipalBundle G P M ι)
    (f : GaugeTransformation LTB.toPrincipalBundle) : Continuous f.gaugeElement :=
  gaugeElement_continuous_of_division (hasContinuousDivision_of_locallyTrivial LTB) f

/-! ### 6. A global trivialization already gives division continuity -/

/-- A global trivialization makes the division map continuous on all of `P × P`:
    `δ(p, q) = (t q).2 * ((t p).2)⁻¹`. -/
theorem Trivialization.hasContinuousDivision {PB : PrincipalBundle G P M}
    (t : PB.Trivialization) : HasContinuousDivision PB := by
  refine ⟨fun pq => (t.toHomeomorph pq.2).2 * ((t.toHomeomorph pq.1).2)⁻¹, ?_, ?_⟩
  · exact ((continuous_snd.comp (t.toHomeomorph.continuous.comp continuous_snd)).mul
      (continuous_snd.comp (t.toHomeomorph.continuous.comp continuous_fst)).inv).continuousOn
  · intro p q hpq
    apply t.toHomeomorph.injective
    rw [t.equivariant]
    refine Prod.ext ?_ ?_
    · change PB.Trivialization at t
      simp only
      rw [t.proj_commutes, t.proj_commutes, hpq]
    · simp only [inv_mul_cancel_right]

/-- Hence the refuted axiom's conclusion holds for every bundle with a global
    trivialization (directly, not via `toLocallyTrivial`). -/
theorem inv_continuous_of_trivialization {PB : PrincipalBundle G P M}
    (t : PB.Trivialization) (f : GaugeTransformation PB) :
    Continuous (fun p : P => (f.gaugeElement p)⁻¹ • p) :=
  inv_continuous_of_division (Trivialization.hasContinuousDivision t) f

/-- And through the tree's own bridge `Trivialization.toLocallyTrivial`. -/
example {PB : PrincipalBundle G P M} (t : PB.Trivialization) (f : GaugeTransformation PB) :
    Continuous (fun p : P => (f.gaugeElement p)⁻¹ • p) :=
  inv_continuous t.toLocallyTrivial f

/-! ### The conclusion matches the axiom's conclusion verbatim

The axiom's statement (GaugeTransformation.lean, `private axiom
gaugeElement_inv_continuous_axiom`) is, with every binder:
  ∀ {G} [Group G] [TopologicalSpace G] [IsTopologicalGroup G] {P M} [TopologicalSpace P]
    [MulAction G P] [TopologicalSpace M] {PB : PrincipalBundle G P M}
    (f : GaugeTransformation PB), Continuous (fun p : P => (f.gaugeElement p)⁻¹ • p)
The repaired statement adds exactly one hypothesis. -/

/-- Repaired axiom statement, hypothesis = division continuity (strictly weaker than
    local triviality); proved. -/
theorem gaugeElement_inv_continuous_repaired
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M} (hδ : HasContinuousDivision PB)
    (f : GaugeTransformation PB) :
    Continuous (fun p : P => (f.gaugeElement p)⁻¹ • p) :=
  inv_continuous_of_division hδ f

/-- Exact-conclusion tie: the conclusion type is computed from the private axiom applied
    to the same `f`, so this is the axiom's own elaborated conclusion. -/
theorem axiom_conclusion_of_division
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M} (hδ : HasContinuousDivision PB)
    (f : GaugeTransformation PB) :
    type_of% (gaugeElement_inv_continuous_axiom f) :=
  gaugeElement_inv_continuous_repaired hδ f

theorem axiom_conclusion_of_locallyTrivial {ι : Type*}
    (LTB : LocallyTrivialPrincipalBundle G P M ι)
    (f : GaugeTransformation LTB.toPrincipalBundle) :
    type_of% (gaugeElement_inv_continuous_axiom f) :=
  inv_continuous LTB f

theorem axiom_conclusion_of_trivialization {PB : PrincipalBundle G P M}
    (t : PB.Trivialization) (f : GaugeTransformation PB) :
    type_of% (gaugeElement_inv_continuous_axiom f) :=
  inv_continuous_of_trivialization t f

end GaugePositive

#print axioms GaugePositive.axiom_conclusion_of_division
#print axioms GaugePositive.axiom_conclusion_of_locallyTrivial
#print axioms GaugePositive.axiom_conclusion_of_trivialization
#check @GaugePositive.axiom_conclusion_of_locallyTrivial

#print axioms GaugePositive.gaugeElement_smul
#print axioms GaugePositive.gaugeElement_continuous
#print axioms GaugePositive.inv_continuous
#print axioms GaugePositive.invLT
#print axioms GaugePositive.groupLT
#print axioms GaugePositive.gaugeElement_continuous_of_division
#print axioms GaugePositive.hasContinuousDivision_of_locallyTrivial
#print axioms GaugePositive.Trivialization.hasContinuousDivision
#print axioms GaugePositive.inv_continuous_of_trivialization
#print axioms GaugePositive.gaugeElement_inv_continuous_repaired
