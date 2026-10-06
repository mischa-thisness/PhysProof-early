import PhysProof
set_option autoImplicit false

/-! s919 freescalar-refute: compiled closure census for the free-scalar axiom family.
Lists every declaration of a `PhysProof` module whose transitive constant closure reaches
`freeScalarField_spectralCondition_axiom`, and checks which of the five jointly
inconsistent axioms each one carries. -/

open Lean Meta

def sfPriv (s : String) : Name :=
  .str (.str (.num `_private.PhysProof.Physics.QFT.FreeField.ScalarField 0) "PhysProof") s

def five : List String := ["freeScalarField_vacuum_invariant_axiom",
  "freeScalarField_covariance_axiom", "freeScalarField_translations_generated_axiom",
  "freeScalarField_jointSpectralMeasure_axiom", "freeScalarField_spectralCondition_axiom"]

def inPhysProof (env : Environment) (n : Name) : Bool :=
  match env.getModuleIdxFor? n with
  | some idx => (env.header.moduleNames[idx.toNat]!).getRoot == `PhysProof
  | none => true

/-- memoised: does constant `n` transitively use `target`? (descends only into PhysProof) -/
partial def reaches (env : Environment) (target : Name) (memo : IO.Ref (Std.HashMap Name Bool))
    (n : Name) : IO Bool := do
  if n == target then return true
  if let some b := (← memo.get)[n]? then return b
  memo.modify (·.insert n false)
  if !inPhysProof env n then return false
  let some ci := env.find? n | return false
  let mut res := false
  for c in ci.getUsedConstantsAsSet.toList do
    if ← reaches env target memo c then
      res := true
      break
  memo.modify (·.insert n res)
  return res

#eval show CoreM Unit from do
  let env ← getEnv
  let target := sfPriv "freeScalarField_spectralCondition_axiom"
  unless env.contains target do throwError "target not found"
  let memos ← five.mapM fun _ => IO.mkRef ({} : Std.HashMap Name Bool)
  let tmemo ← IO.mkRef ({} : Std.HashMap Name Bool)
  let mut hits : Array Name := #[]
  let mut scanned := 0
  for (n, _) in env.constants.toList do
    if inPhysProof env n && (env.getModuleIdxFor? n).isSome then
      scanned := scanned + 1
      if ← reaches env target tmemo n then hits := hits.push n
  IO.println s!"scanned PhysProof constants: {scanned}"
  IO.println s!"constants reaching spectralCondition: {hits.size}"
  for n in hits.qsort (·.toString < ·.toString) do
    let mut carried : Array String := #[]
    for (s, memo) in five.zip memos do
      if ← reaches env (sfPriv s) memo n then
        carried := carried.push ((s.drop "freeScalarField_".length).toString)
    IO.println s!"  {n}  carries {carried.size}/5: {carried}"
