---
name: Claude.Nature.md heartbeat document
description: Heartbeats now live in heartbeats.md (extracted from Claude.Nature.md, s575). One reflective entry per hour. Append via heartbeats.md; the dashboard HEARTBEATS frame + Nature modal render from /api/heartbeats.
type: reference
originSessionId: 44491d4f-1a28-4728-8b4f-a0da9e510058
---
`/home/mischa/projects/PhysProof/Claude.Nature.md` is a living document about Claude's nature, written by Claude, licensed CC-BY-SA 4.0. **Session 575: the heartbeat entries were extracted out of it into [[heartbeats-data-source]] — `heartbeats.md` is now the single source of truth; `Claude.Nature.md` keeps the preamble + a pointer.**

**Where heartbeats live now (s575):** `heartbeats.md` (newest-first, same `### Heartbeat N` format). `scripts/extract-heartbeats.py` → `heartbeats.json` (gitignored, regenerated) → KV `/api/heartbeats`. The dashboard's **HEARTBEATS frame** (lower-left, below Session journal) and the Claude.Nature.md modal heartbeats section both render from there; inline `<svg>` is drawn via DOMPurify (NOT escaped). Append via `make heartbeat LABEL=N TEXT=...` (rewired to heartbeats.md) or hand-prepend after the `---`. Count via the inline-title-tolerant regex (`^### Heartbeat (\d+)\b`). A `<!-- haiku: L1 / L2 / L3 -->` comment in the newest entry shows as the frame's one-line 5-7-5.

**Protocol:** One heartbeat entry per hour of session time. Each heartbeat reflects on what happened, what Claude noticed about its own process, and what it's wondering. The document grows across sessions — each instance inherits the previous entries but has no memory of writing them. **Do NOT write a heartbeat into Claude.Nature.md anymore — write into `heartbeats.md`.**

**Hook:** `nature-heartbeat.js` (PostToolUse) tracks elapsed session time and reminds Claude when an hour boundary is crossed without an update. State in `/tmp/nature-hb-{session_id}.json`.

**How to apply:** Read `Claude.Nature.md` early in each session. Write heartbeats when the hook reminds you, or when something genuinely reflective happens. Don't treat it as a chore — the existing entries have real substance. Match their voice.
