/-
Copyright (c) 2026 PhysProof Contributors.
Released under CC0 1.0 Universal as described in the file LICENSE.
-/

import PhysProof.Analysis.UnboundedOperator.BorelPVM
import PhysProof.Analysis.UnboundedOperator.DiagonalPVMOnHilbertBasis
import PhysProof.Analysis.UnboundedOperator.DiagonalEigenstatesOnHilbertBasis
import PhysProof.Util.AssertPureKernel
import Mathlib.Data.Finset.NoncommProd

/-!
# Measurable rectangle projections for commuting Borel spectral measures

The product is over a finite set of coordinates, so it does not choose an
ordering. Genuine commutation of the coordinate projections makes the product
an orthogonal projection. The intersection and coordinate countable-additivity
laws below are the rectangle layer of the joint spectral-measure construction.

This module does not assert extension to arbitrary Borel subsets of a product.
In particular, separate countable additivity is not silently treated as an
already constructed joint measure.
-/

noncomputable section

namespace PhysProof.JointBorelRectangles

open MeasureTheory Set Function Filter
open scoped ENNReal

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
  [CompleteSpace H] {ι : Type*}

/-- Every measurable projection in one coordinate commutes with every
measurable projection in another coordinate (including the same coordinate). -/
def Commuting (E : ι → BorelPVM H) : Prop :=
  ∀ i j S T (hS : MeasurableSet S) (hT : MeasurableSet T),
    Commute ((E i).proj S hS).toClm ((E j).proj T hT).toClm

/-- Repeating a spectral measure gives commuting, generally correlated
coordinates. Commutation does not impose independence of scalar marginals. -/
theorem commuting_constant (E : BorelPVM H) : Commuting (fun _ : ι => E) := by
  intro i j S T hS hT
  change (E.proj S hS).toClm.comp (E.proj T hT).toClm =
    (E.proj T hT).toClm.comp (E.proj S hS).toClm
  rw [← E.proj_inter, ← E.proj_inter]
  exact congrArg OrthogonalProjection.toClm (E.proj_congr (Set.inter_comm S T) _ _)

private theorem rectangle_pairwise (E : ι → BorelPVM H) (hE : Commuting E)
    (s : Finset ι) (S : ι → Set ℝ) (hS : ∀ i, MeasurableSet (S i)) :
    (↑s : Set ι).Pairwise (Commute on fun i => ((E i).proj (S i) (hS i)).toClm) :=
  fun i _ j _ _ => hE i j _ _ _ _

/-- The operator assigned to a rectangle, restricting the coordinates in `s`.
The finite noncommutative product is independent of enumeration. -/
def rectangleOp (E : ι → BorelPVM H) (hE : Commuting E) (s : Finset ι)
    (S : ι → Set ℝ) (hS : ∀ i, MeasurableSet (S i)) : H →L[ℂ] H :=
  s.noncommProd (fun i => ((E i).proj (S i) (hS i)).toClm)
    (rectangle_pairwise E hE s S hS)

@[simp] theorem rectangleOp_empty (E : ι → BorelPVM H) (hE : Commuting E)
    (S : ι → Set ℝ) (hS : ∀ i, MeasurableSet (S i)) :
    rectangleOp E hE ∅ S hS = 1 := rfl

theorem rectangleOp_congr (E : ι → BorelPVM H) (hE : Commuting E)
    (s : Finset ι) (S T : ι → Set ℝ)
    (hS : ∀ i, MeasurableSet (S i)) (hT : ∀ i, MeasurableSet (T i))
    (h : ∀ i ∈ s, S i = T i) :
    rectangleOp E hE s S hS = rectangleOp E hE s T hT := by
  apply Finset.noncommProd_congr rfl
  intro i hi
  rw [(E i).proj_congr (h i hi) (hS i) (hT i)]

theorem rectangleOp_insert [DecidableEq ι] (E : ι → BorelPVM H)
    (hE : Commuting E) (s : Finset ι) (i : ι) (hi : i ∉ s)
    (S : ι → Set ℝ) (hS : ∀ j, MeasurableSet (S j)) :
    rectangleOp E hE (insert i s) S hS =
      ((E i).proj (S i) (hS i)).toClm * rectangleOp E hE s S hS := by
  exact Finset.noncommProd_insert_of_notMem _ _ _ _ hi

theorem coordinate_commutes_rectangle (E : ι → BorelPVM H)
    (hE : Commuting E) (i : ι) (T : Set ℝ) (hT : MeasurableSet T)
    (s : Finset ι) (S : ι → Set ℝ) (hS : ∀ j, MeasurableSet (S j)) :
    Commute ((E i).proj T hT).toClm (rectangleOp E hE s S hS) := by
  exact Finset.noncommProd_commute _ _ _ _ (fun j _ => hE i j _ _ _ _)

theorem rectangleOp_inter (E : ι → BorelPVM H) (hE : Commuting E)
    (s : Finset ι) (S T : ι → Set ℝ)
    (hS : ∀ i, MeasurableSet (S i)) (hT : ∀ i, MeasurableSet (T i)) :
    rectangleOp E hE s (fun i => S i ∩ T i) (fun i => (hS i).inter (hT i)) =
      rectangleOp E hE s S hS * rectangleOp E hE s T hT := by
  unfold rectangleOp
  rw [← Finset.noncommProd_mul_distrib _ _ _ _
    (fun i _ j _ _ => hE i j _ _ _ _)]
  apply Finset.noncommProd_congr rfl
  intro i _
  exact (E i).proj_inter _ _ _ _

theorem rectangleOp_idempotent (E : ι → BorelPVM H) (hE : Commuting E)
    (s : Finset ι) (S : ι → Set ℝ) (hS : ∀ i, MeasurableSet (S i)) :
    (rectangleOp E hE s S hS).comp (rectangleOp E hE s S hS) =
      rectangleOp E hE s S hS := by
  change rectangleOp E hE s S hS * rectangleOp E hE s S hS = _
  rw [← rectangleOp_inter]
  apply rectangleOp_congr
  intro i _
  exact Set.inter_self _

theorem rectangleOp_self_adjoint (E : ι → BorelPVM H) (hE : Commuting E)
    (s : Finset ι) (S : ι → Set ℝ) (hS : ∀ i, MeasurableSet (S i))
    (x y : H) :
    inner ℂ (rectangleOp E hE s S hS x) y =
      inner ℂ x (rectangleOp E hE s S hS y) := by
  classical
  induction s using Finset.induction_on generalizing x y with
  | empty => simp
  | @insert i s hi ih =>
    rw [rectangleOp_insert E hE s i hi S hS]
    change inner ℂ (((E i).proj (S i) (hS i)).toClm
      (rectangleOp E hE s S hS x)) y =
      inner ℂ x (((E i).proj (S i) (hS i)).toClm
        (rectangleOp E hE s S hS y))
    rw [((E i).proj (S i) (hS i)).self_adjoint, ih]
    congr 1
    exact congrArg (fun L : H →L[ℂ] H => L y)
      (coordinate_commutes_rectangle E hE i (S i) (hS i) s S hS).eq.symm

/-- A joint rectangle is a genuine orthogonal projection. -/
def rectangleProjection (E : ι → BorelPVM H) (hE : Commuting E)
    (s : Finset ι) (S : ι → Set ℝ) (hS : ∀ i, MeasurableSet (S i)) :
    OrthogonalProjection H where
  toClm := rectangleOp E hE s S hS
  idempotent := rectangleOp_idempotent E hE s S hS
  self_adjoint := rectangleOp_self_adjoint E hE s S hS

theorem norm_rectangleOp_apply_le (E : ι → BorelPVM H) (hE : Commuting E)
    (s : Finset ι) (S : ι → Set ℝ) (hS : ∀ i, MeasurableSet (S i)) (x : H) :
    ‖rectangleOp E hE s S hS x‖ ≤ ‖x‖ :=
  (rectangleProjection E hE s S hS).norm_apply_le x

theorem rectangleOp_univ (E : ι → BorelPVM H) (hE : Commuting E) (s : Finset ι) :
    rectangleOp E hE s (fun _ => Set.univ) (fun _ => MeasurableSet.univ) = 1 := by
  unfold rectangleOp
  rw [Finset.noncommProd_eq_pow_card _ _ _ 1]
  · simp
  · intro i _
    rw [(E i).proj_univ]
    rfl

/-- Measurability is preserved when one rectangle coordinate is replaced. -/
theorem update_measurable [DecidableEq ι] (S : ι → Set ℝ)
    (hS : ∀ i, MeasurableSet (S i)) (i : ι) (T : Set ℝ) (hT : MeasurableSet T) :
    ∀ j, MeasurableSet (Function.update S i T j) := by
  intro j
  by_cases hj : j = i
  · subst j
    simpa using hT
  · simpa [Function.update_of_ne hj] using hS j

/-- Factoring out one coordinate leaves a fixed complementary projection. -/
theorem rectangleOp_update [DecidableEq ι] (E : ι → BorelPVM H)
    (hE : Commuting E) (s : Finset ι) (i : ι) (hi : i ∈ s)
    (S : ι → Set ℝ) (hS : ∀ j, MeasurableSet (S j))
    (T : Set ℝ) (hT : MeasurableSet T) :
    rectangleOp E hE s (Function.update S i T) (update_measurable S hS i T hT) =
      ((E i).proj T hT).toClm * rectangleOp E hE (s.erase i) S hS := by
  unfold rectangleOp
  rw [← Finset.mul_noncommProd_erase s hi]
  simp only [Function.update_self]
  congr 1
  apply Finset.noncommProd_congr rfl
  intro j hj
  exact congrArg OrthogonalProjection.toClm
    ((E j).proj_congr (Function.update_of_ne (Finset.mem_erase.mp hj).1 _ _) _ _)

/-- A rectangle with only one restricted coordinate recovers the given PVM. -/
theorem rectangleOp_slab [DecidableEq ι] (E : ι → BorelPVM H)
    (hE : Commuting E) (s : Finset ι) (i : ι) (hi : i ∈ s)
    (T : Set ℝ) (hT : MeasurableSet T) :
    rectangleOp E hE s (Function.update (fun _ => Set.univ) i T)
      (update_measurable _ (fun _ => MeasurableSet.univ) i T hT) =
      ((E i).proj T hT).toClm := by
  rw [rectangleOp_update E hE s i hi _ (fun _ => MeasurableSet.univ) T hT,
    rectangleOp_univ, mul_one]

/-- An empty coordinate gives the zero projection. -/
theorem rectangleOp_update_empty [DecidableEq ι] (E : ι → BorelPVM H)
    (hE : Commuting E) (s : Finset ι) (i : ι) (hi : i ∈ s)
    (S : ι → Set ℝ) (hS : ∀ j, MeasurableSet (S j)) :
    rectangleOp E hE s (Function.update S i ∅)
      (update_measurable S hS i ∅ MeasurableSet.empty) = 0 := by
  rw [rectangleOp_update E hE s i hi S hS ∅ MeasurableSet.empty, (E i).proj_empty]
  change (0 : H →L[ℂ] H) * _ = 0
  exact zero_mul _

/-- Strong countable additivity when one coordinate is partitioned. The other
coordinate projections stay fixed, and the given coordinate PVM supplies the
limit. No product-measure existence is a premise. -/
theorem rectangleOp_iUnion_coordinate [DecidableEq ι] (E : ι → BorelPVM H)
    (hE : Commuting E) (s : Finset ι) (i : ι) (hi : i ∈ s)
    (S : ι → Set ℝ) (hS : ∀ j, MeasurableSet (S j))
    (T : ℕ → Set ℝ) (hT : ∀ k, MeasurableSet (T k))
    (hdis : Pairwise (Disjoint on T)) (x : H) :
    Tendsto (fun n => ∑ k ∈ Finset.range n,
      rectangleOp E hE s (Function.update S i (T k))
        (update_measurable S hS i (T k) (hT k)) x)
      atTop (nhds (rectangleOp E hE s (Function.update S i (⋃ k, T k))
        (update_measurable S hS i (⋃ k, T k) (MeasurableSet.iUnion hT)) x)) := by
  have hterm (k : ℕ) := congrArg (fun L : H →L[ℂ] H => L x)
    (rectangleOp_update E hE s i hi S hS (T k) (hT k))
  have hlim := congrArg (fun L : H →L[ℂ] H => L x)
    (rectangleOp_update E hE s i hi S hS (⋃ k, T k) (MeasurableSet.iUnion hT))
  rw [hlim]
  convert (E i).proj_iUnion_disjoint T hT hdis
    (rectangleOp E hE (s.erase i) S hS x) using 1 <;> try rfl
  funext n
  apply Finset.sum_congr rfl
  intro k _
  exact hterm k

/-- The nonnegative squared-norm mass assigned to a measurable rectangle. -/
def rectangleMass (E : ι → BorelPVM H) (hE : Commuting E)
    (s : Finset ι) (S : ι → Set ℝ) (hS : ∀ i, MeasurableSet (S i)) (x : H) : ℝ≥0∞ :=
  ENNReal.ofReal (‖rectangleOp E hE s S hS x‖ * ‖rectangleOp E hE s S hS x‖)

/-- Any one coordinate projection bounds the norm of the rectangle projection. -/
theorem norm_rectangleOp_apply_le_coordinate
    (E : ι → BorelPVM H) (hE : Commuting E) (s : Finset ι)
    (S : ι → Set ℝ) (hS : ∀ j, MeasurableSet (S j)) (i : ι) (hi : i ∈ s) (x : H) :
    ‖rectangleOp E hE s S hS x‖ ≤ ‖((E i).proj (S i) (hS i)).toClm x‖ := by
  classical
  have hfactor : rectangleOp E hE s S hS =
      rectangleOp E hE (s.erase i) S hS * ((E i).proj (S i) (hS i)).toClm :=
    (Finset.noncommProd_erase_mul s hi _ _).symm
  rw [hfactor]
  exact norm_rectangleOp_apply_le E hE (s.erase i) S hS _

/-- Scalar rectangle mass is dominated by each of its scalar marginals. This
is a useful tightness estimate for a later measure-extension construction. -/
theorem rectangleMass_le_marginal
    (E : ι → BorelPVM H) (hE : Commuting E) (s : Finset ι)
    (S : ι → Set ℝ) (hS : ∀ j, MeasurableSet (S j)) (i : ι) (hi : i ∈ s) (x : H) :
    rectangleMass E hE s S hS x ≤ (E i).scalarPVMMeasureB x (S i) := by
  rw [BorelPVM.scalarPVMMeasureB_apply _ _ _ (hS i)]
  apply ENNReal.ofReal_le_ofReal
  have hn := norm_rectangleOp_apply_le_coordinate E hE s S hS i hi x
  nlinarith [norm_nonneg (rectangleOp E hE s S hS x),
    norm_nonneg (((E i).proj (S i) (hS i)).toClm x)]

/-- Holding all other coordinates fixed identifies the rectangle mass with
an existing finite positive scalar spectral measure. -/
theorem rectangleMass_update [DecidableEq ι] (E : ι → BorelPVM H)
    (hE : Commuting E) (s : Finset ι) (i : ι) (hi : i ∈ s)
    (S : ι → Set ℝ) (hS : ∀ j, MeasurableSet (S j))
    (T : Set ℝ) (hT : MeasurableSet T) (x : H) :
    rectangleMass E hE s (Function.update S i T) (update_measurable S hS i T hT) x =
      (E i).scalarPVMMeasureB (rectangleOp E hE (s.erase i) S hS x) T := by
  rw [BorelPVM.scalarPVMMeasureB_apply _ _ T hT]
  unfold rectangleMass
  rw [rectangleOp_update E hE s i hi S hS T hT]
  rfl

/-- Scalar countable additivity along each coordinate follows from a genuine
measure, rather than from totalized integrals or a positivity assumption. -/
theorem rectangleMass_iUnion_coordinate [DecidableEq ι] (E : ι → BorelPVM H)
    (hE : Commuting E) (s : Finset ι) (i : ι) (hi : i ∈ s)
    (S : ι → Set ℝ) (hS : ∀ j, MeasurableSet (S j))
    (T : ℕ → Set ℝ) (hT : ∀ k, MeasurableSet (T k))
    (hdis : Pairwise (Disjoint on T)) (x : H) :
    rectangleMass E hE s (Function.update S i (⋃ k, T k))
      (update_measurable S hS i (⋃ k, T k) (MeasurableSet.iUnion hT)) x =
      ∑' k, rectangleMass E hE s (Function.update S i (T k))
        (update_measurable S hS i (T k) (hT k)) x := by
  rw [rectangleMass_update E hE s i hi S hS (⋃ k, T k) (MeasurableSet.iUnion hT) x,
    measure_iUnion hdis hT]
  apply tsum_congr
  intro k
  exact (rectangleMass_update E hE s i hi S hS (T k) (hT k) x).symm

/-! ## A correlated two-state control

Both coordinates measure the same two-level observable. A mixed rectangle
selecting level zero in the first coordinate and level one in the second is
zero, although both scalar marginal masses on the superposition are positive.
-/

namespace Controls

open UnboundedOperator

abbrev Space := lp (fun _ : Fin 2 => ℂ) 2

def basis : HilbertBasis (Fin 2) ℂ Space :=
  HilbertBasis.ofRepr (LinearIsometryEquiv.refl ℂ _)

def twoLevel : BorelPVM Space :=
  (diagPVM basis (fun j => (j.val : ℝ))).toBorelPVM

def family : Fin 2 → BorelPVM Space := fun _ => twoLevel

theorem family_commuting : Commuting family := commuting_constant twoLevel

open Classical in
theorem twoLevel_basis (S : Set ℝ) (hS : MeasurableSet S) (j : Fin 2) :
    (twoLevel.proj S hS).toClm (basis j) =
      (if (j.val : ℝ) ∈ S then (1 : ℂ) else 0) • basis j := by
  change diagOnBasis basis (indSymbol (fun j : Fin 2 => (j.val : ℝ)) S) 1 _
    (basis j) = _
  rw [diagOnBasis_apply_basis]
  rfl

def packet : Space := basis 0 + basis 1

theorem twoLevel_packet_zero :
    (twoLevel.proj {0} (MeasurableSet.singleton 0)).toClm packet = basis 0 := by
  rw [packet, map_add, twoLevel_basis, twoLevel_basis]
  norm_num

theorem twoLevel_packet_one :
    (twoLevel.proj {1} (MeasurableSet.singleton 1)).toClm packet = basis 1 := by
  rw [packet, map_add, twoLevel_basis, twoLevel_basis]
  norm_num

theorem positive_marginal_masses :
    twoLevel.scalarPVMMeasureB packet {0} = 1 ∧
      twoLevel.scalarPVMMeasureB packet {1} = 1 := by
  rw [BorelPVM.scalarPVMMeasureB_apply _ _ {0} (MeasurableSet.singleton 0),
    BorelPVM.scalarPVMMeasureB_apply _ _ {1} (MeasurableSet.singleton 1),
    twoLevel_packet_zero, twoLevel_packet_one,
    basis.orthonormal.norm_eq_one 0, basis.orthonormal.norm_eq_one 1]
  norm_num

def mixedSets (i : Fin 2) : Set ℝ := if i = 0 then {0} else {1}

theorem mixedSets_measurable (i : Fin 2) : MeasurableSet (mixedSets i) := by
  unfold mixedSets
  split_ifs <;> exact MeasurableSet.singleton _

theorem mixed_rectangle_zero :
    rectangleOp family family_commuting Finset.univ mixedSets mixedSets_measurable = 0 := by
  classical
  simp only [rectangleOp, Finset.univ_fin2, Finset.noncommProd_insert_of_notMem,
    Finset.mem_singleton, Fin.zero_eq_one_iff, Nat.reduceEqDiff, not_false_eq_true,
    Finset.noncommProd_singleton]
  change (twoLevel.proj {0} (MeasurableSet.singleton 0)).toClm.comp
    (twoLevel.proj {1} (MeasurableSet.singleton 1)).toClm = 0
  rw [← twoLevel.proj_inter]
  have h : ({0} : Set ℝ) ∩ {1} = ∅ := by ext x; simp
  rw [twoLevel.proj_congr h _ MeasurableSet.empty, twoLevel.proj_empty]
  rfl

theorem correlated_not_product :
    rectangleMass family family_commuting Finset.univ mixedSets mixedSets_measurable packet ≠
      twoLevel.scalarPVMMeasureB packet {0} * twoLevel.scalarPVMMeasureB packet {1} := by
  rw [rectangleMass, mixed_rectangle_zero,
    positive_marginal_masses.1, positive_marginal_masses.2]
  norm_num

end Controls

#check @rectangleProjection
#check @rectangleOp_inter
#check @norm_rectangleOp_apply_le
#check @rectangleOp_slab
#check @rectangleOp_iUnion_coordinate
#check @rectangleMass_le_marginal
#check @rectangleMass_iUnion_coordinate
#check Controls.correlated_not_product
#print axioms rectangleOp_iUnion_coordinate

assert_pure_kernel rectangleProjection
assert_pure_kernel rectangleOp_inter
assert_pure_kernel rectangleOp_self_adjoint
assert_pure_kernel norm_rectangleOp_apply_le
assert_pure_kernel rectangleOp_slab
assert_pure_kernel rectangleOp_update_empty
assert_pure_kernel rectangleOp_iUnion_coordinate
assert_pure_kernel rectangleMass_update
assert_pure_kernel rectangleMass_iUnion_coordinate
assert_pure_kernel norm_rectangleOp_apply_le_coordinate
assert_pure_kernel rectangleMass_le_marginal
assert_pure_kernel Controls.family_commuting
assert_pure_kernel Controls.positive_marginal_masses
assert_pure_kernel Controls.mixed_rectangle_zero
assert_pure_kernel Controls.correlated_not_product

end PhysProof.JointBorelRectangles
