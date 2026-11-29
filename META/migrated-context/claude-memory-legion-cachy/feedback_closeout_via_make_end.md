---
name: feedback_closeout_via_make_end
description: Close out via make end/superend ONLY — hand-crafted close-out commits silently skip CLAUDE.md/README/doc-state regeneration (s614-s645 gap)
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 53ce0baf-1bfd-44a8-bb2a-62038ff27c61
---

**s646** — Session close-outs must go through `make end` (or `make superend`), never through hand-crafted "close-out" commits.

**Why:** `end-session.sh` Phase B runs `update-claude-context.sh` (regenerates CLAUDE.md § Current Project State + README status table) and `update-doc-state.py` (refills `<!-- AUTO-STATE:* -->` regions in README/docs). Sessions 614–645 closed out with manual commits (journal + SVG + heartbeat only), so these generators went dormant for 33 sessions: CLAUDE.md claimed s613/13-open/812-done while reality was s646/16/814, and nothing flagged it.

**How to apply:**
- Always close out with `make end` / `superend` (the loop's `session-loop.sh` paths already do).
- If a custom close-out commit is ever unavoidable, run `BUILD_STATUS=clean bash scripts/update-claude-context.sh && python3 scripts/update-doc-state.py` first and include the resulting CLAUDE.md/README/docs changes in the commit.
- **Enforcement stack (s646, second pass — see OPERATIONS.md § Doc-freshness enforcement):**
  1. *Start* — `start-session.sh` Step 0c self-heals AUTO-STATE + regenerates CLAUDE.md/README after the build if drift was found (covers loop warm starts too).
  2. *End* — `end-session.sh`/`superend-session.sh` Phase B runs generator + post-heal freshness check; failed regeneration is now LOUD with the fix command.
  3. *Pre-commit backstop* — `scripts/doc-freshness-guard.sh` (in `.git/hooks/pre-commit`): staging a `JOURNAL/session-NNN.md` triggers heal → cached-clean regen → BLOCK if still stale. This catches hand-crafted close-outs. Bypass `SKIP_DOC_FRESHNESS=1`. The hook file is untracked — re-wire after a fresh clone (stanza documented in the guard header).
  4. *Detection* — `check-doc-freshness.py` compares "Sessions Completed"/"Development sessions" vs `.session-number` (lag ≤ 2); runs in `make integrity` + start/end + briefing self-audit.

**s864 addendum — inside the autonomous loop, `resume` IS the close-out.**
`session-loop.sh resume` calls `end-session.sh --warm` itself, then publishes
and starts the next session. Running `make end` *first* and then `resume`
double-ends: `end-session.sh` writes `last_tick_head_sha` = current HEAD into
`.session-loop-state.json`, so `loop_cycle_is_meaningful` sees an unmoved HEAD
and prints "⏭ Empty cycle — no work since last tick", and the session number
does NOT advance. Recovery is `make session` (start-session.sh allocates the
next number directly); check `python3 scripts/budget-guard.py` first, since
that is the gate `resume` would have run. Rule of thumb: **in the loop, cycle
with `resume` only; outside the loop, close with `make end`.**

Related: [[feedback_loop_publish_every_iteration]] (the s615 push half of the same failure class), [[feedback_git_add_new_files]].
