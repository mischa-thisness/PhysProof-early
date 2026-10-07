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
