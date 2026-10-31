/-
SPDX-License-Identifier: Apache-2.0
Extracted from OpenAI math, adc7f1241b42e322a6451854ab7e4b4c146bf78a.
Source: lean/OAI/GroupTheory/FiniteType/SphereCover.lean, SphereCover namespace.
PhysProof changes: omitted unrelated cell-attachment and local-path-connectivity lemmas, adapted APIs,
added concrete sphere instances and pure-kernel guards.
See LICENSES/Apache-2.0.txt.
-/
import Mathlib.AlgebraicTopology.FundamentalGroupoid.FundamentalGroup
import Mathlib.AlgebraicTopology.FundamentalGroupoid.SimplyConnected
import Mathlib.Analysis.Normed.Module.Ball.RadialEquiv
import Mathlib.Analysis.Normed.Module.Connected
import Mathlib.Data.Real.StarOrdered
import Mathlib.Geometry.Manifold.Instances.Sphere
import Mathlib.Order.BourbakiWitt
import Mathlib.Tactic
import Mathlib.Topology.GDelta.MetrizableSpace
import PhysProof.Topology.PresentationVanKampen
import PhysProof.Util.AssertPureKernel

namespace PhysProof

open Set Function Topology
noncomputable section
open Set Function
open scoped unitInterval
namespace SphereCover
section
open Set Metric
variable {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

abbrev Sphere (E : Type) [NormedAddCommGroup E] := sphere (0 : E) 1
abbrev Cap (v : Sphere E) := ({v}ᶜ : Set (Sphere E))
abbrev Orth (v : Sphere E) := (ℝ ∙ (v : E))ᗮ

def capEquiv (v : Sphere E) : Cap v ≃ₜ Orth v :=
  (stereographic (norm_eq_of_mem_sphere v)).toHomeomorphSourceTarget.trans (Homeomorph.Set.univ _)

lemma cap_contractible (v : Sphere E) : ContractibleSpace (Cap v) := (capEquiv v).contractibleSpace

lemma ne_neg (v : Sphere E) : v ≠ -v := by
  intro h
  have he : (v : E) = -(v : E) := congrArg Subtype.val h
  have hv : (v : E) = 0 := by
    have hz : (2 : ℝ) • (v : E) = 0 := by
      rw [two_smul]
      exact (congrArg (fun z => (v : E) + z) he).trans (add_neg_cancel _)
    exact (smul_eq_zero.mp hz).resolve_left (by norm_num)
  have := norm_eq_of_mem_sphere v
  simp [hv] at this

lemma cap_cover (v : Sphere E) : interior (Cap v) ∪ interior (Cap (-v)) = univ := by
  rw [isOpen_compl_singleton.interior_eq,isOpen_compl_singleton.interior_eq]
  apply eq_univ_of_forall
  intro x
  by_cases hx : x = v
  · right
    simpa [hx] using ne_neg v
  · exact Or.inl hx

abbrev Overlap (v : Sphere E) := Subtype (fun x : Cap (-v) => x.1 ∈ Cap v)

def antipode (v : Sphere E) : Cap (-v) := ⟨v,ne_neg v⟩

@[simp] lemma capEquiv_antipode (v : Sphere E) : capEquiv (-v) (antipode v) = 0 :=
  stereographic_neg_apply v

def overlapEquiv (v : Sphere E) : Overlap v ≃ₜ ({0}ᶜ : Set (Orth (-v))) :=
  (capEquiv (-v)).subtype (fun x => by
    change x.1 ≠ v ↔ capEquiv (-v) x ≠ 0
    rw [← capEquiv_antipode v, (capEquiv (-v)).injective.ne_iff]
    exact not_congr ⟨fun h => Subtype.ext h, fun h => congrArg Subtype.val h⟩)

def puncturedEquiv (V : Type) [NormedAddCommGroup V] [NormedSpace ℝ V] :
    ContinuousMap.HomotopyEquiv ({0}ᶜ : Set V) (Sphere V) := by
  letI : ContractibleSpace (Ioi (0 : ℝ)) := (convex_Ioi (0 : ℝ)).contractibleSpace nonempty_Ioi
  let e := (ContractibleSpace.hequiv_unit (Ioi (0 : ℝ))).some
  exact (homeomorphUnitSphereProd V).toHomotopyEquiv.trans
    (((ContinuousMap.HomotopyEquiv.refl (Sphere V)).prodCongr e).trans
      (Homeomorph.prodUnique (Sphere V) Unit).toHomotopyEquiv)

def overlapHomotopyEquiv (v : Sphere E) :
    ContinuousMap.HomotopyEquiv (Overlap v) (Sphere (Orth (-v))) :=
  (overlapEquiv v).toHomotopyEquiv.trans (puncturedEquiv _)

def overlapInterEquiv (v : Sphere E) : Overlap v ≃ₜ (Cap v ∩ Cap (-v) : Set (Sphere E)) where
  toEquiv :=
    { toFun := fun z => ⟨z.1.1,z.2,z.1.2⟩
      invFun := fun z => ⟨⟨z.1,z.2.2⟩,z.2.1⟩
      left_inv := fun _ => rfl
      right_inv := fun _ => rfl }
  continuous_toFun := (continuous_subtype_val.comp continuous_subtype_val).subtype_mk _
  continuous_invFun := (continuous_subtype_val.subtype_mk _).subtype_mk _

lemma overlap_pathConnected [FiniteDimensional ℝ E] (n : ℕ)
    (hd : Module.finrank ℝ E = n+3) (v : Sphere E) :
    IsPathConnected (Cap v ∩ Cap (-v)) := by
  let : Fact (Module.finrank ℝ E = (n+2)+1) := ⟨hd⟩
  have hv : ((-v : Sphere E) : E) ≠ 0 := by
    intro h
    have := norm_eq_of_mem_sphere (-v)
    simp [h] at this
  have ho : Module.finrank ℝ (Orth (-v)) = n+2 :=
    Submodule.finrank_orthogonal_span_singleton hv
  have hr : 1 < Module.rank ℝ (Orth (-v)) := by
    rw [← Module.finrank_eq_rank,ho]
    exact_mod_cast (by omega : 1 < n+2)
  let : PathConnectedSpace ({0}ᶜ : Set (Orth (-v))) :=
    isPathConnected_iff_pathConnectedSpace.mp (isPathConnected_compl_singleton_of_one_lt_rank hr 0)
  let : PathConnectedSpace (Overlap v) := (overlapEquiv v).symm.surjective.pathConnectedSpace (overlapEquiv v).symm.continuous
  let : PathConnectedSpace (Cap v ∩ Cap (-v) : Set (Sphere E)) :=
    (overlapInterEquiv v).surjective.pathConnectedSpace (overlapInterEquiv v).continuous
  exact isPathConnected_iff_pathConnectedSpace.mpr inferInstance

theorem simplyConnected [FiniteDimensional ℝ E] (n : ℕ)
    (hd : Module.finrank ℝ E = n+3) : SimplyConnectedSpace (Sphere E) := by
  have hr : 1 < Module.rank ℝ E := by
    rw [← Module.finrank_eq_rank,hd]
    exact_mod_cast (by omega : 1 < n+3)
  let : PathConnectedSpace (Sphere E) :=
    isPathConnected_iff_pathConnectedSpace.mp (isPathConnected_sphere hr (0 : E) (by norm_num : (0 : ℝ) ≤ 1))
  apply simply_connected_iff_loops_nullhomotopic.mpr
  refine ⟨inferInstance,fun x p => ?_⟩
  let v : Sphere E := -x
  let := cap_contractible v
  let := cap_contractible (-v)
  let b : Cap v := ⟨x,ne_neg x⟩
  have hs := PresentationVanKampen.fundamentalGroupMap_surjective_of_disjoint_open_cover
    (Cap v) (fun _ : Unit => Cap (-v)) isOpen_compl_singleton
    (fun _ => isOpen_compl_singleton) (by simpa only [iUnion_const, isOpen_compl_singleton.interior_eq] using cap_cover v)
    (fun _ _ h => False.elim (h (Subsingleton.elim _ _)))
    (fun _ => overlap_pathConnected n hd v) (fun _ => inferInstance) b
  obtain ⟨q,hq⟩ := hs (FundamentalGroup.fromPath (Path.Homotopic.Quotient.mk p))
  have hq' : q = 1 := by
    have hu : Nonempty (Unique (Path.Homotopic.Quotient b b)) :=
      (simply_connected_iff_unique_homotopic (Cap v)).mp inferInstance |>.2 b b
    apply CategoryTheory.End.ext
    exact @Subsingleton.elim (Path.Homotopic.Quotient b b)
      (@Unique.instSubsingleton _ hu.some) q.toPath (Path.Homotopic.Quotient.refl b)
  have hp : FundamentalGroup.fromPath (Path.Homotopic.Quotient.mk p) = 1 := by
    rw [← hq,hq',map_one]
  apply Path.Homotopic.Quotient.eq.mp
  exact congrArg FundamentalGroup.toPath hp
end

open Set Metric Topology
variable {E F : Type} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [NormedAddCommGroup F] [NormedSpace ℝ F]

def puncturedHomeomorph (e : E ≃L[ℝ] F) : ({0}ᶜ : Set E) ≃ₜ ({0}ᶜ : Set F) :=
  e.toHomeomorph.subtype (fun x => by
    change x ≠ 0 ↔ e x ≠ 0
    exact not_congr ⟨fun h => h ▸ e.map_zero,fun h => e.injective (h.trans e.map_zero.symm)⟩)

def sphereHomotopyEquiv (e : E ≃L[ℝ] F) :
    ContinuousMap.HomotopyEquiv (Sphere E) (Sphere F) :=
  ((puncturedEquiv E).symm.trans (puncturedHomeomorph e).toHomotopyEquiv).trans (puncturedEquiv F)

lemma normed_simplyConnected [FiniteDimensional ℝ E] (n : ℕ)
    (hd : Module.finrank ℝ E = n+3) : SimplyConnectedSpace (Sphere E) := by
  let F := EuclideanSpace ℝ (Fin (n+3))
  have hdF : Module.finrank ℝ F = n+3 := finrank_euclideanSpace_fin
  let : ContinuousSMul ℝ F := IsBoundedSMul.continuousSMul
  let e : E ≃L[ℝ] F := ContinuousLinearEquiv.ofFinrankEq (hd.trans hdF.symm)
  let := simplyConnected n hdF
  exact (sphereHomotopyEquiv e).simplyConnectedSpace


/-- Concrete two-sphere instance; the excluded one-sphere is not simply connected. -/
example : SimplyConnectedSpace (Sphere (EuclideanSpace ℝ (Fin 3))) :=
  simplyConnected 0 (by simp)

/-- The three-sphere needed before the separate SU(2) homeomorphism bridge. -/
theorem sphere_three_simplyConnected :
    SimplyConnectedSpace (Sphere (EuclideanSpace ℝ (Fin 4))) :=
  simplyConnected 1 (by simp)

#check @simplyConnected
#check sphere_three_simplyConnected
assert_pure_kernel simplyConnected
assert_pure_kernel normed_simplyConnected
assert_pure_kernel sphere_three_simplyConnected
end SphereCover
end
end PhysProof
