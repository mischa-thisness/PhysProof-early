/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: cogarch_bisim_undecidable
label: Architectural bisimilarity is undecidable (no general convergence test)
phase: 10
difficulty: medium
blocks:
blockedBy: cmc_awareness_bridge
desc: The s763 side-by-side claim, kernel-checked: behavioral equivalence of architecture programs to any fixed target is not a computable predicate — Rice's theorem (Mathlib's rice₂) applied to the equivalence class of the target's evaluation. Consequently Kralik's Architectural Reduction cannot be a GENERAL convergence test for architectures expressed in a Turing-complete description language: any computable tester must misclassify some pair.
relevance: Neither CMCB paper states this; it follows from putting Romero's Turing-completeness claim for CogArch-ADL (architectures compose as components, Behaviour is a base type) beside Kralik's Architectural Reduction (convergence of architectures under behavioral comparison). PhysProof owns the computability side, so the composite lands here as a theorem over the code-level model. Scope, honestly: the undecidability is UNCONDITIONAL at the model level (programs as Nat.Partrec.Code); its application to CogArch-ADL rides Romero's Turing-completeness claim, which is cited, not proved here — the docstrings say exactly where the model ends and the citation begins.
diffRationale: The core is ComputablePred.rice₂ on the set {c | c.eval = a₀.eval}: extensionality is a rewrite, nonemptiness is rfl at a₀, non-universality is exhibited by whichever of const 0 / const 1 disagrees with the target at input 0 (eval_const + Part.some injectivity). Probed to completion in a throwaway file BEFORE integration (pexp-763 discipline); zero axioms, zero sorrys.
ref: PhysProof/Foundations/Cognition/A2Constraint.lean, PhysProof/Foundations/Cognition/AwarenessBridge.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Romero, An Architecture Description Language for Cognitive Architectures (CogArch-ADL), Proc. BICA (2020) | https://doi.org/10.1016/j.procs.2020.02.216 | paper
  - Kralik et al., Metacognition for a Common Model of Cognition, Proc. BICA (2018) | https://doi.org/10.1016/j.procs.2018.11.107 | paper
  - Rice, Classes of recursively enumerable sets and their decision problems, Trans. AMS 74 (1953) | https://doi.org/10.1090/S0002-9947-1953-0053041-6 | paper
  - Mathlib: Computability.Halting (ComputablePred.rice₂) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Computability/Halting.html | mathlib
---
# Architectural bisimilarity is undecidable

Two CMCB claims, side by side, entail a limit neither paper states: if the
architecture language is Turing-complete (Romero) and convergence between
architectures is judged by behavioral comparison (Kralik's Architectural
Reduction), then no algorithm decides that comparison in general.
-/

/- PLAIN
Imagine two sealed appliances and a tester who must certify "these behave
identically on every input, forever." This file proves no such **tester**
can exist as a program: deciding perfect behavioral sameness against even one
fixed reference appliance is beyond any algorithm — not hard, impossible.
So a research program that hopes to certify "these two minds have converged"
by behavioral comparison can spot-check, but can never have a general test.
confidence: 87
breaks: appliances suggest finitely many inputs and observable wear, while
the theorem is about ALL inputs of ideal programs with unbounded runtime;
and "impossible" is relative to the Church-Turing notion of algorithm, which
the appliance picture cannot express.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="10" y="16" width="22" height="18" rx="3" stroke="var(--text2)"/>
  <rect x="48" y="16" width="22" height="18" rx="3" stroke="var(--text2)"/>
  <text x="17" y="28" font-size="7" fill="var(--text2)" stroke="none">A</text>
  <text x="55" y="28" font-size="7" fill="var(--text2)" stroke="none">A0</text>
  <text x="36" y="29" font-size="8" fill="var(--text3)" stroke="none">=?</text>
  <rect x="24" y="46" width="32" height="16" rx="3" stroke="var(--red)" stroke-dasharray="3 2"/>
  <text x="30" y="57" font-size="7" fill="var(--red)" stroke="none">tester</text>
  <line x1="20" y1="66" x2="60" y2="42" stroke="var(--red)"/>
  <text x="8" y="76" font-size="7" fill="var(--green)" stroke="none">no such program exists: proved</text>
</svg>
-/

import Mathlib.Computability.Halting
import Mathlib.Util.AssertNoSorry

namespace PhysProof

namespace Cognition

/-! ### The code-level model

An architecture's behaviour, in the reduction-relevant sense, is the partial
function its program computes. `Nat.Partrec.Code` is the honest stand-in for
"program in a Turing-complete description language": Romero's claim that
CogArch-ADL is such a language is the (cited, unproved-here) hypothesis that
transports these theorems to the field's notation. -/

/-- A program in a Turing-complete architecture description language, modeled
as a partial recursive code. -/
abbrev ADLProgram : Type := Nat.Partrec.Code

/-- **Behavioral equivalence** — the relation Architectural Reduction's
convergence judgment needs: the two programs compute the same partial
function on every input. -/
def Bisimilar (a b : ADLProgram) : Prop :=
  a.eval = b.eval

theorem bisimilar_refl (a : ADLProgram) : Bisimilar a a := rfl

theorem bisimilar_symm {a b : ADLProgram} (h : Bisimilar a b) :
    Bisimilar b a := h.symm

theorem bisimilar_trans {a b c : ADLProgram} (hab : Bisimilar a b)
    (hbc : Bisimilar b c) : Bisimilar a c := hab.trans hbc

/-! ### The undecidability -/

/-- **Bisimilarity to a fixed architecture is not computable.** Rice's
theorem (`ComputablePred.rice₂`) on the extensional class
`{c | c.eval = a₀.eval}`: the class is nonempty (`a₀` itself) and not
universal (of `const 0` and `const 1`, at least one disagrees with `a₀` at
input `0`), so no computable predicate decides membership.

Probed to completion in a throwaway file before integration — the
`pexp-763` discipline, applied to its own subject matter. -/
theorem cogarch_bisim_undecidable (a₀ : ADLProgram) :
    ¬ComputablePred fun a : ADLProgram => Bisimilar a a₀ := by
  intro h
  have hext : ∀ cf cg : Nat.Partrec.Code, cf.eval = cg.eval →
      (cf ∈ {c : Nat.Partrec.Code | c.eval = a₀.eval}
        ↔ cg ∈ {c : Nat.Partrec.Code | c.eval = a₀.eval}) := by
    intro cf cg hfg
    simp only [Set.mem_setOf_eq, hfg]
  have hdis := (ComputablePred.rice₂ {c : Nat.Partrec.Code | c.eval = a₀.eval}
    hext).mp h
  rcases hdis with h0 | hu
  · have : a₀ ∈ ({c : Nat.Partrec.Code | c.eval = a₀.eval} : Set _) := rfl
    rw [h0] at this
    exact this
  · have h1 : (Nat.Partrec.Code.const 0).eval = a₀.eval := by
      have := Set.eq_univ_iff_forall.mp hu (Nat.Partrec.Code.const 0)
      simpa using this
    have h2 : (Nat.Partrec.Code.const 1).eval = a₀.eval := by
      have := Set.eq_univ_iff_forall.mp hu (Nat.Partrec.Code.const 1)
      simpa using this
    have heq : (Nat.Partrec.Code.const 0).eval 0
        = (Nat.Partrec.Code.const 1).eval 0 := by
      rw [h1, h2]
    rw [Nat.Partrec.Code.eval_const, Nat.Partrec.Code.eval_const] at heq
    have : (0 : ℕ) = 1 := by
      have := Part.mem_some_iff.mp (heq ▸ Part.mem_some (0 : ℕ))
      simpa using this.symm
    exact Nat.zero_ne_one this

/-- **Architectural Reduction cannot be a general convergence test.** The
positive phrasing of the same fact: for every fixed target architecture,
every total computable classifier `f` fails to decide bisimilarity — there
is no `f` with `Bisimilar a a₀ ↔ f a = true`. This is the sentence the two
CMCB papers jointly entail and neither states. -/
theorem architectural_reduction_no_general_test (a₀ : ADLProgram) :
    ¬∃ f : ADLProgram → Bool, Computable f ∧
      ∀ a : ADLProgram, Bisimilar a a₀ ↔ f a = true := by
  rintro ⟨f, hf, hiff⟩
  exact cogarch_bisim_undecidable a₀
    (ComputablePred.computable_iff.mpr ⟨f, hf, funext fun a => by
      by_cases hfa : f a = true
      · simp [hfa, (hiff a).mpr hfa]
      · have : ¬Bisimilar a a₀ := fun hb => hfa ((hiff a).mp hb)
        simp [hfa, this]⟩)

/-! ### Inline probes (CLAUDE.md core principle 6) -/

section Probes

-- Bisimilarity is an equivalence, and undecidable against every target —
-- including the identity program.
example : Bisimilar (Nat.Partrec.Code.const 5) (Nat.Partrec.Code.const 5) :=
  bisimilar_refl _
example : ¬ComputablePred
    fun a : ADLProgram => Bisimilar a (Nat.Partrec.Code.const 0) :=
  cogarch_bisim_undecidable _

end Probes

end Cognition

end PhysProof

/-! ## Certificates -/

assert_no_sorry PhysProof.Cognition.Bisimilar
assert_no_sorry PhysProof.Cognition.cogarch_bisim_undecidable
assert_no_sorry PhysProof.Cognition.architectural_reduction_no_general_test
