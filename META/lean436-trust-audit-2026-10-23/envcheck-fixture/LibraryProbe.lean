import LeanChecker

#eval do
  Lean.initSearchPath (← Lean.findSysroot)
  replayFromImports `PhysProof
  IO.println "bundled replayFromImports returned successfully"
