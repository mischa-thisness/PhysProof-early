# Gemini's seat in the coordination protocol: handshake and paste card

2026-10-26 · written by Claude Code (Remote Control thread "Give Gemini a
coordination seat", worktree `.claude/worktrees/gracious-turing-8daca8`,
branch `claude/gracious-turing-8daca8`), a worker, under registry tasks
`claude-gemini-seat-2026-10-26` and `claude-gemini-seat-records-2026-10-26` ·
for Mischa to paste into one Gemini (Antigravity) conversation once the
integrator has landed this branch

**For Mischa, before anything else:** the integrator role belongs to exactly
one conversation. Name one at a time, and tell any other Gemini conversation
that it is a worker.

## Authority

Mischa wrote "Do all of this except the lean upgrade" in the Claude project
chat on 2026-10-26 at 15:54 UTC. It answered a menu whose item 3 was "Give
Gemini a seat in the coordination protocol (seat, contract, briefing file).
Open since the 10-15 menu." The 10-15 menu described the item as "rules in
AGENTS.md, a briefing file it reads, a worktree rule, and a handshake card like
Codex's", and the 2026-10-15 tree audit
([tree-status-2026-10-15.md](tree-status-2026-10-15.md), "What next" item 2)
listed what it should cover: the `gemini/` prefix, worktrees outside the main
checkout, never a `claude/` branch or `.claude/` worktree, `PHYSPROOF_AGENT`
naming the real model, and no `git checkout -- .` in main.

One recommendation changed on the way: Antigravity writes inside its workspace
and its own worktree directory, and every Gemini worktree so far sits in
`~/projects/PhysProof/.worktrees/` or `~/.gemini/worktrees/`. Those two are
Gemini's homes now; `.worktrees/` is inside the main checkout, as it already
is for Claude and Codex.

## Why Gemini needs written terms

Gemini already uses the claims registry, and docs/COORDINATION.md described
how to observe Antigravity processes, but no document gave Gemini seat terms.
`coordination.py status` at 21:03 UTC on 2026-10-26 (receipt:
`META/claude-gemini-seat-2026-10-26/registry-survey.json`, token-free) shows:

- 202 of 867 registry rows belong to Gemini. 201 name Gemini or Antigravity
  in the owner text; the 202nd, `wilson-even-link-tower-2026-10-15`, was
  signed "Claude designated integrator & proof worker" by an Antigravity chat
  (tree audit, hazard 3).
- 101 Gemini rows were claimed from the main checkout on branch `main`; no
  other seat has any such row. Owner commands on those rows can only run from
  the integrator's checkout.
- 97 Gemini rows (and 2 Codex rows) hold one comma-joined scope such as
  `PhysProof/Validation/A.lean,PhysProof/Validation/B.lean`. The registry
  reads that as one literal path, so none of the listed files was reserved.
- Gemini used 110 different owner texts, and only one task id starts with
  `gemini-`. Three Antigravity claims (2026-10-13, 10-14 and 10-15) used
  `claude/` branches inside `.claude/worktrees/`, and one used `agy/`.
- On 2026-10-15 Mischa sent "yes, you are the integrator for now" to three
  Antigravity chats within 14 seconds, and all three merged and pushed `main`
  that day (tree audit, hazard 1).
- Six Gemini claims are still `active` (all stale). Their work is on
  `origin/main`, and every claimed file was changed by the landing commit:

  | Task | Owner | Recorded worktree, branch | Landed in |
  |---|---|---|---|
  | `s983-val-sm-hadron-bell` | `gemini-s983-w1` | main checkout, `main` | `582f4980f` |
  | `s983-val-cosmo-qg` | `gemini-s983-w2` | main checkout, `main` | `3d8585609` |
  | `s983-val-qg-cm-qi` | `gemini-s983-w3` | main checkout, `main` | `378e5df75` |
  | `s983-val-cognition-vericoding` | `gemini-s983-w4` | main checkout, `main` | `23fd9f8ff` |
  | `s1011-val-cm-cosmo-w33` | `Gemini 4 Argon` | `.worktrees/s1011-val-cm-cosmo-w33` (gone), `gemini/s1011-val-cm-cosmo-w33` (gone) | `9189e3a46` |
  | `s1011-val-gr-digital-w33` | `Gemini 4 Argon` | `.worktrees/s1011-val-gr-digital-w33` (gone), `gemini/s1011-val-gr-digital-w33` (gone) | `9189e3a46` |

  The s983 rows hold comma-joined scopes, so they block only claims on an
  ancestor directory of their first listed path (`PhysProof`,
  `PhysProof/Validation`, and for two rows `PhysProof/Validation/CosmologyGravity`
  or `PhysProof/Validation/QuantumGravity`). The two s1011 rows reserve 16 real
  Validation files, and an expired claim still blocks.
- A Gemini conversation is working today: tasks
  `derived-modal-explanatory-2026-10-26` and `derived-recommendations-2026-10-26`
  are `submitted` from `.worktrees/gemini-derived-modal-2026-10-26` on branch
  `gemini/derived-modal-2026-10-26`.

## What this branch changes

- **AGENTS.md** (read by every seat; Antigravity loads it as a rule): Gemini
  joins the seat list; rule 1 adds "create the worktree before your first
  write"; rule 3 gives the integrator role to one conversation, which checks
  that no other is integrating before its first integrator write; rule 4 says
  each seat signs as itself and works under its own prefix, with handoff
  branches carrying the recipient's prefix.
- **GEMINI.md** (new; the briefing file Antigravity and the Gemini CLI load):
  the seat's names, how a conversation can tell whether it is the integrator,
  the checks before its first integrator action, a six-step worker procedure
  with a way to capture claim tokens that keeps them out of Antigravity's
  logs, and the lines past Gemini runs crossed.
- **docs/COORDINATION.md**: a Seats section (entry files, branch prefixes,
  worktree homes and owner text for all three seats, task-id and scope
  conventions, and what the new checks do not cover), and the corrected
  account of the 2026-10-15 incident in Roles and scope.
- **scripts/coordination.py**: handoffs accept `gemini/handoff/`; `claim` and
  `handoff` refuse an owner whose text names a different seat first than the
  seat of the branch (its prefix, or `<seat>` in `handoff/<seat>/<task>`);
  `claim` refuses a scope containing a comma. The checks run only when a claim
  or handoff is written. `validate()` and the history actions are unchanged,
  so earlier rows (including the 97 comma rows) still load, and older copies
  of `coordination.py` in other worktrees still read the registry.
- **tests/test-coordination.py**: four tests for the above.
- **docs/SESSION-CONTINUITY.md** and **OPERATIONS.md**: Gemini named beside
  Claude Fable and Codex; a record's author is the seat whose work it reports.

Not changed: AUTONOMY.md (its "Codex and cooperating seats" party already
covers Gemini, and edits to it are level 3), DIRECTIVES.md, and
`scripts/seats.py` (it has recognized Antigravity and the Gemini CLI since
2026-10-15).

## When to paste

After the integrator has merged this branch and closed both tasks. Check in
`~/projects/PhysProof`:

```bash
git fetch origin && git show origin/main:GEMINI.md | head -3
```

Paste the prompt into one Antigravity conversation whose workspace is
`~/projects/PhysProof`. Type a word of your own choosing where it says
`<CHECK WORD>`; no Claude thread sees it before Gemini writes it down.

## The prompt

> You are Gemini, working on PhysProof as a **worker**. Mischa has not named
> this conversation the integrator. Mischa approved a Gemini seat in the
> coordination protocol on 2026-10-26; this prompt is its one-time setup
> handshake. Run `git -C ~/projects/PhysProof fetch origin` and read these on
> `origin/main` before doing anything else: `GEMINI.md`, `AGENTS.md`,
> `docs/COORDINATION.md` (Roles and scope, Seats, Shared registry) and
> `META/claude-project/gemini-seat-2026-10-26.md`. Re-measure anything below
> before you act on it; the tree moves.
>
> 1. **Make your worktree.** Run
>    `git -C ~/projects/PhysProof worktree add -b gemini/seat-handshake-2026-10-26 ~/projects/PhysProof/.worktrees/gemini-seat-handshake-2026-10-26 origin/main`
>    and work only inside that worktree from now on. Confirm that
>    `git rev-parse --show-toplevel` prints it and `git branch --show-current`
>    prints `gemini/seat-handshake-2026-10-26` before any write. Set
>    `PHYSPROOF_AGENT` to `Gemini <your model> (Antigravity worker)` in each
>    command that needs it.
> 2. **Check the landing yourself.** Run `python3 tests/test-coordination.py`
>    and `python3 tests/test-coordination-dispositions.py`, and read
>    `git log --oneline -3 -- scripts/coordination.py` and that file's
>    `seat_conflict` function. Say, in your own words, which checks run when a
>    claim or handoff is written, and whether `validate()` still accepts the
>    registry's older rows.
> 3. **List your six open claims; do not try to release them.**
>    `python3 scripts/coordination.py status` shows six Gemini claims still
>    `active`: `s983-val-sm-hadron-bell`, `s983-val-cosmo-qg`,
>    `s983-val-qg-cm-qi`, `s983-val-cognition-vericoding`,
>    `s1011-val-cm-cosmo-w33` and `s1011-val-gr-digital-w33`. Their work is
>    on main. The s983 rows were recorded in the main checkout on `main`,
>    which is the integrator's checkout, and the s1011 worktrees and branches
>    no longer exist, so none of them can be released from a worker
>    worktree. Do not look for their tokens in the registry file or in old
>    logs. For each row, say whether this conversation made it, and ask the
>    integrator to recover all six.
> 4. **Record an acknowledgement under a claim.** From your worktree, claim
>    task `gemini-seat-handshake-2026-10-26` with owner
>    `Gemini <your model> (Antigravity worker)`, `--base "$(git rev-parse HEAD)"`
>    and the single scope `META/gemini-seat-handshake-2026-10-26`, capturing
>    the output as GEMINI.md's worker step 3 shows, so the token never appears
>    in a command or its output. Commit
>    `META/gemini-seat-handshake-2026-10-26/gemini-ack.md` containing: the
>    `origin/main` SHA you checked; each command you ran with its exit code
>    and result; the six claims and your recovery request; the check word
>    below; and anything in `GEMINI.md` or `docs/COORDINATION.md` that you
>    think is wrong or will not work in Antigravity. Put the check word in the
>    commit message as well, with the trailer
>    `Agent: Gemini <your model> (Antigravity worker)`. Push
>    `gemini/seat-handshake-2026-10-26` to origin and run
>    `coordination.py submit` with that file as `--evidence`, filtering its
>    output the same way.
> 5. **Reply** with the task id, branch and exact SHA, and the task, owner,
>    state and head columns of `coordination.py status` for your task.
>
> Then stop. Do not run `make loop-start`, push `main`, deploy, or take
> another task until Mischa tells this conversation to. Keep claim tokens and
> anything under `~/.gemini/` that holds credentials out of every command,
> output, file and commit.
>
> Check word: `<CHECK WORD>`

## How Mischa checks the reply

The registry and Git cannot tell the seats apart by themselves: owner text is
free text, every seat runs as the same Unix user, and all of them sign with
Mischa's key. These checks tie the result to the conversation you pasted into:

- **Check word.** `gemini-ack.md` and its commit message carry the word you
  typed. No Claude thread has seen it.
- **Same SHA everywhere.** The SHA in Gemini's reply equals
  `git ls-remote origin refs/heads/gemini/seat-handshake-2026-10-26` and the
  `head` that `python3 scripts/coordination.py status` (prints no tokens)
  shows for `gemini-seat-handshake-2026-10-26`.
- **Seat names.** That status row's owner starts with `Gemini`, its branch
  with `gemini/`, and its worktree is
  `~/projects/PhysProof/.worktrees/gemini-seat-handshake-2026-10-26`.

## After the reply (integrator)

1. Verify and merge Gemini's exact SHA, then close the task with `integrate`.
2. Recover the six stale Gemini claims only with Mischa's yes, typed in the
   integrator's thread. Evidence for each: the survey receipt above, the
   landing commit in the table, and Gemini's acknowledgement.
3. When Mischa wants a Gemini loop to integrate again, Mischa tells exactly
   one conversation, and says in that instruction that the previous
   integrator's round is finished. Restarting the loop returns the role to
   the loop.

## Follow-ups outside this change

- `scripts/backup-offsite.sh` `DOCS_TOPLEVEL` should list `GEMINI.md` so the
  Project's Drive mirror carries it. That file is inside the scope of
  `claude-deploy-index-argon-2026-10-25` (submitted, not yet integrated).
- `scripts/mandatory_docs.py` `all_docs()` lists `CLAUDE.md` but not
  `GEMINI.md`, so all-docs audits do not include the Gemini entry file.
- `scripts/verify-docs-read.py` reads only the newest transcript in Claude's
  project directory, so during a Gemini run it scores an unrelated Claude
  transcript or none; Antigravity transcripts are not read at all.
- Nothing stops a worker from claiming on `main` in the main checkout; the
  rule is written down only. Enforcing it would need the test fixture, which
  claims on `main`, to change.
- `coordination.py` prints the token in the JSON of every owner command and
  takes it as a command-line argument. A `--token-file` option and a
  token-free output mode would remove the need for the capture recipe; that
  is an argparse change only, not a registry change.
- `.worktrees/` in the main checkout is neither tracked nor ignored.
