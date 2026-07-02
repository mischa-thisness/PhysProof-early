# Session 187 — 2026-04-12

## Goal
Get PhysProof Studio live and refactor `GapCorrectnessStructure` for faster iteration. Parallel agent session with build optimization focus.

**Outcome:** 0 sorrys proved. Studio brought live at localhost:8080. `GapCorrectnessStructure` split into 3 files yielding 300x faster iteration builds.

## What we proved
- PhysProof Studio live — fixed katex import map, .lake directory skip in file watcher, null deserialization, UAT passing
- `GapCorrectnessStructure` refactor: split 2242-line file into 3 files (`GapCorrectnessStructure.lean`, `GapCorrectnessStructureNative.lean`, `GapCorrectnessStructureScanChecks.lean`)

## What we advanced but didn't complete
- Studio graph visualization needs visual tuning (node layout, edge rendering, cluster grouping)
- `ScanChecks` file still has long build time (~16 min) due to `native_decide` computational proofs

## What worked / what didn't
- **File splitting worked dramatically**: 2242 lines -> 3 files, build iteration dropped from ~25 min to ~5 sec for non-computational changes
- **Parallel agents without worktree isolation FAILED**: 9 concurrent `ScanChecks` compilations (16 min each) from agents editing in the shared worktree. Each edit invalidated `.olean` cache, each `lake build` spawned fresh compilation. Lake doesn't lock — got N concurrent compilations of the same `.olean`.
- **Lesson learned**: Agents editing Lean files MUST use `isolation: "worktree"`. Added to CLAUDE.md as hard rule.

## Proof patterns discovered
- **`native_decide` splitting**: Computational proofs (`native_decide` on large case analysis) should be isolated in separate files to avoid cache invalidation from unrelated edits. `ScanChecks.lean` exists solely for this purpose.

## Difficulty calibration
- No sorrys attempted this session — pure infrastructure

## Formalization insights
- Lake's build system has no concurrency control on `.olean` generation. Multiple `lake build` processes racing on the same target produce redundant work, not errors — but the 9x slowdown is catastrophic for parallel sessions.
- The 300x iteration speedup from file splitting demonstrates that Lean's incremental compilation is file-granular, not declaration-granular. Architecture decisions (file boundaries) directly determine proof velocity.

## In plain language
Think of one giant laminated recipe sheet: change a single recipe and you have to reprint the whole sheet. This session cut the sheet into separate recipe cards, so editing a quick recipe no longer forces a reprint of everything, and it moved the one dish that takes sixteen minutes to bake (the heavy computational proofs) onto its own card, so tweaking anything else stops re-baking it. The trap they hit: when several cooks all grabbed the shared cards and started baking that slow dish at the same time, with no ticket system to hold them back, the kitchen ran nine identical bakes instead of one.
Analogy confidence: 80/100
