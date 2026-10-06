import PhysProof.Algebra.LieGroup.SOConnectivity
set_option autoImplicit false

/-! s919 adversarial verification of the scout claim
    "PhysProof.instT2SpaceG₂ (Algebra/LieGroup/SOConnectivity.lean:3264) is PROVABLE_AS_STATED
     (redundant): it is the `t2` field of the sibling axiom instCompactSimpleLieGroupG₂".

    Independent checks, written without reusing the scout's term:
    (A) fully explicit `@`-term, no instance synthesis anywhere;
    (B) the explicit statement is checked against the axiom (axiom inhabits it);
    (C) `type_of%` check;
    (D) syntactic `Expr` equality of the axiom's type and the theorem's type, and level params;
    (E) the same proof with the axiom's instance attribute erased (synthesis cannot reach it);
    (F) side fact: `T2Space` is NOT free for an arbitrary topology (indiscrete `Bool`), so the
        dependence on the sibling CSLG axiom is essential -- the claim is "redundant given the
        sibling", not "axiom-free". -/

namespace PhysProof.S919T2G2Verify

set_option pp.explicit true in
#check @PhysProof.instT2SpaceG₂
set_option pp.explicit true in
#check @PhysProof.instCompactSimpleLieGroupG₂
set_option pp.explicit true in
#check @PhysProof.CompactSimpleLieGroup.t2
#print PhysProof.instT2SpaceG₂

/-- (A) Fully explicit term. -/
theorem t2_g2_explicit : @T2Space PhysProof.G₂ PhysProof.instTopologicalSpaceG₂ :=
  @PhysProof.CompactSimpleLieGroup.t2 PhysProof.G₂ PhysProof.instTopologicalSpaceG₂
    PhysProof.instGroupG₂ PhysProof.instCompactSimpleLieGroupG₂

/-- (B) The explicit statement is the axiom's statement (axiom inhabits the copy). -/
example : @T2Space PhysProof.G₂ PhysProof.instTopologicalSpaceG₂ := @PhysProof.instT2SpaceG₂

/-- (C) type_of% check. -/
example : type_of% @PhysProof.instT2SpaceG₂ := t2_g2_explicit

/-- (C') definitional equality of the two types. -/
example : (type_of% @PhysProof.instT2SpaceG₂) =
    @T2Space PhysProof.G₂ PhysProof.instTopologicalSpaceG₂ := rfl

-- (D) syntactic equality of the elaborated types.
open Lean Elab Command in
run_cmd do
  let env ← getEnv
  let some ci := env.find? ``PhysProof.instT2SpaceG₂ | throwError "axiom not found"
  let some cj := env.find? ``PhysProof.S919T2G2Verify.t2_g2_explicit | throwError "thm not found"
  let isAx := match ci with | .axiomInfo _ => true | _ => false
  logInfo m!"instT2SpaceG₂ is an axiom: {toString isAx}; levelParams {ci.levelParams}"
  logInfo m!"t2_g2_explicit levelParams {cj.levelParams}"
  logInfo m!"syntactic Expr equality of types: {toString (ci.type == cj.type)}"
  logInfo m!"axiom type: {ci.type}"

-- (E) With the axiom's instance attribute erased, the class projection still closes the goal.
section
attribute [-instance] PhysProof.instT2SpaceG₂
theorem t2_g2_via_class : T2Space PhysProof.G₂ :=
  PhysProof.CompactSimpleLieGroup.t2 (G := PhysProof.G₂)
end

example : type_of% @PhysProof.instT2SpaceG₂ := t2_g2_via_class

/-- (F) T2 is not free: the indiscrete topology on `Bool` is not Hausdorff. So `T2Space G₂`
    cannot be obtained from the carrier + topology axioms alone; the sibling CSLG axiom is
    what supplies it. -/
theorem t2_not_free : ∃ (T : Type) (top : TopologicalSpace T), ¬ @T2Space T top := by
  refine ⟨Bool, ⊤, ?_⟩
  intro h
  obtain ⟨U, V, hU, hV, htU, hfV, hUV⟩ := @t2_separation Bool ⊤ h true false (by decide)
  rw [TopologicalSpace.isOpen_top_iff] at hU hV
  rcases hU with rfl | rfl
  · exact htU
  · rcases hV with rfl | rfl
    · exact hfV
    · exact absurd (Set.disjoint_univ.mp hUV) Set.univ_nonempty.ne_empty

end PhysProof.S919T2G2Verify

#print axioms PhysProof.S919T2G2Verify.t2_g2_explicit
#print axioms PhysProof.S919T2G2Verify.t2_g2_via_class
#print axioms PhysProof.S919T2G2Verify.t2_not_free
