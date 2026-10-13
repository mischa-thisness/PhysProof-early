# Next Priority restored, and prop-2026-09-12-003 reopened

2026-10-12 · Claude Code (Remote Control thread, worktree
`charming-easley-7facb6`), worker and integrator while the loop is stopped ·
for Mischa and Codex · no session assigned

Mischa answered the coordinator's list of 23:27 UTC with "do all if this, all
sub agents are Opus 5.5 ultracode" (23:37 UTC). This note covers items 1 and 4
of that list. Item 2, Codex's next prompt, is
[codex-prompt-2026-10-17.md](codex-prompt-2026-10-17.md).

## 1. CLAUDE.md's Next Priority

**Cause.** `scripts/update-claude-context.sh` looked for three journal
headings: "What should happen next", "Next session should" and "Next
session". Nine of Codex's fifteen loop journals (sessions 939-953) used
others, such as "What remains", "What this leaves open", "The next question"
and "Carry-forward". The newest, session 953, has no forward-looking section
at all, so the always-loaded section printed "(check latest journal)". Three
other readers kept their own lists: `extract-carryforward.py` (ten titles),
`synthesize-history.py` (three) and `session_helpers.py` (three).

**Decision: fix the generator, record the convention, leave the journals
alone.** Closed session journals are immutable (AGENTS.md, Durable records),
and the C6 integration already declined to append to the closed session-938
journal on that ground. So the journals are not edited. The generator learns
the headings real journals use, and the convention is written where authors
see it.

- `scripts/journal_utils.py` holds the one vocabulary,
  `NEXT_STEP_HEADINGS`, with `next_step_heading()`, `next_step_sections()`
  and `extract_next_steps()`. A qualifier may follow a title ("(s954)",
  "— Claude followup"), but more words may not: "Next session should" is not
  "Next session", and "Next-generation lattices" is not "Next". Titles that
  open with evidence ("Evidence and the next join", "Reproducible handoff",
  "Literature and next decision") stay out. "Previous predictions"
  subsections are dropped, as JOURNAL/TEMPLATE.md asks.
- `scripts/next_priority.py` renders the block. It prints the newest
  journal's last next-step section with its source, labelled as journal
  prose. Then it lists up to five open decisions recorded for that session
  in `JOURNAL/continuity/`, which are the authoritative queue from session
  916 (docs/SESSION-CONTINUITY.md), and counts the decisions still pending
  from other sessions and their conflicts. If the newest journal has no
  next-step section, it says so and names the journal. It never falls back
  to an older journal: session 951's "What remains" asked for the aggregate
  plaquette sign that session 952 then proved.
- `scripts/synthesize-history.py` uses the same helper.
  `extract-carryforward.py` keeps its own list, because it reads journal
  prose only before session 916; a test keeps that list inside the shared one.
- `JOURNAL/TEMPLATE.md` now says, in its header comment, that the
  "What should happen next" heading (or another shared title) is what
  CLAUDE.md reads. Codex's next prompt asks it to use that heading.

**Coverage on the real corpus.** 12 of Codex's 15 loop journals now yield a
section, up from 5. Sessions 942 ("Evidence and the next join"), 952 and 953
still yield none.

**The regenerated section at this landing** reads that session 953's journal
has no next-step section, lists the one open decision recorded for session
953, `s953-wilson-spatial-publication`, and counts 48 decisions pending from
other sessions, 6 of them in conflict. Those are recorded dispositions, not a
fresh check of whether the questions have been answered.

## 4. prop-2026-09-12-003 reopened

The Level-3 proposal on six metric-mismatch defects auto-expired at
2026-10-12T06:29:58Z under the 30-day silence rule, during Codex's loop,
with no decision from Mischa. The coordinator's item 4 read: "The lapsed
proposal on the six metric mismatches on public pages is your call to reopen.
If yes, the fix goes into Codex's prompt rather than being done here."
Mischa's answer covers both halves, so the record shows the proposal reopened
and approved, with execution assigned to Codex. AUTONOMY.md v1.6 records a
conversational approval this way. `.proposals.json` is integrator-owned, so
the edit is made at integration, not on the worker branch:

- `status` goes from `expired` to `approved`;
- `resolved_at` is 2026-10-12T23:37:41Z, the time of Mischa's message;
- `resolution_note` quotes both messages, sets the scope and points at the
  Codex prompt;
- one appended amendment preserves the prior auto-expiry verbatim and its
  history: the session 939 close-out (`c8408cf8d`) processed the expiry, and
  the proposal had been researched at Mischa's request and listed as
  decision 3 of 6 in `META/six-proposals-2026-09-21/README.md`.

Mischa saw only a one-line summary, so the approval is scoped to what that
line named. It covers the six filed defects and sibling sites that print the
same raw census as "open" or "done". It does not cover item 7 as written:
the 2026-09-21 research found that carrying `done_source` forward would
label a raw census as honest. It also does not cover retiring or renaming
`stats.total` in the writers, which the research favoured; that comes back
to Mischa as a proposal.

Nothing else in the store changes. If Mischa meant "reopen" without
approving the fix, the status goes back to `open` with a fresh expiry, and
the defects leave Codex's prompt.

## Checks on the worker branch

- Adversarial review: 4 lenses (correctness, honesty, integration,
  governance record) and 2 skeptics per finding, 44 agents. 21 findings were
  upheld and none blocked. All code findings are fixed in `87a1716fb`:
  sorting on the file name, matching decisions by session number, capping
  and counting decisions, reporting unreadable records, labelling prose,
  and CommonMark-shaped fence, comment and heading handling. The three
  governance findings changed the proposal record above.
- `python3 tests/test-next-priority.py`: 31 tests pass, including a run of
  `update-claude-context.sh` on a fixture repository, a repository path
  containing "session-7", and the real Codex journals.
- `python3 tests/test-session-workflow.py`: 23 tests pass.
- On all 897 journals, the hardened parser returns the same section as the
  reviewed commit; against the old three-regex generator, 0 sections are
  lost, 63 are gained, 97 differ only by the dropped "Previous predictions"
  text and 3 now take a later next-step section.
- Full wrapper build, `LAKE_NO_EMIT=1 bash scripts/lake-build.sh` in this
  worktree on a reflinked copy of the main build cache: 9036 of 9036 jobs,
  exit 0. `.build-status.json` records revision `b6bd625ff`, source
  fingerprint `a188e13a…`, `sources_clean` true. No Lean input changes in
  this work.

## Integrator requests

- Apply the `.proposals.json` record above.
- Regenerate CLAUDE.md with `update-claude-context.sh` at the integrated tree.
- Add `@python3 tests/test-next-priority.py` to `make test`.
