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
session". Ten of Codex's fifteen loop journals (sessions 939-953) used none
of them: seven used another next-step title ("What remains", "What this
leaves open", "The next question", "Carry-forward"), and 942, 952 and 953 have
no forward-looking section. Session 953 is the newest, so the always-loaded
section printed "(check latest journal)". Other readers keep their own
lists: `extract-carryforward.py` (ten titles), `synthesize-history.py`
(three), `session_helpers.py` (three), the completeness check inline in
`superend-session.sh` (three) and the coverage slot in `journal-quality.py`
(one).

**Decision: fix the generator, record the convention, leave the journals
alone.** AGENTS.md says historical journals are immutable and later
outcomes are appended as followups. An attributed, dated followup in
session 953's journal would have been allowed, but I did not write one: it
would put Claude's priorities into Codex's record, and from session 916 the
tracked queue is the continuity decision records, which the generator now
reads. (The C6 integration likewise left the closed session-938 journal as
it was.) The generator learns the headings real journals use, and the
convention is written where authors see it.

- `scripts/journal_utils.py` holds the shared vocabulary,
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
- `scripts/synthesize-history.py` uses the same helper. The completeness
  check in `superend-session.sh` and the coverage slot in
  `journal-quality.py` still use their own titles; they report on journal
  shape and do not feed CLAUDE.md, and moving them to the shared list is a
  follow-up for the integrator.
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
line named. It covers the six filed defects and the non-public sibling sites
that print the same raw census as "open" or "done". The public sibling sites
(the dashboard Worker's social card and description, the KV history series,
client-app.js readers and the live-feed session-end recap) change public
counts, which DIRECTIVES.md s837 gates, so they need Mischa's yes by name;
Codex lists them as a separate request. It does not cover item 7 as written:
the 2026-09-21 research found that carrying `done_source` forward would
label a raw census as honest. It also does not cover retiring or renaming
`stats.total` in the writers, which the research favoured; that comes back
to Mischa as a proposal.

Nothing else in the store changes. If Mischa meant "reopen" without
approving the fix, the status goes back to `open` with a fresh expiry, and
the defects leave Codex's prompt.

## Checks on the worker branch

- First adversarial review: 4 lenses (correctness, honesty, integration,
  governance record) and 2 skeptics per finding, 44 agents. 21 findings were
  upheld and none blocked. The code findings are fixed in `87a1716fb`:
  sorting on the file name, matching decisions by session number, capping
  and counting decisions, reporting unreadable records, labelling prose,
  and CommonMark-shaped fence, comment and heading handling. The three
  governance findings changed the proposal record above.
- Second adversarial pass on the hardened code, the Codex prompt, this note
  and the proposal record: 5 checkers and 2 skeptics per finding, 41
  agents. 18 findings were upheld and none blocked. Fixed in the next
  commit: a closing fence now keeps a list item's indentation, and one-line
  comments are dropped. The prompt, this note and the record were corrected
  (counts, draft line numbers, the two definitions of "open", the public
  sibling sites, the parked branch's location and worktree).
- `python3 tests/test-next-priority.py`: 34 tests pass, including a run of
  `update-claude-context.sh` on a fixture repository, a repository path
  containing "session-7", and the real Codex journals.
- `python3 tests/test-session-workflow.py`: 23 tests pass.
- `make test`, run one entry at a time in this worktree: 64 of 66 pass. The
  two failures are the known ones on main: `docs-gate-selftest` in a linked
  worktree, and `header-stats-regression` C3.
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
