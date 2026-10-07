import Lean
import CacheDefectScratch.A

set_option autoImplicit false
set_option maxHeartbeats 0

/-! s920 cache-defect reach, probe Full3 (instrument: tools/Uncached.inc.lean). -/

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

namespace S920Full
open S920Uncached

def topPrefix (m : Name) : String :=
  match m.components.head? with
  | some c => toString c
  | none => "?"

def isK3 (a : Name) : Bool := kernel3.contains a

def classify (miss : Array Name) : String :=
  if miss.isEmpty then "none"
  else if miss.all isK3 then "kernel3"
  else if miss.all (fun a => isK3 a || a == ``sorryAx) then "sorry"
  else "project"

/-- `PhysProof.Util.AssertNotAxiom.axiomNameMatches`, verbatim. -/
def axiomNameMatches (pat : String) (a : Name) : Bool :=
  a.toString == pat || a.toString.endsWith ("." ++ pat)

/-- The guard's verdict on a closure: `true` = the guard FAILS (throws). -/
def guardFails (kind : String) (axs : Array Name) (argName : Option Name) (pat : String) : Bool :=
  match kind with
  | "assert_pure_kernel" => axs.any (fun a => !isK3 a)
  | "assert_no_sorry" => axs.contains ``sorryAx
  | "assert_not_axiom" => match argName with
    | some a => axs.contains a
    | none => false
  | "assert_not_axiom_matching" => axs.any (axiomNameMatches pat)
  | "assert_uses_axiom_matching" => !(axs.any (axiomNameMatches pat))
  | _ => false

/-- What `collectAxioms c` returned AT THE GUARD SITE when the guard sits in module `siteMod`:
constants of `siteMod` are walked (they were local there, so `collect` walked them, root
correct), every other constant contributes its `collectAxioms` value in this environment
(its exported entry, exactly what the site saw). -/
def siteView (siteMod : Name) (c : Name) : CommandElabM (Array Name) := do
  let env ← getEnv
  let kenv := env.checked.get
  let mut seen : NameSet := ({} : NameSet).insert c
  let mut q : Array Name := #[c]
  let mut h : Nat := 0
  let mut axs : NameSet := {}
  while h < q.size do
    let v := q[h]!
    h := h + 1
    if moduleOf env v != siteMod then
      for a in (← collectAxioms v) do axs := axs.insert a
      continue
    let (ns, isAx) := edgesOf kenv false v
    if isAx then axs := axs.insert v
    for w in ns do
      if !seen.contains w then
        seen := seen.insert w
        q := q.push w
  return axs.toArray.qsort Name.lt

def resolveIdent (env : Environment) (siteMod ns : Name) (opens : List Name) (id : Name) :
    Option Name := Id.run do
  let mut nsPre : Array Name := #[]
  let mut p := ns
  while !p.isAnonymous do
    nsPre := nsPre.push p
    p := p.getPrefix
  let mut cands : Array Name := nsPre.map (· ++ id)
  for o in opens do
    for q in nsPre do cands := cands.push (q ++ o ++ id)
    cands := cands.push (o ++ id)
  -- `open A B` where `B` resolves relative to the already-open `A`
  for o1 in opens do
    for o2 in opens do
      cands := cands.push (o1 ++ o2 ++ id)
  cands := cands.push id
  for c in cands do
    if env.contains c then return some c
    let pc := Name.mkNum (`_private ++ siteMod) 0 ++ c
    if env.contains pc then return some pc
  return none

def sortNames (xs : Array Name) : Array Name := xs.qsort Name.lt

def outDir : String := "META/s920-cache-defect-reach/full-dry"

def retiredShort : List String :=
  ["instT2SpaceG₂", "instT2SpaceE₈", "relu_discriminatory_axiom",
   "multivariate_continuous_to_shallow_relu_uat_axiom", "hermitian_eigenvalues₀_continuous",
   "strongSubadditivity_axiom", "gaugeElement_inv_continuous_axiom",
   "continuous_gaugeElement_inv_smul", "bosonGramPerm_cons_laplace", "fermionDualMapExt",
   "fermionDualMapExt_ιMulti", "fermionDualMapExt_add", "fermionDualMapExt_smul",
   "transferMatrix_contraction_axiom", "transferMatrix_contraction",
   "berry_keating_operator_existence_axiom", "berryKeatingConjecture_unconditional",
   "nelson_analytic_vector_ess_self_adjoint_axiom", "stones_theorem_bijection_nontrivial_axiom",
   "mathlib_debt_spectralMeasure_vanishes_off_spectrum", "permSum_cons_laplace"]

def lastComponent (n : Name) : String :=
  match n with
  | .str _ s => s
  | _ => ""

end S920Full

open S920Uncached S920Full in
#eval show CommandElabM Unit from do
  let env ← getEnv
  let kenv := env.checked.get
  IO.FS.createDirAll outDir
  let repPath := outDir ++ "/full3-report.txt"
  IO.FS.writeFile repPath ""
  let rep (line : String) : CommandElabM Unit := do
    let h ← IO.FS.Handle.mk repPath .append
    h.putStrLn line
    h.flush
  let mut roots : Array Name := env.constants.map₁.fold (fun acc n _ => acc.push n) #[]
  roots := env.constants.map₂.foldl (fun acc n _ => acc.push n) roots
  let g := run kenv false roots
  if g.names.size == 7 then IO.eprintln "unreachable guard"
  -- ===== A. extended edges (inductive -> recursors/mutual, ctor -> inductive), PhysProof roots
  let physRoots := roots.filter fun n => topPrefix (moduleOf env n) == "PhysProof"
  let g2 := run kenv true physRoots
  if g2.names.size == 7 then IO.eprintln "unreachable guard"
  let mut nExt : Nat := 0
  let mut extRows : Array String := #[]
  for n in physRoots do
    let some a := g.closure n | continue
    let some b := g2.closure n | continue
    let an := sortNames (g.bitsToNames a)
    let bn := sortNames (g2.bitsToNames b)
    if an != bn then
      nExt := nExt + 1
      extRows := extRows.push s!"{n}\t{nameList an}\t{nameList bn}"
  IO.FS.writeFile (outDir ++ "/extended-vs-faithful.tsv") ("\n".intercalate extRows.toList ++ "\n")
  rep s!"extended edges: {physRoots.size} PhysProof roots (extended graph {g2.names.size} nodes), closures differ from faithful edges on {nExt}"
  logInfo m!"extended edges: {physRoots.size} PhysProof roots (extended graph {g2.names.size} nodes), closures differ from faithful edges on {nExt}"
  -- ===== C. SCC shape census
  let mut shapes : Std.HashMap String Nat := {}
  let mut members : Array (Array Nat) := Array.replicate g.compVal.size #[]
  for i in [0:g.names.size] do
    let c := g.comp[i]!
    if g.compSize[c]! ≥ 2 then members := members.modify c (·.push i)
  for ms in members do
    if ms.size < 2 then continue
    let kinds := (ms.map fun i => kindOf kenv g.names[i]!).qsort (· < ·)
    let nInd := (kinds.filter (· == "induct")).size
    let other := kinds.filter fun k => k != "induct" && k != "ctor"
    let key := if other.isEmpty then (if nInd == 1 then "inductive+ctors" else "mutual/nested inductives+ctors") else s!"other:{other.toList}"
    shapes := shapes.insert key (shapes.getD key 0 + 1)
  rep s!"nontrivial SCC shapes over the whole environment: {shapes.toList}"
  logInfo m!"nontrivial SCC shapes over the whole environment: {shapes.toList}"
  -- ===== B. memo-free graph BFS against the SCC result
  let disc ← IO.FS.readFile (outDir ++ "/census-discrepancies.tsv")
  let discStrs : Std.HashSet String := ((disc.splitOn "\n").drop 1).foldl (init := {}) fun acc l =>
    match l.splitOn "\t" with
    | n :: _ => if n == "" then acc else acc.insert n
    | [] => acc
  -- names are matched by their printed form (private names do not round-trip through toName)
  let discNames : Array Name := g.names.filter fun n => discStrs.contains (toString n)
  rep s!"discrepancy rows in census file: {discStrs.size}; matched in graph: {discNames.size}"
  let mut sample : Array Name := #[]
  let mut k : Nat := 0
  for n in roots do
    k := k + 1
    if k % 7919 == 0 then sample := sample.push n
  let physSample := physRoots.filter fun n => (hash n) % 97 == 0
  sample := sample ++ physSample
  let mut nB : Nat := 0
  let mut nBBad : Nat := 0
  for n in sample do
    let some i := g.ids[n]? | continue
    nB := nB + 1
    if g.bfs i != g.compVal[g.comp[i]!]! then nBBad := nBBad + 1
  rep s!"graph-BFS validation: {nB} roots ({sample.size - physSample.size} every-7919th of all, {physSample.size} hashed PhysProof sample), {nBBad} disagree with SCC"
  logInfo m!"graph-BFS validation: {nB} roots ({sample.size - physSample.size} every-7919th of all, {physSample.size} hashed PhysProof sample), {nBBad} disagree with SCC"
  -- every discrepancy root (they are the ones that matter): graph BFS, and name-level BFS for
  -- the PhysProof ones
  let mut nD : Nat := 0
  let mut nDBad : Nat := 0
  let mut j : Nat := 0
  let mut physDisc : Array Name := #[]
  for n in discNames do
    j := j + 1
    let isPhys := topPrefix (moduleOf env n) == "PhysProof"
    if isPhys then physDisc := physDisc.push n
    if !isPhys && j % 10 != 0 then continue
    let some i := g.ids[n]? | continue
    nD := nD + 1
    if g.bfs i != g.compVal[g.comp[i]!]! then nDBad := nDBad + 1
  rep s!"discrepancy roots: {nD} graph-BFS checked (all {physDisc.size} PhysProof + every 10th other), {nDBad} disagree"
  logInfo m!"discrepancy roots: {nD} graph-BFS checked (all {physDisc.size} PhysProof + every 10th other), {nDBad} disagree"
  let nameSample : Array Name := #[`PhysProof.it_from_bit] ++ physDisc.extract 0 5
  let mut nN : Nat := 0
  let mut nNBad : Nat := 0
  for n in nameSample do
    let some i := g.ids[n]? | continue
    let nb := bfsByName kenv n
    let (bits, unk) := g.toBits nb.toArray
    nN := nN + 1
    let ok := bits == g.compVal[g.comp[i]!]! && unk.isEmpty
    if !ok then nNBad := nNBad + 1
    rep s!"name-BFS {n}: {nb.size} axioms, agrees with SCC: {ok}"
  logInfo m!"name-BFS validation on named anchors: {nN} roots, {nNBad} disagree"
