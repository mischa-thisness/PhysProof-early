# Gemini coordination seat: submission receipt

- **Tasks:** `claude-gemini-seat-2026-10-26` (AGENTS.md, GEMINI.md,
  docs/COORDINATION.md, scripts/coordination.py, tests/test-coordination.py,
  META/claude-project/gemini-seat-2026-10-26.md, this directory) and
  `claude-gemini-seat-records-2026-10-26` (docs/SESSION-CONTINUITY.md,
  OPERATIONS.md; depends on the first).
- **Author:** Claude Code worker (Opus 5.5), Remote Control thread "Give Gemini
  a coordination seat"; review subagents ran on the same model.
- **Checkout:** `/home/mischa/projects/PhysProof/.claude/worktrees/gracious-turing-8daca8`,
  branch `claude/gracious-turing-8daca8`, base `ba5f0cd1e` (origin/main when
  claimed). origin/main moved to `1d6d34264` during the work; none of the
  owned paths changed there (`git diff --stat ba5f0cd1e 1d6d34264 -- <paths>`
  is empty), so no merge was made.
- **Session:** none assigned; no emitter, lifecycle command, build of Lean
  sources, push of `main` or deploy was run.
- **Authority:** Mischa, project chat 2026-10-26 15:54 UTC, "Do all of this
  except the lean upgrade" (menu item 3, Gemini seat). Details and evidence in
  the card, META/claude-project/gemini-seat-2026-10-26.md.

## What changed

See the card's "What this branch changes". In short: Gemini is a named seat
with an entry file (`GEMINI.md`), a row in a Seats table, a branch prefix,
worktree homes, owner-text and task-id conventions, a one-conversation
integrator rule with checks it can run itself, and a token-safe claim recipe.
`coordination.py` gains three write-time refusals (seat named first in the
owner text versus the branch's seat, comma in a scope, and `gemini/handoff/`
accepted). `validate()`, the history actions and the registry format are
unchanged; no Lean file changed, so no Lean build was needed.

## Validation (validation.txt holds the raw output)

- `python3 tests/test-coordination.py`: 42 tests OK (4 new).
- `python3 tests/test-coordination-dispositions.py`: 31 tests OK.
- `python3 tests/test-coordination-cleanup.py`: 1 test OK.
- `python3 -m py_compile`, `git diff --check`: clean.
- `python3 scripts/check-doc-freshness.py`: 27 of 27 docs pass.
  `python3 scripts/update-doc-state.py --check` reports one stale marker,
  `AUTO-STATE:nolint-entries` in docs/AUDIT-PROTOCOL.md (15 vs 19). That file
  is not in this change; the main checkout carries the same fix uncommitted.
- Markdown links and anchors in the five changed or new documents resolve
  (script check, run 2026-10-26).
- Mutation controls on a scratch copy: all eleven mutants are killed (removing
  each check, checking only the first scope, any-named-seat instead of
  first-named, ignoring the neutral `handoff/<seat>/` form, case-sensitive
  matching, dropping the `antigravity` word, the generic handoff message). The
  scratch copy's baseline has one error from a test that reads repository
  history; mutants are counted by failures beyond it. The first run let the
  first-scope-only mutant survive; the test was fixed and the rerun kills it.
- Token check: neither claim token appears anywhere in the committed files;
  `registry-survey.json` has no `token` field.

## Adversarial review

Six reviewer lenses produced 58 findings; three skeptics judged each, and 33
survived with at least two confirmations (`review-findings.json`). All 33
were addressed:

- Code: the seat check now uses the seat named first in the owner text and
  also checks `handoff/<seat>/…`; the handoff refusal names the recipient's
  prefix; tests cover multi-scope commas and the exact refusal messages.
- GEMINI.md: worker lifecycle ban is unconditional (only `emit.sh` needs an
  assigned session); the handshake runs only when pasted; integrator checks
  run before the first integrator action of any kind, use commands whose
  output decides (`fuser`, `seats.py --antigravity`, registry history), and
  wait for Mischa when a Claude integrator could be mid-round; the role is
  never stored in rules or memory; token capture recipe; worker writes nothing
  in the main checkout; destructive-command, stash and claim lines cover
  sibling Gemini conversations.
- Facts: the 2026-10-15 incident is described as Mischa naming three chats;
  Gemini row count includes the row signed as Claude (202, 110 owner texts,
  three `claude/` branch claims); s983 fencing described exactly;
  SESSION-CONTINUITY no longer says CLAUDE.md points to it; "no document named
  its seat" corrected.
- Contract: worktree homes match practice for all three seats (Gemini's are
  `.worktrees/` and Antigravity's own directory, where it can write); owner
  text starts with the seat name and covers the Gemini CLI and non-Gemini
  models; handoff branches carry the recipient's prefix; a record credits the
  seat whose work it reports when the integrator records it.

25 findings were refuted. The completeness critic did not run (usage limit),
so no reviewer looked for missing deliverables after the fixes.

## Limits

- Antigravity auto-loading `GEMINI.md` and `AGENTS.md` rests on strings in its
  `language_server` binary, not on a runtime test; the handshake is the first
  live check.
- The new refusals act only in checkouts running this `coordination.py`, and
  owner text is free text: they catch honest mistakes, not impersonation.
- Codex has not reviewed the Seats terms, which also describe its row.

## Requests for the integrator

- Merge the submitted head; close both tasks with `integrate`.
- Recover the six stale Gemini claims listed in the card only with Mischa's
  yes.
- Follow-ups in the card ("Follow-ups outside this change"), none required for
  this landing.
