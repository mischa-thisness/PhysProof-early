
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

/-! Latent exposure: for every member `m` of a nontrivial SCC `C`, `direct(m)` = own bit of `m`
OR the finished sets of `m`'s successor SCCs outside `C`. Under the export cache, a non-root
member is memoised with at least `direct(m)` and at most `closure(C)`; what lies in
`closure(C) \ direct(m)` enters `m` ONLY through other members of `C`, so an export order
that makes `m` a non-root member can drop it (for a structure: constructor first -> the
structure loses everything its fields carry). `exposure(m)` restricted to non-kernel axioms is
the set of project axioms that a hash-order change could hide from `m` and from everything
that reaches `C` only through `m`. -/

open S920Uncached S920Full in
#eval show CommandElabM Unit from do
  let env ← getEnv
  let kenv := env.checked.get
  IO.FS.createDirAll outDir
  let repPath := outDir ++ "/full4-report.txt"
  IO.FS.writeFile repPath ""
  let rep (line : String) : CommandElabM Unit := do
    let h ← IO.FS.Handle.mk repPath .append
    h.putStrLn line
    h.flush
  let mut roots : Array Name := env.constants.map₁.fold (fun acc n _ => acc.push n) #[]
  roots := env.constants.map₂.foldl (fun acc n _ => acc.push n) roots
  let g := run kenv false roots
  if g.names.size == 7 then IO.eprintln "unreachable guard"
  let mut nonK : Nat := 0
  for k in [0:g.axNames.size] do
    if !isK3 g.axNames[k]! && g.axNames[k]! != ``sorryAx then nonK := nonK ||| (1 <<< k)
  let mut rows : Array String := #["member	kind	module	scc_size	exposed_project_axioms	scc_closure_project_axioms	cached_now_has_them"]
  let mut perPrefix : Std.HashMap String (Array Nat) := {}
  let mut sccSeen : Std.HashSet Nat := {}
  for i in [0:g.names.size] do
    let c := g.comp[i]!
    if g.compSize[c]! < 2 then continue
    let mut direct : Nat := g.own[i]!
    for x in g.succ[i]! do
      let cx := g.comp[x]!
      if cx != c then direct := direct ||| g.compVal[cx]!
    let exposed := diff g.compVal[c]! direct &&& nonK
    let pre := topPrefix (moduleOf env g.names[i]!)
    let cur := perPrefix.getD pre #[0, 0, 0, 0]
    let cur := cur.modify 0 (· + 1)
    let cur := if exposed != 0 then cur.modify 1 (· + 1) else cur
    let newScc := !sccSeen.contains c
    let cur := if newScc then cur.modify 2 (· + 1) else cur
    let cur := if newScc && (g.compVal[c]! &&& nonK) != 0 then cur.modify 3 (· + 1) else cur
    if newScc then sccSeen := sccSeen.insert c
    perPrefix := perPrefix.insert pre cur
    if exposed != 0 then
      let n := g.names[i]!
      let (cb, _) := g.toBits (← collectAxioms n)
      let nowHas := (exposed &&& cb) == exposed
      rows := rows.push s!"{n}\t{kindOf kenv n}\t{moduleOf env n}\t{g.compSize[c]!}\t{nameList (g.bitsToNames exposed)}\t{nameList (g.bitsToNames (g.compVal[c]! &&& nonK))}\t{nowHas}"
  IO.FS.writeFile (outDir ++ "/exposure.tsv") ("\n".intercalate rows.toList ++ "\n")
  rep s!"nontrivial-SCC members with a project axiom that enters ONLY through another member: {rows.size - 1}"
  rep s!"per prefix [members of nontrivial SCCs, members with project-axiom exposure, nontrivial SCCs, nontrivial SCCs whose closure has a project axiom]: {perPrefix.toList}"
  logInfo m!"exposure rows: {rows.size - 1}; per prefix: {perPrefix.toList}"
