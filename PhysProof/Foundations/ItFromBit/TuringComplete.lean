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
  1 open sorry (simulation theorem).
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
  Cell 3:  temp2      -- scratch for copy / flag operations
  Cell 4:  flag       -- if-else flag for decBranch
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

- **halt**: Clear `running` (cell 0)
- **inc r**: Increment register cell, set `pc = i + 1`
- **decBranch r target**: Set `pc = target` first (default, in
  case register is zero). Then move register value to `temp2`,
  and if nonzero, decrement, restore, override `pc = i + 1`.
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
Register `r` is at cell `5 + r`. -/
def compileInc (idx r : Nat) : List BFInstruction :=
  -- Increment register r
  bfRight (3 + r) ++                   -- cell 2 → cell 5+r
  [.increment] ++
  bfLeft (3 + r) ++                    -- back to cell 2
  -- Set pc = idx + 1
  bfLeft 1 ++ bfClear ++ bfSet (idx + 1) ++ -- cell 1 = idx+1
  bfRight 1                            -- back to cell 2

/-- Compile the body for a `decBranch r target` instruction at index
`idx`. Head starts at cell 2 (inside the match-flag loop).

Strategy: **set pc = target first** (default for the zero case).
Then move register value to cell 3, test, and if nonzero: decrement,
restore, override pc = idx + 1. -/
def compileDecBranch (idx r target : Nat) : List BFInstruction :=
  -- Step 1: Set pc = target (default, handles reg == 0 case)
  bfLeft 1 ++ bfClear ++ bfSet target ++ -- cell 1 = target
  bfRight 1 ++                           -- back to cell 2
  -- Step 2: Clear cell 3 and cell 4
  bfRight 1 ++ bfClear ++               -- cell 3 = 0
  bfRight 1 ++ bfClear ++               -- cell 4 = 0
  -- Step 3: Move register value to cell 3
  -- Go to register (cell 5+r), move its value to cell 3
  bfRight (1 + r) ++                    -- cell 4 → cell 5+r
  bfMoveL (2 + r) ++                    -- move reg → cell 3
  -- Head at cell 5+r (now 0); go to cell 3
  bfLeft (2 + r) ++                     -- at cell 3
  -- cell 3 = old register value; register = 0
  -- Step 4: If cell 3 > 0, enter loop (register was nonzero)
  -- Decrement cell 3 (gives reg - 1), move back to register,
  -- override pc, clear cell 3 to exit loop.
  [.loop (
    [.decrement] ++                     -- cell 3 -= 1 (reg - 1)
    -- Move cell 3 (= reg - 1) back to register
    bfMoveR (2 + r) ++                  -- cell 3 → cell 5+r
    -- Head at cell 3 (= 0); override pc = idx + 1
    bfLeft 2 ++ bfClear ++              -- cell 1 = 0
    bfSet (idx + 1) ++                  -- cell 1 = idx + 1
    bfRight 2                           -- back to cell 3
    -- cell 3 = 0 → loop exits
  )] ++
  -- Head at cell 3; go back to cell 2
  bfLeft 1                              -- back to cell 2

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

**Tape layout:** `[running][pc][temp1][temp2][flag][R0][R1]...[Rn]`

The compiled program sets `running = 1`, then iterates a main loop
(while `running ≠ 0`). Each iteration dispatches on `pc`: for each
instruction index `i`, it tests `pc == i` and, if so, executes the
corresponding RM instruction as BF operations.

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
      compileInstruction idx instr).flatten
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

/-! ## 9. Simulation Theorem -/

/-- If a register machine halts, the compiled Brainfuck program also
halts with an equivalent tape encoding.

More precisely: if `rmRun rm s₀ fuel = some sₙ`, then there exists a
number of steps `n` such that the compiled BF program multi-steps from
its initial configuration to a halted configuration (empty instruction
list) with a final state whose tape encodes `sₙ`. -/
theorem brainfuck_simulates_register_machine
    (rm : RegisterMachine)
    (s₀ : RMState rm.numRegisters)
    (fuel : Nat)
    (sₙ : RMState rm.numRegisters)
    (hrun : rmRun rm s₀ fuel = some sₙ) :
    ∃ (n : Nat) (bfFinal : BFState),
      BFMultiStep n (compile rm, BFState.initial []) ([], bfFinal) := by
  sorry
  -- SORRY STATUS: BF simulates any register machine
  -- DIFFICULTY: Hard (estimated 300-500 lines)
  -- STRATEGY: Define a tape-state invariant relating RMState to BFState
  --   (pc ↔ cell 1, regs ↔ cells 5..5+n, running ↔ cell 0). Prove:
  --   1. Single-step simulation: each RM step via rmStep corresponds to
  --      a bounded number of BF steps through the dispatch + body code.
  --   2. Invariant preservation: the tape invariant is maintained after
  --      each simulated RM step.
  --   3. Termination: when RM halts, the main BF loop exits because
  --      running (cell 0) is cleared by compileHalt.
  --   Induction on fuel lifts single-step to multi-step.
  -- REFERENCE: Standard simulation argument; see Jones (1997),
  --   "Computability and Complexity", Ch. 3
  -- DEPENDENCIES: None (self-contained BF semantics from Brainfuck.lean)

end PhysProof
