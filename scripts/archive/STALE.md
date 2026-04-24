# Archived files

Files moved out of the active tree. Each entry notes why it was
archived and when. Restore with `git mv scripts/archive/<file> <original-path>`
if it turns out to be needed.

## koan-drift.py
- **Archived:** 2026-04-24 (session 309)
- **From:** scripts/koan-drift.py
- **Reason:** orphan: no callers anywhere. Experimental philosophical-drift tracking from one session, never wired into lifecycle.

## lemma-search.py
- **Archived:** 2026-04-24 (session 309)
- **From:** scripts/lemma-search.py
- **Reason:** orphan: no callers. Self-contained lemma-discovery CLI, never invoked by any script/Makefile.

## mathlib-watch.py
- **Archived:** 2026-04-24 (session 309)
- **From:** scripts/mathlib-watch.py
- **Reason:** orphan: no callers. One-shot Mathlib-blocker monitoring, never evolved.

## generate-session-svg.py
- **Archived:** 2026-04-24 (session 309)
- **From:** scripts/generate-session-svg.py
- **Reason:** deprecated in session 271. 110KB template that produces overflowing SVGs; Claude hand-composes since. Kept as reference artifact — invoking it still exits nonzero with a deprecation message.

