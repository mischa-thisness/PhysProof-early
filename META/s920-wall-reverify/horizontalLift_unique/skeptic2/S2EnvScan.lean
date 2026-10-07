import PhysProof

set_option autoImplicit false

/-!
# s920 SKEPTIC 2 — whole-environment scan: does ANY axiom constrain the velocity choice?

The CHOICE_DEPENDENT verdict rests on "constant-path vanishing is the ONLY constraint on
`Classical.choose (pathVelocity_coords_property P)`". A legitimate axiom anywhere in the
library whose statement reaches `pathVelocity_coords` (directly or through definitions)
could pin the choice and turn the verdict into PROVABLE or REFUTED. This scans every
`axiom` in the full `import PhysProof` environment, following definition VALUES (not proofs)
transitively, for the target constants below. It also lists the theorems whose TYPE reaches
the targets and whose own proof term contains `sorryAx` (the illegitimate pins).
No theorem is claimed here; the output is the measurement.
-/

open Lean Meta

def s2Targets : NameSet :=
  NameSet.empty
    |>.insert `PhysProof.pathVelocity_coords
    |>.insert `PhysProof.PathVelocityCoordsProperty
    |>.insert `PhysProof.pathVelocity
    |>.insert `PhysProof.HorizontalPath
    |>.insert `PhysProof.PathVelocityCoordsProperty.assignment

/-- Constants a declaration's STATEMENT depends on, following definition bodies. -/
def s2Children (ci : ConstantInfo) : Array Name :=
  match ci with
  | .defnInfo d => d.type.getUsedConstants ++ d.value.getUsedConstants
  | .opaqueInfo d => d.type.getUsedConstants ++ d.value.getUsedConstants
  | .inductInfo d => d.type.getUsedConstants ++ d.ctors.toArray
  | _ => ci.type.getUsedConstants

partial def s2Reaches (env : Environment) (n : Name) : StateM (NameMap Bool) Bool := do
  if s2Targets.contains n then return true
  if let some b := (← get).find? n then return b
  modify (·.insert n false)  -- cycle guard
  match env.find? n with
  | none => return false
  | some ci =>
    let mut r := false
    for c in s2Children ci do
      if ← s2Reaches env c then
        r := true
        break
    modify (·.insert n r)
    return r

#eval show CoreM Unit from do
  let env ← getEnv
  let mut memo : NameMap Bool := {}
  let mut nAx := 0
  let mut axHits : Array Name := #[]
  let mut sorryHits : Array Name := #[]
  for (n, ci) in env.constants.toList do
    match ci with
    | .axiomInfo _ =>
      nAx := nAx + 1
      let (b, m) := (s2Reaches env n).run memo
      memo := m
      if b then axHits := axHits.push n
    | .thmInfo t =>
      if (n.toString.startsWith "PhysProof") then
        let (b, m) := (s2Reaches env n).run memo
        memo := m
        if b && t.value.getUsedConstants.contains ``sorryAx then sorryHits := sorryHits.push n
    | _ => pure ()
  IO.println s!"axioms scanned: {nAx}"
  IO.println s!"axioms whose statement reaches the velocity choice: {axHits.toList}"
  IO.println s!"PhysProof theorems with a DIRECT sorryAx whose statement reaches it: {sorryHits.toList}"
  -- controls
  let (c1, _) := (s2Reaches env ``PhysProof.horizontalLift_unique).run {}
  let (c2, _) := (s2Reaches env ``PhysProof.LieAlgValued1FormIsSmooth.placeholder).run {}
  let (c3, _) := (s2Reaches env ``PhysProof.parallelTransport_const_loop).run {}
  IO.println s!"control (expect true) horizontalLift_unique reaches: {c1}"
  IO.println s!"control (expect false) LieAlgValued1FormIsSmooth.placeholder reaches: {c2}"
  IO.println s!"control (expect true, via parallelTransport def) parallelTransport_const_loop reaches: {c3}"
