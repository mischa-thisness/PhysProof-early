import PhysProof.Algebra.LieGroup.SOConnectivity
set_option autoImplicit false

/-! s919 adversarial verification of the scout verdict
    PROVABLE_AS_STATED for `PhysProof.instT2SpaceE₈` (SOConnectivity.lean:3296).

    Independent checks (not reusing the scout's names):
    (a) verbatim-copy of the axiom's statement, tied to the original;
    (b) a derivation from the CSLG axiom written with every implicit argument explicit;
    (c) meta-level check that the CSLG axiom's TYPE does not mention `instT2SpaceE₈`
        (so the derivation is not circular through elaboration);
    (d) universe / instance pinning: `type_of%` equality by `rfl` with the explicit copy;
    (e) independence: without the CSLG axiom, `T2Space E₈` is NOT derivable from the
        carrier/topology/group axioms alone, because a type with an indiscrete topology
        and a group structure need not be T2 (hypothesis-form refutation of the
        "general" statement). This pins the verdict as "redundant GIVEN the sibling
        axiom", not "axiom-free". -/

noncomputable section

namespace PhysProof.S919VerifyT2E8
open PhysProof

-- (a) verbatim copy, checked against the original axiom
example : @T2Space PhysProof.E₈ PhysProof.instTopologicalSpaceE₈ := @PhysProof.instT2SpaceE₈

-- (d) the elaborated type of the axiom is exactly the explicit copy
example : type_of% @PhysProof.instT2SpaceE₈ =
    @T2Space PhysProof.E₈ PhysProof.instTopologicalSpaceE₈ := rfl

-- (b) derivation with everything explicit
theorem t2E8_of_cslg_explicit : @T2Space PhysProof.E₈ PhysProof.instTopologicalSpaceE₈ :=
  @PhysProof.CompactSimpleLieGroup.t2 PhysProof.E₈ PhysProof.instTopologicalSpaceE₈
    PhysProof.instGroupE₈ PhysProof.instCompactSimpleLieGroupE₈

-- exact-statement check against the axiom's elaborated type
example : type_of% @PhysProof.instT2SpaceE₈ := t2E8_of_cslg_explicit

-- (c) the CSLG axiom's type, fully explicit, and its used constants
set_option pp.explicit true in
#check @PhysProof.instCompactSimpleLieGroupE₈
set_option pp.explicit true in
#check @PhysProof.instT2SpaceE₈
set_option pp.explicit true in
#print t2E8_of_cslg_explicit

open Lean Elab Command in
#eval show CommandElabM Unit from do
  let env ← getEnv
  let some ci := env.find? ``PhysProof.instCompactSimpleLieGroupE₈ | throwError "missing"
  let used := ci.type.getUsedConstants
  logInfo m!"CSLG-E8 axiom type uses: {used}"
  if used.contains ``PhysProof.instT2SpaceE₈ then
    throwError "CIRCULAR: CSLG axiom type mentions instT2SpaceE₈"
  let some ti := env.find? ``t2E8_of_cslg_explicit | throwError "missing thm"
  let v ← match ti with
    | .thmInfo tv => pure tv.value
    | _ => throwError "not a theorem"
  logInfo m!"derived proof uses: {v.getUsedConstants}"
  if v.getUsedConstants.contains ``PhysProof.instT2SpaceE₈ then
    throwError "CIRCULAR: proof term mentions instT2SpaceE₈"

-- (e) independence: carrier + topology + group do not force T2.
/-- A nontrivial group with the indiscrete topology is not T2. -/
theorem not_t2_indiscrete (T : Type) (a b : T) (hab : a ≠ b) :
    ¬ @T2Space T ⊤ := by
  intro h
  obtain ⟨u, v, hu, hv, hau, hbv, hdisj⟩ := (@T2Space.t2 T ⊤ h) hab
  rcases (TopologicalSpace.isOpen_top_iff u).1 hu with hu' | hu'
  · rw [hu'] at hau; exact hau
  rcases (TopologicalSpace.isOpen_top_iff v).1 hv with hv' | hv'
  · rw [hv'] at hbv; exact hbv
  rw [hu', hv'] at hdisj
  have he : (Set.univ : Set T) = ∅ := Set.disjoint_univ.1 hdisj
  have ha : a ∈ (Set.univ : Set T) := Set.mem_univ a
  rw [he] at ha
  exact ha

/-- Hypothesis form: the "general" version of the T2 axiom (any type with a topology and
    a group is T2) is false, so `T2Space E₈` carries content beyond the carrier, topology
    and group axioms; it is derivable only via the CSLG axiom. -/
theorem general_t2_false
    (h : ∀ (T : Type) (top : TopologicalSpace T) (_ : Group T), @T2Space T top) : False :=
  not_t2_indiscrete (Multiplicative (ZMod 2)) (Multiplicative.ofAdd 0)
    (Multiplicative.ofAdd 1) (by decide) (h _ ⊤ inferInstance)

end PhysProof.S919VerifyT2E8

end

#print axioms PhysProof.S919VerifyT2E8.t2E8_of_cslg_explicit
#print axioms PhysProof.S919VerifyT2E8.not_t2_indiscrete
#print axioms PhysProof.S919VerifyT2E8.general_t2_false
