/- @dashboard
id: bf_gap_detector
label: Gap Detector BF
phase: 0
difficulty: hard
blocks: bf_gap_correctness
blockedBy: bf_interpreter
desc: Concrete 102-character BF program that detects spectral gaps in finite spectra, with unary and bitmap encodings
relevance: The "bit" in "It from Bit": a BF program that computes whether a finite spectrum has a mass gap. The unary program is run on 4 test spectra via #eval; the correctness theorems for both encodings are in GapCorrectness.lean.
diffRationale: Hard. Designing a correct BF program for gap detection requires creative algorithm design within severe constraints. No sorry remains in this file: gapDetectorBitmapAST, gapDetectorBitmapStr, parse_bitmap and parse_unary carry assert_no_sorry guards.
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
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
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
  bitmask. The BF program is more complex. Its correctness theorem
  `gapDetectorBitmap_correct` (GapCorrectness.lean), for spectra with all
  levels below 256 and fuel at least 40000, has no sorry but is
  compiler-trusted: its axiom closure includes `native_decide` axioms
  (docs/AXIOM-LEDGER.md section 3).

## Main definitions

* `PhysProof.FiniteSpectrum` -- type alias for `List Nat`
* `PhysProof.hasGap` -- decidable Boolean gap detector
* `PhysProof.encodeUnary` / `PhysProof.decodeUnary` -- unary encoding/decoding
* `PhysProof.gapDetectorUnaryAST` / `PhysProof.gapDetectorUnaryStr` -- concrete BF program
* `PhysProof.encodeBitmap` / `PhysProof.decodeBitmap` -- bitmap encoding/decoding
* `PhysProof.gapDetectorBitmapAST` / `PhysProof.gapDetectorBitmapStr` -- concrete BF program
  (correctness for levels below 256: `gapDetectorBitmap_correct`, GapCorrectness.lean,
  compiler-trusted)

## Connection to Yang-Mills

The [Yang-Mills mass gap problem](https://www.claymath.org/millennium/yang-mills-the-maths-gap/)
asks whether the Hamiltonian has a spectral gap. This file provides the
computational "bit" side: a BF program that decides gap existence for
finite spectra. The [undecidability result](https://arxiv.org/abs/1502.04573)
of Cubitt-Perez-Garcia-Wolf shows that no such program can work for
*infinite* lattice Hamiltonians -- but for finite approximations, the
gap detector is provably correct.
-/

/- PLAIN
Imagine a tiny machine that reads a row of light switches packed into a small strip and answers one question with a single clean yes-or-no bit: is there a noticeable empty stretch between the switches that are on? This file builds that machine out of the simplest possible instructions — it lights one switch at the bottom for **yes** — and proves that when you write the machine down as text and read it back, you get **exactly** the same machine, no detail lost in translation.
confidence: 70
breaks: The drawing shows the gap-detection yes-bit but not the parse round-trip proof, and glosses the bit-packing and divmod bit-extraction plus why only finite spectra make the question decidable.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="8" y="12" width="64" height="14" rx="2" stroke="var(--text2)"/>
  <circle cx="13" cy="19" r="2.6" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="24" cy="19" r="2.6" stroke="var(--text2)"/>
  <circle cx="35" cy="19" r="2.6" stroke="var(--text2)"/>
  <circle cx="46" cy="19" r="2.6" stroke="var(--text2)"/>
  <circle cx="57" cy="19" r="2.6" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="68" cy="19" r="2.6" fill="var(--text2)" stroke="var(--text2)"/>
  <path d="M19 29 L19 32 L51 32 L51 29" stroke="var(--amber)" stroke-width="2"/>
  <line x1="40" y1="32" x2="40" y2="48" stroke="var(--text2)"/>
  <polyline points="36,44 40,49 44,44" stroke="var(--text2)"/>
  <circle cx="40" cy="60" r="8" stroke="var(--green)" stroke-width="2.2"/>
  <polyline points="36,60 39,63 45,55" stroke="var(--green)" stroke-width="2"/>
</svg>
-/

import PhysProof.Foundations.ItFromBit.Brainfuck
import PhysProof.Foundations.ItFromBit.Interpreter
import Mathlib.Util.AssertNoSorry

/- TRUST BASE — session 787
The prose in this file below describes the pre-s787 state, when these proofs were
discharged by `native_decide` (the COMPILED evaluator, which adds one generated
axiom per use). That history is left exactly as written, because it is true
history and rewriting it would be the same defect this pass exists to fix.

Current state: All 2 sites in this file are now closed by kernel `decide` /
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

/- REFERENCES
PAPER: Wheeler 1990
  url: https://philpapers.org/rec/WHEIPQ
  "Information, Physics, Quantum: The Search for Links. Proc. 3rd Int. Symposium on Foundations of Quantum Mechanics, Tokyo 1989, pp. 354-368; reprinted in Zurek (ed.), Complexity, Entropy, and the Physics of Information, Addison-Wesley 1990. No DOI or arXiv identifier exists for this paper. The gap detector is the 'bit' in 'It from Bit': a concrete 102-character BF program that answers the yes/no question 'does this spectrum have a gap?'"

OPEN: Jaffe & Witten 2000
  url: https://www.claymath.org/millennium/yang-mills-the-maths-gap/
  doi: 10.1142/9789814350198_0018
  "Quantum Yang-Mills Theory. Clay Millennium Problem. The gap detector applies to finite approximations of the Yang-Mills Hamiltonian spectrum."

PAPER: Cubitt, Perez-Garcia & Wolf 2015
  url: https://arxiv.org/abs/1502.04573
  doi: 10.1038/nature16059
  cited_by: 191
  "Undecidability of the Spectral Gap. Nature 528: 207-211. Shows no such program can work for all infinite lattice Hamiltonians, but for finite spectra the gap detector is provably correct."

PAPER: [Boolos, Burgess, Jeffrey, Computability and Logic; Project-specific AST formalization](https://doi.org/10.1017/CBO9780511804076)
  url: https://doi.org/10.1017/CBO9780511804076
  doi: 10.1017/CBO9780511804076
-/

/- NARRATIVE
This file formalizes a concrete Brainfuck program that answers a yes-or-no question at
the heart of modern physics: does a given energy spectrum have a gap between its ground
state and first excited level? The construction directly instantiates Wheeler's "It from
Bit" thesis (1990), which posits that every physical observable ultimately reduces to a
binary measurement; here, the "bit" is the output of a minimal Turing-complete program
deciding gap existence on finite spectra, which is precisely the question posed by the
Clay Millennium Yang-Mills mass gap problem (Jaffe and Witten 2000) when applied to
lattice-regularized Hamiltonians. Two encodings are formalized: a unary scheme where each
tape cell marks an energy level as present (value 2) or absent (value 1), and a bitmap
scheme packing 256 levels into 32 bytes with bit-level extraction via iterated divmod2 --
both feeding into BF programs that compute a three-way AND of flags for ground-state
presence, level-1 absence, and higher-level existence. The formalization is careful to
situate itself relative to the undecidability result of Cubitt, Perez-Garcia, and Wolf
(2015), which proves no algorithm can decide the spectral gap for arbitrary infinite
lattice Hamiltonians; the gap detector is provably correct only for finite spectra, a
restriction that is physically meaningful for lattice approximations. All four
declarations that previously carried sorry are now fully proved, including parser
roundtrip theorems (via native_decide at the time; now closed by kernel decide +kernel,
see TRUST BASE above) confirming that the BF string representations
faithfully recover the AST, and the unary program is run by #eval on four test spectra
(its correctness for every finite spectrum, given enough fuel, is gapDetectorUnary_correct
in GapCorrectness.lean).
-/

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

/-! ## 3.5. Unary Encoding Properties -/

/-- `encodeUnary` on an empty spectrum is `[]`. -/
theorem encodeUnary_nil : encodeUnary ([] : FiniteSpectrum) = [] := by
  unfold encodeUnary listMaxNat; rfl

/-- Every value in `encodeUnary spec` is either 1 or 2. -/
theorem encodeUnary_mem_val (spec : FiniteSpectrum) :
    ∀ v ∈ encodeUnary spec, v = 1 ∨ v = 2 := by
  intro v hv
  unfold encodeUnary at hv
  match hmax : listMaxNat spec with
  | none => simp [hmax] at hv
  | some maxVal =>
    simp only [hmax] at hv
    rw [List.mem_map] at hv
    obtain ⟨i, _, rfl⟩ := hv
    split
    · exact Or.inr rfl
    · exact Or.inl rfl

/-- For `i` within the encoding length, `(encodeUnary spec)[i] = 2` iff
`spec.contains i = true`. -/
theorem encodeUnary_getElem (spec : FiniteSpectrum) (i : Nat)
    (hi : i < (encodeUnary spec).length) :
    (encodeUnary spec)[i] = (if spec.contains i then (2 : UInt8) else 1) := by
  have hne : encodeUnary spec ≠ [] := by intro h; simp [h] at hi
  have hspec_ne : spec ≠ [] := by
    intro h; subst h; simp [encodeUnary, listMaxNat] at hne
  have ⟨maxVal, hmax⟩ : ∃ mv, listMaxNat spec = some mv := by
    match spec, hspec_ne with
    | a :: rest, _ => exact ⟨rest.foldl Nat.max a, by unfold listMaxNat; rfl⟩
  have heq : encodeUnary spec = (List.range (maxVal + 1)).map (fun j =>
      if spec.contains j then (2 : UInt8) else 1) := by
    unfold encodeUnary; rw [hmax]
  simp only [heq, List.getElem_map, List.getElem_range,
    List.length_map, List.length_range] at hi ⊢

/-- `encodeUnary spec = []` iff `spec = []`. -/
theorem encodeUnary_eq_nil (spec : FiniteSpectrum) :
    encodeUnary spec = [] ↔ spec = [] := by
  constructor
  · intro h
    unfold encodeUnary at h
    match hmax : listMaxNat spec with
    | none =>
      simp [hmax] at h
      match spec with
      | [] => rfl
      | _ :: _ => unfold listMaxNat at hmax; simp at hmax
    | some maxVal =>
      simp [hmax] at h
  · intro h; subst h; exact encodeUnary_nil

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
def gapDetectorBitmapAST : List BFInstruction :=
  -- ### Cell layout
  --
  -- ```
  -- 0: byte0 (input, destructively processed; reused)
  -- 1: toggle for divmod2 (reused)
  -- 2: quotient for divmod2 (reused)
  -- 3-4: free
  -- 5: byte0/4
  -- 6: free
  -- 7: divmod2 temp
  -- 8: flag_A (bit 0 = ground state present)
  -- 9: flag_B (NOT bit 1 = level 1 absent)
  -- 10: flag_C (higher level ≥ 2 exists)
  -- 11: result (output)
  -- 12: scan byte
  -- 13: scan counter (31)
  -- ```
  --
  -- ### Algorithm
  --
  -- 1. Read byte 0 of the bitmap.
  -- 2. Extract bit 0 via divmod2 (byte0 mod 2 → flag_A).
  -- 3. Extract bit 1 via second divmod2 ((byte0/2) mod 2 → bit1).
  --    Compute flag_B = NOT bit1 (level 1 absent).
  -- 4. If byte0/4 > 0, set flag_C (bits 2–7 present).
  -- 5. Read 31 more bytes; if any nonzero, set flag_C.
  -- 6. Output flag_A AND flag_B AND flag_C.

  -- Phase 1: Read byte 0
  [ .input ] ++

  -- Phase 2: Divmod2 on cell 0 → remainder in cell 1 (bit 0), quotient in cell 2
  -- Uses cell 7 as temp for if-else toggle logic.
  -- Invariant: cell 1 toggles 0→1→0→… with each decrement of cell 0.
  -- When cell 1 was nonzero (pair complete), cell 2 is incremented.
  [ .loop [
    .decrement,
    -- cell7 [-]+
    .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
    .loop [.decrement], .increment,
    -- go to cell 1
    .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft,
    -- if cell 1 ≠ 0: cell2++, cell1 = 0, cell7--
    .loop [
      .moveRight, .increment,
      .moveLeft, .loop [.decrement],
      .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
      .decrement,
      .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft
    ],
    -- else (cell 7 still 1): cell1 = 1, cell7 = 0
    .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
    .loop [
      .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft,
      .increment,
      .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
      .decrement
    ],
    .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft
  ] ] ++

  -- Move cell 1 (bit 0) → cell 8 (flag_A): cell1[cell8+ cell1-]
  [ .moveRight,
    .loop [
      .decrement,
      .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
      .increment,
      .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft
    ] ] ++

  -- Phase 3: Move cell 2 → cell 0 for second divmod2
  [ .moveRight,
    .loop [
      .decrement,
      .moveLeft, .moveLeft, .increment,
      .moveRight, .moveRight
    ],
    .moveLeft, .moveLeft
  ] ++

  -- Divmod2 on cell 0 (= byte0/2): remainder → cell 1 (bit 1), quotient → cell 2 (byte0/4)
  [ .loop [
    .decrement,
    .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
    .loop [.decrement], .increment,
    .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft,
    .loop [
      .moveRight, .increment,
      .moveLeft, .loop [.decrement],
      .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
      .decrement,
      .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft
    ],
    .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
    .loop [
      .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft,
      .increment,
      .moveRight, .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
      .decrement
    ],
    .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft
  ] ] ++

  -- Compute flag_B = NOT bit1 in cell 9
  -- cell9 [-]+ ; cell1[ cell9- cell1[-] ]
  [ .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
    .moveRight, .moveRight, .moveRight, .moveRight,
    .loop [.decrement], .increment,
    .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft,
    .moveLeft, .moveLeft, .moveLeft,
    .loop [
      .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
      .moveRight, .moveRight, .moveRight,
      .decrement,
      .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft,
      .moveLeft, .moveLeft, .moveLeft,
      .loop [.decrement]
    ] ] ++

  -- Move cell 2 (byte0/4) → cell 5: cell2[cell5+ cell2-]
  [ .moveRight,
    .loop [
      .decrement,
      .moveRight, .moveRight, .moveRight,
      .increment,
      .moveLeft, .moveLeft, .moveLeft
    ] ] ++

  -- Phase 4: If byte0/4 > 0, set cell 10 (flag_C)
  -- cell5[ [-] >>>>> [-]+ <<<<< ]
  [ .moveRight, .moveRight, .moveRight,
    .loop [
      .loop [.decrement],
      .moveRight, .moveRight, .moveRight, .moveRight, .moveRight,
      .loop [.decrement], .increment,
      .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft
    ] ] ++

  -- Phase 5: Read remaining 31 bytes; any nonzero → set cell 10
  -- Go to cell 13, set counter = 31
  [ .moveRight, .moveRight, .moveRight, .moveRight,
    .moveRight, .moveRight, .moveRight, .moveRight
  ] ++
  List.replicate 31 .increment ++

  -- Loop: while counter > 0, read byte into cell 12
  [ .loop [
    .decrement,
    .moveLeft,
    .input,
    -- if cell12 ≠ 0: clear, set cell10 = 1
    .loop [
      .loop [.decrement],
      .moveLeft, .moveLeft,
      .loop [.decrement], .increment,
      .moveRight, .moveRight
    ],
    .moveRight
  ] ] ++

  -- Phase 6: Result = flag_A AND flag_B AND flag_C → cell 11
  -- Go to cell 8 (from cell 13)
  [ .moveLeft, .moveLeft, .moveLeft, .moveLeft, .moveLeft,
    -- Nested AND: if cell8: if cell9: if cell10: cell11 = 1
    .loop [
      .loop [.decrement],
      .moveRight,
      .loop [
        .loop [.decrement],
        .moveRight,
        .loop [
          .loop [.decrement],
          .moveRight, .increment,
          .moveLeft
        ],
        .moveLeft
      ],
      .moveLeft
    ],
    -- Output cell 11
    .moveRight, .moveRight, .moveRight,
    .output
  ]

/-- The gap detector bitmap BF program as a string. -/
def gapDetectorBitmapStr : String :=
  instrListToString gapDetectorBitmapAST

/-! ## 7. Parser Roundtrip Theorems -/

/-- Parsing the string representation of the unary gap detector recovers the AST. -/
theorem parse_unary : bfParse gapDetectorUnaryStr = some gapDetectorUnaryAST := by
  decide +kernel

/-- Parsing the string representation of the bitmap gap detector recovers the AST.

    Construction-tautology disclosure: `gapDetectorBitmapStr` is defined just
    above as the serialization of `gapDetectorBitmapAST`, so this (like
    `parse_unary`) is a kernel-checked round-trip over our own artifact —
    serialize, then parse, and compare. The content is the verified
    round-trip on this concrete program, not a general parser-correctness
    theorem. -/
theorem parse_bitmap : bfParse gapDetectorBitmapStr = some gapDetectorBitmapAST := by
  decide +kernel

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

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry gapDetectorBitmapAST
assert_no_sorry gapDetectorBitmapStr
assert_no_sorry parse_bitmap
assert_no_sorry parse_unary
end PhysProof
-- ============================================================
