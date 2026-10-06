import Mathlib.Topology.Algebra.Module.Basic
import Mathlib.LinearAlgebra.TensorPower.Symmetric
import Mathlib.LinearAlgebra.ExteriorPower.Basic
import Mathlib.MeasureTheory.Measure.MeasureSpace
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.Util.AssertNoSorry
import PhysProof.Mathlib.IteratedTensor
import PhysProof.Mathlib.SymMapDescent
import PhysProof.Util.AssertNotAxiom

set_option autoImplicit false

/-! s919 margolus-levitin-check: read the `exportedAxiomsExt` entries straight out of a
MathLibDebt olean (no import of it, so no overlay needed) and compare each cached entry with a
fresh per-constant traversal of the module's own constants; imported names are resolved with
`collectAxioms` in this file's environment, which has exactly MathLibDebt's imports. -/

open Lean Elab Command

/-- Fresh reachability over the olean's constants (no memo across root constants). -/
partial def freshAx (mods : NameMap ConstantInfo) (c : Name) :
    StateT (NameSet × NameSet) CommandElabM Unit := do
  if (← get).1.contains c then return
  modify fun (v, a) => (v.insert c, a)
  match mods.find? c with
  | none =>
    let axs ← (collectAxioms c : CommandElabM (Array Name))
    modify fun (v, a) => (v, axs.foldl (·.insert ·) a)
  | some ci =>
    let deps (e : Expr) : Array Name := e.getUsedConstants
    match ci with
    | .axiomInfo v =>
      modify fun (vv, a) => (vv, a.insert c)
      for d in deps v.type do freshAx mods d
    | .defnInfo v => for d in deps v.type ++ deps v.value do freshAx mods d
    | .thmInfo v => for d in deps v.type ++ deps v.value do freshAx mods d
    | .opaqueInfo v => for d in deps v.type ++ deps v.value do freshAx mods d
    | .ctorInfo v => for d in deps v.type do freshAx mods d
    | .recInfo v => for d in deps v.type do freshAx mods d
    | .inductInfo v =>
      for d in deps v.type do freshAx mods d
      for d in v.ctors do freshAx mods d
    | .quotInfo _ => pure ()

/-- The cached exported-axiom entries stored in an olean. -/
unsafe def oleanEntries (path : System.FilePath) :
    IO (ModuleData × Array Name × Array (Name × Array Name)) := do
  let (md, _) ← readModuleData path
  let mut exts := #[]
  let mut out := #[]
  for (n, ents) in md.entries do
    if (n.toString.splitOn "exportedAxiomsExt").length > 1 then
      exts := exts.push n
      for e in ents do out := out.push (unsafeCast e : Name × Array Name)
  return (md, exts, out)

/-- Audit one olean: count cached entries that differ from a fresh traversal. -/
unsafe def auditOlean (label : String) (path : System.FilePath) : CommandElabM Unit := do
  let (md, exts, entries) ← oleanEntries path
  let mut mods : NameMap ConstantInfo := {}
  for ci in md.constants do mods := mods.insert ci.name ci
  let mut bad : Array MessageData := #[]
  for (c, cached) in entries do
    let ((), (_, fr)) ← (freshAx mods c).run ({}, {})
    let cs : NameSet := cached.foldl (·.insert ·) {}
    let missing := fr.toList.filter (fun a => !cs.contains a)
    let extra := cached.toList.filter (fun a => !fr.contains a)
    if !missing.isEmpty || !extra.isEmpty then
      bad := bad.push m!"  {c}: cached entry misses {missing}, extra {extra}"
  logInfo m!"[{label}] ext={exts} constants={md.constNames.size} entries={entries.size} mismatches={bad.size}"
  for b in bad do logInfo b
  for (c, cached) in entries do
    if c == `PhysProof.Axioms.OrthogonalizingEvolution ||
        c == `PhysProof.Axioms.margolus_levitin_action_lower_bound_axiom then
      logInfo m!"  [{label}] cached {c} = {cached}"

/-- Control: are two oleans' cached entries identical? -/
unsafe def sameEntries (a b : System.FilePath) : CommandElabM Unit := do
  let (_, _, ea) ← oleanEntries a
  let (_, _, eb) ← oleanEntries b
  let same := ea.size == eb.size && (ea.zip eb).all fun (x, y) => x.1 == y.1 && x.2 == y.2
  logInfo m!"[control] cached entries identical ({a} vs {b}): {same} ({ea.size} vs {eb.size})"

#eval auditOlean "lake-built HEAD" "/home/mischa/projects/PhysProof/.lake/build/lib/lean/PhysProof/Axioms/MathLibDebt.olean"
#eval auditOlean "probe HEAD" "/home/mischa/projects/PhysProof/META/s919-scope/repair/margolus-levitin-check/oleans/head/MathLibDebt.olean"
#eval auditOlean "patched" "/home/mischa/projects/PhysProof/META/s919-scope/repair/margolus-levitin-check/oleans/patched/MathLibDebt.olean"
#eval auditOlean "variant guards-inside" "/home/mischa/projects/PhysProof/META/s919-scope/repair/margolus-levitin-check/oleans/variant/MathLibDebt.olean"
#eval sameEntries "/home/mischa/projects/PhysProof/.lake/build/lib/lean/PhysProof/Axioms/MathLibDebt.olean" "/home/mischa/projects/PhysProof/META/s919-scope/repair/margolus-levitin-check/oleans/head/MathLibDebt.olean"
