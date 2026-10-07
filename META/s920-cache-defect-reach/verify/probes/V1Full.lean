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
