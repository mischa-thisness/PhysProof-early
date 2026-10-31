import Lean
unsafe def replayFromImports (_ : Lean.Name) : IO Unit :=
  throw <| IO.userError "UNTRUSTED_SHADOW_CHECKER_RAN"
