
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
