---
name: emit_needs_plg_always
description: "s848 — every cognitive emit.sh event (insight/explain/discovery/proved/...) REQUIRES a plain-language gloss; the schema warns but does not block, so the omission lands in the feed"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 0c4da233-fd8e-4d65-8b41-809db4e3e71a
  modified: 2026-08-17T01:25:18.573Z
---

**s848** (2026-08-16) — `scripts/emit.sh` fired `SCHEMA_WARN: no plain-language
analogy` TWICE in one conversation (an `insight` during the objectivity-paper
V1.0 turn, then a `discovery` during session 848) because I composed the
message without the PLG. The warning is non-blocking, so the non-compliant
event still lands in the live feed and counts against PLG coverage.

**Why:** the Plain-Language Gloss is a hard 100%-coverage surface
(`docs/PLAIN-LANGUAGE-PROTOCOL.md`, `scripts/plg_lib.py`); the honesty valve
is the confidence rating, not skipping the analogy. A warned event cannot be
edited afterward — the log is append-only — so the omission is permanent.

**How to apply:** compose EVERY cognitive event (`strategy`, `discovery`,
`proved`, `insight`, `explain`, `pattern`, `counterexample`, ...) with the
inline form `"<formal content> || <everyday analogy>" --plg-conf N` (or
`--plg "<analogy>" --plg-conf N`). Rate honestly — a weak analogy scored low
with a breaks-note beats a skipped one. Telemetry/lifecycle events
(`session_start`, `--stats`) do not need it.

**s849 addendum — the flag must be OUTSIDE the quotes.** Three events landed
with `SCHEMA_WARN: confidence rating missing` because the message was written
as `"<formal> || <analogy> --plg-conf 78"` — the closing quote after the flag
made `--plg-conf 78` part of MESSAGE, so emit.sh's flag scan (which starts at
$4/$5) never saw it. Correct shape:
`./scripts/emit.sh proved T "<formal> || <analogy>" --plg-conf 78`.
Quick self-check: the last three tokens of the command line must be
`" --plg-conf N` with the quote BEFORE the flag.

**s849, same session, repeated TWICE more after writing the note above.** The
habit beats the note. The form that cannot slip:
```
MSG='<formal> || <analogy>'
./scripts/emit.sh TYPE "TARGET" "$MSG" --plg-conf N
```
Compose the message into a shell variable FIRST; the flags then sit visibly
outside any quotes. Use this form every time; do not inline the message.

Related: [[plain_language_gloss]], [[emit_protocol]]

**s904 recurrence (2026-09-17).** Five `discovery` events in the first 30
minutes landed without a gloss before the first `SCHEMA_WARN` was read; the
session's PLG gate reads 11/16 and cannot be repaired (append-only log). The
gap is always the SAME window: the first cognitive emits of a session, written
before the warning has fired once. Fix that survives: the FIRST emit of every
session is composed with the `MSG='… || …'` form — treat the session_start
emit as the rehearsal, not the first discovery.

**s912 — enforced by a hook now, because the note kept not firing.** Recurred
again in s911 (two glossless events in the first minutes, note in context).
`.claude/hooks/plg-emit-guard.sh` (PreToolUse on Bash, registered in
`.claude/settings.json`, force-tracked since `.claude/` is gitignored) blocks
any typed `emit.sh` call of proved/milestone/discovery/insight/connection/
counterexample (or aha/think) lacking `--plg-conf N`; SVG figures exempt;
bypass `PHYSPROOF_PLG_GUARD=0`. Verified live. The general lesson: when a
memory note about a use-time reflex has failed twice, replace it with a
use-time check rather than rewording the note.
