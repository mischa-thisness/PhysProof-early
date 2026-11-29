---
name: physproof-audit-2026-10-12
description: Where the 2026-10-12/13 Mac-seat sync verification + 12-lens project audit of PhysProof at f965fdf84 (s953) lives, what it concluded, and which items were left for the owner/integrator
metadata:
  type: project
---

Audit of PhysProof at `f965fdf84` (session 953) run from the Mac satellite on 2026-10-12/13 by Claude Fable (unassigned investigation, read-only, `LAKE_NO_EMIT=1`).

- **Report and evidence:** `~/.claude/projects/-Users-m-projects-PhysProof-alpha/e4881e4f-336a-48cf-ad9a-a2930070a61d/audit-2026-10-12/` — `REPORT.md`, `audit-result-verified.json` (137 findings with verifier votes), `lake-build-f965fdf84.log`, the spurious build event JSON, and the lens scratch dirs. Workflow journal: `.../subagents/workflows/wf_595dd3f1-9db/journal.jsonl`.
- **Headline:** sync verified (local = mirror = dashboard head's child), full build PASS (9036 jobs, 0 errors), honest-count gates all green and counts reconcile; the real defects are stale public surfaces (five live papers contradict s919 — open decision `s919-published-paper-revisions`), `push-dashboard.sh:1896` serving Mac `m` journals under numeric ids, ungated satellite telemetry (Stop hook → emit-sysmetrics), the PLAN.md/plan.md case collision, GNU `stat -c` in hooks, and a non-hermetic `make test`.
- **Owner/integrator items left open:** paper errata, the plan.md rename on legion, stash@{0} tooling hunks on this Mac (novel, conflicting in 7 files), deleting the spurious live build event `8572b455…` (session 953), 30 approved-but-unclosed proposals, META growth (+540 MB, no retention rule).
- **Not done:** kernel replay, `make honest`/`integrity` writers, per-theorem reclassification of the 560/70/21 headline, Papers quote verification, research_notes/, data/, .proof-agents/.

**How to apply:** when a later session asks "what did the audit find" or picks up a Mac-seat item, read `REPORT.md` there first; do not re-run the 12-lens fleet (≈8.3 M subagent tokens, two session-limit hits). Related: [[physproof-sync-architecture]], [[mac-satellite-session-gotchas]].
