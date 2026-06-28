/- @dashboard
id: wheeler_inforeduction
label: Wheeler — Reduction to Information / Logic / Math (8–9, 24–25, 34)
phase: 10
difficulty: easy
blocks: wheeler_catalogue
blockedBy: wheeler_basic
desc: Wheeler metaphors 8–9, 24–25, 34 — "it from bit", physics as Boolean logic, information ⇔ computation. Genuine kernels — nand_functional_completeness (NAND alone generates NOT/AND/OR, by decide) and infoComputationEquiv (n bits ≃ one of 2^n computational selections, an explicit bijection). The honest finite shadow of "reduce everything to logic / to information".
relevance: Metaphor 25 says the universe may reduce to Boolean logic; the formalizable kernel is functional completeness — one connective (NAND) suffices to express every Boolean function. Metaphor 34 says information and computation may be "fundamentally indistinguishable"; the honest finite kernel is a bijection between bit-strings (information) and computational selectors (Fin 2^n). Neither establishes the physical reduction.
ref: Wheeler "It from Bit" (1990); Sheffer 1913 (NAND completeness); metaphors 8–9, 24–25, 34
links:
  - Sheffer stroke / NAND (Wikipedia) | https://en.wikipedia.org/wiki/Sheffer_stroke | wiki
  - Functional completeness (Wikipedia) | https://en.wikipedia.org/wiki/Functional_completeness | wiki
  - Wheeler 1990: Information, Physics, Quantum — The Search for Links (in Zurek, ed.) | https://philpapers.org/rec/WHEIPQ | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-06-02
-/

/- NARRATIVE
This file formalizes the honest finite shadow of Wheeler's most reductionist "it from bit" metaphors — the conjectures that the universe might collapse to pure Boolean logic, to a single great computation, or that information and computation are fundamentally indistinguishable — by isolating exactly what mathematics can certify and refusing to overclaim the rest. For metaphor 25 (reduce to logic), nand_functional_completeness proves by exhaustive decide over Bool that the single NAND connective (Sheffer 1913) defines NOT, AND, and OR, so one rule generates all Boolean logic. For metaphor 34 (information equals computation), def infoComputationEquiv builds an explicit bijection between bit-strings Fin n to Bool and computational selectors Fin (2^n), composing Equiv.arrowCongr with finTwoEquiv and finFunctionFinEquiv, the standard binary encoding; infoComputation_bijective certifies it is a bijection and info_computation_card shows n bits index exactly 2^n states, reusing homogeneous_array_card from Architecture.lean. It cites the project's existing sorry-free KolmogorovComplexity.invariance_theorem for metaphors 8–9 rather than duplicating it. There is no direct experimental coupling — this is structural meta-physics, and the docstrings are scrupulous that functional completeness is a fact about the two-element Boolean algebra, not physical law, and that equinumerosity of encodings is necessary but nowhere near sufficient for Wheeler's ontological identity claim. The status is fully proved: zero sorrys, zero axioms, with three assert_pure_kernel guards verifying classical logic alone and no project axiom dependency.
-/

/- PLAIN
Picture a row of bit-switches, each up or down: the whole row has exactly 2^n possible settings, and this file proves you can tag every setting with a single number. So the switch pattern ('information') and the number it names ('which of 2^n outcomes to pick') are just two readings of one object — the green two-way arrow. It also proves that one gate, the **NAND**, is enough to wire up every logical operation: NOT, AND, and OR all fan out from it, the honest grain of truth behind 'the universe might reduce to pure logic.' What it does not claim is that this makes information and physics literally the same thing (the dashed amber link); it only shows the two sets are the same size.
confidence: 80
breaks: the switch picture makes 'information is computation' feel physical, but only equinumerosity of finite encodings is proved — necessary, not sufficient, for Wheeler's ontological identity claim (the dashed amber link).
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="6" y="9" width="9" height="9" fill="var(--text2)" stroke="var(--text2)"/>
  <rect x="17" y="9" width="9" height="9" stroke="var(--text2)"/>
  <rect x="28" y="9" width="9" height="9" fill="var(--text2)" stroke="var(--text2)"/>
  <path d="M44 9.5 L40 13.5 L44 17.5 M40 13.5 L56 13.5 M52 9.5 L56 13.5 L52 17.5" stroke="var(--green)" stroke-width="2"/>
  <circle cx="64" cy="13.5" r="6" stroke="var(--green)"/>
  <circle cx="64" cy="13.5" r="1.7" fill="var(--green)" stroke="var(--green)"/>
  <path d="M26 46 L37 46 A10 10 0 0 1 37 66 L26 66 Z" stroke="var(--green)" stroke-width="2"/>
  <circle cx="49.4" cy="56" r="2.3" stroke="var(--green)"/>
  <path d="M16 51 L26 51 M16 61 L26 61" stroke="var(--text2)"/>
  <path d="M51.7 56 L58 56 M58 56 L66 47 M58 56 L66 56 M58 56 L66 65" stroke="var(--green)"/>
  <circle cx="68.5" cy="47" r="2.3" stroke="var(--text2)"/>
  <circle cx="68.5" cy="56" r="2.3" stroke="var(--text2)"/>
  <circle cx="68.5" cy="65" r="2.3" stroke="var(--text2)"/>
  <line x1="69" y1="9" x2="77" y2="3" stroke="var(--amber)" stroke-dasharray="2.5 2.2"/>
</svg>
-/

import PhysProof.Wheeler.Basic
import PhysProof.Wheeler.Architecture
import Mathlib.Data.Bool.Basic
import Mathlib.Logic.Equiv.Fin.Basic
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Data.Fintype.Card
import PhysProof.Util.AssertPureKernel

/-!
# Wheeler cluster B — reduction to information / logic / mathematics (8–9, 24–25, 34)

Wheeler's reductionist metaphors say the universe may "reduce entirely to
information, symbols, computer-like rules" (8–9), "be reducible to computation or
a single great calculation" (24), "reduce to ... pure Boolean logic" (25), or
that "information and computation are fundamentally indistinguishable" (34).

Two of these have a clean, honest finite kernel:

* **Metaphor 25 (reduce to Boolean logic): functional completeness.** A single
  connective — NAND (the Sheffer stroke) — generates every Boolean operation.
  `nand_functional_completeness` proves NOT, AND, and OR are all definable from
  NAND alone, by exhaustive `decide`. This is the precise sense in which "all of
  logic reduces to one rule."

* **Metaphor 34 (information ⇔ computation): a finite bijection.**
  `infoComputationEquiv` is an explicit bijection between *information* (a length-`n`
  bit-string `Fin n → Bool`) and *computation* (a selector among `2^n` outcomes,
  `Fin (2^n)`). At the finite level the two are interchangeable — you can read a
  bit-string as a program address and vice-versa.

**Metaphors 8–9, 24 cited, not re-proved.** That Kolmogorov complexity (the
information content of an object) is well-defined *up to an additive constant*
independent of the reference machine — the theorem that makes "reduce to
information" a machine-independent notion — is
`PhysProof.Foundations.AlgorithmicInfo.KolmogorovComplexity.invariance_theorem`
(sorry-free, already in the project). We cite it rather than duplicate it.

**FORMALIZATION GAP.** Functional completeness is a fact about the Boolean
algebra `Bool`, not about physics; it does not show the universe's laws *are*
Boolean. The information↔computation bijection is a bijection of finite sets of
equal size — it does NOT establish Wheeler's stronger ontological claim that
information and computation are the *same thing* physically; equinumerosity is
necessary for such a claim but nowhere near sufficient.
-/

set_option autoImplicit false
set_option linter.style.longLine false

namespace PhysProof.Wheeler

/-! ## Functional completeness — reduce to one logical rule (metaphor 25) -/

/-- The NAND (Sheffer stroke) connective: `nand a b = ¬(a ∧ b)`. -/
def nand (a b : Bool) : Bool := !(a && b)

/-- **Metaphor 25 kernel — NAND is functionally complete.** Every basic Boolean
operation is definable from NAND alone:

* `¬a = nand a a`,
* `a ∧ b = nand (nand a b) (nand a b)`,
* `a ∨ b = nand (nand a a) (nand b b)`.

Since `{¬, ∧, ∨}` (indeed `{¬, ∧}`) generates all Boolean functions, NAND alone
generates all of Boolean logic. This is the honest content of "the universe may
reduce to pure Boolean logic": *one* rule suffices to express the rest.

FORMALIZATION GAP: this is a theorem about the two-element Boolean algebra, proved
by checking all four input pairs. It says nothing about whether physical law is
Boolean — only that *if* it were, a single connective would suffice. -/
theorem nand_functional_completeness :
    ∀ a b : Bool,
      (!a = nand a a) ∧
      ((a && b) = nand (nand a b) (nand a b)) ∧
      ((a || b) = nand (nand a a) (nand b b)) := by
  decide

/-! ## Information ⇔ computation, at the finite level (metaphor 34) -/

/-- **Metaphor 34 carrier — bit-strings ≃ computational selectors.** An explicit
bijection between a length-`n` bit-string (`Fin n → Bool`, "information") and a
selector among `2^n` outcomes (`Fin (2^n)`, "a computation that picks one of
`2^n` results"). Built by reading each bit as a `Fin 2` digit and folding the
digits into a single number — the standard binary encoding. -/
def infoComputationEquiv (n : ℕ) : (Fin n → Bool) ≃ Fin (2 ^ n) :=
  (Equiv.arrowCongr (Equiv.refl (Fin n)) finTwoEquiv.symm).trans finFunctionFinEquiv

/-- **Metaphor 34 kernel — the information↔computation map is a bijection.** The
encoding above is invertible: every bit-string yields a unique selector and every
selector decodes to a unique bit-string. Information and computation are, *at the
finite level*, two readings of the same object.

FORMALIZATION GAP: this is a bijection between two finite sets of size `2^n`. It
makes "information and computation are indistinguishable" precise only as
*equinumerosity of encodings*, which is far weaker than Wheeler's claim that they
are the same physical/ontological category (metaphor 34 also lists energy, mass,
space, time as co-equivalent — none of that is touched here). -/
theorem infoComputation_bijective (n : ℕ) :
    Function.Bijective (infoComputationEquiv n) :=
  (infoComputationEquiv n).bijective

/-- **Metaphor 8/34 corollary — `n` bits index exactly `2^n` states.** The number
of distinct length-`n` bit-strings is `2^n`, reusing `homogeneous_array_card`
from `Architecture.lean` (an array of `n` two-state cells). This anchors "reduce
to information": a finite system's information content is its log-state-count. -/
theorem info_computation_card (n : ℕ) :
    Fintype.card (Fin n → Bool) = 2 ^ n := by
  simpa using homogeneous_array_card (S := Bool) n

#check @nand_functional_completeness
#check @infoComputationEquiv
#check @infoComputation_bijective
#check @info_computation_card

-- Inline tests
example : nand true true = false := by decide
example : Function.Bijective (infoComputationEquiv 2) := infoComputation_bijective 2
example : Fintype.card (Fin 3 → Bool) = 8 := info_computation_card 3

end PhysProof.Wheeler

-- ============================================================
-- Mechanical-honesty guards: classical logic alone, no project axiom, no sorry.
namespace PhysProof.Wheeler
assert_pure_kernel nand_functional_completeness
assert_pure_kernel infoComputation_bijective
assert_pure_kernel info_computation_card
end PhysProof.Wheeler
-- ============================================================
