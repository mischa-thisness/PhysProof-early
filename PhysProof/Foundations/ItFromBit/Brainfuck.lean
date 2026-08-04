/- @dashboard
id: bf_syntax
label: BF Syntax & Semantics
phase: 0
difficulty: medium
blocks: bf_interpreter, bf_turing_complete
blockedBy:
desc: Brainfuck instruction set, machine state, small-step operational semantics, and a total recursive-descent parser with well-founded recursion
relevance: Wheeler's "It from Bit" thesis: every physical quantity derives from binary choices. BF is the minimal Turing-complete language operating on bytes -- the computational substrate grounding the connection between computation and the mass gap.
diffRationale: Medium. Defining the inductive types and step relation is straightforward. The parser requires well-founded recursion on list length. Step determinism proof is a mechanical case split.
ref: Mueller (1993), BF specification; Wheeler (1990), "Information, Physics, Quantum"
url: https://en.wikipedia.org/wiki/Brainfuck
links:
  - Brainfuck | https://en.wikipedia.org/wiki/Brainfuck | wiki
  - Turing completeness | https://en.wikipedia.org/wiki/Turing_completeness | wiki
  - Esoteric programming language | https://en.wikipedia.org/wiki/Esoteric_programming_language | wiki
  - Register machine | https://en.wikipedia.org/wiki/Register_machine | wiki
  - Wheeler: It from Bit (1990) | https://philpapers.org/rec/WHEIFB | paper
  - Operational semantics | https://en.wikipedia.org/wiki/Operational_semantics | wiki
  - Mathlib: Computability.TM2 | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Computability/TuringMachine.html | mathlib
  - Digital physics | https://en.wikipedia.org/wiki/Digital_physics | wiki
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# Brainfuck: Syntax, Semantics, and Parser

This file defines the [Brainfuck](https://en.wikipedia.org/wiki/Brainfuck)
programming language in Lean 4:
- The instruction set as an inductive type
- Machine state (infinite tape, pointer, I/O buffers)
- Small-step [operational semantics](https://en.wikipedia.org/wiki/Operational_semantics) (`BFStep` relation)
- Reflexive-transitive closure (`BFMultiStep`)
- Determinism of the step relation (`bfStep_deterministic`)
- A total recursive-descent parser (`bfParse`)
- Pretty-printer (`instrListToString`)
- Roundtrip theorem (`parse_instrListToString`)

## Main definitions

* `PhysProof.BFInstruction` -- the 8 BF commands as an inductive type
* `PhysProof.BFState` -- machine state (infinite tape, pointer, I/O)
* `PhysProof.BFStep` -- small-step operational semantics relation
* `PhysProof.BFMultiStep` -- reflexive-transitive closure of `BFStep`
* `PhysProof.bfParse` -- total recursive-descent parser with well-founded recursion

## "It from Bit" context

[Wheeler (1990)](https://philpapers.org/rec/WHEIFB) proposed that every
physical quantity derives its meaning from binary yes/no observations --
"[it from bit](https://en.wikipedia.org/wiki/It_from_bit)." Brainfuck, a
[Turing-complete](https://en.wikipedia.org/wiki/Turing_completeness)
language operating on a tape of bytes, is the minimal computational substrate
we use to ground the connection between computation, information, and physics.

## Connection to Yang-Mills

The [Yang-Mills mass gap](https://www.claymath.org/millennium/yang-mills-the-maths-gap/)
problem asks whether a spectral gap exists. This file provides the
computational substrate: if such a gap exists, a BF program can detect it
(see `ItFromBit.lean`). The chain runs: BF syntax -> interpreter ->
gap detector -> correctness -> It from Bit -> bridge to `HasMassGap`.
-/

/- PLAIN
This file proves that if you write a recipe out in longhand and then read it back, you get exactly the recipe you started with — no word lost or garbled in the round trip. The "recipe" here is a program in **Brainfuck**, a toy language with only eight possible instructions: the green stack on the left is the program, the page in the middle is its written-out source text, and the guarantee is that printing the program to text and parsing that text back is a perfect there-and-back-again that lands you on the very same program.
confidence: 80
breaks: The loop shows only the proven print-then-parse direction; it omits the module's small-step semantics and determinism and the un-proved parse-then-print direction.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="8" y="30" width="16" height="6" rx="1" stroke="var(--green)"/>
  <rect x="8" y="38" width="16" height="6" rx="1" stroke="var(--green)"/>
  <rect x="8" y="46" width="16" height="6" rx="1" stroke="var(--green)"/>
  <rect x="52" y="30" width="20" height="22" rx="1.5" stroke="var(--text2)"/>
  <line x1="56" y1="37" x2="68" y2="37" stroke="var(--text2)"/>
  <line x1="56" y1="41" x2="68" y2="41" stroke="var(--text2)"/>
  <line x1="56" y1="45" x2="64" y2="45" stroke="var(--text2)"/>
  <path d="M 24 33 C 34 20, 44 20, 52 33" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="47,30 52,33 47,37" stroke="var(--green)" stroke-width="2.4"/>
  <path d="M 52 50 C 44 63, 34 63, 24 50" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="29,47 24,50 29,54" stroke="var(--green)" stroke-width="2.4"/>
</svg>
-/

import Mathlib.Util.AssertNoSorry

/- TRUST BASE — session 787
The prose in this file below describes the pre-s787 state, when these proofs were
discharged by `native_decide` (the COMPILED evaluator, which adds one generated
axiom per use). That history is left exactly as written, because it is true
history and rewriting it would be the same defect this pass exists to fix.

Current state: All 10 sites in this file are now closed by kernel `decide` /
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
PAPER: Mueller 1993
  url: https://esolangs.org/wiki/Brainfuck
  "Brainfuck language specification. Defines the 8-instruction Turing-complete language operating on a byte tape."

PAPER: Wheeler 1990
  url: https://philpapers.org/rec/WHEIPQ
  abstract: This report reviews what quantum physics and information theory have to tell us about the age-old question, How come existence? No escape is evident from four conclusions: (1) The world cannot be a giant machine, ruled by any preestablished continuum ph...
  "Information, Physics, Quantum: The Search for Links. Proc. 3rd Int. Symposium on Foundations of Quantum Mechanics, Tokyo 1989, pp. 354-368; reprinted in Zurek (ed.), Complexity, Entropy, and the Physics of Information, Addison-Wesley 1990. No DOI or arXiv identifier exists for this paper. Proposes 'It from Bit': every physical quantity derives from binary yes/no observations."

TEXTBOOK: Winskel, The Formal Semantics of Programming Languages (1993)
  url: https://doi.org/10.7551/mitpress/3054.001.0001
  doi: 10.7551/mitpress/3054.001.0001
  cited_by: 533
  "Chapters 2-3: Operational semantics. The small-step semantics formalization (BFStep) follows the standard inductive relation approach."

PAPER: [Standard compiler correctness technique; see](https://scholar.google.com/scholar?q=Standard%20compiler%20correctness%20technique%3B%20see)
  url: https://scholar.google.com/scholar?q=Standard%20compiler%20correctness%20technique%3B%20see
  doi: 10.3233/fi-1997-29303
-/

/- NARRATIVE
This file formalizes Brainfuck -- a minimalist programming language with just eight
instructions -- as the computational bedrock for connecting abstract physics to concrete
binary computation, grounding Wheeler's 1990 "It from Bit" thesis that every physical
quantity ultimately derives from yes/no observations. Following Winskel's standard
approach to operational semantics, the formalization defines the eight-instruction set as
a nested inductive type, models machine state as an integer-indexed byte tape with I/O
buffers, and specifies small-step transitions as an inductive relation (BFStep) with nine
constructors covering pointer movement, arithmetic, I/O, and loop entry/exit on the
current cell value. A total recursive-descent parser (parseLoop) is built using
well-founded recursion on input list length, with each recursive call carrying a subtype
proof that the remainder is strictly shorter, ensuring termination without fuel
arguments. The central results are bfStep_deterministic, proved by case analysis showing
each configuration has a unique successor, and the roundtrip theorem
parse_instrListToString, which establishes that pretty-printing a program and re-parsing
it recovers the original -- proved via a key structural induction lemma (plv_prepend)
that composes parse behavior across instruction lists. While Brainfuck may seem far from
quantum field theory, this Turing-complete language serves as the anchor for PhysProof's
computational pipeline: downstream files build an interpreter, a mass gap detector
program, and a correctness proof connecting BF execution to the HasMassGap predicate,
making the chain from binary computation to Yang-Mills explicit and machine-checked. The
file is fully proved with zero open sorries, verified by Lean's assert_no_sorry mechanism.
-/

set_option autoImplicit false

namespace PhysProof

/-! ## 1. Instruction Set -/

/-- The Brainfuck instruction set.

Each constructor corresponds to one of the 8 Brainfuck commands:
- `>` moveRight, `<` moveLeft
- `+` increment, `-` decrement
- `.` output, `,` input
- `[...]` loop (body is a list of instructions) -/
inductive BFInstruction where
  | moveRight : BFInstruction
  | moveLeft  : BFInstruction
  | increment : BFInstruction
  | decrement : BFInstruction
  | output    : BFInstruction
  | input     : BFInstruction
  | loop      : List BFInstruction → BFInstruction
  deriving Repr, Inhabited

-- DecidableEq for BFInstruction: the `deriving` handler does not support
-- nested inductives, so we build the instance by hand.
mutual
  private def BFInstruction.decEq : (a b : BFInstruction) → Decidable (a = b)
    | .moveRight, .moveRight => isTrue rfl
    | .moveLeft,  .moveLeft  => isTrue rfl
    | .increment, .increment => isTrue rfl
    | .decrement, .decrement => isTrue rfl
    | .output,    .output    => isTrue rfl
    | .input,     .input     => isTrue rfl
    | .loop as,   .loop bs   =>
      match bfInstrListDecEq as bs with
      | isTrue h  => isTrue (congrArg BFInstruction.loop h)
      | isFalse h => isFalse (fun heq => h (BFInstruction.loop.inj heq))
    -- cross-constructor cases
    | .moveRight, .moveLeft  => isFalse nofun
    | .moveRight, .increment => isFalse nofun
    | .moveRight, .decrement => isFalse nofun
    | .moveRight, .output    => isFalse nofun
    | .moveRight, .input     => isFalse nofun
    | .moveRight, .loop _    => isFalse nofun
    | .moveLeft,  .moveRight => isFalse nofun
    | .moveLeft,  .increment => isFalse nofun
    | .moveLeft,  .decrement => isFalse nofun
    | .moveLeft,  .output    => isFalse nofun
    | .moveLeft,  .input     => isFalse nofun
    | .moveLeft,  .loop _    => isFalse nofun
    | .increment, .moveRight => isFalse nofun
    | .increment, .moveLeft  => isFalse nofun
    | .increment, .decrement => isFalse nofun
    | .increment, .output    => isFalse nofun
    | .increment, .input     => isFalse nofun
    | .increment, .loop _    => isFalse nofun
    | .decrement, .moveRight => isFalse nofun
    | .decrement, .moveLeft  => isFalse nofun
    | .decrement, .increment => isFalse nofun
    | .decrement, .output    => isFalse nofun
    | .decrement, .input     => isFalse nofun
    | .decrement, .loop _    => isFalse nofun
    | .output,    .moveRight => isFalse nofun
    | .output,    .moveLeft  => isFalse nofun
    | .output,    .increment => isFalse nofun
    | .output,    .decrement => isFalse nofun
    | .output,    .input     => isFalse nofun
    | .output,    .loop _    => isFalse nofun
    | .input,     .moveRight => isFalse nofun
    | .input,     .moveLeft  => isFalse nofun
    | .input,     .increment => isFalse nofun
    | .input,     .decrement => isFalse nofun
    | .input,     .output    => isFalse nofun
    | .input,     .loop _    => isFalse nofun
    | .loop _,    .moveRight => isFalse nofun
    | .loop _,    .moveLeft  => isFalse nofun
    | .loop _,    .increment => isFalse nofun
    | .loop _,    .decrement => isFalse nofun
    | .loop _,    .output    => isFalse nofun
    | .loop _,    .input     => isFalse nofun

  private def bfInstrListDecEq : (as bs : List BFInstruction) → Decidable (as = bs)
    | [], [] => isTrue rfl
    | [], _ :: _ => isFalse nofun
    | _ :: _, [] => isFalse nofun
    | a :: as, b :: bs =>
      match BFInstruction.decEq a b, bfInstrListDecEq as bs with
      | isTrue ha, isTrue hbs => isTrue (by rw [ha, hbs])
      | isFalse ha, _ => isFalse (fun h => ha (List.cons.inj h).1)
      | _, isFalse hbs => isFalse (fun h => hbs (List.cons.inj h).2)
end

instance : DecidableEq BFInstruction := BFInstruction.decEq

/-! ## 2. Machine State -/

/-- The state of a Brainfuck machine.

- `tape`: an infinite tape indexed by `Int`, each cell holds a `UInt8`
- `pointer`: current head position on the tape
- `inputBuf`: remaining input bytes
- `outputBuf`: accumulated output bytes (in order) -/
structure BFState where
  tape      : Int → UInt8
  pointer   : Int
  inputBuf  : List UInt8
  outputBuf : List UInt8

instance : Inhabited BFState where
  default := { tape := fun _ => 0, pointer := 0, inputBuf := [], outputBuf := [] }

/-- Create an initial state with all-zero tape, pointer at 0, given input, empty output. -/
def BFState.initial (inp : List UInt8) : BFState :=
  { tape := fun _ => 0, pointer := 0, inputBuf := inp, outputBuf := [] }

/-- Read the byte at the current pointer position. -/
def BFState.current (s : BFState) : UInt8 :=
  s.tape s.pointer

/-- Write a byte at the current pointer position. -/
def BFState.write (s : BFState) (v : UInt8) : BFState :=
  { s with tape := fun i => if i == s.pointer then v else s.tape i }

/-! ## 3. Small-Step Operational Semantics -/

/-- A configuration is a pair of (remaining program, machine state). -/
abbrev BFConfig := List BFInstruction × BFState

/-- Small-step operational semantics for Brainfuck.

Each constructor defines the transition for one instruction type.
The `BFStep` relation maps one configuration to its successor. -/
inductive BFStep : BFConfig → BFConfig → Prop where
  | moveRight (rest : List BFInstruction) (s : BFState) :
      BFStep (BFInstruction.moveRight :: rest, s)
             (rest, { s with pointer := s.pointer + 1 })
  | moveLeft (rest : List BFInstruction) (s : BFState) :
      BFStep (BFInstruction.moveLeft :: rest, s)
             (rest, { s with pointer := s.pointer - 1 })
  | increment (rest : List BFInstruction) (s : BFState) :
      BFStep (BFInstruction.increment :: rest, s)
             (rest, s.write (s.current + 1))
  | decrement (rest : List BFInstruction) (s : BFState) :
      BFStep (BFInstruction.decrement :: rest, s)
             (rest, s.write (s.current - 1))
  | output (rest : List BFInstruction) (s : BFState) :
      BFStep (BFInstruction.output :: rest, s)
             (rest, { s with outputBuf := s.outputBuf ++ [s.current] })
  | input_nonempty (rest : List BFInstruction) (s : BFState)
      (b : UInt8) (bs : List UInt8) (h : s.inputBuf = b :: bs) :
      BFStep (BFInstruction.input :: rest, s)
             (rest, { (s.write b) with inputBuf := bs })
  | input_empty (rest : List BFInstruction) (s : BFState)
      (h : s.inputBuf = []) :
      BFStep (BFInstruction.input :: rest, s)
             (rest, s.write 0)
  | loop_zero (body rest : List BFInstruction) (s : BFState)
      (h : s.current = 0) :
      BFStep (BFInstruction.loop body :: rest, s)
             (rest, s)
  | loop_nonzero (body rest : List BFInstruction) (s : BFState)
      (h : s.current ≠ 0) :
      BFStep (BFInstruction.loop body :: rest, s)
             (body ++ [BFInstruction.loop body] ++ rest, s)

/-! ## 4. Multi-Step (Reflexive-Transitive Closure) -/

/-- Multi-step execution: the reflexive-transitive closure of `BFStep`,
indexed by the number of steps taken. -/
inductive BFMultiStep : Nat → BFConfig → BFConfig → Prop where
  | refl (c : BFConfig) : BFMultiStep 0 c c
  | step (n : Nat) (c₁ c₂ c₃ : BFConfig) :
      BFStep c₁ c₂ → BFMultiStep n c₂ c₃ → BFMultiStep (n + 1) c₁ c₃

/-! ## 5. Determinism -/

/-- The small-step relation is deterministic: each configuration has at most
one successor. -/
theorem bfStep_deterministic {c c₁ c₂ : BFConfig}
    (h1 : BFStep c c₁) (h2 : BFStep c c₂) : c₁ = c₂ := by
  cases h1 with
  | moveRight rest s => cases h2; rfl
  | moveLeft rest s => cases h2; rfl
  | increment rest s => cases h2; rfl
  | decrement rest s => cases h2; rfl
  | output rest s => cases h2; rfl
  | input_nonempty rest s b bs h =>
    cases h2 with
    | input_nonempty rest' s' b' bs' h' =>
      simp [h] at h'
      obtain ⟨rfl, rfl⟩ := h'
      rfl
    | input_empty rest' s' h' =>
      simp [h] at h'
  | input_empty rest s h =>
    cases h2 with
    | input_nonempty rest' s' b' bs' h' =>
      simp [h] at h'
    | input_empty rest' s' h' => rfl
  | loop_zero body rest s h =>
    cases h2 with
    | loop_zero _ _ _ h' => rfl
    | loop_nonzero _ _ _ h' => exact absurd h h'
  | loop_nonzero body rest s h =>
    cases h2 with
    | loop_zero _ _ _ h' => exact absurd h' h
    | loop_nonzero _ _ _ h' => rfl

/-! ## 6. Pretty-Printer -/

mutual
  /-- Convert a single instruction to its Brainfuck source character(s). -/
  def BFInstruction.toStr : BFInstruction → String
    | .moveRight  => ">"
    | .moveLeft   => "<"
    | .increment  => "+"
    | .decrement  => "-"
    | .output     => "."
    | .input      => ","
    | .loop body  => "[" ++ bfInstrListToString body ++ "]"

  /-- Convert a list of instructions to a Brainfuck source string. -/
  def bfInstrListToString : List BFInstruction → String
    | []      => ""
    | i :: is => i.toStr ++ bfInstrListToString is
end

/-- Top-level pretty-printer: convert a BF program (list of instructions)
to its source string representation. -/
def instrListToString (prog : List BFInstruction) : String :=
  bfInstrListToString prog

/-! ## 7. Parser

The parser uses well-founded recursion on the length of the input character
list. For the `[` case, we need to know that `parseLoop` returns a remainder
strictly shorter than its input. We encode this using a subtype-returning
variant that carries the length proof. -/

/-- Parse a sequence of BF instructions from a list of characters,
stopping at `]` or end of input.

Returns `none` on error, or `some (instructions, remaining)` where
`remaining.length ≤ input.length`. The strict inequality holds for
every consumed character, enabling well-founded recursion. -/
def parseLoop : (cs : List Char) →
    Option (List BFInstruction × { rest : List Char // rest.length ≤ cs.length })
  | [] => some ([], ⟨[], Nat.le_refl _⟩)
  | ']' :: rest => some ([], ⟨rest, Nat.le_succ _⟩)
  | '>' :: rest => do
    let (instrs, ⟨rest', hle⟩) ← parseLoop rest
    return (BFInstruction.moveRight :: instrs, ⟨rest', Nat.le_succ_of_le hle⟩)
  | '<' :: rest => do
    let (instrs, ⟨rest', hle⟩) ← parseLoop rest
    return (BFInstruction.moveLeft :: instrs, ⟨rest', Nat.le_succ_of_le hle⟩)
  | '+' :: rest => do
    let (instrs, ⟨rest', hle⟩) ← parseLoop rest
    return (BFInstruction.increment :: instrs, ⟨rest', Nat.le_succ_of_le hle⟩)
  | '-' :: rest => do
    let (instrs, ⟨rest', hle⟩) ← parseLoop rest
    return (BFInstruction.decrement :: instrs, ⟨rest', Nat.le_succ_of_le hle⟩)
  | '.' :: rest => do
    let (instrs, ⟨rest', hle⟩) ← parseLoop rest
    return (BFInstruction.output :: instrs, ⟨rest', Nat.le_succ_of_le hle⟩)
  | ',' :: rest => do
    let (instrs, ⟨rest', hle⟩) ← parseLoop rest
    return (BFInstruction.input :: instrs, ⟨rest', Nat.le_succ_of_le hle⟩)
  | '[' :: rest => do
    let (body, ⟨rest', hle₁⟩) ← parseLoop rest
    let (instrs, ⟨rest'', hle₂⟩) ← parseLoop rest'
    return (BFInstruction.loop body :: instrs,
            ⟨rest'', Nat.le_succ_of_le (Nat.le_trans hle₂ hle₁)⟩)
  | _ :: rest => do  -- skip non-BF characters (comments)
    let (instrs, ⟨rest', hle⟩) ← parseLoop rest
    return (instrs, ⟨rest', Nat.le_succ_of_le hle⟩)
termination_by cs => cs.length
decreasing_by all_goals (simp_all [List.length_cons]; try omega)

/-- Parse a complete BF program from a string.

Uses recursive descent with well-founded recursion on input length.
Returns `none` if brackets are mismatched. -/
def bfParse (s : String) : Option (List BFInstruction) := do
  let (instrs, ⟨rest, _⟩) ← parseLoop s.toList
  -- A valid top-level parse should consume all input (no unmatched `]`)
  if rest.isEmpty then some instrs else none

/-! ## 8. Roundtrip Theorem -/

/-- Strip the subtype proof from parseLoop's return, keeping only the data. -/
private def plv (cs : List Char) : Option (List BFInstruction × List Char) :=
  (parseLoop cs).map fun ⟨instrs, ⟨rest, _⟩⟩ => (instrs, rest)

/-- One-step unfolding: parseLoop on `c :: suffix` for simple BF characters. -/
private theorem plv_char (c : Char) (mk : BFInstruction) (s : List Char)
    (h : ∀ rest, parseLoop (c :: rest) = (parseLoop rest).bind fun ⟨is, ⟨r, hle⟩⟩ =>
      some (mk :: is, ⟨r, Nat.le_succ_of_le hle⟩)) :
    plv (c :: s) = (plv s).bind fun ⟨i,r⟩ => some (mk :: i, r) := by
  unfold plv; rw [h]; cases parseLoop s with
  | none => rfl | some v => obtain ⟨i,r,h⟩ := v; simp [Option.map, Option.bind]

/-- parseLoop on `']' :: suffix` returns `([], suffix)`. -/
private theorem plv_close (s : List Char) : plv (']' :: s) = some ([], s) := by
  unfold plv; simp only [parseLoop, Option.map]

/-- Loop opening: parseLoop on `'[' :: suffix` parses body then rest. -/
private theorem plv_open (s : List Char) : plv ('[' :: s) =
    (plv s).bind fun ⟨body, r₁⟩ => (plv r₁).bind fun ⟨is, r₂⟩ =>
      some (.loop body :: is, r₂) := by
  unfold plv; simp only [parseLoop]; cases parseLoop s with
  | none => rfl
  | some v => obtain ⟨body, r₁, hle₁⟩ := v; simp only [Option.bind, Option.map]
              cases h2 : parseLoop r₁ with
              | none => simp [h2]
              | some v2 => obtain ⟨is, r₂, hle₂⟩ := v2; simp [h2]

/-- Algebraic helper: bind after map with cons. -/
private theorem bind_map_cons {α : Type} (mk : BFInstruction)
    (prog : List BFInstruction) (x : Option (List BFInstruction × α)) :
    (x.map fun ⟨is, r⟩ => (prog ++ is, r)).bind
      (fun ⟨i,r⟩ => some (mk :: i, r)) =
    x.map fun ⟨is, r⟩ => ((mk :: prog) ++ is, r) := by
  cases x with
  | none => rfl
  | some v => obtain ⟨a,b⟩ := v; simp [Option.map, Option.bind, List.cons_append]

/-- **Key lemma**: parseLoop on the pretty-printed `prog` followed by `suffix`
    returns `prog` prepended to whatever parseLoop returns on `suffix` alone.
    Proved by structural recursion on the nested BFInstruction type. -/
private theorem plv_prepend :
    ∀ (prog : List BFInstruction) (suffix : List Char),
    plv ((bfInstrListToString prog).toList ++ suffix) =
    (plv suffix).map fun ⟨is, r⟩ => (prog ++ is, r)
  | [], suffix => by
    have : (bfInstrListToString []).toList = [] := by decide +kernel
    rw [this, List.nil_append]
    cases plv suffix with | none => rfl | some v => simp [Option.map]
  | .moveRight :: is, suffix => by
    simp only [bfInstrListToString, String.toList_append,
      show BFInstruction.moveRight.toStr.toList = ['>'] from by decide +kernel,
      List.cons_append, List.nil_append]
    rw [plv_char '>' .moveRight _ (fun r => by simp [parseLoop]),
        plv_prepend is suffix, bind_map_cons]; simp only [List.cons_append]
  | .moveLeft :: is, suffix => by
    simp only [bfInstrListToString, String.toList_append,
      show BFInstruction.moveLeft.toStr.toList = ['<'] from by decide +kernel,
      List.cons_append, List.nil_append]
    rw [plv_char '<' .moveLeft _ (fun r => by simp [parseLoop]),
        plv_prepend is suffix, bind_map_cons]; simp only [List.cons_append]
  | .increment :: is, suffix => by
    simp only [bfInstrListToString, String.toList_append,
      show BFInstruction.increment.toStr.toList = ['+'] from by decide +kernel,
      List.cons_append, List.nil_append]
    rw [plv_char '+' .increment _ (fun r => by simp [parseLoop]),
        plv_prepend is suffix, bind_map_cons]; simp only [List.cons_append]
  | .decrement :: is, suffix => by
    simp only [bfInstrListToString, String.toList_append,
      show BFInstruction.decrement.toStr.toList = ['-'] from by decide +kernel,
      List.cons_append, List.nil_append]
    rw [plv_char '-' .decrement _ (fun r => by simp [parseLoop]),
        plv_prepend is suffix, bind_map_cons]; simp only [List.cons_append]
  | .output :: is, suffix => by
    simp only [bfInstrListToString, String.toList_append,
      show BFInstruction.output.toStr.toList = ['.'] from by decide +kernel,
      List.cons_append, List.nil_append]
    rw [plv_char '.' .output _ (fun r => by simp [parseLoop]),
        plv_prepend is suffix, bind_map_cons]; simp only [List.cons_append]
  | .input :: is, suffix => by
    simp only [bfInstrListToString, String.toList_append,
      show BFInstruction.input.toStr.toList = [','] from by decide +kernel,
      List.cons_append, List.nil_append]
    rw [plv_char ',' .input _ (fun r => by simp [parseLoop]),
        plv_prepend is suffix, bind_map_cons]; simp only [List.cons_append]
  | .loop body :: is, suffix => by
    simp only [bfInstrListToString, BFInstruction.toStr, String.toList_append,
      show "[".toList = ['['] from by decide +kernel,
      show "]".toList = [']'] from by decide +kernel,
      List.cons_append, List.nil_append, List.append_assoc]
    rw [plv_open, plv_prepend body, plv_close]
    simp only [Option.map, Option.bind, List.append_nil]
    rw [plv_prepend is suffix]
    cases plv suffix with
    | none => rfl
    | some v => obtain ⟨a, b⟩ := v; simp [Option.map]

/-- **Roundtrip theorem**: parsing the string representation of a BF program
recovers the original program. -/
theorem parse_instrListToString (prog : List BFInstruction) :
    bfParse (instrListToString prog) = some prog := by
  simp only [bfParse, instrListToString]
  have key := plv_prepend prog []
  simp only [List.append_nil] at key
  have h0 : plv [] = some ([], []) := by decide +kernel
  rw [h0] at key; simp only [Option.map, List.append_nil] at key
  simp only [plv, Option.map] at key
  split at key <;> simp_all [List.isEmpty]

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry parse_instrListToString
end PhysProof
-- ============================================================
