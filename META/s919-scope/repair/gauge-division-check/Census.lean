import PhysProof.Geometry.FiberBundle.GaugeQuotient
import PhysProof.Geometry.FiberBundle.LocalTriviality
import PhysProof.Geometry.FiberBundle.CrossChartLift
import PhysProof.Geometry.FiberBundle.HorizontalLiftGap
import PhysProof.Util.AxiomCarriers

/-!
s919 gauge-division adversarial check: per-module axiom census.

For every constant declared in the six bundle modules, print `#print axioms`-style
closures (via `Lean.collectAxioms`) to stdout, one line per constant, sorted.
Run once against main's oleans (BEFORE) and once against the repair worktree's
oleans (AFTER); the diff is the closure delta of the patch.
-/

set_option autoImplicit false

open Lean Elab Command

elab "#gauge_census" : command => do
  let env ← getEnv
  let mods : List Name := [
    `PhysProof.Geometry.FiberBundle.PrincipalBundle,
    `PhysProof.Geometry.FiberBundle.GaugeTransformation,
    `PhysProof.Geometry.FiberBundle.LocalTriviality,
    `PhysProof.Geometry.FiberBundle.CrossChartLift,
    `PhysProof.Geometry.FiberBundle.GaugeQuotient,
    `PhysProof.Geometry.FiberBundle.HorizontalLiftGap]
  let mut lines : Array String := #[]
  for m in mods do
    let some idx := env.getModuleIdx? m | throwError "module {m} not loaded"
    for (n, ci) in env.constants.map₁.toList do
      if env.getModuleIdxFor? n == some idx then
        if n.isInternal && !isPrivateName n then continue
        let kind := match ci with
          | .axiomInfo _ => "AXIOM"
          | .thmInfo _ => "thm"
          | .defnInfo _ => "def"
          | .opaqueInfo _ => "opaque"
          | .inductInfo _ => "induct"
          | .ctorInfo _ => "ctor"
          | .recInfo _ => "rec"
          | .quotInfo _ => "quot"
        let axs ← liftCoreM (collectAxioms n)
        let axs := (axs.map toString).qsort (· < ·)
        lines := lines.push s!"{m.components.getLast!} | {kind} | {n} | {axs.toList}"
  lines := lines.qsort (· < ·)
  IO.println (String.intercalate "\n" lines.toList)
  IO.println s!"TOTAL {lines.size}"

#gauge_census
