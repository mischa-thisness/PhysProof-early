# R1-verify — independent skeptic's report on unit R1 (heartbeats)

Unit dir: /home/mischa/projects/.physproof-merge-s913/META/s913-mac-merge/resolve/R1-verify/
Author: Claude Fable (Linux seat, verification subagent). Started 2026-10-05 08:25 MDT. Appended as work proceeds.
Rules kept: nothing tracked written in either checkout; no lake/lean/network; no git mutation; repository scripts
run only in a scratch tree outside every worktree. R1's check code was NOT reused; `verify_bytes.py` here is my own.

Inputs re-pinned by me (MEASURED, `git -C /home/mischa/projects/PhysProof show <sha>:heartbeats.md | sha256sum`):
BASE 93871365e 67a6eaf8…d817 (2532511 B) · OURS fa82c1040 3e3faf62…2a05 (2540949 B) · THEIRS2 39e63df19 b40a50bd…7dac (2548881 B)
· CODEX d9a7e1e9b f04a2268…6367 (2543501 B). Deliverable heartbeats.merged.md sha256 7fa07579…5704 (2568494 B, 32639 lines).
Refs now: main = origin/main = fa82c1040, sourcehut/main = 39e63df19, codex branch = d9a7e1e9b; CODEX is NOT an ancestor of
THEIRS2; merge-base(CODEX, THEIRS2) = b5dbc9c23; merge-base(OURS, THEIRS2) = 93871365e.

## 1-3. Bytes, THEIRS2 exactness, numbering — NOT REFUTED (MEASURED, verify_bytes.py -> verify_bytes.out, 103 ok, 0 defect)

Method differs from R1's (no regex split, no hash normalisation): line lists in bytes; each inserted block is
transformed BACK and compared for byte equality with its source block; the non-renumbered remainder of OURS and
CODEX is compared for byte equality with THEIRS2's region.
- merged minus lines 87..256 (170 lines) == the THEIRS2 blob, byte for byte; insertion is directly above `### Heartbeat 679`.
- six inserted blocks 685,684,683,682,681,680; each reverse-transforms to exactly CODEX 677,676,675,674 / OURS 673,672.
  Differences per block: header number; one added line at body line 1 (directly under the bold date line, followed by a
  blank line — the layout of the s905 precedent entry 665); and for 680/681 the date-line label `· session 913 ·` ->
  `· session 917 ·` (same byte length). Nothing else.
- OURS below its two new entries (`### Heartbeat 671` to EOF) == THEIRS2's same region PLUS one final `\n`; CODEX from
  `### Heartbeat 673` to EOF == THEIRS2's same region exactly. So every OURS/CODEX body is accounted for.
- numbers: top 14 are 685..672 descending by 1; 672..685 once each; duplicate headers are THEIRS2's own (31, 92, 208 as
  bare-integer header texts; R1's "1, 2, 3, 31, 92, 208" counts the 33 headers with trailing text by leading integer —
  both descriptions agree with THEIRS2, unchanged).
- negative control: a 1-bit flip inside THEIRS2's 672 makes the equality check fail.
One honest correction to my own instrument: my first draft assumed a blank line between header and date line (I had
copied that from R1's `lines[0] == ""` idiom without checking); it reported 26 false defects. Fixed and validated against
entry 665 before trusting it.

NOTE (not a defect, forced by "THEIRS2 byte-exact"): OURS' file ends `to be.\n\n`, the merged file ends `to be.\n`.
That is one byte of OURS not carried over; it is trailing whitespace after entry #1, not heartbeat text.

## 5-6. Parsers, lint, signals — NOT REFUTED, with one pre-existing red (MEASURED, run_parsers.py -> run_parsers.out, parser-out/)

Scratch trees under the session scratchpad (no ancestor holds `.git`), THEIRS2's script blobs, GIT_CEILING_DIRECTORIES set,
PHYSPROOF_* stripped. I read in full before running: _heartbeat_re.py, plg_lib.py, extract-heartbeats.py,
extract-heartbeat-signals.py, heartbeat-lint.py, extract-heartbeat-digest.py (none calls git, subprocess or the network).
The five parser blobs are identical at OURS, THEIRS2, CODEX and in the merge worktree (index and file) — MEASURED.
- extract-heartbeats.py --json: 684 entries; merged entries[6:] JSON-identical to THEIRS2's 678; each of the six new
  entries differs from its source feed entry only in n/label/body_md (+session for 680/681); body_md = provenance line + source body.
- heartbeat-lint.py --strict: merged exit 1 (`PLG MISSING … #666`); THEIRS2 itself exit 1 (`#666, #660`); OURS exit 1; CODEX exit 1.
  So the strict lint is red on every parent and stays red; the merge adds no finding (`--recent 6` and `--recent 14` exit 0).
  Duplicate line and gaps line identical to THEIRS2's; cross-path canonical=bash=684.
- extract-heartbeat-signals.py on the merged file == R1's heartbeat-signals.merged.json: JSON-equal ignoring generated_at, and
  byte-equal line by line except line 3 (`"generated_at"`), 13264 lines. The six new rows differ from the SOURCES' COMMITTED
  rows only in number / session (680,681) / word_count / line_start: the provenance wording adds no affect, pattern, file or
  section token. word_count does grow by 120-146 per entry (the provenance line is counted as heartbeat words).
- extract-heartbeat-digest.py --last 8 renders; briefing-self-audit's "latest heartbeat session within 5 of latest journal"
  check reads entry 685 (INFERRED from source: max `session N` in its block is 913, gap to 916/917 is 3/4, no concern raised).
- tests/session-continuity-browser.js filters the feed to sessions 913/914/915: in the merged feed those are exactly the Mac's
  five entries (675,674 / 677,676 / 678), identical JSON. NOT RUN (needs node/browser).

MEASURED consequence (R1 reported it too, I confirm): feed order is by position, so `latest` becomes
`{"n": 685, "date": "2026-09-28", "time": "16:40", "session": "912", "title": "The full replay finished"}`; THEIRS2's was 679 /
2026-10-04 / session 916. Two adjacent date inversions at the top (682 older than 681; 680 older than 679); THEIRS2 already has
one of the same kind from the s905 merge (661 vs 660).

## 4. Provenance lines — every clause checked against the refs (MEASURED; evidence in provenance-evidence.txt)

TRUE as written (each checked): original numbers 672, 673 (OURS) and 674..677 (CODEX); labels `session 913` (OURS date lines)
and `session 912` (CODEX date lines); dates — a0d7bbc2f 2026-09-29T10:52:19-06:00 introduces OURS 672 (stamped 10:52),
fa82c1040 2026-09-29T11:34:04-06:00 introduces OURS 673 (stamped 11:33); c3890f003 2026-09-28T12:11:17-06:00 introduces CODEX
674+675 (stamped 10:42, 12:10), c7aa7663b 12:42:08 introduces 676 (12:40), d9a7e1e9b 16:42:23 introduces 677 (16:40);
"branch never reached the Mac seat's main line" (d9a7e1e9b is not an ancestor of 39e63df19); "later gave 674–677 to four
different heartbeats (its sessions 913–914)" (68b72f3cb: 674, 675 session 913; 3af4a3c40: 676, 677 session 914); both ordering
sentences; 685's validation-receipt clause (`"live_heartbeat": {"label": "677", "http_status": 200, "expected_title_present": true}`
at d9a7e1e9b); 683/682's journal clause (journal lines 274-286; that text is first present in commit 6a9af72e9 of
2026-09-28T12:23:52-06:00, so "the same day" holds); 681's arithmetic note (336 + 577 = 913, 85 + 828 = 913); 680's note
(`s913` x3, `session 913` x1 left in the SVG aria-label after the date-line change); the sync-log clause
(`.sync-heartbeats.log` lines 197-200: 16:52:11Z, 16:52:22Z, 17:33:57Z, 17:34:07Z, all `OK http=200`; 10:52 MDT = 16:52Z, 11:33 MDT = 17:33Z).

DEFECTS (all minor; exact fix = fix-provenance-wording.patch, dry-run of the patched script saved as
fix-provenance-wording.dryrun.stdout: 81 PASS / 0 FAIL, only the three lines 684, 681, 680 change):
- D1 IMPRECISE, 680 and 681: "The Mac seat line independently wrote heartbeats 672–679 for its sessions 912–916". The Mac
  line's own sessions are 913–916. Its 672 and 673 (47c41d142, b5dbc9c23, 2026-09-27) carry the LABEL `session 912` while
  `.session-number` there was still 912, the session the Linux seat closed at the merge base 93871365e. The CODEX lines get
  this right ("session label 912 is that branch's own"); the OURS lines do not.
  Fix: "(672–673 under the label of session 912, 674–679 in its sessions 913–916)".
- D2 OMISSION resting on a false statement in R1's notes, 684: apply.py says "CODEX 676: no read-back record found on the
  branch -> no clause" and REPORT §3 "no read-back record for 676". The branch HAS one, in its history:
  `c7aa7663b:META/session-912-continuation/validation.json` = `"live_heartbeat": {"label": "676", "http_status": 200,
  "expected_title_present": true}` (the tip overwrote it with 677's). As built, 684 is the only one of the four silent about
  publication, which reads as "676 was never verified live". Fix: clause "; that branch's validation receipt at commit c7aa7663b
  recorded the public dashboard serving it under that number".
- D3 TIME-FRAGILE, 680 and 681: "this seat's sync log holds an HTTP 200 heartbeat sync within a minute of that time" is true
  today, but the log is gitignored (`.gitignore:153`), exists only in the main checkout, and sync-heartbeats.sh truncates it to
  its last 200 lines at every sync (`tail -n 200 "$LOGFILE" > "$LOGFILE.tmp" … && mv`). It has exactly 200 lines now and the
  cited ones are 197-200: after about 197 more syncs the present-tense claim is false and no reader of the repository can check
  it even now. Fix: past tense plus the timestamp inline ("the Linux seat's local sync log (untracked, it keeps its last 200
  lines) recorded an HTTP 200 heartbeat sync at 2026-09-29T16:52:11Z / 17:33:57Z, within a minute of that time"), and the four
  log lines belong in the tracked mapping record (they are in provenance-evidence.txt here).
- D4 INHERITED OVERSTATEMENT, all six: "because every heartbeat parser keys on a unique integer" is the s905 precedent's
  phrase verbatim, and it is not literally true: heartbeat-lint.py's docstring says "the ``n`` field is not a primary key
  today", the file carries six historical duplicate numbers that all three Python parsers accept, and --strict only fails on a
  7th distinct duplicate. What does require uniqueness: `scHeartbeatFollowups` in dashboard/src/html/session-continuity.js
  (`unique = entries.filter(label === id).length === 1`) and emit-heartbeat.sh's monotonic check. NOT in my patch (kept for
  consistency with 661-665); exact alternative if wanted: "because six more duplicate numbers would fail the strict lint and
  leave the dashboard's follow-up links ambiguous".
- N1 (note, not a defect): "the work they describe is recorded as session 917" and the tag "merged s917" are true only once the
  Linux close-out takes 917; the merge commit itself carries `.session-number` 916 and no JOURNAL/session-917.md.

## 7. xrefs.tsv — no false edit; no missing living-file reference that needs an edit; two omissions for the mapping record

My own grep (patterns: `heartbeat|hb` + number, `"heartbeat": N`, `latest_label`, `"label": "N"`, ranges) over fa82c1040,
d9a7e1e9b, the merge worktree's tracked files, and the main checkout's 55 dirty + untracked paths:
- OURS 672/673 are cited by exactly one living file: `.process-experiments.jsonl` rows 96 (pexp-913-01) and 97 (pexp-913-02).
  The proposed edits are right and follow precedent: at the s905 merge the renumbered side's rows went heartbeat 647/649/650 ->
  662/664/665 (392f8df2f vs 8b0a50c80, MEASURED). apply.py --xrefs on the real worktree file changes exactly those two lines;
  the reverse substitution reproduces the worktree file byte for byte; 97 rows, ids unique, final newline kept.
  (At s905 the ids were also suffixed `m`; here `pexp-913-0x` / `"created_session": 913` stay — R1 flags that for another unit. Agreed.)
- CODEX 674..677 are cited only by dated evidence (META/session-912-continuation/STATUS.md:84-86, validation.json:50,
  JOURNAL/mac-continuation-912-2026-09-28.md:274-288). No living file. Agreed with xrefs.tsv.
- Every other hit in the merge worktree cites the MAC's numbers, which stand: JOURNAL/activity.log (8 lines), JOURNAL/session-912.md:552,604
  ("Heartbeat 672 records…", "Heartbeat 673 records…" — text the Mac line added on 2026-09-27), session-914/915/916.md,
  META/stone-*, META/session-continuity-2026-10-04/*, META/dashboard-progress-2026-10-04/verify-publication.py:96, JOURNAL/events/916,
  JOURNAL/continuity/heartbeat-67[89]-*, .session-continuity.json, .strategy-index.json, spectral-gap.html:112. xrefs.tsv lists only
  four of these as NO EDIT; the rest are unlisted but equally need no edit.
- X1 OMISSION (minor): xrefs.tsv does not list the two immutable COMMIT SUBJECTS that name the renumbered entries —
  a0d7bbc2f "heartbeat 672: the other ledger (pexp-913-01 logged)" and fa82c1040 "heartbeat 673: the disguise was a derivative
  (pexp-913-02 logged; pexp-905m-03 recorded 0)" (the latter is the tip of main). Fix: add two rows, action NO EDIT (immutable),
  for the mapping record: a0d7bbc2f -> 680, fa82c1040 -> 681. R1's heartbeat-renumbering.json gives `source_commit` = the branch
  TIP for all six; the introducing commits are a0d7bbc2f, fa82c1040, c3890f003, c3890f003, c7aa7663b, d9a7e1e9b.
- X2 (informational): untracked main-checkout file META/schmidhuber-scope-2026-10-04/maps/self_data.md:133 says
  `(latest "Heartbeat 673")` — a dated measurement by a different workflow, not in the merge worktree, no edit.
- README.md:182 AUTO-STATE heartbeats 678 -> 684 after the merge: confirmed (worktree file has 678; merged feed count 684;
  check-doc-freshness.py compares that row with heartbeats.json `count`, tolerance None).

## 8. apply.py — read in full, then run only inside a read-only sandbox (bwrap --ro-bind / /)

- Dry run, root read-only, writable = --out and --scratch only: exit 0, 81 PASS / 0 FAIL, build byte-identical to the
  deliverable, signals equal modulo generated_at. So a dry run with --scratch writes nowhere else (a write elsewhere would
  have raised EROFS). Evidence: apply-dryrun-sandboxed/.
- A1 DEFECT (minor): WITHOUT --scratch the dry run creates its scratch trees with `tempfile.mkdtemp(prefix="r1-scratch-")`
  in the system temp dir — outside --out, never removed. Same sandbox, no --scratch: exit 1, `FileNotFoundError: No usable
  temporary directory found in ['/tmp', '/var/tmp', '/usr/tmp', '/']`. Fix: always pass `--scratch <dir outside every worktree>`
  (R1's own apply line does); or make --scratch required.
- Apply mode, exercised for real on a throwaway `git init` directory in the scratchpad carrying the SAME unmerged stage blobs
  (75578935 / b6c45887 / 56e3a204) and copies of the real conflicted working files — the branch R1 left untested:
  without --xrefs exactly heartbeats.md and .heartbeat-signals.json change; with --xrefs also .process-experiments.jsonl; no
  `.r1tmp` left; index untouched; no conflict markers left; results equal the deliverables. Evidence: apply-fake-worktree/.
- Refusals work: unexpected stage blobs -> STOP, file untouched; --worktree = main checkout -> STOP without --allow-main.
- Real worktree, whole root read-only: all guards pass, it prints "worktree heartbeats.md: unmerged, stages 1/2/3 =
  BASE/OURS/THEIRS2 blobs as pinned" and then fails at the first write with EROFS. The real worktree's three files have the
  same sha256 before and after (9d959f38…, d0f67774…, 0faba9de…).
- A2 (note): R1's recommended apply line includes --xrefs, so it writes THREE tracked files, not two. Disclosed and correct.
- A3 (nit): with a --scratch that lies inside a worktree, the `r1-run-*` directory is created before the refusal.
- R1 report nits: "82 PASS" — CHECK.out has 81 `[PASS]` lines (82 counts `RESULT: PASS`); check 9's first literal
  `1×2, 2×3, 3×3` never matches the real line `1×3, 2×3, 3×2` (the check passes through its second disjunct).

## Hazards outside R1 that the orchestrator should know (observed while verifying)

- H1 LIVE: a PostToolUse hook fired three times in my session with "Consider writing Heartbeat 674 (the next global monotonic
  number) … `make heartbeat LABEL=674` … syncs on commit". It reads the MAIN checkout (max 673). I did not act on it. Any fleet
  agent that does writes a seventh Linux-seat entry into the live checkout and — INFERRED from source, not executed:
  emit-heartbeat.sh:283-285 at fa82c1040 `(bash "$SYNC" >/dev/null 2>&1 &)`, sync-heartbeats.sh POSTs the whole heartbeats.json,
  routes.js:526 at 39e63df19 `await env.PHYSPROOF.put("heartbeats", rawBody)` with no regression guard, and the main checkout's
  `.env` is present with both sync keys (existence MEASURED, values not read) — replaces whatever the Mac seat last published
  (678 entries at its tip; the live site itself was NOT checked, no network) with this seat's 673-entry feed. apply.py's guard "main checkout working file == OURS blob" would then stop the apply.
- H2: `.githooks/post-commit` (core.hooksPath=.githooks in both checkouts) regenerates heartbeats.json and
  .heartbeat-signals.json and runs sync-heartbeats.sh in the background whenever a commit's `git diff-tree --no-commit-id
  --name-only -r HEAD` lists heartbeats.md. For MERGE commits that command prints nothing (MEASURED: 0 names on 8b0a50c80 and
  3e520c71e), so the three-parent merge commit does not trigger it. A separate NON-merge commit touching heartbeats.md would:
  in the merge worktree it would log SKIP (no `.env` there) but still rewrite the tracked .heartbeat-signals.json; in the main
  checkout it publishes. Keep R1's files inside the merge commit.
- H3: the first heartbeat sync after landing publishes `latest` = 685 (2026-09-28) unless heartbeat 686 is written first.
- H4 (INFERRED, start-session.sh read only in part): until the Linux close-out is pushed, a Mac `make session` on the merged
  tree would also arrive at 917, and its next heartbeat at 680 if it has not pulled.

## Verdict

sound-with-fixes. Items 1, 2, 3, 5, 6 not refuted. Item 4: four minor wording defects (D1-D4), patch supplied for D1-D3.
Item 7: no false edit, one omission for the mapping record (X1). Item 8: one minor defect (A1).
NOT RUN by me: tests/session-continuity-browser.js, tests/test-heartbeat-publication.py, lei-audit.py, compose-briefing.py,
check-doc-freshness.py, verify-paper-quotes.py (read in part only, so not executed); no lake, no lean, no network, no fetch.

## Files here

verify_bytes.py / .out · run_parsers.py / .out · parser-out/ · provenance-evidence.txt · fix-provenance-wording.patch,
.dryrun.stdout, .six-lines.txt · verify_bytes.on-patched-build.out · apply-dryrun-sandboxed/ · apply-fake-worktree/
