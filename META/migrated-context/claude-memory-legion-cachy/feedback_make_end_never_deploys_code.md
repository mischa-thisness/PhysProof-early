---
name: make_end_never_deploys_code
description: "s889 — `make end` rewrites dashboard/src/html/glossary.js and pushes it to git, but its Phase E is a DATA sync only; the live glossary serves last session's counts until `make deploy` runs by hand"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: d9b72bab-3a84-44b4-a8b2-387bc9f6de8d
  modified: 2026-08-30T22:11:39.417Z
---

**s889 — the live glossary was 47 experiments behind the repository.**

`scripts/end-session.sh:860` deliberately runs
`update-doc-state.py dashboard/src/html/glossary.js`, refreshing AUTO-STATE
counts inside a dashboard **source** file (the reason is at :856 — the
pre-commit hook runs `check-dashboard-build.sh` *before* `doc-freshness-guard.sh`,
so rewriting a dashboard source in that guard would land after its own
validation). The refreshed file is committed and pushed to git.

But `make end`'s Phase E runs only `push-dashboard.sh`, which syncs **data**.
It does not rebuild or upload the dashboard JS — grep `make deploy|deploy.sh`
over `end-session.sh` returns nothing. So the live `/glossary` keeps serving
the previously built bundle. At s889 that was `235 experiments / 68 files /
231 pass / 4 fail` against a true `282 / 76 / 277 / 5`, on a public page, until
a manual `make deploy` was run during close-out verification.

**Why it stays hidden:** the autonomous loop's `loop_publish` runs `make deploy`
every iteration (directive s615), so the drift never bites there. It bites the
manual `make session` → `make end` cycle — the one a human-driven session uses.
Filed as `prop-2026-08-30-004`.

**How to apply.** After any close-out, run
`git diff --name-only <session-base>..HEAD | grep -E '^dashboard|wrangler|worker'`.
A non-empty result means the live site is stale and needs `make deploy`, not
just the `push-dashboard.sh` that `make end` already ran. Then verify against
the page itself, not the repo — `curl -s <url>/glossary | grep -oE '[0-9]+ pass / [0-9]+ fail'`.

**Two traps met while verifying this, both worth repeating.** (1) I first
asserted "no dashboard code changed this session" from memory and was wrong;
the one-line `git diff --name-only | grep '^dashboard'` is the check, and it
costs nothing. (2) Reading `/api/heartbeats` I guessed the JSON key, got
`count: 0`, and nearly reported a sync failure — the real key is `entries`, and
the payload was perfect. That is [[print_json_keys_first]] a second time: dump
the keys before querying a live endpoint, especially before declaring an
outage. Related: [[dashboard_guide_essential]], [[auto_deploy_on_smoke]],
[[closeout_guard_drops_new_files]].
