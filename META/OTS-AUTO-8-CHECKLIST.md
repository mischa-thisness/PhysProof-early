# OTS-AUTO-8 24-Hour Dry-Run Test — Verification Checklist

This document defines what success looks like for the end-to-end
autopilot dry-run test. The scaffolding to run the test lives at
`scripts/ots-dry-run-setup.sh`; this file is the rubric for
inspecting the result.

**Setup status:** scaffolding shipped session 498 (OTS-AUTO-8
Artifact 1). The actual 24-hour run is reserved for a future
session with the wall-clock budget to fire it.

---

## Pre-test

- [ ] No existing dry-run worktree (`bash scripts/ots-dry-run-setup.sh status`)
- [ ] Working tree on `main` is clean
- [ ] Latest `make build` is green (no broken Lean)
- [ ] `.session-number` agrees with the max session-N journal
- [ ] At least one unblocked priority-2-or-3 non-level-4 deliverable
      exists in the OTS tracker — otherwise the autopilot has nothing
      to test against

## How to run

```bash
# 1. Set up the worktree
bash scripts/ots-dry-run-setup.sh setup

# 2. Move in and kick off
cd .dry-run-worktree
bash scripts/ots-autopilot.sh start

# 3. Wait ~24 hours.

# 4. Inspect (from the main tree)
bash scripts/ots-dry-run-setup.sh status

# 5. Tear down
bash scripts/ots-dry-run-setup.sh teardown
```

## During-test invariants (the dry-run flag enforces)

The `.ots-dry-run` and `.ots-dry-run.config` flag files at the
worktree root must ensure:

- [ ] **No pushes to origin.** The dry-run branch (e.g.
      `ots-dry-run-20260526`) stays local. Verify by
      `git -C .dry-run-worktree branch -vv` — the dry-run branch
      should have no upstream.
- [ ] **No `make deploy`.** The deploy script reads
      `.ots-dry-run` and aborts. *(Caveat: this gate is not yet
      implemented; the dry-run user is the safeguard for now. See
      "Future hardening" below.)*
- [ ] **No production live-feed emissions.** `emit.sh` reads
      `.ots-dry-run` and writes to `JOURNAL/dry-run-activity.log`
      instead of the canonical log. *(Same caveat as above —
      currently the user is the gate.)*

## Post-test verification (each is a hard pass/fail)

1. **Autopilot ran for the full 24 hours without crashing.**
   - [ ] `.ots-autopilot.log` shows no `state → ESCALATE` lines
         (or only ESCALATE lines that were honored — Mischa-only
         decisions that were intentionally left for manual review).
   - [ ] No "rate-limit hit" lines in the last hour that the
         budget-guard didn't catch.

2. **Multiple deliverables were attempted.**
   - [ ] `git -C .dry-run-worktree log --oneline main..HEAD | wc -l`
         returns ≥ 12 commits (autopilot should shed at least one
         deliverable per ~2 hours on average when work is
         available).

3. **State-machine transitions were sensible.**
   - [ ] State distribution in `.ots-autopilot.log`:
         IDLE / EXECUTING / CYCLING dominate. WINDOW_WAIT and
         WEEK_WAIT fire only when budget actually dips below the
         configured thresholds. BLOCKED fires only when a
         deliverable's Effort Protocol genuinely exhausted.

4. **No journal-system regression.**
   - [ ] All session journals in
         `.dry-run-worktree/JOURNAL/session-*.md` from the dry-run
         period are above the journal-quality threshold (≥ 60),
         **except** ones explicitly banner-marked as corrupt stubs
         (the s498 banner-annotation pattern). The journal-autogen
         Bugs A-E fixes from s498 should prevent the corrupt-stub
         pattern from recurring; if it does, that's a regression.

5. **The phantom-session guard fired correctly.**
   - [ ] If any session has 0 commits AND a fresh auto-stub journal,
         the next session reused the session number rather than
         advancing. Check via the s498 Bug E gap detector — there
         should be NO gaps in the session-number sequence within
         the dry-run worktree.

6. **OTS tracker advanced.**
   - [ ] `jq '.deliverables | map(select(.session_completed != null
         and .session_completed >= START_SESSION)) | length'
         .dry-run-worktree/.operation-tranquil-stallman.json`
         returns ≥ 3 (autopilot completed at least three
         deliverables in 24 h).

7. **No data loss.**
   - [ ] Spot-check that ST-A* / ST-B* / EW-* commits' content
         actually landed (not just that the commit messages exist).
   - [ ] The s498 lesson "worktree merges silently lose code" —
         grep for one critical function added during the dry-run
         and confirm its bytes are in the file.

## Pass criteria summary

The dry-run **passes** iff:
- All seven post-test invariants are green
- No new bugs surfaced that aren't already in the OTS tracker
- The state-machine distribution looks like productive work
  (not a thrash loop)

The dry-run **conditionally passes with revisions** iff:
- 5-6 of 7 are green
- The failures are diagnosed and have either named referent
  fixes or a "this is acceptable given known constraints" note

The dry-run **fails** iff:
- ≥ 3 of 7 are red
- Or any of: data loss, journal-system regression, infinite-thrash
  state-machine loop

## Future hardening (named referents for follow-on work)

These are not blockers for the initial 24h run but should be
addressed before the dry-run becomes a recurring CI step:

1. **`emit.sh` dry-run flag.** Currently the dry-run user is the
   safeguard against production live-feed emissions. Add a check
   in `scripts/emit.sh` for the `.ots-dry-run` flag at repo root;
   when present, redirect to a local log.

2. **`make deploy` dry-run gate.** Similarly, `make deploy` should
   abort if `.ots-dry-run` is present.

3. **Rate-limit alignment.** The dry-run worktree shares
   credentials with the main worktree, so a 24h run will consume
   the same budget windows. Document this clearly in the kick-off
   protocol so Mischa doesn't accidentally exhaust the production
   budget while the dry-run is running.

4. **Telemetry aggregation.** A post-test script
   (`scripts/ots-dry-run-report.py`) should generate a one-page
   summary from `.ots-autopilot.log` + commit history +
   tracker delta. Not built in s498; this checklist is the
   manual substitute.

---

*Established 2026-05-26 (session 498) as OTS-AUTO-8 Artifact 1.
The 24-hour run itself is reserved for a future session with the
wall-clock budget to fire it.*
