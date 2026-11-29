---
name: project_session_svg_pipeline_gap
description: "s613 — per-session SVG is hand-authored; the gate only caught BROKEN svgs, never MISSING ones (fixed)"
metadata: 
  node_type: memory
  type: project
  originSessionId: 089a905b-0806-4f35-9e76-564d506aa109
---

**s613** — audit of "why latest journals lack graphics." Root cause, two layers:

1. **Generation is fully manual.** Each `JOURNAL/session-NNN.svg` is hand-composed by Claude (Write tool) at close-out. No generator since s309 — `scripts/generate-session-svg.py` is archived and exits nonzero. So if the step is skipped, the file just never exists.
2. **The "SVG-gate" only validated quality, not presence.** `scripts/session-loop.sh` (~L413-430) and `scripts/end-session.sh` (~L793-828) both ran `smoke-session-svg.py --strict` for text-overlap/font-floor *only when the file existed* (`if [ -f ]` with no else / warn-only). A totally MISSING svg passed silently. That's how s610 + s611 shipped journals with no paired svg while s607/s609 said "SVG clean." The gate's own comment shows it was built (2026-04-29) to stop s340-357 from shipping *overlapping* svgs — absence was never anticipated.

**Fix (s613, already in main via a concurrent `session update` commit):** both scripts now BLOCK on a missing svg (loop gate `exit 1`; end-session sets `SVG_MISSING=1` → Phase-D guard skips commit+push), modeled on the phantom/vacuous guards, with `ALLOW_MISSING_SVG=1` override.

**How to apply / backfill:** `scripts/backfill-session-svgs.sh` lists missing ones. Hand-author the protocol floor = grad + intuitive desktop + a mobile twin of each (`session-NNN.svg` = grad/default, `.intuitive.svg`, `.mobile.svg`, `.intuitive.mobile.svg`). Validate with `python3 scripts/smoke-session-svg.py --strict <files>` — gating findings on a 900×300 canvas are **TEXT-OVERLAP** and **FONT<8**; band-gutter is advisory (avoid baselines in 50-60/225-235/278-285 anyway). Mobile twins (viewBox ≤480w) are checked for effective px ≥8 at the 360 column → use font-size ≥ ~12 (body ≥14). Session svgs surface on the dashboard via `push-dashboard.sh` journal-push (needs `PHYSPROOF_DASH_URL` + `PHYSPROOF_SYNC_KEY` from `.env`; verify live via GET `/api/session/N` with `X-Sync-Key` header → `svg` + `svg_variants`). See [[feedback_svg]], [[project_svg_overhaul_trilevel]], [[feedback_no_session_svg_insight]], [[reference_claude_nature]].

## Former index line (preserved verbatim at the s646 trim)

- [project_session_svg_pipeline_gap.md](project_session_svg_pipeline_gap.md) — **s613** — per-session SVG is hand-authored (no generator since s309); the loop/end SVG-gate only blocked BROKEN svgs, never MISSING ones → s610/s611 shipped graphic-less. FIXED (both block on absence, ALLOW_MISSING_SVG override). Backfill floor + smoke `--strict` gating rules + `/api/session/N` verify
