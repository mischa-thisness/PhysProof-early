/-
Export-only frontend for Comparator v4.30.0-rc1.
Runs comparison, axiom audit, and kernel replay on serialized text; it never
imports an olean from the project under inspection or elaborates its source.
The reference export must come from a separately reviewed, frozen baseline.
-/
import Comparator
import Lean4Checker.Replay
import Export.Parse
open Lean

private def parseFile (path : String) : IO Export.ExportedEnv := do
  let data ← IO.FS.readBinFile path
  let ref ← IO.mkRef { data : IO.FS.Stream.Buffer }
  Export.parseStream (IO.FS.Stream.ofBuffer ref)

private def primitives : Array Name := #[``Nat.add, ``Nat.sub, ``Nat.mul, ``Nat.pow,
  ``Nat.gcd, ``Nat.div, ``Nat.mod, ``Nat.beq, ``Nat.ble, ``Nat.land, ``Nat.lor,
  ``Nat.xor, ``Nat.shiftLeft, ``Nat.shiftRight, ``String.ofList]

def main (args : List String) : IO Unit := do
  let reference :: candidate :: names := args
    | throw (IO.userError "usage: export-replay REFERENCE CANDIDATE THEOREM...")
  if names.isEmpty then throw (IO.userError "No theorem names supplied")
  let trusted ← parseFile reference
  let solution ← parseFile candidate
  let targets := names.toArray.map String.toName
  let allowed := #[``propext, ``Quot.sound, ``Classical.choice]
  IO.ofExcept (Comparator.compareAt trusted solution (targets ++ allowed) primitives)
  IO.println "PASS: frozen statements and all referenced definition bodies match"
  IO.ofExcept (Comparator.checkAxioms solution targets allowed)
  IO.println "PASS: axiom closure contains only propext, Quot.sound, Classical.choice"
  let env ← Lean.mkEmptyEnvironment
  let consts := solution.constMap.erase `Quot.mk |>.erase `Quot.lift |>.erase `Quot.ind
  discard <| env.replay' consts
  IO.println "PASS: Lean kernel accepted exported proof closure (no project olean imported)"
