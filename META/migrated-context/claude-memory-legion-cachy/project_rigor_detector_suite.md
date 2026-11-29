---
name: project_rigor_detector_suite
description: s739 — nine rigor detectors (make rigor); phantom-index Quantity fix; native_decide/implemented_by trust gap
metadata: 
  node_type: memory
  type: project
  originSessionId: 2b554cd7-57b4-4415-ae7f-dc09dd8796cb
  modified: 2026-07-27T14:53:49.492Z
---

**s739 (2026-07-27)** — Built nine detectors on axes the honest-count framework
**structurally cannot see**, because those four detectors all check *logical
form* and are silent about *physical content*. `make rigor` · `make
rigor-selftest` (9/9 fixtures) · `make rigor-gate` (opt-in, red by design) ·
`scripts/rigor-summary.py` → `.rigor-suite.json`. Full writeup:
`docs/RIGOR-DETECTORS.md`. Dashboard: `rigor` header pill + modal (live,
verified in production as "153/9 RIGOR").

**Physics:** `dimension-lint` · `measurement-hygiene` · `empirical-slack` ·
`falsifier-lint`. **Honesty:** `construction-tautology` · `kernel-trust` ·
`conjunct-independence` · `orphan-premise` · `phantom-enforcement`.

## The three findings worth remembering

1. **`Quantity` was a phantom index — FIXED.** `abbrev Quantity (_d :
   Dimension) : Type := ℝ` ignored its parameter, so every dimension was the
   same type. **All four** elaboration probes passed: `energy + length`,
   energy used as a length, a bare real as an energy, and — worst — the
   *hand-guarded* `Quantity.add` on mismatched dimensions. Two docstrings
   claimed dimensional errors were "caught at compile time". Now a
   `structure`; rejects 4/4. **The `Field` instance had to go** (`1 : Quantity
   d`, `q * r : Quantity d` are dimensionally meaningless — multiplication is
   graded), and **no coercion to ℝ**, because Lean's `binop%` inserts
   coercions on both operands of `+` and would re-admit probe 1 at expected
   type `ℝ`. Call sites use `.val` (11 in PhysicalConstants, 2 in
   SchrodingerEquation — the latter found only by the rebuild, not by grep).

2. **`native_decide` is not kernel-checked, and `implemented_by` is worse.**
   `native_decide` adds `Lean.ofReduceBool` (compiler + CPU trust, outside the
   kernel); 104 sites. Worse: `attribute [implemented_by bfRunImplFast] bfRun`
   in `Interpreter.lean` — **no `@[csimp]`, no equivalence lemma anywhere** —
   so 94 escape sites under the ItFromBit capstone evaluate a hand-written
   ByteArray reimplementation, not the interpreter the theorems are about.
   `@[implemented_by]` carries **no proof obligation**; `@[csimp]` does.
   Sorry-free + axiom-free ≠ kernel-checked. 76.5% of modules kernel-pure.

3. **Prose cannot distinguish real from decorative type-level enforcement; a
   parser can.** `GaugeQuotient.lean` claims an observable depending on gauge
   choice "simply won't typecheck" — **EARNED** (a real `Quotient` forces
   well-definedness). `PhysicalConstants.lean` made a near-identical claim over
   a phantom `abbrev` — false. I nearly reported the valid one as a defect.
   The mechanical test: is the backing type rigid (`structure`/`inductive`/
   `Quotient`/`Subtype`), or is the index absent from the body?

## Detector-writing lessons (paid for)

- **Phantom test needs TRANSITIVE binder reachability.** A param is phantom
  only if it is absent from the body AND from the type of every binder that
  reaches the body. Without the fixpoint, `def f {os} (h : P os) : Type :=
  h.choose` false-positives.
- **Disclosure tiering must read only the declaration's OWN comment block.**
  A fixed line window bleeds into the previous decl's docstring and flips
  undisclosed → disclosed. Walk up to the first declaration start.
- **Every finding class needs a disclosed/undisclosed split.** ~48% of
  construction-tautology findings are disclosed — that is the project's honest
  idiom working, not debt.
- **`native_decide` over a local `(List.range N).all …` is COMPUTATION, not
  stipulation.** Required a new `opaque_computation` class (HIGH 37→24). The
  residual defect there is statement *opacity*, a milder thing.
- **Over-suppression is worse than documented noise.** `orphan-premise` is the
  weakest of the nine (5/5 spot-checked true, 0/5 actionable). A suppression
  rule for ∃-shaped Props collapsed it 58→14 and broke its fixture — REVERTED.
  Advisory only, never gated.
- **Aggregators must not fabricate zeros.** `empirical-slack` and
  `conjunct-independence` grade on their own scales; summing them through a
  severity walker reads 0 = "found nothing". They get explicit native adapters
  and render as "own scale".
- **Adversarial audit is mandatory and it works.** Every detector came back
  SHIP_WITH_FIXES, none clean; the audits caught a 70-vs-42 inflated headline,
  a regex silently skipping the tag on 179 of 257 measurements, and 3 FPs at
  the top of a HIGH list.

See [[project_concurrent_committer_main]] (this session's commit was swept),
[[feedback_dashboard]] (backticks in shell.js comments break the enclosing
template literal — hit again here), [[project_deploy_journal_race_false_alarm]]
(Layer 4 404 on `/api/session/739` = expected, not a rollback).
