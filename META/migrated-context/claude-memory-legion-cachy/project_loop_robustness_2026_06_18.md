---
name: project_loop_robustness_2026_06_18
description: 2026-06-18 — 7-agent loop-robustness audit + 18 fixes across 10 loop scripts; fail-closed holes / atomic state / anti-spin revived / SVG degrade-not-wedge
metadata: 
  node_type: memory
  type: project
  originSessionId: c9993f1a-85aa-483a-b60e-a1f2aafd1ace
---

**2026-06-18** — Ran a 7-agent read-only fragility audit of the autonomous
session loop, then implemented **18 fixes across 10 scripts** (inline,
sequential — NOT a parallel fan-out, because shared-file mutation would risk
the [[feedback_worktree_merge_code_loss]] code-loss). Report:
`META/loop-robustness-audit-2026-06-18.md`.

**Throughline:** the loop's "fail-closed" contract was partly fiction — many
guarantees were advisory banners a non-compacted agent must *read*. Fix
principle: convert advisory signals into exit codes the existing
`if ! end/start-session` guards check, or sticky sentinels the next briefing
surfaces.

**Highest-leverage fixes:**
- `end-session.sh`: `INTEGRITY_BLOCK`/`SVG_MISSING_BLOCK` now `exit 1` (were
  exit-0 while skipping the commit → loop published stale HEAD as "clean"). The
  2026-06-10 fail-closed audit only fixed the *crashing* case, not the
  *deliberately-blocking* one.
- `start-session.sh` composer crash → `.briefing-degraded` sentinel + exec-plan
  `degraded:true` stamp; resume stops fail-closed (was exit-0 → cycled on stale briefing).
- **Anti-spin revived:** `regime-detect._loop_consecutive_zero_commits()` read a
  field NOTHING wrote (dead LAND-redirect branch). Now written. **Design gotcha:
  `write_loop_state` is called ~2×/cycle with DIFFERENT iteration numbers**, so the
  streak is owned once-per-iteration by the resume branch (`update_zero_commit_streak`),
  and `write_loop_state` only PRESERVES it — computing there double-counts.
- Atomic writes everywhere (tmp+os.replace): loop-state, briefing (+defer prev.md
  snapshot — was clobbering last-good at top of main()), validated sorry-db snapshot.
- `flock .session-loop.lock` (fd 8) — MUST close fd on daemon spawns (`8>&-`) or the
  lock is held for the daemon's lifetime ([[project_header_freshness_watchdog_2026_06_17]]
  start-daemons fd-9 gotcha).
- `smoke-session-svg.py`: PARSE-ERROR now blocking (unparseable shipped as clean).
- SVG gate **degrade-not-wedge** in the loop (`SVG_DEGRADE_AFTER`=3) — a cosmetic SVG
  defect no longer wedges an unattended loop forever.
- `end-session.sh:96` STILL had the `wc -l` count-vs-max bug ([[project_doc_count_traps]]
  469/470) that s470 purged elsewhere — fixed.
- F11 durability: `git rev-list @{u}..HEAD` divergence → sticky stuck + forced
  `backup-offsite --full` on persistent push fail; deploy gated on push.

**Deliberately NOT done — F17** (extend stub guard for auto-journals): REFUTED.
The `end-session.sh:1244` phantom guard already catches `Auto-generated: yes` via
3 signals. Recon worked from line 1196 in isolation. Verifying findings against real
code before editing caught this.

**Validation:** bash -n + py_compile clean; functional tests confirmed F4 (parse-error
blocks), F5 (regime reads the streak), streak round-trip + atomic-no-tmp-litter.
As of this note the 10 script files are NOT yet committed (held for review; many
foreign-modified files in tree → commit specific paths only, [[project_concurrent_committer_main]]).
