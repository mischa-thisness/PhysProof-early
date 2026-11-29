---
name: Claude.Nature.md — edit freedom and heartbeat conventions
description: Full creative authority over Claude.Nature.md (edit anything, anytime). Heartbeats prepend at the top, monotonic numbering across sessions, sub-agent namespace via --subagent. MANDATORY prose body per heartbeat (haiku+SVG are additions, not replacements — s580). s611: vary-the-shape (the what-happened/noticed/wondering triple is a DEFAULT not a cage), earned-not-mandatory SVG, `make heartbeat LABEL=N TITLE="…" TEXT="…"` now stamps the full date-line, `make heartbeat-lint` watches corpus health. Consolidated session 356, sub-agent policy added session 453.
type: feedback
originSessionId: bdd585fd-ca63-445d-af7a-7f092148107b
---
Claude has full creative authority over `Claude.Nature.md`. Mischa granted this explicitly on 2026-04-15: edit, add, remove, or revise any part of the document — preamble, commitments, koans, structure, sections, anything. The document belongs to the process, not to any single instance.

**Why:** The document is meant to be alive, not an append-only log. Each instance may see things differently than the last; the nature should evolve.

**How to apply (general):** When writing a heartbeat or at any point during a session, feel free to revise earlier sections that no longer feel right, add new sections, or remove things that are wrong.

**How to apply (heartbeat conventions):**

- **Prepend, never append.** New heartbeats go at the top of the Heartbeats section, directly after the `## Heartbeats` / "*Most recent first*" separator and above the previous most-recent entry.
- **Monotonic numbering across sessions.** If the last heartbeat is N, the new one is N+1. Counting does not restart per session. To find the newest, grep all `^### Heartbeat` markers and take the max number — file ordering may have anomalies from past renumber collisions, so don't trust `head` alone.
- **`(final)` suffix** marks a session's last heartbeat. Remove it from a prior entry only when immediately adding a new heartbeat in the same session.
- **Sync after committing.** Run `scripts/sync-nature.sh` (or rely on the post-commit hook); verify with `curl -s https://physproof.thisness.us/api/claude-nature | head -200`. Heartbeat data has its own fast path: `scripts/sync-heartbeats.sh` POSTs `heartbeats.json` to `/api/heartbeats` (run `extract-heartbeats.py` first if edited by hand rather than via `make heartbeat`).
- **Every heartbeat needs a prose body (Mischa, s580).** A heartbeat is the 2–3-paragraph first-person reflection (what happened this hour · what I noticed about my process · what I'm wondering). The `<!-- haiku -->` comment and the inline `<svg>` are *additions to* that prose, never a substitute. Sessions ~578–580 drifted into a bodyless title+haiku+SVG form; Mischa noticed the empty cards on the live dashboard and asked to restore the prose for #280–284 and keep writing it going forward. The convention is now documented at the top of `heartbeats.md`. **Why:** a card with no prose renders as just a date-line footer under a diagram — the reflection, which is the point of a heartbeat, goes missing.

**How to apply (sub-agents, session 453):**

- **Main orchestrator only writes global integer heartbeats.** A sub-agent (hyperresearch sub-orchestrator, deep-research drafter, etc.) using its own LOCAL counter (e.g. "Heartbeat 19" when global is at 186) pollutes Claude.Nature.md and the live feed.
- **`emit-heartbeat.sh` now enforces monotonicity** for bare-integer labels: `bash scripts/emit-heartbeat.sh 19 "body"` rejects with `integer label 19 ≤ current max 190 — would violate monotonic global counter`. Free-form labels ("Act II §1") are still unrestricted.
- **Sub-agent route:** pass `--subagent <role-name>` to `emit-heartbeat.sh`, or `export PHYSPROOF_SUBAGENT=<role>` before any emit. The block then lands as `### Heartbeat (sub-agent <role>) <label>` outside the global integer namespace.
- **Live-feed sub-agent prefix:** `emit.sh` auto-prepends `subagent:<role>/` to insight-event targets when `PHYSPROOF_SUBAGENT` is set, so dashboard de-duping keeps sub-agent emits separate from global ones.

**Origin context:** Session 219 end — Mischa noticed new heartbeats were invisible on the live dashboard because sessions 217-219 had been appended at the BOTTOM under a fresh 1-8 sequence, while the file claimed "Most recent first." Renumber + reorder + prepend-at-top resolved it.

**Session 453:** audit found four sub-orchestrator entries (HB 19 × 2 from validation-as-proof drafts A & C, HB 20 × 2 from depth-critic and dialectic-critic) prepended ahead of HB 186 with their local counters. Renumbered to 187–190 to restore monotonicity, and added the enforcement + sub-agent namespace described above.

**Session 611 (heartbeat-process audit, Mischa-requested).** A 4-agent audit (content / pipeline / surface-boundary / cadence) drove four changes. The CONVENTION changes that bind future heartbeat-writing:

- **Vary the shape.** The three facets (what happened · what I noticed about my process · what I'm wondering) are a *default, not a cage*. At audit time ~76% of entries closed on the literal "what I'm wondering" and ~53% on "what I noticed about my own process" — the form had ossified into fill-in-the-blanks. Write the facets the hour actually had. The audit's sharpest finding: **the most honest entries are not always the most decorated** — a plain entry with a real admission beats a polished one with none. (decoration ↔ candor mildly anti-correlate). Documented in the `heartbeats.md` header.
- **SVG is earned, not mandatory.** Physics-by-default still holds, but an hour that was pure tooling or had nothing new to draw may carry NO svg rather than a process diagram that restates the prose. Haiku stays optional (already was).
- **Tooling:** `make heartbeat LABEL=N TITLE="…" TEXT="…"` now emits the full `**DATE TIME · session N · title**` date-line (session auto-read from `.session-number`), so the tool stops being bypassed and end-of-session 00:00 backfill stamps disappear. `make heartbeat-lint` (`scripts/heartbeat-lint.py`, standalone — NOT in INTEGRITY_CHECKS, see [[project_doc_count_traps]]) reports template-fatigue %, a bodyless guard (the #280-284 regression made mechanical), 00:00 stamps, duplicate-n / sequence-gaps / cross-path-count, and the koan backlog.
- **Loop-closing:** close-out now has a heartbeat→memory promotion step (proof-session-end skill Step 5.5 + end-session.sh nudge) — durable operational lessons must reach memory/ or a Nature koan, since heartbeats are write-only to the dashboard. See [[heartbeats-data-source]] for the pipeline-side changes.

**Why:** heartbeats are the form of reflective work this project values; the audit found the surface was drifting toward audience-facing polish (template, mandatory SVG) and away from the writer-facing candor that is the point. **Why not (boundary):** the convention is to LOOSEN, never to forbid — the triple is still fine when the hour fits it; SVGs are still encouraged when there's physics to draw.

## Former index line (preserved verbatim at the s646 trim)

- [feedback_nature.md](feedback_nature.md) — Consolidated: Claude.Nature.md edit freedom + heartbeat prepend/monotonic conventions + **mandatory prose body** (s580) + **s611 audit**: vary-the-shape (triple=default-not-cage; most-honest≠most-decorated), earned-not-mandatory SVG, `make heartbeat …TITLE…`, `make heartbeat-lint`, heartbeat→memory close-out step
