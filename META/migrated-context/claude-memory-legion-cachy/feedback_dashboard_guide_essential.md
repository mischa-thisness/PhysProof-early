---
name: Dashboard Guide is essential — read every session
description: docs/DASHBOARD-GUIDE.md is essential reading at session start for any dashboard/emit/sync work — contains emit protocol, event types, API endpoints, deploy procedure
type: feedback
originSessionId: 975c36dd-0832-4ed1-98e8-310fdf2954b0
---
`docs/DASHBOARD-GUIDE.md` is not optional reference material — it's an evolving essential document that defines how the project breathes publicly. Treat it with the same weight as CLAUDE.md.

**Why:** Sessions 163 and 172 both failed to emit any live feed events because DASHBOARD-GUIDE.md was never read. The live feed — proved events, struggles, patterns, insights — is the project's public face. A session without emits is a silent session, invisible to anyone watching the dashboard.

**How to apply:**
1. **Read DASHBOARD-GUIDE.md at session start** if the session involves dashboard, emit, or sync work — before picking proof targets, before any code work.
2. **Emit immediately when something happens** — don't batch, don't wait for session end. Proved a sorry? Emit `proved` now. Hit a wall? Emit `struggle`. Found a pattern? Emit `pattern`.
3. **Follow the emission protocol** (17 event types, signal-ratio scored — see DASHBOARD-GUIDE.md for the live targets).
4. **Never skip close-out** — journal + `make end` is non-negotiable.
5. **Core commands:** `./scripts/emit.sh <type> <target> "<message>"` to emit, `bash scripts/push-dashboard.sh` to sync data, `make deploy` (NOT `wrangler deploy`) for code.

## Former index line (preserved verbatim at the s646 trim)

- [feedback_dashboard_guide_essential.md](feedback_dashboard_guide_essential.md) — DASHBOARD-GUIDE.md essential: read every session for dashboard/emit/sync work, emit events throughout, never skip close-out
