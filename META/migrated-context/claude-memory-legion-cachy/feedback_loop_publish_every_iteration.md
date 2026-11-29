---
name: feedback_loop_publish_every_iteration
description: The autonomous loop must commit + push + deploy after EVERY session iteration (s615)
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 448b2d61-eb19-4ade-9e49-a756caed247e
---

**s615** — Mischa: "ensure that the loop is always committing pushing deploying after a session iteration." No iteration's work may sit local/invisible.

**Why:** s614 ran on a feature branch (`s614-emission-feed-overhaul`). `end-session.sh` commits then runs a **hardcoded `git push origin main`** — a no-op on any non-`main` branch — so the journal + heartbeat never reached the remote OR the dashboard until pushed by hand (`make sync` + `git push -u origin HEAD`). The cycle also only synced dashboard **data**, never deployed **code** (the directive-drift audit logged "0 deploys"). Mischa noticed: "how come I dont see the latest session journal + heartbeat?"

**How it's wired (committed c862a35c3):** added `loop_publish()` to `scripts/session-loop.sh`, called after `end-session.sh` in BOTH the `resume` (per-iteration) and `end` (final) paths. It does:
- `git push origin HEAD` — the CURRENT branch (fixes the hardcoded-`main` gap).
- `make deploy` (`deploy-dashboard.sh`) — code + data + **full journal push** + post-deploy verify. (`make deploy` includes the journal push that `resume`'s data-sync skips via `SKIP_JOURNALS`.)
- Resilient: a push/deploy failure logs + emits `loop_push_fail`/`loop_deploy_fail` but NEVER halts the loop (next iteration retries). Loop-stop signals stay budget/regime/SVG/user only.
- Skip with `LOOP_SKIP_PUBLISH=1` (offline / no creds). Recorded in DIRECTIVES.md § Session lifecycle.

**Visibility surfaces to verify after a cycle:** `/api/session/N` (journal), `/api/heartbeats` (`latest_label`), and `git log origin/<branch>`. Heartbeat sync happens via `sync-heartbeats.sh` (API POST, branch-independent); journals + code need the deploy.

**GOTCHA:** never `source scripts/session-loop.sh` to test a helper — sourcing runs its `case "$ACTION"` dispatch (default `start`) and triggers a real cold-start cycle. Test helpers by extracting the body, not sourcing. See [[feedback_budget_paced_loop]] [[feedback_deploy_vs_push]] [[feedback_auto_deploy_on_smoke]] [[feedback_git_add_new_files]].
