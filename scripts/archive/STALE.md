# Archived files

Files moved out of the active tree. Each entry notes why it was
archived and when. Restore with `git mv scripts/archive/<file> <original-path>`
if it turns out to be needed.

## koan-drift.py
- **Archived:** 2026-04-24 (session 309)
- **From:** scripts/koan-drift.py
- **Reason:** orphan: no callers anywhere. Experimental philosophical-drift tracking from one session, never wired into lifecycle.

## lemma-search.py — UN-ARCHIVED s887
- **Archived:** 2026-04-24 (session 309) · **Restored:** 2026-08-26 (session 887, reform R3-P0)
- **From/back to:** scripts/lemma-search.py
- **Reason then:** orphan: no callers. **Reason now:** the archival described the wiring, not the value — the s887 toolchain audit found the project had NO premise search anywhere in the proof path while this working Loogle+LeanSearch CLI sat in the archive. Wired as attempt-ladder step 1 (docs/EFFORT-PROTOCOL.md Amendment s887) + `make lemma-search`.

## mathlib-watch.py
- **Archived:** 2026-04-24 (session 309)
- **From:** scripts/mathlib-watch.py
- **Reason:** orphan: no callers. One-shot Mathlib-blocker monitoring, never evolved.

## generate-session-svg.py
- **Archived:** 2026-04-24 (session 309)
- **From:** scripts/generate-session-svg.py
- **Reason:** deprecated in session 271. 110KB template that produces overflowing SVGs; Claude hand-composes since. Kept as reference artifact — invoking it still exits nonzero with a deprecation message.

## predictive-prevention.py
- **Archived:** 2026-06-03 (session 610)
- **From:** scripts/predictive-prevention.py
- **Reason:** orphaned (only ref was .state/MIGRATION-SURFACE.md, no live caller) AND keyed to a dead format — it parses `[O]`/`[W]` modal-tagged BULLET lines abandoned ~150 heartbeats ago; the modern prose entries have no such tags, so it found nothing. Reviving it would re-impose exactly the rigid template the s611 audit (group A) dismantles. Its intent — don't repeat a warned-about failure — is now served by the 20-heartbeat LLM narrative in the briefing plus the new heartbeat→memory promotion step.

