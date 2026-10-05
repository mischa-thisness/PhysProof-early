# UNIT R3 — journals and the attributed records of the two-seat merge

Unit dir: `META/s913-mac-merge/resolve/R3/` in the merge worktree `/home/mischa/projects/.physproof-merge-s913`.
Refs: BASE `93871365e`, OURS `fa82c1040`, THEIRS2 `39e63df19` (sourcehut/main), CODEX `d9a7e1e9b`.
Resumed run of 2026-10-05 (MDT). Nothing tracked was touched in either checkout; nothing was
published, emitted, fetched, pushed, staged or committed. Statements are MEASURED unless marked
INFERRED or NOT CHECKED.

## 0. What the first run left, and what this run did with it

The first run (2026-10-04, cut off) left `build_journals.py`, the two merged journal files, the
two authored texts, a three-way diff set, seven record inputs plus alternatives, a record
generator for the event corrections, two small check tables and a 14-line REPORT. It had run
NO validation (empty `validation/`), written no `apply.py`, no `LANDING-STEPS.md`, nothing for
items (c), (d), (f). Its drafts are kept unchanged in `firstrun-2026-10-04/`.

Checked rather than trusted, then kept: the journal assembly (shape proofs re-run, see §1), the
structure of the record set, every factual clause of the record texts (table in §5.2).
Changed:

- Every text that dates the MERGE now says 2026-10-05 (note header, banner, record author
  suffix `Claude Fable · merge of 2026-10-05`, investigation id `two-seat-merge-2026-10-05`,
  evidence label). One date had to be kept OUT of that change: the Mac commit `3af4a3c40` is
  dated 2026-10-04 and stays so.
- Record 03/04 wording "its commits were not on the Mac seat's remote" replaced by what was
  measured: the Mac line's history never contained the Linux seat's commits (`origin/main`
  does contain them; whether the Mac seat could read `origin` was not measured).
- Record 02 gained the `.session-number` sentence (916 committed, 917 in the working tree),
  matching `MERGE-RECORD.md`.
- One generator for all inputs (`gen_records.py`) replaces the partial `gen_event_records.py`.

## 1. (a) JOURNAL/session-912.md — `session-912.merged.md`

Three-way facts (re-derived by `build_journals.py` at every run; it fails if a ref no longer
gives the blob ids it expects):

| version | blob | lines |
|---|---|---|
| BASE = OURS (the Linux seat never touched its closed journal again) | `9776bfc144fd2c616028ddb791aefd5c3df2dd36` | 348 |
| THEIRS2 | `2fb9328d40c02df0682af9e23f4cde273cd2d5e7` | 610 |
| CODEX | `6bf02bd484c44783cd9e544528ccfd5e3bf49d66` | 640 |
| MERGED (R3) | `de099ac5201fe2e941188b5903af842f11e765de` | 693 |

- BASE → THEIRS2: 9 lines removed, 271 added (`three-way/1-BASE_to_THEIRS2.diff`). The 271:
  five appended sections dated 2026-09-27 (lines 347–610) plus the rewritten list items. The 9
  removed lines are items 1–2 of "What should happen next" (8 lines) and the first line of
  item 3, whose number changed from 3 to 2 (`three-way/removed-by-mac-seat.BASE-lines.txt`).
  Which Mac commit did what: `6f4e0e1d2` (2026-09-27 13:46 −06:00) removed item 1 and added the
  Stone item below the support-probe item; `32aa06acd` (2026-09-27 18:15 −06:00) removed the
  support-probe item and renumbered (`git show <c> -- JOURNAL/session-912.md`).
- THEIRS2 → CODEX: a pure append of 30 lines; CODEX starts with THEIRS2 byte for byte
  (`three-way/2-THEIRS2_to_CODEX.diff`, `codex-appended-30-lines.txt`). So fleet-1 C6's
  "where they belong" is the end of the Mac file, where the branch put them.
- CODEX → MERGED: a pure append of 53 lines, the note `journal-src/session-912.note-2026-10-05.md`
  (`three-way/3-CODEX_to_MERGED.diff`). Whole change against BASE: `three-way/4-BASE_to_MERGED.diff`.

Resolution: MERGED = CODEX blob (= the Mac line's file as published + the branch's 30 lines)
+ one dated, attributed note block. Nothing of the Mac seat's text is deleted or altered
(asserted: MERGED starts with THEIRS2 and with CODEX byte for byte). The note quotes the
ORIGINAL three-item list verbatim (asserted: each of the 9 removed BASE lines occurs verbatim
in the note's quote), says which seat changed it, in which commits and when, says what became
of each item on both lines by commit date, and states the numbering map in three sentences.
The prepared resolution of fleet-1 D (`understand/D/apply/session-912.resolved.md`) was
written for the opposite policy and is not used.

Every date and commit in the note was re-measured this run (`git log --date=iso-strict`):
closing commit `93871365e` 2026-09-25; `000be0c94` 2026-09-25; `9639d6d50` 2026-09-25;
`460a785f1` 2026-09-29; `b17079352` 2026-09-29; `68b72f3cb` 2026-10-03; `3af4a3c40`
2026-10-04; first fetch of the Mac commits `refs/remotes/sourcehut/main@{2026-09-29 11:34:20
-0600}`, 16 s after the Linux seat's last commit (`fa82c1040`, 11:34:04).

NOT CHECKED: whether any journal linter of the merged tree objects to the appended note (no
repository script was run on it). The note contains no `\(` placeholder and no draft marker.

## 2. (b) JOURNAL/mac-continuation-912-2026-09-28.md — `mac-continuation-912-2026-09-28.merged.md`

MERGED = a one-paragraph blockquote banner + one blank line + the CODEX blob
(`2efb59cd345e5432ebb6d20ac1e1b4d1c0efd441`, 324 lines) byte for byte; 326 lines, blob
`2721b2197ec180ae6220c0c5adc11d8b497d78d3` (`three-way/continuation-CODEX_to_MERGED.diff`).
The banner (`journal-src/mac-continuation.banner-2026-10-05.md`) adapts fleet-1 C's prepared
banner to the decided policy: no "m" suffix; states the branch, that it never reached the Mac
main line, "merged 2026-10-05", heartbeats written as 674–677 are 682–685 while the Mac main
line's own 674–677 keep their numbers, pointer to `MERGE-RECORD.md`, authored by Claude Fable.
The task text said "merged 2026-10-04"; hard rule 7 of the resumed run (the merge commit is
dated 2026-10-05) is followed instead. MEASURED: the journal body cites heartbeats 674, 675
and 676 (lines 277–290 of the merged file), not 677. The file does not exist in the worktree
yet (apply creates it).

## 3. (c) Mac journals, art, records, events, template — no action

`checks/c-byte-identity.tsv`: for each of the 37 files (JOURNAL/session-913..916.md, their 8
SVGs, 12 JOURNAL/continuity/*.json, 12 JOURNAL/events/916/*.json, JOURNAL/TEMPLATE.md) the
THEIRS2 blob id, `git hash-object --no-filters` of the worktree file and the worktree index
entry are equal: 37 IDENTICAL, 0 different. No file exists under the worktree's
JOURNAL/continuity or JOURNAL/events that THEIRS2 lacks.

## 4. (d) The Linux seat's untracked art — `LANDING-STEPS.md`

Exact move, its preconditions, post-conditions and the reason it must run BEFORE the main
checkout is moved onto the merge commit are in `LANDING-STEPS.md`. Findings:

- Both untracked files equal the S2 backups (sha256 in LANDING-STEPS.md).
- The number 913 is hard-coded inside both SVGs: the footer "Session 913 · …" (desktop lines
  25, 77; mobile lines 28, 83). Reported, not edited.
- No script hard-codes the art's name; art is found by the `session-NNN` pattern. The only
  literal `session-913` in code is Mac-line tests that read the Mac seat's journal.
- Two landing hazards outside this unit are noted at the end of that file (`.session-number`
  913 in the main checkout until landing; a hook hint proposing "Heartbeat 674").

## 5. (e) Continuity records

### 5.1 Schema facts used (read in full at THEIRS2: `docs/SESSION-CONTINUITY.md`, `scripts/_session_continuity.py`, `scripts/session-record.py`)

- Kinds: session, investigation, followup, decision. A follow-up's subject kind is one of
  event, heartbeat, decision, investigation. A SESSION CAPSULE CANNOT be a follow-up subject,
  so the s913 and s914 capsules are followed up through the investigation that links them
  (`stone-correspondence`, which both capsules name in `investigation_ids`) and through the
  heartbeat-678 follow-up's subject.
- `author` is free text up to 128 characters (the Mac records use "Codex · …"), so the role
  suffix is allowed: `Claude Fable · merge of 2026-10-05`.
- The writer stamps `recorded_at` and `id` only when absent (`r.setdefault`). No input carries
  `recorded_at` (apply.py refuses one that does). Inputs DO carry a readable `id`, as all
  twelve Mac records do; `apply.py --no-ids` strips it and the tool then assigns a uuid
  (validated, scenario D).
- An event subject is either `{kind, id}` or the selector `{kind, session_id, target[, type]}`;
  a selector names one session id, hence one follow-up per session id.
- answered/resolved/verified follow-ups need evidence; local evidence paths must exist at add
  time and be under a public root.

### 5.2 The inputs (`records/`)

Default set, seven records:

| file | kind / subject | status | what it records |
|---|---|---|---|
| `01-two-seat-merge-investigation` | investigation `two-seat-merge-2026-10-05` | answered | the question and the one-sentence answer; sessions 912–917 |
| `02-numbering-map-followup` | followup → that investigation | answered | the full NUMBERING MAP; reserves 917 |
| `03-stone-correspondence-two-proofs-followup` | followup → investigation `stone-correspondence` | answered | both Stone proofs with dates and commits; the merged body; covers the s913/s914 capsules' sentences |
| `04-heartbeat-678-stone-dates-followup` | followup → heartbeat 678 | answered | additive note to Codex's date correction |
| `05/06/07-test-events-{913,916,917}-correction-followup` | followup → event selector (session id, target `observed`, type `note`) | revised | the leaked test payloads record no observation |

Alternatives, validated but not in the default set:

- `alt-event-by-id/a1..a6`: the same correction with subject `{kind: event, id}`, one per event
  id visible in the orchestrator's public read-back. Use INSTEAD of 05–07, never with them.
- `optional/o1-spectral-support-two-proofs-followup`: both spectral-support retirements. No
  Mac continuity record states that retirement one-sidedly (`git grep -il` for
  spectral support / vanishes_off_spectrum over THEIRS2 `JOURNAL/continuity`: no hit); the Mac
  journal text that does is answered by the session-912 note. So it is not in the default set.

Sentence-by-sentence check of the record texts against the staged worktree and git:

| claim | check | result |
|---|---|---|
| 17 commits `000be0c94..fa82c1040`, 2026-09-25..29 | `git rev-list --count 93871365e..fa82c1040`; first commit's parent is `93871365e` | 17; dates 09-25 (6) and 09-29 (11) |
| heartbeats written as 672 "the other ledger", 673 "the disguise was a derivative" | commit subjects `a0d7bbc2f`, `fa82c1040` | exact |
| CODEX branch 6 commits on `b5dbc9c23`, tip `d9a7e1e9b`, 2026-09-28 | `git rev-list --count`, `git merge-base 39e63df19 d9a7e1e9b` | 6; `b5dbc9c23` |
| twelve Mac continuity records; 12 events in the 916 archive | `git ls-tree` | 12; 12 |
| session-905 convention suffixed Mac sessions `m` and renumbered Mac heartbeats | `heartbeats.md` provenance lines "merged s905 … renumbered 661–6…" (read in R1's merged file, lines 610–829) | holds |
| `b17079352` turned the axiom into a theorem; section StonePortB, `stoneGroupB`, `generator_stoneGroupB`, `stonesEquivB` exist there | `git show b17079352:…StonesTheorem.lean` vs its parent | parent `axiom` (l. 2987), commit `theorem` (l. 3723) |
| `3af4a3c40` did the same on the Mac line; `68b72f3cb` did not | same, on the Mac commits; s913 capsule "no axiom retired" | parent `axiom` (l. 3079), commit `theorem` (l. 3271) |
| capsule quotes "The Stone bijection axiom remained open at this point" / "One axiom was retired" | the two record blobs | exact substrings |
| heartbeat-678 follow-up quote "the Stone retirement was session 914 on 2026-10-04" | the record blob | exact substring |
| merged tree: theorem body is the 2026-09-29 proof | worktree `StonesTheorem.lean` 3753–3759: `exact ⟨stonesEquivB, …⟩` | holds |
| section `StoneNativeBorelMac`; `expOp_eq_stoneOpB`, `unitaryGroup_eq_stoneGroupB` both `:= rfl` | worktree lines 3827–4448, 4285, 4288 | holds |
| Mac proofs of uniqueness and of the bijection kept as `example`s | worktree lines 4358–4420 ("The Mac line's proofs of the two statements both lines proved") | holds |
| spectral support: Mac `32aa06acd` 2026-09-27 first; Linux `460a785f1` 2026-09-29; merged body via BorelGradeUnbounded §10; Mac module kept | `git show` axiom→theorem at both commits; worktree `ItFromBitBridge.lean` 538–550; `BorelSpectralSupport.lean` present | holds |
| eight payloads queued and sent in one flush; ids 913 ×4, 916 ×2, 917 ×2; 2026-10-05T00:03:50Z–00:04:03Z | incident log (8 `emit_queued`, `queue_flush \| 8 sent`), the 8 payload copies | holds |
| 913 came from the Linux checkout's `.session-number` | main checkout `.session-number` = 913; the test's unassigned and fallback cases read the root's file | MEASURED value; mechanism INFERRED from the test source |
| six of them are public | orchestrator's saved read-back (`checks/live-events-readback.tsv`) | NOT measured by this unit (no network) |
| "Each renumbered entry carries a provenance line in heartbeats.md" | worktree `heartbeats.md` | NOT YET TRUE in the worktree (0 lines "Provenance (merged s917, 2026-10-05)"; the file is still `UU`); true of R1's `heartbeats.merged.md` (6 lines). PRECONDITION for submitting 01/02 |

Not claimed in any record: a build, replay or publication receipt for the merged tree.

### 5.3 Validation (`validate_records.py`, outputs in `validation/`)

Each scenario exports a fresh tree from THEIRS2 with `git archive … | tar -x` into
`/tmp/claude-1000/-home-mischa-projects-PhysProof/56d83e35-9b1e-40dd-9338-9d018650731e/scratchpad/R3/<scenario>/tree`
(asserted not inside any git worktree; `GIT_CEILING_DIRECTORIES` = the tree's parent), places
the cited evidence files at their relative paths (copies of the merge-worktree files; all five
exist there, so no placeholder was needed), then runs the Mac line's
`scripts/session-record.py add`, `check --session 916`, `check --session 917` and
`scripts/build-session-continuity.py`. Only those entry points were run, all read in full.

| scenario | adds | report after | warnings |
|---|---|---|---|
| A default 01–07 | 7 × exit 0 | 4 capsules, 3 investigations, 10 follow-ups, 2 decisions, 12 events | 0 |
| B 01–04 + a1–a6 | 10 × exit 0 | 4 / 3 / 13 / 2 / 12 | 0 |
| C default + o1 | 8 × exit 0 | 4 / 3 / 11 / 2 / 12 | 0 |
| D default, ids stripped | 7 × exit 0 (uuid file names) | 4 / 3 / 10 / 2 / 12 | 0 |
| E control: A with the 8 incident payloads placed in the scratch event archive | 7 × exit 0 | 20 events | 3 × `ambiguous_subject` (05, 06, 07) |
| F control: B with the same payloads | 10 × exit 0 | 20 events | 0; a1–a6 each `match_status=identified` |

In A: `check --session 916` → `{"ok": true, …}`; `check --session 917` → exit 1,
`"Missing authored session capsule for 917"` (expected until session 917's close-out; the
contract requires a capsule from 916 on). Follow-ups 02 and 03 are `identified` against their
investigations with `conflict=False`; both investigations keep `effective_status=answered`;
04 does not conflict with Codex's `verified` follow-up on heartbeat 678 (both affirmative;
heartbeat subjects are `unresolved` by design in the builder, as the Mac's own are); 05–07
are `unresolved` (the test events are not in the merged archive). The twelve Mac records are
byte-identical after the adds. `recorded_at` was stamped by the tool at run time
(2026-10-05T14:25Z in the scratch run). Negative controls (`validation/negative-controls.out`):
duplicate id, missing evidence, affirmative follow-up without evidence, hidden evidence path
and unknown field are each rejected with exit 1, so the validator can fail.

Baseline of the REAL worktree before any add (`validation/worktree-baseline-before-adds.session-continuity.json`,
built by the scratch copy of the builder with `--root` the worktree and `--output` in scratch):
4 capsules, 2 investigations, 4 follow-ups, 2 decisions, 12 events, 0 warnings.

### 5.4 Selector or event id for the correction (orchestrator's choice; default = selector)

- Selector form (05–07, default): what the task specified, the form the Mac seat's own event
  follow-up uses (`s915-journal-warning-followup-s916`), covers all eight payloads, depends on
  no read-back this unit could not measure.
- Its cost, from reading `dashboard/src/html/session-continuity.js:213-221`: a follow-up is
  shown on every event its subject matches, but labelled with its status only when exactly
  one event matches; with three public 913 events and two 917 events, 05 and 07 would render
  as "Unresolved link" (INFERRED from the source; no browser run). And if the test payloads
  were ever archived under JOURNAL/events, the builder would warn `ambiguous_subject`
  (scenario E, MEASURED).
- By-id form (a1–a6): each follow-up identifies exactly one event (scenario F), matching the
  contract's "Identify the exact … event". It covers only the six ids of the read-back; the
  other two payloads (`b0282d14…` 913, `2d878cae…` 916) were in the same flush but not in the
  read-back.

`apply.py --event-form by-id` stages a1–a6 as the default and moves 05–07 to `not-default/`.

### 5.5 Submission (not done by this unit or by apply.py)

Evidence files that must exist in the worktree before the adds (and must be IN the merge
commit, or the Mac seat's next report build will warn `missing_evidence`):

- `META/s913-mac-merge/MERGE-RECORD.md` (present, untracked: `META/s913-mac-merge/` is `??`)
- `META/s913-mac-merge/understand2/X1a/incident/main-activity-log-lines.txt` (present, untracked)
- `heartbeats.md` (present; must first carry the six s917 provenance lines — R1's file)
- `PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean` (present, staged)
- `tests/test-emission-identity.py` (present, staged)
- for `optional/o1` only: `PhysProof/Targets/ItFromBitBridge.lean`,
  `PhysProof/Analysis/UnboundedOperator/BorelSpectralSupport.lean`, `…/BorelGradeUnbounded.lean`

Commands (also written by apply.py to `META/s913-mac-merge/continuity-inputs/SUBMIT-COMMANDS.txt`):

```sh
cd /home/mischa/projects/.physproof-merge-s913
python3 scripts/session-record.py add --file META/s913-mac-merge/continuity-inputs/01-two-seat-merge-investigation.input.json
python3 scripts/session-record.py add --file META/s913-mac-merge/continuity-inputs/02-numbering-map-followup.input.json
python3 scripts/session-record.py add --file META/s913-mac-merge/continuity-inputs/03-stone-correspondence-two-proofs-followup.input.json
python3 scripts/session-record.py add --file META/s913-mac-merge/continuity-inputs/04-heartbeat-678-stone-dates-followup.input.json
python3 scripts/session-record.py add --file META/s913-mac-merge/continuity-inputs/05-test-events-913-correction-followup.input.json
python3 scripts/session-record.py add --file META/s913-mac-merge/continuity-inputs/06-test-events-916-correction-followup.input.json
python3 scripts/session-record.py add --file META/s913-mac-merge/continuity-inputs/07-test-events-917-correction-followup.input.json
python3 scripts/session-record.py check --session 916
```

`session-record.py add` writes one new file under `JOURNAL/continuity/` and nothing else; it
does not emit (`add_record` → `validate_record` → `atomic_create`; no subprocess, no network).
Records are create-only: a wrong record cannot be edited afterwards, only followed up. Review
the staged inputs before submitting. The adds stamp the time of submission.

## 6. (f) `.session-continuity.json`

`scripts/build-session-continuity.py` (27 lines, read in full). It reads, through
`build_report(root)`: `JOURNAL/continuity/*.json`, `JOURNAL/events/*/*.json`, the existence of
each record's local evidence paths, and `git -C ROOT rev-parse HEAD`. It writes exactly one
file, atomically:

```python
    output=args.output or args.root/'.session-continuity.json'
    fd,tmp=tempfile.mkstemp(prefix='.continuity-',suffix='.tmp',dir=output.parent)
    ...
        os.replace(tmp,output)
```

It cannot emit or publish: its only import beyond the standard library is
`from _session_continuity import build_report`, and the only subprocess in `build_report` is

```python
    try:revision=subprocess.check_output(['git','-C',str(root),'rev-parse','HEAD'],stderr=subprocess.DEVNULL,timeout=5).decode().strip()
```

(`_session_continuity.py` opens no socket and calls no script; its docstring: "No network,
inferred verdicts, or history rewrites.") Publication of the report happens elsewhere
(`scripts/push-dashboard.sh:1168` loads it; `scripts/refresh-dashboard-metrics.sh:39` rebuilds
it), not in this builder.

Command, after the adds and with all evidence files in place:

```sh
cd /home/mischa/projects/.physproof-merge-s913
python3 scripts/build-session-continuity.py
git add .session-continuity.json JOURNAL/continuity
```

Expected stdout: `Session continuity: 4 capsules, 12 archived events, 0 explicit warnings`.
Expected content (default set 01–07):

| key | before (worktree now = THEIRS2 blob `352593db…`) | after |
|---|---|---|
| sessions (capsules) | 913, 914, 915, 916 | unchanged (no 917 capsule) |
| investigations | 2 | 3 |
| followups | 4 | 10 (13 with the by-id set; +1 with o1) |
| decisions | 2 | 2 |
| events | 12 | 12 |
| events_omitted | 0 | 0 |
| warnings | 0 | 0 |
| JOURNAL/continuity files | 12 | 19 |

Each new follow-up: `evidence_valid: true`, `conflict: false`; `two-seat-merge-numbering-map-s917`
and `stone-correspondence-two-proofs-followup-s917` `match_status: identified`; the heartbeat
and event follow-ups `unresolved`. `source_revision` will be the worktree's HEAD at build time
(`fa82c1040…` while the merge is uncommitted); it cannot name the merge commit that contains
the file. The Mac line's committed report has the same property (its `source_revision`
`89dc79c94…` is the parent of the commit that carries it). A `missing_evidence` warning
means an evidence file of §5.5 is absent; an `ambiguous_subject` warning means test payloads
were archived under JOURNAL/events.

## 7. apply.py

`python3 apply.py --out DIR` (dry run, default) and
`python3 apply.py --apply --worktree /home/mischa/projects/.physproof-merge-s913`.
Writes `JOURNAL/session-912.md`, `JOURNAL/mac-continuation-912-2026-09-28.md` and
`META/s913-mac-merge/continuity-inputs/` (inputs + `SUBMIT-COMMANDS.txt`). It re-derives the
journal bytes from the git blobs at run time, refuses the main checkout, refuses an
unrecognised state of either journal file, is idempotent, and does not submit, stage, commit
or run any repository script.

- Dry run: `checks/apply-dryrun.out`, tree saved in `dryrun-2026-10-05/`; its two journals are
  byte-identical to the unit's merged files; refusals with no arguments, on the main checkout
  and on a non-worktree all exit 1 before any write.
- Apply path: exercised against a FAKE linked worktree of a scratch repository
  (`checks/apply-path-test.fake-worktree.out`): apply, idempotent re-apply, refusal of an
  unknown journal state, refusal of a main checkout, `--event-form by-id --no-ids`.
  It has NOT been run against the real merge worktree.
- Disclosure: creating that scratch repository ran one `git commit` there, which triggered the
  user's global pre-commit hook (`core.hooksPath = ~/.config/git_hooks`, a gitleaks scan of the
  staged diff plus a blocked-string scan; read afterwards, local only). I had not read it
  before it ran.

After `--apply` the orchestrator still has to: `git add` the two journals and the staging
directory; submit the records; rebuild and stage `.session-continuity.json`; do the art move
of `LANDING-STEPS.md` in the main checkout before landing.

## 8. Decisions taken in this unit

1. Merge date 2026-10-05 everywhere a text dates the merge, including the banner the task
   text dated 2026-10-04 (hard rule 7).
2. session-912.md: CODEX blob + appended note; the Mac wording is not touched in place.
3. Investigation + follow-up for the numbering map, because the investigation schema has no
   answer field; the investigation's question carries a one-sentence answer.
4. Capsule follow-ups routed through the `stone-correspondence` investigation and the
   heartbeat-678 follow-up subject, because a capsule cannot be a subject.
5. Event corrections: selector form as default, by-id as validated alternative (§5.4).
6. Spectral-support record kept optional (no Mac continuity record to follow up).
7. Readable ids supplied; `--no-ids` available.
8. Status `revised` for the event corrections (non-affirmative; the contract's "Revised/open
   followups retain uncertainty"), `answered` for the others.
9. The 917 art stays untracked at landing.

## 9. Not done / not checked

- No record submitted; apply.py not run on the real worktree; nothing staged.
- No network: the public visibility of the six events rests on the orchestrator's read-back.
- No browser run of the continuity page; the "Unresolved link" rendering is from source.
- No repository linter, test or build run on the merged journals or records in the worktree.
- `MERGE-RECORD.md` says "see the sections appended below at commit time": the records cite
  that file as it will be at submission; its final text was not available to check.
