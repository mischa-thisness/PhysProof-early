---
name: make deploy vs push-dashboard.sh
description: Code changes need make deploy (worker upload), NOT push-dashboard.sh (data sync only)
type: feedback
originSessionId: fb3b65a8-2521-40ce-92c1-444a2560e35a
---
`push-dashboard.sh` and `make deploy` do completely different things:

- **`push-dashboard.sh`** — syncs DATA to KV (sorry-db, audit-db, journals, Claude.md). Does NOT touch the worker code. Changes to shell.js or any dashboard source will NOT go live.
- **`make deploy`** — builds dashboard, validates JS, deploys the WORKER CODE to Cloudflare, then syncs KV data. This is what makes code changes (HTML, JS, CSS) go live.

**Why:** Session 212 — edited shell.js (bird status + sr.ht positioning), ran push-dashboard.sh, user reported changes not live. push-dashboard.sh succeeded but only pushed data. Had to run `make deploy` to actually deploy the code changes.

**How to apply:** Any time dashboard source files are edited (shell.js, esbuild.config, etc.), ALWAYS use `make deploy` to get changes live. Reserve `push-dashboard.sh` for data-only syncs (e.g., after proving sorrys, updating journals).
