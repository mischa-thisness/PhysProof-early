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
  - Korec 1996: Universality of a reversible two-counter machine | https://doi.org/10.1016/S0304-3975(96)00081-3 | paper
  - Margenstern 2000: Small fast universal Turing machines | https://doi.org/10.1016/j.tcs.2006.07.024 | paper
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

/- PLAIN
This file builds a toy computer out of pure math: a fixed list of instructions (the rulebook, with a pointer marking the step now running) plus a row of numbered boxes that each hold a whole number, where "computing" just means following the instructions to add, subtract, and move numbers between boxes. It's like writing down the exact rulebook for an **idealized adding machine** so precisely that a proof-checker can confirm, step by step, that the active instruction does exactly what the rules say to the box it touches.
confidence: 86
breaks: Shows straight-line incrementing; hides the fuel bound and the conditional decrement-or-branch control flow that actually makes the machine Turing-complete.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="24" y="8" width="32" height="26" rx="2" stroke="var(--text2)"/>
  <line x1="29" y1="15" x2="51" y2="15" stroke="var(--text2)"/>
  <line x1="29" y1="21" x2="51" y2="21" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="29" y1="27" x2="51" y2="27" stroke="var(--text2)"/>
  <polygon points="16,18 23,21 16,24" fill="var(--green)" stroke="var(--green)"/>
  <line x1="40" y1="35" x2="40" y2="48" stroke="var(--green)" stroke-width="2"/>
  <polygon points="36,48 44,48 40,54" fill="var(--green)" stroke="var(--green)"/>
  <rect x="13" y="54" width="16" height="15" rx="1.5" stroke="var(--text2)"/>
  <rect x="32" y="54" width="16" height="15" rx="1.5" stroke="var(--green)"/>
  <rect x="51" y="54" width="16" height="15" rx="1.5" stroke="var(--text2)"/>
  <line x1="17" y1="64" x2="25" y2="64" stroke="var(--text2)"/>
  <line x1="36" y1="59" x2="44" y2="59" stroke="var(--green)"/>
  <line x1="55" y1="66" x2="63" y2="66" stroke="var(--text2)"/>
</svg>
-/

import PhysProof.Foundations.ItFromBit.Brainfuck
import PhysProof.Foundations.ItFromBit.Interpreter
import Mathlib.Util.AssertNoSorry

/- REFERENCES
PAPER: Boehm 1964
  url: https://doi.org/10.1007/BF02166679
  doi: 10.1111/j.1475-4932.1964.tb02129.x
  cited_by: 1
  "On a Family of Turing Machines and the Related Programming \"

TEXTBOOK: Jones, Computability and Complexity from a Programming \
  url: https://doi.org/10.7551/mitpress/2003.001.0001
  doi: 10.1007/978-94-010-0413-8_4
  cited_by: 3
  "Chapter 3: Universal programs and simulation. The standard \"

PAPER: Turing 1936
  url: https://doi.org/10.1112/plms/s2-42.1.230
  doi: 10.1007/2-287-28099-5_2
  arxiv: 1308.0497v4
  abstract: By closely rereading the original Turing's 1936 article, we can gain insight about that it is based on the claim to have defined a number which is not computable, arguing that there can be no machine computing the diagonal on the enumeration of th...
  open_access: https://arxiv.org/pdf/1308.0497v4
  "On Computable Numbers, with an Application to the \"
-/

/- NARRATIVE
This file formalizes register machines -- one of the simplest models of computation known
to be equivalent in power to Turing machines -- as the reference target for proving that
the Brainfuck language is computationally universal, a key step in PhysProof's chain from
raw bit-manipulation to physics. The formalization follows the Minsky machine variant
with three instructions (increment, decrement-with-branch, halt), as grounded in Boehm's
1964 proof that increment/decrement/branch suffices for Turing completeness and Jones's
standard simulation framework from Computability and Complexity (1997, Chapter 3). A
notable design choice is fuel-bounded execution via rmRun, which avoids reasoning about
partiality by threading a natural-number fuel parameter -- the machine either halts
within the budget or returns none. The file also defines rmTraceSmall, a recursive trace
invariant ensuring all register values remain below 256 throughout execution; this is
precisely the condition needed for the downstream BF simulation, which encodes each
register as a single UInt8 cell and would break on overflow. The connection to physical
computation is indirect but foundational: establishing a verified chain from register
machines through BF to Turing completeness grounds Wheeler's "It from Bit" thesis in
machine-checked universality results, showing that minimal discrete operations suffice
for arbitrary computation. This file is fully verified with zero sorries -- all
definitions, the rmTraceSmall_head extraction lemma, and the rmTraceSmall_tail
step-propagation theorem are completely proved, giving a clean, sorry-free base for the
simulation theorems built atop it.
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
