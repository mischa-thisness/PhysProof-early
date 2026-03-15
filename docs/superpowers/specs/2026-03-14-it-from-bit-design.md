# It from Bit — Design Spec

**Date:** 2026-03-14
**Status:** Approved
**Module:** `PhysProof/Foundations/ItFromBit/`
**Bridge:** `PhysProof/Targets/ItFromBitBridge.lean`
**Estimated size:** ~1000 lines across 7 files

## Motivation

PhysProof's README tagline is "formalizing foundational physics toward a tractable, constructive 'it from bit'." This module makes that literal.

Wheeler's "It from Bit" (1990) claims every physical thing derives its existence from binary choices. The Yang-Mills mass gap — a physical "it" — asks whether the energy spectrum has a gap above zero. This module implements a Brainfuck program that computes spectral gaps, formalizes a BF interpreter in Lean 4, and proves the BF program correctly detects the same property that the Millennium Problem asks about.

The meta-meta-irony:
- **Bit:** Brainfuck. Pure byte manipulation. The most primitive computational substrate.
- **It:** The mass gap. A physical thing.
- **The proof that "it" exists IS "bits":** Lean 4 proofs compile to machine code. Type checking is bit manipulation.
- **The punchline:** The first "bit" of the mass gap proof is a Brainfuck program that computes mass gaps. It from bit. Bit from it.

## Architecture

Two-layer split with parallel middle tier:

```
Layer 1 (Language):   Brainfuck.lean
Layer 2 (parallel):   Interpreter.lean  |  GapDetector.lean  |  TuringComplete.lean
Layer 3 (proofs):     GapCorrectness.lean (imports GapDetector + Interpreter)
Layer 4 (capstone):   ItFromBit.lean (imports GapCorrectness)
Bridge (Targets/):    ItFromBitBridge.lean (imports ItFromBit + SpectralMeasure)
```

Layer 2 files build in parallel. No Foundations file imports from Analysis or Physics tracks. The bridge in Targets/ is the only cross-track dependency.

## Sorry policy

- **Sorry-free:** Brainfuck.lean, Interpreter.lean, GapDetector.lean (definitions, parser, encodings, interpreter correctness, `#eval` demos)
- **Sorry'd:** GapCorrectness.lean (BF program correctness), TuringComplete.lean (compilation + simulation), ItFromBit.lean (meta-theorem), ItFromBitBridge.lean (connection to HasMassGap)

The mechanical parts are fully proved. The mathematical connections are sorry'd. This preserves an honest gradient from "bits we can verify" to "it we can't yet."

## Conventions

All files must follow existing PhysProof patterns:
- Module docstring (`/-! ... -/`) after imports
- `namespace PhysProof` wrapping all definitions
- `autoImplicit = false` is project-wide (all variables declared explicitly via `variable` blocks)
- Sorry documentation uses `-- SORRY STATUS:`, `-- DIFFICULTY:`, `-- STRATEGY:`, `-- REFERENCE:` comments
- Brainfuck.lean and Interpreter.lean are fully computable — no `noncomputable section`
- GapDetector.lean, GapCorrectness.lean, ItFromBit.lean are also computable
- Only ItFromBitBridge.lean may need `noncomputable` (it touches `SpectralMeasure`)

## File Specifications

### 1. Brainfuck.lean (~250 lines)

**Purpose:** BF syntax, operational semantics, parser.

**Definitions:**

```lean
inductive Instruction
  | moveRight | moveLeft | increment | decrement
  | output | input | loop (body : List Instruction)

structure State where
  tape : ℤ → UInt8
  pointer : ℤ
  input : List UInt8
  output : List UInt8
```

- `Step : List Instruction × State → List Instruction × State → Prop` — small-step operational semantics as an inductive relation. One constructor per instruction type. The `loop` case checks whether the current cell is zero (skip) or nonzero (enter body, re-queue loop).
- `initialState (inp : List UInt8) : State` — zero tape, pointer at 0, given input, empty output.
- `parse : String → Option (List Instruction)` — recursive descent parser. Handles `[]` nesting.
- `toString : List Instruction → String` — inverse of parse.

**Proof targets (sorry-free):**
- `parse_toString : ∀ prog, parse (toString prog) = some prog`
- `step_deterministic : ∀ cfg s₁ s₂, Step cfg s₁ → Step cfg s₂ → s₁ = s₂`

### 2. Interpreter.lean (~180 lines)

**Purpose:** Executable fuel-bounded interpreter proved faithful to small-step semantics.

**Imports:** `Brainfuck.lean`

**Definitions:**
- `run : List Instruction → State → ℕ → Option State` — executes up to `fuel` steps. Returns `none` on fuel exhaustion, `some finalState` on halt (empty instruction list).
- `runOnInput : List Instruction → List UInt8 → ℕ → Option (List UInt8)` — convenience wrapper: takes input bytes, returns output bytes.

**Proof targets (sorry-free):**
- `run_agrees_with_step : run prog s fuel = some s' → ∃ n, MultiStep n (prog, s) ([], s')` — the interpreter faithfully follows the `Step` relation.
- Small `#eval` demonstrations (simple loop programs, echo).

### 3. GapDetector.lean (~230 lines)

**Purpose:** Two BF programs that detect spectral gaps, plus their encodings.

**Imports:** `Brainfuck.lean`, `Interpreter.lean`

**Definitions:**

*Spectrum type:*
- `FiniteSpectrum := List ℕ` — raw list of non-negative integer energy levels. No sorting or dedup invariant enforced at the type level; the encodings (`encodeUnary`, `encodeBitmap`) inherently dedup (writing to a cell/bit is idempotent), and `hasGap` is defined to work on any list.

*Gap specification:*
```lean
/-- Does the spectrum have a gap above the ground state?
    Returns true iff 0 is present, at least one value > 0 is present,
    and there exists a gap: the minimum positive value is > 1
    (i.e., not every integer from 0 to max is present). -/
def hasGap (spec : FiniteSpectrum) : Bool :=
  0 ∈ spec.toFinset ∧
  let positives := spec.filter (· > 0)
  !positives.isEmpty ∧
  match positives.minimum? with
  | some m => m > 1  -- gap between 0 and first positive level
  | none => false
```
This is the specification that BF programs must match. The `FiniteSpectrumHasGap` Prop in `ItFromBit.lean` is proved equivalent.

*Unary gap detector:*
- `gapDetectorUnaryAST : List Instruction` — the BF program as AST.
- `gapDetectorUnaryStr : String` — the BF source string (~30-50 chars). The visceral one-liner.
- `encodeUnary : FiniteSpectrum → List UInt8` — cell `i` is nonzero iff `i` is in the spectrum.
- `decodeUnary : List UInt8 → Bool` — interpret output byte as gap/no-gap.

*Bitmap gap detector:*
- `gapDetectorBitmapAST : List Instruction` — the BF program as AST.
- `gapDetectorBitmapStr : String` — the BF source string.
- `encodeBitmap : FiniteSpectrum → List UInt8` — pack spectrum into 256-bit bitmap (32 bytes). Bit `i` of byte `i/8` is set iff energy level `i` is in the spectrum.
- `decodeBitmap : List UInt8 → Bool` — interpret output.

**Proof targets (sorry-free):**
- `parse_unary : parse gapDetectorUnaryStr = some gapDetectorUnaryAST`
- `parse_bitmap : parse gapDetectorBitmapStr = some gapDetectorBitmapAST`
- `#eval` demonstrations on concrete spectra with expected outputs:
  - `[0, 5, 6]` → outputs `[1]` (gap detected: first positive is 5 > 1)
  - `[0, 1, 2]` → outputs `[0]` (no gap: first positive is 1, contiguous from 0)
  - `[0]` → outputs `[0]` (no gap: no positive levels)
  - `[0, 100]` → outputs `[1]` (gap detected: first positive is 100 > 1)

### 4. GapCorrectness.lean (~120 lines)

**Purpose:** Prove the BF programs compute `hasGap` correctly.

**Imports:** `GapDetector.lean`

**Proof targets (sorry'd):**

```lean
theorem gapDetectorUnary_correct (spec : FiniteSpectrum) (fuel : ℕ)
    (hfuel : spec.length + 4 ≤ fuel) :
    runOnInput gapDetectorUnaryAST (encodeUnary spec) fuel =
    some [if hasGap spec then 1 else 0]
-- DIFFICULTY: Medium
-- STRATEGY: Trace BF execution symbolically. The unary detector scans right
--   from cell 0 to find the first zero cell above the ground state, then
--   checks if any nonzero cell exists beyond it. Case split on tape state
--   at each loop iteration. Fuel bound is linear in spectrum size.

theorem gapDetectorBitmap_correct (spec : FiniteSpectrum)
    (hbound : ∀ e ∈ spec, e < 256) (fuel : ℕ) (hfuel : ...) :
    runOnInput gapDetectorBitmapAST (encodeBitmap spec) fuel =
    some [if hasGap spec then 1 else 0]
-- DIFFICULTY: Medium-Hard
-- STRATEGY: Similar trace but with bit manipulation within bytes.
--   Need to reason about UInt8 bit operations.

theorem unary_bitmap_agree (spec : FiniteSpectrum)
    (hbound : ∀ e ∈ spec, e < 256) :
    -- Both programs agree on spectra that fit in both encodings
-- DIFFICULTY: Easy (follows from the two correctness theorems)
```

### 5. TuringComplete.lean (~90 lines)

**Purpose:** BF is Turing complete.

**Imports:** `Brainfuck.lean` only (independent of gap detector track).

**Definitions:**

```lean
inductive RMInstruction
  | inc (r : ℕ)                          -- increment register r
  | decBranch (r : ℕ) (target : ℕ)       -- if r > 0: decrement r; else: jump to target
  | halt

structure RegisterMachine where
  instructions : List RMInstruction
  numRegisters : ℕ
```

- `RMState : Type` — program counter + register file (`ℕ × (Fin numRegs → ℕ)`).
- `RMStep : RegisterMachine → RMState → Option RMState` — one step of RM execution. Returns `none` on halt. Deterministic.
- `rmRun : RegisterMachine → RMState → ℕ → Option RMState` — fuel-bounded RM execution.
- `compile : RegisterMachine → List Instruction` — sorry'd. Translates RM to BF using standard tape-region encoding.

**Proof targets (sorry'd):**

```lean
theorem brainfuck_simulates_register_machine (rm : RegisterMachine)
    (regs : Fin rm.numRegisters → ℕ) :
    -- If rm halts with output regs', then (compile rm) halts with equivalent tape state
-- DIFFICULTY: Hard
-- STRATEGY: Each register occupies a tape segment separated by sentinel bytes.
--   Increment = navigate to segment, increment cell. Decrement-and-branch =
--   navigate, check zero, conditionally jump. Standard construction.
-- REFERENCE: Böhm (1964), Müller (1993) BF Turing completeness
```

### 6. ItFromBit.lean (~90 lines)

**Purpose:** The philosophical capstone. Self-contained in Foundations.

**Imports:** `GapCorrectness.lean`

**Definitions:**

```lean
/-- A finite non-negative integer spectrum has a spectral gap Δ > 0
    if the ground state is at 0, nothing exists in (0, Δ), and
    something exists at or above Δ. -/
def FiniteSpectrumHasGap (spec : FiniteSpectrum) (Δ : ℕ) : Prop :=
    0 ∈ spec ∧ Δ > 0 ∧ (∀ e ∈ spec, e = 0 ∨ Δ ≤ e) ∧ (∃ e ∈ spec, Δ ≤ e)
```

**Proof targets:**
- `hasGap_iff_finiteSpectrumHasGap` (sorry-free): `hasGap spec = true ↔ ∃ Δ, FiniteSpectrumHasGap spec Δ`. The boolean agrees with the proposition.
- `it_from_bit` (sorry'd): the meta-theorem connecting `FiniteSpectrumHasGap` to the BF computation.

The docstring on `it_from_bit` is the essay — Wheeler quote, the layered irony, the statement that the "it" emerges from "bit."

### 7. ItFromBitBridge.lean (~60 lines, in Targets/)

**Purpose:** Formally bridge the Foundations-level predicate to the Analysis-level `HasMassGap`.

**Imports:** `PhysProof.Foundations.ItFromBit.ItFromBit`, `PhysProof.Analysis.UnboundedOperator.SpectralMeasure`

**Definitions:**

```lean
/-- A finite integer spectrum embeds in the continuous spectrum of T if
    every energy level in the finite list corresponds to a point in σ(T). -/
def FiniteSpectrumEmbedsInSpectrum (spec : FiniteSpectrum)
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) : Prop :=
  ∀ e ∈ spec, (↑(e : ℤ) : ℂ) ∈ T.spectrum
```

**Proof targets (sorry'd):**

The bridge is stated as an iff — both directions matter:
- Forward ("it → bit"): a continuous mass gap implies the BF detector finds a gap
- Reverse ("bit → it"): if the BF detector finds a gap on every finite approximation, the continuous spectrum has a gap

The forward direction is the mathematically cleaner statement. The reverse requires a limiting argument (the finite spectra approximate the full spectrum). Both are sorry'd.

```lean
/-- The BF gap detector agrees with the continuous HasMassGap definition,
    restricted to finite integer spectra that faithfully embed in σ(T). -/
theorem it_from_bit_bridge (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (spec : FiniteSpectrum)
    (hembed : FiniteSpectrumEmbedsInSpectrum spec T) :
    (∃ Δ : ℝ, 0 < Δ ∧ HasMassGap T hsa E Δ) →
    ∃ Δ_fin : ℕ, FiniteSpectrumHasGap spec Δ_fin
-- DIFFICULTY: Medium
-- STRATEGY: If the continuous spectrum has gap Δ, any finite integer subset
--   inherits a gap of at least ⌈Δ⌉. The embedding hypothesis ensures the
--   finite spectrum faithfully represents part of σ(T).

/-- Converse direction: if every sufficiently fine finite approximation
    of the spectrum shows a gap, the continuous spectrum has a gap. -/
theorem bit_implies_it (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa)
    (hgap : ∀ (spec : FiniteSpectrum),
      FiniteSpectrumEmbedsInSpectrum spec T →
      ∃ Δ, FiniteSpectrumHasGap spec Δ) :
    ∃ Δ : ℝ, 0 < Δ ∧ HasMassGap T hsa E Δ
-- DIFFICULTY: Hard
-- STRATEGY: Contrapositive — if no continuous gap, construct a finite
--   approximation with arbitrarily small positive eigenvalues, which
--   the BF detector would report as having no gap. Requires approximation
--   of spectral measures by finite point masses.
```

## Integration with existing PhysProof

- `PhysProof.lean` (root import file): Add 7 new import lines under a new `-- Foundations: It from Bit` section.
- `CLAUDE.md`: Add the `ItFromBit/` directory to the directory structure listing. Update Phase 0 description.
- `.sorry-db`: The sorry scanner will pick up the new sorry'd theorems automatically on next `make scan`.
- **Dashboard**: New nodes appear in the dependency graph automatically.
- **Build order**: All ItFromBit files build after Mathlib but before any Physics/ files. The bridge builds after SpectralMeasure.lean (Phase 1 Track A).

## Success criteria

1. `lake build` succeeds with all 7 new files
2. `#eval` demonstrations run and produce correct gap detection results
3. BF source strings are visible in the code and parse-roundtrip is proved
4. Sorry-free: parser, interpreter, determinism, parse roundtrips, encodings, `hasGap_iff_finiteSpectrumHasGap`
5. Sorry'd with full documentation: gap detector correctness, Turing completeness, `it_from_bit`, bridge theorem
6. The module is readable as a standalone essay on computation and physics
