# F2 — completeness and leftovers — final review report

Reviewer: Claude Fable 5.1 subagent, 2026-10-05. Read-only on both checkouts; no lake/lean, no network.
Scripts run only on a scratch export of the index (`git checkout-index --prefix`), with GIT_CEILING_DIRECTORIES:
`scripts/activity_log.py --sessions`, `scripts/session-record.py check`, `_session_continuity.build_report`,
`scripts/update-doc-state.py`, `scripts/check-doc-freshness.py` (all read first).
Disclosure: my first two `git status` calls ran without GIT_OPTIONAL_LOCKS=0 and may have refreshed the
index stat cache (content unchanged; index mtime 09:38:56).

## Defects

1. MAJOR — the three-parent commit is not set up. `.git/worktrees/-physproof-merge-s913/MERGE_HEAD` holds one
   line, `39e63df195091d87b8829e7a62c4c1ccb5e77f15`. A plain `git commit -F COMMIT-MSG.txt` gives two parents;
   d9a7e1e9b would not be an ancestor (owner decision 2: "brought in, with history"). LAND.sh checks ancestry of
   EXPECT_HEAD and EXPECT_MAC only, so a two-parent commit would land and be pushed.
   Fix: `printf '%s\n' d9a7e1e9bb87492708d08beae483f150e129150b >> "$(git -C /home/mischa/projects/.physproof-merge-s913 rev-parse --git-dir)/MERGE_HEAD"`
   before the commit; after it require `git rev-list --parents -1 HEAD | wc -w` = 4; apply LAND-codex-parent-guard.patch.
2. MINOR — commit must be index-only. Worktree has ` M .daemon-registry.json`, ` M .sysmetrics.lock` (runtime writes
   after staging; ledger class kept-main) and 5,916 untracked files (evidence scratch, `dashboard/node_modules` symlink).
   `git commit -a` / `git add -u|-A` would break the ledger. Also the pre-commit hook's doc-freshness-guard fires
   (JOURNAL/session-912..916.md are staged) and `git add`s whatever update-doc-state.py changes. Rehearsed on scratch: no-op.
   Fix: `git commit -F …` with no -a and no pathspec; afterwards `git diff --cached --quiet HEAD` and
   `git diff HEAD --stat` must show only the two runtime files.
3. MINOR — `make test` evidence (make-test.out, 09:30:38) predates the final staged tree: the eleven s917 continuity
   records were written 09:33:15. Inferred harmless (the continuity tests use temp roots). Fix: re-run or say so.
4. MINOR — no raw build output is staged: build-1/2/3.log are untracked; the "8760 jobs, 0 errors, 13168 declarations"
   claim in MERGE-RECORD has no staged raw evidence. Fix: stage `tail -40 build-3.log` as resolve/build-3.tail.txt, or say so.
5. MINOR — heartbeats.md ledger reason and COMMIT-MSG say "each with one provenance line / unchanged body"; entries
   680 and 681 also have their date line changed `session 913` -> `session 917` (MERGE-RECORD line 133 says it).
6. MINOR — `.retrospective.json` holds 105 sessions; every parent holds exactly 100 and `scripts/retrospective.py:298`
   keeps `[-100:]`. The union re-added 796, 798, 799, 800 (rotated out by the Mac writer) and 912. Next writer trims.
7. MINOR — 48 staged evidence files carry absolute `/tmp/...` paths (59 hits `/tmp/claude-1000`), tmpfs scratch that
   will not exist later (e.g. resolve/RECORDS-RESULTS.json, resolve/R2-verify/REPORT.md, resolve/R3/REPORT.md).

## Checked and sound: see the structured result.
