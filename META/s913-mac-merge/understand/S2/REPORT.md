# Unit S2 — session numbering, journals, per-session records

Refs: BASE 93871365e, OURS main fa82c1040, THEIRS sourcehut/main bcf4c0c76. All MEASURED unless marked.

## 1. JOURNAL/ on THEIRS (git diff --name-status BASE THEIRS -- JOURNAL/)

| status | path | bytes on THEIRS | what |
|---|---|---|---|
| M | JOURNAL/activity.log | (+364 lines) | append-only event log |
| M | JOURNAL/session-912.md | 36780 (+280/-9) | shared s912 journal; Mac rewrote "What should happen next" items 1-2 and appended four dated 2026-09-27 "continuation" sections (dashboard audit; Borel calculus landing; spectral-support retirement; animated explainer + reader-feedback revision) |
| A | JOURNAL/session-913.md | 13532 | Mac session 913, 2026-10-03, Stone generator uniqueness |
| A | JOURNAL/session-913.svg | 8434 | Mac art |
| A | JOURNAL/session-913.mobile.svg | 7956 | Mac art |
| A | JOURNAL/session-914.md | 13867 | Mac session 914, 2026-10-04, Stone correspondence |
| A | JOURNAL/session-914.svg | 6020 | |
| A | JOURNAL/session-914.mobile.svg | 5063 | |
| A | JOURNAL/session-915.md | 11700 | Mac session 915, 2026-10-04, dashboard Progress view (has YAML frontmatter `sorrys_proved: 0`) |
| A | JOURNAL/session-915.svg | 3072 | |
| A | JOURNAL/session-915.mobile.svg | 3094 | |

OURS changed NOTHING under JOURNAL/ in commits (git diff --stat BASE main -- JOURNAL is empty). OURS has no session-913.md.

Main checkout UNTRACKED local art (Sep 29 11:48): JOURNAL/session-913.svg 6722 bytes sha256 d78c4641..., JOURNAL/session-913.mobile.svg 6517 bytes sha256 8cacfb8a...
THEIRS same paths: 8434 bytes sha256 221caa0f..., 7956 bytes sha256 3c4b6aad... => DIFFERENT IMAGES, path collision confirmed.

Precedent (git show --stat): 8b0a50c80 added JOURNAL/session-90{2,3,4,5}m.{md,svg,mobile.svg}; 3e520c71e added JOURNAL/session-911m.{md,svg,mobile.svg}. Un-suffixed names stayed with the local line.
Precedent banner, s905 form (JOURNAL/session-905m.md line 1, no frontmatter, banner is first line then blank then `# Session 905 — ...`):
> **Provenance (merged s905, 2026-09-18).** This is the *Mac seat* line's session 905, written on a machine that pushed only to sourcehut (it could not reach the local Forgejo `origin`). Both lines numbered sessions 902–905 independently; in the merged history the Mac line's sessions carry an `m` suffix (this file was `JOURNAL/session-905.md` on sourcehut/main). The same-numbered file without the suffix is the other line's session.
Precedent banner, s911 form (JOURNAL/session-911m.md: frontmatter lines 1-6 kept with `session: 911` UNCHANGED, blank, banner at line 8, blank, `# Session 911 — ...` heading UNCHANGED):
> **Provenance (merged s911, 2026-09-25).** This is the *Mac seat* line's session 911 (2026-09-22), written on a machine that pushes only to sourcehut. ... Content below is unchanged.

### 1b. Deliverables for section 1 (all in this unit dir)
- files/session-913m.md, session-914m.md, session-915m.md: THEIRS content + provenance banner (diff vs THEIRS = banner + blank line only; MEASURED by diff). 913/914 follow the s905 form (banner line 1); 915 has YAML frontmatter so follows the s911 form (banner after frontmatter).
- files/session-912.md: THEIRS + banner inserted before "## Dashboard audit continuation — 2026-09-27". The Mac line REWROTE items 1-2 of "What should happen next" in this (shared, already closed) journal; the banner quotes the 8 replaced BASE lines so neither side's text is lost. Precedent for Mac edits to a shared journal: 3e520c71e took the Mac line's 4 added lines in session-910.md with no banner.
- files/BANNERS.md: the four banner texts.
- backup/session-913.svg, backup/session-913.mobile.svg: byte copies of the main checkout's UNTRACKED local art (sha256 match, MEASURED).
- The merge worktree currently has THEIRS' files staged under the un-suffixed names (git status: `A JOURNAL/session-913.md`, `.svg`, `.mobile.svg`, 914, 915). If the merge commit kept those paths, landing it in the main checkout would hit the untracked local SVGs (git refuses to overwrite untracked files) and local session 913 could not write its own journal. After the renames the merge commit contains no JOURNAL/session-913.* path, so the untracked local art is untouched and remains the un-suffixed session-913 art.

## 2. Other session-keyed records on THEIRS (git diff BASE THEIRS)

| store | Mac records | local same key? | precedent / action |
|---|---|---|---|
| .proof-kind-history.jsonl | 3 rows `{"session": 913|914|915, "date": "2026-10-04T..."}` | YES in DIRTY tree: `{"session": 913, "date": "2026-09-29T16:21:45..."}` (and the 912 row's date changed); HEAD has none | s905 re-keyed to "902m".. (HEAD lines 321-327); s911 did NOT re-key (two int-911 rows). Re-key "913m","914m","915m". Writer/reader push-dashboard.sh:1017-1040 keys rows by session and sorts with `_sess_order` (N < "Nm" < N+1) - present on OURS and THEIRS. |
| .retrospective.json | 3 records session 913/914/915; THEIRS also dropped 796/798/799 (writer keeps last 100) and has NO 912 record | DIRTY tree adds 912, drops 796; no 913 yet | s905 kept "903m","904m" (102 records). Re-key; keep OURS list whole. retrospective.py:287 compares with `!=`, no sort: safe for str keys. |
| .journal-quality.json | entries "913","914","915" (scores 92/95/99), count 813->816 | no (file untouched by OURS, clean in main) | s905: "902m".."905m" (HEAD lines 15718-15820). journal-quality.py:507 `session-(\d+m?)\b` and :517 `fullmatch(r'\d+m?')` present on OURS. |
| JOURNAL/activity.log | 364 appended lines (pure tail append, MEASURED); session_start for session_913/914/915 | DIRTY tree: 3701 local lines appended to the same BASE prefix (pure append), incl. `session_start | session_913` x4 | s905 relabelled (`session_905m`, `session 905m`, `| 905m |`: activity-archive/activity-2026-09.log:21166ff); s911 did not. Relabel + ORDER: Mac block must sit BEFORE the local tail (see risk R3). |
| heartbeats.md | Mac heartbeats 672-678; 674/675 labelled "session 913", 676/677 "session 914", 678 "session 915"; 672/673 "session 912" (2026-09-27) | OURS has its own 672, 673 (session 913, 2026-09-29) -> NUMBER collision on 672/673 | s905: Mac heartbeats renumbered after main's, label suffixed m, provenance line under the title (heartbeats.md:353-355). Renumbering is the heartbeat unit's; label re-key listed in PLAN.tsv. |
| .emission-compliance.json | none (only "updated") - both sides' sessions list ends 906,909,910,911,912 (50 entries) | - | take OURS |
| .process-experiments.jsonl | none (file unchanged on THEIRS) | OURS added pexp-913-01, pexp-913-02 (local) | take OURS; no collision |
| .proposals.json | 3 proposals auto-expired 2026-10-04T00:32:05Z (status only; no session key) | untouched by OURS | proposals unit |
| .roads.json | unchanged on THEIRS | unchanged | - |
| .proof-metrics-db, .audit-db, .effort-summary.json, data/experiment-benchmark.json | timestamp / regenerated; no session key | all DIRTY in main | state unit (main's side, regenerate) |
| .emission-analytics.json ("max_session": 914), .heartbeat-signals.json ("session": 913..915), .strategy-index.json ("session": 913/914 x24) | regenerated from journals/logs | - | main's side + regenerate. NOTE strategy-index.py:120 uses `session-(\d+)` so after regeneration the Mac 913m insights are attributed to int 913 (pre-existing behaviour for 902m-905m). |
| data/progress-evidence.json, .progress-observatory.json (NEW Mac files) | curated entries `"session": 914`, label "Session 914 · Stone correspondence" | - | keep numeric (progress.js:128 poCount rejects non-numbers); content question (it credits Mac session 914 with the Stone retirement that OURS also did in s913) belongs to the dashboard unit. |
| CLAUDE.md | "915 sessions", Next Priority from Mac 915 journal, "Session 914 predicted ..." | - | regenerated block: take OURS |
| README.md / ROADMAP.md | AUTO-STATE:session 912 -> 915 | DIRTY in main | take OURS; regenerated |
| docs (AXIOM-LEDGER "retired s914", DISASTER-RECOVERY "session-914 rclone ...", glossary.js "session 914 completes ..."), Lean docstrings in StonesTheorem.lean / MathLibDebt.lean ("s914") | prose | - | where ported, suffix: s914m / session 914m (precedent CLAUDE.md:70 "s904m", glossary.js:2615 "Session 904m") |

"Five readers" (8b0a50c80 message: "Five readers get small fixes so the string "Nm" session keys neither crash a sort (emission-analytics, push-dashboard, backfill-compliance) nor get silently dropped on the next write (journal-quality — reproduced 808 → 805 before the fix), nor misparse (mark-briefing-ingested)."). All five still present on OURS (MEASURED by grep): push-dashboard.sh:1033 `_sess_order`; emission-analytics.py:49 `_session_sort_key` (used :244,:289,:290); backfill-compliance.py:87,:133; journal-quality.py:507,:517; mark-briefing-ingested.sh:207. Also effort-session-audit.py:122-126 (whole-token match, "913m" is not 913). scripts/push-dashboard.sh on THEIRS still has `_sess_order` (line 1033).

NEW relative to both precedents - the Mac line is numerically AHEAD (914m, 915m > local 913). Simulated on a scratch copy of the post-merge journal listing (patches/reader-fixes.simulation.out, MEASURED):
- journal_utils.journal_sort_key (number first, plain breaks ties) returns session-915m.md as "the latest journal" even after local session-913.md exists. Consumers: update-claude-context.sh:103,138 (CLAUDE.md Next Priority + Recently Proven), session_helpers.py:286, end-session.sh:1848, superend-session.sh:975,1029. Lasts until local numbering reaches 915.
- update-claude-context.sh:129 SESSION_COUNT = max of every digit run in the filenames = 915 -> CLAUDE.md "915 sessions" while .session-number/AUTO-STATE say 913.
- push-dashboard.sh:1471 `sort -V | tail -1` picks session-915m.md, the sed then yields EMPTY, so the post-push presence verification is silently skipped.
- Safe as-is (numeric-only filters, `m` files ignored): start-session.sh:68-72, end-session.sh:102-108, session-loop.sh:630, deploy-dashboard.sh:957, compose-briefing.py:2228, llm-narrative-synthesis.py:147, budget-capsule.py:87, temporal-check.sh:92, effort-session-audit.py:76.
- mtime-based selectors (`ls -t JOURNAL/session-*.md | head -1`: end-session.sh:81,751,933,950,972,1014,1078,1387; superend-session.sh; generate-journal-stub.sh:25; status.sh:79): the three m journals get the landing time as mtime; local JOURNAL/session-913.md must be written or touched AFTER the merge lands, otherwise SID resolves to 913/914/915 from an m file (`grep -oE '[0-9]+' | tail -1` on "session-915m.md" = 915) and end-session.sh:1389-1411 computes EXPECTED_SID from it.
Proposed fixes: patches/reader-fixes.patch (not applied).

PRE-EXISTING, MEASURED on the live dashboard (GET https://physproof.thisness.us/api/sessions, 914 entries): ids 902, 903, 904, 905, 911 show the MAC line's goal text ("A directed track ... Tegmark", "Audit the published dashboard ..."), ids 913/914/915 are the Mac sessions. Cause (INFERRED from push-dashboard.sh:1328 `re.search(r'session-(\d+)', path)`): session-NNNm.md and session-NNN.md both get session_id "NNN" and the later one in sorted(glob) order (the m file) wins. After this merge the local session 913 journal will be pushed and then overwritten by 913m in the same way.

## 3. .session-number
BASE 912, OURS HEAD 912, THEIRS 915, main working tree 913 (dirty), merge worktree currently 915 (auto-merged, staged `M`).
Precedent: 8b0a50c80 merged=904 with p1(main)=904, p2(Mac)=905; 3e520c71e 911/911/911 -> main's blob both times.
Merged value: 912 (OURS HEAD blob). Then the file is unchanged between main HEAD and the merge commit, so landing leaves the main checkout's dirty 913 in place; local session 913 closes as 913 (end-session.sh:102-103 reads .session-number) and the next `make session` computes max plain-numeric journal + 1 = 914 (start-session.sh:68-74; the `grep -E '^[0-9]+$'` filter drops 913m/914m/915m - MEASURED in the simulation: 912 before the local journal exists). If the merge commit carried 915: README/ROADMAP AUTO-STATE:session would read 915 and end-session would look for JOURNAL/session-915.md.
Consequence to accept: local sessions 914 and 915 will be numbered alongside 914m/915m (that is what the suffix is for), and the Mac seat, after pulling, will again compute its next number from the plain journals (914), i.e. the two seats will collide again until one of them changes how it allocates numbers.

## 4. "Sessions completed" counters
- CLAUDE.md `### Sessions Completed` <- update-claude-context.sh:129-131,185 (max digit run over JOURNAL/session-*.md names). OURS 912; THEIRS 915. After merge + local close-out, unpatched: 915; with patch: 913.
- README.md / ROADMAP.md `AUTO-STATE:session` <- update-doc-state.py:90-94,107 = contents of .session-number. After merge + local close-out: 913.
- `AUTO-STATE:journals`-style count <- update-doc-state.py:369-371 = number of JOURNAL/session-*.md files: 843 on OURS today -> 846 after the three m journals -> 847 once session-913.md is written (scratch simulation counted 847).
- .journal-quality.json "count": 813 (OURS) -> 816 after re-key.

## 5. CODEX branch (d9a7e1e9b, not in THEIRS) - for whoever decides on it
git diff b5dbc9c23 d9a7e1e9b: adds JOURNAL/mac-continuation-912-2026-09-28.md (324 lines; name does not match session-*.md so no reader picks it up), +30 lines in JOURNAL/session-912.md ("## 2026-09-28 Mac continuation"), its own heartbeats 674-677 labelled "session 912" (a THIRD numbering of 674-677), .session-number 912. No session re-key needed if it is merged; heartbeat renumbering is.

## Hypothesis verdict (unit S2)
Holds for journals and stores with these precise exceptions: (a) .journal-quality.json and the three m journals + art are Mac-only content, taken from THEIRS under new names/keys; (b) JOURNAL/session-912.md and JOURNAL/activity.log are not conflicted - git already took THEIRS - so "start from OURS" must be read as "THEIRS' appended text is kept, bannered/relabelled"; (c) .session-number silently auto-merged to THEIRS' 915 and must be put back; (d) the precedent readers do not cover a Mac line that is numerically ahead.
