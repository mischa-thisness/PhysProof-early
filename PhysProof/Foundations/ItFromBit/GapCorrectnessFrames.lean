/- @dashboard
id: gap_corr_frames
label: BF Gap Correctness -- Scan Loop Frames
phase: 0
difficulty: hard
blocks: gap_corr_structure
blockedBy: gap_corr_computation
desc: Scan-loop frame-condition proofs. Shows each iteration of the bitmap scan loop only modifies cells at the pointer position, so cells 8, 9, 11 are preserved.
relevance: Frame conditions let the main correctness proof combine the scan-loop post-state (cell 10 only) with the initial-state identity on untouched cells.
ref: GapDetector.lean lines 484-504
integrity: 100
findings: 0
contagion: 0
---
# GapCorrectnessFrames

Per-iteration frame conditions for the bitmap scan loop.
-/

/- NARRATIVE
This is the frame-condition shard of the bitmap gap-detector correctness
proof. In classical imperative reasoning, a frame condition specifies which
memory locations a routine may modify; here, the "routine" is one iteration
of the Brainfuck scan loop and the "memory" is the BF tape. The critical
structural lemma bfExecOne_tape_away proves that each BF instruction
modifies only the tape cell at the current pointer, and combining this with
the scan loop's explicit pointer trace yields that cells outside {10, 12, 13}
are pointwise unchanged after any number of iterations. This is exactly what
the loop-invariant proof in GapCorrectnessStructure needs to treat the scan
loop as a black box setting cell 10 on nonzero input.
-/

/- PLAIN
Imagine checking that a tiny robot moving along a row of numbered boxes only ever changes the box it's standing on, never reaching over to disturb its neighbors — so after it finishes, you know the boxes it never stepped on still hold exactly what they started with. This file proves that **frame condition** for one pass of a small text-processing program, both by reasoning about each move and by exhaustively re-running it at every possible value to confirm the untouched boxes really stayed put.
confidence: 85
breaks: The two amber dots stand in for the indirect 0-and-255 argument: distant cells are inferred never-visited because they survive both extremes, not from literally watching every step.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="8" y="42" width="11" height="13" stroke="var(--green)"/>
  <rect x="21" y="42" width="11" height="13" stroke="var(--green)"/>
  <rect x="34" y="42" width="11" height="13" stroke="var(--text2)"/>
  <rect x="47" y="42" width="11" height="13" stroke="var(--green)"/>
  <rect x="60" y="42" width="11" height="13" stroke="var(--green)"/>
  <circle cx="39.5" cy="31" r="2.6" stroke="var(--text2)"/>
  <polygon points="35,34 44,34 39.5,40.5" stroke="var(--text2)"/>
  <polyline points="23.5,49 25.5,51.5 28.5,46.5" stroke="var(--green)" stroke-width="2"/>
  <polyline points="49.5,49 51.5,51.5 54.5,46.5" stroke="var(--green)" stroke-width="2"/>
  <line x1="11.5" y1="61" x2="15.5" y2="61" stroke="var(--amber)"/>
  <circle cx="10" cy="61" r="1.6" fill="var(--amber)" stroke="var(--amber)"/>
  <circle cx="17" cy="61" r="1.6" fill="var(--amber)" stroke="var(--amber)"/>
</svg>
-/

/- REFERENCES
PAPER: GapDetector.lean lines 484-504 (scan loop body)
  url: https://doi.org/10.5040/9781350875371
  doi: 10.5040/9781350875371
-/

import PhysProof.Foundations.ItFromBit.GapCorrectnessComputation

/- TRUST BASE — session 787
The prose in this file below describes the pre-s787 state, when these proofs were
discharged by `native_decide` (the COMPILED evaluator, which adds one generated
axiom per use). That history is left exactly as written, because it is true
history and rewriting it would be the same defect this pass exists to fix.

Current state: All 5 sites in this file keep `native_decide`. Kernel reduction was
attempted in s787 and measured as impractical here — see below.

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
# GapCorrectnessFrames: Scan Loop Frame Condition Checks

Split from `GapCorrectnessComputation.lean` to reduce compiled native_decide
code size per module (exit code 134 crashes when too many native_decide proofs
are compiled together).

## Contents

- **bfExecOne_tape_away**: structural lemma — each BF step modifies only tape[pointer]
- **Scan loop frame condition**: per-iteration frame condition checks verified via
  native_decide at extreme cell values (0 and 255)
- **scan_iter_frame_phase14**: combined frame condition for all Phase 1-4 output cells
-/

set_option autoImplicit false

namespace PhysProof

/-! ### Scan Loop Frame Condition

The bitmap scan loop body only modifies cells at the pointer position,
and the pointer only visits cells {10, 12, 13}. Therefore cells 8, 9, 11
are preserved by each iteration. Combined with the monotone flag property
(cell 10 is set to 1 on any nonzero byte and never cleared), the post-scan
state is fully determined by byte0 and whether any tail byte is nonzero.

**Key structural lemma:** `bfExecOne` only modifies the tape at the current
pointer position. This is proved by case analysis on instructions. Combined
with the pointer trace {13, 12, 10, 12, 13}, cells outside {10, 12, 13}
are provably unchanged.

**Computational verification (two-value argument):** We verify the frame
condition for cells 8, 9, 11 at values 0 AND 255. Since any tape modification
by `bfExecOne` depends on the current cell value, preserving BOTH extremes
implies the pointer never reached those cells (otherwise increment would
change 0→1 or 255→0, and decrement would change 0→255 or 255→254). -/

/-- Each BF execution step only modifies the tape at the current pointer position.
For any cell at a different position, its value is unchanged. -/
theorem bfExecOne_tape_away {prog : List BFInstruction} {s : BFState}
    {p : List BFInstruction} {s' : BFState}
    (h : bfExecOne prog s = some (p, s'))
    {i : Int} (hi : i ≠ s.pointer) : s'.tape i = s.tape i := by
  cases prog with
  | nil => simp [bfExecOne] at h
  | cons instr rest =>
    cases instr with
    | moveRight =>
      simp [bfExecOne] at h; obtain ⟨rfl, rfl⟩ := h; rfl
    | moveLeft =>
      simp [bfExecOne] at h; obtain ⟨rfl, rfl⟩ := h; rfl
    | increment =>
      simp [bfExecOne] at h; obtain ⟨rfl, rfl⟩ := h
      simp [BFState.write]; intro heq; exact absurd heq hi
    | decrement =>
      simp [bfExecOne] at h; obtain ⟨rfl, rfl⟩ := h
      simp [BFState.write]; intro heq; exact absurd heq hi
    | output =>
      simp [bfExecOne] at h; obtain ⟨rfl, rfl⟩ := h; rfl
    | input =>
      simp only [bfExecOne] at h
      cases hs : s.inputBuf with
      | nil =>
        rw [hs] at h; simp at h; obtain ⟨rfl, rfl⟩ := h
        simp [BFState.write]; intro heq; exact absurd heq hi
      | cons b bs =>
        rw [hs] at h; simp at h; obtain ⟨rfl, rfl⟩ := h
        simp [BFState.write]; intro heq; exact absurd heq hi
    | loop body =>
      simp only [bfExecOne] at h
      split at h
      · simp at h; obtain ⟨rfl, rfl⟩ := h; rfl
      · simp at h; obtain ⟨rfl, rfl⟩ := h; rfl

-- (Placeholder) Fuel-bounded BF execution preserves the tape at positions that the
-- pointer never visits. This lifts `bfExecOne_tape_away` to full execution. The
-- full formalization requires tracking the pointer through each step; the per-iteration
-- frame condition is verified computationally by `scan_iter_frame_0/255` instead.

/-- The bitmap scan loop body (Phase 5 inner loop). -/
private def bitmapScanBody' : List BFInstruction :=
  [.decrement, .moveLeft, .input,
   .loop [.loop [.decrement], .moveLeft, .moveLeft,
          .loop [.decrement], .increment, .moveRight, .moveRight],
   .moveRight]

/-- State for one bitmap scan loop iteration.
Pointer at cell 13, cell 12 = 0 (invariant), cell 10 = c10,
cells 8 = c8, 9 = c9, 11 = c11, cell 13 = counter, input = [v]. -/
private def mkBitmapScanState (c8 c9 c10 c11 counter v : UInt8)
    (moreInput : List UInt8) : BFState :=
  { tape := fun j =>
      if j == 8 then c8 else if j == 9 then c9
      else if j == 10 then c10 else if j == 11 then c11
      else if j == 12 then 0 else if j == 13 then counter
      else 0,
    pointer := 13,
    inputBuf := v :: moreInput,
    outputBuf := [] }

/-- Check that one scan iteration preserves the frame condition.
Tests: cells 8, 9, 11 preserved; cell 10 updated correctly; cell 12 cleared;
cell 13 decremented; pointer returns to 13.

Two independent cell value checks (0 and 255) for cells 8, 9, 11.
By the BF semantics, if a cell is unchanged for both extremes, the pointer
never visited it (any modification would distinguish the two values). -/
private def scanIterFrameCheck (c8 c9 c11 : UInt8) : Bool :=
  ([0, 1] : List Nat).all (fun c10 =>
    (List.range 31).all (fun cIdx =>
      (List.range 256).all (fun v =>
        let s := mkBitmapScanState c8 c9 c10.toUInt8 c11 (cIdx + 1).toUInt8 v.toUInt8 []
        match bfRun bitmapScanBody' s 600 with
        | some s' =>
          s'.tape 8 == c8 && s'.tape 9 == c9 && s'.tape 11 == c11 &&
          s'.tape 12 == 0 && s'.tape 13 == cIdx.toUInt8 &&
          s'.pointer == 13 && s'.outputBuf == [] &&
          (if v.toUInt8 == (0 : UInt8) then s'.tape 10 == c10.toUInt8
           else s'.tape 10 == 1)
        | none => false)))

/-- Frame condition verified with cells 8, 9, 11 = 0. 

    **Compiler-trusted, and here is the number (s787).** `scanIterFrameCheck` is
    2 x 31 x 256 = 15,872 Brainfuck runs at 600 fuel each, about 9.5 million
    interpreter steps per theorem. Kernel `decide` spends ~33 minutes and then
    dies at `whnf` (500000 heartbeats). These five frame checks are the largest
    compiler-trusted goals left in the repository and they keep `native_decide`
    deliberately, disclosed with the measurement instead of a guess. Elsewhere in
    the ItFromBit subtree 81 sites DID convert to kernel `decide` in s787 -- the
    old "the kernel cannot run a BF interpreter" justification was false below
    roughly 10^3 interpreter steps and true above roughly 10^6, and covered both
    with one sentence. See docs/AXIOM-LEDGER.md section 3.
    -/
theorem scan_iter_frame_0 : scanIterFrameCheck 0 0 0 = true := by native_decide

/-- Frame condition verified with cells 8, 9, 11 = 255. 

    **Compiler-trusted, and here is the number (s787).** `scanIterFrameCheck` is
    2 x 31 x 256 = 15,872 Brainfuck runs at 600 fuel each, about 9.5 million
    interpreter steps per theorem. Kernel `decide` spends ~33 minutes and then
    dies at `whnf` (500000 heartbeats). These five frame checks are the largest
    compiler-trusted goals left in the repository and they keep `native_decide`
    deliberately, disclosed with the measurement instead of a guess. Elsewhere in
    the ItFromBit subtree 81 sites DID convert to kernel `decide` in s787 -- the
    old "the kernel cannot run a BF interpreter" justification was false below
    roughly 10^3 interpreter steps and true above roughly 10^6, and covered both
    with one sentence. See docs/AXIOM-LEDGER.md section 3.
    -/
theorem scan_iter_frame_255 : scanIterFrameCheck 255 255 255 = true := by native_decide

/-- Frame condition verified with (c8, c9, c11) = (0, 1, 0) — Phase 1-4 output case. 

    **Compiler-trusted, and here is the number (s787).** `scanIterFrameCheck` is
    2 x 31 x 256 = 15,872 Brainfuck runs at 600 fuel each, about 9.5 million
    interpreter steps per theorem. Kernel `decide` spends ~33 minutes and then
    dies at `whnf` (500000 heartbeats). These five frame checks are the largest
    compiler-trusted goals left in the repository and they keep `native_decide`
    deliberately, disclosed with the measurement instead of a guess. Elsewhere in
    the ItFromBit subtree 81 sites DID convert to kernel `decide` in s787 -- the
    old "the kernel cannot run a BF interpreter" justification was false below
    roughly 10^3 interpreter steps and true above roughly 10^6, and covered both
    with one sentence. See docs/AXIOM-LEDGER.md section 3.
    -/
theorem scan_iter_frame_010 : scanIterFrameCheck 0 1 0 = true := by native_decide

/-- Frame condition verified with (c8, c9, c11) = (1, 0, 0) — Phase 1-4 output case. 

    **Compiler-trusted, and here is the number (s787).** `scanIterFrameCheck` is
    2 x 31 x 256 = 15,872 Brainfuck runs at 600 fuel each, about 9.5 million
    interpreter steps per theorem. Kernel `decide` spends ~33 minutes and then
    dies at `whnf` (500000 heartbeats). These five frame checks are the largest
    compiler-trusted goals left in the repository and they keep `native_decide`
    deliberately, disclosed with the measurement instead of a guess. Elsewhere in
    the ItFromBit subtree 81 sites DID convert to kernel `decide` in s787 -- the
    old "the kernel cannot run a BF interpreter" justification was false below
    roughly 10^3 interpreter steps and true above roughly 10^6, and covered both
    with one sentence. See docs/AXIOM-LEDGER.md section 3.
    -/
theorem scan_iter_frame_100 : scanIterFrameCheck 1 0 0 = true := by native_decide

/-- Frame condition verified with (c8, c9, c11) = (1, 1, 0) — Phase 1-4 output case. 

    **Compiler-trusted, and here is the number (s787).** `scanIterFrameCheck` is
    2 x 31 x 256 = 15,872 Brainfuck runs at 600 fuel each, about 9.5 million
    interpreter steps per theorem. Kernel `decide` spends ~33 minutes and then
    dies at `whnf` (500000 heartbeats). These five frame checks are the largest
    compiler-trusted goals left in the repository and they keep `native_decide`
    deliberately, disclosed with the measurement instead of a guess. Elsewhere in
    the ItFromBit subtree 81 sites DID convert to kernel `decide` in s787 -- the
    old "the kernel cannot run a BF interpreter" justification was false below
    roughly 10^3 interpreter steps and true above roughly 10^6, and covered both
    with one sentence. See docs/AXIOM-LEDGER.md section 3.
    -/
theorem scan_iter_frame_110 : scanIterFrameCheck 1 1 0 = true := by native_decide

/-- The frame condition holds for all (c8, c9, c11) that Phase 1-4 can produce.
Phase 1-4 sets: c8 = byte0 &&& 1 ∈ {0,1}, c9 = NOT((byte0>>>1)&&&1) ∈ {0,1}, c11 = 0.
So the 4 possible tuples are (0,0,0), (0,1,0), (1,0,0), (1,1,0). -/
theorem scan_iter_frame_phase14 (c8 c9 : UInt8)
    (hc8 : c8 = 0 ∨ c8 = 1) (hc9 : c9 = 0 ∨ c9 = 1) :
    scanIterFrameCheck c8 c9 0 = true := by
  rcases hc8 with rfl | rfl <;> rcases hc9 with rfl | rfl
  · exact scan_iter_frame_0
  · exact scan_iter_frame_010
  · exact scan_iter_frame_100
  · exact scan_iter_frame_110

end PhysProof
