import PhysProof.Geometry.FiberBundle.Connection
import PhysProof.Geometry.FiberBundle.BundleHorizontalLift
import PhysProof.Geometry.FiberBundle.HorizontalLiftGap
import PhysProof.Geometry.FiberBundle.HorizontalLiftPicard
import PhysProof.Geometry.FiberBundle.HorizontalVelocity
import PhysProof.Geometry.FiberBundle.ParallelTransportAlong
import PhysProof.Geometry.FiberBundle.MatrixHorizontalLift
import PhysProof.Geometry.FiberBundle.ConnectionKernelAudit
import PhysProof.Geometry.FiberBundle.LocalTriviality

set_option autoImplicit false

/-! SKEPTIC 2 (s920): which loaded PhysProof declarations have BOTH live sorry'd walls
(`horizontalLift_exists_unconditional`, `horizontalLift_unique`) in their uncached closure?
Descent is restricted to constants whose name starts with `PhysProof` (Mathlib cannot
reference PhysProof). -/

namespace PhysProof.S920.Skeptic2Closure

open Lean in
def reach (env : Environment) (root : Name) : NameSet := Id.run do
  let mut seen : NameSet := {}
  let mut stack : Array Name := #[root]
  while stack.size > 0 do
    let n := stack.back!
    stack := stack.pop
    if seen.contains n then continue
    seen := seen.insert n
    if !((`PhysProof).isPrefixOf n) then continue
    match env.find? n with
    | none => pure ()
    | some ci =>
      let mut cs : Array Name := ci.type.getUsedConstants
      match ci with
      | .defnInfo d => cs := cs ++ d.value.getUsedConstants
      | .thmInfo d => cs := cs ++ d.value.getUsedConstants
      | .opaqueInfo d => cs := cs ++ d.value.getUsedConstants
      | .inductInfo d => cs := cs ++ d.ctors.toArray ++ d.all.toArray
      | .ctorInfo d => cs := cs.push d.induct
      | .recInfo d =>
          cs := cs ++ d.all.toArray
          for r in d.rules do
            cs := (cs.push r.ctor) ++ r.rhs.getUsedConstants
      | _ => pure ()
      for c in cs do
        unless seen.contains c do stack := stack.push c
  return seen

open Lean Elab Command in
#eval show CommandElabM Unit from do
  let env ← getEnv
  let e := ``PhysProof.horizontalLift_exists_unconditional
  let u := ``PhysProof.horizontalLift_unique
  -- direct checks
  for n in [``PhysProof.parallelTransport_const_loop, ``PhysProof.holonomyGroup_one_mem,
            ``PhysProof.parallelTransport] do
    let s := reach env n
    logInfo m!"{n}: reaches exists={s.contains e} unique={s.contains u}"
  -- scan every loaded PhysProof theorem/def
  let mut both : Array Name := #[]
  let mut onlyE : Nat := 0
  let mut total : Nat := 0
  for (n, ci) in env.constants.toList do
    if !((`PhysProof).isPrefixOf n) then continue
    if n.isInternal then continue
    match ci with
    | .thmInfo _ | .defnInfo _ =>
      total := total + 1
      if n == e || n == u then continue
      let s := reach env n
      if s.contains e && s.contains u then both := both.push n
      else if s.contains e then onlyE := onlyE + 1
    | _ => pure ()
  logInfo m!"scanned {total} PhysProof thm/def; reach BOTH walls: {both.qsort (·.toString < ·.toString)}; reach existence only: {onlyE}"

end PhysProof.S920.Skeptic2Closure
