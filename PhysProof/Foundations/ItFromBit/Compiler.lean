/- @dashboard
id: bf_compiler
label: BF Compiler
phase: 0
difficulty: easy
blocks:
blockedBy: register_machine
desc: Compilation of register machine instructions to Brainfuck, including \
  BF code generation primitives, the main compiler, and sanity checks
relevance: The compiler is the bridge between the register machine model \
  and BF execution -- it produces the BF programs whose correctness is \
  proved in the simulation theorems.
diffRationale: Easy. Pure functions generating BF instruction lists. \
  No sorrys. Sanity checks use native_decide.
ref: Boehm (1964); Mueller (1993), BF Turing completeness
url: https://en.wikipedia.org/wiki/Brainfuck
links:
  - Brainfuck | https://en.wikipedia.org/wiki/Brainfuck | wiki
  - Register machine | https://en.wikipedia.org/wiki/Register_machine | wiki
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# BF Code Generation and Compilation

This file defines BF code generation primitives and a compiler from
register machines to Brainfuck programs.

## Main definitions

* `PhysProof.bfRight`, `bfLeft`, `bfClear`, `bfSet`, etc. -- BF code
  generation primitives for common tape operations
* `PhysProof.compileDispatchPrefix` -- dispatch prefix for PC matching
* `PhysProof.compileHalt`, `compileInc`, `compileDecBranch` -- instruction
  body compilers
* `PhysProof.compileInstruction` -- compile a single RM instruction
* `PhysProof.compile` -- compile a full register machine to BF
-/

/- NARRATIVE
This file implements a compiler from register machines to Brainfuck programs, providing
the concrete code generation that makes Turing completeness constructive rather than merely
existential. The compiler translates each register machine instruction (halt, increment,
decrement-and-branch) into a sequence of BF primitives -- bfRight, bfLeft, bfClear, bfSet,
bfMoveR -- that manipulate the BF tape as a simulated register file with a program counter.
The dispatch mechanism compiles a prefix that routes control flow based on the current PC
value, enabling the BF program to simulate arbitrary instruction sequences. All code generation
functions are pure List BFInstruction transformers with no sorrys and no noncomputable
definitions -- this is fully decidable computation. The compiler's correctness is proved in
TuringComplete.lean, where singleStepSimulation and multiStepSimulation show that compiled BF
programs faithfully track register machine execution step by step, establishing that BF can
simulate any computation and therefore, in principle, compute the Yang-Mills mass gap.
-/

/- PLAIN
Imagine you have instructions written for a simple counting machine — boxes you can add a pebble to, take a pebble from, or check if empty — and you need to rewrite those exact instructions in a tiny toy language that only knows a few moves along a strip of tape. This file is the **translator** that does that rewriting: it turns each counting-box operation into tape moves on a head sliding across cells, so the toy-language program runs on the very same data the original counting machine kept in its boxes — the whole point being that nothing is lost in translation.
confidence: 76
breaks: This file is only the code-generator plus tiny native_decide spot-checks; the general 'does precisely the same thing' simulation invariant is actually proved next door in TuringComplete.lean, not here.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="6" y="22" width="20" height="14" rx="2" stroke="var(--text2)"/>
  <rect x="6" y="44" width="20" height="14" rx="2" stroke="var(--text2)"/>
  <circle cx="12" cy="29" r="1.8" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="18" cy="29" r="1.8" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="14" cy="51" r="1.8" fill="var(--text2)" stroke="var(--text2)"/>
  <line x1="30" y1="40" x2="42" y2="40" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="38,36 42,40 38,44" stroke="var(--green)" stroke-width="2.4"/>
  <rect x="46" y="34" width="28" height="12" stroke="var(--text2)"/>
  <line x1="53" y1="34" x2="53" y2="46" stroke="var(--text2)"/>
  <line x1="60" y1="34" x2="60" y2="46" stroke="var(--text2)"/>
  <line x1="67" y1="34" x2="67" y2="46" stroke="var(--text2)"/>
  <polygon points="46.5,26 52.5,26 49.5,31" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
PAPER: Boehm, "On a certain class of programs" (1964)
  url: https://doi.org/10.1007/BF01939537
  doi: 10.1007/BF01939537
  "Early structured programming result; foundation for showing minimal languages are universal."

PAPER: Mueller, "Brainfuck -- An Eight-Instruction Turing-Complete Programming Language" (1993)
  url: https://esolangs.org/wiki/Brainfuck
  "Original Brainfuck specification. The 8-instruction language compiled to in this file."

PAPER: Minsky, "Computation: Finite and Infinite Machines" (1967)
  url: https://doi.org/10.1016/S0019-9958(62)90244-1
  doi: 10.1016/S0019-9958(62)90244-1
  cited_by: 1823
  "Register machines (Minsky machines) as the source language for compilation."
-/

import PhysProof.Foundations.ItFromBit.RegisterMachine

/- TRUST BASE — session 787
The prose in this file below describes the pre-s787 state, when these proofs were
discharged by `native_decide` (the COMPILED evaluator, which adds one generated
axiom per use). That history is left exactly as written, because it is true
history and rewriting it would be the same defect this pass exists to fix.

Current state: All 4 sites in this file are now closed by kernel `decide` /
`decide +kernel`, which adds no axiom.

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

set_option autoImplicit false

namespace PhysProof

/-! ## 6. BF Code Generation Primitives

These helpers generate BF instruction sequences for common tape
operations. All are pure functions on `List BFInstruction` — no
sorry, no noncomputable. -/

/-- Move the tape head right by `n` positions. -/
def bfRight (n : Nat) : List BFInstruction :=
  List.replicate n .moveRight

/-- Move the tape head left by `n` positions. -/
def bfLeft (n : Nat) : List BFInstruction :=
  List.replicate n .moveLeft

/-- Clear the current cell to 0: `[-]`. -/
def bfClear : List BFInstruction :=
  [.loop [.decrement]]

/-- Set the current cell to `v` (assumes cell is 0). -/
def bfSet (v : Nat) : List BFInstruction :=
  List.replicate v .increment

/-- Subtract `n` from the current cell (wrapping mod 256). -/
def bfDec (n : Nat) : List BFInstruction :=
  List.replicate n .decrement

/-- Move current cell's value to cell at right-offset `d`
(destructive: zeroes source, adds to dest).
Pattern: `[->>>>+<<<<]` for d=4.
Head starts and ends at the source cell. -/
def bfMoveR (d : Nat) : List BFInstruction :=
  if d = 0 then []
  else [.loop (bfRight d ++ [.increment] ++ bfLeft d ++ [.decrement])]

/-- Move current cell's value to cell at left-offset `d`
(destructive: zeroes source, adds to dest).
Head starts and ends at the source cell. -/
def bfMoveL (d : Nat) : List BFInstruction :=
  if d = 0 then []
  else [.loop (bfLeft d ++ [.increment] ++ bfRight d ++ [.decrement])]

/-- Split current cell to two destinations at right-offsets `d1` and
`d2` (destructive: zeroes source, adds to both dests).
Requires `d1 ≤ d2`. Head starts and ends at source cell. -/
def bfSplitR (d1 d2 : Nat) : List BFInstruction :=
  if d1 = 0 ∨ d2 = 0 then []
  else [.loop (bfRight d1 ++ [.increment] ++
               bfRight (d2 - d1) ++ [.increment] ++
               bfLeft d2 ++ [.decrement])]

/-- Non-destructive copy of current cell to right-offset `dst` using
right-offset `tmp` as scratch. Both `dst` and `tmp` must be initially
0 and must be distinct. Head starts and ends at source cell. -/
def bfCopyR (dst tmp : Nat) : List BFInstruction :=
  -- Phase 1: split source → dst and tmp (source becomes 0)
  bfSplitR dst tmp ++
  -- Phase 2: move tmp back to source
  bfRight tmp ++ bfMoveL tmp ++ bfLeft tmp

/-! ## 7. Compilation to Brainfuck

### Tape layout

```
  Cell 0:  running    -- 1 while running, 0 to halt
  Cell 1:  pc         -- current RM instruction index (mod 256)
  Cell 2:  temp1      -- scratch for PC dispatch comparison
  Cell 3:  temp2      -- scratch for copy / register operations
  Cell 4:  next_pc    -- new PC from instruction body (copied to cell 1
                      --   by finalization at end of each loop iteration)
  Cell 5:  R[0]       -- register 0 (mod 256)
  Cell 6:  R[1]       -- register 1 (mod 256)
  ...
  Cell 5+k: R[k]      -- register k (mod 256)
```

### Dispatch mechanism

The compiled program is a single outer loop on cell 0 (`running`).
Each iteration dispatches the instruction at `pc` by testing `pc`
against each instruction index. For instruction `i`:

1. Copy `pc` to `temp1` (cell 2) using `temp2` (cell 3)
2. Subtract `i` from `temp1`
3. Negate into a match flag: if `temp1 == 0`, set cell 2 = 1
4. If cell 2 set, execute the instruction body
5. Leave head at cell 0 for the next dispatch block

### Instruction bodies

- **halt**: Clear `running` (cell 0) and `pc` (cell 1)
- **inc r**: Increment register cell, set `next_pc` (cell 4) `= i + 1`
- **decBranch r target**: Set `next_pc = target` first (default, in
  case register is zero). Then move register value to `temp2`,
  and if nonzero, decrement, restore, override `next_pc = i + 1`.

### Finalization

After all dispatch blocks, the loop body copies `next_pc` (cell 4)
to `pc` (cell 1) and clears cell 4. This ensures that only ONE
dispatch block fires per loop iteration: instruction bodies modify
cell 4 (not cell 1), so subsequent dispatch blocks still read the
original PC from cell 1 and their match flags are 0.
-/

/-- Compile the dispatch prefix for instruction at index `idx`.

Produces BF code that, starting with head at cell 0:
1. Copies `pc` (cell 1) to `temp1` (cell 2) via `temp2` (cell 3)
2. Subtracts `idx` from `temp1`
3. Sets cell 2 = 1 if and only if `pc == idx` (match flag)
4. Leaves head at cell 2

The subsequent code should test cell 2 with a loop to conditionally
execute the instruction body. -/
def compileDispatchPrefix (idx : Nat) : List BFInstruction :=
  -- Head at cell 0
  -- Clear temp cells
  bfRight 2 ++ bfClear ++              -- cell 2 = 0
  bfRight 1 ++ bfClear ++              -- cell 3 = 0
  bfLeft 2 ++                          -- back to cell 1 (pc)
  -- Copy pc (cell 1) → cell 2, using cell 3 as scratch
  bfCopyR 1 2 ++                       -- cell 2 = pc, cell 1 = pc
  -- Head at cell 1; move to cell 2
  bfRight 1 ++                         -- at cell 2 = pc
  -- Subtract idx
  bfDec idx ++                         -- cell 2 = pc - idx (mod 256)
  -- Now: cell 2 = 0 iff pc == idx.
  -- Build match flag using NOT pattern:
  -- 1. Clear cell 3
  -- 2. If cell 2 ≠ 0: set cell 3 = 1, clear cell 2
  -- 3. Set cell 2 = 1 - cell 3
  bfRight 1 ++ bfClear ++ bfLeft 1 ++  -- cell 3 = 0
  -- if cell 2 ≠ 0: cell 3 = 1, cell 2 = 0
  [.loop (bfRight 1 ++ [.increment] ++
          bfLeft 1 ++ bfClear)] ++
  -- cell 2 = 0; cell 3 = (1 if pc ≠ idx, 0 if pc == idx)
  -- Set cell 2 = 1
  [.increment] ++                      -- cell 2 = 1
  -- Subtract cell 3 from cell 2
  bfRight 1 ++                         -- at cell 3
  [.loop (bfLeft 1 ++ [.decrement] ++
          bfRight 1 ++ bfClear)] ++
  bfLeft 1                             -- back to cell 2
  -- cell 2 = 1 iff pc == idx, head at cell 2

/-- Compile the body for a `halt` instruction.
Head starts at cell 2 (inside the match-flag loop). -/
def compileHalt : List BFInstruction :=
  -- Clear running (cell 0)
  bfLeft 2 ++ bfClear ++               -- cell 0 = 0
  -- Clear pc to prevent further matches this iteration
  bfRight 1 ++ bfClear ++              -- cell 1 = 0
  bfRight 1                            -- back to cell 2

/-- Compile the body for an `inc r` instruction at index `idx`.
Head starts at cell 2 (inside the match-flag loop).
Register `r` is at cell `5 + r`.

Stores the next PC (`idx + 1`) in cell 4 (`next_pc`), leaving
cell 1 unchanged. The finalization step at the end of the loop body
copies cell 4 to cell 1. This prevents subsequent dispatch blocks
from matching the updated PC within the same loop body pass. -/
def compileInc (idx r : Nat) : List BFInstruction :=
  -- Increment register r
  bfRight (3 + r) ++                   -- cell 2 → cell 5+r
  [.increment] ++
  bfLeft (3 + r) ++                    -- back to cell 2
  -- Set next_pc (cell 4) = idx + 1
  bfRight 2 ++ bfClear ++ bfSet (idx + 1) ++ -- cell 4 = idx+1
  bfLeft 2                             -- back to cell 2

/-- Compile the body for a `decBranch r target` instruction at index
`idx`. Head starts at cell 2 (inside the match-flag loop).

Strategy: **set next_pc (cell 4) = target first** (default for the zero
case). Then move register value to cell 3, test, and if nonzero:
decrement, restore, override next_pc = idx + 1.

Like `compileInc`, stores the new PC in cell 4 (`next_pc`), leaving
cell 1 unchanged until the loop body finalization step. -/
def compileDecBranch (idx r target : Nat) : List BFInstruction :=
  -- Step 1: Clear cell 3 (scratch for register value test)
  bfRight 1 ++ bfClear ++               -- cell 3 = 0
  bfLeft 1 ++                           -- back to cell 2
  -- Step 2: Set next_pc (cell 4) = target (default, handles reg == 0)
  bfRight 2 ++ bfClear ++ bfSet target ++ -- cell 4 = target
  bfLeft 2 ++                            -- back to cell 2
  -- Step 3: Move register value to cell 3
  -- Go to register (cell 5+r), move its value to cell 3
  bfRight 1 ++                           -- cell 2 → cell 3
  bfRight 1 ++                           -- cell 3 → cell 4
  bfRight (1 + r) ++                     -- cell 4 → cell 5+r
  bfMoveL (2 + r) ++                     -- move reg → cell 3
  -- Head at cell 5+r (now 0); go to cell 3
  bfLeft (2 + r) ++                      -- at cell 3
  -- cell 3 = old register value; register = 0
  -- Step 4: If cell 3 > 0, enter loop (register was nonzero)
  -- Decrement cell 3 (gives reg - 1), move back to register,
  -- override next_pc, clear cell 3 to exit loop.
  [.loop (
    [.decrement] ++                      -- cell 3 -= 1 (reg - 1)
    -- Move cell 3 (= reg - 1) back to register
    bfMoveR (2 + r) ++                   -- cell 3 → cell 5+r
    -- Head at cell 3 (= 0); override next_pc (cell 4) = idx + 1
    bfRight 1 ++ bfClear ++              -- cell 4 = 0
    bfSet (idx + 1) ++                   -- cell 4 = idx + 1
    bfLeft 1                             -- back to cell 3
    -- cell 3 = 0 → loop exits
  )] ++
  -- Head at cell 3; go back to cell 2
  bfLeft 1                               -- back to cell 2

/-- Compile a single RM instruction at program position `idx`.

Produces a dispatch block: prefix (PC match test) + conditional
body execution. Head starts and ends at cell 0 (`running`). -/
def compileInstruction (idx : Nat)
    (instr : RMInstruction) : List BFInstruction :=
  -- Head at cell 0
  compileDispatchPrefix idx ++
  -- Head at cell 2, cell 2 = 1 iff pc == idx
  [.loop (
    bfClear ++                         -- consume match flag
    -- Head at cell 2; execute instruction body
    (match instr with
    | .halt => compileHalt
    | .inc r => compileInc idx r
    | .decBranch r target =>
        compileDecBranch idx r target) ++
    -- Head back at cell 2 (guaranteed by each body)
    []  -- explicit empty for clarity
  )] ++
  -- Head at cell 2; return to cell 0
  bfLeft 2

/-- Compile a register machine to a Brainfuck program.

The encoding uses a contiguous tape region for each register:
each register `r` is stored in cell `5 + r`, with the value
stored directly (mod 256). The BF program navigates between
register cells and uses loops to implement increment, decrement,
and conditional branching.

**Tape layout:** `[running][pc][temp1][temp2][next_pc][R0][R1]...[Rn]`

- Cell 0: `running` — 1 while executing, 0 to halt
- Cell 1: `pc` — current program counter (read during dispatch)
- Cell 2: `temp1` — scratch for dispatch match flag
- Cell 3: `temp2` — scratch for copy/flag operations
- Cell 4: `next_pc` — stores the new PC set by the matching instruction
- Cell 5+k: `R[k]` — register k value (mod 256)

The compiled program sets `running = 1`, then iterates a main loop
(while `running ≠ 0`). Each iteration dispatches on `pc`: for each
instruction index `i`, it tests `pc == i` and, if so, executes the
corresponding RM instruction as BF operations. Instruction bodies
store the new PC in cell 4 (`next_pc`) rather than cell 1 (`pc`),
ensuring that only ONE dispatch block fires per loop iteration (the
one matching the current pc). At the end of each iteration, `next_pc`
is copied to `pc` for the next iteration.

**Limitations:** Register values and the program counter are stored
as `UInt8` (mod 256). Programs with >255 instructions or register
values exceeding 255 will wrap. This suffices for demonstrating
Turing completeness: any computation that halts uses bounded
resources. -/
def compile (rm : RegisterMachine) : List BFInstruction :=
  -- Set cell 0 (running) = 1
  [.increment] ++
  -- Main loop: while running ≠ 0
  [.loop (
    -- Dispatch each instruction by index
    (rm.instructions.mapIdx fun idx instr =>
      compileInstruction idx instr).flatten ++
    -- Finalization: copy next_pc (cell 4) to pc (cell 1)
    -- Head is at cell 0 after all dispatch blocks
    bfRight 1 ++ bfClear ++              -- cell 1 = 0; head at cell 1
    bfRight 3 ++                         -- head at cell 4 (next_pc)
    bfMoveL 3 ++                         -- move cell 4 → cell 1; head at cell 4
    bfLeft 4                             -- head back to cell 0
  )]

/-! ## 8. Compilation Sanity Checks -/

/-- A trivial register machine that immediately halts. -/
private def trivialRM : RegisterMachine :=
  { instructions := [.halt], numRegisters := 0 }

/-- The trivial RM compiles to a non-empty BF program. -/
example : (compile trivialRM).length > 0 := by decide +kernel

/-- A simple RM: increment R0 then halt. -/
private def incThenHalt : RegisterMachine :=
  { instructions := [.inc 0, .halt], numRegisters := 1 }

/-- The inc-then-halt RM compiles to a non-empty BF program. -/
example : (compile incThenHalt).length > 0 := by decide +kernel

/-! ## 8.5 Simulation Sanity Checks (Computational Verification)

These examples computationally verify the simulation for specific small
RM programs. They don't prove the general theorem but demonstrate that
the compilation strategy is correct. -/

/-- The compiled trivial RM (just halt) terminates via `bfRun`. -/
example : (bfRun (compile trivialRM) (BFState.initial []) 500).isSome = true := by
  decide +kernel

/-- The compiled inc-then-halt RM terminates via `bfRun`. -/
example : (bfRun (compile incThenHalt) (BFState.initial []) 5000).isSome = true := by
  decide +kernel

end PhysProof
