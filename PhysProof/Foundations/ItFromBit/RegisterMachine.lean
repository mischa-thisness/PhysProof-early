/- @dashboard
id: register_machine
label: Register Machine
phase: 0
difficulty: easy
blocks:
blockedBy: bf_syntax
desc: Register machine model (Minsky machine) with fuel-bounded execution, \
  the standard model of computation used to establish BF Turing completeness
relevance: Register machines are Turing-equivalent; compiling them to BF \
  establishes BF as a universal model of computation.
diffRationale: Easy. Straightforward definitions and a recursive executor. \
  No sorrys.
ref: Boehm (1964); Mueller (1993), BF Turing completeness
url: https://en.wikipedia.org/wiki/Register_machine
links:
  - Register machine | https://en.wikipedia.org/wiki/Register_machine | wiki
  - Minsky machine | https://en.wikipedia.org/wiki/Counter_machine | wiki
  - Church-Turing thesis | https://en.wikipedia.org/wiki/Church%E2%80%93Turing_thesis \
    | wiki
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# Register Machine Model

This file defines a [register machine](https://en.wikipedia.org/wiki/Register_machine)
(RM) model -- a standard model of computation equivalent to
[Turing machines](https://en.wikipedia.org/wiki/Turing_completeness).

## Main definitions

* `PhysProof.RMInstruction` -- instructions for a register machine
  (inc, decBranch, halt)
* `PhysProof.RegisterMachine` -- a program together with a register count
* `PhysProof.RMState` -- machine state (program counter + register file)
* `PhysProof.rmStep` -- single-step execution of a register machine
* `PhysProof.rmRun` -- fuel-bounded execution
* `PhysProof.rmTraceSmall` -- register bound invariant for BF simulation

## References

* Boehm (1964), "On a Family of Turing Machines and the Related Programming
  Language"
* Jones (1997), "Computability and Complexity from a Programming Perspective",
  Chapter 3
* Turing (1936), "On Computable Numbers, with an Application to the
  Entscheidungsproblem"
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

end PhysProof
