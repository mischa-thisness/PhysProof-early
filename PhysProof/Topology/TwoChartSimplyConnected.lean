/-
SPDX-License-Identifier: Apache-2.0
Copyright (c) 2026 PhysProof contributors.
The van Kampen argument follows PhysProof/Topology/SphereCover.lean and
PhysProof/Topology/PresentationVanKampen.lean, which record upstream attribution.
Changes: abstract two-chart and product criteria, chart restriction, concrete tests.
See LICENSES/Apache-2.0.txt.
-/
import PhysProof.Topology.PresentationVanKampen
import PhysProof.Topology.SphereCover
import PhysProof.Util.AssertPureKernel

/-!
# Simple connectedness from two product charts

Two simply connected open sets with path-connected nonempty intersection cover a
simply connected space. The proof uses the existing van Kampen surjectivity
result, specialized to one complementary chart. Product and chart-restriction
lemmas support bundle constructions without assuming simple connectedness of
the total space.
-/

namespace PhysProof.TwoChartSimplyConnected

open Set Function Topology
noncomputable section

variable {X Y F : Type*} [TopologicalSpace X] [TopologicalSpace Y] [TopologicalSpace F]

/-- Product paths give path connectedness of a product. -/
theorem pathConnected_prod [PathConnectedSpace X] [PathConnectedSpace Y] :
    PathConnectedSpace (X × Y) where
  nonempty := ⟨(Classical.choice (PathConnectedSpace.nonempty : Nonempty X),
    Classical.choice (PathConnectedSpace.nonempty : Nonempty Y))⟩
  joined x y := ⟨(PathConnectedSpace.somePath x.1 y.1).prod
    (PathConnectedSpace.somePath x.2 y.2)⟩

/-- The product of simply connected spaces is simply connected. -/
theorem simplyConnected_prod [SimplyConnectedSpace X] [SimplyConnectedSpace Y] :
    SimplyConnectedSpace (X × Y) := by
  letI : PathConnectedSpace (X × Y) := pathConnected_prod
  apply simply_connected_iff_paths_homotopic'.mpr
  refine ⟨inferInstance, ?_⟩
  intro x y p q
  obtain ⟨H⟩ := SimplyConnectedSpace.paths_homotopic
    (p.map continuous_fst) (q.map continuous_fst)
  obtain ⟨K⟩ := SimplyConnectedSpace.paths_homotopic
    (p.map continuous_snd) (q.map continuous_snd)
  exact ⟨{
    toFun := fun z => (H z, K z)
    continuous_toFun := H.continuous.prodMk K.continuous
    map_zero_left := by intro t; ext <;> simp
    map_one_left := by intro t; ext <;> simp
    prop' := by intro t s hs; exact Prod.ext (H.prop t s hs) (K.prop t s hs)
  }⟩

/-- Loops based in the first chart are null-homotopic. -/
theorem loops_nullhomotopic_of_mem (U V : Set X)
    (hU : IsOpen U) (hV : IsOpen V) (hcover : U ∪ V = univ)
    [SimplyConnectedSpace U] [SimplyConnectedSpace V]
    (hUV : IsPathConnected (U ∩ V)) (b : U) (p : Path (b : X) b) :
    p.Homotopic (Path.refl (b : X)) := by
  have hs := PresentationVanKampen.fundamentalGroupMap_surjective_of_disjoint_open_cover
    U (fun _ : Unit => V) hU (fun _ => hV)
    (by simpa only [iUnion_const] using hcover)
    (fun _ _ h => False.elim (h (Subsingleton.elim _ _)))
    (fun _ => hUV) (fun _ => inferInstance) b
  obtain ⟨q, hq⟩ := hs (FundamentalGroup.fromPath (Path.Homotopic.Quotient.mk p))
  have hq' : q = 1 := by
    apply CategoryTheory.End.ext
    exact @Subsingleton.elim (Path.Homotopic.Quotient b b) _ _ _
  have hp : FundamentalGroup.fromPath (Path.Homotopic.Quotient.mk p) = 1 := by
    rw [← hq, hq', map_one]
  apply Path.Homotopic.Quotient.eq.mp
  exact congrArg FundamentalGroup.toPath hp

/-- A two-open-cover form of the simply connected van Kampen criterion.
The intersection hypothesis includes nonemptiness. -/
theorem of_open_cover (U V : Set X)
    (hU : IsOpen U) (hV : IsOpen V) (hcover : U ∪ V = univ)
    [SimplyConnectedSpace U] [SimplyConnectedSpace V]
    (hUV : IsPathConnected (U ∩ V)) : SimplyConnectedSpace X := by
  have hpcU : IsPathConnected U := isPathConnected_iff_pathConnectedSpace.mpr inferInstance
  have hpcV : IsPathConnected V := isPathConnected_iff_pathConnectedSpace.mpr inferInstance
  letI : PathConnectedSpace X := pathConnectedSpace_iff_univ.mpr
    (hcover ▸ hpcU.union hpcV hUV.nonempty)
  apply simply_connected_iff_loops_nullhomotopic.mpr
  refine ⟨inferInstance, fun x p => ?_⟩
  have hx : x ∈ U ∪ V := by rw [hcover]; trivial
  rcases hx with hx | hx
  · exact loops_nullhomotopic_of_mem U V hU hV hcover hUV ⟨x, hx⟩ p
  · exact loops_nullhomotopic_of_mem V U hV hU
      (by simpa only [union_comm] using hcover)
      (by simpa only [inter_comm] using hUV) ⟨x, hx⟩ p

/-- Charts which are products of simply connected spaces satisfy the two-chart
criterion whenever their intersection is path connected. -/
theorem of_homeomorph_products {A B : Type*} [TopologicalSpace A] [TopologicalSpace B]
    [SimplyConnectedSpace A] [SimplyConnectedSpace B] [SimplyConnectedSpace F]
    (U V : Set X) (hU : IsOpen U) (hV : IsOpen V) (hcover : U ∪ V = univ)
    (eU : U ≃ₜ A × F) (eV : V ≃ₜ B × F)
    (hUV : IsPathConnected (U ∩ V)) : SimplyConnectedSpace X := by
  letI : SimplyConnectedSpace (A × F) := simplyConnected_prod
  letI : SimplyConnectedSpace (B × F) := simplyConnected_prod
  letI : SimplyConnectedSpace U := eU.toHomotopyEquiv.simplyConnectedSpace
  letI : SimplyConnectedSpace V := eV.toHomotopyEquiv.simplyConnectedSpace
  exact of_open_cover U V hU hV hcover hUV

/-- Restrict a product chart to the inverse image of an intersection. The
first-coordinate identity is the only compatibility needed for the restriction. -/
def preimage_inter_homeomorph (f : X → Y) (hf : Continuous f) (U V : Set Y)
    (e : (f ⁻¹' U) ≃ₜ U × F)
    (he : ∀ x : f ⁻¹' U, ((e x).1 : Y) = f x) :
    (f ⁻¹' (U ∩ V)) ≃ₜ ↥(U ∩ V) × F := by
  let g : ↥(U ∩ V) × F → U × F := fun z => (⟨z.1, z.1.property.1⟩, z.2)
  have hg : Continuous g :=
    ((continuous_subtype_val.comp continuous_fst).subtype_mk _).prodMk continuous_snd
  have hgfst (z : ↥(U ∩ V) × F) : f (e.symm (g z)) = (z.1 : Y) := by
    simpa only [e.apply_symm_apply] using (he (e.symm (g z))).symm
  refine {
    toFun := fun x => (⟨f x, x.property⟩, (e ⟨x, x.property.1⟩).2)
    invFun := fun z => ⟨(e.symm (g z) : X), (e.symm (g z)).property,
      (hgfst z).symm ▸ z.1.property.2⟩
    left_inv := ?_
    right_inv := ?_
    continuous_toFun := ?_
    continuous_invFun := ?_
  }
  · intro x
    apply Subtype.ext
    have hgx : g (⟨f x, x.property⟩, (e ⟨x, x.property.1⟩).2) =
        e ⟨x, x.property.1⟩ := by
      apply Prod.ext
      · exact Subtype.ext (he ⟨x, x.property.1⟩).symm
      · rfl
    simp only [hgx, e.symm_apply_apply]
  · intro z
    apply Prod.ext
    · exact Subtype.ext (hgfst z)
    · change (e (e.symm (g z))).2 = z.2
      rw [e.apply_symm_apply]
  · exact ((hf.comp continuous_subtype_val).subtype_mk _).prodMk
      ((e.continuous.comp (continuous_subtype_val.subtype_mk _)).snd)
  · exact (continuous_subtype_val.comp (e.symm.continuous.comp hg)).subtype_mk _

/-- A bundle with two simply connected base charts and simply connected fiber
is simply connected when the base-chart overlap is path connected. Only the first
chart must explicitly identify its first coordinate with the bundle map. -/
theorem of_preimage_products (f : X → Y) (hf : Continuous f) (U V : Set Y)
    (hU : IsOpen U) (hV : IsOpen V) (hcover : U ∪ V = univ)
    [SimplyConnectedSpace U] [SimplyConnectedSpace V] [SimplyConnectedSpace F]
    (eU : (f ⁻¹' U) ≃ₜ U × F) (eV : (f ⁻¹' V) ≃ₜ V × F)
    (heU : ∀ x : f ⁻¹' U, ((eU x).1 : Y) = f x)
    (hUV : IsPathConnected (U ∩ V)) : SimplyConnectedSpace X := by
  letI : PathConnectedSpace ↥(U ∩ V) := isPathConnected_iff_pathConnectedSpace.mp hUV
  letI : PathConnectedSpace (↥(U ∩ V) × F) := pathConnected_prod
  let e := preimage_inter_homeomorph f hf U V eU heU
  letI : PathConnectedSpace (f ⁻¹' (U ∩ V)) :=
    e.symm.surjective.pathConnectedSpace e.symm.continuous
  apply of_homeomorph_products (f ⁻¹' U) (f ⁻¹' V) (hU.preimage hf) (hV.preimage hf)
    (by rw [← preimage_union, hcover, preimage_univ]) eU eV
  change IsPathConnected (f ⁻¹' (U ∩ V))
  exact isPathConnected_iff_pathConnectedSpace.mpr inferInstance

#check simplyConnected_prod
#check of_open_cover
#check of_homeomorph_products
#check preimage_inter_homeomorph
#check of_preimage_products

/-- A concrete product with a noncontractible sphere factor exercises the
product theorem without reducing both factors to contractibility. -/
example : SimplyConnectedSpace (Metric.sphere (0 : EuclideanSpace ℝ (Fin 4)) 1 × ℝ) := by
  letI : SimplyConnectedSpace (Metric.sphere (0 : EuclideanSpace ℝ (Fin 4)) 1) :=
    SphereCover.sphere_three_simplyConnected
  exact simplyConnected_prod

/-- Two proper, overlapping open rays give a concrete cover test. -/
example : SimplyConnectedSpace ℝ := by
  letI : ContractibleSpace (Iio (1 : ℝ)) :=
    (convex_Iio (1 : ℝ)).contractibleSpace ⟨0, by norm_num⟩
  letI : ContractibleSpace (Ioi (0 : ℝ)) :=
    (convex_Ioi (0 : ℝ)).contractibleSpace ⟨1, by norm_num⟩
  apply of_open_cover (Iio (1 : ℝ)) (Ioi (0 : ℝ)) isOpen_Iio isOpen_Ioi
  · ext x
    simp only [mem_union, mem_Iio, mem_Ioi, mem_univ, iff_true]
    rcases lt_or_ge x 1 with hx | hx
    · exact Or.inl hx
    · exact Or.inr (by linarith)
  · exact ((convex_Iio (1 : ℝ)).inter (convex_Ioi (0 : ℝ))).isPathConnected
      ⟨1 / 2, by norm_num⟩

/-- A concrete noncontractible fiber tests the full chart criterion over two
proper open rays of the real line. -/
theorem real_sphere_three_simplyConnected :
    SimplyConnectedSpace (ℝ × Metric.sphere (0 : EuclideanSpace ℝ (Fin 4)) 1) := by
  let S := Metric.sphere (0 : EuclideanSpace ℝ (Fin 4)) 1
  letI : SimplyConnectedSpace S := SphereCover.sphere_three_simplyConnected
  letI : ContractibleSpace (Iio (1 : ℝ)) :=
    (convex_Iio (1 : ℝ)).contractibleSpace ⟨0, by norm_num⟩
  letI : ContractibleSpace (Ioi (0 : ℝ)) :=
    (convex_Ioi (0 : ℝ)).contractibleSpace ⟨1, by norm_num⟩
  let e (U : Set ℝ) : (Prod.fst ⁻¹' U : Set (ℝ × S)) ≃ₜ U × S := {
    toFun := fun x => (⟨x.1.1, x.property⟩, x.1.2)
    invFun := fun z => ⟨(z.1, z.2), z.1.property⟩
    left_inv := fun _ => rfl
    right_inv := fun _ => rfl
    continuous_toFun := continuous_subtype_val.fst.subtype_mk _ |>.prodMk
      continuous_subtype_val.snd
    continuous_invFun := ((continuous_subtype_val.comp continuous_fst).prodMk
      continuous_snd).subtype_mk _
  }
  apply of_preimage_products (F := S) Prod.fst continuous_fst
    (Iio (1 : ℝ)) (Ioi (0 : ℝ)) isOpen_Iio isOpen_Ioi
    (eU := e _) (eV := e _) (heU := fun _ => rfl)
  · ext x
    simp only [mem_union, mem_Iio, mem_Ioi, mem_univ, iff_true]
    rcases lt_or_ge x 1 with hx | hx
    · exact Or.inl hx
    · exact Or.inr (by linarith)
  · exact ((convex_Iio (1 : ℝ)).inter (convex_Ioi (0 : ℝ))).isPathConnected
      ⟨1 / 2, by norm_num⟩

assert_pure_kernel pathConnected_prod
assert_pure_kernel simplyConnected_prod
assert_pure_kernel loops_nullhomotopic_of_mem
assert_pure_kernel of_open_cover
assert_pure_kernel of_homeomorph_products
assert_pure_kernel preimage_inter_homeomorph
assert_pure_kernel of_preimage_products
assert_pure_kernel real_sphere_three_simplyConnected

#print axioms of_preimage_products
#print axioms real_sphere_three_simplyConnected

end

end PhysProof.TwoChartSimplyConnected
