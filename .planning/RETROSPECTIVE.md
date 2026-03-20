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

## Milestone: v2.0 — Dashboard Overhaul

**Shipped:** 2026-03-20
**Phases:** 4 | **Plans:** 8

### What Was Built
- Split monolithic 5400-line Worker into 23 ES modules with esbuild pipeline
- Dark/light/auto theme with system detection, 3-state toggle, `light-dark()` CSS
- GPU-composited animations replacing CPU-heavy stroke-dashoffset and fill cycling
- Mobile responsive layout: bottom tab bar, list view fallback, bottom drawer, 375px-2560px
- Full WAI-ARIA accessibility: keyboard navigation, focus trapping, skip-nav, landmark roles
- OpenGraph meta tags with dynamic proof stats, Cache-Control headers

### What Worked
- **Phase sequencing was optimal:** Architecture (05) -> Theme (06) -> Mobile (07) -> A11y+SEO (08). Each phase built cleanly on the last with no backtracking.
- **CSS custom properties as theming foundation:** Extracting all colors in Phase 05 made theming in Phase 06 trivial — just add `light-dark()` wrappers.
- **Human verification checkpoints at visual phases:** Caught footer spacing, tab layout, and stats toggle issues that automated checks couldn't find.
- **Discuss -> Research -> UI-SPEC -> Plan -> Execute pipeline:** Prevented ad-hoc styling decisions. Every visual choice was locked before execution.

### What Was Inefficient
- **UI-SPEC revision loops:** Typography weight and spacing exceptions triggered BLOCK verdicts for inherited codebase values. Required justified exception documentation.
- **Footer/search rework during Phase 07 checkpoint:** The initial mobile layout showed both journal and feed panels together. Should have asked about content splitting during discuss-phase.

### Patterns Established
- `light-dark()` CSS function for dual-theme declarations
- 2 canonical breakpoints (599px phone, 1023px tablet) replacing scattered ad-hoc queries
- Bottom tab bar for phone navigation with theme toggle as tab item
- Composite widget (listbox) pattern for keyboard-navigable collections
- Focus trap/restore pattern for modal and drawer interactions

### Key Lessons
1. Extract colors before theming — phase ordering made this seamless
2. Consolidate breakpoints early — scattered breakpoints cause conflicting rules
3. Mobile content splitting needs user input — ask early, not during visual review
4. Justified exceptions > arbitrary limits — document the "why" for data-dense UIs

### Cost Observations
- Model mix: 100% Opus (per project constraint)
- Phases 05-08 executed in a single extended session
- UI-SPEC revision loops added ~2 checker iterations per phase

---

## Cross-Milestone Trends

| Metric | v1.0 | v2.0 |
|--------|------|------|
| Phases | 4 | 4 |
| Plans | 11 | 8 |
| Duration | 1 day | 2 days |
| Requirements | 16/16 | 24/24 |
| Domain | Lean proof integrity | Dashboard frontend |
