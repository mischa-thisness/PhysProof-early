/- @dashboard
id: bf_it_from_bit
label: It from Bit
phase: 0
difficulty: medium
blocks: bf_bridge
blockedBy: bf_gap_correctness
milestone: true
desc: The philosophical capstone: FiniteSpectrumHasGap <-> hasGap (proved), and the meta-theorem connecting physics to BF computation
relevance: Wheeler's thesis made literal: the "it" (spectral gap) emerges from "bits" (a BF computation).
diffRationale: Medium. The hasGap_iff proof is complete (no sorry). The it_from_bit meta-theorem's one open sorry closed when gapDetectorUnary_correct was proved; the file is sorry-free.
ref: Wheeler (1990), "Information, Physics, Quantum: The Search for Links"
url: https://philpapers.org/rec/WHEIFB
links:
  - It from bit | https://en.wikipedia.org/wiki/It_from_bit | wiki
  - John Archibald Wheeler | https://en.wikipedia.org/wiki/John_Archibald_Wheeler | wiki
  - Digital physics | https://en.wikipedia.org/wiki/Digital_physics | wiki
  - Spectral gap (physics) | https://en.wikipedia.org/wiki/Spectral_gap_(physics) | wiki
  - Clay: Yang-Mills Mass Gap | https://www.claymath.org/millennium/yang-mills-the-maths-gap/ | paper
  - Cubitt-Perez-Garcia-Wolf (2015) | https://arxiv.org/abs/1502.04573 | paper
  - Brainfuck | https://en.wikipedia.org/wiki/Brainfuck | wiki
  - Mathlib: Computability.Halting | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Computability/Halting.html | mathlib
  - Participatory universe | https://en.wikipedia.org/wiki/Participatory_realism | wiki
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# It from Bit: The Capstone Meta-theorem

> "Every *it* -- every particle, every field of force, even the spacetime
> continuum itself -- derives its function, its meaning, its very existence
> entirely -- even if in some contexts indirectly -- from the apparatus-elicited
> answers to yes-or-no questions, binary choices, *bits*."
> -- [John Archibald Wheeler](https://en.wikipedia.org/wiki/John_Archibald_Wheeler),
>    *Information, Physics, Quantum* (1990)

This file is the philosophical capstone of the
"[It from Bit](https://en.wikipedia.org/wiki/It_from_bit)" module.
It connects a propositional (Prop-valued) notion of
[spectral gap](https://en.wikipedia.org/wiki/Spectral_gap_(physics)) to the
boolean decision procedure `hasGap`, and states the meta-theorem connecting
physics to BF computation.

## The layered irony

We have built, bottom-up:
1. A **[Brainfuck](https://en.wikipedia.org/wiki/Brainfuck) interpreter** --
   the simplest Turing-complete language, operating on a tape of bytes.
2. A **gap detector** -- a concrete BF program that reads a spectrum
   encoded on the tape and outputs 1 or 0: gap or no gap.
3. A **correctness proof** (proved) -- `gapDetectorUnary_correct`, showing
   that the BF program faithfully computes the mathematical predicate
   `hasGap`.

Now we close the loop: we connect the mathematical predicate (`hasGap`)
to a propositional statement (`FiniteSpectrumHasGap`) and state the
meta-theorem `it_from_bit`:

> A finite spectrum has a spectral gap (a physical property, an "it")
> **if and only if** a Brainfuck program outputs `[1]` (a binary
> computation, a "bit").

The punchline: Wheeler's grand metaphysical thesis about the
informational substrate of reality is, in this finite toy model,
a *theorem*. Not metaphor. Not philosophy. A theorem in Lean 4.

## Main definitions

* `PhysProof.FiniteSpectrumHasGap` -- propositional version of spectral gap
* `PhysProof.hasGap_iff_finiteSpectrumHasGap` -- equivalence between Bool and Prop (proved, no sorry)
* `PhysProof.it_from_bit` -- the capstone meta-theorem connecting physics to BF

## Connection to Yang-Mills

This is the "bottom" of the PhysProof architecture. The
[Yang-Mills mass gap](https://www.claymath.org/millennium/yang-mills-the-maths-gap/)
is the "top." The bridge (`ItFromBitBridge.lean`) connects them: if
Yang-Mills has a mass gap, then for any finite approximation to its
spectrum, the BF gap detector outputs 1. Wheeler's
"[it from bit](https://en.wikipedia.org/wiki/It_from_bit)" becomes a
formal theorem about the [Millennium Prize Problem](https://en.wikipedia.org/wiki/Millennium_Prize_Problems).

The [undecidability result](https://arxiv.org/abs/1502.04573) adds a
twist: while finite spectra are decidable (this file), the general
spectral gap problem for infinite lattice Hamiltonians is not.
-/

import PhysProof.Foundations.ItFromBit.GapCorrectness
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/- REFERENCES
PAPER: Wheeler 1990
  url: https://philpapers.org/rec/WHEIPQ
  abstract: This report reviews what quantum physics and information theory have to tell us about the age-old question, How come existence? No escape is evident from four conclusions: (1) The world cannot be a giant machine, ruled by any preestablished continuum ph...
  "Information, Physics, Quantum: The Search for Links. Proc. 3rd Int. Symposium on Foundations of Quantum Mechanics, Tokyo 1989, pp. 354-368; reprinted in Zurek (ed.), Complexity, Entropy, and the Physics of Information, Addison-Wesley 1990. No DOI or arXiv identifier exists for this paper. The source of the 'It from Bit' thesis formalized in this capstone theorem."

OPEN: Jaffe & Witten 2000
  url: https://www.claymath.org/millennium/yang-mills-the-maths-gap/
  doi: 10.1142/9789814350198_0018
  "Quantum Yang-Mills Theory. The Yang-Mills mass gap is the 'it' at the top of the PhysProof architecture; this file provides the 'bit' at the bottom."

PAPER: Cubitt, Perez-Garcia & Wolf 2015
  url: https://arxiv.org/abs/1502.04573
  doi: 10.1038/nature16059
  abstract: The spectral gap—the energy difference between the ground state and first excited state of a system—is central to quantum many-body physics. Many challenging open problems, such as the Haldane conjecture, the question of the existence of gapped to...
  cited_by: 278
  "Undecidability of the Spectral Gap. The finite case (this file) is decidable; the general case is not. This tension is the deepest limit of It from Bit."

PAPER: [Boolos, Burgess, Jeffrey, Computability and Logic; Project-specific AST formalization](https://doi.org/10.1017/CBO9780511804076)
  url: https://doi.org/10.1017/CBO9780511804076
  doi: 10.1017/CBO9780511804076
-/

/- NARRATIVE
This file is the philosophical capstone of PhysProof's It-from-Bit module, turning John Archibald Wheeler's 1990 thesis that every physical fact ultimately reduces to an information-theoretic yes-or-no answer into a literal Lean theorem. It proves that whether a finite energy spectrum has a spectral gap (a physical property, the it) is logically equivalent to whether a concrete Brainfuck program, the simplest Turing-complete language operating on a tape of bytes, outputs the single byte one (a computation, the bit). The argument composes two results: hasGap_iff_finiteSpectrumHasGap, a fully proved equivalence between the boolean decision procedure hasGap and the propositional FiniteSpectrumHasGap (requiring a ground state at zero, an energy-free band of width at least two, and at least one excited state), and gapDetectorUnary_correct (from GapCorrectness.lean), which certifies that the gap-detector Brainfuck program faithfully computes hasGap on unary-encoded input. The spectral gap is the central observable in the Yang-Mills Millennium Prize Problem (Jaffe and Witten, 2000), placing this informational bottom of the architecture opposite the physical top; Cubitt, Perez-Garcia, and Wolf (2015) sharpen the contrast by proving the general infinite-lattice spectral gap problem undecidable while this finite case stays decidable. Formalization status: the capstone theorem it_from_bit is now fully proved, with zero sorrys and zero local axioms in this file, and its entire dependency chain, including the previously open Brainfuck-tracing correctness lemma, is likewise sorry-free. Trust base — the sentence "It-from-Bit is a complete, kernel-checked theorem" was written unverified, was FALSE for as long as it stood, and is TRUE as of session 787. That sequence is worth recording exactly, because the second half was not free. A collectAxioms census run in s787 gave it_from_bit a closure of 26: the standard three plus 23 generated _native.native_decide axioms inherited from the BF execution lemmas (bfGap_empty, bfGap_single, bfGap_on_bytes, and the nil branch of scanAndOutput_output). Those 23 were compiler trust, not kernel trust — native_decide discharges through the COMPILED evaluator, putting the Lean compiler, its C runtime and the CPU inside the trusted base. The first s787 edit therefore replaced the claim with an accurate confession, and justified the native_decide as unavoidable on the ground that the kernel cannot run a Brainfuck interpreter over thousands of fuel steps. That justification was itself false, and it was the fourth false trust-claim the session found. The error was reading FUEL as a step count: fuel is an upper bound, and the gap detector halts long before exhausting it. Plain kernel `decide` closes every one of the four (raising maxRecDepth, which is a trust-FREE option — unlike native_decide it adds no axiom) in about a second each, and this module now rebuilds in seven seconds where its own header still warns of 25-minute native_decide rebuilds. it_from_bit's closure is now exactly [propext, Classical.choice, Quot.sound], locked by the assert_pure_kernel guard at the foot of this file. The same conversion made the AWARENESS rich-grade capstone physproof_isAwareRich pure (33 axioms to 3), so all 19 of the project's headline anchors are now free of compiler trust. Moral, recorded because it generalizes: every one of the four false claims was a stated REASON that had never been executed. See docs/AXIOM-LEDGER.md and heartbeat 513.
-/

/- PLAIN
Wheeler's slogan "it from bit" says every physical fact bottoms out in a yes-or-no answer. This file makes that literal for one case: asking whether a tiny energy system has a **gap** (a physical "it") is shown to be the *exact same question* as asking whether a short program prints the digit 1 (a computational "bit"). Think of a vending machine with a coin slot and a single lightbulb: feed in the system's energy levels as coins, and the bulb lights up if and only if the system has a gap. The proof builds that machine for real — as a program in Brainfuck, about the simplest programming language there is — and certifies the bulb never lies. So a statement about the physical world and a statement about a running computation are proven to be two faces of one coin.
confidence: 72
breaks: the equivalence is airtight only for this finite, decidable case; the general infinite-lattice version is provably undecidable (Cubitt–Perez-Garcia–Wolf 2015) — there the vending-machine bulb cannot exist, so the analogy must not be read as "every physical question is computable."
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">
  <rect x="8" y="14" width="26" height="52" rx="3" stroke="var(--text2)"/>
  <circle cx="21" cy="26" r="5" stroke="var(--green)"/>
  <line x1="14" y1="40" x2="28" y2="40" stroke="var(--text2)"/>
  <line x1="14" y1="48" x2="28" y2="48" stroke="var(--text2)"/>
  <line x1="14" y1="56" x2="28" y2="56" stroke="var(--text2)"/>
  <path d="M38 40 h10" stroke="var(--text2)"/>
  <path d="M45 36 l4 4 l-4 4" stroke="var(--text2)"/>
  <circle cx="62" cy="40" r="10" stroke="var(--green)"/>
  <path d="M62 33 v9 M62 46 v1" stroke="var(--green)" stroke-width="2.2"/>
</svg>
-/

set_option autoImplicit false

namespace PhysProof

/-! ## 1. Propositional Spectral Gap -/

/-- A finite spectrum has a spectral gap of width Δ (propositional version).

This captures the physical notion: the ground state (0) is present,
there is a gap of width at least Δ ≥ 2 above the ground state (no energy
levels in the interval {1, ..., Δ-1}), and at least one excited state
exists at energy ≥ Δ.

The requirement Δ ≥ 2 (rather than Δ > 0 or Δ > 1) ensures the gap is
nontrivial: there must be at least one missing energy level between the
ground state and the first excited state. This aligns precisely with
`hasGap`, which checks that the minimum positive energy level is > 1. -/
def FiniteSpectrumHasGap (spec : FiniteSpectrum) (Δ : Nat) : Prop :=
    0 ∈ spec ∧ Δ ≥ 2 ∧ (∀ e ∈ spec, e = 0 ∨ Δ ≤ e) ∧ (∃ e ∈ spec, Δ ≤ e)

/-! ## 2. Auxiliary lemmas for `List.foldl Nat.min` -/

/-- `foldl Nat.min x xs ≤ x` — the fold-minimum is at most the initial value. -/
private theorem foldl_min_le_init (x : Nat) (xs : List Nat) :
    xs.foldl Nat.min x ≤ x := by
  induction xs generalizing x with
  | nil => exact Nat.le_refl _
  | cons y ys ih => exact Nat.le_trans (ih _) (Nat.min_le_left x y)

/-- `foldl Nat.min x xs ≤ y` for any `y ∈ xs`. -/
private theorem foldl_min_le_of_mem (x : Nat) {y : Nat} {xs : List Nat}
    (hy : y ∈ xs) : xs.foldl Nat.min x ≤ y := by
  induction xs generalizing x with
  | nil => simp at hy
  | cons z zs ih =>
    simp only [List.foldl]
    rcases List.mem_cons.mp hy with rfl | hmem
    · exact Nat.le_trans (foldl_min_le_init _ _) (Nat.min_le_right x y)
    · exact ih (x := Nat.min x z) hmem

/-- The result of `foldl Nat.min x xs` is either `x` or some element of `xs`. -/
private theorem foldl_min_mem_or_eq (x : Nat) (xs : List Nat) :
    xs.foldl Nat.min x = x ∨ xs.foldl Nat.min x ∈ xs := by
  induction xs generalizing x with
  | nil => exact Or.inl rfl
  | cons y ys ih =>
    simp only [List.foldl]
    rcases ih (Nat.min x y) with heq | hmem
    · rw [heq]; simp only [Nat.min_def]; split
      · exact Or.inl rfl
      · exact Or.inr (List.Mem.head _)
    · exact Or.inr (List.Mem.tail _ hmem)

/-- If `lb ≤ x` and `∀ y ∈ xs, lb ≤ y`, then `lb ≤ foldl Nat.min x xs`. -/
private theorem le_foldl_min (x : Nat) (xs : List Nat) (lb : Nat)
    (hx : lb ≤ x) (hxs : ∀ y ∈ xs, lb ≤ y) :
    lb ≤ xs.foldl Nat.min x := by
  rcases foldl_min_mem_or_eq x xs with heq | hmem
  · rw [heq]; exact hx
  · exact hxs _ hmem

/-! ## 3. Extraction lemma -/

/-- Extract the three conditions from `hasGap spec = true`:
ground state present, positive elements form a nonempty list `p :: ps`,
and their fold-minimum is > 1. -/
private theorem hasGap_extract (spec : FiniteSpectrum) (hgap : hasGap spec = true) :
    ∃ p ps,
      0 ∈ spec ∧
      spec.filter (· > 0) = p :: ps ∧
      ps.foldl Nat.min p > 1 := by
  unfold hasGap at hgap; dsimp only at hgap
  split at hgap
  · rename_i m heq1 heq2 heq3
    simp only [decide_eq_true_eq] at hgap
    have h0 : 0 ∈ spec := by simp at heq1; exact heq1
    change listMinNat (spec.filter fun x => decide (x > 0)) = some m at heq3
    match hf : spec.filter (· > 0) with
    | p :: ps =>
      rw [hf] at heq3; simp [listMinNat] at heq3; subst heq3
      exact ⟨p, ps, h0, hf, hgap⟩
    | [] =>
      rw [hf] at heq3; simp [listMinNat] at heq3
  · simp at hgap

/-! ## 4. The Equivalence Theorem -/

/-- The boolean `hasGap` agrees with the propositional `FiniteSpectrumHasGap`.

This is the key bridge between the decidable computation and the
mathematical statement. The proof proceeds by:
- **Forward direction**: If `hasGap spec = true`, extract the minimum
  positive element `m > 1`. Use `Δ = 2` (since every positive element
  is at least 2, the minimum positive > 1 implies all positives ≥ 2).
- **Reverse direction**: If `FiniteSpectrumHasGap spec Δ` holds with
  `Δ ≥ 2`, every positive element of `spec` is ≥ Δ ≥ 2 > 1`, so the
  fold-minimum of positives is > 1, and `hasGap` returns true. -/
theorem hasGap_iff_finiteSpectrumHasGap (spec : FiniteSpectrum) :
    hasGap spec = true ↔ ∃ Δ : Nat, FiniteSpectrumHasGap spec Δ := by
  constructor
  · -- Forward: hasGap spec = true → ∃ Δ, FiniteSpectrumHasGap spec Δ
    intro hgap
    obtain ⟨p, ps, h0, hf, hmin⟩ := hasGap_extract spec hgap
    -- Use Δ = 2: every positive element ≥ 2 because min(positives) > 1
    refine ⟨2, h0, Nat.le_refl 2, ?_, ?_⟩
    · -- ∀ e ∈ spec, e = 0 ∨ 2 ≤ e
      intro e he
      by_cases he0 : e = 0
      · exact Or.inl he0
      · right
        have epos : e > 0 := Nat.pos_of_ne_zero he0
        have emem : e ∈ spec.filter (· > 0) :=
          List.mem_filter.mpr ⟨he, by simp; omega⟩
        rw [hf] at emem
        rcases List.mem_cons.mp emem with rfl | hmem
        · -- e = p: foldl ≤ e and foldl > 1
          have := foldl_min_le_init e ps; omega
        · -- e ∈ ps: foldl ≤ e and foldl > 1
          have := foldl_min_le_of_mem p hmem; omega
    · -- ∃ e ∈ spec, 2 ≤ e
      have hp_mem : p ∈ spec :=
        (List.mem_filter.mp (by rw [hf]; exact List.Mem.head _)).1
      exact ⟨p, hp_mem, by have := foldl_min_le_init p ps; omega⟩
  · -- Reverse: ∃ Δ, FiniteSpectrumHasGap spec Δ → hasGap spec = true
    rintro ⟨Δ, h0, hge2, hall, ⟨e, hemem, hle⟩⟩
    unfold hasGap; dsimp only
    have hc0 : spec.contains 0 = true := by simp; exact h0
    have emem_filt : e ∈ spec.filter (· > 0) :=
      List.mem_filter.mpr ⟨hemem, by simp; omega⟩
    match hf : spec.filter (· > 0) with
    | [] => simp [hf] at emem_filt
    | q :: qs =>
      rw [hc0]
      simp only [List.isEmpty, Bool.not_false, listMinNat, hf, decide_eq_true_eq]
      -- All elements of q :: qs are ≥ 2 (and thus > 1)
      have hall_filt : ∀ x ∈ q :: qs, x ≥ 2 := by
        intro x hx
        rw [← hf] at hx
        have ⟨hxspec, hxpos⟩ := List.mem_filter.mp hx
        simp at hxpos
        rcases hall x hxspec with rfl | hge
        · omega
        · omega
      have hq_ge2 : q ≥ 2 := hall_filt q (List.Mem.head _)
      have hqs_ge2 : ∀ y ∈ qs, y ≥ 2 := fun y hy => hall_filt y (List.Mem.tail _ hy)
      have := le_foldl_min q qs 2 hq_ge2 hqs_ge2
      omega

-- Equivalence theorem type-check
#check @hasGap_iff_finiteSpectrumHasGap
#check @FiniteSpectrumHasGap
#check @hasGap

/-! ## 5. The Meta-Theorem: It from Bit -/

/-- **It from Bit: The Meta-Theorem**

> *"It from bit. Otherwise put, every 'it' — every particle, every field
> of force, even the spacetime continuum itself — derives its function,
> its meaning, its very existence entirely — even if in some contexts
> indirectly — from the apparatus-elicited answers to yes-or-no questions,
> binary choices, bits."*
> — John Archibald Wheeler (1990)

This theorem captures Wheeler's thesis in miniature. A finite spectrum —
a toy model of a physical system's energy levels — has a spectral gap
(a physical property, an "it") if and only if a Brainfuck program, the
simplest Turing-complete language operating on a tape of bytes, outputs
the bit pattern `[1]`.

The correspondence is:
- **Encode** the spectrum as a unary byte sequence on the BF tape
- **Run** the gap detector BF program
- **Read** the output: `[1]` means gap, anything else means no gap

The proof composes two results:
1. `hasGap_iff_finiteSpectrumHasGap`: the propositional gap ↔ the boolean `hasGap`
2. `gapDetectorUnary_correct`: the boolean `hasGap` ↔ the BF program output

Together: physics (spectral gap) ↔ computation (BF output).

The philosophical bite: in this finite model, the "it" (spectral gap)
literally *is* a "bit" (the BF output byte). Wheeler's metaphor becomes
a formal theorem. The deepest irony is that the proof itself — this very
Lean file — is just more bit manipulation on a physical computer, which
is just more physics, which is just more bits, which is just more... -/
theorem it_from_bit (spec : FiniteSpectrum) (fuel : Nat)
    (hfuel : (encodeUnary spec).length * 25 + 1200 ≤ fuel) :
    (∃ Δ : Nat, FiniteSpectrumHasGap spec Δ) ↔
    bfRunOnInput gapDetectorUnaryAST (encodeUnary spec) fuel =
      some [1] := by
  -- Step 1: Use the equivalence between propositional and boolean gap
  rw [← hasGap_iff_finiteSpectrumHasGap]
  -- Step 2: Use the BF correctness theorem to rewrite the RHS
  rw [gapDetectorUnary_correct spec fuel hfuel]
  -- Step 3: Case-split on hasGap spec to resolve the if-then-else
  cases h : hasGap spec with
  | false =>
    -- hasGap spec = false: LHS is false, RHS is some [0] = some [1] which is false
    simp
  | true =>
    -- hasGap spec = true: LHS is true, RHS is some [1] = some [1] which is true
    simp

-- Axiom audit: it_from_bit is sorry-free (gapDetectorUnary_correct is fully
-- proved; the assert_no_sorry guard below enforces this). Its closure is
-- exactly Lean's three standard axioms (verified s903/s904: no native_decide
-- axiom sits in this cone — the unary chain is kernel `decide`). Note for
-- readers of older comments: on this toolchain a native_decide site surfaces
-- as a per-use `<decl>._native.native_decide.ax_N_M` axiom, not as
-- `Lean.ofReduceBool`, which appears in no closure in this repository.
-- No physics axioms and no sorryAx should appear.
#print axioms it_from_bit

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry it_from_bit
end PhysProof
-- ============================================================

-- ============================================================
-- s787: pure-kernel lock. These carried generated native_decide axioms until
-- the BF execution lemmas were retired to kernel `decide`. The guard makes
-- "kernel-checked" a build invariant instead of a docstring claim — which is
-- exactly how it managed to be false here for so long.
namespace PhysProof
assert_pure_kernel it_from_bit
assert_pure_kernel hasGap_iff_finiteSpectrumHasGap
end PhysProof
-- ============================================================
