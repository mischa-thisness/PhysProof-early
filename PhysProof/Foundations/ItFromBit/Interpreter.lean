/- @dashboard
id: bf_interpreter
label: BF Interpreter
phase: 0
difficulty: medium
blocks: bf_gap_detector
blockedBy: bf_syntax
desc: Fuel-bounded BF interpreter with soundness proof: every interpreter step corresponds to a formal BFStep derivation
relevance: Bridges the gap between executable computation and formal semantics. The soundness proof ensures that #eval demonstrations are logically meaningful, not just empirically correct.
diffRationale: Medium. The interpreter mirrors BFStep constructors. Soundness is a case split on instruction type. All sorrys are resolved -- this file is complete.
ref: Standard interpreter correctness technique
url: https://en.wikipedia.org/wiki/Brainfuck
links:
  - Brainfuck | https://en.wikipedia.org/wiki/Brainfuck | wiki
  - Operational semantics | https://en.wikipedia.org/wiki/Operational_semantics | wiki
  - Bisimulation | https://en.wikipedia.org/wiki/Bisimulation | wiki
  - Turing completeness | https://en.wikipedia.org/wiki/Turing_completeness | wiki
  - It from bit | https://en.wikipedia.org/wiki/It_from_bit | wiki
  - Mathlib: Computability.TM2 | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Computability/TuringMachine.html | mathlib
  - Formal verification | https://en.wikipedia.org/wiki/Formal_verification | wiki
  - Zenil 2014: Turing Minimalism and the Emergence of Complexity | https://arxiv.org/abs/1401.3613 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# Brainfuck: Fuel-Bounded Interpreter

This file defines a computable, fuel-bounded interpreter for
[Brainfuck](https://en.wikipedia.org/wiki/Brainfuck) and proves it faithful
to the small-step [operational semantics](https://en.wikipedia.org/wiki/Operational_semantics)
in `Brainfuck.lean`.

## Main definitions

* `PhysProof.bfExecOne` -- execute a single BF instruction (computational counterpart of `BFStep`)
* `PhysProof.bfRun` -- execute a program with a fuel bound
* `PhysProof.bfRunOnInput` -- convenience wrapper: program x input -> output

## Main results

* `PhysProof.bfExecOne_implies_step` -- if `bfExecOne` produces a result, the corresponding
  `BFStep` holds (sorry-free, exhaustive case split)
* `PhysProof.bfRun_agrees_with_step` -- if `bfRun` terminates, there exists a `BFMultiStep`
  derivation connecting the initial and final configurations

## "It from Bit" context

The interpreter bridges the gap between the declarative semantics (what steps
*are* valid) and executable computation (what the machine *actually does*).
Proving faithfulness ensures that our computational notion of "running a
program" exactly matches the [formal semantics](https://en.wikipedia.org/wiki/Formal_verification)
-- a prerequisite for any metatheoretic reasoning about BF computations.

## Connection to Yang-Mills

The interpreter is the execution engine that powers the gap detector BF
program. When the [mass gap](https://www.claymath.org/millennium/yang-mills-the-maths-gap/)
question is reduced to a finite spectrum, this interpreter runs the BF
program that answers it -- connecting the
[Millennium Prize Problem](https://en.wikipedia.org/wiki/Millennium_Prize_Problems)
to concrete computation.
-/

/- PLAIN
Imagine the running program and its rulebook drawn as two parallel tracks: the top track is the toy language's **interpreter** actually executing, step by step, and the bottom track is the precise mathematical rule for what each command must do. This file proves that for every step the two tracks line up exactly—a rung tying each executed move to its matching rule—so the machine can never improvise a step the semantics doesn't sanction.
confidence: 82
breaks: the drawing shows one finite fixed run, whereas the theorem is a step-for-step bisimulation that must hold for *every* program and input, not a single traced sequence.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <polyline points="16,24 33,24 50,24 67,24" stroke="var(--text2)"/>
  <circle cx="16" cy="24" r="3.2" stroke="var(--text2)"/>
  <circle cx="33" cy="24" r="3.2" stroke="var(--text2)"/>
  <circle cx="50" cy="24" r="3.2" stroke="var(--text2)"/>
  <circle cx="67" cy="24" r="3.2" stroke="var(--text2)"/>
  <polyline points="16,56 33,56 50,56 67,56" stroke="var(--text2)"/>
  <rect x="13" y="53" width="6" height="6" stroke="var(--text2)"/>
  <rect x="30" y="53" width="6" height="6" stroke="var(--text2)"/>
  <rect x="47" y="53" width="6" height="6" stroke="var(--text2)"/>
  <rect x="64" y="53" width="6" height="6" stroke="var(--text2)"/>
  <line x1="16" y1="27.2" x2="16" y2="52.8" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="33" y1="27.2" x2="33" y2="52.8" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="50" y1="27.2" x2="50" y2="52.8" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="67" y1="27.2" x2="67" y2="52.8" stroke="var(--green)" stroke-width="2.2"/>
</svg>
-/

import PhysProof.Foundations.ItFromBit.Brainfuck
import PhysProof.Util.AssertPureKernel

/- REFERENCES
TEXTBOOK: Winskel, The Formal Semantics of Programming Languages (1993)
  url: https://doi.org/10.7551/mitpress/3054.001.0001
  doi: 10.7551/mitpress/3054.001.0001
  cited_by: 533
  "Chapter 4: Inductive definitions and proofs. The soundness proof (bfExecOne_implies_step) uses the standard bisimulation technique relating executable interpreters to inductive semantics."

PAPER: Wheeler 1990
  url: https://philpapers.org/rec/WHEIPQ
  abstract: This report reviews what quantum physics and information theory have to tell us about the age-old question, How come existence? No escape is evident from four conclusions: (1) The world cannot be a giant machine, ruled by any preestablished continuum ph...
  "Information, Physics, Quantum: The Search for Links. Proc. 3rd Int. Symposium on Foundations of Quantum Mechanics, Tokyo 1989, pp. 354-368; reprinted in Zurek (ed.), Complexity, Entropy, and the Physics of Information, Addison-Wesley 1990. No DOI or arXiv identifier exists for this paper. The interpreter bridges executable computation to formal semantics, ensuring BF demonstrations are logically meaningful."
-/

/- NARRATIVE
This file formalizes a Brainfuck interpreter and proves that every step it takes is
logically justified by the language's formal semantics -- ensuring that when we run a
program, the computation we observe is exactly the computation the mathematics describes.
The interpreter (bfExecOne) mirrors the small-step operational semantics defined
inductively as BFStep, while bfRun iterates it under a fuel bound to produce complete
execution traces. The central results are two soundness theorems: bfExecOne_implies_step,
which shows every single computational step corresponds to a valid BFStep derivation via
exhaustive case analysis on all seven instruction types, and bfRun_agrees_with_step,
which lifts this to multi-step execution by induction on fuel, producing a full
BFMultiStep derivation tree for any terminating run. The proof strategy follows Winskel's
standard technique of relating executable interpreters to inductive definitions through
bisimulation (The Formal Semantics of Programming Languages, Chapter 4). Within Wheeler's
"It from Bit" framework, this interpreter is the execution engine that will ultimately
run the gap detector program -- a Brainfuck program designed to answer the Yang-Mills
mass gap question when the spectrum is reduced to a finite computation, connecting a
Millennium Prize problem to concrete bit manipulation. Both soundness theorems are fully
proved with no sorry's, giving this file 100% integrity; the module is complete and
serves as trusted infrastructure for all downstream BF-based computational arguments in
the library.
-/

set_option autoImplicit false

namespace PhysProof

/-! ## 1. Single-Step Execution -/

/-- Execute a single BF instruction. Computational counterpart of `BFStep`.

Takes a program (list of instructions) and a machine state, returns
`some (remaining_program, new_state)` if an instruction was executed,
or `none` if the program is empty (halted).

Each case mirrors exactly one constructor of `BFStep`. -/
def bfExecOne (prog : List BFInstruction) (s : BFState) :
    Option (List BFInstruction × BFState) :=
  match prog with
  | [] => none
  | BFInstruction.moveRight :: rest =>
    some (rest, { s with pointer := s.pointer + 1 })
  | BFInstruction.moveLeft :: rest =>
    some (rest, { s with pointer := s.pointer - 1 })
  | BFInstruction.increment :: rest =>
    some (rest, s.write (s.current + 1))
  | BFInstruction.decrement :: rest =>
    some (rest, s.write (s.current - 1))
  | BFInstruction.output :: rest =>
    some (rest, { s with outputBuf := s.outputBuf ++ [s.current] })
  | BFInstruction.input :: rest =>
    match s.inputBuf with
    | b :: bs => some (rest, { (s.write b) with inputBuf := bs })
    | [] => some (rest, s.write 0)
  | BFInstruction.loop body :: rest =>
    if s.current == 0 then
      some (rest, s)
    else
      some (body ++ [BFInstruction.loop body] ++ rest, s)

/-! ## 2. Fuel-Bounded Execution -/

/-- Execute a BF program with a fuel bound.

Returns `some finalState` if the program halts within `fuel` steps,
or `none` if fuel is exhausted before halting.

This is the main execution function — it iterates `bfExecOne` until
either the program list is empty (halted) or fuel runs out. -/
def bfRun (prog : List BFInstruction) (s : BFState) : Nat → Option BFState
  | 0 => if prog.isEmpty then some s else none
  | fuel + 1 =>
    match bfExecOne prog s with
    | none => some s  -- halted (empty program)
    | some (prog', s') => bfRun prog' s' fuel

/-! ## 3. Convenience Wrapper -/

/-- Run a BF program on an input byte list and extract the output.

Creates an initial state with the given input, runs the program with
the specified fuel, and extracts `outputBuf` from the final state. -/
def bfRunOnInput (prog : List BFInstruction) (inp : List UInt8) (fuel : Nat) :
    Option (List UInt8) :=
  (bfRun prog (BFState.initial inp) fuel).map BFState.outputBuf

/-! ## 4. Faithfulness: Single Step -/

/-- `bfExecOne` on a non-empty program always returns `some`. -/
private theorem bfExecOne_cons_isSome (i : BFInstruction) (rest : List BFInstruction)
    (s : BFState) : (bfExecOne (i :: rest) s).isSome = true := by
  cases i with
  | moveRight => simp [bfExecOne]
  | moveLeft => simp [bfExecOne]
  | increment => simp [bfExecOne]
  | decrement => simp [bfExecOne]
  | output => simp [bfExecOne]
  | input => simp [bfExecOne]; split <;> simp
  | loop body => simp [bfExecOne]; split <;> simp

/-- Auxiliary: `body ++ [x] ++ rest = body ++ x :: rest`. -/
private theorem append_singleton_append (body : List BFInstruction)
    (x : BFInstruction) (rest : List BFInstruction) :
    body ++ [x] ++ rest = body ++ (x :: rest) := by
  simp [List.append_assoc]

/-- If `bfExecOne` produces a result, the corresponding `BFStep` holds.

This is the key soundness theorem: every computational step corresponds
to a valid step in the operational semantics. The proof is a complete
case analysis on all instruction types with no `sorry`. -/
theorem bfExecOne_implies_step (prog : List BFInstruction) (s : BFState)
    (prog' : List BFInstruction) (s' : BFState)
    (h : bfExecOne prog s = some (prog', s')) :
    BFStep (prog, s) (prog', s') := by
  match prog with
  | [] => simp [bfExecOne] at h
  | BFInstruction.moveRight :: rest =>
    simp [bfExecOne] at h
    obtain ⟨h1, h2⟩ := h
    subst h1; subst h2
    exact BFStep.moveRight rest s
  | BFInstruction.moveLeft :: rest =>
    simp [bfExecOne] at h
    obtain ⟨h1, h2⟩ := h
    subst h1; subst h2
    exact BFStep.moveLeft rest s
  | BFInstruction.increment :: rest =>
    simp [bfExecOne] at h
    obtain ⟨h1, h2⟩ := h
    subst h1; subst h2
    exact BFStep.increment rest s
  | BFInstruction.decrement :: rest =>
    simp [bfExecOne] at h
    obtain ⟨h1, h2⟩ := h
    subst h1; subst h2
    exact BFStep.decrement rest s
  | BFInstruction.output :: rest =>
    simp [bfExecOne] at h
    obtain ⟨h1, h2⟩ := h
    subst h1; subst h2
    exact BFStep.output rest s
  | BFInstruction.input :: rest =>
    simp [bfExecOne] at h
    match hib : s.inputBuf with
    | b :: bs =>
      rw [hib] at h
      simp at h
      obtain ⟨h1, h2⟩ := h
      subst h1; subst h2
      exact BFStep.input_nonempty rest s b bs hib
    | [] =>
      rw [hib] at h
      simp at h
      obtain ⟨h1, h2⟩ := h
      subst h1; subst h2
      exact BFStep.input_empty rest s hib
  | BFInstruction.loop body :: rest =>
    simp only [bfExecOne] at h
    by_cases hcurr : s.current == 0
    · rw [if_pos hcurr] at h
      simp at h
      obtain ⟨h1, h2⟩ := h
      subst h1; subst h2
      have hcurr_prop : s.current = 0 := by
        exact (beq_iff_eq (α := UInt8)).mp hcurr
      exact BFStep.loop_zero body rest s hcurr_prop
    · rw [if_neg hcurr] at h
      simp only [Option.some.injEq, Prod.mk.injEq] at h
      obtain ⟨h1, h2⟩ := h
      subst h2; subst h1
      have hcurr_prop : s.current ≠ 0 := by
        intro heq
        apply hcurr
        exact (beq_iff_eq (α := UInt8)).mpr heq
      -- Goal: BFStep (...) (body ++ BFInstruction.loop body :: rest, s)
      -- BFStep.loop_nonzero gives: body ++ [BFInstruction.loop body] ++ rest
      -- Show these are equal:
      show BFStep (BFInstruction.loop body :: rest, s)
                  (body ++ [BFInstruction.loop body] ++ rest, s)
      exact BFStep.loop_nonzero body rest s hcurr_prop

/-! ## 5. Faithfulness: Multi-Step -/

/-- If `bfRun` terminates, there exists a `BFMultiStep` derivation.

If `bfRun prog s fuel = some s'`, then there exists `n ≤ fuel` such that
`BFMultiStep n (prog, s) ([], s')`. This connects the computable interpreter
to the inductive semantics, establishing that every successful execution
trace has a corresponding derivation tree. -/
theorem bfRun_agrees_with_step (prog : List BFInstruction) (s : BFState)
    (fuel : Nat) (finalState : BFState)
    (h : bfRun prog s fuel = some finalState) :
    ∃ n : Nat, n ≤ fuel ∧ BFMultiStep n (prog, s) ([], finalState) := by
  induction fuel generalizing prog s with
  | zero =>
    simp only [bfRun] at h
    by_cases hempty : prog.isEmpty
    · rw [if_pos hempty] at h
      have hprog : prog = [] := by
        cases prog with
        | nil => rfl
        | cons _ _ => simp [List.isEmpty] at hempty
      subst hprog
      have heq : s = finalState := by simpa using h
      subst heq
      exact ⟨0, Nat.le_refl 0, BFMultiStep.refl ([], s)⟩
    · rw [if_neg hempty] at h
      exact absurd h (by simp)
  | succ n ih =>
    unfold bfRun at h
    match hexec : bfExecOne prog s with
    | none =>
      rw [hexec] at h
      have hprog : prog = [] := by
        cases prog with
        | nil => rfl
        | cons i rest =>
          have := bfExecOne_cons_isSome i rest s
          rw [hexec] at this
          simp at this
      subst hprog
      have heq : s = finalState := by simpa using h
      subst heq
      exact ⟨0, Nat.zero_le _, BFMultiStep.refl ([], s)⟩
    | some (prog'', s'') =>
      rw [hexec] at h
      have hrun : bfRun prog'' s'' n = some finalState := by simpa using h
      have hstep := bfExecOne_implies_step prog s prog'' s'' hexec
      obtain ⟨m, hle, hmulti⟩ := ih prog'' s'' hrun
      exact ⟨m + 1, by omega,
             BFMultiStep.step m (prog, s) (prog'', s'') ([], finalState) hstep hmulti⟩

/-! ## 6. The ByteArray interpreter — retained as the subject of a refutation

**Status (session 904, `prop-2026-09-09-003`, option A).** From its
introduction until s904 this section attached `@[implemented_by bfRunImplFast]`
to `bfRun` and `@[implemented_by bfRunOnInputImplFast]` to `bfRunOnInput`, so
that `native_decide` and `#eval` ran a 4096-cell `ByteArray` tape instead of the
spec's `tape : Int → UInt8`. Both attributes were REMOVED in s904. The fast
interpreter is kept only so that the kernel can state, in this file and against
the real definitions rather than a copy, exactly what was wrong with the swap:

* `bfRunOnInputImplFast_ne_bfRunOnInput` — the fast interpreter is NOT
  extensionally equal to `bfRunOnInput`. Witness: the three-instruction program
  `bfNegCellWitness = [.moveLeft, .increment, .output]`. The spec writes cell
  `-1` and reads back `1`; the fast tape has no cell `-1`, silently drops the
  write, and outputs `0`. Both evaluations are `decide +kernel`, zero axioms.
* `nonneg_window_impl_agreement_yields_false` — the same fact in hypothesis form
  over an abstract `impl`, so the record survives any later deletion of the
  fast interpreter.

**Why this is a soundness repair, not an optimisation choice.** `@[implemented_by]`
carries no proof obligation, and `native_decide` evaluates through the compiled
path, so every `native_decide` fact about `bfRun*` was really a fact about
`bfRunImplFast` — and the two disagree. From `decide +kernel` (`some [1]`) and
`native_decide` (`some [0]`) on the witness program, `False` closed (s903 audit
probe). A pointer-range trace over the spec shows every live BF program stays
inside `[0, 4096)`, so no live theorem was actually false; but 8 of the 23
load-bearing `native_decide` axioms in the closure of `gapDetectorBitmap_correct`
assert that cells `-601..-2` are zero after a run, and under the swap those 600
checks per run were true BY CONSTRUCTION of `BFStateFast.toBFState` (which
returns `0` off its window). They are real checks now.

**What the fast path was said to buy, and what it actually cost to drop.** The
sentence this header used to carry — each tape closure "compiled as a separate C
function … the root cause of ~45 min build times" — is refuted by measurement:
the closure is a runtime value compiled once, and the compiled SPEC runs the
heaviest bitmap check (256 programs × 22 000 fuel) in 1.1 s. What is slow is
the spec tape's O(writes)-per-lookup closure chain against an O(1) array, on
the one theorem family that performs ~1200 lookups on each of ~16 000 runs: the
four `scanBody_wideTapeCheck_*` in `GapCorrectnessStructureScanChecks.lean`,
≈3.6 min each, ≈15 min of build in total. Mischa priced and accepted that cost
in s904.

**Trust base after s904.** `native_decide` remains at 34 sites in this subtree
(`GapCorrectnessComputation`, `GapCorrectnessFrames`,
`GapCorrectnessStructureNative`, `GapCorrectnessStructureScanChecks`), every
one a `bfRun*` evaluation in the 10⁵–10⁷ interpreter-step range where kernel
reduction dies (the full 256-case `phases14` check did not finish in 28 min
under `decide +kernel`, s903). Each generates a per-use axiom
`<decl>._native.native_decide.ax_N_M` on this toolchain (v4.30.0-rc1) — NOT
`Lean.ofReduceBool`, which appears in no declaration closure in this
repository. Those sites now evaluate the SPEC through the compiler: compiler
trust, and nothing deeper. Eight further sites that never mention `bfRun` were
converted to kernel `decide` in s904 (five of them load-bearing on
`gapDetectorBitmap_correct`). `it_from_bit` and `gapDetectorUnary_correct` were
and remain the bare kernel trio (`propext`, `Classical.choice`, `Quot.sound`).
See docs/AXIOM-LEDGER.md section 3. -/

/-- Fast BF state using ByteArray instead of closure-chain tape.
    Tape cell i maps to `cells[i]` for 0 ≤ i < cells.size, else 0. -/
private structure BFStateFast where
  cells     : ByteArray
  pointer   : Int
  inputBuf  : List UInt8
  outputBuf : List UInt8

private def BFStateFast.tapeSize : Nat := 4096

/-- Read the byte at the current pointer position. -/
private def BFStateFast.getCurrent (sf : BFStateFast) : UInt8 :=
  let idx := sf.pointer.toNat
  if sf.pointer ≥ 0 && idx < sf.cells.size then sf.cells.get! idx else 0

/-- Write a byte at the current pointer position. -/
private def BFStateFast.writeCurrent (sf : BFStateFast) (v : UInt8) : BFStateFast :=
  if h : sf.pointer ≥ 0 ∧ sf.pointer.toNat < sf.cells.size then
    { sf with cells := sf.cells.set sf.pointer.toNat v h.2 }
  else sf

/-- Create a fast initial state (all-zero tape). -/
private def BFStateFast.initial (inp : List UInt8) : BFStateFast :=
  { cells := ByteArray.mk (Array.replicate BFStateFast.tapeSize 0)
    pointer := 0
    inputBuf := inp
    outputBuf := [] }

/-- Convert BFState to BFStateFast by sampling the tape function. -/
private def BFStateFast.ofBFState (s : BFState) : BFStateFast :=
  { cells := ByteArray.mk (Array.ofFn (n := BFStateFast.tapeSize) (fun i => s.tape i.val))
    pointer := s.pointer
    inputBuf := s.inputBuf
    outputBuf := s.outputBuf }

/-- Convert BFStateFast back to BFState. -/
private def BFStateFast.toBFState (sf : BFStateFast) : BFState :=
  { tape := fun i =>
      let idx := i.toNat
      if i ≥ 0 && idx < sf.cells.size then sf.cells.get! idx else 0
    pointer := sf.pointer
    inputBuf := sf.inputBuf
    outputBuf := sf.outputBuf }

/-- Fast single-step BF execution on BFStateFast. -/
private def bfExecOneFast (prog : List BFInstruction) (sf : BFStateFast) :
    Option (List BFInstruction × BFStateFast) :=
  match prog with
  | [] => none
  | BFInstruction.moveRight :: rest =>
    some (rest, { sf with pointer := sf.pointer + 1 })
  | BFInstruction.moveLeft :: rest =>
    some (rest, { sf with pointer := sf.pointer - 1 })
  | BFInstruction.increment :: rest =>
    some (rest, sf.writeCurrent (sf.getCurrent + 1))
  | BFInstruction.decrement :: rest =>
    some (rest, sf.writeCurrent (sf.getCurrent - 1))
  | BFInstruction.output :: rest =>
    some (rest, { sf with outputBuf := sf.outputBuf ++ [sf.getCurrent] })
  | BFInstruction.input :: rest =>
    match sf.inputBuf with
    | b :: bs => some (rest, { (sf.writeCurrent b) with inputBuf := bs })
    | [] => some (rest, sf.writeCurrent 0)
  | BFInstruction.loop body :: rest =>
    if sf.getCurrent == 0 then
      some (rest, sf)
    else
      some (body ++ [BFInstruction.loop body] ++ rest, sf)

/-- Fast fuel-bounded BF execution on BFStateFast. -/
private def bfRunFast (prog : List BFInstruction) (sf : BFStateFast) :
    Nat → Option BFStateFast
  | 0 => if prog.isEmpty then some sf else none
  | fuel + 1 =>
    match bfExecOneFast prog sf with
    | none => some sf
    | some (prog', sf') => bfRunFast prog' sf' fuel

/-- The ByteArray-tape run, converting `BFState ↔ BFStateFast` at the
    boundaries. Until s904 this was `@[implemented_by]`-swapped in for `bfRun`;
    it is retained only as the subject of the refutation below. -/
private def bfRunImplFast (prog : List BFInstruction) (s : BFState) (fuel : Nat) :
    Option BFState :=
  (bfRunFast prog (BFStateFast.ofBFState s) fuel).map BFStateFast.toBFState

/-- The ByteArray-tape run on a fresh input state. Until s904 this was
    `@[implemented_by]`-swapped in for `bfRunOnInput`; retained as the subject
    of `bfRunOnInputImplFast_ne_bfRunOnInput`. -/
private def bfRunOnInputImplFast (prog : List BFInstruction) (inp : List UInt8)
    (fuel : Nat) : Option (List UInt8) :=
  (bfRunFast prog (BFStateFast.initial inp) fuel).map BFStateFast.outputBuf

-- s904: `attribute [implemented_by bfRunImplFast] bfRun` and
-- `attribute [implemented_by bfRunOnInputImplFast] bfRunOnInput` were REMOVED here
-- (prop-2026-09-09-003, option A). The theorems below are why.

/-! ### 6a. Kernel refutation of the `@[implemented_by]` swap (session 904)

Three instructions: step left off the origin, increment, output. The spec tape
is `Int → UInt8`, so cell `-1` exists and is written; the fast tape's window is
`[0, 4096)`, so the write is dropped. -/

/-- The witness program for the spec/fast disagreement. -/
def bfNegCellWitness : List BFInstruction :=
  [BFInstruction.moveLeft, BFInstruction.increment, BFInstruction.output]

/-- **Kernel fact.** The spec interpreter writes at cell `-1` and reads it back. -/
theorem bfRunOnInput_bfNegCellWitness :
    bfRunOnInput bfNegCellWitness [] 10 = some [1] := by
  decide +kernel

/-- **Kernel fact.** The ByteArray interpreter has no cell `-1` and outputs `0`
    on the same program. The kernel CAN evaluate the `ByteArray` code — this is
    `decide +kernel` against the real private definition, not a copy. -/
private theorem bfRunOnInputImplFast_bfNegCellWitness :
    bfRunOnInputImplFast bfNegCellWitness [] 10 = some [0] := by
  decide +kernel

/-- **Unconditional refutation of the s7xx `@[implemented_by]` swap.** The fast
    interpreter is not extensionally equal to `bfRunOnInput`, so an attribute
    that made `native_decide` evaluate the former in place of the latter was
    unsound. Zero axioms: both sides are kernel evaluations. -/
theorem bfRunOnInputImplFast_ne_bfRunOnInput :
    bfRunOnInputImplFast ≠ bfRunOnInput := by
  intro h
  have hc := congrFun (congrFun (congrFun h bfNegCellWitness) []) 10
  rw [bfRunOnInputImplFast_bfNegCellWitness, bfRunOnInput_bfNegCellWitness] at hc
  exact absurd hc (by decide)

/-- **Hypothesis-form refutation of what the attribute silently asserted.** Any
    implementation that answers `some [0]` on `bfNegCellWitness` is not
    extensionally equal to `bfRunOnInput`. Stated over an abstract `impl` so the
    record survives deletion of the fast interpreter. -/
theorem nonneg_window_impl_agreement_yields_false
    (impl : List BFInstruction → List UInt8 → Nat → Option (List UInt8))
    (hagree : ∀ prog inp fuel, impl prog inp fuel = bfRunOnInput prog inp fuel)
    (hwindow : impl bfNegCellWitness [] 10 = some [0]) : False := by
  rw [hagree, bfRunOnInput_bfNegCellWitness] at hwindow
  exact absurd hwindow (by decide)

assert_pure_kernel bfRunOnInput_bfNegCellWitness
assert_pure_kernel bfRunOnInputImplFast_ne_bfRunOnInput
assert_pure_kernel nonneg_window_impl_agreement_yields_false

/-! ## 7. Demonstrations -/

-- Helper: parse and run a BF program
private def runBF (src : String) (inp : List UInt8 := []) (fuel : Nat := 1000) :
    Option (List UInt8) :=
  match bfParse src with
  | some prog => bfRunOnInput prog inp fuel
  | none => none

-- Also expose the full state for inspection
private def runBFState (src : String) (inp : List UInt8 := []) (fuel : Nat := 1000) :
    Option BFState :=
  match bfParse src with
  | some prog => bfRun prog (BFState.initial inp) fuel
  | none => none

-- Demo 1: `+++` on empty tape → cell 0 = 3
#eval do
  let s ← runBFState "+++"
  return s.tape 0  -- expected: 3

-- Demo 2: `,.` (echo) with input [42] → output [42]
#eval runBF ",." [42]  -- expected: some [42]

-- Demo 3: `+++[.-]` → output [3, 2, 1]
#eval runBF "+++[.-]"  -- expected: some [3, 2, 1]

end PhysProof
