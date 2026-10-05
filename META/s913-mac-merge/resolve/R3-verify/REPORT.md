# R3-verify — independent skeptic for unit R3 (journals and continuity records)

Started 2026-10-05 (MDT). Nothing tracked touched; no repo script run inside any worktree; no lake/lean; no network.
All statements MEASURED by my own commands unless marked INFERRED.

Verdict: **sound-with-fixes**. The two journal files, the "no action" claim, the apply script and the
rebuild command survived every attempt to refute them. Four defects are in the record TEXTS and the
submit path; they matter because stored records are create-only. Exact replacements are in `fixes/`.

Layout: `scripts/NN_*` are my checks, `checks/NN_*.out` their outputs (01 re-creates `blobs/`, which I
deleted at the end: verbatim copies of repository files), `fixes/` the proposed corrections.
Scratch runs were under `/tmp/claude-1000/-home-mischa-projects-PhysProof/56d83e35-9b1e-40dd-9338-9d018650731e/scratchpad/R3-verify/`
(outside every git worktree, `GIT_CEILING_DIRECTORIES` set). Repository scripts I ran, all read in full
first and only there: `scripts/session-record.py` (add, check), `scripts/build-session-continuity.py`,
both from a `git archive 39e63df19` export. Also run (read-only): R3's `apply.py` dry run with `--out`
in scratch, the orchestrator's `resolve/curate_evidence.py` (prints a list). Not run: lake, lean, any
emit/sync/deploy script, any git write command, any network call.

## 1. JOURNAL/session-912.md — not refuted (MEASURED: scripts 01-04)

- Blobs: BASE = OURS `9776bfc1…` 348 lines; THEIRS2 `2fb9328d…` 610; CODEX `6bf02bd4…` 640; merged
  `de099ac5…` 693. Merged starts with THEIRS2 byte for byte and with CODEX byte for byte; the tail is
  exactly `journal-src/session-912.note-2026-10-05.md` (53 lines). So no line of the Mac's published file
  and none of CODEX's 30 lines is missing or altered.
- Original local text: the 11 quoted lines of the note equal `"> " + BASE lines 293-303` exactly. It is
  restored as a QUOTATION in the appended note, not in place; the Mac seat's rewritten list stands in the
  body untouched (that is the reading consistent with decision 1).
- Attribution, checked with `git log`/`git show` per commit over `93871365e..39e63df19` (six commits
  touch the file): `6f4e0e1d2` (2026-09-27T13:46:25-06:00) removed item 1 (6 lines) and the first line of
  item 2 (renumbered to 1), added one sentence to it and the Stone item below; `32aa06acd`
  (2026-09-27T18:15:50-06:00) removed the support-probe item and renumbered 3 to 2. The other four commits
  only append. The note's account is true. It omits that `6f4e0e1d2` also renumbered item 2 to 1 and added
  a sentence that `32aa06acd` removed again; nothing published is affected.
- "five sections dated 2026-09-27": five `## … — 2026-09-27` headings (lines 347, 384, 463, 533, 577). True.
- Every commit date and id in the note re-measured (`checks/04_note_facts.out`). First fetch of the Mac
  commits: `refs/remotes/sourcehut/main@{2026-09-29 11:34:20 -0600}: fetch -q sourcehut: fast-forward`,
  16 s after `fa82c1040` (11:34:04). None of the 17 local commit messages or diffs mentions the Mac work
  (`checks/07_independence.out`). `d9a7e1e9b` is not an ancestor of `39e63df19`.
- Heartbeats 672 and 673 are named at merged lines 552 and 604, inside the 2026-09-27 sections. True.

## 2. JOURNAL/mac-continuation-912-2026-09-28.md — not refuted (MEASURED: 01, and grep of the body)

Merged = banner (1 paragraph + 1 blank line) + CODEX blob `2efb59cd…` byte for byte. Banner facts hold:
six commits on `b5dbc9c23`; branch not in the Mac main line; the body cites heartbeats 674 (l. 274-277
of the CODEX file), 675, 676 and not 677; "allocates no session number" (CODEX file line 9-10). No
wording of the other policy (no `m` suffix, no "2026-10-04" merge date) in banner, note or records.
No script addresses the file by name or globs `JOURNAL/*.md`.

## 3. "No action" for the Mac journals, art, records, events, template — confirmed (MEASURED: 13)

For every JOURNAL path of `git diff --name-status 93871365e 39e63df19` plus TEMPLATE.md (40 rows):
THEIRS2 blob == `git hash-object --no-filters` of the worktree file == index entry, stage 0. 40 of 40.
Nothing extra and nothing missing under JOURNAL/continuity and JOURNAL/events. One path R3's 37-file
table does not list is in the Mac delta: `JOURNAL/activity.log` (identical in the worktree; unit R2 owns it).

## 4-6. Records

Acceptance (MEASURED, `checks/validate/validate.log`): each default input is accepted by the Mac line's
validator; 12 Mac record files byte-identical afterwards; 0 warnings; the only changed Mac row is
`stone-correspondence-retrospective-s916.followup_ids` (gains R3's follow-up; `effective_status` stays
`answered`); `check --session 913` and `916` ok; `917` fails only for the missing capsule. No id collides.
02 and 03 are `identified`; 04 is `unresolved` as every heartbeat follow-up is by the builder's design
(Codex's own are); 05-07 and a1-a6 are `unresolved` because the test events are not in the tree's archive.

Facts confirmed against primary sources (scripts 04, 07-10, 12, 15, 17 and the incident files):
17 local commits 2026-09-25 (6) / 2026-09-29 (11); heartbeat titles and dates; CODEX heartbeats 674-677
dated 2026-09-28 under "session 912"; the decided map in R1's merged file (680/681, 682-685, six s917
provenance lines; Mac 672-679 byte-identical to `39e63df19`); the s905 `m`-suffix convention; the Stone
axiom is `axiom` at `b17079352^`, `68b72f3cb`, `3af4a3c40^` and `theorem` at `b17079352` and `3af4a3c40`
with a textually identical statement and an identical `StonesBijectionNontrivialProperty`; the worktree
body equals the `b17079352` body; `section StonePortB` (2949-3708) holds `BorelPVM.stoneGroupB` (3158),
`BorelPVM.generator_stoneGroupB` (3424), `stonesEquivB` (3677); `section StoneNativeBorelMac`
(3827-4448) holds `BorelPVM.expOp_eq_stoneOpB` (4285) and `BorelPVM.unitaryGroup_eq_stoneGroupB` (4288),
both `:= rfl`, and the Mac proofs as `example`s (4364 and 4414, under the heading at 4354); the capsule and follow-up quotes are exact
substrings; spectral support likewise (`32aa06acd`, `460a785f1`, worktree body == `460a785f1` body,
"§10" is a doc heading of BorelGradeUnbounded.lean, line 1587); incident: 8 `emit_queued` lines, one
`queue_flush | 8 sent`, payload copies 913 x4 (two with agent `codex`), 916 x2, 917 x2 (`claude-fable`,
`review`), timestamps 00:03:50.099Z .. 00:04:03.646Z; main `.session-number` = 913. From the
orchestrator's saved read-back (local file, mtime 2026-10-04 18:38:11 -0600, 400 events back to
2026-09-19): exactly six events with target `observed`, the six ids of a1-a6.

Evidence paths (MEASURED, `checks/06_evidence_paths.out`): all exist in the worktree, none is or
traverses a symlink, none is ignored. `META/s913-mac-merge/MERGE-RECORD.md` and
`…/understand2/X1a/incident/main-activity-log-lines.txt` are untracked; `curate_evidence.py` lists both
(and the 8 payload copies), so they reach the commit only if the orchestrator stages that list.
`heartbeats.md` exists but is `UU` with 3 marker lines and 0 s917 provenance lines today.

### Defects

**D1 (major) — record 02 claims a reservation that nothing enforces.** Text: "this record reserves the
number until that session's close-out". MEASURED: `scripts/start-session.sh:68-74` allocates
"highest plain-numeric JOURNAL/session-N.md + 1"; it reads neither `.session-number` nor continuity
records; `session_helpers.py continuity-check --phase open` checks session N-1 only. With `.session-number`
916 and no `JOURNAL/session-917.md` in the merge commit, the next `make session` on EITHER seat yields
917. A follow-up is not shown in briefings; an OPEN DECISION is (`scripts/extract-carryforward.py`
`pending_decisions`, printed by `compose-briefing.py:2640`). Fix: the reworded 02 in `fixes/records/`
and, if the orchestrator adopts it, `fixes/records/proposed/08-session-917-allocation-decision.input.json`
(accepted by the validator; listed as pending beside the two Mac decisions: `validate-fixed.log`).

**D2 (major) — selector-form correction 07 sits on an OPEN session.** Subject
`{event, session 917, target observed, type note}` matches ANY such event of session 917, now or later.
MEASURED in scratch (`checks/validate/selector-capture.log`): after one later note/observed event of
session 917 is archived, `test-events-917-correction-followup-s917` becomes `match_status=identified`
with that event and no warning; the record then tells readers a genuine observation "record[s] no
observation". 05 has the same exposure while the main checkout still falls back to 913. The by-id set
resolves each to exactly one public event and cannot capture another. Fix: stage with
`apply.py --event-form by-id` (a1-a6, the six public ids), after the text fix of D4.

**D3 (major) — the submit path fails open.** MEASURED (scenario D): with the worktree's CURRENT
conflicted `heartbeats.md`, `session-record.py add` accepts 01 and 02 (it checks existence only). The
preconditions are comments in SUBMIT-COMMANDS.txt. Nothing stops submitting both event sets (scenario G:
13 adds accepted, 0 warnings). Fix: run `fixes/pre-submit-check.sh ROOT [STAGE_DIR]` first (read-only;
FAILS on the worktree today with 11 named failures, PASSES on a scratch tree in the intended state,
FAILS again after a partial submit: `checks/23_*.out`, `24_*.out`).

**D4 (major) — record 02 says "The label was not rewritten"; sibling units rewrite it.** MEASURED: R1's
`heartbeats.merged.md` (the record's own evidence file) changes the session field of 680 and 681 from
"session 913" to "session 917"; R2 re-keys 40 activity-log marker lines, `created_session` of
`pexp-913-01/-02` and `measured_session` of `pexp-905m-03` (ids kept). Fix: reworded sentence in
`fixes/records/02-…` ("Where the label is part of a name or of authored text it was kept … Machine-read
session fields … were re-keyed"). It is true only if R1 and R2 are applied as delivered; re-read it at
submission.

**D5 (minor) — incident wording.** (a) a1-a6: "Seven more payloads of the same run" is false: two runs,
18:03:50 and 18:04:03 local, four queued payloads each (incident log). (b) 05-07: "re-ran that test"
hides the same fact. (c) all nine: "The original event(s) remain part of the record" copies Codex's
phrase, but these events are NOT in the repository's JOURNAL/events archive (moved to
`understand2/X1a/incident/main-JOURNAL-events/`), and only six of eight were in the public read-back.
Fix: `fixes/records/` texts.

**D6 (minor) — record 02 states a future state as present.** "917 is written in the Linux seat's working
tree": at submission the main checkout holds 913 (MEASURED); 917 is written at landing. Fixed text:
"… is written into the Linux seat's working tree when the merge lands there."

**D7 (minor) — "independent".** 03 "two independent proofs", o1 "proved independently": what was measured
is that neither history contained the other's commits and that the Linux seat fetched after its last
commit; whether the Mac seat could read `origin` (forgejo; holds the Linux commits since 2026-09-25
20:04 and 2026-09-29 11:34) was not measured by anyone. Fixed text says "separately committed".

**D8 (minor) — LANDING-STEPS.md.** (a) Last bullet says the 28 `session_913` lines of the main
activity log are "not edited"; R2's merged log re-keys exactly those markers (28 `session_913` among its
40 rewritten lines). (b) The only second copy of the Linux art is `understand/S2/backup/`, which
`curate_evidence.py` skips (`backup` directory, `.svg`); it disappears with the merge worktree. (c) It
names "a forced checkout" as destructive; `git reset --hard <merge>` is equally so (git documents that
untracked files in the way of tracked ones are deleted). INFERRED, not tested: I ran no git write command.
Fix texts are in the structured result.

Not defects, for the orchestrator: the texts date the merge 2026-10-05 (note, banner, author string,
investigation id, record text); a commit on another local day falsifies them (the guard checks the date).
Commit dates in the records are local (-06:00) dates; `68b72f3cb` is 2026-10-04T00:33Z. Record 01 lists
sessions 912-917, so in the dashboard's view of that investigation the two open Mac decisions of session
915 appear as "Session-level context" (source reading of `session-continuity.js:279-285`; no browser run).

## 7. Rebuild of .session-continuity.json — safe (MEASURED by reading; 05)

Worktree copies of `build-session-continuity.py`, `_session_continuity.py`, `session-record.py` are the
THEIRS2 blobs. Imports: standard library plus `_session_continuity` (no stdlib-shadowing file in
`scripts/`). One subprocess: `git -C ROOT rev-parse HEAD`. One write: `ROOT/.session-continuity.json`
through `mkstemp` in the same directory and `os.replace` (file mode becomes 0600; git does not track
that). No emit, no socket, no write outside the tree. `source_revision` will be `fa82c1040` (worktree
HEAD), as R3 says; the Mac's committed report likewise names its parent `89dc79c94`.

## 8. LANDING-STEPS.md — sound; see D8

MEASURED: both untracked SVGs have the stated sizes, sha256 and blob ids and equal the S2 backups; the
THEIRS2 blobs of the same names are `0e2e67b3…` / `e63de95c…`; no `session-917*` exists in main, THEIRS2
or CODEX; of main's 571 untracked files only these two collide with paths tracked at THEIRS2 or CODEX;
neither name is ignored. The steps never write a `session-913` path, refuse when the names are already
tracked (so the Mac's art cannot be moved by mistake after landing) and use `mv -n`. R2's landing uses
`git merge --ff-only`, which stops on the untracked files instead of overwriting them. No script writes
session art by number (the agent does), so after landing the protection of the Mac's tracked 913 art is
only that `.session-number` reads 917 and the agent knows it.

## Not checked

No network: nothing about the live site beyond the orchestrator's saved read-back. No lake/lean: Lean
claims are source text; the orchestrator's `build-3.log` ends "Build completed successfully (8760 jobs)"
(tail read, not re-run). No browser run of the continuity page. No git write command, so git's refusal
to land over untracked files is INFERRED. `MERGE-RECORD.md` is not final ("sections appended below at
commit time"); I checked the text present today.
