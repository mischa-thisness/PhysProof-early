---
name: Auto-deploy on smoke test pass
description: If dashboard smoke test passes, always commit, push, and deploy to live dashboard
type: feedback
originSessionId: fb3b65a8-2521-40ce-92c1-444a2560e35a
---
If a dashboard smoke test passes, always commit, push, and deploy to the live dashboard automatically. Don't ask for confirmation.

**Why:** User wants dashboard changes to go live immediately once validated. Pausing to ask wastes time.

**How to apply:** After any dashboard code edit: `npm run build` → smoke test → if pass → commit + git push + `make deploy`. The `make deploy` command deploys the worker JS code to Cloudflare. Do NOT use `push-dashboard.sh` for code changes — that only syncs data (sorry-db, journals, etc.) to KV storage.

**s918 — exit 2 is not always a broken site.** `make deploy` exited 2 because one
KV put failed transiently (`paper:…/SuperconductorTest.lean`), even though all four
verification layers passed. Re-running it exited 0. Before reading exit 2 as
"deploy broken", read the failing line. If it is a single KV put and the layers are
green, retry once. Then read production back yourself (the papers API takes
`?path=`, not `?file=`). See [[make_end_never_deploys_code]].
