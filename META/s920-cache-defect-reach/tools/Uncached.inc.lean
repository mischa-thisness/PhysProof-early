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
  let mut counter := 0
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
  let mut b := 0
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
  let mut h := 0
  let mut val := 0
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
  let mut h := 0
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
