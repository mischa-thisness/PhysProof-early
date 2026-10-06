import PhysProof.Physics.QFT.FreeField.FockSpace
set_option autoImplicit false

namespace FockCheckSer
open Lean

def serBI : BinderInfo → String
  | .default => "d" | .implicit => "i" | .strictImplicit => "s" | .instImplicit => "I"

partial def serL : Level → String
  | .zero => "0"
  | .succ l => s!"(S {serL l})"
  | .max a b => s!"(max {serL a} {serL b})"
  | .imax a b => s!"(imax {serL a} {serL b})"
  | .param n => s!"(p {n})"
  | .mvar m => s!"(lmv {m.name})"

partial def serE : Expr → String
  | .bvar i => s!"(bv {i})"
  | .fvar f => s!"(fv {f.name})"
  | .mvar m => s!"(mv {m.name})"
  | .sort l => s!"(sort {serL l})"
  | .const n ls => s!"(c {privateToUserName n} {ls.map serL})"
  | .app f a => s!"(app {serE f} {serE a})"
  | .lam n t b bi => s!"(lam {n} {serBI bi} {serE t} {serE b})"
  | .forallE n t b bi => s!"(pi {n} {serBI bi} {serE t} {serE b})"
  | .letE n t v b nd => s!"(let {n} {nd} {serE t} {serE v} {serE b})"
  | .lit (.natVal v) => s!"(nat {v})"
  | .lit (.strVal s) => s!"(str {s.quote})"
  | .mdata _ e => s!"(md {serE e})"
  | .proj s i e => s!"(proj {privateToUserName s} {i} {serE e})"

def kindOf : ConstantInfo → String
  | .axiomInfo _ => "axiom" | .defnInfo _ => "def" | .thmInfo _ => "theorem"
  | .opaqueInfo _ => "opaque" | .quotInfo _ => "quot" | .inductInfo _ => "inductive"
  | .ctorInfo _ => "ctor" | .recInfo _ => "rec"

end FockCheckSer

open Lean Elab Command FockCheckSer in
run_cmd do
  let env ← getEnv
  let mut out : String := ""
  for u in (["bosonGramPerm_cons_laplace", "fermionDualMapExt", "fermionDualMapExt_ιMulti", "fermionDualMapExt_add", "fermionDualMapExt_smul"] : List String) do
    let user : Name := (`PhysProof).str u
    let n := mkPrivateNameCore `PhysProof.Physics.QFT.FreeField.FockSpace user
    match env.find? n with
    | none => out := out ++ s!"{u}|MISSING\n"
    | some ci =>
      out := out ++ s!"{u}|{kindOf ci}|private={isPrivateName n}|lps={ci.levelParams}\n"
      out := out ++ s!"{u}|TYPE|{serE ci.type}\n"
  for u in (["bosonGramPerm", "fermionExteriorInner", "fermionGramDet"] : List String) do
    let user : Name := (`PhysProof).str u
    let n := mkPrivateNameCore `PhysProof.Physics.QFT.FreeField.FockSpace user
    match env.find? n with
    | none => out := out ++ s!"{u}|MISSING\n"
    | some ci =>
      out := out ++ s!"{u}|{kindOf ci}|private={isPrivateName n}|lps={ci.levelParams}\n"
      out := out ++ s!"{u}|TYPE|{serE ci.type}\n"
      match ci.value? with
      | some v => out := out ++ s!"{u}|VALUE|{serE v}\n"
      | none => out := out ++ s!"{u}|NOVALUE\n"
  IO.FS.writeFile "META/s919-scope/landing/fock-check/dump.olean.txt" out
  logInfo (toString s!"DUMP written: {out.length} chars")

open Lean Elab Command in
run_cmd do
  let env ← getEnv
  let m := `PhysProof.Physics.QFT.FreeField.FockSpace
  for u in ["bosonGramPerm_cons_laplace", "fermionDualMapExt", "fermionDualMapExt_ιMulti",
      "fermionDualMapExt_add", "fermionDualMapExt_smul"] do
    let n := mkPrivateNameCore m ((`PhysProof).str u)
    let axs ← collectAxioms n
    logInfo (toString s!"OLEAN {u}: {axs.toList}")
