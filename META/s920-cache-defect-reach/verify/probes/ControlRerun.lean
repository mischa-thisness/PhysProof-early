import Lean
import PhysProof.Util.AssertPureKernel
import PhysProof.Util.AssertNotAxiom
import CacheDefectScratch.A

set_option autoImplicit false
set_option maxHeartbeats 0

/-! s920 positive/negative control for the uncached axiom-closure instrument, against the
scratch module `CacheDefectScratch.A` (compiled to an olean, so its `exportedAxiomsExt` entries
were produced by Lean's real export pass). Every shape there has TRUE closure containing
`ArisesCtl` by construction. -/

/-! ## s920 instrument: an UNCACHED, SCC-correct axiom closure (no `exportedAxiomsExt`, no
`collectAxioms` state).

`edgesOf` reproduces the edge set of `Lean.CollectAxioms.collect` (toolchain v4.30.0-rc1),
read from the kernel environment `env.checked.get` exactly as `collect` reads it. With
`extended := true` it also adds, for an inductive, its mutual siblings (`all`) and recursors
(`rec`, `rec_i`), and for a constructor its inductive (these never add an axiom that the
faithful edges miss, and the probe checks that).

`run` is an iterative Tarjan SCC over the graph reachable from `roots`. When an SCC is
popped, every successor outside it belongs to an already-finished SCC (Tarjan pops in
reverse topological order), so the SCC's axiom set is the union of its members' own axiom
bits and its successor SCCs' finished sets. No partial result of an unfinished SCC is ever
read: this is the step the Lean cache gets wrong (its `#[]` sentinel). Axiom sets are
bitsets in a `Nat`, bit `k` = `axNames[k]`. -/

open Lean Elab Command

namespace S920Uncached

def edgesOf (kenv : Kernel.Environment) (extended : Bool) (c : Name) : Array Name × Bool :=
  match kenv.find? c with
  | some (.axiomInfo v)  => (v.type.getUsedConstants, true)
  | some (.defnInfo v)   => (v.type.getUsedConstants ++ v.value.getUsedConstants, false)
  | some (.thmInfo v)    => (v.type.getUsedConstants ++ v.value.getUsedConstants, false)
  | some (.opaqueInfo v) => (v.type.getUsedConstants ++ v.value.getUsedConstants, false)
  | some (.quotInfo _)   => (#[], false)
  | some (.ctorInfo v)   =>
      let base := v.type.getUsedConstants
      (if extended then base.push v.induct else base, false)
  | some (.recInfo v)    => (v.type.getUsedConstants, false)
  | some (.inductInfo v) =>
      let base := v.type.getUsedConstants ++ v.ctors.toArray
      if extended then
        let recs := (List.range (v.numNested + 1)).filterMap fun i =>
          let r : Name := if i == 0 then .str v.name "rec" else .str v.name s!"rec_{i}"
          if (kenv.find? r).isSome then some r else none
        (base ++ v.all.toArray ++ recs.toArray, false)
      else (base, false)
  | none => (#[], false)

structure Graph where
  ids      : Std.HashMap Name Nat
  names    : Array Name
  succ     : Array (Array Nat)
  own      : Array Nat
  comp     : Array Nat
  compVal  : Array Nat
  compSize : Array Nat
  axIds    : Std.HashMap Name Nat
  axNames  : Array Name

def run (kenv : Kernel.Environment) (extended : Bool) (roots : Array Name) : Graph := Id.run do
  let mut ids : Std.HashMap Name Nat := {}
  let mut names : Array Name := #[]
  let mut succ : Array (Array Nat) := #[]
  let mut own : Array Nat := #[]
  let mut idx : Array Nat := #[]
  let mut low : Array Nat := #[]
  let mut onSt : Array Bool := #[]
  let mut comp : Array Nat := #[]
  let mut compVal : Array Nat := #[]
  let mut compSize : Array Nat := #[]
  let mut axIds : Std.HashMap Name Nat := {}
  let mut axNames : Array Name := #[]
  let mut counter : Nat := 0
  let mut S : Array Nat := #[]
  for rn in roots do
    let mut r := 0
    match ids[rn]? with
    | some i => r := i
    | none =>
      r := names.size
      ids := ids.insert rn r; names := names.push rn; succ := succ.push #[]
      own := own.push 0; idx := idx.push 0; low := low.push 0; onSt := onSt.push false
      comp := comp.push 0
    if idx[r]! != 0 then continue
    let mut pending : Option Nat := some r
    let mut cs : Array (Nat × Nat) := #[]
    repeat
      if let some w := pending then
        pending := none
        counter := counter + 1
        idx := idx.set! w counter; low := low.set! w counter; onSt := onSt.set! w true
        S := S.push w
        let wn := names[w]!
        let (ns, isAx) := edgesOf kenv extended wn
        if isAx then
          let mut b := 0
          match axIds[wn]? with
          | some k => b := k
          | none =>
            b := axNames.size; axIds := axIds.insert wn b; axNames := axNames.push wn
          own := own.set! w (1 <<< b)
        let mut sw : Array Nat := Array.mkEmpty ns.size
        for n in ns do
          match ids[n]? with
          | some i => sw := sw.push i
          | none =>
            let i := names.size
            ids := ids.insert n i; names := names.push n; succ := succ.push #[]
            own := own.push 0; idx := idx.push 0; low := low.push 0; onSt := onSt.push false
            comp := comp.push 0
            sw := sw.push i
        succ := succ.set! w sw
        cs := cs.push (w, 0)
      if cs.isEmpty then break
      let (v, i) := cs.back!
      let sv := succ[v]!
      if i < sv.size then
        cs := cs.set! (cs.size - 1) (v, i + 1)
        let w := sv[i]!
        if idx[w]! == 0 then
          pending := some w
        else if onSt[w]! then
          low := low.set! v (min low[v]! idx[w]!)
      else
        cs := cs.pop
        if low[v]! == idx[v]! then
          let cid := compVal.size
          let mut members : Array Nat := #[]
          let mut go := true
          while go do
            let w := S.back!
            S := S.pop
            onSt := onSt.set! w false
            comp := comp.set! w cid
            members := members.push w
            if w == v then go := false
          let mut val : Nat := 0
          for w in members do
            val := val ||| own[w]!
            for x in succ[w]! do
              let cx := comp[x]!
              if cx != cid then val := val ||| compVal[cx]!
          compVal := compVal.push val
          compSize := compSize.push members.size
        if !cs.isEmpty then
          let (u, _) := cs.back!
          low := low.set! u (min low[u]! low[v]!)
  return { ids, names, succ, own, comp, compVal, compSize, axIds, axNames }

/-- Uncached closure bitset of a constant already in the graph. -/
def Graph.closure (g : Graph) (n : Name) : Option Nat :=
  g.ids[n]?.map fun i => g.compVal[g.comp[i]!]!

def Graph.bitsToNames (g : Graph) (b : Nat) : Array Name := Id.run do
  let mut out := #[]
  for k in [0:g.axNames.size] do
    if b.testBit k then out := out.push g.axNames[k]!
  return out

/-- Cached `collectAxioms` result as a bitset over the graph's axioms, plus any cached axiom
the graph never reached (would mean the walk misses an edge). -/
def Graph.toBits (g : Graph) (axs : Array Name) : Nat × Array Name := Id.run do
  let mut b : Nat := 0
  let mut unknown := #[]
  for a in axs do
    match g.axIds[a]? with
    | some k => b := b ||| (1 <<< k)
    | none => unknown := unknown.push a
  return (b, unknown)

def diff (a b : Nat) : Nat := a &&& (a ^^^ b)

/-- Plain BFS on the graph's successor arrays, no memo of any kind (validation of the SCC
dynamic programme). -/
def Graph.bfs (g : Graph) (r : Nat) : Nat := Id.run do
  let mut seen : Std.HashSet Nat := ({} : Std.HashSet Nat).insert r
  let mut q : Array Nat := #[r]
  let mut h : Nat := 0
  let mut val : Nat := 0
  while h < q.size do
    let v := q[h]!
    h := h + 1
    val := val ||| g.own[v]!
    for w in g.succ[v]! do
      if !seen.contains w then
        seen := seen.insert w
        q := q.push w
  return val

/-- Fully independent BFS by NAME, recomputing every edge from the kernel environment with
no id map and no graph (validation of the graph construction as well). -/
def bfsByName (kenv : Kernel.Environment) (root : Name) : NameSet := Id.run do
  let mut seen : NameSet := ({} : NameSet).insert root
  let mut q : Array Name := #[root]
  let mut h : Nat := 0
  let mut axs : NameSet := {}
  while h < q.size do
    let v := q[h]!
    h := h + 1
    let (ns, isAx) := edgesOf kenv false v
    if isAx then axs := axs.insert v
    for w in ns do
      if !seen.contains w then
        seen := seen.insert w
        q := q.push w
  return axs

def kernel3 : List Name := [``propext, ``Classical.choice, ``Quot.sound]

def nameList (xs : Array Name) : String :=
  ",".intercalate (xs.toList.map toString)

def kindOf (kenv : Kernel.Environment) (n : Name) : String :=
  match kenv.find? n with
  | some (.axiomInfo _) => "axiom" | some (.defnInfo _) => "def" | some (.thmInfo _) => "thm"
  | some (.opaqueInfo _) => "opaque" | some (.quotInfo _) => "quot" | some (.ctorInfo _) => "ctor"
  | some (.recInfo _) => "rec" | some (.inductInfo _) => "induct" | none => "none"

def moduleOf (env : Environment) (n : Name) : Name :=
  match env.getModuleIdxFor? n with
  | some i => env.header.moduleNames[i.toNat]!
  | none => env.mainModule

end S920Uncached

theorem downS00 (s : CtlS00) : s = s := rfl
theorem downS01 (s : CtlS01) : s = s := rfl
theorem downS02 (s : CtlS02) : s = s := rfl
theorem downS03 (s : CtlS03) : s = s := rfl
theorem downS04 (s : CtlS04) : s = s := rfl
theorem downS05 (s : CtlS05) : s = s := rfl
theorem downS06 (s : CtlS06) : s = s := rfl
theorem downS07 (s : CtlS07) : s = s := rfl
theorem downS08 (s : CtlS08) : s = s := rfl
theorem downS09 (s : CtlS09) : s = s := rfl
theorem downS10 (s : CtlS10) : s = s := rfl
theorem downS11 (s : CtlS11) : s = s := rfl
theorem downS12 (s : CtlS12) : s = s := rfl
theorem downS13 (s : CtlS13) : s = s := rfl
theorem downS14 (s : CtlS14) : s = s := rfl
theorem downS15 (s : CtlS15) : s = s := rfl
theorem downS16 (s : CtlS16) : s = s := rfl
theorem downS17 (s : CtlS17) : s = s := rfl
theorem downS18 (s : CtlS18) : s = s := rfl
theorem downS19 (s : CtlS19) : s = s := rfl
theorem downS20 (s : CtlS20) : s = s := rfl
theorem downS21 (s : CtlS21) : s = s := rfl
theorem downS22 (s : CtlS22) : s = s := rfl
theorem downS23 (s : CtlS23) : s = s := rfl
theorem downS24 (s : CtlS24) : s = s := rfl
theorem downS25 (s : CtlS25) : s = s := rfl
theorem downS26 (s : CtlS26) : s = s := rfl
theorem downS27 (s : CtlS27) : s = s := rfl
theorem downS28 (s : CtlS28) : s = s := rfl
theorem downS29 (s : CtlS29) : s = s := rfl
theorem downS30 (s : CtlS30) : s = s := rfl
theorem downS31 (s : CtlS31) : s = s := rfl
theorem downS32 (s : CtlS32) : s = s := rfl
theorem downS33 (s : CtlS33) : s = s := rfl
theorem downS34 (s : CtlS34) : s = s := rfl
theorem downS35 (s : CtlS35) : s = s := rfl
theorem downS36 (s : CtlS36) : s = s := rfl
theorem downS37 (s : CtlS37) : s = s := rfl
theorem downS38 (s : CtlS38) : s = s := rfl
theorem downS39 (s : CtlS39) : s = s := rfl
theorem downN00 (s : NatS00) : s = s := rfl
theorem downN01 (s : NatS01) : s = s := rfl
theorem downN02 (s : NatS02) : s = s := rfl
theorem downN03 (s : NatS03) : s = s := rfl
theorem downN04 (s : NatS04) : s = s := rfl
theorem downN05 (s : NatS05) : s = s := rfl
theorem downN06 (s : NatS06) : s = s := rfl
theorem downN07 (s : NatS07) : s = s := rfl
theorem downN08 (s : NatS08) : s = s := rfl
theorem downN09 (s : NatS09) : s = s := rfl
theorem downN10 (s : NatS10) : s = s := rfl
theorem downN11 (s : NatS11) : s = s := rfl
theorem downN12 (s : NatS12) : s = s := rfl
theorem downN13 (s : NatS13) : s = s := rfl
theorem downN14 (s : NatS14) : s = s := rfl
theorem downN15 (s : NatS15) : s = s := rfl
theorem downN16 (s : NatS16) : s = s := rfl
theorem downN17 (s : NatS17) : s = s := rfl
theorem downN18 (s : NatS18) : s = s := rfl
theorem downN19 (s : NatS19) : s = s := rfl
theorem downN20 (s : NatS20) : s = s := rfl
theorem downN21 (s : NatS21) : s = s := rfl
theorem downN22 (s : NatS22) : s = s := rfl
theorem downN23 (s : NatS23) : s = s := rfl
theorem downN24 (s : NatS24) : s = s := rfl
theorem downN25 (s : NatS25) : s = s := rfl
theorem downN26 (s : NatS26) : s = s := rfl
theorem downN27 (s : NatS27) : s = s := rfl
theorem downN28 (s : NatS28) : s = s := rfl
theorem downN29 (s : NatS29) : s = s := rfl
theorem downN30 (s : NatS30) : s = s := rfl
theorem downN31 (s : NatS31) : s = s := rfl
theorem downN32 (s : NatS32) : s = s := rfl
theorem downN33 (s : NatS33) : s = s := rfl
theorem downN34 (s : NatS34) : s = s := rfl
theorem downN35 (s : NatS35) : s = s := rfl
theorem downN36 (s : NatS36) : s = s := rfl
theorem downN37 (s : NatS37) : s = s := rfl
theorem downN38 (s : NatS38) : s = s := rfl
theorem downN39 (s : NatS39) : s = s := rfl
theorem downTa00 : CtlT00.a = CtlT00.a := rfl
theorem downT00 (t : CtlT00) : t = t := rfl
theorem downTa01 : CtlT01.a = CtlT01.a := rfl
theorem downT01 (t : CtlT01) : t = t := rfl
theorem downTa02 : CtlT02.a = CtlT02.a := rfl
theorem downT02 (t : CtlT02) : t = t := rfl
theorem downTa03 : CtlT03.a = CtlT03.a := rfl
theorem downT03 (t : CtlT03) : t = t := rfl
theorem downTa04 : CtlT04.a = CtlT04.a := rfl
theorem downT04 (t : CtlT04) : t = t := rfl
theorem downTa05 : CtlT05.a = CtlT05.a := rfl
theorem downT05 (t : CtlT05) : t = t := rfl
theorem downTa06 : CtlT06.a = CtlT06.a := rfl
theorem downT06 (t : CtlT06) : t = t := rfl
theorem downTa07 : CtlT07.a = CtlT07.a := rfl
theorem downT07 (t : CtlT07) : t = t := rfl
theorem downTa08 : CtlT08.a = CtlT08.a := rfl
theorem downT08 (t : CtlT08) : t = t := rfl
theorem downTa09 : CtlT09.a = CtlT09.a := rfl
theorem downT09 (t : CtlT09) : t = t := rfl
theorem downTa10 : CtlT10.a = CtlT10.a := rfl
theorem downT10 (t : CtlT10) : t = t := rfl
theorem downTa11 : CtlT11.a = CtlT11.a := rfl
theorem downT11 (t : CtlT11) : t = t := rfl
theorem downTa12 : CtlT12.a = CtlT12.a := rfl
theorem downT12 (t : CtlT12) : t = t := rfl
theorem downTa13 : CtlT13.a = CtlT13.a := rfl
theorem downT13 (t : CtlT13) : t = t := rfl
theorem downTa14 : CtlT14.a = CtlT14.a := rfl
theorem downT14 (t : CtlT14) : t = t := rfl
theorem downTa15 : CtlT15.a = CtlT15.a := rfl
theorem downT15 (t : CtlT15) : t = t := rfl
theorem downTa16 : CtlT16.a = CtlT16.a := rfl
theorem downT16 (t : CtlT16) : t = t := rfl
theorem downTa17 : CtlT17.a = CtlT17.a := rfl
theorem downT17 (t : CtlT17) : t = t := rfl
theorem downTa18 : CtlT18.a = CtlT18.a := rfl
theorem downT18 (t : CtlT18) : t = t := rfl
theorem downTa19 : CtlT19.a = CtlT19.a := rfl
theorem downT19 (t : CtlT19) : t = t := rfl
theorem downM0 (m : CtlM0) : m = m := rfl
theorem downMz : CtlM0.z = CtlM0.z := rfl

open S920Uncached in
#eval show CommandElabM Unit from do
  let env ← getEnv
  let kenv := env.checked.get
  let scratch : Name := `CacheDefectScratch.A
  let mut roots : Array Name := #[]
  for (n, _) in env.constants.map₁.toList do
    if moduleOf env n == scratch then roots := roots.push n
  let nScratch := roots.size
  roots := env.constants.map₂.foldl (fun acc n _ => acc.push n) roots
  roots := roots.qsort Name.quickLt
  let t0 ← IO.monoMsNow
  let g := run kenv false roots
  let t1 ← IO.monoMsNow
  logInfo m!"roots: {roots.size} ({nScratch} from CacheDefectScratch.A, {roots.size - nScratch} local); graph nodes {g.names.size}; SCCs {g.compVal.size}; SCCs of size >= 2: {(g.compSize.filter (· ≥ 2)).size}; max SCC {g.compSize.foldl max 0}; axioms reached {g.axNames.size}; {t1 - t0} ms"
  let some arIdx := g.axIds[``ArisesCtl]? | throwError "ArisesCtl not reached"
  let mut lines : Array String := #["name\tkind\tmodule\tcached\tuncached\tmissing_in_cached\textra_in_cached\ttruth_has_ArisesCtl\tuncached_has_ArisesCtl\tcached_has_ArisesCtl"]
  let mut nMissing : Nat := 0
  let mut nExtra : Nat := 0
  let mut nTruthBad : Nat := 0
  let mut nBfsBad : Nat := 0
  let mut nameBfsBad : Nat := 0
  let mut missingNames : Array Name := #[]
  for n in roots do
    if n.isInternal && !(toString n).startsWith "early" then pure ()
    let cached ← collectAxioms n
    let some unc := g.closure n | throwError "root {n} not in graph"
    let (cb, unknown) := g.toBits cached
    let miss := diff unc cb
    let extra := diff cb unc
    if miss != 0 then nMissing := nMissing + 1; missingNames := missingNames.push n
    if extra != 0 || !unknown.isEmpty then nExtra := nExtra + 1
    -- ground truth by construction: everything in the scratch module or the local downstream
    -- block that mentions a Ctl/Nat shape carries ArisesCtl
    let s := toString n
    let truth := (s.startsWith "Ctl" || s.startsWith "NatS" || s.startsWith "down" || s.startsWith "early" || s == "uf" || s == "ug" || s.startsWith "ArisesCtl" || s == "hAx0")
    let uHas := unc.testBit arIdx
    let cHas := cb.testBit arIdx
    if truth && !uHas then nTruthBad := nTruthBad + 1
    -- validation of the SCC dynamic programme by plain BFS (no memo), and of the graph
    -- construction by a name-level BFS recomputing every edge
    let some i := g.ids[n]? | throwError "?"
    if g.bfs i != unc then nBfsBad := nBfsBad + 1
    let nb := bfsByName kenv n
    let (nbBits, nbUnknown) := g.toBits nb.toArray
    if nbBits != unc || !nbUnknown.isEmpty then nameBfsBad := nameBfsBad + 1
    lines := lines.push s!"{n}\t{kindOf kenv n}\t{moduleOf env n}\t{nameList cached}\t{nameList (g.bitsToNames unc)}\t{nameList (g.bitsToNames miss)}\t{nameList ((g.bitsToNames extra) ++ unknown)}\t{truth}\t{uHas}\t{cHas}"
  IO.FS.writeFile "META/s920-cache-defect-reach/verify/out/rerun-control-closures.tsv" ("\n".intercalate lines.toList ++ "\n")
  logInfo m!"uncached ⊋ cached on {nMissing} of {roots.size} roots; cached ⊄ uncached on {nExtra}; truth-has-ArisesCtl but uncached lacks it: {nTruthBad}; graph-BFS ≠ SCC: {nBfsBad}; name-BFS ≠ SCC: {nameBfsBad}"
  logInfo m!"missing-in-cached: {missingNames}"
  -- the real guards, re-run on every downstream theorem: by construction each one SHOULD fail
  let mut guardRows : Array String := #["theorem\tassert_pure_kernel\tassert_not_axiom_uses_ArisesCtl\tuncached_has_ArisesCtl"]
  let mut fooled : Nat := 0
  let mut correct : Nat := 0
  for n in roots do
    unless (toString n).startsWith "down" do continue
    let saved := (← get).messages
    modify fun st => { st with messages := {} }
    elabCommand (← `(command| assert_pure_kernel $(mkIdent n)))
    let pkFailed := (← get).messages.hasErrors
    modify fun st => { st with messages := {} }
    elabCommand (← `(command| assert_not_axiom $(mkIdent n) uses ArisesCtl))
    let naFailed := (← get).messages.hasErrors
    modify fun st => { st with messages := saved }
    let uHas := ((g.closure n).getD 0).testBit arIdx
    if uHas && (!pkFailed || !naFailed) then fooled := fooled + 1 else correct := correct + 1
    guardRows := guardRows.push s!"{n}\t{if pkFailed then "FAIL" else "PASS"}\t{if naFailed then "FAIL" else "PASS"}\t{uHas}"
  IO.FS.writeFile "META/s920-cache-defect-reach/verify/out/rerun-control-guards.tsv" ("\n".intercalate guardRows.toList ++ "\n")
  logInfo m!"downstream theorems whose real guard PASSED although the uncached closure carries ArisesCtl: {fooled}; guards that correctly failed: {correct}"
