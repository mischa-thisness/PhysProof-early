/- @dashboard
id: bf_compiler_io_free
label: BF Compiler Is I/O-Free
phase: 0
difficulty: easy
blocks:
blockedBy: bf_compiler
desc: Kernel certificate that the in-tree register-machine to Brainfuck \
  compiler emits no input and no output instruction, so every run of a \
  compiled machine halts with empty output or does not halt
relevance: Records, as theorems, that the compiler in Compiler.lean cannot \
  by itself produce any byte of output. A route that needs a Brainfuck \
  program printing a verdict byte (for example the one sketched for \
  self_verification_chain) needs new I/O code around or inside the \
  compiler; with two instructions of I/O glue the unpinned one-byte \
  conclusion is witnessed by an echo, so the glue is the content.
diffRationale: Easy. Structural induction over BF instruction lists and \
  the fuel-bounded interpreter; no sorry, standard axioms only.
ref: Mueller (1993), Brainfuck specification; Minsky (1967), register machines
url: https://esolangs.org/wiki/Brainfuck
---
# The in-tree RM → BF compiler is I/O-free

`compile : RegisterMachine → List BFInstruction` (`Compiler.lean`) is built
from `bfRight`, `bfLeft`, `bfClear`, `bfSet`, `bfDec`, the move/copy
primitives and loops. None of them contains the Brainfuck instructions `.`
(output) or `,` (input). This file turns that observation into theorems:

* `NoIO` / `NoIOL`: an instruction (list) contains no `.input` and no
  `.output` at any loop depth;
* `run_noIO`: a halting run of an I/O-free program leaves the output buffer
  unchanged;
* `noIOL_compile`: every compiled register machine is I/O-free;
* `compile_output_free`: every run of `compile rm`, on every input and at
  every fuel, is `none` or `some []`;
* `compile_never_emits_a_byte`: hence it never returns `some [b]`;
* `no_compiled_machine_witnesses_byte_family`: no `compile rm` can serve as
  the single program in a statement of the shape
  `∃ prog, ∀ a, ∃ inp k, bfRunOnInput prog inp k = some [v a]`.

## Two-sided control

`ioShim rm` wraps `compile rm` in five-cell moves plus one `.input` and one
`.output`. `ioShim_halt_echoes` shows that with this glue the halting machine
already echoes any byte, and `ioShim_witnesses_byte_family` shows that the
glued program witnesses the one-byte family shape for every verdict function
when the input may depend on the verdict. `ioShim_inc_example` shows a
non-identity compiled machine (`inc R0; halt`) computing `41 ↦ 42` through
the glue. So the I/O-freeness proved here is a property of the bare compiler
image, and it is broken by two instructions of glue.

## What this does not prove

* It does not refute any target theorem. It is a certificate about one
  candidate proof route: the bare compiler output cannot print a byte.
* It says nothing about BF programs that add their own input/output code
  around compiled machines. Such glue exists (`ioShim`), and with an input
  that may depend on the answer it makes the unpinned one-byte shape
  degenerate, exactly as `bfEcho` already does.
* It does not say whether a pinned-input statement (input fixed by an
  encoder that does not mention the verdict) is provable through some
  extension of `compile`. That needs a BF-with-I/O simulation theorem for an
  unbounded input family, which is not in tree. The in-tree simulation
  theorem `brainfuck_simulates_register_machine_from_zero`
  (`TuringComplete.lean`) is halting-only, starts from `BFState.initial []`
  with no input, and assumes at most 256 instructions and small register
  values (`rmTraceSmall`).
-/

/- PLAIN
A translator turns instructions for a simple counting machine into a tiny tape language. This file checks one fact about the translator's output: it never contains the two words of the tape language that read a letter in or write a letter out. So a translated program, run on anything, ends with an empty printout or never ends. To get a printed answer you must add your own reading and writing steps around it, and the file shows that two such steps are already enough to copy any input letter straight to the output.
confidence: 80
breaks: The picture hides that "never ends" means "does not halt within the given fuel", and that the copying trick only works because the input is allowed to depend on the answer.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="24" y="26" width="32" height="28" rx="3" stroke="var(--text2)"/>
  <line x1="6" y1="40" x2="22" y2="40" stroke="var(--red)" stroke-dasharray="3 3"/>
  <line x1="58" y1="40" x2="74" y2="40" stroke="var(--red)" stroke-dasharray="3 3"/>
  <line x1="10" y1="34" x2="18" y2="46" stroke="var(--red)"/>
  <line x1="62" y1="34" x2="70" y2="46" stroke="var(--red)"/>
  <line x1="30" y1="34" x2="50" y2="34" stroke="var(--text2)"/>
  <line x1="30" y1="40" x2="50" y2="40" stroke="var(--text2)"/>
  <line x1="30" y1="46" x2="44" y2="46" stroke="var(--text2)"/>
</svg>
-/

import PhysProof.Foundations.ItFromBit.Compiler

set_option autoImplicit false

universe u

namespace PhysProof

/-! ## 1. The I/O-free fragment of Brainfuck -/

/-- An instruction containing no `.output` and no `.input`, at any loop depth. -/
inductive NoIO : BFInstruction → Prop
  | moveRight : NoIO .moveRight
  | moveLeft : NoIO .moveLeft
  | increment : NoIO .increment
  | decrement : NoIO .decrement
  | loop (body : List BFInstruction) : (∀ i ∈ body, NoIO i) → NoIO (.loop body)

/-- A program containing no `.output` and no `.input`, at any loop depth. -/
def NoIOL (p : List BFInstruction) : Prop := ∀ i ∈ p, NoIO i

@[simp] theorem noIOL_nil : NoIOL [] := by simp [NoIOL]

@[simp] theorem noIOL_cons (i : BFInstruction) (p : List BFInstruction) :
    NoIOL (i :: p) ↔ NoIO i ∧ NoIOL p := by
  simp [NoIOL]

@[simp] theorem noIOL_append (p q : List BFInstruction) :
    NoIOL (p ++ q) ↔ NoIOL p ∧ NoIOL q := by
  simp only [NoIOL, List.mem_append]
  constructor
  · intro h; exact ⟨fun i hi => h i (Or.inl hi), fun i hi => h i (Or.inr hi)⟩
  · rintro ⟨h₁, h₂⟩ i (hi | hi)
    · exact h₁ i hi
    · exact h₂ i hi

theorem noIOL_replicate (n : Nat) (i : BFInstruction) (h : NoIO i) :
    NoIOL (List.replicate n i) := by
  intro j hj
  rw [List.eq_of_mem_replicate hj]; exact h

@[simp] theorem noIO_loop_iff (body : List BFInstruction) :
    NoIO (.loop body) ↔ NoIOL body := by
  constructor
  · intro h; cases h with
    | loop _ hb => exact hb
  · intro h; exact NoIO.loop body h

/-- The output instruction is not in the fragment (control: `NoIO` is not
    the trivially true predicate). -/
theorem not_noIO_output : ¬ NoIO .output := by intro h; cases h

/-- The input instruction is not in the fragment. -/
theorem not_noIO_input : ¬ NoIO .input := by intro h; cases h

/-! ## 2. I/O-free programs never write output -/

/-- One interpreter step on an I/O-free program keeps the remaining program
    I/O-free and leaves the output buffer untouched. -/
theorem step_noIO (p : List BFInstruction) (s : BFState)
    (p' : List BFInstruction) (s' : BFState)
    (h : bfExecOne p s = some (p', s')) (hp : NoIOL p) :
    NoIOL p' ∧ s'.outputBuf = s.outputBuf := by
  match p, hp, h with
  | [], _, h => simp [bfExecOne] at h
  | .moveRight :: rest, hp, h =>
      simp only [bfExecOne, Option.some.injEq, Prod.mk.injEq] at h
      obtain ⟨rfl, rfl⟩ := h
      exact ⟨((noIOL_cons _ _).mp hp).2, rfl⟩
  | .moveLeft :: rest, hp, h =>
      simp only [bfExecOne, Option.some.injEq, Prod.mk.injEq] at h
      obtain ⟨rfl, rfl⟩ := h
      exact ⟨((noIOL_cons _ _).mp hp).2, rfl⟩
  | .increment :: rest, hp, h =>
      simp only [bfExecOne, Option.some.injEq, Prod.mk.injEq] at h
      obtain ⟨rfl, rfl⟩ := h
      exact ⟨((noIOL_cons _ _).mp hp).2, rfl⟩
  | .decrement :: rest, hp, h =>
      simp only [bfExecOne, Option.some.injEq, Prod.mk.injEq] at h
      obtain ⟨rfl, rfl⟩ := h
      exact ⟨((noIOL_cons _ _).mp hp).2, rfl⟩
  | .output :: rest, hp, _ =>
      exact absurd ((noIOL_cons _ _).mp hp).1 not_noIO_output
  | .input :: rest, hp, _ =>
      exact absurd ((noIOL_cons _ _).mp hp).1 not_noIO_input
  | .loop body :: rest, hp, h =>
      have hb : NoIOL body := (noIO_loop_iff body).mp ((noIOL_cons _ _).mp hp).1
      have hr : NoIOL rest := ((noIOL_cons _ _).mp hp).2
      simp only [bfExecOne] at h
      split at h
      · simp only [Option.some.injEq, Prod.mk.injEq] at h
        obtain ⟨rfl, rfl⟩ := h
        exact ⟨hr, rfl⟩
      · simp only [Option.some.injEq, Prod.mk.injEq] at h
        obtain ⟨rfl, rfl⟩ := h
        refine ⟨?_, rfl⟩
        simp only [noIOL_append, noIOL_cons, noIOL_nil, and_true]
        exact ⟨⟨hb, (noIO_loop_iff body).mpr hb⟩, hr⟩

/-- **A halting run of an I/O-free program never writes output.** -/
theorem run_noIO (k : Nat) : ∀ (p : List BFInstruction) (s s' : BFState),
    bfRun p s k = some s' → NoIOL p → s'.outputBuf = s.outputBuf := by
  induction k with
  | zero =>
      intro p s s' h _
      simp only [bfRun] at h
      split at h
      · simp only [Option.some.injEq] at h; rw [h]
      · exact absurd h (by simp)
  | succ k ih =>
      intro p s s' h hp
      simp only [bfRun] at h
      split at h
      · simp only [Option.some.injEq] at h; rw [h]
      · rename_i p₁ s₁ hstep
        obtain ⟨hp₁, hout⟩ := step_noIO p s p₁ s₁ hstep hp
        rw [ih p₁ s₁ s' h hp₁, hout]

/-- **An I/O-free program's run on any input is `none` or `some []`.** -/
theorem noIOL_output_free (p : List BFInstruction) (hp : NoIOL p)
    (inp : List UInt8) (k : Nat) :
    bfRunOnInput p inp k = none ∨ bfRunOnInput p inp k = some [] := by
  unfold bfRunOnInput
  cases h : bfRun p (BFState.initial inp) k with
  | none => exact Or.inl rfl
  | some s' =>
      right
      have := run_noIO k p _ s' h hp
      simp [this, BFState.initial]

/-! ## 3. Every compiler component is I/O-free -/

@[simp] theorem noIO_moveRight : NoIO .moveRight := .moveRight
@[simp] theorem noIO_moveLeft : NoIO .moveLeft := .moveLeft
@[simp] theorem noIO_increment : NoIO .increment := .increment
@[simp] theorem noIO_decrement : NoIO .decrement := .decrement

@[simp] theorem noIOL_bfRight (n : Nat) : NoIOL (bfRight n) :=
  noIOL_replicate _ _ .moveRight
@[simp] theorem noIOL_bfLeft (n : Nat) : NoIOL (bfLeft n) :=
  noIOL_replicate _ _ .moveLeft
@[simp] theorem noIOL_bfSet (n : Nat) : NoIOL (bfSet n) :=
  noIOL_replicate _ _ .increment
@[simp] theorem noIOL_bfDec (n : Nat) : NoIOL (bfDec n) :=
  noIOL_replicate _ _ .decrement
@[simp] theorem noIOL_bfClear : NoIOL bfClear := by simp [bfClear]
@[simp] theorem noIOL_bfMoveR (d : Nat) : NoIOL (bfMoveR d) := by
  unfold bfMoveR; split <;> simp
@[simp] theorem noIOL_bfMoveL (d : Nat) : NoIOL (bfMoveL d) := by
  unfold bfMoveL; split <;> simp
@[simp] theorem noIOL_bfSplitR (d1 d2 : Nat) : NoIOL (bfSplitR d1 d2) := by
  unfold bfSplitR; split <;> simp
@[simp] theorem noIOL_bfCopyR (dst tmp : Nat) : NoIOL (bfCopyR dst tmp) := by
  simp [bfCopyR]
@[simp] theorem noIOL_compileDispatchPrefix (idx : Nat) :
    NoIOL (compileDispatchPrefix idx) := by simp [compileDispatchPrefix]
@[simp] theorem noIOL_compileHalt : NoIOL compileHalt := by simp [compileHalt]
@[simp] theorem noIOL_compileInc (idx r : Nat) : NoIOL (compileInc idx r) := by
  simp [compileInc]
@[simp] theorem noIOL_compileDecBranch (idx r t : Nat) :
    NoIOL (compileDecBranch idx r t) := by simp [compileDecBranch]
@[simp] theorem noIOL_compileInstruction (idx : Nat) (instr : RMInstruction) :
    NoIOL (compileInstruction idx instr) := by
  cases instr <;> simp [compileInstruction]

/-- **Every compiled register machine is I/O-free.** -/
theorem noIOL_compile (rm : RegisterMachine) : NoIOL (compile rm) := by
  simp only [compile, noIOL_append, noIOL_cons, noIOL_nil, and_true, noIO_loop_iff,
    noIO_increment, true_and, noIOL_bfRight, noIOL_bfLeft, noIOL_bfClear, noIOL_bfMoveL]
  intro i hi
  obtain ⟨l, hl, hil⟩ := List.mem_flatten.mp hi
  obtain ⟨j, hj, he⟩ := List.mem_mapIdx.mp hl
  subst he
  exact noIOL_compileInstruction _ _ i hil

/-! ## 4. Headline certificates -/

/-- **The in-tree RM → BF compiler is output-free.**

    Every run of a compiled register machine, on every input and at every
    fuel, either does not halt within the fuel (`none`) or halts with EMPTY
    output (`some []`).

    Context: `compile` (`Compiler.lean`) lays registers out as tape cells and
    simulates the machine with moves, increments, decrements and loops only.
    What this does not prove: anything about programs that add their own
    `.input` / `.output` around `compile rm` (see `ioShim` below). -/
theorem compile_output_free (rm : RegisterMachine) (inp : List UInt8) (k : Nat) :
    bfRunOnInput (compile rm) inp k = none ∨ bfRunOnInput (compile rm) inp k = some [] :=
  noIOL_output_free (compile rm) (noIOL_compile rm) inp k

/-- **No compiled register machine ever prints a byte.**

    Direct corollary of `compile_output_free`: the result `some [b]` is
    excluded for every byte `b`, input and fuel. What this does not prove:
    it is silent about any program other than the bare `compile rm`. -/
theorem compile_never_emits_a_byte (rm : RegisterMachine) (inp : List UInt8) (k : Nat)
    (b : UInt8) : bfRunOnInput (compile rm) inp k ≠ some [b] := by
  rcases compile_output_free rm inp k with h | h <;> rw [h] <;> simp

/-- **No compiled machine is the program of a one-byte verdict statement.**

    For any nonempty domain `α` and any verdict `v : α → UInt8`, no register
    machine `rm` makes `compile rm` the single program in
    `∀ a, ∃ inp k, bfRunOnInput prog inp k = some [v a]`, even though that
    shape lets the input depend on `a`. The conclusion of
    `PhysProof.Metatheory.self_verification_chain` is this shape with
    `α = VEnv × VConstant × ℕ` (curried) and `v` the verdict byte of
    `typeCheck`, so the bare compiler cannot witness it.

    What this does not prove: it does not refute that conclusion (the echo
    program `bfEcho` witnesses it, and so does `ioShim haltRM` below); it
    rules out only the bare compiler image as the witness. -/
theorem no_compiled_machine_witnesses_byte_family {α : Type u} [Nonempty α]
    (v : α → UInt8) :
    ¬ ∃ rm : RegisterMachine, ∀ a : α, ∃ (inp : List UInt8) (k : Nat),
        bfRunOnInput (compile rm) inp k = some [v a] := by
  rintro ⟨rm, h⟩
  obtain ⟨a₀⟩ := ‹Nonempty α›
  obtain ⟨inp, k, hk⟩ := h a₀
  exact compile_never_emits_a_byte rm inp k _ hk

/-! ## 5. Two-sided control: two I/O instructions of glue reopen the echo -/

/-- I/O glue around a compiled machine: move to register 0's cell (cell 5),
    read one input byte into it, return to cell 0, run the compiled machine,
    then move to cell 5 and print it. The only I/O instructions are the one
    `.input` and the one `.output` of the glue. -/
def ioShim (rm : RegisterMachine) : List BFInstruction :=
  bfRight 5 ++ [.input] ++ bfLeft 5 ++ compile rm ++ bfRight 5 ++ [.output]

/-- The one-instruction machine that halts at once. -/
def haltRM : RegisterMachine := { instructions := [.halt], numRegisters := 1 }

/-- `inc R0; halt`, a machine that changes its register. -/
def incHaltRM : RegisterMachine :=
  { instructions := [.inc 0, .halt], numRegisters := 1 }

/-- The glue really contains I/O, so `ioShim` is outside the fragment
    (mutant-style control on `noIOL_compile`: the predicate is not closed
    under the glue). -/
theorem not_noIOL_ioShim (rm : RegisterMachine) : ¬ NoIOL (ioShim rm) := by
  intro h
  have h' : NoIO BFInstruction.input :=
    h .input (by simp [ioShim])
  exact not_noIO_input h'

-- The closed `rfl` computation needs more than the default recursion depth;
-- the option is scoped to this declaration and adds no axiom.
set_option maxRecDepth 100000 in
/-- **With the glue, the halting machine echoes every byte.** The run does not
    depend on the byte's value (the compiled loop tests cell 0, not cell 5),
    so one closed computation covers all 256 bytes. -/
theorem ioShim_halt_echoes (b : UInt8) :
    bfRunOnInput (ioShim haltRM) [b] 2000 = some [b] := by
  with_unfolding_all rfl

/-- **Scope certificate for `no_compiled_machine_witnesses_byte_family`.**
    The glued program witnesses the one-byte family shape for EVERY verdict
    function on every domain, because the input may carry the verdict. This is
    the echo degeneracy again (`bfEcho`), reached through the in-tree
    compiler. It is a statement about the bare-compiler theorem's scope, not
    progress on any target. -/
-- degenerate-by-design
theorem ioShim_witnesses_byte_family {α : Type u} (v : α → UInt8) :
    ∀ a : α, ∃ (inp : List UInt8) (k : Nat),
      bfRunOnInput (ioShim haltRM) inp k = some [v a] :=
  fun a => ⟨[v a], 2000, ioShim_halt_echoes (v a)⟩

-- Kernel `decide` here needs more than the default recursion depth; the
-- option is scoped to this declaration and adds no axiom.
set_option maxRecDepth 100000 in
/-- A non-identity compiled machine does real work through the glue:
    `inc R0; halt` maps input `41` to output `42`. -/
theorem ioShim_inc_example : bfRunOnInput (ioShim incHaltRM) [41] 5000 = some [42] := by
  decide +kernel

/-! ## 6. Inline checks -/

#check @compile_output_free
#check @compile_never_emits_a_byte
#check @no_compiled_machine_witnesses_byte_family
#check @ioShim_witnesses_byte_family

-- Instantiation on a concrete machine and input.
example : bfRunOnInput (compile incHaltRM) [7] 5000 = none ∨
    bfRunOnInput (compile incHaltRM) [7] 5000 = some [] :=
  compile_output_free incHaltRM [7] 5000

-- The concrete run halts with empty output (so the left disjunct is not the
-- only one that occurs). Recursion depth raised for this check only.
set_option maxRecDepth 100000 in
example : bfRunOnInput (compile incHaltRM) [7] 5000 = some [] := by
  decide +kernel

-- Non-vacuity of the family statement: the domain `Unit` with the constant
-- verdict `0` is a legitimate instance.
example : ¬ ∃ rm : RegisterMachine, ∀ _a : Unit, ∃ (inp : List UInt8) (k : Nat),
    bfRunOnInput (compile rm) inp k = some [0] :=
  no_compiled_machine_witnesses_byte_family (fun _ => 0)

-- Two-sidedness: the same shape with the glued program holds.
example : ∀ _a : Unit, ∃ (inp : List UInt8) (k : Nat),
    bfRunOnInput (ioShim haltRM) inp k = some [0] :=
  ioShim_witnesses_byte_family (fun _ => 0)

assert_pure_kernel run_noIO
assert_pure_kernel noIOL_compile
assert_pure_kernel compile_output_free
assert_pure_kernel compile_never_emits_a_byte
assert_pure_kernel no_compiled_machine_witnesses_byte_family
assert_pure_kernel ioShim_halt_echoes
assert_pure_kernel ioShim_witnesses_byte_family
assert_pure_kernel ioShim_inc_example

end PhysProof
