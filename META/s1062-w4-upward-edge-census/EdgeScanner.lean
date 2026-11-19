import Lean

/-!
# s1062: the instrument of the upward-import-edge census

META evidence (not in the build, not a gate). This module only defines MetaM functions; it
proves nothing. `UpwardEdgeCensus.lean` runs it on the 16 registered upward import edges of
`.architecture-layers-baseline.json`, and `ControlPair.lean` runs it on a synthetic three-module
chain whose answer is known by construction.

## What the instrument computes, for an import edge `A → B`

* **Layers.** `gateLayer` is the layer table of `scripts/check-architecture-layers.py`
  (`LAYERS`), keyed on the second component of a `PhysProof.<Top>.…` module name. Modules
  outside `PhysProof.*`, the root module `PhysProof`, and the top directories the table omits
  (`Validation`, exempt by design, and `Topology`) get no layer, and an edge with an end
  without a layer is never upward, as in the gate.
* **Import graph.** `importGraph` reads every loaded module's direct imports from its `.olean`
  header (`ModuleData.imports`), not from source text and not from
  `.module-import-graph.json`.
* **Exclusive modules.** `exclusiveModules g A B` is the set of modules that `A`'s environment
  loses if the line `import B` is deleted: the reflexive-transitive import closure of `B` minus
  that of `A`'s other direct imports. If it is empty the import is redundant.
* **Crossing constants.** For every constant declared in `A` (auxiliary constants included),
  the constants named in its type and in its value (`ConstantInfo.getUsedConstantsAsSet`: the
  proof of a theorem, the body of a definition, the constructors of an inductive) whose
  declaring module is exclusive. This is what crosses the edge as far as `A`'s own kernel terms
  can show it.
* **Source references.** `ileanRefs` reads the `.ilean` file Lean wrote next to each `.olean`:
  every constant reference in the module's source, with its declaring module, line, and context
  (inside a declaration, an `example`, a `#check`, or a bare command such as an assertion).
  `sourceRefsInDeclarations` / `sourceRefsInCommandsOnly` are `A`'s references into the
  exclusive modules. This second instrument sees what the kernel terms cannot (commands,
  references elaboration discarded) and misses what they show (instances and coercions that
  elaboration inserted without a written name).
* **Declarations of `B` named.** The declarations of `B` itself that `A`'s kernel terms name,
  whether or not `B` is exclusive (for a redundant import this says whether `A` uses `B`).
* **Move set.** The dependency closure of the crossing constants that lie above `A`'s layer,
  followed only through constants declared in modules above `A`'s layer: the declarations that
  would have to move below the layer line for `A` to keep its content without the upward
  import. Constants at or below `A`'s layer stop the walk (they can be imported directly).
* **Downstream reliance.** For every module `D` that imports `A` transitively, the modules `D`
  would lose if `A → B` were deleted (`downstreamLosingModules` lists every `D` that loses at
  least one), and `D`'s kernel-term uses and source references there. `moveSetWithDownstream`
  adds to the move set the constants above `D`'s own layer that such a `D` names.
* **Lift cost.** `A`'s direct importers, and the modules that import `A` transitively, whose
  layer is below `B`'s: what would turn into new upward edges if `A` moved up to `B`'s layer.
* **Sink cost.** `B`'s direct imports whose layer is above `A`'s: what would turn into new
  upward edges if `B` moved down to `A`'s layer, and `B`'s direct importers (the import lines
  a move of `B` would rewrite).
* **Verdict.** `redundant` (no exclusive module); `nothing-crosses` (no kernel crossing, no
  source reference, no downstream reliance); `commands-only` (no kernel crossing and source
  references only in commands); `retarget-only` (everything that crosses is declared at or
  below `A`'s layer, so imports of those modules could replace the edge); otherwise
  `upward-constants-cross`.
* **Per module.** `moduleReport A` lists everything `A` uses from above its layer through any
  import, and its move set: the size of making `A` free of upward dependencies altogether.
* **Trial cross-check.** `trialCheck` classifies the unknown names of a failed deletion trial
  (`heal-trial.py`) against the census: see its docstring.

Constants are grouped into declarations by `rootDecl` (a constructor, recursor, projection or
`noConfusion` constant goes to its type; a constant without a recorded declaration range goes
to the nearest prefix declared in the same module), and a declaration's size is its recorded
source range in lines.

## What it cannot see

The scan reads kernel terms only. A dependency that leaves no constant in any term is
invisible to it: `open` or `open scoped` of a namespace that only `B` provides, notation or
macros from `B` that expand to constants from elsewhere, options, attributes, environment
extensions, and everything inside `example`, `#check`, `#eval`, `#guard_msgs` or other
commands that add no constant. So "no constant crosses" is evidence, not proof, that the
import line can be deleted; the census pairs it with deletion trials that compile `A` without
the line (`heal-trial.py`). In the other direction a crossing constant is named by `A`'s terms
as they were elaborated with `B` in scope; it is a necessary dependency only if elaboration
without `B` finds no substitute. Trial T5c shows the difference: the Mathlib C*-module
instances that `BornRuleFromBits` names through `HilbertSpaceQM` are replaced by other instances
when the import is deleted, and the module still compiles. The layer and gate conventions are
the gate's; whether a module belongs in a directory for reasons other than the gate (docs,
dashboard paths, the atlas) is not measured.
-/

set_option autoImplicit false

open Lean

namespace PhysProofMeta.UpwardEdgeCensus

/-- The layer table `LAYERS` of `scripts/check-architecture-layers.py` at base `2bba46ffd`. -/
def gateLayers : List (String × Nat) :=
  [("Util", 0), ("Linter", 0), ("Axioms", 0), ("Mathlib", 0),
   ("Algebra", 1), ("Analysis", 1), ("Geometry", 1), ("CategoryTheory", 1),
   ("Combinatorics", 1), ("Computable", 1),
   ("Foundations", 2), ("Wheeler", 2), ("Bridge", 2),
   ("Physics", 3), ("Targets", 4), ("Interactive", 4)]

/-- The gate's layer of a module: the `gateLayers` entry of the second component of a
`PhysProof.<Top>.…` name; `none` outside `PhysProof.*`, for the root `PhysProof`, and for top
directories the table omits (`Validation`, `Topology`). -/
def gateLayer (m : Name) : Option Nat :=
  match m.components with
  | p :: top :: _ => if p == `PhysProof then gateLayers.lookup top.toString else none
  | _ => none

/-- A module import graph: each module's direct imports. -/
abbrev ImportGraph := Std.HashMap Name (Array Name)

/-- Direct imports of every module loaded in `env`, read from the `.olean` headers. -/
def importGraph (env : Environment) : ImportGraph := Id.run do
  let mut g : ImportGraph := {}
  for i in [0:env.header.moduleNames.size] do
    let imps := (env.header.moduleData[i]?.map (·.imports.map (·.module))).getD #[]
    g := g.insert env.header.moduleNames[i]! imps
  return g

/-- Reflexive-transitive closure of `starts` in `g`. -/
def importClosure (g : ImportGraph) (starts : Array Name) : NameSet := Id.run do
  let mut seen : NameSet := {}
  let mut stack := starts
  while !stack.isEmpty do
    let m := stack.back!
    stack := stack.pop
    unless seen.contains m do
      seen := seen.insert m
      stack := stack ++ g.getD m #[]
  return seen

/-- Modules that `a` loses if its direct import of `b` is deleted. -/
def exclusiveModules (g : ImportGraph) (a b : Name) : NameSet :=
  let others := importClosure g ((g.getD a #[]).filter (· != b))
  (importClosure g #[b]).filter (!others.contains ·)

/-- The upward edges of `g` under a layer function, sorted. -/
def upwardEdges (g : ImportGraph) (layer : Name → Option Nat) : Array (Name × Name) :=
  let es := g.fold (init := #[]) fun acc a imps =>
    imps.foldl (init := acc) fun acc b =>
      match layer a, layer b with
      | some la, some lb => if la < lb then acc.push (a, b) else acc
      | _, _ => acc
  es.qsort fun x y => toString x.1 < toString y.1 ||
    (toString x.1 == toString y.1 && toString x.2 < toString y.2)

/-- Declaring module of a constant (`none` for constants of the current file). -/
def moduleOf? (env : Environment) (c : Name) : Option Name :=
  (env.getModuleIdxFor? c).bind fun i => env.header.moduleNames[i.toNat]?

/-- The constants a module declares, auxiliary constants included. -/
def moduleConsts (env : Environment) (m : Name) : Array Name :=
  match env.getModuleIdx? m with
  | some i => (env.header.moduleData[i.toNat]?.map (·.constNames)).getD #[]
  | none => #[]

/-- Constants named by a constant's type and value. `typesOnly` is a mutant switch for the
controls: it reads the type alone. -/
def usedConsts (env : Environment) (typesOnly : Bool) (c : Name) : Array Name :=
  match env.find? c with
  | none => #[]
  | some ci =>
    let s := if typesOnly then ci.type.getUsedConstantsAsSet else ci.getUsedConstantsAsSet
    s.foldl (init := #[]) fun acc n => acc.push n

/-- The declaration a constant belongs to: a constructor, recursor, auxiliary recursor,
`noConfusion` constant or projection goes to its type; a constant without a recorded
declaration range goes to the nearest prefix declared in the same module. -/
partial def rootDecl (c : Name) : CoreM Name := do
  let env ← getEnv
  let up (p : Name) : CoreM Name :=
    if !p.isAnonymous && env.contains p && moduleOf? env p == moduleOf? env c then rootDecl p
    else return c
  match env.find? c with
  | some (.ctorInfo v) => rootDecl v.induct
  | some (.recInfo _) => up c.getPrefix
  | _ =>
    if isAuxRecursor env c || isNoConfusion env c || (env.getProjectionFnInfo? c).isSome then
      up c.getPrefix
    else if (← findDeclarationRangesCore? c).isSome then return c
    else up c.getPrefix

/-- Source lines of a declaration's recorded range (0 if none is recorded). -/
def declLines (n : Name) : CoreM Nat := do
  match ← findDeclarationRangesCore? n with
  | some r => return r.range.endPos.line - r.range.pos.line + 1
  | none => return 0

/-- Sorted, deduplicated rendering of a list of names. -/
def sortedStrings (xs : Array Name) : Array String :=
  let s : Std.HashSet String := xs.foldl (init := {}) fun acc n => acc.insert (toString n)
  s.toArray.qsort (· < ·)

/-- One use across an edge: constant `user` of the source module names constant `used`. -/
structure Crossing where
  /-- The using constant, declared in the source module (or in a downstream module). -/
  user : Name
  /-- The used constant, declared in an exclusive module. -/
  used : Name
  /-- The declaring module of `used`. -/
  usedModule : Name

/-- Every use, by a constant of module `m`, of a constant declared in a module of `lost`.
`targetOnly := some b` is a mutant switch for the controls: it keeps only constants declared
in `b` itself. -/
def crossings (env : Environment) (typesOnly : Bool) (targetOnly : Option Name)
    (m : Name) (lost : NameSet) : Array Crossing := Id.run do
  let mut out := #[]
  for c in moduleConsts env m do
    for u in usedConsts env typesOnly c do
      if let some um := moduleOf? env u then
        if lost.contains um && (targetOnly.all (· == um)) then
          out := out.push { user := c, used := u, usedModule := um }
  return out

/-- Dependency closure of `seeds`, followed only through constants whose declaring module
satisfies `inScope`; the result contains exactly the in-scope constants reached. -/
def moveClosure (env : Environment) (seeds : Array Name) (inScope : Name → Bool) :
    NameSet := Id.run do
  let mut seen : NameSet := {}
  let mut stack := seeds
  while !stack.isEmpty do
    let c := stack.back!
    stack := stack.pop
    let ok := (moduleOf? env c).any inScope
    if ok && !seen.contains c then
      seen := seen.insert c
      stack := stack ++ usedConsts env false c
  return seen

/-- Group constants by `rootDecl`, sorted. -/
def roots (cs : Array Name) : CoreM (Array Name) := do
  let mut s : NameSet := {}
  for c in cs do s := s.insert (← rootDecl c)
  let arr := s.foldl (init := #[]) fun acc n => acc.push n
  return arr.qsort fun x y => toString x < toString y

/-- Modules that import `a` transitively (not `a` itself), from the reversed graph. -/
def importerCone (g : ImportGraph) (a : Name) : NameSet := Id.run do
  let rev : Std.HashMap Name (Array Name) := g.fold (init := {}) fun acc m imps =>
    imps.foldl (init := acc) fun acc i => acc.insert i ((acc.getD i #[]).push m)
  let mut seen : NameSet := {}
  let mut stack := rev.getD a #[]
  while !stack.isEmpty do
    let m := stack.back!
    stack := stack.pop
    unless seen.contains m do
      seen := seen.insert m
      stack := stack ++ rev.getD m #[]
  return seen

/-- Json for an optional layer. -/
def layerJson (l : Option Nat) : Json := match l with
  | some n => toJson n
  | none => Json.null

/-- Strict comparison of an optional layer with a layer (`none` is never above). -/
def above (l : Option Nat) (base : Nat) : Bool := l.any (· > base)

/-- Strict comparison of an optional layer with a layer (`none` is never below). -/
def below (l : Option Nat) (base : Nat) : Bool := l.any (· < base)

/-- One source-level reference from a module's `.ilean`: the constant, its declaring module, the
1-based line, and the context Lean recorded (`declaration`, `example`, `check`, or `command` for
a reference outside any declaration, such as an assertion command). -/
structure SourceRef where
  /-- The referenced constant. -/
  const : Name
  /-- Its declaring module, as recorded in the `.ilean`. -/
  module : Name
  /-- 1-based source line of the reference. -/
  line : Nat
  /-- Context of the reference. -/
  context : String

/-- Every constant reference in the source of module `m`, read from the `.ilean` file next to
its `.olean` (found on the search path). Unlike the kernel-term scan this sees references in
`example`, `#check` and other commands, and references that elaboration discarded; it does not
see constants that elaboration inserted without a written name (instances, coercions). -/
def ileanRefs (m : Name) : IO (Array SourceRef) := do
  let path := (← findOLean m).withExtension "ilean"
  let j ← IO.ofExcept (Json.parse (← IO.FS.readFile path))
  let refs ← IO.ofExcept ((← IO.ofExcept (j.getObjVal? "references")).getObj?)
  let mut out := #[]
  for ⟨k, v⟩ in refs.toArray do
    let some c := ((← IO.ofExcept (Json.parse k)).getObjVal? "c").toOption | continue
    let n ← IO.ofExcept (c.getObjValAs? String "n")
    let md ← IO.ofExcept (c.getObjValAs? String "m")
    for u in ← IO.ofExcept (v.getObjValAs? (Array Json) "usages") do
      let arr ← IO.ofExcept u.getArr?
      let l ← IO.ofExcept ((arr[0]?.getD Json.null).getNat?)
      let ctx := match arr[4]?.bind (·.getStr?.toOption) with
        | none => "command"
        | some p =>
          if p.endsWith "_example" then "example"
          else if p.endsWith "_check" then "check"
          else "declaration"
      out := out.push { const := n.toName, module := md.toName, line := l + 1, context := ctx }
  return out

/-- Source references of module `m` into the modules of `lost`, grouped by constant:
`[{const, module, layer, contexts, lines}]`, sorted by constant. -/
def sourceCrossing (layer : Name → Option Nat) (m : Name) (lost : NameSet) :
    CoreM (Array Json) := do
  let rs := (← ileanRefs m).filter (lost.contains ·.module)
  let mut out := #[]
  for c in sortedStrings (rs.map (·.const)) do
    let mine := rs.filter (toString ·.const == c)
    let md := (mine[0]?.map (·.module)).getD .anonymous
    let ctxs : Std.HashSet String := mine.foldl (init := {}) fun acc r => acc.insert r.context
    out := out.push <| Json.mkObj
      [("const", toJson c), ("module", toJson (toString md)), ("layer", layerJson (layer md)),
       ("contexts", toJson (ctxs.toArray.qsort (· < ·)).toList),
       ("lines", toJson ((mine.map (·.line)).qsort (· < ·)).toList)]
  return out


/-- Sum of `declLines` over a list of declarations. -/
def sumLines (ds : Array Name) : CoreM Nat :=
  ds.foldlM (init := 0) fun acc d => return acc + (← declLines d)

/-- The census of one edge `a → b`, as JSON (see the module docstring for each field). -/
def edgeReport (g : ImportGraph) (layer : Name → Option Nat) (a b : Name) :
    CoreM Json := do
  let env ← getEnv
  let la := (layer a).getD 0
  let lb := (layer b).getD 0
  let inHeader := (g.getD a #[]).contains b
  let excl := exclusiveModules g a b
  let exclList := excl.foldl (init := #[]) fun acc m => acc.push m
  let exclLayered := exclList.filter fun m => (layer m).isSome
  let srcRoots ← roots (moduleConsts env a)
  let xs := crossings env false none a excl
  -- crossing constants grouped by declaration, with their users in `a`
  let usedRoots ← roots (xs.map (·.used))
  let mut crossingJ : Array Json := #[]
  let mut upSeeds : Array Name := #[]
  let mut lowModules : Array Name := #[]
  for r in usedRoots do
    let mine ← xs.filterM fun x => return (← rootDecl x.used) == r
    let m := (moduleOf? env r).getD .anonymous
    let users ← roots (mine.map (·.user))
    if above (layer m) la then upSeeds := upSeeds ++ mine.map (·.used)
    else lowModules := lowModules.push m
    crossingJ := crossingJ.push <| Json.mkObj
      [("decl", toJson (toString r)), ("module", toJson (toString m)),
       ("layer", layerJson (layer m)), ("lines", toJson (← declLines r)),
       ("usedBy", toJson ((users.map toString).toList))]
  let touched ← roots (xs.map (·.user))
  -- source-level references (declarations and commands alike), from the `.ilean`
  let srcX ← sourceCrossing layer a excl
  let ctxOf (j : Json) : Array String :=
    ((j.getObjValAs? (Array String) "contexts").toOption).getD #[]
  let srcDeclRefs := srcX.filter fun j => (ctxOf j).contains "declaration"
  let srcCmdOnly := srcX.filter fun j => !(ctxOf j).contains "declaration"
  -- constants declared in `b` itself that `a` names, exclusive or not
  let inB ← roots ((crossings env false none a ((∅ : NameSet).insert b)).map (·.used))
  -- push-down move set
  let mv := moveClosure env upSeeds fun m => above (layer m) la
  let mvArr := mv.foldl (init := #[]) fun acc n => acc.push n
  let mvRoots ← roots mvArr
  let mvModules := sortedStrings (mvRoots.filterMap (moduleOf? env))
  let tgtRoots ← roots (moduleConsts env b)
  -- downstream reliance
  let g' := g.insert a ((g.getD a #[]).filter (· != b))
  let cone := importerCone g a
  let mut downJ : Array Json := #[]
  let mut losing : Array Name := #[]
  let mut downSeeds : Array Name := #[]
  let mut minL := la
  for d in sortedStrings (cone.foldl (init := #[]) fun acc n => acc.push n) do
    let dn := d.toName
    let old := importClosure g #[dn]
    let new := importClosure g' #[dn]
    let lost := old.filter (!new.contains ·)
    if lost.isEmpty then continue
    losing := losing.push dn
    let ds := crossings env false none dn lost
    let dsrc ← sourceCrossing layer dn lost
    if ds.isEmpty && dsrc.isEmpty then continue
    let ld := layer dn
    let up := (ds.filter fun x => ld.any fun l => above (layer x.usedModule) l).map (·.used)
    if !up.isEmpty then
      downSeeds := downSeeds ++ up
      minL := min minL (ld.getD la)
    downJ := downJ.push <| Json.mkObj
      [("module", toJson d), ("layer", layerJson ld),
       ("uses", toJson (((← roots (ds.map (·.used))).map toString).toList)),
       ("usesAboveOwnLayer", toJson (((← roots up).map toString).toList)),
       ("sourceRefs", toJson dsrc.toList)]
  let mvx := moveClosure env (upSeeds ++ downSeeds) fun m => above (layer m) minL
  let mvxRoots ← roots (mvx.foldl (init := #[]) fun acc n => acc.push n)
  -- lift `a` up to `b`'s layer; sink `b` down to `a`'s layer
  let importersOf (m : Name) := g.fold (init := #[]) fun acc x imps =>
    if imps.contains m then acc.push x else acc
  let direct := importersOf a
  let blocking := direct.filter fun m => below (layer m) lb
  let coneBelow := cone.foldl (init := #[]) fun acc m =>
    if below (layer m) lb then acc.push m else acc
  let sinkBlockers := (g.getD b #[]).filter fun m => above (layer m) la
  let verdict :=
    if excl.isEmpty then "redundant"
    else if xs.isEmpty && srcX.isEmpty && downJ.isEmpty then "nothing-crosses"
    else if xs.isEmpty && srcDeclRefs.isEmpty && downJ.isEmpty then "commands-only"
    else if upSeeds.isEmpty && downSeeds.isEmpty &&
        !(srcX.any fun j => above (((j.getObjValAs? Nat "layer").toOption)) la) then
      "retarget-only"
    else "upward-constants-cross"
  return Json.mkObj
    [("from", toJson (toString a)), ("to", toJson (toString b)),
     ("fromLayer", toJson la), ("toLayer", toJson lb), ("inOleanHeader", toJson inHeader),
     ("verdict", toJson verdict),
     ("exclusiveModules", toJson exclList.size),
     ("exclusiveLayeredModules", toJson (sortedStrings exclLayered).toList),
     ("crossingDecls", toJson crossingJ.toList),
     ("crossingConstCount", toJson (sortedStrings (xs.map (·.used))).size),
     ("sourceRefsInDeclarations", toJson srcDeclRefs.toList),
     ("sourceRefsInCommandsOnly", toJson srcCmdOnly.toList),
     ("retargetModules", toJson (sortedStrings lowModules).toList),
     ("declsOfTargetNamed", toJson ((inB.map toString).toList)),
     ("sourceDeclsTouched", toJson touched.size),
     ("sourceDeclsTotal", toJson srcRoots.size),
     ("targetDeclsTotal", toJson tgtRoots.size),
     ("targetDeclLines", toJson (← sumLines tgtRoots)),
     ("moveSet", Json.mkObj
        [("decls", toJson ((mvRoots.map toString).toList)), ("declCount", toJson mvRoots.size),
         ("constCount", toJson mvArr.size), ("lines", toJson (← sumLines mvRoots)),
         ("modules", toJson mvModules.toList)]),
     ("moveSetWithDownstream", Json.mkObj
        [("declCount", toJson mvxRoots.size), ("lines", toJson (← sumLines mvxRoots)),
         ("extraDecls", toJson ((mvxRoots.filter (!mvRoots.contains ·)).map toString).toList),
         ("scopeAboveLayer", toJson minL)]),
     ("downstream", toJson downJ.toList),
     ("downstreamLosingModules", toJson (sortedStrings losing).toList),
     ("lift", Json.mkObj
        [("directImporters", toJson (sortedStrings direct).toList),
         ("directImportersBelowTarget", toJson (sortedStrings blocking).toList),
         ("cone", toJson cone.size), ("coneBelowTarget", toJson coneBelow.size)]),
     ("sink", Json.mkObj
        [("targetDirectImports", toJson (g.getD b #[]).size),
         ("targetImportsAboveSource", toJson (sortedStrings sinkBlockers).toList),
         ("targetDirectImporters", toJson (sortedStrings (importersOf b)).toList)])]

/-- Everything module `a` uses from modules above its own layer, through any import: the
declarations its kernel terms name there, its source references there, and the move set of the
former (what would have to move below `a`'s layer for `a` to have no upward dependency at all,
whichever edge carries it). -/
def moduleReport (layer : Name → Option Nat) (a : Name) : CoreM Json := do
  let env ← getEnv
  let la := (layer a).getD 0
  let mut named : Array Name := #[]
  for c in moduleConsts env a do
    for u in usedConsts env false c do
      if above ((moduleOf? env u).bind layer) la then named := named.push u
  let namedRoots ← roots named
  let src := (← ileanRefs a).filter fun r => above (layer r.module) la
  let mv := moveClosure env named fun m => above (layer m) la
  let mvRoots ← roots (mv.foldl (init := #[]) fun acc n => acc.push n)
  return Json.mkObj
    [("module", toJson (toString a)), ("layer", toJson la),
     ("namedAbove", toJson ((namedRoots.map toString).toList)),
     ("namedAboveModules", toJson (sortedStrings (namedRoots.filterMap (moduleOf? env))).toList),
     ("sourceRefsAbove", toJson (sortedStrings (src.map (·.const))).toList),
     ("moveSet", Json.mkObj
        [("declCount", toJson mvRoots.size), ("lines", toJson (← sumLines mvRoots)),
         ("decls", toJson ((mvRoots.map toString).toList)),
         ("modules", toJson (sortedStrings (mvRoots.filterMap (moduleOf? env))).toList)])]

/-- The upward edges listed in `.architecture-layers-baseline.json` (`upward_edges`), sorted
like `upwardEdges`. Fails if the file is missing, unparsable or lists no edge. -/
def readBaselineEdges (path : System.FilePath) : IO (Array (Name × Name)) := do
  let j ← IO.ofExcept (Json.parse (← IO.FS.readFile path))
  let arr ← IO.ofExcept (j.getObjValAs? (Array (Array String)) "upward_edges")
  let es ← arr.mapM fun e => match e with
    | #[x, y] => pure (x.toName, y.toName)
    | _ => throw (IO.userError s!"{path}: malformed edge {e}")
  if es.isEmpty then throw (IO.userError s!"{path}: no upward edge listed")
  return es.qsort fun x y => toString x.1 < toString y.1 ||
    (toString x.1 == toString y.1 && toString x.2 < toString y.2)

/-- Throw unless two edge lists are equal, naming every edge in one and not the other. -/
def checkEdgesMatch (live base : Array (Name × Name)) : CoreM Unit := do
  let onlyLive := live.filter (!base.contains ·)
  let onlyBase := base.filter (!live.contains ·)
  let render (es : Array (Name × Name)) : String :=
    if es.isEmpty then "\n  (none)" else
      String.join (es.toList.map fun (x, y) => s!"\n  {x} -> {y}")
  unless onlyLive.isEmpty && onlyBase.isEmpty && live.size == base.size do
    throwError "edge sets differ\nonly in the olean headers:{render onlyLive}\n\
      only in the baseline:{render onlyBase}"

/-- Index of the constants declared in some modules, by last string component. -/
def lastComponentIndex (env : Environment) (mods : Array Name) :
    Std.HashMap String (Array Name) :=
  mods.foldl (init := {}) fun idx m =>
    (moduleConsts env m).foldl (init := idx) fun idx c =>
      match c with
      | .str _ s => idx.insert s ((idx.getD s #[]).push c)
      | _ => idx

/-- Indexed constants whose name ends with `w` component-wise; if there are none, the same for
`w`'s prefix (an elaboration error on `h.comp` reports the name `h.comp`). -/
partial def resolveWritten (idx : Std.HashMap String (Array Name)) (w : Name) : Array Name :=
  let hits := match w with
    | .str _ s => (idx.getD s #[]).filter (w.isSuffixOf ·)
    | _ => #[]
  if hits.isEmpty && !w.getPrefix.isAnonymous then resolveWritten idx w.getPrefix else hits

/-- Cross-check of one failed deletion trial: source module `a` compiled without its imports
`bs`. `errs` are the trial's unknown names with their line in `a`'s source at the base commit.
Each name is classified: `crossing` (declared in a module the deletion removes, and its
declaration is in the census crossing set), `crossing-not-in-terms` (declared in a removed
module, error inside a declaration of `a`, declaration not in the crossing set: a source-level
dependency the kernel terms do not show), `command-level` (declared in a removed module, error
outside every declaration range of `a`: an `example`, `#check` or assertion), `cascade`
(declared in `a` itself: a declaration of `a` that failed because of an earlier error),
`namespace` (no constant, but a namespace of that name exists, e.g. `open X`), `unresolved`. -/
def trialCheck (g : ImportGraph) (a : Name) (bs : Array Name)
    (errs : Array (Name × Option Nat)) : CoreM Json := do
  let env ← getEnv
  let g' := g.insert a ((g.getD a #[]).filter (!bs.contains ·))
  let after := importClosure g' #[a]
  let excl := (importClosure g #[a]).filter (!after.contains ·)
  let exclArr := excl.foldl (init := #[]) fun acc m => acc.push m
  let crossRoots ← roots ((crossings env false none a excl).map (·.used))
  let idxX := lastComponentIndex env exclArr
  let idxA := lastComponentIndex env #[a]
  let mut ranges : Array (Nat × Nat) := #[]
  for r in ← roots (moduleConsts env a) do
    if let some dr ← findDeclarationRangesCore? r then
      ranges := ranges.push (dr.range.pos.line, dr.range.endPos.line)
  let inDecl (l : Option Nat) : Bool :=
    l.any fun l => ranges.any fun (p, q) => p ≤ l && l ≤ q
  let mut items : Array Json := #[]
  let mut counts : Std.HashMap String Nat := {}
  let mut seen : NameSet := {}
  for (w, line) in errs do
    let hx := resolveWritten idxX w
    let rs ← roots hx
    let cls :=
      if !hx.isEmpty then
        if rs.any crossRoots.contains then "crossing"
        else if inDecl line then "crossing-not-in-terms"
        else "command-level"
      else if !(resolveWritten idxA w).isEmpty then "cascade"
      else if env.isNamespace w then "namespace"
      else "unresolved"
    for r in rs do
      if crossRoots.contains r then seen := seen.insert r
    counts := counts.insert cls (counts.getD cls 0 + 1)
    if cls != "cascade" then
      items := items.push <| Json.mkObj
        [("name", toJson (toString w)), ("line", toJson line), ("class", toJson cls),
         ("resolvesTo", toJson (sortedStrings rs).toList)]
  let notSeen := crossRoots.filter (!seen.contains ·)
  let countJ := (counts.toArray.qsort (fun x y => x.1 < y.1)).toList.map
    fun (k, v) => (k, toJson v)
  return Json.mkObj
    [("source", toJson (toString a)), ("deleted", toJson ((bs.map toString).toList)),
     ("classCounts", Json.mkObj countJ), ("nonCascade", toJson items.toList),
     ("crossingDecls", toJson crossRoots.size),
     ("crossingDeclsNotNamedByAnError", toJson ((notSeen.map toString).toList))]

/-- `trialCheck` for every failed trial recorded in a `heal-trial.py` results file, skipping the
harness controls (ids starting with `T0`), in the file's key order. -/
def trialChecks (g : ImportGraph) (path : System.FilePath) : CoreM (Array (String × Json)) := do
  let j ← IO.ofExcept (Json.parse (← IO.FS.readFile path))
  let mut out := #[]
  for ⟨tid, t⟩ in (← IO.ofExcept j.getObj?).toArray do
    if tid.startsWith "T0" then continue
    unless (t.getObjValAs? String "observed").toOption == some "fail" do continue
    let src ← IO.ofExcept (t.getObjValAs? String "source")
    let dels ← IO.ofExcept (t.getObjValAs? (Array String) "deleted_imports")
    let errs ← IO.ofExcept (t.getObjValAs? (Array Json) "errors")
    let named := errs.filterMap fun e =>
      (e.getObjValAs? String "name").toOption.map fun n =>
        (n.toName, (e.getObjValAs? Nat "orig_line").toOption)
    out := out.push (tid, ← trialCheck g src.toName (dels.map (·.toName)) named)
  return out

end PhysProofMeta.UpwardEdgeCensus
