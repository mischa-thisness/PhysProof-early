---
name: project_honesty_validation_audit_2026_06_16
description: 2026-06-16 — full honesty+validation tooling audit (41-agent workflow); verified roadmap + what got refuted
metadata: 
  node_type: memory
  type: project
  originSessionId: 60b22ff4-2e47-417b-997a-b583722d8b40
---

**2026-06-16** — Audited ALL honesty + validation processes via a 41-agent
workflow (10 disjoint clusters → adversarial verification → synthesis).
Full report: `META/honesty-validation-audit-2026-06-16.md`. Overall health:
**solid-with-gaps**.

**Verified-real top fixes (in priority order):**
1. **Flagship "genuine proofs" count is inflated.** `.sorry-db` `done` is
   write-once/append-only; a sorry vanishing always flips to `done` (proved
   vs deleted vs renamed vs axiomatized indistinguishable). Confirmed 23
   `done` entries point at deleted files (`InfoMassGapBound.lean`,
   `AnomalyMatching.lean`); auditor found ~133 stale total (23 missing-file +
   110 vanished-decl, 5 now axioms) → honest headline ~812→679. Fix in
   `sorry-scan.sh` done-rederive loop (guard the `HKTheory.{w,x}` universe FP).
2. Honesty self-test is a hard gate via `make test`/`integrity` but
   `end-session.sh` only emits a `stuck` event on FAIL — a regressed detector
   ships. Wire into `INTEGRITY_CRITICAL` (set-e-safe capture).
3. `classify-proof-kind.py` double-counts dup `done` entries (axiom_discharged
   76 vs 73 unique). Dedupe by full (file,decl,line) — NOT base name
   (killingForm_negative_definite etc. are legitimately cross-file shared).
4. `narrative-audit` OVERCLAIM deploy gate `_AXIOM_ZERO` matches "axiom-free"
   but NOT "axiom-clean" (the project's own phrase, 4 live narratives) —
   confirmed. Add to alternation (line 73).
5. Self-test discards severity, but live `vacuous` bucket keys on
   severity=='high' → a high→low regression passes green. Assert per-finding severity.
8. `admit` (= sorryAx in this toolchain) counted sorry-free → flips to `done`.
   `sorry-scan.sh:297` token is `\bsorry\b` only — confirmed. Label bypass
   (build-level assert_no_sorry still catches at compile).
12. `axiom-debt.py` reports **0 unused across 166 axioms** — confirmed broken:
   `^\s*axiom` regex misses 40 private axioms so each self-counts. Consolidate
   all 3 axiom-usage impls onto `axiom-dependency-matrix.find_axiom_usage`.

**What adversarial verification REFUTED (do NOT chase):** the "179-file
tactic-mode conditional-form" class is fictitious (0 hits); degenerate-witness
∃/Σ-PEmpty gap already covered by kernel `assert_not_vacuous`; broad
`assert_not_vacuous` deploy would falsely certify the project's OWN
floor-witness-vacuous `_unconditional` capstones; bare gate-promotion
false-positives on 72 legit `_axiom`/placeholder discharges + 20 self-annotated
capstones. **Roadmap = refined recommendations, not raw proposals.**

**Systemic:** every fraud detector ships a fail-closed `--gate` wired into
NOTHING (only `narrative-audit` deploy + bound-widening pre-commit gate fire);
script-layer detection is regex/first-token while kernel-accurate closure data
already exists (`.kernel-sorry-db`) but feeds only sorry-contagion. Strengths:
kernel primitives (`assert_not_axiom`/`assert_pure_kernel`/`assert_not_vacuous`
via `collectAxioms`) are genuinely sound; bound-widening ratchet is a real
frugal hard gate. Related: [[project_assert_not_axiom]],
[[project_false_axiom_class]], [[project_vacuous_existential_sorry_trap]],
[[project_narrative_audit]].
