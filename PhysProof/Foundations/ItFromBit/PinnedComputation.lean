/- @dashboard
id: bf_pinned_computation
label: Pinned BF Computation
phase: 0
difficulty: easy
blocks:
blockedBy: bf_gap_correctness
desc: The pinned-input shape of "a Brainfuck program computes a verdict" \
  (one program, input fixed by an encoder, output the verdict byte), with \
  two-sided controls on one in-tree domain and encoder
relevance: A statement of the form "for every input there is SOME byte \
  list on which a program prints the verdict" is satisfied by the echo \
  program and says nothing. Fixing the input through an encoder that does \
  not mention the verdict gives a shape that some verdicts satisfy (the \
  gap detector, a genuine in-tree theorem) and others provably do not.
diffRationale: Easy. Determinism of the fuel-bounded interpreter, a \
  countability mirror for the nested BF syntax, and Cantor's diagonal; no \
  sorry, standard axioms only.
ref: Cantor (1891) diagonal argument; Mueller (1993), Brainfuck specification
url: https://en.wikipedia.org/wiki/Cantor%27s_diagonal_argument
---
# Pinned BF computation, with two-sided controls

`PinnedOn enc v` says: ONE Brainfuck program, run on the input `enc a`,
halts with output exactly `[v a]`, for every `a`. The input is fixed by the
encoder, so it cannot carry the answer unless the encoder does.

## Contents

* a mutual mirror `BFMirror.BFTree` / `BFMirror.BFNode` of the nested
  inductive `BFInstruction`, `ofTree_toTree`, and
  `Countable (List BFInstruction)` (Mathlib's `Countable` deriving handler
  rejects the nested inductive directly);
* `bfRunOnInput_det`: two halting runs of one program on one input give the
  same output, whatever the fuel;
* `pinned_family_not_all`, `pinnedOn_not_universal`: on any domain into which
  `ℕ` injects, for every encoder, some verdict is NOT pinned;
* positive control `gapDetector_pinned`: Link 3 of the self-verification
  chain, `gapDetectorUnary_correct`, is an instance of `PinnedOn` with a
  non-constant verdict (`gap_verdict_nonconstant`), on an infinite domain,
  under the named encoder `encodeUnary`;
* negative control on the same domain and encoder: `gap_domain_has_unpinned`;
* encoder gate `pinned_with_smuggling_encoder`: an injective encoder that
  depends on the verdict reopens the echo route.

## What this does not prove

* `pinned_family_not_all` is pure cardinality: countably many programs, a
  deterministic run, and Cantor's diagonal. It holds for ANY countable class
  of programs, and the unpinned verdict it produces is non-constructive (in
  general an uncomputable function). It says nothing about what BF can
  compute.
* Nothing here proves that any typechecker verdict is pinned, and nothing
  here restates or advances `PhysProof.Metatheory.self_verification_chain`.
  The shape is offered as a checker-free leaf; whether it becomes the
  specification of a corrected chain statement is the owner's decision.
* The missing theorem for any such use is BF Turing-completeness with input
  and output: a pinned simulation for an unbounded family beyond the gap
  detector. It is not in tree, and the in-tree RM → BF compiler emits no
  I/O (`compile_never_emits_a_byte`, `CompilerIOFree.lean`).
-/

/- PLAIN
Picture a vending machine that must print the right ticket for each customer. If each customer may hand the machine any slip of paper they like, a machine that just copies the slip onto the ticket always "gets it right", which proves nothing. This file insists instead that every customer's slip is written by a fixed clerk who never looks at the answer. Under that rule some ticket-printing jobs can be done (the gap detector already does one), and a counting argument shows that some jobs can never be done by any single machine, because there are only countably many machines.
confidence: 78
breaks: The counting argument says some job is impossible but cannot name a sensible one; the job it produces is generally not something anyone could write down as a recipe.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="8" y="30" width="16" height="20" rx="2" stroke="var(--text2)"/>
  <line x1="24" y1="40" x2="34" y2="40" stroke="var(--text2)"/>
  <rect x="34" y="26" width="22" height="28" rx="3" stroke="var(--text2)"/>
  <line x1="56" y1="40" x2="66" y2="40" stroke="var(--green)" stroke-width="2.2"/>
  <rect x="66" y="34" width="8" height="12" stroke="var(--green)"/>
  <path d="M16 30 C 16 14, 64 14, 70 34" stroke="var(--red)" stroke-dasharray="3 3"/>
  <line x1="36" y1="12" x2="46" y2="22" stroke="var(--red)"/>
  <line x1="46" y1="12" x2="36" y2="22" stroke="var(--red)"/>
</svg>
-/

import PhysProof.Foundations.ItFromBit.GapCorrectness
import Mathlib.Tactic.DeriveCountable

set_option autoImplicit false

universe u v

namespace PhysProof

/-! ## 1. `List BFInstruction` is countable

`BFInstruction` is a nested inductive (`loop : List BFInstruction → _`), which
Mathlib's `Countable` deriving handler does not accept. A non-nested mutual
mirror carries the derived instance, and a left inverse transports it. -/

namespace BFMirror

mutual
/-- Mirror of `List BFInstruction`. -/
inductive BFTree where
  | nil : BFTree
  | cons : BFNode → BFTree → BFTree
/-- Mirror of `BFInstruction`; primitive instructions are numbered `0`-`5`. -/
inductive BFNode where
  | prim : Nat → BFNode
  | loop : BFTree → BFNode
end

deriving instance Countable for BFTree

mutual
/-- Encode one instruction into the mirror. -/
def toNode : BFInstruction → BFNode
  | .moveRight => .prim 0
  | .moveLeft => .prim 1
  | .increment => .prim 2
  | .decrement => .prim 3
  | .output => .prim 4
  | .input => .prim 5
  | .loop body => .loop (toTree body)
/-- Encode a program into the mirror. -/
def toTree : List BFInstruction → BFTree
  | [] => .nil
  | i :: is => .cons (toNode i) (toTree is)
end

mutual
/-- Decode one mirror node (numbers above `5` decode to `.input`). -/
def ofNode : BFNode → BFInstruction
  | .prim 0 => .moveRight
  | .prim 1 => .moveLeft
  | .prim 2 => .increment
  | .prim 3 => .decrement
  | .prim 4 => .output
  | .prim _ => .input
  | .loop t => .loop (ofTree t)
/-- Decode a mirror tree. -/
def ofTree : BFTree → List BFInstruction
  | .nil => []
  | .cons n t => ofNode n :: ofTree t
end

mutual
theorem ofNode_toNode : (i : BFInstruction) → ofNode (toNode i) = i
  | .moveRight => rfl
  | .moveLeft => rfl
  | .increment => rfl
  | .decrement => rfl
  | .output => rfl
  | .input => rfl
  | .loop body => by
      change BFInstruction.loop (ofTree (toTree body)) = .loop body
      rw [ofTree_toTree body]
/-- `ofTree` is a left inverse of `toTree`, so `toTree` is injective. -/
theorem ofTree_toTree : (l : List BFInstruction) → ofTree (toTree l) = l
  | [] => rfl
  | i :: is => by
      change ofNode (toNode i) :: ofTree (toTree is) = i :: is
      rw [ofNode_toNode i, ofTree_toTree is]
end

end BFMirror

/-- Brainfuck programs form a countable set. -/
instance : Countable (List BFInstruction) :=
  Function.Injective.countable (f := BFMirror.toTree)
    (Function.LeftInverse.injective BFMirror.ofTree_toTree)

/-! ## 2. Determinism of the fuel-bounded interpreter -/

/-- **Two halting runs agree.** If one program halts on one input with output
    `o₁` at fuel `k₁` and with `o₂` at fuel `k₂`, then `o₁ = o₂`. Derived from
    fuel monotonicity (`bfRunOnInput_fuel_ge`). -/
theorem bfRunOnInput_det (prog : List BFInstruction) (inp : List UInt8) (k₁ k₂ : Nat)
    (o₁ o₂ : List UInt8) (h₁ : bfRunOnInput prog inp k₁ = some o₁)
    (h₂ : bfRunOnInput prog inp k₂ = some o₂) : o₁ = o₂ := by
  have a := bfRunOnInput_fuel_ge prog inp k₁ (max k₁ k₂) o₁ (le_max_left _ _) h₁
  have b := bfRunOnInput_fuel_ge prog inp k₂ (max k₁ k₂) o₂ (le_max_right _ _) h₂
  rw [a] at b
  exact Option.some.inj b

/-! ## 3. The pinned shape -/

/-- **Pinned BF computation.** One program `prog` computes the verdict `v`
    on inputs fixed by the encoder `enc`: for every `a`, the run on `enc a`
    halts (at some fuel) with output exactly `[v a]`.

    The contrast is the unpinned shape `∃ prog, ∀ a, ∃ inp k, … = some [v a]`,
    which the echo program `,.` satisfies for every `v`. Here the input is not
    chosen per `a`; only the fuel is. -/
def PinnedOn {α : Type u} (enc : α → List UInt8) (v : α → UInt8) : Prop :=
  ∃ prog : List BFInstruction, ∀ a : α, ∃ k : Nat, bfRunOnInput prog (enc a) k = some [v a]

/-- **Not every verdict is pinned (cardinality).** Let `ℕ` inject into the
    domain `α`, and let `out : β → UInt8` take two different values. Then for
    every encoder there is a verdict `v : α → β` such that `out ∘ v` is not
    pinned.

    Proof: Cantor's diagonal. Distinct subsets `S ⊆ ℕ` give verdicts that
    differ somewhere on the image of `ℕ`; by determinism their programs must
    differ, which would inject `Set ℕ` into the countable `List BFInstruction`.

    What this does not prove: it is a counting fact, valid for any countable
    class of programs, and the verdict it produces is non-constructive. It
    says nothing about which verdicts BF can compute. -/
theorem pinned_family_not_all {α : Type u} {β : Type v} (enc : α → List UInt8)
    (out : β → UInt8) (b₀ b₁ : β) (hb : out b₀ ≠ out b₁) (ι : ℕ → α)
    (hι : Function.Injective ι) :
    ∃ w : α → β, ¬ PinnedOn enc (fun a => out (w a)) := by
  classical
  by_contra hall
  push Not at hall
  let vS : Set ℕ → α → β := fun S a => if ∃ n ∈ S, ι n = a then b₁ else b₀
  let P : Set ℕ → List BFInstruction := fun S => Classical.choose (hall (vS S))
  have hP : ∀ S a, ∃ k, bfRunOnInput (P S) (enc a) k = some [out (vS S a)] :=
    fun S => Classical.choose_spec (hall (vS S))
  obtain ⟨g, hg⟩ := Countable.exists_injective_nat (List BFInstruction)
  apply Function.cantor_injective (fun S : Set ℕ => g (P S))
  intro S T hST
  have hPST : P S = P T := hg hST
  ext n
  obtain ⟨k₁, h₁⟩ := hP S (ι n)
  obtain ⟨k₂, h₂⟩ := hP T (ι n)
  rw [hPST] at h₁
  have hv : out (vS S (ι n)) = out (vS T (ι n)) := by
    have := bfRunOnInput_det _ _ _ _ _ _ h₁ h₂
    simpa using this
  have memS : (∃ m ∈ S, ι m = ι n) ↔ n ∈ S :=
    ⟨fun ⟨m, hm, he⟩ => hι he ▸ hm, fun h => ⟨n, h, rfl⟩⟩
  have memT : (∃ m ∈ T, ι m = ι n) ↔ n ∈ T :=
    ⟨fun ⟨m, hm, he⟩ => hι he ▸ hm, fun h => ⟨n, h, rfl⟩⟩
  simp only [vS] at hv
  constructor
  · intro hn
    by_contra hnT
    have h1 : (∃ m ∈ S, ι m = ι n) := memS.mpr hn
    have h2 : ¬ (∃ m ∈ T, ι m = ι n) := fun h => hnT (memT.mp h)
    simp only [h1, h2, ite_true, ite_false] at hv
    exact hb hv.symm
  · intro hn
    by_contra hnS
    have h1 : (∃ m ∈ T, ι m = ι n) := memT.mpr hn
    have h2 : ¬ (∃ m ∈ S, ι m = ι n) := fun h => hnS (memS.mp h)
    simp only [h1, h2, ite_true, ite_false] at hv
    exact hb hv

/-- **Byte-valued form.** On any domain into which `ℕ` injects, for every
    encoder, some byte-valued verdict is not pinned. Same boundary as
    `pinned_family_not_all`: counting only, non-constructive witness. -/
theorem pinnedOn_not_universal {α : Type u} (enc : α → List UInt8)
    (ι : ℕ → α) (hι : Function.Injective ι) :
    ∃ w : α → UInt8, ¬ PinnedOn enc w :=
  pinned_family_not_all enc id (0 : UInt8) 1 (by decide) ι hι

/-! ## 4. Two-sided controls on one in-tree domain and encoder -/

/-- **Positive control: the gap detector is a pinned computation.**
    `gapDetectorUnary_correct` (`GapCorrectness.lean`) says the fixed program
    `gapDetectorUnaryAST`, on the unary encoding of a finite spectrum, halts
    with `[1]` if the spectrum has a gap and `[0]` otherwise. That is exactly
    `PinnedOn encodeUnary` of the gap verdict, on the infinite domain
    `FiniteSpectrum = List ℕ`, with an encoder that does not mention the
    verdict. This repackages the in-tree theorem; it is not new content. -/
theorem gapDetector_pinned :
    PinnedOn encodeUnary (fun spec => if hasGap spec then (1 : UInt8) else 0) :=
  ⟨gapDetectorUnaryAST, fun spec =>
    ⟨(encodeUnary spec).length * 25 + 1200, gapDetectorUnary_correct spec _ le_rfl⟩⟩

/-- The gap verdict is not constant, so `gapDetector_pinned` is not the
    constant-output route. -/
theorem gap_verdict_nonconstant :
    (if hasGap [0, 2] then (1 : UInt8) else 0) ≠ (if hasGap [] then (1 : UInt8) else 0) := by
  decide

/-- **Negative control on the same domain and encoder.** Some byte-valued
    verdict on `FiniteSpectrum` is NOT pinned under `encodeUnary`. Together
    with `gapDetector_pinned`, the pinned shape is two-sided on this domain:
    it is neither equivalent to `True` nor unsatisfiable by non-constant
    verdicts. The unpinned verdict is non-constructive. -/
theorem gap_domain_has_unpinned :
    ∃ w : FiniteSpectrum → UInt8, ¬ PinnedOn encodeUnary w :=
  pinnedOn_not_universal encodeUnary (fun n => [n]) (fun _ _ h => (List.cons.inj h).1)

/-! ## 5. Encoder gate: the encoder must not depend on the verdict -/

/-- An encoder that puts the verdict byte in front of an injective code is
    still injective. -/
theorem smuggle_injective {α : Type u} (c : α → List UInt8) (hc : Function.Injective c)
    (w : α → UInt8) : Function.Injective (fun a => w a :: c a) :=
  fun _ _ h => hc (List.cons.inj h).2

/-- The echo program `,.` prints the first input byte, whatever follows. -/
theorem bfEcho_prints_head (b : UInt8) (rest : List UInt8) :
    bfRunOnInput [BFInstruction.input, BFInstruction.output] (b :: rest) 10 = some [b] :=
  rfl

/-- **Gate: an injective but verdict-dependent encoder reopens the echo.**
    For EVERY verdict `w`, the encoder `a ↦ w a :: c a` (injective whenever
    `c` is, `smuggle_injective`) makes `w` pinned, by the echo program. So the
    encoder in any pinned statement must be a named definition fixed
    independently of the verdict. This is a certificate about encoders, not
    progress on any target. -/
-- degenerate-by-design
theorem pinned_with_smuggling_encoder {α : Type u} (c : α → List UInt8) (w : α → UInt8) :
    PinnedOn (fun a => w a :: c a) w :=
  ⟨[BFInstruction.input, BFInstruction.output], fun a => ⟨10, bfEcho_prints_head (w a) (c a)⟩⟩

/-! ## 6. Inline checks -/

#check @PinnedOn
#check @pinned_family_not_all
#check @gapDetector_pinned
#check @gap_domain_has_unpinned
#check @pinned_with_smuggling_encoder

-- The positive control's underlying theorem at its fuel bound, on a concrete
-- gapped spectrum `[0, 2]`: output `[1]`.
example : bfRunOnInput gapDetectorUnaryAST (encodeUnary [0, 2])
    ((encodeUnary [0, 2]).length * 25 + 1200) = some [1] := by
  have h := gapDetectorUnary_correct [0, 2] _ le_rfl
  rw [h]
  decide

-- The positive control evaluated on a concrete gapped spectrum: the pinned
-- program prints `1`.
example : ∃ k, bfRunOnInput gapDetectorUnaryAST (encodeUnary [0, 2]) k = some [1] :=
  ⟨_, (gapDetectorUnary_correct [0, 2] _ le_rfl).trans (by decide)⟩

-- `pinnedOn_not_universal` instantiated at `ℕ` with the one-byte encoder.
example : ∃ w : ℕ → UInt8, ¬ PinnedOn (fun n => [UInt8.ofNat n]) w :=
  pinnedOn_not_universal _ id Function.injective_id

-- Mutant control on the encoder: with a constant encoder the gap verdict is
-- NOT pinned (determinism forces a constant output, and the gap verdict is
-- non-constant). So `PinnedOn` genuinely depends on the encoder, and the
-- positive control above is not an artefact of the shape.
example : ¬ PinnedOn (fun _ : FiniteSpectrum => ([] : List UInt8))
    (fun spec => if hasGap spec then (1 : UInt8) else 0) := by
  rintro ⟨prog, h⟩
  obtain ⟨k₁, h₁⟩ := h [0, 2]
  obtain ⟨k₂, h₂⟩ := h []
  have := bfRunOnInput_det _ _ _ _ _ _ h₁ h₂
  exact gap_verdict_nonconstant (List.cons.inj this).1

-- The smuggling gate instantiated: any verdict on `ℕ` is pinned under the
-- verdict-carrying encoder.
example (w : ℕ → UInt8) : PinnedOn (fun n => w n :: [UInt8.ofNat n]) w :=
  pinned_with_smuggling_encoder _ w

assert_pure_kernel BFMirror.ofTree_toTree
assert_pure_kernel bfRunOnInput_det
assert_pure_kernel pinned_family_not_all
assert_pure_kernel pinnedOn_not_universal
assert_pure_kernel gapDetector_pinned
assert_pure_kernel gap_verdict_nonconstant
assert_pure_kernel gap_domain_has_unpinned
assert_pure_kernel smuggle_injective
assert_pure_kernel pinned_with_smuggling_encoder

end PhysProof
