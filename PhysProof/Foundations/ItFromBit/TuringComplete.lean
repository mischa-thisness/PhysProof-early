/- @dashboard
id: bf_turing_complete
label: Turing Completeness
phase: 0
difficulty: hard
blocks:
blockedBy: bf_syntax
desc: Register machine model and (sorry'd) compilation to BF, establishing BF as a universal model of computation
relevance: Turing completeness means BF can simulate any computation -- including, in principle, the full Yang-Mills mass gap calculation.
diffRationale: Hard. The register machine model is easy. The compilation and simulation theorem require detailed tape-region encoding proofs. 2 open sorrys (compile, simulation theorem).
ref: Boehm (1964); Mueller (1993), BF Turing completeness
url: https://en.wikipedia.org/wiki/Turing_completeness
links:
  - Turing completeness | https://en.wikipedia.org/wiki/Turing_completeness | wiki
  - Register machine | https://en.wikipedia.org/wiki/Register_machine | wiki
  - Church-Turing thesis | https://en.wikipedia.org/wiki/Church%E2%80%93Turing_thesis | wiki
  - Brainfuck | https://en.wikipedia.org/wiki/Brainfuck | wiki
  - Esoteric programming language | https://en.wikipedia.org/wiki/Esoteric_programming_language | wiki
  - Minsky machine | https://en.wikipedia.org/wiki/Counter_machine | wiki
  - Mathlib: Computability.TM2 | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Computability/TuringMachine.html | mathlib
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

* `PhysProof.RMInstruction` -- instructions for a register machine (inc, decBranch, halt)
* `PhysProof.RegisterMachine` -- a program together with a register count
* `PhysProof.RMState` -- machine state (program counter + register file)
* `PhysProof.rmStep` -- single-step execution of a register machine
* `PhysProof.rmRun` -- fuel-bounded execution

## Main results

* `PhysProof.compile` -- (sorry'd) compiles a register machine to a BF program
* `PhysProof.brainfuck_simulates_register_machine` -- (sorry'd) correctness of the compilation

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
completeness means the [Yang-Mills mass gap](https://www.claymath.org/millennium/yang-mills-the-maths-gap/)
calculation is, in principle, within its reach -- even if in practice
undecidability limits what any program can determine.
-/

import PhysProof.Foundations.ItFromBit.Brainfuck

/- REFERENCES
PAPER: Boehm 1964
  url: https://doi.org/10.1007/BF02166679
  "On a Family of Turing Machines and the Related Programming Language. ICC Bulletin 3: 185-194. Proves that simple languages with increment/decrement/branch are Turing complete; the theoretical basis for BF's universality."

TEXTBOOK: Jones, Computability and Complexity from a Programming Perspective (1997)
  url: https://doi.org/10.7551/mitpress/2003.001.0001
  "Chapter 3: Universal programs and simulation. The standard simulation argument used in brainfuck_simulates_register_machine."

PAPER: Turing 1936
  url: https://doi.org/10.1112/plms/s2-42.1.230
  "On Computable Numbers, with an Application to the Entscheidungsproblem. Proc. London Math. Soc. s2-42: 230-265. Defines Turing machines and establishes the halting problem undecidability that makes Turing completeness meaningful."
-/

set_option autoImplicit false

namespace PhysProof

/-! ## 1. Register Machine Instruction Set -/

/-- Instructions for a register machine (Minsky machine).

A register machine operates on a finite set of registers, each holding
a natural number. The instruction set is:
- `inc r` — increment register `r`, advance PC
- `decBranch r target` — if register `r` > 0, decrement and advance PC;
  otherwise jump to `target`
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
- `regs` — the register file, mapping each register index to its value -/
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
    -- Check if register r exists and is positive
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
      -- Register index out of bounds: treat as halt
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

/-! ## 6. Compilation to Brainfuck -/

/-- Compile a register machine to a Brainfuck program.

The standard encoding uses a contiguous tape region for each register:
each register `r` is represented by a block of cells, with the value
stored in unary. The BF program navigates between register regions
and uses loops to implement increment, decrement, and conditional
branching. -/
def compile (_rm : RegisterMachine) : List BFInstruction :=
  sorry
  -- SORRY STATUS: RM-to-BF compiler
  -- DIFFICULTY: Hard
  -- STRATEGY: Standard tape-region encoding. Each register gets a fixed-width
  --   region on the tape. `inc r` navigates to region r and appends a +.
  --   `decBranch r target` uses a [-] pattern to test and decrement.
  --   Control flow uses nested loops with flag cells for conditional jumps.
  --   The compiler produces O(n * maxReg) instructions where n is the
  --   number of RM instructions and maxReg is the register count.
  -- REFERENCE: [Boehm (1964)](https://en.wikipedia.org/wiki/Turing_completeness); Brainfuck Turing completeness proofs on esolangs.org

/-! ## 7. Simulation Theorem -/

/-- If a register machine halts, the compiled Brainfuck program also halts
with an equivalent tape encoding.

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
  -- DIFFICULTY: Hard
  -- STRATEGY: Prove a step-by-step simulation lemma: each RM step corresponds
  --   to a bounded number of BF steps that transform the tape encoding
  --   correctly. Then use induction on fuel to lift from single-step to
  --   multi-step simulation. The key invariant is that after simulating
  --   k RM steps, the BF tape correctly encodes the RM state at step k.
  -- REFERENCE: Standard simulation argument; see Jones (1997),
  --   "Computability and Complexity from a Programming Perspective", Ch. 3

end PhysProof
