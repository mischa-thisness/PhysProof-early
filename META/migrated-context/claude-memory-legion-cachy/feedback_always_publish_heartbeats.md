---
name: feedback_always_publish_heartbeats
description: "Always compose AND publish heartbeats — never ask first, never treat as optional"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 089a905b-0806-4f35-9e76-564d506aa109
---

**s613** — Mischa: "always compose and publish heartbeats." This corrected me after I'd offered "say the word and I'll write it" — treating the heartbeat as opt-in. It is not opt-in.

**Why:** heartbeats are the project's standing hourly reflection cadence and part of its externally-visible reasoning trace (the dashboard Nature modal + HEARTBEATS frame render from them). Asking permission each time, or skipping when a turn was busy, breaks the cadence and the public record. "Publish" is part of writing it, not a second decision.

**How to apply:** at each heartbeat checkpoint and at session close, compose AND ship without asking:
`bash scripts/emit-heartbeat.sh <N> --title "…" --session <S> <<'EOF'` … `EOF` (next monotonic integer N; mandatory prose body; an SVG when the hour had something to draw — process diagram allowed for tooling/meta hours; haiku optional). Then **commit + push** (pathspec-scoped per [[project_concurrent_committer_main]]) so the post-commit hook syncs to `/api/heartbeats`. Verify live: GET `/api/heartbeats` → `latest_label` / `entries[0]`. Vary the shape (triple-paragraph is a default, not a cage; most-honest ≠ most-decorated). Now also written into `DIRECTIVES.md` § Heartbeats. See [[feedback_nature]], [[heartbeats-data-source]], [[reference_claude_nature]].

## Former index line (preserved verbatim at the s646 trim)

- [feedback_always_publish_heartbeats.md](feedback_always_publish_heartbeats.md) — **s613** — ALWAYS compose AND publish heartbeats; never ask first, never treat as optional. emit-heartbeat.sh → commit+push → /api/heartbeats. Now in DIRECTIVES.md § Heartbeats
