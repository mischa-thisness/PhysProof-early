import PhysProof.Physics.QFT.Constructive.WilsonLinkReflection
import PhysProof.Physics.QFT.Constructive.WilsonReflectionPositivity

/-!
# Link reflection and the side-four Wilson interaction

Link reflection cuts normal edges at their midpoints. Internal plaquettes
belong to one of two reflected halves; crossing plaquettes at both cuts supply
the positive exponential interaction. This file proves the plaquette partition
and exact decomposition of the actual finite Wilson action.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.WilsonLinkAction

open MeasureTheory WilsonConfiguration WilsonGibbs LatticeRectangle WilsonPlaquetteGraph
open WilsonTorusReflection WilsonLinkReflection
open scoped ENNReal

variable {N : ℕ}

/-- The crossing square contracts to the pairing of its two half transports.
The order of the four SU(N) factors is retained exactly. -/
theorem crossing_trace (a b c d u v : GaugeGroup N) :
    WilsonTorusSymmetry.normalizedTrace ((b⁻¹ * a) * u * (d⁻¹ * c)⁻¹ * v⁻¹) =
      WilsonTorusSymmetry.normalizedTrace ((a * u * c⁻¹) * (b * v * d⁻¹)⁻¹) := by
  have h : (b⁻¹ * a) * u * (d⁻¹ * c)⁻¹ * v⁻¹ =
      b⁻¹ * ((a * u * c⁻¹) * (b * v * d⁻¹)⁻¹) * (b⁻¹)⁻¹ := by group
  rw [h, normalizedTrace_conj]

/-- Swapping the halves does not change the real normalized trace pairing. -/
theorem trace_pair_symm (A B : GaugeGroup N) :
    WilsonTorusSymmetry.normalizedTrace (A * B⁻¹) =
      WilsonTorusSymmetry.normalizedTrace (B * A⁻¹) := by
  rw [← WilsonTorusSymmetry.normalizedTrace_inv (A * B⁻¹)]
  simp

/-- The plaquette plane contains the reflection normal. -/
def Crosses (ν : Fin 4) (p : TorusPlaq 4 4) : Prop :=
  p.2.1.1 = ν ∨ p.2.1.2 = ν

instance (ν : Fin 4) : DecidablePred (Crosses ν) := fun _ => by
  unfold Crosses; infer_instance

/-- Plaquettes crossing either midpoint cut. Both cuts are included. -/
def CrossingPlaq (ν : Fin 4) (p : TorusPlaq 4 4) : Prop :=
  Crosses ν p ∧ (p.1 ν = 0 ∨ p.1 ν = 2)

/-- Plaquettes lying entirely within the positive sites one and two. -/
def PositivePlaq (ν : Fin 4) (p : TorusPlaq 4 4) : Prop :=
  if Crosses ν p then p.1 ν = 1 else p.1 ν = 1 ∨ p.1 ν = 2

instance (ν : Fin 4) : DecidablePred (CrossingPlaq ν) := fun _ => by
  unfold CrossingPlaq; infer_instance
instance (ν : Fin 4) : DecidablePred (PositivePlaq ν) := fun _ => by
  unfold PositivePlaq; infer_instance

private theorem four_normal (z : ZMod 4) :
    -z = 1 ↔ ¬ (z = 0 ∨ z = 2) ∧ z ≠ 1 := by
  revert z; decide

private theorem four_tangent (z : ZMod 4) :
    (1 - z = 1 ∨ 1 - z = 2) ↔ ¬ (z = 1 ∨ z = 2) := by
  revert z; decide

/-- The reflected positive plaquettes are precisely the negative internal ones. -/
theorem positivePlaq_reflect_iff (ν : Fin 4) (p : TorusPlaq 4 4) :
    PositivePlaq ν (linkReflectPlaquette ν p) ↔
      ¬ CrossingPlaq ν p ∧ ¬ PositivePlaq ν p := by
  by_cases hd : Crosses ν p
  · have hd' : p.2.1.1 = ν ∨ p.2.1.2 = ν := hd
    simpa [PositivePlaq, CrossingPlaq, Crosses, linkReflectPlaquette, hd']
      using four_normal (p.1 ν)
  · have hd' : ¬ (p.2.1.1 = ν ∨ p.2.1.2 = ν) := hd
    simpa [PositivePlaq, CrossingPlaq, Crosses, linkReflectPlaquette,
      linkReflectSite, hd'] using four_tangent (p.1 ν)

theorem crossingPlaq_not_positive (ν : Fin 4) (p : TorusPlaq 4 4)
    (hp : CrossingPlaq ν p) : ¬ PositivePlaq ν p := by
  simp only [PositivePlaq, if_pos hp.1]
  rcases hp.2 with hx | hx <;> simp only [hx] <;> decide

/-- Every plaquette occurs in exactly one of the three contributions. -/
theorem plaquette_partition (ν : Fin 4) (p : TorusPlaq 4 4) :
    CrossingPlaq ν p ∨ PositivePlaq ν p ∨ PositivePlaq ν (linkReflectPlaquette ν p) := by
  rw [positivePlaq_reflect_iff]
  tauto

/-- Every link of a positive internal plaquette stays inside the same half. -/
theorem positivePlaq_support (ν : Fin 4) (p : TorusPlaq 4 4)
    (hp : PositivePlaq ν p) (i : Fin 4) :
    if (plaqTuple p i).1.2 = ν then (plaqTuple p i).1.1 ν = 1
    else (plaqTuple p i).1.1 ν = 1 ∨ (plaqTuple p i).1.1 ν = 2 := by
  have hne : p.2.1.1 ≠ p.2.1.2 := ne_of_lt p.2.2
  by_cases h1 : p.2.1.1 = ν <;> by_cases h2 : p.2.1.2 = ν
  · exact False.elim (hne (h1.trans h2.symm))
  · simp only [PositivePlaq, Crosses, h1, true_or, if_true] at hp
    fin_cases i <;> simp [plaqTuple, h1, h2, Ne.symm h2, shift, shiftBy, hp,
      show (1 : ZMod 4) + 1 = 2 by decide]
  · simp only [PositivePlaq, Crosses, h2, or_true, if_true] at hp
    fin_cases i <;> simp [plaqTuple, h2, h1, Ne.symm h1, shift, shiftBy, hp,
      show (1 : ZMod 4) + 1 = 2 by decide]
  · simp only [PositivePlaq, Crosses, h1, h2, or_self, if_false] at hp
    fin_cases i <;> simp [plaqTuple, shift, shiftBy, h1, h2, Ne.symm h1, Ne.symm h2, hp]

/-- The action of the internal positive plaquettes. -/
def positiveAction (ν : Fin 4) (U : ConfigSpace N (Edge 4 4)) : ℝ :=
  ∑ p : TorusPlaq 4 4, if PositivePlaq ν p then plaqAction (plaqTuple p) U else 0

/-- The crossing action, retaining the two distinct midpoint cuts. -/
def crossingAction (ν : Fin 4) (U : ConfigSpace N (Edge 4 4)) : ℝ :=
  ∑ p : TorusPlaq 4 4, if CrossingPlaq ν p then plaqAction (plaqTuple p) U else 0

theorem continuous_positiveAction (ν : Fin 4) :
    Continuous (positiveAction (N := N) ν) := by
  unfold positiveAction
  apply continuous_finset_sum
  intro p _
  by_cases h : PositivePlaq ν p
  · simpa [h] using continuous_plaqAction (N := N) (plaqTuple p)
  · simpa [h] using (continuous_const : Continuous (fun _ : ConfigSpace N (Edge 4 4) => (0 : ℝ)))

theorem continuous_crossingAction (ν : Fin 4) :
    Continuous (crossingAction (N := N) ν) := by
  unfold crossingAction
  apply continuous_finset_sum
  intro p _
  by_cases h : CrossingPlaq ν p
  · simpa [h] using continuous_plaqAction (N := N) (plaqTuple p)
  · simpa [h] using (continuous_const : Continuous (fun _ : ConfigSpace N (Edge 4 4) => (0 : ℝ)))

/-- Exact decomposition of the full torus action into both internal halves
and all crossing plaquettes. No coupling or positivity premise is involved. -/
theorem wilsonAction_split (ν : Fin 4) (U : ConfigSpace N (Edge 4 4)) :
    wilsonGibbsAction (torusPlaquettes 4 4) U =
      crossingAction ν U + positiveAction ν U +
        positiveAction ν (linkReflectConfig ν U) := by
  have hre : positiveAction ν (linkReflectConfig ν U) =
      ∑ p : TorusPlaq 4 4,
        if PositivePlaq ν (linkReflectPlaquette ν p) then plaqAction (plaqTuple p) U else 0 := by
    unfold positiveAction
    simp only [plaqAction, plaqObservable_linkReflectConfig]
    simpa only [linkReflectPlaquetteEquiv, Equiv.coe_fn_mk, linkReflectPlaquette_involutive] using
      (linkReflectPlaquetteEquiv ν).sum_comp
        (fun p => if PositivePlaq ν (linkReflectPlaquette ν p)
          then 1 - plaqObservable (plaqTuple p) U else 0)
  rw [hre, wilsonGibbsAction_torusPlaquettes]
  change (∑ p : TorusPlaq 4 4, plaqAction (plaqTuple p) U) = _
  unfold crossingAction positiveAction
  rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro p _
  by_cases hc : CrossingPlaq ν p
  · simp [hc, crossingPlaq_not_positive ν p hc, positivePlaq_reflect_iff]
  · by_cases hp : PositivePlaq ν p <;> simp [hc, hp, positivePlaq_reflect_iff]

abbrev CrossingPlaquette (ν : Fin 4) := {p : TorusPlaq 4 4 // CrossingPlaq ν p}

/-- The tangential direction of a crossing plaquette, independent of the
canonical ordering of the two directions in `TorusPlaq`. -/
def crossingDirection (ν : Fin 4) (p : CrossingPlaquette ν) : Fin 4 :=
  if p.1.2.1.1 = ν then p.1.2.1.2 else p.1.2.1.1

theorem crossingDirection_ne (ν : Fin 4) (p : CrossingPlaquette ν) :
    crossingDirection ν p ≠ ν := by
  unfold crossingDirection
  split_ifs with h
  · exact fun h' => (ne_of_lt p.1.2.2) (h.trans h'.symm)
  · exact h

/-- The positive-side endpoint of the crossing plaquette's normal links. -/
def crossingSite (ν : Fin 4) (p : CrossingPlaquette ν) : Site 4 4 :=
  if p.1.1 ν = 0 then shift p.1.1 ν else p.1.1

theorem crossingSite_mem (ν : Fin 4) (p : CrossingPlaquette ν) :
    crossingSite ν p ν = 1 ∨ crossingSite ν p ν = 2 := by
  rcases p.2.2 with h | h
  · simp [crossingSite, h, shift, shiftBy]
  · have hn : ¬ p.1.1 ν = 0 := by rw [h]; decide
    simp only [crossingSite, if_neg hn]
    exact Or.inr h

theorem crossingSite_shift_mem (ν : Fin 4) (p : CrossingPlaquette ν) :
    shift (crossingSite ν p) (crossingDirection ν p) ν = 1 ∨
      shift (crossingSite ν p) (crossingDirection ν p) ν = 2 := by
  simpa [shift, shiftBy, Ne.symm (crossingDirection_ne ν p)] using crossingSite_mem ν p

example (ν : Fin 4) (p : TorusPlaq 4 4) (h : Crosses ν p) (hx : p.1 ν = 2) :
    CrossingPlaq ν p := ⟨h, Or.inr hx⟩

example (ν : Fin 4) (p : TorusPlaq 4 4) (h : Crosses ν p) (hx : p.1 ν = 1) :
    PositivePlaq ν p := by simp [PositivePlaq, h, hx]

assert_pure_kernel crossing_trace
assert_pure_kernel trace_pair_symm
assert_pure_kernel Crosses
assert_pure_kernel CrossingPlaq
assert_pure_kernel PositivePlaq
assert_pure_kernel four_normal
assert_pure_kernel four_tangent
assert_pure_kernel positivePlaq_reflect_iff
assert_pure_kernel crossingPlaq_not_positive
assert_pure_kernel plaquette_partition
assert_pure_kernel positivePlaq_support
assert_pure_kernel positiveAction
assert_pure_kernel crossingAction
assert_pure_kernel continuous_positiveAction
assert_pure_kernel continuous_crossingAction
assert_pure_kernel wilsonAction_split
assert_pure_kernel CrossingPlaquette
assert_pure_kernel crossingDirection
assert_pure_kernel crossingDirection_ne
assert_pure_kernel crossingSite
assert_pure_kernel crossingSite_mem
assert_pure_kernel crossingSite_shift_mem

#print axioms wilsonAction_split
#print axioms positivePlaq_support
#print axioms crossing_trace

end PhysProof.WilsonLinkAction
