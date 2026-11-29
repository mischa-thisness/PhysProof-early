---
name: lifecycle_blind_integrity_checks
description: "s850 — `make integrity` is NOT run by any lifecycle command; two checks were blind for that reason (orphan-check wired only as `audit:` prerequisite; cooccurrence-guard RED for 10 sessions unseen). Verify a check by finding WHICH command runs it."
metadata:
  type: project
---

**s850 (2026-08-17).** `start-session.sh` / `end-session.sh` call the audit scripts DIRECTLY
(`bash scripts/audit-scan.sh --stats`), never `make audit` / `make integrity`. Consequences found
in one afternoon:

1. `scripts/check-orphans.sh` (2026-05-29) — the un-imported-module tripwire — was wired ONLY as
   the Makefile prerequisite `audit: orphan-check`, so it had never run in a session; that is how
   `MatrixHorizontalLift.lean` sat unreachable from `PhysProof.lean` for s847–848 with 18
   `assert_*` guards that never executed while every briefing read "0 failures". Now an explicit
   `INTEGRITY_CHECKS` member AND folded into Wave 1 `audit.out` (`!!` line → CRITICAL).
2. `cooccurrence-guard` (`scripts/lean/CooccurrenceGuard.lean`) named an axiom deleted in s840 and
   had failed `make integrity` for ten sessions; nobody saw it. Retired per its own docstring +
   DIRECTIVES s840.

**Why:** "it is in `INTEGRITY_CHECKS`" and "it runs in the lifecycle" are different claims;
`make integrity` itself is a manual/superend-only aggregator. A green briefing certifies only the
Wave-1/2 scripts start-session invokes by name.

**How to apply:** when adding or trusting a check, name the COMMAND that runs it in a session
(grep `scripts/start-session.sh` / `end-session.sh` for the script name), not the Makefile list.
Run `make integrity` by hand occasionally — the s850 run was the first to surface a 10-session
red. Related: [[guards_green_because_blind]], [[guards_measure_proxies]],
[[inhouse_grep_before_mathlib]].
