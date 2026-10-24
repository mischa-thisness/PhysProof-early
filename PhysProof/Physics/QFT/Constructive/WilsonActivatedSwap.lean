/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.Constructive.WilsonActivatedTwoCopy

/-!
# Block swaps of the actual two-copy union law

A fixed finite link block exchanges the two link configurations on that block
and leaves the union mark fixed. Product configuration Haar is preserved. The
union density is preserved when each active plaquette has all its actual tuple
links inside the block or all outside. Consequently the actual union law
restricted to this closure event is preserved.

This is a restricted-law symmetry. A concrete SU(2) cut-plaquette control shows
that dropping the closure condition can change an active fiber density. No
positive singleton Haar mass, observable covariance, or decay claim is made.
-/

set_option autoImplicit false

noncomputable section
namespace PhysProof.WilsonGibbs

open MeasureTheory WilsonConfiguration ActivatedPlaquette
open scoped BigOperators ENNReal

variable {N : ℕ} {E : Type*}

open Classical in
/-- Exchange the two link values exactly on the fixed block. -/
def swapBlock (B : Finset E) (W : ConfigSpace N E × ConfigSpace N E) :
    ConfigSpace N E × ConfigSpace N E :=
  ((fun e => if e ∈ B then W.2 e else W.1 e),
    (fun e => if e ∈ B then W.1 e else W.2 e))

/-- A block exchange is an involution on the actual link configurations. -/
theorem swapBlock_involutive (B : Finset E) : Function.Involutive (swapBlock (N := N) B) := by
  classical
  intro W
  apply Prod.ext <;> funext e <;> by_cases he : e ∈ B <;> simp [swapBlock, he]

/-- Every component of the fixed-block exchange is a coordinate projection. -/
theorem measurable_swapBlock (B : Finset E) : Measurable (swapBlock (N := N) B) := by
  classical
  have hfst (e : E) : Measurable (fun W : ConfigSpace N E × ConfigSpace N E => W.1 e) :=
    (measurable_pi_apply e).comp measurable_fst
  have hsnd (e : E) : Measurable (fun W : ConfigSpace N E × ConfigSpace N E => W.2 e) :=
    (measurable_pi_apply e).comp measurable_snd
  unfold swapBlock
  apply Measurable.prodMk
  · apply measurable_pi_iff.mpr
    intro e
    by_cases he : e ∈ B
    · simpa only [he, ↓reduceIte] using hsnd e
    · simpa only [he, ↓reduceIte] using hfst e
  · apply measurable_pi_iff.mpr
    intro e
    by_cases he : e ∈ B
    · simpa only [he, ↓reduceIte] using hfst e
    · simpa only [he, ↓reduceIte] using hsnd e

/-- No links are changed by an empty block. -/
theorem swapBlock_empty (W : ConfigSpace N E × ConfigSpace N E) : swapBlock ∅ W = W := by
  apply Prod.ext <;> funext e <;> simp [swapBlock]

/-- The full block exchanges the complete configurations. -/
theorem swapBlock_univ [Fintype E] (W : ConfigSpace N E × ConfigSpace N E) :
    swapBlock Finset.univ W = W.swap := by
  classical
  apply Prod.ext <;> funext e <;> simp [swapBlock]

/-- The union mark is retained while the link configurations are exchanged on a block. -/
def swapUnionBlock (P : Finset (Fin 4 → E × Bool)) (B : Finset E)
    (x : (ConfigSpace N E × ConfigSpace N E) × Activation P) :
    (ConfigSpace N E × ConfigSpace N E) × Activation P :=
  (swapBlock B x.1, x.2)

/-- The lifted exchange is also an involution. -/
theorem swapUnionBlock_involutive (P : Finset (Fin 4 → E × Bool)) (B : Finset E) :
    Function.Involutive (swapUnionBlock (N := N) P B) := by
  intro x
  exact Prod.ext (swapBlock_involutive B x.1) rfl

/-- The lifted exchange is measurable on links and the finite union mark. -/
theorem measurable_swapUnionBlock (P : Finset (Fin 4 → E × Bool)) (B : Finset E) :
    Measurable (swapUnionBlock (N := N) P B) :=
  ((measurable_swapBlock B).comp measurable_fst).prodMk measurable_snd

/-- Every active plaquette has all four actual tuple links inside or all outside
this block. Repeated links and orientations remain exactly those of the tuple. -/
def BlockClosed (B : Finset E) {P : Finset (Fin 4 → E × Bool)} (C : Activation P) : Prop :=
  ∀ p ∈ C.val, (∀ i : Fin 4, (p i).1 ∈ B) ∨ (∀ i : Fin 4, (p i).1 ∉ B)

/-- The closure event for the marked pair of actual configurations. -/
def blockClosedEvent (P : Finset (Fin 4 → E × Bool)) (B : Finset E) :
    Set ((ConfigSpace N E × ConfigSpace N E) × Activation P) :=
  {x | BlockClosed B x.2}

/-- Closure is a measurable condition on the finite union mark alone. -/
theorem measurableSet_blockClosedEvent (P : Finset (Fin 4 → E × Bool)) (B : Finset E) :
    MeasurableSet (blockClosedEvent (N := N) P B) := by
  have h : MeasurableSet {C : Activation P | BlockClosed B C} := trivial
  exact h.preimage measurable_snd

/-- The exchange leaves the closure event itself fixed, since it leaves the union mark fixed. -/
theorem swapUnionBlock_preimage_closed (P : Finset (Fin 4 → E × Bool)) (B : Finset E) :
    swapUnionBlock (N := N) P B ⁻¹' blockClosedEvent P B = blockClosedEvent P B := rfl

/-- The empty union mark satisfies closure for every link block. -/
theorem blockClosed_empty (P : Finset (Fin 4 → E × Bool)) (B : Finset E) :
    BlockClosed B (emptyActivation P) := by
  intro p hp
  simp [emptyActivation] at hp

/-- The empty block satisfies closure for every union mark. -/
theorem blockClosed_empty_block (P : Finset (Fin 4 → E × Bool)) (C : Activation P) :
    BlockClosed ∅ C := by
  intro p _
  right
  simp

/-- The full link block satisfies closure for every union mark. -/
theorem blockClosed_univ [Fintype E] (P : Finset (Fin 4 → E × Bool)) (C : Activation P) :
    BlockClosed Finset.univ C := by
  intro p _
  left
  simp

/-- The actual plaquette action depends only on its four tuple-link values. -/
theorem plaqAction_congr_tuple (p : Fin 4 → E × Bool) (U V : ConfigSpace N E)
    (h : ∀ i : Fin 4, U (p i).1 = V (p i).1) : plaqAction p U = plaqAction p V := by
  unfold plaqAction plaqObservable plaqHolonomy edgeFactor
  rw [h 0, h 1, h 2, h 3]

/-- A plaquette wholly inside the block has its two actions exchanged. -/
theorem plaqAction_swapBlock_inside (B : Finset E) (p : Fin 4 → E × Bool)
    (h : ∀ i : Fin 4, (p i).1 ∈ B) (W : ConfigSpace N E × ConfigSpace N E) :
    plaqAction p (swapBlock B W).1 = plaqAction p W.2 ∧
      plaqAction p (swapBlock B W).2 = plaqAction p W.1 := by
  constructor <;> apply plaqAction_congr_tuple <;> intro i <;> simp [swapBlock, h i]

/-- A plaquette wholly outside the block keeps both actions unchanged. -/
theorem plaqAction_swapBlock_outside (B : Finset E) (p : Fin 4 → E × Bool)
    (h : ∀ i : Fin 4, (p i).1 ∉ B) (W : ConfigSpace N E × ConfigSpace N E) :
    plaqAction p (swapBlock B W).1 = plaqAction p W.1 ∧
      plaqAction p (swapBlock B W).2 = plaqAction p W.2 := by
  constructor <;> apply plaqAction_congr_tuple <;> intro i <;> simp [swapBlock, h i]

/-- The local union activity is invariant for an uncut actual plaquette. -/
theorem unionActivity_swapBlock (B : Finset E) (p : Fin 4 → E × Bool)
    (h : (∀ i : Fin 4, (p i).1 ∈ B) ∨ (∀ i : Fin 4, (p i).1 ∉ B))
    (β : ℝ) (W : ConfigSpace N E × ConfigSpace N E) :
    unionActivity β p (swapBlock B W) = unionActivity β p W := by
  unfold unionActivity
  rcases h with h | h
  · rw [(plaqAction_swapBlock_inside B p h W).1, (plaqAction_swapBlock_inside B p h W).2]
    ring
  · rw [(plaqAction_swapBlock_outside B p h W).1, (plaqAction_swapBlock_outside B p h W).2]

/-- Every factor in a closed union mark is invariant; this pointwise identity
holds for every real coupling. -/
theorem unionWeight_swapBlock (P : Finset (Fin 4 → E × Bool)) (B : Finset E)
    (C : Activation P) (hC : BlockClosed B C) (β : ℝ)
    (W : ConfigSpace N E × ConfigSpace N E) :
    unionWeight P β C (swapBlock B W) = unionWeight P β C W := by
  unfold unionWeight
  apply congrArg (fun z : ℝ => Real.exp (-4 * β) ^ P.card * z)
  apply Finset.prod_congr rfl
  intro p hp
  exact unionActivity_swapBlock B p (hC p hp) β W

section FiniteEdges
variable [Fintype E]

/-- Regrouping product Haar into independent link pairs makes a block exchange
a product of measure-preserving pair swaps and identity maps. -/
theorem measurePreserving_swapBlock (B : Finset E) :
    MeasurePreserving (swapBlock (N := N) B)
      (configPairMeasure (N := N) (E := E)) configPairMeasure := by
  classical
  let e := MeasurableEquiv.arrowProdEquivProdArrow (GaugeGroup N) (GaugeGroup N) E
  let μ : E → Measure (GaugeGroup N × GaugeGroup N) :=
    fun _ => (suHaar N).prod (suHaar N)
  let f : E → (GaugeGroup N × GaugeGroup N) → GaugeGroup N × GaugeGroup N :=
    fun i => if i ∈ B then Prod.swap else id
  have he : MeasurePreserving e (Measure.pi μ) (configPairMeasure (N := N) (E := E)) :=
    measurePreserving_arrowProdEquivProdArrow _ _ _ (fun _ => suHaar N) (fun _ => suHaar N)
  have hf : ∀ i, MeasurePreserving (f i) (μ i) (μ i) := by
    intro i
    dsimp [f, μ]
    split_ifs
    · exact Measure.measurePreserving_swap
    · exact MeasurePreserving.id _
  have ht := measurePreserving_pi μ μ hf
  have hc := he.comp (ht.comp (MeasurePreserving.symm e he))
  have hfun : (e ∘ ((fun a i => f i (a i)) ∘ e.symm)) = swapBlock (N := N) B := by
    funext W
    apply Prod.ext <;> funext i <;> by_cases hi : i ∈ B <;>
      simp [e, f, swapBlock, hi, MeasurableEquiv.arrowProdEquivProdArrow]
  rw [hfun] at hc
  exact hc

open Classical in
/-- The exact rectangle density after restricting to the block-closure event. -/
theorem unionJoint_closed_rectangle (P : Finset (Fin 4 → E × Bool)) (B : Finset E)
    {β : ℝ} (hβ : 0 ≤ β) (S : Set (ConfigSpace N E × ConfigSpace N E))
    (hS : MeasurableSet S) (D : Set (Activation P)) :
    ((unionJoint P β).restrict (blockClosedEvent P B)) (S ×ˢ D) =
      (ENNReal.ofReal (partitionZ (configMeasure N E) (wilsonGibbsAction P) β))⁻¹ ^ 2 *
        ∫⁻ W in S, ENNReal.ofReal
          (∑ C : Activation P, if C ∈ D ∧ BlockClosed B C then unionWeight P β C W else 0)
          ∂configPairMeasure := by
  classical
  have hD : MeasurableSet D := trivial
  rw [Measure.restrict_apply (hS.prod hD)]
  have hi : (S ×ˢ D) ∩ blockClosedEvent (N := N) P B =
      S ×ˢ {C : Activation P | C ∈ D ∧ BlockClosed B C} := by
    ext x
    simp [blockClosedEvent, and_assoc]
  rw [hi, unionJoint_rectangle_integral P hβ S hS]
  apply congrArg (fun z : ℝ≥0∞ =>
    (ENNReal.ofReal (partitionZ (configMeasure N E) (wilsonGibbsAction P) β))⁻¹ ^ 2 * z)
  apply lintegral_congr
  intro W
  apply congrArg ENNReal.ofReal
  apply Finset.sum_congr rfl
  intro C _
  simp only [Set.mem_setOf_eq]

/-- The actual union law restricted to closed marks is invariant under the fixed
block exchange. No invariance of the unrestricted law is assumed. -/
theorem unionJoint_swapBlock_restrict (P : Finset (Fin 4 → E × Bool)) (B : Finset E)
    {β : ℝ} (hβ : 0 ≤ β) :
    ((unionJoint (N := N) P β).restrict (blockClosedEvent P B)).map (swapUnionBlock P B) =
      (unionJoint P β).restrict (blockClosedEvent P B) := by
  classical
  letI := unionJoint_isProbability (N := N) P hβ
  apply Measure.ext_prod
  intro S D hS hD
  rw [Measure.map_apply (measurable_swapUnionBlock P B) (hS.prod hD)]
  have hp : swapUnionBlock (N := N) P B ⁻¹' (S ×ˢ D) = (swapBlock B ⁻¹' S) ×ˢ D := rfl
  rw [hp, unionJoint_closed_rectangle P B hβ _ (hS.preimage (measurable_swapBlock B)),
    unionJoint_closed_rectangle P B hβ S hS]
  congr 1
  let f : (ConfigSpace N E × ConfigSpace N E) → ℝ≥0∞ := fun W => ENNReal.ofReal
    (∑ C : Activation P, if C ∈ D ∧ BlockClosed B C then unionWeight P β C W else 0)
  have hf : Measurable f := by
    apply Measurable.ennreal_ofReal
    apply Continuous.measurable
    apply continuous_finsetSum
    intro C _
    by_cases hC : C ∈ D ∧ BlockClosed B C
    · simpa only [hC, and_self, ↓reduceIte] using continuous_unionWeight (N := N) P β C
    · simp only [hC, ↓reduceIte]
      exact continuous_const
  have hinv (W : ConfigSpace N E × ConfigSpace N E) : f (swapBlock B W) = f W := by
    apply congrArg ENNReal.ofReal
    apply Finset.sum_congr rfl
    intro C _
    by_cases hC : C ∈ D ∧ BlockClosed B C
    · simp only [hC]
      exact unionWeight_swapBlock P B C hC.2 β W
    · simp only [hC, ↓reduceIte]
  have h := (measurePreserving_swapBlock (N := N) B).setLIntegral_comp_preimage hS hf
  simpa only [hinv] using h

/-- Measure-preserving form of the restricted actual union-law symmetry. -/
theorem measurePreserving_swapUnionBlock_closed (P : Finset (Fin 4 → E × Bool)) (B : Finset E)
    {β : ℝ} (hβ : 0 ≤ β) :
    MeasurePreserving (swapUnionBlock (N := N) P B)
      ((unionJoint P β).restrict (blockClosedEvent P B))
      ((unionJoint P β).restrict (blockClosedEvent P B)) :=
  ⟨measurable_swapUnionBlock P B, unionJoint_swapBlock_restrict P B hβ⟩

/-- At zero coupling the entire law has only the empty mark and every block swap
preserves it. -/
theorem unionJoint_swapBlock_zero (P : Finset (Fin 4 → E × Bool)) (B : Finset E) :
    (unionJoint (N := N) P 0).map (swapUnionBlock P B) = unionJoint P 0 := by
  have hemb : Measurable (fun W : ConfigSpace N E × ConfigSpace N E =>
      (W, emptyActivation P)) := measurable_id.prodMk measurable_const
  rw [unionJoint_zero, Measure.map_map (measurable_swapUnionBlock P B) hemb]
  change (configPairMeasure (N := N) (E := E)).map
    ((fun W => (W, emptyActivation P)) ∘ swapBlock B) = _
  rw [← Measure.map_map hemb (measurable_swapBlock B),
    (measurePreserving_swapBlock B).map_eq]

/-- An empty plaquette family has the empty mark at every coupling, so every
block swap preserves its full union law. -/
theorem unionJoint_swapBlock_empty (B : Finset E) (β : ℝ) :
    (unionJoint (N := N) (E := E) ∅ β).map (swapUnionBlock ∅ B) = unionJoint ∅ β := by
  have hemb : Measurable (fun W : ConfigSpace N E × ConfigSpace N E =>
      (W, emptyActivation (∅ : Finset (Fin 4 → E × Bool)))) := measurable_id.prodMk measurable_const
  rw [unionJoint_empty, Measure.map_map (measurable_swapUnionBlock ∅ B) hemb]
  change (configPairMeasure (N := N) (E := E)).map
    ((fun W => (W, emptyActivation ∅)) ∘ swapBlock B) = _
  rw [← Measure.map_map hemb (measurable_swapBlock B),
    (measurePreserving_swapBlock B).map_eq]

/-- Exchanging both complete copies preserves the entire union law at nonnegative coupling. -/
theorem unionJoint_swapBlock_univ (P : Finset (Fin 4 → E × Bool)) {β : ℝ} (hβ : 0 ≤ β) :
    (unionJoint (N := N) P β).map (swapUnionBlock P Finset.univ) = unionJoint P β := by
  have h := unionJoint_swapBlock_restrict (N := N) P Finset.univ hβ
  have hclosed : blockClosedEvent (N := N) P Finset.univ = Set.univ := by
    ext x
    simp [blockClosedEvent, blockClosed_univ]
  simpa only [hclosed, Measure.restrict_univ] using h

end FiniteEdges

/-- The four genuine link labels of the finite SU(2) anchor. -/
def anchorLinkBlock : Finset (Fin 8) := {0, 1, 2, 3}

/-- The anchor block contains every actual link of its active plaquette. -/
theorem blockClosed_anchor : BlockClosed anchorLinkBlock anchorActive := by
  intro p hp
  have hp' : p = anchorPlaquette := by simpa [anchorActive] using hp
  subst p
  left
  intro i
  fin_cases i <;> decide

/-- The mixed SU(2) pair is genuinely exchanged on the anchor block. -/
theorem swapBlock_anchor_mixed :
    swapBlock anchorLinkBlock ((1 : ConfigSpace 2 (Fin 8)), centerFlip 0) =
      (centerFlip 0, 1) := by
  apply Prod.ext <;> funext e <;> fin_cases e <;>
    simp [swapBlock, anchorLinkBlock, centerFlip, Function.update_apply]

/-- The active mixed-pair density is preserved on the complete anchor block. -/
theorem unionWeight_anchor_mixed_swap (β : ℝ) :
    unionWeight {anchorPlaquette} β anchorActive
        (swapBlock anchorLinkBlock ((1 : ConfigSpace 2 (Fin 8)), centerFlip 0)) =
      unionWeight {anchorPlaquette} β anchorActive (1, centerFlip 0) :=
  unionWeight_swapBlock _ _ _ blockClosed_anchor β _

/-- A singleton block cuts the actual anchor: it contains link 0 but excludes link 1. -/
theorem not_blockClosed_anchor_cut : ¬ BlockClosed {(0 : Fin 8)} anchorActive := by
  intro h
  rcases h anchorPlaquette (by simp [anchorActive]) with hin | hout
  · have h := hin 1
    norm_num [anchorPlaquette] at h
  · have h := hout 0
    norm_num [anchorPlaquette] at h

/-- The center flip at the second forward anchor link also has action two. -/
theorem su2_anchor_plaqAction_centerFlip_one :
    plaqAction (N := 2) anchorPlaquette (centerFlip (1 : Fin 8)) = 2 := by
  have hhol : plaqHolonomy (centerFlip (1 : Fin 8)) anchorPlaquette =
      plaqHolonomy (centerFlip (0 : Fin 8)) anchorPlaquette := by
    simp [plaqHolonomy, edgeFactor, anchorPlaquette, centerFlip]
  calc
    _ = plaqAction (N := 2) anchorPlaquette (centerFlip (0 : Fin 8)) := by
      unfold plaqAction plaqObservable
      rw [hhol]
    _ = 2 := su2_anchor_plaqAction_centerFlip

/-- Two center flips on distinct forward anchor links give action zero. -/
theorem su2_anchor_plaqAction_doubleFlip :
    plaqAction (N := 2) anchorPlaquette (centerFlip (0 : Fin 8) * centerFlip 1) = 0 := by
  have h := plaqObservable_centerFlip_mul (0 : Fin 8) anchorPlaquette rfl
    (by decide) (by decide) (by decide) (centerFlip 1)
  have h₁ : plaqObservable (N := 2) anchorPlaquette (centerFlip (1 : Fin 8)) = -1 := by
    have h₂ := su2_anchor_plaqAction_centerFlip_one
    unfold plaqAction at h₂
    linarith
  unfold plaqAction
  rw [h, h₁]
  norm_num

/-- Cutting the anchor exchanges a single center flip into the other copy. -/
theorem swapBlock_anchor_cut :
    swapBlock {(0 : Fin 8)} (centerFlip 0, centerFlip 1) =
      ((1 : ConfigSpace 2 (Fin 8)), centerFlip 0 * centerFlip 1) := by
  apply Prod.ext <;> funext e <;> fin_cases e <;>
    simp [swapBlock, centerFlip, Function.update_apply]

/-- Negative control for unconditional density invariance: cutting an active
plaquette changes its actual union fiber density from zero to positive at β > 0.
This is a pointwise counterexample, with no inference about singleton Haar mass. -/
theorem anchor_cut_changes_density {β : ℝ} (hβ : 0 < β) :
    unionWeight {anchorPlaquette} β anchorActive (centerFlip (0 : Fin 8), centerFlip 1) = 0 ∧
      0 < unionWeight {anchorPlaquette} β anchorActive
        (swapBlock {(0 : Fin 8)} (centerFlip 0, centerFlip 1)) := by
  constructor
  · simp [unionWeight, anchorActive, unionActivity, su2_anchor_plaqAction_centerFlip,
      su2_anchor_plaqAction_centerFlip_one, activity]
  · rw [swapBlock_anchor_cut]
    have heq : unionWeight {anchorPlaquette} β anchorActive
        ((1 : ConfigSpace 2 (Fin 8)), centerFlip 0 * centerFlip 1) =
        unionWeight {anchorPlaquette} β anchorActive ((1 : ConfigSpace 2 (Fin 8)), 1) := by
      simp only [unionWeight, anchorActive, Finset.prod_singleton, unionActivity_eq_average,
        su2_anchor_plaqAction_one, su2_anchor_plaqAction_doubleFlip]
    rw [heq]
    exact anchor_unionWeight_pos hβ

#check @swapBlock
#check @swapBlock_involutive
#check @measurePreserving_swapBlock
#check @BlockClosed
#check @unionWeight_swapBlock
#check @unionJoint_swapBlock_restrict
#check @measurePreserving_swapUnionBlock_closed
#check @anchor_cut_changes_density

example : MeasurePreserving (swapBlock (N := 2) {(0 : Fin 8)})
    (configPairMeasure (N := 2) (E := Fin 8)) configPairMeasure :=
  measurePreserving_swapBlock _

example : ((unionJoint (N := 2) {anchorPlaquette} (1 / 32)).restrict
      (blockClosedEvent {anchorPlaquette} anchorLinkBlock)).map
        (swapUnionBlock {anchorPlaquette} anchorLinkBlock) =
      (unionJoint {anchorPlaquette} (1 / 32)).restrict
        (blockClosedEvent {anchorPlaquette} anchorLinkBlock) :=
  unionJoint_swapBlock_restrict _ _ (by norm_num)

example : (unionJoint (N := 2) {anchorPlaquette} 0).map
    (swapUnionBlock {anchorPlaquette} {(0 : Fin 8)}) = unionJoint {anchorPlaquette} 0 :=
  unionJoint_swapBlock_zero _ _

example : (unionJoint (N := 2) (E := Fin 8) ∅ (1 / 32)).map
    (swapUnionBlock ∅ {(0 : Fin 8)}) = unionJoint ∅ (1 / 32) :=
  unionJoint_swapBlock_empty _ _

example : unionWeight {anchorPlaquette} (1 / 32) anchorActive
    (swapBlock {(0 : Fin 8)} (centerFlip 0, centerFlip 1)) ≠
    unionWeight {anchorPlaquette} (1 / 32) anchorActive (centerFlip (0 : Fin 8), centerFlip 1) := by
  have h := anchor_cut_changes_density (by norm_num : (0 : ℝ) < 1 / 32)
  rw [h.1]
  exact ne_of_gt h.2

assert_no_sorry measurePreserving_swapBlock
assert_no_sorry unionWeight_swapBlock
assert_no_sorry unionJoint_swapBlock_restrict
assert_no_sorry measurePreserving_swapUnionBlock_closed
assert_no_sorry unionJoint_swapBlock_zero
assert_no_sorry unionJoint_swapBlock_empty
assert_no_sorry anchor_cut_changes_density
assert_pure_kernel swapBlock_involutive
assert_pure_kernel measurable_swapBlock
assert_pure_kernel swapBlock_empty
assert_pure_kernel swapBlock_univ
assert_pure_kernel swapUnionBlock_involutive
assert_pure_kernel measurable_swapUnionBlock
assert_pure_kernel measurableSet_blockClosedEvent
assert_pure_kernel swapUnionBlock_preimage_closed
assert_pure_kernel blockClosed_empty
assert_pure_kernel blockClosed_empty_block
assert_pure_kernel blockClosed_univ
assert_pure_kernel plaqAction_congr_tuple
assert_pure_kernel plaqAction_swapBlock_inside
assert_pure_kernel plaqAction_swapBlock_outside
assert_pure_kernel unionActivity_swapBlock
assert_pure_kernel unionWeight_swapBlock
assert_pure_kernel measurePreserving_swapBlock
assert_pure_kernel unionJoint_closed_rectangle
assert_pure_kernel unionJoint_swapBlock_restrict
assert_pure_kernel measurePreserving_swapUnionBlock_closed
assert_pure_kernel unionJoint_swapBlock_zero
assert_pure_kernel unionJoint_swapBlock_empty
assert_pure_kernel unionJoint_swapBlock_univ
assert_pure_kernel blockClosed_anchor
assert_pure_kernel swapBlock_anchor_mixed
assert_pure_kernel unionWeight_anchor_mixed_swap
assert_pure_kernel not_blockClosed_anchor_cut
assert_pure_kernel su2_anchor_plaqAction_centerFlip_one
assert_pure_kernel su2_anchor_plaqAction_doubleFlip
assert_pure_kernel swapBlock_anchor_cut
assert_pure_kernel anchor_cut_changes_density
#print axioms measurePreserving_swapBlock
#print axioms unionWeight_swapBlock
#print axioms unionJoint_swapBlock_restrict
#print axioms anchor_cut_changes_density

end PhysProof.WilsonGibbs
