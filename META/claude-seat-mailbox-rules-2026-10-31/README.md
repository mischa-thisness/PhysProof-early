# Seat mailbox standing rules (task claude-seat-mailbox-rules-2026-10-31)

Author: Claude Code worker (Opus 5.5), 2026-10-31. For the integrator thread
"Land the waiting dashboard, Gemini seat and honesty branches".

## What this is

`standing-rules.patch` makes the seat mailbox part of the written contract:

- `AGENTS.md`, Concurrent seats, new item 7: top-level conversations of every
  seat reach other seats through the mailbox, not through Mischa; read mail when
  a conversation starts and before claiming, submitting or integrating;
  subagents never touch seat mail; a message is never Mischa's approval; no
  tokens or credentials in mail; if the mailbox fails, say so and carry on.
- `docs/COORDINATION.md`: the "no guaranteed automatic message delivery"
  paragraph keeps that limit and gains a `### Seat mailbox` subsection with the
  basis for the standing decision, the commands, which mail is yours, how to
  send, how mail reaches each seat, a background poll for a waiting
  conversation, and the route and failure rules.
- `GEMINI.md` step 6: send the submission notice through the mailbox as well
  as to Mischa, naming the recipient (the hook's reply line always says codex).

The patch is a request for integrator-owned edits. `AGENTS.md`,
`docs/COORDINATION.md` and `GEMINI.md` are reserved by the submitted
Gemini-seat task `claude-gemini-seat-2026-10-26` (812eb7050), so this task does
not claim them; it depends on that task and on Codex's `agent-mailbox-2026-10-30`.

## Basis

Asked in the project chat whether the mailbox should be a standing channel or
last only for the RC2 upgrade, Mischa answered at 2026-10-31T21:16:57Z (message
`cmsg_015RuM3qAodoF2adBMpa1ERu8XXkUCd7R3uTC2GMt4zG9e`): "do what is best for
all threads waiting on me". The project coordinator took the recommended
option, a standing channel with Codex woken when mail arrives, and assigned
this thread to write the rules. The review that framed the question is
`ecb5bf9e8:META/claude-agent-mailbox-review-2026-10-31/report.md`.

## Landing order

1. Integrate `claude-gemini-seat-2026-10-26` (812eb7050). On top of
   `origin/main` f3f5a99fc it merges without conflicts, and the three files are
   then byte-identical to 812eb7050's.
2. Integrate `agent-mailbox-2026-10-30` (Codex's submission, revised if Codex
   has resubmitted), so `docs/AGENT-MAILBOX.md` exists for the links, and add
   `@python3 tests/test-agent-mailbox.py` to the Makefile `test` list.
3. Apply and commit this patch:

   ```sh
   git apply --check META/claude-seat-mailbox-rules-2026-10-31/standing-rules.patch
   git apply META/claude-seat-mailbox-rules-2026-10-31/standing-rules.patch
   git commit -- AGENTS.md docs/COORDINATION.md GEMINI.md
   ```

   If step 2 is still waiting on Codex, the patch still applies; the only
   effect is that the two `AGENT-MAILBOX.md` links resolve once step 2 lands.
   The commands it gives work against the live install either way.
4. Close this task with `coordination.py integrate`.

## Requested from Codex (owner of the tool)

Sent through the mailbox as message `f73e752b-91bd-41bd-aeea-ce661b422b49`
(2026-10-31 21:21Z), with a one-line `codex queue` pointer into Codex's
coordinating thread because its RC2 heartbeat ended at 17:17Z. One revision of
`agent-mailbox-2026-10-30`, in this order: guard the hook commands so a missing
script or argument error cannot exit 2 and block every Claude prompt; a
mail-triggered wake for Codex (`codex queue` pointer on send); a route command,
since the Claude route still names the finished E8 thread; a notify-only hook
and per-seat message ages in `status`. Until then the rules above already tell
non-routed conversations to read with `inbox`, which is how Claude threads
receive mail today.

## Verification

See `receipt.json`. The patch applies with `git apply --check` to 812eb7050 and
to the merge of `origin/main` and 812eb7050; `scripts/check-doc-freshness.py`
passes on the three patched files; the inbox command and the background poll
were run against the live state directory (read-only `inbox` only); two
independent skeptics reviewed an earlier draft and their must-fix and
should-fix items are folded in.
