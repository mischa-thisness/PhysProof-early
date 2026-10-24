import PhysProof.Algebra.LieGroup.OctonionQuaternionNormalSubgroup

/-!
# Connected normal subgroups of actual octonion automorphisms

A nontrivial connected normal subgroup meets the concrete quaternion fixer
outside its center. The earned quaternion conjugacy and neighborhood argument
then puts the whole fixer in the subgroup. The explicit six-factor expression
for automorphisms finishes the proof by normal generation. No closedness of
the subgroup is required, and no abstract G₂ instance is imported or assumed.
-/

noncomputable section

namespace PhysProof.Octonion

/-- Every nontrivial connected normal subgroup of actual octonion
automorphisms is the whole group. Closedness is not required. -/
theorem normal_connected_eq_top_of_ne_bot (N : Subgroup Aut)
    [N.Normal] [ConnectedSpace N] (hN : N ≠ ⊥) : N = ⊤ := by
  obtain ⟨f, hfN, hfnc⟩ := exists_noncentral_quaternion_inter N hN
  let M : Subgroup quaternionSubalgebraFixer := N.subgroupOf quaternionSubalgebraFixer
  have hM : M = ⊤ := quaternionFixer_normal_noncentral_eq_top M ⟨f, hfN, hfnc⟩
  apply normal_eq_top_of_quaternionFixer_le N
  intro g hg
  have hm : (⟨g, hg⟩ : quaternionSubalgebraFixer) ∈ M := by
    rw [hM]
    exact Subgroup.mem_top _
  exact hm

/-- The actual automorphism group has no proper nontrivial connected normal
subgroups, even without a closedness hypothesis. -/
theorem normal_connected_eq_bot_or_top (N : Subgroup Aut)
    [N.Normal] [ConnectedSpace N] : N = ⊥ ∨ N = ⊤ := by
  by_cases hN : N = ⊥
  · exact Or.inl hN
  · exact Or.inr (normal_connected_eq_top_of_ne_bot N hN)

#check normal_connected_eq_top_of_ne_bot
#check normal_connected_eq_bot_or_top

-- The full hypothesis is nonvacuous: the top subgroup is connected, normal,
-- and contains the concrete nonidentity grading automorphism.
example : ∃ N : Subgroup Aut, N.Normal ∧ ConnectedSpace N ∧ N ≠ ⊥ ∧ N = ⊤ := by
  letI : ConnectedSpace (⊤ : Subgroup Aut) :=
    Subtype.connectedSpace (show IsConnected (↑(⊤ : Subgroup Aut) : Set Aut) from
      isConnected_univ)
  have htop : (⊤ : Subgroup Aut) ≠ ⊥ := by
    intro h
    have hg : gradingAut ∈ (⊤ : Subgroup Aut) := Subgroup.mem_top _
    rw [h, Subgroup.mem_bot] at hg
    exact gradingAut_ne_one hg
  exact ⟨⊤, inferInstance, inferInstance, htop,
    normal_connected_eq_top_of_ne_bot ⊤ htop⟩

-- Bottom is a genuine alternative: it does not contain grading and is not top.
example : gradingAut ∉ (⊥ : Subgroup Aut) ∧ (⊥ : Subgroup Aut) ≠ ⊤ := by
  have hg : gradingAut ∉ (⊥ : Subgroup Aut) := by
    simpa only [Subgroup.mem_bot] using gradingAut_ne_one
  refine ⟨hg, ?_⟩
  intro he
  apply hg
  rw [he]
  exact Subgroup.mem_top _

end PhysProof.Octonion

assert_pure_kernel PhysProof.Octonion.normal_connected_eq_top_of_ne_bot
assert_pure_kernel PhysProof.Octonion.normal_connected_eq_bot_or_top
#print axioms PhysProof.Octonion.normal_connected_eq_top_of_ne_bot
#print axioms PhysProof.Octonion.normal_connected_eq_bot_or_top
