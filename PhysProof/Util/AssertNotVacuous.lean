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
desc: A build-gated command that fails compilation if a declaration's conclusion is vacuous — True, a reflexive relation a R a (=/≤/≥/↔/HEq/∣/⊆ on identical sides, the s579 n≤n class), a trivial-witness ∃ x, x=c, a nested ∃ _, True, or a conjunction of these. The vacuity even a sorried theorem can hide. Completes the assert_no_sorry / assert_not_axiom / assert_not_vacuous mechanical-honesty trio.
relevance: A theorem with a vacuous conclusion proves nothing even when "closed" — the closed-body detectors miss it because (sorried) the body has no trivializing proof to inspect, or (reflexive/trivial-witness) the proof IS honest but the STATEMENT is empty. This command checks the statement shape independent of the body, locking a capstone against silent weakening. s581 extended it past True/∃_,True to the reflexive + trivial-witness syntactic forms (the recurring A1-gap from s573/s579); it does NOT catch the harder semantic class (floor-witness satisfiability, reflexivity-after-substitution) — see the isVacuous scope note.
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

/- PLAIN
Imagine a proofreader who ignores whether your essay's argument is finished and reads only the **headline** under a magnifying glass, flagging any title that secretly says nothing — like "a thing equals itself" or "something exists." That is what the `assert_not_vacuous` command does to a theorem: it inspects only the **claim** being made, not the proof beneath it, and halts the build if that claim is empty (true no matter what), so a half-finished proof can't slip through behind a headline that promised nothing.
confidence: 80
breaks: The drawing shows only the reflexive `a = a` catch and the read-the-headline-not-the-proof idea; it cannot depict that the check is purely syntactic and openly misses the harder semantic emptiness it admits it cannot see.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="8" y="6" width="64" height="68" rx="4" stroke="var(--text2)"/>
  <line x1="18" y1="50" x2="52" y2="50" stroke="var(--text2)"/>
  <line x1="18" y1="58" x2="48" y2="58" stroke="var(--text2)"/>
  <line x1="18" y1="66" x2="52" y2="66" stroke="var(--text2)"/>
  <circle cx="24" cy="22" r="2.4" fill="var(--red)" stroke="var(--red)"/>
  <line x1="28.5" y1="20" x2="34" y2="20" stroke="var(--red)"/>
  <line x1="28.5" y1="24" x2="34" y2="24" stroke="var(--red)"/>
  <circle cx="39" cy="22" r="2.4" fill="var(--red)" stroke="var(--red)"/>
  <circle cx="31" cy="22" r="13" stroke="var(--green)" stroke-width="2"/>
  <line x1="40.2" y1="31.2" x2="52" y2="43" stroke="var(--green)" stroke-width="2.4"/>
</svg>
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
import PhysProof.Linter

open Lean Meta Elab Command

namespace PhysProof.AssertNotVacuous

/-- The reflexive binary relations we treat as vacuous **when both sides are
syntactically identical**: `a = a`, `a ↔ a`, `HEq a a`, `a ≤ a`, `a ≥ a`,
`a ∣ a`, `a ⊆ a`. Such a conclusion is provable by reflexivity regardless of
the hypotheses, so it carries no content (this is the s579 `n ≤ n := le_refl _`
class). Returns the two sides if `e` is one of these relations.

We deliberately omit `<`, `≠` (NOT reflexive — `a < a` / `a ≠ a` are *false*,
a separate concern), and we require *syntactic* identity downstream (not
`isDefEq`), so genuine computational facts like `1 + 1 = 2` are never flagged. -/
def reflexiveArgs? (e : Expr) : Option (Expr × Expr) :=
  match e.getAppFnArgs with
  | (``Eq,                #[_, a, b])    => some (a, b)
  | (``Iff,               #[a, b])       => some (a, b)
  | (``HEq,               #[_, a, _, b]) => some (a, b)
  | (``LE.le,             #[_, _, a, b]) => some (a, b)
  | (``GE.ge,             #[_, _, a, b]) => some (a, b)
  | (``Dvd.dvd,           #[_, _, a, b]) => some (a, b)
  | (``HasSubset.Subset,  #[_, _, a, b]) => some (a, b)
  | _ => none

/-- Is `e` a vacuous proposition? Reduces with `whnf` at each layer so that
defeq wrappers (e.g. abbreviations unfolding to `True`) are seen through.
Flags:
* `True`;
* a reflexive relation on syntactically-identical sides — `a = a`, `a ≤ a`,
  `a ⊆ a`, `a ↔ a`, … (the s579 `n ≤ n` class), via `reflexiveArgs?`;
* a (nested) `∃ _, True` — the recursion catches `∃ x, ∃ y, True`;
* a *trivial-witness* existential `∃ x, x = c` / `∃ x, c = x` where `c` does
  not mention `x` (the witness is forced, so existence is content-free);
* `a ∧ b` with both conjuncts vacuous.

NOTE on scope (honest framing, s581): this catches the *syntactic* vacuity
forms. It does **not** catch the harder semantic class — floor-witness
satisfiability existentials like `∃ R E, 0 < R ∧ 0 < E ∧ ∃ ΔS, 0 ≤ ΔS ∧ ΔS ≤ 2RE`
(closeable by `⟨1,1,…,0,…⟩`), or reflexivity that only appears *after* a
hypothesis is substituted. Those need semantic reasoning and stay the job of
`detect-conditional-form.py` / manual audit. -/
partial def isVacuous (e₀ : Expr) : MetaM Bool := do
  -- Reflexive check on the ELABORATED form *before* `whnf`: `whnf` unfolds the
  -- `LE.le` / `GE.ge` / `Dvd.dvd` / `HasSubset.Subset` class projections into
  -- their concrete impls (e.g. `n ≤ n` → `Nat.le n n`), which would dodge the
  -- generic `reflexiveArgs?` patterns. `Eq` / `Iff` / `HEq` are not class
  -- projections, so they survive `whnf`; checking both is harmless.
  if let some (a, b) := reflexiveArgs? e₀ then
    if a == b then return true
  let e ← whnf e₀
  -- `True`
  if e.isConstOf ``True then return true
  -- reflexive relation revealed only after `whnf` (e.g. a `def`-wrapped `Eq`)
  if let some (a, b) := reflexiveArgs? e then
    if a == b then return true
  match e.getAppFnArgs with
  -- `∃ x, p x` — vacuous iff the body is vacuous, or the witness is forced
  -- by an equation `x = c` / `c = x` with `c` independent of `x`.
  | (``Exists, #[_, p]) =>
      Meta.lambdaTelescope p fun xs body => do
        if (← isVacuous body) then return true
        if xs.size == 1 then
          let x := xs[0]!
          match body.getAppFnArgs with
          | (``Eq, #[_, lhs, rhs]) =>
              let xInL := (lhs.find? (· == x)).isSome
              let xInR := (rhs.find? (· == x)).isSome
              -- exactly one side IS the bound var and the other omits it
              return (lhs == x && !xInR) || (rhs == x && !xInL)
          | _ => return false
        else return false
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
       (True, a reflexive relation `a R a`, a trivial-witness `∃ x, x = c`, \
       a nested `∃ _, True`, or a conjunction of these). A sorry — or a proof — \
       on a vacuous statement proves nothing."

-- Self-tests: the command must FIRE on vacuous statements and PASS on real ones.
-- Note: these `_anv_*` fixtures sit at the root namespace (not under `PhysProof.*`)
-- with `_`-prefixed internal test names, so `PhysProof.Linter` (`isPhysProofDecl` = false,
-- `isAutoDecl` = true) intentionally skips them without needing `@[nolint vacuousDecl]`.
section AssertNotVacuousTests

/-- A genuinely vacuous existential — the command must reject this. -/
-- vacuous-by-design: negative test vector for `assert_not_vacuous` (s648)
private theorem _anv_vacuous_exists : ∃ _ : Nat, True := ⟨0, trivial⟩
/-- A genuinely vacuous conclusion — the command must reject this. -/
-- vacuous-by-design: negative test vector for `assert_not_vacuous` (s648)
private theorem _anv_vacuous_true (n : Nat) : True := trivial
/-- Nested vacuous existential. -/
-- vacuous-by-design: negative test vector for `assert_not_vacuous` (s648)
private theorem _anv_vacuous_nested : ∃ _ : Nat, ∃ _ : Nat, True := ⟨0, 0, trivial⟩
/-- Reflexive `=` (s579 `n = n` class) — the command must reject this. -/
-- vacuous-by-design: negative test vector for `assert_not_vacuous` (s648)
private theorem _anv_refl_eq (n : Nat) : n = n := rfl
/-- Reflexive `≤` (the s579 `numQuestions ≤ numQuestions := le_refl _` bug
    class) — the command must reject this. -/
-- vacuous-by-design: negative test vector for `assert_not_vacuous` (s648)
private theorem _anv_refl_le (n : Nat) : n ≤ n := Nat.le_refl n
/-- Trivial-witness existential — the witness is forced; command must reject. -/
-- vacuous-by-design: negative test vector for `assert_not_vacuous` (s648)
private theorem _anv_trivial_witness : ∃ x : Nat, x = 5 := ⟨5, rfl⟩
/-- A real, non-vacuous statement — the command must accept this. -/
private theorem _anv_real : ∃ n : Nat, 0 < n := ⟨1, Nat.zero_lt_one⟩
/-- A real equational conclusion (sides differ syntactically; computational
    content) — the command must ACCEPT this, NOT flag it as reflexive. -/
private theorem _anv_real_eq : 1 + 1 = 2 := rfl
/-- A real `≤` with distinct sides — the command must ACCEPT this (guards the
    reflexive check against false-positiving on every inequality). -/
private theorem _anv_real_le (n : Nat) : n ≤ n + 1 := Nat.le_succ n
/-- A real existential whose witness is NOT forced (the equation mentions the
    bound var on both sides) — the command must ACCEPT this. -/
private theorem _anv_real_exists : ∃ n : Nat, n + 1 = 1 + n := ⟨0, rfl⟩

-- Positive controls (these PASS the command — conclusion is not vacuous):
assert_not_vacuous _anv_real
assert_not_vacuous _anv_real_eq
assert_not_vacuous _anv_real_le
assert_not_vacuous _anv_real_exists

-- Negative controls are exercised in the build-gated fire test
-- (`PhysProof/Util/_test/`-style scratch); asserting them here would,
-- correctly, fail this file's build. The `_anv_vacuous_*` / `_anv_refl_*` /
-- `_anv_trivial_witness` theorems above exist so a maintainer can confirm
-- the fire behaviour by hand:
--   `assert_not_vacuous _anv_vacuous_exists`   -- expect: build error
--   `assert_not_vacuous _anv_refl_le`          -- expect: build error (s581)
--   `assert_not_vacuous _anv_trivial_witness`  -- expect: build error (s581)
end AssertNotVacuousTests
