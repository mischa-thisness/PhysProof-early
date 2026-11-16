/-
Copyright (c) 2026 PhysProof contributors. Released under CC0 1.0 as described in LICENSE.
Authors: Claude Code worker (Opus 5.5), session 1061 loop, 2026-11-15
-/
import PhysProof.Physics.QFT.HKClustering.WightmanFreeRealization
import PhysProof.Validation.TheoPhysEvalClaude.PiSeries
import PhysProof.Foundations.Metatheory.SheafOfSorries

/-!
# META measurement: a bounded semantic restatement sweep

This is a dated measurement at base `b5e30e24c`. Its only gate is that it reaches the three
flagged declarations and reports none of them. It counts theorems where a `Prop` hypothesis is
definitionally equal to the conclusion. The hypothesis/conclusion comparison (`isDefEq`) runs at
reducible transparency. The binder telescope is opened by `forallTelescopeReducing` at the ambient
default transparency, so the sweep is not reducible-only from start to finish. A variant that also
opens the telescope at reducible transparency (`withReducible <| forallTelescopeReducing ...`)
gave the same scan count (4985) and the same single hit (`evidence/lean-SweepAllReducible.out`).
The scope is every PhysProof
theorem in the import closure of the three modules above: modules under `PhysProof`, non-internal
user-facing names, private theorems included. It does not cover the whole tree.

The sweep shares no code with `scripts/tautology-audit.py`. It shows what a semantic instrument
sees next to the string matcher:
* it does not report the three string-matcher "high" findings (`hasGap_of_le`, `hasGap_of_le'`,
  `rising_eq_ascPochhammer`);
* it reports one theorem the string matcher misses,
  `OSReconstructionWithMassGapProperty.gap_pos` (`Reconstruction.lean:1969`). There the
  hypothesis is the implicit binder `{hΔ : 0 < Δ}`, the conclusion is `0 < Δ`, and the proof is
  `hΔ`. The string matcher's hypothesis regex only reads parenthesised binders, so braces hide it.
  The theorem's docstring discloses this ("Trivially extracted from the input `hΔ`"), and
  `.sorry-db` has no entry for it, so it is not in any done count.

The sweep proves no theorem. Its output is recorded in `evidence/lean-SemanticSweep.out`. It does
not claim that the rest of the tree is free of restatements.
-/

open Lean Meta Elab Command

namespace PhysProof.IntegrityWave1.Sweep

/-- Hypotheses of `ci` whose type is definitionally equal to its conclusion at reducible
transparency. The binders are opened at the ambient (default) transparency. -/
def restatedHypothesesReducible (ci : ConstantInfo) : MetaM (Array Name) := do
  forallTelescopeReducing ci.type fun xs concl => withReducible do
    let mut hits := #[]
    for x in xs do
      let t ← inferType x
      if ← isProp t then
        if ← isDefEq t concl then
          hits := hits.push (← x.fvarId!.getUserName)
    return hits

/-- The three declarations the string matcher flagged, by user-facing name. The sweep must
reach them (the private one included). -/
def flagged : List Name :=
  [`PhysProof.hasGap_of_le, `PhysProof.WightmanTie.hasGap_of_le',
   `PhysProof.Validation.TheoPhysEvalClaude.PiSeries.rising_eq_ascPochhammer]

run_meta do
  let env ← getEnv
  let mut scanned : Nat := 0
  let mut reached : List Name := []
  let mut found : Array (Name × Name × Array Name) := #[]
  for (n, ci) in env.constants.toList do
    let .thmInfo _ := ci | continue
    let some idx := env.getModuleIdxFor? n | continue
    let mod := env.header.moduleNames[idx.toNat]!
    unless (`PhysProof).isPrefixOf mod do continue
    -- Private theorems are scanned under their user-facing name.
    let user := (privateToUserName? n).getD n
    if user.isInternalDetail then continue
    scanned := scanned + 1
    if flagged.contains user then reached := user :: reached
    let hits ← try restatedHypothesesReducible ci catch _ => pure #[]
    unless hits.isEmpty do found := found.push (mod, user, hits)
  logInfo m!"scanned {scanned} PhysProof theorems in the import closure; hits {found.size}"
  for (m, n, h) in found do
    logInfo m!"hit: {m} :: {n} :: restated hypotheses {h}"
  for f in flagged do
    unless reached.contains f do throwError "sweep did not reach {f}"
    if found.any (·.2.1 == f) then throwError "sweep reports {f}"
  logInfo m!"reached all three string-matcher findings, none is a hit: {flagged}"

end PhysProof.IntegrityWave1.Sweep
