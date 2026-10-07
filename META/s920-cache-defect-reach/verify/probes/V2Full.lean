import PhysProof

set_option autoImplicit false
set_option maxHeartbeats 0

/-! s920 VERIFY full-environment probe (own instrument tools/V.inc.lean). -/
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
def v1Out : String := "META/s920-cache-defect-reach/verify/out/full"
def v2Out : String := "META/s920-cache-defect-reach/verify/out/full"
def namedControls : Array Name := #[`PhysProof.it_from_bit, `PhysProof.Awareness.physproof_isAware,
  `PhysProof.TightBindingHamiltonian, `PhysProof.TightBindingHamiltonian.mk,
  `PhysProof.Pregeometry.Spinfoam, `PhysProof.Pregeometry.Spinfoam.mk,
  `PhysProof.LCQFT.LorentzianGlobHypSpacetime, `PhysProof.LCQFT.LorentzianGlobHypSpacetime.mk,
  `PhysProof.TestablePrediction, `PhysProof.TestablePrediction.mk,
  `PhysProof.Axioms.OrthogonalizingEvolution, `PhysProof.Axioms.OrthogonalizingEvolution.mk,
  `PhysProof.Axioms.margolus_levitin_action_lower_bound_axiom,
  `PhysProof.ml_axiom_predicts_action_datum_in_Ici,
  `PhysProof.LCQFT.LocCovQFTTheory, `PhysProof.LCQFT.LocCovQFTTheory.mk,
  `PhysProof.LCQFT.LocCovQFT, `PhysProof.LCQFT.LocCovQFT.mk]
def projScope (m : Name) : Bool := m.getRoot == `PhysProof
end V920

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
