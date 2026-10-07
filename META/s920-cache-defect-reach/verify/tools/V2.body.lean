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
