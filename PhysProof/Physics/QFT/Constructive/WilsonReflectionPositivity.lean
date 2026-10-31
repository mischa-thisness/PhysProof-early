import PhysProof.Physics.QFT.Constructive.WilsonTorusReflection
import PhysProof.Physics.QFT.Constructive.WilsonReflectionKernel
import PhysProof.Physics.QFT.Constructive.WilsonActivatedSwap
import Mathlib.Logic.Function.DependsOn

/-!
# Reflection positivity of the side-four Wilson law

The site reflection cuts the periodic torus along its two fixed planes. The
links lying within those planes form the boundary; every other link belongs
to one of two reflected halves. The genuine Wilson action factors into a
boundary action and two half-actions. Product Haar disintegration then proves
scalar reflection positivity for bounded measurable closed-half observables,
for every real coupling, without a reflection-positivity assumption.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.WilsonReflectionPositivity

open MeasureTheory WilsonConfiguration WilsonGibbs LatticeRectangle WilsonPlaquetteGraph
open WilsonTorusReflection
open scoped ENNReal

variable {N : ℕ}

/-- Tangential links on either fixed plane. -/
def Boundary (ν : Fin 4) (e : Edge 4 4) : Prop :=
  e.2 ≠ ν ∧ (e.1 ν = 0 ∨ e.1 ν = 2)

/-- Links in the open positive half, including its normal links. -/
def Positive (ν : Fin 4) (e : Edge 4 4) : Prop :=
  if e.2 = ν then e.1 ν = 0 ∨ e.1 ν = 1 else e.1 ν = 1

/-- Closed positive-half support, including both fixed planes. -/
def ClosedPositive (ν : Fin 4) : Set (Edge 4 4) :=
  {e | Boundary ν e ∨ Positive ν e}

instance (ν : Fin 4) : DecidablePred (Boundary ν) := fun _ => inferInstanceAs
  (Decidable (_ ≠ _ ∧ (_ = _ ∨ _ = _)))
instance (ν : Fin 4) : DecidablePred (Positive ν) := fun e => by
  unfold Positive; infer_instance

/-- Explicit support convention used by the open-staple construction. -/
theorem closedPositive_iff (ν : Fin 4) (e : Edge 4 4) :
    e ∈ ClosedPositive ν ↔
      if e.2 = ν then e.1 ν = 0 ∨ e.1 ν = 1
      else e.1 ν = 0 ∨ e.1 ν = 1 ∨ e.1 ν = 2 := by
  by_cases h : e.2 = ν
  · simp [ClosedPositive, Boundary, Positive, h]
  · simp only [ClosedPositive, Set.mem_setOf_eq, Boundary, Positive, h, if_false,
      ne_eq, not_false_eq_true, true_and]
    tauto

/-- Boundary links are fixed as labels and are never inverted. -/
theorem reflectEdge_boundary (ν : Fin 4) (e : Edge 4 4) (h : Boundary ν e) :
    reflectEdge ν e = e := by
  have hx := (reflectSite_fixed_iff ν e.1).2 h.2
  simp [reflectEdge, h.1, hx]

private theorem four_boundary (z : ZMod 4) : (z = 0 ∨ z = 2) → z ≠ 1 := by
  revert z; decide

theorem boundary_not_positive (ν : Fin 4) (e : Edge 4 4) (h : Boundary ν e) :
    ¬ Positive ν e := by
  simpa only [Positive, if_neg h.1] using four_boundary (e.1 ν) h.2

private theorem four_normal (z : ZMod 4) :
    (-z - 1 = 0 ∨ -z - 1 = 1) ↔ ¬ (z = 0 ∨ z = 1) := by
  revert z; decide

private theorem four_tangent (z : ZMod 4) :
    -z = 1 ↔ ¬ (z = 0 ∨ z = 2) ∧ z ≠ 1 := by
  revert z; decide

theorem positive_reflect_iff (ν : Fin 4) (e : Edge 4 4) :
    Positive ν (reflectEdge ν e) ↔ ¬ Boundary ν e ∧ ¬ Positive ν e := by
  by_cases hd : e.2 = ν
  · simpa [Positive, Boundary, reflectEdge, hd, back] using four_normal (e.1 ν)
  · simpa [Positive, Boundary, reflectEdge, hd] using four_tangent (e.1 ν)

/-- The three link classes exhaust the genuine stored links disjointly. -/
theorem link_partition (ν : Fin 4) (e : Edge 4 4) :
    Boundary ν e ∨ Positive ν e ∨ Positive ν (reflectEdge ν e) := by
  rw [positive_reflect_iff]
  tauto

abbrev BoundaryEdge (ν : Fin 4) := {e : Edge 4 4 // Boundary ν e}
abbrev PositiveEdge (ν : Fin 4) := {e : Edge 4 4 // Positive ν e}
abbrev SplitEdge (ν : Fin 4) := BoundaryEdge ν ⊕ (PositiveEdge ν ⊕ PositiveEdge ν)

/-- A link in a signed half is sent to its actual stored positive-link label. -/
def splitEdge (ν : Fin 4) : SplitEdge ν → Edge 4 4
  | .inl e => e.1
  | .inr (.inl e) => e.1
  | .inr (.inr e) => reflectEdge ν e.1

theorem splitEdge_bijective (ν : Fin 4) : Function.Bijective (splitEdge ν) := by
  constructor
  · intro a b hab
    rcases a with a | a <;> rcases b with b | b
    · exact congrArg Sum.inl (Subtype.ext hab)
    · rcases b with b | b
      · simp only [splitEdge] at hab
        exact False.elim (boundary_not_positive ν a a.2 (hab.symm ▸ b.2))
      · simp only [splitEdge] at hab
        have hb := (positive_reflect_iff ν (reflectEdge ν b)).1
          (by simpa using b.2)
        exact False.elim (hb.1 (hab ▸ a.2))
    · rcases a with a | a
      · simp only [splitEdge] at hab
        exact False.elim (boundary_not_positive ν b b.2 (hab ▸ a.2))
      · simp only [splitEdge] at hab
        have ha := (positive_reflect_iff ν (reflectEdge ν a)).1
          (by simpa using a.2)
        exact False.elim (ha.1 (hab.symm ▸ b.2))
    · rcases a with a | a <;> rcases b with b | b
      · exact congrArg (Sum.inr ∘ Sum.inl) (Subtype.ext hab)
      · simp only [splitEdge] at hab
        have hb := (positive_reflect_iff ν (reflectEdge ν b)).1
          (by simpa using b.2)
        exact False.elim (hb.2 (hab ▸ a.2))
      · simp only [splitEdge] at hab
        have ha := (positive_reflect_iff ν (reflectEdge ν a)).1
          (by simpa using a.2)
        exact False.elim (ha.2 (hab.symm ▸ b.2))
      · have h := congrArg (reflectEdge ν) hab
        simp only [splitEdge, reflectEdge_involutive] at h
        exact congrArg (Sum.inr ∘ Sum.inr) (Subtype.ext h)
  · intro e
    rcases link_partition ν e with hb | hp | hn
    · exact ⟨.inl ⟨e, hb⟩, rfl⟩
    · exact ⟨.inr (.inl ⟨e, hp⟩), rfl⟩
    · exact ⟨.inr (.inr ⟨reflectEdge ν e, hn⟩), reflectEdge_involutive ν e⟩

/-- Reindexing for the boundary and the two independent halves. -/
def splitEdgeEquiv (ν : Fin 4) : SplitEdge ν ≃ Edge 4 4 :=
  Equiv.ofBijective (splitEdge ν) (splitEdge_bijective ν)

/-- Plaquettes whose plane contains the normal direction. -/
def Crosses (ν : Fin 4) (p : TorusPlaq 4 4) : Prop :=
  p.2.1.1 = ν ∨ p.2.1.2 = ν

instance (ν : Fin 4) : DecidablePred (Crosses ν) := fun _ => by unfold Crosses; infer_instance

def BoundaryPlaq (ν : Fin 4) (p : TorusPlaq 4 4) : Prop :=
  ¬ Crosses ν p ∧ (p.1 ν = 0 ∨ p.1 ν = 2)

def PositivePlaq (ν : Fin 4) (p : TorusPlaq 4 4) : Prop :=
  if Crosses ν p then p.1 ν = 0 ∨ p.1 ν = 1 else p.1 ν = 1

instance (ν : Fin 4) : DecidablePred (BoundaryPlaq ν) := fun _ => by
  unfold BoundaryPlaq; infer_instance
instance (ν : Fin 4) : DecidablePred (PositivePlaq ν) := fun _ => by
  unfold PositivePlaq; infer_instance

theorem positivePlaq_reflect_iff (ν : Fin 4) (p : TorusPlaq 4 4) :
    PositivePlaq ν (reflectPlaquette ν p) ↔
      ¬ BoundaryPlaq ν p ∧ ¬ PositivePlaq ν p := by
  by_cases hd : Crosses ν p
  · have hd' : p.2.1.1 = ν ∨ p.2.1.2 = ν := hd
    simpa [PositivePlaq, BoundaryPlaq, Crosses, reflectPlaquette, hd', back]
      using four_normal (p.1 ν)
  · have hd' : ¬ (p.2.1.1 = ν ∨ p.2.1.2 = ν) := hd
    simpa [PositivePlaq, BoundaryPlaq, Crosses, reflectPlaquette, hd']
      using four_tangent (p.1 ν)

/-- Boundary plaquettes use boundary links only. -/
theorem boundaryPlaq_support (ν : Fin 4) (p : TorusPlaq 4 4)
    (hp : BoundaryPlaq ν p) (i : Fin 4) : Boundary ν (plaqTuple p i).1 := by
  rcases hp with ⟨hd, hx⟩
  have hd1 : p.2.1.1 ≠ ν := fun h => hd (Or.inl h)
  have hd2 : p.2.1.2 ≠ ν := fun h => hd (Or.inr h)
  fin_cases i <;>
    simpa [plaqTuple, Boundary, shift, shiftBy, hd1, hd2, Ne.symm hd1, Ne.symm hd2] using hx

/-- Every positive plaquette uses only the closed positive half. -/
theorem positivePlaq_support (ν : Fin 4) (p : TorusPlaq 4 4)
    (hp : PositivePlaq ν p) (i : Fin 4) : (plaqTuple p i).1 ∈ ClosedPositive ν := by
  rw [closedPositive_iff]
  have hne : p.2.1.1 ≠ p.2.1.2 := ne_of_lt p.2.2
  by_cases h1 : p.2.1.1 = ν <;> by_cases h2 : p.2.1.2 = ν
  · exact False.elim (hne (h1.trans h2.symm))
  · simp only [PositivePlaq, Crosses, h1, true_or, if_true] at hp
    fin_cases i <;> simp only [plaqTuple, h1, shift, shiftBy, Nat.cast_one,
      Fin.zero_eta, Fin.isValue, Matrix.cons_val_zero, ↓reduceIte, Fin.mk_one,
      Matrix.cons_val_one, h2, Function.update_self, add_eq_right, Fin.reduceFinMk,
      Matrix.cons_val, ne_eq, Ne.symm h2, not_false_eq_true, Function.update_of_ne]
    all_goals rcases hp with hp | hp <;> simp only [hp] <;> decide
  · simp only [PositivePlaq, Crosses, h2, or_true, if_true] at hp
    fin_cases i <;> simp only [plaqTuple, h2, shift, shiftBy, Nat.cast_one,
      Fin.zero_eta, Fin.isValue, Matrix.cons_val_zero, ↓reduceIte, Fin.mk_one,
      Matrix.cons_val_one, h1, Function.update_self, add_eq_right, Fin.reduceFinMk,
      Matrix.cons_val, ne_eq, Ne.symm h1, not_false_eq_true, Function.update_of_ne]
    all_goals rcases hp with hp | hp <;> simp only [hp] <;> decide
  · simp only [PositivePlaq, Crosses, h1, h2, or_self, if_false] at hp
    fin_cases i <;> simp [plaqTuple, shift, shiftBy, h1, h2, Ne.symm h1, Ne.symm h2, hp]

/-- The boundary contribution to the genuine Wilson action. -/
def boundaryAction (ν : Fin 4) (U : ConfigSpace N (Edge 4 4)) : ℝ :=
  ∑ p : TorusPlaq 4 4, if BoundaryPlaq ν p then plaqAction (plaqTuple p) U else 0

/-- The positive contribution to the genuine Wilson action. -/
def positiveAction (ν : Fin 4) (U : ConfigSpace N (Edge 4 4)) : ℝ :=
  ∑ p : TorusPlaq 4 4, if PositivePlaq ν p then plaqAction (plaqTuple p) U else 0

theorem continuous_boundaryAction (ν : Fin 4) :
    Continuous (boundaryAction (N := N) ν) := by
  unfold boundaryAction
  apply continuous_finsetSum
  intro p _
  by_cases h : BoundaryPlaq ν p
  · simpa [h] using continuous_plaqAction (N := N) (plaqTuple p)
  · simpa [h] using (continuous_const : Continuous (fun _ : ConfigSpace N (Edge 4 4) => (0 : ℝ)))

theorem continuous_positiveAction (ν : Fin 4) :
    Continuous (positiveAction (N := N) ν) := by
  unfold positiveAction
  apply continuous_finsetSum
  intro p _
  by_cases h : PositivePlaq ν p
  · simpa [h] using continuous_plaqAction (N := N) (plaqTuple p)
  · simpa [h] using (continuous_const : Continuous (fun _ : ConfigSpace N (Edge 4 4) => (0 : ℝ)))

theorem boundaryAction_dependsOn (ν : Fin 4) :
    DependsOn (boundaryAction (N := N) ν) {e | Boundary ν e} := by
  intro U V h
  apply Finset.sum_congr rfl
  intro p _
  split_ifs with hp
  · exact plaqAction_congr_tuple _ _ _ fun i => h _ (boundaryPlaq_support ν p hp i)
  · rfl

theorem positiveAction_dependsOn (ν : Fin 4) :
    DependsOn (positiveAction (N := N) ν) (ClosedPositive ν) := by
  intro U V h
  apply Finset.sum_congr rfl
  intro p _
  split_ifs with hp
  · exact plaqAction_congr_tuple _ _ _ fun i => h _ (positivePlaq_support ν p hp i)
  · rfl

/-- The whole genuine action splits without any plaquette crossing between
both open halves. Boundary plaquettes occur exactly once. -/
theorem wilsonAction_split (ν : Fin 4) (U : ConfigSpace N (Edge 4 4)) :
    wilsonGibbsAction (torusPlaquettes 4 4) U =
      boundaryAction ν U + positiveAction ν U + positiveAction ν (reflectConfig ν U) := by
  have hre : positiveAction ν (reflectConfig ν U) =
      ∑ p : TorusPlaq 4 4,
        if PositivePlaq ν (reflectPlaquette ν p) then plaqAction (plaqTuple p) U else 0 := by
    unfold positiveAction
    simp only [plaqAction, plaqObservable_reflectConfig]
    simpa only [reflectPlaquetteEquiv, Equiv.coe_fn_mk, reflectPlaquette_involutive] using
      (reflectPlaquetteEquiv ν).sum_comp
        (fun p => if PositivePlaq ν (reflectPlaquette ν p)
          then 1 - plaqObservable (plaqTuple p) U else 0)
  rw [hre, wilsonGibbsAction_torusPlaquettes]
  change (∑ p : TorusPlaq 4 4, plaqAction (plaqTuple p) U) = _
  unfold boundaryAction positiveAction
  rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro p _
  by_cases hb : BoundaryPlaq ν p
  · have hp : ¬ PositivePlaq ν p := by
      simpa only [PositivePlaq, if_neg hb.1] using four_boundary (p.1 ν) hb.2
    simp [hb, hp, positivePlaq_reflect_iff]
  · by_cases hp : PositivePlaq ν p <;> simp [hb, hp, positivePlaq_reflect_iff]

/-- Boundary data and two copies of positive-half data. -/
abbrev SplitConfig (N : ℕ) (ν : Fin 4) :=
  ConfigSpace N (BoundaryEdge ν) ×
    (ConfigSpace N (PositiveEdge ν) × ConfigSpace N (PositiveEdge ν))

/-- Inversion is necessary only for reflected normal links. -/
def orient (ν : Fin 4) (i : SplitEdge ν) (g : GaugeGroup N) : GaugeGroup N :=
  match i with
  | .inr (.inr e) => if e.1.2 = ν then g⁻¹ else g
  | _ => g

theorem orient_involutive (ν : Fin 4) (i : SplitEdge ν) (g : GaugeGroup N) :
    orient ν i (orient ν i g) = g := by
  rcases i with i | (i | i) <;> simp [orient]
  split_ifs <;> simp

def orientEquiv (ν : Fin 4) (i : SplitEdge ν) : GaugeGroup N ≃ᵐ GaugeGroup N where
  toFun := orient ν i
  invFun := orient ν i
  left_inv := orient_involutive ν i
  right_inv := orient_involutive ν i
  measurable_toFun := by
    rcases i with i | (i | i)
    · exact measurable_id
    · exact measurable_id
    · change Measurable (fun g : GaugeGroup N => if i.1.2 = ν then g⁻¹ else g)
      by_cases h : i.1.2 = ν
      · simpa only [if_pos h] using (measurable_inv : Measurable (Inv.inv : GaugeGroup N → _))
      · simp only [if_neg h]
        change Measurable (id : GaugeGroup N → _)
        exact measurable_id
  measurable_invFun := by
    rcases i with i | (i | i)
    · exact measurable_id
    · exact measurable_id
    · change Measurable (fun g : GaugeGroup N => if i.1.2 = ν then g⁻¹ else g)
      by_cases h : i.1.2 = ν
      · simpa only [if_pos h] using (measurable_inv : Measurable (Inv.inv : GaugeGroup N → _))
      · simp only [if_neg h]
        change Measurable (id : GaugeGroup N → _)
        exact measurable_id

/-- Three independent link families, with the reflected half already oriented
in the convention of `reflectConfig`. -/
def splitConfigEquiv (ν : Fin 4) : ConfigSpace N (Edge 4 4) ≃ᵐ SplitConfig N ν :=
  (MeasurableEquiv.piCongrLeft (fun _ => GaugeGroup N) (splitEdgeEquiv ν)).symm |>.trans
    ((MeasurableEquiv.piCongrRight (orientEquiv ν)).trans
      ((MeasurableEquiv.sumPiEquivProdPi (fun _ : SplitEdge ν => GaugeGroup N)).trans
        (MeasurableEquiv.prodCongr (MeasurableEquiv.refl _)
          (MeasurableEquiv.sumPiEquivProdPi
            (fun _ : PositiveEdge ν ⊕ PositiveEdge ν => GaugeGroup N)))))

/-- The split is the actual boundary, positive, and reflected-positive restriction. -/
theorem splitConfigEquiv_apply (ν : Fin 4) (U : ConfigSpace N (Edge 4 4)) :
    splitConfigEquiv ν U =
      (fun b : BoundaryEdge ν => U b,
        (fun p : PositiveEdge ν => U p, fun p : PositiveEdge ν => reflectConfig ν U p)) := by
  rfl

/-- Product Haar disintegrates into boundary Haar and two identical half Haar laws. -/
theorem measurePreserving_splitConfig (ν : Fin 4) :
    MeasurePreserving (splitConfigEquiv (N := N) ν) (configMeasure N (Edge 4 4))
      ((configMeasure N (BoundaryEdge ν)).prod
        ((configMeasure N (PositiveEdge ν)).prod (configMeasure N (PositiveEdge ν)))) := by
  letI := suHaar_inv_invariant N
  have hi : ∀ i : SplitEdge ν,
      MeasurePreserving (orientEquiv (N := N) ν i) (suHaar N) (suHaar N) := by
    intro i
    rcases i with i | (i | i)
    · exact MeasurePreserving.id _
    · exact MeasurePreserving.id _
    · change MeasurePreserving (fun g : GaugeGroup N => if i.1.2 = ν then g⁻¹ else g) _ _
      by_cases h : i.1.2 = ν
      · simpa only [if_pos h] using
          Measure.measurePreserving_inv (suHaar N)
      · simp only [if_neg h]
        change MeasurePreserving (id : GaugeGroup N → _) (suHaar N) (suHaar N)
        exact MeasurePreserving.id (suHaar N)
  have h1 := (measurePreserving_piCongrLeft
    (fun _ : Edge 4 4 => suHaar N) (splitEdgeEquiv ν)).symm
  have h2 := measurePreserving_pi (fun _ : SplitEdge ν => suHaar N)
    (fun _ : SplitEdge ν => suHaar N) hi
  have h3 := measurePreserving_sumPiEquivProdPi (fun _ : SplitEdge ν => suHaar N)
  have h4 := (MeasurePreserving.id (configMeasure N (BoundaryEdge ν))).prod
    (measurePreserving_sumPiEquivProdPi
      (fun _ : PositiveEdge ν ⊕ PositiveEdge ν => suHaar N))
  exact h4.comp (h3.comp (h2.comp h1))

/-- Reassemble the actual links from boundary and oriented half data. -/
def glue (ν : Fin 4) : SplitConfig N ν → ConfigSpace N (Edge 4 4) :=
  (splitConfigEquiv ν).symm

@[simp] theorem glue_boundary (ν : Fin 4) (t : SplitConfig N ν) (b : BoundaryEdge ν) :
    glue ν t b = t.1 b := by
  have h := congrArg (fun s : SplitConfig N ν => s.1 b)
    ((splitConfigEquiv ν).apply_symm_apply t)
  exact h

@[simp] theorem glue_positive (ν : Fin 4) (t : SplitConfig N ν) (p : PositiveEdge ν) :
    glue ν t p = t.2.1 p := by
  have h := congrArg (fun s : SplitConfig N ν => s.2.1 p)
    ((splitConfigEquiv ν).apply_symm_apply t)
  exact h

@[simp] theorem reflect_glue_positive (ν : Fin 4) (t : SplitConfig N ν)
    (p : PositiveEdge ν) : reflectConfig ν (glue ν t) p = t.2.2 p := by
  have h := congrArg (fun s : SplitConfig N ν => s.2.2 p)
    ((splitConfigEquiv ν).apply_symm_apply t)
  exact h

@[simp] theorem reflectConfig_boundary (ν : Fin 4) (U : ConfigSpace N (Edge 4 4))
    (b : BoundaryEdge ν) : reflectConfig ν U b = U b := by
  simp [reflectConfig, b.2.1, reflectEdge_boundary ν b b.2]

/-- A closed-half observable ignores the unused negative coordinates. -/
theorem dependsOn_glue {Y : Type*} (ν : Fin 4)
    {F : ConfigSpace N (Edge 4 4) → Y} (hF : DependsOn F (ClosedPositive ν))
    (t : SplitConfig N ν) : F (glue ν t) = F (glue ν (t.1, t.2.1, 1)) := by
  apply hF
  intro e he
  rcases he with hb | hp
  · exact (glue_boundary ν t ⟨e, hb⟩).trans (glue_boundary ν (t.1, t.2.1, 1) ⟨e, hb⟩).symm
  · exact (glue_positive ν t ⟨e, hp⟩).trans (glue_positive ν (t.1, t.2.1, 1) ⟨e, hp⟩).symm

/-- After reflection the same observable reads the other half. -/
theorem dependsOn_reflect_glue {Y : Type*} (ν : Fin 4)
    {F : ConfigSpace N (Edge 4 4) → Y} (hF : DependsOn F (ClosedPositive ν))
    (t : SplitConfig N ν) : F (reflectConfig ν (glue ν t)) =
      F (glue ν (t.1, t.2.2, 1)) := by
  apply hF
  intro e he
  rcases he with hb | hp
  · change reflectConfig ν (glue ν t) (⟨e, hb⟩ : BoundaryEdge ν) = _
    rw [reflectConfig_boundary, glue_boundary]
    exact (glue_boundary ν (t.1, t.2.2, 1) ⟨e, hb⟩).symm
  · exact (reflect_glue_positive ν t ⟨e, hp⟩).trans (glue_positive ν (t.1, t.2.2, 1) ⟨e, hp⟩).symm

theorem boundaryAction_glue (ν : Fin 4) (t : SplitConfig N ν) :
    boundaryAction ν (glue ν t) = boundaryAction ν (glue ν (t.1, 1, 1)) := by
  apply boundaryAction_dependsOn ν
  intro e he
  exact (glue_boundary ν t ⟨e, he⟩).trans (glue_boundary ν (t.1, 1, 1) ⟨e, he⟩).symm

-- The explicit measurable equivalence expands deeply during elaboration.
set_option maxRecDepth 10000 in
/-- Scalar reflection positivity for the actual, full side-four Wilson law.
No positivity of the coupling is required for site reflection through fixed planes. -/
theorem scalar_reflection_positive (ν : Fin 4) (β : ℝ)
    (F : ConfigSpace N (Edge 4 4) → ℝ) (hF : Measurable F)
    (hFb : ∃ M, ∀ U, |F U| ≤ M) (hFl : DependsOn F (ClosedPositive ν)) :
    0 ≤ ∫ U, F U * F (reflectConfig ν U) ∂wilsonGibbs (torusPlaquettes 4 4) β := by
  let B := ConfigSpace N (BoundaryEdge ν)
  let H := ConfigSpace N (PositiveEdge ν)
  let μ := configMeasure N (BoundaryEdge ν)
  let η := configMeasure N (PositiveEdge ν)
  let c : B → ℝ := fun z => Real.exp (-β * boundaryAction ν (glue ν (z, 1, 1)))
  let f : B → H → ℝ := fun z x =>
    Real.exp (-β * positiveAction ν (glue ν (z, x, 1))) * F (glue ν (z, x, 1))
  have hgm : Measurable (glue (N := N) ν) := (splitConfigEquiv ν).symm.measurable
  have hzm : Measurable (fun z : B => glue ν (z, (1 : H), (1 : H))) :=
    hgm.comp (measurable_id.prodMk (measurable_const.prodMk measurable_const))
  have hxm : Measurable (fun p : B × H => glue ν (p.1, p.2, (1 : H))) :=
    hgm.comp (measurable_fst.prodMk (measurable_snd.prodMk measurable_const))
  have hba : Measurable (boundaryAction (N := N) ν) :=
    (continuous_boundaryAction ν).measurable
  have hpa : Measurable (positiveAction (N := N) ν) :=
    (continuous_positiveAction ν).measurable
  have hcm : Measurable c := by
    change Measurable (fun z : B => Real.exp (-β * boundaryAction ν (glue ν (z, 1, 1))))
    exact ((hba.comp hzm).const_mul (-β)).exp
  have hfm : Measurable (Function.uncurry f) := by
    change Measurable (fun p : B × H =>
      Real.exp (-β * positiveAction ν (glue ν (p.1, p.2, 1))) * F (glue ν (p.1, p.2, 1)))
    exact (((hpa.comp hxm).const_mul (-β)).exp).mul (hF.comp hxm)
  obtain ⟨A, hA0, hA⟩ := exists_abs_le (boundaryAction (N := N) ν)
    (continuous_boundaryAction (N := N) ν)
  obtain ⟨D, hD0, hD⟩ := exists_abs_le (positiveAction (N := N) ν)
    (continuous_positiveAction (N := N) ν)
  obtain ⟨M, hM⟩ := hFb
  have hexp {a C : ℝ} (ha : |a| ≤ C) : |Real.exp (-β * a)| ≤ Real.exp (|β| * C) := by
    rw [abs_of_pos (Real.exp_pos _)]
    apply Real.exp_le_exp.mpr
    calc
      -β * a ≤ |-β * a| := le_abs_self _
      _ = |β| * |a| := by rw [abs_mul, abs_neg]
      _ ≤ |β| * C := mul_le_mul_of_nonneg_left ha (abs_nonneg _)
  have hc : ∀ z, |c z| ≤ Real.exp (|β| * A) := fun z => hexp (hA _)
  have hf : ∀ z x, |f z x| ≤ Real.exp (|β| * D) * |M| := by
    intro z x
    dsimp [f]
    rw [abs_mul]
    exact mul_le_mul (hexp (hD _)) ((hM _).trans (le_abs_self M))
      (abs_nonneg _) (le_of_lt (Real.exp_pos _))
  have hpos := WilsonReflectionKernel.bounded_self_pairing_nonneg μ η hcm hfm
    (fun z => le_of_lt (Real.exp_pos _)) hc hf
  have hid (t : SplitConfig N ν) :
      Real.exp (-β * wilsonGibbsAction (torusPlaquettes 4 4) (glue ν t)) *
        (F (glue ν t) * F (reflectConfig ν (glue ν t))) =
      c t.1 * (f t.1 t.2.1 * f t.1 t.2.2) := by
    rw [wilsonAction_split, boundaryAction_glue,
      dependsOn_glue ν (positiveAction_dependsOn ν),
      dependsOn_reflect_glue ν (positiveAction_dependsOn ν),
      dependsOn_glue ν hFl, dependsOn_reflect_glue ν hFl]
    dsimp only [c, f]
    rw [mul_add, mul_add, Real.exp_add, Real.exp_add]
    ring
  rw [integral_wilsonGibbs]
  apply mul_nonneg (inv_nonneg.mpr (le_of_lt (wilsonPartitionZ_pos _ _)))
  have htransport := (measurePreserving_splitConfig (N := N) ν).symm.integral_comp
    (splitConfigEquiv ν).symm.measurableEmbedding
    (fun U => Real.exp (-β * wilsonGibbsAction (torusPlaquettes 4 4) U) *
      (F U * F (reflectConfig ν U)))
  rw [← htransport]
  simpa only [← hid, glue, μ, η] using hpos

/-- The reflected product is genuinely integrable under the normalized law. -/
theorem integrable_reflected_pairing (ν : Fin 4) (β : ℝ)
    (F : ConfigSpace N (Edge 4 4) → ℝ) (hF : Measurable F)
    (hFb : ∃ M, ∀ U, |F U| ≤ M) :
    Integrable (fun U => F U * F (reflectConfig ν U))
      (wilsonGibbs (torusPlaquettes 4 4) β) := by
  letI := wilsonGibbs_isProbability (N := N) (torusPlaquettes 4 4) β
  obtain ⟨M, hM⟩ := hFb
  apply Integrable.mono' (integrable_const (|M| * |M|))
    (hF.mul (hF.comp (measurable_reflectConfig ν))).aestronglyMeasurable
  exact Filter.Eventually.of_forall fun U => by
    simp only [Pi.mul_apply, Function.comp_apply, Real.norm_eq_abs, abs_mul]
    exact mul_le_mul ((hM _).trans (le_abs_self M)) ((hM _).trans (le_abs_self M))
      (abs_nonneg _) (abs_nonneg _)

/-- A single normal link is an explicit nonconstant closed-half observable. -/
def linkTrace (ν : Fin 4) (U : ConfigSpace 2 (Edge 4 4)) : ℝ :=
  WilsonTorusSymmetry.normalizedTrace (U ((0 : Site 4 4), ν))

theorem continuous_linkTrace (ν : Fin 4) : Continuous (linkTrace ν) := by
  unfold linkTrace WilsonTorusSymmetry.normalizedTrace
  exact continuous_const.mul (Complex.continuous_re.comp
    ((continuous_subtype_val.comp (continuous_apply ((0 : Site 4 4), ν))).matrix_trace))

theorem linkTrace_dependsOn (ν : Fin 4) : DependsOn (linkTrace ν) (ClosedPositive ν) := by
  intro U V h
  unfold linkTrace
  rw [h ((0 : Site 4 4), ν) (by simp [ClosedPositive, Positive])]

theorem linkTrace_one (ν : Fin 4) : linkTrace ν 1 = 1 := by
  norm_num [linkTrace, WilsonTorusSymmetry.normalizedTrace, Matrix.trace, Fin.sum_univ_two]

theorem linkTrace_centerFlip (ν : Fin 4) :
    linkTrace ν (centerFlip ((0 : Site 4 4), ν)) = -1 := by
  norm_num [linkTrace, WilsonTorusSymmetry.normalizedTrace, centerFlip, coe_negOneSU2,
    Matrix.trace, Fin.sum_univ_two]

/-- The scalar theorem applies to this nonconstant control at every real coupling. -/
theorem linkTrace_reflected_nonneg (ν : Fin 4) (β : ℝ) :
    0 ≤ ∫ U, linkTrace ν U * linkTrace ν (reflectConfig ν U)
      ∂wilsonGibbs (torusPlaquettes 4 4) β := by
  obtain ⟨M, _, hM⟩ := exists_abs_le (linkTrace ν) (continuous_linkTrace ν)
  exact scalar_reflection_positive ν β _ (continuous_linkTrace ν).measurable
    ⟨M, hM⟩ (linkTrace_dependsOn ν)

example : linkTrace (0 : Fin 4) 1 ≠
    linkTrace 0 (centerFlip ((0 : Site 4 4), 0)) := by
  rw [linkTrace_one, linkTrace_centerFlip]
  norm_num

example : 0 ≤ ∫ U, linkTrace 0 U * linkTrace 0 (reflectConfig 0 U)
    ∂wilsonGibbs (torusPlaquettes 4 4) (-1) := linkTrace_reflected_nonneg 0 (-1)

#check @scalar_reflection_positive
#check @measurePreserving_splitConfig
#check @wilsonAction_split

assert_pure_kernel Boundary
assert_pure_kernel Positive
assert_pure_kernel ClosedPositive
assert_pure_kernel closedPositive_iff
assert_pure_kernel reflectEdge_boundary
assert_pure_kernel four_boundary
assert_pure_kernel boundary_not_positive
assert_pure_kernel four_normal
assert_pure_kernel four_tangent
assert_pure_kernel positive_reflect_iff
assert_pure_kernel link_partition
assert_pure_kernel BoundaryEdge
assert_pure_kernel PositiveEdge
assert_pure_kernel SplitEdge
assert_pure_kernel splitEdge
assert_pure_kernel splitEdge_bijective
assert_pure_kernel splitEdgeEquiv
assert_pure_kernel Crosses
assert_pure_kernel BoundaryPlaq
assert_pure_kernel PositivePlaq
assert_pure_kernel positivePlaq_reflect_iff
assert_pure_kernel boundaryPlaq_support
assert_pure_kernel positivePlaq_support
assert_pure_kernel boundaryAction
assert_pure_kernel positiveAction
assert_pure_kernel continuous_boundaryAction
assert_pure_kernel continuous_positiveAction
assert_pure_kernel boundaryAction_dependsOn
assert_pure_kernel positiveAction_dependsOn
assert_pure_kernel wilsonAction_split
assert_pure_kernel SplitConfig
assert_pure_kernel orient
assert_pure_kernel orient_involutive
assert_pure_kernel orientEquiv
assert_pure_kernel splitConfigEquiv
assert_pure_kernel splitConfigEquiv_apply
assert_pure_kernel measurePreserving_splitConfig
assert_pure_kernel glue
assert_pure_kernel glue_boundary
assert_pure_kernel glue_positive
assert_pure_kernel reflect_glue_positive
assert_pure_kernel reflectConfig_boundary
assert_pure_kernel dependsOn_glue
assert_pure_kernel dependsOn_reflect_glue
assert_pure_kernel boundaryAction_glue
assert_pure_kernel scalar_reflection_positive
assert_pure_kernel integrable_reflected_pairing
assert_pure_kernel linkTrace
assert_pure_kernel continuous_linkTrace
assert_pure_kernel linkTrace_dependsOn
assert_pure_kernel linkTrace_one
assert_pure_kernel linkTrace_centerFlip
assert_pure_kernel linkTrace_reflected_nonneg

#print axioms scalar_reflection_positive
#print axioms measurePreserving_splitConfig
#print axioms wilsonAction_split
#print axioms integrable_reflected_pairing
#print axioms linkTrace_reflected_nonneg

end PhysProof.WilsonReflectionPositivity
