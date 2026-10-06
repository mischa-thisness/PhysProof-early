import PhysProof.Analysis.FunctionalIntegral.ReflectionPositivity
import PhysProof.Physics.QFT.Axioms.Reconstruction
set_option autoImplicit false

/-!
# s919 adversarial verify: `OSHamiltonian_axiom` (ReflectionPositivity.lean:548)

Independent exact-statement checks for the scout's DEGENERATE_TRUE verdict.
1. Verbatim copy of the axiom's statement, checked against the original in both directions.
2. A model written against the verbatim copy (no `type_of%`), closure printed.
3. Meta checks: the constant is an `axiom` with no universe parameters; and a scan of the
   environment (ReflectionPositivity + Reconstruction, the only modules that mention it)
   for every constant whose TYPE mentions `OSHamiltonian_axiom`, `OSHamiltonian` or
   `OS_Hamiltonian` -- if no axiom/theorem type mentions them, nothing constrains the marker.
-/

open PhysProof PhysProof.ReflPos

namespace S919QFTVerify2

/-- Verbatim copy of the axiom statement (ReflectionPositivity.lean:548-549). -/
abbrev OSHamiltonianStatement : Type :=
  (rp : ReflectionPositive) → OSHilbertSpace rp → OSHilbertSpace rp

-- copy is checked against the original, both directions
noncomputable example : OSHamiltonianStatement := @PhysProof.ReflPos.OSHamiltonian_axiom
example : type_of% @PhysProof.ReflPos.OSHamiltonian_axiom = OSHamiltonianStatement := rfl

/-- Model written against the verbatim copy, not `type_of%`. -/
def osHamiltonian_identity_model : OSHamiltonianStatement := fun _ x => x

/-- The same model typed at the original's elaborated type. -/
def osHamiltonian_identity_model' : type_of% @PhysProof.ReflPos.OSHamiltonian_axiom :=
  osHamiltonian_identity_model

#print axioms osHamiltonian_identity_model
#print axioms osHamiltonian_identity_model'

open Lean Meta Elab Command in
#eval show CommandElabM Unit from do
  let env ← getEnv
  let n := ``PhysProof.ReflPos.OSHamiltonian_axiom
  match env.find? n with
  | some (.axiomInfo ai) =>
      logInfo m!"{n} is an axiom; levelParams = {ai.levelParams}; isUnsafe = {ai.isUnsafe}; type = {ai.type}"
  | some _ => logInfo m!"{n} exists but is NOT an axiomInfo"
  | none => logInfo m!"{n} not found"
  let targets : List Name :=
    [``PhysProof.ReflPos.OSHamiltonian_axiom, ``PhysProof.ReflPos.OSHamiltonian,
     ``PhysProof.OS_Hamiltonian]
  for t in targets do
    logInfo m!"{t} present in env: {env.contains t}"
  let mut hitsType : Array Name := #[]
  let mut hitsValue : Array Name := #[]
  for (c, ci) in env.constants.toList do
    if ci.type.getUsedConstants.any (targets.contains ·) then
      hitsType := hitsType.push c
    match ci.value? with
    | some v => if v.getUsedConstants.any (targets.contains ·) then hitsValue := hitsValue.push c
    | none => pure ()
  logInfo m!"constants whose TYPE mentions the marker: {hitsType}"
  logInfo m!"constants whose VALUE mentions the marker: {hitsValue}"

end S919QFTVerify2
