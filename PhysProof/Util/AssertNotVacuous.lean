/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: assert_not_vacuous
label: assert_not_vacuous command
phase: 0
difficulty: easy
blocks:
blockedBy:
desc: A build-gated command that fails compilation if a declaration's conclusion is True or a (nested) ∃ _, True — the vacuity that even a sorried theorem can hide. Completes the assert_no_sorry / assert_not_axiom / assert_not_vacuous mechanical-honesty trio.
relevance: A sorried theorem with a vacuous conclusion (∃x,True / True) is open work that, even when "closed", proves nothing — the closed-vacuity detectors miss it because the body is still `sorry`. This command checks the STATEMENT, independent of the body, so a capstone can be locked against silent weakening to a trivially-true conclusion. The A1-gap detector named in CLAUDE.md Next Priority.
ref: detect-vacuous.py, PhysProof/Util/AssertNotAxiom.lean
links:
  - de Moura & Ullrich, The Lean 4 Theorem Prover and Programming Language, CADE 28 (2021) | https://doi.org/10.1007/978-3-030-79876-5_37 | paper
integrity: 100
findings: 0
contagion: 0
---
# assert_not_vacuous

A build-gated command asserting a declaration's conclusion is not vacuous.
-/

/- NARRATIVE
The honesty-enforcement trio. `assert_no_sorry` (Mathlib) catches a body that
reaches `sorryAx`. `assert_not_axiom` (PhysProof, s573) catches a body that
leans on a named axiom. Both inspect the *proof*. This third command inspects
the *statement*: it fails the build if a declaration's conclusion reduces to
`True`, or to a (possibly nested) `∃ _, True` — the vacuity class the offline
`detect-vacuous.py` scanner flags, but lifted to a compile-time guard that a
sorried theorem cannot slip past.

Why a sorried theorem needs this: `theorem cap : ∃ _ : ℝ, True := sorry` reads,
in a sorry census, as honest open work. It is not — its conclusion is closable
by `⟨0, trivial⟩`, so the `sorry` hides nothing of value. The token-counting
sorry scanner and the closed-vacuity detectors each miss it (one sees an open
sorry; the other sees no trivializing proof). `assert_not_vacuous cap` looks
only at the conclusion's shape and refuses it. Applied to a capstone, it locks
the statement against a future "simplification" that quietly weakens the
conclusion to something trivially true.
-/

/- REFERENCES
PAPER: de Moura & Ullrich, "The Lean 4 Theorem Prover and Programming Language", CADE 28 (2021)
  url: https://doi.org/10.1007/978-3-030-79876-5_37
  doi: 10.1007/978-3-030-79876-5_37
  "Meta-programming facilities (MetaM, forallTelescope, whnf) used here"

REFERENCE: scripts/detect-vacuous.py (PhysProof offline vacuity scanner)
  "The offline twin: this command is its compile-time, sorry-proof counterpart"
-/

import Lean.Elab.Command

open Lean Meta Elab Command

namespace PhysProof.AssertNotVacuous

/-- Is `e` a vacuous proposition — `True`, or a (nested) `∃ _, True`, or a
conjunction of vacuous propositions? Reduces with `whnf` at each layer so
that defeq wrappers (e.g. `Nonempty`-style abbreviations unfolding to `True`)
are seen through. The recursion is what catches `∃ x, ∃ y, True` and
`∃ x, True ∧ True`. -/
partial def isVacuous (e : Expr) : MetaM Bool := do
  let e ← whnf e
  -- `True`
  if e.isConstOf ``True then return true
  match e.getAppFnArgs with
  -- `∃ x, p x` — vacuous iff the predicate body is vacuous under any witness
  | (``Exists, #[_, p]) =>
      Meta.lambdaTelescope p fun _ body => isVacuous body
  -- `a ∧ b` — vacuous iff both conjuncts are vacuous
  | (``And, #[a, b]) =>
      return (← isVacuous a) && (← isVacuous b)
  | _ => return false

end PhysProof.AssertNotVacuous

/-- `assert_not_vacuous foo` throws an elaboration error if the conclusion of
`foo` (its type after stripping the leading binders) reduces to `True` or to a
nested `∃ _, True` / vacuous conjunction.

This is the statement-level companion to `assert_no_sorry` (body reaches
`sorryAx`) and `assert_not_axiom` (body leans on a named axiom). It inspects
only the conclusion's shape, so it guards a capstone against being silently
weakened to a trivially-true claim — including while the body is still
`sorry`. -/
elab "assert_not_vacuous " n:ident : command => do
  let name ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo n
  let info ← liftCoreM <| getConstInfo name
  let vac ← liftTermElabM <| Meta.forallTelescope info.type fun _ concl =>
    PhysProof.AssertNotVacuous.isVacuous concl
  if vac then
    throwError
      "assert_not_vacuous failed: the conclusion of '{name}' is vacuous \
       (reduces to True / ∃ _, True). A sorry on a vacuous statement proves nothing."

-- Self-tests: the command must FIRE on vacuous statements and PASS on real ones.
section AssertNotVacuousTests

/-- A genuinely vacuous existential — the command must reject this. -/
private theorem _anv_vacuous_exists : ∃ _ : Nat, True := ⟨0, trivial⟩
/-- A genuinely vacuous conclusion — the command must reject this. -/
private theorem _anv_vacuous_true (n : Nat) : True := trivial
/-- Nested vacuous existential. -/
private theorem _anv_vacuous_nested : ∃ _ : Nat, ∃ _ : Nat, True := ⟨0, 0, trivial⟩
/-- A real, non-vacuous statement — the command must accept this. -/
private theorem _anv_real : ∃ n : Nat, 0 < n := ⟨1, Nat.zero_lt_one⟩
/-- A real equational conclusion — the command must accept this. -/
private theorem _anv_real_eq : 1 + 1 = 2 := rfl

-- Positive controls (these PASS the command — conclusion is not vacuous):
assert_not_vacuous _anv_real
assert_not_vacuous _anv_real_eq

-- Negative controls are exercised in the build-gated fire test
-- (`PhysProof/Util/_test/`-style scratch); asserting them here would,
-- correctly, fail this file's build. The three `_anv_vacuous_*` theorems
-- above exist so a maintainer can confirm the fire behaviour by hand:
--   `assert_not_vacuous _anv_vacuous_exists`  -- expect: build error
end AssertNotVacuousTests
