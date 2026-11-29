---
name: don't emit 900x300 session-end SVG via emit.sh insight
description: Session-end SVG belongs to JOURNAL/session-NNN.svg (journal panel). Don't also emit it via emit.sh insight — it duplicates in the activity feed.
type: feedback
originSessionId: 86b04902-5c44-4608-a9c0-ed3a48fe0407
---
Per CLAUDE.md "Three SVG moments": only briefing (900x70, session start) and
celebration (900x70, per proved theorem) SVGs are emitted via
`bash scripts/emit.sh insight ...`. The session-end SVG (900x300) goes to
`JOURNAL/session-NNN.svg` via the Write tool ONLY — the journal panel
renders it.

**Why:** Session 297 (2026-04-23) user flagged that the session-297 SVG
appeared twice on the dashboard — once in the journal panel (left) and
once in the activity feed (right) as an `insight session_297` event with
the full 900x300 SVG byte-for-byte. 15 of 17 historical
`insight session_NNN` events were the same duplication. A display-time
dedup was added in `dashboard/src/html/shell.js:formatEventMessage()`
(commit 4d2cd798) to collapse 900x300 session SVGs into a compact "see
journal panel" reference, but the real fix is to stop emitting them.

**How to apply:** At session end, `Write` the 900x300 SVG to
`JOURNAL/session-NNN.svg` and stop. Do NOT also `emit.sh insight
session_NNN "<svg viewBox='0 0 900 300' ...>"` — that creates the
duplicate. Briefing and celebration SVGs (both 900x70) still emit
through the feed as usual.

## Former index line (preserved verbatim at the s646 trim)

- [feedback_no_session_svg_insight.md](feedback_no_session_svg_insight.md) — Compose the 900x300 session-end SVG to JOURNAL/session-NNN.svg only — emitting via emit.sh insight would duplicate the journal panel
