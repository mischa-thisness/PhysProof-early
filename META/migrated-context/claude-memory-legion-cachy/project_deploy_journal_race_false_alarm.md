---
name: project_deploy_journal_race_false_alarm
description: "FIXED s745 — make deploy's Layer 4 used to verify the CURRENT session's journal and 404 during an in-flight session; it now probes the newest journal on disk. Kept for the diagnosis pattern and for reading pre-s745 logs."
metadata: 
  node_type: memory
  type: project
  originSessionId: 14a999bb-3fd1-4c56-821b-f5b3649bf460
  modified: 2026-07-26T20:25:24.434Z
---

> **FIXED 2026-07-27 (s745).** `deploy-dashboard.sh` Layer 4 now derives the
> session to probe from the newest `JOURNAL/session-N.md` on disk — the same
> derivation `push-dashboard.sh` already uses — instead of from `.session-number`.
> An in-flight session with no journal yet prints an informational line, not a
> failure. The rest of this entry is retained for the diagnosis pattern (a gate
> asking the wrong question, with a message that invites a rollback) and for
> reading deploy logs from before the fix.

**2026-07-26** — `make deploy` can fail post-deploy verification for a reason that
has nothing to do with the deploy, and the message actively invites a wrong fix.

**Symptom** (deploy otherwise fully green):
```
✅ Layer 2 (JS syntax): no errors
✅ Layer 3 (Puppeteer): 10 passed, 0 failed
✅ Dashboard synced (https://physproof.thisness.us)
✅ Pushed 663 session journals
⚠ Verification failed for session 738 (HTTP 404) — retrying...
❌ Session 738 NOT on dashboard after retry (HTTP 404)
❌ Layer 4 (API): /api/session/738 → HTTP 404
-> ❌ POST-DEPLOY VERIFICATION FAILED
   The site may be broken. Check https://physproof.thisness.us/ immediately.
   To rollback: git stash dashboard changes, rebuild, redeploy.
make: *** [Makefile:701: deploy] Error 2
```

**Cause: a race, not a break.** Layer 4 asserts that the CURRENT session number
(`.session-number`) has a journal live at `/api/session/N`. When a session is
still in flight — e.g. the autonomous loop mid-iteration — `JOURNAL/session-N.md`
does not exist yet, so nothing was pushed and the GET 404s. The deploy itself
succeeded.

**Confirmation:** re-running `push-dashboard.sh` minutes later pushed **664**
journals (was 663) and printed `✅ Verified: session 738 present on dashboard`.
Site health was fine throughout — `/`, `/api/state`, `/api/session/738`,
`/api/heartbeats` all 200.

**How to apply:** do NOT rollback on this signature alone. Distinguish first:
a real breakage fails Layer 2/3 (JS syntax / Puppeteer) or makes `/` non-200.
If Layers 1–3 are green and ONLY Layer 4's session-N journal 404s, check whether
session N is still running (`pgrep -f session-loop`, tail `JOURNAL/activity.log`,
`ls JOURNAL/session-N.md`). Re-run `push-dashboard.sh` once the journal exists.
Note the non-zero make exit code means any script chaining on `make deploy`
success will also see a false failure. See [[project_dashboard_payload_cap]],
[[project_concurrent_committer_main]].
