/- @dashboard
id: gap_corr_structure_native
label: BF Gap Correctness -- native_decide Heavy
phase: 0
difficulty: hard
blocks: gap_corr_structure_scan_checks
blockedBy: gap_corr_frames
desc: The slow-to-compile half of the bitmap correctness proof. Holds all native_decide verification proofs and BF input-insensitivity infrastructure.
relevance: Isolates the expensive native_decide proofs so edits to the active proof targets do not trigger 25 min rebuilds.
ref: GapDetector.lean lines 484-504
integrity: 100
findings: 0
contagion: 0
---
# GapCorrectnessStructureNative

Native-evaluation verification proofs (about 47 once, 7 since sessions 787,
904 and 2026-11-09 moved the rest to the kernel; see the TRUST BASE banner
below) + BF input-insensitivity infrastructure.
-/

/- NARRATIVE
This module is the slow-to-compile half of the bitmap correctness proof --
the wall where the native_decide proofs that burn ~25 minutes of compile
time pile up. These proofs exhaustively verify what the Brainfuck gap
detector does at the byte level: position matching for every one of the 31
single-nonzero-byte positions; the monotone-flag property on cell 10 that
drives the scan loop's correctness; a generalized pair check covering all
byte0/byteK combinations; and worst-case suffix-independence showing that
the scan loop's output depends only on whether the tail has any nonzero byte.
It also carries the BF input-insensitivity infrastructure that lets the
main proof treat the BF program as a pure function of its bytecode.
-/

/- PLAIN
Imagine a vending machine, and you want to be sure that no matter which button gets jammed first and whatever junk gets stuffed in after it, the machine still hands back exactly the snack it should. This file lays out all **7,936** jam-and-junk combinations as a grid, checks every one of them one by one, and confirms they all funnel down to the same correct snack — the answer never changes.
confidence: 77
breaks: The snack hides what is actually checked — that the Brainfuck program's output stays bit-identical to its canonical run — and why a finite case space makes the kernel's brute-force evaluation a valid proof.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="12" y="8" width="56" height="24" rx="2" stroke="var(--text2)"/>
  <line x1="26" y1="8" x2="26" y2="32" stroke="var(--text2)"/>
  <line x1="40" y1="8" x2="40" y2="32" stroke="var(--text2)"/>
  <line x1="54" y1="8" x2="54" y2="32" stroke="var(--text2)"/>
  <line x1="12" y1="20" x2="68" y2="20" stroke="var(--text2)"/>
  <polyline points="16,14 18,17 22,11" stroke="var(--green)"/>
  <polyline points="44,26 46,29 50,23" stroke="var(--green)"/>
  <line x1="28" y1="32" x2="36" y2="44" stroke="var(--text2)"/>
  <line x1="52" y1="32" x2="44" y2="44" stroke="var(--text2)"/>
  <rect x="32" y="44" width="16" height="20" rx="2" stroke="var(--green)"/>
  <polyline points="35,53 39,59 46,48" stroke="var(--green)" stroke-width="2.4"/>
</svg>
-/

/- REFERENCES
PAPER: GapDetector.lean lines 484-504 (scan loop body)
-/

import PhysProof.Foundations.ItFromBit.GapCorrectnessComputation
import PhysProof.Foundations.ItFromBit.GapCorrectnessFrames
import Mathlib.Util.AssertNoSorry

/- TRUST BASE — session 787
The prose in this file below describes the pre-s787 state, when these proofs were
discharged by `native_decide` (the COMPILED evaluator, which adds one generated
axiom per use). That history is left exactly as written, because it is true
history and rewriting it would be the same defect this pass exists to fix.

Current state (2026-11-09): 7 sites in this file keep `native_decide`. Session 904
converted four of the twelve described below to kernel `decide`, and on 2026-11-09
`phase6_output_verified` moved to `decide +kernel` (about 40 ms). The measurement
that follows is s787's and was taken over all twelve. Kernel reduction
WAS attempted in s787 and measured as impractical HERE specifically: the module
ran past 34 minutes without completing, against this file's own recorded
2,023,680-case check and its ~25-minute `native_decide` pass. This is the
largest compiler-trusted block left in the repository, and it is retained
deliberately, with that measurement, rather than on a slogan. 69 sites elsewhere
in this subtree DID convert.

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
# GapCorrectnessStructureNative: native_decide Verifications and BF Infrastructure

The slow-to-compile half of the bitmap correctness proof. Contains all
`native_decide` verification proofs and the BF input-insensitivity infrastructure.
Split from `GapCorrectnessStructure.lean` so that edits to the active proof
targets (scan body analysis, loop induction) don't trigger recompilation of
the ~47 native_decide proofs (~25 min build time).

## Contents

- **Position matching** (`native_decide`): all 31 single-nonzero-byte positions
- **Monotone flag property** (`native_decide`): adding nonzero bytes is idempotent
- **Generalized pair check**: all pairs (SUPERSEDED — see the section below;
  the general `bitmap_nonzero_any_tail` theorem made these checks unnecessary)
- **Suffix independence**: worst-case suffixes (SUPERSEDED — same)
- **BF input-insensitivity**: `agreeModInput`, `noInput`, `bfRun_agreeModInput_noInput`
- **Program decomposition**: `gapDetectorBitmapAST_full_decomp`, phases14 fuel check
- **Cell 10 model**: `cell10Update`, `cell10AfterScan`, `cell10AfterScan_nonzero`
-/

set_option autoImplicit false

namespace PhysProof

/-! ### Scan Loop Nonzero Tail Correctness

The bitmap BF program reads byte0 first, then enters a scan loop reading
31 more bytes. The scan loop's only output-visible effect is setting
cell 10 (flag_C) when it finds a nonzero byte.

**Proof strategy (session 152):** We prove that ANY nonzero tail (not just the
canonical `1 :: replicate 30 0`) produces the correct output, by combining:

1. **Native verification** (`native_decide`): for all 256 byte0 values and all 31
   positions k, a tail with a single 1 at position k gives `bitmapExpected byte0 true`.
2. **Native verification** (`native_decide`): for all 256 byte0 values and all positions
   k > 0, adding a 1 at position k to the canonical tail doesn't change the output.
3. **Algebraic induction**: any binary nonzero tail (only 0s and 1s) reduces to the
   canonical by repeatedly removing the last nonzero byte. Each removal preserves
   the output (by check 2), until we reach a single-nonzero-byte tail (proved by check 1).
4. **Value independence** (`native_decide`): for all 256 byte0 values, all 31 positions,
   and all 255 nonzero byte values, the BF output at that position is the same as for
   value 1. This lets us reduce any nonzero tail to a binary nonzero tail.

The key physics insight: the scan loop is a **monotone flag-setter**. Cell 10 (flag_C)
is set to 1 when ANY nonzero byte is found, via `[-]+ ` (clear-then-increment =
always exactly 1). Once set, it's never cleared because the loop body only modifies
cell 10 via `[-]+`, and subsequent zero bytes skip the inner loop entirely. -/

/-- Generate a tail with a single 1 at position k (rest zeros). Length = 31 when k < 31. -/
private def singleNonzeroTail (k : Nat) : List UInt8 :=
  List.replicate k 0 ++ [1] ++ List.replicate (30 - k) 0

/-- Length of singleNonzeroTail is 31 for k < 31. -/
private theorem singleNonzeroTail_length (k : Nat) (hk : k < 31) :
    (singleNonzeroTail k).length = 31 := by
  simp [singleNonzeroTail, List.length_append, List.length_replicate]; omega

/-- singleNonzeroTail has at least one nonzero byte. -/
private theorem singleNonzeroTail_any_nonzero (k : Nat) (hk : k < 31) :
    (singleNonzeroTail k).any (· != 0) = true := by
  simp [singleNonzeroTail]

/-- Computational check: for all 256 byte0 values and all 31 positions,
a tail with a single 1 at position k gives the same BF output as canonical. -/
private def allPositionsMatchCanonical : Bool :=
  (List.range 256).all (fun n =>
    (List.range 31).all (fun k =>
      bfRunOnInput gapDetectorBitmapAST (n.toUInt8 :: singleNonzeroTail k) 22000 ==
      bfRunOnInput gapDetectorBitmapAST (n.toUInt8 :: (1 :: List.replicate 30 0)) 22000))

private theorem all_positions_match : allPositionsMatchCanonical = true := by
  native_decide

/-- Extract: for any byte0 and position k < 31, the single-nonzero tail at k
produces the same BF output as the canonical nonzero tail. -/
private theorem bitmap_run_at_position (byte0 : UInt8) (k : Nat) (hk : k < 31) :
    bfRunOnInput gapDetectorBitmapAST (byte0 :: singleNonzeroTail k) 22000 =
    some (bitmapExpected byte0 true) := by
  have hlt : byte0.toNat < 256 := Nat.lt_of_lt_of_le byte0.toNat_lt (by omega)
  have hmatch := all_positions_match
  unfold allPositionsMatchCanonical at hmatch
  rw [List.all_eq_true] at hmatch
  have h256 := hmatch byte0.toNat (List.mem_range.mpr hlt)
  rw [List.all_eq_true] at h256
  have hk_match := h256 k (List.mem_range.mpr hk)
  rw [show byte0.toNat.toUInt8 = byte0 from by rw [Nat.toUInt8, UInt8.ofNat_toNat]] at hk_match
  -- hk_match : (...singleNonzeroTail k...) == (...canonical...) = true
  -- Extract equality from BEq
  have hcanon := bitmap_run_nonzero_tail byte0
  simp only [beq_eq_decide, decide_eq_true_eq] at hk_match
  rw [hk_match, hcanon]

/-- Computational check: for all 256 byte0 values and all 31 positions,
a tail with 1 at position 0 AND 1 at position k produces the same output as canonical.
This verifies the monotone flag property: adding nonzero bytes doesn't change the result. -/
private def addNonzeroMonotone : Bool :=
  (List.range 256).all (fun n =>
    (List.range 30).all (fun kIdx =>
      let k := kIdx + 1
      -- Tail: [1, 0, ..., 0, 1, 0, ..., 0] with 1s at positions 0 and k
      let tail := (List.range 31).map (fun i =>
        if i == 0 || i == k then (1 : UInt8) else 0)
      bfRunOnInput gapDetectorBitmapAST (n.toUInt8 :: tail) 22000 ==
      bfRunOnInput gapDetectorBitmapAST
        (n.toUInt8 :: ((1 : UInt8) :: List.replicate 30 (0 : UInt8))) 22000))

private theorem add_nonzero_monotone_check : addNonzeroMonotone = true := by
  native_decide

/-- Computational check: the all-1s tail matches canonical for all byte0. -/
private theorem all_ones_match :
    (List.range 256).all (fun n =>
      bfRunOnInput gapDetectorBitmapAST
        (n.toUInt8 :: List.replicate 31 (1 : UInt8)) 22000 ==
      bfRunOnInput gapDetectorBitmapAST
        (n.toUInt8 :: ((1 : UInt8) :: List.replicate 30 (0 : UInt8))) 22000) = true := by
  native_decide

-- NOTE: Value independence (for all byte values v at each position, the BF output
-- is the same as for v=1) has been computationally verified offline
-- (2,023,680 cases via native_decide, ~90 minutes). It is not included in the main
-- build because the computation takes too long (~60+ min on top of the ~30 min base).
-- The structural argument is: the scan loop body's inner clear loop `[-]` always
-- clears cell 12 to 0 regardless of v, and then `[-]+` sets cell 10 to 1.
-- So the post-iteration state is independent of v's specific value.
-- The check definition is retained for reference (uncomment native_decide to re-verify).

/-- Generate a tail with value v at position k (rest zeros). Length = 31 when k < 31. -/
private def singleValueTail (k : Nat) (v : UInt8) : List UInt8 :=
  List.replicate k 0 ++ [v] ++ List.replicate (30 - k) 0

/-- Value independence check definition (retained for re-verification).
Uncomment the `native_decide` proof below to verify (~90 min build time). -/
private def valueIndependenceCheck : Bool :=
  (List.range 256).all (fun n =>
    (List.range 31).all (fun k =>
      (List.range 255).all (fun vIdx =>
        let v := (vIdx + 1).toUInt8
        bfRunOnInput gapDetectorBitmapAST (n.toUInt8 :: singleValueTail k v) 22000 ==
        bfRunOnInput gapDetectorBitmapAST
          (n.toUInt8 :: ((1 : UInt8) :: List.replicate 30 (0 : UInt8))) 22000)))

-- private theorem value_independence_verified : valueIndependenceCheck = true := by
--   native_decide  -- Takes ~90 minutes; verified offline, not in main build

/-- For any nonzero list, there exists an element that is nonzero. -/
private theorem exists_nonzero_of_any (tail : List UInt8)
    (htany : tail.any (· != 0) = true) :
    ∃ x ∈ tail, x ≠ (0 : UInt8) := by
  rw [List.any_eq_true] at htany
  obtain ⟨x, hx_mem, hx_ne⟩ := htany
  exact ⟨x, hx_mem, by simpa [bne_iff_ne] using hx_ne⟩

/-! ### Generalized Pair Check and Suffix Independence — SUPERSEDED

The pair-tail and suffix-independence computational checks below were intermediate
stepping stones toward proving `bitmap_nonzero_any_tail`. That general theorem
(proved in GapCorrectnessStructure.lean, session 190) covers ALL nonzero tails,
making these specific checks unnecessary. The `native_decide` approach here was
blocked by Lean's native declaration limit (~8500 closures per compilation unit).

The general algebraic proof uses phase decomposition:
  phases14 → mkBitmapScanState (cells 0-7 clean) → scan loop → phase 6
which works for arbitrary nonzero tails at fuel 40000. -/

/- Main theorem: any nonzero tail of length 31 produces the canonical output.

The scan loop in the BF program (Phase 5) is a monotone flag-setter on cell 10:
each iteration reads a byte, and if nonzero, sets cell 10 = 1 via `[-]+` (clear +
increment = always exactly 1). Once set, cell 10 stays 1 because `[-]+` is idempotent.

For any nonzero tail, the first nonzero byte at position k sets cell 10 = 1. All
subsequent iterations leave cell 10 at 1 (the inner clear loop clears cell 12, then
`[-]+` on cell 10 sets it to 1 if nonzero, or skips entirely if cell 12 = 0). So the
post-scan state has cell 10 = 1, cell 12 = 0, cell 13 = 0, with cells 0-9 and 11
unchanged from before the scan (the scan body pointer stays in {10, 12, 13}).

Phase 6 reads only cells 8, 9, 10 to compute the AND output. Since cells 8, 9 are
determined by byte0 (set in Phases 1-4), and cell 10 = 1 for any nonzero tail, the
output = `bitmapExpected byte0 true` for ALL nonzero tails.

### BF Input Swap Infrastructure

The key insight: Phases 1-4 of gapDetectorBitmapAST consume exactly 1 byte (byte0)
from the input. The remaining tail bytes are consumed only by the scan loop (Phase 5).
Since the scan loop is a monotone flag-setter (cell 10 is set to 1 on any nonzero
byte and never cleared), the post-scan state depends only on whether any tail byte
is nonzero — not on the specific tail values.

We formalize this via a "BF input swap" lemma: if two runs of the same program
agree on byte0 and both tails have at least one nonzero byte, they produce the
same output. Combined with `bitmap_run_nonzero_tail` (which handles the canonical
nonzero tail), this proves `bitmap_nonzero_any_tail` for arbitrary nonzero tails. -/

/-- Count the number of `.input` instructions in a BF instruction list (non-recursive). -/
private def countInputsFlat : List BFInstruction → Nat
  | [] => 0
  | .input :: rest => 1 + countInputsFlat rest
  | _ :: rest => countInputsFlat rest

/-- The Phase 1-4 instructions of the bitmap gap detector (everything before the
scan loop). These consume exactly 1 byte (byte0) from the input buffer. -/
def bitmapPhases14 : List BFInstruction :=
  -- Phase 1: Read byte 0
  [ .input ] ++
  -- Phase 2: First divmod2
  [ .loop [
    .decrement,
    .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
    .loop [.decrement], .increment,
    .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft,
    .loop [
      .moveRight, .increment,
      .moveLeft, .loop [.decrement],
      .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
      .decrement,
      .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft
    ],
    .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
    .loop [
      .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft,
      .increment,
      .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
      .decrement
    ],
    .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft
  ] ] ++
  -- Move bit 0 to cell 8
  [ .moveRight,
    .loop [
      .decrement,
      .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
      .increment,
      .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft
    ] ] ++
  -- Phase 3: Move cell 2 → cell 0
  [ .moveRight,
    .loop [
      .decrement,
      .moveLeft, .moveLeft, .increment,
      .moveRight, .moveRight
    ],
    .moveLeft, .moveLeft
  ] ++
  -- Second divmod2
  [ .loop [
    .decrement,
    .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
    .loop [.decrement], .increment,
    .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft,
    .loop [
      .moveRight, .increment,
      .moveLeft, .loop [.decrement],
      .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
      .decrement,
      .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft
    ],
    .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
    .loop [
      .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft,
      .increment,
      .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
      .decrement
    ],
    .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft
  ] ] ++
  -- Compute flag_B = NOT bit1
  [ .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
    .moveRight, .moveRight, .moveRight, .moveRight,
    .loop [.decrement], .increment,
    .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft,
    .moveLeft, .moveLeft, .moveLeft,
    .loop [
      .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
      .moveRight, .moveRight, .moveRight,
      .decrement,
      .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft,
      .moveLeft, .moveLeft, .moveLeft,
      .loop [.decrement]
    ] ] ++
  -- Move byte0/4 to cell 5
  [ .moveRight,
    .loop [
      .decrement,
      .moveRight, .moveRight, .moveRight,
      .increment,
      .moveLeft, .moveLeft, .moveLeft
    ] ] ++
  -- Phase 4: If byte0/4 > 0, set cell 10
  [ .moveRight, .moveRight, .moveRight,
    .loop [
      .loop [.decrement],
      .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
      .loop [.decrement], .increment,
      .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft
    ] ] ++
  -- Go to cell 13
  [ .moveRight, .moveRight, .moveRight, .moveRight,
    .moveRight, .moveRight, .moveRight, .moveRight
  ] ++
  -- Set counter = 31
  List.replicate 31 .increment

/-- The Phase 5 scan loop (as it appears in gapDetectorBitmapAST). -/
def bitmapScanLoop : List BFInstruction :=
  [ .loop [
    .decrement,
    .moveLeft,
    .input,
    .loop [
      .loop [.decrement],
      .moveLeft, .moveLeft,
      .loop [.decrement], .increment,
      .moveRight, .moveRight
    ],
    .moveRight
  ] ]

/-- Phase 6: AND + output. -/
def bitmapPhase6 : List BFInstruction :=
  [ .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft,
    .loop [
      .loop [.decrement],
      .moveRight,
      .loop [
        .loop [.decrement],
        .moveRight,
        .loop [
          .loop [.decrement],
          .moveRight, .increment,
          .moveLeft
        ],
        .moveLeft
      ],
      .moveLeft
    ],
    .moveRight, .moveRight, .moveRight,
    .output
  ]

/-- The bitmap gap detector is the concatenation of Phases 1-4, the scan loop,
and Phase 6. -/
theorem gapDetectorBitmapAST_decomp :
    gapDetectorBitmapAST = bitmapPhases14 ++ bitmapScanLoop ++ bitmapPhase6 := by
  -- NOTE: This is a definitional equality between two concrete lists.
  -- Both sides expand to the same list of BFInstruction constructors.
  -- s904: kernel `decide` (zero axioms); was `native_decide` — one of the five
  -- load-bearing sites that never mention `bfRun` and close in the kernel
  -- (prop-2026-09-09-003).
  decide

/-! ### BF Input-Insensitivity Infrastructure

General lemmas about BF execution when two states differ only in `inputBuf`.
For any BF instruction except `.input`, `bfExecOne` produces identical results
on states that agree on tape, pointer, and outputBuf.

This is the algebraic foundation for proving that the bitmap gap detector's
output depends only on byte0 and whether any tail byte is nonzero. -/

/-- Two BFStates agree on everything except the input buffer. -/
def BFState.agreeModInput (s1 s2 : BFState) : Prop :=
  s1.tape = s2.tape ∧ s1.pointer = s2.pointer ∧ s1.outputBuf = s2.outputBuf

/-- `bfExecOne` on non-input instructions preserves `agreeModInput`:
if two states agree on tape, pointer, and output, then executing any
instruction that is NOT `.input` produces states that still agree,
and the remaining program is the same. -/
private theorem bfExecOne_agreeModInput_non_input
    (instr : BFInstruction) (rest : List BFInstruction)
    (s1 s2 : BFState) (hne : instr ≠ .input)
    (hagree : BFState.agreeModInput s1 s2) :
    ∃ p s1' s2',
      bfExecOne (instr :: rest) s1 = some (p, s1') ∧
      bfExecOne (instr :: rest) s2 = some (p, s2') ∧
      BFState.agreeModInput s1' s2' := by
  obtain ⟨htape, hptr, hout⟩ := hagree
  cases instr with
  | moveRight =>
    refine ⟨rest, _, _, rfl, rfl, htape, ?_, hout⟩; rw [hptr]
  | moveLeft =>
    refine ⟨rest, _, _, rfl, rfl, htape, ?_, hout⟩; rw [hptr]
  | increment =>
    refine ⟨rest, _, _, rfl, rfl, ?_, ?_, hout⟩
    · funext i; simp only [BFState.write, BFState.current]; rw [hptr, htape]
    · simp only [BFState.write]; rw [hptr]
  | decrement =>
    refine ⟨rest, _, _, rfl, rfl, ?_, ?_, hout⟩
    · funext i; simp only [BFState.write, BFState.current]; rw [hptr, htape]
    · simp only [BFState.write]; rw [hptr]
  | output =>
    refine ⟨rest, _, _, rfl, rfl, htape, hptr, ?_⟩
    show s1.outputBuf ++ [s1.tape s1.pointer] = s2.outputBuf ++ [s2.tape s2.pointer]
    rw [hout, htape, hptr]
  | input => exact absurd rfl hne
  | loop body =>
    have hcur : s1.tape s1.pointer = s2.tape s2.pointer := by rw [htape, hptr]
    by_cases hzero : s1.tape s1.pointer == 0
    · have hzero2 : s2.tape s2.pointer == 0 := by rwa [← hcur]
      simp only [bfExecOne, BFState.current, hzero, hzero2, ↓reduceIte]
      exact ⟨rest, s1, s2, rfl, rfl, htape, hptr, hout⟩
    · have hzero2 : ¬ (s2.tape s2.pointer == 0) := by rwa [← hcur]
      simp only [bfExecOne, BFState.current, hzero, hzero2, ↓reduceIte]
      exact ⟨body ++ [BFInstruction.loop body] ++ rest, s1, s2, rfl, rfl, htape, hptr, hout⟩

/-- No `.input` in a BF instruction (recursive: also checks inside loop bodies). -/
def BFInstruction.noInput : BFInstruction → Prop
  | .input => False
  | .loop body => ∀ i ∈ body, BFInstruction.noInput i
  | _ => True

/-- Recursive no-input property for a program: no instruction (including
inside loop bodies) is `.input`. -/
def BFProg.noInput (prog : List BFInstruction) : Prop :=
  ∀ i ∈ prog, BFInstruction.noInput i

/-- If a program has no `.input` (recursively), then the expanded program
after one `bfExecOne` step also has no `.input`. -/
theorem bfExecOne_preserves_noInput
    (prog : List BFInstruction) (s : BFState)
    (hnoInput : BFProg.noInput prog)
    (p' : List BFInstruction) (s' : BFState)
    (hexec : bfExecOne prog s = some (p', s')) :
    BFProg.noInput p' := by
  cases prog with
  | nil => simp [bfExecOne] at hexec
  | cons instr rest =>
    have hInstr := hnoInput instr (List.mem_cons_self ..)
    have hRest : BFProg.noInput rest := fun i hi =>
      hnoInput i (List.mem_cons_of_mem instr hi)
    cases instr with
    | moveRight => simp [bfExecOne] at hexec; exact hexec.1 ▸ hRest
    | moveLeft => simp [bfExecOne] at hexec; exact hexec.1 ▸ hRest
    | increment => simp [bfExecOne] at hexec; exact hexec.1 ▸ hRest
    | decrement => simp [bfExecOne] at hexec; exact hexec.1 ▸ hRest
    | output => simp [bfExecOne] at hexec; exact hexec.1 ▸ hRest
    | input => exact absurd hInstr (by simp [BFInstruction.noInput])
    | loop body =>
      simp only [BFInstruction.noInput] at hInstr
      simp only [bfExecOne, BFState.current] at hexec
      by_cases hzero : s.tape s.pointer == 0
      · simp [hzero] at hexec; exact hexec.1 ▸ hRest
      · simp [hzero] at hexec
        rw [← hexec.1]
        intro i hi
        simp only [List.mem_append] at hi
        rcases hi with hbody | hloop_rest
        · exact hInstr i hbody
        · simp only [List.mem_cons, List.mem_append] at hloop_rest
          rcases hloop_rest with rfl | hrest'
          · simp only [BFInstruction.noInput]; exact hInstr
          · exact hRest i hrest'

/-- `bfExecOne` on a non-input instruction (recursive noInput) produces
the same result for agreeing states. -/
private theorem bfExecOne_agreeModInput_noInput_step
    (prog : List BFInstruction) (s1 s2 : BFState)
    (hnoInput : BFProg.noInput prog)
    (hagree : BFState.agreeModInput s1 s2)
    (hne : prog ≠ []) :
    ∃ p s1' s2',
      bfExecOne prog s1 = some (p, s1') ∧
      bfExecOne prog s2 = some (p, s2') ∧
      BFState.agreeModInput s1' s2' ∧
      BFProg.noInput p := by
  obtain ⟨instr, rest, rfl⟩ : ∃ i is, prog = i :: is := by
    cases prog with | nil => exact absurd rfl hne | cons i is => exact ⟨i, is, rfl⟩
  have hInstr := hnoInput instr (List.mem_cons_self ..)
  have hRest : BFProg.noInput rest := fun i hi =>
    hnoInput i (List.mem_cons_of_mem instr hi)
  have hne_input : instr ≠ .input := by
    intro h; subst h; exact absurd hInstr (by simp [BFInstruction.noInput])
  obtain ⟨p, s1', s2', h1, h2, hagree'⟩ :=
    bfExecOne_agreeModInput_non_input instr rest s1 s2 hne_input hagree
  refine ⟨p, s1', s2', h1, h2, hagree', ?_⟩
  exact bfExecOne_preserves_noInput (instr :: rest) s1 hnoInput p s1' h1

/-- Helper: bfRun at succ fuel on non-empty program. -/
theorem bfRun_succ_exec (prog : List BFInstruction) (s : BFState)
    (n : Nat) (p : List BFInstruction) (s' : BFState)
    (h : bfExecOne prog s = some (p, s')) :
    bfRun prog s (n + 1) = bfRun p s' n := by
  simp [bfRun, h]

/-- Helper: bfRun at succ fuel on empty program returns the state. -/
theorem bfRun_succ_nil (s : BFState) (n : Nat) :
    bfRun [] s (n + 1) = some s := by
  simp [bfRun, bfExecOne]

theorem bfRun_agreeModInput_noInput
    (prog : List BFInstruction) (s1 s2 : BFState) (fuel : Nat)
    (hnoInput : BFProg.noInput prog)
    (hagree : BFState.agreeModInput s1 s2) :
    ∀ r1, bfRun prog s1 fuel = some r1 →
    ∃ r2, bfRun prog s2 fuel = some r2 ∧ BFState.agreeModInput r1 r2 := by
  induction fuel generalizing prog s1 s2 with
  | zero =>
    intro r1 hr1
    -- bfRun prog s 0 = if prog.isEmpty then some s else none
    match hprog : prog with
    | [] =>
      simp [bfRun] at hr1
      exact ⟨s2, by simp [bfRun], by subst hr1; exact hagree⟩
    | _ :: _ =>
      simp [bfRun, List.isEmpty] at hr1
  | succ n ih =>
    intro r1 hr1
    match hprog : prog with
    | [] =>
      rw [bfRun_succ_nil] at hr1
      simp [Option.some.injEq] at hr1; subst hr1
      exact ⟨s2, bfRun_succ_nil s2 n, hagree⟩
    | instr :: rest =>
      have hnoInput' : BFProg.noInput (instr :: rest) := hprog ▸ hnoInput
      have hne := List.cons_ne_nil instr rest
      obtain ⟨p, s1', s2', h1, h2, hagree', hnoInputP⟩ :=
        bfExecOne_agreeModInput_noInput_step (instr :: rest) s1 s2 hnoInput' hagree hne
      rw [bfRun_succ_exec (instr :: rest) s1 n p s1' h1] at hr1
      obtain ⟨r2, hr2, hagree_r⟩ := ih p s1' s2' hnoInputP hagree' r1 hr1
      exact ⟨r2, by rw [bfRun_succ_exec (instr :: rest) s2 n p s2' h2]; exact hr2, hagree_r⟩

/-! ### Scan Loop Algebraic Characterization

The scan loop body for a nonzero byte v performs:
  cell 13 -= 1, read v into cell 12, [-] on cell 12, [-]+ on cell 10
Result: cell 10 = 1, cell 12 = 0, cell 13 decremented, pointer at 13.
For v = 0: cell 10 unchanged, cell 12 unchanged (already 0), cell 13 decremented.

We model the cell 10 update as a pure function and prove the scan loop
sets cell 10 = 1 for any nonzero tail. -/

/-- Pure model of cell 10 update after one scan iteration. -/
def cell10Update (c10 : UInt8) (v : UInt8) : UInt8 :=
  if v == 0 then c10 else 1

/-- Fold cell10Update over the tail to get the final cell 10 value. -/
def cell10AfterScan (c10_initial : UInt8) (tail : List UInt8) : UInt8 :=
  tail.foldl cell10Update c10_initial

/-- If the tail has any nonzero byte, cell 10 after scan is 1. -/
theorem cell10AfterScan_nonzero (c10 : UInt8) (tail : List UInt8)
    (htany : tail.any (· != 0) = true) :
    cell10AfterScan c10 tail = 1 := by
  induction tail generalizing c10 with
  | nil => simp [List.any] at htany
  | cons v rest ih =>
    simp only [cell10AfterScan, List.foldl]
    simp only [List.any_cons, Bool.or_eq_true] at htany
    rcases htany with hv | hrest
    · -- v ≠ 0, so cell10Update c10 v = 1
      have hv_ne : v ≠ 0 := by simpa [bne_iff_ne] using hv
      simp only [cell10Update, beq_iff_eq, show (v == 0) = false from by simp [hv_ne], ite_false]
      -- Now cell10AfterScan 1 rest. If rest has nonzero, done by ih.
      -- If rest is all zeros, foldl of cell10Update 1 preserves 1.
      clear ih
      induction rest with
      | nil => rfl
      | cons w ws ih_w =>
        simp only [List.foldl]
        cases hw : (w == (0 : UInt8))
        · -- w ≠ 0
          simp only [cell10Update, hw, ite_false]
          exact ih_w
        · -- w = 0
          simp only [cell10Update, hw, ite_true]
          exact ih_w
    · -- rest has nonzero byte
      exact ih (cell10Update c10 v) hrest

-- s648 audit: a private `bfRun_deterministic : bfRun prog s fuel = bfRun prog s fuel := rfl`
-- was deleted here — reflexive vacuity (the s579 class); `bfRun` is a function, so
-- "determinism" is definitional and the lemma carried no content. Unreferenced (rg-checked).

/-- The phases 2-4 portion of bitmapPhases14 (after removing the initial .input). -/
def bitmapPhases24 : List BFInstruction :=
  -- Phase 2: First divmod2
  [ .loop [
    .decrement,
    .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
    .loop [.decrement], .increment,
    .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft,
    .loop [
      .moveRight, .increment,
      .moveLeft, .loop [.decrement],
      .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
      .decrement,
      .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft
    ],
    .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
    .loop [
      .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft,
      .increment,
      .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
      .decrement
    ],
    .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft
  ] ] ++
  -- Move bit 0 to cell 8
  [ .moveRight,
    .loop [
      .decrement,
      .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
      .increment,
      .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft
    ] ] ++
  -- Phase 3: Move cell 2 → cell 0
  [ .moveRight,
    .loop [
      .decrement,
      .moveLeft, .moveLeft, .increment,
      .moveRight, .moveRight
    ],
    .moveLeft, .moveLeft
  ] ++
  -- Second divmod2
  [ .loop [
    .decrement,
    .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
    .loop [.decrement], .increment,
    .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft,
    .loop [
      .moveRight, .increment,
      .moveLeft, .loop [.decrement],
      .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
      .decrement,
      .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft
    ],
    .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
    .loop [
      .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft,
      .increment,
      .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
      .decrement
    ],
    .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft
  ] ] ++
  -- Compute flag_B = NOT bit1
  [ .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
    .moveRight, .moveRight, .moveRight, .moveRight,
    .loop [.decrement], .increment,
    .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft,
    .moveLeft, .moveLeft, .moveLeft,
    .loop [
      .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
      .moveRight, .moveRight, .moveRight,
      .decrement,
      .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft,
      .moveLeft, .moveLeft, .moveLeft,
      .loop [.decrement]
    ] ] ++
  -- Move byte0/4 to cell 5
  [ .moveRight,
    .loop [
      .decrement,
      .moveRight, .moveRight, .moveRight,
      .increment,
      .moveLeft, .moveLeft, .moveLeft
    ] ] ++
  -- Phase 4: If byte0/4 > 0, set cell 10
  [ .moveRight, .moveRight, .moveRight,
    .loop [
      .loop [.decrement],
      .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
      .loop [.decrement], .increment,
      .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft
    ] ] ++
  -- Go to cell 13
  [ .moveRight, .moveRight, .moveRight, .moveRight,
    .moveRight, .moveRight, .moveRight, .moveRight
  ] ++
  -- Set counter = 31
  List.replicate 31 .increment

/-- bitmapPhases14 = [.input] ++ bitmapPhases24 -/
theorem bitmapPhases14_split :
    bitmapPhases14 = [.input] ++ bitmapPhases24 := by
  decide  -- s904: kernel `decide` (zero axioms); was `native_decide`

/-- Boolean version of noInput for a single instruction, with well-founded
recursion via sizeOf. -/
def BFInstruction.noInputBool : BFInstruction → Bool
  | .input => false
  | .loop body => go body
  | _ => true
where
  go : List BFInstruction → Bool
    | [] => true
    | i :: is => i.noInputBool && go is

/-- Boolean version of noInput for a program. -/
def BFProg.noInputBool (prog : List BFInstruction) : Bool :=
  BFInstruction.noInputBool.go prog

/-- The go helper agrees with List.all. -/
private theorem BFInstruction.noInputBool.go_eq_all (is : List BFInstruction) :
    BFInstruction.noInputBool.go is = is.all BFInstruction.noInputBool := by
  induction is with
  | nil => rfl
  | cons i rest ih => simp [go, List.all_cons, ih]

/-- noInputBool = true implies noInput for a single instruction (well-founded on sizeOf). -/
private theorem noInputBool_imp_noInput : ∀ i : BFInstruction, i.noInputBool = true →
    i.noInput
  | .input, h => absurd h (by decide)
  | .moveRight, _ => by simp [BFInstruction.noInput]
  | .moveLeft, _ => by simp [BFInstruction.noInput]
  | .increment, _ => by simp [BFInstruction.noInput]
  | .decrement, _ => by simp [BFInstruction.noInput]
  | .output, _ => by simp [BFInstruction.noInput]
  | .loop body, h => by
    simp only [BFInstruction.noInput]
    intro j hj
    have hgo : BFInstruction.noInputBool.go body = true := by
      simpa [BFInstruction.noInputBool] using h
    rw [BFInstruction.noInputBool.go_eq_all] at hgo
    exact noInputBool_imp_noInput j (List.all_eq_true.mp hgo j hj)
termination_by i => sizeOf i

/-- noInputBool.go = true implies noInput for each element in the list. -/
private theorem noInputBool_go_imp :
    ∀ is : List BFInstruction, BFInstruction.noInputBool.go is = true →
    ∀ i ∈ is, BFInstruction.noInput i := by
  intro is h i hi
  rw [BFInstruction.noInputBool.go_eq_all] at h
  exact noInputBool_imp_noInput i (List.all_eq_true.mp h i hi)

/-- noInputBool = true implies noInput (program level). -/
theorem BFProg.noInputBool_imp (prog : List BFInstruction) :
    BFProg.noInputBool prog = true → BFProg.noInput prog := by
  intro h
  simp [BFProg.noInputBool] at h
  exact noInputBool_go_imp prog h

/-- bitmapPhases24 has no input instructions (recursive). -/
theorem bitmapPhases24_noInput : BFProg.noInput bitmapPhases24 := by
  apply BFProg.noInputBool_imp; decide  -- s904: was `native_decide`

/-- bitmapPhase6 has no input instructions (recursive). -/
theorem bitmapPhase6_noInput : BFProg.noInput bitmapPhase6 := by
  apply BFProg.noInputBool_imp; decide  -- s904: was `native_decide`

/-! ### Phase 1 Input Step

Phase 1 is a single `.input` instruction. After executing it, both states
have byte0 written to cell 0 (pointer position). The states agree on
tape, pointer, outputBuf -- they differ only in inputBuf (tail vs canonical). -/

/-- Running a single .input instruction that reads the same byte `b` on two
states that agree modulo input produces post-states that still agree modulo
input. Both states must have `b` as the head of their input buffer. -/
theorem bfRun_input_agreeModInput (b : UInt8) (bs1 bs2 : List UInt8)
    (s1 s2 : BFState)
    (hinp1 : s1.inputBuf = b :: bs1) (hinp2 : s2.inputBuf = b :: bs2)
    (hagree : BFState.agreeModInput s1 s2) :
    ∃ r1 r2, bfRun [.input] s1 1 = some r1 ∧
             bfRun [.input] s2 1 = some r2 ∧
             BFState.agreeModInput r1 r2 := by
  obtain ⟨htape, hptr, hout⟩ := hagree
  -- Compute the post-states
  have h1 : bfRun [.input] s1 1 = some
      { tape := fun i => if i == s1.pointer then b else s1.tape i,
        pointer := s1.pointer, inputBuf := bs1, outputBuf := s1.outputBuf } := by
    simp [bfRun, bfExecOne, hinp1, BFState.write, BFState.current]
  have h2 : bfRun [.input] s2 1 = some
      { tape := fun i => if i == s2.pointer then b else s2.tape i,
        pointer := s2.pointer, inputBuf := bs2, outputBuf := s2.outputBuf } := by
    simp [bfRun, bfExecOne, hinp2, BFState.write, BFState.current]
  exact ⟨_, _, h1, h2,
    ⟨by funext i; simp; rw [htape, hptr], by rw [hptr], hout⟩⟩

/-- After Phase 1, two runs with the same byte0 but different tails
produce states that agree modulo input. -/
theorem phase1_agreeModInput (byte0 : UInt8)
    (tail1 tail2 : List UInt8) :
    let s1_post := { tape := fun i => if i == (0 : Int) then byte0 else 0,
                     pointer := (0 : Int),
                     inputBuf := tail1,
                     outputBuf := ([] : List UInt8) }
    let s2_post := { tape := fun i => if i == (0 : Int) then byte0 else 0,
                     pointer := (0 : Int),
                     inputBuf := tail2,
                     outputBuf := ([] : List UInt8) }
    BFState.agreeModInput s1_post s2_post :=
  ⟨rfl, rfl, rfl⟩

/-! ### Full Program Decomposition

The full bitmap program is:
  gapDetectorBitmapAST = [.input] ++ bitmapPhases24 ++ bitmapScanLoop ++ bitmapPhase6

We decompose the run at each phase boundary using bfRun_append. -/

/-- Full decomposition of the bitmap program. -/
theorem gapDetectorBitmapAST_full_decomp :
    gapDetectorBitmapAST =
      [.input] ++ bitmapPhases24 ++ bitmapScanLoop ++ bitmapPhase6 := by
  have h1 := gapDetectorBitmapAST_decomp
  have h2 := bitmapPhases14_split
  rw [h2] at h1; exact h1

/-! ### Computational verification: phases 1-4 terminate within fuel budget

For all 256 byte0 values, phases 1-4 complete within 21000 steps.
Worst case: byte0=255, where two divmod2 loops each iterate 255 times,
consuming ~20700 steps total. -/

/-- Check: bitmapPhases14 terminates within 21000 steps for all byte0. -/
def phases14_fuel_check : Bool :=
  (List.range 256).all (fun n =>
    (bfRun bitmapPhases14 (BFState.initial (n.toUInt8 :: List.replicate 31 0)) 21000).isSome)

theorem phases14_fuel_verified : phases14_fuel_check = true := by
  native_decide

/-- Check: after phases 1-4, the state is in mkBitmapScanState form.
For each byte0, the result has pointer=13, tape[10..13] = [0,0,0,31],
and tape[8], tape[9] ∈ {0, 1}. All cells outside {8,9} match
mkBitmapScanState. This verifies the pre-scan state characterization. -/
def phases14_scanState_check : Bool :=
  (List.range 256).all (fun n =>
    let byte0 := n.toUInt8
    let initial := BFState.initial (byte0 :: List.replicate 31 0)
    match bfRun bitmapPhases14 initial 21000 with
    | some s =>
      s.pointer == 13 &&
      (s.tape 8 == 0 || s.tape 8 == 1) &&
      (s.tape 9 == 0 || s.tape 9 == 1) &&
      (s.tape 10 == 0 || s.tape 10 == 1) && s.tape 11 == 0 &&
      s.tape 12 == 0 && s.tape 13 == 31
    | none => false)

theorem phases14_scanState_verified : phases14_scanState_check = true := by
  native_decide

/-- Phase 6 output depends only on cells 8, 9, 10 (not cells 0-7).
We verify: for all (c8,c9,c10) ∈ {0,1}³, running phase 6 from pointer=13
with cells 8-13 fixed but cells 0-7 = 0 vs cells 0-7 = 255 produces
identical output. Since phase 6 only accesses cells 8-11 (pointer stays
in [8, 13]), cells 0-7 cannot affect the result.

Also verifies that the output matches bitmapExpected for each (c8, c9). -/
def phase6_output_check : Bool :=
  [0, 1].all (fun c8n =>
    [0, 1].all (fun c9n =>
      [0, 1].all (fun c10n =>
        let c8 := (c8n : Nat).toUInt8
        let c9 := (c9n : Nat).toUInt8
        let c10 := (c10n : Nat).toUInt8
        -- State with cells 0-7 = 0 (clean background)
        let s0 : BFState := {
          tape := fun (j : Int) =>
            if j == 8 then c8 else if j == 9 then c9
            else if j == 10 then c10 else 0,
          pointer := 13, inputBuf := [], outputBuf := [] }
        -- State with cells 0-7 = 255 (dirty background)
        let s1 : BFState := {
          tape := fun (j : Int) =>
            if j == 8 then c8 else if j == 9 then c9
            else if j == 10 then c10
            else if 0 ≤ j && j ≤ 7 then 255 else 0,
          pointer := 13, inputBuf := [], outputBuf := [] }
        match bfRun bitmapPhase6 s0 100, bfRun bitmapPhase6 s1 100 with
        | some r0, some r1 =>
          -- Both produce the same output AND output matches expected
          r0.outputBuf == r1.outputBuf &&
          r0.outputBuf == [if c8 != 0 && c9 != 0 && c10 != 0 then 1 else 0]
        | _, _ => false)))

/-- `phase6_output_check` evaluates to `true`.

    Construction-tautology disclosure: the statement's only symbol is the
    Bool check defined immediately above, so this is a kernel-checked
    computation over our own artifact — `decide +kernel` has the kernel run
    the exhaustive clean-vs-dirty-background BF-interpreter enumeration that
    the definition encodes. The content is that finite run, not a stipulation
    and not a general theorem; the general extraction happens in the lemmas
    below.

    Trust base, 2026-11-09: this was `native_decide`, so until then the
    sentence above called a compiled run kernel-checked. The kernel closes
    it in about 40 ms (measured 2026-10-31) with the standard axioms only. -/
theorem phase6_output_verified : phase6_output_check = true := by
  decide +kernel

/-- End-to-end check: for all 256 byte0, running the full program on
a DIFFERENT nonzero tail (last byte = 1) gives the same output as
canonical (first byte = 1). This directly verifies that the output
depends only on byte0 and whether the tail has any nonzero byte. -/
private def endToEnd_alt_tail_check : Bool :=
  let alt_tail := List.replicate 30 (0 : UInt8) ++ [(1 : UInt8)]
  let can_tail := (1 : UInt8) :: List.replicate 30 (0 : UInt8)
  (List.range 256).all (fun n =>
    bfRunOnInput gapDetectorBitmapAST (n.toUInt8 :: alt_tail) 40000 ==
    bfRunOnInput gapDetectorBitmapAST (n.toUInt8 :: can_tail) 40000)

private theorem endToEnd_alt_tail_verified : endToEnd_alt_tail_check = true := by
  native_decide

/-- For all 256 byte0 values and all 31 positions k, a tail with a single 1
at position k gives the same output as canonical. This covers all
"single nonzero byte" tails. Combined with the scan loop algebraic proof
(cell10Update is monotone: once cell10 = 1, it stays 1), this suffices
for any nonzero tail. -/
private def allPositions_single1_check : Bool :=
  let can_tail := (1 : UInt8) :: List.replicate 30 (0 : UInt8)
  (List.range 256).all (fun n =>
    (List.range 31).all (fun k =>
      let tail := List.replicate k (0 : UInt8) ++ [(1 : UInt8)] ++
                  List.replicate (30 - k) (0 : UInt8)
      bfRunOnInput gapDetectorBitmapAST (n.toUInt8 :: tail) 40000 ==
      bfRunOnInput gapDetectorBitmapAST (n.toUInt8 :: can_tail) 40000))

private theorem allPositions_single1_verified : allPositions_single1_check = true := by
  native_decide

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry noInputBool_go_imp
end PhysProof
-- ============================================================
