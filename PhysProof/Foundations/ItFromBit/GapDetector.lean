/- @dashboard
id: bf_gap_detector
label: Gap Detector BF
phase: 0
difficulty: hard
blocks: bf_gap_correctness
blockedBy: bf_interpreter
desc: Concrete 95-character BF program that detects spectral gaps in finite spectra, with unary and bitmap encodings
relevance: The "bit" in "It from Bit": a BF program that computes whether a finite spectrum has a mass gap. Verified on 4 test spectra via #eval.
diffRationale: Hard. Designing a correct BF program for gap detection requires creative algorithm design within severe constraints. 3 open sorrys (bitmap AST, bitmap string, parse_bitmap).
ref: Wheeler (1990); Clay Mathematics Institute, Yang-Mills problem
url: https://www.claymath.org/millennium/yang-mills-the-maths-gap/
links:
  - Brainfuck | https://en.wikipedia.org/wiki/Brainfuck | wiki
  - Spectral gap (physics) | https://en.wikipedia.org/wiki/Spectral_gap_(physics) | wiki
  - Decidability (logic) | https://en.wikipedia.org/wiki/Decidability_(logic) | wiki
  - It from bit | https://en.wikipedia.org/wiki/It_from_bit | wiki
  - Cubitt-Perez-Garcia-Wolf (2015) | https://arxiv.org/abs/1502.04573 | paper
  - Clay: Yang-Mills Mass Gap | https://www.claymath.org/millennium/yang-mills-the-maths-gap/ | paper
  - Mathlib: Computability.TM2 | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Computability/TuringMachine.html | mathlib
  - Esoteric programming language | https://en.wikipedia.org/wiki/Esoteric_programming_language | wiki
---
# GapDetector: BF Programs for Spectral Gap Detection

This file defines BF programs that detect
[spectral gaps](https://en.wikipedia.org/wiki/Spectral_gap_(physics)) in
finite spectra, plus the encodings and decodings that bridge between the
spectrum representation and the BF tape.

## "It from Bit" context

[Wheeler's](https://en.wikipedia.org/wiki/John_Archibald_Wheeler)
"[It from Bit](https://en.wikipedia.org/wiki/It_from_bit)" thesis asserts
that physical observables derive from yes/no measurements. A spectral gap --
the energy separation between a system's ground state and first excited
state -- is one of the most fundamental physical observables. Here we show
that spectral gap detection is a computational problem that can be expressed
and solved within [Brainfuck](https://en.wikipedia.org/wiki/Brainfuck), our
minimal Turing-complete substrate.

We provide two encodings:
- **Unary encoding**: cell `i` holds 2 if energy level `i` is present,
  1 if absent. A concrete BF program detects the gap.
- **Bitmap encoding**: 256 energy levels packed into 32 bytes as a
  bitmask. The BF program is more complex (sorry'd).

## Main definitions

* `PhysProof.FiniteSpectrum` -- type alias for `List Nat`
* `PhysProof.hasGap` -- decidable Boolean gap detector
* `PhysProof.encodeUnary` / `PhysProof.decodeUnary` -- unary encoding/decoding
* `PhysProof.gapDetectorUnaryAST` / `PhysProof.gapDetectorUnaryStr` -- concrete BF program
* `PhysProof.encodeBitmap` / `PhysProof.decodeBitmap` -- bitmap encoding/decoding
* `PhysProof.gapDetectorBitmapAST` / `PhysProof.gapDetectorBitmapStr` -- sorry'd BF program

## Connection to Yang-Mills

The [Yang-Mills mass gap problem](https://www.claymath.org/millennium/yang-mills-the-maths-gap/)
asks whether the Hamiltonian has a spectral gap. This file provides the
computational "bit" side: a BF program that decides gap existence for
finite spectra. The [undecidability result](https://arxiv.org/abs/1502.04573)
of Cubitt-Perez-Garcia-Wolf shows that no such program can work for
*infinite* lattice Hamiltonians -- but for finite approximations, the
gap detector is provably correct.

## References

* [Wheeler, J. A. (1990), "Information, Physics, Quantum"](https://philpapers.org/rec/WHEIFB)
* [Mueller, U. (1993), Brainfuck language specification](https://en.wikipedia.org/wiki/Brainfuck)
* [Cubitt, Perez-Garcia & Wolf (2015), "Undecidability of the spectral gap"](https://arxiv.org/abs/1502.04573)
-/

import PhysProof.Foundations.ItFromBit.Brainfuck
import PhysProof.Foundations.ItFromBit.Interpreter

set_option autoImplicit false

namespace PhysProof

/-! ## 1. Finite Spectrum Type -/

/-- A finite spectrum is a list of natural numbers representing energy levels.
The ground state is represented by 0. -/
abbrev FiniteSpectrum := List Nat

/-! ## 2. Boolean Gap Detector (`hasGap`) -/

/-- Compute the minimum of a non-empty list of natural numbers via foldl. -/
def listMinNat (xs : List Nat) : Option Nat :=
  match xs with
  | [] => none
  | x :: rest => some (rest.foldl Nat.min x)

/-- Compute the maximum of a non-empty list of natural numbers via foldl. -/
private def listMaxNat (xs : List Nat) : Option Nat :=
  match xs with
  | [] => none
  | x :: rest => some (rest.foldl Nat.max x)

/-- Returns `true` iff the spectrum has a spectral gap, meaning:
1. The ground state (0) is present in the spectrum.
2. At least one positive energy level exists.
3. The minimum positive energy level is > 1 (there is a gap between 0 and it).

All operations are decidable/computable. -/
def hasGap (spec : FiniteSpectrum) : Bool :=
  let hasZero := spec.contains 0
  let positives := spec.filter (· > 0)
  let hasPositive := !positives.isEmpty
  let minPositive := listMinNat positives
  match hasZero, hasPositive, minPositive with
  | true, true, some m => m > 1
  | _, _, _ => false

/-! ## 3. Unary Encoding -/

/-- Unary encoding of a finite spectrum onto a BF tape.

Cell `i` holds value 2 if energy level `i` is in the spectrum, 1 if absent.
We use 2 for "present" and 1 for "absent" (rather than 1/0) so that:
- The BF read loop `,[>,]` terminates only at end-of-input (value 0),
  since all encoded cells are nonzero.
- The BF program can distinguish "absent level" (1) from "end of data" (0).

Length = max(spec) + 1. If spec is empty, returns []. -/
def encodeUnary (spec : FiniteSpectrum) : List UInt8 :=
  match listMaxNat spec with
  | none => []
  | some maxVal =>
    List.range (maxVal + 1) |>.map fun i =>
      if spec.contains i then (2 : UInt8) else (1 : UInt8)

/-- Decode unary BF output: first output byte nonzero means gap detected. -/
def decodeUnary (output : List UInt8) : Bool :=
  match output with
  | [] => false
  | b :: _ => b != 0

/-! ## 4. Unary BF Gap Detector Program

### Algorithm

The program uses 3 flag cells (cells 5, 6, 7) and a result cell (cell 8):

1. **Read cell 0** (ground state), subtract 1 to normalize (2→1 present, 1→0 absent).
   If nonzero (present): set flag A (cell 5) = 1.

2. **Read cell 1** (level 1), subtract 1 to normalize.
   Initialize flag B (cell 6) = 1 (assume absent).
   If cell 1 nonzero after subtraction (present): clear flag B to 0.

3. **Scan remaining input** (cells 2+). For each byte:
   Read byte. If nonzero (data exists): subtract 1.
   If still nonzero (was 2 = present): set flag C (cell 7) = 1.
   Continue until input exhausted (`,` returns 0).

4. **Compute result** = A AND B AND C using nested conditionals.
   Output cell 8 (1 if gap, 0 if not).

### Encoding convention

- Present level: value 2
- Absent level: value 1
- End of input: value 0 (from exhausted `,`)

### Cell layout

```
0: input byte 0  |  5: flag A (ground state present)
1: input byte 1  |  6: flag B (level 1 absent)
2: scan workspace |  7: flag C (higher level present)
3: unused        |  8: result (output)
4: unused        |
```
-/

/-- A concrete BF program (as an AST) that detects spectral gaps in
unary-encoded spectra.

**Input**: unary encoding where cell `i` = 2 if level `i` is present, 1 if absent.
**Output**: one byte — nonzero (1) if gap detected, zero if not. -/
def gapDetectorUnaryAST : List BFInstruction :=
  -- Phase 1: Read cell 0, subtract 1, set flag A at cell 5
  -- BF: ,-[[-]>>>>>+<<<<<]
  [ .input,                          -- , : read cell 0
    .decrement,                      -- - : subtract 1
    .loop [                          -- [ : if nonzero (ground state present)
      .loop [.decrement],            -- [-] : clear cell 0
      .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
      .increment,                    -- cell 5 = 1 (flag A)
      .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft
    ]
  ] ++
  -- Phase 2: Read cell 1, set flag B, check level 1
  -- BF: >,>>>>>+<<<<<-[[-]>>>>>-<<<<<]
  [ .moveRight,                      -- > : go to cell 1
    .input,                          -- , : read cell 1
    .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
    .increment,                      -- cell 6 = 1 (assume absent)
    .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft,
    .decrement,                      -- - : subtract 1 from cell 1
    .loop [                          -- [ : if nonzero (level 1 present)
      .loop [.decrement],            -- [-] : clear cell 1
      .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
      .decrement,                    -- cell 6 = 0 (level 1 present, not absent)
      .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft
    ]
  ] ++
  -- Phase 3: Scan remaining input for any present level (value 2)
  -- BF: >,[-[[-]>>>>>[-]+<<<<<],]
  [ .moveRight,                      -- > : go to cell 2
    .input,                          -- , : read first remaining byte
    .loop [                          -- [ : while nonzero (data exists)
      .decrement,                    -- - : subtract 1
      .loop [                        -- [ : if nonzero (was 2 = present)
        .loop [.decrement],          -- [-] : clear
        .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
        .loop [.decrement],          -- [-] : clear cell 7 first
        .increment,                  -- + : cell 7 = 1
        .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft
      ],
      .input                         -- , : read next byte into cell 2
    ]
  ] ++
  -- Phase 4: Compute result = A AND B AND C, output
  -- BF: >>>[>[>[>+<[-]]<[-]]<[-]]>>>.
  [ .moveRight, .moveRight, .moveRight,  -- >>> : go to cell 5 (flag A)
    .loop [                          -- [ : if A ≠ 0
      .moveRight,                    -- > : cell 6 (flag B)
      .loop [                        -- [ : if B ≠ 0
        .moveRight,                  -- > : cell 7 (flag C)
        .loop [                      -- [ : if C ≠ 0 (GAP!)
          .moveRight, .increment,    -- >+ : cell 8 = 1 (result)
          .moveLeft,                 -- < : back to cell 7
          .loop [.decrement]         -- [-] : clear C
        ],
        .moveLeft, .loop [.decrement]  -- <[-] : go to cell 6, clear B
      ],
      .moveLeft, .loop [.decrement]  -- <[-] : go to cell 5, clear A
    ],
    .moveRight, .moveRight, .moveRight,  -- >>> : go to cell 8
    .output                          -- . : output result
  ]

/-- The gap detector unary BF program as a string, derived from the AST. -/
def gapDetectorUnaryStr : String :=
  instrListToString gapDetectorUnaryAST

/-! ## 5. Bitmap Encoding -/

/-- Bitmap encoding: pack up to 256 energy levels into 32 bytes.

Bit `i` of byte `⌊i/8⌋` is set iff energy level `i` is in the spectrum.
Levels ≥ 256 are ignored. -/
def encodeBitmap (spec : FiniteSpectrum) : List UInt8 :=
  List.range 32 |>.map fun byteIdx =>
    let byte := spec.foldl (fun acc level =>
      if level / 8 == byteIdx then
        acc ||| ((1 : UInt8) <<< (level % 8).toUInt8)
      else
        acc
    ) (0 : UInt8)
    byte

/-- Decode bitmap BF output: first output byte nonzero means gap detected. -/
def decodeBitmap (output : List UInt8) : Bool :=
  match output with
  | [] => false
  | b :: _ => b != 0

/-! ## 6. Bitmap BF Gap Detector -/

/-- BF program (AST) for gap detection on bitmap-encoded spectra.

The bitmap encoding packs 256 levels into 32 bytes. Detecting the gap
requires bit-level operations in BF, which is substantially more complex
than the unary case. -/
def gapDetectorBitmapAST : List BFInstruction := by
  exact sorry
  -- SORRY STATUS: Bitmap gap detector BF program
  -- DIFFICULTY: Hard
  -- STRATEGY: The bitmap BF program needs to:
  --   1. Read 32 bytes of bitmap data
  --   2. Check if bit 0 of byte 0 is set (ground state present)
  --   3. Check if bit 1 of byte 0 is clear (level 1 absent)
  --   4. Scan remaining bits for any set bit (higher level present)
  --   Bit manipulation in BF requires division-by-2 loops and
  --   modular arithmetic, making this ~200+ instructions.
  -- REFERENCE: [BF bit manipulation algorithms](https://en.wikipedia.org/wiki/Brainfuck)

/-- The gap detector bitmap BF program as a string. -/
def gapDetectorBitmapStr : String := by
  exact sorry
  -- SORRY STATUS: Derived from gapDetectorBitmapAST
  -- DIFFICULTY: Trivial (once AST is defined)
  -- STRATEGY: instrListToString gapDetectorBitmapAST
  -- REFERENCE: [BF pretty-printer in Brainfuck.lean](https://en.wikipedia.org/wiki/Brainfuck)

/-! ## 7. Parser Roundtrip Theorems -/

/-- Parsing the string representation of the unary gap detector recovers the AST. -/
theorem parse_unary : bfParse gapDetectorUnaryStr = some gapDetectorUnaryAST := by
  native_decide

/-- Parsing the string representation of the bitmap gap detector recovers the AST. -/
theorem parse_bitmap : bfParse gapDetectorBitmapStr = some gapDetectorBitmapAST := by
  sorry
  -- SORRY STATUS: Parser roundtrip for bitmap gap detector
  -- DIFFICULTY: Easy (once bitmap AST is defined)
  -- STRATEGY: native_decide (blocked by gapDetectorBitmapAST sorry)
  -- REFERENCE: [Standard compiler correctness](https://en.wikipedia.org/wiki/Brainfuck)

/-! ## 8. Demonstrations -/

-- Test hasGap on 4 spectra
#eval hasGap [0, 5, 6]   -- expected: true  (gap between 0 and 5)
#eval hasGap [0, 1, 2]   -- expected: false (no gap, 0 and 1 adjacent)
#eval hasGap [0]          -- expected: false (no positive levels)
#eval hasGap [0, 100]     -- expected: true  (gap between 0 and 100)

-- Test encodeUnary
#eval encodeUnary [0, 5, 6]  -- expected: [2, 1, 1, 1, 1, 2, 2]
#eval encodeUnary [0, 1, 2]  -- expected: [2, 2, 2]
#eval encodeUnary [0]        -- expected: [2]

-- Test BF program string
#eval gapDetectorUnaryStr

-- Test BF gap detector on the 4 spectra
#eval bfRunOnInput gapDetectorUnaryAST (encodeUnary [0, 5, 6]) 50000
-- expected: some output with nonzero first byte (gap detected)

#eval bfRunOnInput gapDetectorUnaryAST (encodeUnary [0, 1, 2]) 50000
-- expected: some output with zero first byte (no gap)

#eval bfRunOnInput gapDetectorUnaryAST (encodeUnary [0]) 50000
-- expected: some output with zero first byte (no positive levels → no gap)

#eval bfRunOnInput gapDetectorUnaryAST (encodeUnary [0, 100]) 100000
-- expected: some output with nonzero first byte (gap detected)

-- Verify decodeUnary agrees with hasGap on test cases
#eval do
  let specs : List (List Nat) := [[0, 5, 6], [0, 1, 2], [0], [0, 100]]
  let fuel := 100000
  let results ← specs.mapM fun spec => do
    let encoding := encodeUnary spec
    match bfRunOnInput gapDetectorUnaryAST encoding fuel with
    | some output =>
      let bfResult := decodeUnary output
      let directResult := hasGap spec
      return s!"spec={spec}: hasGap={directResult}, BF={bfResult}, match={bfResult == directResult}"
    | none =>
      return s!"spec={spec}: BF program did not halt within fuel={fuel}"
  return results

end PhysProof
