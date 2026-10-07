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
