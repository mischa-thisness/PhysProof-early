# First fixes from the 2026-11-09 audit: items 1a and 9a

Task `claude-audit-first-fixes-2026-11-12`, branch `claude/priceless-kalam-099f6b`, on top of
the submitted audit report (`b86b27de0`, task `claude-codebase-audit-2026-11-09`).

Authority: Mischa, project chat, 2026-11-12 01:21Z "resume all threads, make best decisions",
then 01:22Z "prioritize tokens, be conservative, focus on recent work. pause threads as
needed". The coordinator narrowed this thread to items 1a and 9a. Everything else on the
audit menu is paused.

## 1a. README statements corrected (`README.md`)

Eleven statements now say what the source says. Each fact was reproduced on 2026-11-11 (see
`META/claude-codebase-audit-2026-11-09/findings.json`, field `recheck`).

| Row | Change |
|---|---|
| A1 | The Yang-Mills code block shows the two real signatures (`YangMillsMassGap.lean:283`, `:552`) and names both project axioms. |
| A3 | "All five pillars + L5 audit SHAPED" replaced by a dated statement of what `scripts/release-audit.py` printed on 2026-11-11; the SHAPED example verdict replaced by the format. |
| A4 | Five "K(hasGap) ≤ 95" lines now say: 102-instruction program, outline of 29 top-level nodes, no Kolmogorov bound. |
| A5 | `functionalCalculus_comp` (deleted in session 194) replaced by `offDiagOpB_mul` (`BorelGradeCalculus.lean:1768`). |
| A6 | Diagram box: "now verified via Lean4Lean" replaced by "open: `self_verification_chain` is a typed sorry". |
| A7 | `spectral_gap_hierarchy` described as conditional form and removed from "Selected proven results". |
| A8 | Jacobson: three lines now say the file proves the closing algebraic step and assumes the thermodynamic chain. |
| A10 | "strictly weaker than phenomenal consciousness" (retired by the paper in version 4.0) replaced, twice, by the paper's own wording from `Awareness/Core.lean:8`. |
| A11 | "15 private axioms" replaced by one, locality, with the name of the theorem that already proves it. |

All 102 AUTO-STATE marker strings are unchanged.

Not done, on purpose:

- **A12** ("8 attackable") changes how a public count is labelled. Held for Mischa (menu item 5c).
- **A3, the paper half**: the live Yang-Mills paper prints "Verdict: SHAPED (0 blocker(s))". A
  paper edit, and it depends on whether the stale blocker row in `docs/pillar-criteria.json`
  is retired. Held for Mischa.
- **A2, A9 and the two Atlas labels** live under `dashboard/`, which another submitted task
  holds. The exact changes are in `dashboard-corrections.md`.

## 9a. One page of the decisions that wait on the owner

- `scripts/owner-decisions.py`: read-only. Replays `JOURNAL/continuity` through
  `_session_continuity.build_report`, keeps pending decisions, and lists the ones whose text
  names the owner or an owner-level call, oldest first and numbered. `--all` lists every
  pending decision; `--write PATH` also saves the page.
- `tests/test-owner-decisions.py`: 19 checks, including negative controls and a real run that
  must leave the tree unchanged. Result on 2026-11-12: 0 failures.
- `owner-decisions-2026-11-12.md`: today's page. 57 decisions are pending; 13 are addressed
  to the owner. The filter is a text match, stated on the page.

## Requests to the integrator

1. The `Makefile` is held by `claude-guard-the-guards-2026-11-09`, so the new test is not
   wired. Please add `@python3 tests/test-owner-decisions.py` to the `test` target when that
   claim is released.
2. Apply `dashboard-corrections.md` after the dashboard branch lands, or pass it to its owner.

## Validation

- `python3 tests/test-owner-decisions.py`: 19 ok, 0 failures.
- `python3 -m py_compile scripts/owner-decisions.py`: clean.
- README edits were applied by exact-match replacement with a count assertion per edit; the
  AUTO-STATE marker count is 102 before and after.
- No Lean file changed, so no build was run.

## Follow-up, 2026-11-12 02:10Z

Mischa answered the two held questions with "Make decisions you see as best". Row A12 and
the A3 dated sentence in `README.md` were then updated; the record is
`META/claude-audit-held-decisions-2026-11-12/README.md`.
