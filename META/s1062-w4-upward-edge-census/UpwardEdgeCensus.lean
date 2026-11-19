import PhysProof
import «META».«s1062-w4-upward-edge-census».EdgeScanner

/-!
# s1062: what crosses each of the 16 registered upward import edges

META evidence (not in the build, not a gate). It informs the open decision
`s917-regioncapacity-import-edge` (accept the upward edge
`Foundations.QuantumDarwinism.RegionCapacity → Physics.Quantum.DirichletBox`, or heal it) and
measures the 15 other edges registered in `.architecture-layers-baseline.json` the same way.
It moves nothing, edits no import, and changes no in-tree statement, baseline or count. Every
heal it sizes is a Level-2 change that is Mischa's to make.

Run from the worktree root (the file reads `.architecture-layers-baseline.json`,
`scripts/check-architecture-layers.py` and `META/s1062-w4-upward-edge-census/trials.json`
relative to the working directory). The instrument is `EdgeScanner.lean`; its docstring defines
every field printed here.

## Enforced (the file fails to compile otherwise)

* The layer table of `EdgeScanner.gateLayers` equals the `LAYERS` dict of
  `scripts/check-architecture-layers.py`, read from the working tree.
* The upward edges computed from the `.olean` headers of every loaded module (`import PhysProof`
  loads all of them) equal the 16 edges of `.architecture-layers-baseline.json`, in both
  directions. A mutant baseline with one edge dropped is rejected (control below).
* The per-edge summary, the `RegionCapacity → DirichletBox` detail, and what `RegionCapacity`
  still names from above its layer under each heal's layer assignment (§4b) equal the text
  pinned in the `#guard_msgs` blocks below.
* Deletion trials (`heal-trial.py`, results in `trials.json`): for every trial that failed,
  every unknown name the elaborator reported is classified against the census, and no name is
  `crossing-not-in-terms` (a source-level dependency inside a declaration that the kernel scan
  missed) or `unresolved`. The pinned trial summary fixes each trial's class counts.

## Printed, not enforced

`EDGE-CENSUS` (one JSON object per edge), `MODULE-CENSUS` (one per source module: everything it
uses from above its layer, through any edge) and `TRIAL-CHECK` (one per failed trial) lines.
They are the data behind `README.md` and are captured in `census.out`.

## What this is not

Not a proof that any heal preserves anything: a move set is a dependency closure computed by
`EdgeScanner`'s own MetaM code (its trust base is that code, not the kernel), and a deletion
trial checks one file, not the modules that import it. The layer model is the gate's; whether a
declaration belongs in a directory for any other reason is not measured.
-/

open Lean Elab Command PhysProofMeta.UpwardEdgeCensus

/-! ## 1. The layer table and the edge set -/

-- The layer table mirrors the gate's `LAYERS` (read from the script, fail closed).
run_cmd liftCoreM do
  let src ← IO.FS.readFile "scripts/check-architecture-layers.py"
  let body := ((src.splitOn "LAYERS = {")[1]?.getD "").splitOn "}" |>.head!
  let pairs := (body.splitOn ",").filterMap fun item =>
    match (item.trimAscii.toString.splitOn ":") with
    | [k, v] => some ((k.trimAscii.toString.replace "\"" ""), v.trimAscii.toString.toNat!)
    | _ => none
  unless pairs.length == gateLayers.length && pairs.all (gateLayers.contains ·) do
    throwError "gateLayers differs from LAYERS in the gate script: {pairs}"
  logInfo m!"LAYERS-MATCH {pairs.length} top directories"

-- The live upward edges (olean headers) equal the registered baseline.
run_cmd liftCoreM do
  let live := upwardEdges (importGraph (← getEnv)) gateLayer
  checkEdgesMatch live (← readBaselineEdges ".architecture-layers-baseline.json")
  logInfo m!"EDGES-MATCH {live.size} upward edges, olean headers = baseline"

-- Control: the comparison is not vacuous. A baseline with its last edge dropped is rejected.
/--
error: edge sets differ
only in the olean headers:
  PhysProof.Physics.Quantum.BekensteinBound -> PhysProof.Targets.DigitalPhysicsBootstrap
only in the baseline:
  (none)
-/
#guard_msgs in
run_cmd liftCoreM do
  let live := upwardEdges (importGraph (← getEnv)) gateLayer
  checkEdgesMatch live (← readBaselineEdges ".architecture-layers-baseline.json").pop

/-! ## 2. The census, edge by edge and module by module (printed) -/

run_cmd liftCoreM do
  let g := importGraph (← getEnv)
  for (a, b) in upwardEdges g gateLayer do
    logInfo m!"EDGE-CENSUS {(← edgeReport g gateLayer a b).compress}"

run_cmd liftCoreM do
  let g := importGraph (← getEnv)
  let srcs := (upwardEdges g gateLayer).foldl (init := #[]) fun acc (a, _) =>
    if acc.contains a then acc else acc.push a
  for a in srcs do
    logInfo m!"MODULE-CENSUS {(← moduleReport gateLayer a).compress}"

/-! ## 3. The per-edge summary (pinned)

`kernel`: declarations named by the source module's kernel terms in a module the deletion of the
import removes. `src`: constants the source module's `.ilean` references there, inside a
declaration, or only in commands (`example`, `#check`, assertions). `move`: declarations and
source lines of the push-down move set. `downstream`: modules importing the source that name a
removed constant. `lift`/`sink` blockers: direct importers of the source below the target's
layer, and direct imports of the target above the source's layer. -/

/--
info: E01 Analysis.UnboundedOperator.PVMIntegrationAxiomAudit (L1)
  -> Targets.RiemannHypothesis (L4): commands-only
  kernel 0; src 0 in decls, 1 in commands only; move 0/0; downstream 0
  lift blockers 0; sink blockers 0
E02 CategoryTheory.CechSetCohomology (L1)
  -> Foundations.Awareness.Core (L2): upward-constants-cross
  kernel 2; src 3 in decls, 0 in commands only; move 2/14; downstream 0
  lift blockers 0; sink blockers 0
E03 Foundations.ComputableAnalysis.CybenkoLemma1 (L2)
  -> Targets.NeuralVerification (L4): upward-constants-cross
  kernel 3; src 2 in decls, 0 in commands only; move 2/17; downstream 0
  lift blockers 0; sink blockers 1
E04 Foundations.ComputableAnalysis.NeuralApproximation (L2)
  -> Targets.NeuralVerification (L4): upward-constants-cross
  kernel 9; src 7 in decls, 0 in commands only; move 22/484; downstream 1
  lift blockers 2; sink blockers 1
E05 Foundations.ComputableAnalysis.PredictionEquivalence (L2)
  -> Physics.Quantum.BekensteinBound (L3): upward-constants-cross
  kernel 4; src 4 in decls, 0 in commands only; move 4/45; downstream 0
  lift blockers 0; sink blockers 1
E06 Foundations.ComputableAnalysis.PredictionEquivalence (L2)
  -> Targets.DigitalPhysicsBootstrap (L4): redundant
  kernel 0; src 0 in decls, 0 in commands only; move 0/0; downstream 0
  lift blockers 0; sink blockers 1
E07 Foundations.ComputableAnalysis.PredictionEquivalence (L2)
  -> Targets.ItFromBitBridge (L4): nothing-crosses
  kernel 0; src 0 in decls, 0 in commands only; move 0/0; downstream 0
  lift blockers 0; sink blockers 0
E08 Foundations.Probability.BornRuleFromBits (L2)
  -> Physics.Quantum.HilbertSpaceQM (L3): retarget-only
  kernel 4; src 0 in decls, 0 in commands only; move 0/0; downstream 0
  lift blockers 0; sink blockers 0
E09 Foundations.QuantumDarwinism.DensityOperator (L2)
  -> Physics.Quantum.HilbertSpaceQM (L3): nothing-crosses
  kernel 0; src 0 in decls, 0 in commands only; move 0/0; downstream 0
  lift blockers 5; sink blockers 0
E10 Foundations.QuantumDarwinism.EmergenceChain (L2)
  -> Physics.Quantum.JacobsonDerivation (L3): upward-constants-cross
  kernel 7; src 14 in decls, 0 in commands only; move 18/432; downstream 0
  lift blockers 0; sink blockers 1
E11 Foundations.QuantumDarwinism.NonlocalRealism (L2)
  -> Physics.Quantum.BellTheorem (L3): upward-constants-cross
  kernel 4; src 4 in decls, 0 in commands only; move 9/203; downstream 0
  lift blockers 0; sink blockers 0
E12 Foundations.QuantumDarwinism.ObjectivityBound (L2)
  -> Physics.Quantum.BekensteinBound (L3): upward-constants-cross
  kernel 2; src 2 in decls, 0 in commands only; move 2/25; downstream 2
  lift blockers 5; sink blockers 1
E13 Foundations.QuantumDarwinism.RegionCapacity (L2)
  -> Physics.Quantum.DirichletBox (L3): upward-constants-cross
  kernel 4; src 5 in decls, 0 in commands only; move 8/203; downstream 0
  lift blockers 0; sink blockers 0
E14 Physics.CondensedMatter.BandGap (L3)
  -> Targets.ItFromBitBridge (L4): commands-only
  kernel 0; src 0 in decls, 5 in commands only; move 0/0; downstream 0
  lift blockers 0; sink blockers 0
E15 Physics.GUT.Spin10Model (L3)
  -> Targets.YangMillsMassGap (L4): commands-only
  kernel 0; src 0 in decls, 1 in commands only; move 0/0; downstream 0
  lift blockers 0; sink blockers 1
E16 Physics.Quantum.BekensteinBound (L3)
  -> Targets.DigitalPhysicsBootstrap (L4): upward-constants-cross
  kernel 2; src 2 in decls, 0 in commands only; move 2/20; downstream 0
  lift blockers 3; sink blockers 0
-/
#guard_msgs in
run_cmd liftCoreM do
  let g := importGraph (← getEnv)
  let short (n : Name) : String := (toString n).replace "PhysProof." ""
  let mut i := 0
  let mut lines : Array String := #[]
  for (a, b) in upwardEdges g gateLayer do
    i := i + 1
    let r ← edgeReport g gateLayer a b
    let get (k : String) : Json := (r.getObjVal? k).toOption.getD Json.null
    let size (j : Json) : Nat := (j.getArr?.toOption.map (·.size)).getD 0
    let sub (j : Json) (k : String) : Json := (j.getObjVal? k).toOption.getD Json.null
    let nat (j : Json) (k : String) : Nat := ((j.getObjValAs? Nat k).toOption).getD 0
    let mv := get "moveSet"
    let verdict := ((r.getObjValAs? String "verdict").toOption).getD "?"
    lines := lines.push s!"E{if i < 10 then "0" else ""}{i} {short a} (L{(gateLayer a).getD 0})"
    lines := lines.push s!"  -> {short b} (L{(gateLayer b).getD 0}): {verdict}"
    lines := lines.push (s!"  kernel {size (get "crossingDecls")}; src " ++
      s!"{size (get "sourceRefsInDeclarations")} in decls, " ++
      s!"{size (get "sourceRefsInCommandsOnly")} in commands only; move " ++
      s!"{nat mv "declCount"}/{nat mv "lines"}; downstream {size (get "downstream")}")
    lines := lines.push (s!"  lift blockers " ++
      s!"{size (sub (get "lift") "directImportersBelowTarget")}; sink blockers " ++
      s!"{size (sub (get "sink") "targetImportsAboveSource")}")
  logInfo (String.intercalate "\n" lines.toList)

/-! ## 4. The edge of decision `s917-regioncapacity-import-edge`, in detail (pinned) -/

/--
info: RegionCapacity (L2) -> DirichletBox (L3); modules removed by deleting the import: 1
kernel crossing, with the number of RegionCapacity declarations naming each:
  DirichletEigenmode (12), DirichletEigenmode.freq_ge (3), sinMode (7), sinMode_abs_k (4)
source references: DirichletEigenmode, DirichletEigenmode.freq_ge, DirichletEigenmode.k,
  sinMode, sinMode_abs_k
move set: 8 of DirichletBox's 9 declarations, 203 of its 207 declaration lines:
  DirichletEigenmode, DirichletEigenmode.freq_ge, const_of_hasDerivAt_zero,
  dirichlet_mode_quantized, dirichlet_mode_wavenumber_ge, sinMode, sinMode_abs_k, sin_deriv2
left behind: DirichletEigenmode.quantized
sink DirichletBox to L2: imports above L2: none; direct importers: PhysProof, RegionCapacity
lift RegionCapacity to L3: direct importers below L3: none (importers: PhysProof)
RegionCapacity's other upward uses: bekensteinBound (Physics.Quantum.BekensteinBound)
-/
#guard_msgs in
run_cmd liftCoreM do
  let env ← getEnv
  let g := importGraph env
  let a := `PhysProof.Foundations.QuantumDarwinism.RegionCapacity
  let b := `PhysProof.Physics.Quantum.DirichletBox
  let short (n : Name) : String := ((toString n).replace "PhysProof." "").replace
    "Foundations.QuantumDarwinism." "" |>.replace "Physics.Quantum." ""
  let excl := exclusiveModules g a b
  let xs := crossings env false none a excl
  let mut parts : Array String := #[]
  for r in ← roots (xs.map (·.used)) do
    let users ← roots ((← xs.filterM fun x => return (← rootDecl x.used) == r).map (·.user))
    parts := parts.push s!"{short r} ({users.size})"
  let srcRefs := (← ileanRefs a).filter (excl.contains ·.module)
  let mv := moveClosure env (xs.map (·.used)) fun m => above (gateLayer m) 2
  let mvRoots ← roots (mv.foldl (init := #[]) fun acc n => acc.push n)
  let bRoots ← roots (moduleConsts env b)
  let importers := g.fold (init := #[]) fun acc m imps =>
    if imps.contains a then acc.push m else acc
  let bImporters := g.fold (init := #[]) fun acc m imps =>
    if imps.contains b then acc.push m else acc
  let up := (g.getD b #[]).filter fun m => above (gateLayer m) 2
  let other ← moduleReport gateLayer a
  let otherNamed := ((other.getObjValAs? (Array String) "namedAbove").toOption).getD #[]
  let otherNamed := otherNamed.filter fun n => !bRoots.any (toString · == n)
  let otherMods := otherNamed.filterMap fun n =>
    (moduleOf? env n.toName).map fun m => (toString m).replace "PhysProof." ""
  let s := String.intercalate
  logInfo (s "\n"
    [s!"RegionCapacity (L2) -> DirichletBox (L3); modules removed by deleting the import: \
      {excl.size}",
     "kernel crossing, with the number of RegionCapacity declarations naming each:",
     s!"  {s ", " parts.toList}",
     s!"source references: {s ", " ((sortedStrings (srcRefs.map (·.const))).toList.take 3 |>.map
        fun x => short x.toName)},",
     s!"  {s ", " ((sortedStrings (srcRefs.map (·.const))).toList.drop 3 |>.map
        fun x => short x.toName)}",
     s!"move set: {mvRoots.size} of DirichletBox's {bRoots.size} declarations, \
      {← sumLines mvRoots} of its {← sumLines bRoots} declaration lines:",
     s!"  {s ", " ((mvRoots.toList.take 3).map short)},",
     s!"  {s ", " ((mvRoots.toList.drop 3).map short)}",
     s!"left behind: {s ", " ((bRoots.filter (!mvRoots.contains ·)).toList.map short)}",
     s!"sink DirichletBox to L2: imports above L2: {if up.isEmpty then "none" else "some"}; \
      direct importers: {s ", " ((sortedStrings bImporters).toList.map fun x => short x.toName)}",
     s!"lift RegionCapacity to L3: direct importers below L3: \
      {if (importers.filter fun m => below (gateLayer m) 3).isEmpty then "none" else "some"} \
      (importers: {s ", " ((sortedStrings importers).toList.map fun x => short x.toName)})",
     s!"RegionCapacity's other upward uses: {s ", " otherNamed.toList |>.replace "PhysProof." ""} \
      ({s ", " otherMods.toList})"])

/-! ### 4b. What RegionCapacity still names from above its layer after each heal (pinned)

`moduleReport` and `upwardEdges` re-run on the same import graph with the layer each heal would
assign: `DirichletBox` at L2 (sink) or `RegionCapacity` at L3 (lift). Module names and import
lines are unchanged, so this models a move by its layer only, not a checked refactor. The
push-down is not modelled: it moves the 8 declarations of the move set above, which contain the
4 that `RegionCapacity` names, so `RegionCapacity`'s residual after it is the sink's. `E12` is
`ObjectivityBound → BekensteinBound`, which no heal of E13 moves. -/

/--
info: base (gate layers): RegionCapacity at L2 names above L2:
  DirichletEigenmode, DirichletEigenmode.freq_ge, bekensteinBound,
  sinMode, sinMode_abs_k
  move set 9/219; upward edges 16
  removed: none; added: none; E12 still upward: yes
sink DirichletBox to L2: RegionCapacity at L2 names above L2:
  bekensteinBound
  move set 1/16; upward edges 15
  removed: RegionCapacity -> DirichletBox; added: none; E12 still upward: yes
lift RegionCapacity to L3: RegionCapacity at L3 names above L3:
  none
  move set 0/0; upward edges 15
  removed: RegionCapacity -> DirichletBox; added: none; E12 still upward: yes
-/
#guard_msgs in
run_cmd liftCoreM do
  let g := importGraph (← getEnv)
  let a := `PhysProof.Foundations.QuantumDarwinism.RegionCapacity
  let b := `PhysProof.Physics.Quantum.DirichletBox
  let e12 := (`PhysProof.Foundations.QuantumDarwinism.ObjectivityBound,
    `PhysProof.Physics.Quantum.BekensteinBound)
  let short (s : String) : String := ((s.replace "PhysProof." "").replace
    "Foundations.QuantumDarwinism." "").replace "Physics.Quantum." ""
  let edge (e : Name × Name) : String := s!"{short (toString e.1)} -> {short (toString e.2)}"
  let list (xs : List String) : String :=
    if xs.isEmpty then "none" else String.intercalate ", " xs
  let sinkL : Name → Option Nat := fun m => if m == b then some 2 else gateLayer m
  let liftL : Name → Option Nat := fun m => if m == a then some 3 else gateLayer m
  let base := upwardEdges g gateLayer
  let mut lines : Array String := #[]
  for (label, layer) in [("base (gate layers)", gateLayer), ("sink DirichletBox to L2", sinkL),
      ("lift RegionCapacity to L3", liftL)] do
    let la := (layer a).getD 0
    let r ← moduleReport layer a
    let named := ((r.getObjValAs? (Array String) "namedAbove").toOption).getD #[]
    let named := named.toList.map short
    let mv := (r.getObjVal? "moveSet").toOption.getD Json.null
    let nat (k : String) : Nat := ((mv.getObjValAs? Nat k).toOption).getD 0
    let es := upwardEdges g layer
    lines := lines.push s!"{label}: RegionCapacity at L{la} names above L{la}:"
    lines := lines.push s!"  {list (named.take 3)}{if named.length > 3 then "," else ""}"
    unless named.length ≤ 3 do lines := lines.push s!"  {list (named.drop 3)}"
    lines := lines.push s!"  move set {nat "declCount"}/{nat "lines"}; upward edges {es.size}"
    lines := lines.push (s!"  removed: {list ((base.filter (!es.contains ·)).toList.map edge)}; " ++
      s!"added: {list ((es.filter (!base.contains ·)).toList.map edge)}; " ++
      s!"E12 still upward: {if es.contains e12 then "yes" else "no"}")
  logInfo (String.intercalate "\n" lines.toList)

/-! ## 5. Deletion trials against the census (enforced and pinned)

`heal-trial.py` compiled copies of source modules with import lines (and, in three trials, the
command lines named in `README.md`) deleted. Each failed trial's unknown names are classified by
`trialCheck`; the first block prints the classification and fails on a `crossing-not-in-terms`
or `unresolved` name, the second pins each trial's class counts. The harness controls
`T0a`/`T0b` are skipped (they delete no import). -/

run_cmd liftCoreM do
  let g := importGraph (← getEnv)
  for (tid, r) in ← trialChecks g "META/s1062-w4-upward-edge-census/trials.json" do
    logInfo m!"TRIAL-CHECK {tid} {r.compress}"
    let counts ← IO.ofExcept ((← IO.ofExcept (r.getObjVal? "classCounts")).getObj?)
    for bad in ["crossing-not-in-terms", "unresolved"] do
      if counts.contains bad then throwError "trial {tid}: class {bad} present: {r.compress}"

/--
info: T1-pvm-audit-minus-rh: command-level 3
T10-cech-minus-awareness-core: crossing 14, namespace 1
T11-cybenko-minus-neuralverification: cascade 1, crossing 19
T12-neuralapprox-minus-neuralverification: cascade 2, crossing 91
T13-prediction-minus-bekenstein: crossing 6
T14-emergence-minus-jacobson: cascade 11, crossing 9
T15-nonlocal-minus-bell: cascade 7, crossing 22
T16-objectivity-minus-bekenstein: crossing 10
T17-bekenstein-minus-dpb: crossing 3
T7-bandgap-minus-itfrombitbridge: command-level 5
T8-spin10-minus-yangmills: command-level 1
T9-regioncapacity-minus-dirichletbox: cascade 28, crossing 13
-/
#guard_msgs in
run_cmd liftCoreM do
  let g := importGraph (← getEnv)
  let mut lines : Array String := #[]
  for (tid, r) in ← trialChecks g "META/s1062-w4-upward-edge-census/trials.json" do
    let counts ← IO.ofExcept ((← IO.ofExcept (r.getObjVal? "classCounts")).getObj?)
    let cs := counts.toArray.toList.map fun ⟨k, v⟩ => s!"{k} {v.compress}"
    lines := lines.push s!"{tid}: {String.intercalate ", " cs}"
  logInfo (String.intercalate "\n" lines.toList)
