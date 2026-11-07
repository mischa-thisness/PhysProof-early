import Lean
open Lean

/-- Compare the kernel content of two oleans: same declaration names, and same type and value
expressions for each. Prints one line per module. -/
def cmpOne (a b : System.FilePath) (tag : String) : IO Bool := do
  let (ma, _) ← readModuleData a
  let (mb, _) ← readModuleData b
  let mut tbl : Std.HashMap Name ConstantInfo := {}
  for n in mb.constNames, c in mb.constants do
    tbl := tbl.insert n c
  let mut missing := 0
  let mut diffType : Array Name := #[]
  let mut diffVal : Array Name := #[]
  for n in ma.constNames, c in ma.constants do
    match tbl[n]? with
    | none => missing := missing + 1
    | some d =>
      if c.type != d.type then diffType := diffType.push n
      let v1 := match c with | .thmInfo t => some t.value | .defnInfo t => some t.value | .opaqueInfo t => some t.value | _ => none
      let v2 := match d with | .thmInfo t => some t.value | .defnInfo t => some t.value | .opaqueInfo t => some t.value | _ => none
      if v1 != v2 then diffVal := diffVal.push n
  let extra := mb.constNames.size - (ma.constNames.size - missing)
  let impSame := ma.imports == mb.imports
  let ok := missing == 0 && extra == 0 && diffType.isEmpty && diffVal.isEmpty && impSame
  IO.println s!"{tag}: consts {ma.constNames.size}/{mb.constNames.size} missing {missing} extra {extra} typeDiff {diffType.size} valDiff {diffVal.size} importsSame {impSame} entries {ma.entries.size}/{mb.entries.size} => {if ok then "SAME KERNEL CONTENT" else "DIFFERENT"}"
  if !ok then
    IO.println s!"  first typeDiff {diffType.toList.take 5}  first valDiff {diffVal.toList.take 5}"
  return ok

def main (args : List String) : IO UInt32 := do
  initSearchPath (← findSysroot)
  match args with
  | [a, b, tag] => return (if ← cmpOne a b tag then 0 else 1)
  | _ => IO.eprintln "usage"; return 2
