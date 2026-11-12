/- @dashboard
id: gap_corr_structure_scan_checks
label: BF Gap Correctness -- Scan Body Checks
phase: 0
difficulty: hard
blocks: gap_corr_structure
blockedBy: gap_corr_structure_native
desc: Exhaustive checks on the Brainfuck scan-body (cell10, full state, tape, wide tape across (c8, c9) cases), 18 of them still by native_decide, plus extraction theorems and loop infrastructure.
relevance: Final compile-cost shard. Exhaustively verifies the scan-body's effect on all tape cells over all (c8, c9) configurations, then packages the verification as reusable extraction theorems.
ref: GapDetector.lean lines 484-504
integrity: 100
findings: 0
contagion: 0
---
# GapCorrectnessStructureScanChecks

Exhaustive checks of the scan-body's tape behavior in all (c8, c9)
configurations: 25 by native_decide originally, 18 since sessions 904 and
2026-11-09 moved seven to the kernel (see the TRUST BASE banner below).
-/

/- NARRATIVE
This file contains the exhaustive checks (25 native_decide at the time, 18
now) that pin down the exact
tape behavior of the Brainfuck scan-loop body, one step before the full
loop iteration -- the load-bearing computational verification that the
logical-assembly proof in Structure can cite as a black box. The four
check families (Cell10, FullState, Tape, WideTape) cross four (c8, c9)
configurations to give the 16 exhaustive cases, plus nine supporting
extraction theorems that reformulate the raw byte-level checks as
structured claims about the scan body's effect on individual tape regions.
Splitting these checks out of Structure stops Lean from having to re-run
the ~16-min native_decide pass every time the human edits a tactic proof
elsewhere in the gap-correctness chain.
-/

/- PLAIN
Imagine certifying a tiny vending machine by feeding it every possible coin and writing down exactly which **indicator lights** change each time — doing this so exhaustively that you can afterward treat the machine as a sealed, trusted part. This file does that for one repeating step of a tiny program: it runs every relevant input against every starting configuration and records precisely how each numbered **memory cell** ends up, so the rest of the proof can cite that step as a black box without re-checking it.
confidence: 85
breaks: The vending-machine image undersells that this is an exhaustive machine-checked computation over all four (c8,c9) configurations (not spot-testing) and hides the ~16-min kernel-evaluation cost that motivated splitting the checks into their own file.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="36" cy="6" r="2.8" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="29" cy="9" r="2.8" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="43" cy="9" r="2.8" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="36" cy="13" r="2.8" fill="var(--text2)" stroke="var(--text2)"/>
  <rect x="28" y="16" width="16" height="5" rx="1.4" stroke="var(--text2)"/>
  <rect x="15" y="22" width="42" height="40" rx="4" stroke="var(--text2)"/>
  <circle cx="24" cy="47" r="3" stroke="var(--text2)"/>
  <circle cx="33" cy="47" r="3" stroke="var(--text2)"/>
  <circle cx="42" cy="47" r="3.4" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="51" cy="47" r="3" stroke="var(--text2)"/>
  <polyline points="55,56 61,63 72,50" stroke="var(--green)" stroke-width="2.6"/>
</svg>
-/

/- REFERENCES
PAPER: GapDetector.lean lines 484-504 (scan loop body)
-/

import PhysProof.Foundations.ItFromBit.GapCorrectnessStructureNative
import Mathlib.Util.AssertNoSorry

/- TRUST BASE — session 787
The prose in this file below describes the pre-s787 state, when these proofs were
discharged by `native_decide` (the COMPILED evaluator, which adds one generated
axiom per use). That history is left exactly as written, because it is true
history and rewriting it would be the same defect this pass exists to fix.

Current state (2026-11-09): 18 sites in this file keep `native_decide`. Session 904
converted four of the twenty-three described below to kernel `decide`, and on
2026-11-09 `phase6_on_scanResult_verified` moved to `decide +kernel` (about 15 ms).
The measurement that follows is s787's and was taken over all twenty-three. Kernel reduction
WAS attempted in s787 and measured as impractical HERE specifically: the module
ran past 37 minutes without completing, against this file's own recorded
~16-minute `native_decide` pass. Retained deliberately, with that measurement,
rather than on a slogan. 46 sites elsewhere in this subtree DID convert.

The old blanket justification — "the kernel cannot run a Brainfuck interpreter
over thousands of fuel steps" — was measured in s787 and is false below roughly
10^3 interpreter steps and true above roughly 10^6. It covered both sides with
one sentence, and in `GapCorrectnessComputation.lean` two sites out of twenty
carried a twenty-minute build that fell to seven seconds once they were
reverted. The underlying error was reading *fuel* as a step count; fuel is an
upper bound and these programs halt well before exhausting it.

`set_option maxRecDepth` (raised where needed) is TRUST-FREE: unlike
`native_decide` it adds no axiom. See docs/AXIOM-LEDGER.md section 3.
-/


-- s787: kernel `decide` needs more than the default 512 frames. This option is
-- TRUST-FREE: unlike the `native_decide` it replaces, it adds no axiom.
set_option maxRecDepth 100000

/-!
# GapCorrectnessStructureScanChecks: native_decide Scan Body Verifications

The computationally-verified scan body properties. Contains all 25
`native_decide` proofs for the scan body (cell10, full state, tape, wide tape
checks across c8/c9 cases), plus the extraction theorems and infrastructure
lemmas that depend on them. Split from `GapCorrectnessStructure.lean` so that
edits to the active proof targets don't trigger native recompilation (~16 min).

## Contents

- **scanBody** definition and all check functions
- **Cell10/FullState/Tape/WideTape checks** (4×4 = 16 `native_decide` proofs)
- **Extraction theorems**: `scanBody_postState_single`, `scanBody_wideTape_extract`
- **Loop infrastructure**: `bfRun_loop_step/exit`, `mkBitmapScanState`
- **Prefix/suffix decomposition**: `scanBodyPrefix_run`, `scanBody_eq_prefix_suffix`
- **Tape locality**: `bfExecOne_pointer_shift`, `bfRun_tape_far`
-/

set_option autoImplicit false

namespace PhysProof

/-! ### Scan loop termination and effect on cell 10

The scan loop reads 31 bytes. For each byte0 and each pair of c10
values (0 and 1), the scan loop on a state at cell 13 with counter=31
terminates within 10000 steps.

Key property: the scan loop's effect on cell 10 is captured by
cell10AfterScan (the foldl of cell10Update). -/

/-- The scan loop body (single iteration, without the outer loop wrapper). -/
def scanBody : List BFInstruction :=
  [.decrement, .moveLeft, .input,
   .loop [.loop [.decrement], .moveLeft, .moveLeft,
          .loop [.decrement], .increment, .moveRight, .moveRight],
   .moveRight]

/-- Check that one iteration of the scan body on mkBitmapScanState
produces a state where cell 10 = cell10Update c10 v,
for all counter values (1..31) and all byte values (0..255).
This check is for a fixed (c8, c9, c11) triple. -/
private def scanBody_cell10_check (c8 c9 c11 : UInt8) : Bool :=
  ([0, 1] : List Nat).all (fun c10 =>
    (List.range 31).all (fun cIdx =>
      (List.range 256).all (fun v =>
        let counter := (cIdx + 1).toUInt8
        let s : BFState :=
          { tape := fun j =>
              if j == 8 then c8 else if j == 9 then c9
              else if j == 10 then c10.toUInt8 else if j == 11 then c11
              else if j == 12 then 0 else if j == 13 then counter
              else 0,
            pointer := 13,
            inputBuf := [v.toUInt8],
            outputBuf := [] }
        match bfRun scanBody s 600 with
        | some s' => s'.tape 10 == cell10Update c10.toUInt8 v.toUInt8
        | none => false)))

/-- The cell 10 update check holds for all Phase 1-4 output (c8, c9) values. -/
private theorem scanBody_cell10_check_00 : scanBody_cell10_check 0 0 0 = true := by
  native_decide

private theorem scanBody_cell10_check_01 : scanBody_cell10_check 0 1 0 = true := by
  native_decide

private theorem scanBody_cell10_check_10 : scanBody_cell10_check 1 0 0 = true := by
  native_decide

private theorem scanBody_cell10_check_11 : scanBody_cell10_check 1 1 0 = true := by
  native_decide

/-- The cell 10 update model is correct for all Phase 1-4 output cell values. -/
private theorem scanBody_cell10_correct (c8 c9 : UInt8)
    (hc8 : c8 = 0 ∨ c8 = 1) (hc9 : c9 = 0 ∨ c9 = 1) :
    scanBody_cell10_check c8 c9 0 = true := by
  rcases hc8 with rfl | rfl <;> rcases hc9 with rfl | rfl
  · exact scanBody_cell10_check_00
  · exact scanBody_cell10_check_01
  · exact scanBody_cell10_check_10
  · exact scanBody_cell10_check_11

/-! ### Comprehensive scan body post-state verification

We verify the FULL post-state of one scan body iteration (not just cell 10).
This enables inductive composition over 31 iterations to prove the main theorem.

The check verifies: cells 8, 9 preserved, cell 10 updated via cell10Update,
cell 12 cleared, cell 13 decremented, pointer at 13, outputBuf empty. -/

/-- Comprehensive check: one scan body iteration preserves the full frame.
For all c10 in {0,1}, counter in 1..31, v in 0..255:
  bfRun scanBody (state with [v]) 600 = some s' where
  s'.tape 8 = c8, s'.tape 9 = c9, s'.tape 10 = cell10Update c10 v,
  s'.tape 12 = 0, s'.tape 13 = counter - 1, s'.pointer = 13, s'.outputBuf = []. -/
private def scanBody_fullCheck (c8 c9 : UInt8) : Bool :=
  ([0, 1] : List Nat).all (fun c10 =>
    (List.range 31).all (fun cIdx =>
      (List.range 256).all (fun v =>
        let counter := (cIdx + 1).toUInt8
        let s : BFState :=
          { tape := fun j =>
              if j == 8 then c8 else if j == 9 then c9
              else if j == 10 then c10.toUInt8 else if j == 11 then (0 : UInt8)
              else if j == 12 then 0 else if j == 13 then counter
              else 0,
            pointer := 13,
            inputBuf := [v.toUInt8],
            outputBuf := [] }
        match bfRun scanBody s 600 with
        | some s' =>
          s'.tape 8 == c8 && s'.tape 9 == c9 &&
          s'.tape 10 == cell10Update c10.toUInt8 v.toUInt8 &&
          s'.tape 12 == (0 : UInt8) &&
          s'.tape 13 == (counter - 1) &&
          s'.pointer == (13 : Int) &&
          s'.outputBuf == ([] : List UInt8)
        | none => false)))

private theorem scanBody_fullCheck_00 : scanBody_fullCheck 0 0 = true := by native_decide
private theorem scanBody_fullCheck_01 : scanBody_fullCheck 0 1 = true := by native_decide
private theorem scanBody_fullCheck_10 : scanBody_fullCheck 1 0 = true := by native_decide
private theorem scanBody_fullCheck_11 : scanBody_fullCheck 1 1 = true := by native_decide

private theorem scanBody_fullCheck_correct (c8 c9 : UInt8)
    (hc8 : c8 = 0 ∨ c8 = 1) (hc9 : c9 = 0 ∨ c9 = 1) :
    scanBody_fullCheck c8 c9 = true := by
  rcases hc8 with rfl | rfl <;> rcases hc9 with rfl | rfl
  · exact scanBody_fullCheck_00
  · exact scanBody_fullCheck_01
  · exact scanBody_fullCheck_10
  · exact scanBody_fullCheck_11

/-- Frame check: scanBody preserves cells outside {10, 12, 13} and sets those
cells to their expected values. Checks all cells in 0..20 for full tape equality.
Combined with the original fullCheck, this gives complete tape information. -/
def scanBody_tapeCheck (c8 c9 : UInt8) : Bool :=
  ([0, 1] : List Nat).all (fun c10 =>
    (List.range 31).all (fun cIdx =>
      (List.range 256).all (fun v =>
        let counter := (cIdx + 1).toUInt8
        let s : BFState :=
          { tape := fun j =>
              if j == 8 then c8 else if j == 9 then c9
              else if j == 10 then c10.toUInt8 else if j == 11 then (0 : UInt8)
              else if j == 12 then 0 else if j == 13 then counter
              else 0,
            pointer := 13,
            inputBuf := [v.toUInt8],
            outputBuf := [] }
        let expectedTape : Int → UInt8 := fun j =>
          if j == 8 then c8 else if j == 9 then c9
          else if j == 10 then cell10Update c10.toUInt8 v.toUInt8
          else if j == 11 then (0 : UInt8)
          else if j == 12 then 0 else if j == 13 then (counter - 1)
          else 0
        match bfRun scanBody s 600 with
        | some s' =>
          (List.range 21).all (fun j => s'.tape j == expectedTape j) &&
          s'.tape (-1) == (0 : UInt8) && s'.tape 21 == (0 : UInt8) &&
          s'.inputBuf == ([] : List UInt8)
        | none => false)))

private theorem scanBody_tapeCheck_00 : scanBody_tapeCheck 0 0 = true := by native_decide
private theorem scanBody_tapeCheck_01 : scanBody_tapeCheck 0 1 = true := by native_decide
private theorem scanBody_tapeCheck_10 : scanBody_tapeCheck 1 0 = true := by native_decide
private theorem scanBody_tapeCheck_11 : scanBody_tapeCheck 1 1 = true := by native_decide

theorem scanBody_tapeCheck_correct (c8 c9 : UInt8)
    (hc8 : c8 = 0 ∨ c8 = 1) (hc9 : c9 = 0 ∨ c9 = 1) :
    scanBody_tapeCheck c8 c9 = true := by
  rcases hc8 with rfl | rfl <;> rcases hc9 with rfl | rfl
  · exact scanBody_tapeCheck_00
  · exact scanBody_tapeCheck_01
  · exact scanBody_tapeCheck_10
  · exact scanBody_tapeCheck_11

/-- Wide tape check: scanBody result tape is 0 at ALL cells in [-601, 614]
that are outside {8,9,10,11,12,13}. This extends the tapeCheck to the full
fuel range, enabling bfRun_tape_far to cover the remaining cells. -/
private def scanBody_wideTapeCheck (c8 c9 : UInt8) : Bool :=
  ([0, 1] : List Nat).all (fun c10 =>
    (List.range 31).all (fun cIdx =>
      (List.range 256).all (fun v =>
        let counter := (cIdx + 1).toUInt8
        let s : BFState :=
          { tape := fun j =>
              if j == 8 then c8 else if j == 9 then c9
              else if j == 10 then c10.toUInt8 else if j == 11 then (0 : UInt8)
              else if j == 12 then 0 else if j == 13 then counter
              else 0,
            pointer := 13,
            inputBuf := [v.toUInt8],
            outputBuf := [] }
        match bfRun scanBody s 600 with
        | some s' =>
          -- Check cells -601 to -2 are all 0
          (List.range 600).all (fun j => s'.tape (-(j : Int) - 2) == (0 : UInt8)) &&
          -- Check cells 22 to 614 are all 0
          (List.range 593).all (fun j => s'.tape ((j : Int) + 22) == (0 : UInt8))
        | none => false)))

private theorem scanBody_wideTapeCheck_00 : scanBody_wideTapeCheck 0 0 = true := by
  native_decide
private theorem scanBody_wideTapeCheck_01 : scanBody_wideTapeCheck 0 1 = true := by
  native_decide
private theorem scanBody_wideTapeCheck_10 : scanBody_wideTapeCheck 1 0 = true := by
  native_decide
private theorem scanBody_wideTapeCheck_11 : scanBody_wideTapeCheck 1 1 = true := by
  native_decide

private theorem scanBody_wideTapeCheck_correct (c8 c9 : UInt8)
    (hc8 : c8 = 0 ∨ c8 = 1) (hc9 : c9 = 0 ∨ c9 = 1) :
    scanBody_wideTapeCheck c8 c9 = true := by
  rcases hc8 with rfl | rfl <;> rcases hc9 with rfl | rfl
  · exact scanBody_wideTapeCheck_00
  · exact scanBody_wideTapeCheck_01
  · exact scanBody_wideTapeCheck_10
  · exact scanBody_wideTapeCheck_11

/-- Extract individual post-state properties from the comprehensive check.
For the single-byte case (inputBuf = [v]): bfRun scanBody terminates and
the post-state has all expected field values. -/
theorem scanBody_postState_single (c8 c9 : UInt8) (c10 : UInt8)
    (counter : UInt8) (v : UInt8)
    (hc8 : c8 = 0 ∨ c8 = 1) (hc9 : c9 = 0 ∨ c9 = 1)
    (hc10 : c10 = 0 ∨ c10 = 1)
    (hctr : 1 ≤ counter.toNat ∧ counter.toNat ≤ 31) :
    ∃ r, bfRun scanBody
        { tape := fun j =>
            if j == 8 then c8 else if j == 9 then c9
            else if j == 10 then c10 else if j == 11 then (0 : UInt8)
            else if j == 12 then 0 else if j == 13 then counter
            else 0,
          pointer := 13,
          inputBuf := [v],
          outputBuf := [] } 600 = some r ∧
      r.tape 8 = c8 ∧ r.tape 9 = c9 ∧
      r.tape 10 = cell10Update c10 v ∧
      r.tape 12 = 0 ∧ r.tape 13 = counter - 1 ∧
      r.pointer = 13 ∧ r.outputBuf = [] := by
  -- Strategy: extract from scanBody_fullCheck (verified by native_decide).
  -- Case-split c8/c9 to get concrete fullCheck, then extract per c10/counter/v.
  have hcheck := scanBody_fullCheck_correct c8 c9 hc8 hc9
  unfold scanBody_fullCheck at hcheck
  rw [List.all_eq_true] at hcheck
  -- Extract for c10 (0 or 1)
  have hc10_mem : c10.toNat ∈ ([0, 1] : List Nat) := by
    rcases hc10 with rfl | rfl <;> simp
  have hc10_check := hcheck c10.toNat hc10_mem
  rw [List.all_eq_true] at hc10_check
  -- Extract for counter index (cIdx = counter.toNat - 1)
  have hcIdx_mem : counter.toNat - 1 ∈ List.range 31 := by
    rw [List.mem_range]; omega
  have hcIdx_check := hc10_check (counter.toNat - 1) hcIdx_mem
  rw [List.all_eq_true] at hcIdx_check
  -- Extract for v
  have hv_mem : v.toNat ∈ List.range 256 := by
    rw [List.mem_range]; exact Nat.lt_of_lt_of_le v.toNat_lt (by omega)
  have hv_check := hcIdx_check v.toNat hv_mem
  -- hv_check now has: let counter := (cIdx + 1).toUInt8; let s := ...; match bfRun ...
  -- The counter in fullCheck is (counter.toNat - 1 + 1).toUInt8.
  -- Show this equals our counter.
  have hctr_roundtrip : (counter.toNat - 1 + 1).toUInt8 = counter := by
    have h1 : counter.toNat - 1 + 1 = counter.toNat := Nat.sub_add_cancel hctr.1
    simp only [h1]
    exact show counter.toNat.toUInt8 = counter from by
      rw [Nat.toUInt8, UInt8.ofNat_toNat]
  have hc10_roundtrip : c10.toNat.toUInt8 = c10 := by
    rw [Nat.toUInt8, UInt8.ofNat_toNat]
  have hv_roundtrip : v.toNat.toUInt8 = v := by
    rw [Nat.toUInt8, UInt8.ofNat_toNat]
  -- hv_check has let-bindings from fullCheck extraction.
  -- Use zeta-reduction to inline all let-bindings, making the bfRun call explicit.
  -- Then rewrite the Nat roundtrips to match our goal state.
  simp (config := { zeta := true }) only [] at hv_check
  -- Now hv_check should have explicit terms, not let-bindings.
  -- Rewrite Nat-to-UInt8 roundtrips in hv_check:
  have hctr_eq : (counter.toNat - 1 + 1).toUInt8 = counter := by
    have : counter.toNat - 1 + 1 = counter.toNat := Nat.sub_add_cancel hctr.1
    rw [this, Nat.toUInt8, UInt8.ofNat_toNat]
  have hc10_eq : c10.toNat.toUInt8 = c10 := by
    rw [Nat.toUInt8, UInt8.ofNat_toNat]
  have hv_eq : v.toNat.toUInt8 = v := by
    rw [Nat.toUInt8, UInt8.ofNat_toNat]
  simp only [hctr_eq, hc10_eq, hv_eq] at hv_check
  -- Now hv_check has: (match bfRun scanBody {goal_state} 600 with
  --   | some s' => ... && ... | none => false) = true
  -- Use generalize to name the bfRun result in both hv_check and the goal.
  generalize hrun : bfRun scanBody
      { tape := fun j =>
          if j == 8 then c8 else if j == 9 then c9
          else if j == 10 then c10 else if j == 11 then (0 : UInt8)
          else if j == 12 then 0 else if j == 13 then counter
          else 0,
        pointer := 13,
        inputBuf := [v],
        outputBuf := [] } 600 = result at hv_check ⊢
  cases result with
  | none => simp at hv_check
  | some s' =>
    simp only [Bool.and_eq_true, beq_iff_eq] at hv_check
    obtain ⟨⟨⟨⟨⟨⟨h8, h9⟩, h10⟩, h12⟩, h13⟩, hptr⟩, hout⟩ := hv_check
    exact ⟨s', rfl, h8, h9, h10, h12, h13, hptr, hout⟩

/-! ### Putting it all together: output depends only on byte0 and any-nonzero flag

The key insight: for a fixed byte0, the output is determined by cells 8, 9, 10
at the end of the scan loop. Cells 8, 9 depend only on byte0 (from phases 1-4).
Cell 10 = 1 iff any tail byte is nonzero (from scan loop).

Since both tails are nonzero, cell 10 = 1 in both cases. The full output is
therefore the same. We verify this by computing: for each byte0, phases 1-4
produce specific c8, c9, c10_initial values, and then the scan loop produces
cell 10 = cell10AfterScan c10_initial tail = 1 (for nonzero tail).

Rather than decomposing bfRun at phase boundaries (which requires tedious fuel
arithmetic), we use a computational end-to-end check:
For each byte0, the BF output on (byte0 :: canonical_nonzero_tail) equals
bitmapExpected byte0 true. This is already proved by bitmap_run_nonzero_tail.
For any other nonzero tail, we need: the output is the same.

We prove this by showing the ONLY input-dependent effect on the output is
through cell 10, and cell 10 = 1 for any nonzero tail. -/

/-! ### Scan loop output map equivalence

The bitmap program's `.map outputBuf` result depends only on byte0 and
whether any tail byte is nonzero. We prove this by showing that two runs
of the same program on inputs with the same byte0 and both-nonzero tails
produce the same `.map outputBuf`.

Key insight: after the `.input` in the scan body reads a byte, the
remaining body instructions have NO input. So by bfRun_agreeModInput_noInput,
the tape/pointer/output after the body is the SAME regardless of what bytes
remain in inputBuf. Only the consumed byte matters.

This means the per-iteration Bool checks (scanIterFrameCheck, scanBody_cell10_check)
which test with inputBuf = [v] also characterize the post-state for inputBuf = v :: more.
The composition over 31 iterations then gives us the full scan loop characterization. -/

/-- The last 2 instructions of scanBody have no input.
scanBody = [.decrement, .moveLeft, .input, .loop [...], .moveRight]
The loop body [...] has no input, and .moveRight has no input. -/
private theorem scanBody_suffix_noInput :
    BFProg.noInput [.loop [.loop [.decrement], .moveLeft, .moveLeft,
      .loop [.decrement], .increment, .moveRight, .moveRight], .moveRight] := by
  apply BFProg.noInputBool_imp; decide  -- s904: was `native_decide`

-- For the bitmap scan loop, two runs from states that agree mod input
-- produce agreeing results on the post-body instructions (after .input reads v).
-- This is because the post-.input instructions have no .input.

/-- Two BFStates are fully equal on all fields. -/
theorem BFState.eq_of_all_eq (s1 s2 : BFState)
    (htape : s1.tape = s2.tape) (hptr : s1.pointer = s2.pointer)
    (hinp : s1.inputBuf = s2.inputBuf) (hout : s1.outputBuf = s2.outputBuf) :
    s1 = s2 := by
  cases s1; cases s2; simp at *; exact ⟨htape, hptr, hinp, hout⟩

-- The bitmap scan body's effect on tape+ptr+outputBuf is independent
-- of bytes after the first in inputBuf. This follows from:
-- 1. The first 3 instructions (.decrement, .moveLeft, .input) consume 1 byte
-- 2. The remaining instructions (.loop [...], .moveRight) have no .input
-- 3. By bfRun_agreeModInput_noInput, the remaining execution agrees mod input
-- Therefore: if bfRun scanBody s1 600 = some r1 with s1.inputBuf = [v],
-- then bfRun scanBody s2 600 = some r2 with s2.inputBuf = v :: more
-- where r1 and r2 agree on tape+ptr+outputBuf and r2.inputBuf = more.

-- The proof of the main theorem uses the following strategy:
-- Both sides produce some (bitmapExpected byte0 true).
-- The RHS is canonical (bitmap_run_nonzero_tail + fuel mono).
-- The LHS follows from: after the full program with any nonzero tail,
-- the output is bitmapExpected byte0 true. This holds because:
-- (a) Phases 1-4 set cells 8, 9 based on byte0 alone (no input dependency on tail)
-- (b) The scan loop sets cell 10 = 1 for any nonzero tail (cell10AfterScan_nonzero)
-- (c) Phase 6 computes output from cells 8, 9, 10 (no input dependency)
-- The formal bridge uses bfRun_agreeModInput_noInput for no-input phases,
-- and the per-iteration frame conditions for the scan loop.

/-! ### Scan Loop Full Post-State Verification

To compose the scan loop over 31 iterations, we verify the FULL post-state
of each scanBody iteration (not just cell 10). This enables an inductive proof
that the scan loop produces a fully determined post-state.

The scan body state: pointer at 13, cells 8-13 hold (c8, c9, c10, 0, 0, counter).
After one iteration with input byte v:
- cell 8, 9, 11 unchanged
- cell 10 = cell10Update c10 v
- cell 12 = 0
- cell 13 = counter - 1
- pointer = 13, outputBuf unchanged, inputBuf = rest -/

/-- Construct a BF state representing the scan loop position:
pointer at cell 13, cells 8/9/10/12/13 set, cell 11 = 0, others = 0. -/
def mkBitmapScanState (c8 c9 c10 : UInt8) (counter : UInt8)
    (inp : List UInt8) : BFState :=
  { tape := fun j =>
      if j == 8 then c8 else if j == 9 then c9
      else if j == 10 then c10 else if j == 11 then (0 : UInt8)
      else if j == 12 then (0 : UInt8) else if j == 13 then counter
      else 0,
    pointer := 13,
    inputBuf := inp,
    outputBuf := [] }

/-- bitmapScanLoop is exactly [.loop scanBody]. -/
theorem bitmapScanLoop_eq_loop_scanBody :
    bitmapScanLoop = [.loop scanBody] := by
  decide  -- s904: kernel `decide` (zero axioms); was `native_decide`

-- NOTE: scanBody_stateEq_check and scanBody_stateEq were removed.
-- The BFState tape is Int -> UInt8 (function type), which doesn't have BEq/DecidableEq,
-- making native_decide on full state equality impossible.
-- Instead, we use the per-field scanBody_cell10_check (already verified) plus
-- the scanBody_inputBuf_ext lemma for the multi-input case.

/-- Unfold one iteration of bfRun [.loop body] when the loop condition is true.
If the current cell is nonzero, executing the loop expands to body ++ [.loop body]. -/
theorem bfRun_loop_step (body : List BFInstruction) (s : BFState) (fuel : Nat)
    (hcur : s.tape s.pointer ≠ 0) :
    bfRun [.loop body] s (fuel + 1) = bfRun (body ++ [.loop body]) s fuel := by
  simp only [bfRun, bfExecOne, BFState.current]
  have hne : (s.tape s.pointer == 0) = false := by
    simp [beq_iff_eq]; exact hcur
  simp [hne]

/-- When the loop condition is false (current cell = 0), bfRun [.loop body] returns s. -/
theorem bfRun_loop_exit (body : List BFInstruction) (s : BFState) (fuel : Nat)
    (hcur : s.tape s.pointer = 0) :
    bfRun [.loop body] s (fuel + 1) = some s := by
  -- bfExecOne [.loop body] s = some ([], s) when current cell = 0
  have hexec : bfExecOne [.loop body] s = some ([], s) := by
    simp only [bfExecOne, BFState.current, hcur, beq_self_eq_true, ite_true]
  rw [bfRun_succ_exec [.loop body] s fuel [] s hexec]
  -- bfRun [] s fuel = some s for any fuel
  cases fuel with
  | zero => simp [bfRun]
  | succ n => exact bfRun_succ_nil s n

/-- `bfExecOne` on a non-input instruction preserves inputBuf. -/
private theorem bfExecOne_noInput_preserves_inputBuf
    (prog : List BFInstruction) (s : BFState)
    (hnoInput : BFProg.noInput prog) (hne : prog ≠ [])
    (p' : List BFInstruction) (s' : BFState)
    (hexec : bfExecOne prog s = some (p', s')) :
    s'.inputBuf = s.inputBuf := by
  obtain ⟨instr, rest, rfl⟩ : ∃ i is, prog = i :: is := by
    cases prog with | nil => exact absurd rfl hne | cons i is => exact ⟨i, is, rfl⟩
  have hInstr := hnoInput instr (List.mem_cons_self ..)
  cases instr with
  | moveRight => simp [bfExecOne] at hexec; rw [← hexec.2]
  | moveLeft => simp [bfExecOne] at hexec; rw [← hexec.2]
  | increment => simp [bfExecOne] at hexec; rw [← hexec.2]; simp [BFState.write]
  | decrement => simp [bfExecOne] at hexec; rw [← hexec.2]; simp [BFState.write]
  | output => simp [bfExecOne] at hexec; rw [← hexec.2]
  | input => exact absurd hInstr (by simp [BFInstruction.noInput])
  | loop body =>
    cases hzero : s.current == 0 <;>
      simp [bfExecOne, hzero] at hexec <;> rw [← hexec.2]

/-- Running a no-input program preserves inputBuf. -/
theorem bfRun_noInput_preserves_inputBuf
    (prog : List BFInstruction) (s : BFState) (fuel : Nat)
    (hnoInput : BFProg.noInput prog) (r : BFState)
    (hrun : bfRun prog s fuel = some r) :
    r.inputBuf = s.inputBuf := by
  induction fuel generalizing prog s with
  | zero =>
    match hprog : prog with
    | [] => simp [bfRun] at hrun; subst hrun; rfl
    | _ :: _ => simp [bfRun, List.isEmpty] at hrun
  | succ n ih =>
    match hprog : prog with
    | [] =>
      rw [bfRun_succ_nil] at hrun
      simp at hrun; subst hrun; rfl
    | instr :: rest =>
      have hnoInput' : BFProg.noInput (instr :: rest) := hprog ▸ hnoInput
      have hne := List.cons_ne_nil instr rest
      simp only [bfRun] at hrun
      match hexec : bfExecOne (instr :: rest) s with
      | none =>
        rw [hexec] at hrun
        simp only [Option.some.injEq] at hrun; subst hrun; rfl
      | some (p', s') =>
        rw [hexec] at hrun
        have hinp := bfExecOne_noInput_preserves_inputBuf
          (instr :: rest) s hnoInput' hne p' s' hexec
        have hnoInputP := bfExecOne_preserves_noInput
          (instr :: rest) s hnoInput' p' s' hexec
        have hrec : r.inputBuf = s'.inputBuf := ih p' s' hnoInputP hrun
        rw [hrec, hinp]

/-- The scan body prefix (.decrement, .moveLeft, .input) and suffix. -/
def scanBodyPrefix : List BFInstruction :=
  [.decrement, .moveLeft, .input]

def scanBodySuffix : List BFInstruction :=
  [.loop [.loop [.decrement], .moveLeft, .moveLeft,
          .loop [.decrement], .increment, .moveRight, .moveRight],
   .moveRight]

theorem scanBody_eq_prefix_suffix :
    scanBody = scanBodyPrefix ++ scanBodySuffix := by
  decide  -- s904: kernel `decide` (zero axioms); was `native_decide`

/-- The scan body suffix has no input instructions. -/
theorem scanBodySuffix_noInput : BFProg.noInput scanBodySuffix := by
  apply BFProg.noInputBool_imp; decide  -- s904: was `native_decide`

-- Running the scan body prefix on mkBitmapScanState with inputBuf = v :: rest
-- produces a known intermediate state after 3 steps.
theorem scanBodyPrefix_run (c8 c9 c10 counter : UInt8) (v : UInt8)
    (rest : List UInt8) (hctr : counter ≠ 0) :
    bfRun scanBodyPrefix (mkBitmapScanState c8 c9 c10 counter (v :: rest)) 3 =
      some { tape := fun j =>
               if j == 8 then c8 else if j == 9 then c9
               else if j == 10 then c10 else if j == 11 then (0 : UInt8)
               else if j == 12 then v else if j == 13 then (counter - 1)
               else 0,
             pointer := 12,
             inputBuf := rest,
             outputBuf := [] } := by
  -- Decompose 3-step execution via bfRun_succ_exec
  unfold scanBodyPrefix
  -- Step 1: .decrement at pointer 13 → tape[13] := counter - 1
  rw [show (3 : Nat) = 2 + 1 from rfl,
      bfRun_succ_exec _ _ 2 _ _ rfl]
  -- Step 2: .moveLeft → pointer := 12
  rw [show (2 : Nat) = 1 + 1 from rfl,
      bfRun_succ_exec _ _ 1 _ _ rfl]
  -- Step 3: .input reads v from inputBuf → tape[12] := v, inputBuf := rest
  rw [show (1 : Nat) = 0 + 1 from rfl,
      bfRun_succ_exec _ _ 0 _ _ rfl]
  -- bfRun [] finalState 0 = some finalState, then reduce some X = some Y to X = Y
  simp only [bfRun, List.isEmpty, ite_true, Option.some.injEq]
  apply BFState.eq_of_all_eq
  · -- tape: nested writes at 12, 13 over mkBitmapScanState
    funext j
    simp only [BFState.write, BFState.current, mkBitmapScanState, beq_iff_eq]
    -- The computed tape has writes at 12, 13 wrapping the original;
    -- the expected tape has a flat if-chain. Both agree pointwise.
    split_ifs <;> simp_all
  · -- pointer = 12
    simp [BFState.write, mkBitmapScanState]
  · -- inputBuf = rest
    simp [BFState.write, mkBitmapScanState]
  · -- outputBuf = []
    simp [BFState.write, mkBitmapScanState]

/-- Each BF execution step moves the pointer by at most 1. -/
private theorem bfExecOne_pointer_shift {prog : List BFInstruction} {s : BFState}
    {p : List BFInstruction} {s' : BFState}
    (h : bfExecOne prog s = some (p, s')) :
    (s'.pointer - s.pointer).natAbs ≤ 1 := by
  cases prog with
  | nil => simp [bfExecOne] at h
  | cons instr rest =>
    cases instr with
    | moveRight =>
      simp [bfExecOne] at h; obtain ⟨_, rfl⟩ := h; simp [Int.natAbs]
    | moveLeft =>
      simp [bfExecOne] at h; obtain ⟨_, rfl⟩ := h
      have h : s.pointer - 1 - s.pointer = -1 := by omega
      rw [h]; decide
    | increment =>
      simp [bfExecOne] at h; obtain ⟨_, rfl⟩ := h
      simp [BFState.write, Int.natAbs]
    | decrement =>
      simp [bfExecOne] at h; obtain ⟨_, rfl⟩ := h
      simp [BFState.write, Int.natAbs]
    | output =>
      simp [bfExecOne] at h; obtain ⟨_, rfl⟩ := h; simp [Int.natAbs]
    | input =>
      simp only [bfExecOne] at h
      cases hs : s.inputBuf with
      | nil => rw [hs] at h; simp at h; obtain ⟨_, rfl⟩ := h
               simp [BFState.write, Int.natAbs]
      | cons b bs => rw [hs] at h; simp at h; obtain ⟨_, rfl⟩ := h
                     simp [BFState.write, Int.natAbs]
    | loop body =>
      simp only [bfExecOne] at h
      split at h
      · simp at h; obtain ⟨_, rfl⟩ := h; simp [Int.natAbs]
      · simp at h; obtain ⟨_, rfl⟩ := h; simp [Int.natAbs]

/-- Tape at cells far from the initial pointer is preserved by bfRun.
If `(i - s.pointer).natAbs > fuel`, then the result tape at i equals the initial tape. -/
theorem bfRun_tape_far (prog : List BFInstruction) (s : BFState) (fuel : Nat)
    (r : BFState) (hr : bfRun prog s fuel = some r)
    (i : Int) (hi : (i - s.pointer).natAbs > fuel) :
    r.tape i = s.tape i := by
  induction fuel generalizing prog s with
  | zero =>
    simp only [bfRun] at hr
    by_cases hempty : prog.isEmpty
    · rw [if_pos hempty] at hr; simp only [Option.some.injEq] at hr; subst hr; rfl
    · rw [if_neg hempty] at hr; simp at hr
  | succ n ih =>
    simp only [bfRun] at hr
    match hexec : bfExecOne prog s with
    | none =>
      -- Program halted (empty): r = s
      rw [hexec] at hr; simp only [Option.some.injEq] at hr; subst hr; rfl
    | some (prog', s') =>
      rw [hexec] at hr
      -- s'.tape i = s.tape i since i ≠ s.pointer
      have hi_ne : i ≠ s.pointer := by
        intro heq; rw [heq] at hi; simp at hi
      have htape_step : s'.tape i = s.tape i := bfExecOne_tape_away hexec hi_ne
      -- (i - s'.pointer).natAbs > n by triangle inequality
      have hshift := bfExecOne_pointer_shift hexec
      have hi' : (i - s'.pointer).natAbs > n := by
        have h1 : (i - s.pointer).natAbs ≤
            (i - s'.pointer).natAbs + (s'.pointer - s.pointer).natAbs := by
          have : i - s.pointer = (i - s'.pointer) + (s'.pointer - s.pointer) := by omega
          rw [this]; exact Int.natAbs_add_le _ _
        omega
      -- Apply IH
      have hhr : bfRun prog' s' n = some r := by simpa using hr
      have := ih prog' s' hhr hi'
      rw [this, htape_step]

/-- Helper: extract per-case data from the 3-level all-check of scanBody_wideTapeCheck. -/
theorem scanBody_wideTape_extract (c8 c9 c10 counter v : UInt8)
    (hc8 : c8 = 0 ∨ c8 = 1) (hc9 : c9 = 0 ∨ c9 = 1)
    (hc10 : c10 = 0 ∨ c10 = 1) (hctr : 1 ≤ counter.toNat ∧ counter.toNat ≤ 31)
    (r : BFState) (hr : bfRun scanBody
      { tape := fun j =>
          if j == 8 then c8 else if j == 9 then c9
          else if j == 10 then c10 else if j == 11 then (0 : UInt8)
          else if j == 12 then 0 else if j == 13 then counter
          else 0,
        pointer := 13, inputBuf := [v], outputBuf := [] } 600 = some r) :
    (∀ k : Nat, k < 600 → r.tape (-(k : Int) - 2) = 0) ∧
    (∀ k : Nat, k < 593 → r.tape ((k : Int) + 22) = 0) := by
  have hwide := scanBody_wideTapeCheck_correct c8 c9 hc8 hc9
  unfold scanBody_wideTapeCheck at hwide
  rw [List.all_eq_true] at hwide
  have hc10_mem : c10.toNat ∈ ([0, 1] : List Nat) := by
    rcases hc10 with rfl | rfl <;> simp
  have h1 := hwide c10.toNat hc10_mem
  rw [List.all_eq_true] at h1
  have hcIdx_mem : counter.toNat - 1 ∈ List.range 31 := by
    rw [List.mem_range]; omega
  have h2 := h1 (counter.toNat - 1) hcIdx_mem
  rw [List.all_eq_true] at h2
  have hv_mem : v.toNat ∈ List.range 256 := by
    rw [List.mem_range]; exact Nat.lt_of_lt_of_le v.toNat_lt (by omega)
  have h3 := h2 v.toNat hv_mem
  -- Rewrite roundtrips
  have hctr_eq : (counter.toNat - 1 + 1).toUInt8 = counter := by
    have : counter.toNat - 1 + 1 = counter.toNat := Nat.sub_add_cancel hctr.1
    rw [this, Nat.toUInt8, UInt8.ofNat_toNat]
  have hc10_eq : c10.toNat.toUInt8 = c10 := by rw [Nat.toUInt8, UInt8.ofNat_toNat]
  have hv_eq : v.toNat.toUInt8 = v := by rw [Nat.toUInt8, UInt8.ofNat_toNat]
  simp (config := { zeta := true }) only [] at h3
  simp only [hctr_eq, hc10_eq, hv_eq] at h3
  -- Connect h3 to hr
  rw [hr] at h3
  simp only [Bool.and_eq_true] at h3
  obtain ⟨hneg, hpos⟩ := h3
  rw [List.all_eq_true] at hneg hpos
  constructor
  · intro k hk
    have := hneg k (List.mem_range.mpr hk)
    simp only [beq_iff_eq] at this
    exact this
  · intro k hk
    have := hpos k (List.mem_range.mpr hk)
    simp only [beq_iff_eq] at this
    exact this

/-! ### Phases 1-4: full post-state matches mkBitmapScanState

Verify that after phases 1-4 on canonical input (List.replicate 31 0),
the tape matches mkBitmapScanState exactly at all cells in [-21001, 21001].
Combined with bfRun_tape_far at fuel 21000 (pointer starts at 0),
this gives tape = mkBitmapScanState tape for ALL cells.

Then by agreeModInput (phases24 has no input), the same tape holds
for phases14 on any tail. -/

/-- Check: after phases 1-4 on canonical input, the full tape matches
mkBitmapScanState at all cells in [0, 21001] and [-1, -21001].
Also verifies outputBuf = [] and inputBuf = replicate 31 0. -/
def phases14_fullTape_check : Bool :=
  (List.range 256).all (fun n =>
    let byte0 := n.toUInt8
    let initial := BFState.initial (byte0 :: List.replicate 31 0)
    match bfRun bitmapPhases14 initial 21000 with
    | some s =>
      let c8 := s.tape 8
      let c9 := s.tape 9
      let c10 := s.tape 10
      s.outputBuf == ([] : List UInt8) &&
      s.inputBuf == (List.replicate 31 (0 : UInt8)) &&
      -- Check cells [0, 21001]
      (List.range 21002).all (fun j =>
        s.tape j == (mkBitmapScanState c8 c9 c10 31 (List.replicate 31 0)).tape j) &&
      -- Check negative cells [-1, -21001]
      (List.range 21001).all (fun j =>
        s.tape (-(j : Int) - 1) == (0 : UInt8))
    | none => false)

theorem phases14_fullTape_verified : phases14_fullTape_check = true := by
  native_decide

/-- Extract: after phases 1-4 on canonical input, the state has the right
pointer, cell values, outputBuf, and inputBuf. -/
theorem phases14_canonical_state (byte0 : UInt8) :
    ∃ s, bfRun bitmapPhases14 (BFState.initial (byte0 :: List.replicate 31 0)) 21000 = some s ∧
    s.pointer = 13 ∧
    (s.tape 8 = 0 ∨ s.tape 8 = 1) ∧
    (s.tape 9 = 0 ∨ s.tape 9 = 1) ∧
    (s.tape 10 = 0 ∨ s.tape 10 = 1) ∧
    s.tape 11 = 0 ∧ s.tape 12 = 0 ∧ s.tape 13 = 31 ∧
    s.outputBuf = [] ∧
    s.inputBuf = List.replicate 31 0 ∧
    (∀ j : Nat, j < 21002 → s.tape j = (mkBitmapScanState (s.tape 8) (s.tape 9) (s.tape 10)
        31 (List.replicate 31 0)).tape j) ∧
    (∀ k : Nat, k < 21001 → s.tape (-(k : Int) - 1) = 0) := by
  -- Extract from phases14_scanState_verified (for pointer + cells 8-13)
  have hcheck_scan := phases14_scanState_verified
  unfold phases14_scanState_check at hcheck_scan
  rw [List.all_eq_true] at hcheck_scan
  have hbyte0_mem : byte0.toNat ∈ List.range 256 := by
    rw [List.mem_range]; exact byte0.toNat_lt
  have h_scan := hcheck_scan byte0.toNat hbyte0_mem
  simp (config := { zeta := true }) only [] at h_scan
  rw [show byte0.toNat.toUInt8 = byte0 from by rw [Nat.toUInt8, UInt8.ofNat_toNat]] at h_scan
  -- Extract from phases14_fullTape_verified (for full tape + outputBuf + inputBuf)
  have hcheck_full := phases14_fullTape_verified
  unfold phases14_fullTape_check at hcheck_full
  rw [List.all_eq_true] at hcheck_full
  have h_full := hcheck_full byte0.toNat hbyte0_mem
  simp (config := { zeta := true }) only [] at h_full
  rw [show byte0.toNat.toUInt8 = byte0 from by rw [Nat.toUInt8, UInt8.ofNat_toNat]] at h_full
  -- Generalize the bfRun result in h_scan
  generalize hrun : bfRun bitmapPhases14
    (BFState.initial (byte0 :: List.replicate 31 0)) 21000 = result
    at h_scan h_full
  cases result with
  | none => simp at h_scan
  | some s =>
    simp only [Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq] at h_scan
    obtain ⟨⟨⟨⟨⟨⟨hptr, hc8⟩, hc9⟩, hc10⟩, h11⟩, h12⟩, h13⟩ := h_scan
    -- h_full still has let bindings — need zeta reduction in the some case
    simp (config := { zeta := true }) only [Bool.and_eq_true, beq_iff_eq] at h_full
    obtain ⟨⟨⟨hout, hinp⟩, hcells_pos⟩, hcells_neg⟩ := h_full
    rw [List.all_eq_true] at hcells_pos hcells_neg
    refine ⟨s, rfl, hptr, ?_, ?_, ?_, h11, h12, h13, hout, hinp, ?_, ?_⟩
    · rcases hc8 with h | h <;> [exact Or.inl h; exact Or.inr h]
    · rcases hc9 with h | h <;> [exact Or.inl h; exact Or.inr h]
    · rcases hc10 with h | h <;> [exact Or.inl h; exact Or.inr h]
    · intro j hj
      have := hcells_pos j (List.mem_range.mpr hj)
      simp only [beq_iff_eq] at this
      exact this
    · intro k hk
      have := hcells_neg k (List.mem_range.mpr hk)
      simp only [beq_iff_eq] at this
      exact this

/-- After phases 1-4 on canonical input, the full state equals mkBitmapScanState
(with tape equality at ALL integer positions). -/
theorem phases14_eq_mkBitmapScanState_canonical (byte0 : UInt8) :
    ∃ c8 c9 c10, (c8 = 0 ∨ c8 = 1) ∧ (c9 = 0 ∨ c9 = 1) ∧ (c10 = 0 ∨ c10 = 1) ∧
    bfRun bitmapPhases14 (BFState.initial (byte0 :: List.replicate 31 0)) 21000 =
      some (mkBitmapScanState c8 c9 c10 31 (List.replicate 31 0)) := by
  obtain ⟨s, hrun, hptr, hc8, hc9, hc10, h11, h12, h13, hout, hinp,
    hcells_pos, hcells_neg⟩ := phases14_canonical_state byte0
  refine ⟨s.tape 8, s.tape 9, s.tape 10, hc8, hc9, hc10, ?_⟩
  rw [hrun]
  congr 1
  apply BFState.eq_of_all_eq
  · -- tape equality at all positions
    funext j
    by_cases hj_nat : 0 ≤ j ∧ j < 21002
    · -- j ∈ [0, 21001]: from computational check
      have hj_toNat : j.toNat < 21002 := by omega
      have := hcells_pos j.toNat hj_toNat
      have hcast : (j.toNat : Int) = j := by omega
      rw [← hcast] at this ⊢
      exact this
    · push_neg at hj_nat
      by_cases hj_neg : j < 0
      · -- j < 0
        by_cases hj_neg_range : -21001 ≤ j
        · -- j ∈ [-21001, -1]: from computational check
          have hk : (-j - 1).toNat < 21001 := by omega
          have htape_zero := hcells_neg (-j - 1).toNat hk
          have hcast : (-((-j - 1).toNat : Int) - 1) = j := by omega
          rw [hcast] at htape_zero
          rw [htape_zero]
          simp only [mkBitmapScanState, beq_iff_eq]
          split_ifs <;> first | rfl | omega
        · -- j < -21001: from bfRun_tape_far
          push_neg at hj_neg_range
          have hfar : (j - (BFState.initial (byte0 :: List.replicate 31 0)).pointer).natAbs > 21000 := by
            simp [BFState.initial]; omega
          have := bfRun_tape_far bitmapPhases14
            (BFState.initial (byte0 :: List.replicate 31 0)) 21000 s hrun j hfar
          rw [this]
          simp only [BFState.initial, mkBitmapScanState, beq_iff_eq]
          split_ifs <;> first | rfl | omega
      · -- j ≥ 0 ∧ j ≥ 21002: from bfRun_tape_far
        push_neg at hj_neg
        have hj_ge : j ≥ 21002 := by
          rcases hj_nat (by omega : 0 ≤ j) with h
          omega
        have hfar : (j - (BFState.initial (byte0 :: List.replicate 31 0)).pointer).natAbs > 21000 := by
          simp [BFState.initial]; omega
        have := bfRun_tape_far bitmapPhases14
          (BFState.initial (byte0 :: List.replicate 31 0)) 21000 s hrun j hfar
        rw [this]
        simp only [BFState.initial, mkBitmapScanState, beq_iff_eq]
        split_ifs <;> first | rfl | omega
  · exact hptr
  · exact hinp
  · exact hout

/-- After phases 1-4 on ANY tail, the state equals mkBitmapScanState
(same c8, c9, c10 as canonical, but with inputBuf = tail).
Uses: agreeModInput from phase1 + noInput from phases24. -/
theorem phases14_eq_mkBitmapScanState (byte0 : UInt8) (tail : List UInt8) :
    ∃ c8 c9 c10, (c8 = 0 ∨ c8 = 1) ∧ (c9 = 0 ∨ c9 = 1) ∧ (c10 = 0 ∨ c10 = 1) ∧
    bfRun bitmapPhases14 (BFState.initial (byte0 :: tail)) 21000 =
      some (mkBitmapScanState c8 c9 c10 31 tail) := by
  -- Step 1: Get canonical result
  obtain ⟨c8, c9, c10, hc8, hc9, hc10, hcan⟩ :=
    phases14_eq_mkBitmapScanState_canonical byte0
  refine ⟨c8, c9, c10, hc8, hc9, hc10, ?_⟩
  -- Step 2: Decompose bitmapPhases14 = [.input] ++ bitmapPhases24
  rw [bitmapPhases14_split] at hcan ⊢
  -- Step 3: Use bfRun_succ_exec to peel off [.input] for both runs
  have hexec_tail : bfExecOne ([BFInstruction.input] ++ bitmapPhases24)
      (BFState.initial (byte0 :: tail)) =
      some (bitmapPhases24,
        { tape := fun j => if j == (0 : Int) then byte0 else 0,
          pointer := 0, inputBuf := tail, outputBuf := [] }) := by
    simp [bfExecOne, BFState.initial, BFState.write, BFState.current]
  have hexec_can : bfExecOne ([BFInstruction.input] ++ bitmapPhases24)
      (BFState.initial (byte0 :: List.replicate 31 0)) =
      some (bitmapPhases24,
        { tape := fun j => if j == (0 : Int) then byte0 else 0,
          pointer := 0, inputBuf := List.replicate 31 0, outputBuf := [] }) := by
    simp [bfExecOne, BFState.initial, BFState.write, BFState.current]
  -- After peeling .input: both run phases24 at fuel 20999
  rw [show (21000 : Nat) = 20999 + 1 from by omega,
      bfRun_succ_exec _ _ 20999 _ _ hexec_tail]
  rw [show (21000 : Nat) = 20999 + 1 from by omega,
      bfRun_succ_exec _ _ 20999 _ _ hexec_can] at hcan
  -- Now hcan: bfRun phases24 post_can 20999 = some (mkBitmapScanState ...)
  -- Goal: bfRun phases24 post_tail 20999 = some (mkBitmapScanState ... tail)
  let post_tail : BFState :=
    { tape := fun i => if i == (0 : Int) then byte0 else 0,
      pointer := 0, inputBuf := tail, outputBuf := [] }
  let post_can : BFState :=
    { tape := fun i => if i == (0 : Int) then byte0 else 0,
      pointer := 0, inputBuf := List.replicate 31 0, outputBuf := [] }
  have hagree : BFState.agreeModInput post_can post_tail := ⟨rfl, rfl, rfl⟩
  have ⟨r2, hr2_run, hr2_agree⟩ := bfRun_agreeModInput_noInput bitmapPhases24
    post_can post_tail 20999 bitmapPhases24_noInput hagree
    (mkBitmapScanState c8 c9 c10 31 (List.replicate 31 0)) hcan
  have hr2_inp : r2.inputBuf = tail :=
    bfRun_noInput_preserves_inputBuf bitmapPhases24 post_tail 20999
      bitmapPhases24_noInput r2 hr2_run
  have hr2_eq : r2 = mkBitmapScanState c8 c9 c10 31 tail := by
    obtain ⟨htape, hptr, hout⟩ := hr2_agree
    -- htape : r2.tape = (mkBitmapScanState c8 c9 c10 31 (List.replicate 31 0)).tape
    -- Goal needs r2 = mkBitmapScanState c8 c9 c10 31 tail
    -- The tape of mkBitmapScanState doesn't depend on the inputBuf argument
    apply BFState.eq_of_all_eq
    · -- tape: r2.tape = ref.tape = target.tape (tape doesn't depend on inputBuf)
      trans (mkBitmapScanState c8 c9 c10 31 (List.replicate 31 0)).tape
      · exact htape.symm
      · funext j; simp [mkBitmapScanState]
    · -- pointer
      trans (mkBitmapScanState c8 c9 c10 31 (List.replicate 31 0)).pointer
      · exact hptr.symm
      · simp [mkBitmapScanState]
    · exact hr2_inp
    · -- outputBuf
      trans (mkBitmapScanState c8 c9 c10 31 (List.replicate 31 0)).outputBuf
      · exact hout.symm
      · simp [mkBitmapScanState]
  rw [hr2_eq] at hr2_run
  exact hr2_run

/-- Phase 6 on mkBitmapScanState with c10=1 produces bitmapExpected output.
Verify computationally: phase6 on the post-scan state (pointer=13, c10=1,
cell 13 = 0 since scan loop consumed all 31 bytes) gives
outputBuf = [bitmapExpected byte0 true]. -/
def phase6_on_scanResult_check : Bool :=
  [0, 1].all (fun c8n =>
    [0, 1].all (fun c9n =>
      let c8 := (c8n : Nat).toUInt8
      let c9 := (c9n : Nat).toUInt8
      match bfRun bitmapPhase6 (mkBitmapScanState c8 c9 1 0 []) 100 with
      | some r =>
        r.outputBuf == [if c8 != 0 && c9 != 0 && (1 : UInt8) != 0 then 1 else 0]
      | none => false))

/-- `phase6_on_scanResult_check` evaluates to `true`.

    Construction-tautology disclosure: the statement's only symbol is the
    Bool check defined immediately above, so this is a kernel-checked
    computation over our own artifact — `decide +kernel` has the kernel run
    the four-case BF-interpreter enumeration that the definition encodes. The
    content is that exhaustive run (not a stipulation, and not a general
    theorem); the general statement is extracted from it in
    `phase6_output_on_scanResult` below.

    Trust base, 2026-11-09: this was `native_decide`, so until then the
    sentence above called a compiled run kernel-checked. The kernel closes
    it in about 15 ms (measured 2026-10-31) with the standard axioms only. -/
theorem phase6_on_scanResult_verified : phase6_on_scanResult_check = true := by
  decide +kernel

/-- Extract: running phase6 on mkBitmapScanState c8 c9 1 0 [] produces
outputBuf = [if c8 != 0 && c9 != 0 then 1 else 0]. -/
theorem phase6_output_on_scanResult (c8 c9 : UInt8)
    (hc8 : c8 = 0 ∨ c8 = 1) (hc9 : c9 = 0 ∨ c9 = 1) :
    ∃ r, bfRun bitmapPhase6 (mkBitmapScanState c8 c9 1 0 []) 100 = some r ∧
    r.outputBuf = [if c8 != 0 && c9 != 0 && (1 : UInt8) != 0 then 1 else 0] := by
  have hcheck := phase6_on_scanResult_verified
  unfold phase6_on_scanResult_check at hcheck
  simp only [List.all_cons, List.all_nil, Bool.and_true, Bool.and_eq_true] at hcheck
  obtain ⟨⟨h00, h01⟩, h10, h11⟩ := hcheck
  rcases hc8 with rfl | rfl <;> rcases hc9 with rfl | rfl
  · generalize hrun : bfRun bitmapPhase6 (mkBitmapScanState 0 0 1 0 []) 100 = result at h00
    cases result with
    | none => simp at h00
    | some r =>
      simp only [beq_iff_eq] at h00
      exact ⟨r, rfl, h00⟩
  · generalize hrun : bfRun bitmapPhase6 (mkBitmapScanState 0 1 1 0 []) 100 = result at h01
    cases result with
    | none => simp at h01
    | some r =>
      simp only [beq_iff_eq] at h01
      exact ⟨r, rfl, h01⟩
  · generalize hrun : bfRun bitmapPhase6 (mkBitmapScanState 1 0 1 0 []) 100 = result at h10
    cases result with
    | none => simp at h10
    | some r =>
      simp only [beq_iff_eq] at h10
      exact ⟨r, rfl, h10⟩
  · generalize hrun : bfRun bitmapPhase6 (mkBitmapScanState 1 1 1 0 []) 100 = result at h11
    cases result with
    | none => simp at h11
    | some r =>
      simp only [beq_iff_eq] at h11
      exact ⟨r, rfl, h11⟩


/-- Check: for each (c8, c9) in {0,1}^2 and each byte0, if phases14 produces
c8 and c9, then [if c8 != 0 && c9 != 0 then 1 else 0] = bitmapExpected byte0 true.
This is equivalent to showing the phase6 output matches bitmapExpected. -/
def phases14_c8c9_expected_check : Bool :=
  (List.range 256).all (fun n =>
    let byte0 := n.toUInt8
    let initial := BFState.initial (byte0 :: List.replicate 31 0)
    match bfRun bitmapPhases14 initial 21000 with
    | some s =>
      [if s.tape 8 != 0 && s.tape 9 != 0 && (1 : UInt8) != 0 then (1 : UInt8) else 0] ==
        bitmapExpected byte0 true
    | none => false)

theorem phases14_c8c9_expected_verified :
    phases14_c8c9_expected_check = true := by
  native_decide

/-- Extract: for any byte0, the phase6 output formula with the phases14 c8/c9
matches bitmapExpected byte0 true. -/
theorem phases14_phase6_gives_expected (byte0 : UInt8) (c8 c9 c10 : UInt8)
    (hc8 : c8 = 0 ∨ c8 = 1) (hc9 : c9 = 0 ∨ c9 = 1) (hc10 : c10 = 0 ∨ c10 = 1)
    (hphases14 : bfRun bitmapPhases14 (BFState.initial (byte0 :: List.replicate 31 0)) 21000 =
      some (mkBitmapScanState c8 c9 c10 31 (List.replicate 31 0))) :
    [if c8 != 0 && c9 != 0 && (1 : UInt8) != 0 then (1 : UInt8) else 0] =
      bitmapExpected byte0 true := by
  have hcheck := phases14_c8c9_expected_verified
  unfold phases14_c8c9_expected_check at hcheck
  rw [List.all_eq_true] at hcheck
  have hbyte0_mem : byte0.toNat ∈ List.range 256 := by
    rw [List.mem_range]; exact byte0.toNat_lt
  have h := hcheck byte0.toNat hbyte0_mem
  simp (config := { zeta := true }) only [] at h
  rw [show byte0.toNat.toUInt8 = byte0 from by rw [Nat.toUInt8, UInt8.ofNat_toNat]] at h
  rw [hphases14] at h
  -- s.tape 8 = c8, s.tape 9 = c9 by mkBitmapScanState definition
  simp only [mkBitmapScanState] at h
  simp only [show ((8 : Int) == 8) = true from by decide,
    show ((8 : Int) == 9) = false from by decide,
    show ((9 : Int) == 8) = false from by decide,
    show ((9 : Int) == 9) = true from by decide,
    ite_true, beq_iff_eq] at h
  exact h

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry scanBodyPrefix_run
assert_no_sorry scanBody_postState_single
end PhysProof
-- ============================================================
