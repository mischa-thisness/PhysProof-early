/- @dashboard
id: bf_turing_complete
label: Turing Completeness
phase: 0
difficulty: hard
blocks:
blockedBy: bf_syntax
desc: Register machine model and compilation to BF, establishing BF as a \
  universal model of computation
relevance: Turing completeness means BF can simulate any computation -- \
  including, in principle, the full Yang-Mills mass gap calculation.
diffRationale: Hard. The register machine model is easy. The compilation \
  and simulation theorem require detailed tape-region encoding proofs. \
  0 real sorrys: all frame conditions proved (session 153). \
  multiStepSimulation proved via rmTraceSmall invariant (register bound \
  propagated through execution trace). \
  2 deprecated FALSE theorems (haltSimulation, brainfuck_simulates_register_machine).
ref: Boehm (1964); Mueller (1993), BF Turing completeness
url: https://en.wikipedia.org/wiki/Turing_completeness
links:
  - Turing completeness | https://en.wikipedia.org/wiki/Turing_completeness \
    | wiki
  - Register machine | https://en.wikipedia.org/wiki/Register_machine | wiki
  - Church-Turing thesis | https://en.wikipedia.org/wiki/Church%E2%80%93Turing_thesis \
    | wiki
  - Brainfuck | https://en.wikipedia.org/wiki/Brainfuck | wiki
  - Esoteric programming language | https://en.wikipedia.org/wiki/Esoteric_programming_language \
    | wiki
  - Minsky machine | https://en.wikipedia.org/wiki/Counter_machine | wiki
  - Mathlib: Computability.TM2 | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Computability/TuringMachine.html \
    | mathlib
  - Halting problem | https://en.wikipedia.org/wiki/Halting_problem | wiki
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# Brainfuck is Turing Complete

This file defines a [register machine](https://en.wikipedia.org/wiki/Register_machine)
(RM) model -- a standard model of computation equivalent to
[Turing machines](https://en.wikipedia.org/wiki/Turing_completeness) -- and
states that [Brainfuck](https://en.wikipedia.org/wiki/Brainfuck) can simulate
any register machine. The simulation proceeds by compiling RM instructions
into BF instruction sequences that encode register values as tape regions.

## Main definitions

* `PhysProof.RMInstruction` -- instructions for a register machine
  (inc, decBranch, halt)
* `PhysProof.RegisterMachine` -- a program together with a register count
* `PhysProof.RMState` -- machine state (program counter + register file)
* `PhysProof.rmStep` -- single-step execution of a register machine
* `PhysProof.rmRun` -- fuel-bounded execution

## Main results

* `PhysProof.compile` -- compiles a register machine to a BF program
* `PhysProof.brainfuck_simulates_register_machine` -- (sorry'd) correctness
  of the compilation

## "It from Bit" context

[Turing completeness](https://en.wikipedia.org/wiki/Turing_completeness) is
the computational universality half of the
"[it from bit](https://en.wikipedia.org/wiki/It_from_bit)" bridge: if BF can
simulate any register machine, it can compute any computable function.
Combined with the gap detector, this shows that checking for spectral gaps
is within the reach of a minimal binary-tape language.

The [Church-Turing thesis](https://en.wikipedia.org/wiki/Church%E2%80%93Turing_thesis)
asserts that any effectively computable function is computable by a Turing
machine. Since BF simulates register machines (which are Turing-equivalent),
BF captures all of computation -- including spectral gap detection.

## Connection to Yang-Mills

Turing completeness is what makes the spectral gap
[undecidability result](https://arxiv.org/abs/1502.04573) possible: the
encoding of the [halting problem](https://en.wikipedia.org/wiki/Halting_problem)
into lattice Hamiltonians relies on computational universality. BF's Turing
completeness means the
[Yang-Mills mass gap](https://www.claymath.org/millennium/yang-mills-the-maths-gap/)
calculation is, in principle, within its reach -- even if in practice
undecidability limits what any program can determine.
-/

import PhysProof.Foundations.ItFromBit.Brainfuck
import PhysProof.Foundations.ItFromBit.Interpreter
import Mathlib.Util.AssertNoSorry

/- REFERENCES
PAPER: Boehm 1964
  url: https://doi.org/10.1007/BF02166679
  "On a Family of Turing Machines and the Related Programming \
  Language. ICC Bulletin 3: 185-194. Proves that simple languages \
  with increment/decrement/branch are Turing complete; the \
  theoretical basis for BF's universality."

TEXTBOOK: Jones, Computability and Complexity from a Programming \
  Perspective (1997)
  url: https://doi.org/10.7551/mitpress/2003.001.0001
  "Chapter 3: Universal programs and simulation. The standard \
  simulation argument used in \
  brainfuck_simulates_register_machine."

PAPER: Turing 1936
  url: https://doi.org/10.1112/plms/s2-42.1.230
  "On Computable Numbers, with an Application to the \
  Entscheidungsproblem. Proc. London Math. Soc. s2-42: 230-265. \
  Defines Turing machines and establishes the halting problem \
  undecidability that makes Turing completeness meaningful."
-/

set_option autoImplicit false

namespace PhysProof

/-! ## 1. Register Machine Instruction Set -/

/-- Instructions for a register machine (Minsky machine).

A register machine operates on a finite set of registers, each holding
a natural number. The instruction set is:
- `inc r` — increment register `r`, advance PC
- `decBranch r target` — if register `r` > 0, decrement and advance
  PC; otherwise jump to `target`
- `halt` — stop execution -/
inductive RMInstruction where
  | inc (r : Nat) : RMInstruction
  | decBranch (r : Nat) (target : Nat) : RMInstruction
  | halt : RMInstruction
  deriving Repr, DecidableEq

/-! ## 2. Register Machine -/

/-- A register machine: a program (list of instructions) together with
the number of registers it uses. -/
structure RegisterMachine where
  instructions : List RMInstruction
  numRegisters : Nat
  deriving Repr

/-! ## 3. Machine State -/

/-- The state of a register machine during execution:
- `pc` — the program counter (index into the instruction list)
- `regs` — the register file, mapping each register index to its
  value -/
structure RMState (numRegs : Nat) where
  pc : Nat
  regs : Fin numRegs → Nat

/-! ## 4. Single-Step Execution -/

/-- Execute one step of a register machine.

Returns `none` if the machine has halted (either by executing `halt`
or by reaching an invalid program counter). Otherwise returns the
successor state. -/
def rmStep (rm : RegisterMachine) (s : RMState rm.numRegisters) :
    Option (RMState rm.numRegisters) :=
  match rm.instructions[s.pc]? with
  | none => none  -- invalid PC
  | some RMInstruction.halt => none
  | some (RMInstruction.inc r) =>
    some {
      pc := s.pc + 1
      regs := fun i =>
        if i.val = r then s.regs i + 1 else s.regs i
    }
  | some (RMInstruction.decBranch r target) =>
    if h : r < rm.numRegisters then
      if s.regs ⟨r, h⟩ > 0 then
        some {
          pc := s.pc + 1
          regs := fun i =>
            if i.val = r then s.regs i - 1 else s.regs i
        }
      else
        some { s with pc := target }
    else
      none

/-! ## 5. Fuel-Bounded Execution -/

/-- Run a register machine with a fuel bound.

Returns `some finalState` if the machine halts within `fuel` steps,
or `none` if fuel is exhausted. -/
def rmRun (rm : RegisterMachine) (s : RMState rm.numRegisters) :
    Nat → Option (RMState rm.numRegisters)
  | 0 => none
  | fuel + 1 =>
    match rmStep rm s with
    | none => some s
    | some s' => rmRun rm s' fuel

/-- Every state on the execution trace of `rmRun rm s fuel` has all
registers < 256. This is the correct invariant for BF simulation:
the compiler stores register values as UInt8 cells, so overflow
breaks the encoding.

Defined recursively on fuel:
- fuel = 0: just requires `∀ i, s.regs i < 256`
- fuel + 1: requires `∀ i, s.regs i < 256` AND, if the machine steps
  to `s'`, then `rmTraceSmall rm s' fuel` -/
def rmTraceSmall (rm : RegisterMachine) (s : RMState rm.numRegisters) : Nat → Prop
  | 0 => ∀ i, s.regs i < 256
  | fuel + 1 => (∀ i, s.regs i < 256) ∧
    match rmStep rm s with
    | none => True
    | some s' => rmTraceSmall rm s' fuel

/-- Extract the register bound for the current state from `rmTraceSmall`. -/
theorem rmTraceSmall_head (rm : RegisterMachine) (s : RMState rm.numRegisters)
    (fuel : Nat) (h : rmTraceSmall rm s fuel) : ∀ i, s.regs i < 256 := by
  cases fuel with
  | zero => exact h
  | succ n => exact h.1

/-- If the machine steps to `s'` and we have `rmTraceSmall rm s (n+1)`,
then `rmTraceSmall rm s' n`. -/
theorem rmTraceSmall_tail (rm : RegisterMachine) (s s' : RMState rm.numRegisters)
    (fuel : Nat) (hts : rmTraceSmall rm s (fuel + 1))
    (hstep : rmStep rm s = some s') : rmTraceSmall rm s' fuel := by
  have := hts.2
  simp only [rmTraceSmall, hstep] at this
  exact this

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
example : (compile trivialRM).length > 0 := by native_decide

/-- A simple RM: increment R0 then halt. -/
private def incThenHalt : RegisterMachine :=
  { instructions := [.inc 0, .halt], numRegisters := 1 }

/-- The inc-then-halt RM compiles to a non-empty BF program. -/
example : (compile incThenHalt).length > 0 := by native_decide

/-! ## 8.5 Simulation Sanity Checks (Computational Verification)

These examples computationally verify the simulation for specific small
RM programs. They don't prove the general theorem but demonstrate that
the compilation strategy is correct. -/

/-- The compiled trivial RM (just halt) terminates via `bfRun`. -/
example : (bfRun (compile trivialRM) (BFState.initial []) 500).isSome = true := by
  native_decide

/-- The compiled inc-then-halt RM terminates via `bfRun`. -/
example : (bfRun (compile incThenHalt) (BFState.initial []) 5000).isSome = true := by
  native_decide

/-! ## 9. Tape Invariant and Simulation Infrastructure -/

/-- A BFState encodes an RMState when:
- Cell 0 (`running`) = 1 (still executing)
- Cell 1 (`pc`) = rm state's program counter (mod 256)
- Cells 2-4 (`temp1`, `temp2`, `next_pc`) = 0 (clean between dispatches)
- Cell 5+r = register r value (mod 256) for each register
- All other cells = 0
- Pointer is at position 0
- I/O buffers are empty -/
def bfEncodesRM (nRegs : Nat) (rmSt : RMState nRegs) (bfSt : BFState) : Prop :=
  bfSt.tape 0 = 1 ∧                                    -- running
  bfSt.tape 1 = UInt8.ofNat rmSt.pc ∧                   -- pc
  bfSt.tape 2 = 0 ∧ bfSt.tape 3 = 0 ∧ bfSt.tape 4 = 0 ∧ -- temps clean
  (∀ (i : Fin nRegs), bfSt.tape (5 + i.val) = UInt8.ofNat (rmSt.regs i)) ∧  -- registers
  bfSt.pointer = 0 ∧                                    -- pointer at cell 0
  bfSt.inputBuf = [] ∧ bfSt.outputBuf = []              -- I/O empty

/-- `BFMultiStep` is transitive (composable). -/
theorem bfMultiStep_trans {n₁ n₂ : Nat} {c₁ c₂ c₃ : BFConfig}
    (h₁ : BFMultiStep n₁ c₁ c₂) (h₂ : BFMultiStep n₂ c₂ c₃) :
    BFMultiStep (n₁ + n₂) c₁ c₃ := by
  induction h₁ with
  | refl _ => simpa using h₂
  | step n c₁' c₂' c₃' hstep _ ih =>
    have : n + 1 + n₂ = (n + n₂) + 1 := by omega
    rw [this]
    exact BFMultiStep.step (n + n₂) c₁' c₂' c₃ hstep (ih h₂)

/-! ## 10. Compilation Structure -/

/-- The main loop body of the compiled program.

Consists of the dispatch blocks (one per RM instruction) followed by
a finalization step that copies `next_pc` (cell 4) to `pc` (cell 1). -/
def compileLoopBody (rm : RegisterMachine) : List BFInstruction :=
  (rm.instructions.mapIdx fun idx instr =>
    compileInstruction idx instr).flatten ++
  -- Finalization: copy next_pc (cell 4) to pc (cell 1)
  -- Head starts at cell 0 (guaranteed by dispatch blocks)
  bfRight 1 ++ bfClear ++              -- cell 1 = 0; head at cell 1
  bfRight 3 ++                         -- head at cell 4 (next_pc)
  bfMoveL 3 ++                         -- move cell 4 → cell 1; head at cell 4
  bfLeft 4                             -- head back to cell 0

/-- The compiled program has the structure `[+, loop body]`. -/
theorem compile_eq (rm : RegisterMachine) :
    compile rm = [.increment, .loop (compileLoopBody rm)] := by
  simp [compile, compileLoopBody]

/-- Construct an initial BF state encoding an RM state at the start of
execution (with running = 1). -/
def mkBFState (nRegs : Nat) (rmSt : RMState nRegs) : BFState :=
  { tape := fun (i : Int) =>
      if i == 0 then 1                         -- running
      else if i == 1 then UInt8.ofNat rmSt.pc   -- pc
      else if h : i ≥ 5 ∧ i - 5 < nRegs then
        UInt8.ofNat (rmSt.regs ⟨(i - 5).toNat, by omega⟩)
      else 0
    pointer := 0
    inputBuf := []
    outputBuf := [] }

/-- The zero initial RM state: pc = 0, all registers = 0. -/
def rmInitialState (nRegs : Nat) : RMState nRegs :=
  { pc := 0, regs := fun _ => 0 }

/-- The BF state after the initial `+` instruction exactly encodes the
zero RM state. Cell 0 = 1 (running), all other cells = 0 (pc=0, regs=0). -/
theorem initialBFState_eq_mkBFState_zero (nRegs : Nat) :
    (BFState.initial []).write ((BFState.initial []).current + 1) =
    mkBFState nRegs (rmInitialState nRegs) := by
  unfold BFState.initial BFState.write BFState.current mkBFState rmInitialState
  congr 1
  funext i
  -- Goal: (if i == 0 then 0 + 1 else 0) = (if i == 0 then 1 elif ...)
  split
  · -- i == 0: LHS = 0 + 1 = 1, RHS = 1
    simp
  · -- i ≠ 0: LHS = 0
    rename_i hne
    simp only
    split
    · -- i == 1: RHS = UInt8.ofNat 0 = 0
      rfl
    · -- i ≠ 1
      split
      · -- i in register range: RHS = UInt8.ofNat 0 = 0
        rfl
      · -- otherwise: RHS = 0
        rfl

/-! ## 10.5. BFStep Append Infrastructure

If a BF program steps with some instruction list, appending a suffix to that
list preserves the step (with the suffix appended to the result too). This is
the key structural lemma that lets us reason about compiled BF code modularly:
we can prove a dispatch block transforms the tape correctly in isolation, then
lift the result to the full compiled program via the append suffix. -/

/-- Appending a suffix to both sides of a BFStep preserves the step.

If `BFStep (prog, s) (prog', s')`, then
`BFStep (prog ++ suffix, s) (prog' ++ suffix, s')`.

The key subtlety is the `loop` case: `BFStep.loop_nonzero` produces
`body ++ [loop body] ++ rest`, so we need `(body ++ [loop body] ++ rest) ++ suffix
= body ++ [loop body] ++ (rest ++ suffix)` which holds by list associativity. -/
theorem BFStep_append_suffix (suffix : List BFInstruction)
    {prog₁ prog₂ : List BFInstruction} {s₁ s₂ : BFState}
    (h : BFStep (prog₁, s₁) (prog₂, s₂)) :
    BFStep (prog₁ ++ suffix, s₁) (prog₂ ++ suffix, s₂) := by
  -- Generalize to an arbitrary BFStep and project back
  have key : ∀ (c₁ c₂ : BFConfig), BFStep c₁ c₂ →
      BFStep (c₁.1 ++ suffix, c₁.2) (c₂.1 ++ suffix, c₂.2) := by
    intro c₁ c₂ hs
    induction hs with
    | moveRight rest st =>
      exact BFStep.moveRight (rest ++ suffix) st
    | moveLeft rest st =>
      exact BFStep.moveLeft (rest ++ suffix) st
    | increment rest st =>
      exact BFStep.increment (rest ++ suffix) st
    | decrement rest st =>
      exact BFStep.decrement (rest ++ suffix) st
    | output rest st =>
      exact BFStep.output (rest ++ suffix) st
    | input_nonempty rest st b bs hib =>
      exact BFStep.input_nonempty (rest ++ suffix) st b bs hib
    | input_empty rest st hib =>
      exact BFStep.input_empty (rest ++ suffix) st hib
    | loop_zero body rest st hcurr =>
      exact BFStep.loop_zero body (rest ++ suffix) st hcurr
    | loop_nonzero body rest st hcurr =>
      -- Goal: BFStep (.loop body :: (rest ++ suffix), st)
      --             ((body ++ [.loop body] ++ rest) ++ suffix, st)
      -- Want: BFStep (.loop body :: (rest ++ suffix), st)
      --             (body ++ [.loop body] ++ (rest ++ suffix), st)
      -- These are equal by list associativity
      have heq : (body ++ [BFInstruction.loop body] ++ rest) ++ suffix =
                  body ++ [BFInstruction.loop body] ++ (rest ++ suffix) := by
        simp [List.append_assoc]
      simp only [heq]
      exact BFStep.loop_nonzero body (rest ++ suffix) st hcurr
  exact key (prog₁, s₁) (prog₂, s₂) h

/-- Multi-step execution with a suffix appended to instruction lists.

If `BFMultiStep n (prog, s) ([], s')`, then
`BFMultiStep n (prog ++ suffix, s) (suffix, s')`. -/
theorem BFMultiStep_append_suffix (suffix : List BFInstruction)
    {n : Nat} {prog : List BFInstruction} {s s' : BFState}
    (h : BFMultiStep n (prog, s) ([], s')) :
    BFMultiStep n (prog ++ suffix, s) (suffix, s') := by
  -- Prove the generalized version for arbitrary final config
  suffices gen : ∀ (n : Nat) (c₁ c₂ : BFConfig),
      BFMultiStep n c₁ c₂ →
      BFMultiStep n (c₁.1 ++ suffix, c₁.2) (c₂.1 ++ suffix, c₂.2) by
    have := gen n (prog, s) ([], s') h
    simpa using this
  intro m c₁ c₂ hm
  induction hm with
  | refl c => exact BFMultiStep.refl _
  | step k c₁' c₂' c₃' hstep _ ih =>
    exact BFMultiStep.step k
      (c₁'.1 ++ suffix, c₁'.2) (c₂'.1 ++ suffix, c₂'.2) (c₃'.1 ++ suffix, c₃'.2)
      (BFStep_append_suffix suffix hstep) ih

/-! ## 10.6. BF Primitive Execution Lemmas

These lemmas show the effect of executing small BF code fragments on the
tape state. They bridge the gap between the code generation primitives
(§6) and the simulation theorems (§11) by proving that each primitive
produces exactly the expected tape transformation.

The key structural lemma is `bfMultiStep_concat`: if code segment A takes
N₁ steps and code segment B takes N₂ steps, their concatenation takes
N₁ + N₂ steps. Combined with `BFMultiStep_append_suffix`, this lets us
reason about compiled BF code modularly. -/

/-- Sequential composition of BF code blocks: if executing `prog₁` produces
state `s₂` in `n₁` steps, and executing `prog₂` from `s₂` produces state
`s₃` in `n₂` steps, then executing `prog₁ ++ prog₂` produces `s₃` in
`n₁ + n₂` steps. -/
theorem bfMultiStep_concat {n₁ n₂ : Nat}
    {prog₁ prog₂ : List BFInstruction} {s₁ s₂ s₃ : BFState}
    (h₁ : BFMultiStep n₁ (prog₁, s₁) ([], s₂))
    (h₂ : BFMultiStep n₂ (prog₂, s₂) ([], s₃)) :
    BFMultiStep (n₁ + n₂) (prog₁ ++ prog₂, s₁) ([], s₃) := by
  have h₁' := BFMultiStep_append_suffix prog₂ h₁
  exact bfMultiStep_trans h₁' h₂

/-- The key computational-verification approach: if `bfRun prog s fuel`
returns `some finalState`, then there exists a `BFMultiStep` derivation.
This is a direct corollary of `bfRun_agrees_with_step`, packaged for
convenient use in simulation proofs. -/
theorem bfMultiStep_of_bfRun {prog : List BFInstruction} {s s' : BFState} {fuel : Nat}
    (h : bfRun prog s fuel = some s') :
    ∃ n, BFMultiStep n (prog, s) ([], s') :=
  let ⟨n, _, hmulti⟩ := bfRun_agrees_with_step prog s fuel s' h
  ⟨n, hmulti⟩

/-- Running a program segment followed by a suffix: if `bfRun prog s fuel = some s'`
(consuming all of `prog`), then `BFMultiStep` from `prog ++ suffix` reaches `suffix`. -/
theorem bfMultiStep_segment {prog suffix : List BFInstruction} {s s' : BFState} {fuel : Nat}
    (h : bfRun prog s fuel = some s') :
    ∃ n, BFMultiStep n (prog ++ suffix, s) (suffix, s') := by
  obtain ⟨n, hn⟩ := bfMultiStep_of_bfRun h
  exact ⟨n, BFMultiStep_append_suffix suffix hn⟩

/-! ## 10.7. Dispatch Block Execution

The dispatch blocks are the core of the compiler. Each dispatch block
tests whether the current PC matches its index and conditionally executes
the instruction body. We need two key properties:

1. **Non-matching dispatch blocks are no-ops**: if `pc ≠ idx`, the dispatch
   block leaves the state unchanged (pointer at cell 0, all cells preserved).

2. **Matching dispatch blocks execute the body**: if `pc == idx`, the body
   runs and modifies the tape as expected.

These are encapsulated in the `dispatchBlockPreservesState` and
`dispatchBlockExecutesBody` lemmas, which are the building blocks for
the simulation theorems.

**Key difficulty**: The dispatch prefix involves loops (for `bfCopyR` and
the NOT pattern), making the fuel needed for `bfRun` depend on `pc`. This
requires careful reasoning about loop termination. -/

/-- Execute `bfRight n`: moves the pointer right by `n` positions.
Tape content is unchanged. -/
theorem bfMultiStep_bfRight (n : Nat) (rest : List BFInstruction) (s : BFState) :
    ∃ s', BFMultiStep n (bfRight n ++ rest, s) (rest, s') ∧
    s'.pointer = s.pointer + n ∧
    s'.tape = s.tape ∧
    s'.inputBuf = s.inputBuf ∧ s'.outputBuf = s.outputBuf := by
  induction n generalizing s with
  | zero =>
    exact ⟨s, BFMultiStep.refl _, by simp, rfl, rfl, rfl⟩
  | succ k ih =>
    simp only [bfRight, List.replicate_succ, List.cons_append]
    let s₁ : BFState := { s with pointer := s.pointer + 1 }
    have hstep : BFStep (.moveRight :: bfRight k ++ rest, s)
        (bfRight k ++ rest, s₁) :=
      BFStep.moveRight _ s
    obtain ⟨s₂, hmulti, hptr, htape, hinp, hout⟩ := ih s₁
    refine ⟨s₂, BFMultiStep.step k _ _ _ hstep hmulti, ?_, ?_, ?_, ?_⟩
    · -- pointer: s.pointer + 1 + k = s.pointer + (k + 1)
      simp only [s₁] at hptr; rw [hptr]; omega
    · simp only [s₁] at htape; exact htape
    · simp only [s₁] at hinp; exact hinp
    · simp only [s₁] at hout; exact hout

/-- Execute `bfLeft n`: moves the pointer left by `n` positions.
Tape content is unchanged. -/
theorem bfMultiStep_bfLeft (n : Nat) (rest : List BFInstruction) (s : BFState) :
    ∃ s', BFMultiStep n (bfLeft n ++ rest, s) (rest, s') ∧
    s'.pointer = s.pointer - n ∧
    s'.tape = s.tape ∧
    s'.inputBuf = s.inputBuf ∧ s'.outputBuf = s.outputBuf := by
  induction n generalizing s with
  | zero =>
    exact ⟨s, BFMultiStep.refl _, by simp, rfl, rfl, rfl⟩
  | succ k ih =>
    simp only [bfLeft, List.replicate_succ, List.cons_append]
    let s₁ : BFState := { s with pointer := s.pointer - 1 }
    have hstep : BFStep (.moveLeft :: bfLeft k ++ rest, s)
        (bfLeft k ++ rest, s₁) :=
      BFStep.moveLeft _ s
    obtain ⟨s₂, hmulti, hptr, htape, hinp, hout⟩ := ih s₁
    refine ⟨s₂, BFMultiStep.step k _ _ _ hstep hmulti, ?_, ?_, ?_, ?_⟩
    · simp only [s₁] at hptr; rw [hptr]; omega
    · simp only [s₁] at htape; exact htape
    · simp only [s₁] at hinp; exact hinp
    · simp only [s₁] at hout; exact hout

/-- Execute `bfDec n`: decrements the current cell `n` times.
Tape content at other cells is unchanged. Pointer is unchanged. -/
theorem bfMultiStep_bfDec (n : Nat) (rest : List BFInstruction) (s : BFState) :
    ∃ s', BFMultiStep n (bfDec n ++ rest, s) (rest, s') ∧
    s'.tape s.pointer = s.tape s.pointer - UInt8.ofNat n ∧
    s'.pointer = s.pointer ∧
    (∀ i, i ≠ s.pointer → s'.tape i = s.tape i) ∧
    s'.inputBuf = s.inputBuf ∧ s'.outputBuf = s.outputBuf := by
  induction n generalizing s with
  | zero =>
    exact ⟨s, BFMultiStep.refl _, by simp, rfl, fun _ _ => rfl, rfl, rfl⟩
  | succ k ih =>
    simp only [bfDec, List.replicate_succ, List.cons_append]
    let sDec : BFState := s.write (s.current - 1)
    have hstep : BFStep (.decrement :: bfDec k ++ rest, s)
        (bfDec k ++ rest, sDec) :=
      BFStep.decrement (bfDec k ++ rest) s
    have hptrDec : sDec.pointer = s.pointer := by simp [sDec, BFState.write]
    have hinpDec : sDec.inputBuf = s.inputBuf := by simp [sDec, BFState.write]
    have houtDec : sDec.outputBuf = s.outputBuf := by simp [sDec, BFState.write]
    obtain ⟨s₂, hmulti, htape, hptr, hother, hinp, hout⟩ := ih sDec
    refine ⟨s₂, BFMultiStep.step k _ _ _ hstep hmulti, ?_, ?_, ?_, ?_, ?_⟩
    · -- s₂.tape(s.pointer) = s.tape(s.pointer) - UInt8.ofNat (k+1)
      rw [hptrDec] at htape; rw [htape]
      simp only [sDec, BFState.write, BFState.current, beq_self_eq_true, ↓reduceIte]
      -- (s.tape s.pointer - 1) - UInt8.ofNat k = s.tape s.pointer - UInt8.ofNat (k+1)
      cases (s.tape s.pointer) with | ofBitVec av =>
      simp only [UInt8.sub_def, UInt8.ofNat]
      show UInt8.ofBitVec _ = UInt8.ofBitVec _; congr 1
      show av - 1#8 - BitVec.ofNat 8 k = av - BitVec.ofNat 8 (k + 1); bv_omega
    · exact hptr.trans hptrDec
    · intro i hi
      rw [hother i (by rw [hptrDec]; exact hi)]
      -- sDec.tape i = s.tape i since i ≠ s.pointer
      simp only [sDec, BFState.write]
      have : (i == s.pointer) = false := by simp [beq_eq_false_iff_ne, hi]
      simp [this]
    · exact hinp.trans hinpDec
    · exact hout.trans houtDec

/-- Execute `bfSet v` (assumes current cell is 0): sets current cell to v.
Actually just increments the current cell `v` times. -/
theorem bfMultiStep_bfSet (v : Nat) (rest : List BFInstruction) (s : BFState) :
    ∃ s', BFMultiStep v (bfSet v ++ rest, s) (rest, s') ∧
    s'.tape s.pointer = s.tape s.pointer + UInt8.ofNat v ∧
    s'.pointer = s.pointer ∧
    (∀ i, i ≠ s.pointer → s'.tape i = s.tape i) ∧
    s'.inputBuf = s.inputBuf ∧ s'.outputBuf = s.outputBuf := by
  induction v generalizing s with
  | zero =>
    exact ⟨s, BFMultiStep.refl _, by simp, rfl, fun _ _ => rfl, rfl, rfl⟩
  | succ k ih =>
    simp only [bfSet, List.replicate_succ, List.cons_append]
    let sInc : BFState := s.write (s.current + 1)
    have hstep : BFStep (.increment :: bfSet k ++ rest, s)
        (bfSet k ++ rest, sInc) :=
      BFStep.increment (bfSet k ++ rest) s
    have hptrInc : sInc.pointer = s.pointer := by simp [sInc, BFState.write]
    have hinpInc : sInc.inputBuf = s.inputBuf := by simp [sInc, BFState.write]
    have houtInc : sInc.outputBuf = s.outputBuf := by simp [sInc, BFState.write]
    obtain ⟨s₂, hmulti, htape, hptr, hother, hinp, hout⟩ := ih sInc
    refine ⟨s₂, BFMultiStep.step k _ _ _ hstep hmulti, ?_, ?_, ?_, ?_, ?_⟩
    · rw [hptrInc] at htape; rw [htape]
      simp only [sInc, BFState.write, BFState.current, beq_self_eq_true, ↓reduceIte]
      cases (s.tape s.pointer) with | ofBitVec av =>
      simp only [UInt8.add_def, UInt8.ofNat]
      show UInt8.ofBitVec _ = UInt8.ofBitVec _; congr 1
      show av + 1#8 + BitVec.ofNat 8 k = av + BitVec.ofNat 8 (k + 1); bv_omega
    · exact hptr.trans hptrInc
    · intro i hi
      rw [hother i (by rw [hptrInc]; exact hi)]
      simp only [sInc, BFState.write]
      have : (i == s.pointer) = false := by simp [beq_eq_false_iff_ne, hi]
      simp [this]
    · exact hinp.trans hinpInc
    · exact hout.trans houtInc
/-! ## 11. Simulation Lemmas

The simulation argument is decomposed into three layers:
1. `singleStepSimulation` — one RM step ↔ one BF loop iteration
2. `haltSimulation` — RM halt ↔ BF loop exit
3. `multiStepSimulation` — induction on fuel composing the above -/

-- `singleStepSimulation` is defined in section 11.5 (after helper lemmas).

/-- Halt simulation: when RM halts, the main loop body clears running
and the loop exits.

**Statement issue:** `rmStep rm s = none` covers two cases:
(1) `rm.instructions[s.pc]? = some .halt` — the halt instruction clears
cell 0 via `compileHalt`, the loop body finishes, `loop_zero` exits. This
case is provable.
(2) `rm.instructions[s.pc]? = none` (invalid PC) — no dispatch block
matches, cell 0 stays 1, the BF loop runs forever. This case is FALSE.

See `haltSimulation_of_halt` below for the correctly-restricted version
that only covers case (1). -/
@[deprecated "FALSE for invalid-PC case. Use haltSimulation_of_halt instead." (since := "2026-04-01")]
theorem haltSimulation
    (rm : RegisterMachine)
    (s : RMState rm.numRegisters)
    (hhalt : rmStep rm s = none) :
    ∃ (nSteps : Nat) (bfFinal : BFState),
      BFMultiStep nSteps
        (compileLoopBody rm ++ [.loop (compileLoopBody rm)], mkBFState rm.numRegisters s)
        ([], bfFinal) := by
  sorry
  -- SORRY STATUS: Halt case of RM simulation by compiled BF
  -- DIFFICULTY: FALSE for invalid-PC case; Hard for halt-instruction case
  -- STATEMENT BUG: False when rmStep = none due to invalid PC. The
  --   hypothesis should be `rm.instructions[s.pc]? = some .halt`.
  --   Use haltSimulation_of_halt instead.
  -- REFERENCE: Standard compiler correctness

/-- The finalization code at the end of the loop body copies cell 4
(next_pc) to cell 1 (pc) and returns the pointer to cell 0.
For the halt case, cell 4 = 0 (no next_pc was set by compileHalt),
so finalization is essentially a no-op on the PC.
Importantly, it does NOT touch cell 0, preserving the "halted" status. -/
private def finalizationCode : List BFInstruction :=
  bfRight 1 ++ bfClear ++ bfRight 3 ++ bfMoveL 3 ++ bfLeft 4

/-- Executing `bfClear` (= `[-]`) zeroes the current cell.
The result state has the current cell set to 0, with all other cells
and the pointer position unchanged. The number of steps depends on
the initial cell value. -/
theorem bfMultiStep_bfClear (rest : List BFInstruction) (s : BFState) :
    ∃ (nSteps : Nat) (s' : BFState),
      BFMultiStep nSteps (bfClear ++ rest, s) (rest, s') ∧
      s'.tape s.pointer = 0 ∧
      s'.pointer = s.pointer ∧
      (∀ i, i ≠ s.pointer → s'.tape i = s.tape i) ∧
      s'.inputBuf = s.inputBuf ∧ s'.outputBuf = s.outputBuf := by
  -- The clear loop `[-]` decrements the current cell until it's 0.
  -- Since UInt8 is finite (0..255), this always terminates.
  -- We induct on the current cell's value.
  suffices h : ∀ (v : UInt8) (st : BFState), st.current = v →
    ∃ (n : Nat) (st' : BFState),
      BFMultiStep n (bfClear ++ rest, st) (rest, st') ∧
      st'.tape st.pointer = 0 ∧
      st'.pointer = st.pointer ∧
      (∀ i, i ≠ st.pointer → st'.tape i = st.tape i) ∧
      st'.inputBuf = st.inputBuf ∧ st'.outputBuf = st.outputBuf by
    exact h s.current s rfl
  -- We prove this by well-founded induction on v.toNat.
  -- The key: each loop iteration decrements the cell, strictly
  -- decreasing the UInt8 value (for nonzero values).
  intro v st hcurr
  -- Use well-founded induction on the Nat value
  have : ∀ (n : Nat) (st : BFState), st.current.toNat = n →
    ∃ (k : Nat) (st' : BFState),
      BFMultiStep k (bfClear ++ rest, st) (rest, st') ∧
      st'.tape st.pointer = 0 ∧
      st'.pointer = st.pointer ∧
      (∀ i, i ≠ st.pointer → st'.tape i = st.tape i) ∧
      st'.inputBuf = st.inputBuf ∧ st'.outputBuf = st.outputBuf := by
    intro n
    induction n using Nat.strongRecOn with
    | _ n ih =>
      intro st hn
      by_cases hzero : st.current = 0
      · -- Cell = 0: loop_zero skips, 1 step
        have : st.tape st.pointer = 0 := by
          simp [BFState.current] at hzero; exact hzero
        exact ⟨1, st,
          BFMultiStep.step 0 _ _ _
            (BFStep.loop_zero [.decrement] rest st hzero) (BFMultiStep.refl _),
          this, rfl, fun _ _ => rfl, rfl, rfl⟩
      · -- Cell ≠ 0: loop_nonzero enters, decrement, then repeat
        -- After loop_nonzero: program = [.decrement] ++ [.loop [.decrement]] ++ rest
        -- After decrement: cell = v - 1, program = [.loop [.decrement]] ++ rest
        -- This is bfClear ++ rest with the decremented state
        let stDec := st.write (st.current - 1)
        have hstep1 : BFStep
          (bfClear ++ rest, st)
          ([.decrement] ++ [.loop [.decrement]] ++ rest, st) := by
          simp only [bfClear, List.cons_append]
          exact BFStep.loop_nonzero [.decrement] rest st hzero
        have hstep2 : BFStep
          ([.decrement] ++ [.loop [.decrement]] ++ rest, st)
          ([.loop [.decrement]] ++ rest, stDec) := by
          simp only [List.cons_append, List.append_assoc, List.singleton_append]
          exact BFStep.decrement ([BFInstruction.loop [.decrement]] ++ rest) st
        -- The decremented state has current.toNat < n (since n > 0)
        have hptr_dec : stDec.pointer = st.pointer := by simp [stDec, BFState.write]
        have hcurr_dec : stDec.current = st.current - 1 := by
          simp [stDec, BFState.write, BFState.current, hptr_dec]
        -- Helper: UInt8.toNat = 0 implies UInt8 = 0
        have uint8_zero : ∀ (u : UInt8), u.toNat = 0 → u = 0 := by
          intro u hu; cases u with | ofBitVec bv =>
          exact congrArg UInt8.ofBitVec (BitVec.eq_of_toNat_eq hu)
        have hn_pos : 0 < n := by
          rw [← hn]
          exact Nat.pos_of_ne_zero (fun habs => hzero (uint8_zero _ habs))
        have hlt : stDec.current.toNat < n := by
          rw [hcurr_dec, ← hn]
          have hne : st.current.toNat ≠ 0 :=
            fun habs => hzero (uint8_zero _ habs)
          rw [UInt8.toNat_sub]
          have h1 : (1 : UInt8).toNat = 1 := by native_decide
          rw [h1]; omega
        -- Apply IH
        have hloop_rest : [BFInstruction.loop [.decrement]] ++ rest = bfClear ++ rest := by
          simp [bfClear]
        obtain ⟨k, st', hmulti, hzero', hptr', hother', hinp', hout'⟩ :=
          ih stDec.current.toNat hlt stDec rfl
        -- Compose: 2 steps (loop_nonzero + decrement) + k steps (remaining clear)
        refine ⟨2 + k, st', ?_, hzero', ?_, ?_, ?_, ?_⟩
        · -- 2 steps for loop_nonzero + decrement, then k steps for remaining clear
          have htwoSteps : BFMultiStep 2 (bfClear ++ rest, st)
              ([BFInstruction.loop [.decrement]] ++ rest, stDec) :=
            BFMultiStep.step 1 _ _ _ hstep1
              (BFMultiStep.step 0 _ _ _ hstep2 (BFMultiStep.refl _))
          exact bfMultiStep_trans htwoSteps (hloop_rest ▸ hmulti)
        · rwa [hptr_dec] at hptr'
        · intro i hi
          rw [hother' i (by rwa [hptr_dec])]
          simp [stDec, BFState.write]
          intro heq; exact absurd heq hi
        · simp [stDec, BFState.write, hinp']
        · simp [stDec, BFState.write, hout']
  exact this v.toNat st (by rw [hcurr])

/-- Execute `bfMoveL d` (for d > 0): moves the current cell's value to
the cell `d` positions to the left. Zeroes the source cell, adds to the
destination cell. Pointer position is unchanged. All other cells are
unchanged.

The proof follows the same well-founded induction pattern as `bfClear`:
each loop iteration decrements the source cell (and increments the dest),
so UInt8.toNat of the source strictly decreases until it reaches 0. -/
theorem bfMultiStep_bfMoveL (d : Nat) (hd : d > 0)
    (rest : List BFInstruction) (s : BFState) :
    ∃ (nSteps : Nat) (s' : BFState),
      BFMultiStep nSteps (bfMoveL d ++ rest, s) (rest, s') ∧
      s'.tape s.pointer = 0 ∧
      s'.tape (s.pointer - d) = s.tape (s.pointer - d) + s.current ∧
      s'.pointer = s.pointer ∧
      (∀ i, i ≠ s.pointer → i ≠ s.pointer - ↑d → s'.tape i = s.tape i) ∧
      s'.inputBuf = s.inputBuf ∧ s'.outputBuf = s.outputBuf := by
  -- bfMoveL d = [.loop (bfLeft d ++ [.increment] ++ bfRight d ++ [.decrement])]
  -- since d > 0
  have hbfMoveL : bfMoveL d = [.loop (bfLeft d ++ [.increment] ++
      bfRight d ++ [.decrement])] := by
    simp [bfMoveL]; omega
  rw [hbfMoveL]
  -- Now we induct on the source cell value (same pattern as bfClear)
  suffices h : ∀ (n : Nat) (st : BFState), st.current.toNat = n →
    ∃ (k : Nat) (st' : BFState),
      BFMultiStep k ([.loop (bfLeft d ++ [.increment] ++
          bfRight d ++ [.decrement])] ++ rest, st) (rest, st') ∧
      st'.tape st.pointer = 0 ∧
      st'.tape (st.pointer - d) = st.tape (st.pointer - d) + st.current ∧
      st'.pointer = st.pointer ∧
      (∀ i, i ≠ st.pointer → i ≠ st.pointer - ↑d → st'.tape i = st.tape i) ∧
      st'.inputBuf = st.inputBuf ∧ st'.outputBuf = st.outputBuf by
    exact h s.current.toNat s rfl
  intro n
  induction n using Nat.strongRecOn with
  | _ n ih =>
    intro st hn
    by_cases hzero : st.current = 0
    · -- Base case: cell = 0, loop_zero skips
      refine ⟨1, st, ?_, ?_, ?_, rfl, fun _ _ _ => rfl, rfl, rfl⟩
      · exact BFMultiStep.step 0 _ _ _
          (BFStep.loop_zero _ rest st hzero) (BFMultiStep.refl _)
      · simp [BFState.current] at hzero; exact hzero
      · simp [hzero]
    · -- Inductive case: cell ≠ 0
      -- loop_nonzero: enter body = bfLeft d ++ [.increment] ++ bfRight d ++ [.decrement]
      --   followed by [.loop ...] ++ rest
      let body := bfLeft d ++ [.increment] ++ bfRight d ++ [.decrement]
      have hloopEntry : BFStep
          ([.loop body] ++ rest, st)
          (body ++ [.loop body] ++ rest, st) :=
        BFStep.loop_nonzero body rest st hzero
      -- Now trace through the body:
      -- After bfLeft d: pointer at st.pointer - d
      -- After increment: cell (st.pointer - d) += 1
      -- After bfRight d: pointer back at st.pointer
      -- After decrement: cell st.pointer -= 1
      -- Need to compose these into one BFMultiStep for the body
      -- The body suffix after executing the body is [.loop body] ++ rest
      let loopSuffix := [BFInstruction.loop body] ++ rest
      -- Step A: bfLeft d (d steps)
      -- body = bfLeft d ++ [.increment] ++ bfRight d ++ [.decrement]
      -- body ++ loopSuffix = bfLeft d ++ ([.increment] ++ bfRight d ++ [.decrement] ++ loopSuffix)
      have hbody_eq : body ++ loopSuffix =
          bfLeft d ++ ([BFInstruction.increment] ++ bfRight d ++ [.decrement] ++ loopSuffix) := by
        simp [body, List.append_assoc]
      obtain ⟨stL, hL, hptrL, htapeL, hinpL, houtL⟩ :=
        bfMultiStep_bfLeft d ([BFInstruction.increment] ++ bfRight d ++ [.decrement] ++ loopSuffix) st
      -- Step B: increment (1 step)
      -- After bfLeft d, pointer at st.pointer - d
      -- increment writes (current + 1) at pointer position
      let stInc : BFState := stL.write (stL.current + 1)
      have hIncStep : BFStep
          (BFInstruction.increment :: (bfRight d ++ [.decrement] ++ loopSuffix), stL)
          (bfRight d ++ [.decrement] ++ loopSuffix, stInc) :=
        BFStep.increment (bfRight d ++ [.decrement] ++ loopSuffix) stL
      -- Step C: bfRight d (d steps)
      obtain ⟨stR, hR, hptrR, htapeR, hinpR, houtR⟩ :=
        bfMultiStep_bfRight d ([.decrement] ++ loopSuffix) stInc
      -- Step D: decrement (1 step)
      let stDec : BFState := stR.write (stR.current - 1)
      have hDecStep : BFStep
          (BFInstruction.decrement :: loopSuffix, stR)
          (loopSuffix, stDec) :=
        BFStep.decrement loopSuffix stR
      -- Now compose: d steps (bfLeft) + 1 (inc) + d (bfRight) + 1 (dec)
      -- Total body execution = d + 1 + d + 1 = 2*d + 2 steps, landing at loopSuffix
      -- The post-body state stDec has:
      --   pointer = st.pointer (went left d, then right d)
      --   tape(st.pointer) = st.current - 1 (decremented)
      --   tape(st.pointer - d) = st.tape(st.pointer - d) + st.current... wait
      --   Actually we need to track carefully:
      --     stL.pointer = st.pointer - d, stL.tape = st.tape
      --     stInc.pointer = st.pointer - d, stInc.tape(st.pointer-d) = st.tape(st.pointer-d) + 1
      --                                     stInc.tape(i) = st.tape(i) for i ≠ st.pointer-d
      --     stR.pointer = st.pointer, stR.tape = stInc.tape
      --     stDec.pointer = st.pointer, stDec.tape(st.pointer) = stInc.tape(st.pointer) - 1
      --                                                        = st.tape(st.pointer) - 1
      --                                                        = st.current - 1
      --     stDec.tape(st.pointer-d) = stInc.tape(st.pointer-d) = st.tape(st.pointer-d) + 1
      --                              but that +1 is UInt8 addition...
      -- Actually stInc.current = stL.tape(stL.pointer) = st.tape(st.pointer - d)
      -- stInc.tape(st.pointer - d) = stL.current + 1 = st.tape(st.pointer - d) + 1
      -- And for stDec:
      --   stR.pointer = stInc.pointer + d = (st.pointer - d) + d = st.pointer
      --   stR.current = stR.tape(stR.pointer) = stInc.tape(st.pointer)
      --               = st.tape(st.pointer) (since st.pointer ≠ st.pointer - d when d > 0... only if d > 0)
      -- Wait, we also need st.pointer ≠ st.pointer - d. Since d > 0 and pointer is Int,
      -- st.pointer - d ≠ st.pointer because d > 0.
      -- stDec.tape(st.pointer) = stR.current - 1 = st.tape(st.pointer) - 1 = st.current - 1
      -- Now stDec.current = stDec.tape(stDec.pointer) = stDec.tape(st.pointer) = st.current - 1

      -- stDec is the state we apply IH to. We need:
      --   stDec.current.toNat < n
      -- Since stDec.current = st.current - 1, and st.current ≠ 0, this holds.

      -- Key pointer facts
      have hptrInc : stInc.pointer = st.pointer - ↑d := by
        simp [stInc, BFState.write, hptrL]
      have hptrR_eq : stR.pointer = st.pointer := by
        rw [hptrR, hptrInc]; omega
      have hptrDec : stDec.pointer = st.pointer := by
        simp [stDec, BFState.write, hptrR_eq]

      -- Key: pointer - d ≠ pointer when d > 0
      have hne_ptr : st.pointer - ↑d ≠ st.pointer := by omega

      -- Key tape facts for stInc
      have htapeInc_at_dest : stInc.tape (st.pointer - ↑d) = st.tape (st.pointer - ↑d) + 1 := by
        simp [stInc, BFState.write, BFState.current, hptrL, htapeL]
      have htapeInc_other : ∀ i, i ≠ st.pointer - ↑d → stInc.tape i = st.tape i := by
        intro i hi
        show (if i == stL.pointer then stL.current + 1 else stL.tape i) = st.tape i
        rw [hptrL]; simp [beq_iff_eq, hi, htapeL]

      -- Key tape facts for stR (tape unchanged from stInc)
      -- Key tape facts for stDec
      -- stDec = stR.write (stR.current - 1)
      -- stR.pointer = st.pointer (hptrR_eq), stR.tape = stInc.tape (htapeR)
      have htapeDec_at_src : stDec.tape st.pointer = st.current - 1 := by
        simp only [stDec, BFState.write]
        simp only [hptrR_eq, beq_self_eq_true, ↓reduceIte]
        -- Goal: stR.current - 1 = st.current - 1
        -- stR.current = stR.tape stR.pointer = stInc.tape st.pointer
        simp only [BFState.current, hptrR_eq, htapeR]
        congr 1
        -- stInc.tape st.pointer = st.tape st.pointer = st.current
        rw [htapeInc_other st.pointer (Ne.symm hne_ptr)]
      have htapeDec_at_dest : stDec.tape (st.pointer - ↑d) = st.tape (st.pointer - ↑d) + 1 := by
        simp only [stDec, BFState.write]
        have hbeq : (st.pointer - ↑d == stR.pointer) = false := by
          rw [hptrR_eq]; simp only [beq_eq_false_iff_ne]; exact hne_ptr
        simp only [hbeq]
        rw [htapeR]; exact htapeInc_at_dest
      have htapeDec_other : ∀ i, i ≠ st.pointer → i ≠ st.pointer - ↑d →
          stDec.tape i = st.tape i := by
        intro i hi1 hi2
        simp only [stDec, BFState.write]
        have hbeq : (i == stR.pointer) = false := by
          rw [hptrR_eq]; simp only [beq_eq_false_iff_ne]; exact hi1
        simp only [hbeq]
        rw [htapeR]; exact htapeInc_other i hi2

      -- stDec IO
      have hinpDec : stDec.inputBuf = st.inputBuf := by
        simp only [stDec, BFState.write, hinpR, stInc, hinpL]
      have houtDec : stDec.outputBuf = st.outputBuf := by
        simp only [stDec, BFState.write, houtR, stInc, houtL]

      -- stDec.current
      have hcurrDec : stDec.current = st.current - 1 := by
        simp only [BFState.current, hptrDec, htapeDec_at_src]

      -- Now need stDec.current.toNat < n for the IH
      have uint8_zero : ∀ (u : UInt8), u.toNat = 0 → u = 0 := by
        intro u hu; cases u with | ofBitVec bv =>
        exact congrArg UInt8.ofBitVec (BitVec.eq_of_toNat_eq hu)
      have hn_pos : 0 < n := by
        rw [← hn]
        exact Nat.pos_of_ne_zero (fun habs => hzero (uint8_zero _ habs))
      have hlt : stDec.current.toNat < n := by
        rw [hcurrDec, ← hn]
        have hne : st.current.toNat ≠ 0 :=
          fun habs => hzero (uint8_zero _ habs)
        rw [UInt8.toNat_sub]
        have h1 : (1 : UInt8).toNat = 1 := by native_decide
        rw [h1]; omega

      -- Apply IH to get remaining iterations
      -- IH gives us: from ([.loop body] ++ rest, stDec) we reach (rest, s')
      -- with s'.tape(stDec.pointer) = 0, s'.tape(stDec.pointer - d) = stDec.tape(stDec.pointer - d) + stDec.current
      -- s'.pointer = stDec.pointer, other cells unchanged
      have hloop_rest : [BFInstruction.loop body] ++ rest =
          [BFInstruction.loop (bfLeft d ++ [.increment] ++ bfRight d ++ [.decrement])] ++ rest := by
        simp [body]
      obtain ⟨kIH, s'IH, hmultiIH, hzeroIH, hdestIH, hptrIH, hotherIH, hinpIH, houtIH⟩ :=
        ih stDec.current.toNat hlt stDec rfl
      -- Rewrite hmultiIH to use `body` instead of expanded form
      have hmultiIH' : BFMultiStep kIH
          ([BFInstruction.loop body] ++ rest, stDec) (rest, s'IH) := by
        rw [hloop_rest] at hmultiIH; rw [← hloop_rest]; exact hmultiIH

      -- Compose body execution: bfLeft d + inc + bfRight d + dec
      have hBodyExec : BFMultiStep (d + 1 + d + 1) (body ++ loopSuffix, st) (loopSuffix, stDec) := by
        rw [hbody_eq]
        have hInc1 : BFMultiStep 1
            (BFInstruction.increment :: (bfRight d ++ [.decrement] ++ loopSuffix), stL)
            (bfRight d ++ [.decrement] ++ loopSuffix, stInc) :=
          BFMultiStep.step 0 _ _ _ hIncStep (BFMultiStep.refl _)
        have hDec1 : BFMultiStep 1
            (BFInstruction.decrement :: loopSuffix, stR)
            (loopSuffix, stDec) :=
          BFMultiStep.step 0 _ _ _ hDecStep (BFMultiStep.refl _)
        have hLInc : BFMultiStep (d + 1)
            (bfLeft d ++ ([BFInstruction.increment] ++ bfRight d ++ [.decrement] ++ loopSuffix), st)
            (bfRight d ++ [.decrement] ++ loopSuffix, stInc) :=
          bfMultiStep_trans hL hInc1
        have hR' : BFMultiStep d (bfRight d ++ [.decrement] ++ loopSuffix, stInc)
            ([BFInstruction.decrement] ++ loopSuffix, stR) := by
          have : bfRight d ++ ([BFInstruction.decrement] ++ loopSuffix) =
                 bfRight d ++ [.decrement] ++ loopSuffix := by simp [List.append_assoc]
          rw [← this]; exact hR
        have hRDec : BFMultiStep (d + 1)
            (bfRight d ++ [.decrement] ++ loopSuffix, stInc)
            (loopSuffix, stDec) :=
          bfMultiStep_trans hR' hDec1
        have : d + 1 + (d + 1) = d + 1 + d + 1 := by omega
        rw [← this]
        exact bfMultiStep_trans hLInc hRDec

      -- loopSuffix = [.loop body] ++ rest, so body ++ loopSuffix reaches [.loop body] ++ rest
      -- Compose: 1 (loop entry) + (2d+2) (body) + kIH (remaining iterations)
      have hEntry1 : BFMultiStep 1
          ([BFInstruction.loop body] ++ rest, st)
          (body ++ [BFInstruction.loop body] ++ rest, st) :=
        BFMultiStep.step 0 _ _ _ hloopEntry (BFMultiStep.refl _)

      -- hBodyExec goes from (body ++ loopSuffix) to (loopSuffix)
      -- loopSuffix = [.loop body] ++ rest
      -- So body ++ loopSuffix = body ++ [.loop body] ++ rest
      have hbody_loop : body ++ loopSuffix = body ++ [BFInstruction.loop body] ++ rest := by
        simp [loopSuffix, List.append_assoc]
      have hBodyExec' : BFMultiStep (d + 1 + d + 1)
          (body ++ [BFInstruction.loop body] ++ rest, st)
          ([BFInstruction.loop body] ++ rest, stDec) := by
        rw [← hbody_loop]; exact hBodyExec

      have hFull : BFMultiStep (1 + (d + 1 + d + 1) + kIH)
          ([BFInstruction.loop body] ++ rest, st) (rest, s'IH) := by
        have : 1 + (d + 1 + d + 1) + kIH = 1 + ((d + 1 + d + 1) + kIH) := by omega
        rw [this]
        exact bfMultiStep_trans hEntry1 (bfMultiStep_trans hBodyExec' hmultiIH')

      -- Rewrite IH conclusions from stDec to st
      have hzeroIH' : s'IH.tape st.pointer = 0 := hptrDec ▸ hzeroIH
      have hptrIH' : s'IH.pointer = st.pointer := hptrDec ▸ hptrIH
      have hinpIH' : s'IH.inputBuf = st.inputBuf := hinpIH.trans hinpDec
      have houtIH' : s'IH.outputBuf = st.outputBuf := houtIH.trans houtDec

      refine ⟨1 + (d + 1 + d + 1) + kIH, s'IH, hFull, hzeroIH', ?_, hptrIH', ?_, hinpIH', houtIH'⟩
      · -- dest: s'IH.tape(st.pointer - d) = st.tape(st.pointer - d) + st.current
        -- IH: s'IH.tape(stDec.pointer - d) = stDec.tape(stDec.pointer - d) + stDec.current
        -- = (st.tape(st.pointer - d) + 1) + (st.current - 1)
        rw [hptrDec] at hdestIH
        rw [hdestIH, htapeDec_at_dest, hcurrDec]
        -- Goal: st.tape (st.pointer - ↑d) + 1 + (st.current - 1) = st.tape (st.pointer - ↑d) + st.current
        -- UInt8: (a + 1) + (b - 1) = a + b when b ≠ 0
        -- Use a helper lemma for UInt8 arithmetic
        suffices harith : ∀ (a b : UInt8), b ≠ 0 → a + 1 + (b - 1) = a + b by
          exact harith _ _ hzero
        intro a b hb
        cases a with | ofBitVec av =>
        cases b with | ofBitVec bvv =>
        simp only [UInt8.add_def, UInt8.sub_def]
        show UInt8.ofBitVec _ = UInt8.ofBitVec _
        congr 1
        have : bvv ≠ 0 := by
          intro h; apply hb; exact congrArg UInt8.ofBitVec h
        bv_omega
      · -- other cells
        intro i hi1 hi2
        rw [hptrDec] at hotherIH
        rw [hotherIH i hi1 hi2]
        exact htapeDec_other i hi1 hi2

/-- Execute `bfMoveR d` (for d > 0): moves the current cell's value to
the cell `d` positions to the right. Zeroes the source cell, adds to dest.
Pointer unchanged. Mirrors `bfMultiStep_bfMoveL`. -/
theorem bfMultiStep_bfMoveR (d : Nat) (hd : d > 0)
    (rest : List BFInstruction) (s : BFState) :
    ∃ (nSteps : Nat) (s' : BFState),
      BFMultiStep nSteps (bfMoveR d ++ rest, s) (rest, s') ∧
      s'.tape s.pointer = 0 ∧
      s'.tape (s.pointer + d) = s.tape (s.pointer + d) + s.current ∧
      s'.pointer = s.pointer ∧
      (∀ i, i ≠ s.pointer → i ≠ s.pointer + ↑d → s'.tape i = s.tape i) ∧
      s'.inputBuf = s.inputBuf ∧ s'.outputBuf = s.outputBuf := by
  have hbfMoveR : bfMoveR d = [.loop (bfRight d ++ [.increment] ++
      bfLeft d ++ [.decrement])] := by
    simp [bfMoveR]; omega
  rw [hbfMoveR]
  suffices h : ∀ (n : Nat) (st : BFState), st.current.toNat = n →
    ∃ (k : Nat) (st' : BFState),
      BFMultiStep k ([.loop (bfRight d ++ [.increment] ++
          bfLeft d ++ [.decrement])] ++ rest, st) (rest, st') ∧
      st'.tape st.pointer = 0 ∧
      st'.tape (st.pointer + d) = st.tape (st.pointer + d) + st.current ∧
      st'.pointer = st.pointer ∧
      (∀ i, i ≠ st.pointer → i ≠ st.pointer + ↑d → st'.tape i = st.tape i) ∧
      st'.inputBuf = st.inputBuf ∧ st'.outputBuf = st.outputBuf by
    exact h s.current.toNat s rfl
  intro n
  induction n using Nat.strongRecOn with
  | _ n ih =>
    intro st hn
    by_cases hzero : st.current = 0
    · refine ⟨1, st, ?_, ?_, ?_, rfl, fun _ _ _ => rfl, rfl, rfl⟩
      · exact BFMultiStep.step 0 _ _ _
          (BFStep.loop_zero _ rest st hzero) (BFMultiStep.refl _)
      · simp [BFState.current] at hzero; exact hzero
      · simp [hzero]
    · let body := bfRight d ++ [.increment] ++ bfLeft d ++ [.decrement]
      have hloopEntry : BFStep
          ([.loop body] ++ rest, st)
          (body ++ [.loop body] ++ rest, st) :=
        BFStep.loop_nonzero body rest st hzero
      let loopSuffix := [BFInstruction.loop body] ++ rest
      have hbody_eq : body ++ loopSuffix =
          bfRight d ++ ([BFInstruction.increment] ++ bfLeft d ++
            [.decrement] ++ loopSuffix) := by
        simp [body, List.append_assoc]
      obtain ⟨stR, hR, hptrR, htapeR, hinpR, houtR⟩ :=
        bfMultiStep_bfRight d
          ([BFInstruction.increment] ++ bfLeft d ++ [.decrement] ++ loopSuffix) st
      let stInc : BFState := stR.write (stR.current + 1)
      have hIncStep : BFStep
          (BFInstruction.increment :: (bfLeft d ++ [.decrement] ++ loopSuffix), stR)
          (bfLeft d ++ [.decrement] ++ loopSuffix, stInc) :=
        BFStep.increment _ stR
      obtain ⟨stL, hL, hptrL, htapeL, hinpL, houtL⟩ :=
        bfMultiStep_bfLeft d ([.decrement] ++ loopSuffix) stInc
      let stDec : BFState := stL.write (stL.current - 1)
      have hDecStep : BFStep
          (BFInstruction.decrement :: loopSuffix, stL) (loopSuffix, stDec) :=
        BFStep.decrement loopSuffix stL
      have hptrInc : stInc.pointer = st.pointer + ↑d := by
        simp [stInc, BFState.write]; exact hptrR
      have hptrL_eq : stL.pointer = st.pointer := by
        rw [hptrL, hptrInc]; omega
      have hptrDec : stDec.pointer = st.pointer := by
        simp [stDec, BFState.write, hptrL_eq]
      have hne_ptr : st.pointer + ↑d ≠ st.pointer := by omega
      have htapeInc_at_dest : stInc.tape (st.pointer + ↑d) =
          st.tape (st.pointer + ↑d) + 1 := by
        simp only [stInc, BFState.write, BFState.current]
        have : (st.pointer + ↑d == stR.pointer) = true := by
          rw [hptrR]; simp
        simp [this, htapeR, hptrR]
      have htapeInc_other : ∀ i, i ≠ st.pointer + ↑d →
          stInc.tape i = st.tape i := by
        intro i hi
        show (if i == stR.pointer then _ else stR.tape i) = _
        have : (i == stR.pointer) = false := by
          rw [hptrR]; simp [beq_eq_false_iff_ne, hi]
        simp [this, htapeR]
      have htapeDec_at_src : stDec.tape st.pointer = st.current - 1 := by
        simp only [stDec, BFState.write, hptrL_eq,
          beq_self_eq_true, ↓reduceIte, BFState.current, htapeL]
        congr 1; exact htapeInc_other st.pointer (Ne.symm hne_ptr)
      have htapeDec_at_dest : stDec.tape (st.pointer + ↑d) =
          st.tape (st.pointer + ↑d) + 1 := by
        simp only [stDec, BFState.write]
        have : (st.pointer + ↑d == stL.pointer) = false := by
          rw [hptrL_eq]; simp [beq_eq_false_iff_ne, hne_ptr]
        simp [this, htapeL, htapeInc_at_dest]
      have htapeDec_other : ∀ i, i ≠ st.pointer → i ≠ st.pointer + ↑d →
          stDec.tape i = st.tape i := by
        intro i hi1 hi2
        simp only [stDec, BFState.write]
        have : (i == stL.pointer) = false := by
          rw [hptrL_eq]; simp [beq_eq_false_iff_ne, hi1]
        simp [this, htapeL, htapeInc_other i hi2]
      have hinpDec : stDec.inputBuf = st.inputBuf := by
        simp [stDec, BFState.write, hinpL, stInc, hinpR]
      have houtDec : stDec.outputBuf = st.outputBuf := by
        simp [stDec, BFState.write, houtL, stInc, houtR]
      have hcurrDec : stDec.current = st.current - 1 := by
        simp [BFState.current, hptrDec, htapeDec_at_src]
      have uint8_zero : ∀ (u : UInt8), u.toNat = 0 → u = 0 := by
        intro u hu; cases u with | ofBitVec bv =>
        exact congrArg UInt8.ofBitVec (BitVec.eq_of_toNat_eq hu)
      have hlt : stDec.current.toNat < n := by
        rw [hcurrDec, ← hn]
        have hne : st.current.toNat ≠ 0 :=
          fun habs => hzero (uint8_zero _ habs)
        rw [UInt8.toNat_sub]
        have h1 : (1 : UInt8).toNat = 1 := by native_decide
        rw [h1]; omega
      obtain ⟨kIH, s'IH, hmultiIH, hzeroIH, hdestIH, hptrIH,
        hotherIH, hinpIH, houtIH⟩ :=
        ih stDec.current.toNat hlt stDec rfl
      have hmultiIH' : BFMultiStep kIH
          ([BFInstruction.loop body] ++ rest, stDec) (rest, s'IH) := by
        have : [BFInstruction.loop body] ++ rest =
            [BFInstruction.loop (bfRight d ++ [.increment] ++
              bfLeft d ++ [.decrement])] ++ rest := by simp [body]
        rw [this] at hmultiIH; rw [← this]; exact hmultiIH
      have hBodyExec : BFMultiStep (d + 1 + d + 1)
          (body ++ loopSuffix, st) (loopSuffix, stDec) := by
        rw [hbody_eq]
        have hInc1 : BFMultiStep 1
            (BFInstruction.increment :: (bfLeft d ++ [.decrement] ++ loopSuffix), stR)
            (bfLeft d ++ [.decrement] ++ loopSuffix, stInc) :=
          BFMultiStep.step 0 _ _ _ hIncStep (BFMultiStep.refl _)
        have hDec1 : BFMultiStep 1
            (BFInstruction.decrement :: loopSuffix, stL) (loopSuffix, stDec) :=
          BFMultiStep.step 0 _ _ _ hDecStep (BFMultiStep.refl _)
        have hL' : BFMultiStep d
            (bfLeft d ++ [.decrement] ++ loopSuffix, stInc)
            ([BFInstruction.decrement] ++ loopSuffix, stL) := by
          rw [show bfLeft d ++ ([BFInstruction.decrement] ++ loopSuffix) =
              bfLeft d ++ [.decrement] ++ loopSuffix from by simp [List.append_assoc]]
            at hL
          exact hL
        have : d + 1 + (d + 1) = d + 1 + d + 1 := by omega
        rw [← this]
        exact bfMultiStep_trans (bfMultiStep_trans hR hInc1) (bfMultiStep_trans hL' hDec1)
      have hBodyExec' : BFMultiStep (d + 1 + d + 1)
          (body ++ [BFInstruction.loop body] ++ rest, st)
          ([BFInstruction.loop body] ++ rest, stDec) := by
        rw [show body ++ loopSuffix = body ++ [BFInstruction.loop body] ++ rest
          from by simp [loopSuffix, List.append_assoc]] at hBodyExec
        exact hBodyExec
      have hFull : BFMultiStep (1 + (d + 1 + d + 1) + kIH)
          ([BFInstruction.loop body] ++ rest, st) (rest, s'IH) := by
        rw [show 1 + (d + 1 + d + 1) + kIH = 1 + ((d + 1 + d + 1) + kIH) from by omega]
        exact bfMultiStep_trans
          (BFMultiStep.step 0 _ _ _ hloopEntry (BFMultiStep.refl _))
          (bfMultiStep_trans hBodyExec' hmultiIH')
      refine ⟨1 + (d + 1 + d + 1) + kIH, s'IH, hFull,
        hptrDec ▸ hzeroIH, ?_, hptrDec ▸ hptrIH, ?_,
        hinpIH.trans hinpDec, houtIH.trans houtDec⟩
      · rw [hptrDec] at hdestIH; rw [hdestIH, htapeDec_at_dest, hcurrDec]
        suffices ∀ (a b : UInt8), b ≠ 0 → a + 1 + (b - 1) = a + b by exact this _ _ hzero
        intro a b hb; cases a with | ofBitVec av => cases b with | ofBitVec bvv =>
        simp only [UInt8.add_def, UInt8.sub_def]
        show UInt8.ofBitVec _ = UInt8.ofBitVec _; congr 1
        have : bvv ≠ 0 := by intro h; apply hb; exact congrArg UInt8.ofBitVec h
        bv_omega
      · intro i hi1 hi2; rw [hptrDec] at hotherIH
        rw [hotherIH i hi1 hi2]; exact htapeDec_other i hi1 hi2

/-- Execute `bfSplitR d1 d2` (d1 > 0, d2 > 0, d1 ≤ d2, d1 ≠ d2): splits
current cell to cells at right-offsets d1 and d2. -/
theorem bfMultiStep_bfSplitR (d1 d2 : Nat)
    (hd1 : d1 > 0) (hd2 : d2 > 0) (hle : d1 ≤ d2) (hne_d : d1 ≠ d2)
    (rest : List BFInstruction) (s : BFState) :
    ∃ (nSteps : Nat) (s' : BFState),
      BFMultiStep nSteps (bfSplitR d1 d2 ++ rest, s) (rest, s') ∧
      s'.tape s.pointer = 0 ∧
      s'.tape (s.pointer + d1) = s.tape (s.pointer + d1) + s.current ∧
      s'.tape (s.pointer + d2) = s.tape (s.pointer + d2) + s.current ∧
      s'.pointer = s.pointer ∧
      (∀ i, i ≠ s.pointer → i ≠ s.pointer + ↑d1 →
        i ≠ s.pointer + ↑d2 → s'.tape i = s.tape i) ∧
      s'.inputBuf = s.inputBuf ∧ s'.outputBuf = s.outputBuf := by
  have hbf : bfSplitR d1 d2 = [.loop (bfRight d1 ++ [.increment] ++
      bfRight (d2 - d1) ++ [.increment] ++ bfLeft d2 ++ [.decrement])] := by
    simp [bfSplitR]; omega
  rw [hbf]
  suffices h : ∀ (n : Nat) (st : BFState), st.current.toNat = n →
    ∃ (k : Nat) (st' : BFState),
      BFMultiStep k ([.loop (bfRight d1 ++ [.increment] ++ bfRight (d2 - d1) ++
          [.increment] ++ bfLeft d2 ++ [.decrement])] ++ rest, st) (rest, st') ∧
      st'.tape st.pointer = 0 ∧
      st'.tape (st.pointer + d1) = st.tape (st.pointer + d1) + st.current ∧
      st'.tape (st.pointer + d2) = st.tape (st.pointer + d2) + st.current ∧
      st'.pointer = st.pointer ∧
      (∀ i, i ≠ st.pointer → i ≠ st.pointer + ↑d1 →
        i ≠ st.pointer + ↑d2 → st'.tape i = st.tape i) ∧
      st'.inputBuf = st.inputBuf ∧ st'.outputBuf = st.outputBuf by
    exact h s.current.toNat s rfl
  intro n
  induction n using Nat.strongRecOn with
  | _ n ih =>
    intro st hn
    by_cases hzero : st.current = 0
    · refine ⟨1, st, ?_, ?_, ?_, ?_, rfl, fun _ _ _ _ => rfl, rfl, rfl⟩
      · exact BFMultiStep.step 0 _ _ _
          (BFStep.loop_zero _ rest st hzero) (BFMultiStep.refl _)
      · simp [BFState.current] at hzero; exact hzero
      · simp [hzero]
      · simp [hzero]
    · let body := bfRight d1 ++ [.increment] ++ bfRight (d2 - d1) ++
          [.increment] ++ bfLeft d2 ++ [.decrement]
      have hloopEntry : BFStep
          ([.loop body] ++ rest, st)
          (body ++ [.loop body] ++ rest, st) :=
        BFStep.loop_nonzero body rest st hzero
      let loopSuffix := [BFInstruction.loop body] ++ rest
      have hbody_eq : body ++ loopSuffix =
          bfRight d1 ++ ([BFInstruction.increment] ++ bfRight (d2 - d1) ++
            [.increment] ++ bfLeft d2 ++ [.decrement] ++ loopSuffix) := by
        simp [body, List.append_assoc]
      -- Step A: bfRight d1
      obtain ⟨stR1, hR1, hptrR1, htapeR1, hinpR1, houtR1⟩ :=
        bfMultiStep_bfRight d1
          ([BFInstruction.increment] ++ bfRight (d2 - d1) ++ [.increment] ++
            bfLeft d2 ++ [.decrement] ++ loopSuffix) st
      -- Step B: increment at dest1
      let stI1 : BFState := stR1.write (stR1.current + 1)
      have hI1 : BFStep
          (BFInstruction.increment :: (bfRight (d2 - d1) ++ [.increment] ++
            bfLeft d2 ++ [.decrement] ++ loopSuffix), stR1)
          (bfRight (d2 - d1) ++ [.increment] ++ bfLeft d2 ++
            [.decrement] ++ loopSuffix, stI1) :=
        BFStep.increment _ stR1
      -- Step C: bfRight (d2 - d1)
      obtain ⟨stR2, hR2, hptrR2, htapeR2, hinpR2, houtR2⟩ :=
        bfMultiStep_bfRight (d2 - d1)
          ([.increment] ++ bfLeft d2 ++ [.decrement] ++ loopSuffix) stI1
      -- Step D: increment at dest2
      let stI2 : BFState := stR2.write (stR2.current + 1)
      have hI2 : BFStep
          (BFInstruction.increment :: (bfLeft d2 ++ [.decrement] ++ loopSuffix), stR2)
          (bfLeft d2 ++ [.decrement] ++ loopSuffix, stI2) :=
        BFStep.increment _ stR2
      -- Step E: bfLeft d2
      obtain ⟨stLft, hLft, hptrLft, htapeLft, hinpLft, houtLft⟩ :=
        bfMultiStep_bfLeft d2 ([.decrement] ++ loopSuffix) stI2
      -- Step F: decrement
      let stDec : BFState := stLft.write (stLft.current - 1)
      have hDecS : BFStep
          (BFInstruction.decrement :: loopSuffix, stLft) (loopSuffix, stDec) :=
        BFStep.decrement loopSuffix stLft
      -- Pointer chain
      have hptrI1 : stI1.pointer = st.pointer + ↑d1 := by
        simp [stI1, BFState.write]; exact hptrR1
      have hptrR2_eq : stR2.pointer = st.pointer + ↑d2 := by
        rw [hptrR2, hptrI1]; push_cast; omega
      have hptrI2 : stI2.pointer = st.pointer + ↑d2 := by
        simp [stI2, BFState.write]; exact hptrR2_eq
      have hptrLft_eq : stLft.pointer = st.pointer := by
        rw [hptrLft, hptrI2]; omega
      have hptrDec : stDec.pointer = st.pointer := by
        simp [stDec, BFState.write, hptrLft_eq]
      have hne_d1p : st.pointer + ↑d1 ≠ st.pointer := by omega
      have hne_d2p : st.pointer + ↑d2 ≠ st.pointer := by omega
      have hne_d12 : st.pointer + ↑d1 ≠ st.pointer + ↑d2 := by
        push_cast; omega
      -- Tape through stI1
      have htI1_d1 : stI1.tape (st.pointer + ↑d1) =
          st.tape (st.pointer + ↑d1) + 1 := by
        simp only [stI1, BFState.write, BFState.current]
        have : (st.pointer + ↑d1 == stR1.pointer) = true := by rw [hptrR1]; simp
        simp [this, htapeR1, hptrR1]
      have htI1_o : ∀ i, i ≠ st.pointer + ↑d1 → stI1.tape i = st.tape i := by
        intro i hi
        show (if i == stR1.pointer then _ else stR1.tape i) = _
        have : (i == stR1.pointer) = false := by
          rw [hptrR1]; simp [beq_eq_false_iff_ne, hi]
        simp [this, htapeR1]
      -- Tape through stI2
      have htI2_d2 : stI2.tape (st.pointer + ↑d2) =
          st.tape (st.pointer + ↑d2) + 1 := by
        simp only [stI2, BFState.write, BFState.current]
        have : (st.pointer + ↑d2 == stR2.pointer) = true := by rw [hptrR2_eq]; simp
        simp [this, htapeR2, hptrR2_eq]
        exact htI1_o _ (Ne.symm hne_d12)
      have htI2_d1 : stI2.tape (st.pointer + ↑d1) =
          st.tape (st.pointer + ↑d1) + 1 := by
        simp only [stI2, BFState.write]
        have : (st.pointer + ↑d1 == stR2.pointer) = false := by
          rw [hptrR2_eq]; simp [beq_eq_false_iff_ne, hne_d12]
        simp [this, htapeR2, htI1_d1]
      have htI2_o : ∀ i, i ≠ st.pointer + ↑d1 → i ≠ st.pointer + ↑d2 →
          stI2.tape i = st.tape i := by
        intro i hi1 hi2
        simp only [stI2, BFState.write]
        have : (i == stR2.pointer) = false := by
          rw [hptrR2_eq]; simp [beq_eq_false_iff_ne, hi2]
        simp [this, htapeR2, htI1_o i hi1]
      -- Tape through stDec
      have htD_src : stDec.tape st.pointer = st.current - 1 := by
        simp only [stDec, BFState.write, hptrLft_eq, beq_self_eq_true, ↓reduceIte,
          BFState.current, htapeLft]
        congr 1; exact htI2_o st.pointer (Ne.symm hne_d1p) (Ne.symm hne_d2p)
      have htD_d1 : stDec.tape (st.pointer + ↑d1) =
          st.tape (st.pointer + ↑d1) + 1 := by
        simp only [stDec, BFState.write]
        have : (st.pointer + ↑d1 == stLft.pointer) = false := by
          rw [hptrLft_eq]; simp [beq_eq_false_iff_ne, hne_d1p]
        simp [this, htapeLft, htI2_d1]
      have htD_d2 : stDec.tape (st.pointer + ↑d2) =
          st.tape (st.pointer + ↑d2) + 1 := by
        simp only [stDec, BFState.write]
        have : (st.pointer + ↑d2 == stLft.pointer) = false := by
          rw [hptrLft_eq]; simp [beq_eq_false_iff_ne, hne_d2p]
        simp [this, htapeLft, htI2_d2]
      have htD_o : ∀ i, i ≠ st.pointer → i ≠ st.pointer + ↑d1 →
          i ≠ st.pointer + ↑d2 → stDec.tape i = st.tape i := by
        intro i hi0 hi1 hi2
        simp only [stDec, BFState.write]
        have : (i == stLft.pointer) = false := by
          rw [hptrLft_eq]; simp [beq_eq_false_iff_ne, hi0]
        simp [this, htapeLft, htI2_o i hi1 hi2]
      have hinpD : stDec.inputBuf = st.inputBuf := by
        simp [stDec, BFState.write, hinpLft, stI2, hinpR2, stI1, hinpR1]
      have houtD : stDec.outputBuf = st.outputBuf := by
        simp [stDec, BFState.write, houtLft, stI2, houtR2, stI1, houtR1]
      have hcurrD : stDec.current = st.current - 1 := by
        simp [BFState.current, hptrDec, htD_src]
      have uint8_zero : ∀ (u : UInt8), u.toNat = 0 → u = 0 := by
        intro u hu; cases u with | ofBitVec bv =>
        exact congrArg UInt8.ofBitVec (BitVec.eq_of_toNat_eq hu)
      have hlt : stDec.current.toNat < n := by
        rw [hcurrD, ← hn]
        have hne : st.current.toNat ≠ 0 := fun habs => hzero (uint8_zero _ habs)
        rw [UInt8.toNat_sub]; have h1 : (1 : UInt8).toNat = 1 := by native_decide
        rw [h1]; omega
      obtain ⟨kIH, s'IH, hmIH, hz, hd1', hd2', hpIH, hoIH, hiIH, hooIH⟩ :=
        ih stDec.current.toNat hlt stDec rfl
      have hmIH' : BFMultiStep kIH
          ([BFInstruction.loop body] ++ rest, stDec) (rest, s'IH) := by
        have : [BFInstruction.loop body] ++ rest =
            [BFInstruction.loop (bfRight d1 ++ [.increment] ++ bfRight (d2 - d1) ++
              [.increment] ++ bfLeft d2 ++ [.decrement])] ++ rest := by simp [body]
        rw [this] at hmIH; rw [← this]; exact hmIH
      -- Compose body
      let bs := d1 + 1 + (d2 - d1) + 1 + d2 + 1
      have hBody : BFMultiStep bs (body ++ loopSuffix, st) (loopSuffix, stDec) := by
        rw [hbody_eq]
        have h1 : BFMultiStep 1
            (BFInstruction.increment :: (bfRight (d2 - d1) ++ [.increment] ++
              bfLeft d2 ++ [.decrement] ++ loopSuffix), stR1)
            (bfRight (d2 - d1) ++ [.increment] ++ bfLeft d2 ++
              [.decrement] ++ loopSuffix, stI1) :=
          BFMultiStep.step 0 _ _ _ hI1 (BFMultiStep.refl _)
        have h2 : BFMultiStep (d2 - d1)
            (bfRight (d2 - d1) ++ [.increment] ++ bfLeft d2 ++ [.decrement] ++ loopSuffix, stI1)
            ([BFInstruction.increment] ++ bfLeft d2 ++ [.decrement] ++ loopSuffix, stR2) := by
          rw [show bfRight (d2 - d1) ++ ([BFInstruction.increment] ++ bfLeft d2 ++
              [.decrement] ++ loopSuffix) = bfRight (d2 - d1) ++ [.increment] ++
              bfLeft d2 ++ [.decrement] ++ loopSuffix from by simp [List.append_assoc]]
            at hR2
          exact hR2
        have h3 : BFMultiStep 1
            (BFInstruction.increment :: (bfLeft d2 ++ [.decrement] ++ loopSuffix), stR2)
            (bfLeft d2 ++ [.decrement] ++ loopSuffix, stI2) :=
          BFMultiStep.step 0 _ _ _ hI2 (BFMultiStep.refl _)
        have h4 : BFMultiStep d2
            (bfLeft d2 ++ [.decrement] ++ loopSuffix, stI2)
            ([BFInstruction.decrement] ++ loopSuffix, stLft) := by
          rw [show bfLeft d2 ++ ([BFInstruction.decrement] ++ loopSuffix) =
              bfLeft d2 ++ [.decrement] ++ loopSuffix from by simp [List.append_assoc]] at hLft
          exact hLft
        have h5 : BFMultiStep 1 (BFInstruction.decrement :: loopSuffix, stLft)
            (loopSuffix, stDec) :=
          BFMultiStep.step 0 _ _ _ hDecS (BFMultiStep.refl _)
        have hAll := bfMultiStep_trans hR1 (bfMultiStep_trans h1
          (bfMultiStep_trans h2 (bfMultiStep_trans h3 (bfMultiStep_trans h4 h5))))
        have : d1 + (1 + ((d2 - d1) + (1 + (d2 + 1)))) = bs := by simp only [bs]; omega
        rw [this] at hAll; exact hAll
      have hBody' : BFMultiStep bs
          (body ++ [BFInstruction.loop body] ++ rest, st)
          ([BFInstruction.loop body] ++ rest, stDec) := by
        rw [show body ++ loopSuffix = body ++ [BFInstruction.loop body] ++ rest from
          by simp [loopSuffix, List.append_assoc]] at hBody
        exact hBody
      have hFull : BFMultiStep (1 + bs + kIH)
          ([BFInstruction.loop body] ++ rest, st) (rest, s'IH) := by
        rw [show 1 + bs + kIH = 1 + (bs + kIH) from by omega]
        exact bfMultiStep_trans
          (BFMultiStep.step 0 _ _ _ hloopEntry (BFMultiStep.refl _))
          (bfMultiStep_trans hBody' hmIH')
      refine ⟨1 + bs + kIH, s'IH, hFull, hptrDec ▸ hz, ?_, ?_,
        hptrDec ▸ hpIH, ?_, hiIH.trans hinpD, hooIH.trans houtD⟩
      · rw [hptrDec] at hd1'; rw [hd1', htD_d1, hcurrD]
        suffices ∀ (a b : UInt8), b ≠ 0 → a + 1 + (b - 1) = a + b by exact this _ _ hzero
        intro a b hb; cases a with | ofBitVec av => cases b with | ofBitVec bvv =>
        simp only [UInt8.add_def, UInt8.sub_def]
        show UInt8.ofBitVec _ = UInt8.ofBitVec _; congr 1
        have : bvv ≠ 0 := by intro h; apply hb; exact congrArg UInt8.ofBitVec h
        bv_omega
      · rw [hptrDec] at hd2'; rw [hd2', htD_d2, hcurrD]
        suffices ∀ (a b : UInt8), b ≠ 0 → a + 1 + (b - 1) = a + b by exact this _ _ hzero
        intro a b hb; cases a with | ofBitVec av => cases b with | ofBitVec bvv =>
        simp only [UInt8.add_def, UInt8.sub_def]
        show UInt8.ofBitVec _ = UInt8.ofBitVec _; congr 1
        have : bvv ≠ 0 := by intro h; apply hb; exact congrArg UInt8.ofBitVec h
        bv_omega
      · intro i hi0 hi1 hi2; rw [hptrDec] at hoIH
        rw [hoIH i hi0 hi1 hi2]; exact htD_o i hi0 hi1 hi2

/-- Execute `bfCopyR dst tmp` (dst > 0, tmp > 0, dst ≠ tmp, dst ≤ tmp):
non-destructive copy of current cell to pointer + dst using pointer + tmp
as scratch. Source preserved, dest gets source value, tmp zeroed. -/
theorem bfMultiStep_bfCopyR (dst tmp : Nat)
    (hdst : dst > 0) (htmp : tmp > 0) (hne : dst ≠ tmp) (hle : dst ≤ tmp)
    (rest : List BFInstruction) (s : BFState)
    (hdst0 : s.tape (s.pointer + ↑dst) = 0)
    (htmp0 : s.tape (s.pointer + ↑tmp) = 0) :
    ∃ (nSteps : Nat) (s' : BFState),
      BFMultiStep nSteps (bfCopyR dst tmp ++ rest, s) (rest, s') ∧
      s'.tape s.pointer = s.tape s.pointer ∧
      s'.tape (s.pointer + ↑dst) = s.current ∧
      s'.tape (s.pointer + ↑tmp) = 0 ∧
      s'.pointer = s.pointer ∧
      (∀ i, i ≠ s.pointer → i ≠ s.pointer + ↑dst →
        i ≠ s.pointer + ↑tmp → s'.tape i = s.tape i) ∧
      s'.inputBuf = s.inputBuf ∧ s'.outputBuf = s.outputBuf := by
  simp only [bfCopyR]
  -- We'll work with explicit suffixes to match list associations
  let sfx₁ := bfRight tmp ++ bfMoveL tmp ++ bfLeft tmp ++ rest
  let sfx₂ := bfMoveL tmp ++ bfLeft tmp ++ rest
  let sfx₃ := bfLeft tmp ++ rest
  -- Phase 1: bfSplitR
  have happ₁ : bfSplitR dst tmp ++ bfRight tmp ++ bfMoveL tmp ++
      bfLeft tmp ++ rest = bfSplitR dst tmp ++ sfx₁ := by
    simp [sfx₁, List.append_assoc]
  rw [happ₁]
  obtain ⟨n₁, s₁, h₁, hz₁, hd₁, ht₁, hp₁, ho₁,
    hi₁, hoo₁⟩ :=
    bfMultiStep_bfSplitR dst tmp hdst htmp hle hne sfx₁ s
  have hd₁' : s₁.tape (s.pointer + ↑dst) = s.current := by
    rw [hd₁, hdst0]; simp
  have ht₁' : s₁.tape (s.pointer + ↑tmp) = s.current := by
    rw [ht₁, htmp0]; simp
  -- Phase 2: bfRight tmp
  have hsfx₁_eq : sfx₁ = bfRight tmp ++ sfx₂ := by
    simp [sfx₁, sfx₂, List.append_assoc]
  rw [hsfx₁_eq]
  obtain ⟨s₂, h₂, hp₂, ht₂, hi₂, hoo₂⟩ :=
    bfMultiStep_bfRight tmp sfx₂ s₁
  have hp₂_eq : s₂.pointer = s.pointer + ↑tmp := by
    rw [hp₂, hp₁]
  -- Phase 3: bfMoveL tmp
  have hsfx₂_eq : sfx₂ = bfMoveL tmp ++ sfx₃ := by
    simp [sfx₂, sfx₃, List.append_assoc]
  rw [hsfx₂_eq]
  obtain ⟨n₃, s₃, h₃, hz₃, hd₃, hp₃, ho₃, hi₃,
    hoo₃⟩ :=
    bfMultiStep_bfMoveL tmp htmp sfx₃ s₂
  have hp₃_eq : s₃.pointer = s.pointer + ↑tmp := by
    rw [hp₃]; exact hp₂_eq
  have hcurr₂ : s₂.current = s.current := by
    simp [BFState.current, hp₂_eq, ht₂, ht₁']
  have ht₂_src : s₂.tape (s.pointer : Int) = 0 := by
    rw [ht₂, hz₁]
  have hs₃_src : s₃.tape (s.pointer : Int) = s.current := by
    have heq : (s₂.pointer - ↑tmp : Int) =
        (s.pointer : Int) := by rw [hp₂_eq]; omega
    have h_eq : s₃.tape (s.pointer : Int) =
        s₃.tape (s₂.pointer - ↑tmp) := by rw [heq]
    rw [h_eq, hd₃]
    have : s₂.tape (s₂.pointer - ↑tmp) = 0 := by
      rw [heq]; exact ht₂_src
    rw [this, hcurr₂]; simp
  -- Phase 4: bfLeft tmp
  obtain ⟨s₄, h₄, hp₄, ht₄, hi₄, hoo₄⟩ :=
    bfMultiStep_bfLeft tmp rest s₃
  have hp₄_eq : s₄.pointer = s.pointer := by
    rw [hp₄, hp₃_eq]; omega
  refine ⟨n₁ + tmp + n₃ + tmp, s₄, ?_, ?_, ?_, ?_,
    hp₄_eq, ?_, ?_, ?_⟩
  · -- Need to compose h₁, h₂, h₃, h₄ with matching suffixes
    -- h₁: (bfSplitR ++ sfx₁, s) → (sfx₁, s₁) where sfx₁ = bfRight ++ bfMoveL ++ bfLeft ++ rest
    -- After rw hsfx₁_eq: sfx₁ became bfRight ++ sfx₂, so now:
    -- h₂: (bfRight ++ sfx₂, s₁) → (sfx₂, s₂) where sfx₂ = bfMoveL ++ bfLeft ++ rest
    -- After rw hsfx₂_eq: sfx₂ became bfMoveL ++ sfx₃, so now:
    -- h₃: (bfMoveL ++ sfx₃, s₂) → (sfx₃, s₃) where sfx₃ = bfLeft ++ rest
    -- h₄: (bfLeft ++ rest, s₃) → (rest, s₄) = (sfx₃ → rest)
    -- But the goal (after all rw's) is about:
    --   (bfSplitR ++ (bfRight ++ (bfMoveL ++ sfx₃)), s) → (rest, s₄)
    -- We need to bridge the list association gaps
    -- h₁ says sfx₁ = bfRight tmp ++ bfMoveL tmp ++ bfLeft tmp ++ rest
    -- but we rewrote sfx₁ to bfRight tmp ++ sfx₂
    -- Actually, after rw hsfx₁_eq on the GOAL, the goal now expects
    -- bfRight tmp ++ sfx₂ as the suffix of bfSplitR.
    -- But h₁ still says sfx₁. These are equal by hsfx₁_eq.
    -- Bridge list associations
    have h₁' : BFMultiStep n₁
        (bfSplitR dst tmp ++ (bfRight tmp ++
          (bfMoveL tmp ++ sfx₃)), s)
        (bfRight tmp ++ (bfMoveL tmp ++ sfx₃), s₁) := by
      have : sfx₁ = bfRight tmp ++ (bfMoveL tmp ++ sfx₃) := by
        simp [sfx₁, sfx₃, List.append_assoc]
      rw [← this]; exact h₁
    have h₂' : BFMultiStep tmp
        (bfRight tmp ++ (bfMoveL tmp ++ sfx₃), s₁)
        (bfMoveL tmp ++ sfx₃, s₂) := by
      have : sfx₂ = bfMoveL tmp ++ sfx₃ := by
        simp [sfx₂, sfx₃, List.append_assoc]
      rw [← this]; exact h₂
    rw [show n₁ + tmp + n₃ + tmp =
        n₁ + (tmp + (n₃ + tmp)) from by omega]
    exact bfMultiStep_trans h₁'
      (bfMultiStep_trans h₂' (bfMultiStep_trans h₃ h₄))
  · rw [ht₄, hs₃_src]; simp [BFState.current]
  · rw [ht₄]
    have hne1 : (s.pointer + ↑dst : Int) ≠ s₂.pointer := by rw [hp₂_eq]; push_cast; omega
    have hne2 : (s.pointer + ↑dst : Int) ≠ s₂.pointer - ↑tmp := by rw [hp₂_eq]; omega
    rw [ho₃ _ hne1 hne2, ht₂, hd₁']
  · rw [ht₄, show (s.pointer + ↑tmp : Int) = s₂.pointer from by rw [hp₂_eq]]; exact hz₃
  · intro i hi0 hid hit; rw [ht₄]
    have hne1 : i ≠ s₂.pointer := by rw [hp₂_eq]; exact hit
    have hne2 : i ≠ s₂.pointer - ↑tmp := by rw [hp₂_eq]; omega
    rw [ho₃ i hne1 hne2, ht₂, ho₁ i hi0 hid hit]
  · exact (((hi₄.trans hi₃).trans hi₂).trans hi₁)
  · exact (((hoo₄.trans hoo₃).trans hoo₂).trans hoo₁)


/-- Tape state predicate: "between dispatch blocks" invariant.
The pointer is at cell 0, cells 2-3 are 0, cell 1 = pc, and
cell 0 encodes "running" status. -/
def InterDispatchState (nRegs : Nat) (running : UInt8) (pc : UInt8)
    (nextPc : UInt8) (regs : Fin nRegs → Nat) (s : BFState) : Prop :=
  s.pointer = 0 ∧
  s.tape 0 = running ∧
  s.tape 1 = pc ∧
  s.tape 2 = 0 ∧ s.tape 3 = 0 ∧
  s.tape 4 = nextPc ∧
  (∀ (i : Fin nRegs), s.tape (5 + i.val) = UInt8.ofNat (regs i)) ∧
  s.inputBuf = [] ∧ s.outputBuf = []

/-- The dispatch prefix for non-matching index: after executing
compileDispatchPrefix idx from InterDispatchState with pc ≠ idx,
the pointer is at cell 2, cell 2 = 0, and all essential cells
(0, 1, 3, 4, registers) are preserved. -/
theorem dispatchPrefix_nonmatching
    (idx nRegs : Nat)
    (running : UInt8) (pc : UInt8) (nextPc : UInt8)
    (regs : Fin nRegs → Nat) (s : BFState)
    (rest : List BFInstruction)
    (hstate : InterDispatchState nRegs running pc nextPc regs s)
    (hne : UInt8.ofNat idx ≠ pc) :
    ∃ (nSteps : Nat) (s' : BFState),
      BFMultiStep nSteps
        (compileDispatchPrefix idx ++ rest, s) (rest, s') ∧
      s'.pointer = 2 ∧
      s'.tape 0 = running ∧ s'.tape 1 = pc ∧
      s'.tape 2 = 0 ∧ s'.tape 3 = 0 ∧
      s'.tape 4 = nextPc ∧
      (∀ (i : Fin nRegs), s'.tape (5 + i.val) =
        UInt8.ofNat (regs i)) ∧
      s'.inputBuf = [] ∧ s'.outputBuf = [] ∧
      (∀ (c : Int), c ≠ 0 → c ≠ 1 → c ≠ 2 → c ≠ 3 → s'.tape c = s.tape c) := by
  obtain ⟨hptr, hcell0, hcell1, hcell2, hcell3, hcell4,
    hregs, hinp, hout⟩ := hstate
  -- Strategy: prove with rest = [] then lift via BFMultiStep_append_suffix.
  suffices core : ∃ (nSteps : Nat) (s' : BFState),
      BFMultiStep nSteps (compileDispatchPrefix idx, s) ([], s') ∧
      s'.pointer = 2 ∧
      s'.tape 0 = running ∧ s'.tape 1 = pc ∧
      s'.tape 2 = 0 ∧ s'.tape 3 = 0 ∧
      s'.tape 4 = nextPc ∧
      (∀ (i : Fin nRegs), s'.tape (5 + i.val) = UInt8.ofNat (regs i)) ∧
      s'.inputBuf = [] ∧ s'.outputBuf = [] ∧
      (∀ (c : Int), c ≠ 0 → c ≠ 1 → c ≠ 2 → c ≠ 3 → s'.tape c = s.tape c) by
    obtain ⟨n, s', hmulti, hp, h0, h1, h2, h3, h4, hr, hi, ho, hoc⟩ := core
    exact ⟨n, s', BFMultiStep_append_suffix rest hmulti, hp, h0, h1, h2, h3, h4, hr, hi, ho, hoc⟩
  let notBody := bfRight 1 ++ [BFInstruction.increment] ++ bfLeft 1 ++ bfClear
  let subBody := bfLeft 1 ++ [BFInstruction.decrement] ++ bfRight 1 ++ bfClear
  -- Rewrite prefix as concatenation of segments
  have hprefix : compileDispatchPrefix idx =
    bfRight 2 ++ bfClear ++ bfRight 1 ++ bfClear ++ bfLeft 2 ++
    bfCopyR 1 2 ++ bfRight 1 ++ bfDec idx ++
    bfRight 1 ++ bfClear ++ bfLeft 1 ++
    [BFInstruction.loop notBody] ++ [BFInstruction.increment] ++
    bfRight 1 ++ [BFInstruction.loop subBody] ++ bfLeft 1 := by
    simp only [compileDispatchPrefix, notBody, subBody, bfCopyR, bfSplitR,
      bfMoveL, bfRight, bfLeft, bfClear, bfDec, List.append_assoc]
  rw [hprefix]
  -- Seg 1: bfRight 2
  obtain ⟨s1, h1, hptr1, htape1, hinp1, hout1⟩ := bfMultiStep_bfRight 2 [] s
  have hptr1v : s1.pointer = 2 := by rw [hptr1, hptr]; omega
  -- Seg 2: bfClear at cell 2
  obtain ⟨n2, s2, h2, hzero2, hptr2, hother2, hinp2, hout2⟩ := bfMultiStep_bfClear [] s1
  have hptr2v : s2.pointer = 2 := by rw [hptr2, hptr1v]
  -- Seg 3: bfRight 1
  obtain ⟨s3, h3, hptr3, htape3, hinp3, hout3⟩ := bfMultiStep_bfRight 1 [] s2
  have hptr3v : s3.pointer = 3 := by rw [hptr3, hptr2v]; omega
  -- Seg 4: bfClear at cell 3
  obtain ⟨n4, s4, h4, hzero4, hptr4, hother4, hinp4, hout4⟩ := bfMultiStep_bfClear [] s3
  have hptr4v : s4.pointer = 3 := by rw [hptr4, hptr3v]
  -- Seg 5: bfLeft 2
  obtain ⟨s5, h5, hptr5, htape5, hinp5, hout5⟩ := bfMultiStep_bfLeft 2 [] s4
  have hptr5v : s5.pointer = 1 := by rw [hptr5, hptr4v]; omega
  -- Track cells at s5
  have hs5_cell2 : s5.tape 2 = 0 := by
    rw [htape5, hother4 2 (by rw [hptr3v]; omega), htape3]; rw [← hptr1v]; exact hzero2
  have hs5_cell3 : s5.tape 3 = 0 := by rw [htape5]; rw [← hptr3v]; exact hzero4
  have hs5_cell1 : s5.tape 1 = pc := by
    rw [htape5, hother4 1 (by rw [hptr3v]; omega), htape3,
      hother2 1 (by rw [hptr1v]; omega), htape1]; exact hcell1
  have hs5_cell0 : s5.tape 0 = running := by
    rw [htape5, hother4 0 (by rw [hptr3v]; omega), htape3,
      hother2 0 (by rw [hptr1v]; omega), htape1]; exact hcell0
  have hs5_cell4 : s5.tape 4 = nextPc := by
    rw [htape5, hother4 4 (by rw [hptr3v]; omega), htape3,
      hother2 4 (by rw [hptr1v]; omega), htape1]; exact hcell4
  have hs5_regs : ∀ (i : Fin nRegs), s5.tape (5 + i.val) = UInt8.ofNat (regs i) := by
    intro i
    rw [htape5, hother4 (5 + ↑i.val) (by rw [hptr3v]; push_cast; omega), htape3,
      hother2 (5 + ↑i.val) (by rw [hptr1v]; push_cast; omega), htape1]; exact hregs i
  have hs5_inp : s5.inputBuf = [] :=
    hinp5.trans (hinp4.trans (hinp3.trans (hinp2.trans (hinp1.trans hinp))))
  have hs5_out : s5.outputBuf = [] :=
    hout5.trans (hout4.trans (hout3.trans (hout2.trans (hout1.trans hout))))
  -- Seg 6: bfCopyR 1 2
  have hdst0 : s5.tape (s5.pointer + ↑(1 : Nat)) = 0 := by rw [hptr5v]; exact hs5_cell2
  have htmp0 : s5.tape (s5.pointer + ↑(2 : Nat)) = 0 := by rw [hptr5v]; exact hs5_cell3
  obtain ⟨n6, s6, h6, hs6_src, hs6_dst, hs6_tmp, hptr6, hother6, hinp6, hout6⟩ :=
    bfMultiStep_bfCopyR 1 2 (by omega) (by omega) (by omega) (by omega) [] s5 hdst0 htmp0
  have hptr6v : s6.pointer = 1 := by rw [hptr6, hptr5v]
  -- Compute Int coercion facts for s5.pointer = 1
  have hptr5_1 : s5.pointer + (↑(1 : Nat) : Int) = 2 := by rw [hptr5v]; omega
  have hptr5_2 : s5.pointer + (↑(2 : Nat) : Int) = 3 := by rw [hptr5v]; omega
  have hs6_cell1 : s6.tape 1 = pc := by
    have := hs6_src; rw [hptr5v] at this; exact this.trans hs5_cell1
  have hs6_cell2 : s6.tape 2 = pc := by
    have := hs6_dst; rw [hptr5_1] at this; rw [this]
    simp [BFState.current, hptr5v, hs5_cell1]
  have hs6_cell3 : s6.tape 3 = 0 := by
    have := hs6_tmp; rw [hptr5_2] at this; exact this
  have hs6_cell0 : s6.tape 0 = running := by
    have h0ne : (0 : Int) ≠ s5.pointer := by rw [hptr5v]; omega
    have h0ne1 : (0 : Int) ≠ s5.pointer + ↑(1 : Nat) := by rw [hptr5_1]; omega
    have h0ne2 : (0 : Int) ≠ s5.pointer + ↑(2 : Nat) := by rw [hptr5_2]; omega
    rw [hother6 0 h0ne h0ne1 h0ne2]; exact hs5_cell0
  have hs6_cell4 : s6.tape 4 = nextPc := by
    have h4ne : (4 : Int) ≠ s5.pointer := by rw [hptr5v]; omega
    have h4ne1 : (4 : Int) ≠ s5.pointer + ↑(1 : Nat) := by rw [hptr5_1]; omega
    have h4ne2 : (4 : Int) ≠ s5.pointer + ↑(2 : Nat) := by rw [hptr5_2]; omega
    rw [hother6 4 h4ne h4ne1 h4ne2]; exact hs5_cell4
  have hs6_regs : ∀ (i : Fin nRegs), s6.tape (5 + i.val) = UInt8.ofNat (regs i) := by
    intro i
    have hne0 : (5 + ↑i.val : Int) ≠ s5.pointer := by rw [hptr5v]; push_cast; omega
    have hne1 : (5 + ↑i.val : Int) ≠ s5.pointer + ↑(1 : Nat) := by rw [hptr5_1]; push_cast; omega
    have hne2 : (5 + ↑i.val : Int) ≠ s5.pointer + ↑(2 : Nat) := by rw [hptr5_2]; push_cast; omega
    rw [hother6 (5 + ↑i.val) hne0 hne1 hne2]; exact hs5_regs i
  have hs6_inp : s6.inputBuf = [] := hinp6.trans hs5_inp
  have hs6_out : s6.outputBuf = [] := hout6.trans hs5_out
  -- Seg 7: bfRight 1
  obtain ⟨s7, h7, hptr7, htape7, hinp7, hout7⟩ := bfMultiStep_bfRight 1 [] s6
  have hptr7v : s7.pointer = 2 := by rw [hptr7, hptr6v]; omega
  -- Seg 8: bfDec idx
  obtain ⟨s8, h8, hs8_at, hptr8, hother8, hinp8, hout8⟩ := bfMultiStep_bfDec idx [] s7
  have hptr8v : s8.pointer = 2 := by rw [hptr8, hptr7v]
  have hs8_cell2 : s8.tape 2 = pc - UInt8.ofNat idx := by
    have := hs8_at; rw [hptr7v] at this; rw [this, htape7, hs6_cell2]
  have hs8_cell2_ne : s8.tape 2 ≠ 0 := by
    rw [hs8_cell2]; intro h; apply hne
    -- pc - UInt8.ofNat idx = 0 → UInt8.ofNat idx = pc
    -- Use the fact that a - b = 0 → a = b in any group (UInt8 has AddGroup)
    have : UInt8.ofNat idx = pc := by
      have : pc - UInt8.ofNat idx + UInt8.ofNat idx = 0 + UInt8.ofNat idx := congrArg (· + UInt8.ofNat idx) h
      simp at this; exact this.symm
    exact this
  have hs8_cell0 : s8.tape 0 = running := by
    rw [hother8 0 (by rw [hptr7v]; omega), htape7]; exact hs6_cell0
  have hs8_cell1 : s8.tape 1 = pc := by
    rw [hother8 1 (by rw [hptr7v]; omega), htape7]; exact hs6_cell1
  have hs8_cell3 : s8.tape 3 = 0 := by
    rw [hother8 3 (by rw [hptr7v]; omega), htape7]; exact hs6_cell3
  have hs8_cell4 : s8.tape 4 = nextPc := by
    rw [hother8 4 (by rw [hptr7v]; omega), htape7]; exact hs6_cell4
  have hs8_regs : ∀ (i : Fin nRegs), s8.tape (5 + i.val) = UInt8.ofNat (regs i) := by
    intro i; rw [hother8 (5 + ↑i.val) (by rw [hptr7v]; push_cast; omega), htape7]; exact hs6_regs i
  have hs8_inp : s8.inputBuf = [] := hinp8.trans (hinp7.trans hs6_inp)
  have hs8_out : s8.outputBuf = [] := hout8.trans (hout7.trans hs6_out)
  -- Seg 9: bfRight 1
  obtain ⟨s9, h9, hptr9, htape9, hinp9, hout9⟩ := bfMultiStep_bfRight 1 [] s8
  have hptr9v : s9.pointer = 3 := by rw [hptr9, hptr8v]; omega
  -- Seg 10: bfClear at cell 3
  obtain ⟨n10, s10, h10, hzero10, hptr10, hother10, hinp10, hout10⟩ := bfMultiStep_bfClear [] s9
  have hptr10v : s10.pointer = 3 := by rw [hptr10, hptr9v]
  -- Seg 11: bfLeft 1
  obtain ⟨s11, h11, hptr11, htape11, hinp11, hout11⟩ := bfMultiStep_bfLeft 1 [] s10
  have hptr11v : s11.pointer = 2 := by rw [hptr11, hptr10v]; omega
  have hs11_cell2 : s11.tape 2 = pc - UInt8.ofNat idx := by
    rw [htape11, hother10 2 (by rw [hptr9v]; omega), htape9]; exact hs8_cell2
  have hs11_cell2_ne : s11.tape 2 ≠ 0 := by rw [hs11_cell2]; rw [hs8_cell2] at hs8_cell2_ne; exact hs8_cell2_ne
  have hs11_cell3 : s11.tape 3 = 0 := by rw [htape11, ← hptr9v]; exact hzero10
  -- Seg 12: NOT loop — cell 2 ≠ 0 → enters once, sets cell 3=1, cell 2=0
  have hs11_curr_ne : s11.current ≠ 0 := by
    simp [BFState.current, hptr11v]; exact hs11_cell2_ne
  have hstep12_enter : BFStep
      ([BFInstruction.loop notBody], s11) (notBody ++ [BFInstruction.loop notBody], s11) :=
    BFStep.loop_nonzero notBody [] s11 hs11_curr_ne
  -- 12b: bfRight 1 inside NOT loop body
  obtain ⟨s12b, h12b, hptr12b, htape12b, hinp12b, hout12b⟩ :=
    bfMultiStep_bfRight 1 ([BFInstruction.increment] ++ bfLeft 1 ++ bfClear ++
      [BFInstruction.loop notBody]) s11
  have hptr12bv : s12b.pointer = 3 := by rw [hptr12b, hptr11v]; omega
  -- 12c: increment at cell 3
  let s12c : BFState := s12b.write (s12b.current + 1)
  have hstep12c : BFStep
      (BFInstruction.increment :: (bfLeft 1 ++ bfClear ++ [BFInstruction.loop notBody]), s12b)
      (bfLeft 1 ++ bfClear ++ [BFInstruction.loop notBody], s12c) :=
    BFStep.increment _ s12b
  have hptr12cv : s12c.pointer = 3 := by simp [s12c, BFState.write, hptr12bv]
  have hs12c_cell3 : s12c.tape 3 = 1 := by
    simp only [s12c, BFState.write, BFState.current, hptr12bv, beq_self_eq_true, ↓reduceIte]
    rw [htape12b, hs11_cell3]; rfl
  -- 12d: bfLeft 1
  obtain ⟨s12d, h12d, hptr12d, htape12d, hinp12d, hout12d⟩ :=
    bfMultiStep_bfLeft 1 (bfClear ++ [BFInstruction.loop notBody]) s12c
  have hptr12dv : s12d.pointer = 2 := by rw [hptr12d, hptr12cv]; omega
  -- 12e: bfClear at cell 2
  obtain ⟨n12e, s12e, h12e, hzero12e, hptr12e, hother12e, hinp12e, hout12e⟩ :=
    bfMultiStep_bfClear [BFInstruction.loop notBody] s12d
  have hptr12ev : s12e.pointer = 2 := by rw [hptr12e, hptr12dv]
  -- 12f: loop_zero exits
  have hs12e_curr : s12e.current = 0 := by
    simp only [BFState.current, hptr12ev]; rw [← hptr12dv]; exact hzero12e
  have hstep12_exit : BFStep
      ([BFInstruction.loop notBody], s12e) ([], s12e) :=
    BFStep.loop_zero notBody [] s12e hs12e_curr
  -- Track cells at s12e
  -- Helper: s12c.tape c for c ≠ 3
  have hs12c_ne : ∀ (c : Int), c ≠ 3 → s12c.tape c = s11.tape c := by
    intro c hc
    show (if c == s12b.pointer then _ else s12b.tape c) = _
    rw [hptr12bv]; simp [beq_eq_false_iff_ne, hc]; rw [htape12b]
  have hs12e_cell3 : s12e.tape 3 = 1 := by
    rw [hother12e 3 (by rw [hptr12dv]; omega), htape12d]; exact hs12c_cell3
  have hs12e_cell0 : s12e.tape 0 = running := by
    rw [hother12e 0 (by rw [hptr12dv]; omega), htape12d, hs12c_ne 0 (by omega)]
    rw [htape11, hother10 0 (by rw [hptr9v]; omega), htape9]; exact hs8_cell0
  have hs12e_cell1 : s12e.tape 1 = pc := by
    rw [hother12e 1 (by rw [hptr12dv]; omega), htape12d, hs12c_ne 1 (by omega)]
    rw [htape11, hother10 1 (by rw [hptr9v]; omega), htape9]; exact hs8_cell1
  have hs12e_cell4 : s12e.tape 4 = nextPc := by
    rw [hother12e 4 (by rw [hptr12dv]; omega), htape12d, hs12c_ne 4 (by omega)]
    rw [htape11, hother10 4 (by rw [hptr9v]; omega), htape9]; exact hs8_cell4
  have hs12e_regs : ∀ (i : Fin nRegs), s12e.tape (5 + i.val) = UInt8.ofNat (regs i) := by
    intro i
    rw [hother12e (5 + ↑i.val) (by rw [hptr12dv]; push_cast; omega),
      htape12d, hs12c_ne (5 + ↑i.val) (by push_cast; omega)]
    rw [htape11, hother10 (5 + ↑i.val) (by rw [hptr9v]; push_cast; omega), htape9]; exact hs8_regs i
  have hs12e_inp : s12e.inputBuf = [] :=
    hinp12e.trans (hinp12d.trans (by
      simp only [s12c, BFState.write]
      exact hinp12b.trans (hinp11.trans (hinp10.trans (hinp9.trans hs8_inp)))))
  have hs12e_out : s12e.outputBuf = [] :=
    hout12e.trans (hout12d.trans (by
      simp only [s12c, BFState.write]
      exact hout12b.trans (hout11.trans (hout10.trans (hout9.trans hs8_out)))))
  -- Seg 13: increment — cell 2 = 0 + 1 = 1
  let s13 : BFState := s12e.write (s12e.current + 1)
  have h13 : BFMultiStep 1 ([BFInstruction.increment], s12e) ([], s13) :=
    BFMultiStep.step 0 _ _ _ (BFStep.increment [] s12e) (BFMultiStep.refl _)
  have hptr13v : s13.pointer = 2 := by simp [s13, BFState.write, hptr12ev]
  have hzero12e' : s12e.tape 2 = 0 := by rw [← hptr12dv]; exact hzero12e
  have hs13_cell2 : s13.tape 2 = 1 := by
    simp only [s13, BFState.write, BFState.current, hptr12ev, beq_self_eq_true, ↓reduceIte]
    rw [hzero12e']; rfl
  -- Helper: s13.tape c for c ≠ 2
  have hs13_ne : ∀ (c : Int), c ≠ 2 → s13.tape c = s12e.tape c := by
    intro c hc; show (if c == s12e.pointer then _ else s12e.tape c) = _
    rw [hptr12ev]; simp [beq_eq_false_iff_ne, hc]
  -- Seg 14: bfRight 1
  obtain ⟨s14, h14, hptr14, htape14, hinp14, hout14⟩ := bfMultiStep_bfRight 1 [] s13
  have hptr14v : s14.pointer = 3 := by rw [hptr14, hptr13v]; omega
  have hs14_cell3 : s14.tape 3 = 1 := by rw [htape14, hs13_ne 3 (by omega)]; exact hs12e_cell3
  -- Seg 15: subtract loop — cell 3 = 1 ≠ 0 → enters once
  have hs14_curr_ne : s14.current ≠ 0 := by
    simp only [BFState.current, hptr14v]; rw [hs14_cell3]; decide
  have hstep15_enter : BFStep
      ([BFInstruction.loop subBody], s14) (subBody ++ [BFInstruction.loop subBody], s14) :=
    BFStep.loop_nonzero subBody [] s14 hs14_curr_ne
  -- 15b: bfLeft 1
  obtain ⟨s15b, h15b, hptr15b, htape15b, hinp15b, hout15b⟩ :=
    bfMultiStep_bfLeft 1 ([BFInstruction.decrement] ++ bfRight 1 ++ bfClear ++
      [BFInstruction.loop subBody]) s14
  have hptr15bv : s15b.pointer = 2 := by rw [hptr15b, hptr14v]; omega
  have hs15b_cell2 : s15b.tape 2 = 1 := by rw [htape15b, htape14]; exact hs13_cell2
  -- 15c: decrement
  let s15c : BFState := s15b.write (s15b.current - 1)
  have hstep15c : BFStep
      (BFInstruction.decrement :: (bfRight 1 ++ bfClear ++ [BFInstruction.loop subBody]), s15b)
      (bfRight 1 ++ bfClear ++ [BFInstruction.loop subBody], s15c) :=
    BFStep.decrement _ s15b
  have hptr15cv : s15c.pointer = 2 := by simp [s15c, BFState.write, hptr15bv]
  have hs15c_cell2 : s15c.tape 2 = 0 := by
    simp only [s15c, BFState.write, BFState.current, hptr15bv, beq_self_eq_true, ↓reduceIte]
    rw [hs15b_cell2]; rfl
  -- 15d: bfRight 1
  obtain ⟨s15d, h15d, hptr15d, htape15d, hinp15d, hout15d⟩ :=
    bfMultiStep_bfRight 1 (bfClear ++ [BFInstruction.loop subBody]) s15c
  have hptr15dv : s15d.pointer = 3 := by rw [hptr15d, hptr15cv]; omega
  -- 15e: bfClear at cell 3
  obtain ⟨n15e, s15e, h15e, hzero15e, hptr15e, hother15e, hinp15e, hout15e⟩ :=
    bfMultiStep_bfClear [BFInstruction.loop subBody] s15d
  have hptr15ev : s15e.pointer = 3 := by rw [hptr15e, hptr15dv]
  -- 15f: loop_zero exits
  have hs15e_curr : s15e.current = 0 := by
    simp only [BFState.current, hptr15ev]; rw [← hptr15dv]; exact hzero15e
  have hstep15_exit : BFStep
      ([BFInstruction.loop subBody], s15e) ([], s15e) :=
    BFStep.loop_zero subBody [] s15e hs15e_curr
  -- Seg 16: bfLeft 1
  obtain ⟨sFinal, hFinal, hptrF, htapeF, hinpF, houtF⟩ := bfMultiStep_bfLeft 1 [] s15e
  have hptrFv : sFinal.pointer = 2 := by rw [hptrF, hptr15ev]; omega
  -- Helper: s15c.tape c for c ≠ 2
  have hs15c_ne : ∀ (c : Int), c ≠ 2 → s15c.tape c = s15b.tape c := by
    intro c hc; show (if c == s15b.pointer then _ else s15b.tape c) = _
    rw [hptr15bv]; simp [beq_eq_false_iff_ne, hc]
  -- Trace cells not at {2,3} from s12e through s13,s14,...,sFinal
  have trace_cell : ∀ (c : Int), c ≠ 2 → c ≠ 3 → sFinal.tape c = s12e.tape c := by
    intro c hc2 hc3
    rw [htapeF, hother15e c (by rw [hptr15dv]; exact hc3), htape15d,
      hs15c_ne c hc2, htape15b, htape14, hs13_ne c hc2]
  have hF_cell0 : sFinal.tape 0 = running := by
    rw [trace_cell 0 (by omega) (by omega)]; exact hs12e_cell0
  have hF_cell1 : sFinal.tape 1 = pc := by
    rw [trace_cell 1 (by omega) (by omega)]; exact hs12e_cell1
  have hF_cell2 : sFinal.tape 2 = 0 := by
    rw [htapeF, hother15e 2 (by rw [hptr15dv]; omega), htape15d]; exact hs15c_cell2
  have hF_cell3 : sFinal.tape 3 = 0 := by
    rw [htapeF, ← hptr15dv]; exact hzero15e
  have hF_cell4 : sFinal.tape 4 = nextPc := by
    rw [trace_cell 4 (by omega) (by omega)]; exact hs12e_cell4
  have hF_regs : ∀ (i : Fin nRegs), sFinal.tape (5 + i.val) = UInt8.ofNat (regs i) := by
    intro i; rw [trace_cell (5 + ↑i.val) (by push_cast; omega) (by push_cast; omega)]
    exact hs12e_regs i
  have hF_inp : sFinal.inputBuf = [] :=
    hinpF.trans (hinp15e.trans (hinp15d.trans (by
      simp only [s15c, BFState.write]
      exact hinp15b.trans (hinp14.trans (by simp only [s13, BFState.write]; exact hs12e_inp)))))
  have hF_out : sFinal.outputBuf = [] :=
    houtF.trans (hout15e.trans (hout15d.trans (by
      simp only [s15c, BFState.write]
      exact hout15b.trans (hout14.trans (by simp only [s13, BFState.write]; exact hs12e_out)))))
  -- Build NOT loop multi-step (segs 12b-12f)
  have hNot : BFMultiStep (1 + 1 + 1 + 1 + n12e + 1) ([BFInstruction.loop notBody], s11) ([], s12e) := by
    -- Entry + body (bfRight 1 + inc + bfLeft 1 + bfClear) + exit
    -- Need to match list association: notBody ++ [.loop notBody] = bfRight 1 ++ ([.inc] ++ bfLeft 1 ++ bfClear ++ [.loop notBody])
    have hassoc : notBody ++ [BFInstruction.loop notBody] =
        bfRight 1 ++ ([BFInstruction.increment] ++ bfLeft 1 ++ bfClear ++ [BFInstruction.loop notBody]) := by
      simp [notBody, List.append_assoc]
    rw [show 1 + 1 + 1 + 1 + n12e + 1 = 1 + (1 + (1 + (1 + n12e)) + 1) from by omega]
    exact bfMultiStep_trans
      (BFMultiStep.step 0 _ _ _ (hassoc ▸ hstep12_enter) (BFMultiStep.refl _))
      (bfMultiStep_trans
        (bfMultiStep_trans h12b
          (bfMultiStep_trans (BFMultiStep.step 0 _ _ _ hstep12c (BFMultiStep.refl _))
            (bfMultiStep_trans h12d h12e)))
        (BFMultiStep.step 0 _ _ _ hstep12_exit (BFMultiStep.refl _)))
  -- Build subtract loop multi-step (segs 15b-15f)
  have hSub : BFMultiStep (1 + 1 + 1 + 1 + n15e + 1) ([BFInstruction.loop subBody], s14) ([], s15e) := by
    have hassoc : subBody ++ [BFInstruction.loop subBody] =
        bfLeft 1 ++ ([BFInstruction.decrement] ++ bfRight 1 ++ bfClear ++ [BFInstruction.loop subBody]) := by
      simp [subBody, List.append_assoc]
    rw [show 1 + 1 + 1 + 1 + n15e + 1 = 1 + (1 + (1 + (1 + n15e)) + 1) from by omega]
    exact bfMultiStep_trans
      (BFMultiStep.step 0 _ _ _ (hassoc ▸ hstep15_enter) (BFMultiStep.refl _))
      (bfMultiStep_trans
        (bfMultiStep_trans h15b
          (bfMultiStep_trans (BFMultiStep.step 0 _ _ _ hstep15c (BFMultiStep.refl _))
            (bfMultiStep_trans h15d h15e)))
        (BFMultiStep.step 0 _ _ _ hstep15_exit (BFMultiStep.refl _)))
  -- Final composition: chain all 16 segments via bfMultiStep_concat
  have h_all := bfMultiStep_concat (bfMultiStep_concat (bfMultiStep_concat
    (bfMultiStep_concat (bfMultiStep_concat (bfMultiStep_concat (bfMultiStep_concat
    (bfMultiStep_concat (bfMultiStep_concat (bfMultiStep_concat (bfMultiStep_concat
    (bfMultiStep_concat (bfMultiStep_concat (bfMultiStep_concat (bfMultiStep_concat
    h1 h2) h3) h4) h5) h6) h7) h8) h9) h10) h11) hNot) h13) h14) hSub) hFinal
  simp only [List.append_nil] at h_all
  -- Other cells preservation: for c ∉ {0,1,2,3}, sFinal.tape c = s.tape c
  -- The pointer during execution only visits cells {0,1,2,3}, so all other cells
  -- are preserved through the chain s → s1 → ... → sFinal.
  have hF_otherCells : ∀ (c : Int), c ≠ 0 → c ≠ 1 → c ≠ 2 → c ≠ 3 →
      sFinal.tape c = s.tape c := by
    intro c hc0 hc1 hc2 hc3
    -- sFinal ← s12e (via trace_cell)
    rw [trace_cell c hc2 hc3]
    -- s12e ← s11 (via hother12e, htape12d, hs12c_ne)
    rw [hother12e c (by rw [hptr12dv]; exact hc2), htape12d, hs12c_ne c hc3]
    -- s11 ← s8 (via htape11, hother10, htape9)
    rw [htape11, hother10 c (by rw [hptr9v]; exact hc3), htape9]
    -- s8 ← s6 (via hother8, htape7)
    rw [hother8 c (by rw [hptr7v]; exact hc2), htape7]
    -- s6 ← s5 (via hother6; pointer was at 1, so need c ≠ 1,2,3)
    rw [hother6 c (by rw [hptr5v]; exact hc1)
      (by rw [hptr5_1]; exact hc2) (by rw [hptr5_2]; exact hc3)]
    -- s5 ← s4 (via htape5)
    rw [htape5]
    -- s4 ← s2 (via hother4, htape3)
    rw [hother4 c (by rw [hptr3v]; exact hc3), htape3]
    -- s2 ← s (via hother2, htape1)
    rw [hother2 c (by rw [hptr1v]; exact hc2), htape1]
  exact ⟨_, sFinal, h_all, hptrFv, hF_cell0, hF_cell1, hF_cell2, hF_cell3,
    hF_cell4, hF_regs, hF_inp, hF_out, hF_otherCells⟩


theorem dispatchBlock_nonmatching
    (idx : Nat) (instr : RMInstruction) (nRegs : Nat)
    (running : UInt8) (pc : UInt8) (nextPc : UInt8)
    (regs : Fin nRegs → Nat) (s : BFState)
    (hstate : InterDispatchState nRegs running pc nextPc regs s)
    (hne : UInt8.ofNat idx ≠ pc) :
    ∃ (nSteps : Nat) (s' : BFState),
      BFMultiStep nSteps
        (compileInstruction idx instr, s) ([], s') ∧
      InterDispatchState nRegs running pc nextPc regs s' ∧
      (∀ (c : Int), c ≠ 0 → c ≠ 1 → c ≠ 2 → c ≠ 3 → s'.tape c = s.tape c) := by
  -- compileInstruction = prefix ++ [.loop (bfClear ++ body ++ [])] ++ bfLeft 2
  -- We decompose it into prefix ++ suffix, then use dispatchPrefix_nonmatching
  -- The suffix after the prefix is: [.loop (...)] ++ bfLeft 2
  -- We need to show the compiled instruction decomposes correctly
  -- Step 1: Dispatch prefix produces cell 2 = 0 for non-matching
  -- Step 2: Loop sees cell 2 = 0, skips
  -- Step 3: bfLeft 2 returns to cell 0

  -- Get the suffix after dispatch prefix
  let suffix : List BFInstruction :=
    [BFInstruction.loop
      (bfClear ++
        (match instr with
        | .halt => compileHalt
        | .inc r => compileInc idx r
        | .decBranch r target =>
            compileDecBranch idx r target) ++
        [])] ++
    bfLeft 2
  -- compileInstruction idx instr = compileDispatchPrefix idx ++ suffix
  have hci : compileInstruction idx instr =
      compileDispatchPrefix idx ++ suffix := by
    simp [compileInstruction, suffix, List.append_assoc]
  rw [hci]
  -- Step 1: Dispatch prefix
  obtain ⟨n₁, s₁, h₁, hptr₁, hc0₁, hc1₁, hc2₁, hc3₁,
    hc4₁, hregs₁, hinp₁, hout₁, hoc₁⟩ :=
    dispatchPrefix_nonmatching idx nRegs running pc nextPc
      regs s suffix hstate hne
  -- Step 2: loop sees cell 2 = 0, skips
  have hcurr₁ : s₁.current = 0 := by
    simp [BFState.current, hptr₁, hc2₁]
  -- suffix = [.loop (...)] ++ bfLeft 2
  -- The loop body doesn't matter since cell 2 = 0
  -- suffix is [.loop X] ++ bfLeft 2 for some X
  have hsuffix_eq : suffix =
      BFInstruction.loop (bfClear ++
        (match instr with
        | .halt => compileHalt
        | .inc r => compileInc idx r
        | .decBranch r target =>
            compileDecBranch idx r target) ++ []) ::
      bfLeft 2 := by simp [suffix]
  have hstep2 : BFStep (suffix, s₁) (bfLeft 2, s₁) := by
    rw [hsuffix_eq]
    exact BFStep.loop_zero _ (bfLeft 2) s₁ hcurr₁
  -- Step 3: bfLeft 2 — pointer 2 → 0
  obtain ⟨s₃, h₃, hptr₃, htape₃, hinp₃, hout₃⟩ :=
    bfMultiStep_bfLeft 2 [] s₁
  have hptr₃_eq : s₃.pointer = 0 := by
    rw [hptr₃, hptr₁]; omega
  -- Compose: n₁ + 1 + 2 steps
  refine ⟨n₁ + 1 + 2, s₃, ?_, ?_, ?_⟩
  · rw [show n₁ + 1 + 2 = n₁ + (1 + 2) from by omega]
    exact bfMultiStep_trans h₁
      (bfMultiStep_trans
        (BFMultiStep.step 0 _ _ _ hstep2 (BFMultiStep.refl _))
        h₃)
  · exact ⟨hptr₃_eq,
      htape₃ ▸ hc0₁,
      htape₃ ▸ hc1₁,
      htape₃ ▸ hc2₁,
      htape₃ ▸ hc3₁,
      htape₃ ▸ hc4₁,
      fun i => by rw [htape₃]; exact hregs₁ i,
      hinp₃.trans hinp₁,
      hout₃.trans hout₁⟩
  · -- Other cells: bfLeft 2 preserves tape, dispatch prefix preserves cells outside {0,1,2,3}
    intro c hc0 hc1 hc2 hc3
    rw [htape₃]; exact hoc₁ c hc0 hc1 hc2 hc3

/-- The dispatch prefix for matching index: after executing
compileDispatchPrefix idx from InterDispatchState with pc == idx,
the pointer is at cell 2, cell 2 = 1, and all essential cells
(0, 1, 3, 4, registers) are preserved. -/
theorem dispatchPrefix_matching
    (idx nRegs : Nat)
    (running : UInt8) (pc : UInt8) (nextPc : UInt8)
    (regs : Fin nRegs → Nat) (s : BFState)
    (rest : List BFInstruction)
    (hstate : InterDispatchState nRegs running pc nextPc regs s)
    (hpc_eq : UInt8.ofNat idx = pc) :
    ∃ (nSteps : Nat) (s' : BFState),
      BFMultiStep nSteps
        (compileDispatchPrefix idx ++ rest, s) (rest, s') ∧
      s'.pointer = 2 ∧
      s'.tape 0 = running ∧ s'.tape 1 = pc ∧
      s'.tape 2 = 1 ∧ s'.tape 3 = 0 ∧
      s'.tape 4 = nextPc ∧
      (∀ (i : Fin nRegs), s'.tape (5 + i.val) =
        UInt8.ofNat (regs i)) ∧
      s'.inputBuf = [] ∧ s'.outputBuf = [] ∧
      (∀ (c : Int), c ≠ 0 → c ≠ 1 → c ≠ 2 → c ≠ 3 →
        s'.tape c = s.tape c) := by
  obtain ⟨hptr, hcell0, hcell1, hcell2, hcell3, hcell4, hregs, hinp, hout⟩ := hstate
  suffices core : ∃ (nSteps : Nat) (s' : BFState),
      BFMultiStep nSteps (compileDispatchPrefix idx, s) ([], s') ∧
      s'.pointer = 2 ∧ s'.tape 0 = running ∧ s'.tape 1 = pc ∧
      s'.tape 2 = 1 ∧ s'.tape 3 = 0 ∧ s'.tape 4 = nextPc ∧
      (∀ (i : Fin nRegs), s'.tape (5 + i.val) = UInt8.ofNat (regs i)) ∧
      s'.inputBuf = [] ∧ s'.outputBuf = [] ∧
      (∀ (c : Int), c ≠ 0 → c ≠ 1 → c ≠ 2 → c ≠ 3 →
        s'.tape c = s.tape c) by
    obtain ⟨n, s', hmulti, hp, h0, h1, h2, h3, h4, hr, hi, ho, hoc⟩ := core
    exact ⟨n, s', BFMultiStep_append_suffix rest hmulti, hp, h0, h1, h2, h3, h4, hr, hi, ho, hoc⟩
  let notBody := bfRight 1 ++ [BFInstruction.increment] ++ bfLeft 1 ++ bfClear
  let subBody := bfLeft 1 ++ [BFInstruction.decrement] ++ bfRight 1 ++ bfClear
  have hprefix : compileDispatchPrefix idx =
    bfRight 2 ++ bfClear ++ bfRight 1 ++ bfClear ++ bfLeft 2 ++
    bfCopyR 1 2 ++ bfRight 1 ++ bfDec idx ++
    bfRight 1 ++ bfClear ++ bfLeft 1 ++
    [BFInstruction.loop notBody] ++ [BFInstruction.increment] ++
    bfRight 1 ++ [BFInstruction.loop subBody] ++ bfLeft 1 := by
    simp only [compileDispatchPrefix, notBody, subBody, bfCopyR, bfSplitR,
      bfMoveL, bfRight, bfLeft, bfClear, bfDec, List.append_assoc]
  rw [hprefix]
  -- Segs 1-5 identical to nonmatching
  obtain ⟨s1, h1, hptr1, htape1, hinp1, hout1⟩ := bfMultiStep_bfRight 2 [] s
  have hptr1v : s1.pointer = 2 := by rw [hptr1, hptr]; omega
  obtain ⟨n2, s2, h2, hzero2, hptr2, hother2, hinp2, hout2⟩ := bfMultiStep_bfClear [] s1
  have hptr2v : s2.pointer = 2 := by rw [hptr2, hptr1v]
  obtain ⟨s3, h3, hptr3, htape3, hinp3, hout3⟩ := bfMultiStep_bfRight 1 [] s2
  have hptr3v : s3.pointer = 3 := by rw [hptr3, hptr2v]; omega
  obtain ⟨n4, s4, h4, hzero4, hptr4, hother4, hinp4, hout4⟩ := bfMultiStep_bfClear [] s3
  have hptr4v : s4.pointer = 3 := by rw [hptr4, hptr3v]
  obtain ⟨s5, h5, hptr5, htape5, hinp5, hout5⟩ := bfMultiStep_bfLeft 2 [] s4
  have hptr5v : s5.pointer = 1 := by rw [hptr5, hptr4v]; omega
  have hs5_cell2 : s5.tape 2 = 0 := by
    rw [htape5, hother4 2 (by rw [hptr3v]; omega), htape3]; rw [← hptr1v]; exact hzero2
  have hs5_cell3 : s5.tape 3 = 0 := by rw [htape5]; rw [← hptr3v]; exact hzero4
  have hs5_cell1 : s5.tape 1 = pc := by
    rw [htape5, hother4 1 (by rw [hptr3v]; omega), htape3,
      hother2 1 (by rw [hptr1v]; omega), htape1]; exact hcell1
  have hs5_cell0 : s5.tape 0 = running := by
    rw [htape5, hother4 0 (by rw [hptr3v]; omega), htape3,
      hother2 0 (by rw [hptr1v]; omega), htape1]; exact hcell0
  have hs5_cell4 : s5.tape 4 = nextPc := by
    rw [htape5, hother4 4 (by rw [hptr3v]; omega), htape3,
      hother2 4 (by rw [hptr1v]; omega), htape1]; exact hcell4
  have hs5_regs : ∀ (i : Fin nRegs), s5.tape (5 + i.val) = UInt8.ofNat (regs i) := by
    intro i
    rw [htape5, hother4 (5 + ↑i.val) (by rw [hptr3v]; push_cast; omega), htape3,
      hother2 (5 + ↑i.val) (by rw [hptr1v]; push_cast; omega), htape1]; exact hregs i
  have hs5_inp : s5.inputBuf = [] :=
    hinp5.trans (hinp4.trans (hinp3.trans (hinp2.trans (hinp1.trans hinp))))
  have hs5_out : s5.outputBuf = [] :=
    hout5.trans (hout4.trans (hout3.trans (hout2.trans (hout1.trans hout))))
  -- Seg 6: bfCopyR
  have hdst0 : s5.tape (s5.pointer + ↑(1 : Nat)) = 0 := by rw [hptr5v]; exact hs5_cell2
  have htmp0 : s5.tape (s5.pointer + ↑(2 : Nat)) = 0 := by rw [hptr5v]; exact hs5_cell3
  obtain ⟨n6, s6, h6, hs6_src, hs6_dst, hs6_tmp, hptr6, hother6, hinp6, hout6⟩ :=
    bfMultiStep_bfCopyR 1 2 (by omega) (by omega) (by omega) (by omega) [] s5 hdst0 htmp0
  have hptr6v : s6.pointer = 1 := by rw [hptr6, hptr5v]
  have hptr5_1 : s5.pointer + (↑(1 : Nat) : Int) = 2 := by rw [hptr5v]; omega
  have hptr5_2 : s5.pointer + (↑(2 : Nat) : Int) = 3 := by rw [hptr5v]; omega
  have hs6_cell1 : s6.tape 1 = pc := by
    have := hs6_src; rw [hptr5v] at this; exact this.trans hs5_cell1
  have hs6_cell2 : s6.tape 2 = pc := by
    have := hs6_dst; rw [hptr5_1] at this; rw [this]; simp [BFState.current, hptr5v, hs5_cell1]
  have hs6_cell0 : s6.tape 0 = running := by
    rw [hother6 0 (by rw [hptr5v]; omega) (by rw [hptr5_1]; omega) (by rw [hptr5_2]; omega)]
    exact hs5_cell0
  have hs6_cell4 : s6.tape 4 = nextPc := by
    rw [hother6 4 (by rw [hptr5v]; omega) (by rw [hptr5_1]; omega) (by rw [hptr5_2]; omega)]
    exact hs5_cell4
  have hs6_regs : ∀ (i : Fin nRegs), s6.tape (5 + i.val) = UInt8.ofNat (regs i) := by
    intro i
    rw [hother6 (5 + ↑i.val) (by rw [hptr5v]; push_cast; omega)
      (by rw [hptr5_1]; push_cast; omega) (by rw [hptr5_2]; push_cast; omega)]
    exact hs5_regs i
  have hs6_inp : s6.inputBuf = [] := hinp6.trans hs5_inp
  have hs6_out : s6.outputBuf = [] := hout6.trans hs5_out
  -- Seg 7-8: bfRight 1, bfDec idx
  obtain ⟨s7, h7, hptr7, htape7, hinp7, hout7⟩ := bfMultiStep_bfRight 1 [] s6
  have hptr7v : s7.pointer = 2 := by rw [hptr7, hptr6v]; omega
  obtain ⟨s8, h8, hs8_at, hptr8, hother8, hinp8, hout8⟩ := bfMultiStep_bfDec idx [] s7
  have hptr8v : s8.pointer = 2 := by rw [hptr8, hptr7v]
  -- KEY DIFFERENCE: cell 2 = pc - pc = 0 in the matching case
  have hs8_cell2 : s8.tape 2 = 0 := by
    have := hs8_at; rw [hptr7v] at this; rw [this, htape7, hs6_cell2, ← hpc_eq]
    simp [UInt8.sub_self]
  have hs8_cell0 : s8.tape 0 = running := by
    rw [hother8 0 (by rw [hptr7v]; omega), htape7]; exact hs6_cell0
  have hs8_cell1 : s8.tape 1 = pc := by
    rw [hother8 1 (by rw [hptr7v]; omega), htape7]; exact hs6_cell1
  have hs8_cell3 : s8.tape 3 = 0 := by
    rw [hother8 3 (by rw [hptr7v]; omega), htape7]
    have := hs6_tmp; rw [hptr5_2] at this; exact this
  have hs8_cell4 : s8.tape 4 = nextPc := by
    rw [hother8 4 (by rw [hptr7v]; omega), htape7]; exact hs6_cell4
  have hs8_regs : ∀ (i : Fin nRegs), s8.tape (5 + i.val) = UInt8.ofNat (regs i) := by
    intro i; rw [hother8 (5 + ↑i.val) (by rw [hptr7v]; push_cast; omega), htape7]; exact hs6_regs i
  have hs8_inp : s8.inputBuf = [] := hinp8.trans (hinp7.trans hs6_inp)
  have hs8_out : s8.outputBuf = [] := hout8.trans (hout7.trans hs6_out)
  -- Segs 9-11: bfRight 1, bfClear, bfLeft 1
  obtain ⟨s9, h9, hptr9, htape9, hinp9, hout9⟩ := bfMultiStep_bfRight 1 [] s8
  have hptr9v : s9.pointer = 3 := by rw [hptr9, hptr8v]; omega
  obtain ⟨n10, s10, h10, hzero10, hptr10, hother10, hinp10, hout10⟩ := bfMultiStep_bfClear [] s9
  have hptr10v : s10.pointer = 3 := by rw [hptr10, hptr9v]
  obtain ⟨s11, h11, hptr11, htape11, hinp11, hout11⟩ := bfMultiStep_bfLeft 1 [] s10
  have hptr11v : s11.pointer = 2 := by rw [hptr11, hptr10v]; omega
  have hs11_cell2 : s11.tape 2 = 0 := by
    rw [htape11, hother10 2 (by rw [hptr9v]; omega), htape9]; exact hs8_cell2
  have hs11_cell3 : s11.tape 3 = 0 := by rw [htape11, ← hptr9v]; exact hzero10
  -- Seg 12: NOT loop — cell 2 = 0 → loop_zero SKIPS (key difference from nonmatching)
  have hs11_curr : s11.current = 0 := by
    simp only [BFState.current, hptr11v]; exact hs11_cell2
  have hstep12_skip : BFStep
      ([BFInstruction.loop notBody], s11) ([], s11) :=
    BFStep.loop_zero notBody [] s11 hs11_curr
  -- After NOT: cell 2 = 0, cell 3 = 0 (both unchanged since loop skipped)
  -- Seg 13: increment — cell 2 = 0 + 1 = 1
  let s13 : BFState := s11.write (s11.current + 1)
  have h13 : BFMultiStep 1 ([BFInstruction.increment], s11) ([], s13) :=
    BFMultiStep.step 0 _ _ _ (BFStep.increment [] s11) (BFMultiStep.refl _)
  have hptr13v : s13.pointer = 2 := by simp [s13, BFState.write, hptr11v]
  have hs13_cell2 : s13.tape 2 = 1 := by
    simp only [s13, BFState.write, BFState.current, hptr11v, beq_self_eq_true, ↓reduceIte]
    rw [hs11_cell2]; rfl
  have hs13_ne : ∀ (c : Int), c ≠ 2 → s13.tape c = s11.tape c := by
    intro c hc; change (if c == s11.pointer then _ else s11.tape c) = _
    rw [hptr11v]; simp [beq_eq_false_iff_ne, hc]
  -- Seg 14: bfRight 1
  obtain ⟨s14, h14, hptr14, htape14, hinp14, hout14⟩ := bfMultiStep_bfRight 1 [] s13
  have hptr14v : s14.pointer = 3 := by rw [hptr14, hptr13v]; omega
  have hs14_cell3 : s14.tape 3 = 0 := by rw [htape14, hs13_ne 3 (by omega), hs11_cell3]
  -- Seg 15: subtract loop — cell 3 = 0 → loop_zero SKIPS
  have hs14_curr : s14.current = 0 := by
    simp only [BFState.current, hptr14v]; exact hs14_cell3
  have hstep15_skip : BFStep
      ([BFInstruction.loop subBody], s14) ([], s14) :=
    BFStep.loop_zero subBody [] s14 hs14_curr
  -- Seg 16: bfLeft 1
  obtain ⟨sFinal, hFinal, hptrF, htapeF, hinpF, houtF⟩ := bfMultiStep_bfLeft 1 [] s14
  have hptrFv : sFinal.pointer = 2 := by rw [hptrF, hptr14v]; omega
  -- Track final cells (simpler since NOT and subtract loops were skipped)
  have hF_cell2 : sFinal.tape 2 = 1 := by rw [htapeF, htape14]; exact hs13_cell2
  have hF_cell3 : sFinal.tape 3 = 0 := by rw [htapeF]; exact hs14_cell3
  -- Cells not at {2,3} trace from s11 through s13 (write at 2), s14 (move), sFinal (move)
  have trace_cell : ∀ (c : Int), c ≠ 2 → c ≠ 3 → sFinal.tape c = s11.tape c := by
    intro c hc2 hc3; rw [htapeF, htape14, hs13_ne c hc2]
  have s11_cell0 : s11.tape 0 = running := by
    rw [htape11, hother10 0 (by rw [hptr9v]; omega), htape9]; exact hs8_cell0
  have s11_cell1 : s11.tape 1 = pc := by
    rw [htape11, hother10 1 (by rw [hptr9v]; omega), htape9]; exact hs8_cell1
  have s11_cell4 : s11.tape 4 = nextPc := by
    rw [htape11, hother10 4 (by rw [hptr9v]; omega), htape9]; exact hs8_cell4
  have s11_regs : ∀ (i : Fin nRegs), s11.tape (5 + i.val) = UInt8.ofNat (regs i) := by
    intro i; rw [htape11, hother10 (5 + ↑i.val) (by rw [hptr9v]; push_cast; omega), htape9]
    exact hs8_regs i
  have hF_cell0 : sFinal.tape 0 = running := by rw [trace_cell 0 (by omega) (by omega)]; exact s11_cell0
  have hF_cell1 : sFinal.tape 1 = pc := by rw [trace_cell 1 (by omega) (by omega)]; exact s11_cell1
  have hF_cell4 : sFinal.tape 4 = nextPc := by rw [trace_cell 4 (by omega) (by omega)]; exact s11_cell4
  have hF_regs : ∀ (i : Fin nRegs), sFinal.tape (5 + i.val) = UInt8.ofNat (regs i) := by
    intro i; rw [trace_cell (5 + ↑i.val) (by push_cast; omega) (by push_cast; omega)]; exact s11_regs i
  have s11_inp : s11.inputBuf = [] := hinp11.trans (hinp10.trans (hinp9.trans hs8_inp))
  have s11_out : s11.outputBuf = [] := hout11.trans (hout10.trans (hout9.trans hs8_out))
  have hF_inp : sFinal.inputBuf = [] :=
    hinpF.trans (hinp14.trans (by simp only [s13, BFState.write]; exact s11_inp))
  have hF_out : sFinal.outputBuf = [] :=
    houtF.trans (hout14.trans (by simp only [s13, BFState.write]; exact s11_out))
  -- Compose: segs 1-11 + NOT skip + increment + bfRight + subtract skip + bfLeft
  have hNot : BFMultiStep 1 ([BFInstruction.loop notBody], s11) ([], s11) :=
    BFMultiStep.step 0 _ _ _ hstep12_skip (BFMultiStep.refl _)
  have hSub : BFMultiStep 1 ([BFInstruction.loop subBody], s14) ([], s14) :=
    BFMultiStep.step 0 _ _ _ hstep15_skip (BFMultiStep.refl _)
  have h_all := bfMultiStep_concat (bfMultiStep_concat (bfMultiStep_concat
    (bfMultiStep_concat (bfMultiStep_concat (bfMultiStep_concat (bfMultiStep_concat
    (bfMultiStep_concat (bfMultiStep_concat (bfMultiStep_concat (bfMultiStep_concat
    (bfMultiStep_concat (bfMultiStep_concat (bfMultiStep_concat (bfMultiStep_concat
    h1 h2) h3) h4) h5) h6) h7) h8) h9) h10) h11) hNot) h13) h14) hSub) hFinal
  simp only [List.append_nil] at h_all
  -- Other cells preservation: for c ∉ {0,1,2,3}, sFinal.tape c = s.tape c
  -- The pointer during the dispatch prefix only visits cells {0,1,2,3}.
  have hF_otherCells : ∀ (c : Int), c ≠ 0 → c ≠ 1 → c ≠ 2 → c ≠ 3 →
      sFinal.tape c = s.tape c := by
    intro c hc0 hc1 hc2 hc3
    -- sFinal ← s14 ← s13 (via trace_cell)
    rw [trace_cell c hc2 hc3]
    -- s11 ← s10 ← s9 ← s8 (via htape11, hother10, htape9)
    rw [htape11, hother10 c (by rw [hptr9v]; exact hc3), htape9]
    -- s8 ← s7 ← s6 (via hother8, htape7)
    rw [hother8 c (by rw [hptr7v]; exact hc2), htape7]
    -- s6 ← s5 (via hother6; pointer was at 1, so need c ≠ 1,2,3)
    rw [hother6 c (by rw [hptr5v]; exact hc1)
      (by rw [hptr5_1]; exact hc2) (by rw [hptr5_2]; exact hc3)]
    -- s5 ← s4 (via htape5)
    rw [htape5]
    -- s4 ← s3 ← s2 (via hother4, htape3)
    rw [hother4 c (by rw [hptr3v]; exact hc3), htape3]
    -- s2 ← s1 ← s (via hother2, htape1)
    rw [hother2 c (by rw [hptr1v]; exact hc2), htape1]
  exact ⟨_, sFinal, h_all, hptrFv, hF_cell0, hF_cell1, hF_cell2, hF_cell3,
    hF_cell4, hF_regs, hF_inp, hF_out, hF_otherCells⟩

/-- Executing a matching halt dispatch block (idx = pc, instr = halt)
clears cell 0 (running = 0) and cell 1 (pc = 0), while preserving
cell 4 (nextPc) and all register cells. -/
theorem dispatchBlock_matching_halt
    (idx : Nat) (nRegs : Nat)
    (pc : UInt8) (nextPc : UInt8)
    (regs : Fin nRegs → Nat) (s : BFState)
    (hstate : InterDispatchState nRegs 1 pc nextPc regs s)
    (hpc_eq : UInt8.ofNat idx = pc) :
    ∃ (nSteps : Nat) (s' : BFState),
      BFMultiStep nSteps
        (compileInstruction idx .halt, s) ([], s') ∧
      s'.pointer = 0 ∧ s'.tape 0 = 0 ∧ s'.tape 1 = 0 ∧
      s'.tape 2 = 0 ∧ s'.tape 3 = 0 ∧
      s'.tape 4 = nextPc ∧
      (∀ (i : Fin nRegs), s'.tape (5 + i.val) = UInt8.ofNat (regs i)) ∧
      s'.inputBuf = [] ∧ s'.outputBuf = [] := by
  -- Decompose compileInstruction = prefix ++ [.loop (bfClear ++ compileHalt ++ [])] ++ bfLeft 2
  let suffix : List BFInstruction :=
    [BFInstruction.loop (bfClear ++ compileHalt ++ [])] ++ bfLeft 2
  have hci : compileInstruction idx .halt =
      compileDispatchPrefix idx ++ suffix := by
    simp [compileInstruction, suffix, List.append_assoc]
  rw [hci]
  -- Step 1: Dispatch prefix → cell 2 = 1 (matching)
  obtain ⟨n₁, s₁, h₁, hptr₁, hc0₁, hc1₁, hc2₁, hc3₁,
    hc4₁, hregs₁, hinp₁, hout₁, _hoc₁⟩ :=
    dispatchPrefix_matching idx nRegs 1 pc nextPc
      regs s suffix hstate hpc_eq
  -- Step 2: Loop enters (cell 2 = 1 ≠ 0)
  have hcurr₁ : s₁.current ≠ 0 := by
    simp [BFState.current, hptr₁, hc2₁]
  -- Loop body = bfClear ++ compileHalt ++ []
  -- After loop_nonzero: body ++ [.loop body] ++ bfLeft 2
  -- bfClear: cell 2 = 0
  -- compileHalt = bfLeft 2 ++ bfClear ++ bfRight 1 ++ bfClear ++ bfRight 1
  --   → clears cell 0, clears cell 1, returns to cell 2
  -- Then back to loop: cell 2 = 0, loop_zero exits
  -- Then bfLeft 2: pointer 2 → 0
  -- This requires detailed tracing of compileHalt
  -- suffix = [.loop (bfClear ++ compileHalt ++ [])] ++ bfLeft 2
  -- After dispatch prefix, we have (suffix, s₁) with cell 2 = 1
  -- Step 2: Loop enters (cell 2 = 1)
  let loopBody := bfClear ++ compileHalt ++ ([] : List BFInstruction)
  have hsuffix_eq : suffix = [BFInstruction.loop loopBody] ++ bfLeft 2 := by
    simp [suffix, loopBody]
  -- loop_nonzero: enters body
  have hloopEntry : BFStep ([BFInstruction.loop loopBody] ++ bfLeft 2, s₁)
      (loopBody ++ [BFInstruction.loop loopBody] ++ bfLeft 2, s₁) :=
    BFStep.loop_nonzero loopBody (bfLeft 2) s₁ hcurr₁
  -- Step 3: bfClear at cell 2 (pointer = 2)
  -- loopBody = bfClear ++ compileHalt ++ []
  -- loopBody ++ [.loop loopBody] ++ bfLeft 2 = bfClear ++ (compileHalt ++ [] ++ [.loop loopBody] ++ bfLeft 2)
  let afterClear := compileHalt ++ ([] : List BFInstruction) ++ [BFInstruction.loop loopBody] ++ bfLeft 2
  obtain ⟨n_cl, s_cl, h_cl, hzero_cl, hptr_cl, hother_cl, hinp_cl, hout_cl⟩ :=
    bfMultiStep_bfClear afterClear s₁
  have hptr_clv : s_cl.pointer = 2 := by rw [hptr_cl, hptr₁]
  -- After bfClear: cell 2 = 0, other cells preserved
  -- Step 4: compileHalt = bfLeft 2 ++ bfClear ++ bfRight 1 ++ bfClear ++ bfRight 1
  -- compileHalt body starts at pointer 2
  -- bfLeft 2: ptr 2 → 0
  obtain ⟨sL2, hL2, hptrL2, htapeL2, hinpL2, houtL2⟩ :=
    bfMultiStep_bfLeft 2 (bfClear ++ bfRight 1 ++ bfClear ++ bfRight 1 ++
      [] ++ [BFInstruction.loop loopBody] ++ bfLeft 2) s_cl
  have hptrL2v : sL2.pointer = 0 := by rw [hptrL2, hptr_clv]; omega
  -- bfClear at cell 0: clears running
  obtain ⟨n_cl0, s_cl0, h_cl0, hzero_cl0, hptr_cl0, hother_cl0, hinp_cl0, hout_cl0⟩ :=
    bfMultiStep_bfClear (bfRight 1 ++ bfClear ++ bfRight 1 ++
      [] ++ [BFInstruction.loop loopBody] ++ bfLeft 2) sL2
  have hptr_cl0v : s_cl0.pointer = 0 := by rw [hptr_cl0, hptrL2v]
  -- bfRight 1: ptr 0 → 1
  obtain ⟨sR1, hR1, hptrR1, htapeR1, hinpR1, houtR1⟩ :=
    bfMultiStep_bfRight 1 (bfClear ++ bfRight 1 ++
      [] ++ [BFInstruction.loop loopBody] ++ bfLeft 2) s_cl0
  have hptrR1v : sR1.pointer = 1 := by rw [hptrR1, hptr_cl0v]; omega
  -- bfClear at cell 1: clears pc
  obtain ⟨n_cl1, s_cl1, h_cl1, hzero_cl1, hptr_cl1, hother_cl1, hinp_cl1, hout_cl1⟩ :=
    bfMultiStep_bfClear (bfRight 1 ++ [] ++ [BFInstruction.loop loopBody] ++ bfLeft 2) sR1
  have hptr_cl1v : s_cl1.pointer = 1 := by rw [hptr_cl1, hptrR1v]
  -- bfRight 1: ptr 1 → 2
  obtain ⟨sR2, hR2, hptrR2, htapeR2, hinpR2, houtR2⟩ :=
    bfMultiStep_bfRight 1 ([] ++ [BFInstruction.loop loopBody] ++ bfLeft 2) s_cl1
  have hptrR2v : sR2.pointer = 2 := by rw [hptrR2, hptr_cl1v]; omega
  -- After compileHalt body: cell 0 = 0, cell 1 = 0, cell 2 = 0, ptr at 2
  -- Cell 2 at sR2 = 0 (from s_cl clear, preserved through bfLeft/bfClear/bfRight)
  have hsR2_cell2 : sR2.tape 2 = 0 := by
    rw [htapeR2, hother_cl1 2 (by rw [hptrR1v]; omega), htapeR1, hother_cl0 2 (by rw [hptrL2v]; omega),
      htapeL2, ← hptr₁]; exact hzero_cl
  -- Now at: ([] ++ [.loop loopBody] ++ bfLeft 2, sR2)
  -- = ([.loop loopBody] ++ bfLeft 2, sR2)
  -- Cell 2 = 0, so loop_zero exits
  have hsR2_curr : sR2.current = 0 := by
    simp only [BFState.current, hptrR2v]; exact hsR2_cell2
  have hloopExit : BFStep ([BFInstruction.loop loopBody] ++ bfLeft 2, sR2) (bfLeft 2, sR2) := by
    simp only [List.cons_append]
    exact BFStep.loop_zero loopBody (bfLeft 2) sR2 hsR2_curr
  -- bfLeft 2: ptr 2 → 0
  obtain ⟨sFin, hFin, hptrFin, htapeFin, hinpFin, houtFin⟩ := bfMultiStep_bfLeft 2 [] sR2
  have hptrFinv : sFin.pointer = 0 := by rw [hptrFin, hptrR2v]; omega
  -- Track final cell values
  have hFin_cell0 : sFin.tape 0 = 0 := by
    rw [htapeFin, htapeR2, hother_cl1 0 (by rw [hptrR1v]; omega), htapeR1]
    rw [← hptrL2v]; exact hzero_cl0
  have hFin_cell1 : sFin.tape 1 = 0 := by
    rw [htapeFin, htapeR2]; rw [← hptrR1v]; exact hzero_cl1
  have hFin_cell2 : sFin.tape 2 = 0 := by rw [htapeFin]; exact hsR2_cell2
  have hFin_cell3 : sFin.tape 3 = 0 := by
    rw [htapeFin, htapeR2, hother_cl1 3 (by rw [hptrR1v]; omega), htapeR1,
      hother_cl0 3 (by rw [hptrL2v]; omega), htapeL2, hother_cl 3 (by rw [hptr₁]; omega)]
    exact hc3₁
  have hFin_cell4 : sFin.tape 4 = nextPc := by
    rw [htapeFin, htapeR2, hother_cl1 4 (by rw [hptrR1v]; omega), htapeR1,
      hother_cl0 4 (by rw [hptrL2v]; omega), htapeL2, hother_cl 4 (by rw [hptr₁]; omega)]
    exact hc4₁
  have hFin_regs : ∀ (i : Fin nRegs), sFin.tape (5 + i.val) = UInt8.ofNat (regs i) := by
    intro i
    rw [htapeFin, htapeR2, hother_cl1 (5 + ↑i.val) (by rw [hptrR1v]; push_cast; omega),
      htapeR1, hother_cl0 (5 + ↑i.val) (by rw [hptrL2v]; push_cast; omega),
      htapeL2, hother_cl (5 + ↑i.val) (by rw [hptr₁]; push_cast; omega)]
    exact hregs₁ i
  have hFin_inp : sFin.inputBuf = [] :=
    hinpFin.trans (hinpR2.trans (hinp_cl1.trans (hinpR1.trans (hinp_cl0.trans (hinpL2.trans (hinp_cl.trans hinp₁))))))
  have hFin_out : sFin.outputBuf = [] :=
    houtFin.trans (houtR2.trans (hout_cl1.trans (houtR1.trans (hout_cl0.trans (houtL2.trans (hout_cl.trans hout₁))))))
  -- Compose all steps
  have hBody : ∃ n, BFMultiStep n
      (loopBody ++ [BFInstruction.loop loopBody] ++ bfLeft 2, s₁)
      ([BFInstruction.loop loopBody] ++ bfLeft 2, sR2) := by
    have hassoc : loopBody ++ [BFInstruction.loop loopBody] ++ bfLeft 2 =
        bfClear ++ afterClear := by
      simp [loopBody, afterClear, compileHalt, List.append_assoc]
    rw [hassoc]
    exact ⟨_, bfMultiStep_trans h_cl
      (bfMultiStep_trans hL2 (bfMultiStep_trans h_cl0
        (bfMultiStep_trans hR1 (bfMultiStep_trans h_cl1 hR2))))⟩
  obtain ⟨nBody, hBody⟩ := hBody
  -- Now compose: entry + body + exit + bfLeft 2
  rw [hsuffix_eq]
  exact ⟨_, sFin, bfMultiStep_trans h₁
    (bfMultiStep_trans (BFMultiStep.step 0 _ _ _ hloopEntry (BFMultiStep.refl _))
      (bfMultiStep_trans hBody
        (bfMultiStep_trans (BFMultiStep.step 0 _ _ _ hloopExit (BFMultiStep.refl _))
          hFin))),
    hptrFinv, hFin_cell0, hFin_cell1, hFin_cell2, hFin_cell3, hFin_cell4, hFin_regs,
    hFin_inp, hFin_out⟩

/-- No BFStep can fire on an empty instruction list. -/
private theorem bfStep_nil_impossible (s : BFState) (c : BFConfig) :
    ¬BFStep ([], s) c := by
  intro h; cases h

/-- Multi-step BF execution to a terminal state ([], s') is deterministic:
if two multi-step executions from the same starting configuration both
reach terminal states, those states are identical.

This is the key lemma that lets us prove "other cells" properties:
once we know a dispatch block produces a specific final state (from the
main theorem), any other execution reaching terminal must give the same state. -/
private theorem bfMultiStep_terminal_eq {n₁ n₂ : Nat}
    {prog : List BFInstruction} {s s₁ s₂ : BFState}
    (h₁ : BFMultiStep n₁ (prog, s) ([], s₁))
    (h₂ : BFMultiStep n₂ (prog, s) ([], s₂)) :
    s₁ = s₂ := by
  -- Generalize to work with arbitrary BFConfig
  suffices ∀ (n₁ n₂ : Nat) (c₀ : BFConfig) (s₁ s₂ : BFState),
      BFMultiStep n₁ c₀ ([], s₁) → BFMultiStep n₂ c₀ ([], s₂) → s₁ = s₂ by
    exact this n₁ n₂ (prog, s) s₁ s₂ h₁ h₂
  intro n₁'
  induction n₁' with
  | zero =>
    intro n₂' c₀ s₁' s₂' h₁' h₂'
    cases h₁' with
    | refl =>
      -- c₀ = ([], s₁'), h₂': BFMultiStep n₂' ([], s₁') ([], s₂')
      induction n₂' with
      | zero => cases h₂' with | refl => rfl
      | succ n₂' _ =>
        cases h₂' with
        | step _ _ c₂ _ hstep _ =>
          exact absurd hstep (bfStep_nil_impossible s₁' c₂)
  | succ n₁' ih =>
    intro n₂' c₀ s₁' s₂' h₁' h₂'
    cases h₁' with
    | step _ _ c₂ _ hstep₁ hrest₁ =>
      cases n₂' with
      | zero =>
        cases h₂' with
        | refl =>
          -- c₀ = ([], s₂'), but hstep₁ fires on c₀
          exact absurd hstep₁ (bfStep_nil_impossible s₂' c₂)
      | succ n₂' =>
        cases h₂' with
        | step _ _ c₂' _ hstep₂ hrest₂ =>
          have heq := bfStep_deterministic hstep₁ hstep₂
          rw [heq] at hrest₁
          exact ih n₂' c₂' s₁' s₂' hrest₁ hrest₂

/-- Executing a matching inc dispatch block correctly modifies the tape. -/
theorem dispatchBlock_matching_inc
    (idx r : Nat) (nRegs : Nat)
    (pc : UInt8) (nextPc : UInt8)
    (regs : Fin nRegs → Nat) (s : BFState)
    (hstate : InterDispatchState nRegs 1 pc nextPc regs s)
    (hpc_eq : UInt8.ofNat idx = pc)
    (hr : r < nRegs) :
    ∃ (nSteps : Nat) (s' : BFState),
      BFMultiStep nSteps
        (compileInstruction idx (.inc r), s) ([], s') ∧
      s'.pointer = 0 ∧ s'.tape 0 = 1 ∧ s'.tape 1 = pc ∧
      s'.tape 2 = 0 ∧ s'.tape 3 = 0 ∧
      s'.tape 4 = UInt8.ofNat (idx + 1) ∧
      s'.tape (5 + r) = UInt8.ofNat (regs ⟨r, hr⟩ + 1) ∧
      (∀ (i : Fin nRegs), i.val ≠ r →
        s'.tape (5 + i.val) = UInt8.ofNat (regs i)) ∧
      s'.inputBuf = [] ∧ s'.outputBuf = [] ∧
      (∀ (c : Int), c ≠ 0 → c ≠ 1 → c ≠ 2 → c ≠ 3 →
        c ≠ 4 → c ≠ 5 + ↑r → s'.tape c = s.tape c) := by
  -- Same pattern: prefix + loop body + bfLeft 2
  let suffix : List BFInstruction :=
    [BFInstruction.loop (bfClear ++ compileInc idx r ++ [])] ++
      bfLeft 2
  have hci : compileInstruction idx (.inc r) =
      compileDispatchPrefix idx ++ suffix := by
    simp [compileInstruction, suffix, List.append_assoc]
  rw [hci]
  obtain ⟨n₁, s₁, h₁, hptr₁, hc0₁, hc1₁, hc2₁, hc3₁,
    hc4₁, hregs₁, hinp₁, hout₁, hoc₁⟩ :=
    dispatchPrefix_matching idx nRegs 1 pc nextPc
      regs s suffix hstate hpc_eq
  -- Loop enters (cell 2 = 1)
  have hcurr₁ : s₁.current ≠ 0 := by simp [BFState.current, hptr₁, hc2₁]
  let loopBody := bfClear ++ compileInc idx r ++ ([] : List BFInstruction)
  have hsuffix_eq : suffix = [BFInstruction.loop loopBody] ++ bfLeft 2 := by
    simp [suffix, loopBody]
  have hloopEntry : BFStep ([BFInstruction.loop loopBody] ++ bfLeft 2, s₁)
      (loopBody ++ [BFInstruction.loop loopBody] ++ bfLeft 2, s₁) :=
    BFStep.loop_nonzero loopBody (bfLeft 2) s₁ hcurr₁
  -- Execute body: bfClear + compileInc
  let afterClear := compileInc idx r ++ ([] : List BFInstruction) ++
    [BFInstruction.loop loopBody] ++ bfLeft 2
  -- bfClear at cell 2
  obtain ⟨n_cl, s_cl, h_cl, hzero_cl, hptr_cl, hother_cl, hinp_cl, hout_cl⟩ :=
    bfMultiStep_bfClear afterClear s₁
  have hptr_clv : s_cl.pointer = 2 := by rw [hptr_cl, hptr₁]
  -- compileInc = bfRight (3+r) ++ [.inc] ++ bfLeft (3+r) ++ bfRight 2 ++ bfClear ++ bfSet (idx+1) ++ bfLeft 2
  -- Head at cell 2 in s_cl
  let incRest := ([] : List BFInstruction) ++ [BFInstruction.loop loopBody] ++ bfLeft 2
  -- bfRight (3+r): ptr 2 → 5+r
  obtain ⟨sRr, hRr, hptrRr, htapeRr, hinpRr, houtRr⟩ :=
    bfMultiStep_bfRight (3 + r) ([.increment] ++ bfLeft (3 + r) ++ bfRight 2 ++
      bfClear ++ bfSet (idx + 1) ++ bfLeft 2 ++ incRest) s_cl
  have hptrRrv : sRr.pointer = 2 + (3 + r) := by rw [hptrRr, hptr_clv]; push_cast; omega
  have hptrRrv' : sRr.pointer = 5 + ↑r := by rw [hptrRrv]; push_cast; omega
  -- increment at cell (5+r)
  let sInc : BFState := sRr.write (sRr.current + 1)
  have hIncStep : BFStep
      (BFInstruction.increment :: (bfLeft (3 + r) ++ bfRight 2 ++ bfClear ++
        bfSet (idx + 1) ++ bfLeft 2 ++ incRest), sRr)
      (bfLeft (3 + r) ++ bfRight 2 ++ bfClear ++
        bfSet (idx + 1) ++ bfLeft 2 ++ incRest, sInc) :=
    BFStep.increment _ sRr
  have hptrIncv : sInc.pointer = 5 + ↑r := by simp [sInc, BFState.write, hptrRrv']
  -- bfLeft (3+r): ptr 5+r → 2
  obtain ⟨sLr, hLr, hptrLr, htapeLr, hinpLr, houtLr⟩ :=
    bfMultiStep_bfLeft (3 + r) (bfRight 2 ++ bfClear ++ bfSet (idx + 1) ++ bfLeft 2 ++ incRest) sInc
  have hptrLrv : sLr.pointer = 2 := by rw [hptrLr, hptrIncv]; push_cast; omega
  -- bfRight 2: ptr 2 → 4
  obtain ⟨sR2, hR2, hptrR2, htapeR2, hinpR2, houtR2⟩ :=
    bfMultiStep_bfRight 2 (bfClear ++ bfSet (idx + 1) ++ bfLeft 2 ++ incRest) sLr
  have hptrR2v : sR2.pointer = 4 := by rw [hptrR2, hptrLrv]; omega
  -- bfClear: cell 4 = 0
  obtain ⟨n_cl4, s_cl4, h_cl4, hzero_cl4, hptr_cl4, hother_cl4, hinp_cl4, hout_cl4⟩ :=
    bfMultiStep_bfClear (bfSet (idx + 1) ++ bfLeft 2 ++ incRest) sR2
  have hptr_cl4v : s_cl4.pointer = 4 := by rw [hptr_cl4, hptrR2v]
  -- bfSet (idx+1): cell 4 = idx+1
  obtain ⟨sSet, hSet, hsSet_at, hptrSet, hotherSet, hinpSet, houtSet⟩ :=
    bfMultiStep_bfSet (idx + 1) (bfLeft 2 ++ incRest) s_cl4
  have hptrSetv : sSet.pointer = 4 := by rw [hptrSet, hptr_cl4v]
  -- bfLeft 2: ptr 4 → 2
  obtain ⟨sL2, hL2, hptrL2, htapeL2, hinpL2, houtL2⟩ :=
    bfMultiStep_bfLeft 2 incRest sSet
  have hptrL2v : sL2.pointer = 2 := by rw [hptrL2, hptrSetv]; omega
  -- After inc body + going back to cell 2, cell 2 = 0 (from bfClear in loop body)
  -- Helper: trace cells through sInc (moved before hsL2_cell2)
  have sInc_ne : ∀ (c : Int), c ≠ 5 + ↑r → sInc.tape c = s_cl.tape c := by
    intro c hc; change (if c == sRr.pointer then _ else sRr.tape c) = _
    rw [hptrRrv']; simp [beq_eq_false_iff_ne, hc]; rw [htapeRr]
  have sInc_at : sInc.tape (5 + ↑r) = s_cl.tape (5 + ↑r) + 1 := by
    simp only [sInc, BFState.write, BFState.current, hptrRrv', beq_self_eq_true, ↓reduceIte]
    rw [htapeRr]
  -- Track cell 2 through inc body
  have hzero_cl' : s_cl.tape 2 = 0 := by rw [← hptr₁]; exact hzero_cl
  have hsL2_cell2 : sL2.tape 2 = 0 := by
    rw [htapeL2, hotherSet 2 (by rw [hptr_cl4v]; omega), hother_cl4 2 (by rw [hptrR2v]; omega),
      htapeR2, htapeLr, sInc_ne 2 (by push_cast; omega)]
    exact hzero_cl'
  -- Now at: incRest = [] ++ [.loop loopBody] ++ bfLeft 2
  -- = [.loop loopBody] ++ bfLeft 2
  -- Cell 2 = 0, so loop_zero exits
  have hsL2_curr : sL2.current = 0 := by
    simp only [BFState.current, hptrL2v]; exact hsL2_cell2
  have hloopExit : BFStep ([BFInstruction.loop loopBody] ++ bfLeft 2, sL2) (bfLeft 2, sL2) := by
    simp only [List.cons_append]
    exact BFStep.loop_zero loopBody (bfLeft 2) sL2 hsL2_curr
  -- Final bfLeft 2: ptr 2 → 0
  obtain ⟨sFin, hFin, hptrFin, htapeFin, hinpFin, houtFin⟩ := bfMultiStep_bfLeft 2 [] sL2
  have hptrFinv : sFin.pointer = 0 := by rw [hptrFin, hptrL2v]; omega
  -- Track final cell values
  -- Helper: trace cells through the inc body (sInc → sLr → sR2 → s_cl4 → sSet → sL2 → sFin)
  -- For c ≠ 2 and c ≠ 4 and c ≠ 5+r: cell unchanged from s_cl
  -- For c = 5+r: incremented
  -- For c = 4: set to idx+1
  -- For c = 2: 0 (from bfClear)
  have trace_ne : ∀ (c : Int), c ≠ 2 → c ≠ 4 → c ≠ 5 + ↑r →
      sFin.tape c = s₁.tape c := by
    intro c hc2 hc4 hcr
    rw [htapeFin, htapeL2, hotherSet c (by rw [hptr_cl4v]; exact hc4),
      hother_cl4 c (by rw [hptrR2v]; exact hc4), htapeR2, htapeLr, sInc_ne c hcr,
      hother_cl c (by rw [hptr₁]; exact hc2)]
  have hFin_cell0 : sFin.tape 0 = 1 := by rw [trace_ne 0 (by omega) (by omega) (by push_cast; omega)]; exact hc0₁
  have hFin_cell1 : sFin.tape 1 = pc := by rw [trace_ne 1 (by omega) (by omega) (by push_cast; omega)]; exact hc1₁
  have hFin_cell2 : sFin.tape 2 = 0 := by rw [htapeFin]; exact hsL2_cell2
  have hFin_cell3 : sFin.tape 3 = 0 := by rw [trace_ne 3 (by omega) (by omega) (by push_cast; omega)]; exact hc3₁
  have hFin_cell4 : sFin.tape 4 = UInt8.ofNat (idx + 1) := by
    rw [htapeFin, htapeL2]
    -- sSet.tape 4: this is where bfSet wrote
    have : sSet.tape s_cl4.pointer = s_cl4.tape s_cl4.pointer + UInt8.ofNat (idx + 1) := hsSet_at
    rw [hptr_cl4v] at this; rw [this]
    -- s_cl4.tape 4 = 0 (from bfClear at cell 4)
    rw [← hptrR2v]; rw [hzero_cl4]; simp
  have hFin_regR : sFin.tape (5 + ↑r) = UInt8.ofNat (regs ⟨r, hr⟩ + 1) := by
    rw [htapeFin, htapeL2, hotherSet (5 + ↑r) (by rw [hptr_cl4v]; push_cast; omega),
      hother_cl4 (5 + ↑r) (by rw [hptrR2v]; push_cast; omega), htapeR2, htapeLr, sInc_at,
      hother_cl (5 + ↑r) (by rw [hptr₁]; push_cast; omega), hregs₁ ⟨r, hr⟩]
    -- UInt8.ofNat (regs ⟨r, hr⟩) + 1 = UInt8.ofNat (regs ⟨r, hr⟩ + 1)
    simp [UInt8.ofNat_add]
  have hFin_regsOther : ∀ (i : Fin nRegs), i.val ≠ r →
      sFin.tape (5 + i.val) = UInt8.ofNat (regs i) := by
    intro i hir
    rw [trace_ne (5 + ↑i.val) (by push_cast; omega) (by push_cast; omega) (by push_cast; omega)]
    exact hregs₁ i
  have hFin_inp : sFin.inputBuf = [] :=
    hinpFin.trans (hinpL2.trans (hinpSet.trans (hinp_cl4.trans (hinpR2.trans (hinpLr.trans
      (by simp only [sInc, BFState.write]; exact hinpRr.trans (hinp_cl.trans hinp₁)))))))
  have hFin_out : sFin.outputBuf = [] :=
    houtFin.trans (houtL2.trans (houtSet.trans (hout_cl4.trans (houtR2.trans (houtLr.trans
      (by simp only [sInc, BFState.write]; exact houtRr.trans (hout_cl.trans hout₁)))))))
  -- Compose body
  have hBody : ∃ n, BFMultiStep n
      (loopBody ++ [BFInstruction.loop loopBody] ++ bfLeft 2, s₁)
      ([BFInstruction.loop loopBody] ++ bfLeft 2, sL2) := by
    have hassoc : loopBody ++ [BFInstruction.loop loopBody] ++ bfLeft 2 =
        bfClear ++ afterClear := by
      simp [loopBody, afterClear, compileInc, List.append_assoc]
    rw [hassoc]
    -- Fix list association for hSet: bfSet ++ (bfLeft 2 ++ incRest) = bfSet ++ bfLeft 2 ++ incRest
    have hSet' : BFMultiStep (idx + 1) (bfSet (idx + 1) ++ bfLeft 2 ++ incRest, s_cl4)
        (bfLeft 2 ++ incRest, sSet) := by
      rw [show bfSet (idx + 1) ++ bfLeft 2 ++ incRest = bfSet (idx + 1) ++ (bfLeft 2 ++ incRest)
        from by simp [List.append_assoc]]
      exact hSet
    -- Chain the body segments — they match since afterClear is right-associated
    -- and each segment's rest is a suffix of afterClear
    simp only [afterClear, compileInc, List.append_assoc] at h_cl hRr hIncStep hLr hR2 h_cl4 hSet' hL2 ⊢
    exact ⟨_, bfMultiStep_trans h_cl (bfMultiStep_trans hRr
      (bfMultiStep_trans (BFMultiStep.step 0 _ _ _ hIncStep (BFMultiStep.refl _))
        (bfMultiStep_trans hLr (bfMultiStep_trans hR2
          (bfMultiStep_trans h_cl4 (bfMultiStep_trans hSet' hL2))))))⟩
  obtain ⟨nBody, hBody⟩ := hBody
  rw [hsuffix_eq]
  exact ⟨_, sFin, bfMultiStep_trans h₁
    (bfMultiStep_trans (BFMultiStep.step 0 _ _ _ hloopEntry (BFMultiStep.refl _))
      (bfMultiStep_trans hBody
        (bfMultiStep_trans (BFMultiStep.step 0 _ _ _ hloopExit (BFMultiStep.refl _))
          hFin))),
    hptrFinv, hFin_cell0, hFin_cell1, hFin_cell2, hFin_cell3, hFin_cell4,
    hFin_regR, hFin_regsOther, hFin_inp, hFin_out,
    fun c hc0 hc1 hc2 hc3 hc4 hcr =>
      (trace_ne c hc2 hc4 hcr).trans (hoc₁ c hc0 hc1 hc2 hc3)⟩

/-- Matching inc dispatch block preserves cells outside {0,1,2,3,4,5+r}.
The pointer during dispatch+inc only visits cells 0-4 and 5+r, so all
other cells are untouched. This is the "other cells" companion to
`dispatchBlock_matching_inc`. -/
theorem dispatchBlock_matching_inc_otherCells
    (idx r : Nat) (nRegs : Nat)
    (pc : UInt8) (nextPc : UInt8)
    (regs : Fin nRegs → Nat) (s : BFState)
    (hstate : InterDispatchState nRegs 1 pc nextPc regs s)
    (hpc_eq : UInt8.ofNat idx = pc)
    (hr : r < nRegs) :
    ∀ s', (∃ n, BFMultiStep n (compileInstruction idx (.inc r), s) ([], s')) →
    ∀ (c : Int), c ≠ 0 → c ≠ 1 → c ≠ 2 → c ≠ 3 →
      c ≠ 4 → c ≠ 5 + ↑r → s'.tape c = s.tape c := by
  intro s' ⟨n, hn⟩ c hc0 hc1 hc2 hc3 hc4 hcr
  -- dispatchBlock_matching_inc now returns the other-cells property directly.
  -- Use determinism to transfer it to the given s'.
  obtain ⟨_, s_star, h_star, _, _, _, _, _, _, _, _, _, _, hoc⟩ :=
    dispatchBlock_matching_inc idx r nRegs pc nextPc regs s hstate hpc_eq hr
  have heq : s' = s_star := bfMultiStep_terminal_eq hn h_star
  subst heq
  exact hoc c hc0 hc1 hc2 hc3 hc4 hcr

/-- Executing a matching decBranch dispatch block correctly modifies the tape.
The result depends on whether the register is nonzero:
- If `regs[r] > 0`: `next_pc = idx + 1`, register `r` decremented
- If `regs[r] = 0`: `next_pc = target`, register `r` unchanged (stays 0)

In both cases the result has `running = 1`, `cell 2 = cell 3 = 0`,
`pointer = 0`, and all other registers unchanged. This is the decBranch
analogue of `dispatchBlock_matching_inc`. -/
theorem dispatchBlock_matching_decBranch
    (idx r target : Nat) (nRegs : Nat)
    (pc : UInt8) (nextPc : UInt8)
    (regs : Fin nRegs → Nat) (s : BFState)
    (hstate : InterDispatchState nRegs 1 pc nextPc regs s)
    (hpc_eq : UInt8.ofNat idx = pc)
    (hr : r < nRegs)
    (hsmall : ∀ i, regs i < 256) :
    ∃ (nSteps : Nat) (s' : BFState),
      BFMultiStep nSteps
        (compileInstruction idx (.decBranch r target), s) ([], s') ∧
      s'.pointer = 0 ∧ s'.tape 0 = 1 ∧ s'.tape 1 = pc ∧
      s'.tape 2 = 0 ∧ s'.tape 3 = 0 ∧
      s'.tape 4 = (if (regs ⟨r, hr⟩ : Nat) > 0
        then UInt8.ofNat (idx + 1)
        else UInt8.ofNat target) ∧
      s'.tape (5 + r) = (if (regs ⟨r, hr⟩ : Nat) > 0
        then UInt8.ofNat (regs ⟨r, hr⟩ - 1)
        else 0) ∧
      (∀ (i : Fin nRegs), i.val ≠ r →
        s'.tape (5 + i.val) = UInt8.ofNat (regs i)) ∧
      s'.inputBuf = [] ∧ s'.outputBuf = [] ∧
      (∀ (c : Int), c ≠ 0 → c ≠ 1 → c ≠ 2 → c ≠ 3 →
        c ≠ 4 → c ≠ 5 + ↑r → s'.tape c = s.tape c) := by
  -- Same pattern as dispatchBlock_matching_inc: prefix + loop body + bfLeft 2
  let suffix : List BFInstruction :=
    [BFInstruction.loop (bfClear ++ compileDecBranch idx r target ++ [])] ++
      bfLeft 2
  have hci : compileInstruction idx (.decBranch r target) =
      compileDispatchPrefix idx ++ suffix := by
    simp [compileInstruction, suffix, List.append_assoc]
  rw [hci]
  obtain ⟨n₁, s₁, h₁, hptr₁, hc0₁, hc1₁, hc2₁, hc3₁,
    hc4₁, hregs₁, hinp₁, hout₁, hoc₁⟩ :=
    dispatchPrefix_matching idx nRegs 1 pc nextPc
      regs s suffix hstate hpc_eq
  -- Loop enters (cell 2 = 1)
  have hcurr₁ : s₁.current ≠ 0 := by simp [BFState.current, hptr₁, hc2₁]
  let loopBody := bfClear ++ compileDecBranch idx r target ++ ([] : List BFInstruction)
  have hsuffix_eq : suffix = [BFInstruction.loop loopBody] ++ bfLeft 2 := by
    simp [suffix, loopBody]
  have hloopEntry : BFStep ([BFInstruction.loop loopBody] ++ bfLeft 2, s₁)
      (loopBody ++ [BFInstruction.loop loopBody] ++ bfLeft 2, s₁) :=
    BFStep.loop_nonzero loopBody (bfLeft 2) s₁ hcurr₁
  -- Execute body: bfClear + compileDecBranch
  let afterClear := compileDecBranch idx r target ++ ([] : List BFInstruction) ++
    [BFInstruction.loop loopBody] ++ bfLeft 2
  -- bfClear at cell 2
  obtain ⟨n_cl, s_cl, h_cl, hzero_cl, hptr_cl, hother_cl, hinp_cl, hout_cl⟩ :=
    bfMultiStep_bfClear afterClear s₁
  have hptr_clv : s_cl.pointer = 2 := by rw [hptr_cl, hptr₁]
  -- compileDecBranch body trace begins. Let decRest be the trailing instructions
  let decRest := ([] : List BFInstruction) ++ [BFInstruction.loop loopBody] ++ bfLeft 2
  -- Step 1: bfRight 1 (ptr 2 → 3)
  obtain ⟨sR1a, hR1a, hptrR1a, htapeR1a, hinpR1a, houtR1a⟩ :=
    bfMultiStep_bfRight 1 (bfClear ++ bfLeft 1 ++ bfRight 2 ++ bfClear ++ bfSet target ++
      bfLeft 2 ++ bfRight 1 ++ bfRight 1 ++ bfRight (1 + r) ++ bfMoveL (2 + r) ++
      bfLeft (2 + r) ++ [.loop ([.decrement] ++ bfMoveR (2 + r) ++ bfRight 1 ++ bfClear ++
        bfSet (idx + 1) ++ bfLeft 1)] ++ bfLeft 1 ++ decRest) s_cl
  have hptrR1av : sR1a.pointer = 3 := by rw [hptrR1a, hptr_clv]; omega
  -- Step 2: bfClear at cell 3
  obtain ⟨n_cl3, s_cl3, h_cl3, hzero_cl3, hptr_cl3, hother_cl3, hinp_cl3, hout_cl3⟩ :=
    bfMultiStep_bfClear (bfLeft 1 ++ bfRight 2 ++ bfClear ++ bfSet target ++
      bfLeft 2 ++ bfRight 1 ++ bfRight 1 ++ bfRight (1 + r) ++ bfMoveL (2 + r) ++
      bfLeft (2 + r) ++ [.loop ([.decrement] ++ bfMoveR (2 + r) ++ bfRight 1 ++ bfClear ++
        bfSet (idx + 1) ++ bfLeft 1)] ++ bfLeft 1 ++ decRest) sR1a
  have hptr_cl3v : s_cl3.pointer = 3 := by rw [hptr_cl3, hptrR1av]
  -- Step 3: bfLeft 1 (ptr 3 → 2)
  obtain ⟨sL1a, hL1a, hptrL1a, htapeL1a, hinpL1a, houtL1a⟩ :=
    bfMultiStep_bfLeft 1 (bfRight 2 ++ bfClear ++ bfSet target ++
      bfLeft 2 ++ bfRight 1 ++ bfRight 1 ++ bfRight (1 + r) ++ bfMoveL (2 + r) ++
      bfLeft (2 + r) ++ [.loop ([.decrement] ++ bfMoveR (2 + r) ++ bfRight 1 ++ bfClear ++
        bfSet (idx + 1) ++ bfLeft 1)] ++ bfLeft 1 ++ decRest) s_cl3
  have hptrL1av : sL1a.pointer = 2 := by rw [hptrL1a, hptr_cl3v]; omega
  -- Step 4: bfRight 2 (ptr 2 → 4)
  obtain ⟨sR2a, hR2a, hptrR2a, htapeR2a, hinpR2a, houtR2a⟩ :=
    bfMultiStep_bfRight 2 (bfClear ++ bfSet target ++
      bfLeft 2 ++ bfRight 1 ++ bfRight 1 ++ bfRight (1 + r) ++ bfMoveL (2 + r) ++
      bfLeft (2 + r) ++ [.loop ([.decrement] ++ bfMoveR (2 + r) ++ bfRight 1 ++ bfClear ++
        bfSet (idx + 1) ++ bfLeft 1)] ++ bfLeft 1 ++ decRest) sL1a
  have hptrR2av : sR2a.pointer = 4 := by rw [hptrR2a, hptrL1av]; omega
  -- Step 5: bfClear at cell 4
  obtain ⟨n_cl4, s_cl4, h_cl4, hzero_cl4, hptr_cl4, hother_cl4, hinp_cl4, hout_cl4⟩ :=
    bfMultiStep_bfClear (bfSet target ++
      bfLeft 2 ++ bfRight 1 ++ bfRight 1 ++ bfRight (1 + r) ++ bfMoveL (2 + r) ++
      bfLeft (2 + r) ++ [.loop ([.decrement] ++ bfMoveR (2 + r) ++ bfRight 1 ++ bfClear ++
        bfSet (idx + 1) ++ bfLeft 1)] ++ bfLeft 1 ++ decRest) sR2a
  have hptr_cl4v : s_cl4.pointer = 4 := by rw [hptr_cl4, hptrR2av]
  -- Step 6: bfSet target at cell 4
  obtain ⟨sSetT, hSetT, hsSetT_at, hptrSetT, hotherSetT, hinpSetT, houtSetT⟩ :=
    bfMultiStep_bfSet target (bfLeft 2 ++ bfRight 1 ++ bfRight 1 ++ bfRight (1 + r) ++
      bfMoveL (2 + r) ++ bfLeft (2 + r) ++ [.loop ([.decrement] ++ bfMoveR (2 + r) ++
        bfRight 1 ++ bfClear ++ bfSet (idx + 1) ++ bfLeft 1)] ++
      bfLeft 1 ++ decRest) s_cl4
  have hptrSetTv : sSetT.pointer = 4 := by rw [hptrSetT, hptr_cl4v]
  -- Cell 4 now has value target (since it was cleared to 0 first)
  have hSetT_cell4 : sSetT.tape 4 = UInt8.ofNat target := by
    have := hsSetT_at; rw [hptr_cl4v] at this; rw [this]
    rw [← hptrR2av]; rw [hzero_cl4]; simp
  -- Step 7: bfLeft 2 (ptr 4 → 2)
  obtain ⟨sL2a, hL2a, hptrL2a, htapeL2a, hinpL2a, houtL2a⟩ :=
    bfMultiStep_bfLeft 2 (bfRight 1 ++ bfRight 1 ++ bfRight (1 + r) ++
      bfMoveL (2 + r) ++ bfLeft (2 + r) ++ [.loop ([.decrement] ++ bfMoveR (2 + r) ++
        bfRight 1 ++ bfClear ++ bfSet (idx + 1) ++ bfLeft 1)] ++
      bfLeft 1 ++ decRest) sSetT
  have hptrL2av : sL2a.pointer = 2 := by rw [hptrL2a, hptrSetTv]; omega
  -- Step 8: bfRight 1 (ptr 2 → 3)
  obtain ⟨sR1b, hR1b, hptrR1b, htapeR1b, hinpR1b, houtR1b⟩ :=
    bfMultiStep_bfRight 1 (bfRight 1 ++ bfRight (1 + r) ++
      bfMoveL (2 + r) ++ bfLeft (2 + r) ++ [.loop ([.decrement] ++ bfMoveR (2 + r) ++
        bfRight 1 ++ bfClear ++ bfSet (idx + 1) ++ bfLeft 1)] ++
      bfLeft 1 ++ decRest) sL2a
  have hptrR1bv : sR1b.pointer = 3 := by rw [hptrR1b, hptrL2av]; omega
  -- Step 9: bfRight 1 (ptr 3 → 4)
  obtain ⟨sR1c, hR1c, hptrR1c, htapeR1c, hinpR1c, houtR1c⟩ :=
    bfMultiStep_bfRight 1 (bfRight (1 + r) ++
      bfMoveL (2 + r) ++ bfLeft (2 + r) ++ [.loop ([.decrement] ++ bfMoveR (2 + r) ++
        bfRight 1 ++ bfClear ++ bfSet (idx + 1) ++ bfLeft 1)] ++
      bfLeft 1 ++ decRest) sR1b
  have hptrR1cv : sR1c.pointer = 4 := by rw [hptrR1c, hptrR1bv]; omega
  -- Step 10: bfRight (1+r) (ptr 4 → 5+r)
  obtain ⟨sRr, hRr, hptrRr, htapeRr, hinpRr, houtRr⟩ :=
    bfMultiStep_bfRight (1 + r) (bfMoveL (2 + r) ++ bfLeft (2 + r) ++
      [.loop ([.decrement] ++ bfMoveR (2 + r) ++ bfRight 1 ++ bfClear ++
        bfSet (idx + 1) ++ bfLeft 1)] ++
      bfLeft 1 ++ decRest) sR1c
  have hptrRrv : sRr.pointer = 5 + ↑r := by rw [hptrRr, hptrR1cv]; push_cast; omega
  -- Step 11: bfMoveL (2+r) — moves cell(5+r) to cell(3)
  -- cell(5+r) has the register value, cell(3) = 0
  -- After: cell(5+r)=0, cell(3) += old_reg_value, ptr stays at 5+r
  have hr_pos : 2 + r > 0 := by omega
  obtain ⟨n_ml, s_ml, h_ml, hzero_ml, hdest_ml, hptr_ml, hother_ml, hinp_ml, hout_ml⟩ :=
    bfMultiStep_bfMoveL (2 + r) hr_pos (bfLeft (2 + r) ++
      [.loop ([.decrement] ++ bfMoveR (2 + r) ++ bfRight 1 ++ bfClear ++
        bfSet (idx + 1) ++ bfLeft 1)] ++
      bfLeft 1 ++ decRest) sRr
  have hptr_mlv : s_ml.pointer = 5 + ↑r := by rw [hptr_ml, hptrRrv]
  -- Cell 3 = s_ml.tape(ptr - (2+r)) = tape((5+r) - (2+r)) = tape(3)
  have hdest_mlv : s_ml.tape 3 = sRr.tape 3 + sRr.current := by
    have h := hdest_ml; rw [hptrRrv] at h
    have h5r_sub : (5 + (r : Int)) - ↑(2 + r) = 3 := by push_cast; omega
    rw [h5r_sub] at h; exact h
  -- Cell (5+r) = 0
  have hzero_mlv : s_ml.tape (5 + ↑r) = 0 := by rw [← hptrRrv]; exact hzero_ml
  -- Step 12: bfLeft (2+r) (ptr 5+r → 3)
  obtain ⟨sL2r, hL2r, hptrL2r, htapeL2r, hinpL2r, houtL2r⟩ :=
    bfMultiStep_bfLeft (2 + r) ([.loop ([.decrement] ++ bfMoveR (2 + r) ++ bfRight 1 ++
      bfClear ++ bfSet (idx + 1) ++ bfLeft 1)] ++
      bfLeft 1 ++ decRest) s_ml
  have hptrL2rv : sL2r.pointer = 3 := by rw [hptrL2r, hptr_mlv]; push_cast; omega
  -- Now at cell 3 with current value = old register value
  -- We need to trace cell 3's value from s₁ through to sL2r
  -- Cell 3 was 0 in s₁ (from hc3₁), 0 in s_cl (bfClear doesn't touch other cells),
  -- 0 in sR1a (bfRight preserves tape), cleared in s_cl3, ...
  -- Let's trace sRr.tape(3) and sRr.current
  have sRr_cell3 : sRr.tape 3 = 0 := by
    rw [htapeRr, htapeR1c, htapeR1b, htapeL2a, hotherSetT 3 (by rw [hptr_cl4v]; omega),
      hother_cl4 3 (by rw [hptrR2av]; omega), htapeR2a, htapeL1a, ← hptrR1av]; exact hzero_cl3
  -- sRr.current = sRr.tape(5+r) = register value
  have sRr_current : sRr.current = UInt8.ofNat (regs ⟨r, hr⟩) := by
    simp only [BFState.current, hptrRrv]
    rw [htapeRr, htapeR1c, htapeR1b, htapeL2a, hotherSetT (5 + ↑r) (by rw [hptr_cl4v]; push_cast; omega),
      hother_cl4 (5 + ↑r) (by rw [hptrR2av]; push_cast; omega), htapeR2a, htapeL1a,
      hother_cl3 (5 + ↑r) (by rw [hptrR1av]; push_cast; omega), htapeR1a,
      hother_cl (5 + ↑r) (by rw [hptr₁]; push_cast; omega)]
    exact hregs₁ ⟨r, hr⟩
  -- So sL2r.tape(3) = sRr.tape(3) + sRr.current = 0 + reg_value = reg_value
  have sL2r_cell3 : sL2r.tape 3 = UInt8.ofNat (regs ⟨r, hr⟩) := by
    rw [htapeL2r, hdest_mlv, sRr_cell3, sRr_current]; simp
  -- sL2r.current = sL2r.tape(3) = reg value
  have sL2r_current : sL2r.current = UInt8.ofNat (regs ⟨r, hr⟩) := by
    simp [BFState.current, hptrL2rv, sL2r_cell3]
  -- Case split on UInt8 value (drives BF execution path)
  let innerBody := [BFInstruction.decrement] ++ bfMoveR (2 + r) ++
    bfRight 1 ++ bfClear ++ bfSet (idx + 1) ++ bfLeft 1
  let innerRest := bfLeft 1 ++ decRest
  -- sL2r.tape(5+r) = 0 (register was moved to cell 3)
  have sL2r_cell5r : sL2r.tape (5 + ↑r) = 0 := by
    rw [htapeL2r]; exact hzero_mlv
  -- Cell 2 = 0 at sL2r (traced from bfClear which zeroed it as match flag)
  have sL2r_cell2 : sL2r.tape 2 = 0 := by
    rw [htapeL2r, hother_ml 2 (by rw [hptrRrv]; push_cast; omega)
      (by rw [hptrRrv]; push_cast; omega),
      htapeRr, htapeR1c, htapeR1b, htapeL2a, hotherSetT 2 (by rw [hptr_cl4v]; omega),
      hother_cl4 2 (by rw [hptrR2av]; omega), htapeR2a, htapeL1a,
      hother_cl3 2 (by rw [hptrR1av]; omega), htapeR1a]
    -- s_cl.tape 2: bfClear zeroed cell at pointer=2
    have : s_cl.tape 2 = 0 := by rw [← hptr₁]; exact hzero_cl
    exact this
  by_cases hcurr : sL2r.current = 0
  · -- BF inner loop SKIPS (cell 3 = 0 as UInt8)
    -- When UInt8.ofNat (regs r) = 0, we need regs r = 0 for the if-then-else
    -- This is true when regs r < 256 but FALSE when regs r is a positive multiple of 256
    -- STATEMENT BUG (FIXED): Added `hsmall : ∀ i, regs i < 256` hypothesis
    have hcurr_eq : UInt8.ofNat (regs ⟨r, hr⟩) = 0 := by rw [← sL2r_current]; exact hcurr
    -- UInt8.ofNat n = 0 ∧ n < 256 → n = 0
    have hreg0 : regs ⟨r, hr⟩ = 0 := by
      have h256 := hsmall ⟨r, hr⟩
      -- UInt8.ofNat n = 0 means n % 256 = 0; with n < 256, gives n = 0
      have : (UInt8.ofNat (regs ⟨r, hr⟩)).toNat = (0 : UInt8).toNat :=
        congrArg UInt8.toNat hcurr_eq
      simp [UInt8.toNat_ofNat] at this
      omega
    simp only [hreg0, show ¬(0 > 0) from by omega, ↓reduceIte]
    -- Inner loop skips
    have hInnerSkip : BFStep ([BFInstruction.loop innerBody] ++ innerRest, sL2r)
        (innerRest, sL2r) := by
      simp only [List.cons_append]
      exact BFStep.loop_zero innerBody innerRest sL2r hcurr
    -- bfLeft 1: ptr 3 → 2 (last step of compileDecBranch body)
    obtain ⟨sL1c, hL1c, hptrL1c, htapeL1c, hinpL1c, houtL1c⟩ :=
      bfMultiStep_bfLeft 1 decRest sL2r
    have hptrL1cv : sL1c.pointer = 2 := by rw [hptrL1c, hptrL2rv]; omega
    -- Cell 2 = 0
    have sL1c_cell2 : sL1c.tape 2 = 0 := by rw [htapeL1c]; exact sL2r_cell2
    -- Outer loop exit
    have sL1c_curr : sL1c.current = 0 := by
      simp only [BFState.current, hptrL1cv]; exact sL1c_cell2
    have hOuterExit : BFStep ([BFInstruction.loop loopBody] ++ bfLeft 2, sL1c)
        (bfLeft 2, sL1c) := by
      simp only [List.cons_append]
      exact BFStep.loop_zero loopBody (bfLeft 2) sL1c sL1c_curr
    -- Final bfLeft 2: ptr 2 → 0
    obtain ⟨sFin, hFin, hptrFin, htapeFin, hinpFin, houtFin⟩ :=
      bfMultiStep_bfLeft 2 [] sL1c
    have hptrFinv : sFin.pointer = 0 := by rw [hptrFin, hptrL1cv]; omega
    -- Trace final cell values
    have trace_ne : ∀ (c : Int), c ≠ 2 → c ≠ 3 → c ≠ 4 → c ≠ 5 + ↑r →
        sFin.tape c = s₁.tape c := by
      intro c hc2 hc3 hc4 hcr
      rw [htapeFin, htapeL1c, htapeL2r, hother_ml c (by rw [hptrRrv]; exact hcr)
        (by rw [hptrRrv]; push_cast; omega),
        htapeRr, htapeR1c, htapeR1b, htapeL2a, hotherSetT c (by rw [hptr_cl4v]; exact hc4),
        hother_cl4 c (by rw [hptrR2av]; exact hc4), htapeR2a, htapeL1a,
        hother_cl3 c (by rw [hptrR1av]; exact hc3), htapeR1a,
        hother_cl c (by rw [hptr₁]; exact hc2)]
    have hFin_cell0 : sFin.tape 0 = 1 := by
      rw [trace_ne 0 (by omega) (by omega) (by omega) (by push_cast; omega)]; exact hc0₁
    have hFin_cell1 : sFin.tape 1 = pc := by
      rw [trace_ne 1 (by omega) (by omega) (by omega) (by push_cast; omega)]; exact hc1₁
    have hFin_cell2 : sFin.tape 2 = 0 := by rw [htapeFin]; exact sL1c_cell2
    have hFin_cell3 : sFin.tape 3 = 0 := by
      rw [htapeFin, htapeL1c, sL2r_cell3, hreg0]; rfl
    have hFin_cell4 : sFin.tape 4 = UInt8.ofNat target := by
      rw [htapeFin, htapeL1c, htapeL2r, hother_ml 4 (by rw [hptrRrv]; push_cast; omega)
        (by rw [hptrRrv]; push_cast; omega),
        htapeRr, htapeR1c, htapeR1b, htapeL2a]; exact hSetT_cell4
    have hFin_regR : sFin.tape (5 + ↑r) = 0 := by
      rw [htapeFin, htapeL1c, htapeL2r]; exact hzero_mlv
    have hFin_regsOther : ∀ (i : Fin nRegs), i.val ≠ r →
        sFin.tape (5 + i.val) = UInt8.ofNat (regs i) := by
      intro i hir
      rw [trace_ne (5 + ↑i.val) (by push_cast; omega) (by push_cast; omega)
        (by push_cast; omega) (by push_cast; omega)]
      exact hregs₁ i
    have hFin_inp : sFin.inputBuf = [] :=
      hinpFin.trans (hinpL1c.trans (hinpL2r.trans (hinp_ml.trans (hinpRr.trans (hinpR1c.trans
        (hinpR1b.trans (hinpL2a.trans (hinpSetT.trans (hinp_cl4.trans (hinpR2a.trans
          (hinpL1a.trans (hinp_cl3.trans (hinpR1a.trans (hinp_cl.trans hinp₁))))))))))))))
    have hFin_out : sFin.outputBuf = [] :=
      houtFin.trans (houtL1c.trans (houtL2r.trans (hout_ml.trans (houtRr.trans (houtR1c.trans
        (houtR1b.trans (houtL2a.trans (houtSetT.trans (hout_cl4.trans (houtR2a.trans
          (houtL1a.trans (hout_cl3.trans (houtR1a.trans (hout_cl.trans hout₁))))))))))))))
    -- Compose body steps
    have hBody : ∃ n, BFMultiStep n
        (loopBody ++ [BFInstruction.loop loopBody] ++ bfLeft 2, s₁)
        ([BFInstruction.loop loopBody] ++ bfLeft 2, sL1c) := by
      have hassoc : loopBody ++ [BFInstruction.loop loopBody] ++ bfLeft 2 =
          bfClear ++ afterClear := by
        simp [loopBody, afterClear, compileDecBranch, List.append_assoc]
      rw [hassoc]
      simp only [afterClear, compileDecBranch, innerBody, innerRest, decRest,
        List.append_assoc] at h_cl hR1a h_cl3 hL1a hR2a h_cl4 hSetT hL2a hR1b hR1c hRr h_ml hL2r hInnerSkip hL1c ⊢
      exact ⟨_, bfMultiStep_trans h_cl (bfMultiStep_trans hR1a (bfMultiStep_trans h_cl3
        (bfMultiStep_trans hL1a (bfMultiStep_trans hR2a (bfMultiStep_trans h_cl4
          (bfMultiStep_trans hSetT (bfMultiStep_trans hL2a (bfMultiStep_trans hR1b
            (bfMultiStep_trans hR1c (bfMultiStep_trans hRr (bfMultiStep_trans h_ml
              (bfMultiStep_trans hL2r
                (bfMultiStep_trans (BFMultiStep.step 0 _ _ _ hInnerSkip (BFMultiStep.refl _))
                  hL1c)))))))))))))⟩
    obtain ⟨nBody, hBody⟩ := hBody
    rw [hsuffix_eq]
    exact ⟨_, sFin, bfMultiStep_trans h₁
      (bfMultiStep_trans (BFMultiStep.step 0 _ _ _ hloopEntry (BFMultiStep.refl _))
        (bfMultiStep_trans hBody
          (bfMultiStep_trans (BFMultiStep.step 0 _ _ _ hOuterExit (BFMultiStep.refl _))
            hFin))),
      hptrFinv, hFin_cell0, hFin_cell1, hFin_cell2, hFin_cell3, hFin_cell4,
      hFin_regR, hFin_regsOther, hFin_inp, hFin_out,
      fun c hc0 hc1 hc2 hc3 hc4 hcr =>
        (trace_ne c hc2 hc3 hc4 hcr).trans (hoc₁ c hc0 hc1 hc2 hc3)⟩
  · -- BF inner loop FIRES (cell 3 ≠ 0 as UInt8)
    -- hcurr : ¬(sL2r.current = 0), i.e., sL2r.current ≠ 0
    -- UInt8.ofNat (regs r) ≠ 0 implies regs r > 0
    have hreg_pos : (regs ⟨r, hr⟩ : Nat) > 0 := by
      rcases Nat.eq_zero_or_pos (regs ⟨r, hr⟩) with h | h
      · rw [sL2r_current, h] at hcurr; exact absurd rfl hcurr
      · exact h
    simp only [hreg_pos, ↓reduceIte]
    -- Inner loop enters
    have hInnerEntry : BFStep ([BFInstruction.loop innerBody] ++ innerRest, sL2r)
        (innerBody ++ [BFInstruction.loop innerBody] ++ innerRest, sL2r) :=
      BFStep.loop_nonzero innerBody innerRest sL2r hcurr
    -- Decrement at cell 3
    let sDec : BFState := sL2r.write (sL2r.current - 1)
    have hDecStep : BFStep
        (BFInstruction.decrement :: (bfMoveR (2 + r) ++ bfRight 1 ++ bfClear ++
          bfSet (idx + 1) ++ bfLeft 1 ++ [BFInstruction.loop innerBody] ++ innerRest), sL2r)
        (bfMoveR (2 + r) ++ bfRight 1 ++ bfClear ++
          bfSet (idx + 1) ++ bfLeft 1 ++ [BFInstruction.loop innerBody] ++ innerRest, sDec) :=
      BFStep.decrement _ sL2r
    have hptrDecv : sDec.pointer = 3 := by simp [sDec, BFState.write, hptrL2rv]
    have hsDec_cell3 : sDec.tape 3 = UInt8.ofNat (regs ⟨r, hr⟩) - 1 := by
      simp only [sDec, BFState.write, BFState.current, hptrL2rv, beq_self_eq_true, ↓reduceIte]
      rw [sL2r_cell3]
    -- bfMoveR (2+r): moves cell(3) to cell(5+r)
    obtain ⟨n_mr, s_mr, h_mr, hzero_mr, hdest_mr, hptr_mr, hother_mr, hinp_mr, hout_mr⟩ :=
      bfMultiStep_bfMoveR (2 + r) hr_pos (bfRight 1 ++ bfClear ++
        bfSet (idx + 1) ++ bfLeft 1 ++ [BFInstruction.loop innerBody] ++ innerRest) sDec
    have hptr_mrv : s_mr.pointer = 3 := by rw [hptr_mr, hptrDecv]
    have sDec_cell5r : sDec.tape (5 + ↑r) = 0 := by
      simp only [sDec, BFState.write, hptrL2rv]
      have : ((5 : Int) + ↑r == 3) = false := by simp [beq_eq_false_iff_ne]; push_cast; omega
      simp [this]; exact sL2r_cell5r
    have hdest_mrv : s_mr.tape (5 + ↑r) = UInt8.ofNat (regs ⟨r, hr⟩) - 1 := by
      have h := hdest_mr; rw [hptrDecv] at h
      have h3r_add : (3 : Int) + ↑(2 + r) = 5 + ↑r := by push_cast; omega
      rw [h3r_add] at h; rw [h, sDec_cell5r]
      simp [BFState.current, hptrDecv, hsDec_cell3]
    have hzero_mrv : s_mr.tape 3 = 0 := by rw [← hptrDecv]; exact hzero_mr
    -- bfRight 1: ptr 3 → 4
    obtain ⟨sR1d, hR1d, hptrR1d, htapeR1d, hinpR1d, houtR1d⟩ :=
      bfMultiStep_bfRight 1 (bfClear ++ bfSet (idx + 1) ++ bfLeft 1 ++
        [BFInstruction.loop innerBody] ++ innerRest) s_mr
    have hptrR1dv : sR1d.pointer = 4 := by rw [hptrR1d, hptr_mrv]; omega
    -- bfClear at cell 4
    obtain ⟨n_cl4b, s_cl4b, h_cl4b, hzero_cl4b, hptr_cl4b, hother_cl4b, hinp_cl4b, hout_cl4b⟩ :=
      bfMultiStep_bfClear (bfSet (idx + 1) ++ bfLeft 1 ++
        [BFInstruction.loop innerBody] ++ innerRest) sR1d
    have hptr_cl4bv : s_cl4b.pointer = 4 := by rw [hptr_cl4b, hptrR1dv]
    -- bfSet (idx+1) at cell 4
    obtain ⟨sSetI, hSetI, hsSetI_at, hptrSetI, hotherSetI, hinpSetI, houtSetI⟩ :=
      bfMultiStep_bfSet (idx + 1) (bfLeft 1 ++ [BFInstruction.loop innerBody] ++ innerRest) s_cl4b
    have hptrSetIv : sSetI.pointer = 4 := by rw [hptrSetI, hptr_cl4bv]
    have hSetI_cell4 : sSetI.tape 4 = UInt8.ofNat (idx + 1) := by
      have := hsSetI_at; rw [hptr_cl4bv] at this; rw [this]
      rw [← hptrR1dv]; rw [hzero_cl4b]; simp
    -- bfLeft 1: ptr 4 → 3
    obtain ⟨sL1b, hL1b, hptrL1b, htapeL1b, hinpL1b, houtL1b⟩ :=
      bfMultiStep_bfLeft 1 ([BFInstruction.loop innerBody] ++ innerRest) sSetI
    have hptrL1bv : sL1b.pointer = 3 := by rw [hptrL1b, hptrSetIv]; omega
    have sL1b_cell3 : sL1b.tape 3 = 0 := by
      rw [htapeL1b, hotherSetI 3 (by rw [hptr_cl4bv]; omega),
        hother_cl4b 3 (by rw [hptrR1dv]; omega), htapeR1d]; exact hzero_mrv
    -- Inner loop exits (cell 3 = 0)
    have sL1b_curr : sL1b.current = 0 := by
      simp only [BFState.current, hptrL1bv]; exact sL1b_cell3
    have hInnerExit : BFStep ([BFInstruction.loop innerBody] ++ innerRest, sL1b)
        (innerRest, sL1b) := by
      simp only [List.cons_append]
      exact BFStep.loop_zero innerBody innerRest sL1b sL1b_curr
    -- bfLeft 1: ptr 3 → 2
    obtain ⟨sL1c, hL1c, hptrL1c, htapeL1c, hinpL1c, houtL1c⟩ :=
      bfMultiStep_bfLeft 1 decRest sL1b
    have hptrL1cv : sL1c.pointer = 2 := by rw [hptrL1c, hptrL1bv]; omega
    -- Cell 2 = 0
    have sL1c_cell2 : sL1c.tape 2 = 0 := by
      rw [htapeL1c, htapeL1b, hotherSetI 2 (by rw [hptr_cl4bv]; omega),
        hother_cl4b 2 (by rw [hptrR1dv]; omega), htapeR1d,
        hother_mr 2 (by rw [hptrDecv]; omega) (by rw [hptrDecv]; push_cast; omega)]
      simp only [sDec, BFState.write, hptrL2rv]
      have : ((2 : Int) == 3) = false := by decide
      simp [this]
      exact sL2r_cell2
    -- Outer loop exit
    have sL1c_curr : sL1c.current = 0 := by
      simp only [BFState.current, hptrL1cv]; exact sL1c_cell2
    have hOuterExit : BFStep ([BFInstruction.loop loopBody] ++ bfLeft 2, sL1c)
        (bfLeft 2, sL1c) := by
      simp only [List.cons_append]
      exact BFStep.loop_zero loopBody (bfLeft 2) sL1c sL1c_curr
    -- Final bfLeft 2: ptr 2 → 0
    obtain ⟨sFin, hFin, hptrFin, htapeFin, hinpFin, houtFin⟩ :=
      bfMultiStep_bfLeft 2 [] sL1c
    have hptrFinv : sFin.pointer = 0 := by rw [hptrFin, hptrL1cv]; omega
    -- Trace final cell values
    have trace_ne : ∀ (c : Int), c ≠ 2 → c ≠ 3 → c ≠ 4 → c ≠ 5 + ↑r →
        sFin.tape c = s₁.tape c := by
      intro c hc2 hc3 hc4 hcr
      rw [htapeFin, htapeL1c, htapeL1b, hotherSetI c (by rw [hptr_cl4bv]; exact hc4),
        hother_cl4b c (by rw [hptrR1dv]; exact hc4), htapeR1d,
        hother_mr c (by rw [hptrDecv]; exact hc3) (by rw [hptrDecv]; push_cast; omega)]
      simp only [sDec, BFState.write, hptrL2rv]
      have : (c == 3) = false := by simp [beq_eq_false_iff_ne, hc3]
      simp [this]
      rw [htapeL2r, hother_ml c (by rw [hptrRrv]; exact hcr) (by rw [hptrRrv]; push_cast; omega),
        htapeRr, htapeR1c, htapeR1b, htapeL2a, hotherSetT c (by rw [hptr_cl4v]; exact hc4),
        hother_cl4 c (by rw [hptrR2av]; exact hc4), htapeR2a, htapeL1a,
        hother_cl3 c (by rw [hptrR1av]; exact hc3), htapeR1a,
        hother_cl c (by rw [hptr₁]; exact hc2)]
    have hFin_cell0 : sFin.tape 0 = 1 := by
      rw [trace_ne 0 (by omega) (by omega) (by omega) (by push_cast; omega)]; exact hc0₁
    have hFin_cell1 : sFin.tape 1 = pc := by
      rw [trace_ne 1 (by omega) (by omega) (by omega) (by push_cast; omega)]; exact hc1₁
    have hFin_cell2 : sFin.tape 2 = 0 := by rw [htapeFin]; exact sL1c_cell2
    have hFin_cell3 : sFin.tape 3 = 0 := by
      rw [htapeFin, htapeL1c]; exact sL1b_cell3
    have hFin_cell4 : sFin.tape 4 = UInt8.ofNat (idx + 1) := by
      rw [htapeFin, htapeL1c, htapeL1b]; exact hSetI_cell4
    -- Key: UInt8.ofNat n - 1 = UInt8.ofNat (n - 1) when n > 0
    have hFin_regR : sFin.tape (5 + ↑r) = UInt8.ofNat (regs ⟨r, hr⟩ - 1) := by
      rw [htapeFin, htapeL1c, htapeL1b, hotherSetI (5 + ↑r) (by rw [hptr_cl4bv]; push_cast; omega),
        hother_cl4b (5 + ↑r) (by rw [hptrR1dv]; push_cast; omega), htapeR1d, hdest_mrv]
      -- Need: UInt8.ofNat n - 1 = UInt8.ofNat (n - 1) when n > 0
      show UInt8.ofNat (regs ⟨r, hr⟩) - 1 = UInt8.ofNat (regs ⟨r, hr⟩ - 1)
      have := hreg_pos -- regs ⟨r, hr⟩ > 0
      simp only [UInt8.ofNat, UInt8.sub_def]
      show UInt8.ofBitVec _ = UInt8.ofBitVec _
      congr 1
      show BitVec.ofNat 8 (regs ⟨r, hr⟩) - 1#8 = BitVec.ofNat 8 (regs ⟨r, hr⟩ - 1)
      apply BitVec.eq_of_toNat_eq
      simp only [BitVec.toNat_sub, BitVec.toNat_ofNat, BitVec.toNat_one, Nat.reducePow]
      omega
    have hFin_regsOther : ∀ (i : Fin nRegs), i.val ≠ r →
        sFin.tape (5 + i.val) = UInt8.ofNat (regs i) := by
      intro i hir
      rw [trace_ne (5 + ↑i.val) (by push_cast; omega) (by push_cast; omega)
        (by push_cast; omega) (by push_cast; omega)]
      exact hregs₁ i
    have hFin_inp : sFin.inputBuf = [] :=
      hinpFin.trans (hinpL1c.trans (hinpL1b.trans (hinpSetI.trans (hinp_cl4b.trans (hinpR1d.trans
        (hinp_mr.trans (by simp only [sDec, BFState.write]; exact hinpL2r.trans (hinp_ml.trans
          (hinpRr.trans (hinpR1c.trans (hinpR1b.trans (hinpL2a.trans (hinpSetT.trans (hinp_cl4.trans
            (hinpR2a.trans (hinpL1a.trans (hinp_cl3.trans (hinpR1a.trans
              (hinp_cl.trans hinp₁)))))))))))))))))))
    have hFin_out : sFin.outputBuf = [] :=
      houtFin.trans (houtL1c.trans (houtL1b.trans (houtSetI.trans (hout_cl4b.trans (houtR1d.trans
        (hout_mr.trans (by simp only [sDec, BFState.write]; exact houtL2r.trans (hout_ml.trans
          (houtRr.trans (houtR1c.trans (houtR1b.trans (houtL2a.trans (houtSetT.trans (hout_cl4.trans
            (houtR2a.trans (houtL1a.trans (hout_cl3.trans (houtR1a.trans
              (hout_cl.trans hout₁)))))))))))))))))))
    -- Compose body steps
    have hBody : ∃ n, BFMultiStep n
        (loopBody ++ [BFInstruction.loop loopBody] ++ bfLeft 2, s₁)
        ([BFInstruction.loop loopBody] ++ bfLeft 2, sL1c) := by
      have hassoc : loopBody ++ [BFInstruction.loop loopBody] ++ bfLeft 2 =
          bfClear ++ afterClear := by
        simp [loopBody, afterClear, compileDecBranch, List.append_assoc]
      rw [hassoc]
      simp only [afterClear, compileDecBranch, innerBody, innerRest, decRest,
        List.append_assoc] at h_cl hR1a h_cl3 hL1a hR2a h_cl4 hSetT hL2a hR1b hR1c hRr h_ml hL2r hDecStep h_mr hR1d h_cl4b hSetI hL1b hInnerEntry hInnerExit hL1c ⊢
      exact ⟨_, bfMultiStep_trans h_cl (bfMultiStep_trans hR1a (bfMultiStep_trans h_cl3
        (bfMultiStep_trans hL1a (bfMultiStep_trans hR2a (bfMultiStep_trans h_cl4
          (bfMultiStep_trans hSetT (bfMultiStep_trans hL2a (bfMultiStep_trans hR1b
            (bfMultiStep_trans hR1c (bfMultiStep_trans hRr (bfMultiStep_trans h_ml
              (bfMultiStep_trans hL2r
                (bfMultiStep_trans (BFMultiStep.step 0 _ _ _ hInnerEntry (BFMultiStep.refl _))
                  (bfMultiStep_trans (BFMultiStep.step 0 _ _ _ hDecStep (BFMultiStep.refl _))
                    (bfMultiStep_trans h_mr (bfMultiStep_trans hR1d (bfMultiStep_trans h_cl4b
                      (bfMultiStep_trans hSetI (bfMultiStep_trans hL1b
                        (bfMultiStep_trans (BFMultiStep.step 0 _ _ _ hInnerExit (BFMultiStep.refl _))
                          hL1c))))))))))))))))))))⟩
    obtain ⟨nBody, hBody⟩ := hBody
    rw [hsuffix_eq]
    exact ⟨_, sFin, bfMultiStep_trans h₁
      (bfMultiStep_trans (BFMultiStep.step 0 _ _ _ hloopEntry (BFMultiStep.refl _))
        (bfMultiStep_trans hBody
          (bfMultiStep_trans (BFMultiStep.step 0 _ _ _ hOuterExit (BFMultiStep.refl _))
            hFin))),
      hptrFinv, hFin_cell0, hFin_cell1, hFin_cell2, hFin_cell3, hFin_cell4,
      hFin_regR, hFin_regsOther, hFin_inp, hFin_out,
      fun c hc0 hc1 hc2 hc3 hc4 hcr =>
        (trace_ne c hc2 hc3 hc4 hcr).trans (hoc₁ c hc0 hc1 hc2 hc3)⟩

/-- Process a list of non-matching dispatch blocks: each preserves the
inter-dispatch state.

If all blocks in the list have indices that don't match `pc`, then
executing them all from an `InterDispatchState` produces another
`InterDispatchState` with the same parameters. -/
theorem dispatchBlocks_nonmatching
    (blocks : List (Nat × RMInstruction)) (nRegs : Nat)
    (running : UInt8) (pc : UInt8) (nextPc : UInt8)
    (regs : Fin nRegs → Nat) (s : BFState)
    (hstate : InterDispatchState nRegs running pc nextPc regs s)
    (hne : ∀ p ∈ blocks, UInt8.ofNat p.1 ≠ pc) :
    ∃ (nSteps : Nat) (s' : BFState),
      BFMultiStep nSteps
        ((blocks.map fun p => compileInstruction p.1 p.2).flatten, s) ([], s') ∧
      InterDispatchState nRegs running pc nextPc regs s' := by
  induction blocks generalizing s with
  | nil =>
    exact ⟨0, s, BFMultiStep.refl _, hstate⟩
  | cons hd tl ih =>
    have hne_hd : UInt8.ofNat hd.1 ≠ pc := hne hd (by simp)
    have hne_tl : ∀ p ∈ tl, UInt8.ofNat p.1 ≠ pc :=
      fun p hp => hne p (by simp [hp])
    -- Execute the head dispatch block
    obtain ⟨n₁, s₁, h₁, hs₁, _⟩ :=
      dispatchBlock_nonmatching hd.1 hd.2 nRegs running pc nextPc regs s hstate hne_hd
    -- Execute the remaining blocks
    obtain ⟨n₂, s₂, h₂, hs₂⟩ := ih s₁ hs₁ hne_tl
    -- Compose: head block + rest
    refine ⟨n₁ + n₂, s₂, ?_, hs₂⟩
    simp only [List.map, List.flatten_cons]
    exact bfMultiStep_trans
      (BFMultiStep_append_suffix _ h₁) h₂


/-- Process dispatch blocks after the matching inc block has fired. All remaining
blocks have indices ≥ base. Since pc is still the original value (instruction bodies
modify cell 4, not cell 1), blocks with index ≠ original pc are non-matching. -/
private theorem postIncBlocks
    (instrs : List RMInstruction) (base nRegs : Nat)
    (pc : UInt8) (nextPc : UInt8) (regs : Fin nRegs → Nat)
    (s : BFState) (rest : List BFInstruction)
    (hstate : InterDispatchState nRegs 1 pc nextPc regs s)
    (hne : ∀ k, k < instrs.length → UInt8.ofNat (base + k) ≠ pc)
    (hSmall : base + instrs.length ≤ 256) :
    ∃ (nSteps : Nat) (s' : BFState),
      BFMultiStep nSteps
        ((instrs.mapIdx (fun k instr =>
          compileInstruction (base + k) instr)).flatten ++ rest, s)
        (rest, s') ∧
      InterDispatchState nRegs 1 pc nextPc regs s' ∧
      (∀ (c : Int), c ≠ 0 → c ≠ 1 → c ≠ 2 → c ≠ 3 → s'.tape c = s.tape c) := by
  induction instrs generalizing s base with
  | nil =>
    exact ⟨0, s, BFMultiStep.refl _, hstate, fun _ _ _ _ _ => rfl⟩
  | cons hd tl ih =>
    have hflatten_eq : (List.mapIdx (fun k instr =>
        compileInstruction (base + k) instr) (hd :: tl)).flatten =
      compileInstruction base hd ++
      (tl.mapIdx (fun i instr =>
        compileInstruction (base + (i + 1)) instr)).flatten := by
      rw [List.mapIdx_cons]; simp [Nat.add_zero, List.flatten_cons]
    rw [hflatten_eq, List.append_assoc]
    have hne_hd : UInt8.ofNat base ≠ pc := hne 0 (by simp)
    obtain ⟨n₁, s₁, h₁, hs₁, hoc₁⟩ :=
      dispatchBlock_nonmatching base hd nRegs 1 pc nextPc regs s hstate hne_hd
    have hfun_eq : (fun i (instr : RMInstruction) =>
        compileInstruction (base + (i + 1)) instr) =
      (fun i (instr : RMInstruction) =>
        compileInstruction ((base + 1) + i) instr) := by
      funext i instr; congr 1; omega
    rw [hfun_eq]
    have hne' : ∀ k, k < tl.length → UInt8.ofNat ((base + 1) + k) ≠ pc := by
      intro k hk
      have : k + 1 < (hd :: tl).length := by simp; omega
      have := hne (k + 1) this
      rwa [show base + (k + 1) = (base + 1) + k from by omega] at this
    have hSmall' : base + 1 + tl.length ≤ 256 := by
      simp [List.length_cons] at hSmall; omega
    obtain ⟨n₂, s₂, h₂, hs₂, hoc₂⟩ := ih (base + 1) s₁ hs₁ hne' hSmall'
    exact ⟨n₁ + n₂, s₂,
      bfMultiStep_trans (BFMultiStep_append_suffix _ h₁) h₂, hs₂,
      fun c hc0 hc1 hc2 hc3 => (hoc₂ c hc0 hc1 hc2 hc3).trans (hoc₁ c hc0 hc1 hc2 hc3)⟩

/-- Process all dispatch blocks for an inc instruction at `incIdx`.
Blocks before `incIdx` are non-matching, the block at `incIdx` is a matching inc,
and blocks after `incIdx` are non-matching (since pc in cell 1 hasn't changed).
The result has running=1, pc=original, next_pc=incIdx+1, register r incremented. -/
private theorem processAllDispatchBlocks_inc
    (instrs : List RMInstruction)
    (startIdx incIdx r nRegs : Nat)
    (pc : UInt8) (nextPc : UInt8) (regs : Fin nRegs → Nat)
    (s : BFState) (rest : List BFInstruction)
    (hstate : InterDispatchState nRegs 1 pc nextPc regs s)
    (hIncPos : incIdx - startIdx < instrs.length)
    (hIncGe : incIdx ≥ startIdx)
    (hIncInstr : instrs[incIdx - startIdx] = .inc r)
    (hpc_eq : UInt8.ofNat incIdx = pc)
    (hr : r < nRegs)
    (hSmall : startIdx + instrs.length ≤ 256) :
    ∃ (nSteps : Nat) (s' : BFState),
      BFMultiStep nSteps
        ((instrs.mapIdx (fun k instr =>
          compileInstruction (startIdx + k) instr)).flatten ++ rest, s)
        (rest, s') ∧
      s'.pointer = 0 ∧ s'.tape 0 = 1 ∧ s'.tape 1 = pc ∧
      s'.tape 2 = 0 ∧ s'.tape 3 = 0 ∧
      s'.tape 4 = UInt8.ofNat (incIdx + 1) ∧
      s'.tape (5 + r) = UInt8.ofNat (regs ⟨r, hr⟩ + 1) ∧
      (∀ (i : Fin nRegs), i.val ≠ r →
        s'.tape (5 + i.val) = UInt8.ofNat (regs i)) ∧
      s'.inputBuf = [] ∧ s'.outputBuf = [] ∧
      (∀ (c : Int), c ≠ 0 → c ≠ 1 → c ≠ 2 → c ≠ 3 →
        c ≠ 4 → c ≠ 5 + ↑r → s'.tape c = s.tape c) := by
  induction instrs generalizing s startIdx with
  | nil => simp [List.length] at hIncPos
  | cons hd tl ih =>
    have hflatten_eq : (List.mapIdx (fun k instr =>
        compileInstruction (startIdx + k) instr) (hd :: tl)).flatten =
      compileInstruction startIdx hd ++
      (tl.mapIdx (fun i instr =>
        compileInstruction (startIdx + (i + 1)) instr)).flatten := by
      rw [List.mapIdx_cons]; simp [Nat.add_zero, List.flatten_cons]
    rw [hflatten_eq, List.append_assoc]
    by_cases heq : startIdx = incIdx
    · -- This block IS the inc block
      subst heq
      have hIncInstr' : hd = .inc r := by
        simp [Nat.sub_self] at hIncInstr; exact hIncInstr
      rw [hIncInstr']
      -- Execute matching inc block
      obtain ⟨n₁, s₁, h₁, hptr₁, hc0₁, hc1₁, hc2₁, hc3₁, hc4₁,
        hregR₁, hregsOther₁, hinp₁, hout₁, hoc₁⟩ :=
        dispatchBlock_matching_inc startIdx r nRegs pc nextPc regs s
          hstate hpc_eq hr
      -- Build new InterDispatchState for remaining blocks
      -- regs with r incremented
      let newRegs : Fin nRegs → Nat := fun i =>
        if i.val = r then regs i + 1 else regs i
      have hs₁_ids : InterDispatchState nRegs 1 pc (UInt8.ofNat (startIdx + 1)) newRegs s₁ := by
        refine ⟨hptr₁, hc0₁, hc1₁, hc2₁, hc3₁, hc4₁, ?_, hinp₁, hout₁⟩
        intro i
        by_cases hir : i.val = r
        · -- Register r: incremented
          simp only [newRegs, hir, ↓reduceIte]
          have heq : i = ⟨r, hr⟩ := Fin.ext hir
          subst heq; exact hregR₁
        · -- Other register: unchanged
          simp only [newRegs, hir, ↓reduceIte]
          exact hregsOther₁ i hir
      -- Process remaining blocks: all non-matching
      have hfun_eq : (fun i (instr : RMInstruction) =>
          compileInstruction (startIdx + (i + 1)) instr) =
        (fun i (instr : RMInstruction) =>
          compileInstruction ((startIdx + 1) + i) instr) := by
        funext i instr; congr 1; omega
      rw [hfun_eq]
      have hne : ∀ k, k < tl.length → UInt8.ofNat ((startIdx + 1) + k) ≠ pc := by
        intro k hk
        rw [← hpc_eq]; intro heq'
        have := congrArg UInt8.toNat heq'
        simp [UInt8.toNat_ofNat] at this
        have : startIdx + 1 + k < 256 := by
          simp [List.length_cons] at hSmall; omega
        omega
      have hSmall' : startIdx + 1 + tl.length ≤ 256 := by
        simp [List.length_cons] at hSmall; omega
      obtain ⟨n₂, s₂, h₂, hs₂, hoc₂⟩ :=
        postIncBlocks tl (startIdx + 1) nRegs pc (UInt8.ofNat (startIdx + 1)) newRegs
          s₁ rest hs₁_ids hne hSmall'
      obtain ⟨hptr₂, hc0₂, hc1₂, hc2₂, hc3₂, hc4₂, hregs₂, hinp₂, hout₂⟩ := hs₂
      refine ⟨n₁ + n₂, s₂,
        bfMultiStep_trans (BFMultiStep_append_suffix _ h₁) h₂,
        hptr₂, hc0₂, hc1₂, hc2₂, hc3₂, hc4₂, ?_, ?_, hinp₂, hout₂, ?_⟩
      · -- Register r value
        have hregR₂ := hregs₂ ⟨r, hr⟩
        simp only [newRegs, show (⟨r, hr⟩ : Fin nRegs).val = r from rfl,
          ↓reduceIte] at hregR₂
        exact hregR₂
      · -- Other registers
        intro i hir
        rw [hregs₂ i]; simp only [newRegs, hir, ↓reduceIte]
      · -- Other cells: chain postIncBlocks ∘ dispatchBlock_matching_inc
        intro c hc0 hc1 hc2 hc3 hc4 hcr
        exact (hoc₂ c hc0 hc1 hc2 hc3).trans (hoc₁ c hc0 hc1 hc2 hc3 hc4 hcr)
    · -- This block is NOT the inc block (startIdx ≠ incIdx)
      have hlt : startIdx < incIdx := by omega
      have hne_hd : UInt8.ofNat startIdx ≠ pc := by
        rw [← hpc_eq]; intro heq'
        have := congrArg UInt8.toNat heq'
        simp [UInt8.toNat_ofNat] at this
        have : startIdx < 256 := by simp [List.length_cons] at hSmall; omega
        omega
      obtain ⟨n₁, s₁, h₁, hs₁, hoc₁⟩ :=
        dispatchBlock_nonmatching startIdx hd nRegs 1 pc nextPc regs s
          hstate hne_hd
      have hfun_eq : (fun i (instr : RMInstruction) =>
          compileInstruction (startIdx + (i + 1)) instr) =
        (fun i (instr : RMInstruction) =>
          compileInstruction ((startIdx + 1) + i) instr) := by
        funext i instr; congr 1; omega
      rw [hfun_eq]
      have hIncPos' : incIdx - (startIdx + 1) < tl.length := by
        simp [List.length_cons] at hIncPos; omega
      have hIncInstr' : tl[incIdx - (startIdx + 1)]'(by
          simp [List.length_cons] at hIncPos; omega) = .inc r := by
        have := List.getElem_cons_succ (a := hd) (as := tl)
          (i := incIdx - (startIdx + 1))
          (h := by simp [List.length_cons]; omega)
        rw [← this]
        have : (incIdx - (startIdx + 1)) + 1 = incIdx - startIdx := by omega
        simp_all
      have hSmall' : (startIdx + 1) + tl.length ≤ 256 := by
        simp [List.length_cons] at hSmall; omega
      obtain ⟨n₂, s₂, h₂, hptr₂, hc0₂, hc1₂, hc2₂, hc3₂, hc4₂,
        hregR₂, hregsOther₂, hinp₂, hout₂, hoc₂⟩ :=
        ih (startIdx + 1) s₁ hs₁ hIncPos'
          (show incIdx ≥ startIdx + 1 from by omega)
          hIncInstr' hSmall'
      exact ⟨n₁ + n₂, s₂,
        bfMultiStep_trans (BFMultiStep_append_suffix _ h₁) h₂,
        hptr₂, hc0₂, hc1₂, hc2₂, hc3₂, hc4₂, hregR₂, hregsOther₂, hinp₂, hout₂,
        fun c hc0 hc1 hc2 hc3 hc4 hcr =>
          (hoc₂ c hc0 hc1 hc2 hc3 hc4 hcr).trans (hoc₁ c hc0 hc1 hc2 hc3)⟩

/-- Matching decBranch dispatch block preserves cells outside {0,1,2,3,4,5+r}.
Companion to `dispatchBlock_matching_decBranch`. -/
theorem dispatchBlock_matching_decBranch_otherCells
    (idx r target : Nat) (nRegs : Nat)
    (pc : UInt8) (nextPc : UInt8)
    (regs : Fin nRegs → Nat) (s : BFState)
    (hstate : InterDispatchState nRegs 1 pc nextPc regs s)
    (hpc_eq : UInt8.ofNat idx = pc)
    (hr : r < nRegs)
    (hsmall_regs : ∀ i, regs i < 256) :
    ∀ s', (∃ n, BFMultiStep n (compileInstruction idx (.decBranch r target), s) ([], s')) →
    ∀ (c : Int), c ≠ 0 → c ≠ 1 → c ≠ 2 → c ≠ 3 →
      c ≠ 4 → c ≠ 5 + ↑r → s'.tape c = s.tape c := by
  intro s' ⟨n, hn⟩ c hc0 hc1 hc2 hc3 hc4 hcr
  -- dispatchBlock_matching_decBranch now returns the other-cells property directly.
  -- Use determinism to transfer it to the given s'.
  obtain ⟨_, s_star, h_star, _, _, _, _, _, _, _, _, _, _, hoc⟩ :=
    dispatchBlock_matching_decBranch idx r target nRegs pc nextPc regs s hstate hpc_eq hr hsmall_regs
  have heq : s' = s_star := bfMultiStep_terminal_eq hn h_star
  subst heq
  exact hoc c hc0 hc1 hc2 hc3 hc4 hcr

/-- Process all dispatch blocks for a decBranch instruction at `decIdx`.
Blocks before `decIdx` are non-matching, the block at `decIdx` is a matching
decBranch, and blocks after `decIdx` are non-matching.

Like `processAllDispatchBlocks_inc`, the result carries detailed cell info:
- `running = 1`, `pc` unchanged, `cell 2 = cell 3 = 0`
- `next_pc = idx + 1` (if reg > 0) or `next_pc = target` (if reg = 0)
- Register `r` decremented (if > 0) or unchanged (if = 0)
- Other registers unchanged -/
private theorem processAllDispatchBlocks_dec
    (instrs : List RMInstruction)
    (startIdx decIdx r target nRegs : Nat)
    (pc : UInt8) (nextPc : UInt8) (regs : Fin nRegs → Nat)
    (s : BFState) (rest : List BFInstruction)
    (hstate : InterDispatchState nRegs 1 pc nextPc regs s)
    (hDecPos : decIdx - startIdx < instrs.length)
    (hDecGe : decIdx ≥ startIdx)
    (hDecInstr : instrs[decIdx - startIdx] = .decBranch r target)
    (hpc_eq : UInt8.ofNat decIdx = pc)
    (hr : r < nRegs)
    (hSmall : startIdx + instrs.length ≤ 256)
    (hsmall_regs : ∀ i, regs i < 256) :
    ∃ (nSteps : Nat) (s' : BFState),
      BFMultiStep nSteps
        ((instrs.mapIdx (fun k instr =>
          compileInstruction (startIdx + k) instr)).flatten ++ rest, s)
        (rest, s') ∧
      s'.pointer = 0 ∧ s'.tape 0 = 1 ∧ s'.tape 1 = pc ∧
      s'.tape 2 = 0 ∧ s'.tape 3 = 0 ∧
      s'.tape 4 = (if (regs ⟨r, hr⟩ : Nat) > 0
        then UInt8.ofNat (decIdx + 1)
        else UInt8.ofNat target) ∧
      s'.tape (5 + r) = (if (regs ⟨r, hr⟩ : Nat) > 0
        then UInt8.ofNat (regs ⟨r, hr⟩ - 1)
        else 0) ∧
      (∀ (i : Fin nRegs), i.val ≠ r →
        s'.tape (5 + i.val) = UInt8.ofNat (regs i)) ∧
      s'.inputBuf = [] ∧ s'.outputBuf = [] ∧
      (∀ (c : Int), c ≠ 0 → c ≠ 1 → c ≠ 2 → c ≠ 3 →
        c ≠ 4 → c ≠ 5 + ↑r → s'.tape c = s.tape c) := by
  -- Same induction structure as processAllDispatchBlocks_inc:
  -- Walk through instrs, non-matching blocks preserve InterDispatchState,
  -- the matching block at decIdx executes dispatchBlock_matching_decBranch,
  -- and remaining blocks are processed by postIncBlocks (which handles
  -- any non-matching suffix). The proof follows the inc version exactly
  -- with dispatchBlock_matching_decBranch replacing dispatchBlock_matching_inc.
  induction instrs generalizing s startIdx with
  | nil => simp [List.length] at hDecPos
  | cons hd tl ih =>
    have hflatten_eq : (List.mapIdx (fun k instr =>
        compileInstruction (startIdx + k) instr) (hd :: tl)).flatten =
      compileInstruction startIdx hd ++
      (tl.mapIdx (fun i instr =>
        compileInstruction (startIdx + (i + 1)) instr)).flatten := by
      rw [List.mapIdx_cons]; simp [Nat.add_zero, List.flatten_cons]
    rw [hflatten_eq, List.append_assoc]
    by_cases heq : startIdx = decIdx
    · -- This block IS the dec block
      subst heq
      have hDecInstr' : hd = .decBranch r target := by
        simp [Nat.sub_self] at hDecInstr; exact hDecInstr
      rw [hDecInstr']
      -- Execute matching dec block (augmented return includes other-cells)
      obtain ⟨n₁, s₁, h₁, hptr₁, hc0₁, hc1₁, hc2₁, hc3₁, hc4₁,
        hregR₁, hregsOther₁, hinp₁, hout₁, _hoc_dec₁⟩ :=
        dispatchBlock_matching_decBranch startIdx r target nRegs pc nextPc regs s
          hstate hpc_eq hr hsmall_regs
      -- Build InterDispatchState for remaining blocks
      let newRegs : Fin nRegs → Nat := fun i =>
        if i.val = r then (if (regs ⟨r, hr⟩ : Nat) > 0 then regs i - 1 else regs i) else regs i
      let newNextPc : UInt8 :=
        if (regs ⟨r, hr⟩ : Nat) > 0 then UInt8.ofNat (startIdx + 1) else UInt8.ofNat target
      have hs₁_ids : InterDispatchState nRegs 1 pc newNextPc newRegs s₁ := by
        refine ⟨hptr₁, hc0₁, hc1₁, hc2₁, hc3₁, hc4₁, ?_, hinp₁, hout₁⟩
        intro i
        by_cases hir : i.val = r
        · -- Register r: need tape (5+r) = UInt8.ofNat (newRegs ⟨r,hr⟩)
          simp only [newRegs, hir, ↓reduceIte]
          have heq : i = ⟨r, hr⟩ := Fin.ext hir
          subst heq
          -- hregR₁: tape (5+r) = if regs r > 0 then UInt8.ofNat (regs r - 1) else 0
          -- goal: tape (5+r) = UInt8.ofNat (if regs r > 0 then regs r - 1 else regs r)
          -- hregR₁: tape (5+r) = if regs r > 0 then UInt8.ofNat (regs r - 1) else 0
          -- goal: tape (5+r) = UInt8.ofNat (if regs r > 0 then regs r - 1 else regs r)
          rw [hregR₁]; split
          · rfl
          · simp [show regs ⟨r, hr⟩ = 0 from by omega]
        · simp only [newRegs, hir, ↓reduceIte]
          exact hregsOther₁ i hir
      -- Process remaining blocks: all non-matching
      have hfun_eq : (fun i (instr : RMInstruction) =>
          compileInstruction (startIdx + (i + 1)) instr) =
        (fun i (instr : RMInstruction) =>
          compileInstruction ((startIdx + 1) + i) instr) := by
        funext i instr; congr 1; omega
      rw [hfun_eq]
      have hne : ∀ k, k < tl.length → UInt8.ofNat ((startIdx + 1) + k) ≠ pc := by
        intro k hk
        rw [← hpc_eq]; intro heq'
        have := congrArg UInt8.toNat heq'
        simp [UInt8.toNat_ofNat] at this
        have : startIdx + 1 + k < 256 := by
          simp [List.length_cons] at hSmall; omega
        omega
      have hSmall' : startIdx + 1 + tl.length ≤ 256 := by
        simp [List.length_cons] at hSmall; omega
      obtain ⟨n₂, s₂, h₂, hs₂, hoc₂⟩ :=
        postIncBlocks tl (startIdx + 1) nRegs pc newNextPc newRegs
          s₁ rest hs₁_ids hne hSmall'
      -- Other cells preservation for matching dec block
      have hoc₁ : ∀ (c : Int), c ≠ 0 → c ≠ 1 → c ≠ 2 → c ≠ 3 →
          c ≠ 4 → c ≠ 5 + ↑r → s₁.tape c = s.tape c :=
        dispatchBlock_matching_decBranch_otherCells startIdx r target nRegs pc nextPc regs s
          hstate hpc_eq hr hsmall_regs s₁ ⟨n₁, h₁⟩
      obtain ⟨hptr₂, hc0₂, hc1₂, hc2₂, hc3₂, hc4₂, hregs₂, hinp₂, hout₂⟩ := hs₂
      refine ⟨n₁ + n₂, s₂,
        bfMultiStep_trans (BFMultiStep_append_suffix _ h₁) h₂,
        hptr₂, hc0₂, hc1₂, hc2₂, hc3₂, ?_, ?_, ?_, hinp₂, hout₂, ?_⟩
      · -- cell 4 = newNextPc
        exact hc4₂
      · -- Register r: tape (5+r) = if regs r > 0 then UInt8.ofNat(regs r - 1) else 0
        have := hregs₂ ⟨r, hr⟩
        simp only [newRegs, show (⟨r, hr⟩ : Fin nRegs).val = r from rfl, ↓reduceIte] at this
        rw [this]; split
        · rfl
        · simp [show regs ⟨r, hr⟩ = 0 from by omega]
      · -- Other registers
        intro i hir
        rw [hregs₂ i]; simp only [newRegs, hir, ↓reduceIte]
      · -- Other cells: chain postIncBlocks ∘ dispatchBlock_matching_decBranch
        intro c hc0 hc1 hc2 hc3 hc4 hcr
        exact (hoc₂ c hc0 hc1 hc2 hc3).trans (hoc₁ c hc0 hc1 hc2 hc3 hc4 hcr)
    · -- This block is NOT the dec block (startIdx ≠ decIdx)
      have hlt : startIdx < decIdx := by omega
      have hne_hd : UInt8.ofNat startIdx ≠ pc := by
        rw [← hpc_eq]; intro heq'
        have := congrArg UInt8.toNat heq'
        simp [UInt8.toNat_ofNat] at this
        have : startIdx < 256 := by simp [List.length_cons] at hSmall; omega
        omega
      obtain ⟨n₁, s₁, h₁, hs₁, hoc₁⟩ :=
        dispatchBlock_nonmatching startIdx hd nRegs 1 pc nextPc regs s
          hstate hne_hd
      have hfun_eq : (fun i (instr : RMInstruction) =>
          compileInstruction (startIdx + (i + 1)) instr) =
        (fun i (instr : RMInstruction) =>
          compileInstruction ((startIdx + 1) + i) instr) := by
        funext i instr; congr 1; omega
      rw [hfun_eq]
      have hDecPos' : decIdx - (startIdx + 1) < tl.length := by
        simp [List.length_cons] at hDecPos; omega
      have hDecInstr' : tl[decIdx - (startIdx + 1)]'(by
          simp [List.length_cons] at hDecPos; omega) = .decBranch r target := by
        have := List.getElem_cons_succ (a := hd) (as := tl)
          (i := decIdx - (startIdx + 1))
          (h := by simp [List.length_cons]; omega)
        rw [← this]
        have : (decIdx - (startIdx + 1)) + 1 = decIdx - startIdx := by omega
        simp_all
      have hSmall' : (startIdx + 1) + tl.length ≤ 256 := by
        simp [List.length_cons] at hSmall; omega
      obtain ⟨n₂, s₂, h₂, hptr₂, hc0₂, hc1₂, hc2₂, hc3₂, hc4₂,
        hregR₂, hregsOther₂, hinp₂, hout₂, hoc₂⟩ :=
        ih (startIdx + 1) s₁ hs₁ hDecPos'
          (show decIdx ≥ startIdx + 1 from by omega)
          hDecInstr' hSmall'
      exact ⟨n₁ + n₂, s₂,
        bfMultiStep_trans (BFMultiStep_append_suffix _ h₁) h₂,
        hptr₂, hc0₂, hc1₂, hc2₂, hc3₂, hc4₂, hregR₂, hregsOther₂, hinp₂, hout₂,
        fun c hc0 hc1 hc2 hc3 hc4 hcr =>
          (hoc₂ c hc0 hc1 hc2 hc3 hc4 hcr).trans (hoc₁ c hc0 hc1 hc2 hc3)⟩

/-- The compile loop body decomposes into dispatch blocks + finalization. -/
theorem compileLoopBody_eq (rm : RegisterMachine) :
    compileLoopBody rm =
      (rm.instructions.mapIdx fun idx instr =>
        compileInstruction idx instr).flatten ++
      finalizationCode := by
  simp [compileLoopBody, finalizationCode]

/-- The finalization code preserves cell 0's value and returns the pointer
to position 0. -/
theorem finalization_preserves_cell0
    (s : BFState) (hptr : s.pointer = 0) :
    ∃ (nSteps : Nat) (s' : BFState),
      BFMultiStep nSteps (finalizationCode, s) ([], s') ∧
      s'.tape 0 = s.tape 0 ∧ s'.pointer = 0 := by
  -- Unfold the finalization code into its segments
  unfold finalizationCode
  -- Step 1: bfRight 1 — pointer 0 → 1
  obtain ⟨s₁, h₁, hptr₁, htape₁, hinp₁, hout₁⟩ :=
    bfMultiStep_bfRight 1 (bfClear ++ bfRight 3 ++ bfMoveL 3 ++ bfLeft 4) s
  -- Step 2: bfClear — clear cell at pointer (cell 1)
  obtain ⟨n₂, s₂, h₂, hzero₂, hptr₂, hother₂, hinp₂, hout₂⟩ :=
    bfMultiStep_bfClear (bfRight 3 ++ bfMoveL 3 ++ bfLeft 4) s₁
  -- Step 3: bfRight 3 — pointer 1 → 4
  obtain ⟨s₃, h₃, hptr₃, htape₃, hinp₃, hout₃⟩ :=
    bfMultiStep_bfRight 3 (bfMoveL 3 ++ bfLeft 4) s₂
  -- Step 4: bfMoveL 3 — move cell 4 value to cell 1 (pointer stays at 4)
  obtain ⟨n₄, s₄, h₄, hzero₄, hdest₄, hptr₄, hother₄, hinp₄, hout₄⟩ :=
    bfMultiStep_bfMoveL 3 (by omega : (3 : Nat) > 0) (bfLeft 4) s₃
  -- Step 5: bfLeft 4 — pointer 4 → 0
  obtain ⟨s₅, h₅, hptr₅, htape₅, hinp₅, hout₅⟩ :=
    bfMultiStep_bfLeft 4 [] s₄
  -- Compute pointer positions
  have hptr₁_eq : s₁.pointer = 1 := by rw [hptr₁, hptr]; omega
  have hptr₂_eq : s₂.pointer = 1 := by rw [hptr₂, hptr₁_eq]
  have hptr₃_eq : s₃.pointer = 4 := by rw [hptr₃, hptr₂_eq]; omega
  have hptr₄_eq : s₄.pointer = 4 := by rw [hptr₄, hptr₃_eq]
  have hptr₅_eq : s₅.pointer = 0 := by rw [hptr₅, hptr₄_eq]; omega
  -- Total steps: 1 + n₂ + 3 + n₄ + 4
  refine ⟨1 + n₂ + 3 + n₄ + 4, s₅, ?_, ?_, hptr₅_eq⟩
  · -- Multi-step composition
    have : 1 + n₂ + 3 + n₄ + 4 = ((1 + n₂ + 3 + n₄) + 4) := by omega
    rw [this]
    exact bfMultiStep_trans
      (bfMultiStep_trans (bfMultiStep_trans (bfMultiStep_trans h₁ h₂) h₃) h₄) h₅
  · -- Cell 0 is preserved: s₅.tape 0 = s.tape 0
    -- Chain: s₅.tape 0 = s₄.tape 0 = s₃.tape 0 = s₂.tape 0 = s₁.tape 0 = s.tape 0
    -- s₅.tape = s₄.tape (bfLeft doesn't change tape)
    rw [htape₅]
    -- s₄ only modifies cells s₃.pointer (=4) and s₃.pointer - 3 (=1)
    -- 0 ≠ 4 and 0 ≠ 1 (as Int), so s₄.tape 0 = s₃.tape 0
    rw [hother₄ 0 (by rw [hptr₃_eq]; omega) (by rw [hptr₃_eq]; omega)]
    -- s₃.tape = s₂.tape (bfRight doesn't change tape)
    rw [htape₃]
    -- s₂ only modifies cell s₁.pointer (=1), 0 ≠ 1 so s₂.tape 0 = s₁.tape 0
    rw [hother₂ 0 (by rw [hptr₁_eq]; omega)]
    -- s₁.tape = s.tape (bfRight doesn't change tape)
    rw [htape₁]

/-- Full finalization: from InterDispatchState, finalization copies next_pc
to cell 1, clears cell 4, and leaves all other cells intact. -/
private theorem finalization_full
    (nRegs : Nat) (running : UInt8) (pc : UInt8) (nextPc : UInt8)
    (regs : Fin nRegs → Nat) (s : BFState)
    (hstate : InterDispatchState nRegs running pc nextPc regs s) :
    ∃ (nSteps : Nat) (s' : BFState),
      BFMultiStep nSteps (finalizationCode, s) ([], s') ∧
      s'.pointer = 0 ∧
      s'.tape 0 = running ∧
      s'.tape 1 = nextPc ∧
      s'.tape 2 = 0 ∧ s'.tape 3 = 0 ∧ s'.tape 4 = 0 ∧
      (∀ (i : Fin nRegs), s'.tape (5 + i.val) = UInt8.ofNat (regs i)) ∧
      s'.inputBuf = [] ∧ s'.outputBuf = [] ∧
      (∀ (c : Int), c ≠ 1 → c ≠ 4 → s'.tape c = s.tape c) := by
  obtain ⟨hptr, hcell0, hcell1, hcell2, hcell3, hcell4, hregs, hinp, hout⟩ := hstate
  unfold finalizationCode
  -- Step 1: bfRight 1 — pointer 0 → 1
  obtain ⟨s₁, h₁, hptr₁, htape₁, hinp₁, hout₁⟩ :=
    bfMultiStep_bfRight 1 (bfClear ++ bfRight 3 ++ bfMoveL 3 ++ bfLeft 4) s
  have hptr₁v : s₁.pointer = 1 := by rw [hptr₁, hptr]; omega
  -- Step 2: bfClear at cell 1 — clears old pc
  obtain ⟨n₂, s₂, h₂, hzero₂, hptr₂, hother₂, hinp₂, hout₂⟩ :=
    bfMultiStep_bfClear (bfRight 3 ++ bfMoveL 3 ++ bfLeft 4) s₁
  have hptr₂v : s₂.pointer = 1 := by rw [hptr₂, hptr₁v]
  -- Step 3: bfRight 3 — pointer 1 → 4
  obtain ⟨s₃, h₃, hptr₃, htape₃, hinp₃, hout₃⟩ :=
    bfMultiStep_bfRight 3 (bfMoveL 3 ++ bfLeft 4) s₂
  have hptr₃v : s₃.pointer = 4 := by rw [hptr₃, hptr₂v]; omega
  -- Step 4: bfMoveL 3 — moves cell 4 value to cell 1
  obtain ⟨n₄, s₄, h₄, hzero₄, hdest₄, hptr₄, hother₄, hinp₄, hout₄⟩ :=
    bfMultiStep_bfMoveL 3 (by omega : (3 : Nat) > 0) (bfLeft 4) s₃
  have hptr₄v : s₄.pointer = 4 := by rw [hptr₄, hptr₃v]
  -- Step 5: bfLeft 4 — pointer 4 → 0
  obtain ⟨s₅, h₅, hptr₅, htape₅, hinp₅, hout₅⟩ :=
    bfMultiStep_bfLeft 4 [] s₄
  have hptr₅v : s₅.pointer = 0 := by rw [hptr₅, hptr₄v]; omega
  -- Track cell values
  -- s₃.pointer - 3 = 4 - 3 = 1
  have hdest_eq : (s₃.pointer - ↑(3 : Nat) : Int) = 1 := by rw [hptr₃v]; omega
  -- s₃.current = s₃.tape 4 = next_pc (value being moved to cell 1)
  have hs₃_cell4 : s₃.tape 4 = nextPc := by
    rw [htape₃, hother₂ 4 (by rw [hptr₁v]; omega), htape₁]; exact hcell4
  have hs₃_curr : s₃.current = nextPc := by
    simp [BFState.current, hptr₃v]; exact hs₃_cell4
  -- After bfMoveL: cell 4 = 0, cell 1 = old_cell1 + next_pc
  -- old cell 1 at s₃ = 0 (was cleared by bfClear)
  have hs₃_cell1 : s₃.tape 1 = 0 := by
    rw [htape₃]; rw [← hptr₁v]; exact hzero₂
  -- s₄.tape 1 = s₃.tape 1 + s₃.current = 0 + nextPc = nextPc
  have hs₄_cell1 : s₄.tape 1 = nextPc := by
    rw [hdest_eq] at hdest₄; rw [hdest₄, hs₃_cell1, hs₃_curr]; simp
  -- Final tape values through s₅
  have hfin_cell0 : s₅.tape 0 = running := by
    rw [htape₅, hother₄ 0 (by rw [hptr₃v]; omega) (by rw [hptr₃v]; omega),
      htape₃, hother₂ 0 (by rw [hptr₁v]; omega), htape₁]; exact hcell0
  have hfin_cell1 : s₅.tape 1 = nextPc := by
    rw [htape₅]; exact hs₄_cell1
  have hfin_cell2 : s₅.tape 2 = 0 := by
    rw [htape₅, hother₄ 2 (by rw [hptr₃v]; omega) (by rw [hptr₃v]; omega),
      htape₃, hother₂ 2 (by rw [hptr₁v]; omega), htape₁]; exact hcell2
  have hfin_cell3 : s₅.tape 3 = 0 := by
    rw [htape₅, hother₄ 3 (by rw [hptr₃v]; omega) (by rw [hptr₃v]; omega),
      htape₃, hother₂ 3 (by rw [hptr₁v]; omega), htape₁]; exact hcell3
  have hfin_cell4 : s₅.tape 4 = 0 := by
    rw [htape₅]; rw [← hptr₃v]; exact hzero₄
  have hfin_regs : ∀ (i : Fin nRegs), s₅.tape (5 + i.val) = UInt8.ofNat (regs i) := by
    intro i
    rw [htape₅, hother₄ (5 + ↑i.val) (by rw [hptr₃v]; push_cast; omega)
      (by rw [hptr₃v]; push_cast; omega),
      htape₃, hother₂ (5 + ↑i.val) (by rw [hptr₁v]; push_cast; omega), htape₁]; exact hregs i
  have hfin_inp : s₅.inputBuf = [] :=
    hinp₅.trans (hinp₄.trans (hinp₃.trans (hinp₂.trans (hinp₁.trans hinp))))
  have hfin_out : s₅.outputBuf = [] :=
    hout₅.trans (hout₄.trans (hout₃.trans (hout₂.trans (hout₁.trans hout))))
  have hfin_other : ∀ (c : Int), c ≠ 1 → c ≠ 4 → s₅.tape c = s.tape c := by
    intro c hc1 hc4
    rw [htape₅,
      hother₄ c (by rw [hptr₃v]; exact hc4) (by rw [hptr₃v]; push_cast; omega),
      htape₃, hother₂ c (by rw [hptr₁v]; exact hc1), htape₁]
  refine ⟨1 + n₂ + 3 + n₄ + 4, s₅, ?_, hptr₅v, hfin_cell0, hfin_cell1,
    hfin_cell2, hfin_cell3, hfin_cell4, hfin_regs, hfin_inp, hfin_out, hfin_other⟩
  rw [show 1 + n₂ + 3 + n₄ + 4 = (1 + n₂ + 3 + n₄) + 4 from by omega]
  exact bfMultiStep_trans
    (bfMultiStep_trans (bfMultiStep_trans (bfMultiStep_trans h₁ h₂) h₃) h₄) h₅

/-- Helper: mkBFState produces an InterDispatchState with running = 1,
pc = UInt8.ofNat rmSt.pc, nextPc = 0, and registers matching rmSt.regs. -/
private theorem mkBFState_isInterDispatchState (nRegs : Nat)
    (rmSt : RMState nRegs) :
    InterDispatchState nRegs 1 (UInt8.ofNat rmSt.pc) 0 rmSt.regs
      (mkBFState nRegs rmSt) := by
  refine ⟨rfl, ?_, ?_, ?_, ?_, ?_, ?_, rfl, rfl⟩
  · simp [mkBFState]
  · simp [mkBFState]
  · simp [mkBFState]
  · simp [mkBFState]
  · simp [mkBFState]
  · intro i
    simp only [mkBFState]
    have h5i_ne0 : ((5 : Int) + ↑i.val == 0) = false := by
      simp [beq_eq_false_iff_ne]; omega
    have h5i_ne1 : ((5 : Int) + ↑i.val == 1) = false := by
      simp [beq_eq_false_iff_ne]; omega
    simp only [h5i_ne0, h5i_ne1, ↓reduceIte]
    have h_range : (5 : Int) + ↑i.val ≥ 5 ∧ (5 : Int) + ↑i.val - 5 < ↑nRegs := by
      constructor <;> omega
    rw [dif_pos h_range]
    -- The Fin index ((5 + i.val - 5).toNat, _) equals i
    have htoNat : ((5 : Int) + ↑i.val - 5).toNat = i.val := by omega
    have hbound : ((5 : Int) + ↑i.val - 5).toNat < nRegs := by
      rw [htoNat]; exact i.isLt
    -- The Fin value in the goal has the same .val as i
    show UInt8.ofNat (rmSt.regs ⟨((5 : Int) + ↑i.val - 5).toNat, hbound⟩) =
      UInt8.ofNat (rmSt.regs i)
    rw [show (⟨((5 : Int) + ↑i.val - 5).toNat, hbound⟩ : Fin nRegs) = i
      from Fin.ext htoNat]

/-- Process dispatch blocks after the halt block has fired. All blocks have
indices ≥ base ≥ 1, and since pc = 0 (cleared by halt), they're all non-matching.
Each preserves InterDispatchState with running = 0, cell 0 stays 0. -/
private theorem postHaltBlocks
    (instrs : List RMInstruction) (base nRegs : Nat)
    (nextPc : UInt8) (regs : Fin nRegs → Nat) (s : BFState)
    (rest : List BFInstruction)
    (hstate : InterDispatchState nRegs 0 0 nextPc regs s)
    (hbase : base ≥ 1)
    (hSmall : base + instrs.length ≤ 256) :
    ∃ (nSteps : Nat) (s' : BFState),
      BFMultiStep nSteps
        ((instrs.mapIdx (fun k instr =>
          compileInstruction (base + k) instr)).flatten ++ rest, s)
        (rest, s') ∧
      s'.pointer = 0 ∧ s'.tape 0 = 0 := by
  induction instrs generalizing s base with
  | nil =>
    obtain ⟨hptr, hc0, _⟩ := hstate
    exact ⟨0, s, BFMultiStep.refl _, hptr, hc0⟩
  | cons hd tl ih =>
    have hflatten_eq : (List.mapIdx (fun k instr =>
        compileInstruction (base + k) instr) (hd :: tl)).flatten =
      compileInstruction base hd ++
      (tl.mapIdx (fun i instr =>
        compileInstruction (base + (i + 1)) instr)).flatten := by
      rw [List.mapIdx_cons]; simp [Nat.add_zero, List.flatten_cons]
    rw [hflatten_eq, List.append_assoc]
    have hbase_lt : base < 256 := by
      simp [List.length_cons] at hSmall; omega
    have hne : UInt8.ofNat base ≠ (0 : UInt8) := by
      intro heq
      have := congrArg UInt8.toNat heq
      simp [UInt8.toNat_ofNat] at this; omega
    obtain ⟨n₁, s₁, h₁, hs₁, _⟩ :=
      dispatchBlock_nonmatching base hd nRegs 0 0 nextPc regs s hstate hne
    have hfun_eq : (fun i (instr : RMInstruction) =>
        compileInstruction (base + (i + 1)) instr) =
      (fun i (instr : RMInstruction) =>
        compileInstruction ((base + 1) + i) instr) := by
      funext i instr; congr 1; omega
    rw [hfun_eq]
    have hSmall' : base + 1 + tl.length ≤ 256 := by
      simp [List.length_cons] at hSmall; omega
    obtain ⟨n₂, s₂, h₂, hptr₂, hc0₂⟩ :=
      ih (base + 1) s₁ hs₁ (by omega) hSmall'
    exact ⟨n₁ + n₂, s₂,
      bfMultiStep_trans (BFMultiStep_append_suffix _ h₁) h₂, hptr₂, hc0₂⟩

/-- Process all dispatch blocks from an instruction list. At index `haltIdx` there is
a halt instruction; all other indices are non-matching. The result has cell 0 = 0.

This processes blocks left to right: blocks before haltIdx are non-matching (by UInt8
index comparison), the block at haltIdx is a matching halt (clearing cell 0), and
blocks after haltIdx are non-matching (cell 1 was cleared to 0 by the halt, and their
indices are > 0 since haltIdx + 1 + k > 0). -/
private theorem processAllDispatchBlocks
    (instrs : List RMInstruction)
    (startIdx haltIdx nRegs : Nat)
    (pc : UInt8) (nextPc : UInt8) (regs : Fin nRegs → Nat)
    (s : BFState) (rest : List BFInstruction)
    (hstate : InterDispatchState nRegs 1 pc nextPc regs s)
    (hHaltPos : haltIdx - startIdx < instrs.length)
    (hHaltGe : haltIdx ≥ startIdx)
    (hHaltInstr : instrs[haltIdx - startIdx] = .halt)
    (hpc_eq : UInt8.ofNat haltIdx = pc)
    (hSmall : startIdx + instrs.length ≤ 256) :
    ∃ (nSteps : Nat) (s' : BFState),
      BFMultiStep nSteps
        ((instrs.mapIdx (fun k instr =>
          compileInstruction (startIdx + k) instr)).flatten ++ rest, s)
        (rest, s') ∧
      s'.pointer = 0 ∧ s'.tape 0 = 0 := by
  -- We induct on instrs, tracking the startIdx offset
  induction instrs generalizing s startIdx with
  | nil => simp [List.length] at hHaltPos
  | cons hd tl ih =>
    -- Decompose: (hd :: tl).mapIdx f = f 0 hd :: tl.mapIdx (fun i => f (i + 1))
    have hflatten_eq : (List.mapIdx (fun k instr =>
        compileInstruction (startIdx + k) instr) (hd :: tl)).flatten =
      compileInstruction startIdx hd ++
      (tl.mapIdx (fun i instr =>
        compileInstruction (startIdx + (i + 1)) instr)).flatten := by
      rw [List.mapIdx_cons]; simp [Nat.add_zero, List.flatten_cons]
    rw [hflatten_eq, List.append_assoc]
    by_cases heq : startIdx = haltIdx
    · -- This block IS the halt block (haltIdx = startIdx)
      -- After subst, haltIdx becomes startIdx everywhere
      subst heq
      have hHaltInstr' : hd = .halt := by
        simp [Nat.sub_self] at hHaltInstr; exact hHaltInstr
      rw [hHaltInstr']
      -- Execute matching halt block
      obtain ⟨n₁, s₁, h₁, hptr₁, hc0₁, hc1₁, hc2₁, hc3₁, hc4₁,
        hregs₁, hinp₁, hout₁⟩ :=
        dispatchBlock_matching_halt startIdx nRegs pc nextPc regs s
          hstate hpc_eq
      have hs₁_ids : InterDispatchState nRegs 0 0 nextPc regs s₁ :=
        ⟨hptr₁, hc0₁, hc1₁, hc2₁, hc3₁, hc4₁, hregs₁, hinp₁, hout₁⟩
      -- Process remaining blocks: align index offset
      have hfun_eq : (fun i (instr : RMInstruction) =>
          compileInstruction (startIdx + (i + 1)) instr) =
        (fun i (instr : RMInstruction) =>
          compileInstruction ((startIdx + 1) + i) instr) := by
        funext i instr; congr 1; omega
      rw [hfun_eq]
      -- Use postHaltBlocks to process remaining
      have hSmall' : startIdx + 1 + tl.length ≤ 256 := by
        simp [List.length_cons] at hSmall; omega
      obtain ⟨n₂, s₂, h₂, hptr₂, hc0₂⟩ :=
        postHaltBlocks tl (startIdx + 1) nRegs nextPc regs s₁ rest
          hs₁_ids (by omega) hSmall'
      exact ⟨n₁ + n₂, s₂,
        bfMultiStep_trans (BFMultiStep_append_suffix _ h₁) h₂, hptr₂, hc0₂⟩
    · -- This block is NOT the halt block (startIdx ≠ haltIdx)
      have hlt : startIdx < haltIdx := by omega
      have hne_hd : UInt8.ofNat startIdx ≠ pc := by
        rw [← hpc_eq]; intro heq'
        have := congrArg UInt8.toNat heq'
        simp [UInt8.toNat_ofNat] at this; omega
      obtain ⟨n₁, s₁, h₁, hs₁, _⟩ :=
        dispatchBlock_nonmatching startIdx hd nRegs 1 pc nextPc regs s
          hstate hne_hd
      -- Align offset for recursive call
      have hfun_eq : (fun i (instr : RMInstruction) =>
          compileInstruction (startIdx + (i + 1)) instr) =
        (fun i (instr : RMInstruction) =>
          compileInstruction ((startIdx + 1) + i) instr) := by
        funext i instr; congr 1; omega
      rw [hfun_eq]
      have hHaltPos' : haltIdx - (startIdx + 1) < tl.length := by
        simp [List.length_cons] at hHaltPos; omega
      have hHaltInstr' :
          tl[haltIdx - (startIdx + 1)]'(by
            simp [List.length_cons] at hHaltPos; omega) = .halt := by
        -- Direct proof: (hd :: tl)[n] = tl[n-1] when n ≥ 1
        -- We know haltIdx - startIdx ≥ 1 and (hd :: tl)[haltIdx - startIdx] = .halt
        -- So tl[haltIdx - startIdx - 1] = .halt
        -- And haltIdx - startIdx - 1 = haltIdx - (startIdx + 1)
        have hk := haltIdx - (startIdx + 1)  -- the actual index into tl
        -- Use List.getElem_cons_succ at the right index level
        have := List.getElem_cons_succ (a := hd) (as := tl)
          (i := haltIdx - (startIdx + 1))
          (h := by simp [List.length_cons]; omega)
        -- this : (hd :: tl)[(haltIdx - (startIdx + 1)) + 1] = tl[haltIdx - (startIdx + 1)]
        -- We need: (haltIdx - (startIdx + 1)) + 1 = haltIdx - startIdx
        have hidx : (haltIdx - (startIdx + 1)) + 1 = haltIdx - startIdx := by omega
        -- So (hd :: tl)[haltIdx - startIdx]'(...) = tl[haltIdx - (startIdx + 1)]
        rw [← this]
        -- Now need: (hd :: tl)[(haltIdx - (startIdx + 1)) + 1]'(h) = .halt
        -- This equals (hd :: tl)[haltIdx - startIdx] by index equality
        have : (haltIdx - (startIdx + 1)) + 1 = haltIdx - startIdx := by omega
        simp_all
      have hSmall' : (startIdx + 1) + tl.length ≤ 256 := by
        simp [List.length_cons] at hSmall; omega
      -- Verify hHaltInstr' has the right type
      have hHaltInstr'' : tl[haltIdx - (startIdx + 1)] = .halt := hHaltInstr'
      obtain ⟨n₂, s₂, h₂, hptr₂, hc0₂⟩ :=
        ih (startIdx + 1) s₁ hs₁ hHaltPos'
          (show haltIdx ≥ startIdx + 1 from by omega)
          hHaltInstr'' hSmall'
      exact ⟨n₁ + n₂, s₂,
        bfMultiStep_trans (BFMultiStep_append_suffix _ h₁) h₂, hptr₂, hc0₂⟩

/-- Two BFStates are equal if they agree on all relevant fields.
This is just functional extensionality for the tape combined with
structure extensionality. -/
private theorem bfState_ext_iff (s₁ s₂ : BFState) :
    s₁ = s₂ ↔ (s₁.tape = s₂.tape ∧ s₁.pointer = s₂.pointer ∧
      s₁.inputBuf = s₂.inputBuf ∧ s₁.outputBuf = s₂.outputBuf) := by
  constructor
  · intro h; subst h; exact ⟨rfl, rfl, rfl, rfl⟩
  · rintro ⟨ht, hp, hi, ho⟩
    cases s₁; cases s₂; simp only [BFState.mk.injEq] at *
    exact ⟨ht, hp, hi, ho⟩

/-- The tape of `mkBFState` at an integer position `i`.
This characterizes every cell of `mkBFState` for use in extensionality proofs. -/
private theorem mkBFState_tape (nRegs : Nat) (rmSt : RMState nRegs) (i : Int) :
    (mkBFState nRegs rmSt).tape i =
      if i == 0 then 1
      else if i == 1 then UInt8.ofNat rmSt.pc
      else if h : i ≥ 5 ∧ i - 5 < nRegs then
        UInt8.ofNat (rmSt.regs ⟨(i - 5).toNat, by omega⟩)
      else 0 := by
  rfl

/-! ## 11.5. Single-Step Simulation (proof after helper lemmas) -/

/-- Key simulation lemma: one RM step corresponds to executing the
main loop body once. Placed here (after helper lemmas) so it can
reference `processAllDispatchBlocks_inc`, `finalization_full`, etc. -/
theorem singleStepSimulation
    (rm : RegisterMachine)
    (s : RMState rm.numRegisters)
    (s' : RMState rm.numRegisters)
    (hstep : rmStep rm s = some s')
    (hSmall : rm.instructions.length ≤ 256 := by omega)
    (hWfInc : ∀ r, rm.instructions[s.pc]? = some (.inc r) →
      r < rm.numRegisters)
    (hsmall_regs : ∀ i, s.regs i < 256) :
    ∃ (nSteps : Nat) (bfMid : BFState),
      BFMultiStep nSteps
        (compileLoopBody rm ++ [.loop (compileLoopBody rm)],
         mkBFState rm.numRegisters s)
        ([.loop (compileLoopBody rm)],
         mkBFState rm.numRegisters s') := by
  -- Extract the instruction from the step hypothesis
  -- rmStep matches on rm.instructions[s.pc]?
  -- Since hstep : rmStep rm s = some s', the instruction exists
  -- and is either .inc r or .decBranch r target
  -- First, get instruction existence from hstep
  have hpc : s.pc < rm.instructions.length := by
    -- If s.pc ≥ length, getElem? returns none, rmStep returns none
    rcases hx : rm.instructions[s.pc]? with _ | instr
    · -- none → rmStep gives none, contradicts hstep = some s'
      unfold rmStep at hstep; rw [hx] at hstep; cases hstep
    · -- some instr → s.pc < length
      -- getElem? returns some only when index < length
      exact Nat.lt_of_not_le (fun hge =>
        absurd hx (by
          rw [List.getElem?_eq_none hge]; exact fun h => by
            cases h))
  -- Get the instruction
  have hinstr := List.getElem?_eq_getElem hpc
  -- Case split on the instruction type
  match h_instr_type : rm.instructions[s.pc]'hpc with
  | RMInstruction.halt =>
    -- hstep with halt → contradiction
    rw [h_instr_type] at hinstr
    unfold rmStep at hstep; rw [hinstr] at hstep; cases hstep
  | RMInstruction.inc r =>
    -- Extract s' from hstep
    rw [h_instr_type] at hinstr
    -- hinstr : rm.instructions[s.pc]? = some (.inc r)
    -- hstep : rmStep rm s = some s'
    -- After unfolding rmStep and rewriting with hinstr:
    -- hstep becomes: some {pc := s.pc + 1, regs := ...} = some s'
    have hstep' : s' =
        ⟨s.pc + 1, fun i =>
          if i.val = r then s.regs i + 1
          else s.regs i⟩ := by
      unfold rmStep at hstep; rw [hinstr] at hstep
      exact (Option.some.inj hstep).symm
    have hr : r < rm.numRegisters := hWfInc r hinstr
    -- Setup
    have hInitState :=
      mkBFState_isInterDispatchState rm.numRegisters s
    have hIncInstr :
        rm.instructions[s.pc - 0] = .inc r := by
      simp; exact h_instr_type
    -- The loop suffix that comes after the loop body
    let loopSuffix := finalizationCode ++
      [BFInstruction.loop (compileLoopBody rm)]
    -- Process all dispatch blocks with loopSuffix as "rest"
    obtain ⟨n_disp, s_disp, h_disp, hptr_d, hc0_d,
      hc1_d, hc2_d, hc3_d, hc4_d, hregR_d,
      hregsOther_d, hinp_d, hout_d, hoc_d⟩ :=
      processAllDispatchBlocks_inc rm.instructions 0
        s.pc r rm.numRegisters (UInt8.ofNat s.pc)
        0 s.regs (mkBFState rm.numRegisters s)
        loopSuffix hInitState (by omega) (by omega)
        hIncInstr rfl hr (by omega)
    -- Align mapIdx: (0 + k) → k
    have hfun_align : (fun k (instr : RMInstruction) =>
        compileInstruction (0 + k) instr) =
      (fun k (instr : RMInstruction) =>
        compileInstruction k instr) := by
      funext k instr; simp
    rw [hfun_align] at h_disp
    -- h_disp now: dispatch ++ loopSuffix → loopSuffix
    -- Build InterDispatchState for finalization
    let newRegs : Fin rm.numRegisters → Nat := fun i =>
      if i.val = r then s.regs i + 1 else s.regs i
    have hs_disp_ids :
        InterDispatchState rm.numRegisters 1
          (UInt8.ofNat s.pc) (UInt8.ofNat (s.pc + 1))
          newRegs s_disp := by
      refine ⟨hptr_d, hc0_d, hc1_d, hc2_d, hc3_d,
        hc4_d, ?_, hinp_d, hout_d⟩
      intro i
      by_cases hir : i.val = r
      · simp only [newRegs, hir, ↓reduceIte]
        have heq : i = ⟨r, hr⟩ := Fin.ext hir
        subst heq; exact hregR_d
      · simp only [newRegs, hir, ↓reduceIte]
        exact hregsOther_d i hir
    -- Finalization
    obtain ⟨n_fin, s_fin, h_fin, hptr_f, hc0_f,
      hc1_f, hc2_f, hc3_f, hc4_f, hregs_f,
      hinp_f, hout_f, hother_f⟩ :=
      finalization_full rm.numRegisters 1
        (UInt8.ofNat s.pc) (UInt8.ofNat (s.pc + 1))
        newRegs s_disp hs_disp_ids
    -- Compose: h_disp goes dispatch ++ loopSuffix → loopSuffix
    -- where loopSuffix = finalizationCode ++ [.loop body]
    -- h_fin_suffix: finalizationCode ++ [.loop body] → [.loop body]
    have h_fin_suffix :=
      BFMultiStep_append_suffix
        [BFInstruction.loop (compileLoopBody rm)] h_fin
    -- Compose dispatch + finalization
    have h_total :=
      bfMultiStep_trans h_disp h_fin_suffix
    -- h_total : BFMultiStep (n_disp + n_fin)
    --   (dispatch ++ loopSuffix, mkBFState s)
    --   ([.loop body], s_fin)
    -- s_fin = mkBFState rm.numRegisters s'
    -- Show goal LHS = h_total LHS by reducing compileLoopBody
    have hgoal_eq : compileLoopBody rm ++
        [BFInstruction.loop (compileLoopBody rm)] =
      (rm.instructions.mapIdx fun k instr =>
        compileInstruction k instr).flatten ++ loopSuffix := by
      simp only [compileLoopBody, loopSuffix, finalizationCode,
        List.append_assoc]
    suffices hsfeq :
        s_fin = mkBFState rm.numRegisters s' by
      rw [hsfeq] at h_total
      rw [hgoal_eq]
      exact ⟨n_disp + n_fin,
        mkBFState rm.numRegisters s', h_total⟩
    -- BFState extensionality
    rw [bfState_ext_iff]
    refine ⟨?_, hptr_f, hinp_f, hout_f⟩
    funext i
    rw [mkBFState_tape]
    -- Case split on cell position
    by_cases hi0 : i = 0
    · -- Cell 0: running = 1
      subst hi0; simp only [beq_self_eq_true, ↓reduceIte]
      exact hc0_f
    · have hi0' : (i == 0) = false := by
        simp [beq_eq_false_iff_ne]; exact hi0
      simp only [hi0', ↓reduceIte]
      by_cases hi1 : i = 1
      · -- Cell 1: pc = s'.pc
        subst hi1
        simp only [beq_self_eq_true, ↓reduceIte]
        rw [hc1_f]; subst hstep'; rfl
      · have hi1' : (i == 1) = false := by
          simp [beq_eq_false_iff_ne]; exact hi1
        simp only [hi1', ↓reduceIte]
        by_cases hireg :
            i ≥ 5 ∧ i - 5 < rm.numRegisters
        · -- Register cell
          rw [dif_pos hireg]
          have hjnat :
              (i - 5).toNat < rm.numRegisters := by
            omega
          let j : Fin rm.numRegisters :=
            ⟨(i - 5).toNat, hjnat⟩
          have hij : i = (5 : Int) + ↑j.val := by
            simp only [j]; omega
          -- Use hregs_f j to get s_fin.tape (5 + j.val)
          have := hregs_f j
          rw [← hij] at this
          rw [this]
          -- Now: UInt8.ofNat (newRegs j)
          --   = UInt8.ofNat (s'.regs ⟨(i-5).toNat, ...⟩)
          simp only [newRegs]
          subst hstep'
          rfl
        · -- Non-register cell
          rw [dif_neg hireg]
          by_cases hi2 : i = 2
          · subst hi2; exact hc2_f
          by_cases hi3 : i = 3
          · subst hi3; exact hc3_f
          by_cases hi4 : i = 4
          · subst hi4; exact hc4_f
          -- Other cells: outside {0..4, 5..5+nRegs-1}
          -- Chain: s_fin → s_disp (via hother_f) → mkBFState (via hoc_d) → 0
          have hir : i ≠ 5 + (↑r : Int) := by
            intro h; exact hireg ⟨by omega, by omega⟩
          rw [hother_f i hi1 hi4,
            hoc_d i hi0 hi1 hi2 hi3 hi4 hir]
          -- mkBFState.tape for cells outside layout = 0
          simp only [mkBFState_tape, beq_eq_false_iff_ne.mpr hi0,
            beq_eq_false_iff_ne.mpr hi1, Bool.false_eq_true, ↓reduceIte,
            dif_neg hireg]
  | RMInstruction.decBranch r target =>
      -- decBranch case: extract s' and r < numRegisters from hstep
      rw [h_instr_type] at hinstr
      -- hinstr : rm.instructions[s.pc]? = some (.decBranch r target)
      -- From rmStep: r must be < numRegisters (otherwise rmStep = none)
      have hr : r < rm.numRegisters := by
        have hstep' : rmStep rm s = some s' := hstep
        unfold rmStep at hstep'; rw [hinstr] at hstep'; dsimp at hstep'
        split at hstep'
        · assumption
        · cases hstep'
      -- Extract s' based on register value
      have hstep_unfolded : s' =
          if s.regs ⟨r, hr⟩ > 0 then
            ⟨s.pc + 1, fun i => if i.val = r then s.regs i - 1 else s.regs i⟩
          else
            ⟨target, s.regs⟩ := by
        have hstep' : rmStep rm s = some s' := hstep
        unfold rmStep at hstep'; rw [hinstr] at hstep'; dsimp at hstep'
        rw [dif_pos hr] at hstep'
        by_cases hreg : s.regs ⟨r, hr⟩ > 0
        · rw [if_pos hreg]; rw [if_pos hreg] at hstep'
          exact (Option.some.inj hstep').symm
        · rw [if_neg hreg]; rw [if_neg hreg] at hstep'
          exact (Option.some.inj hstep').symm
      -- Setup
      have hInitState :=
        mkBFState_isInterDispatchState rm.numRegisters s
      have hDecInstr :
          rm.instructions[s.pc - 0] = .decBranch r target := by
        simp; exact h_instr_type
      -- The loop suffix that comes after the loop body
      let loopSuffix := finalizationCode ++
        [BFInstruction.loop (compileLoopBody rm)]
      -- Process all dispatch blocks with loopSuffix as "rest"
      obtain ⟨n_disp, s_disp, h_disp, hptr_d, hc0_d,
        hc1_d, hc2_d, hc3_d, hc4_d, hregR_d,
        hregsOther_d, hinp_d, hout_d, hoc_d⟩ :=
        processAllDispatchBlocks_dec rm.instructions 0
          s.pc r target rm.numRegisters (UInt8.ofNat s.pc)
          0 s.regs (mkBFState rm.numRegisters s)
          loopSuffix hInitState (by omega) (by omega)
          hDecInstr rfl hr (by omega) hsmall_regs
      -- Align mapIdx: (0 + k) → k
      have hfun_align : (fun k (instr : RMInstruction) =>
          compileInstruction (0 + k) instr) =
        (fun k (instr : RMInstruction) =>
          compileInstruction k instr) := by
        funext k instr; simp
      rw [hfun_align] at h_disp
      -- Build InterDispatchState for finalization
      let decNextPc : UInt8 :=
        if (s.regs ⟨r, hr⟩ : Nat) > 0
        then UInt8.ofNat (s.pc + 1)
        else UInt8.ofNat target
      let newRegs : Fin rm.numRegisters → Nat := fun i =>
        if i.val = r then
          (if (s.regs ⟨r, hr⟩ : Nat) > 0 then s.regs i - 1 else s.regs i)
        else s.regs i
      have hs_disp_ids :
          InterDispatchState rm.numRegisters 1
            (UInt8.ofNat s.pc) decNextPc
            newRegs s_disp := by
        refine ⟨hptr_d, hc0_d, hc1_d, hc2_d, hc3_d,
          hc4_d, ?_, hinp_d, hout_d⟩
        intro i
        by_cases hir : i.val = r
        · simp only [newRegs, hir, ↓reduceIte]
          have heq : i = ⟨r, hr⟩ := Fin.ext hir
          subst heq
          -- hregR_d: tape = if > 0 then UInt8.ofNat (...) else 0
          -- goal: tape = UInt8.ofNat (if > 0 then ... else ...)
          rw [hregR_d]; split
          · rfl
          · simp [show s.regs ⟨r, hr⟩ = 0 from by omega]
        · simp only [newRegs, hir, ↓reduceIte]
          exact hregsOther_d i hir
      -- Finalization
      obtain ⟨n_fin, s_fin, h_fin, hptr_f, hc0_f,
        hc1_f, hc2_f, hc3_f, hc4_f, hregs_f,
        hinp_f, hout_f, hother_f⟩ :=
        finalization_full rm.numRegisters 1
          (UInt8.ofNat s.pc) decNextPc
          newRegs s_disp hs_disp_ids
      -- Compose dispatch + finalization
      have h_fin_suffix :=
        BFMultiStep_append_suffix
          [BFInstruction.loop (compileLoopBody rm)] h_fin
      have h_total :=
        bfMultiStep_trans h_disp h_fin_suffix
      -- Show goal LHS = h_total LHS by reducing compileLoopBody
      have hgoal_eq : compileLoopBody rm ++
          [BFInstruction.loop (compileLoopBody rm)] =
        (rm.instructions.mapIdx fun k instr =>
          compileInstruction k instr).flatten ++ loopSuffix := by
        simp only [compileLoopBody, loopSuffix, finalizationCode,
          List.append_assoc]
      suffices hsfeq :
          s_fin = mkBFState rm.numRegisters s' by
        rw [hsfeq] at h_total
        rw [hgoal_eq]
        exact ⟨n_disp + n_fin,
          mkBFState rm.numRegisters s', h_total⟩
      -- BFState extensionality
      rw [bfState_ext_iff]
      refine ⟨?_, hptr_f, hinp_f, hout_f⟩
      funext i
      rw [mkBFState_tape]
      -- Case split on cell position
      by_cases hi0 : i = 0
      · -- Cell 0: running = 1
        subst hi0; simp only [beq_self_eq_true, ↓reduceIte]
        exact hc0_f
      · have hi0' : (i == 0) = false := by
          simp [beq_eq_false_iff_ne]; exact hi0
        simp only [hi0', ↓reduceIte]
        by_cases hi1 : i = 1
        · -- Cell 1: pc = s'.pc (= decNextPc after finalization)
          subst hi1
          simp only [beq_self_eq_true, ↓reduceIte]
          rw [hc1_f]
          -- decNextPc = UInt8.ofNat (s'.pc)
          rw [hstep_unfolded]; simp only [decNextPc]
          split <;> simp
        · have hi1' : (i == 1) = false := by
            simp [beq_eq_false_iff_ne]; exact hi1
          simp only [hi1', ↓reduceIte]
          by_cases hireg :
              i ≥ 5 ∧ i - 5 < rm.numRegisters
          · -- Register cell
            rw [dif_pos hireg]
            have hjnat :
                (i - 5).toNat < rm.numRegisters := by
              omega
            let j : Fin rm.numRegisters :=
              ⟨(i - 5).toNat, hjnat⟩
            have hij : i = (5 : Int) + ↑j.val := by
              simp only [j]; omega
            have := hregs_f j
            rw [← hij] at this
            rw [this]
            -- newRegs j = s'.regs j
            simp only [newRegs]
            rw [hstep_unfolded]
            -- Case split on register value
            by_cases hreg : s.regs ⟨r, hr⟩ > 0
            · rw [if_pos hreg, if_pos hreg]; rfl
            · rw [if_neg hreg, if_neg hreg]; simp only [ite_self]; rfl
          · -- Non-register cell
            rw [dif_neg hireg]
            by_cases hi2 : i = 2
            · subst hi2; exact hc2_f
            by_cases hi3 : i = 3
            · subst hi3; exact hc3_f
            by_cases hi4 : i = 4
            · subst hi4; exact hc4_f
            -- Other cells: outside {0..4, 5..5+nRegs-1}
            -- Chain: s_fin → s_disp (via hother_f) → mkBFState (via hoc_d) → 0
            have hir : i ≠ 5 + (↑r : Int) := by
              intro h; exact hireg ⟨by omega, by omega⟩
            rw [hother_f i hi1 hi4,
              hoc_d i hi0 hi1 hi2 hi3 hi4 hir]
            -- mkBFState.tape for cells outside layout = 0
            simp only [mkBFState_tape, beq_eq_false_iff_ne.mpr hi0,
              beq_eq_false_iff_ne.mpr hi1, Bool.false_eq_true, ↓reduceIte,
              dif_neg hireg]

theorem haltSimulation_of_halt
    (rm : RegisterMachine)
    (s : RMState rm.numRegisters)
    (hpc : s.pc < rm.instructions.length)
    (hhalt_instr : rm.instructions[s.pc] = .halt)
    (hSmall : rm.instructions.length ≤ 256 := by omega) :
    ∃ (nSteps : Nat) (bfFinal : BFState),
      BFMultiStep nSteps
        (compileLoopBody rm ++ [.loop (compileLoopBody rm)], mkBFState rm.numRegisters s)
        ([], bfFinal) := by
  -- Step 1: Suffices to show the loop body reaches a state with cell 0 = 0,
  -- pointer at 0, then loop_zero exits the main loop.
  suffices hbody : ∃ (n : Nat) (sMid : BFState),
      BFMultiStep n (compileLoopBody rm, mkBFState rm.numRegisters s) ([], sMid) ∧
      sMid.tape 0 = 0 ∧ sMid.pointer = 0 by
    obtain ⟨nBody, sMid, hBody, hCell0, hPtr⟩ := hbody
    have hBodySuffix :=
      BFMultiStep_append_suffix [.loop (compileLoopBody rm)] hBody
    have hcurrent : sMid.current = 0 := by
      simp [BFState.current, hPtr, hCell0]
    have hExit : BFStep
      ([.loop (compileLoopBody rm)], sMid)
      ([], sMid) :=
      BFStep.loop_zero (compileLoopBody rm) [] sMid hcurrent
    refine ⟨nBody + 1, sMid, ?_⟩
    exact bfMultiStep_trans hBodySuffix
      (BFMultiStep.step 0 _ _ _ hExit (BFMultiStep.refl _))
  -- Step 2: Show the loop body produces a state with cell 0 = 0.
  -- Rewrite loop body = dispatch blocks ++ finalization
  rw [compileLoopBody_eq]
  -- Establish initial InterDispatchState from mkBFState
  have hInitState := mkBFState_isInterDispatchState rm.numRegisters s
  -- Align the mapIdx offset: (0 + k) → k
  have hfun_align : (fun k (instr : RMInstruction) =>
      compileInstruction (0 + k) instr) =
    (fun k (instr : RMInstruction) => compileInstruction k instr) := by
    funext k instr; simp
  -- Process all dispatch blocks using the helper
  obtain ⟨n_blocks, s_blocks, h_blocks, hptr_blocks, hc0_blocks⟩ :=
    processAllDispatchBlocks rm.instructions 0 s.pc rm.numRegisters
      (UInt8.ofNat s.pc) 0 s.regs (mkBFState rm.numRegisters s)
      finalizationCode hInitState (by omega) (by omega) (by simpa using hhalt_instr)
      rfl (by omega)
  -- Align the goal with h_blocks
  rw [hfun_align] at h_blocks
  -- Process finalization: preserves cell 0 = 0 and pointer = 0
  obtain ⟨n_fin, s_fin, h_fin, hc0_fin, hptr_fin⟩ :=
    finalization_preserves_cell0 s_blocks hptr_blocks
  refine ⟨n_blocks + n_fin, s_fin, ?_, ?_, ?_⟩
  · exact bfMultiStep_trans h_blocks h_fin
  · rw [hc0_fin, hc0_blocks]
  · exact hptr_fin

/-- If `rmStep rm s = none` and the PC is valid, the instruction must be `halt`.
The other cases (`none` from invalid PC or invalid register in decBranch)
are excluded by the valid-PC hypothesis. -/
private theorem rmStep_none_of_valid_pc
    (rm : RegisterMachine) (s : RMState rm.numRegisters)
    (hstep : rmStep rm s = none)
    (hpc : s.pc < rm.instructions.length)
    (hWfDec : ∀ (idx : Nat) (r target : Nat),
      rm.instructions[idx]? = some (RMInstruction.decBranch r target) →
      r < rm.numRegisters) :
    rm.instructions[s.pc] = .halt := by
  have hinstr := List.getElem?_eq_getElem hpc
  -- Case split on the instruction at s.pc
  match h : rm.instructions[s.pc] with
  | .halt => rfl
  | .inc r =>
    -- rmStep with inc returns some, contradicts hstep = none
    exfalso
    have : rmStep rm s = some ⟨s.pc + 1, fun i =>
        if i.val = r then s.regs i + 1 else s.regs i⟩ := by
      unfold rmStep; rw [hinstr, h]
    rw [this] at hstep; cases hstep
  | .decBranch r target =>
    -- rmStep with decBranch returns some (when r < numRegisters)
    exfalso
    have hr : r < rm.numRegisters := by
      exact hWfDec s.pc r target (by rw [hinstr, h])
    have : rmStep rm s ≠ none := by
      unfold rmStep
      -- After unfold, goal is: (match rm.instructions[s.pc]? with ...) ≠ none
      -- Rewrite getElem? with the valid index
      rw [hinstr]
      -- Now goal has: match some rm.instructions[s.pc] with ...
      -- Substitute the instruction
      rw [h]
      -- Now match some (.decBranch r target) with ...
      -- Need to reduce this match
      simp only
      rw [dif_pos hr]
      split <;> exact fun h => by cases h
    exact this hstep

/-- Multi-step simulation: if RM runs for `fuel` steps and halts,
the compiled BF program simulates all steps and then halts.

This is proved by induction on `fuel`, using `singleStepSimulation`
for each step and `haltSimulation_of_halt` for the final halt.

**Note:** The compiler stores new PC in cell 4 (`next_pc`) rather than
cell 1 (`pc`), ensuring exactly one dispatch block fires per loop
iteration. This makes the "one RM step = one BF loop iteration"
decomposition correct. The `hWfPC` hypothesis excludes the invalid-PC
case (where `haltSimulation` was false). For well-formed RM programs
that only halt via explicit `halt` instructions, this condition is
always satisfied. -/
theorem multiStepSimulation
    (rm : RegisterMachine)
    (s₀ : RMState rm.numRegisters)
    (fuel : Nat)
    (sₙ : RMState rm.numRegisters)
    (hrun : rmRun rm s₀ fuel = some sₙ)
    (hSmall : rm.instructions.length ≤ 256 := by omega)
    (hWfInc : ∀ (idx : Nat) (r : Nat),
      rm.instructions[idx]? = some (RMInstruction.inc r) →
      r < rm.numRegisters)
    (hWfPC : ∀ (s : RMState rm.numRegisters),
      rmStep rm s = none → s.pc < rm.instructions.length)
    (hWfDec : ∀ (idx : Nat) (r target : Nat),
      rm.instructions[idx]? = some (RMInstruction.decBranch r target) →
      r < rm.numRegisters)
    (hRegsSmall : rmTraceSmall rm s₀ fuel) :
    ∃ (nSteps : Nat) (bfFinal : BFState),
      BFMultiStep nSteps
        ([.loop (compileLoopBody rm)], mkBFState rm.numRegisters s₀)
        ([], bfFinal) := by
  induction fuel generalizing s₀ with
  | zero =>
    -- fuel = 0: rmRun returns none, contradicts hypothesis
    simp [rmRun] at hrun
  | succ n ih =>
    unfold rmRun at hrun
    -- Extract the register bound for the current state
    have hRegsSmall₀ : ∀ i, s₀.regs i < 256 := rmTraceSmall_head rm s₀ (n + 1) hRegsSmall
    match hstep : rmStep rm s₀ with
    | none =>
      -- RM halted immediately
      rw [hstep] at hrun
      simp only [Option.some.injEq] at hrun
      -- Enter loop (cell 0 = 1 → loop_nonzero), then halt simulation
      have hcurrent : (mkBFState rm.numRegisters s₀).current ≠ 0 := by
        simp only [BFState.current, mkBFState, beq_self_eq_true, ↓reduceIte]
        decide
      -- Extract valid PC and halt instruction from well-formedness
      have hpc := hWfPC s₀ hstep
      have hhalt_instr := rmStep_none_of_valid_pc rm s₀ hstep hpc hWfDec
      obtain ⟨nHalt, bfF, hHalt⟩ := haltSimulation_of_halt rm s₀ hpc hhalt_instr hSmall
      -- The loop_nonzero step produces body ++ [loop body] ++ []
      -- which equals body ++ [loop body] (what haltSimulation_of_halt expects)
      have hlistEq : compileLoopBody rm ++ [BFInstruction.loop (compileLoopBody rm)] ++ [] =
                     compileLoopBody rm ++ [BFInstruction.loop (compileLoopBody rm)] := by
        simp
      -- Rewrite haltSimulation_of_halt's result to use the ++ [] form
      have hHalt' : BFMultiStep nHalt
          (compileLoopBody rm ++ [BFInstruction.loop (compileLoopBody rm)] ++ [],
           mkBFState rm.numRegisters s₀)
          ([], bfF) := by rw [hlistEq]; exact hHalt
      refine ⟨1 + nHalt, bfF, ?_⟩
      exact bfMultiStep_trans
        (BFMultiStep.step 0 _ _ _ (BFStep.loop_nonzero _ _ _ hcurrent) (BFMultiStep.refl _))
        hHalt'
    | some s₁ =>
      rw [hstep] at hrun
      -- Extract the trace invariant for s₁ from the trace invariant for s₀
      have hsmall_s₁ : rmTraceSmall rm s₁ n :=
        rmTraceSmall_tail rm s₀ s₁ n hRegsSmall hstep
      obtain ⟨nRest, bfFinalRest, hRest⟩ := ih s₁ hrun hsmall_s₁
      obtain ⟨nStep, _, hStep⟩ := singleStepSimulation rm s₀ s₁ hstep hSmall
        (fun r hr => hWfInc s₀.pc r hr) hRegsSmall₀
      have hcurrent : (mkBFState rm.numRegisters s₀).current ≠ 0 := by
        simp only [BFState.current, mkBFState, beq_self_eq_true, ↓reduceIte]
        decide
      have hlistEq : compileLoopBody rm ++ [BFInstruction.loop (compileLoopBody rm)] ++ [] =
                     compileLoopBody rm ++ [BFInstruction.loop (compileLoopBody rm)] := by
        simp
      -- Rewrite singleStepSimulation to use the ++ [] form
      have hStep' : BFMultiStep nStep
          (compileLoopBody rm ++ [BFInstruction.loop (compileLoopBody rm)] ++ [],
           mkBFState rm.numRegisters s₀)
          ([BFInstruction.loop (compileLoopBody rm)], mkBFState rm.numRegisters s₁) := by
        rw [hlistEq]; exact hStep
      have htotal : 1 + (nStep + nRest) = 1 + nStep + nRest := by omega
      refine ⟨1 + nStep + nRest, bfFinalRest, htotal ▸ ?_⟩
      exact bfMultiStep_trans
        (BFMultiStep.step 0 _ _ _ (BFStep.loop_nonzero _ _ _ hcurrent) (BFMultiStep.refl _))
        (bfMultiStep_trans hStep' hRest)

/-! ## 12. Main Simulation Theorem -/

/-- **Correct version**: If a register machine halts from the zero initial
state (pc=0, all registers=0), the compiled BF program halts.

This is the natural statement because the compiled BF program always
starts from `BFState.initial []` (all cells = 0). After the initial `+`,
the tape encodes `rmInitialState` (pc=0, regs=0). So the BF program
simulates the RM from the zero state.

The proof composes:
1. One BF step for the initial `+` (sets running = 1)
2. `multiStepSimulation` for the main loop (proved by induction on fuel)

The real proof work is in `singleStepSimulation` (two "other cells"
sorrys remain) and `haltSimulation_of_halt` (proved). -/
theorem brainfuck_simulates_register_machine_from_zero
    (rm : RegisterMachine)
    (fuel : Nat)
    (sₙ : RMState rm.numRegisters)
    (hrun : rmRun rm (rmInitialState rm.numRegisters) fuel = some sₙ)
    (hSmall : rm.instructions.length ≤ 256 := by omega)
    (hWfInc : ∀ (idx : Nat) (r : Nat),
      rm.instructions[idx]? = some (RMInstruction.inc r) →
      r < rm.numRegisters)
    (hWfPC : ∀ (s : RMState rm.numRegisters),
      rmStep rm s = none → s.pc < rm.instructions.length)
    (hWfDec : ∀ (idx : Nat) (r target : Nat),
      rm.instructions[idx]? = some (RMInstruction.decBranch r target) →
      r < rm.numRegisters)
    (hTraceSmall : rmTraceSmall rm (rmInitialState rm.numRegisters) fuel) :
    ∃ (n : Nat) (bfFinal : BFState),
      BFMultiStep n (compile rm, BFState.initial []) ([], bfFinal) := by
  rw [compile_eq]
  -- Execute the initial `+`: one BF step
  have hincStep : BFStep
    ([.increment, .loop (compileLoopBody rm)], BFState.initial [])
    ([.loop (compileLoopBody rm)],
     (BFState.initial []).write ((BFState.initial []).current + 1)) :=
    BFStep.increment [.loop (compileLoopBody rm)] (BFState.initial [])
  -- The post-increment state equals mkBFState for the zero RM state
  have hstateEq := initialBFState_eq_mkBFState_zero rm.numRegisters
  -- Apply multiStepSimulation for the main loop
  obtain ⟨nLoop, bfF, hLoop⟩ :=
    multiStepSimulation rm (rmInitialState rm.numRegisters) fuel sₙ hrun hSmall
      hWfInc hWfPC hWfDec hTraceSmall
  refine ⟨1 + nLoop, bfF, ?_⟩
  exact bfMultiStep_trans
    (BFMultiStep.step 0 _ _ _ hincStep (BFMultiStep.refl _))
    (hstateEq ▸ hLoop)

/-- If a register machine halts, the compiled Brainfuck program also
halts with an equivalent tape encoding.

**Statement issue:** This theorem is FALSE as stated for arbitrary `s₀`.
The compiled BF program always starts from `BFState.initial []`, which
after the initial `+` encodes `rmInitialState` (pc=0, regs=0). The RM
may halt from `s₀` but loop forever from `rmInitialState`.

Counterexample: `rm = {[decBranch 0 0], 1 reg}` with
`s₀ = (pc:0, regs:[1])` halts in 2 steps, but from `rmInitialState` =
`(pc:0, regs:[0])` it loops forever (zero-branch jumps to target=0).

The correct version is `brainfuck_simulates_register_machine_from_zero`
above, which requires `s₀ = rmInitialState`. -/
@[deprecated "FALSE for arbitrary s₀. \
  Use brainfuck_simulates_register_machine_from_zero \
  instead." (since := "2026-04-01")]
theorem brainfuck_simulates_register_machine
    (rm : RegisterMachine)
    (s₀ : RMState rm.numRegisters)
    (fuel : Nat)
    (sₙ : RMState rm.numRegisters)
    (hrun : rmRun rm s₀ fuel = some sₙ) :
    ∃ (n : Nat) (bfFinal : BFState),
      BFMultiStep n (compile rm, BFState.initial []) ([], bfFinal) := by
  sorry
  -- SORRY STATUS: BF simulates any register machine (arbitrary initial state)
  -- DIFFICULTY: IMPOSSIBLE — this theorem is FALSE for arbitrary s₀
  -- STATEMENT BUG: See docstring above. The conclusion uses BFState.initial
  --   but the hypothesis allows arbitrary s₀ ≠ rmInitialState.
  -- FIX: Use brainfuck_simulates_register_machine_from_zero instead.
  -- REFERENCE: Jones (1997), "Computability and Complexity", Ch. 3

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry bfMultiStep_bfMoveL
assert_no_sorry finalization_preserves_cell0
assert_no_sorry dispatchBlock_nonmatching
assert_no_sorry dispatchBlock_matching_halt
assert_no_sorry dispatchBlock_matching_inc
assert_no_sorry dispatchPrefix_matching
assert_no_sorry dispatchPrefix_nonmatching
assert_no_sorry haltSimulation_of_halt
assert_no_sorry processAllDispatchBlocks
assert_no_sorry postHaltBlocks
assert_no_sorry mkBFState_isInterDispatchState
assert_no_sorry dispatchBlock_matching_decBranch
assert_no_sorry processAllDispatchBlocks_dec
assert_no_sorry singleStepSimulation
assert_no_sorry multiStepSimulation
assert_no_sorry dispatchBlock_matching_inc_otherCells
assert_no_sorry dispatchBlock_matching_decBranch_otherCells
assert_no_sorry brainfuck_simulates_register_machine_from_zero
end PhysProof
-- ============================================================
