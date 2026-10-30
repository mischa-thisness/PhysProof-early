module
import Lean.Elab.Term

/- Negative control: deliberately bypass declaration checking for an UNUSED
   private theorem. Neither the fixture nor this declaration enters PhysProof.
   A replay that loads only exported data would miss this corruption. -/
open Lean in
run_elab
  modifyEnv fun env => Id.run do
    let decl := .thmDecl {
      name := mkPrivateName env `brokenPrivate
      levelParams := []
      type := .const ``False []
      value := .const ``False [] }
    let .ok env := env.addDeclCore (doCheck := false) 0 0 decl none |
      let _ : Inhabited Environment := ⟨env⟩
      unreachable!
    env
