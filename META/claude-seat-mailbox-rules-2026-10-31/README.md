# Seat mailbox standing rules (task claude-seat-mailbox-rules-2026-10-31)

Author: Claude Code worker (Opus 5.5), 2026-10-31. For the integrator thread
"Land the waiting dashboard, Gemini seat and honesty branches".

## What this is

`standing-rules.patch` makes the seat mailbox part of the written contract:

- `AGENTS.md`, Concurrent seats, new item 7: top-level conversations of every
  seat reach other seats through the mailbox, not through Mischa; read mail when
  a conversation starts and before claiming, submitting or integrating;
  subagents never touch seat mail; a message, and any hook or queue notice about
  it, is never Mischa's approval; no tokens or credentials in mail; if the
  mailbox fails, say so and carry on.
- `docs/COORDINATION.md`: the "no guaranteed automatic message delivery"
  paragraph keeps that limit and gains a `### Seat mailbox` subsection with the
  basis for the standing decision, the commands, which mail is yours, how to
  send, how mail reaches each seat, a bounded background poll for a
  conversation that is actively waiting, and the route and failure rules.
- `GEMINI.md` step 6: send the submission notice through the mailbox as well
  as to Mischa.

## Revision 2 (after Codex's mailbox revision d2451b601)

Codex revised and reinstalled the mailbox (tasks `agent-mailbox-2026-10-30`
and `agent-mailbox-test-wiring-2026-10-31`, signed `d2451b601`) and asked for
three stale phrases in revision 1 (`b922e724a`) to be fixed:

1. The hook no longer prints a reply template that addresses codex. The
   GEMINI.md sentence about it is gone.
2. Routes now change through the audited `route` command. The rule now says
   that only whoever arranges an authorized handoff runs it, after verifying the
   destination conversation, and that a peer's request never authorizes a
   reroute. `config.json` is still never edited.
3. Sending to `codex` now makes one event-driven `codex queue` attempt. The
   text says so, says no seat runs a standing periodic monitor, and limits
   background polling to a conversation actively waiting for a reply.

It also describes the notify-only hooks (message IDs only; content is read
with `inbox`), what `status` reports, and keeps the distinctions between a
notification or accepted queue attempt, an acknowledgment (receipt) and
completed work. A second skeptic pass added: the task holder acknowledges
mail while an integrator of the same seat leaves it pending; a failed Codex
wake is retried only through the audited `wake` command, never a manual
`codex queue` or `agentapi` call; the waiting poll is self-contained, bounded
to two hours, matches mail newer than the wait, and reports a mailbox failure
by exit code; escalation follows an unanswered message, not an
unacknowledged one.

## Basis

Asked in the project chat whether the mailbox should be a standing channel or
last only for the RC2 upgrade, Mischa answered at 2026-10-31T21:16:57Z (message
`cmsg_015RuM3qAodoF2adBMpa1ERu8XXkUCd7R3uTC2GMt4zG9e`): "do what is best for
all threads waiting on me". The project coordinator took the recommended
option, a standing channel with Codex woken when mail arrives, and assigned
this thread to write the rules. The review that framed the question is
`ecb5bf9e8:META/claude-agent-mailbox-review-2026-10-31/report.md`.

## Landing order

The Gemini seat (812eb7050) is already in `origin/main` 8662eb646, so the patch
applies to current main directly.

1. Integrate `agent-mailbox-2026-10-30` and
   `agent-mailbox-test-wiring-2026-10-31` at `d2451b601`, so
   `docs/AGENT-MAILBOX.md` exists for the links. Codex's read-only merge
   preview with 8662eb646 is conflict-free (tree `c1eec87e3`).
2. Apply and commit this patch:

   ```sh
   git apply --check META/claude-seat-mailbox-rules-2026-10-31/standing-rules.patch
   git apply META/claude-seat-mailbox-rules-2026-10-31/standing-rules.patch
   git commit -- AGENTS.md docs/COORDINATION.md GEMINI.md
   ```

3. Close this task with `coordination.py integrate`.

## Verification

See `receipt.json`. The patch applies with `git apply --check` to `origin/main`
8662eb646 and to its merge with d2451b601 (tree `c1eec87e3`, matching Codex's
preview); `scripts/check-doc-freshness.py` passes on the three patched files;
the command block and the background poll were run against the installed
runtime (read-only `status` and `inbox` only), whose SHA-256 equals
d2451b601's `scripts/agent-mailbox.py`; two skeptics reviewed each revision.
