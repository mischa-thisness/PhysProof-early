import LeanChecker

/- Read compiled import edges, including private module parts, without loading
   an Environment. Replay mode delegates exact modules to the bundled
   `replayFromImports`, sequentially. Imported environments are trusted, as in
   the legacy project-only replay; this is not strict axiom certification.
   `envcheck.sh` verifies module-list bytes and the complete returned census. -/

open Lean

@[noinline] unsafe def printHeader (module : Name) : IO (Array CompactedRegion) := do
  let file ← findOLean module
  let mut files := #[file]
  for level in [OLeanLevel.server, OLeanLevel.private] do
    let part := level.adjustFileName file
    if ← part.pathExists then
      files := files.push part
  let parts ← readModuleDataParts files
  let mut imports : Array String := #[]
  for (data, _) in parts do
    for imp in data.imports do
      if !imports.contains imp.module.toString then
        imports := imports.push imp.module.toString
  IO.println <| Json.compress <| Json.mkObj [
    ("module", toJson module.toString),
    ("path", toJson file.toString),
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
  for arg in args do
    match action with
    | "headers" =>
      let regions ← printHeader arg.toName
      regions.reverse.forM CompactedRegion.free
    | "replay" =>
      replayFromImports arg.toName
      IO.println <| Json.compress <| Json.mkObj [("replayed", toJson arg)]
    | _ => throw <| IO.userError s!"unsupported envcheck action: {action}"

-- LeanChecker already defines `main`. A #eval entrypoint lets us reuse its
-- shipped implementation without redefining that constant or copying it.
-- Lean --json wraps captured stdout in information messages; the caller
-- validates those envelopes and treats all errors/warnings as failures.
#eval envcheckAction
