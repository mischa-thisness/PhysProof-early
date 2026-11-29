---
name: always-git-add-new-files-before-make-end
description: make end only commits tracked files — new untracked files must be explicitly git-added before session close
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 0898e49f-fc74-46f3-88b1-018d0d275e65
---

Always `git add` new files before running `make end`. The `make end` script only commits modified *tracked* files (like `git add -u`). New untracked files stay uncommitted silently.

**Why:** Session 163 created 7 new skeleton .lean files that were never committed. 20 session journals (141-162) were also untracked for weeks. No error was raised — `make end` just ignored them.

**How to apply:** Before `make end`, always run `git status` and check for `??` untracked files. Stage any new files with explicit `git add <path>`. This applies to new .lean files, new journal files, new scripts, etc.

**s671 CORRECTION — this advice is now PARTLY HARMFUL; do NOT pre-`git add` new files in tracked dirs.** `end-session.sh` snapshots the index (`PRE_STAGED`, line ~1309) BEFORE staging and the s575 foreign-guard (line ~1441) `git restore --staged`s everything pre-staged unless `ALLOW_PRESTAGED_COMMIT=1`. Meanwhile `git_add_tracked` (`scripts/_session-lib.sh:48`, step 3) ALREADY `git add`s new files under `PhysProof/ JOURNAL/ scripts/ dashboard/ dashboard-v2/ docs/ tests/ .claude/sessions/ .devlog/`. So manually staging a new file in those dirs is EXACTLY what makes the guard drop it — s671: HorizontalLiftPicard.lean was dropped while the committed PhysProof.lean import line referenced it → pushed a BROKEN commit (import of missing module); had to re-commit + re-push BOTH remotes. **Resolution: (1) for new files under those tracked dirs, DON'T pre-stage — `make end` stages them for you; (2) if you DID pre-stage, or the new file is under `Papers/`/`META/`/top-level (NOT in git_add_tracked's dir list), run `ALLOW_PRESTAGED_COMMIT=1 make end`; (3) or `git commit` your new files yourself before `make end` (then they're in HEAD, nothing pre-staged).** See [[project_concurrent_committer_main]] (the foreign guard) + [[project_horizontal_lift_ode_blueprint]] (s671 incident).

**s629 addendum — the loop's `end-session.sh --warm` doesn't even commit STAGED journals.** In the autonomous loop, `session-loop.sh resume` → `end-session.sh --warm` leaves the session journal+SVG **staged (`A`) but uncommitted** — observed for s627 AND s628 (both sat staged across cycles; `git log -- JOURNAL/session-628.md` was empty). Proof commits land fine (Claude commits the .lean directly), but the narrative journals accumulate staged-uncommitted (the "s470 lost-journals" lineage, see comments in `scripts/session-loop.sh`). **Fix: commit `JOURNAL/session-NNN.{md,svg}` yourself** (a plain `git commit` captures exactly the staged journals since data files are unstaged `M`) **before running `resume`**, or right after if you forgot. `resume`'s `loop_publish` then pushes them. Verify with `git log --oneline -- JOURNAL/session-NNN.md`. Note: `loop_publish` DOES `git push origin HEAD` (origin=forgejo) — pushes succeed even though `@{u}` is fatal (no upstream-tracking configured); confirm via `git ls-remote --heads origin <branch>`. Related: [[feedback_budget_paced_loop]], [[feedback_write_journals]].

**s904 close-out (2026-09-18) — CORRECTION: `make end` DOES stage untracked
files under its keep-list directories.** Observed: the close-out commit
f545cc45f swept in the peer's untracked `META/census-s904/` (54 files) and a
Cowork session's untracked `META/claude-project/` without any `git add` from
me. So the rule is not "untracked is ignored" but: untracked under
PhysProof/, JOURNAL/, Papers/, META/, docs/, scripts/… is COMMITTED under
your session's message; untracked elsewhere is left alone; pre-STAGED files
outside the keep-list are dropped (see closeout_guard_drops_new_files).
Before `make end`: `git status --porcelain | grep '^??'` and decide, per
directory, whether it should ride in your close-out commit — stash or move
what should not.

**s917 addendum — what the sweep would have published.** Before the s917
close-out, `git status --untracked-files=all` under the swept dirs showed a
publisher PDF (Park et al. 2017, IOP), a JPL report PDF, four full-text
copies of third-party papers, and `staging/overlay_*` — a `cp -as` symlink
mirror of `.lake/build` (see [[staged_olean_overlay]]). All would have been
committed and pushed to two public remotes. Moved them to the sibling,
non-repo `/home/mischa/projects/.physproof-local/<topic>/` (with a README)
and deleted the symlink mirror before `make end`. Check for `*.pdf`, `src_*`
full texts and symlinks (`[ -L ]`) every time, not just for "foreign" work.
