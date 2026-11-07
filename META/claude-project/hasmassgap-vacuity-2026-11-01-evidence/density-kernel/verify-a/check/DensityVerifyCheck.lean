import DensityVerifyPin
import DensityEndToEnd

/-! Skeptic's checks. Nothing here is an input to the chain. -/

namespace VerifyPin

theorem end_to_end_is_target : EndToEndTarget :=
  PhysProof.DensityRoute.free_scalar_not_hasMassGap

theorem density_is_target (m : ℝ) (hm : 0 < m) : DensityTarget m hm :=
  PhysProof.DensityRoute.oneParticleTubeDensity m hm

/-- The definitional bodies agree with no unfolding beyond `delta`. -/
example : EndToEndTarget =
    (∀ (m : ℝ) (hm : 0 < m) (Δ : ℝ),
      ¬ PhysProof.HKTheory.hasMassGap (PhysProof.FreeScalarVacuumAlgebraNet.theory m hm) Δ) := rfl

theorem planted_control : EndToEndTarget := sorry

end VerifyPin

open Lean Elab Command Meta in
run_cmd do
  let env ← getEnv
  -- where the oleans really came from
  for mname in [`DensityEndToEnd, `DensitySkeleton, `DensityReduction, `DensityVerifyPin,
                `PhysProof.Physics.QFT.FreeField.FreeScalarVacuumAlgebraNet,
                `PhysProof.Physics.QFT.Axioms.HaagKastler] do
    let p ← liftIO (findOLean mname)
    logInfo m!"olean {mname} = {p}"
  -- Expr equality of the stored type with the pin typed in a repo-only environment
  let some pin := env.find? ``VerifyPin.EndToEndTarget | throwError "no pin"
  let some thm := env.find? ``PhysProof.DensityRoute.free_scalar_not_hasMassGap | throwError "no thm"
  logInfo m!"end-to-end type == repo-only pin: {thm.type == pin.value!}"
  let thmVal : Expr := match thm with
    | .thmInfo t => t.value
    | _ => mkConst `not_a_theorem
  logInfo m!"kind theorem: {thm.isTheorem}, value depth: {thmVal.approxDepth}, hasSorry value: {thmVal.hasSorry}, hasSorry type: {thm.type.hasSorry}"
  -- own closure walk, not collectAxioms; control: the walk must report sorryAx on a planted decl
  let walk : Name → Environment → (NameSet × Array Name × Array Name × Array Name) := fun root env => Id.run do
    let mut seen : NameSet := {}
    let mut stack : List Name := [root]
    let mut axs : Array Name := #[]
    let mut ops : Array Name := #[]
    let mut uns : Array Name := #[]
    while !stack.isEmpty do
      let n := stack.head!
      stack := stack.tail!
      if seen.contains n then continue
      seen := seen.insert n
      if let some c := env.find? n then
        match c with
          | .axiomInfo _ => axs := axs.push n
          | .opaqueInfo _ => ops := ops.push n
          | _ => pure ()
        if c.isUnsafe || c.isPartial then uns := uns.push n
        for u in c.getUsedConstantsAsSet.toList do
          if !seen.contains u then stack := u :: stack
    return (seen, axs, ops, uns)
  let (seen, axs, ops, uns) := walk ``PhysProof.DensityRoute.free_scalar_not_hasMassGap env
  logInfo m!"own walk: {seen.toList.length} constants; axioms {axs}; unsafe/partial {uns}; opaque count {ops.size}: {ops.toList.take 40}"
  logInfo m!"own walk: ofReduceBool in closure = {seen.contains `Lean.ofReduceBool}, ofReduceNat = {seen.contains `Lean.ofReduceNat}, sorryAx = {seen.contains ``sorryAx}"
  let (_, axsC, _, _) := walk ``VerifyPin.planted_control env
  logInfo m!"instrument control, planted sorry decl: axioms found {axsC}"
  -- module of every named constant in the statement chain
  let names : List Name :=
    [``PhysProof.HKTheory, ``PhysProof.HKTheory.hasMassGap,
     ``PhysProof.FreeScalarVacuumAlgebraNet.theory, ``PhysProof.FreeScalarVacuumAlgebraNet.net,
     ``PhysProof.FreeScalarVacuumAlgebraNet.regionAlgebra,
     ``PhysProof.FreeScalarVacuumAlgebraNet.vacuumState,
     ``PhysProof.FreeScalarFiniteTubeGeometry.tubeSequence,
     ``PhysProof.FreeScalarFiniteTubeGeometry.tube,
     ``PhysProof.FreeScalarFiniteTubeGeometry.tubeCenter,
     ``PhysProof.FreeScalarSeparatedCovarianceNonzero.separatedBox,
     ``PhysProof.FreeScalarSeparatedCovarianceNonzero.separatedCenter,
     ``PhysProof.FreeScalarLocalAlgebras.localizedOneParticle,
     ``PhysProof.FreeScalarLocalAlgebras.algebra,
     ``PhysProof.massShellRestriction, ``PhysProof.OneParticleSpace,
     ``PhysProof.causalComplement, ``PhysProof.lorentzInner, ``PhysProof.MinkowskiSpace,
     ``PhysProof.FreeScalarFiniteTubeCovarianceReduction.no_bounded_estimate_of_tube_approximation,
     ``PhysProof.FreeScalarLocalRealKleinGordon.finite_tube_closure_criterion,
     ``PhysProof.FreeScalarKleinGordonRegularization.regularizedCoefficient,
     ``PhysProof.FreeScalarKleinGordonRegularization.target_tsupport_margin,
     ``PhysProof.FreeScalarKleinGordonRegularization.regularizedCoefficient_eq_zero_on_cylinder,
     ``PhysProof.DensityProbe.OneParticleTubeDensity, ``PhysProof.DensityProbe.shellVectors]
  for n in names do
    let i := env.getModuleIdxFor? n
    let mod := i.map fun i => env.header.moduleNames[i.toNat]!
    logInfo m!"{n} @ {mod}"
  -- inventory of every constant contributed by Density modules
  let densityMods := env.header.moduleNames.toList.filter fun n =>
    (n.toString.startsWith "Density") && n != `DensityVerifyPin
  logInfo m!"density modules visible: {densityMods}"
  let mut counts : Std.HashMap String Nat := {}
  let mut defs : Array Name := #[]
  let mut bad : Array Name := #[]
  let mut foreignNs : Array Name := #[]
  let mut insts : Array Name := #[]
  for (n, c) in env.constants.map₁.toList do
    if let some i := env.getModuleIdxFor? n then
      let mod := env.header.moduleNames[i.toNat]!
      if densityMods.contains mod then
        let k := match c with
          | .axiomInfo _ => "axiom" | .defnInfo _ => "def" | .thmInfo _ => "thm"
          | .opaqueInfo _ => "opaque" | .quotInfo _ => "quot" | .inductInfo _ => "induct"
          | .ctorInfo _ => "ctor" | .recInfo _ => "rec"
        counts := counts.insert k ((counts.getD k 0) + 1)
        if c.isUnsafe || c.isPartial then bad := bad.push n
        match c with
          | .axiomInfo _ | .opaqueInfo _ => bad := bad.push n
          | .defnInfo _ => if !n.isInternal then defs := defs.push n
          | _ => pure ()
        if !((`PhysProof.DensityRoute).isPrefixOf n || (`PhysProof.DensityProbe).isPrefixOf n
             || (`PhysProof.DensityAudit).isPrefixOf n) && !n.isInternal then
          foreignNs := foreignNs.push n
        if (← liftCoreM (Lean.Meta.isInstance n)) then insts := insts.push n
  logInfo m!"density constants by kind: {counts.toList}"
  logInfo m!"unsafe/partial/axiom/opaque in density modules: {bad}"
  logInfo m!"non-internal defs in density modules: {defs}"
  logInfo m!"density constants outside the Density namespaces: {foreignNs}"
  logInfo m!"instances declared by density modules: {insts}"

#print axioms VerifyPin.end_to_end_is_target
#print axioms VerifyPin.density_is_target
#print PhysProof.FreeScalarVacuumAlgebraNet.vacuumState
#print PhysProof.DensityRoute.GaussianTransmutation
#print PhysProof.DensityRoute.E3
#print PhysProof.DensityProbe.WitnessTubeDensity
#print PhysProof.DensityProbe.SymplecticTubeUniqueness
#print PhysProof.DensityProbe.weyl
#print PhysProof.DensityProbe.centeredWeyl
#print PhysProof.DensityRoute.lerchKer
#check @PhysProof.FreeScalarFiniteTubeCovarianceReduction.no_bounded_estimate_of_tube_approximation
#check @PhysProof.FreeScalarLocalRealKleinGordon.finite_tube_closure_criterion
#check @PhysProof.FreeScalarFiniteTubeGeometry.sequence_separation
#check @PhysProof.FreeScalarFiniteTubeGeometry.tube_locality
