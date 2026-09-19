# mirror-honesty (prop-2026-08-12-004 + -005) — progress: DONE, uncommitted

Worktree: /home/mischa/projects/PhysProof/.claude/worktrees/wf_2dd87230-c6f-1 (branched off 587b1c88b; nothing committed)
Diff: META/expired-l2-impl-s905/mirror-honesty.diff (4 files; the new test is included via `git add -N`)

## Landed (per the challenger final_plans)
- [x] scripts/sync-sourcehut.sh: each failure it detects ends `SRHT_FAIL: <cause>` (remote-not-configured /
      rewind-guard-refused / push rc=N: <first diagnostic> / verify-unreachable / mirror-mismatch);
      LOCAL_SHA pinned before the push, and that sha is pushed; exact-name ls-remote verify
      (`refs/heads/main | awk '$2=="refs/heads/main"'`) on BOTH rc=0 branches; exactly one final success line.
- [x] scripts/superend-session.sh: SRHT_ERR = first `^SRHT_FAIL:` line (tail -1 fallback);
      E_srht = WARN "${SRHT_ERR#SRHT_FAIL: }" (was SKIP "SSH auth failed").
      The diverged-mirror refusal now shows in the ledger row as
      `[WARN] Push sr.ht mirror        rewind-guard-refused (sou`.
- [x] docs/GOTCHAS.md: PhysProof-Specific item 6 (ls-remote suffix-match trap), one paragraph, inline code only.
- [x] tests/sourcehut-sync-selftest.sh (new): 13 cases, 121 checks; runs the shipped script against local bare repos;
      sed-extracts superend's sync block, mark_phase, E_srht marking and ledger printf, plus end-session's report block.

## Verification
- bash -n: sync-sourcehut.sh, superend-session.sh, end-session.sh, the selftest: all OK
- selftest on PRE-change scripts: rc=1, 60 checks FAILED (every case red)
- selftest on POST-change scripts: rc=0, 121 ok / 0 FAIL
- mutants: 20/20 caught, 0 survivors, 0 not-planted; the unmutated control copy passes
- docs-excerpts.py: item 6 appears whole; fence count even (4, none added)
- check-doc-staleness.py / check-doc-freshness.py: rc=0, output identical to the pre-edit baseline; no GOTCHAS finding
- GOTCHAS claims re-measured locally on git 2.55: bare `main` and `--heads main` suffix-match;
  `refs/heads/main` also matches refs/heads/x/refs/heads/main; the exact filter returns the true main;
  `git fetch r main` resolves to the true main

## Not done (per the hard scope rules)
- No live `git ls-remote sourcehut ...` (plan steps v4 / 005's verify): contacting a remote is out of scope.
  The next deliberate `make end`/`superend` exercises the real path; its E_srht row should read
  `rewind-guard-refused (sou...` while sourcehut/main stays diverged.
- Makefile untouched (make quick raw push = side item (a), out of scope). To run the selftest by hand:
  `bash tests/sourcehut-sync-selftest.sh`
