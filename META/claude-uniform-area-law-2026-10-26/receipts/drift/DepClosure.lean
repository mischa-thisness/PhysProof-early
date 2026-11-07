import Lean
open Lean Elab Command

/-- Constants reachable from `root` through the types of all constants and the
values of definitions (theorem proofs are skipped: they do not affect meaning). -/
partial def depClosure (env : Environment) (root : Name) : Array Name := Id.run do
  let mut seen : NameSet := {}
  let mut stack : Array Name := #[root]
  let mut out : Array Name := #[]
  while !stack.isEmpty do
    let n := stack.back!
    stack := stack.pop
    if seen.contains n then continue
    seen := seen.insert n
    match env.find? n with
    | none => continue
    | some ci =>
      out := out.push n
      let mut es : Array Expr := #[ci.type]
      match ci with
      | .defnInfo d => es := es.push d.value
      | .opaqueInfo d => es := es.push d.value
      | .inductInfo d => for c in d.ctors do stack := stack.push c
      | .ctorInfo d => stack := stack.push d.induct
      | _ => pure ()
      for e in es do
        for c in e.getUsedConstants do
          unless seen.contains c do stack := stack.push c
  return out

elab "#dep_closure " id:ident : command => do
  let env ← getEnv
  let root := id.getId
  let names := depClosure env root
  let mut lines : Array String := #[]
  for n in names do
    let some ci := env.find? n | continue
    let kind := match ci with
      | .defnInfo _ => "def" | .thmInfo _ => "thm" | .axiomInfo _ => "axiom"
      | .opaqueInfo _ => "opaque" | .quotInfo _ => "quot" | .inductInfo _ => "induct"
      | .ctorInfo _ => "ctor" | .recInfo _ => "rec"
    let vh := match ci with
      | .defnInfo d => toString d.value.hash
      | _ => "-"
    lines := lines.push s!"{n}\t{kind}\t{ci.type.hash}\t{vh}"
  logInfo m!"DEPCLOSURE {names.size}\n{String.intercalate "\n" lines.toList}"
