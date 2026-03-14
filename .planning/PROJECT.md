# PhysProof Dashboard v2

## What This Is

A live, highly visual command center for the PhysProof Yang-Mills proof project. It presents Claude's intelligence as it works — proof attempts, strategy decisions, failure analysis, and accumulated lessons — through an academic-styled interface with real-time WebSocket updates, an animated D3 force-layout dependency graph, and full solver control. Accessible at `physproof.thisness.us/gsd`, running alongside the existing v1 dashboard.

## Core Value

Make Claude's theorem-proving intelligence visible and controllable in real time — every proof attempt, every failure, every breakthrough, streamed live to anyone watching.

## Requirements

### Validated

- ✓ Sorry database tracking (`.sorry-db` with status, strategy, kind per sorry) — existing
- ✓ Session journal system (`JOURNAL/session-NNN.md`) — existing
- ✓ Cloudflare Worker hosting at `physproof.thisness.us` — existing
- ✓ KV namespace `PHYSPROOF` for remote state — existing
- ✓ Sorry scanning pipeline (`scripts/sorry-scan.sh`) — existing
- ✓ Basic graph view of 55 nodes across 5 phases — existing v1
- ✓ Live event emission during sessions (`scripts/emit.sh`) — existing v1
- ✓ API endpoints for sync/state/events — existing v1

### Active

- [ ] Real-time WebSocket push via Durable Objects (replace polling/KV)
- [ ] Animated D3 force-layout dependency graph with smooth fill transitions and ripple effects on sorry resolution
- [ ] Live "Watch Claude Think" feed — proof attempts, tactic failures, session narrative
- [ ] Proof tree visualization — theorem → lemma → sorry dependency tree showing resolved branches
- [ ] Strategy selection display — why Claude chose this sorry, what approach it's trying
- [ ] Failure analysis view — dead ends, what didn't work and why
- [ ] Phase progress overview (Analysis → Geometry → Axioms → Free Field → Theorem)
- [ ] Solved proof showcase — before/after diff, natural language narrative, syntax-highlighted Lean4 code
- [ ] Lessons learned feed — accumulating insights discovered across sessions
- [ ] Build status display — lake build output, compilation progress, errors
- [ ] Full solver control — queue proof targets, pause/resume, steer strategy via KV queue
- [ ] Responsive layout — full experience on mobile and desktop
- [ ] Academic visual style — serious typography, paper-like palette, clean and precise
- [ ] Color-coded nodes — hollow→filled transition for sorry→proved, warm/cool status palette (red=sorry, green=proved, amber=in-progress)
- [ ] New event pipeline — redesigned data format replacing emit.sh, richer event types
- [ ] API token authentication for write/control operations (public read)

### Out of Scope

- Replacing v1 dashboard — v2 runs in parallel at `/gsd` route
- OAuth/SSO authentication — simple API token is sufficient
- Graph scaling beyond ~100 nodes — optimized for current 50-100 node scope
- Automated Claude session triggering — control sets priorities in KV, Claude reads on next session start

## Context

PhysProof is a Lean 4 library formalizing mathematical physics toward the Yang-Mills Mass Gap Millennium Prize Problem. The project has 35 Lean source files (~7100 lines), 169 open sorrys, and 4 proven theorems across 13 completed sessions. Development happens in Claude Code sessions where sorrys are attacked one-by-one.

The existing v1 dashboard (`dashboard/src/index.js`, 2728 lines) is a single Cloudflare Worker serving a graph view and live feed. It uses KV for state and HTTP polling for updates. v2 will be a major step up in visual fidelity, interactivity, and real-time capability.

The Lean build system (`lake build`, 8167 jobs) is the project's test suite — if it compiles, it's correct. Sorry entries are grouped by parent declaration in `.sorry-db` with metadata including description, difficulty, strategy, and references.

**Tech stack:**
- Frontend: Vanilla JS + D3.js force layout (no build step, runs in Worker)
- Backend: Cloudflare Worker + Durable Objects (WebSocket real-time)
- Storage: Cloudflare KV (`PHYSPROOF` namespace)
- Data pipeline: Redesigned event system replacing current `emit.sh`
- Deployment: `make deploy` via Cloudflare API + 1Password

## Constraints

- **Platform**: Must run as Cloudflare Worker — no separate hosting, no Node.js server
- **Full isolation**: Completely separate Worker from v1 dashboard — own KV namespace, own deploy, own data pipeline. Only shared artifact is the Lean source files in `PhysProof/`. Zero coupling to v1 code, scripts, or infrastructure.
- **No build step**: Vanilla JS + D3, inlined in Worker response (no bundler, no npm for frontend)
- **Cloudflare limits**: Workers have 128MB memory, 30s CPU time (50ms on free plan); Durable Objects for WebSocket state
- **Auth model**: API token in header for write ops; reads are public
- **Account**: Zone account `0e9177e2217d7e43ef702b28ef906314` (thisness.us), NOT wrangler OAuth account

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| D3 force layout over WebGL | ~55-100 nodes, SVG is sufficient and easier to style academically | — Pending |
| Durable Objects for WebSocket | KV polling is too slow for "watch Claude think" experience | — Pending |
| Academic visual style | Matches the mathematical seriousness of the project | — Pending |
| KV queue for solver control | Claude reads KV at session start; no need for direct webhook | — Pending |
| Vanilla JS, no framework | Runs directly in Worker response, no build step, matches v1 approach | — Pending |
| API token auth (not Cloudflare Access) | Simpler, sufficient for single-user control | — Pending |
| Separate Worker from v1 | Zero blast radius — v2 can break without affecting v1 journal/dashboard | — Pending |
| Own KV namespace | Full data isolation — own sorry scanner reads Lean files directly | — Pending |

---
*Last updated: 2026-03-14 after initialization*
