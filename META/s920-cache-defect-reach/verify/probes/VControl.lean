import Lean
import PhysProof.Util.AssertPureKernel
import PhysProof.Util.AssertNotAxiom
import Mathlib.Util.AssertNoSorry
import VerifyScratch.C

set_option autoImplicit false
set_option maxHeartbeats 0

/-! s920 VERIFY control probe: own scratch modules VerifyScratch.B / .C (tools/gen_vcontrol.py),
own instrument (tools/V.inc.lean). -/
/-! ## s920 VERIFY instrument (independent of tools/Uncached.inc.lean)

Written from the toolchain source `Lean/Util/CollectAxioms.lean` (v4.30.0-rc1), not from the
measured instrument. Algorithm is deliberately different from the measured one (iterative
Tarjan + per-SCC memo): here every axiom `a` gets its own REVERSE breadth-first search over the
reversed edge relation of the whole kernel environment, and `truth(x) ∋ a` iff `x` was reached.
There is no memo of any kind, no SCC computation, and no call into `collectAxioms` /
`exportedAxiomsExt`; `collectAxioms` is called only by the probes, to read the CACHED value
under audit.

The node set is `kenv.constants` (kernel env of the probe, imported at `.private` level since
the probe is a non-module file, so all bodies are present). -/

open Lean Elab Command

namespace V920

/-- Successor names of a kernel constant under the exact edge set of
`Lean.CollectAxioms.collect`. -/
def faithful (ci : ConstantInfo) : Array Name :=
  match ci with
  | .axiomInfo v  => v.type.getUsedConstants
  | .defnInfo v   => v.type.getUsedConstants ++ v.value.getUsedConstants
  | .thmInfo v    => v.type.getUsedConstants ++ v.value.getUsedConstants
  | .opaqueInfo v => v.type.getUsedConstants ++ v.value.getUsedConstants
  | .quotInfo _   => #[]
  | .ctorInfo v   => v.type.getUsedConstants
  | .recInfo v    => v.type.getUsedConstants
  | .inductInfo v => v.type.getUsedConstants ++ v.ctors.toArray

/-- Edges the kernel relates but `collect` does not follow (used only to test whether they
could ever add an axiom): ctor -> its inductive; inductive -> mutual siblings and recursors;
recursor -> constants in its reduction rules. Projection struct names are added separately. -/
def extraEdges (kenv : Kernel.Environment) (ci : ConstantInfo) : Array Name :=
  match ci with
  | .ctorInfo v => #[v.induct]
  | .inductInfo v => Id.run do
      let mut out := v.all.toArray
      let r0 : Name := .str v.name "rec"
      if (kenv.find? r0).isSome then out := out.push r0
      for i in [1:v.numNested + 2] do
        let ri : Name := .str v.name s!"rec_{i}"
        if (kenv.find? ri).isSome then out := out.push ri
      return out
  | .recInfo v => v.rules.foldl (fun acc r => acc ++ r.rhs.getUsedConstants) #[]
  | _ => #[]

/-- Compressed sparse rows. -/
structure CSR where
  n   : Nat
  off : Array Nat
  tgt : Array Nat

structure Base where
  names : Array Name
  infos : Array ConstantInfo
  ids   : Std.HashMap Name Nat

def mkBase (kenv : Kernel.Environment) : Base := Id.run do
  let (names, infos) := kenv.constants.fold
    (fun (acc : Array Name × Array ConstantInfo) n ci => (acc.1.push n, acc.2.push ci)) (#[], #[])
  let mut ids : Std.HashMap Name Nat := Std.HashMap.emptyWithCapacity (names.size * 2)
  for i in [0:names.size] do
    ids := ids.insert names[i]! i
  return { names, infos, ids }

/-- Forward CSR from a successor-name function; returns also the number of successor names
that are not kernel constants (they carry no edge in `collect` either: `none => pure ()`). -/
def mkFwd (b : Base) (succ : ConstantInfo → Array Name) : CSR × Nat := Id.run do
  let mut off : Array Nat := Array.mkEmpty (b.infos.size + 1)
  let mut tgt : Array Nat := #[]
  let mut dangling := 0
  off := off.push 0
  for ci in b.infos do
    for m in succ ci do
      match b.ids[m]? with
      | some j => tgt := tgt.push j
      | none => dangling := dangling + 1
    off := off.push tgt.size
  return ({ n := b.infos.size, off, tgt }, dangling)

def CSR.rev (g : CSR) : CSR := Id.run do
  let mut deg : Array Nat := Array.replicate g.n 0
  for j in g.tgt do
    deg := deg.modify j (· + 1)
  let mut roff : Array Nat := Array.mkEmpty (g.n + 1)
  let mut acc := 0
  roff := roff.push 0
  for i in [0:g.n] do
    acc := acc + deg[i]!
    roff := roff.push acc
  let mut cur : Array Nat := Array.mkEmpty g.n
  for i in [0:g.n] do
    cur := cur.push roff[i]!
  let mut rtgt : Array Nat := Array.replicate g.tgt.size 0
  for u in [0:g.n] do
    for e in [g.off[u]!:g.off[u+1]!] do
      let v := g.tgt[e]!
      let p := cur[v]!
      rtgt := rtgt.set! p u
      cur := cur.set! v (p + 1)
  return { n := g.n, off := roff, tgt := rtgt }

/-- Union of two CSRs over the same node set. -/
def CSR.union (g h : CSR) : CSR := Id.run do
  let mut off : Array Nat := Array.mkEmpty (g.n + 1)
  let mut tgt : Array Nat := Array.mkEmpty (g.tgt.size + h.tgt.size)
  off := off.push 0
  for u in [0:g.n] do
    for e in [g.off[u]!:g.off[u+1]!] do tgt := tgt.push g.tgt[e]!
    for e in [h.off[u]!:h.off[u+1]!] do tgt := tgt.push h.tgt[e]!
    off := off.push tgt.size
  return { n := g.n, off, tgt }

/-- One reverse BFS per source node (an axiom); bit `k` of `truth[x]` is set iff `x` reaches
`srcs[k]`. `stamp` avoids re-initialising a visited array per source. Returns the truth array
and, per source, the number of nodes reached. -/
def revTruth (r : CSR) (srcs : Array Nat) (bitOf : Nat → Nat) : Array Nat × Array Nat := Id.run do
  let mut stamp : Array Nat := Array.replicate r.n 0
  let mut truth : Array Nat := Array.replicate r.n 0
  let mut sizes : Array Nat := #[]
  for k in [0:srcs.size] do
    let a := srcs[k]!
    let s := k + 1
    let bit := 1 <<< (bitOf k)
    let mut q : Array Nat := #[a]
    stamp := stamp.set! a s
    let mut h := 0
    while h < q.size do
      let v := q[h]!
      h := h + 1
      truth := truth.set! v (truth[v]! ||| bit)
      for e in [r.off[v]!:r.off[v+1]!] do
        let u := r.tgt[e]!
        if stamp[u]! != s then
          stamp := stamp.set! u s
          q := q.push u
    sizes := sizes.push q.size
  return (truth, sizes)

/-- Reverse BFS from one source over the reversed edges, skipping edges for which `keep u v`
is false (edge `u -> v`, traversed from `v` back to `u`). Returns the visited set as a list. -/
def revReachFiltered (r : CSR) (src : Nat) (keep : Nat → Nat → Bool) : Array Nat := Id.run do
  let mut seen : Std.HashSet Nat := ({} : Std.HashSet Nat).insert src
  let mut q : Array Nat := #[src]
  let mut h := 0
  while h < q.size do
    let v := q[h]!
    h := h + 1
    for e in [r.off[v]!:r.off[v+1]!] do
      let u := r.tgt[e]!
      if keep u v && !seen.contains u then
        seen := seen.insert u
        q := q.push u
  return q

def kindStr (ci : ConstantInfo) : String :=
  match ci with
  | .axiomInfo _ => "axiom" | .defnInfo _ => "def" | .thmInfo _ => "thm"
  | .opaqueInfo _ => "opaque" | .quotInfo _ => "quot" | .ctorInfo _ => "ctor"
  | .recInfo _ => "rec" | .inductInfo _ => "induct"

def modOf (env : Environment) (n : Name) : Name :=
  match env.getModuleIdxFor? n with
  | some i => env.header.moduleNames[i.toNat]!
  | none => env.mainModule

def topOf (m : Name) : String :=
  match m.components.head? with
  | some c => toString c
  | none => "?"

def k3 : Array Name := #[``propext, ``Classical.choice, ``Quot.sound]

def csv (xs : Array Name) : String := ",".intercalate (xs.toList.map toString)

def sortN (xs : Array Name) : Array Name := xs.qsort Name.lt

/-- Axiom nodes, ordered kernel-3 first, then sorryAx, then the rest (by name). -/
def axiomOrder (b : Base) : Array Nat := Id.run do
  let mut first : Array Nat := #[]
  for n in k3.push ``sorryAx do
    if let some i := b.ids[n]? then first := first.push i
  let mut rest : Array (Name × Nat) := #[]
  for i in [0:b.infos.size] do
    if let .axiomInfo _ := b.infos[i]! then
      unless first.contains i do rest := rest.push (b.names[i]!, i)
  rest := rest.qsort (fun a c => Name.lt a.1 c.1)
  return first ++ rest.map (·.2)

def bitsNames (b : Base) (axs : Array Nat) (bits : Nat) : Array Name := Id.run do
  let mut out := #[]
  for k in [0:axs.size] do
    if bits.testBit k then out := out.push b.names[axs[k]!]!
  return out

end V920

namespace V920
def v1Out : String := "META/s920-cache-defect-reach/verify/out/control"
def v2Out : String := "META/s920-cache-defect-reach/verify/out/control"
def vcOut : String := "META/s920-cache-defect-reach/verify/out/control"
def namedControls : Array Name := #[`VS00, `VS00.mk, `cS00, `VQ00, `VQ00.mk, `cQ00, `VN00, `VN00.mk]
def projScope (m : Name) : Bool := m.getRoot == `VerifyScratch
end V920

/-! ## V1: independent full census (reverse BFS per axiom) vs the cached `collectAxioms`. -/

open V920 in
#eval show CommandElabM Unit from do
  let env ← getEnv
  let kenv := env.checked.get
  IO.FS.createDirAll v1Out
  let rep := v1Out ++ "/v1-report.txt"
  IO.FS.writeFile rep ""
  let t0 ← IO.monoMsNow
  let say (msg : String) : CommandElabM Unit := do
    let t ← IO.monoMsNow
    let h ← IO.FS.Handle.mk rep .append
    h.putStrLn s!"[{t - t0} ms] {msg}"
    h.flush
  let b := mkBase kenv
  let envCount := env.constants.fold (fun (c : Nat) _ _ => c + 1) 0
  let mut notInKernel := 0
  for (n, _) in env.constants.map₁.toList do
    unless b.ids.contains n do notInKernel := notInKernel + 1
  notInKernel := env.constants.map₂.foldl (fun c n _ => if b.ids.contains n then c else c + 1) notInKernel
  say s!"kernel constants {b.names.size}; elab-env constants {envCount}; elab-env names absent from kernel env {notInKernel}"
  let (fwd, dangling) := mkFwd b faithful
  say s!"forward CSR: {fwd.tgt.size} edges; successor names absent from kernel env {dangling}"
  let rv := fwd.rev
  say s!"reverse CSR: {rv.tgt.size} edges"
  let axs := axiomOrder b
  let (truth, sizes) := revTruth rv axs id
  let mut big : Array String := #[]
  for k in [0:axs.size] do
    if sizes[k]! ≥ 1000 then big := big.push s!"{b.names[axs[k]!]!}:{sizes[k]!}"
  say s!"reverse BFS done: {axs.size} axioms; reach sizes ≥ 1000: {big}"
  let mut axIdx : Std.HashMap Name Nat := {}
  for k in [0:axs.size] do
    axIdx := axIdx.insert b.names[axs[k]!]! k
  -- bits 0,1,2 = kernel three, bit 3 = sorryAx (axiomOrder); checked here
  unless axIdx[``propext]? == some 0 && axIdx[``Classical.choice]? == some 1 &&
      axIdx[``Quot.sound]? == some 2 && axIdx[``sorryAx]? == some 3 do
    throwError "unexpected axiom order"
  let mut cachedBits : Array Nat := Array.replicate b.names.size 0
  let mut rows : Array String := #["name\tkind\tmodule\tclass\tmissing_in_cached\textra_in_cached\tcached\ttruth"]
  let mut discIdx : Array Nat := #[]
  let mut nMiss := 0
  let mut nExtra := 0
  let mut nK3 := 0
  let mut nSorry := 0
  let mut nProject := 0
  let mut perTop : Std.HashMap String (Nat × Nat × Nat) := {}
  for i in [0:b.names.size] do
    let n := b.names[i]!
    let cached ← collectAxioms n
    let mut cb := 0
    let mut unknown : Array Name := #[]
    for a in cached do
      match axIdx[a]? with
      | some k => cb := cb ||| (1 <<< k)
      | none => unknown := unknown.push a
    cachedBits := cachedBits.set! i cb
    let t := truth[i]!
    let miss := t &&& (t ^^^ cb)
    let extra := cb &&& (cb ^^^ t)
    let top := topOf (modOf env n)
    let (c0, c1, c2) := perTop.getD top (0, 0, 0)
    let c1 := if miss != 0 then c1 + 1 else c1
    let c2 := if (miss >>> 3) != 0 then c2 + 1 else c2
    perTop := perTop.insert top (c0 + 1, c1, c2)
    if miss != 0 || extra != 0 || !unknown.isEmpty then
      let cls :=
        if miss == 0 then "extra-only"
        else if (miss >>> 3) == 0 then "kernel3"
        else if (miss >>> 4) == 0 then "sorry"
        else "project"
      if miss != 0 then
        nMiss := nMiss + 1
        discIdx := discIdx.push i
      if extra != 0 || !unknown.isEmpty then nExtra := nExtra + 1
      if cls == "kernel3" then nK3 := nK3 + 1
      if cls == "sorry" then nSorry := nSorry + 1
      if cls == "project" then nProject := nProject + 1
      rows := rows.push s!"{n}\t{kindStr b.infos[i]!}\t{modOf env n}\t{cls}\t{csv (sortN (bitsNames b axs miss))}\t{csv (sortN ((bitsNames b axs extra) ++ unknown))}\t{csv (sortN cached)}\t{csv (sortN (bitsNames b axs t))}"
  IO.FS.writeFile (v1Out ++ "/v1-discrepancies.tsv") ("\n".intercalate rows.toList ++ "\n")
  say s!"census: {b.names.size} constants; truth ⊋ cached on {nMiss}; cached ⊄ truth on {nExtra}; class kernel3-only {nK3}; sorry {nSorry}; project {nProject}"
  let perList := (perTop.toList.toArray.qsort (fun a c => a.1 < c.1)).map fun (p, (c0, c1, c2)) => s!"{p}:{c0}/{c1}/{c2}"
  say s!"per top-level prefix [constants/any loss/non-kernel3 loss]: {perList}"
  -- witness chain for every discrepancy: nearest forward-reachable node whose CACHED set has
  -- the missing axiom (cached ⊆ truth always, so this is a constructive lower bound).
  let mut wrows : Array String := #["name\tmissing_axiom\tdepth\tpath"]
  let mut noWitness := 0
  let mut depthHist : Std.HashMap Nat Nat := {}
  for i in discIdx do
    let miss := truth[i]! &&& (truth[i]! ^^^ cachedBits[i]!)
    for k in [0:axs.size] do
      unless miss.testBit k do continue
      let mut par : Std.HashMap Nat Nat := ({} : Std.HashMap Nat Nat).insert i i
      let mut q : Array Nat := #[i]
      let mut h := 0
      let mut found : Option Nat := none
      while h < q.size && found.isNone && q.size < 300000 do
        let v := q[h]!
        h := h + 1
        for e in [fwd.off[v]!:fwd.off[v+1]!] do
          let w := fwd.tgt[e]!
          if !par.contains w then
            par := par.insert w v
            if cachedBits[w]!.testBit k then
              found := some w
              break
            q := q.push w
      match found with
      | none =>
        noWitness := noWitness + 1
        wrows := wrows.push s!"{b.names[i]!}\t{b.names[axs[k]!]!}\t-\tNO WITNESS"
      | some w =>
        let mut path : Array Name := #[]
        let mut cur := w
        let mut d := 0
        while cur != i do
          path := path.push b.names[cur]!
          cur := par[cur]!
          d := d + 1
        path := path.push b.names[i]!
        depthHist := depthHist.insert d (depthHist.getD d 0 + 1)
        wrows := wrows.push s!"{b.names[i]!}\t{b.names[axs[k]!]!}\t{d}\t{" -> ".intercalate (path.reverse.toList.map toString)}"
  IO.FS.writeFile (v1Out ++ "/v1-witnesses.tsv") ("\n".intercalate wrows.toList ++ "\n")
  say s!"witness chains: {wrows.size - 1} (discrepancy, axiom) pairs; without witness {noWitness}; depth histogram {depthHist.toList}"
  -- named controls
  let mut nrows : Array String := #["name\tin_kernel\tcached\ttruth"]
  for n in namedControls do
    match b.ids[n]? with
    | none => nrows := nrows.push s!"{n}\tfalse\t\t"
    | some i => nrows := nrows.push s!"{n}\ttrue\t{csv (sortN (bitsNames b axs cachedBits[i]!))}\t{csv (sortN (bitsNames b axs truth[i]!))}"
  IO.FS.writeFile (v1Out ++ "/v1-named.tsv") ("\n".intercalate nrows.toList ++ "\n")
  say "done"
  logInfo m!"V1 done; see {rep}"
/-! ## V2: hash-order exposure to non-kernel-3 axioms (sorryAx INCLUDED), computed with
Kosaraju (not Tarjan) on the sub-graph that reaches such an axiom, and a test of whether
edges `collect` does not follow (ctor -> inductive, inductive -> siblings/recursors,
recursor -> rule constants, projection struct names) could ever carry such an axiom.

Exposure, exactly: `x` is ROBUST for axiom `a` iff some path `x ->* a` uses only edges between
DIFFERENT strongly connected components. A robust `x` has `a` in every value `collect` can
memoise for it, under every visiting order (an edge into another SCC is never a back edge to
an in-progress constant, so it never meets the `#[]` sentinel). `exposed(a) = reach(a) \
robust(a)` is therefore a superset of everything a hash-order change can make lose `a`. -/

open V920 in
#eval show CommandElabM Unit from do
  let env ← getEnv
  let kenv := env.checked.get
  IO.FS.createDirAll v2Out
  let rep := v2Out ++ "/v2-report.txt"
  IO.FS.writeFile rep ""
  let t0 ← IO.monoMsNow
  let say (msg : String) : CommandElabM Unit := do
    let t ← IO.monoMsNow
    let h ← IO.FS.Handle.mk rep .append
    h.putStrLn s!"[{t - t0} ms] {msg}"
    h.flush
  let b := mkBase kenv
  let n := b.names.size
  let (fwd, _) := mkFwd b faithful
  let rv := fwd.rev
  let axs := axiomOrder b
  unless axs.size ≥ 4 && b.names[axs[3]!]! == ``sorryAx do throwError "sorryAx not at index 3"
  let nonK := axs.extract 3 axs.size
  let (tNK, sizesNK) := revTruth rv nonK id
  let mut inR : Array Bool := Array.replicate n false
  let mut rList : Array Nat := #[]
  for i in [0:n] do
    if tNK[i]! != 0 then
      inR := inR.set! i true
      rList := rList.push i
  say s!"graph {n} nodes, {fwd.tgt.size} edges; non-kernel-3 axioms {nonK.size} (sorryAx reach {sizesNK[0]!}); R = constants reaching one: {rList.size}"
  -- Kosaraju pass 1: post-order of an iterative DFS on G[R]
  let mut visited : Array Bool := Array.replicate n false
  let mut post : Array Nat := #[]
  for s in rList do
    if visited[s]! then continue
    visited := visited.set! s true
    let mut st : Array (Nat × Nat) := #[(s, fwd.off[s]!)]
    while !st.isEmpty do
      let (v, e) := st.back!
      if e < fwd.off[v+1]! then
        st := st.set! (st.size - 1) (v, e + 1)
        let w := fwd.tgt[e]!
        if inR[w]! && !visited[w]! then
          visited := visited.set! w true
          st := st.push (w, fwd.off[w]!)
      else
        st := st.pop
        post := post.push v
  -- pass 2: components on the transpose, in decreasing finish order
  let mut comp : Array Nat := Array.replicate n 0
  let mut csize : Array Nat := #[0]
  let mut cid := 0
  for j in [0:post.size] do
    let v := post[post.size - 1 - j]!
    if comp[v]! != 0 then continue
    cid := cid + 1
    comp := comp.set! v cid
    let mut q : Array Nat := #[v]
    let mut h := 0
    while h < q.size do
      let x := q[h]!
      h := h + 1
      for e in [rv.off[x]!:rv.off[x+1]!] do
        let u := rv.tgt[e]!
        if inR[u]! && comp[u]! == 0 then
          comp := comp.set! u cid
          q := q.push u
    csize := csize.push q.size
  let nontriv := (csize.filter (· ≥ 2)).size
  say s!"Kosaraju on R: {cid} SCCs, {nontriv} of size >= 2, max {csize.foldl max 0}"
  -- robust reach and exposure, per axiom
  let mut rows : Array String := #["axiom\texposed\tkind\tmodule\tscc_size\tcached_has_axiom_now"]
  let mut summary : Array String := #["axiom\treach\trobust\texposed\texposed_scc_members\texposed_cached_missing_now"]
  let mut totalExposed := 0
  let mut exposedMembers : Array String := #[]
  for k in [0:nonK.size] do
    let a := nonK[k]!
    let robust := revReachFiltered rv a (fun u v => comp[u]! != comp[v]!)
    let mut rob : Std.HashSet Nat := {}
    for x in robust do rob := rob.insert x
    let mut reach := 0
    let mut nExp := 0
    let mut nExpMem := 0
    let mut nMissNow := 0
    for x in rList do
      unless tNK[x]!.testBit k do continue
      reach := reach + 1
      if rob.contains x then continue
      nExp := nExp + 1
      let cached ← collectAxioms b.names[x]!
      let has := cached.contains b.names[a]!
      unless has do nMissNow := nMissNow + 1
      let sz := csize[comp[x]!]!
      if sz ≥ 2 then
        nExpMem := nExpMem + 1
        exposedMembers := exposedMembers.push s!"{b.names[x]!} [{b.names[a]!}]"
      rows := rows.push s!"{b.names[a]!}\t{b.names[x]!}\t{kindStr b.infos[x]!}\t{modOf env b.names[x]!}\t{sz}\t{has}"
    totalExposed := totalExposed + nExp
    if nExp != 0 || reach != robust.size then
      summary := summary.push s!"{b.names[a]!}\t{reach}\t{robust.size}\t{nExp}\t{nExpMem}\t{nMissNow}"
  IO.FS.writeFile (v2Out ++ "/v2-exposure.tsv") ("\n".intercalate rows.toList ++ "\n")
  IO.FS.writeFile (v2Out ++ "/v2-exposure-summary.tsv") ("\n".intercalate summary.toList ++ "\n")
  say s!"exposure: {totalExposed} (axiom, constant) pairs exposed over {summary.size - 1} axioms; exposed nontrivial-SCC members: {exposedMembers}"
  -- edges collect does not follow
  let mut projOf : Std.HashMap Nat (Array Name) := {}
  let mut nProj := 0
  for i in [0:n] do
    unless projScope (modOf env b.names[i]!) do continue
    let ci := b.infos[i]!
    let ref ← IO.mkRef ({} : NameSet)
    let scan (e : Expr) : IO Unit :=
      e.forEachWhere Expr.isProj fun p => match p with
        | .proj s _ _ => ref.modify (·.insert s)
        | _ => pure ()
    scan ci.type
    match ci.value? (allowOpaque := true) with
    | some v => scan v
    | none => pure ()
    let s ← ref.get
    unless s.isEmpty do
      projOf := projOf.insert i s.toArray
      nProj := nProj + s.size
  let mut eoff : Array Nat := #[0]
  let mut etgt : Array Nat := #[]
  for i in [0:n] do
    for m in extraEdges kenv b.infos[i]! ++ projOf.getD i #[] do
      if let some j := b.ids[m]? then etgt := etgt.push j
    eoff := eoff.push etgt.size
  let ext : CSR := { n, off := eoff, tgt := etgt }
  say s!"extra edges: {etgt.size} (projection struct names {nProj} over {projOf.size} constants in scope)"
  let (tMax, _) := revTruth (fwd.union ext).rev nonK id
  let mut gained : Array String := #[]
  for i in [0:n] do
    if tMax[i]! != tNK[i]! then
      gained := gained.push s!"{b.names[i]!}: +{csv (bitsNames b nonK (tMax[i]! &&& (tMax[i]! ^^^ tNK[i]!)))}"
  IO.FS.writeFile (v2Out ++ "/v2-extra-edges-gain.txt") ("\n".intercalate gained.toList ++ "\n")
  say s!"constants whose non-kernel-3 closure grows under the extra edges: {gained.size} {gained.extract 0 20}"
  say "done"
  logInfo m!"V2 done; see {rep}"
/-! ## VC: control-specific checks against ground truth BY CONSTRUCTION (name prefixes), plus
the REAL guards on imported (module C) and local (this file) downstream theorems. -/

theorem dS00 (s : VS00) : s = s := rfl

open Lean Elab Command in
run_cmd do
  for fam in ["S", "Q", "I", "N", "K"] do
    let cnt := if fam == "S" then 60 else if fam == "Q" then 30 else 20
    for i in [0:cnt] do
      let s := if i < 10 then s!"0{i}" else s!"{i}"
      if fam == "S" && i == 0 then continue
      let ty := mkIdent (.mkSimple s!"V{fam}{s}")
      let nm := mkIdent (.mkSimple s!"d{fam}{s}")
      elabCommand (← `(command| theorem $nm (s : $ty) : s = s := rfl))

/-- Expected axiom by construction, from the name. -/
def vcExpected (n : Name) : Option Name :=
  let s := toString n
  let pre (p : String) := s.startsWith p
  if pre "VQ" || pre "trigQ" || pre "cQ" || pre "dQ" || s == "SorryP" then some ``sorryAx
  else if pre "VS" || pre "VN" || pre "VI" || pre "VK" || pre "instVK" || pre "cS" || pre "cN"
      || pre "cI" || pre "cK" || pre "dS" || pre "dN" || pre "dI" || pre "dK" || s == "vAx0"
      || s == "VAx" then some `VAx
  else none

open V920 in
#eval show CommandElabM Unit from do
  let env ← getEnv
  let kenv := env.checked.get
  let b := mkBase kenv
  let (fwd, _) := mkFwd b faithful
  let axs := axiomOrder b
  let (truth, _) := revTruth fwd.rev axs id
  let mut axIdx : Std.HashMap Name Nat := {}
  for k in [0:axs.size] do axIdx := axIdx.insert b.names[axs[k]!]! k
  let mut rows : Array String := #["name\tkind\tmodule\texpected\ttruth_has\tcached_has\tcached"]
  let mut nScope := 0
  let mut nTruthWrong := 0
  let mut lossByFam : Std.HashMap String Nat := {}
  let mut totByFam : Std.HashMap String Nat := {}
  for i in [0:b.names.size] do
    let n := b.names[i]!
    let m := modOf env n
    unless m == `VerifyScratch.B || m == `VerifyScratch.C || m == env.mainModule do continue
    let some ex := vcExpected n | continue
    nScope := nScope + 1
    let some k := axIdx[ex]? | throwError "axiom {ex} missing"
    let tHas := truth[i]!.testBit k
    unless tHas do nTruthWrong := nTruthWrong + 1
    let cached ← collectAxioms n
    let cHas := cached.contains ex
    -- family = leading letters up to the first digit, e.g. `VS`, `cQ`, `instVK`, `trigQ`
    let s := toString n
    let fam := (s.toList.takeWhile (fun c => !c.isDigit)).asString
    let isTop := !(s.contains '.')
    let famKey := if isTop then fam ++ "(type/thm)" else fam ++ ".*"
    totByFam := totByFam.insert famKey (totByFam.getD famKey 0 + 1)
    unless cHas do lossByFam := lossByFam.insert famKey (lossByFam.getD famKey 0 + 1)
    rows := rows.push s!"{n}\t{kindStr b.infos[i]!}\t{m}\t{ex}\t{tHas}\t{cHas}\t{csv (sortN cached)}"
  IO.FS.writeFile (vcOut ++ "/vc-closures.tsv") ("\n".intercalate rows.toList ++ "\n")
  let fams := (totByFam.toList.toArray.qsort (fun a c => a.1 < c.1)).map fun (f, t) =>
    s!"{f} {lossByFam.getD f 0}/{t}"
  logInfo m!"VC: {nScope} constants with a by-construction expected axiom; independent instrument misses it on {nTruthWrong}; cached LOSSES per family (lost/total): {fams}"
  -- the REAL guards
  let mut grows : Array String := #["theorem\tlevel\texpected\tassert_pure_kernel\tassert_not_axiom_VAx\tassert_no_sorry\tfooled"]
  let mut fooled : Std.HashMap String Nat := {}
  let mut total : Std.HashMap String Nat := {}
  for i in [0:b.names.size] do
    let n := b.names[i]!
    let s := toString n
    unless (s.startsWith "c" || s.startsWith "d") && !(s.contains '.') do continue
    let some ex := vcExpected n | continue
    let level := if modOf env n == env.mainModule then "local" else "imported(C)"
    let run1 (cmd : CommandElabM Syntax) : CommandElabM Bool := do
      let saved := (← get).messages
      modify fun st => { st with messages := {} }
      elabCommand (← cmd)
      let failed := (← get).messages.hasErrors
      modify fun st => { st with messages := saved }
      return failed
    let pk ← run1 `(command| assert_pure_kernel $(mkIdent n))
    let na ← run1 `(command| assert_not_axiom $(mkIdent n) uses VAx)
    let ns ← run1 `(command| assert_no_sorry $(mkIdent n))
    -- what each guard SHOULD do given the by-construction axiom
    let shouldNa := ex == `VAx
    let shouldNs := ex == ``sorryAx
    let isFooled := !pk || (shouldNa && !na) || (shouldNs && !ns)
    let key := s!"{level}:{(s.toList.takeWhile (fun c => !c.isDigit)).asString}"
    total := total.insert key (total.getD key 0 + 1)
    if isFooled then fooled := fooled.insert key (fooled.getD key 0 + 1)
    let f (b : Bool) := if b then "FAIL" else "PASS"
    grows := grows.push s!"{n}\t{level}\t{ex}\t{f pk}\t{f na}\t{f ns}\t{isFooled}"
  IO.FS.writeFile (vcOut ++ "/vc-guards.tsv") ("\n".intercalate grows.toList ++ "\n")
  let gs := (total.toList.toArray.qsort (fun a c => a.1 < c.1)).map fun (k, t) =>
    s!"{k} {fooled.getD k 0}/{t}"
  logInfo m!"VC guards fooled (a guard PASSED that must FAIL by construction), per level:family: {gs}"
