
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

def outDir : String := "META/s920-cache-defect-reach/full"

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
    let key := if other.isEmpty then (if nInd == 1 then "inductive+ctors" else "mutual/nested inductives+ctors") else s!"other:{kinds.toList.eraseDups}"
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
