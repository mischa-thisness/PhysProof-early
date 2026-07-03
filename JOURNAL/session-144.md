# Session 144 — 2026-04-03 (Linter Activation + Nolint Tracking)

## Goal
Activate the `sorryInDef` and `barePropField` compile-time linters that were defined in session 130 but never enabled. Close the session 143 audit gap: any NEW sorry'd definition or bare Prop field now fails the build.

## What we proved
No Lean proofs this session — linter infrastructure work.

## What we advanced but didn't complete
All objectives completed.

## Session audit (21 dimensions)
- Build: clean (8319 jobs, 0 errors, 3 linters active)
- Sorry: 130 open, 507 done, 129 ready
- Vacuous: 43 declarations
- Axiom trace: 5 milestone theorems CLEAN
- Axiom contagion: 27 sorry'd defs, 41 downstream, 1 critical
- Signature drift: 2584 tracked, no drift
- Sorry docs: 159/175 (91%)
- `@[csimp]`: 1 compiler-trust, 71 `native_decide`
- `#lint`: 0 errors with 3 linters
- Import hygiene: 42 nuclear, 1 heavy, 0 dupes
- Full axiom audit: 7278 declarations, 122 sorry in proof, 0 false-done
- Environment replay: 0 errors
- Proof metrics: 3659 proved, avg depth 31
- Noncomputable: 395 (L1=0, L2=40, L3=355)
- Structure fields: 5 True placeholders
- Tautologies: 9 medium, 1 false-done
- Instance sorrys: 3 instances, 3 sorry'd fields
- Vacuous axioms: 4 structures, 6 bare Prop fields
- Citation lint: 125/169 (73%)
- Dashboard YAML lint: 135/140 valid
- Proof chain lint: 4 mismatches
- **Nolint audit: 72 suppressions registered, 0 new (NEW CHECK)**

## Sorry status changes
- No sorry status changes (infrastructure session)
- Scanner: 130 open, 507 done

## In plain language
This session installed two new inspection gates on the assembly line so the build now jams to a halt the instant anyone adds an unfinished part (a placeholder-filled definition) or a labeled-but-hollow box (a Prop field padded out with a trivial filler). Parts already on the line before the inspectors arrived were issued pre-approved exemption stickers, and a tally sheet records exactly how many stickers exist so any freshly-added one stands out as new debt rather than old. The catch discovered mid-work: each inspector only recognizes its exemption stickers at doorways where its rulebook has actually been posted, so twenty files had to have that rulebook pinned up before the gates would run at all.
Analogy confidence: 84/100

## What should happen next
1. **Parallel proof session on SpectralMeasure** — top 4 targets (norm_sq_stepApprox_diff_le, integralDomain_dense, stepApprox_convergence, cauchySeq_truncIntegrals), each unblocks 6
2. **`Connection.lean` medium targets** — `pathVelocity`, `parallelTransport_const_loop`
3. **Reduce nolint count** — prove sorry'd definitions to remove `@[nolint sorryInDef]` suppressions

## What worked / what didn't
- **Worked**: Enabling linters by suppressing known cases with `@[nolint]` — clean separation of "known debt" vs "new regressions"
- **Didn't work initially**: `@[nolint sorryInDef]` requires `import PhysProof.Linter` in each file because Lean's `@[nolint]` resolves the linter name at attribute-registration time, not at `#lint` time. Had to add imports to 20 files.
- **Didn't work**: 4 of 14 `sorryInDef` declarations were in different files than expected (`spectralPVM` in `PVMBridge` not `SpectralMeasure`, `OS_timeSemigroup` in `Reconstruction` not `OsterwalderSchrader`, `stringTension` in `LatticeGaugeTheory` not `ContinuumLimit`, `operatorLogTransferMatrix` in `MassGapFromLattice` not `TransferMatrix`). Required iterative build-fix cycles.
- **Worked**: `nolint-audit.sh` with registry-based drift detection — same pattern as `signature-registry.py`

## Proof patterns discovered
- **Linter import pattern**: Custom `@[env_linter]` linters defined in a separate file (`Linter.lean`) require explicit import in every file that uses `@[nolint]`. This is because `@[nolint]` resolves the linter name via `batteriesLinterExt.getState` which only sees imported environments.
- **Nolint registry pattern**: Snapshot current `@[nolint]` count → compare on each session → flag new suppressions. Same drift-detection approach as `signature-registry.py`.

## Difficulty calibration
- Enable linters: rated easy, actually medium — `@[nolint]` requires import, iterative discovery of file locations
- Add `@[nolint]` attrs: rated easy, actually easy — mechanical once files identified
- Nolint tracking script: rated easy, actually easy — simple grep + diff pattern
- Pipeline integration: rated easy, actually easy — same pattern as other integrity checks

## Literature
- Lean4 Batteries `@[env_linter]` and `@[nolint]` implementation in Batteries.Tactic.Lint.Basic
- `batteriesLinterExt` environment extension for linter registration

## Formalization vs. textbook
Lean's `#lint` framework has no warning-only mode — all findings are build errors. This forced us to suppress every known case before enabling the linter, unlike traditional linting tools (ESLint, pylint) that distinguish warnings from errors. A `#lint_warn` variant would be valuable upstream.

## Formalization insights
The `@[nolint]` resolution mechanism reveals Lean's environment model: attributes are resolved against the environment available at elaboration time, not at the final `#lint` invocation. This means a linter defined in file A can only be referenced by `@[nolint]` in file B if B imports A. This is sound (you can't suppress a linter you haven't declared) but surprising when the linter is only invoked from the root file.
