# s954 audit remediation — package C progress ledger

Worker: Claude Fable worker C · session 954 · branch `claude/s954-C` · base `f965fdf84`.
Package: dashboard publish pipeline and live data.

Status values: `todo`, `in-progress`, `done`, `skipped (<reason>)`.

- [ ] (1) F-002 — push-dashboard.sh session-id derivation (fullmatch on the stem, suffixed ids, duplicate guard, tests/test-push-dashboard-session-ids.py) — todo
- [ ] (2) F-036 — README truncation at 50,000 chars (heading-boundary truncation with explicit marker, within Worker body caps) — todo
- [ ] (3) F-037 — build-progress-observatory.py "Uncommitted source" dirty check over source paths only + test — todo
- [ ] (4) F-033 / F-079 — tests/header-stats-regression.mjs C3 stub for refreshLiveActivity; L2 gcp lookup on Darwin — todo
- [ ] (5) F-085 (continuity half) — push-dashboard.sh rebuilds .session-continuity.json via scripts/build-session-continuity.py before sending, with graceful degradation — todo
- [ ] (6) F-035 helper — scripts/dashboard-live-audit.py (GET-only; prints DELETE commands, never executes) — todo
- [ ] (7) F-107 — push-dashboard.sh title parser accepts H1 as title, session from filename — todo
- [ ] (8) F-086 — tests/dashboard-surfaces-public.js host-row check conditional on telemetry freshness with a named skip — todo
- [ ] (9) F-096 — document s920 autosync git hooks and seat gating in docs/DASHBOARD-GUIDE.md — todo
- [ ] (10) s917-progress-evidence-review — data/progress-evidence.json label/line pins verified at f965fdf84, review date recorded — todo
- [ ] (11) Read-only Worker auth review — META/s954-audit-remediation/C/WORKER-AUTH-REVIEW.md — todo
- [ ] (12) Validation run, receipt.json + README.md, coordination submit — todo
