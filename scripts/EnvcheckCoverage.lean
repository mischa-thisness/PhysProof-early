import LeanChecker

/- Read compiled import edges, including private module parts, without loading
   an Environment. Replay mode delegates exact modules to the bundled
   `replayFromImports` across bounded strided worker tasks (`PHYSPROOF_ENVCHECK_WORKERS`,
   default 1, max 64) for safe non-partial declarations.
   Imported environments are trusted, as in
   the legacy project-only replay; this is not strict axiom certification.
   `envcheck.sh` verifies module-list bytes and the complete returned census. -/

open Lean

@[noinline] unsafe def printHeader (module : Name) : IO (Array CompactedRegion) := do
  let file ← findOLean module
  let first ← CompactedRegion.read (α := ModuleData) file #[]
  let mut parts := #[first]
  let mut files := #[file.toString]
  for level in [OLeanLevel.server, OLeanLevel.private] do
    let part := level.adjustFileName file
    let partExists ← part.pathExists
    if first.1.isModule then
      unless partExists do throw <| IO.userError s!"missing module part: {part}"
      let data ← CompactedRegion.read (α := ModuleData) part (parts.map Prod.snd)
      parts := parts.push data
      files := files.push part.toString
    else if partExists then
      throw <| IO.userError s!"unexpected split part for legacy module: {part}"
  let mut imports : Array String := #[]
  for (data, _) in parts do
    for imp in data.imports do
      if !imports.contains imp.module.toString then
        imports := imports.push imp.module.toString
  IO.println <| Json.compress <| Json.mkObj [
    ("module", toJson module.toString),
    ("path", toJson file.toString),
    ("is_module", toJson first.1.isModule),
    ("parts", toJson files),
    ("imports", toJson imports)]
  -- Only region handles leave this function; imported values are no longer
  -- reachable when main frees the regions in reverse dependency order.
  return parts.map Prod.snd

unsafe def envcheckAction : IO Unit := do
  let some action ← IO.getEnv "PHYSPROOF_ENVCHECK_ACTION" | return
  let some listPath ← IO.getEnv "PHYSPROOF_ENVCHECK_MODULE_LIST" |
    throw <| IO.userError "missing compiled module list path"
  let args := (← IO.FS.readFile listPath).splitOn "\n" |>.filter (!·.isEmpty)
  if args.isEmpty then throw <| IO.userError "empty compiled module list"
  initSearchPath (← findSysroot)
  let some trustedLib ← IO.getEnv "PHYSPROOF_ENVCHECK_TOOLCHAIN_LIB" |
    throw <| IO.userError "missing trusted checker library directory"
  for name in ["LeanChecker", "Lean.Replay"] do
    let actual ← IO.FS.realPath (← findOLean name.toName)
    let expected ← IO.FS.realPath
      (System.FilePath.mk trustedLib / (name.replace "." "/" ++ ".olean"))
    unless actual == expected do
      throw <| IO.userError s!"shadowed checker library: {name}: {actual}"
  -- Pre-warm `Lean.oleanRootCacheRef` with heap-allocated root `Name`s for every
  -- top-level entry in `searchPathRef`. Without this, `importModulesCore` calls
  -- `findOLean` with `Import.module` names backed by a `CompactedRegion`, and
  -- `replayFromImports` freeing that region leaves a dangling `Name` pointer in
  -- `oleanRootCacheRef` that segfaults `lean_name_eq` on subsequent modules.
  for dir in (← searchPathRef.get) do
    if (← dir.isDir) then
      for entry in (← dir.readDir) do
        let stem := (entry.fileName.dropSuffix ".olean").toString
        if !stem.isEmpty then
          try discard <| findOLean (Name.mkSimple stem) catch _ => pure ()
  match action with
  | "headers" =>
    for arg in args do
      let regions ← printHeader arg.toName
      regions.reverse.forM CompactedRegion.free
  | "replay" =>
    let arr := args.toArray
    let workersStr := (← IO.getEnv "PHYSPROOF_ENVCHECK_WORKERS").getD "1"
    let some numWorkers := workersStr.toNat? |
      throw <| IO.userError s!"invalid PHYSPROOF_ENVCHECK_WORKERS: {workersStr}"
    if numWorkers == 0 || numWorkers > 64 then
      throw <| IO.userError s!"invalid PHYSPROOF_ENVCHECK_WORKERS (must be 1..64): {workersStr}"
    -- Acknowledge only modules whose replay returned: each worker reports the
    -- names it actually replayed, and the union is printed from this thread
    -- (worker-task output escapes `lean --json` capture). Printing the input
    -- list instead would let a loop that skipped a module read as complete.
    let mut replayed : Array String := #[]
    -- The adapter attests which loop it ran and which worker started each
    -- module, in a file beside the module list, written whether the replay
    -- succeeds or fails. The envcheck receipt's worker count is the wrapper's
    -- input, which says nothing about the loop actually taken (third
    -- adversarial review, 2026-11-09).
    let started ← IO.mkRef (#[] : Array (String × Nat))
    let attestPath := (System.FilePath.mk listPath).parent.getD "." / "envcheck-adapter-loop.json"
    let attest (branch : String) : IO Unit := do
      let rows := (← started.get).map fun (m, w) =>
        Json.mkObj [("module", toJson m), ("worker", toJson w)]
      IO.FS.writeFile attestPath <| Json.compress <| Json.mkObj
        [("workers", toJson numWorkers), ("branch", toJson branch), ("started", Json.arr rows)]
    if numWorkers == 1 then
      try
        for arg in arr do
          started.modify (·.push (arg, 0))
          replayFromImports arg.toName
          replayed := replayed.push arg
      finally attest "single"
    else
      let mut workers : Array (Task (Except IO.Error (Array String))) := #[]
      for w in [0:numWorkers] do
        let t ← IO.asTask do
          let mut idx := w
          let mut done : Array String := #[]
          while h : idx < arr.size do
            started.modify (·.push (arr[idx], w))
            replayFromImports arr[idx].toName
            done := done.push arr[idx]
            idx := idx + numWorkers
          return done
        workers := workers.push t
      let mut failure : Option IO.Error := none
      for w in workers do
        match w.get with
        | .ok done => replayed := replayed ++ done
        | .error e => if failure.isNone then failure := some e
      attest "strided"
      if let some e := failure then throw e
    for name in replayed.qsort (· < ·) do
      IO.println <| Json.compress <| Json.mkObj [("replayed", toJson name)]
  | _ => throw <| IO.userError s!"unsupported envcheck action: {action}"

-- LeanChecker already defines `main`. A #eval entrypoint lets us reuse its
-- shipped implementation without redefining that constant or copying it.
-- Lean --json wraps captured stdout in information messages; the caller
-- validates those envelopes and treats all errors/warnings as failures.
#eval envcheckAction
