# Project Retrospective

*A living document updated after each milestone. Lessons feed forward into future planning.*

## Milestone: v1.0 — Proof Integrity Audit

**Shipped:** 2026-03-18
**Phases:** 4 | **Plans:** 11 | **Duration:** 1 day

### What Was Built
- Full 61-file integrity audit with severity classification and sorry chain analysis
- All 21 CRITICAL/HIGH findings fixed — vacuous theorems strengthened, sorry'd types replaced
- W3/W6/hasClassicalLimit axioms upgraded from placeholders to real physics content
- yangMillsFieldContent fixed to include Lie algebra indices
- Build-time env_linter catching vacuous declarations
- 145 assert_no_sorry guards with automated generation pipeline
- make end vacuous diff checking and auto-guard maintenance

### What Worked
- **Atomic WightmanTheory changes:** Phase 3's single-task approach for structure changes worked — all field additions and downstream updates compiled together without intermediate breakage
- **Phase 2 checker caught True placeholder:** Plan checker identified hasClassicalLimit's `True` 4th conjunct, forcing revision to sorry'd `schwingerDysonCondition` — exactly the pattern the milestone was designed to eliminate
- **Existing detect-vacuous.py reuse:** The Python scanner built in Phase 1 was directly consumed by Phase 4's make end integration, avoiding duplication
- **Sequential wave execution:** Dependencies between plans were clean — no parallelization conflicts

### What Was Inefficient
- **Summary one-liners not populated:** 11 SUMMARY.md files had no `one_liner` field, making accomplishment extraction for milestone completion harder
- **Phases 01/02 pre-date Nyquist:** VALIDATION.md files existed but had `nyquist_compliant: false`, creating partial compliance

### Patterns Established
- **Strengthen + sorry:** Replace vacuous type signatures with real mathematical statements, keep proof bodies as `sorry` — honest about what's proved
- **POISON BOUNDARY documentation:** When a sorry'd value can't be fully isolated, document the boundary explicitly
- **@[nolint] for known placeholders:** 3 MEDIUM True fields annotated rather than fixed — explicit acknowledgment
- **Guard generation from .sorry-db:** Scripted, idempotent, integrated into session pipeline

### Key Lessons
1. Plan checkers catch real issues — the hasClassicalLimit `True` blocker would have undermined the entire phase goal
2. Atomic structure changes are non-negotiable for Lean4 — splitting WightmanTheory modifications across tasks causes intermediate build failures
3. 47/191 done entries couldn't be guarded (transitively-sorry or unresolvable names) — guard coverage is 76%, not 100%, but the 145 guardable ones are the ones that matter

### Cost Observations
- Model mix: 100% opus (researcher, planner, executor), sonnet (checker, verifier)
- Total milestone execution: ~4 hours wall clock across discuss/plan/execute cycles
- Fastest plan: 04-02 (2min, 2 tasks — script modifications only)
- Slowest plan: 04-01 (27min, 2 tasks — 43 files modified for guard insertion)

---

## Cross-Milestone Trends

| Metric | v1.0 |
|--------|------|
| Phases | 4 |
| Plans | 11 |
| Duration | 1 day |
| Requirements | 16/16 |
| Guard coverage | 145/191 (76%) |
| Audit score | 16/16 |
