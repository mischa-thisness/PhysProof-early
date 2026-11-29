---
name: a-gate-audits-its-scanner
description: s853 — adding --gate to a long-running report surfaces its false positives in seconds; treat any never-gated report's historical numbers as unverified
metadata:
  type: feedback
---

**s853.** Both gates added that session found bugs **in the thing they gate**,
within seconds of first running, and one found two bugs in itself.

* `contagion-gate` → `axiom-contagion.py` reported `verdictByte` as a sorry'd
  def (it has no sorry: the body window escaped the declaration and read a
  later theorem's `sorry`), then `value` (prose inside the docstring **of the
  sorryInDef linter**: declaration detection ran over raw source).
* `csimp-gate` → `csimp-scan.sh` was wrong in **both directions at once**: it
  counted docstrings that *mention* `@[implemented_by]`, and could not see the
  two real sites because they use `attribute [implemented_by f] g` rather than
  `@[...]`.
* My replacement scanner then had two of its own: `" " * len(match)` comment
  blanking preserves byte offsets but destroys LINE structure (right count,
  wrong locations), and `^\s*attribute` under MULTILINE starts on a preceding
  BLANK line (`\s` includes `\n`) — the off-by-one signature.

**Why:** a red light must be reconciled; a printed number need not. `.contagion-db`
said "1 sorry'd defs" while `PROTOCOLS.md` said "0 sorry'd defs source-level"
for sessions, in plain sight, and the phantom had been setting
`self_verification_chain`'s rank since s647 (POISONED 19 → FATIGUED 44 once fixed).

**How to apply:** (1) treat any report that has never been a gate as having
UNVERIFIED numbers — `sorry-docs`, `imports`, `proof-metrics` are still in that
state; (2) ship every new gate with a two-sided self-test in the same commit,
and put the bug you just hit into the fixture; (3) print the thing the number
points at — the line-number bug was only visible because the report shows the
source line beside the number. See [[gates_that_cannot_fail]],
[[validate_the_control_negated]], [[new_detector_first_run]].
