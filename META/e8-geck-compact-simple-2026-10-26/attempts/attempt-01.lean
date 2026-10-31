import PhysProof.Algebra.LieGroup.E8GeckCompactGroupSimplicity
import PhysProof.Algebra.LieGroup.CompactSimple

/-!
# The actual compact E8 group satisfies the public compact-simple interface

The carrier is the constructed identity component of the actual compact E8
Lie algebra's automorphism group. Every field of `CompactSimpleLieGroup` is
proved on this carrier, including the faithful-operator no-small-subgroups
property and the stronger dichotomy for all normal subgroups.
The original opaque E8 declarations in `SOConnectivity` remain unchanged.
This bundle makes no identification with its placeholder `LieAlgebraOf`.
-/

noncomputable section
namespace PhysProof.E8GeckCompactSimple
open E8GeckCompactAutomorphism E8GeckCompactDerivation E8GeckCompactExponential
open E8GeckCompactGroupSimplicity
open scoped Topology

/-- The existing actual identity-component carrier and its inherited topology and group. -/
abbrev Carrier := IdentityAut

/-- The actual faithful continuous operator homomorphism earns the NSS field. -/
theorem noSmallSubgroups :
    ∃ U ∈ nhds (1 : Carrier), ∀ H : Subgroup Carrier, (H : Set Carrier) ⊆ U → H = ⊥ :=
  RealBanachAlgebra.noSmallSubgroups_of_faithful_hom
    operator continuous_operator operator_injective

/-- All fields of the unchanged public interface hold for the constructed carrier. -/
instance compactSimple : CompactSimpleLieGroup Carrier where
  topGroup := identityAutTopologicalGroup
  compact := identityAutCompact
  connected := identityAutConnected
  t2 := identityAutT2
  non_abelian := by
    obtain ⟨g,h,hne⟩ := noncommuting_control
    exact fun hcomm => hne (hcomm g h)
  simple := fun N hN _ _ => by
    letI := hN
    exact normal_subgroup_dichotomy N
  noSmallSubgroups := noSmallSubgroups

/-- The actual carrier satisfies the stronger normal-subgroup conclusion without closure premises. -/
theorem normal_control (N : Subgroup Carrier) [N.Normal] : N = ⊥ ∨ N = ⊤ :=
  normal_subgroup_dichotomy N

/-- Its center is genuinely trivial, rather than merely finite. -/
theorem center_control : Subgroup.center Carrier = ⊥ := center_eq_bot

/-- A genuine exponential of the actual compact algebra moves a concrete Cartan vector. -/
theorem motion_control : ∃ t : ℝ,
    equiv (expAut (innerEquiv skewVector) t) cartanVector ≠ cartanVector :=
  nonidentity_motion_control

/-- Connectedness and actual nontrivial motion exclude a discrete identity neighborhood. -/
theorem identity_neighborhood_control : ¬ IsOpen ((⊥ : Subgroup Carrier) : Set Carrier) :=
  trivial_subgroup_not_open

/-- The public interface excludes every abelian group, including degenerate alternatives. -/
theorem abelian_excluded (G : Type*) [TopologicalSpace G] [CommGroup G] :
    ¬ CompactSimpleLieGroup G := by
  intro h
  exact h.non_abelian mul_comm

#check compactSimple
#check noSmallSubgroups
#check normal_control
#check motion_control

assert_pure_kernel Carrier
assert_pure_kernel noSmallSubgroups
assert_pure_kernel compactSimple
assert_pure_kernel normal_control
assert_pure_kernel center_control
assert_pure_kernel motion_control
assert_pure_kernel identity_neighborhood_control
assert_pure_kernel abelian_excluded

#print axioms noSmallSubgroups
#print axioms compactSimple
#print axioms normal_control
#print axioms center_control
#print axioms motion_control
#print axioms identity_neighborhood_control
#print axioms abelian_excluded
end PhysProof.E8GeckCompactSimple
