# F3 — LANDING AND AFTER — review report (appended as work proceeds)

Reviewer: Claude Fable 5.1 subagent, 2026-10-05, read-only. No lake/lean, no network, no repo script run.

## Checkpoint 1 (09:45 MDT) — state of the two checkouts, MEASURED

- main: HEAD fa82c1040 on main, 55 dirty tracked (all `:100644 100644 M`, no deletions/type changes, no names with spaces), list == main-checkout-dirty-files.txt, 0 staged, 13 untracked entries.
- worktree: MERGE_HEAD currently lists ONLY 39e63df19 (d9a7e1e9b not yet added). Index vs fa82c1040: 919 A + 124 M, 0 D, 0 R.
- in-the-way simulation with the staged tree: untracked-in-the-way = the two session-913 svg only (moved by step 2 first); dirty-in-the-way = 48 (46 static + activity.log + .session-number); no dir/file collisions; 7 dirty paths untouched by the merge.
- non-R2 static paths (README.md, ROADMAP.md, docs/ARCHITECTURE.md, AUDIT-PROTOCOL.md, PITCHES.md, STRATEGY.md): local diffs are AUTO-STATE marker values only (session 912->913, lean-files 447->448, lean-loc, reference/narrative-files). Nothing hand-written.
- snapshot-main.json: activity.log prefix sha still matches (37 lines appended since); only .daemon-registry.json and .emit-stats-done changed (runtime). Staged log size 1674115 == THEIRS2 852178 + local block (1564368-742431): --merge-ref check holds after the 64-line reorder (size-preserving).

## BLOCKER found live at 09:39:48 — daemons were hijacked into the worktree

- `pgrep`: main's daemons 7194 (emit-sysmetrics) and 7214 (push-inverter) are GONE. Running instead: pid 514430 `python3 /home/mischa/projects/.physproof-merge-s913/scripts/emit-sysmetrics.py --interval 30` (started 09:39:48, parent systemd --user). No push-inverter process at all.
- Cause (MEASURED): worktree `.daemon-watchdog-stamp` mtime 09:39:48.07 -> a Claude Stop hook (.claude/hooks/ensure-daemons.sh, `cd $(git rev-parse --show-toplevel)`) of a session whose cwd is the worktree ran scripts/daemon-watchdog.sh there; the worktree's .emit-stats-done (09:25:55) was >300 s old; start-daemons.sh judged health by the WORKTREE's registry heartbeat (stale), killed main's two daemons, started sysmetrics from the worktree; inverter not restarted (worktree has no .env).
- Effects: worktree now has ` M .daemon-registry.json`, ` M .sysmetrics.lock` (unstaged); merged emit.sh in the worktree redirects PROJECT_DIR to the canonical checkout, so the worktree daemon appends to main's activity.log and publishes with main's .env — merged code is already live for telemetry; main's .emit-stats-done stays fresh so main's timer watchdog sees "healthy" until the inverter heartbeat goes stale, then kills the worktree daemon and restarts main's; the next Stop hook in the worktree flips it back (worktree's .emit-stats-done can never be fresh because emit.sh touches main's).
- 09:45:29 re-check: daemons are back under main (pids 521618 emit-sysmetrics, 521638 push-inverter) — the kill/restart ping-pong between the two checkouts is MEASURED in both directions within six minutes.

## Defects (D1..D12) — fixes; LAND.sh fixes are in LAND.sh.patch / LAND.patched.sh (bash -n clean, NOT executed)

D1 BLOCKER (procedure) — Stop hooks of sessions working in the merge worktree hijack the daemons (above).
  Fix before M: `touch -d 2037-01-01 /home/mischa/projects/.physproof-merge-s913/.daemon-watchdog-stamp` (ignored file; ensure-daemons.sh then exits at its 120 s throttle);
  `pgrep -af 'physproof-merge-s913/scripts/(emit-sysmetrics|push-inverter)'` -> kill any; `git -C WT checkout -- .daemon-registry.json .sysmetrics.lock`; `bash /home/mischa/projects/PhysProof/scripts/start-daemons.sh`; confirm `git -C WT status --porcelain --untracked-files=no` is empty before F and before land (the patched LAND.sh refuses otherwise).
  Follow-up (separate commit, not this merge): .claude/hooks/ensure-daemons.sh line 16 should cd to the canonical checkout (`cd "$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"`).
D2 MAJOR — MERGE_HEAD holds only 39e63df19 and LAND.sh never checks the codex parent. A plain `git commit` now gives a two-parent M and LAND would land it. Fix: `git -C WT rev-parse d9a7e1e9b >> "$(git -C WT rev-parse --git-dir)/MERGE_HEAD"` before committing (MEASURED in a scratch repo: yields three parents; MERGE_MODE is no-ff so no parent reduction; the three tips are pairwise non-ancestors); after: `git log -1 --format=%P` must print three shas; patch adds EXPECT_CODEX ancestor check.
D3 MAJOR — no remote freshness check anywhere. Local sourcehut/main was last fetched 2026-10-04 17:41 (FETCH_HEAD mtime). If the Mac seat pushed since (e.g. opened ITS session 917), M is built on a stale tip: origin push succeeds, sourcehut push is rejected (pipefail + set -e stop the script after origin is already updated), and the number 917 collides. Fix: before committing M: `git ls-remote sourcehut refs/heads/main` must be 39e63df195091d87b8829e7a62c4c1ccb5e77f15 and `git ls-remote origin refs/heads/main` fa82c1040...; patched push() checks both before pushing either, pushes sourcehut first, and hard-verifies tips.
D4 MAJOR — land resets 46 dirty copies without re-verifying they are the bytes the merge folded in. A write to .sorry-db / .proof-kind-history.jsonl / .retrospective.json / .proof-metrics-db / .process-experiments.jsonl after the 09:25:55 snapshot would be discarded from the tree (kept only in the tar). Today: unchanged (MEASURED, only 2 runtime files differ). Fix: patched land runs `apply.py --main MAIN --verify-snapshot SNAP` first and stops before touching anything.
D5 MAJOR — lock taken AFTER `git checkout HEAD -- <static>`: `die "could not take lock"` (line 80) leaves 46 files reset and not restored. Fix: lock (and a quiet-window wait) moved before the reset.
D6 MAJOR — nightly backup stops entirely after landing: staged backup-offsite.sh on this seat resolves PLANS_FILES=~/.claude/projects/-home-mischa-projects-PhysProof/backup-plans.list (missing; no .claude/plans in the checkout) -> preflight_light returns 1 -> set -e -> exit 1 BEFORE memory copy, docs sync and the weekly bundle. The weekly bundle stamp is 6.72 days old (1790634269), so the 00:46 run tonight is the one that would have made the next off-machine bundle. Fix (owner, outside the repo, before tonight): either create that manifest with this project's plan file names from ~/.claude/plans (4 files there), or keep the old behaviour with a unit drop-in: `systemctl --user edit physproof-backup.service` -> `[Service]` `Environment=PHYSPROOF_BACKUP_PLANS_DIR=/home/mischa/.claude/plans`. Also changed: memory now goes to gdrive:PhysProof-Backup/memory/-home-mischa-projects-PhysProof (new subfolder), and the script no longer auto-commits the memory/plans repos.
D7 MINOR — line 50 tar: GNU tar exits 1 when activity.log grows while read -> set -e abort with BK already created (re-run then refuses on "BK exists"). Fix in patch (tolerate exit 1, count check, core.quotepath=off).
D8 MINOR — line 96 omits `--main "$MAIN"`: apply.py's git calls go to the real checkout in a rehearsal. Header mentions a non-existent SKIP_LOCK. Fixed in patch.
D9 MINOR — unserialized appender window: an emit waiting >5 s appends without the lock; before git's check -> refusal (handled by restore); between git's check and its write of JOURNAL/activity.log -> the line is silently lost; after -> out of order before the tail. Patch: wait for 3-20 s after the last append (bursts are ~65 s apart, MEASURED 12 bursts in 13 min), print the locked-section duration, and cmp the landed log against the merge blob. BK must be on MAIN's filesystem (rename atomicity) — patch checks.
D10 MINOR — oleans has no guard against uncommitted Lean changes, a stale worktree build, or a running lake. Patch adds three checks. 46 of 450 ir/*.setup.json will carry worktree paths after the copy (Lake rewrites them when it builds a module; not part of the trace hash).
D11 MINOR — `.session-number` reads 916 from git's write until line 95 (order of a second). A non-metrics event emitted in that window would be archived create-only under JOURNAL/events/916/ (the Mac seat's closed session). Mitigation: peer session quiet; afterwards `git -C MAIN status --porcelain JOURNAL/events` must show nothing under 916/.
D12 MINOR — a false `[09:34:24] build | / | 1 error(s): ` line (main's activity.log line 7546, after the snapshot, so it is carried by the tail and was sent to the live feed). Source INFERRED: .claude/hooks/auto-emit-build.sh fires on any Bash command whose TEXT contains "lake build" and greps its output. During landing, do not put that phrase in commands (e.g. when tailing post-landing-build.out): after landing each such event is also archived under JOURNAL/events/917/.

## Checked and sound (MEASURED unless marked)

- land preconditions, backup coverage (55 M-type files, no deletions/type changes/odd names), art move, in-the-way computation against the staged tree, no dir/file or new case collisions (META/s912-unbounded-scope/PLAN.md vs plan.md exists on all three parents already).
- git behaviour in a scratch repo: ff proceeds with dirty tracked files moved away and leaves unrelated dirty files; an untracked blocker or a fragment at the absent path refuses with exit 1 and changes nothing; diff-tree on a 3-parent merge prints nothing.
- restore path is complete for a refusal (session number, log + fragment, 46 static from the tar); idempotence: a second run stops at the HEAD check; after a refusal it stops at "BK exists".
- --tail-since / --merge-ref: prefix sha of main's log matches the snapshot; committed size 1674115 == implied size; the 64-line reorder is size-preserving and does not touch main's file.
- emit lock: main's current emit.sh takes flock -w 5 on .activity-log.lock for every append and appends unserialized on timeout; opens the log per line.
- pre-commit at M (index exported to a scratch dir outside the worktrees): update-doc-state.py --dry-run "No AUTO-STATE markers needed updating"; check-doc-freshness.py passes for the 22 docs and the 3 dashboard files; closeout guard: 0 scratch modules, 0 source-less artifacts (replicated), stamp 08:24 newer than every Lean source (WARN-only leg anyway); sorry-db guard exits 0 (.sorry-db staged); bound-widening: no PhysProof/Validation file changed; dashboard gate will really run node + `npm run build` (node_modules symlink present). F stages two JSON files: no journal, no dashboard/src -> only gitleaks + bound check run.
- post-commit: nothing on M (empty diff-tree), nothing on F (neither file is Claude.Nature.md/heartbeats.md). The ff on main fires no hook (no post-merge hook), so heartbeats 680-685 are not synced until a later commit on main touches heartbeats.md.
- signing: keys in gpg-agent are unprotected (keyinfo protection field C) -> non-interactive signing works (INFERRED from keyinfo).
- oleans: 404 of 450 traces in the worktree build are byte-identical to main's and still carry main's absolute paths (659 replayed logs even carry a third worktree's path) -> Lake's up-to-date check is path-independent; same btrfs, no symlinks under build/; lakefile/manifest/toolchain unchanged by the merge; every merged .lean has an olean. lake-build.sh with LAKE_NO_EMIT=1 writes only .last-build-output{,.target,.exit}, .lake-build.lock and (success, full build) .build-clean-stamp.
- after landing: daemon scripts, watchdog, start-daemons, .claude hooks are unchanged by the merge; what changes for them is emit.sh (metrics channel not archived: `[ "$CHANNEL" != "metrics" ]` guards archive-event; context|limits|sysmetrics|vitals|inverter) and session-vitals.py (build status "unknown" until the oleans step's full build stamps). Identity without env: _session_continuity.py:184 reads .session-number -> session_id 917, attribution "explicit", no agent. The deployed worker accepts id-less telemetry (routes.js continuityEvent(event,false)).
- push: both are fast-forwards against the last-fetched tips; no pre-push hook, no CI manifest in the tree.

## Correction note (f)

After land (and best after push), from the main checkout, queue empty:
  cd /home/mischa/projects/PhysProof && [ ! -s .emit-queue ] && [ "$(cat .session-number)" = 917 ] && PHYSPROOF_SESSION_ID=917 PHYSPROOF_AGENT="Claude Fable" bash scripts/emit.sh note "test-events-correction" "$MSG"
MSG: one line, <= 600 characters (longer is cut), must not contain the text "emit.sh <type>". Type `note` is outside the PLG guard's list (proved|milestone|discovery|insight|connection|counterexample|aha|think), so no --plg-conf is needed. Writes: one activity.log line, JOURNAL/events/917/<uuid>.json (untracked until close-out), one POST; on a failed POST a .emit-queue line and an emit_queued log line.

## Rehearsal recipe (after M and F exist in the worktree, before land)

  R=/home/mischa/projects/.physproof-land-rehearsal; MAIN0=/home/mischa/projects/PhysProof; WT=/home/mischa/projects/.physproof-merge-s913
  P=$WT/META/s913-mac-merge/resolve/final-review/F3/LAND.patched.sh
  mkdir -p $R && git clone -q $MAIN0 $R/clone && git -C $R/clone branch -f s913-merge-mac origin/s913-merge-mac
  ( cd $MAIN0 && git diff --name-only -z HEAD | tar --null -T - -cf - ) | tar -xf - -C $R/clone
  cp -p $MAIN0/JOURNAL/session-913.svg $MAIN0/JOURNAL/session-913.mobile.svg $R/clone/JOURNAL/
  git -C $R/clone status --porcelain --untracked-files=no | wc -l          # 55
  # refusal path
  touch $R/clone/JOURNAL/activity.log
  MAIN=$R/clone BK=$R/bk1 LAND_TEST_BEFORE_FF='echo blocker > "$MAIN/JOURNAL/session-914.md"' bash $P land; echo exit=$?    # STOP: fast-forward refused, exit 1
  git -C $R/clone rev-parse HEAD                                           # fa82c1040...
  ( cd $R/clone && tar -df $R/bk1/main-dirty-tracked.tar ) && echo restored-byte-identical
  cat $R/clone/.session-number                                             # 913
  # success path
  rm $R/clone/JOURNAL/session-914.md; touch $R/clone/JOURNAL/activity.log
  MAIN=$R/clone BK=$R/bk2 bash $P land
  [ "$(git -C $R/clone rev-parse HEAD)" = "$(git -C $WT rev-parse HEAD)" ] && cat $R/clone/.session-number   # 917
  git -C $R/clone show HEAD:JOURNAL/activity.log | cat - $R/bk2/activity.log.tail | cmp - $R/clone/JOURNAL/activity.log && echo log-exact
  git -C $R/clone status --porcelain --untracked-files=no                  # .session-number, JOURNAL/activity.log + the 7 untouched runtime files
  MAIN=$R/clone BK=$R/bk3 bash $P land; echo exit=$?                       # STOP: main is not at fa82c1040; no bk3
  rm -rf $R
