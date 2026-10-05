# R1 — heartbeats.md and .heartbeat-signals.json under "Mac numbers stand"

Unit dir: /home/mischa/projects/.physproof-merge-s913/META/s913-mac-merge/resolve/R1/
Author of this unit: Claude Fable (Linux seat, subagent). Written 2026-10-04 (local MDT; 2026-10-05 UTC).
Everything below is MEASURED by a command run in this unit unless a line is marked INFERRED.
Nothing tracked was written in either checkout. No lake, no lean, no network, no git mutation.

## 0. Inputs (pinned, all read with `git -C /home/mischa/projects/PhysProof show <sha>:<path>`)

| name    | commit                                   | heartbeats.md sha256 (first 16) | bytes   | lines | entries | newest |
|---------|------------------------------------------|---------------------------------|---------|-------|---------|--------|
| BASE    | 93871365e95fe721ca68badb823ccc74be14ed03 | 67a6eaf8b49e5c8b                | 2532511 | 32343 | 670     | 671    |
| OURS    | fa82c1040671766f7d8db3a61dba8cbed1644aa0 | 3e3faf622de4dfd2                | 2540949 | 32385 | 672     | 673    |
| THEIRS2 | 39e63df195091d87b8829e7a62c4c1ccb5e77f15 | b40a50bde5a21d29                | 2548881 | 32469 | 678     | 679    |
| CODEX   | d9a7e1e9bb87492708d08beae483f150e129150b | f04a2268cc48db25                | 2543501 | 32496 | 676     | 677    |

- Preamble (lines 1-86, up to the first `### Heartbeat` header) is byte-identical on all four (sha256 b25eaa5a9421...).
- The 670 pre-BASE entries (671 and below) are byte-identical on all four EXCEPT the final block of the file
  (entry `#1`): BASE and OURS end `...I'm trying to be.\n\n`, THEIRS2 and CODEX end `...I'm trying to be.\n`
  (the Mac line deleted the one blank line at EOF). No other pre-BASE byte differs.
- CODEX's 672 and 673 blocks are byte-identical to THEIRS2's 672 and 673 (it branched from the Mac line at b5dbc9c23).
- New entries per line (header, date line):
  - OURS    673 `**2026-09-29 11:33 · session 913 · the disguise was a derivative**`
  - OURS    672 `**2026-09-29 10:52 · session 913 · the other ledger**`
  - CODEX   677 `**2026-09-28 16:40 · session 912 · The full replay finished**`
  - CODEX   676 `**2026-09-28 12:40 · session 912 · Bounded filters, converging outputs**`
  - CODEX   675 `**2026-09-28 12:10 · session 912 · The cost of checking the full specification**`
  - CODEX   674 `**2026-09-28 10:42 · session 912 · The filter settles; the inspector is still working**`
  - THEIRS2 679 (s916), 678 (s915), 677, 676 (s914), 675, 674 (s913), 673, 672 (s912, 2026-09-27) — stand untouched.
- fleet-1 C's block file `understand/C/codex-heartbeats-674-677.block.txt` equals CODEX heartbeats.md lines 87-208 (`cmp` clean).

## 1. Precedent quoted (OURS heartbeats.md line 355, entry 665, merge 8b0a50c80 committed 2026-09-18 20:58 -0600)

```
### Heartbeat 665
**2026-09-17 19:53 · session 905m · the ferry at the dock**
> **Provenance (merged s905, 2026-09-18).** Written on the *Mac seat* line as heartbeat 650 (session label suffixed `m` to match the merged journals). Both lines numbered heartbeats 646–650 independently; the Mac line's five were renumbered 661–665 at the merge because every heartbeat parser keys on a unique integer. The date above is when it was written — earlier than 651–660 on this line.
```
Shape kept here: one blockquote line directly under the bold date line, opening `> **Provenance (merged sNNN, DATE).**`,
naming the original number, the reason, and the true date. The merge date in the precedent is the local date of the merge commit.

## 2. Parsers read in full at THEIRS2 before anything was run (blob ids)

- 9af534c269349918ce12cb866bc464584f347500 scripts/_heartbeat_re.py
- 03eecaaf87efdfcab9a1bc3dd80cae851bf38e90 scripts/extract-heartbeats.py
- 6983080b821c9c1e1cca82b110842c3dcccfcb16 scripts/extract-heartbeat-signals.py
- bba05d91f7c9a85ede5f62dc0de62d02ea66ee9d scripts/heartbeat-lint.py
- c083e5cfad7605d1624bdde7bf37632990618f1d scripts/plg_lib.py

`git diff --stat` over these five between BASE, OURS, THEIRS2 and CODEX is empty: all four trees carry the same parsers.
None of the five calls git, a subprocess or the network (imports: argparse, json, re, sys, datetime, pathlib, typing, html).
What they require of an entry, and how the merged file meets it:
- header `^###\s+Heartbeat\s+...(?P<num>[0-9]+)\b` — integers only; the bash twin is `^### Heartbeat [0-9]+`.
- `extract-heartbeats.py`: `latest = entries[0]` (document order); date, time, session and title come from the bold
  date line; `_session_from_block` stops at the first non-bold line, so a `>` provenance line under the date line can
  never supply the session. `_strip_date_title_line` removes only the leading bold-date run, so the provenance line
  stays in `body_md` and is shown on the card as a blockquote (same as 661-665).
- `extract-heartbeat-signals.py`: sorts by number descending; session = int from the first non-empty line (the date line).
  Affect and pattern tokens are case-insensitive SUBSTRING matches over the body, provenance line included
  (e.g. `land`, `proof`, `regime`, `dead`, `tired`, `confidence`), so the provenance wording was chosen to contain none of them
  and that is checked (CHECK section 8).
- `heartbeat-lint.py --strict` fails on: more than 6 distinct duplicate numbers, canonical/bash count mismatch,
  a bodyless entry or a missing PLG (n >= 400) inside the last-N window (default 20). No date-monotonicity check exists.

---

# RESUMED RUN — 2026-10-05 (local MDT), Claude Fable (Linux seat, subagent)

Sections 0-2 above are the first run's (2026-10-04, cut off at the usage limit). I re-checked them rather than trusted
them: the input table, the precedent quote, the parser blob ids and the "what the parsers require" notes all
reproduce (CHECK.out section 0; `git show fa82c1040:heartbeats.md | sed -n 354,356p`; `git rev-parse 39e63df19:<script>`).
One correction to section 2: I did not read all five scripts in full this run. MEASURED this run: full read of
`extract-heartbeat-signals.py` (lines 41-321) and of `heartbeat-lint.py` from line 60; for `extract-heartbeats.py`,
`_heartbeat_re.py`, `plg_lib.py` only the import lists and every file-write/ROOT line were inspected (imports:
argparse, json, re, sys, datetime, pathlib, typing, html; outputs only `ROOT/heartbeats.json` and
`ROOT/.heartbeat-signals.json`, ROOT = the script's parent dir; no subprocess, git, or network).

## 3. What the first run left and what I changed

Found: `apply.py` (complete, never run to a saved result), partial `REPORT.md`. No deliverable files, no CHECK.out.
Kept: the build, the checks, the guards. Original saved as `apply.py.firstrun-2026-10-04.bak`. Changes:
1. Merge date. Default was "today's local date at run time"; now the constant `2026-10-05` (the orchestrator's fixed
   merge-commit date), with a loud WARNING if the run-time local date differs and `--merge-date` to override. The
   deliverable therefore reproduces byte-for-byte whenever apply runs with defaults.
2. One provenance clause was stronger than its evidence. First-run text for OURS' two: "this seat's sync log shows the
   dashboard acknowledged it under that number the same day". The log (`.sync-heartbeats.log` lines 197-200, main
   checkout) holds only `2026-09-29T16:52:11Z OK http=200 bytes=2666657` ... `2026-09-29T17:34:07Z OK http=200
   bytes=2670398` — a 200 with a byte count, no number. Now: "this seat's sync log holds an HTTP 200 heartbeat sync
   within a minute of that time." (16:52Z = 10:52 MDT, entry stamped 10:52; 17:33:57Z/17:34:07Z, entry stamped 11:33.)
3. CHECK.out is now written before the apply step, so a refused apply still leaves the check record.
The three CODEX clauses were verified against d9a7e1e9b and kept: journal lines 274-286 ("Heartbeat 674 ... HTTP 200,
its title and `latest_label: "674"`"; "`latest_label: "675"` were independently read from the live API"),
`META/session-912-continuation/validation.json` `"live_heartbeat": {"label": "677", "http_status": 200,`; no read-back
record for 676, so 684 carries no such clause.

## 4. Result (all MEASURED; `CHECK.out` = final dry run, 82 PASS, 0 FAIL, RESULT: PASS)

`heartbeats.merged.md`: 2568494 bytes, 32639 lines, 684 entries, sha256 7fa07579e13a520f...52cb45704.
File order from line 87: 685, 684, 683, 682 (CODEX 677, 676, 675, 674), 681, 680 (OURS 673, 672), then THEIRS2's 679 ... unchanged.

`diff THEIRS2 merged` shows exactly: exit 1, ONE hunk `86a87,256`, 170 lines added (`>`), 0 removed, 0 changed, no
"No newline" note. Removing the inserted 19613 bytes gives back sha256 b40a50bd... = the THEIRS2 blob. Saved:
`dryrun-2026-10-05/diff-THEIRS2-vs-merged.diff`.

Body check (hash = sha256 of everything after the header line, ignoring only the added provenance line and the
date-line session label):
- THEIRS2 678/678 and CODEX 676/676 appear exactly once, strict (terminal newlines counted).
- OURS 671/672 strict. The one strict miss is NOT a heartbeat-text difference: OURS' (and BASE's) file ends
  `...I'm trying to be.\n\n`, the Mac line's ends `...I'm trying to be.\n`; the merged file keeps the Mac's EOF, as
  "THEIRS2 byte-for-byte" requires. With the terminal newline run not counted: 672/672.
- Union of the three sources = 684 distinct bodies = the merged file's 684 entries; no merged entry is in no source.
- Per renumbered entry: header number changed, one line added, and for 680/681 only line index 1 (the date line)
  differs: `· session 913 ·` -> `· session 917 ·`. 682..685 keep `· session 912 ·`.
- Duplicate numbers: the 6 historical ones (1, 2, 3, 31, 92, 208), same as THEIRS2; 672..685 each once.

Parsers (THEIRS2's scripts, scratch tree under the session scratchpad, outside every worktree, GIT_CEILING_DIRECTORIES set):
- `extract-heartbeats.py --json`: count 684, latest_label 685; all 678 THEIRS2 feed entries JSON-identical; sessions
  913/914/915/916 hold exactly the Mac's entries (675,674 / 677,676 / 678 / 679); the six new entries equal their
  sources in date/time/title/svg/haiku/plg, body_md = provenance line + source body.
- `extract-heartbeat-signals.py` -> `heartbeat-signals.merged.json`: total_heartbeats 684, most_recent_number 685,
  total_words 410008 (THEIRS2: 678 / 679 / 406813). All 678 THEIRS2 rows identical except line_start + 170. The
  provenance wording adds no affect or pattern token to any of the six (compared field by field with the source rows);
  it does add 120-146 words to each one's word_count (e.g. 154 -> 288 for 685) — word_count counts the provenance line.
  The generator reproduces THEIRS2's, OURS' and CODEX's committed files exactly modulo generated_at.
- `heartbeat-lint.py --strict` on MERGED: **exit 1** — `PLG MISSING: 1 entry(ies) ... — #666`. This is not introduced
  by the merge: THEIRS2's own file exits 1 with `#666, #660`, OURS' with seven. `--strict --recent 6` (the six new
  entries alone): exit 0, `[6/6 recent carry a gloss]`, bodyless none, cross-path canonical=bash=684.
  So the strict lint is red before and after; the merge moves one old finding (#660) out of the 20-entry window.
- `--check`: `684 entries, 0% rote, koan backlog 15; 1 PLG-missing` (THEIRS2: backlog 9).

tests/session-continuity-browser.js: heartbeat 678's date line is unchanged
(`**2026-10-04 14:35 · session 915 · The count can stay still**`), and the test filters the feed to sessions
913/914/915, which in the merged feed are exactly the Mac's five entries (this is also why OURS' two could not keep
the label "session 913": they would have entered that filter). NOT RUN: the test itself (needs node, wrangler, a
browser). Separately MEASURED: the worktree copy of that test differs from THEIRS2 in one line (launch args gained
`--disable-dev-shm-usage --disable-gpu --use-gl=swiftshader`) — someone else's edit, not R1's, nothing heartbeat-related.

Apply path: exercised once against a throwaway `git init` directory in the scratchpad seeded with THEIRS2's file
(`apply-path-test.fake-worktree.out`): wrote the three files, heartbeats.md byte-equal to the deliverable; a second
run against junk content refused and left it untouched. NOT exercised: the branch for an UNMERGED worktree file
(the real state: stages 1/2/3 = 75578935 / b6c45887 / 56e3a204, which equal the script's pins — read with
`git ls-files -u`, so the branch's precondition holds, but the code path itself ran only by inspection).

## 5. Cross-references (xrefs.tsv)

Required edits: two, both in `.process-experiments.jsonl` (rows pexp-913-01 and pexp-913-02, `"heartbeat": 672/673`
-> `680/681`); `apply.py --xrefs` makes them byte-preservingly and was dry-run against OURS' blob (2 lines changed of 98
split parts). Nothing else in a living file of OURS or CODEX cites the renumbered entries. README.md:182's AUTO-STATE
count (678) becomes stale (684). spectral-gap.html:112, .session-continuity.json and .strategy-index.json cite the
MAC's numbers, which stand: no edit. Non-living files that cite CODEX's old numbers are listed for the mapping record.

## 6. Defects and risks, unsoftened

1. The dashboard's "latest heartbeat" will be 685, dated 2026-09-28 16:40, not the newest-written entry (679,
   2026-10-04 16:49): `extract-heartbeats.py` takes `entries[0]` and the signals brief lists HB685..681 as "last 5".
   This follows from the instructed layout (numbers descending, renumbered entries on top) and matches the s905
   precedent, but it is user-visible at the next heartbeat sync, and the Mac's 679 publication follow-up record
   describes 679 as the live latest. The next real heartbeat (686) restores a truthful top.
2. Strict heartbeat lint is red on the merged file (pre-existing #666), as on both parents.
3. No fetch was made. If the Mac seat has published a heartbeat 680 since the last fetch, 680..685 collide again;
   apply.py checks only the local remote-tracking refs.
4. The provenance lines are long (695-819 characters) — longer than the precedent's (~430). Each clause is a measured
   statement; shortening is an owner/orchestrator call (edit `provenance_line` in apply.py; the checks do not depend on the wording
   beyond its prefix and the no-new-token test).
5. Body text is untouched, so 680's diagram still says "landing in session 913" and 681's arithmetic counts to 913;
   the provenance lines say so. CODEX bodies' own mentions are untouched likewise.
6. `JOURNAL/mac-continuation-912-2026-09-28.md` is not in the merge worktree as of this run, though
   `META/session-912-continuation/` is; 682/683's provenance cites "that branch's journal". Another unit's file, but
   the citation is only true in the merged tree once it lands.
7. The main checkout's `.heartbeat-signals.json` is dirty (generated_at line only, MEASURED `git diff`); nothing is lost
   by replacing the file.

## 7. Files in this unit dir

heartbeats.merged.md · heartbeat-signals.merged.json · xrefs.tsv · CHECK.out · apply.py ·
dryrun-2026-10-05/ (diff, lint outputs, signals brief, heartbeat-renumbering.json mapping table, edited
.process-experiments.jsonl) · dryrun-2026-10-05.stdout · apply-path-test.fake-worktree.out · apply.py.firstrun-2026-10-04.bak

Apply: `python3 apply.py --out <SCRATCH_OUT> --scratch <DIR outside every worktree> --xrefs --apply --worktree /home/mischa/projects/.physproof-merge-s913`
then (orchestrator) `git add -- heartbeats.md .heartbeat-signals.json .process-experiments.jsonl`.
