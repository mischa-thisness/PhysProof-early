# meta-review-vocab — prop-2026-08-12-006 + prop-2026-08-12-016 (s905)

Status: DONE, uncommitted. Worktree `.claude/worktrees/wf_2dd87230-c6f-2` (off 587b1c88b).
Diff: `META/expired-l2-impl-s905/meta-review-vocab.diff`. It touches only `scripts/meta-review.py` (+175 / -19)
and applies cleanly to HEAD with `patch -p1`, reproducing the worktree file byte for byte (cmp=0).

## Change
- `scan_vocabulary(all_text) -> List[Dict]`: the pure helper extracted from `check_vocabulary_ban`.
  `--self-test` calls it, and so does `check_vocabulary_ban`.
- The rules change for `stuck` only:
  - The pattern becomes `(?i)\bstuck\b(?!-)`, so `stuck-log` no longer matches.
  - There is a per-match count-label skip, using `[ \t]` only (never `\s`):
    - After the match: `[ \t]*[:=][ \t]*\d|[ \t]+\d+[ \t]*(?:[,|·;)→]|$)`, applied to the rest of the line.
    - Before the match: `(?:^|[,|·;(:])[ \t]*\d+[ \t]+$`, applied to the line prefix.
- These things are byte-identical to before: the other four phrases, the referent skip, the meta skip,
  the status thresholds and the return shape.
- `_vocabulary_corpus(sessions)` now holds the git log and journal collection. `check_vocabulary_ban(sessions, all_text=None)`
  still collects the corpus by default.
- `--self-test` runs before `is_due()`, writes nothing and exits 1 on failure. It has 13 must-fire fixtures
  (each with an exact count), 23 must-not-fire fixtures (including the 12 live hits verbatim) and 2 check-level assertions.

## Verification (outputs observed)
- `python3 -m py_compile scripts/meta-review.py`: exit 0.
- `python3 scripts/meta-review.py --self-test`: `OK (13 must-fire, 23 must-not-fire, 2 check-level)`, exit 0.
  The review was NOT due at the time, which shows the flag is handled before the due gate.
- `--force --dry-run --json`: before = moderate, pass 5 / warn 1 / fail 1, vocabulary_ban fail 12.
  After = **minor, pass 6 / warn 1 / fail 0**, vocabulary_ban pass 0. The remaining WARN is loop_health:
  1 end_session_failed at .session-loop-stops.log:1175, which is fail-closed by design.
- Pre-change code: the LITERAL HEAD `check_vocabulary_ban` (its git/journal inputs replaced by the fixture text) gets
  22 of the fixture assertions wrong, so the self-test would be red on HEAD.
- Wide window (plan step 4e, old rule = HEAD, cross-checked): `--sessions 150` gives 29 -> 10 hits, 19 removed, 0 added.
  This holds for the worktree journals and for the main checkout's journals alike. I read every removed line: 15 are
  stuck-log compounds (one was truncated at 200 chars and verified in full as "the stuck-log hour") and 4 distinct
  lines are count labels (`Total: 7 open | 684 done | 0 stuck` x3, `... 684 done, 0 stuck, 26 permanent`,
  `ready 11, blocked 0, stuck 0, ...`, `- Stuck: 0 → 0`). All 10 retained hits are kept unchanged.
- `git status` in the worktree after all the dry runs shows only `scripts/meta-review.py` modified. Nothing changed
  under META/, .meta-review-state.json, .proposals.json or .directive-audit.json.

## Mutants (scratch copies; each copy's --self-test run separately)
| mutant | exit | failing assertions |
|---|---|---|
| M1 drop `(?!-)` | 1 | 12 |
| M2 drop post-match skip | 1 | 10 |
| M3 drop pre-match skip | 1 | 4 |
| M4 count skip applies to all phrases (drop `phrase == "stuck"`) | 1 | 2 |
| M5 `(?![-\w])` on all phrases (016 defect a) | 1 | 2 |
| M6 006's loose post rule `[ \t]*[:=]?[ \t]*\d` | 1 | 3 |
| M7 `\s` rule unsliced, so it crosses the newline | 1 | 4 |
| M8 006's loose pre rule `\d+[ \t]+$` | 1 | 2 (MISSED until the fixture "attempt 4 stuck on the same Fubini step" was added) |
| M9 line-level skip instead of per-match | 1 | 2 |
| M10 check_vocabulary_ban keeps HEAD's inline loop | 1 | 2 |
| M11 drop referent skip | 1 | 2 |
| M12 drop meta skip | 1 | 2 |
| M13 all exclusions reverted (= pre-change scan) | 1 | 24 |
| M14 `--self-test` moved after `is_due()` | 0 | the self-test's own exit code cannot catch this; the harness catches it because no self-test output appears |

Harness: scratchpad `mutate.py`. Old-vs-new window script: `window150.py`.

## Reconciliation / deviations
1. Where the two plans' regexes differ, I took 016's. 006's post rule would exempt "I was stuck 3 hours on the bound" (M6),
   and its pre rule would exempt "attempt 4 stuck ..." (M8). As a result, 006's mixed-line fixture
   "stuck 0 in the db, but the proof is stuck here" gives **2** hits, not 1, because "stuck N <word>" has the same surface
   form as a genuine claim. It is pinned at 2 and labelled as deliberate. 016's "stuck 0, but the proof is stuck here" (1)
   carries the per-match proof.
2. Added beyond both plans: `_vocabulary_corpus` plus the optional `all_text` parameter, so the self-test can prove the
   production caller uses the helper (M10) and 4(e) did not need copied code. Also added fixtures for the separator
   characters, the `stuck`-only scoping (M4), the pre-rule separator (M8), and the preserved referent and meta skips (M11, M12).
3. The Makefile is off-limits for this unit, so no target was added. `make meta-review ARGS=--self-test` already works via
   Makefile:594-595. Optional target to add later, kept out of INTEGRITY_CHECKS:
   `meta-review-selftest:` / `\t@python3 scripts/meta-review.py --self-test`.
4. Not committed, per the task. Draft commit message: see the notes in the structured result.

## Out of scope — reported, not fixed
- **Level-4 force-push: AGED OUT, NOT RESOLVED.** It comes from the s749 self-report at `.session-loop-stops.log:1159`
  (2026-07-28, amended and force-pushed b2d63e94e -> 2eb0dd6c9). It needs Mischa's user-only disposition
  (JOURNAL/session-813.md:62,:174), and none is recorded.
- **Detector-change disclosure.** The next due real run (s911 or 2026-09-30) will record `minor` where HEAD would record
  `moderate`. That drop comes from the change to the detector, not from less drift.
- **prop-2026-08-21-001** carried NO vocabulary_ban item, so this change clears none of its drift items directly:
  - vacuous FAIL: already cleared by ffcd7741e.
  - emission WARN: cleared in s891.
  - loop_health WARN: re-windowed in s891; 1 end_session_failed is still live.
  - level-3 "honest-count taxonomy change" WARN: now outside the 80-commit window. That is aging out, and I did not check
    whether it was ever approved.

  What this change does do is stop the next due run from auto-filing another moderate-drift proposal in the same chain.
- The 10 retained wide-window hits include emit-record lines of the form ``- `stuck <target>` — ...``. That could be a
  separate false-positive class. It lies outside the review window and is left for its own decision.
