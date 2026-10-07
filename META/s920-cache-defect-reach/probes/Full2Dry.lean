import Lean
import CacheDefectScratch.A

set_option autoImplicit false
set_option maxHeartbeats 0

/-! s920 cache-defect reach, probe Full2 (instrument: tools/Uncached.inc.lean). -/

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
  let t0 ← IO.monoMsNow
  IO.FS.createDirAll outDir
  let repPath := outDir ++ "/full2-report.txt"
  IO.FS.writeFile repPath ""
  let stamp (msg : String) : CommandElabM Unit := do
    let t ← IO.monoMsNow
    let h ← IO.FS.Handle.mk repPath .append
    h.putStrLn s!"[{t - t0} ms] {msg}"
    h.flush
  -- ===== 1. graph over EVERY constant of the environment =====
  let mut roots : Array Name := env.constants.map₁.fold (fun acc n _ => acc.push n) #[]
  roots := env.constants.map₂.foldl (fun acc n _ => acc.push n) roots
  stamp s!"roots (all constants): {roots.size}"
  let g := run kenv false roots
  if g.names.size == 7 then IO.eprintln "unreachable guard"
  let sizes := g.compSize
  let nontriv := (sizes.filter (· ≥ 2)).size
  let inNontriv := (sizes.filter (· ≥ 2)).foldl (· + ·) 0
  stamp s!"tarjan: nodes {g.names.size}; SCCs {g.compVal.size}; SCCs of size >= 2: {nontriv} (holding {inNontriv} constants); max SCC {sizes.foldl max 0}; axioms reached {g.axNames.size}"
  IO.FS.writeFile (outDir ++ "/axioms-reached.txt")
    ("\n".intercalate (g.axNames.toList.map toString) ++ "\n")
  -- ===== 2. census: cached (collectAxioms) vs uncached, every constant =====
  let mut rows : Array String := #["name\tkind\tmodule\tscc_size\tclass\tmissing_in_cached\textra_in_cached\tcached\tuncached"]
  let mut perPrefix : Std.HashMap String (Array Nat) := {}
  let mut nExtra : Nat := 0
  let mut nMiss : Nat := 0
  let mut projectHidden : Array String := #[]
  let mut sorryHidden : Array String := #[]
  let mut physMiss : Array Name := #[]
  let mut cachedBits : Array Nat := Array.replicate g.names.size 0
  for n in roots do
    let some i := g.ids[n]? | continue
    let unc := g.compVal[g.comp[i]!]!
    let cached ← collectAxioms n
    let (cb, unknown) := g.toBits cached
    cachedBits := cachedBits.set! i cb
    let miss := diff unc cb
    let extra := diff cb unc
    let pre := topPrefix (moduleOf env n)
    let missN := g.bitsToNames miss
    let cls := classify missN
    let cur := perPrefix.getD pre #[0, 0, 0, 0, 0, 0]
    let cur := cur.modify 0 (· + 1)
    let cur := if cls == "kernel3" then cur.modify 1 (· + 1) else cur
    let cur := if cls == "sorry" then cur.modify 2 (· + 1) else cur
    let cur := if cls == "project" then cur.modify 3 (· + 1) else cur
    let cur := if extra != 0 || !unknown.isEmpty then cur.modify 4 (· + 1) else cur
    let cur := if miss != 0 && sizes[g.comp[i]!]! ≥ 2 then cur.modify 5 (· + 1) else cur
    perPrefix := perPrefix.insert pre cur
    if miss != 0 || extra != 0 || !unknown.isEmpty then
      if miss != 0 then nMiss := nMiss + 1
      if extra != 0 || !unknown.isEmpty then nExtra := nExtra + 1
      let row := s!"{n}\t{kindOf kenv n}\t{moduleOf env n}\t{sizes[g.comp[i]!]!}\t{cls}\t{nameList missN}\t{nameList ((g.bitsToNames extra) ++ unknown)}\t{nameList (sortNames cached)}\t{nameList (sortNames (g.bitsToNames unc))}"
      rows := rows.push row
      if cls == "project" then projectHidden := projectHidden.push row
      if missN.contains ``sorryAx then sorryHidden := sorryHidden.push row
      if pre == "PhysProof" && miss != 0 then physMiss := physMiss.push n
  IO.FS.writeFile (outDir ++ "/census-discrepancies.tsv") ("\n".intercalate rows.toList ++ "\n")
  let mut summ : Array String := #["prefix\tconstants\tmissing_kernel3_only\tmissing_incl_sorryAx(only)\tmissing_project_axiom\tcached_not_subset_uncached\tmissing_and_in_nontrivial_SCC"]
  for (p, v) in perPrefix.toList do
    summ := summ.push s!"{p}\t{v[0]!}\t{v[1]!}\t{v[2]!}\t{v[3]!}\t{v[4]!}\t{v[5]!}"
  IO.FS.writeFile (outDir ++ "/census-summary.tsv") ("\n".intercalate summ.toList ++ "\n")
  IO.FS.writeFile (outDir ++ "/census-project-hidden.tsv") ("\n".intercalate projectHidden.toList ++ "\n")
  IO.FS.writeFile (outDir ++ "/census-sorry-hidden.tsv") ("\n".intercalate sorryHidden.toList ++ "\n")
  stamp s!"census: {roots.size} constants; uncached ⊋ cached on {nMiss}; cached ⊄ uncached on {nExtra}; missing a project axiom (beyond kernel3+sorryAx): {projectHidden.size}; missing sorryAx: {sorryHidden.size}; PhysProof constants with any loss: {physMiss.size}"
  logInfo m!"census: {roots.size} constants; uncached ⊋ cached on {nMiss}; cached ⊄ uncached on {nExtra}; missing a project axiom (beyond kernel3+sorryAx): {projectHidden.size}; missing sorryAx: {sorryHidden.size}; PhysProof constants with any loss: {physMiss.size}"
  stamp s!"per prefix [constants, kernel3-only loss, sorry loss, project loss, cached⊄uncached, loss-in-nontrivial-SCC]: {perPrefix.toList}"
  logInfo m!"per prefix [constants, kernel3-only loss, sorry loss, project loss, cached⊄uncached, loss-in-nontrivial-SCC]: {perPrefix.toList}"
  let modIdx : Array Nat := g.names.map fun n =>
    match env.getModuleIdxFor? n with
    | some m => m.toNat
    | none => 1000000000
  -- site view on the graph: walk constants of the site module (local at the site, so
  -- `collect` walked them there), take every other constant's cached value (its exported
  -- entry, which is what the site's `collectAxioms` read).
  let siteViewG (siteMod : Name) (c : Name) : Array Name := Id.run do
    let some r := g.ids[c]? | return #[]
    let sm : Nat := match env.getModuleIdx? siteMod with
      | some m => m.toNat
      | none => 2000000000
    let mut seen : Std.HashSet Nat := ({} : Std.HashSet Nat).insert r
    let mut q : Array Nat := #[r]
    let mut h : Nat := 0
    let mut val : Nat := 0
    while h < q.size do
      let v := q[h]!
      h := h + 1
      if modIdx[v]! != sm then
        val := val ||| cachedBits[v]!
        continue
      val := val ||| g.own[v]!
      for w in g.succ[v]! do
        if !seen.contains w then
          seen := seen.insert w
          q := q.push w
    return sortNames (g.bitsToNames val)
  -- cross-check the graph site view against the name-level `siteView` on a few guards later
  -- ===== 3. named agreement / known-defect controls =====
  let named : List Name := [`PhysProof.it_from_bit, `PhysProof.TightBindingHamiltonian,
    `PhysProof.TightBindingHamiltonian.mk, `PhysProof.Pregeometry.Spinfoam,
    `PhysProof.Pregeometry.Spinfoam.mk, `PhysProof.LCQFT.LorentzianGlobHypSpacetime,
    `PhysProof.LCQFT.LorentzianGlobHypSpacetime.mk, `PhysProof.TestablePrediction,
    `PhysProof.TestablePrediction.mk, `PhysProof.Axioms.OrthogonalizingEvolution,
    `PhysProof.Axioms.OrthogonalizingEvolution.mk,
    `PhysProof.Axioms.margolus_levitin_action_lower_bound_axiom,
    `PhysProof.ml_axiom_predicts_action_datum_in_Ici, `PhysProof.physproof_isAware,
    `PhysProof.Awareness.physproof_isAware]
  let mut namedRows : Array String := #["name\tin_env\tcached\tuncached\tmissing"]
  for n in named do
    match g.ids[n]? with
    | none => namedRows := namedRows.push s!"{n}\tfalse\t\t\t"
    | some i =>
      let unc := g.compVal[g.comp[i]!]!
      let cached ← collectAxioms n
      let (cb, _) := g.toBits cached
      namedRows := namedRows.push s!"{n}\ttrue\t{nameList (sortNames cached)}\t{nameList (sortNames (g.bitsToNames unc))}\t{nameList (g.bitsToNames (diff unc cb))}"
  IO.FS.writeFile (outDir ++ "/named-controls.tsv") ("\n".intercalate namedRows.toList ++ "\n")
  logInfo m!"named controls:\n{"\n".intercalate namedRows.toList}"
  -- ===== 4. guarded population =====
  let gtxt ← IO.FS.readFile "META/s920-cache-defect-reach/guards.tsv"
  let mut grows : Array String := #["file\tline\tkind\tident\tresolved\targ\tcached_final_env\tsite_view\tuncached\tverdict_cached\tverdict_site\tverdict_uncached\tflip"]
  let mut nG : Nat := 0
  let mut nUnres : Nat := 0
  let mut nFlip : Nat := 0
  let mut nFlipSite : Nat := 0
  let mut nSiteDiff : Nat := 0
  let mut guardedNames : NameSet := {}
  let mut siteCross : Array String := #[]
  let mut siteCrossN : Nat := 0
  for line in gtxt.splitOn "\n" do
    let cols := (line.splitOn "\t").toArray
    if cols.size < 8 then continue
    let file := cols[0]!; let ln := cols[1]!; let siteMod := cols[2]!.toName; let kind := cols[3]!
    let ident := cols[4]!; let arg := cols[5]!; let ns := cols[6]!.toName
    let opens := (cols[7]!.splitOn ";").filter (· != "") |>.map String.toName
    if kind == "assert_axiom_retired" then continue
    nG := nG + 1
    let some c := resolveIdent env siteMod ns opens ident.toName | do
      nUnres := nUnres + 1
      grows := grows.push s!"{file}\t{ln}\t{kind}\t{ident}\tUNRESOLVED\t{arg}\t\t\t\t\t\t\t"
    guardedNames := guardedNames.insert c
    let argName : Option Name :=
      if kind == "assert_not_axiom" then resolveIdent env siteMod ns opens arg.toName else none
    let pat := (arg.dropWhile (· == '"')).takeWhile (· != '"') |>.toString
    let cached := sortNames (← collectAxioms c)
    let site := siteViewG siteMod c
    if nG % 500 == 1 then
      let siteN ← siteView siteMod c
      if siteN != site then siteCross := siteCross.push s!"{c} @ {siteMod}: name-level {nameList siteN} vs graph {nameList site}"
      siteCrossN := siteCrossN + 1
    let unc := match g.closure c with
      | some b => sortNames (g.bitsToNames b)
      | none => #[]
    let vC := guardFails kind cached argName pat
    let vS := guardFails kind site argName pat
    let vU := guardFails kind unc argName pat
    let flip := (!vC && vU) || (!vS && vU)
    if !vC && vU then nFlip := nFlip + 1
    if !vS && vU then nFlipSite := nFlipSite + 1
    if site != cached then nSiteDiff := nSiteDiff + 1
    let fmt (b : Bool) := if b then "FAIL" else "PASS"
    grows := grows.push s!"{file}\t{ln}\t{kind}\t{ident}\t{c}\t{arg}\t{nameList cached}\t{nameList site}\t{nameList unc}\t{fmt vC}\t{fmt vS}\t{fmt vU}\t{flip}"
  IO.FS.writeFile (outDir ++ "/guards-verdicts.tsv") ("\n".intercalate grows.toList ++ "\n")
  logInfo m!"site-view cross-check (graph vs name-level BFS): {siteCrossN} guards compared, {siteCross.size} disagree {siteCross}"
  stamp s!"site-view cross-check (graph vs name-level BFS): {siteCrossN} guards compared, {siteCross.size} disagree {siteCross}"
  stamp s!"guards: {nG} closure-based guard lines; unresolved {nUnres}; distinct guarded constants {guardedNames.size}; verdict flips (cached PASS, uncached FAIL) {nFlip}; site-view flips {nFlipSite}; site view ≠ final-env cached on {nSiteDiff}"
  logInfo m!"guards: {nG} closure-based guard lines; unresolved {nUnres}; distinct guarded constants {guardedNames.size}; verdict flips (cached PASS, uncached FAIL) {nFlip}; site-view flips {nFlipSite}; site view ≠ final-env cached on {nSiteDiff}"
  -- guarded constants with ANY loss (kernel3 included)
  let mut gl : Array String := #[]
  for c in guardedNames.toArray do
    let some b := g.closure c | continue
    let (cb, _) := g.toBits (← collectAxioms c)
    let m := diff b cb
    if m != 0 then gl := gl.push s!"{c}\t{nameList (g.bitsToNames m)}"
  IO.FS.writeFile (outDir ++ "/guarded-with-any-loss.tsv") ("\n".intercalate gl.toList ++ "\n")
  logInfo m!"guarded constants whose cached closure misses ANY axiom (kernel3 included): {gl.size}\n{"\n".intercalate gl.toList}"
  stamp s!"guarded constants whose cached closure misses ANY axiom (kernel3 included): {gl.size}"
  -- ===== 5. retired-from-axiom theorems (s913-s919) =====
  let mut rrows : Array String := #["name\tkind\tmodule\tcached\tsite_view_own_module\tuncached\tmissing"]
  for n in roots do
    if !retiredShort.contains (lastComponent n) then continue
    if topPrefix (moduleOf env n) != "PhysProof" then continue
    let some b := g.closure n | continue
    let cached := sortNames (← collectAxioms n)
    let site := siteViewG (moduleOf env n) n
    let (cb, _) := g.toBits cached
    rrows := rrows.push s!"{n}\t{kindOf kenv n}\t{moduleOf env n}\t{nameList cached}\t{nameList site}\t{nameList (sortNames (g.bitsToNames b))}\t{nameList (g.bitsToNames (diff b cb))}"
  IO.FS.writeFile (outDir ++ "/retired-theorems.tsv") ("\n".intercalate rrows.toList ++ "\n")
  logInfo m!"retired-from-axiom theorems (s913-s919):\n{"\n".intercalate rrows.toList}"
  stamp "retired done"
  -- ===== 6. light validation (the heavy one is probes/Full3.lean) =====
  let mut nB : Nat := 0
  let mut nBBad : Nat := 0
  for n in (physMiss ++ (guardedNames.toArray.extract 0 60)) do
    let some i := g.ids[n]? | continue
    nB := nB + 1
    if g.bfs i != g.compVal[g.comp[i]!]! then nBBad := nBBad + 1
  logInfo m!"graph-BFS validation: {nB} roots (every PhysProof loss + 60 guarded), {nBBad} disagree with SCC"
  stamp s!"graph-BFS validation: {nB} roots (every PhysProof loss + 60 guarded), {nBBad} disagree with SCC"
  stamp "done"
