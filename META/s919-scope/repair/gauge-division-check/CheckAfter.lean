import PhysProof.Geometry.FiberBundle.GaugeQuotient
import PhysProof.Geometry.FiberBundle.LocalTriviality
import PhysProof.Geometry.FiberBundle.CrossChartLift
import PhysProof.Geometry.FiberBundle.HorizontalLiftGap
import PhysProof.Util.AxiomCarriers
import PhysProof.Util.AssertPureKernel

/-!
s919 gauge-division adversarial check, AFTER state (repair worktree oleans).
-/

set_option autoImplicit false

open Lean Elab Command

namespace GDCheck

open PhysProof

-- (1) The retirement gate, from a file importing every importer of the axiom's module.
assert_axiom_retired "PhysProof.gaugeElement_inv_continuous_axiom"

-- (2) Whole-environment name scan: nothing named like the axiom or its live form survives.
elab "#scan_names " s:str : command => do
  let pat := s.getString
  let env ← getEnv
  let hits := env.constants.fold (fun acc n _ =>
    if (n.toString.splitOn pat).length > 1 then acc.push n else acc) (#[] : Array Name)
  logInfo m!"scan '{pat}': {hits.size} hit(s): {hits}"

#scan_names "gaugeElement_inv_continuous"

-- (3) The deleted axiom's statement, binder for binder, is now a theorem at every universe.
example {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M} (f : GaugeTransformation PB) :
    Continuous (fun p : P => (f.gaugeElement p)⁻¹ • p) :=
  f.continuous_gaugeElement_inv_smul

-- (4) The frozen refutation's hypothesis is the old axiom statement over the frozen
-- structures, at `Type` (as before the repair).
example : (∀ (G : Type) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
      (P M : Type) [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
      (PB : GaugeInvRefutation.PrincipalBundleWithoutDivision G P M)
      (f : GaugeInvRefutation.GaugeTransformationWithoutDivision PB),
      Continuous (fun p : P => (f.gaugeElement p)⁻¹ • p)) → False :=
  gaugeElement_inv_continuous_hypothesis_yields_false

-- (4b) The frozen gauge element is the old definition: on a bundle that HAS the field,
-- transporting through `principalBundleEquiv` gives back the live gauge element.
example {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M) (f : GaugeTransformation PB) (p : P) :
    (GaugeInvRefutation.GaugeTransformationWithoutDivision.gaugeElement
      (B := (GaugeInvRefutation.principalBundleEquiv PB).1)
      ⟨f.toFun, f.continuous_toFun, f.covers_id, f.equivariant⟩ p) = f.gaugeElement p :=
  rfl

-- (5) Statements of the new and restated declarations.
#check @HasContinuousDivision
#check @PrincipalBundle.division_continuous
#check @hasContinuousDivision_of_local_coords
#check @division_hypothesis_is_necessary
#check @GaugeInvRefutation.cexBundle_not_hasContinuousDivision
#check @GaugeInvRefutation.principalBundleEquiv
#check @GaugeInvRefutation.GaugeTransformationWithoutDivision.continuous_gaugeElement_inv_smul_of_division
#print PhysProof.PrincipalBundle
#print PhysProof.GaugeInvRefutation.PrincipalBundleWithoutDivision
#print PhysProof.GaugeTransformation
#print PhysProof.GaugeInvRefutation.GaugeTransformationWithoutDivision

-- (6) Instance leakage: the Group the elaborator actually picks is axiom-free.
theorem gd_mul_inv {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M} (f : GaugeTransformation PB) : f⁻¹ * f = 1 :=
  inv_mul_cancel f

theorem gd_inv_is_inv' {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M} (f : GaugeTransformation PB) : f⁻¹ = f.inv' :=
  rfl

-- (7) Both sides of the field are inhabited / refuted in the tree (non-vacuity).
example : HasContinuousDivision PhysProof.GaugeInvRefutation.CexG
    (fun _ : PhysProof.GaugeInvRefutation.CexG => ()) :=
  (probeUnitBundle (G := PhysProof.GaugeInvRefutation.CexG)).division_continuous

end GDCheck

#print axioms GDCheck.gd_mul_inv
#print axioms GDCheck.gd_inv_is_inv'
#print axioms PhysProof.GaugeTransformation.continuous_gaugeElement_inv_smul
#print axioms PhysProof.GaugeTransformation.inv'
#print axioms PhysProof.instGroupGaugeTransformation
#print axioms PhysProof.gaugeEquivalent_equiv
#print axioms PhysProof.gaugeOrbit_eq_of_gaugeEquivalent
#print axioms PhysProof.gribov_hypothesis_is_necessary
#print axioms PhysProof.gaugeSetoid
#print axioms PhysProof.GaugeQuotientSpace
#print axioms PhysProof.gaugeElement_inv_continuous_hypothesis_yields_false
#print axioms PhysProof.division_hypothesis_is_necessary
#print axioms PhysProof.GaugeInvRefutation.cexBundle_not_hasContinuousDivision
#print axioms PhysProof.GaugeInvRefutation.principalBundleEquiv
#print axioms PhysProof.GaugeInvRefutation.cexGauge
#print axioms PhysProof.GaugeInvRefutation.rmul_doubling_not_continuous
#print axioms PhysProof.hasContinuousDivision_of_local_coords
#print axioms PhysProof.probeUnitBundle
#print axioms PhysProof.CrossChartWitness.trivBundle
#print axioms PhysProof.CrossChartWitness.twoPatch
#print axioms PhysProof.HorizontalLiftGap.lift_uniqueness_underdetermined

-- (8) The FOLLOWUPS pin block, as it would sit at the root (minus the root's other imports).
assert_pure_kernel PhysProof.GaugeTransformation.continuous_gaugeElement_inv_smul
assert_pure_kernel PhysProof.GaugeTransformation.inv'
assert_pure_kernel PhysProof.instGroupGaugeTransformation
assert_pure_kernel PhysProof.hasContinuousDivision_of_local_coords
assert_pure_kernel PhysProof.gaugeElement_inv_continuous_hypothesis_yields_false
assert_pure_kernel PhysProof.division_hypothesis_is_necessary
assert_pure_kernel PhysProof.GaugeInvRefutation.principalBundleEquiv
assert_pure_kernel PhysProof.GaugeInvRefutation.cexGauge
assert_pure_kernel PhysProof.GaugeInvRefutation.rmul_doubling_not_continuous
assert_pure_kernel PhysProof.GaugeInvRefutation.cexBundle_not_hasContinuousDivision
