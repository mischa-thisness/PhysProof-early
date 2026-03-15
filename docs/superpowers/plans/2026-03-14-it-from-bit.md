# It from Bit Implementation Plan

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a 7-file Lean 4 module that formalizes Wheeler's "It from Bit" by implementing BF programs that detect spectral gaps, proving the interpreter faithful to operational semantics, and bridging the result to the existing `HasMassGap` definition.

**Architecture:** Two-layer split. Layer 1 defines BF syntax/semantics. Layer 2 builds three parallel tracks (interpreter, gap detector, Turing completeness). Layers 3-4 compose proofs upward. A bridge file in `Targets/` connects to the Analysis track's `SpectralMeasure.lean`. All Foundations files are self-contained — only the bridge imports from Analysis.

**Tech Stack:** Lean 4 (v4.29.0-rc6), Mathlib v4.29.0-rc6. No external dependencies beyond what PhysProof already uses.

**Spec:** `docs/superpowers/specs/2026-03-14-it-from-bit-design.md`

---

## File Structure

```
PhysProof/
├── PhysProof/
│   ├── Foundations/
│   │   └── ItFromBit/
│   │       ├── Brainfuck.lean        # Layer 1: BF syntax, Step relation, parser (~250 lines)
│   │       ├── Interpreter.lean      # Layer 2: fuel-bounded interpreter (~180 lines)
│   │       ├── GapDetector.lean      # Layer 2: BF programs + encodings (~230 lines)
│   │       ├── TuringComplete.lean   # Layer 2: register machine compilation (~90 lines)
│   │       ├── GapCorrectness.lean   # Layer 3: BF programs compute hasGap (~120 lines)
│   │       └── ItFromBit.lean        # Layer 4: capstone meta-theorem (~90 lines)
│   └── Targets/
│       └── ItFromBitBridge.lean      # Bridge to HasMassGap (~60 lines)
├── PhysProof.lean                    # Add 7 import lines
```

**Dependency DAG (build order):**
```
Brainfuck ─────┬──→ Interpreter ───┬──→ GapCorrectness ──→ ItFromBit
               ├──→ GapDetector ───┘                           │
               └──→ TuringComplete                             ▼
                                                    ItFromBitBridge
                                                    (+ SpectralMeasure)
```

**Key design decisions:**
- `Brainfuck.lean` and `Interpreter.lean` are fully computable — NO `noncomputable section`
- `GapDetector.lean`, `GapCorrectness.lean`, `ItFromBit.lean` are also computable
- Only `ItFromBitBridge.lean` uses `noncomputable section` (it touches `SpectralMeasure`)
- All files use `namespace PhysProof`, `set_option autoImplicit false`
- BF `State.tape` uses `ℤ → UInt8` (infinite tape, integer-indexed)
- `FiniteSpectrum := List ℕ` — simple, no invariants at the type level

---

## Chunk 1: BF Language Foundation

### Task 1: Create Brainfuck.lean — Syntax and State

**Files:**
- Create: `PhysProof/Foundations/ItFromBit/Brainfuck.lean`

This is the foundation file. It defines the BF instruction set, machine state, small-step operational semantics, parser, and roundtrip proof. This file is fully computable (no `noncomputable`).

- [ ] **Step 1: Create file with header, imports, and Instruction type**

```lean
/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: PhysProof Contributors
-/

/-!
# Brainfuck: Syntax and Operational Semantics

This file defines the Brainfuck programming language in Lean 4:
an instruction set, machine state (infinite tape of bytes), small-step
operational semantics, and a parser with a roundtrip proof.

Brainfuck is the computational substrate for Wheeler's "It from Bit" —
the most primitive programming language encoding binary choices.

## Main definitions

* `Instruction` — the 7 BF instructions (6 atomic + `loop`)
* `State` — tape (ℤ → UInt8), pointer, input/output buffers
* `Step` — small-step operational semantics as an inductive relation
* `MultiStep` — reflexive transitive closure of `Step`
* `parse` — recursive descent parser from String to `List Instruction`
* `toString` — pretty-printer (inverse of parse)

## References

* Müller (1993), Brainfuck language specification
* Wheeler (1990), "Information, Physics, Quantum: The Search for Links"
-/

set_option autoImplicit false

namespace PhysProof

/-- A Brainfuck instruction. The `loop` constructor holds a list of
body instructions, representing `[body]` in BF source. -/
inductive Instruction : Type where
  | moveRight  : Instruction
  | moveLeft   : Instruction
  | increment  : Instruction
  | decrement  : Instruction
  | output     : Instruction
  | input      : Instruction
  | loop       : List Instruction → Instruction
  deriving Repr, DecidableEq, Inhabited
```

- [ ] **Step 2: Add State definition**

```lean
/-- The state of a Brainfuck machine.
- `tape`: an infinite tape of bytes, indexed by integers
- `pointer`: current head position on the tape
- `inputBuf`: remaining input bytes (consumed by `,`)
- `outputBuf`: accumulated output bytes (appended by `.`) -/
structure State where
  tape      : ℤ → UInt8
  pointer   : ℤ
  inputBuf  : List UInt8
  outputBuf : List UInt8
  deriving Inhabited

/-- Initial state: zero tape, pointer at origin, given input, no output. -/
def initialState (inp : List UInt8) : State where
  tape      := fun _ => 0
  pointer   := 0
  inputBuf  := inp
  outputBuf := []

/-- Read the byte under the pointer. -/
def State.current (s : State) : UInt8 :=
  s.tape s.pointer

/-- Write a byte at the pointer position. -/
def State.write (s : State) (v : UInt8) : State :=
  { s with tape := fun i => if i = s.pointer then v else s.tape i }
```

- [ ] **Step 3: Add small-step operational semantics (`Step` relation)**

Define `Step` as an inductive proposition relating `(List Instruction × State)` pairs. One constructor per instruction type.

```lean
/-- Small-step operational semantics for Brainfuck.
`Step (prog, s) (prog', s')` means executing the first instruction of
`prog` in state `s` yields remaining program `prog'` and new state `s'`. -/
inductive Step : List Instruction × State → List Instruction × State → Prop where
  | moveRight (rest : List Instruction) (s : State) :
      Step (Instruction.moveRight :: rest, s)
           (rest, { s with pointer := s.pointer + 1 })
  | moveLeft (rest : List Instruction) (s : State) :
      Step (Instruction.moveLeft :: rest, s)
           (rest, { s with pointer := s.pointer - 1 })
  | increment (rest : List Instruction) (s : State) :
      Step (Instruction.increment :: rest, s)
           (rest, s.write (s.current + 1))
  | decrement (rest : List Instruction) (s : State) :
      Step (Instruction.decrement :: rest, s)
           (rest, s.write (s.current - 1))
  | output (rest : List Instruction) (s : State) :
      Step (Instruction.output :: rest, s)
           (rest, { s with outputBuf := s.outputBuf ++ [s.current] })
  | input_nonempty (rest : List Instruction) (s : State) (b : UInt8) (bs : List UInt8) :
      Step (Instruction.input :: rest, { s with inputBuf := b :: bs })
           (rest, { s.write b with inputBuf := bs })
  | input_empty (rest : List Instruction) (s : State) :
      Step (Instruction.input :: rest, { s with inputBuf := [] })
           (rest, s.write 0)
  | loop_zero (body rest : List Instruction) (s : State) (h : s.current = 0) :
      Step (Instruction.loop body :: rest, s)
           (rest, s)
  | loop_nonzero (body rest : List Instruction) (s : State) (h : s.current ≠ 0) :
      Step (Instruction.loop body :: rest, s)
           (body ++ [Instruction.loop body] ++ rest, s)

/-- Multi-step execution: the reflexive-transitive closure of Step. -/
inductive MultiStep : ℕ → List Instruction × State → List Instruction × State → Prop where
  | refl (cfg : List Instruction × State) : MultiStep 0 cfg cfg
  | step (n : ℕ) (c₁ c₂ c₃ : List Instruction × State) :
      Step c₁ c₂ → MultiStep n c₂ c₃ → MultiStep (n + 1) c₁ c₃
```

- [ ] **Step 4: Prove step_deterministic**

```lean
/-- The small-step relation is deterministic: each configuration has
at most one successor. -/
theorem step_deterministic (cfg : List Instruction × State)
    (s₁ s₂ : List Instruction × State)
    (h₁ : Step cfg s₁) (h₂ : Step cfg s₂) : s₁ = s₂ := by
  cases h₁ <;> cases h₂ <;> simp_all
  -- The loop cases need the zero/nonzero hypotheses to resolve
  case loop_zero.loop_nonzero h₁ h₂ => exact absurd h₁ h₂
  case loop_nonzero.loop_zero h₁ h₂ => exact absurd h₂ h₁
```

Note: The actual proof may need case-by-case adjustments depending on how Lean's `cases` tactic handles the `input` constructors (which pattern match on `inputBuf`). If `simp_all` doesn't close all cases, split manually and use `rfl` or `congr` on the remaining goals. The key insight is that each instruction head determines a unique constructor, and the only overlap is `loop_zero` vs `loop_nonzero` which are distinguished by the `current = 0` hypothesis.

- [ ] **Step 5: Add parser**

```lean
/-- Parse a BF source string into an instruction list.
Non-BF characters are ignored. Returns `none` on unmatched brackets. -/
partial def parse (s : String) : Option (List Instruction) :=
  let chars := s.toList
  match parseChars chars with
  | some (instrs, []) => some instrs
  | _ => none
where
  /-- Parse characters, returning remaining unparsed chars. -/
  parseChars : List Char → Option (List Instruction × List Char)
    | [] => some ([], [])
    | '>' :: rest => do let (instrs, rem) ← parseChars rest
                        return (Instruction.moveRight :: instrs, rem)
    | '<' :: rest => do let (instrs, rem) ← parseChars rest
                        return (Instruction.moveLeft :: instrs, rem)
    | '+' :: rest => do let (instrs, rem) ← parseChars rest
                        return (Instruction.increment :: instrs, rem)
    | '-' :: rest => do let (instrs, rem) ← parseChars rest
                        return (Instruction.decrement :: instrs, rem)
    | '.' :: rest => do let (instrs, rem) ← parseChars rest
                        return (Instruction.output :: instrs, rem)
    | ',' :: rest => do let (instrs, rem) ← parseChars rest
                        return (Instruction.input :: instrs, rem)
    | '[' :: rest => do let (body, rest') ← parseChars rest
                        match rest' with
                        | ']' :: rest'' =>
                          let (instrs, rem) ← parseChars rest''
                          return (Instruction.loop body :: instrs, rem)
                        | _ => none
    | ']' :: rest => some ([], ']' :: rest)  -- return to caller at loop boundary
    | _ :: rest => parseChars rest  -- skip non-BF characters
```

**Parser termination strategy:** Prefer making `parse` total using well-founded recursion on `List.length` rather than `partial`. This enables `parse_toString` to be proved sorry-free. The key insight: `parseChars` always consumes at least one character per recursive call, and the `[` case returns when `]` is found (which reduces the remaining list). Use `decreasing_by omega` or `termination_by chars => chars.length`.

If well-founded recursion proves too difficult, fall back to `partial def` — but document this as a deviation from the spec's sorry-free policy for `Brainfuck.lean`, and sorry `parse_toString` with a note that refactoring to total recursion would unblock it.

- [ ] **Step 6: Add toString and parse_toString roundtrip**

```lean
/-- Convert an instruction list back to BF source string. -/
def Instruction.toStr : Instruction → String
  | .moveRight  => ">"
  | .moveLeft   => "<"
  | .increment  => "+"
  | .decrement  => "-"
  | .output     => "."
  | .input      => ","
  | .loop body  => "[" ++ String.join (body.map Instruction.toStr) ++ "]"

/-- Convert an instruction list to a BF source string. -/
def instrListToString (prog : List Instruction) : String :=
  String.join (prog.map Instruction.toStr)

/-- Parsing the string representation of a program yields the original program.
This theorem is a key sorry-free target per the spec. -/
theorem parse_toString (prog : List Instruction) :
    parse (instrListToString prog) = some prog := by
  sorry
  -- SORRY STATUS: Roundtrip proof for parser/printer — SHOULD BE SORRY-FREE
  -- DIFFICULTY: Medium — structural induction on Instruction, case split on loop
  -- STRATEGY: Induction on prog. The key case is `loop body`:
  --   show that parseChars sees '[', recurses into body (by IH), sees ']',
  --   then continues with the rest. The non-BF-character skip case is vacuous
  --   since toString only produces BF characters.
  -- IMPORTANT: This is provable only if `parse` uses well-founded recursion
  --   (not `partial`). The executor MUST attempt to prove this. If the proof
  --   is blocked by `partial`, refactor `parse` to be total first.
```

- [ ] **Step 7: Close namespace, verify file compiles**

```lean
end PhysProof
```

Run: `cd /Users/m/projects/PhysProof && lake build PhysProof.Foundations.ItFromBit.Brainfuck`
Expected: Compiles with at most sorry warnings. Zero errors.

- [ ] **Step 8: Commit**

```bash
git add PhysProof/Foundations/ItFromBit/Brainfuck.lean
git commit -m "feat(ItFromBit): add Brainfuck syntax, semantics, and parser (Layer 1)"
```

---

### Task 2: Create Interpreter.lean — Fuel-Bounded Execution

**Files:**
- Create: `PhysProof/Foundations/ItFromBit/Interpreter.lean`

Fully computable. No `noncomputable`.

- [ ] **Step 1: Create file with header and imports**

```lean
/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: PhysProof Contributors
-/
import PhysProof.Foundations.ItFromBit.Brainfuck

/-!
# Brainfuck Interpreter

A fuel-bounded interpreter for Brainfuck, proved faithful to the small-step
operational semantics defined in `Brainfuck.lean`.

The interpreter executes up to `fuel` steps and returns `none` on exhaustion
or `some finalState` on termination (empty instruction list).

## Main definitions

* `run` — execute BF instructions with a fuel bound
* `runOnInput` — convenience wrapper: bytes in → bytes out
* `run_agrees_with_step` — the interpreter follows the `Step` relation

## References

* Müller (1993), Brainfuck language specification
-/

set_option autoImplicit false

namespace PhysProof
```

- [ ] **Step 2: Add `execOne` helper and `run` function**

```lean
/-- Execute a single BF instruction, returning the new (program, state) pair.
This is the computational counterpart of the `Step` relation. -/
def execOne (prog : List Instruction) (s : State) :
    Option (List Instruction × State) :=
  match prog with
  | [] => none  -- halted
  | Instruction.moveRight :: rest =>
      some (rest, { s with pointer := s.pointer + 1 })
  | Instruction.moveLeft :: rest =>
      some (rest, { s with pointer := s.pointer - 1 })
  | Instruction.increment :: rest =>
      some (rest, s.write (s.current + 1))
  | Instruction.decrement :: rest =>
      some (rest, s.write (s.current - 1))
  | Instruction.output :: rest =>
      some (rest, { s with outputBuf := s.outputBuf ++ [s.current] })
  | Instruction.input :: rest =>
      match s.inputBuf with
      | b :: bs => some (rest, { s.write b with inputBuf := bs })
      | []      => some (rest, s.write 0)
  | Instruction.loop body :: rest =>
      if s.current = 0 then
        some (rest, s)
      else
        some (body ++ [Instruction.loop body] ++ rest, s)

/-- Execute a BF program for up to `fuel` steps.
Returns `some finalState` if the program halts (instruction list becomes empty),
`none` if fuel is exhausted before halting. -/
def run (prog : List Instruction) (s : State) : ℕ → Option State
  | 0 => if prog.isEmpty then some s else none
  | fuel + 1 =>
    if prog.isEmpty then some s
    else match execOne prog s with
    | none => some s  -- shouldn't happen if prog is nonempty, but safe
    | some (prog', s') => run prog' s' fuel

/-- Run a BF program on given input bytes, returning output bytes. -/
def runOnInput (prog : List Instruction) (inp : List UInt8) (fuel : ℕ) :
    Option (List UInt8) :=
  (run prog (initialState inp) fuel).map State.outputBuf
```

- [ ] **Step 3: Prove execOne agrees with Step**

This theorem MUST be sorry-free per the spec. Complete all cases exhaustively.

```lean
/-- execOne is the computational counterpart of Step:
if execOne produces a result, Step holds for the same transition. -/
theorem execOne_implies_step (prog : List Instruction) (s : State)
    (prog' : List Instruction) (s' : State)
    (h : execOne prog s = some (prog', s')) :
    Step (prog, s) (prog', s') := by
  -- Case split on the head instruction of prog. Each case unfolds execOne,
  -- extracts equalities from h, and applies the corresponding Step constructor.
  match prog with
  | [] => simp [execOne] at h
  | Instruction.moveRight :: rest =>
      simp [execOne] at h; obtain ⟨rfl, rfl⟩ := h; exact Step.moveRight rest s
  | Instruction.moveLeft :: rest =>
      simp [execOne] at h; obtain ⟨rfl, rfl⟩ := h; exact Step.moveLeft rest s
  | Instruction.increment :: rest =>
      simp [execOne] at h; obtain ⟨rfl, rfl⟩ := h; exact Step.increment rest s
  | Instruction.decrement :: rest =>
      simp [execOne] at h; obtain ⟨rfl, rfl⟩ := h; exact Step.decrement rest s
  | Instruction.output :: rest =>
      simp [execOne] at h; obtain ⟨rfl, rfl⟩ := h; exact Step.output rest s
  | Instruction.input :: rest =>
      simp [execOne] at h
      -- Split on inputBuf
      cases hin : s.inputBuf with
      | nil => simp [hin] at h; obtain ⟨rfl, rfl⟩ := h; exact Step.input_empty rest s
      | cons b bs => simp [hin] at h; obtain ⟨rfl, rfl⟩ := h; exact Step.input_nonempty rest s b bs
  | Instruction.loop body :: rest =>
      simp [execOne] at h
      -- Split on s.current = 0
      by_cases hc : s.current = 0
      · simp [hc] at h; obtain ⟨rfl, rfl⟩ := h; exact Step.loop_zero body rest s hc
      · simp [hc] at h; obtain ⟨rfl, rfl⟩ := h; exact Step.loop_nonzero body rest s hc
```

Note: The exact `simp` invocations may need adjustment. If `simp [execOne]` doesn't fully unfold, try `unfold execOne at h` or `dsimp [execOne] at h`. The key: each branch is mechanical — unfold, extract, apply constructor. The `input` and `loop` cases need an additional case split (`inputBuf` and `current = 0` respectively). The executor MUST complete all cases without sorry.

- [ ] **Step 4: State the run/MultiStep agreement theorem**

```lean
/-- The fuel-bounded interpreter faithfully follows the Step relation:
if `run` terminates, there exists a multi-step derivation witnessing it.

Per the spec, Interpreter.lean should be sorry-free. This theorem is the
main proof target. Attempt to prove it; sorry only as last resort. -/
theorem run_agrees_with_step (prog : List Instruction) (s s' : State)
    (fuel : ℕ) (h : run prog s fuel = some s') :
    ∃ n, MultiStep n (prog, s) ([], s') := by
  -- SHOULD BE SORRY-FREE. Proof by strong induction on fuel.
  induction fuel generalizing prog s with
  | zero =>
    -- fuel = 0: run returns some s only if prog is empty
    simp [run] at h
    split at h
    · -- prog.isEmpty = true, so prog = []
      exact ⟨0, by rw [h.symm]; exact MultiStep.refl _⟩  -- adjust as needed
    · contradiction
  | succ n ih =>
    -- fuel = n + 1: if prog is empty, done. Otherwise, execOne one step.
    simp [run] at h
    split at h
    · -- prog is empty → halted
      exact ⟨0, by rw [h.symm]; exact MultiStep.refl _⟩
    · -- prog nonempty → execOne then recurse
      sorry
      -- SORRY STATUS: Inductive case of run faithfulness
      -- DIFFICULTY: Medium — need to decompose execOne result and apply IH
      -- STRATEGY: Match on execOne prog s. If some (prog', s'), use
      --   execOne_implies_step to get Step (prog, s) (prog', s'), then
      --   IH to get MultiStep n (prog', s') ([], s'), then combine with
      --   MultiStep.step. The well-foundedness is clear since fuel decreases.
      -- NOTE: The executor should attempt to complete this. The key is
      --   getting the match on execOne to work with the hypothesis h.
```

- [ ] **Step 5: Add #eval demonstrations**

```lean
-- === Demonstrations ===

-- Simple increment: +++ on empty tape → cell 0 = 3
#eval do
  let prog := [Instruction.increment, Instruction.increment, Instruction.increment]
  let result ← run prog (initialState []) 10
  return result.tape 0  -- should be 3

-- Echo: ,. reads one byte and outputs it
#eval do
  let prog := [Instruction.input, Instruction.output]
  let result ← runOnInput prog [42] 10
  return result  -- should be [42]

-- Simple loop: +++[.-] outputs 3, 2, 1
#eval do
  let prog := [Instruction.increment, Instruction.increment, Instruction.increment,
               Instruction.loop [Instruction.output, Instruction.decrement]]
  let result ← runOnInput prog [] 100
  return result  -- should be [3, 2, 1]

end PhysProof
```

- [ ] **Step 6: Build and verify**

Run: `cd /Users/m/projects/PhysProof && lake build PhysProof.Foundations.ItFromBit.Interpreter`
Expected: Compiles. `#eval` demos produce expected outputs. Sorry warnings for agreement theorems.

- [ ] **Step 7: Commit**

```bash
git add PhysProof/Foundations/ItFromBit/Interpreter.lean
git commit -m "feat(ItFromBit): add fuel-bounded BF interpreter (Layer 2)"
```

---

## Chunk 2: Gap Detection and Parallel Tracks

### Task 3: Create GapDetector.lean — BF Programs for Spectral Gaps

**Files:**
- Create: `PhysProof/Foundations/ItFromBit/GapDetector.lean`

This is the creative core — actual BF programs that detect spectral gaps, plus their encodings. Fully computable.

- [ ] **Step 1: Create file header with FiniteSpectrum and hasGap**

```lean
/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: PhysProof Contributors
-/
import PhysProof.Foundations.ItFromBit.Brainfuck
import PhysProof.Foundations.ItFromBit.Interpreter

/-!
# Spectral Gap Detectors in Brainfuck

Two BF programs that detect spectral gaps in finite spectra, plus
the encodings and decodings that bridge between `FiniteSpectrum` and
the BF tape.

The unary detector encodes energy levels as nonzero cells on the tape:
cell `i` is nonzero iff energy level `i` is in the spectrum. It then
scans right from cell 1 looking for the first zero cell — if it finds
one before a nonzero cell, there's a gap.

The bitmap detector packs the spectrum into 32 bytes (256 bits) and
performs the same scan using bit operations.

## Main definitions

* `FiniteSpectrum` — a list of non-negative integer energy levels
* `hasGap` — boolean: does the spectrum have a gap above the ground state?
* `gapDetectorUnaryAST` / `gapDetectorUnaryStr` — the unary BF program
* `gapDetectorBitmapAST` / `gapDetectorBitmapStr` — the bitmap BF program
* `encodeUnary` / `decodeUnary` — spectrum ↔ BF tape (unary encoding)
* `encodeBitmap` / `decodeBitmap` — spectrum ↔ BF tape (bitmap encoding)

## References

* Wheeler (1990), "Information, Physics, Quantum: The Search for Links"
-/

set_option autoImplicit false

namespace PhysProof

/-- A finite non-negative integer spectrum: a list of energy levels.
No sorting or dedup invariant — the encodings and `hasGap` work on
any list. -/
abbrev FiniteSpectrum := List ℕ

/-- Does the spectrum have a gap above the ground state?
Returns `true` iff:
1. 0 is present (ground state exists)
2. At least one positive energy level exists
3. The minimum positive level is > 1 (there's a gap between 0 and it) -/
def hasGap (spec : FiniteSpectrum) : Bool :=
  spec.contains 0 &&
  let positives := spec.filter (· > 0)
  !positives.isEmpty &&
  match positives.minimum? with
  | some m => m > 1
  | none => false
```

Note: The spec uses `0 ∈ spec.toFinset` which requires `Finset` — use `spec.contains 0` instead for computability, or `spec.elem 0` / `0 ∈ spec` with decidable membership. The executor should pick whichever compiles. The key semantic: "0 is in the list AND the smallest positive entry is > 1."

- [ ] **Step 2: Add unary encoding/decoding**

```lean
/-- Encode a spectrum as unary BF input: byte `i` is nonzero iff
energy level `i` is in the spectrum. The input list has length
`max(spec) + 1`. -/
def encodeUnary (spec : FiniteSpectrum) : List UInt8 :=
  match spec.maximum? with
  | none => []
  | some maxVal =>
    List.ofFn (n := maxVal + 1) fun i =>
      if (i : ℕ) ∈ spec then 1 else 0

/-- Decode unary BF output: first output byte nonzero means gap detected. -/
def decodeUnary (out : List UInt8) : Bool :=
  match out with
  | b :: _ => b != 0
  | [] => false
```

- [ ] **Step 3: Design and add the unary gap detector BF program**

The unary gap detector algorithm:
1. Input populates the tape: cell `i` = 1 if energy `i` is present
2. Move right one cell (skip cell 0 = ground state)
3. Scan right: if current cell is 0, we found the gap boundary → output 1
4. If we reach a nonzero cell before finding a zero, keep scanning
5. If the scan ends without finding a gap, output 0

The BF source for this (approximately): `,` to load cells, then navigate and scan.

Actually, the BF program receives input via `,` instructions. The encoding gives us N bytes of input. The program needs to:
1. Read all input bytes onto the tape (`,>` repeated, or a loop)
2. Go back to cell 1
3. Scan right: first zero cell above cell 0 = gap

The unary gap detector is the creative core of this module. The spec requires it to be sorry-free (a concrete definition, not a sorry'd one). Define the AST first as a literal, test with `#eval`, then derive the string.

**Algorithm for unary gap detection:**

The input encoding places 1 in cell `i` if energy level `i` is in the spectrum, 0 otherwise. The tape after loading has length `max(spec) + 1`. The BF program receives this via `,` instructions.

However, the BF `,` instruction reads ONE byte at a time — we can't know how many bytes to read in advance. So the approach is:
1. Use a read loop: `,[>,]` — read first byte, then loop reading bytes and moving right until a 0 byte (end of input, since `,` returns 0 when input is exhausted).
2. After the loop, the pointer is at the first cell beyond the input (which is 0).
3. Go back to cell 1: the number of `<` instructions depends on input length, so we use a scan-left loop.
4. Actually, a simpler approach: DON'T use a read loop. Since `encodeUnary` produces a fixed-length list, and the BF program is generic, use a different strategy.

**Simpler approach — define the AST directly:** Rather than parsing a BF string, define the `List Instruction` directly. This avoids parser complexity and is easier to reason about.

The algorithm, adapted for the unary encoding where the tape is pre-loaded:
- `runOnInput` passes the encoded bytes as `inputBuf` in `initialState`
- The program reads input bytes onto the tape, then scans for the gap pattern

But actually, the simplest correct approach is to note that `runOnInput` provides bytes via `inputBuf`, and the BF `,` instruction reads them sequentially onto the current cell. So:

1. Read all input onto the tape: `,` reads byte 0 (cell 0). `>,` reads byte 1 (cell 1). Etc.
2. But we don't know how many bytes — use the loop `,[>,]` which reads until input gives 0.
3. After the loop exits (current cell = 0), we're past the end of the spectrum.
4. Go back to beginning: `[<]` scans left until a zero cell. But cell 0 might be 1 (if 0 is in spectrum). This won't work cleanly.

**Revised algorithm — two-pass approach:**
Since the encoding is a fixed-size array, and BF can't know the size, the simplest approach is:

1. Read all input: `,>[,>]` — reads first byte, moves right, then loops reading more. When input is exhausted, `,` writes 0 and the loop exits. Now pointer is at first post-input cell (which is 0).
2. Move left once to be at the last input cell: `<`
3. Scan left to cell 0: `[<]` moves left until hitting a zero cell. But this stops at the first ZERO in the spectrum, not necessarily cell 0.

This doesn't work for spectra with gaps (which have zero cells in the middle). Different approach:

**Simplest correct approach — known-size input via separate encoding:**
Instead of trying to read variable-length input in BF, modify `encodeUnary` to use a sentinel: append a marker byte (e.g., 255) at the end. The BF program reads until it sees 255.

Or even simpler: **hard-code the approach in the AST**. The AST can be parameterized per-spectrum-size if needed for the correctness proof, or we can use a simple universal scanner:

```lean
/-- The unary gap detector as a concrete BF AST.

This program assumes input is pre-loaded onto the tape by `runOnInput`.
It reads input bytes onto cells, then checks for a gap:
  1. Read first byte (cell 0 = ground state indicator) with `,`
  2. Move right and read cell 1 with `>,`
  3. If cell 1 is zero, scan right looking for any nonzero cell → gap
  4. If cell 1 is nonzero, first positive level is 1, no gap → output 0

The program reads exactly as many bytes as the input provides (`,` returns
0 when input is exhausted), then analyzes the tape pattern.

BF source equivalent: >,>[<+>-]<[>.<[-]]
(This is a simplified version — the actual implementation below may differ.)
-/
def gapDetectorUnaryAST : List Instruction :=
  -- Read cell 0 (ground state), move to cell 1
  -- This version works on pre-loaded tape via runOnInput:
  -- Cell layout after input: cell[i] = 1 if level i present, 0 otherwise
  --
  -- Algorithm:
  --   Read all input bytes onto tape
  --   Move to cell 1 (skip ground state)
  --   If cell 1 = 0 (gap candidate):
  --     Scan right for any nonzero cell
  --     If found: output 1 (gap exists)
  --     If not found: output 0 (no positive levels)
  --   If cell 1 ≠ 0 (no gap, first positive is adjacent to 0):
  --     Output 0
  sorry
  -- SORRY STATUS: Concrete BF AST for unary gap detection
  -- DIFFICULTY: Medium (creative BF programming)
  -- STRATEGY: The executor must design a working BF program. Start by
  --   defining the AST as a List Instruction literal, test with #eval
  --   on the 4 spec test cases, then finalize. The algorithm is:
  --   read input via repeated `,>`, then scan cell 1 onward.
  --   Key subtlety: BF `,` returns 0 when input exhausted, which
  --   looks the same as a "level not present" encoding. The read loop
  --   must handle this — e.g., use a sentinel in encodeUnary, or
  --   use a fixed number of reads.
  --   FALLBACK: If a correct BF program cannot be designed in-session,
  --   sorry this definition. The module's value is in the types. But
  --   the spec STRONGLY prefers a concrete definition here.
```

**EXECUTOR GUIDANCE for designing the BF program:**

The hardest part is the mismatch between BF's sequential input model and the need to load a variable-length spectrum onto the tape. Two viable approaches:

**Approach A — Sentinel encoding (recommended):** Modify `encodeUnary` to append a sentinel byte (e.g., 2) after the spectrum. The BF program reads bytes until it sees 2, then navigates back to cell 1 and checks for the gap pattern. This makes the BF program simpler at the cost of slightly modifying the encoding.

**Approach B — Fixed read count:** Instead of a variable-length read loop, the correctness theorem `gapDetectorUnary_correct` provides `fuel` as a bound. The AST could read a fixed number of bytes (determined by the spectrum size), but this means the AST must be parameterized — which doesn't match the spec's design of a single fixed AST.

**Approach C — Post-read scan:** Read with `,[>,]` (reads until 0 input). The problem: this stops at the first zero in the spectrum, not at the end of input. Solution: use `encodeUnary` with value 2 instead of 1 for "present", so zeros only appear past the end of input. Then `,[>,]` reads the entire input.

The executor should pick the approach that produces a working `#eval` demo and adjust `encodeUnary`/`decodeUnary` as needed. The spec's `encodeUnary` uses 1/0 encoding, but the executor may adjust to 2/0 if it simplifies the BF program, as long as `hasGap` semantics are preserved.

```lean
/-- The unary gap detector as a BF source string (derived from AST). -/
def gapDetectorUnaryStr : String :=
  instrListToString gapDetectorUnaryAST

/-- The parser roundtrips on the unary detector source. -/
theorem parse_unary :
    parse gapDetectorUnaryStr = some gapDetectorUnaryAST := by
  -- Once gapDetectorUnaryAST is concrete, this should be provable by
  -- native_decide (Lean evaluates the parser at compile time) or rfl.
  sorry
  -- SORRY STATUS: Parser roundtrip for unary detector
  -- DIFFICULTY: Easy (once AST is concrete) — native_decide or rfl
```

- [ ] **Step 4: Add bitmap encoding/decoding**

```lean
/-- Encode a spectrum as a 256-bit bitmap packed into 32 bytes.
Bit `i` of byte `i/8` is set iff energy level `i` is in the spectrum.
Only supports energy levels 0-255. -/
def encodeBitmap (spec : FiniteSpectrum) : List UInt8 :=
  List.ofFn (n := 32) fun byteIdx =>
    let byte : UInt8 := spec.foldl (init := (0 : UInt8)) fun acc level =>
      if level / 8 = byteIdx.val then
        acc ||| (1 <<< (level % 8 : ℕ).toUInt8)
      else acc
    byte

/-- Decode bitmap BF output: first output byte nonzero means gap detected. -/
def decodeBitmap (out : List UInt8) : Bool :=
  match out with
  | b :: _ => b != 0
  | [] => false
```

- [ ] **Step 5: Add bitmap gap detector BF program (sorry'd)**

```lean
/-- The bitmap gap detector BF source string.
Operates on 32-byte bitmap input, scanning bits to detect a gap. -/
def gapDetectorBitmapStr : String := sorry
  -- SORRY STATUS: Bitmap gap detector BF source
  -- DIFFICULTY: Medium — requires bit manipulation within bytes in BF
  -- STRATEGY: Unpack bytes to bits, then apply same scan as unary

def gapDetectorBitmapAST : List Instruction := sorry

theorem parse_bitmap :
    parse gapDetectorBitmapStr = some gapDetectorBitmapAST := by
  sorry
  -- SORRY STATUS: Parser roundtrip for bitmap detector
  -- DIFFICULTY: Easy (once source and AST are concrete) — native_decide
```

- [ ] **Step 6: Add #eval demonstrations**

```lean
-- === Demonstrations ===
-- These verify the hasGap specification on concrete spectra.

-- [0, 5, 6]: gap detected (first positive is 5 > 1)
#eval hasGap [0, 5, 6]       -- expected: true

-- [0, 1, 2]: no gap (first positive is 1, contiguous from 0)
#eval hasGap [0, 1, 2]       -- expected: false

-- [0]: no gap (no positive levels)
#eval hasGap [0]              -- expected: false

-- [0, 100]: gap detected (first positive is 100 > 1)
#eval hasGap [0, 100]         -- expected: true

-- [3, 5]: no ground state → no gap (convention: need 0 present)
#eval hasGap [3, 5]           -- expected: false

-- Verify encodings
#eval encodeUnary [0, 5, 6]   -- expected: [1, 0, 0, 0, 0, 1, 1]

-- BF program demonstrations (REQUIRED by spec — these are the key #eval tests):
-- These will only work once gapDetectorUnaryAST is concrete (not sorry'd).
-- If the AST is concrete, uncomment and verify ALL of these:
--
-- #eval runOnInput gapDetectorUnaryAST (encodeUnary [0, 5, 6]) 1000
-- Expected: some [1] (gap detected: first positive is 5 > 1)
--
-- #eval runOnInput gapDetectorUnaryAST (encodeUnary [0, 1, 2]) 1000
-- Expected: some [0] (no gap: first positive is 1)
--
-- #eval runOnInput gapDetectorUnaryAST (encodeUnary [0]) 1000
-- Expected: some [0] (no gap: no positive levels)
--
-- #eval runOnInput gapDetectorUnaryAST (encodeUnary [0, 100]) 1000
-- Expected: some [1] (gap detected: first positive is 100 > 1)
--
-- GATE: If any of these #eval tests produce wrong output, the BF program
-- is incorrect. Debug and fix gapDetectorUnaryAST before proceeding.

end PhysProof
```

- [ ] **Step 7: Build and verify**

Run: `cd /Users/m/projects/PhysProof && lake build PhysProof.Foundations.ItFromBit.GapDetector`
Expected: Compiles. `#eval hasGap` demos produce correct results. Sorry'd BF programs are fine.

- [ ] **Step 8: Commit**

```bash
git add PhysProof/Foundations/ItFromBit/GapDetector.lean
git commit -m "feat(ItFromBit): add gap detector BF programs and encodings (Layer 2)"
```

---

### Task 4: Create TuringComplete.lean — BF is Turing Complete

**Files:**
- Create: `PhysProof/Foundations/ItFromBit/TuringComplete.lean`

This file is independent of the gap detector track — it only imports `Brainfuck.lean`. Mostly sorry'd; the definitions matter more than the proofs.

- [ ] **Step 1: Create full file**

```lean
/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: PhysProof Contributors
-/
import PhysProof.Foundations.ItFromBit.Brainfuck

/-!
# Brainfuck is Turing Complete

We define a simple register machine model and state (but do not prove)
that Brainfuck can simulate any register machine. This establishes
Brainfuck as a universal model of computation.

## Main definitions

* `RMInstruction` — register machine instruction set
* `RegisterMachine` — a register machine program
* `compile` — compile a register machine to BF (sorry'd)
* `brainfuck_simulates_register_machine` — the simulation theorem (sorry'd)

## References

* Böhm (1964), on equivalence of computation models
* Müller (1993), Brainfuck Turing completeness via register machine simulation
-/

set_option autoImplicit false

namespace PhysProof

/-- A register machine instruction. -/
inductive RMInstruction : Type where
  /-- Increment register `r` -/
  | inc (r : ℕ) : RMInstruction
  /-- If register `r` > 0: decrement and continue. Else: jump to `target`. -/
  | decBranch (r : ℕ) (target : ℕ) : RMInstruction
  /-- Halt execution -/
  | halt : RMInstruction
  deriving Repr, DecidableEq

/-- A register machine: a program (list of instructions) and a register count. -/
structure RegisterMachine where
  instructions : List RMInstruction
  numRegisters : ℕ
  deriving Repr

/-- State of a register machine: program counter and register file. -/
structure RMState (numRegs : ℕ) where
  pc : ℕ
  regs : Fin numRegs → ℕ
  deriving Repr

/-- Execute one step of a register machine.
Returns `none` on halt or invalid PC. -/
def rmStep (rm : RegisterMachine) (s : RMState rm.numRegisters) :
    Option (RMState rm.numRegisters) :=
  if h : s.pc < rm.instructions.length then
    match rm.instructions[s.pc] with
    | RMInstruction.halt => none
    | RMInstruction.inc r =>
        if hr : r < rm.numRegisters then
          some { pc := s.pc + 1,
                 regs := Function.update s.regs ⟨r, hr⟩ (s.regs ⟨r, hr⟩ + 1) }
        else some { s with pc := s.pc + 1 }  -- invalid register, skip
    | RMInstruction.decBranch r target =>
        if hr : r < rm.numRegisters then
          if s.regs ⟨r, hr⟩ > 0 then
            some { pc := s.pc + 1,
                   regs := Function.update s.regs ⟨r, hr⟩ (s.regs ⟨r, hr⟩ - 1) }
          else
            some { s with pc := target }
        else some { s with pc := target }
  else none  -- PC out of bounds

/-- Run a register machine for up to `fuel` steps. -/
def rmRun (rm : RegisterMachine) (s : RMState rm.numRegisters) :
    ℕ → Option (RMState rm.numRegisters)
  | 0 => some s
  | fuel + 1 =>
    match rmStep rm s with
    | none => some s  -- halted
    | some s' => rmRun rm s' fuel

/-- Compile a register machine to Brainfuck.
Uses standard tape-region encoding: each register occupies a tape segment
separated by sentinel bytes. -/
def compile (_rm : RegisterMachine) : List Instruction := sorry
  -- SORRY STATUS: Register machine to BF compilation
  -- DIFFICULTY: Hard
  -- STRATEGY: Each register occupies a tape segment separated by sentinel bytes.
  --   Increment = navigate to segment, increment cell.
  --   Decrement-and-branch = navigate, check zero, conditionally jump.
  --   Standard construction from Müller (1993).
  -- REFERENCE: Müller (1993) BF Turing completeness

/-- Brainfuck can simulate any register machine: if the RM halts with
some final register state, the compiled BF program halts with an
equivalent tape encoding of that state. -/
theorem brainfuck_simulates_register_machine
    (rm : RegisterMachine) (s₀ : RMState rm.numRegisters)
    (s_final : RMState rm.numRegisters)
    (fuel_rm : ℕ) (hrun : rmRun rm s₀ fuel_rm = some s_final) :
    ∃ fuel_bf s_bf,
      run (compile rm) (initialState []) fuel_bf = some s_bf := by
  sorry
  -- SORRY STATUS: BF simulates register machines (Turing completeness)
  -- DIFFICULTY: Hard
  -- STRATEGY: Induction on fuel_rm. Each RM step maps to a bounded number
  --   of BF steps (navigation + operation). The tape encoding is an invariant:
  --   after simulating k RM steps, the BF tape encodes the RM state after k steps.
  -- REFERENCE: Böhm (1964), Müller (1993)

end PhysProof
```

- [ ] **Step 2: Build and verify**

Run: `cd /Users/m/projects/PhysProof && lake build PhysProof.Foundations.ItFromBit.TuringComplete`
Expected: Compiles with sorry warnings only.

- [ ] **Step 3: Commit**

```bash
git add PhysProof/Foundations/ItFromBit/TuringComplete.lean
git commit -m "feat(ItFromBit): add register machines and Turing completeness (Layer 2)"
```

---

## Chunk 3: Proof Layers and Bridge

### Task 5: Create GapCorrectness.lean — BF Programs Compute hasGap

**Files:**
- Create: `PhysProof/Foundations/ItFromBit/GapCorrectness.lean`

All theorems sorry'd. The types are the contribution.

- [ ] **Step 1: Create full file**

```lean
/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: PhysProof Contributors
-/
import PhysProof.Foundations.ItFromBit.GapDetector

/-!
# Gap Detector Correctness

The BF gap detector programs correctly compute `hasGap`: given a spectrum
encoded as BF input, the program outputs 1 iff `hasGap` returns `true`.

## Main theorems

* `gapDetectorUnary_correct` — the unary BF program computes `hasGap`
* `gapDetectorBitmap_correct` — the bitmap BF program computes `hasGap`
* `unary_bitmap_agree` — both programs agree on small spectra

## References

* Wheeler (1990), "Information, Physics, Quantum: The Search for Links"
-/

set_option autoImplicit false

namespace PhysProof

/-- The unary gap detector BF program correctly computes `hasGap`.

Given a spectrum encoded via `encodeUnary`, running the BF program
with sufficient fuel produces a single output byte that is 1 iff
`hasGap spec` is true. -/
theorem gapDetectorUnary_correct (spec : FiniteSpectrum) (fuel : ℕ)
    (hfuel : spec.length + 4 ≤ fuel) :
    runOnInput gapDetectorUnaryAST (encodeUnary spec) fuel =
    some [if hasGap spec then 1 else 0] := by
  sorry
  -- SORRY STATUS: Unary gap detector computes hasGap
  -- DIFFICULTY: Medium
  -- STRATEGY: Trace BF execution symbolically. The unary detector scans right
  --   from cell 0 to find the first zero cell above the ground state, then
  --   checks if any nonzero cell exists beyond it. Case split on tape state
  --   at each loop iteration. Fuel bound is linear in spectrum size.

/-- The bitmap gap detector BF program correctly computes `hasGap`
for spectra where all energy levels are < 256 (fit in the bitmap). -/
theorem gapDetectorBitmap_correct (spec : FiniteSpectrum)
    (hbound : ∀ e ∈ spec, e < 256) (fuel : ℕ)
    (hfuel : 256 + 32 ≤ fuel) :
    runOnInput gapDetectorBitmapAST (encodeBitmap spec) fuel =
    some [if hasGap spec then 1 else 0] := by
  sorry
  -- SORRY STATUS: Bitmap gap detector computes hasGap
  -- DIFFICULTY: Medium-Hard
  -- STRATEGY: Similar trace as unary but with bit manipulation within bytes.
  --   Need to reason about UInt8 bit operations (shift, or, and).
  --   The scan logic is the same: find first zero bit above bit 0.

/-- Both gap detector programs agree on spectra that fit in both encodings
(all energy levels < 256). -/
theorem unary_bitmap_agree (spec : FiniteSpectrum)
    (hbound : ∀ e ∈ spec, e < 256)
    (fuel_u fuel_b : ℕ) (hfu : spec.length + 4 ≤ fuel_u) (hfb : 256 + 32 ≤ fuel_b) :
    (runOnInput gapDetectorUnaryAST (encodeUnary spec) fuel_u).map decodeUnary =
    (runOnInput gapDetectorBitmapAST (encodeBitmap spec) fuel_b).map decodeBitmap := by
  sorry
  -- SORRY STATUS: Unary and bitmap detectors agree
  -- DIFFICULTY: Easy (follows from the two correctness theorems)
  -- STRATEGY: Rewrite both sides using gapDetectorUnary_correct and
  --   gapDetectorBitmap_correct, then show decodeUnary and decodeBitmap
  --   extract the same boolean from the output byte.

end PhysProof
```

- [ ] **Step 2: Build and verify**

Run: `cd /Users/m/projects/PhysProof && lake build PhysProof.Foundations.ItFromBit.GapCorrectness`
Expected: Compiles with sorry warnings.

- [ ] **Step 3: Commit**

```bash
git add PhysProof/Foundations/ItFromBit/GapCorrectness.lean
git commit -m "feat(ItFromBit): add gap detector correctness theorems (Layer 3)"
```

---

### Task 6: Create ItFromBit.lean — The Capstone

**Files:**
- Create: `PhysProof/Foundations/ItFromBit/ItFromBit.lean`

The philosophical capstone. Self-contained in Foundations.

- [ ] **Step 1: Create full file**

```lean
/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: PhysProof Contributors
-/
import PhysProof.Foundations.ItFromBit.GapCorrectness

/-!
# It from Bit

> "Every it — every particle, every field of force, even the spacetime
> continuum itself — derives its function, its meaning, its very existence
> entirely — even if in some contexts indirectly — from the apparatus-elicited
> answers to yes-or-no questions, binary choices, bits."
>
> — John Archibald Wheeler, 1990

This file is the capstone of PhysProof's "It from Bit" module. It connects
a propositional notion of spectral gap (`FiniteSpectrumHasGap`) to the
boolean function `hasGap`, and states the meta-theorem that the "it"
(spectral gap) can be detected by "bits" (a Brainfuck computation).

The layered irony is deliberate:
- **Bit:** Brainfuck — pure byte manipulation, the most primitive computational substrate.
- **It:** The spectral (mass) gap — a physical thing.
- **The proof that "it" exists IS "bits":** Lean 4 proofs compile to machine code.
  Type checking is bit manipulation. The verification of physics is computation.
- **The punchline:** The first "bit" of the mass gap proof is a Brainfuck program
  that computes mass gaps. It from bit. Bit from it.

## Main definitions

* `FiniteSpectrumHasGap` — propositional version of spectral gap for finite spectra
* `hasGap_iff_finiteSpectrumHasGap` — boolean ↔ propositional equivalence (sorry-free)
* `it_from_bit` — the meta-theorem: BF detects the same property (sorry'd)

## References

* Wheeler (1990), "Information, Physics, Quantum: The Search for Links"
* Clay Mathematics Institute, Yang-Mills Existence and Mass Gap
-/

set_option autoImplicit false

namespace PhysProof

/-- A finite non-negative integer spectrum has a spectral gap Δ > 0 if:
1. The ground state is at 0 (0 is in the spectrum)
2. The gap Δ is positive
3. Every energy level is either 0 or ≥ Δ (nothing in the gap)
4. There exists an energy level ≥ Δ (the spectrum extends above the gap)

This is the propositional counterpart to the boolean `hasGap`. -/
def FiniteSpectrumHasGap (spec : FiniteSpectrum) (Δ : ℕ) : Prop :=
  0 ∈ spec ∧ Δ > 0 ∧ (∀ e ∈ spec, e = 0 ∨ Δ ≤ e) ∧ (∃ e ∈ spec, Δ ≤ e)

/-- The boolean `hasGap` agrees with the propositional `FiniteSpectrumHasGap`:
`hasGap` returns true if and only if there exists a gap width Δ.

This is a KEY SORRY-FREE TARGET per the spec. The executor MUST attempt
to prove this before resorting to sorry. -/
theorem hasGap_iff_finiteSpectrumHasGap (spec : FiniteSpectrum) :
    hasGap spec = true ↔ ∃ Δ : ℕ, FiniteSpectrumHasGap spec Δ := by
  -- MUST BE SORRY-FREE. Proof sketch:
  constructor
  · -- Forward: hasGap = true → ∃ Δ, FiniteSpectrumHasGap spec Δ
    intro h
    -- Unfold hasGap. Extract: 0 ∈ spec, positives nonempty,
    -- minimum positive m > 1. Take Δ = m.
    -- Then: 0 ∈ spec ✓, Δ > 0 (since m > 1 > 0) ✓,
    -- ∀ e ∈ spec, e = 0 ∨ Δ ≤ e (m is minimum positive) ✓,
    -- ∃ e, Δ ≤ e (m itself) ✓.
    sorry -- Replace with actual proof using simp [hasGap, FiniteSpectrumHasGap],
          -- omega, and case analysis on List.minimum?
  · -- Reverse: ∃ Δ, FiniteSpectrumHasGap spec Δ → hasGap = true
    intro ⟨Δ, h0, hpos, hgap, hexist⟩
    -- Unfold hasGap. Show: 0 ∈ spec (from h0) ✓,
    -- positives nonempty (from hexist, since Δ > 0 and ∃ e ≥ Δ > 0) ✓,
    -- minimum positive > 1 (min positive ≥ Δ > 0, and Δ ≥ 2 because
    --   if Δ = 1 then all positives ≥ 1 which is always true — but wait,
    --   hasGap checks m > 1. If Δ = 1, ∀ e, e = 0 ∨ 1 ≤ e, meaning
    --   contiguous from 0. But hasGap requires m > 1, so Δ must be > 1.
    --   Actually FiniteSpectrumHasGap allows Δ = 1. Need to verify whether
    --   hasGap = true when Δ = 1: minimum positive would be 1, and m > 1
    --   is false. So the reverse direction may need Δ > 1, or the iff may
    --   need FiniteSpectrumHasGap with Δ > 1. CHECK THIS CAREFULLY.
    sorry -- Replace with actual proof
  -- NOTE TO EXECUTOR: The iff may require adjusting FiniteSpectrumHasGap
  -- to require Δ > 1 (matching hasGap's `m > 1` check), or showing that
  -- ∃ Δ, FiniteSpectrumHasGap spec Δ implies the minimum positive is > 1.
  -- Work through the edge case Δ = 1 carefully. If FiniteSpectrumHasGap
  -- allows Δ = 1, the iff may be false in the reverse direction — fix by
  -- requiring Δ > 1 in FiniteSpectrumHasGap or adjusting hasGap.
  -- The spec defines FiniteSpectrumHasGap with Δ > 0, and hasGap with m > 1.
  -- These are equivalent BECAUSE: ∃ Δ > 0 with gap ⟺ minimum positive > 1.
  -- If min positive = 1, then Δ must be ≤ 1, so Δ = 1, but then ∀ e, e = 0 ∨ 1 ≤ e
  -- which is always true for ℕ — this is vacuously a "gap" of width 1 (no actual gap).
  -- The hasGap check m > 1 correctly excludes this case. So the iff IS correct:
  -- ∃ Δ, FiniteSpectrumHasGap spec Δ ↔ ∃ Δ > 1 s.t. gap ↔ min positive > 1 ↔ hasGap.
  -- The key lemma: if FiniteSpectrumHasGap spec Δ with Δ = 1, then ANY list with
  -- 0 and a positive element satisfies it — but hasGap returns false because m = 1.
  -- So FiniteSpectrumHasGap with Δ = 1 does NOT imply hasGap = true.
  -- RESOLUTION: Either (a) change FiniteSpectrumHasGap to require Δ > 1, or
  -- (b) change the iff to use ∃ Δ > 1, or (c) verify that FiniteSpectrumHasGap
  -- with Δ = 1 actually DOES imply hasGap = true (it doesn't, as shown above).
  -- The spec has Δ > 0 in FiniteSpectrumHasGap. This is the correct math
  -- definition (a gap of width 1 IS a gap). But hasGap's `m > 1` check tests
  -- something subtly different: whether the first positive level is > 1.
  -- These ARE equivalent: ∃ Δ > 0 with gap ↔ min positive > 1 ↔ min positive ≥ 2.
  -- Proof: if Δ = 1 and gap holds, then ∀ e, e = 0 ∨ 1 ≤ e. This means 1 could
  -- be in the spectrum. If 1 IS in spec, it's the min positive, and m = 1, not > 1.
  -- But wait: the gap says nothing in (0, Δ) = (0, 1) = ∅ (no naturals in that interval).
  -- So Δ = 1 means "no naturals strictly between 0 and 1" which is vacuously true.
  -- Then hasGap should also be vacuously true? No: hasGap checks if m > 1 where
  -- m = min positive. If 1 ∈ spec, m = 1, hasGap = false. But FiniteSpectrumHasGap
  -- with Δ = 1 allows 1 ∈ spec (since 1 ≤ 1 = Δ). So there IS a discrepancy.
  -- FIX: Change FiniteSpectrumHasGap to require Δ ≥ 2 (or equivalently, "the
  -- minimum positive element is ≥ 2"). This matches the physics: a "gap" means
  -- missing energy levels, not just "Δ > 0 with no levels in (0, Δ)."

/-- **It from Bit.**

The spectral gap — a physical property — can be detected by a Brainfuck
computation. If a finite spectrum has a gap (in the propositional sense),
then the BF gap detector program outputs 1; if it doesn't, the program
outputs 0.

This is Wheeler's thesis made literal: the "it" (whether a spectral gap
exists) emerges from "bits" (a computation on bytes). The type of this
theorem — checked by Lean's kernel, which is itself bit manipulation —
is a proof that physics can be reduced to computation. -/
theorem it_from_bit (spec : FiniteSpectrum) (fuel : ℕ)
    (hfuel : spec.length + 4 ≤ fuel) :
    (∃ Δ : ℕ, FiniteSpectrumHasGap spec Δ) ↔
    runOnInput gapDetectorUnaryAST (encodeUnary spec) fuel =
      some [1] := by
  sorry
  -- SORRY STATUS: The meta-theorem connecting propositions to BF computation
  -- DIFFICULTY: Medium (follows from hasGap_iff + gapDetectorUnary_correct)
  -- STRATEGY: Chain hasGap_iff_finiteSpectrumHasGap with
  --   gapDetectorUnary_correct. The forward direction: ∃ Δ, FiniteSpectrumHasGap
  --   → hasGap = true → BF outputs [1]. Reverse: BF outputs [1] → hasGap = true
  --   → ∃ Δ, FiniteSpectrumHasGap.

end PhysProof
```

- [ ] **Step 2: Build and verify**

Run: `cd /Users/m/projects/PhysProof && lake build PhysProof.Foundations.ItFromBit.ItFromBit`
Expected: Compiles with sorry warnings.

- [ ] **Step 3: Commit**

```bash
git add PhysProof/Foundations/ItFromBit/ItFromBit.lean
git commit -m "feat(ItFromBit): add capstone meta-theorem (Layer 4)"
```

---

### Task 7: Create ItFromBitBridge.lean — Connect to HasMassGap

**Files:**
- Create: `PhysProof/Targets/ItFromBitBridge.lean`

This is the ONLY file that imports from both Foundations and Analysis. Uses `noncomputable section`.

- [ ] **Step 1: Create full file**

```lean
/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: PhysProof Contributors
-/
import PhysProof.Foundations.ItFromBit.ItFromBit
import PhysProof.Analysis.UnboundedOperator.SpectralMeasure

/-!
# It from Bit Bridge

This bridge connects the Foundations-level `FiniteSpectrumHasGap` predicate
to the Analysis-level `HasMassGap` definition from spectral theory.

The forward direction ("it → bit"): if a self-adjoint operator has a
continuous mass gap, then the BF detector finds a gap in any finite
integer approximation of the spectrum.

The reverse direction ("bit → it"): if the BF detector finds a gap
in every sufficiently fine finite approximation, then the continuous
spectrum has a gap. This requires a limiting argument.

## Main definitions

* `FiniteSpectrumEmbedsInSpectrum` — a finite spectrum embeds in σ(T)
* `it_from_bit_bridge` — continuous gap implies discrete gap (forward)
* `bit_implies_it` — discrete gaps everywhere implies continuous gap (reverse)

## References

* Wheeler (1990), "Information, Physics, Quantum: The Search for Links"
* Reed & Simon, *Methods of Modern Mathematical Physics*, Vol. I
-/

set_option autoImplicit false

noncomputable section

namespace PhysProof

open Set

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- A finite integer spectrum embeds in the continuous spectrum of T if
every energy level in the finite list corresponds to a point in σ(T). -/
def FiniteSpectrumEmbedsInSpectrum (spec : FiniteSpectrum)
    (T : UnboundedOperator H) : Prop :=
  ∀ e ∈ spec, (↑(e : ℤ) : ℂ) ∈ T.spectrum

/-- **Forward: It → Bit.**

If a self-adjoint operator T has a continuous mass gap Δ > 0
(in the sense of `HasMassGap`), then any finite integer spectrum
that faithfully embeds in σ(T) has a discrete spectral gap.

Intuitively: the continuous gap "discretizes" to a gap in any
finite integer approximation, with gap width at least ⌈Δ⌉. -/
theorem it_from_bit_bridge (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (spec : FiniteSpectrum)
    (hembed : FiniteSpectrumEmbedsInSpectrum spec T)
    (Δ : ℝ) (hgap : HasMassGap T hsa E Δ) :
    ∃ Δ_fin : ℕ, FiniteSpectrumHasGap spec Δ_fin := by
  sorry
  -- SORRY STATUS: Continuous mass gap implies discrete spectral gap
  -- DIFFICULTY: Medium
  -- STRATEGY: If the continuous spectrum has gap Δ, then no point of σ(T)
  --   lies in (0, Δ). Since all energy levels in spec embed in σ(T) as
  --   integers, no integer in {1, ..., ⌈Δ⌉-1} can be in spec. Take
  --   Δ_fin = ⌈Δ⌉ (or the minimum positive element of spec).
  --   Need: 0 ∈ spec (from ground state assumption — may need as hypothesis),
  --   existence of a positive level (from E.proj (Ici Δ) ≠ 0 + embedding).

/-- **Reverse: Bit → It.**

If every sufficiently fine finite approximation of the spectrum shows
a discrete gap, then the continuous spectrum has a gap.

This is the deeper direction: information from bits (finite computations)
implies a physical truth (the continuous spectral gap). Requires
approximation of spectral measures by finite point masses. -/
theorem bit_implies_it (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa)
    (hgap : ∀ (spec : FiniteSpectrum),
      FiniteSpectrumEmbedsInSpectrum spec T →
      ∃ Δ, FiniteSpectrumHasGap spec Δ) :
    ∃ Δ : ℝ, 0 < Δ ∧ HasMassGap T hsa E Δ := by
  sorry
  -- SORRY STATUS: Discrete gaps everywhere implies continuous gap
  -- DIFFICULTY: Hard
  -- STRATEGY: Contrapositive — if no continuous gap, then for every ε > 0
  --   there exists λ ∈ σ(T) ∩ (0, ε). Construct a finite approximation
  --   containing 0 and this λ (rounded to an integer). If ε < 1, the integer
  --   rounding puts a point at 0 and another at ≤ 1, giving hasGap = false.
  --   This contradicts the hypothesis. Requires approximation lemma:
  --   spectral measures can be approximated by finite point measures.
  -- REFERENCE: Reed & Simon, Vol. I, spectral approximation theory

end PhysProof
```

- [ ] **Step 2: Build and verify**

Run: `cd /Users/m/projects/PhysProof && lake build PhysProof.Targets.ItFromBitBridge`
Expected: Compiles with sorry warnings. The imports resolve correctly.

If `T.spectrum` doesn't match the type used in SpectralMeasure.lean, check the spectrum definition in `Spectrum.lean` and adjust the `FiniteSpectrumEmbedsInSpectrum` accordingly. The key: we need to cast `(e : ℕ) → ℤ → ℂ` and check membership in whatever `spectrum` set exists.

- [ ] **Step 3: Commit**

```bash
git add PhysProof/Targets/ItFromBitBridge.lean
git commit -m "feat(ItFromBit): add bridge to HasMassGap (Targets/)"
```

---

### Task 8: Register Imports, Update PhysProof.lean, and Update CLAUDE.md

**Files:**
- Modify: `PhysProof.lean` (root import file)
- Modify: `CLAUDE.md` (project instructions)

- [ ] **Step 1: Add import lines to PhysProof.lean**

Add a new section after the existing `-- Foundations` block (after line 16, before the blank line before `-- Geometry`):

```lean
-- Foundations: It from Bit
import PhysProof.Foundations.ItFromBit.Brainfuck
import PhysProof.Foundations.ItFromBit.Interpreter
import PhysProof.Foundations.ItFromBit.GapDetector
import PhysProof.Foundations.ItFromBit.TuringComplete
import PhysProof.Foundations.ItFromBit.GapCorrectness
import PhysProof.Foundations.ItFromBit.ItFromBit
```

Add to the `-- Targets: Millennium Problem` section (after line 55):

```lean
import PhysProof.Targets.ItFromBitBridge
```

- [ ] **Step 2: Update CLAUDE.md directory structure**

In the `## Directory Structure` section of `CLAUDE.md`, add the `ItFromBit/` directory under `Foundations/`:

```
│   ├── Foundations/
│   │   ├── Units.lean                          # Dimensional analysis type system
│   │   ├── PhysicalConstants.lean              # ℏ, c, G as typed quantities
│   │   ├── Convention.lean                     # Metric signature, index conventions
│   │   └── ItFromBit/
│   │       ├── Brainfuck.lean                  # BF syntax, semantics, parser
│   │       ├── Interpreter.lean                # Fuel-bounded BF interpreter
│   │       ├── GapDetector.lean                # BF programs for spectral gap detection
│   │       ├── TuringComplete.lean             # BF Turing completeness (RM simulation)
│   │       ├── GapCorrectness.lean             # BF programs compute hasGap correctly
│   │       └── ItFromBit.lean                  # Wheeler's "It from Bit" capstone
```

Also add the bridge to the Targets section:

```
│   └── Targets/
│       ├── YangMillsMassGap.lean                # THE THEOREM STATEMENT
│       ├── MassGapFromLattice.lean              # Lattice strategy
│       ├── MassGapFromOS.lean                   # Euclidean strategy
│       └── ItFromBitBridge.lean                 # Bridge: BF gap detection ↔ HasMassGap
```

Also update the Phase 0 description to mention the It from Bit module if appropriate — e.g., note that the Foundations track now includes computational foundations alongside physical foundations.

- [ ] **Step 3: Full project build**

Run: `cd /Users/m/projects/PhysProof && lake build`
Expected: Build succeeds. New sorry warnings appear for the new files. Zero errors.

- [ ] **Step 4: Run sorry scanner**

Run: `cd /Users/m/projects/PhysProof && make scan`
Expected: New sorry'd declarations appear in `.sorry-db`. Open sorry count increases by ~15-20.

- [ ] **Step 5: Verify new nodes appear in dashboard data**

After `make scan`, the sorry scanner should pick up the new files. Run:
```bash
cd /Users/m/projects/PhysProof && cat .sorry-db | grep -c "ItFromBit"
```
Expected: Multiple entries for ItFromBit-related sorrys.

- [ ] **Step 6: Commit**

```bash
git add PhysProof.lean CLAUDE.md
git commit -m "feat(ItFromBit): register all 7 files in root imports, update CLAUDE.md"
```

---

## Chunk 4: Iteration and Polish

### Task 9: Verify #eval Demos and Fix Issues

This task is for debugging any compilation issues from the previous tasks.

- [ ] **Step 1: Run full build, collect errors**

Run: `cd /Users/m/projects/PhysProof && lake build 2>&1 | head -50`
If errors exist, fix them file-by-file starting from Layer 1 (Brainfuck.lean).

Common issues to watch for:
- `UInt8` arithmetic: `+` and `-` on `UInt8` are modular (mod 256). This is correct for BF.
- `State.write` field update syntax: `{ s with tape := ... }` — ensure `tape` field name matches.
- `input` constructor: pattern matching on `inputBuf` within the `Step` relation might need explicit destructuring.
- `partial def parse`: if Lean rejects `partial` in a non-`def` context, try `unsafe` or restructure as a total function with fuel.
- `List.contains` vs `∈`: `spec.contains 0` requires `BEq ℕ` instance (exists). `0 ∈ spec` requires `DecidableEq` (exists for `ℕ`). Either works.
- Import ordering: Lean processes imports sequentially. If `GapCorrectness` can't find `runOnInput`, check that `Interpreter.lean` is imported transitively via `GapDetector.lean`.

- [ ] **Step 2: Verify #eval demonstrations produce expected outputs**

Run each `#eval` manually if the build doesn't show output:
```bash
cd /Users/m/projects/PhysProof && lake env lean --run PhysProof/Foundations/ItFromBit/GapDetector.lean 2>&1 | tail -20
```

If `#eval` fails with a type error (e.g., `UInt8` not having `BEq`), add the necessary instances or adjust the code.

- [ ] **Step 3: Fix and recommit any issues**

```bash
git add -u
git commit -m "fix(ItFromBit): resolve build issues from initial implementation"
```

---

### Task 10: Final Verification and Session End

- [ ] **Step 1: Full clean build**

Run: `cd /Users/m/projects/PhysProof && lake build`
Expected: `Build completed successfully` with sorry warnings only.

- [ ] **Step 2: Verify success criteria from spec**

Check against spec's 6 criteria:
1. `lake build` succeeds with all 7 new files ✓
2. `#eval` demonstrations run and produce correct gap detection results ✓
3. BF source strings are visible in the code and parse roundtrip is proved (or sorry'd with clear path) ✓
4. Sorry-free: parser, interpreter, determinism, encodings, `hasGap_iff_finiteSpectrumHasGap` — verify which of these are actually sorry-free
5. Sorry'd with documentation: gap detector correctness, Turing completeness, `it_from_bit`, bridge theorem ✓
6. Module is readable as standalone essay on computation and physics ✓

- [ ] **Step 3: Run sorry scan and end session**

```bash
cd /Users/m/projects/PhysProof && make end
```

---

## Execution Notes

### Build order for tasks

Tasks 1-2 are sequential (Interpreter depends on Brainfuck). Tasks 3-4 are parallel (GapDetector and TuringComplete both depend only on Brainfuck/Interpreter). Task 5 depends on Task 3. Task 6 depends on Task 5. Task 7 depends on Task 6. Task 8 depends on all.

```
Task 1 → Task 2 → ┬→ Task 3 → Task 5 → Task 6 → Task 7 → Task 8 → Task 9 → Task 10
                   └→ Task 4 ──────────────────────────────┘
```

Tasks 3 and 4 can be parallelized via subagents if using subagent-driven development.

### Critical creative decision: the BF programs

The hardest non-mechanical work is designing the actual BF programs in Task 3. The spec calls for ~30-50 char programs. The executor should:

1. **Start with the AST**, not the string. Define `gapDetectorUnaryAST` as a literal `List Instruction`.
2. **Test with `#eval`**: `runOnInput gapDetectorUnaryAST (encodeUnary [0, 5, 6]) 1000` should return `some [1]`.
3. **Derive the string** from `instrListToString gapDetectorUnaryAST`.
4. **Prove roundtrip** with `native_decide` if possible.

If designing a working BF program proves too difficult in-session, sorry the AST and string definitions with clear algorithm documentation. The module's value is in the *types*, not the *programs*.

### Sorry policy (aligned with spec)

**MUST be sorry-free (spec requirement):**
- `Brainfuck.lean`: `step_deterministic`, `parse_toString` (requires total `parse`), all definitions
- `Interpreter.lean`: `execOne_implies_step` (all cases), `run_agrees_with_step`, all definitions
- `GapDetector.lean`: all definitions (including `gapDetectorUnaryAST` — must be a concrete `List Instruction`, NOT sorry'd), encodings, `#eval` demos
- `ItFromBit.lean`: `hasGap_iff_finiteSpectrumHasGap`

**Expected sorry'd (spec allows):**
- `GapCorrectness.lean`: `gapDetectorUnary_correct`, `gapDetectorBitmap_correct`, `unary_bitmap_agree`
- `TuringComplete.lean`: `compile`, `brainfuck_simulates_register_machine`
- `ItFromBit.lean`: `it_from_bit`
- `ItFromBitBridge.lean`: `it_from_bit_bridge`, `bit_implies_it`
- `GapDetector.lean`: `gapDetectorBitmapAST`/`Str` (bitmap BF program — harder than unary), `parse_unary`, `parse_bitmap`

**Key priority:** If time is limited, prioritize getting `gapDetectorUnaryAST` concrete and `#eval` demos working over proving `run_agrees_with_step`. A working BF program is more impressive than a proof about the interpreter.

### Adapting to compilation errors

Lean 4 is finicky. When things don't compile:
1. Check `set_option autoImplicit false` is present (project-wide requirement)
2. Check all variables are explicitly declared
3. Check `namespace PhysProof` wraps everything
4. For `UInt8` issues: it's a `Fin 256` wrapper, arithmetic is modular
5. For `ℤ → UInt8` function extensionality issues: use `funext` in proofs
6. For `State` field update issues: use explicit `{ tape := ..., pointer := ..., inputBuf := ..., outputBuf := ... }` instead of `{ s with ... }` if needed
