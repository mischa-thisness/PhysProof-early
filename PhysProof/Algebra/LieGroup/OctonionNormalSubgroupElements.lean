import PhysProof.Algebra.LieGroup.OctonionInvariantQuaternion
import PhysProof.Algebra.LieGroup.OctonionAutomorphismNSS
import Mathlib.Topology.Separation.Connected

/-!
# Elements of connected normal octonion automorphism subgroups

The concrete faithful operator action supplies an identity neighborhood without
nonidentity cube roots. Every nontrivial connected subgroup contains an element
outside the cube roots in any prescribed identity neighborhood. For a normal
subgroup, the actual invariant-quaternion construction then conjugates such an
element to fix I and preserve the standard quaternion subalgebra setwise.

The cube exclusion survives conjugation; no smallness of the conjugate is
claimed. This removes the order-three exception from a later quaternion-fixer
commutator argument, but does not prove that intersection or simplicity.
-/

noncomputable section
open Filter
open scoped Topology Quaternion

namespace PhysProof.Octonion

/-- Near the identity, a concrete octonion automorphism whose cube is one
must itself be one. This excludes only the specified order, not all torsion. -/
theorem exists_cube_root_free_neighborhood :
    ∃ U ∈ nhds (1 : Aut), ∀ g ∈ U, g ^ 3 = 1 → g = 1 := by
  let f : Aut →* (Space →L[ℝ] Space) :=
    (Units.coeHom (Space →L[ℝ] Space)).comp automorphismSubgroup.subtype
  have hf : Continuous f := Units.continuous_val.comp continuous_subtype_val
  have hinj : Function.Injective f := by
    intro g h heq
    exact Subtype.ext (Units.ext heq)
  obtain ⟨V, hV, htriv⟩ :=
    RealBanachAlgebra.exists_power_neighborhood (Space →L[ℝ] Space)
  have h1V : (1 : Space →L[ℝ] Space) ∈ V := mem_of_mem_nhds hV
  refine ⟨f ⁻¹' V ∩ (fun g => f g ^ 2) ⁻¹' V, ?_, ?_⟩
  · exact inter_mem
      (hf.continuousAt.preimage_mem_nhds (by simpa using hV))
      ((hf.pow 2).continuousAt.preimage_mem_nhds (by simpa using hV))
  · intro g hg hcube
    change f g ∈ V ∧ f g ^ 2 ∈ V at hg
    have hfcube : f g ^ 3 = 1 := by rw [← map_pow, hcube, map_one]
    apply hinj
    rw [map_one]
    apply htriv
    intro k
    rw [pow_eq_pow_mod k hfcube]
    have hmod : k % 3 = 0 ∨ k % 3 = 1 ∨ k % 3 = 2 := by omega
    rcases hmod with h | h | h
    · simpa [h] using h1V
    · simpa [h] using hg.1
    · simpa [h] using hg.2

/-- A nontrivial connected subgroup has an element whose cube is not one
in every ambient identity neighborhood. Closedness is not required. -/
theorem exists_small_not_cube_root (N : Subgroup Aut) [ConnectedSpace N]
    (hN : N ≠ ⊥) {W : Set Aut} (hW : W ∈ nhds (1 : Aut)) :
    ∃ g : Aut, g ∈ N ∧ g ∈ W ∧ g ^ 3 ≠ 1 := by
  letI : Nontrivial N := (Subgroup.nontrivial_iff_ne_bot N).mpr hN
  obtain ⟨U, hU, htriv⟩ := exists_cube_root_free_neighborhood
  have hWU : {g : N | (g : Aut) ∈ W ∩ U} ∈ nhds (1 : N) :=
    continuous_subtype_val.continuousAt.preimage_mem_nhds
      (by simpa using inter_mem hW hU)
  have hne : {g : N | g ≠ 1} ∈ 𝓝[≠] (1 : N) := self_mem_nhdsWithin
  obtain ⟨g, hgWU, hgne⟩ := Filter.nonempty_of_mem
    (inter_mem (mem_nhdsWithin_of_mem_nhds hWU) hne)
  refine ⟨g, g.property, hgWU.1, ?_⟩
  intro hcube
  apply hgne
  exact Subtype.ext (htriv g hgWU.2 hcube)

/-- Every nontrivial connected normal subgroup contains an actual automorphism
fixing I, preserving the standard quaternion subalgebra setwise, and having cube
different from one. No invariant-subalgebra or intersection premise is assumed. -/
theorem exists_quaternion_preserving_not_cube (N : Subgroup Aut) [N.Normal]
    [ConnectedSpace N] (hN : N ≠ ⊥) :
    ∃ g : Aut, g ∈ N ∧ g ^ 3 ≠ 1 ∧ equiv g axisI = axisI ∧
      ∀ x : Space, (equiv g x).2 = 0 ↔ x.2 = 0 := by
  obtain ⟨g, hgN, _, hcube⟩ := exists_small_not_cube_root N hN
    (W := Set.univ) Filter.univ_mem
  obtain ⟨a, haI, haH⟩ := exists_conjugate_preserves_quaternion g
  refine ⟨a * g * a⁻¹, (inferInstance : N.Normal).conj_mem g hgN a, ?_, haI, haH⟩
  intro h
  apply hcube
  rw [conj_pow] at h
  have hh := congrArg (fun x : Aut => a⁻¹ * x * a) h
  simpa [mul_assoc] using hh

#check exists_cube_root_free_neighborhood
#check exists_small_not_cube_root
#check exists_quaternion_preserving_not_cube

-- The selection theorem applies to a concrete nontrivial proper connected
-- subgroup, rather than only to the whole automorphism group.
example {W : Set Aut} (hW : W ∈ nhds (1 : Aut)) :
    ∃ g : Aut, g ∈ quaternionSubalgebraFixer ∧ g ∈ W ∧ g ^ 3 ≠ 1 := by
  apply exists_small_not_cube_root quaternionSubalgebraFixer _ hW
  intro h
  have hg : gradingAut ∈ quaternionSubalgebraFixer := by
    intro a
    simp [gradingAut, gradingEquiv]
  rw [h, Subgroup.mem_bot] at hg
  exact gradingAut_ne_one hg

-- Normality and connectedness have an actual nontrivial instance as well.
example : ∃ g : Aut, g ^ 3 ≠ 1 ∧ equiv g axisI = axisI ∧
    ∀ x : Space, (equiv g x).2 = 0 ↔ x.2 = 0 := by
  letI : ConnectedSpace (⊤ : Subgroup Aut) :=
    Subtype.connectedSpace (show IsConnected (↑(⊤ : Subgroup Aut) : Set Aut) from
      isConnected_univ)
  have htop : (⊤ : Subgroup Aut) ≠ ⊥ := by
    intro h
    have hg : gradingAut ∈ (⊤ : Subgroup Aut) := Subgroup.mem_top _
    rw [h, Subgroup.mem_bot] at hg
    exact gradingAut_ne_one hg
  obtain ⟨g, _, hg⟩ := exists_quaternion_preserving_not_cube ⊤ htop
  exact ⟨g, hg⟩

-- The nontriviality hypothesis cannot be dropped.
example : ¬ ∃ g : Aut, g ∈ (⊥ : Subgroup Aut) ∧ g ^ 3 ≠ 1 := by simp

end PhysProof.Octonion

assert_pure_kernel PhysProof.Octonion.exists_cube_root_free_neighborhood
assert_pure_kernel PhysProof.Octonion.exists_small_not_cube_root
assert_pure_kernel PhysProof.Octonion.exists_quaternion_preserving_not_cube
#print axioms PhysProof.Octonion.exists_cube_root_free_neighborhood
#print axioms PhysProof.Octonion.exists_quaternion_preserving_not_cube
