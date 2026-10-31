import PhysProof.Algebra.LieGroup.SpecialUnitaryRealification
import Mathlib.Topology.Connected.LocallyPathConnected
import Mathlib.Topology.Algebra.Module.LocallyConvex

/-!
# Local path connectedness of the native special unitary groups

The existing first-column charts identify two open pieces of SU(n+2) with
punctured spheres times SU(n+1). Stereographic projection gives locally
path-connected cap coordinates. Product neighborhood bases and an open-cover
quotient then prove local path connectedness inductively, in the given matrix
subtype topology. Both singleton ranks and a nonidentity SU(5) neighborhood
provide concrete controls.
-/

noncomputable section

namespace PhysProof.SpecialUnitaryLocPathConnected

open Set Filter Topology
open SpecialUnitarySphere SpecialUnitarySphereCharts

section LocalTopology

variable {X Y : Type*} [TopologicalSpace X] [TopologicalSpace Y]

/-- Product paths in product neighborhood bases give local path connectedness. -/
theorem locPathConnected_prod [LocallyPathConnectedSpace X] [LocallyPathConnectedSpace Y] :
    LocallyPathConnectedSpace (X × Y) := by
  refine .of_bases (ι := Set X × Set Y)
    (p := fun (x, y) (U, V) =>
      (U ∈ 𝓝 x ∧ IsPathConnected U) ∧ (V ∈ 𝓝 y ∧ IsPathConnected V))
    (s := fun _ (U, V) => U ×ˢ V) ?_ ?_
  · intro (x, y)
    rw [nhds_prod_eq]
    exact (path_connected_basis x).prod (path_connected_basis y)
  · intro (x, y) (U, V) ⟨hU, hV⟩
    letI : PathConnectedSpace U := isPathConnected_iff_pathConnectedSpace.mp hU.2
    letI : PathConnectedSpace V := isPathConnected_iff_pathConnectedSpace.mp hV.2
    letI : PathConnectedSpace (U × V) := TwoChartSimplyConnected.pathConnected_prod
    exact isPathConnected_iff_pathConnectedSpace.mpr
      ((Homeomorph.Set.prod U V).symm.surjective.pathConnectedSpace
        (Homeomorph.Set.prod U V).symm.continuous)

/-- An open two-set cover glues local path connectedness via its quotient map. -/
theorem locPathConnected_of_open_cover (U V : Set X)
    (hU : IsOpen U) (hV : IsOpen V) (hcover : U ∪ V = univ)
    [LocallyPathConnectedSpace U] [LocallyPathConnectedSpace V] : LocallyPathConnectedSpace X := by
  let f : U ⊕ V → X := Sum.elim Subtype.val Subtype.val
  have hf : Continuous f := continuous_subtype_val.sumElim continuous_subtype_val
  have ho : IsOpenMap f :=
    hU.isOpenEmbedding_subtypeVal.isOpenMap.sumElim
      hV.isOpenEmbedding_subtypeVal.isOpenMap
  have hs : Function.Surjective f := by
    intro x
    have hx : x ∈ U ∪ V := by rw [hcover]; trivial
    rcases hx with hx | hx
    · exact ⟨Sum.inl ⟨x, hx⟩, rfl⟩
    · exact ⟨Sum.inr ⟨x, hx⟩, rfl⟩
  exact (ho.isQuotientMap hf hs).locallyPathConnectedSpace

end LocalTopology

/-- A north cap has real normed coordinates under stereographic projection. -/
theorem northBase_locPathConnected (n : ℕ) : LocallyPathConnectedSpace (northBase n) :=
  (SphereCover.capEquiv (pole n)).isOpenEmbedding.locallyPathConnectedSpace

/-- The opposite cap has the same actual normed-coordinate construction. -/
theorem southBase_locPathConnected (n : ℕ) : LocallyPathConnectedSpace (southBase n) :=
  (SphereCover.capEquiv (-pole n)).isOpenEmbedding.locallyPathConnectedSpace

/-- The singleton SU(1) starts the two-chart induction. -/
theorem locPathConnected_succ (n : ℕ) : LocallyPathConnectedSpace (SU (n + 1)) := by
  induction n with
  | zero =>
    letI : Subsingleton (SU 1) := ⟨fun a b =>
      (SpecialUnitaryRealification.realification_one_control a).1.trans
        (SpecialUnitaryRealification.realification_one_control b).1.symm⟩
    infer_instance
  | succ n ih =>
    letI : LocallyPathConnectedSpace (SU (n + 1)) := ih
    letI : LocallyPathConnectedSpace (northBase (n + 1)) := northBase_locPathConnected _
    letI : LocallyPathConnectedSpace (southBase (n + 1)) := southBase_locPathConnected _
    letI : LocallyPathConnectedSpace (northBase (n + 1) × SU (n + 1)) :=
      locPathConnected_prod
    letI : LocallyPathConnectedSpace (southBase (n + 1) × SU (n + 1)) :=
      locPathConnected_prod
    letI : LocallyPathConnectedSpace (firstColumn (n + 1) ⁻¹' northBase (n + 1)) :=
      (northChart n).isOpenEmbedding.locallyPathConnectedSpace
    letI : LocallyPathConnectedSpace (firstColumn (n + 1) ⁻¹' southBase (n + 1)) :=
      (southChart n).isOpenEmbedding.locallyPathConnectedSpace
    exact locPathConnected_of_open_cover _ _
      ((isOpen_northBase _).preimage (continuous_firstColumn _))
      ((isOpen_southBase _).preimage (continuous_firstColumn _))
      (by rw [← preimage_union, northBase_union_southBase, preimage_univ])

/-- Every rank of the native matrix SU group is locally path connected. -/
theorem locPathConnected (n : ℕ) : LocallyPathConnectedSpace (SU n) := by
  cases n with
  | zero =>
    letI : Subsingleton (SU 0) := ⟨fun a b =>
      (SpecialUnitaryRealification.realification_zero_control a).1.trans
        (SpecialUnitaryRealification.realification_zero_control b).1.symm⟩
    infer_instance
  | succ n => exact locPathConnected_succ n

/-- Every given open neighborhood contains an open path-connected neighborhood. -/
theorem openPathConnectedNeighborhood (n : ℕ) (g : SU n) (U : Set (SU n))
    (hU : IsOpen U) (hg : g ∈ U) :
    ∃ V, IsOpen V ∧ g ∈ V ∧ V ⊆ U ∧ IsPathConnected V := by
  letI : LocallyPathConnectedSpace (SU n) := locPathConnected n
  obtain ⟨V, ⟨hV, hgV, hpV⟩, hVU⟩ :=
    (isOpen_isPathConnected_basis g).mem_iff.mp (hU.mem_nhds hg)
  exact ⟨V, hV, hgV, hVU, hpV⟩

/-- Rank zero has its actual singleton topology. -/
theorem rank_zero_control : (∀ g : SU 0, g = 1) ∧ LocallyPathConnectedSpace (SU 0) :=
  ⟨fun g => (SpecialUnitaryRealification.realification_zero_control g).1,
    locPathConnected 0⟩

/-- The determinant-one equation makes rank one a singleton too. -/
theorem rank_one_control : (∀ g : SU 1, g = 1) ∧ LocallyPathConnectedSpace (SU 1) :=
  ⟨fun g => (SpecialUnitaryRealification.realification_one_control g).1,
    locPathConnected 1⟩

/-- The genuine SU(5) phase has an open path-connected neighborhood excluding identity. -/
theorem su5_nonidentity_neighborhood_control :
    SpecialUnitaryRealification.su5Phase ≠ 1 ∧
      ∃ V : Set (SU 5), IsOpen V ∧ SpecialUnitaryRealification.su5Phase ∈ V ∧
        (1 : SU 5) ∉ V ∧ IsPathConnected V := by
  have hn : SpecialUnitaryRealification.su5Phase ≠ 1 := by
    intro h
    apply SpecialUnitaryRealification.su5Phase_nonidentity
    rw [h, map_one]
  obtain ⟨V, hV, hg, hsub, hpc⟩ := openPathConnectedNeighborhood 5
    SpecialUnitaryRealification.su5Phase {1}ᶜ isOpen_compl_singleton hn
  exact ⟨hn, V, hV, hg, fun h1 => hsub h1 rfl, hpc⟩

example : LocPathConnectedSpace (SU 2) := locPathConnected 2
example : LocPathConnectedSpace (SU 5) := locPathConnected 5

#check locPathConnected
#check openPathConnectedNeighborhood

assert_pure_kernel locPathConnected_prod
assert_pure_kernel locPathConnected_of_open_cover
assert_pure_kernel northBase_locPathConnected
assert_pure_kernel southBase_locPathConnected
assert_pure_kernel locPathConnected_succ
assert_pure_kernel locPathConnected
assert_pure_kernel openPathConnectedNeighborhood
assert_pure_kernel rank_zero_control
assert_pure_kernel rank_one_control
assert_pure_kernel su5_nonidentity_neighborhood_control

#print axioms locPathConnected
#print axioms openPathConnectedNeighborhood
#print axioms su5_nonidentity_neighborhood_control

end PhysProof.SpecialUnitaryLocPathConnected
