import PhysProof.Algebra.LieGroup.SOConnectivity
import PhysProof.Algebra.LieGroup.OctonionAutomorphismSimple

/-!
# A concrete compact-simple structure for G₂

All seven fields are supplied by the constructed octonion automorphism group.
This named witness has exactly the type of `instCompactSimpleLieGroupG₂`, but
does not use that axiom and is not registered as another global instance.
The separate SOConnectivity declaration remains unchanged until its current
owner and the integrator can apply the reviewed same-signature replacement.

SOConnectivity must import OctonionAutomorphismSimple directly for that later
replacement; importing this witness module there would create a cycle.
-/

noncomputable section

namespace PhysProof

/-- The original G₂ compact-simple structure, earned from actual octonion
automorphisms. Every field uses its explicit concrete proof. -/
theorem G₂_compactSimple_constructed : CompactSimpleLieGroup G₂ where
  topGroup := Octonion.instIsTopologicalGroupAut
  compact := Octonion.instCompactSpaceAut
  connected := Octonion.aut_connected
  t2 := Octonion.instT2SpaceAut
  non_abelian := Octonion.not_commutative
  simple := fun N hN _ hconn => @Octonion.normal_connected_eq_bot_or_top N hN hconn
  noSmallSubgroups := Octonion.noSmallSubgroups

/-- The generic center-finiteness theorem applied with the concrete witness,
explicitly avoiding selection of the existing axiomatic instance. -/
theorem G₂_center_finite_constructed : Set.Finite (Subgroup.center G₂ : Set G₂) :=
  @CompactSimpleLieGroup.center_finite G₂ instTopologicalSpaceG₂ instGroupG₂
    G₂_compactSimple_constructed

/-- In fact, the explicit automorphism generation argument gives trivial center. -/
theorem G₂_center_eq_bot_constructed : Subgroup.center G₂ = ⊥ :=
  Octonion.center_aut_eq_bot

#check G₂_compactSimple_constructed
#check G₂_center_finite_constructed
#check G₂_center_eq_bot_constructed

-- The structure describes actual noncommuting automorphisms.
example : ∃ g h : G₂, g * h ≠ h * g :=
  ⟨Octonion.cycleAut, Octonion.halfTurnAut, Octonion.cycleAut_halfTurnAut_ne⟩

-- Its trivial center does not mean the whole group is trivial.
example : ∃ g : G₂, g ≠ 1 ∧ g ∉ Subgroup.center G₂ := by
  let g : G₂ := Octonion.gradingAut
  refine ⟨g, Octonion.gradingAut_ne_one, ?_⟩
  rw [G₂_center_eq_bot_constructed, Subgroup.mem_bot]
  exact Octonion.gradingAut_ne_one

assert_pure_kernel G₂_compactSimple_constructed
assert_pure_kernel G₂_center_finite_constructed
assert_pure_kernel G₂_center_eq_bot_constructed
assert_not_axiom G₂_compactSimple_constructed uses instCompactSimpleLieGroupG₂
assert_not_axiom G₂_center_finite_constructed uses instCompactSimpleLieGroupG₂
assert_not_axiom G₂_center_eq_bot_constructed uses instCompactSimpleLieGroupG₂
#print axioms G₂_compactSimple_constructed
#print axioms G₂_center_finite_constructed
#print axioms G₂_center_eq_bot_constructed

end PhysProof
