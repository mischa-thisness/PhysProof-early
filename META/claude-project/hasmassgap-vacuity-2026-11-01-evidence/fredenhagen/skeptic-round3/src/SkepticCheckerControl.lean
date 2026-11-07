import Lean
/-! Instrument control for leanchecker: a declaration of `False` added with kernel checking skipped.
The elaborator accepts it; a working replay must reject this module. -/
open Lean Elab Command

def bogusVal : TheoremVal where
  name := `skepticBogus
  levelParams := []
  type := mkConst `False
  value := mkConst `True.intro

set_option debug.skipKernelTC true in
run_cmd liftCoreM (addDecl (Declaration.thmDecl bogusVal))

#print axioms skepticBogus
