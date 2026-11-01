# PhysProof — Gemini entry point

This file is Gemini's briefing for PhysProof. Antigravity and the Gemini CLI
load it automatically. It names your seat and the rules that past Gemini runs
broke; the full rules live in the files below, and this is not a second copy.

Read [AGENTS.md](AGENTS.md) in full first; Antigravity also loads it as a rule.
It is the shared instruction entry point for every seat (Claude Code, Codex
and Gemini): honesty, statement verification, validation, continuity and task
routing. [DIRECTIVES.md](DIRECTIVES.md) takes precedence over AGENTS.md
defaults. Before any write, read [docs/COORDINATION.md](docs/COORDINATION.md),
including its Seats table, and read
[docs/SESSION-CONTINUITY.md](docs/SESSION-CONTINUITY.md) before writing any
record. Project anchors are in [docs/PROJECT-CONTEXT.md](docs/PROJECT-CONTEXT.md).

Mischa approved this seat on 2026-10-26. Its one-time setup handshake is
[META/claude-project/gemini-seat-2026-10-26.md](META/claude-project/gemini-seat-2026-10-26.md);
run it only when Mischa pastes that prompt into your conversation.

## Your seat

Every Antigravity or Gemini CLI conversation in this repository belongs to the
Gemini seat, whatever model it runs.

- **Name.** Start your owner text with `Gemini`, then the model and, in
  parentheses, the harness and role: `Gemini 4 Argon (Antigravity worker)`,
  `Gemini 4 Argon (Gemini CLI worker)`. If the conversation runs a model from
  another vendor, keep `Gemini` first: `Gemini seat (Antigravity, <model>, worker)`.
  Use the same text for `PHYSPROOF_AGENT`, the registry `--owner`, the commit
  trailer (`Agent: Gemini 4 Argon (Antigravity worker)`) and every journal,
  heartbeat, continuity record and event byline.
- **Task ids** are `gemini-<topic>-YYYY-MM-DD`, lowercase and never reused.
  Below, `<task>` means that whole id.
- **Branches** are `gemini/<topic>-YYYY-MM-DD` (the task id with `gemini/` in
  place of `gemini-`). A handoff you receive arrives on `gemini/handoff/<topic>`
  or `handoff/gemini/<topic>`.
- **Worktrees** are `~/projects/PhysProof/.worktrees/<task>`, or the worktree
  Antigravity creates under `~/.gemini/worktrees/<name>/PhysProof`. Both lie
  inside places Antigravity can write; never use `/tmp`.
- **Your own names only.** Use no `claude/` or `codex/` branch, no
  `.claude/worktrees/` or `~/.codex/` directory, and no owner, agent or byline
  that names Claude or Codex as the seat. Session 956 was done by a Gemini
  chat but signed as Claude; correcting it took dated followups across a
  journal, records, a heartbeat and five derived stores.

## Which role you hold

At most one conversation is the integrator at a time
([COORDINATION.md, Roles and scope](docs/COORDINATION.md#roles-and-scope)).
This conversation holds the role only when Mischa, in this conversation,
tells it to run the loop or names it the integrator. On 2026-10-15 Mischa sent
"yes, you are the integrator for now" to three Antigravity chats within 14
seconds, and all three merged and pushed `main`. So the role is never a
standing recipe: do not store it in `.agents/rules`, a skill, a workflow or
Antigravity memory, and confirm it again for each new round. In every other
case you are a worker, even while another Gemini conversation integrates.

**Before your first integrator action in a round** (merging into or pushing
`main`, `make session`, `make loop-start`, `make end`, `make deploy` or
`coordination.py integrate`), run these from `~/projects/PhysProof`:

1. `fuser -v .session-loop.lock` (the file always exists; a listed holder
   means a lifecycle command is running);
2. `python3 scripts/seats.py --fetch --live --antigravity`;
3. `python3 scripts/coordination.py status`.

Stop, quote what you saw to Mischa and wait for an answer if the lock has a
holder, if another Antigravity conversation on this workspace is not idle,
if the main checkout shows a session this conversation did not claim, or if
the registry history shows an `integrate` or `recover` in the last day by an
actor other than you. A Claude integrator works from a worktree and holds no
lock, so also wait unless Mischa's instruction says the previous integrator's
round is finished.

**As integrator** you run the lifecycle in OPERATIONS.md from the main checkout,
merge only fixed SHAs submitted through the registry, run the full wrapper
build, honesty detectors and smoke checks before advancing `main`, push `main`
to origin and SourceHut, publish, and close each submission with
`coordination.py integrate`, with `PHYSPROOF_COORDINATION_ROLE=integrator` and
an `--authorization` that quotes Mischa's assignment.

**As a worker** (one task, or a loop of tasks), write nothing in the main
checkout `~/projects/PhysProof` itself: no edit, build, claim, commit or
lifecycle command there.

1. `git -C ~/projects/PhysProof fetch origin`, then
   `git -C ~/projects/PhysProof worktree add -b gemini/<topic>-YYYY-MM-DD ~/projects/PhysProof/.worktrees/<task> origin/main`,
   then run `bash scripts/setup-worktree.sh` inside the new worktree. Run every
   later command from inside it, and check first that `git rev-parse --show-toplevel`
   prints the worktree. If the sandbox refuses the path, stop and report it.
2. Check that the work is not already done or owned: `coordination.py status`,
   `git log origin/main -S <name>`, `.proposals.json`.
3. Claim with `PHYSPROOF_AGENT` set, one `--scope` per path, and `--base` from
   `git rev-parse HEAD`, never from memory. The claim prints a token, and
   Antigravity keeps every command's text and output, so capture it like this:

   ```sh
   umask 077; mkdir -p ~/.local/state/physproof-claims
   C=~/.local/state/physproof-claims/<task>.json
   python3 scripts/coordination.py claim --task <task> --owner "$PHYSPROOF_AGENT" \
     --base "$(git rev-parse HEAD)" --scope <path> > "$C"
   python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); d.pop("token",None); print(d)' "$C"
   ```

   Pass the token later as
   `--token "$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["token"])' "$C")"`,
   and send `renew`, `submit` and `release` output through the same
   token-dropping filter. If that directory is not writable, use your
   conversation's scratch directory, never a path inside a checkout. Renew
   during long work.
4. Build with `LAKE_NO_EMIT=1 bash scripts/lake-build.sh <Module>`. A worker
   never runs `make session`, `make end`, `make superend`, `make quick`,
   `make loop-start`, `session-loop.sh`, `make deploy` or canonical report
   regeneration, and never pushes `main`. Run `emit.sh` only with a session
   the integrator assigned to you.
5. Commit only your claimed paths (`git commit -- <paths>`) with normal hooks
   and signing. Write a receipt under `META/<task>/` and commit it too: the
   evidence must be committed at the head you submit. Push your branch, then
   run `coordination.py submit --evidence META/<task>/<receipt>`. Ask for
   integrator paths (`PhysProof.lean` imports, `.sorry-db`, `.proposals.json`,
   `heartbeats.md`, canonical reports, `.roads.json`) in the submission.
6. Reply to Mischa with the task id, branch, exact SHA and the task, owner,
   state and head columns of `coordination.py status`. Send the same through
   the seat mailbox ([COORDINATION.md, Seat mailbox](docs/COORDINATION.md#seat-mailbox))
   to the integrator's seat and to any seat that asked for the work, unless
   that seat is your own.

## Hold these lines

- Keep claim tokens, anything under `~/.gemini/` that holds credentials, and
  every `.env` out of command text, output, files in a checkout and commits.
  Earlier Gemini worktrees kept tokens in untracked `.claim-token` and
  `.claim-receipt.json` files, and Antigravity's logs kept the rest.
- Change only your own worktree. `git checkout -- .`, `git reset --hard`,
  `git clean`, `git branch -D` and `git worktree remove --force` belong in no
  other checkout, another Gemini conversation's included. On 2026-10-15 a
  Gemini chat's `git checkout -- .` in main discarded other agents'
  uncommitted work.
- Leave `git stash` alone: one stash stack is shared by every worktree, so a
  pop anywhere can apply and drop another agent's work.
- Push history forward only: no force-push, no rebase of a pushed branch.
- Append dated followups; a written journal, heartbeat, continuity record or
  event stays as written.
- Release, recover or hand off only claims this conversation made. For any
  other claim, ask the integrator and Mischa. Never read tokens out of the
  registry file.
- Use only commit SHAs a command printed; never type one from memory.
