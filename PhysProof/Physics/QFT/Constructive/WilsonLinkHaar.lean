import PhysProof.Physics.QFT.Constructive.WilsonLinkReflection
import Mathlib.MeasureTheory.Group.Prod

/-!
# Doubled Haar coordinates for link reflection

Each crossing normal link is reconstructed from two independent Haar half-links.
The positive half has internal normal links based at level one, tangential links
at levels one and two, and half-links indexed by the sites on those two levels.
The reconstruction retains the original Wilson law exactly through a proved
pushforward; no reflection-positivity premise enters this measure construction.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.WilsonLinkHaar

open MeasureTheory WilsonConfiguration WilsonGibbs LatticeRectangle WilsonPlaquetteGraph
open WilsonTorusReflection WilsonLinkReflection
open scoped ENNReal

variable {N d : ℕ}

/-- Stored links lying wholly in the positive half of the side-four torus. -/
def Internal (ν : Fin d) (e : Edge d 4) : Prop :=
  if e.2 = ν then e.1 ν = 1 else e.1 ν = 1 ∨ e.1 ν = 2

instance (ν : Fin d) : DecidablePred (Internal ν) := fun _ => by
  unfold Internal
  infer_instance

abbrev InternalEdge (ν : Fin d) := {e : Edge d 4 // Internal ν e}
abbrev BoundarySite (ν : Fin d) := {x : Site d 4 // x ν = 1 ∨ x ν = 2}
abbrev HalfEdge (ν : Fin d) := InternalEdge ν ⊕ BoundarySite ν
abbrev HalfConfig (N : ℕ) (ν : Fin d) := ConfigSpace N (HalfEdge ν)

/-- Internal-link restriction of a half configuration. -/
def internal {ν : Fin d} (X : HalfConfig N ν) (e : InternalEdge ν) : GaugeGroup N :=
  X (.inl e)

/-- Half-link restriction, oriented from a fixed midpoint into the positive half. -/
def boundary {ν : Fin d} (X : HalfConfig N ν) (p : BoundarySite ν) : GaugeGroup N :=
  X (.inr p)

/-- Product Haar on the independent coordinates of one half. -/
def halfMeasure (N : ℕ) (ν : Fin d) : Measure (HalfConfig N ν) :=
  configMeasure N (HalfEdge ν)

instance halfMeasure_isProbability (N : ℕ) (ν : Fin d) :
    IsProbabilityMeasure (halfMeasure N ν) := by
  unfold halfMeasure
  infer_instance

/-- Stored normal links crossing one of the two reflection cuts. -/
def Crossing (ν : Fin d) (e : Edge d 4) : Prop :=
  e.2 = ν ∧ (e.1 ν = 0 ∨ e.1 ν = 2)

instance (ν : Fin d) : DecidablePred (Crossing ν) := fun _ => by
  unfold Crossing
  infer_instance

abbrev CrossingEdge (ν : Fin d) := {e : Edge d 4 // Crossing ν e}

/-- Stored full-link label associated to a positive boundary endpoint. -/
def crossEdge (ν : Fin d) (p : BoundarySite ν) : Edge d 4 :=
  (if p.1 ν = 1 then back p.1 ν else p.1, ν)

theorem crossEdge_crossing (ν : Fin d) (p : BoundarySite ν) :
    Crossing ν (crossEdge ν p) := by
  rcases p.2 with h | h
  · simp [Crossing, crossEdge, h, back]
  · simp [Crossing, crossEdge, h, show (2 : ZMod 4) ≠ 1 by decide]

/-- Select the positive endpoint of a crossing edge. -/
def crossEndpoint (ν : Fin d) (e : CrossingEdge ν) : BoundarySite ν :=
  ⟨if e.1.1 ν = 0 then shift e.1.1 ν else e.1.1, by
    rcases e.2.2 with h | h
    · simp [h, shift, shiftBy]
    · simp [h, show (2 : ZMod 4) ≠ 0 by decide]⟩

theorem crossEndpoint_crossEdge (ν : Fin d) (p : BoundarySite ν) :
    crossEndpoint ν ⟨crossEdge ν p, crossEdge_crossing ν p⟩ = p := by
  apply Subtype.ext
  rcases p.2 with h | h
  · simp [crossEndpoint, crossEdge, h, back, shift, shiftBy]
  · simp [crossEndpoint, crossEdge, h, show (2 : ZMod 4) ≠ 1 by decide,
      show (2 : ZMod 4) ≠ 0 by decide]

theorem crossEdge_crossEndpoint (ν : Fin d) (e : CrossingEdge ν) :
    crossEdge ν (crossEndpoint ν e) = e := by
  apply Prod.ext
  · rcases e.2.2 with h | h
    · change (if (crossEndpoint ν e).1 ν = 1 then back (crossEndpoint ν e).1 ν
        else (crossEndpoint ν e).1) = e.1.1
      have hp : (crossEndpoint ν e).1 = shift e.1.1 ν := by simp [crossEndpoint, h]
      rw [hp, if_pos (by simp [shift, shiftBy, h]), back_shift]
    · simp [crossEdge, crossEndpoint, h, show (2 : ZMod 4) ≠ 1 by decide,
        show (2 : ZMod 4) ≠ 0 by decide]
  · exact e.2.1.symm

/-- Exact correspondence of the two cuts with their positive boundary endpoints. -/
def crossingEdgeEquiv (ν : Fin d) : BoundarySite ν ≃ CrossingEdge ν where
  toFun p := ⟨crossEdge ν p, crossEdge_crossing ν p⟩
  invFun := crossEndpoint ν
  left_inv := crossEndpoint_crossEdge ν
  right_inv e := Subtype.ext (crossEdge_crossEndpoint ν e)

theorem crossEdge_injective (ν : Fin d) : Function.Injective (crossEdge ν) := by
  intro a b h
  exact (crossingEdgeEquiv ν).injective (Subtype.ext h)

private theorem four_crossing (z : ZMod 4) : (z = 0 ∨ z = 2) → z ≠ 1 := by
  revert z; decide

theorem crossing_not_internal (ν : Fin d) (e : Edge d 4) (h : Crossing ν e) :
    ¬ Internal ν e := by
  simpa only [Internal, if_pos h.1] using four_crossing (e.1 ν) h.2

private theorem four_normal (z : ZMod 4) :
    -z = 1 ↔ ¬ (z = 0 ∨ z = 2) ∧ z ≠ 1 := by
  revert z; decide

private theorem four_tangent (z : ZMod 4) :
    (1 - z = 1 ∨ 1 - z = 2) ↔ ¬ (z = 1 ∨ z = 2) := by
  revert z; decide

/-- The reflected internal links are exactly the links outside the cuts and the positive half. -/
theorem internal_reflect_iff (ν : Fin d) (e : Edge d 4) :
    Internal ν (linkReflectEdge ν e) ↔ ¬ Crossing ν e ∧ ¬ Internal ν e := by
  by_cases h : e.2 = ν
  · simpa [Internal, Crossing, linkReflectEdge, h] using four_normal (e.1 ν)
  · simpa [Internal, Crossing, linkReflectEdge, h] using four_tangent (e.1 ν)

theorem link_partition (ν : Fin d) (e : Edge d 4) :
    Crossing ν e ∨ Internal ν e ∨ Internal ν (linkReflectEdge ν e) := by
  rw [internal_reflect_iff]
  tauto

theorem linkReflectEdge_crossing (ν : Fin d) (e : Edge d 4) (h : Crossing ν e) :
    linkReflectEdge ν e = e := by
  have hx := (reflectSite_fixed_iff ν e.1).2 h.2
  simpa only [linkReflectEdge, if_pos h.1] using congrArg (fun x => (x, e.2)) hx

abbrev FullIndex (ν : Fin d) := BoundarySite ν ⊕ (InternalEdge ν ⊕ InternalEdge ν)

/-- All original edge labels, with a positive boundary endpoint used for each cut. -/
def splitEdge (ν : Fin d) : FullIndex ν → Edge d 4
  | .inl p => crossEdge ν p
  | .inr (.inl e) => e.1
  | .inr (.inr e) => linkReflectEdge ν e.1

theorem splitEdge_bijective (ν : Fin d) : Function.Bijective (splitEdge ν) := by
  constructor
  · intro a b hab
    rcases a with a | a <;> rcases b with b | b
    · exact congrArg Sum.inl (crossEdge_injective ν hab)
    · rcases b with b | b
      · simp only [splitEdge] at hab
        exact False.elim (crossing_not_internal ν _ (crossEdge_crossing ν a)
          (hab.symm ▸ b.2))
      · simp only [splitEdge] at hab
        have hb := (internal_reflect_iff ν (linkReflectEdge ν b)).1
          (by simpa using b.2)
        exact False.elim (hb.1 (hab ▸ crossEdge_crossing ν a))
    · rcases a with a | a
      · simp only [splitEdge] at hab
        exact False.elim (crossing_not_internal ν _ (crossEdge_crossing ν b)
          (hab ▸ a.2))
      · simp only [splitEdge] at hab
        have ha := (internal_reflect_iff ν (linkReflectEdge ν a)).1
          (by simpa using a.2)
        exact False.elim (ha.1 (hab.symm ▸ crossEdge_crossing ν b))
    · rcases a with a | a <;> rcases b with b | b
      · exact congrArg (Sum.inr ∘ Sum.inl) (Subtype.ext hab)
      · simp only [splitEdge] at hab
        have hb := (internal_reflect_iff ν (linkReflectEdge ν b)).1
          (by simpa using b.2)
        exact False.elim (hb.2 (hab ▸ a.2))
      · simp only [splitEdge] at hab
        have ha := (internal_reflect_iff ν (linkReflectEdge ν a)).1
          (by simpa using a.2)
        exact False.elim (ha.2 (hab.symm ▸ b.2))
      · have h := congrArg (linkReflectEdge ν) hab
        simp only [splitEdge, linkReflectEdge_involutive] at h
        exact congrArg (Sum.inr ∘ Sum.inr) (Subtype.ext h)
  · intro e
    rcases link_partition ν e with hc | hp | hn
    · exact ⟨.inl (crossEndpoint ν ⟨e, hc⟩), crossEdge_crossEndpoint ν ⟨e, hc⟩⟩
    · exact ⟨.inr (.inl ⟨e, hp⟩), rfl⟩
    · exact ⟨.inr (.inr ⟨linkReflectEdge ν e, hn⟩), linkReflectEdge_involutive ν e⟩

def splitEdgeEquiv (ν : Fin d) : FullIndex ν ≃ Edge d 4 :=
  Equiv.ofBijective (splitEdge ν) (splitEdge_bijective ν)

/-- The stored crossing link is the product of its two half transports. The
second cut has the reverse stored orientation. -/
def crossingValue (ν : Fin d) (p : BoundarySite ν) (x y : GaugeGroup N) : GaugeGroup N :=
  if p.1 ν = 1 then y⁻¹ * x else x⁻¹ * y

/-- Crossing variables and the two raw internal-link families. -/
abbrev FullData (N : ℕ) (ν : Fin d) :=
  ConfigSpace N (BoundarySite ν) ×
    (ConfigSpace N (InternalEdge ν) × ConfigSpace N (InternalEdge ν))

/-- Retain the independent internal data and multiply the crossing half-links. -/
def halfData (ν : Fin d) (Z : HalfConfig N ν × HalfConfig N ν) : FullData N ν :=
  (fun p => crossingValue ν p (boundary Z.1 p) (boundary Z.2 p),
    internal Z.1, internal Z.2)

/-- The crossing-product map takes independent probability Haar variables to Haar. -/
theorem measurePreserving_crossingValue (ν : Fin d) (p : BoundarySite ν) :
    MeasurePreserving (fun z : GaugeGroup N × GaugeGroup N => crossingValue ν p z.1 z.2)
      ((suHaar N).prod (suHaar N)) (suHaar N) := by
  by_cases h : p.1 ν = 1
  · simpa only [crossingValue, if_pos h, Function.comp_def] using
      (measurePreserving_snd (μ := suHaar N) (ν := suHaar N)).comp
        (measurePreserving_prod_inv_mul_swap (suHaar N) (suHaar N))
  · simpa only [crossingValue, if_neg h, Function.comp_def] using
      (measurePreserving_snd (μ := suHaar N) (ν := suHaar N)).comp
        (measurePreserving_prod_inv_mul (suHaar N) (suHaar N))

/-- Exact finite-product disintegration after multiplication of the crossing halves. -/
theorem measurePreserving_halfData (ν : Fin d) :
    MeasurePreserving (halfData (N := N) ν)
      ((halfMeasure N ν).prod (halfMeasure N ν))
      ((configMeasure N (BoundarySite ν)).prod
        ((configMeasure N (InternalEdge ν)).prod (configMeasure N (InternalEdge ν)))) := by
  have h1 := (measurePreserving_arrowProdEquivProdArrow (GaugeGroup N) (GaugeGroup N)
    (HalfEdge ν) (fun _ => suHaar N) (fun _ => suHaar N)).symm
  have h2 := measurePreserving_sumPiEquivProdPi
    (fun _ : HalfEdge ν => (suHaar N).prod (suHaar N))
  have hc := measurePreserving_pi
    (fun _ : BoundarySite ν => (suHaar N).prod (suHaar N))
    (fun _ : BoundarySite ν => suHaar N) (measurePreserving_crossingValue (N := N) ν)
  have h3 := (measurePreserving_arrowProdEquivProdArrow (GaugeGroup N) (GaugeGroup N)
    (InternalEdge ν) (fun _ => suHaar N) (fun _ => suHaar N)).prod hc
  have h4 := Measure.measurePreserving_swap (μ :=
    (configMeasure N (InternalEdge ν)).prod (configMeasure N (InternalEdge ν)))
    (ν := configMeasure N (BoundarySite ν))
  exact h4.comp (h3.comp (h2.comp h1))

/-- Orient the negative normal links according to configuration reflection. -/
def orient (ν : Fin d) (i : FullIndex ν) (g : GaugeGroup N) : GaugeGroup N :=
  match i with
  | .inr (.inr e) => if e.1.2 = ν then g⁻¹ else g
  | _ => g

theorem orient_involutive (ν : Fin d) (i : FullIndex ν) (g : GaugeGroup N) :
    orient ν i (orient ν i g) = g := by
  rcases i with i | (i | i) <;> simp [orient]
  split_ifs <;> simp

theorem continuous_orient (ν : Fin d) (i : FullIndex ν) :
    Continuous (orient (N := N) ν i) := by
  rcases i with i | (i | i)
  · exact continuous_id
  · exact continuous_id
  · change Continuous (fun g : GaugeGroup N => if i.1.2 = ν then g⁻¹ else g)
    by_cases h : i.1.2 = ν
    · simpa only [if_pos h] using (continuous_inv : Continuous (Inv.inv : GaugeGroup N → _))
    · simp only [if_neg h]
      change Continuous (id : GaugeGroup N → _)
      exact continuous_id

def orientEquiv (ν : Fin d) (i : FullIndex ν) : GaugeGroup N ≃ᵐ GaugeGroup N where
  toFun := orient ν i
  invFun := orient ν i
  left_inv := orient_involutive ν i
  right_inv := orient_involutive ν i
  measurable_toFun := (continuous_orient ν i).measurable
  measurable_invFun := (continuous_orient ν i).measurable

/-- Full configurations in crossing, positive, and reflected-positive coordinates. -/
def splitConfigEquiv (ν : Fin d) : ConfigSpace N (Edge d 4) ≃ᵐ FullData N ν :=
  (MeasurableEquiv.piCongrLeft (fun _ => GaugeGroup N) (splitEdgeEquiv ν)).symm |>.trans
    ((MeasurableEquiv.piCongrRight (orientEquiv ν)).trans
      ((MeasurableEquiv.sumPiEquivProdPi (fun _ : FullIndex ν => GaugeGroup N)).trans
        (MeasurableEquiv.prodCongr (MeasurableEquiv.refl _)
          (MeasurableEquiv.sumPiEquivProdPi
            (fun _ : InternalEdge ν ⊕ InternalEdge ν => GaugeGroup N)))))

theorem splitConfigEquiv_apply (ν : Fin d) (U : ConfigSpace N (Edge d 4)) :
    splitConfigEquiv ν U =
      (fun p => U (crossEdge ν p),
        (fun e : InternalEdge ν => U e, fun e : InternalEdge ν => linkReflectConfig ν U e)) := by
  rfl

theorem measurePreserving_splitConfig (ν : Fin d) :
    MeasurePreserving (splitConfigEquiv (N := N) ν) (configMeasure N (Edge d 4))
      ((configMeasure N (BoundarySite ν)).prod
        ((configMeasure N (InternalEdge ν)).prod (configMeasure N (InternalEdge ν)))) := by
  letI := suHaar_inv_invariant N
  have hi : ∀ i : FullIndex ν,
      MeasurePreserving (orientEquiv (N := N) ν i) (suHaar N) (suHaar N) := by
    intro i
    rcases i with i | (i | i)
    · exact MeasurePreserving.id _
    · exact MeasurePreserving.id _
    · change MeasurePreserving (fun g : GaugeGroup N => if i.1.2 = ν then g⁻¹ else g) _ _
      by_cases h : i.1.2 = ν
      · simpa only [if_pos h] using Measure.measurePreserving_inv (suHaar N)
      · simp only [if_neg h]
        change MeasurePreserving (id : GaugeGroup N → _) (suHaar N) (suHaar N)
        exact MeasurePreserving.id (suHaar N)
  have h1 := (measurePreserving_piCongrLeft
    (fun _ : Edge d 4 => suHaar N) (splitEdgeEquiv ν)).symm
  have h2 := measurePreserving_pi (fun _ : FullIndex ν => suHaar N)
    (fun _ : FullIndex ν => suHaar N) hi
  have h3 := measurePreserving_sumPiEquivProdPi (fun _ : FullIndex ν => suHaar N)
  have h4 := (MeasurePreserving.id (configMeasure N (BoundarySite ν))).prod
    (measurePreserving_sumPiEquivProdPi
      (fun _ : InternalEdge ν ⊕ InternalEdge ν => suHaar N))
  exact h4.comp (h3.comp (h2.comp h1))

/-- Reconstruct the genuine full torus configuration from its two half-configurations. -/
def glue (ν : Fin d) (X Y : HalfConfig N ν) : ConfigSpace N (Edge d 4) :=
  (splitConfigEquiv ν).symm (halfData ν (X, Y))

theorem glue_cross (ν : Fin d) (X Y : HalfConfig N ν) (p : BoundarySite ν) :
    glue ν X Y (crossEdge ν p) = crossingValue ν p (boundary X p) (boundary Y p) := by
  exact congrArg (fun Z : FullData N ν => Z.1 p)
    ((splitConfigEquiv ν).apply_symm_apply (halfData ν (X, Y)))

theorem glue_internal (ν : Fin d) (X Y : HalfConfig N ν) (e : InternalEdge ν) :
    glue ν X Y e = internal X e := by
  exact congrArg (fun Z : FullData N ν => Z.2.1 e)
    ((splitConfigEquiv ν).apply_symm_apply (halfData ν (X, Y)))

theorem glue_reflected_internal (ν : Fin d) (X Y : HalfConfig N ν) (e : InternalEdge ν) :
    linkReflectConfig ν (glue ν X Y) e = internal Y e := by
  exact congrArg (fun Z : FullData N ν => Z.2.2 e)
    ((splitConfigEquiv ν).apply_symm_apply (halfData ν (X, Y)))

theorem glue_cross_one (ν : Fin d) (X Y : HalfConfig N ν) (p : BoundarySite ν)
    (hp : p.1 ν = 1) :
    glue ν X Y (back p.1 ν, ν) = (boundary Y p)⁻¹ * boundary X p := by
  simpa only [crossEdge, crossingValue, if_pos hp] using glue_cross ν X Y p

theorem glue_cross_two (ν : Fin d) (X Y : HalfConfig N ν) (p : BoundarySite ν)
    (hp : p.1 ν = 2) :
    glue ν X Y (p, ν) = (boundary X p)⁻¹ * boundary Y p := by
  have hn : p.1 ν ≠ 1 := by rw [hp]; decide
  simpa only [crossEdge, crossingValue, if_neg hn] using glue_cross ν X Y p

/-- The redundant doubled coordinates reproduce the original product-Haar law exactly. -/
theorem measurePreserving_glue (ν : Fin d) :
    MeasurePreserving (fun Z : HalfConfig N ν × HalfConfig N ν => glue ν Z.1 Z.2)
      ((halfMeasure N ν).prod (halfMeasure N ν)) (configMeasure N (Edge d 4)) :=
  (measurePreserving_splitConfig ν).symm.comp (measurePreserving_halfData ν)

theorem glue_negative_internal (ν : Fin d) (X Y : HalfConfig N ν) (e : InternalEdge ν) :
    glue ν X Y (linkReflectEdge ν e) =
      if e.1.2 = ν then (internal Y e)⁻¹ else internal Y e := by
  have h := glue_reflected_internal ν X Y e
  by_cases hd : e.1.2 = ν
  · simpa only [linkReflectConfig, if_pos hd, inv_inv] using congrArg Inv.inv h
  · simpa only [linkReflectConfig, if_neg hd] using h

/-- Reconstruction is continuous jointly in the two compact half-configurations. -/
theorem continuous_glue (ν : Fin d) :
    Continuous (fun Z : HalfConfig N ν × HalfConfig N ν => glue ν Z.1 Z.2) := by
  apply continuous_pi
  intro e
  obtain ⟨i, rfl⟩ := (splitEdge_bijective ν).2 e
  rcases i with p | (e | e)
  · change Continuous (fun Z : HalfConfig N ν × HalfConfig N ν => glue ν Z.1 Z.2 (crossEdge ν p))
    simp_rw [glue_cross]
    by_cases hp : p.1 ν = 1
    · simp only [crossingValue, if_pos hp, boundary]
      fun_prop
    · simp only [crossingValue, if_neg hp, boundary]
      fun_prop
  · change Continuous (fun Z : HalfConfig N ν × HalfConfig N ν => glue ν Z.1 Z.2 e)
    simp_rw [glue_internal]
    exact (continuous_apply (Sum.inl e : HalfEdge ν)).comp continuous_fst
  · change Continuous (fun Z : HalfConfig N ν × HalfConfig N ν =>
      glue ν Z.1 Z.2 (linkReflectEdge ν e))
    simp_rw [glue_negative_internal]
    by_cases hd : e.1.2 = ν
    · simp only [if_pos hd, internal]
      fun_prop
    · simp only [if_neg hd, internal]
      fun_prop

theorem measurable_glue (ν : Fin d) :
    Measurable (fun Z : HalfConfig N ν × HalfConfig N ν => glue ν Z.1 Z.2) :=
  (continuous_glue ν).measurable

theorem crossingValue_swap (ν : Fin d) (p : BoundarySite ν) (x y : GaugeGroup N) :
    crossingValue ν p y x = (crossingValue ν p x y)⁻¹ := by
  by_cases h : p.1 ν = 1 <;> simp [crossingValue, h]

/-- The actual link reflection exchanges the two doubled halves. -/
theorem linkReflectConfig_glue (ν : Fin d) (X Y : HalfConfig N ν) :
    linkReflectConfig ν (glue ν X Y) = glue ν Y X := by
  apply (splitConfigEquiv ν).injective
  rw [splitConfigEquiv_apply, splitConfigEquiv_apply]
  apply Prod.ext
  · funext p
    change linkReflectConfig ν (glue ν X Y) (crossEdge ν p) = glue ν Y X (crossEdge ν p)
    have hc := crossEdge_crossing ν p
    simp only [linkReflectConfig, if_pos hc.1, linkReflectEdge_crossing ν _ hc,
      glue_cross]
    exact (crossingValue_swap ν p (boundary X p) (boundary Y p)).symm
  · apply Prod.ext
    · funext e
      change linkReflectConfig ν (glue ν X Y) e = glue ν Y X e
      rw [glue_reflected_internal, glue_internal]
    · funext e
      change linkReflectConfig ν (linkReflectConfig ν (glue ν X Y)) e =
        linkReflectConfig ν (glue ν Y X) e
      rw [linkReflectConfig_involutive, glue_internal, glue_reflected_internal]

/-- A convenient positive-half completion, with all unused half coordinates set to one. -/
def completion (ν : Fin d) (X : HalfConfig N ν) : ConfigSpace N (Edge d 4) :=
  glue ν X 1

theorem completion_internal (ν : Fin d) (X : HalfConfig N ν) (e : InternalEdge ν) :
    completion ν X e = internal X e :=
  glue_internal ν X 1 e

theorem continuous_completion (ν : Fin d) : Continuous (completion (N := N) ν) := by
  change Continuous (fun X : HalfConfig N ν => glue ν X 1)
  have h := (continuous_glue (N := N) ν).comp
    ((continuous_id : Continuous (fun X : HalfConfig N ν => X)).prodMk
      (continuous_const : Continuous (fun _ : HalfConfig N ν => (1 : HalfConfig N ν))))
  exact h

/-- Transport any measurable real observable through the noninjective reconstruction. -/
theorem integral_glue (ν : Fin d) (F : ConfigSpace N (Edge d 4) → ℝ) (hF : Measurable F) :
    (∫ Z, F (glue ν Z.1 Z.2) ∂((halfMeasure N ν).prod (halfMeasure N ν))) =
      ∫ U, F U ∂(configMeasure N (Edge d 4)) := by
  have hm := measurePreserving_glue (N := N) ν
  rw [← hm.map_eq]
  exact (integral_map hm.measurable.aemeasurable hF.aestronglyMeasurable).symm

theorem integrable_glue_iff (ν : Fin d) (F : ConfigSpace N (Edge d 4) → ℝ)
    (hF : Measurable F) :
    Integrable (fun Z => F (glue ν Z.1 Z.2)) ((halfMeasure N ν).prod (halfMeasure N ν)) ↔
      Integrable F (configMeasure N (Edge d 4)) :=
  (measurePreserving_glue ν).integrable_comp hF.aestronglyMeasurable

/-- The density in doubled coordinates has the original Wilson partition function. -/
theorem partitionZ_glue (ν : Fin d) (β : ℝ) :
    partitionZ ((halfMeasure N ν).prod (halfMeasure N ν))
      (fun Z => wilsonGibbsAction (torusPlaquettes d 4) (glue ν Z.1 Z.2)) β =
      partitionZ (configMeasure N (Edge d 4)) (wilsonGibbsAction (torusPlaquettes d 4)) β := by
  exact integral_glue ν _
    ((measurable_const.mul (continuous_wilsonGibbsAction _).measurable).exp)

/-- The normalized Wilson density on the redundant doubled Haar space. -/
def doubledGibbs (ν : Fin d) (β : ℝ) : Measure (HalfConfig N ν × HalfConfig N ν) :=
  gibbsMeasure ((halfMeasure N ν).prod (halfMeasure N ν))
    (fun Z => wilsonGibbsAction (torusPlaquettes d 4) (glue ν Z.1 Z.2)) β

instance doubledGibbs_isProbability (ν : Fin d) (β : ℝ) :
    IsProbabilityMeasure (doubledGibbs (N := N) ν β) := by
  exact gibbsMeasure_isProbability _ _
    ((continuous_wilsonGibbsAction _).comp (continuous_glue ν)) β

/-- Reconstruction also preserves the actual normalized interacting Wilson law,
for every real coupling. This is a change of variables, with no positivity premise. -/
theorem measurePreserving_glue_wilsonGibbs (ν : Fin d) (β : ℝ) :
    MeasurePreserving (fun Z : HalfConfig N ν × HalfConfig N ν => glue ν Z.1 Z.2)
      (doubledGibbs ν β) (wilsonGibbs (torusPlaquettes d 4) β) := by
  let ρ : ConfigSpace N (Edge d 4) → ℝ≥0∞ := fun U =>
    ENNReal.ofReal (Real.exp (-β * wilsonGibbsAction (torusPlaquettes d 4) U))
  have hρ : Measurable ρ :=
    ((measurable_const.mul (continuous_wilsonGibbsAction _).measurable).exp).ennreal_ofReal
  have hmap : (((halfMeasure N ν).prod (halfMeasure N ν)).withDensity
      (fun Z => ρ (glue ν Z.1 Z.2))).map (fun Z => glue ν Z.1 Z.2) =
        (configMeasure N (Edge d 4)).withDensity ρ := by
    apply Measure.ext
    intro s hs
    rw [Measure.map_apply (measurable_glue ν) hs,
      withDensity_apply _ (hs.preimage (measurable_glue ν)), withDensity_apply _ hs]
    exact (measurePreserving_glue ν).setLIntegral_comp_preimage hs hρ
  refine ⟨measurable_glue ν, ?_⟩
  unfold doubledGibbs wilsonGibbs gibbsMeasure
  rw [Measure.map_smul _ (measurable_glue ν).aemeasurable, partitionZ_glue]
  exact congrArg (fun μ => (ENNReal.ofReal (partitionZ (configMeasure N (Edge d 4))
    (wilsonGibbsAction (torusPlaquettes d 4)) β))⁻¹ • μ) hmap

theorem integral_glue_wilsonGibbs (ν : Fin d) (β : ℝ)
    (F : ConfigSpace N (Edge d 4) → ℝ) (hF : Measurable F) :
    (∫ Z, F (glue ν Z.1 Z.2) ∂doubledGibbs ν β) =
      ∫ U, F U ∂wilsonGibbs (torusPlaquettes d 4) β := by
  have hm := measurePreserving_glue_wilsonGibbs (N := N) ν β
  rw [← hm.map_eq]
  exact (integral_map hm.measurable.aemeasurable hF.aestronglyMeasurable).symm

theorem integrable_glue_wilsonGibbs_iff (ν : Fin d) (β : ℝ)
    (F : ConfigSpace N (Edge d 4) → ℝ) (hF : Measurable F) :
    Integrable (fun Z => F (glue ν Z.1 Z.2)) (doubledGibbs ν β) ↔
      Integrable F (wilsonGibbs (torusPlaquettes d 4) β) :=
  (measurePreserving_glue_wilsonGibbs ν β).integrable_comp hF.aestronglyMeasurable

/-- Bounded measurable observables are integrable on both sides of the transport. -/
theorem bounded_integral_glue_wilsonGibbs (ν : Fin d) (β : ℝ)
    (F : ConfigSpace N (Edge d 4) → ℝ) (hF : Measurable F) (M : ℝ)
    (hM : ∀ U, |F U| ≤ M) :
    Integrable F (wilsonGibbs (torusPlaquettes d 4) β) ∧
      Integrable (fun Z => F (glue ν Z.1 Z.2)) (doubledGibbs ν β) ∧
      (∫ Z, F (glue ν Z.1 Z.2) ∂doubledGibbs ν β) =
        ∫ U, F U ∂wilsonGibbs (torusPlaquettes d 4) β := by
  letI := wilsonGibbs_isProbability (N := N) (torusPlaquettes d 4) β
  have hi : Integrable F (wilsonGibbs (torusPlaquettes d 4) β) :=
    Integrable.mono' (integrable_const M) hF.aestronglyMeasurable
      (Filter.Eventually.of_forall fun U => by simpa only [Real.norm_eq_abs] using hM U)
  exact ⟨hi, (integrable_glue_wilsonGibbs_iff ν β F hF).mpr hi,
    integral_glue_wilsonGibbs ν β F hF⟩

/-- Actual Wilson expectations as density-weighted doubled Haar integrals. -/
theorem integral_wilsonGibbs_glue_density (ν : Fin d) (β : ℝ)
    (F : ConfigSpace N (Edge d 4) → ℝ) (hF : Measurable F) :
    (∫ U, F U ∂wilsonGibbs (torusPlaquettes d 4) β) =
      (partitionZ (configMeasure N (Edge d 4)) (wilsonGibbsAction (torusPlaquettes d 4)) β)⁻¹ *
        ∫ Z, Real.exp (-β * wilsonGibbsAction (torusPlaquettes d 4) (glue ν Z.1 Z.2)) *
          F (glue ν Z.1 Z.2) ∂((halfMeasure N ν).prod (halfMeasure N ν)) := by
  rw [integral_wilsonGibbs]
  congr 1
  exact (integral_glue ν _
    (((measurable_const.mul (continuous_wilsonGibbsAction _).measurable).exp).mul hF)).symm

/-- A common boundary factor, with identity internal links, is redundant in doubled coordinates. -/
def constantBoundaryHalf (ν : Fin d) (g : GaugeGroup N) : HalfConfig N ν :=
  Sum.elim (fun _ => 1) (fun _ => g)

theorem glue_constantBoundaryHalf (ν : Fin d) (g : GaugeGroup N) :
    glue ν (constantBoundaryHalf ν g) (constantBoundaryHalf ν g) = 1 := by
  funext e
  obtain ⟨i, rfl⟩ := (splitEdge_bijective ν).2 e
  rcases i with p | (e | e)
  · change glue ν _ _ (crossEdge ν p) = 1
    rw [glue_cross]
    simp [crossingValue, boundary, constantBoundaryHalf]
  · change glue ν _ _ e = 1
    rw [glue_internal]
    rfl
  · change glue ν _ _ (linkReflectEdge ν e) = 1
    rw [glue_negative_internal]
    simp [internal, constantBoundaryHalf]

/-- The SU(2), four-dimensional reconstruction really is noninjective. -/
theorem glue_not_injective :
    ¬ Function.Injective (fun Z : HalfConfig 2 (0 : Fin 4) × HalfConfig 2 (0 : Fin 4) =>
      glue (0 : Fin 4) Z.1 Z.2) := by
  intro hinj
  let X : HalfConfig 2 (0 : Fin 4) := constantBoundaryHalf 0 WilsonGibbs.negOneSU2
  let Y : HalfConfig 2 (0 : Fin 4) := constantBoundaryHalf 0 1
  have he : glue (0 : Fin 4) X X = glue (0 : Fin 4) Y Y :=
    (glue_constantBoundaryHalf 0 WilsonGibbs.negOneSU2).trans
      (glue_constantBoundaryHalf 0 (1 : GaugeGroup 2)).symm
  have h : (X, X) = (Y, Y) := @hinj (X, X) (Y, Y) he
  let p : BoundarySite (0 : Fin 4) := ⟨fun _ => 1, Or.inl rfl⟩
  have hg : WilsonGibbs.negOneSU2 = (1 : GaugeGroup 2) :=
    congrArg (fun Z : HalfConfig 2 (0 : Fin 4) × HalfConfig 2 (0 : Fin 4) =>
      Z.1 (.inr p)) h
  have hm := congrArg (fun g : GaugeGroup 2 => (g : Matrix (Fin 2) (Fin 2) ℂ) 0 0) hg
  norm_num [WilsonGibbs.coe_negOneSU2] at hm

example (β : ℝ) :
    MeasurePreserving (fun Z : HalfConfig 2 (0 : Fin 4) × HalfConfig 2 (0 : Fin 4) =>
      glue (0 : Fin 4) Z.1 Z.2) (doubledGibbs 0 β)
        (wilsonGibbs (torusPlaquettes 4 4) β) :=
  measurePreserving_glue_wilsonGibbs 0 β

#check @measurePreserving_glue
#check @linkReflectConfig_glue
#check @measurePreserving_glue_wilsonGibbs
#check @integral_wilsonGibbs_glue_density

assert_pure_kernel Internal
assert_pure_kernel InternalEdge
assert_pure_kernel BoundarySite
assert_pure_kernel HalfEdge
assert_pure_kernel HalfConfig
assert_pure_kernel internal
assert_pure_kernel boundary
assert_pure_kernel halfMeasure
assert_pure_kernel halfMeasure_isProbability
assert_pure_kernel Crossing
assert_pure_kernel CrossingEdge
assert_pure_kernel crossEdge
assert_pure_kernel crossEdge_crossing
assert_pure_kernel crossEndpoint
assert_pure_kernel crossEndpoint_crossEdge
assert_pure_kernel crossEdge_crossEndpoint
assert_pure_kernel crossingEdgeEquiv
assert_pure_kernel crossEdge_injective
assert_pure_kernel four_crossing
assert_pure_kernel crossing_not_internal
assert_pure_kernel four_normal
assert_pure_kernel four_tangent
assert_pure_kernel internal_reflect_iff
assert_pure_kernel link_partition
assert_pure_kernel linkReflectEdge_crossing
assert_pure_kernel FullIndex
assert_pure_kernel splitEdge
assert_pure_kernel splitEdge_bijective
assert_pure_kernel splitEdgeEquiv
assert_pure_kernel crossingValue
assert_pure_kernel FullData
assert_pure_kernel halfData
assert_pure_kernel measurePreserving_crossingValue
assert_pure_kernel measurePreserving_halfData
assert_pure_kernel orient
assert_pure_kernel orient_involutive
assert_pure_kernel continuous_orient
assert_pure_kernel orientEquiv
assert_pure_kernel splitConfigEquiv
assert_pure_kernel splitConfigEquiv_apply
assert_pure_kernel measurePreserving_splitConfig
assert_pure_kernel glue
assert_pure_kernel glue_cross
assert_pure_kernel glue_internal
assert_pure_kernel glue_reflected_internal
assert_pure_kernel glue_cross_one
assert_pure_kernel glue_cross_two
assert_pure_kernel measurePreserving_glue
assert_pure_kernel glue_negative_internal
assert_pure_kernel continuous_glue
assert_pure_kernel measurable_glue
assert_pure_kernel crossingValue_swap
assert_pure_kernel linkReflectConfig_glue
assert_pure_kernel completion
assert_pure_kernel completion_internal
assert_pure_kernel continuous_completion
assert_pure_kernel integral_glue
assert_pure_kernel integrable_glue_iff
assert_pure_kernel partitionZ_glue
assert_pure_kernel doubledGibbs
assert_pure_kernel doubledGibbs_isProbability
assert_pure_kernel measurePreserving_glue_wilsonGibbs
assert_pure_kernel integral_glue_wilsonGibbs
assert_pure_kernel integrable_glue_wilsonGibbs_iff
assert_pure_kernel bounded_integral_glue_wilsonGibbs
assert_pure_kernel integral_wilsonGibbs_glue_density
assert_pure_kernel constantBoundaryHalf
assert_pure_kernel glue_constantBoundaryHalf
assert_pure_kernel glue_not_injective

assert_no_sorry measurePreserving_glue
assert_no_sorry linkReflectConfig_glue
assert_no_sorry measurePreserving_glue_wilsonGibbs
assert_no_sorry integral_wilsonGibbs_glue_density
assert_no_sorry glue_not_injective

#print axioms measurePreserving_glue
#print axioms measurePreserving_glue_wilsonGibbs
#print axioms glue_not_injective

end PhysProof.WilsonLinkHaar
