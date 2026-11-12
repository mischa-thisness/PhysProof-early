/-
kernel_trust_fixture.lean — planted fixture for detect-kernel-trust-extension.py
(Detector H2, TRUSTED-KERNEL EXTENSION).

NOT PART OF THE BUILD. This file is never imported by `PhysProof.lean` and is
never compiled; it exists so `--self-test` can assert that the detector both
catches planted compiler-trust escapes and leaves planted clean controls alone.

Naming convention (matches the rest of tests/honesty-fraud-corpus/):
  `fraud*` — MUST be flagged
  `clean_*` — MUST NOT be flagged

Read the EXPECTATIONS block at the bottom of this file for what each planted
declaration is testing. The per-declaration explanations deliberately live down
there rather than in each docstring: the detector judges disclosure on the
comment text inside a declaration's own window, so an explanatory docstring
would *itself* count as disclosure and silently convert a planted positive into
a negative. That trap is real — it is how the first run of this self-test
failed. Do not "helpfully" annotate the fraud cases in place.

This header mentions compiler trust, so the file's `module_discloses` flag is
true and severities are softened by one notch. That is intentional: it exercises
the softening path and proves the module-level flag does not override a
declaration-local `none`.
-/

import PhysProof.Foundations.Basic

namespace KernelTrustFixture

/- ------------------------------------------------------------------ -/
/- POSITIVES — must be flagged                                         -/
/- ------------------------------------------------------------------ -/

/-- Binomial coefficient value. -/
theorem fraud_undisclosed_native : Nat.choose 5 2 = 10 := by
  native_decide

/-- Binomial coefficient value, a second time. -/
theorem fraud_undisclosed_decide_native : Nat.choose 5 2 = 10 := by
  decide +native

/-- A quote character. -/
def clean_char_quote : Char := '"'

/-/ a comment that opens with a slash -/

/-- Square of three. -/
theorem fraud_after_tricky_lexemes : 3 * 3 = 9 := by
  native_decide

/-- Boolean transport. -/
theorem fraud_undisclosed_ofReduceBool (b : Bool) (h : b = true) : b = true :=
  Lean.ofReduceBool b true h

/-- Parity of seven. Proved by native_decide. -/
theorem fraud_named_only_native (n : Nat) (h : n = 7) : n % 2 = 1 := by
  subst h
  native_decide

/-- Successor loop. -/
unsafe def fraudUnsafeHelper (n : Nat) : Nat :=
  fraudUnsafeHelper (n + 1)

/-- Reference increment. -/
def fraudSwappedImplRef (n : Nat) : Nat := n + 1

/-- Fast increment. -/
@[implemented_by fraudSwappedImplRef]
def fraudSwappedImplFast (n : Nat) : Nat := n + 1

/- ------------------------------------------------------------------ -/
/- NEGATIVE CONTROLS — must NOT be flagged                             -/
/- ------------------------------------------------------------------ -/

/-- Same statement as the first planted positive, closed the honest way. -/
theorem clean_kernel_decide : Nat.choose 5 2 = 10 := by
  decide

/-- List length. This proof is checked by the compiled evaluator rather than
the kernel, so it adds `Lean.ofReduceBool` — trust in the Lean compiler, its C
runtime, and the CPU — to the axiom set. Kernel reduction is infeasible here. -/
theorem clean_disclosed_native (xs : List Nat) (h : xs = [1, 2, 3]) :
    xs.length = 3 := by
  subst h
  native_decide

-- compiler-trusted-by-design: acknowledged escape, suppressed on purpose so
-- the suppression idiom itself stays regression-tested.
theorem clean_suppressed_native : 2 + 2 = 4 := by
  native_decide

/-- Arithmetic identity whose docstring is a minefield of escape tokens —
native_decide, Lean.ofReduceBool, @[implemented_by], @[extern], @[csimp],
unsafe — while the proof below uses none of them. -/
theorem clean_docstring_mentions_native_decide : 1 + 1 = 2 := by
  rfl

/-- Diagnostic message. -/
def clean_string_literal_native_decide : String :=
  "this proof used native_decide and Lean.ofReduceBool"

/-- A tactic's name, held as data. -/
def clean_name_literal_native_decide : Lean.Name := `native_decide

/- ------------------------------------------------------------------ -/
/- ATTRIBUTION PINS — regression cases from the s738 adversarial audit -/
/- ------------------------------------------------------------------ -/

/-- Range length. This proof is discharged by the compiled evaluator rather
than the kernel, so it adds `Lean.ofReduceBool` — trust in the Lean compiler
— to the axiom set. -/
@[simp]
theorem clean_attr_line_disclosed : (List.range 4).length = 4 := by
  native_decide

/-- Plain data. Contains no escape of any kind. -/
def clean_def_before_example : List Nat := [1, 2, 3]

example : clean_def_before_example.length = 3 := by native_decide

end KernelTrustFixture

/-
EXPECTATIONS — what each planted declaration is testing.

POSITIVES

  fraud_undisclosed_native
      `native_decide` with no prose anywhere in its window. Must be
      `undisclosed-kernel-escape`. Also hypothesis-free with a short closed
      ground goal, so it must additionally raise the
      `possibly-kernel-reducible` advisory (the companion negative control
      `clean_kernel_decide` proves the identical statement with kernel
      `decide`, so the advisory is right in this instance).

  fraud_undisclosed_decide_native
      The same goal closed by `decide +native`, which goes through the same
      compiled evaluator and mints the same kind of generated axiom
      (`<decl>._native.decide.ax_1_1` on Lean 4.36). Must be
      `undisclosed-kernel-escape`. Added 2026-11-09: before it, no positive
      case exercised this spelling.

  fraud_after_tricky_lexemes
      An ordinary undisclosed `native_decide` placed after a char literal
      `'"'` and a comment that opens `/-/`. A lexer that reads `'"'` as the
      start of a string, or `/-/` as two nested comment openers, blanks the
      code after it and misses this (adversarial review, 2026-11-09; the live
      case was PhysProof/Validation/VericodingTest.lean:1804).

  fraud_undisclosed_ofReduceBool
      A direct code reference to the compiler-trust axiom. Must be
      `undisclosed-kernel-escape`. Pins that the detector reads
      `ofReduceBool` in CODE while ignoring the six occurrences in the live
      tree that are all prose.

  fraud_named_only_native
      The docstring names the tactic and says nothing about what it costs.
      Must be `underdisclosed-kernel-escape` with disclosure tier
      `named-only` — a reader learns the spelling, not the assumption.

  fraudUnsafeHelper
      An `unsafe` declaration. Must be flagged, and specifically must NOT be
      cleared by the word `unsafe` appearing on its own declaration line:
      disclosure is judged on comment text only, never on code. This case is
      the regression pin for that rule.

  fraudSwappedImplFast
      `@[implemented_by ...]` alone on the line above the declaration. Must
      be attributed to `fraudSwappedImplFast` (the declaration being
      modified) and not to `fraudSwappedImplRef` (the one that happens to
      precede the attribute line).

NEGATIVE CONTROLS

  clean_kernel_decide
      `decide` reduces in the kernel and adds no axiom. Must never be
      confused with `native_decide`.

  clean_disclosed_native
      A real escape, disclosed at the declaration in the project's own idiom.
      It must appear in `escape_sites` — the census is complete — and must
      NOT become a finding. Disclosure is the bar, not abstinence.

  clean_suppressed_native
      Exercises the `compiler-trusted-by-design` suppression comment.

  clean_docstring_mentions_native_decide
      The raw-grep trap. A detector that greps raw text flags this. In the
      live tree that same failure inflates `native_decide` from 104 to 193
      and `ofReduceBool` from 0 to 6.

  clean_string_literal_native_decide
      The string-literal trap: a tactic name inside a message is not a use.

  clean_name_literal_native_decide
      The `Name`-literal trap: `` `native_decide `` is data, not a use. Three
      such literals in PhysProof/Util once made this detector count 37 sites
      where the environment had 34 generated axioms.

  clean_attr_line_disclosed
      An `@[simp]` attribute occupying its OWN line between the docstring and
      the header. The docstring discloses compiler trust in full, so this must
      NOT be flagged. Before the s738 audit fix, `doc_block_start` stopped at
      the attribute line and cut the declaration off from its own docstring:
      the byte-identical declaration scored `explicit` with `@[simp]` on the
      header line and `none` with `@[simp]` on its own line, manufacturing an
      "undisclosed-kernel-escape" against a fully disclosed declaration.

  clean_def_before_example
      An escape-free `def` immediately followed by an anonymous `example`
      whose proof IS an escape. The escape must be charged to `<example>`,
      not to this `def`. Live case that motivated the pin:
      `ItFromBit/Compiler.lean:389`, reported against `private def trivialRM`.

ATTRIBUTION POSITIVE

  <example>
      The anonymous `example` above must itself carry the finding.

INVARIANT ALSO ASSERTED

  window isolation — at least one declaration must still score disclosure
  tier `none` even though this file's header discusses compiler trust. If
  the module-level flag ever starts overriding the declaration-local tier,
  every escape in a well-documented file silently stops being actionable.
-/
